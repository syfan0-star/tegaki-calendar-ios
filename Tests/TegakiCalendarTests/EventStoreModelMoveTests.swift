import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.10, §4.3 E-6, §5.5, §5.8; 0i-24): `EventStoreModel`'s finger's doors in screenshot mode
/// (`screenshot: true`) with the writable demo `--screenshot-event-writes` gives (`DemoEventBook`, passed in: the test host's
/// `ScreenshotMode.current` is nil).
/// - `move`, `duplicate` and `delete` change the book, and both readings show it after the reload: the page's `events` (with
///   `revision` moved on) and the joined window's `events(from:to:allDayOnly:)` (ME4).
/// - A move returns a new id as EventKit does for an event that does not recur (§3.10 7, `DemoEventBook.move`): the id from
///   before finds nothing, so a screen that does not re-key its selection and undo frame fails here as on a device.
/// - Screenshot mode never enters `EventKitService.move` or `duplicate`: the Debug build's count of entries
///   (`writeEntriesForTesting`, which `move` and `duplicate` count themselves) does not move (ME6). The service's `create`,
///   `update` and `delete` keep 1.4.4's bodies and cannot count themselves; the model counts them only on its path outside
///   screenshot mode, so that no screenshot branch calls them is checked by reading the code, not here.
///   `testTheWriteCounterCounts` checks that the count counts at all (a Release test build would make it 0 and every
///   "no write" assertion empty, so it fails there).
/// - Without the book screenshot mode does nothing, as in 1.4.4; outside screenshot mode a book is never used.
@MainActor
final class EventStoreModelMoveTests: XCTestCase {
    private var suiteName = ""
    private var scratch: UserDefaults!
    private let october = YearMonth(year: 2026, month: 10)

    override func setUp() async throws {
        suiteName = "test-\(UUID())"
        scratch = UserDefaults(suiteName: suiteName) ?? .standard
    }

    override func tearDown() async throws {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
    }

    private func day(_ d: Int) -> DayKey {
        DayKey(year: 2026, month: 10, day: d)
    }

    /// A screenshot model of the week of the 7th with the writable demo of October 2026.
    private func writableModel() -> EventStoreModel {
        let model = EventStoreModel(defaults: scratch, screenshot: true, demoBook: DemoEventBook(month: october))
        model.load(kind: .week, focus: day(7), weekStart: .monday)
        return model
    }

    private func event(_ id: String, in events: [LayoutEvent]) -> LayoutEvent? {
        events.first { $0.id == id }
    }

    // MARK: - With the book

    /// The meeting of the 7th (demo-24, 10:00–11:30) moved an hour later: its id is the new one; the book, the page's events
    /// and the window's reading all show it under that id; nothing else moved; the demo itself is untouched; no service
    /// write was entered.
    func testMoveWritesTheBookAndBothReadings() throws {
        let model = writableModel()
        let demo = ScreenshotMode.demoEvents(for: october)
        XCTAssertEqual(model.events, demo, "the book starts as the demo month")
        let writes = EventKitService.writeEntriesForTesting
        let revision = model.revision

        let lifted = try XCTUnwrap(model.facts(eventId: "demo-24"))
        XCTAssertNil(EventMoveRules.canDrag(lifted, calendar: DayKey.deviceCalendar), "a demo meeting is movable")
        let start = lifted.start.addingTimeInterval(3600)
        let end = lifted.end.addingTimeInterval(3600)
        let id = try model.move(eventId: "demo-24", expected: lifted, start: start, end: end)

        XCTAssertEqual(id, "demo-24@\(Int(start.timeIntervalSince1970))", "a new id, as EventKit gives an event that does not recur")
        XCTAssertNil(event("demo-24", in: model.events), "the id from before is gone")
        XCTAssertEqual(event(id, in: model.events)?.start, start)
        XCTAssertEqual(event(id, in: model.events)?.end, end)
        XCTAssertGreaterThan(model.revision, revision, "reloaded: the window reads again")
        let window = model.events(from: day(5), to: day(12))
        XCTAssertEqual(event(id, in: window)?.start, start, "the joined window's reading shows the move")
        XCTAssertEqual(event(id, in: window)?.end, end)
        XCTAssertEqual(model.demoEventBook?.events.first { $0.id == id }?.start, start)
        XCTAssertEqual(model.events.filter { $0.id != id }, demo.filter { $0.id != "demo-24" }, "nothing else moved")
        XCTAssertEqual(model.facts(eventId: id)?.start, start)
        XCTAssertEqual(model.facts(eventId: id)?.calendarItemIdentifier, "demo-24", "the same item")
        XCTAssertNil(model.facts(eventId: "demo-24"), "the id from before reads nothing: the screen must take the id move returns")
        XCTAssertNil(model.find(id: "demo-24", near: start))
        XCTAssertEqual(ScreenshotMode.demoEvents(for: october), demo, "the demo itself is not written")
        XCTAssertEqual(EventKitService.writeEntriesForTesting, writes, "no EventKitService write")
    }

