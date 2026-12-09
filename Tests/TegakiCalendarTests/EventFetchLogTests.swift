import EventKit
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.1, §3.2, §3.5, §3.6, §5.4 EventFetchLogTests; 0k-11 … 0k-14): the calendars' lines of
/// the time log and their InkTrace marks. Each log is the test's own, made `live: true` (the XCTest host is not live) with
/// a `SyncClockStandIn` for its clock, its own `backgroundTimeRemaining` and its own census (the host's store is never
/// read); its lines are the time log's, emptied and enabled in `setUp` and emptied in `tearDown`. The reloads are a
/// screenshot model's over the writable demo of October 2026 (`DemoEventBook`), whose `revision` moves as the app's does.
/// InkTrace is the process's: each test reads the marks after its own sentinel.
@MainActor
final class EventFetchLogTests: XCTestCase {
    private var clock: SyncClockStandIn!
    private var center: CountingNotificationCenter!
    private var suiteName = ""
    private var scratch: UserDefaults!

    override func setUp() async throws {
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        EventRefresh.nextTrigger = nil
        clock = SyncClockStandIn(now: EngineRig.start)
        center = CountingNotificationCenter()
        suiteName = "EventFetchLogTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName) ?? .standard
    }

    override func tearDown() async throws {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        SyncTimeLog.resetForTests()
        EventRefresh.nextTrigger = nil
    }

    private func makeLog(live: Bool = true, budget: @escaping @MainActor () -> TimeInterval? = { 29.94 },
                         census: @escaping @MainActor (EventStoreModel) -> [String] = { _ in [] }) -> EventFetchLog {
        let clock = self.clock!
        return EventFetchLog(live: live, enabled: { SyncTimeLog.isEnabled },
                             clock: { [weak clock] in clock?.now ?? EngineRig.start }, budget: budget, census: census)
    }

    /// The week of the 7th over the writable demo of October 2026 (screenshot mode, no EventKit).
    private func demoModel() -> EventStoreModel {
        let model = EventStoreModel(defaults: scratch, screenshot: true,
                                    demoBook: DemoEventBook(month: YearMonth(year: 2026, month: 10)))
        model.load(kind: .week, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday)
        return model
    }

    private var lines: [String] {
        SyncTimeLog.text.split(separator: "\n").map(String.init)
    }

    /// The lines without their time (`[12.3] ` or `[1.0..2.0] `).
    private var tokens: [String] {
        lines.map { line in
            guard let close = line.firstIndex(of: "]") else { return line }
            return String(line[line.index(after: close)...].drop { $0 == " " })
        }
    }

    /// A sentinel of the test's own in InkTrace.
    private func sentinel() -> String {
        let token = "Z-sentinel-\(UUID().uuidString)"
        InkTrace.note(token)
        return token
    }

    /// The marks after `sentinel`, without their times.
    private func marks(after sentinel: String) -> [String] {
        guard let index = InkTrace.entries.lastIndex(where: { $0.hasPrefix(sentinel + "@") }) else { return [] }
        return InkTrace.entries[(index + 1)...].map { String($0.prefix { $0 != "@" }) }
    }

    // MARK: - ☁ and 「今すぐ同期」

    /// §3.1's table: the six lines, through the pure `tapLine` and through a live log (MJ1).
    func testTapLinesForEveryOutcome() {
        let rows: [(SyncTapAction, SyncStatus, Bool, String)] = [
            (.syncNow, .synced, false, "tap sync"),
            (.ignore, .synced, true, "tap ignore running"),
            (.ignore, .syncing, false, "tap ignore syncing"),
            (.showStatus, .pending, false, "tap status wait"),
            (.openSettings, .localOnly(.noAccount), false, "tap settings localOnly"),
            (.openSettings, .accountMismatch, false, "tap settings mismatch"),
        ]
        let log = makeLog()
        for (action, status, running, line) in rows {
            XCTAssertEqual(EventFetchLog.tapLine(action, status: status, running: running), line)
            log.tap(action, status: status, running: running)
        }
        XCTAssertEqual(tokens, rows.map(\.3))
        XCTAssertEqual(EventFetchLog.tapLine(.openSettings, status: .localOnly(.restricted), running: false),
                       "tap settings localOnly")
        XCTAssertEqual(EventFetchLog.tapLine(.ignore, status: .syncing, running: true), "tap ignore running")
    }

