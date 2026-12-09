import Combine
import EventKit
import Foundation
import Layout
import UIKit

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.5, §3.6; 0k-11 … 0k-14): the calendars' lines of the time log (`SyncTimeLog`, its
/// events room) and their InkTrace marks, so the person's two devices can tell when iOS was asked, when the events came
/// and what this app wrote itself. TestFlight and review builds only, and only live (never in screenshot mode or under
/// XCTest): otherwise no observer, no subscription, no line and no mark (an App Store build makes none of it).
///
/// - Counts and relative seconds only (`SyncTimeLog.swift:8-9`): never an event's or a calendar's id or title, a source's
///   title (a Google source's is the mail address), an address or a date. The sources are numbered (`src#i`).
/// - The lines: `events changed fg|bg +R refresh +A active +W write [n=K] [after <trigger>]` for every
///   `.EKEventStoreChanged`, in the foreground and behind (its own observer; `EventRefresh`'s watcher writes its own
///   `events changed +Ns` on ☁'s way), the ones within a second of the one before folded into one line (`n=K`);
///   `events load <tag> n=N +a -r` when the model's `revision` moves within 3 s of a tag (`expectLoad`), `page` for
///   `+a -r` when the page changed; `src …`, `ext google k/n` (`EventSourceCensus`) and `cals …` (`health`) after the
///   launch and every return, at the first tagged reload (not a write's), when they changed; `event write <op>
///   kind=<kind>`; `tap …`, `now …` (☁ and 「今すぐ同期」); `phase active|inactive|background|foreground` and
///   `bg budget=…`; the pacer's `events refresh <trigger>` and `events skip <trigger> noread|recent`.
/// - The marks (InkTrace): `PA` on `didBecomeActive`; `EC` (the create sheet opened), `ECs` (saved and written), `ECx`
///   (closed without saving: once per sheet, only after its `EC`); the finger's toasts `ETm` `ETr` `ETx` `ETd` `ETu`
///   (written) and `ETe` `ETc` `ETv` `ETf` (refused, failed: a mark and no line).
/// - It only writes: it never asks iOS and never reads the events again.
@MainActor
final class EventFetchLog {
    /// The app's.
    static let shared = EventFetchLog(live: EventFetchPacer.isLive, enabled: { SyncTimeLog.isEnabled }, clock: Date.init)

    /// What made the next reload (`expectLoad`).
    enum LoadTrigger: String, CaseIterable, Sendable {
        case active, changed, refresh, write
    }

    /// The app's own writes.
    enum WriteOp: String, CaseIterable, Sendable {
        case create, edit, move, resize, duplicate, delete, undo
    }

    /// Why the pacer did not ask.
    enum SkipReason: String, Sendable {
        case noread, recent
    }

    /// How long a tag waits for its reload.
    static let tagLimit: TimeInterval = 3
    /// `.EKEventStoreChanged` within this of the one before goes into its line.
    static let foldLimit: TimeInterval = 1

    private let live: Bool
    private let enabled: () -> Bool
    private let clock: () -> Date
    private let budget: @MainActor () -> TimeInterval?
    private let census: @MainActor (EventStoreModel) -> [String]

    private var started = false
    private var observers: [NSObjectProtocol] = []
    private var revisionWatch: AnyCancellable?
    private var tag: (trigger: LoadTrigger, at: Date)?
    private var previousIds: Set<String>?
    private var previousPage: PageKey?
    /// The census and the calendars' health wait for the first tagged reload after the launch or a return.
    private var censusDue = true
    /// The sources' and the calendars' lines last written, by their head (`lineKey`): a line the same as before is not
    /// written again.
    private var lastLines: [String: String] = [:]
    private var inBackground = false
    private(set) var lastAskAt: Date?
    private(set) var lastAskTrigger: EventFetchTrigger?
    private(set) var lastActiveAt: Date?
    private(set) var lastWriteAt: Date?
    private var fingerKind: EventSourceCensus.SourceKind?
    private var changedRun: ChangedRun?

