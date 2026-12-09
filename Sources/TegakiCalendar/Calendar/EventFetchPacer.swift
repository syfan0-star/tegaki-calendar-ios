import EventKit
import Foundation
import UIKit

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.3): what made the app ask iOS to fetch the calendars. The words of 1.6's
/// `RefreshTrigger` (docs/GOOGLE_SYNC_STUDY.md §4.1), with `follow5` and `follow15` added, so 1.6 can take it as it is
/// (0k-19).
enum EventFetchTrigger: String, CaseIterable, Sendable {
    case launch, active, follow5, follow15, poll, write, tap, now
}

/// 1.5.1 (§2.1, §3.3): what the pacer asks. `EventStoreModel` is the app's one; the tests hand a stand-in that counts.
@MainActor
protocol EventSourceAsking: AnyObject {
    /// The permission to read and not screenshot mode.
    var canAskSources: Bool { get }
    /// iOS asked to fetch the calendars, nothing more: never a reload of the page and never the watcher of
    /// `EventRefresh` (0k-9). What iOS brings comes as `.EKEventStoreChanged`, which the model's 1 s debounce reads.
    func askSources()
}

extension EventStoreModel: EventSourceAsking {
    var canAskSources: Bool {
        status.canRead && !ScreenshotMode.isActive
    }

    func askSources() {
        service.store.refreshSourcesIfNecessary()
        reload() // MUTATION MQ6: the ask reloads the events too
    }
}

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.1–§3.4; 0k-5 … 0k-10, 0k-40): when the app asks iOS to fetch the calendars by itself.
/// Until 1.5 only ☁ (some of its outcomes) and 「今すぐ同期」 asked; an event made or changed on another device or in
/// another app came when iOS fetched on its own.
///
/// - The times (live only, never in screenshot mode or under XCTest; `--no-icloud` does not matter: the events are
///   EventKit's, not the ink's iCloud): `launch` once both the first `didBecomeActive` and the screen's `attach` have come
///   (in either order); `active` on every later `didBecomeActive`; `follow5` and `follow15`, 5 s and 15 s after
///   `didBecomeActive` (after the launch's ask for `launch`); `poll` 60 s after the last ask of any kind, the next wake
///   at min(now + 60, max(now + 1, last ask + 60)), a tick its gates dropped sleeping 60 (no clock at all on a Mac);
///   `write` 2 s after the app's own write came back (the last of a run of them; not before the last ask + 3 s; one
///   waiting at most); `tap` and `now` (☁ and 「今すぐ同期」, `tapped` and `manual`).
/// - The gates: the foreground (between `didBecomeActive` and `willResignActive`: the resign moves the generation and
///   drops the clocks, the follow-ups and the waiting write), `canAskSources`, and the 3 s fold (an ask within 3 s of
///   the last is dropped; not for `tap` and `now`, while `write` waits instead). Only `poll` stops in Low Power Mode or
///   when hot. No network or Low Data gate: this only asks, iOS decides whether to fetch.
/// - No loop of ask → change → ask: it never hears `.EKEventStoreChanged` nor the model's `revision`.
/// - Every ask moves the poll's 60 s on. Its lines (`events refresh <trigger>`, `events skip <trigger> noread|recent`; a
///   dropped poll writes nothing) go through `EventFetchLog` (TestFlight and review builds only).
/// - Not `ForegroundPacer` (the ink's): neither reads the other.
///
/// Its clock and sleep are handed in (the tests hand `TickerStandIn`'s), and its work is counted like
/// `ForegroundPacer`'s (a sleeping task is not), so `settle()` waits for it.
@MainActor
final class EventFetchPacer {
    /// True only outside screenshot mode and outside an XCTest host. `--no-icloud` is not read (the events are not the
    /// ink's iCloud, 0k-40).
    static var isLive: Bool {
        true // MUTATION MQ3: live in screenshot mode and under XCTest too
    }

    /// The app's: the AppDelegate starts it only when `isLive`.
    static let shared = EventFetchPacer(live: isLive, power: .live, clock: Date.init,
                                        sleep: { try? await Task.sleep(for: .seconds($0)) })

    struct Timing {
        var followUps: [TimeInterval] = [5] // MUTATION MQ4: no follow-up at 15 s
        var poll: TimeInterval = 60
        var writeDelay: TimeInterval = 2
        var spacing: TimeInterval = 3
    }