    /// 「今すぐ同期」: `now events localOnly|mismatch|syncing` while the ink cannot sync, `now sync` otherwise.
    func testNowLines() {
        let expected: [(SyncStatus, String)] = [
            (.localOnly(.noAccount), "now events localOnly"),
            (.localOnly(.notAuthenticated), "now events localOnly"),
            (.accountMismatch, "now events mismatch"),
            (.syncing, "now events syncing"),
            (.synced, "now sync"),
            (.pending, "now sync"),
            (.offline, "now sync"),
            (.error(.quota), "now sync"),
        ]
        for (status, line) in expected {
            XCTAssertEqual(EventFetchLog.nowLine(status), line, "\(status)")
        }
        let log = makeLog()
        log.nowOnly(.accountMismatch)
        log.nowOnly(.syncing)
        log.nowSync()
        XCTAssertEqual(tokens, ["now events mismatch", "now events syncing", "now sync"])
    }

    // MARK: - The changes and the reloads

    /// `events changed fg +R refresh +A active +W write [n=K] [after <trigger>]`: the ages of the last ask, the last
    /// `didBecomeActive` and the last write of its own (`-` before the first), the last ask's trigger, and the changes
    /// within a second of the one before folded into the line (`n=K`), a second apart counted from the last (MJ2).
    func testChangedLineCarriesTheThreeAgesAndFoldsWithinASecond() {
        XCTAssertEqual(EventFetchLog.changedLine(background: false, sinceAsk: 3.24, sinceActive: 40.06, sinceWrite: nil,
                                                 count: 2, after: .poll),
                       "events changed fg +3.2s refresh +40.1s active - write n=2 after poll")
        XCTAssertEqual(EventFetchLog.changedLine(background: true, sinceAsk: nil, sinceActive: nil, sinceWrite: nil, count: 1,
                                                 after: nil),
                       "events changed bg - refresh - active - write")

        let log = makeLog()
        log.storeChanged() // nothing yet
        clock.now += 10
        log.becameActive()
        clock.now += 5
        log.asked(.follow5, line: false)
        clock.now += 2
        log.wrote(.edit, kind: .icloud)
        clock.now += 1.5
        log.storeChanged()
        clock.now += 0.6
        log.storeChanged() // within a second: the same line
        clock.now += 0.9
        log.storeChanged() // within a second of the one before
        clock.now += 1.2
        log.storeChanged() // a new line
        let changed = tokens.filter { $0.hasPrefix("events changed") }
        XCTAssertEqual(changed, [
            "events changed fg - refresh - active - write",
            "events changed fg +3.5s refresh +8.5s active +1.5s write n=3 after follow5",
            "events changed fg +6.2s refresh +11.2s active +4.2s write after follow5",
        ])
        XCTAssertEqual(tokens.filter { $0.hasPrefix("event write") }, ["event write edit kind=icloud"])
    }

    /// A change heard behind (`didEnterBackground` … `willEnterForeground`) says `bg`, through the log's own observers
    /// (MJ3).
    func testChangedInTheBackgroundSaysBg() {
        let log = makeLog()
        log.start(center: center)
        center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.post(name: .EKEventStoreChanged, object: nil)
        clock.now += 2
        center.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        center.post(name: .EKEventStoreChanged, object: nil)
        clock.now += 2
        center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.post(name: .EKEventStoreChanged, object: nil)
        XCTAssertEqual(tokens.filter { $0.hasPrefix("events changed") }, [
            "events changed bg - refresh - active - write",
            "events changed fg - refresh - active - write",
            "events changed bg - refresh - active - write",
        ])
    }