    /// The `events changed` line now being folded into.
    private struct ChangedRun {
        var number: Int
        var last: Date
        var count: Int
        var background: Bool
        var sinceAsk: TimeInterval?
        var sinceActive: TimeInterval?
        var sinceWrite: TimeInterval?
        var after: EventFetchTrigger?
    }

    private struct PageKey: Equatable {
        var kind: PageKind?
        var focus: DayKey?
        var weekStart: WeekStart
    }

    /// `live` is `EventFetchPacer.isLive`, `enabled` the time log's switch (read each time). `budget` is
    /// `backgroundTimeRemaining` and `census` the sources' lines of the model (`EventSourceCensus`); the tests hand their
    /// own (the XCTest host's store is not read).
    init(live: Bool, enabled: @escaping () -> Bool, clock: @escaping () -> Date,
         budget: @escaping @MainActor () -> TimeInterval? = { UIApplication.shared.backgroundTimeRemaining },
         census: @escaping @MainActor (EventStoreModel) -> [String] = { EventFetchLog.census($0) }) {
        self.live = live
        self.enabled = enabled
        self.clock = clock
        self.budget = budget
        self.census = census
    }

    /// Live and the time log on: only then does anything get written.
    var writes: Bool {
        live && enabled()
    }

    /// Once, only while `writes`: `.EKEventStoreChanged` (in the foreground and behind) and the four of `UIApplication`
    /// (`didBecomeActive`, `willResignActive`, `didEnterBackground`, `willEnterForeground`) of `center`.
    func start(center: NotificationCenter = .default) {
        guard !started else { return } // MUTATION MJ5: the observers even while the log is off
        started = true
        censusDue = true
        observers.append(center.addObserver(forName: .EKEventStoreChanged, object: nil, queue: nil) { [weak self] _ in
            let log = self
            EventFetchLog.onMain { log?.storeChanged() }
        })
        observers.append(center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let log = self
            EventFetchLog.onMain { log?.becameActive() }
        })
        observers.append(center.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let log = self
            EventFetchLog.onMain { log?.resignedActive() }
        })
        observers.append(center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil) { [weak self] _ in
            let log = self
            EventFetchLog.onMain { log?.enteredBackground() }
        })
        observers.append(center.addObserver(forName: UIApplication.willEnterForegroundNotification, object: nil, queue: nil) { [weak self] _ in
            let log = self
            EventFetchLog.onMain { log?.enteringForeground() }
        })
    }

    /// The screen's model (from its `appear`): its `revision` is heard (a second call replaces the subscription: the
    /// screen was made again). Nothing while not `writes`.
    func attach(_ model: EventStoreModel) {
        guard writes else { return }
        previousIds = nil
        previousPage = nil
        revisionWatch = model.$revision.dropFirst().sink { [weak self, weak model] _ in
            guard let self, let model else { return }
            self.revisionMoved(model)
        }
    }

    /// The next reload's tag, for `tagLimit` seconds (the return's reload, a change heard, ☁'s refresh, a write).
    func expectLoad(_ trigger: LoadTrigger) {
        guard writes else { return }
        tag = (trigger, clock())
    }

    /// ☁'s outcome (§3.1).
    func tap(_ action: SyncTapAction, status: SyncStatus, running: Bool) {
        guard writes, action != .showStatus else { return } // MUTATION MJ1: no line for the status outcome
        SyncTimeLog.note(Self.tapLine(action, status: status, running: running))
    }

    /// 「今すぐ同期」 while the ink cannot sync: `now events localOnly|mismatch|syncing`.
    func nowOnly(_ status: SyncStatus) {
        guard writes else { return }
        SyncTimeLog.note(Self.nowLine(status))
    }

    /// 「今すぐ同期」 that syncs the ink too: `now sync`.
    func nowSync() {
        guard writes else { return }
        SyncTimeLog.note("now sync")
    }

    /// The pacer asked (or ☁ and 「今すぐ同期」 will, `line` false: `EventRefresh.run` writes their `events refresh`).
    func asked(_ trigger: EventFetchTrigger, line: Bool) {
        lastAskAt = clock()
        lastAskTrigger = trigger
        guard line, writes else { return }
        SyncTimeLog.noteEvent("events refresh \(trigger.rawValue)")
    }

    /// The pacer did not ask.
    func skipped(_ trigger: EventFetchTrigger, reason: SkipReason) {
        guard writes else { return }
        SyncTimeLog.noteEvent("events skip \(trigger.rawValue) \(reason.rawValue)")
    }

    /// The app's own write came back.
    func wrote(_ op: WriteOp, kind: EventSourceCensus.SourceKind) {
        lastWriteAt = clock()
        guard writes else { return }
        SyncTimeLog.noteEvent(Self.writeLine(op, kind: kind))
    }

    /// `EventWriteWatch`: the kind of the source the finger last wrote (the toast's line names it).
    func fingerWrote(kind: EventSourceCensus.SourceKind) {
        fingerKind = kind
    }

    /// The finger's toast (it comes only after a write came back, or for a refusal or a failure): its mark, and for a
    /// write its `event write` line with the kind `fingerWrote` kept (`unknown` without one).
    func fingerToast(_ notice: EventDragNotice) {
        guard writes else { return }
        InkTrace.note(Self.mark(for: notice))
        guard let op = Self.writeOp(for: notice) else { return }
        let kind = fingerKind ?? .unknown
        fingerKind = nil
        wrote(op, kind: kind)
    }

    /// The create sheet opened (「＋予定」, the long press, 「ここに予定を作る」): `EC` (the screen's `openCreate`).
    static func sheetOpened(_ mode: EventEditorMode) {
        shared.openedSheet(mode)
    }

    /// The sheet closed without saving: `ECx` once for a create sheet after its `EC` (the 「キャンセル」 button hands its
    /// mode; the sheet's `onDismiss` hands nil, and a sheet saved or already marked writes nothing).
    static func sheetClosed(_ mode: EventEditorMode?) {
        shared.closedSheet(mode)
    }

    /// `sheetOpened` on this log.
    func openedSheet(_ mode: EventEditorMode) {
        guard writes, mode == .create else { return }
        InkTrace.note("EC")
    }

    /// `sheetClosed` on this log.
    func closedSheet(_ mode: EventEditorMode?) {
        guard writes else { return }
        if let mode, mode != .create { return }
        guard Self.createSheetOpen() else { return }
        // MUTATION MJ11: the mark of a create sheet closed unsaved is not written
    }

    /// The create sheet saved and its write came back: `ECs` (`EventWrites`).
    func sheetSaved() {
        guard writes else { return }
        InkTrace.note("ECs")
    }

    /// The calendars' health (§3.5 13): `cals …` when it changed. The values only go to `health(…)`.
    func calendarHealth(_ model: EventStoreModel) {
        guard writes else { return }
        noteIfChanged(Self.health(calendarIds: model.calendars.map(\.calendarIdentifier),
                                  writableIds: Set(model.writableCalendarOptions.map(\.id)),
                                  hidden: Array(model.hiddenCalendarIds), storedDefault: AppSettings.defaultCalendarId))
    }

    /// The sources' lines (§3.5 5, the range's (5)): read from the store only when the model read calendars (with the
    /// permission, outside screenshot mode); the source titles and the external ids go no further than
    /// `EventSourceCensus`'s pure functions.
    static func census(_ model: EventStoreModel) -> [String] {
        guard model.status.canRead, !model.calendars.isEmpty, !ScreenshotMode.isActive else { return [] }
        let service = model.service
        return EventSourceCensus.lines(EventSourceCensus.samples(store: service.store),
                                       external: EventSourceCensus.googleExternal(
                                           events: model.events.compactMap { service.event(withLayoutId: $0.id) }))
    }

    // MARK: - The notifications

    func storeChanged() {
        guard writes else { return }
        let now = clock()
        tag = (.changed, now)
        if var run = changedRun {
            let since = now.timeIntervalSince(run.last)
            if false, since >= 0, since <= Self.foldLimit { // MUTATION MJ2: changes within a second are not folded
                run.count += 1
                run.last = now
                changedRun = run
                SyncTimeLog.replaceEvent(run.number, with: Self.changedLine(run))
                return
            }
        }
        var run = ChangedRun(number: 0, last: now, count: 1, background: false, sinceAsk: age(lastAskAt, now), // MUTATION MJ3: always fg
                             sinceActive: age(lastActiveAt, now), sinceWrite: age(lastWriteAt, now), after: lastAskTrigger)
        guard let number = SyncTimeLog.noteEvent(Self.changedLine(run)) else {
            changedRun = nil
            return
        }
        run.number = number
        changedRun = run
    }

    func becameActive() {
        guard writes else { return }
        lastActiveAt = clock()
        inBackground = false
        censusDue = true
        SyncTimeLog.note("phase active")
        InkTrace.note("PA")
        SyncTimeLog.markReturn()
    }

    func resignedActive() {
        guard writes else { return }
        SyncTimeLog.note("phase inactive")
    }

    func enteredBackground() {
        guard writes else { return }
        inBackground = true
        SyncTimeLog.note("phase background")
        SyncTimeLog.note("bg budget=\(SyncTimeLog.budget(budget()))")
    }

    func enteringForeground() {
        guard writes else { return }
        inBackground = false
        SyncTimeLog.note("phase foreground")
    }

    // MARK: - The reloads

    private func revisionMoved(_ model: EventStoreModel) {
        let ids = Set(model.events.map(\.id))
        let page = PageKey(kind: model.kind, focus: model.focus, weekStart: model.weekStart)
        let previous = previousIds
        let samePage = previous != nil && previousPage == page
        previousIds = ids
        previousPage = page
        guard writes, let tag, clock().timeIntervalSince(tag.at) <= Self.tagLimit else { return }
        self.tag = nil
        SyncTimeLog.noteEvent(Self.loadLine(tag.trigger, count: model.events.count,
                                            added: samePage ? previous.map { ids.subtracting($0).count } : nil,
                                            removed: samePage ? previous.map { $0.subtracting(ids).count } : nil))
        guard censusDue, tag.trigger != .write else { return }
        censusDue = false
        for line in census(model) {
            noteIfChanged(line)
        }
        calendarHealth(model)
    }

    /// One of the sources' or the calendars' lines, unless the line of the same head says the same already.
    private func noteIfChanged(_ line: String) {
        let key = Self.lineKey(line)
        guard lastLines[key] != line else { return }
        lastLines[key] = line
        SyncTimeLog.noteEvent(line)
    }

    private func age(_ since: Date?, _ now: Date) -> TimeInterval? {
        since.map { now.timeIntervalSince($0) }
    }

    /// Whether the last of the create sheet's marks in InkTrace is its `EC` (opened, neither saved nor closed yet).
    private static func createSheetOpen() -> Bool {
        for entry in InkTrace.entries.reversed() {
            let token = entry.prefix { $0 != "@" }
            if token == "EC" { return true }
            if token == "ECs" || token == "ECx" { return false }
        }
        return false
    }

    // MARK: - The lines (pure)

    /// What a line of the sources or the calendars is about: up to its first `=` (`src icloud`, `src#0 caldav sub`,
    /// `cals visible`), else its first two words (`ext google`).
    nonisolated static func lineKey(_ line: String) -> String {
        if let equals = line.firstIndex(of: "=") {
            return String(line[..<equals])
        }
        return line.split(separator: " ").prefix(2).joined(separator: " ")
    }

    /// §3.1's table: `tap sync`, `tap ignore running`, `tap ignore syncing`, `tap status wait`, `tap settings localOnly`,
    /// `tap settings mismatch`.
    nonisolated static func tapLine(_ action: SyncTapAction, status: SyncStatus, running: Bool) -> String {
        switch action {
        case .syncNow:
            return "tap sync"
        case .ignore:
            return running ? "tap ignore running" : "tap ignore syncing"
        case .showStatus:
            return "tap status wait"
        case .openSettings:
            return status == .accountMismatch ? "tap settings mismatch" : "tap settings localOnly"
        }
    }

    /// 「今すぐ同期」: `now events localOnly|mismatch|syncing` while the ink cannot sync, else `now sync`.
    nonisolated static func nowLine(_ status: SyncStatus) -> String {
        switch status {
        case .localOnly:
            return "now events localOnly"
        case .accountMismatch:
            return "now events mismatch"
        case .syncing:
            return "now events syncing"
        case .synced, .pending, .offline, .error:
            return "now sync"
        }
    }

    /// `events changed fg +3.2s refresh +40.1s active - write n=2 after poll` (`-` for what has not happened).
    nonisolated static func changedLine(background: Bool, sinceAsk: TimeInterval?, sinceActive: TimeInterval?,
                                        sinceWrite: TimeInterval?, count: Int, after: EventFetchTrigger?) -> String {
        func age(_ value: TimeInterval?) -> String {
            value.map { "+" + SyncTimeLog.seconds(max(0, $0)) } ?? "-"
        }
        var line = "events changed \(background ? "bg" : "fg") \(age(sinceAsk)) refresh \(age(sinceActive)) active "
            + "\(age(sinceWrite)) write"
        if count > 1 { line += " n=\(count)" }
        if let after { line += " after \(after.rawValue)" }
        return line
    }

    private static func changedLine(_ run: ChangedRun) -> String {
        changedLine(background: run.background, sinceAsk: run.sinceAsk, sinceActive: run.sinceActive,
                    sinceWrite: run.sinceWrite, count: run.count, after: run.after)
    }

    /// `events load changed n=12 +1 -0`, or `… n=12 page` (`added` / `removed` nil: another page, or the first reload).
    nonisolated static func loadLine(_ trigger: LoadTrigger, count: Int, added: Int?, removed: Int?) -> String {
        let head = "events load \(trigger.rawValue) n=\(count)"
        guard let added, let removed else { return head + " page" }
        return head + " +\(removed) -\(added)" // MUTATION MJ4: added and removed swapped
    }

    /// `event write move kind=icloud`.
    nonisolated static func writeLine(_ op: WriteOp, kind: EventSourceCensus.SourceKind) -> String {
        "event write \(op.rawValue) kind=\(kind.rawValue)"
    }

    /// `cals visible=N writable=M hidden=H hiddenStale=S defaultFallback=yes|no` (§3.5 13): N the calendars the device
    /// has (every event calendar EventKit gives), M those that take new events, H the hidden ids kept, S those of them that
    /// match no calendar now (a Google account turned off and on gives its calendars new ids), and whether the kept default
    /// calendar is no longer one that takes new events (new events then go to iOS's default or the first one). Counts only.
    nonisolated static func health(calendarIds: [String], writableIds: Set<String>, hidden: [String],
                                   storedDefault: String?) -> String {
        let all = Set(calendarIds)
        let stale = 0 // MUTATION MJ10: the stale hidden ids are not counted
        let fallback = storedDefault.map { !writableIds.contains($0) } ?? false
        return "cals visible=\(all.count) writable=\(writableIds.intersection(all).count) hidden=\(Set(hidden).count) "
            + "hiddenStale=\(stale) defaultFallback=\(fallback ? "yes" : "no")"
    }

    /// The finger's toast → its mark: written `ETm` (moved), `ETr` (resized), `ETx` (duplicated), `ETd` (deleted), `ETu`
    /// (undone); refused `ETe` (changed elsewhere), `ETc` (cannot be changed), `ETv` (use the editor); `ETf` (failed).
    nonisolated static func mark(for notice: EventDragNotice) -> String {
        switch notice {
        case .moved: return "ETm"
        case .resized: return "ETr"
        case .duplicated: return "ETx"
        case .deleted: return "ETd"
        case .undone: return "ETu"
        case .changedElsewhere: return "ETe"
        case .cannotMove: return "ETc"
        case .useEditor: return "ETv"
        case .failed: return "ETf"
        }
    }

    /// The write a toast tells of (nil for a refusal or a failure).
    nonisolated static func writeOp(for notice: EventDragNotice) -> WriteOp? {
        switch notice {
        case .moved: return .move
        case .resized: return .resize
        case .duplicated: return .duplicate
        case .deleted: return .delete
        case .undone: return .undo
        case .changedElsewhere, .cannotMove, .useEditor, .failed: return nil
        }
    }

    /// `.EKEventStoreChanged` may come on any thread: on the main actor at once when it is the main thread.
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