    /// 「複製」 adds a copy with an id of its own at the same time; both readings show it; the copy can be moved and removed.
    func testDuplicateAndDeleteChangeTheBook() throws {
        let model = writableModel()
        let writes = EventKitService.writeEntriesForTesting
        let source = try XCTUnwrap(event("demo-24", in: model.events))

        let copy = try model.duplicate(eventId: "demo-24")
        XCTAssertEqual(copy.id, "demo-24-copy-1")
        XCTAssertEqual(copy.written.layoutId, copy.id)
        XCTAssertEqual(copy.written.start, source.start)
        XCTAssertEqual(copy.written.end, source.end)
        XCTAssertEqual(copy.written.title, source.title)
        XCTAssertEqual(copy.written.calendarId, source.calendarId)
        XCTAssertEqual(model.events.count, 27)
        XCTAssertEqual(event(copy.id, in: model.events)?.start, source.start)
        XCTAssertNotNil(event(copy.id, in: model.events(from: day(5), to: day(12))), "the window shows the copy")
        XCTAssertNotNil(event("demo-24", in: model.events), "the source stays")

        // The copy is selected and moved (§3.5).
        let start = source.start.addingTimeInterval(2 * 3600)
        let end = source.end.addingTimeInterval(2 * 3600)
        let moved = try model.move(eventId: copy.id, expected: copy.written, start: start, end: end)
        XCTAssertEqual(moved, "demo-24-copy-1@\(Int(start.timeIntervalSince1970))", "the copy's new id")
        XCTAssertEqual(event(moved, in: model.events)?.start, start)
        XCTAssertEqual(event("demo-24", in: model.events)?.start, source.start, "the source did not move")

        // Removing it (the menu's 「削除」).
        try model.delete(eventId: moved, span: .thisEvent)
        XCTAssertEqual(model.events.count, 26)
        XCTAssertNil(event(moved, in: model.events))
        XCTAssertNil(event(moved, in: model.events(from: day(5), to: day(12))))
        XCTAssertThrowsError(try model.delete(eventId: moved, span: .thisEvent)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        try model.delete(eventId: "demo-24", span: .futureEvents)
        XCTAssertNil(event("demo-24", in: model.events), "a demo event can be removed")
        XCTAssertEqual(EventKitService.writeEntriesForTesting, writes, "no EventKitService write")
    }

    /// A move against values that are no longer the event's writes nothing (`EventMoveError.changedElsewhere`); a gone event
    /// is `.eventNotFound`; an all-day event is not moved on the time grid; a move with the id from before an earlier move
    /// (the item is still there under its new id, as after another device's move) is `changedElsewhere` and writes nothing.
    func testWhatWasChangedIsNotWritten() throws {
        let model = writableModel()
        let lifted = try XCTUnwrap(model.facts(eventId: "demo-24"))
        var stale = lifted
        stale.start = lifted.start.addingTimeInterval(-15 * 60)
        XCTAssertThrowsError(try model.move(eventId: "demo-24", expected: stale, start: lifted.start.addingTimeInterval(3600),
                                            end: lifted.end.addingTimeInterval(3600))) { error in
            XCTAssertEqual(error as? EventMoveError, .changedElsewhere)
        }
        XCTAssertEqual(model.events, ScreenshotMode.demoEvents(for: october), "nothing written")
        XCTAssertThrowsError(try model.move(eventId: "nowhere", expected: lifted, start: lifted.start, end: lifted.end)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        let deadline = try XCTUnwrap(model.facts(eventId: "demo-23"))
        XCTAssertTrue(deadline.allDay)
        XCTAssertEqual(EventMoveRules.canDrag(deadline, calendar: DayKey.deviceCalendar), .allDay)
        XCTAssertThrowsError(try model.move(eventId: "demo-23", expected: deadline, start: lifted.start, end: lifted.end))
        XCTAssertEqual(model.events, ScreenshotMode.demoEvents(for: october), "nothing written")

        _ = try model.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(3600),
                           end: lifted.end.addingTimeInterval(3600))
        let afterMove = model.events
        XCTAssertThrowsError(try model.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(1800),
                                            end: lifted.end.addingTimeInterval(1800))) { error in
            XCTAssertEqual(error as? EventMoveError, .changedElsewhere, "the id from before the move")
        }
        XCTAssertEqual(model.events, afterMove, "nothing written")
    }