    /// `events load <tag> n=N +a -r`: only for a reload within 3 s of a tag (used up by it), with the ids added and
    /// removed since the reload before on the same page, `page` for the first one and another page (MJ4).
    func testLoadLineCountsAddedAndRemoved() throws {
        XCTAssertEqual(EventFetchLog.loadLine(.changed, count: 12, added: 1, removed: 0), "events load changed n=12 +1 -0")
        XCTAssertEqual(EventFetchLog.loadLine(.refresh, count: 5, added: nil, removed: nil), "events load refresh n=5 page")

        let log = makeLog()
        let model = demoModel()
        log.attach(model)
        let count = model.events.count
        XCTAssertGreaterThan(count, 0)

        log.expectLoad(.active)
        model.reload() // the first after attach: page
        model.reload() // no tag: no line
        log.expectLoad(.write)
        let copy = try model.duplicate(eventId: "demo-24")
        log.expectLoad(.changed)
        _ = try model.move(eventId: copy.id, expected: copy.written, start: copy.written.start.addingTimeInterval(3600),
                           end: copy.written.end.addingTimeInterval(3600))
        log.expectLoad(.refresh)
        model.load(kind: .week, focus: DayKey(year: 2026, month: 10, day: 14), weekStart: .monday)
        log.expectLoad(.changed)
        clock.now += 3.5
        model.reload() // the tag is older than 3 s
        XCTAssertEqual(tokens.filter { $0.hasPrefix("events load") }, [
            "events load active n=\(count) page",
            "events load write n=\(count + 1) +1 -0",
            "events load changed n=\(count + 1) +1 -1",
            "events load refresh n=\(count + 1) page",
        ])
    }

    /// `event write <op> kind=<kind>` for every operation and kind, and the sheet's way (`EventWrites.run`): a line (and
    /// `ECs` for a create) only for a write that returned; one that throws writes nothing and is thrown again.
    func testWriteLineForEveryKindAndOperation() throws {
        XCTAssertEqual(EventFetchLog.WriteOp.allCases.map(\.rawValue),
                       ["create", "edit", "move", "resize", "duplicate", "delete", "undo"])
        XCTAssertEqual(EventSourceCensus.SourceKind.allCases.map(\.rawValue),
                       ["icloud", "caldav-other", "exchange", "local", "subscribed", "birthdays", "unknown"])
        for op in EventFetchLog.WriteOp.allCases {
            for kind in EventSourceCensus.SourceKind.allCases {
                XCTAssertEqual(EventFetchLog.writeLine(op, kind: kind), "event write \(op.rawValue) kind=\(kind.rawValue)")
            }
        }
        XCTAssertEqual(EventFetchLog.writeLine(.move, kind: .caldavOther), "event write move kind=caldav-other")

        let log = makeLog()
        let pacer = EventFetchPacer(live: false, power: PowerStandIn().state, clock: { EngineRig.start }, sleep: { _ in },
                                    log: log)
        let mark = sentinel()
        try EventWrites.run(.create, kind: .icloud, log: log, pacer: pacer) {}
        try EventWrites.run(.edit, kind: .caldavOther, log: log, pacer: pacer) {}
        XCTAssertThrowsError(try EventWrites.run(.delete, kind: .exchange, log: log, pacer: pacer) {
            throw EventWriteError.readOnlyCalendar
        }) { error in
            XCTAssertEqual(error as? EventWriteError, .readOnlyCalendar)
        }
        try EventWrites.run(.delete, kind: .local, log: log, pacer: pacer) {}
        XCTAssertEqual(tokens, ["event write create kind=icloud", "event write edit kind=caldav-other",
                                "event write delete kind=local"])
        XCTAssertEqual(marks(after: mark), ["ECs"], "ECs for the create only")
        XCTAssertEqual(EventWrites.Sheet.delete.writeOp, .delete)
    }

    // MARK: - The calendars and the sources

    /// A Google account turned off and on gives its calendars new ids: the hidden ids kept and the kept default match
    /// nothing now (MJ10).
    func testCalendarHealthAfterAGoogleToggle() {
        let before = ["icloud-home", "icloud-work", "g-a1", "g-a2", "holidays"]
        XCTAssertEqual(EventFetchLog.health(calendarIds: before, writableIds: ["icloud-home", "icloud-work", "g-a1", "g-a2"],
                                            hidden: ["g-a2", "holidays"], storedDefault: "g-a1"),
                       "cals visible=5 writable=4 hidden=2 hiddenStale=0 defaultFallback=no")
        let after = ["icloud-home", "icloud-work", "g-b1", "g-b2", "holidays"]
        XCTAssertEqual(EventFetchLog.health(calendarIds: after, writableIds: ["icloud-home", "icloud-work", "g-b1", "g-b2"],
                                            hidden: ["g-a1", "g-a2", "holidays"], storedDefault: "g-a1"),
                       "cals visible=5 writable=4 hidden=3 hiddenStale=2 defaultFallback=yes")
        XCTAssertEqual(EventFetchLog.health(calendarIds: [], writableIds: [], hidden: [], storedDefault: nil),
                       "cals visible=0 writable=0 hidden=0 hiddenStale=0 defaultFallback=no", "no default kept: no fallback")
    }