    private let live: Bool
    private let power: PowerState
    private let clock: () -> Date
    private let sleep: @MainActor (TimeInterval) async -> Void
    private let timing: Timing
    private let isMac: Bool
    private let log: EventFetchLog

    private var started = false
    private var observers: [NSObjectProtocol] = []
    /// Between `didBecomeActive` and `willResignActive`.
    private var foreground = false
    /// Moved by every `becameActive()` / `resignedActive()`: a clock of an older one stops when it wakes.
    private var generation = 0
    /// The screen's model (weak: a screen made again hands its new model to `attach`).
    private weak var target: EventSourceAsking?
    private var launchDone = false
    /// The last ask (any trigger) and how many asks were made: the poll counts its 60 s from the last.
    private(set) var lastAsk: Date?
    private(set) var askCount = 0
    /// The waiting write: when it is due (moved on by every write) and whether a task waits for it.
    private var writeDue: Date?
    private var writeWaiting = false
    private var clocks: [Task<Void, Never>] = []
    private var activeJobs = 0
    private var idleWaiters: [CheckedContinuation<Void, Never>] = []

    /// `live` false (screenshot mode, the XCTest host) makes no observer, no clock and no line; `tapped` and `manual` still
    /// decide what ☁ and 「今すぐ同期」 ask (the asking closure keeps the model's own gates). `log` nil is `EventFetchLog.shared`.
    init(live: Bool, power: PowerState, clock: @escaping () -> Date, sleep: @escaping @MainActor (TimeInterval) async -> Void,
         timing: Timing = Timing(), isMac: Bool = ProcessInfo.processInfo.isiOSAppOnMac, log: EventFetchLog? = nil) {
        self.live = live
        self.power = power
        self.clock = clock
        self.sleep = sleep
        self.timing = timing
        self.isMac = isMac
        self.log = log ?? EventFetchLog.shared
    }