    /// The undo (§3.11): the moved event found again by the id the move returned is what was written, so it goes back (home
    /// again, under its first id); after that the id of the move names nothing, and the event is not what was written.
    func testUndoFindsTheEventAgain() throws {
        let model = writableModel()
        let lifted = try XCTUnwrap(model.facts(eventId: "demo-24"))
        let start = lifted.start.addingTimeInterval(3600)
        let end = lifted.end.addingTimeInterval(3600)
        let id = try model.move(eventId: "demo-24", expected: lifted, start: start, end: end)
        let written = lifted.moving(id: id, start: start, end: end)

        XCTAssertNotEqual(id, "demo-24", "a new id")
        let found = model.find(id: id, near: start)
        XCTAssertEqual(found, written)
        XCTAssertTrue(EventMoveRules.mayRestore(current: found, written: written, kind: .move))
        XCTAssertNil(model.find(id: id, near: lifted.start.addingTimeInterval(3 * 24 * 3600)), "not in the days around")
        XCTAssertNil(model.find(id: "nowhere", near: lifted.start))
        XCTAssertEqual(try model.move(eventId: id, expected: written, start: lifted.start, end: lifted.end), "demo-24",
                       "home again: its first id")
        XCTAssertEqual(model.events, ScreenshotMode.demoEvents(for: october), "back where it was")

        XCTAssertNil(model.find(id: id, near: start), "the id of the move names nothing now")
        XCTAssertFalse(EventMoveRules.mayRestore(current: model.find(id: id, near: start), written: written, kind: .move),
                       "a second undo of the same frame writes nothing")
        let again = try XCTUnwrap(model.find(id: "demo-24", near: lifted.start))
        XCTAssertFalse(EventMoveRules.mayRestore(current: again, written: written, kind: .move), "moved since: not what I wrote")
    }

    // MARK: - Without the book

    /// Screenshot mode without `--screenshot-event-writes` (every photo of 1.4.4): the finger's writes and `delete` do nothing,
    /// the readings are the demo month's, and no service write is entered.
    func testWithoutTheBookScreenshotModeDoesNothing() throws {
        let model = EventStoreModel(defaults: scratch, screenshot: true)
        model.load(kind: .week, focus: day(7), weekStart: .monday)
        XCTAssertNil(model.demoEventBook, "the test host's launch has no --screenshot-event-writes")
        XCTAssertNil(model.demoEventState)
        let demo = ScreenshotMode.demoEvents(for: october)
        XCTAssertEqual(model.events, demo)
        let writes = EventKitService.writeEntriesForTesting

        let lifted = try XCTUnwrap(model.facts(eventId: "demo-24"), "the loaded demo event's facts")
        XCTAssertTrue(lifted.writable)
        let id = try model.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(3600),
                                end: lifted.end.addingTimeInterval(3600))
        XCTAssertEqual(id, "demo-24")
        let copy = try model.duplicate(eventId: "demo-24")
        XCTAssertEqual(copy.id, "demo-24", "no copy: the event itself")
        XCTAssertThrowsError(try model.duplicate(eventId: "nowhere"))
        try model.delete(eventId: "demo-24", span: .thisEvent)
        try model.create(EventDraft(allDay: false, start: lifted.start, end: lifted.end, calendarId: "demo-work"))

        XCTAssertEqual(model.events, demo, "nothing changed")
        XCTAssertEqual(model.events(from: day(5), to: day(12)).first { $0.id == "demo-24" }?.start, lifted.start)
        XCTAssertEqual(model.find(id: "demo-24", near: lifted.start), lifted)
        XCTAssertEqual(EventKitService.writeEntriesForTesting, writes, "no EventKitService write")
    }

    /// The count ME6 reads counts (§5.8 ME6): one entry moves it by one. In a Release test build `writeEntriesForTesting` is
    /// always 0, so every "no EventKitService write" assertion here would pass without testing anything: this test fails
    /// there instead (CI builds the tests in Debug).
    func testTheWriteCounterCounts() {
        #if DEBUG
        let before = EventKitService.writeEntriesForTesting
        EventKitService.noteWriteEntry()
        XCTAssertEqual(EventKitService.writeEntriesForTesting, before + 1, "one entry, one count")
        #else
        XCTFail("ME6 needs a Debug test build: writeEntriesForTesting is 0 in Release")
        #endif
    }

    /// Outside screenshot mode a book passed in is ignored (E-6: the demo is screenshot mode's only).
    func testABookIsScreenshotModesOnly() {
        let model = EventStoreModel(defaults: scratch, screenshot: false, demoBook: DemoEventBook(month: october))
        XCTAssertNil(model.demoEventBook)
        XCTAssertNil(model.demoEventState)
        let shown = EventStoreModel(defaults: scratch, screenshot: true, demoBook: DemoEventBook(month: october))
        XCTAssertEqual(shown.demoEventState, DemoEventBook(month: october).stateText, "events.state reads the book")
    }
}
