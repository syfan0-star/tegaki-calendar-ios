import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §4.2 K-10, §5.5, §5.6; 0i-24): screenshot mode's writable demo (`DemoEventBook`) and its
/// two launch arguments.
/// - The book starts as the demo month, byte for byte (`ScreenshotMode.demoEvents(for:)`), and writing it never changes the
///   demo itself; without `--screenshot-event-writes` there is no book (`--screenshot-drag` alone makes none, 0i-24) and the
///   `Config` of every earlier argument is the same value as before.
/// - A copy's id is the source's item with "-copy-<n>", never with "|" or "~" (K-10).
/// - A moved event's id follows its start as EventKit's does (§3.10 7): "<item>@<whole seconds>" away from home, the bare
///   item at home; a move with an id from before (a screen that did not take the new one) is "changed elsewhere".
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

    /// The book is the launch's only with `--screenshot-event-writes` (§2.1, §3.10, 0i-24): `--screenshot-drag` alone makes
    /// none, so its photos have no `demoEventState` and the gate of the `events.state` element (`eventWrites`) stays closed;
    /// the two together make one. The Config of the earlier arguments is the same value as before (1.2.3's tests build it
    /// with `Config(page:month:today:focus:sheet:)`).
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
            XCTAssertFalse(config.eventWrites, "\(shot): the gate of events.state stays closed")
            XCTAssertFalse(config.usesDemoEventBook, "\(shot): no writable demo for a photo alone")
            XCTAssertNil(DemoEventBook.atLaunch(config))
            XCTAssertEqual(config.page, .week, "the page stays --screenshot-page's")
            var same = plain
            same.drag = shot
            XCTAssertEqual(config, same)
            let both = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-drag", shot.rawValue, "--screenshot-event-writes"]))
            XCTAssertTrue(both.eventWrites)
            XCTAssertEqual(both.drag, shot)
            XCTAssertTrue(both.usesDemoEventBook, "\(shot) with --screenshot-event-writes: the book")
            XCTAssertEqual(DemoEventBook.atLaunch(both)?.events, ScreenshotMode.demoEvents(for: october))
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
        let moved = try book.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(1800),
                                  end: lifted.end.addingTimeInterval(1800))
        _ = try book.duplicate(eventId: moved)
        try book.delete(eventId: "demo-10")
        XCTAssertNotEqual(book.events, demo)
        XCTAssertEqual(ScreenshotMode.demoEvents(for: october), demo, "the demo month is the same")
        XCTAssertEqual(DemoEventBook(month: october).events, demo, "a new launch starts from the demo again")
    }

    /// A move changes the start and the end only, and the id follows the start (§3.10 7); the same range writes nothing; a
    /// stale expectation, the id from before the move, a range over two days and a gone event throw and change nothing.
    func testMove() throws {
        var book = DemoEventBook(month: october)
        let lifted = try XCTUnwrap(book.facts(eventId: "demo-24"))
        let start = lifted.start.addingTimeInterval(15 * 60)
        let end = lifted.end.addingTimeInterval(15 * 60)
        let id = try book.move(eventId: "demo-24", expected: lifted, start: start, end: end)
        XCTAssertEqual(id, "demo-24@\(Int(start.timeIntervalSince1970))", "a new id, as EventKit gives an event that does not recur")
        let moved = try XCTUnwrap(book.events.first { $0.id == id })
        let original = try XCTUnwrap(ScreenshotMode.demoEvents(for: october).first { $0.id == "demo-24" })
        XCTAssertEqual(moved, LayoutEvent(id: id, title: original.title, allDay: false, start: start, end: end,
                                          colorHex: original.colorHex, calendarId: original.calendarId))
        XCTAssertNil(book.facts(eventId: "demo-24"), "the id from before finds nothing")
        XCTAssertEqual(book.facts(eventId: id)?.calendarItemIdentifier, "demo-24", "the same item")
        let after = book
        let written = lifted.moving(id: id, start: start, end: end)
        XCTAssertEqual(try book.move(eventId: id, expected: written, start: start, end: end), id, "the same range")
        XCTAssertEqual(book, after, "nothing written")
        XCTAssertThrowsError(try book.move(eventId: id, expected: lifted, start: start, end: end)) { error in
            XCTAssertEqual(error as? EventMoveError, .changedElsewhere, "lifted before the move")
        }
        XCTAssertThrowsError(try book.move(eventId: "demo-24", expected: lifted, start: lifted.start.addingTimeInterval(3600),
                                           end: lifted.end.addingTimeInterval(3600))) { error in
            XCTAssertEqual(error as? EventMoveError, .changedElsewhere,
                           "the id from before the move: the item is still there under its new id (EventMoveRules.noExactMatchError)")
        }
        let nextDay = DayKey(start).adding(days: 1).startOfDay()
        XCTAssertThrowsError(try book.move(eventId: id, expected: written, start: nextDay.addingTimeInterval(-1800),
                                           end: nextDay.addingTimeInterval(1800))) { error in
            XCTAssertEqual(error as? EventWriteError, .invalidRange, "over two days")
        }
        XCTAssertThrowsError(try book.move(eventId: "nowhere", expected: written, start: start, end: end)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        XCTAssertEqual(book, after, "nothing written")
        try book.delete(eventId: id)
        XCTAssertThrowsError(try book.move(eventId: id, expected: written, start: lifted.start, end: lifted.end)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound, "deleted: the item is gone")
        }
    }

    /// The id follows the start as EventKit's layout id of an event that does not recur does (§3.10 7): away from home
    /// "<item>@<whole seconds>", home again the bare item (the book is the demo again), a new end alone keeps the id; a copy
    /// of a moved event is a copy of its item, at home where it is made.
    func testTheIdFollowsTheStart() throws {
        XCTAssertEqual(DemoEventBook.itemId(of: "demo-24"), "demo-24")
        XCTAssertEqual(DemoEventBook.itemId(of: "demo-24@1791363600"), "demo-24")
        XCTAssertEqual(DemoEventBook.itemId(of: "demo-7-copy-1"), "demo-7-copy-1")
        var book = DemoEventBook(month: october)
        let demo = ScreenshotMode.demoEvents(for: october)
        let lifted = try XCTUnwrap(book.facts(eventId: "demo-24"))
        func seconds(_ date: Date) -> Int { Int(date.timeIntervalSince1970) }

        let later = (lifted.start.addingTimeInterval(3600), lifted.end.addingTimeInterval(3600))
        let away = try book.move(eventId: "demo-24", expected: lifted, start: later.0, end: later.1)
        XCTAssertEqual(away, "demo-24@\(seconds(later.0))")
        let firstWrite = lifted.moving(id: away, start: later.0, end: later.1)
        XCTAssertEqual(book.find(id: away, near: later.0), firstWrite, "found again by the id the move returned")

        let further = (lifted.start.addingTimeInterval(2 * 3600), lifted.end.addingTimeInterval(2 * 3600))
        let farther = try book.move(eventId: away, expected: firstWrite, start: further.0, end: further.1)
        XCTAssertEqual(farther, "demo-24@\(seconds(further.0))")
        XCTAssertNil(book.find(id: away, near: later.0), "the id of the first move names nothing now")

        let secondWrite = lifted.moving(id: farther, start: further.0, end: further.1)
        XCTAssertEqual(try book.move(eventId: farther, expected: secondWrite, start: lifted.start, end: lifted.end), "demo-24",
                       "home again: the bare id")
        XCTAssertEqual(book.events, demo, "the book is the demo again")
        XCTAssertEqual(book.stateText, DemoEventBook(month: october).stateText, "events.state as at the launch")

        let longer = lifted.end.addingTimeInterval(1800)
        XCTAssertEqual(try book.move(eventId: "demo-24", expected: lifted, start: lifted.start, end: longer), "demo-24",
                       "the end alone (the lower handle): the same id")

        let resized = lifted.moving(id: "demo-24", start: lifted.start, end: longer)
        let movedAgain = try book.move(eventId: "demo-24", expected: resized, start: later.0, end: later.1)
        let copy = try book.duplicate(eventId: movedAgain)
        XCTAssertEqual(copy.id, "demo-24-copy-1", "a copy of the item")
        XCTAssertEqual(copy.written.calendarItemIdentifier, "demo-24-copy-1")
        XCTAssertEqual(copy.written.start, later.0)
        let copyAway = try book.move(eventId: copy.id, expected: copy.written, start: further.0, end: further.1)
        XCTAssertEqual(copyAway, "demo-24-copy-1@\(seconds(further.0))")
        XCTAssertEqual(try book.move(eventId: copyAway, expected: copy.written.moving(id: copyAway, start: further.0, end: further.1),
                                     start: later.0, end: later.1), "demo-24-copy-1", "the copy's home is where it was made")
        for event in book.events {
            XCTAssertFalse(event.id.contains("|") || event.id.contains("~"), "K-10: \(event.id)")
        }
        let ids = book.events.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "every id once")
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