    /// Once (nothing at all when not live): `didBecomeActiveNotification` / `willResignActiveNotification` of `center`.
    /// Never `.EKEventStoreChanged` (no ask → change → ask loop).
    func start(center: NotificationCenter = .default) {
        guard live, !started else { return }
        started = true
        observers.append(center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let pacer = self
            EventFetchPacer.onMain { pacer?.becameActive() }
        })
        observers.append(center.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let pacer = self
            EventFetchPacer.onMain { pacer?.resignedActive() }
        })
        observers.append(center.addObserver(forName: .EKEventStoreChanged, object: nil, queue: nil) { [weak self] _ in // MUTATION MQ18: hears the store's changes
            let pacer = self // MUTATION MQ18
            EventFetchPacer.onMain { pacer?.ask(.active, fold: true) } // MUTATION MQ18: and asks
        }) // MUTATION MQ18
    }

    /// The screen's model, from its `appear` (weak; a second call replaces it: the screen was made again). The launch's ask
    /// when the first `didBecomeActive` came before it; never a second launch.
    func attach(_ target: EventSourceAsking) {
        self.target = target
        guard live, foreground, !launchDone else { return }
        askLaunch(generation)
    }

    /// The app became active: `launch` (or, after it, `active`) at once, the follow-ups, and the poll's clock (not on a Mac).
    /// Without the screen a later `active` asks nothing (before the onboarding, say).
    func becameActive() {
        guard live else { return }
        stopClocks()
        foreground = true
        let current = generation
        let now = clock()
        if !launchDone {
            if target != nil {
                askLaunch(current)
            }
        } else if target != nil {
            ask(.active, fold: true)
            spawnFollowUps(current, from: now)
        }
        if true { // MUTATION MQ2: the poll's clock on a Mac too
            clocks.append(spawn { await self.poll(current) })
        }
    }

    /// The app resigned active: the clock, the follow-ups and the waiting write are dropped; nothing is asked behind.
    func resignedActive() {
        guard live else { return }
        // MUTATION MQ9: the clocks are not stopped when the app resigns active
        foreground = false
    }

    /// The app's own write came back (`EventWrites`, `EventWriteWatch`): one `write` ask 2 s after the last of a run.
    func wrote() {
        guard live, foreground else { return }
        writeDue = clock().addingTimeInterval(timing.writeDelay)
        guard !writeWaiting else { ask(.write, fold: false); return } // MUTATION MQ5: a write while one waits asks at once
        writeWaiting = true
        let current = generation
        clocks.append(spawn { await self.waitForTheWrite(current) })
    }

    /// ☁ (§3.1, 0k-5): the line of its outcome, `EventRefresh.nextTrigger = .tap`, the poll's clock from now, and `ask()`
    /// once unless the outcome is `.syncNow` (whose `ManualSync.run` asks through `events()`): exactly one ask for every
    /// outcome. No 3 s fold.
    func tapped(_ action: SyncTapAction, status: SyncStatus, running: Bool, ask: () -> Void) {
        log.tap(action, status: status, running: running)
        EventRefresh.nextTrigger = .tap
        noteAsk(.tap, line: false)
        if Self.tapAsksEvents(action) {
            ask()
        }
    }

    /// The head of the screen's `manualSync` (§3.2, 0k-6): ☁'s way (`fromTap`) was `tapped`'s, true. 「今すぐ同期」 while the
    /// ink cannot sync (`.localOnly`, `.accountMismatch`, `.syncing`): `now events …`, the events only (`askOnly()` once)
    /// and false (no ink sync starts); otherwise `now sync` and true (`ManualSync.run`'s `events()` asks once). Both with
    /// `EventRefresh.nextTrigger = .now` and the poll's clock from now.
    func manual(fromTap: Bool, status: SyncStatus, askOnly: () -> Void) -> Bool {
        guard !fromTap else { return true }
        switch status {
        case .localOnly, .accountMismatch, .syncing:
            log.nowOnly(status)
            EventRefresh.nextTrigger = .now
            noteAsk(.now, line: false)
            askOnly()
            return false
        case .synced, .pending, .offline, .error:
            log.nowSync()
            EventRefresh.nextTrigger = .now
            noteAsk(.now, line: false)
            return true
        }
    }

    /// Whether ☁'s outcome asks here: all but `.syncNow`, whose `ManualSync.run` asks (`events()`).
    nonisolated static func tapAsksEvents(_ action: SyncTapAction) -> Bool {
        action != .openSettings // MUTATION MQ7 MQ8: the sync asks here too (MQ7), the settings outcome asks nothing (MQ8)
    }

    /// Until the clock, the follow-ups and the write have ended what they do now (a sleeping one does not count).
    func settle() async {
        while activeJobs > 0 {
            await withCheckedContinuation { continuation in
                idleWaiters.append(continuation)
            }
        }
    }

    // MARK: - Asking

    private func askLaunch(_ current: Int) {
        launchDone = true
        ask(.launch, fold: false)
        spawnFollowUps(current, from: clock())
    }

    /// One ask through the gates: the foreground and the screen (nothing written without them), `canAskSources`
    /// (`events skip <trigger> noread`), the 3 s fold when `fold` (`events skip <trigger> recent`); a poll's drop writes
    /// nothing. True when iOS was asked.
    @discardableResult
    private func ask(_ trigger: EventFetchTrigger, fold: Bool) -> Bool {
        guard foreground, let target else { return false }
        guard target.canAskSources || true else { // MUTATION MQ14: asks without the permission too
            if trigger != .poll { log.skipped(trigger, reason: .noread) }
            return false
        }
        if fold, false, let last = lastAsk { // MUTATION MQ10: no fold of an ask within 3 s
            let since = clock().timeIntervalSince(last)
            if since >= 0, since < timing.spacing {
                if trigger != .poll { log.skipped(trigger, reason: .recent) }
                return false
            }
        }
        noteAsk(trigger, line: true)
        target.askSources()
        return true
    }

    /// The last ask now (the poll's clock counts from it) and, with `line`, its `events refresh <trigger>` (☁ and
    /// 「今すぐ同期」 leave theirs to `EventRefresh.run`).
    private func noteAsk(_ trigger: EventFetchTrigger, line: Bool) {
        lastAsk = clock()
        if line { askCount += 1 } // MUTATION MQ11: the tap and the settings button do not restart the poll's clock
        log.asked(trigger, line: line)
    }

    // MARK: - The clocks

    private func spawnFollowUps(_ current: Int, from start: Date) {
        guard !timing.followUps.isEmpty else { return }
        clocks.append(spawn { await self.followUps(current, from: start) })
    }

    private func followUps(_ current: Int, from start: Date) async {
        for (index, offset) in timing.followUps.enumerated() {
            // Never longer than the offset itself (a clock set back).
            await pause(min(offset, max(0, start.addingTimeInterval(offset).timeIntervalSince(clock()))))
            guard current == generation else { return }
            ask(index == 0 ? .follow5 : .follow15, fold: true)
        }
    }

    /// The poll: an ask made meanwhile (any trigger) moves its next tick to that ask + 60 s; a tick its gates dropped
    /// sleeps 60 s (it did not move the last ask).
    private func poll(_ current: Int) async {
        var delay = nextPollDelay()
        while true {
            let asksBefore = askCount
            await pause(delay)
            guard current == generation else { return }
            if askCount != asksBefore {
                delay = nextPollDelay()
                continue
            }
            if pollGatesOpen(), ask(.poll, fold: true) {
                delay = nextPollDelay()
            } else {
                delay = 1 // MUTATION MQ16: a dropped tick sleeps 1 s
            }
        }
    }

    /// The poll's own gates (with `ask`'s): the foreground, not a Mac, neither Low Power Mode nor hot.
    private func pollGatesOpen() -> Bool {
        !power.hot() // MUTATION MQ1 MQ2 MQ15: neither Low Power Mode, a Mac nor the foreground stops the poll's own gate
    }

    /// min(60, max(1, last ask + 60 − now)): never past 60 s, a last ask ahead of the clock (set back) included.
    private func nextPollDelay() -> TimeInterval {
        guard let last = lastAsk else { return timing.poll }
        return max(1, last.addingTimeInterval(timing.poll).timeIntervalSince(clock())) // MUTATION MQ17: no cap of 60 s
    }

    /// The waiting write: until `writeDue` (moved on by a later write) and the last ask + 3 s, then one `write` ask.
    private func waitForTheWrite(_ current: Int) async {
        while true {
            guard current == generation, let due = writeDue else { return }
            let now = clock()
            var until = due
            if let last = lastAsk {
                let since = now.timeIntervalSince(last)
                if since >= 0, since < timing.spacing, last.addingTimeInterval(timing.spacing) > until {
                    until = last.addingTimeInterval(timing.spacing)
                }
            }
            let wait = until.timeIntervalSince(now)
            if wait <= 0 { break }
            await pause(min(wait, timing.writeDelay + timing.spacing))
        }
        guard current == generation else { return }
        writeWaiting = false
        writeDue = nil
        ask(.write, fold: false)
    }

    private func stopClocks() {
        generation += 1
        for task in clocks {
            task.cancel()
        }
        clocks = []
        writeWaiting = false
        writeDue = nil
    }

    // MARK: - The work count (as `ForegroundPacer`'s: a sleeping task is not counted)

    @discardableResult
    private func spawn(_ body: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
        activeJobs += 1
        return Task { @MainActor in
            await body()
            self.endJob()
        }
    }

    private func pause(_ seconds: TimeInterval) async {
        endJob()
        await sleep(seconds)
        activeJobs += 1
    }

    private func endJob() {
        activeJobs -= 1
        guard activeJobs <= 0 else { return }
        activeJobs = 0
        let waiters = idleWaiters
        idleWaiters = []
        for waiter in waiters {
            waiter.resume()
        }
    }

    nonisolated private static func onMain(_ job: @escaping @MainActor @Sendable () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated(job)
        } else {
            DispatchQueue.main.async {
                MainActor.assumeIsolated(job)
            }
        }
    }
}