    /// The sources counted from values (MY2, MY3): the kinds (iCloud by its title over CalDAV or MobileMe, Google and
    /// any other CalDAV as `caldav-other`), a source's title reduced to whether it has an `@`, the external ids reduced to
    /// whether they end in `@google.com`, the lines in their order; and through a log, written at the first tagged reload
    /// (not a write's) after the launch and after each return, a line the same as before not again.
    func testGoogleShapedSourceCounts() {
        XCTAssertEqual(EventSourceCensus.kind(type: .calDAV, title: "iCloud"), .icloud)
        XCTAssertEqual(EventSourceCensus.kind(type: .calDAV, title: " icloud "), .icloud)
        XCTAssertEqual(EventSourceCensus.kind(type: .mobileMe, title: "iCloud"), .icloud)
        XCTAssertEqual(EventSourceCensus.kind(type: .calDAV, title: "someone@gmail.com"), .caldavOther)
        XCTAssertEqual(EventSourceCensus.kind(type: .calDAV, title: "Yahoo!"), .caldavOther)
        XCTAssertEqual(EventSourceCensus.kind(type: .mobileMe, title: "Other"), .unknown)
        XCTAssertEqual(EventSourceCensus.kind(type: .exchange, title: "Work"), .exchange)
        XCTAssertEqual(EventSourceCensus.kind(type: .local, title: "On My iPad"), .local)
        XCTAssertEqual(EventSourceCensus.kind(type: .subscribed, title: "Other"), .subscribed)
        XCTAssertEqual(EventSourceCensus.kind(type: .birthdays, title: "Other"), .birthdays)

        let google = EventSourceCensus.sample(type: .calDAV, title: "someone@gmail.com", subscribed: 1, unsubscribed: 2)
        XCTAssertEqual(google, EventSourceCensus.SourceSample(kind: .caldavOther, titleHasAt: true, subscribed: 1,
                                                              unsubscribed: 2))
        let icloud = EventSourceCensus.sample(type: .calDAV, title: "iCloud", subscribed: 0, unsubscribed: 3)
        let local = EventSourceCensus.sample(type: .local, title: "On My iPad", subscribed: 0, unsubscribed: 1)
        let birthdays = EventSourceCensus.sample(type: .birthdays, title: "Birthdays", subscribed: 1, unsubscribed: 0)
        let external = EventSourceCensus.googleExternal(ids: ["abc@google.com", "XYZ@GOOGLE.COM", "ical-uuid", nil,
                                                              "abc@google.com.example"])
        XCTAssertEqual(external.google, 2)
        XCTAssertEqual(external.all, 5)
        let census = EventSourceCensus.lines([icloud, google, local, birthdays], external: external)
        XCTAssertEqual(census, [
            "src icloud=3 caldav-other=3 exchange=0 local=1 subscribed=0 birthdays=1",
            "src caldav=1",
            "src#0 caldav sub=0 unsub=3 at=no icloud=yes",
            "src#1 caldav sub=1 unsub=2 at=yes icloud=no",
            "ext google 2/5",
        ])
        let other = EventSourceCensus.sample(type: .mobileMe, title: "Other", subscribed: 0, unsubscribed: 2)
        XCTAssertEqual(EventSourceCensus.lines([icloud, other], external: (0, 0)).first,
                       "src icloud=3 caldav-other=0 exchange=0 local=0 subscribed=0 birthdays=0 unknown=2")

        var current = census
        let log = makeLog(census: { _ in current })
        let model = demoModel()
        log.attach(model)
        log.expectLoad(.write)
        model.reload() // a write's reload: not yet
        XCTAssertTrue(tokens.filter { $0.hasPrefix("src") || $0.hasPrefix("ext") }.isEmpty)
        log.expectLoad(.active)
        model.reload() // the launch's first tagged reload
        log.expectLoad(.changed)
        model.reload() // not after a return
        log.becameActive()
        current[4] = "ext google 3/5"
        log.expectLoad(.changed)
        model.reload() // after the return: only what changed
        log.becameActive()
        log.expectLoad(.refresh)
        model.reload() // after another return: nothing changed
        XCTAssertEqual(tokens.filter { $0.hasPrefix("src") || $0.hasPrefix("ext") }, census + ["ext google 3/5"])
        XCTAssertEqual(tokens.filter { $0.hasPrefix("cals ") }.count, 1, "the calendars' line once: it did not change")
    }

