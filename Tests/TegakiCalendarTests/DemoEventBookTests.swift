import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §4.2 K-10, §5.5, §5.6; 0i-24): screenshot mode's writable demo (`DemoEventBook`) and its
/// two launch arguments.
/// - The book starts as the demo month, byte for byte (`ScreenshotMode.demoEvents(for:)`), and writing it never changes the
///   demo itself; without `--screenshot-event-writes` and `--screenshot-drag` there is no book and the `Config` of every
///   earlier argument is the same value as before.
/// - A copy's id is the source's with "-copy-<n>", never with "|" or "~" (K-10).
/// - `events.state`'s text (`stateText`), the window's reading, the facts of a demo event.
final class DemoEventBookTests: XCTestCase {
    private let october = YearMonth(year: 2026, month: 10)
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", "week"]

    private func day(_ d: Int) -> DayKey {
        DayKey(year: 2026, month: 10, day: d)
    }

    // MARK: - The launch

    func testTheBookStartsAsTheDemoMonth() {
        let demo = ScreenshotMode.demoEvents(for: october)
        let book = DemoEventBook(month: october)
        XCTAssertEqual(book.events, demo, "the demo month, in its order")
        XCTAssertEqual(book.copies, 0)
        XCTAssertEqual(book.calendar, DayKey.deviceCalendar)
        XCTAssertEqual(DemoEventBook(events: demo), book)
    }