/// 1.5.1 (§2.1, §3.3, §3.6): the sheet's writes (`handleSubmit`): `expectLoad(.write)`, the write (`body`), and only when
/// it returned without throwing, `event write create|edit|delete kind=…`, the pacer's `wrote()` and, for a create, the
/// InkTrace mark `ECs`. A write that throws writes nothing and is thrown again as it came (the screen shows its error as
/// before).
enum EventWrites {
    enum Sheet: Equatable {
        case create, edit, delete

        var writeOp: EventFetchLog.WriteOp {
            switch self {
            case .create: return .create
            case .edit: return .edit
            case .delete: return .delete
            }
        }
    }

    /// The kind of the source is read before `body`: the draft's calendar (`calendarId`) for a create and an edit, the
    /// event's calendar (`eventId`) for a delete (which takes it out of what was read).
    @MainActor
    static func sheet(_ op: Sheet, calendarId: String?, eventId: String?, model: EventStoreModel,
                      _ body: () throws -> Void) throws {
        let log = EventFetchLog.shared
        let kind: EventSourceCensus.SourceKind
        if !log.writes {
            kind = .unknown
        } else if op == .delete {
            kind = eventId.map { model.sourceKind(eventId: $0) } ?? .unknown
        } else {
            kind = model.sourceKind(calendarId: calendarId)
        }
        try run(op, kind: kind, log: log, pacer: .shared, body)
    }