    /// No line has an `@`, an event's title or an id: a Google source's title (its mail address), the external ids, the
    /// calendars' ids and the events' ids and titles go in, counts come out (MY1).
    func testNoLineCarriesAnAtSignATitleOrAnId() throws {
        let address = "someone@gmail.com"
        let title = "Dinner with Hanako"
        let eventId = "8F3A21C0-7B44-4E2B-9D10-4C2B1F0E9A77@1760150500"
        var made: [String] = []
        made += EventSourceCensus.lines([EventSourceCensus.sample(type: .calDAV, title: address, subscribed: 1,
                                                                  unsubscribed: 1)],
                                        external: EventSourceCensus.googleExternal(ids: ["abc@google.com", eventId]))
        made.append(EventFetchLog.health(calendarIds: [address, eventId], writableIds: [address], hidden: [title, eventId],
                                         storedDefault: address))
        made.append(EventFetchLog.loadLine(.write, count: 3, added: 1, removed: 1))
        made.append(EventFetchLog.changedLine(background: false, sinceAsk: 1, sinceActive: 2, sinceWrite: 3, count: 2,
                                              after: .write))
        made.append(EventFetchLog.writeLine(.duplicate, kind: .caldavOther))

        let log = makeLog()
        let model = demoModel()
        log.attach(model)
        log.expectLoad(.write)
        let lifted = try XCTUnwrap(model.facts(eventId: "demo-24"))
        let moved = try model.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(3600),
                                   end: lifted.end.addingTimeInterval(3600))
        XCTAssertTrue(moved.contains("@"), "the moved event's id has an @")
        log.fingerWrote(kind: .caldavOther)
        log.fingerToast(.moved)
        log.calendarHealth(model)
        log.storeChanged()
        made += lines