    /// The book is the launch's only with one of the two new arguments; the Config of the earlier arguments is the same
    /// value as before (1.2.3's tests build it with `Config(page:month:today:focus:sheet:)`).
    func testTheLaunchArguments() throws {
        let plain = try XCTUnwrap(ScreenshotMode.parse(base))
        XCTAssertEqual(plain, ScreenshotMode.Config(page: .week, month: october, today: ScreenshotMode.todayInstant(for: october),
                                                    focus: ScreenshotMode.focusDay(for: october), sheet: nil),
                       "without the new arguments: the same Config as before")
        XCTAssertFalse(plain.eventWrites)
        XCTAssertNil(plain.drag)
        XCTAssertFalse(plain.usesDemoEventBook)
        XCTAssertNil(DemoEventBook.atLaunch(plain), "no book: screenshot mode is 1.4.4's")
        XCTAssertNil(DemoEventBook.atLaunch(nil), "normal use")
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-event-writes"]), "never without --screenshot-mode")

        let writes = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-event-writes"]))
        XCTAssertTrue(writes.eventWrites)
        XCTAssertNil(writes.drag)
        XCTAssertEqual(DemoEventBook.atLaunch(writes)?.events, ScreenshotMode.demoEvents(for: october))
        var expected = plain
        expected.eventWrites = true
        XCTAssertEqual(writes, expected, "nothing else changes")

        for shot in ScreenshotMode.DragShot.allCases {
            let config = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-drag", shot.rawValue]))
            XCTAssertEqual(config.drag, shot)
            XCTAssertFalse(config.eventWrites)
            XCTAssertTrue(config.usesDemoEventBook, "\(shot): its state writes the demo")
            XCTAssertNotNil(DemoEventBook.atLaunch(config))
            XCTAssertEqual(config.page, .week, "the page stays --screenshot-page's")
            var same = plain
            same.drag = shot
            XCTAssertEqual(config, same)
        }
        XCTAssertEqual(ScreenshotMode.DragShot.allCases.map(\.rawValue),
                       ["lifted", "selected", "undo", "create", "create-here", "day-lifted", "month-menu"])
        XCTAssertEqual(ScreenshotMode.DragShot.allCases.map(\.page), [.week, .week, .week, .week, .week, .day, .month])
        XCTAssertNil(try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-drag", "dragging"])).drag, "an unknown value")
        XCTAssertNil(try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-drag"])).drag, "no value")
        XCTAssertNil(DemoEventBook.atLaunch(try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-drag", "dragging"]))))
        XCTAssertEqual(ScreenshotMode.Sheet.allCases.count, 11, "no new sheet")
    }

    // MARK: - Writing

    /// Copies' ids (K-10): "demo-7-copy-1", then "-copy-2"; a copy of a copy has its own number; none has "|" or "~".
    func testCopyIds() throws {
        var book = DemoEventBook(month: october)
        let first = try book.duplicate(eventId: "demo-7")
        let second = try book.duplicate(eventId: "demo-7")
        let third = try book.duplicate(eventId: first.id)
        XCTAssertEqual(first.id, "demo-7-copy-1")
        XCTAssertEqual(second.id, "demo-7-copy-2")
        XCTAssertEqual(third.id, "demo-7-copy-1-copy-3")
        XCTAssertEqual(DemoEventBook.copyId(of: "demo-24", number: 4), "demo-24-copy-4")
        XCTAssertEqual(book.copies, 3)
        let ids = book.events.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "every id once")
        for id in ids {
            XCTAssertFalse(id.contains("|") || id.contains("~"), "K-10: \(id)")
        }
        XCTAssertEqual(Array(ids.suffix(3)), [first.id, second.id, third.id], "copies come last")
        let source = try XCTUnwrap(book.events.first { $0.id == "demo-7" })
        let copy = try XCTUnwrap(book.events.first { $0.id == first.id })
        XCTAssertEqual(copy.start, source.start)
        XCTAssertEqual(copy.end, source.end)
        XCTAssertEqual(copy.title, source.title)
        XCTAssertEqual(copy.allDay, source.allDay, "an all-day copy on the same days")
        XCTAssertEqual(copy.calendarId, source.calendarId)
        XCTAssertEqual(first.written, DemoEventBook.facts(of: copy))
        XCTAssertThrowsError(try book.duplicate(eventId: "nowhere")) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
    }

    /// Writing the book never changes the demo: the demo month and a new book are what they were.
    func testTheDemoItselfDoesNotChange() throws {
        let demo = ScreenshotMode.demoEvents(for: october)
        var book = DemoEventBook(month: october)
        let lifted = try XCTUnwrap(book.facts(eventId: "demo-24"))
        try book.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(1800), end: lifted.end.addingTimeInterval(1800))
        _ = try book.duplicate(eventId: "demo-24")
        try book.delete(eventId: "demo-10")
        XCTAssertNotEqual(book.events, demo)
        XCTAssertEqual(ScreenshotMode.demoEvents(for: october), demo, "the demo month is the same")
        XCTAssertEqual(DemoEventBook(month: october).events, demo, "a new launch starts from the demo again")
    }

    /// A move changes the start and the end only and keeps the id; the same range writes nothing; a stale expectation, a
    /// range over two days and a gone event throw and change nothing.
    func testMove() throws {
        var book = DemoEventBook(month: october)
        let lifted = try XCTUnwrap(book.facts(eventId: "demo-24"))
        let start = lifted.start.addingTimeInterval(15 * 60)
        let end = lifted.end.addingTimeInterval(15 * 60)
        XCTAssertEqual(try book.move(eventId: "demo-24", expected: lifted, start: start, end: end), "demo-24")
        let moved = try XCTUnwrap(book.events.first { $0.id == "demo-24" })
        let original = try XCTUnwrap(ScreenshotMode.demoEvents(for: october).first { $0.id == "demo-24" })
        XCTAssertEqual(moved, LayoutEvent(id: original.id, title: original.title, allDay: false, start: start, end: end,
                                          colorHex: original.colorHex, calendarId: original.calendarId))
        let after = book
        let written = lifted.moving(id: "demo-24", start: start, end: end)
        XCTAssertEqual(try book.move(eventId: "demo-24", expected: written, start: start, end: end), "demo-24", "the same range")
        XCTAssertEqual(book, after, "nothing written")
        XCTAssertThrowsError(try book.move(eventId: "demo-24", expected: lifted, start: start, end: end)) { error in
            XCTAssertEqual(error as? EventMoveError, .changedElsewhere, "lifted before the move")
        }
        let nextDay = DayKey(start).adding(days: 1).startOfDay()
        XCTAssertThrowsError(try book.move(eventId: "demo-24", expected: written, start: nextDay.addingTimeInterval(-1800),
                                           end: nextDay.addingTimeInterval(1800))) { error in
            XCTAssertEqual(error as? EventWriteError, .invalidRange, "over two days")
        }
        XCTAssertThrowsError(try book.move(eventId: "nowhere", expected: written, start: start, end: end)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        XCTAssertEqual(book, after, "nothing written")
    }

    // MARK: - Reading

    /// The window's reading of the book is screenshot mode's reading of the demo month (EventStoreModelSpanTests' week).
    func testTheWindowsReading() {
        let book = DemoEventBook(month: october)
        let week = book.events(from: day(5), to: day(12))
        XCTAssertEqual(Set(week.map(\.id)), ["demo-2", "demo-3", "demo-11", "demo-12", "demo-13", "demo-23", "demo-24", "demo-25", "demo-26"])
        XCTAssertEqual(week.count, 9)
        XCTAssertEqual(book.events(from: day(4), to: day(5)).map(\.id), ["demo-2"])
        XCTAssertEqual(Set(book.events(from: day(7), to: day(8), allDayOnly: true).map(\.id)), ["demo-23"], "the all-day ones alone")
        XCTAssertEqual(book.events(from: day(29), to: day(31)), [])
    }

    /// The facts of a demo event: its own, writable, alone, not recurring; found by its exact id, and near its days only.
    func testFactsOfADemoEvent() throws {
        let book = DemoEventBook(month: october)
        let meeting = try XCTUnwrap(book.events.first { $0.id == "demo-24" })
        let facts = try XCTUnwrap(book.facts(eventId: "demo-24"))
        XCTAssertEqual(facts, EventFacts(layoutId: "demo-24", calendarItemIdentifier: "demo-24", occurrence: nil, start: meeting.start,
                                         end: meeting.end, allDay: false, writable: true, organizerIsSomeoneElse: false, hasAttendees: false,
                                         recurring: false, title: meeting.title, location: nil, notes: nil, url: nil,
                                         calendarId: meeting.calendarId))
        XCTAssertNil(EventMoveRules.canDrag(facts, calendar: book.calendar))
        XCTAssertEqual(book.facts(eventId: "demo-2")?.layoutId, "demo-2", "an id is matched exactly")
        XCTAssertNil(book.facts(eventId: "demo"), "not a prefix")
        XCTAssertNil(book.facts(eventId: "demo-24 "))
        XCTAssertEqual(book.find(id: "demo-24", near: meeting.start), facts)
        XCTAssertEqual(book.find(id: "demo-24", near: meeting.start.addingTimeInterval(-20 * 3600)), facts, "the day before")
        XCTAssertNil(book.find(id: "demo-24", near: meeting.start.addingTimeInterval(-3 * 24 * 3600)), "three days before")
    }

    /// `events.state` (§5.6): the count, then every event's id and times on the book's calendar, in the book's order.
    func testStateText() {
        var tokyo = Calendar(identifier: .gregorian)
        tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        let seventh = DayKey(year: 2026, month: 10, day: 7).startOfDay(in: tokyo)
        let events = [
            LayoutEvent(id: "demo-24", title: "会議", allDay: false, start: seventh.addingTimeInterval(11 * 3600),
                        end: seventh.addingTimeInterval(12.5 * 3600), colorHex: "#4285f4", calendarId: "demo-work"),
            LayoutEvent(id: "demo-23", title: "締切", allDay: true, start: seventh, end: seventh.addingTimeInterval(24 * 3600),
                        colorHex: "#e67c73", calendarId: "demo-personal"),
        ]
        XCTAssertEqual(DemoEventBook.stateText(events, calendar: tokyo),
                       "count=2;demo-24 2026-10-07T11:00/2026-10-07T12:30;demo-23 2026-10-07T00:00/2026-10-08T00:00")
        XCTAssertEqual(DemoEventBook(events: events, calendar: tokyo).stateText, DemoEventBook.stateText(events, calendar: tokyo))
        XCTAssertEqual(DemoEventBook.stateText([], calendar: tokyo), "count=0")
        let state = DemoEventBook(month: october).stateText
        XCTAssertTrue(state.hasPrefix("count=26;demo-1 "), state)
        XCTAssertTrue(state.allSatisfy(\.isASCII), "ASCII only")
    }
}