    /// `sheet`'s steps with the log and the pacer handed in (the tests' own).
    @MainActor
    static func run(_ op: Sheet, kind: EventSourceCensus.SourceKind, log: EventFetchLog, pacer: EventFetchPacer,
                    _ body: () throws -> Void) throws {
        log.expectLoad(.write)
        try body()
        log.wrote(op.writeOp, kind: kind)
        if op == .create {
            log.sheetSaved()
        }
        pacer.wrote()
    }
}

/// 1.5.1 (§2.1, §3.3): the finger's writes (move, duplicate, delete; the undo's restore is a move or a delete) through the
/// screen's model: `expectLoad(.write)` before each, and only when it returned without throwing, `fingerWrote` (the
/// pacer's `wrote()`, and the kind of the source the toast's `event write` line names). `facts`, `find` and `revision` go
/// straight through. `EventDragController` is not changed: the screen puts this in its `model`.
@MainActor
final class EventWriteWatch: EventDragModel {
    private let inner: any EventDragModel
    private let kindOfCalendar: @MainActor (String?) -> EventSourceCensus.SourceKind
    private let kindOfEvent: @MainActor (String) -> EventSourceCensus.SourceKind
    private let expect: @MainActor () -> Void
    private let report: @MainActor (EventSourceCensus.SourceKind) -> Void

    /// The screen's: the kinds read only while the log writes (TestFlight and review builds).
    convenience init(_ inner: EventStoreModel) {
        self.init(inner: inner,
                  kindOfCalendar: { [weak inner] id in
                      EventFetchLog.shared.writes ? (inner?.sourceKind(calendarId: id) ?? .unknown) : .unknown
                  },
                  kindOfEvent: { [weak inner] id in
                      EventFetchLog.shared.writes ? (inner?.sourceKind(eventId: id) ?? .unknown) : .unknown
                  },
                  expect: { EventFetchLog.shared.expectLoad(.write) },
                  report: { kind in
                      EventFetchPacer.shared.wrote()
                      EventFetchLog.shared.fingerWrote(kind: kind)
                  })
    }

    /// The parts handed in (the tests count them over `EventDragFakeModel`).
    init(inner: any EventDragModel, kindOfCalendar: @escaping @MainActor (String?) -> EventSourceCensus.SourceKind,
         kindOfEvent: @escaping @MainActor (String) -> EventSourceCensus.SourceKind, expect: @escaping @MainActor () -> Void,
         report: @escaping @MainActor (EventSourceCensus.SourceKind) -> Void) {
        self.inner = inner
        self.kindOfCalendar = kindOfCalendar
        self.kindOfEvent = kindOfEvent
        self.expect = expect
        self.report = report
    }

    var revision: Int {
        inner.revision
    }

    func facts(eventId: String) -> EventFacts? {
        inner.facts(eventId: eventId)
    }

    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        expect()
        fingerWrote(calendarId: expected.calendarId) // MUTATION MQ13: reported before the write, so a write that throws reports too
        let id = try inner.move(eventId: eventId, expected: expected, start: start, end: end)
        return id
    }

    func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {
        expect()
        let copy = try inner.duplicate(eventId: eventId)
        fingerWrote(calendarId: copy.written.calendarId)
        return copy
    }

    func find(id: String, near: Date) -> EventFacts? {
        inner.find(id: id, near: near)
    }

    func delete(eventId: String, span: EventSpan) throws {
        let kind = kindOfEvent(eventId) // before the delete: it takes the event out of what was read
        expect()
        try inner.delete(eventId: eventId, span: span)
        fingerWrote(kind: kind)
    }

    private func fingerWrote(calendarId: String?) {
        fingerWrote(kind: kindOfCalendar(calendarId))
    }

    private func fingerWrote(kind: EventSourceCensus.SourceKind) {
        report(kind)
    }
}