        let ids = model.events.map(\.id) + [moved, eventId, address]
        let titles = model.events.map(\.title).filter { !$0.isEmpty } + [title]
        for line in made {
            XCTAssertFalse(line.contains("@"), line)
            for id in ids {
                XCTAssertFalse(line.contains(id), "\(line) has an id")
            }
            for name in titles {
                XCTAssertFalse(line.contains(name), "\(line) has a title")
            }
        }
        XCTAssertTrue(tokens.contains("event write move kind=caldav-other"))
    }

    // MARK: - The phases, the switch and the marks

    /// `phase active|inactive|background|foreground` for the four notifications of `UIApplication`, `bg budget=` with
    /// `backgroundTimeRemaining` (`max` when it is not finite, `?` when unknown); `PA` on `didBecomeActive`; `leave budget`
    /// is never written here (K8).
    func testPhaseLinesAndBackgroundBudget() {
        let log = makeLog(budget: { 29.94 })
        log.start(center: center)
        log.start(center: center)
        XCTAssertEqual(center.observerCounts, [5, 0, 5], "the change and the four phases, once")
        let mark = sentinel()
        center.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        center.post(name: UIApplication.willResignActiveNotification, object: nil)
        center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        center.post(name: UIApplication.willEnterForegroundNotification, object: nil)
        XCTAssertEqual(tokens, ["phase active", "phase inactive", "phase background", "bg budget=29.9s", "phase foreground"])
        XCTAssertEqual(marks(after: mark), ["PA"])

        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        makeLog(budget: { .greatestFiniteMagnitude }).enteredBackground()
        makeLog(budget: { nil }).enteredBackground()
        XCTAssertEqual(tokens, ["phase background", "bg budget=max", "phase background", "bg budget=?"])
        XCTAssertFalse(SyncTimeLog.text.contains("leave budget"))
    }

    /// Not live, or the time log off: no observer, no subscription, no line and no mark (MJ5).
    func testNothingWhileTheLogIsOff() throws {
        XCTAssertFalse(EventFetchLog.shared.writes, "the XCTest host is never live")
        let mark = sentinel()
        let model = demoModel()
        let pacer = EventFetchPacer(live: false, power: PowerStandIn().state, clock: { EngineRig.start }, sleep: { _ in })

        // Not live, the time log on.
        let off = makeLog(live: false)
        XCTAssertFalse(off.writes)
        off.start(center: center)
        XCTAssertEqual(center.observerCounts, [0, 0, 0])
        func everything(_ log: EventFetchLog) throws {
            log.attach(model)
            log.expectLoad(.changed)
            model.reload()
            log.tap(.syncNow, status: .synced, running: false)
            log.nowOnly(.syncing)
            log.nowSync()
            log.asked(.poll, line: true)
            log.skipped(.launch, reason: .noread)
            log.wrote(.create, kind: .icloud)
            log.fingerWrote(kind: .local)
            log.fingerToast(.moved)
            log.fingerToast(.failed(.eventNotFound))
            log.openedSheet(.create)
            log.closedSheet(nil)
            log.openedSheet(.create)
            log.sheetSaved()
            log.calendarHealth(model)
            log.storeChanged()
            log.becameActive()
            log.resignedActive()
            log.enteredBackground()
            log.enteringForeground()
            try EventWrites.run(.create, kind: .icloud, log: log, pacer: pacer) {}
        }
        try everything(off)
        SyncTimeLog.pulled(changed: [], deleted: 0, namesOnly: false, seconds: 1)
        XCTAssertEqual(tokens, ["pull empty x1"], "no line of the log's, and no return line (no return was marked)")
        XCTAssertEqual(marks(after: mark), [])

        // Live, the time log off.
        SyncTimeLog.resetForTests()
        let quiet = makeLog()
        XCTAssertFalse(quiet.writes)
        let other = CountingNotificationCenter()
        quiet.start(center: other)
        XCTAssertEqual(other.observerCounts, [0, 0, 0])
        try everything(quiet)
        SyncTimeLog.enable(true)
        XCTAssertEqual(SyncTimeLog.text, "")
        XCTAssertEqual(marks(after: mark), [])
        EventFetchLog.sheetClosed(nil)
        EventFetchLog.sheetOpened(.create)
        EventFetchLog.shared.fingerToast(.deleted)
        XCTAssertEqual(marks(after: mark), [], "the app's log is not live here")
    }

    /// The sheet's marks (`EC` opened for a create, `ECs` saved, `ECx` closed without saving: once per sheet, only after
    /// its `EC`, from the button or the swipe) and the finger's toasts (`ETm` … `ETf`; a written one's line names the kind
    /// the watch kept, `unknown` without one) (MJ11).
    func testInkMarksForTheSheetAndTheFingerToasts() {
        let log = makeLog()
        log.sheetSaved() // any create sheet another test left open is closed
        let mark = sentinel()
        log.closedSheet(nil) // no sheet open
        log.openedSheet(.edit(eventId: "e", recurring: false)) // not a create
        log.closedSheet(.edit(eventId: "e", recurring: false))
        log.openedSheet(.create)
        log.closedSheet(.create) // 「キャンセル」
        log.closedSheet(nil) // its onDismiss
        log.openedSheet(.create)
        log.sheetSaved()
        log.closedSheet(nil) // closed by the save
        log.openedSheet(.create)
        log.closedSheet(nil) // swiped down
        XCTAssertEqual(marks(after: mark), ["EC", "ECx", "EC", "ECs", "EC", "ECx"])

        let toasts = sentinel()
        log.fingerWrote(kind: .caldavOther)
        log.fingerToast(.moved)
        log.fingerToast(.resized) // nothing kept: unknown
        log.fingerWrote(kind: .icloud)
        log.fingerToast(.duplicated)
        log.fingerWrote(kind: .exchange)
        log.fingerToast(.deleted)
        log.fingerWrote(kind: .local)
        log.fingerToast(.undone)
        log.fingerToast(.changedElsewhere)
        log.fingerToast(.cannotMove)
        log.fingerToast(.useEditor)
        log.fingerToast(.failed(.eventNotFound))
        XCTAssertEqual(marks(after: toasts), ["ETm", "ETr", "ETx", "ETd", "ETu", "ETe", "ETc", "ETv", "ETf"])
        XCTAssertEqual(tokens, [
            "event write move kind=caldav-other",
            "event write resize kind=unknown",
            "event write duplicate kind=icloud",
            "event write delete kind=exchange",
            "event write undo kind=local",
        ], "a refusal and a failure write no line")
    }
}
