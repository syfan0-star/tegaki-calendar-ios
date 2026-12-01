import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.9–§3.11, §5.5, §5.8): the pure rules of the finger's writes (`EventMoveRules`), on
/// `EventFacts` made here (EventKit's organiser and attendees cannot be set on an `EKEvent` in a test).
/// - `canDrag`: §3.9's nine rows and the order of the answers (ME2: the organiser; ME5: the attendees).
/// - `menu(for:readOnly:)`: invitation and read-only calendar → open only, attendees → open and duplicate, over two days /
///   zero-length / all-day → three, gone → none; the app's read-only state does not change the list.
/// - `mayWrite` (ME7), `mayRestore` (ME3, ME9), `exactMatch` (ME8), and `checkMove`, `idAfterMove`, `searchRanges`, which
///   the service and the demo book share.
final class EventMoveRulesTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    /// 2026-10-<d> h:m:s in Tokyo.
    private func at(_ d: Int, _ h: Int, _ m: Int = 0, _ s: Int = 0) -> Date {
        DayKey(year: 2026, month: 10, day: d).startOfDay(in: tokyo).addingTimeInterval(TimeInterval(h * 3600 + m * 60 + s))
    }

    private func facts(item: String = "item-1", start: Date? = nil, end: Date? = nil, occurrence: Date? = nil,
                       allDay: Bool = false, writable: Bool = true, invited: Bool = false, attendees: Bool = false,
                       title: String = "会議", location: String? = "会議室", notes: String? = "メモ",
                       url: URL? = URL(string: "https://example.com/a"), calendarId: String = "cal-1") -> EventFacts {
        let start = start ?? at(7, 10)
        let end = end ?? at(7, 11)
        return EventFacts(layoutId: "\(item)@\(Int((occurrence ?? start).timeIntervalSince1970))", calendarItemIdentifier: item,
                          occurrence: occurrence, start: start, end: end, allDay: allDay, writable: writable,
                          organizerIsSomeoneElse: invited, hasAttendees: attendees, recurring: occurrence != nil,
                          title: title, location: location, notes: notes, url: url, calendarId: calendarId)
    }

    // MARK: - canDrag (§3.9)

    /// §3.9's table, row by row.
    func testCanDragTable() {
        // 1. A writable calendar, no organiser (made by the person).
        XCTAssertNil(EventMoveRules.canDrag(facts(), calendar: tokyo), "own event: movable")
        // 2. A writable calendar, the organiser is the person, no attendees: the same facts (not someone else's, none).
        XCTAssertNil(EventMoveRules.canDrag(facts(invited: false, attendees: false), calendar: tokyo), "organised by me, alone")
        // 3. Attendees, even when the person organised it (0i-53).
        XCTAssertEqual(EventMoveRules.canDrag(facts(attendees: true), calendar: tokyo), .hasAttendees)
        // 4. An invitation (the organiser is someone else).
        XCTAssertEqual(EventMoveRules.canDrag(facts(invited: true), calendar: tokyo), .invited)
        // 5. A calendar that cannot be changed (subscribed, birthdays).
        XCTAssertEqual(EventMoveRules.canDrag(facts(writable: false), calendar: tokyo), .readOnlyCalendar)
        // 6. All-day.
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 0), end: at(8, 0), allDay: true), calendar: tokyo), .allDay)
        // 7. Over two days, or longer than 24 hours; 23:00–24:00 is one day.
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 23), end: at(8, 1)), calendar: tokyo), .multiDay)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 10), end: at(8, 11)), calendar: tokyo), .multiDay)
        XCTAssertNil(EventMoveRules.canDrag(facts(start: at(7, 23), end: at(8, 0)), calendar: tokyo), "23:00–24:00")
        XCTAssertNil(EventMoveRules.canDrag(facts(start: at(7, 0), end: at(8, 0)), calendar: tokyo), "0:00–24:00 of a 24-hour day")
        // 8. Zero-length (and inverted).
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 10), end: at(7, 10)), calendar: tokyo), .zeroLength)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 10), end: at(7, 9)), calendar: tokyo), .zeroLength)
        // 9. Gone when it was read.
        XCTAssertEqual(EventMoveRules.canDrag(nil, calendar: tokyo), .notFound)
        // A recurring occurrence is movable (the screen asks 「この回だけ」 first).
        XCTAssertNil(EventMoveRules.canDrag(facts(occurrence: at(7, 10)), calendar: tokyo))
    }

    /// The order when several apply: read-only calendar → invitation → attendees → all-day → over two days → zero-length.
    func testCanDragOrder() {
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 0), end: at(9, 0), allDay: true, writable: false, invited: true, attendees: true),
                                              calendar: tokyo), .readOnlyCalendar)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 0), end: at(9, 0), allDay: true, invited: true, attendees: true),
                                              calendar: tokyo), .invited)
        XCTAssertEqual(EventMoveRules.canDrag(facts(invited: true, attendees: true), calendar: tokyo), .invited,
                       "an invitation with attendees is an invitation (its menu is open only)")
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 0), end: at(9, 0), allDay: true, attendees: true), calendar: tokyo),
                       .hasAttendees)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 23), end: at(8, 1), attendees: true), calendar: tokyo), .hasAttendees)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 10), end: at(7, 10), allDay: true), calendar: tokyo), .allDay)
        XCTAssertEqual(EventMoveRules.canDrag(facts(start: at(7, 10), end: at(7, 10), writable: false), calendar: tokyo), .readOnlyCalendar)
    }

    // MARK: - menu (§3.5, §3.8)

    func testMenuTable() {
        let three: [EventMenuItem] = [.open, .duplicate, .delete]
        for readOnly in [false, true] {
            XCTAssertEqual(EventMoveRules.menu(for: nil, readOnly: readOnly), three, "movable")
            XCTAssertEqual(EventMoveRules.menu(for: .invited, readOnly: readOnly), [.open], "an invitation: open only")
            XCTAssertEqual(EventMoveRules.menu(for: .readOnlyCalendar, readOnly: readOnly), [.open], "a calendar that cannot be changed")
            XCTAssertEqual(EventMoveRules.menu(for: .hasAttendees, readOnly: readOnly), [.open, .duplicate], "attendees: open, duplicate")
            XCTAssertEqual(EventMoveRules.menu(for: .multiDay, readOnly: readOnly), three, "over two days: three")
            XCTAssertEqual(EventMoveRules.menu(for: .zeroLength, readOnly: readOnly), three, "zero-length: three")
            XCTAssertEqual(EventMoveRules.menu(for: .allDay, readOnly: readOnly), three, "the band, the month, the year")
            XCTAssertEqual(EventMoveRules.menu(for: .notFound, readOnly: readOnly), [], "gone: nothing")
        }
        // Through canDrag, as the screen asks.
        XCTAssertEqual(EventMoveRules.menu(for: EventMoveRules.canDrag(facts(invited: true), calendar: tokyo), readOnly: false), [.open])
        XCTAssertEqual(EventMoveRules.menu(for: EventMoveRules.canDrag(facts(attendees: true), calendar: tokyo), readOnly: false),
                       [.open, .duplicate])
        XCTAssertEqual(EventMoveRules.menu(for: EventMoveRules.canDrag(facts(start: at(7, 0), end: at(8, 0), allDay: true, invited: true),
                                                                       calendar: tokyo), readOnly: false), [.open],
                       "an all-day invitation: open only (removing it may tell its organiser)")
    }

    // MARK: - mayWrite (§3.10 4)

    func testMayWrite() {
        let lifted = facts()
        XCTAssertTrue(EventMoveRules.mayWrite(current: lifted, expected: lifted), "the same")
        XCTAssertTrue(EventMoveRules.mayWrite(current: facts(start: at(7, 10).addingTimeInterval(0.4)), expected: lifted),
                      "the same second")
        XCTAssertTrue(EventMoveRules.mayWrite(current: facts(title: "別の題名", notes: nil), expected: lifted),
                      "what a move does not write is not compared")
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(start: at(7, 10, 0, 1)), expected: lifted), "the start, 1 s later")
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(start: at(7, 9, 59, 59)), expected: lifted), "the start, 1 s earlier")
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(end: at(7, 11, 15)), expected: lifted), "the end")
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(item: "item-2"), expected: lifted), "another item")
        XCTAssertFalse(EventMoveRules.mayWrite(current: nil, expected: lifted), "gone")

        let occurrence = facts(occurrence: at(7, 10))
        XCTAssertTrue(EventMoveRules.mayWrite(current: occurrence, expected: occurrence))
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(occurrence: at(8, 10)), expected: occurrence), "another occurrence")
        XCTAssertFalse(EventMoveRules.mayWrite(current: facts(occurrence: nil), expected: occurrence), "no longer recurring")
        XCTAssertFalse(EventMoveRules.mayWrite(current: occurrence, expected: lifted), "recurring now")
    }

    // MARK: - mayRestore (§3.11)

    func testMayRestoreMoveAndResize() {
        let written = facts(start: at(7, 11), end: at(7, 12))
        for kind in [EventMoveRules.UndoKind.move, .resize] {
            XCTAssertTrue(EventMoveRules.mayRestore(current: written, written: written, kind: kind), "still what I wrote")
            XCTAssertTrue(EventMoveRules.mayRestore(current: facts(start: at(7, 11), end: at(7, 12), title: "直した題名"), written: written, kind: kind),
                          "a move's undo compares the times only")
            XCTAssertFalse(EventMoveRules.mayRestore(current: facts(start: at(7, 11, 0, 1), end: at(7, 12)), written: written, kind: kind),
                           "the start, 1 s off")
            XCTAssertFalse(EventMoveRules.mayRestore(current: facts(start: at(7, 11), end: at(7, 12, 30)), written: written, kind: kind),
                           "the end changed")
            XCTAssertFalse(EventMoveRules.mayRestore(current: nil, written: written, kind: kind), "gone")
            XCTAssertFalse(EventMoveRules.mayRestore(current: facts(start: at(7, 11), end: at(7, 12), writable: false), written: written, kind: kind),
                           "no longer writable")
        }
    }

    func testMayRestoreDuplicate() {
        let copy = facts(item: "copy-1", start: at(7, 10), end: at(7, 11))
        XCTAssertTrue(EventMoveRules.mayRestore(current: copy, written: copy, kind: .duplicate), "the copy as written")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", title: "書き足した題名"), written: copy, kind: .duplicate),
                       "the same times, another title")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", notes: "書き足したメモ"), written: copy, kind: .duplicate),
                       "the same times, other notes")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", location: nil), written: copy, kind: .duplicate),
                       "another location")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", url: nil), written: copy, kind: .duplicate), "another URL")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", calendarId: "cal-2"), written: copy, kind: .duplicate),
                       "another calendar")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", allDay: true), written: copy, kind: .duplicate), "all-day now")
        XCTAssertFalse(EventMoveRules.mayRestore(current: facts(item: "copy-1", end: at(7, 12)), written: copy, kind: .duplicate),
                       "moved since")
        XCTAssertFalse(EventMoveRules.mayRestore(current: nil, written: copy, kind: .duplicate), "gone")
    }

    // MARK: - exactMatch (§3.10 2, 0i-55)

    /// A daily event has three occurrences in the days around one of them (the day before, the day, the day after): only
    /// the one whose id is exactly the id is taken, never the first of the same item.
    func testExactMatchOfADailyEvent() throws {
        let before = facts(item: "daily", start: at(6, 9), end: at(6, 10), occurrence: at(6, 9))
        let wanted = facts(item: "daily", start: at(7, 9), end: at(7, 10), occurrence: at(7, 9))
        let after = facts(item: "daily", start: at(8, 9), end: at(8, 10), occurrence: at(8, 9))
        let candidates = [before, wanted, after]
        XCTAssertEqual(Set(candidates.map(\.calendarItemIdentifier)), ["daily"], "one item")
        let found = try XCTUnwrap(EventMoveRules.exactMatch(candidates, id: wanted.layoutId))
        XCTAssertEqual(found, wanted)
        XCTAssertEqual(found.occurrence, at(7, 9))
        XCTAssertEqual(EventMoveRules.exactMatch(candidates, id: after.layoutId), after)
        XCTAssertNil(EventMoveRules.exactMatch(candidates, id: "daily@\(Int(at(9, 9).timeIntervalSince1970))"), "none")
        XCTAssertNil(EventMoveRules.exactMatch([before, wanted, wanted, after], id: wanted.layoutId), "two: none")
        XCTAssertNil(EventMoveRules.exactMatch([], id: wanted.layoutId))
        XCTAssertEqual(EventMoveRules.exactMatchIndex(["a@1", "a@2", "a@3"], id: "a@2"), 1)
        XCTAssertNil(EventMoveRules.exactMatchIndex(["a@2", "a@2"], id: "a@2"))
        XCTAssertNil(EventMoveRules.exactMatchIndex(["a@1"], id: "a@2"))
    }

    // MARK: - checkMove (§3.10 4–5, E-2, E-4, E-8)

    func testCheckMove() throws {
        let lifted = facts()
        XCTAssertTrue(try EventMoveRules.checkMove(current: lifted, expected: lifted, start: at(7, 11), end: at(7, 12), calendar: tokyo))
        XCTAssertFalse(try EventMoveRules.checkMove(current: lifted, expected: lifted, start: at(7, 10), end: at(7, 11), calendar: tokyo),
                       "the same range: nothing to write")
        XCTAssertTrue(try EventMoveRules.checkMove(current: lifted, expected: lifted, start: at(7, 23), end: at(8, 0), calendar: tokyo),
                      "to 23:00–24:00")

        let eleven = at(7, 11), noon = at(7, 12)
        let calendar = tokyo
        func refusal(_ current: EventFacts?, expected: EventFacts, start: Date, end: Date) -> Error? {
            do {
                _ = try EventMoveRules.checkMove(current: current, expected: expected, start: start, end: end, calendar: calendar)
                return nil
            } catch {
                return error
            }
        }
        XCTAssertEqual(refusal(nil, expected: lifted, start: eleven, end: noon) as? EventWriteError, .eventNotFound)
        XCTAssertEqual(refusal(facts(start: at(7, 10, 30)), expected: lifted, start: eleven, end: noon) as? EventMoveError, .changedElsewhere,
                       "moved elsewhere")
        XCTAssertEqual(refusal(facts(writable: false), expected: lifted, start: eleven, end: noon) as? EventWriteError, .readOnlyCalendar)
        XCTAssertEqual(refusal(facts(invited: true), expected: lifted, start: eleven, end: noon) as? EventMoveError, .changedElsewhere,
                       "an invitation now")
        XCTAssertEqual(refusal(facts(attendees: true), expected: lifted, start: eleven, end: noon) as? EventMoveError, .changedElsewhere,
                       "attendees now")
        XCTAssertEqual(refusal(lifted, expected: lifted, start: noon, end: noon) as? EventWriteError, .invalidRange, "zero-length")
        XCTAssertEqual(refusal(lifted, expected: lifted, start: noon, end: eleven) as? EventWriteError, .invalidRange, "inverted")
        XCTAssertEqual(refusal(lifted, expected: lifted, start: at(7, 23), end: at(8, 1)) as? EventWriteError, .invalidRange, "over two days")

        let allDay = facts(start: at(7, 0), end: at(8, 0), allDay: true)
        XCTAssertEqual(refusal(allDay, expected: allDay, start: at(7, 10), end: eleven) as? EventMoveError, .changedElsewhere,
                       "an all-day event is not moved on the time grid")
    }

    /// No event read anew has exactly the id (§3.10 2 and 4, §0.6, §7.1): the item still stored means it was changed
    /// somewhere else (an event that does not recur gets a new id when another device moves it), so the toast is "changed
    /// elsewhere"; only an item that is gone is "not found" (§3.12).
    func testNoExactMatch() {
        XCTAssertEqual(EventMoveRules.noExactMatchError(itemExists: true) as? EventMoveError, .changedElsewhere,
                       "the item exists: changed elsewhere")
        XCTAssertNil(EventMoveRules.noExactMatchError(itemExists: true) as? EventWriteError)
        XCTAssertEqual(EventMoveRules.noExactMatchError(itemExists: false) as? EventWriteError, .eventNotFound, "the item is gone")
        XCTAssertNil(EventMoveRules.noExactMatchError(itemExists: false) as? EventMoveError)
    }

    // MARK: - The id after a move (§3.10 7, 0i-15)

    func testIdAfterMove() {
        let single = facts(item: "single")
        XCTAssertEqual(EventMoveRules.idAfterMove(single, writtenStart: at(8, 15)), "single@\(Int(at(8, 15).timeIntervalSince1970))",
                       "an event that does not recur: the written start")
        let occurrence = facts(item: "weekly", start: at(7, 10), end: at(7, 11), occurrence: at(7, 10))
        XCTAssertEqual(EventMoveRules.idAfterMove(occurrence, writtenStart: at(8, 15)), "weekly@\(Int(at(7, 10).timeIntervalSince1970))",
                       "an occurrence keeps its occurrence's")
        let moved = single.moving(id: "single@1", start: at(8, 15), end: at(8, 16))
        XCTAssertEqual(moved.layoutId, "single@1")
        XCTAssertEqual(moved.start, at(8, 15))
        XCTAssertEqual(moved.end, at(8, 16))
        XCTAssertEqual(moved.title, single.title)
        XCTAssertEqual(moved.calendarItemIdentifier, single.calendarItemIdentifier)
    }

    // MARK: - The days searched (§3.10 2)

    func testSearchRanges() {
        let one = EventMoveRules.searchRanges(around: [(at(7, 10), at(7, 11))], calendar: tokyo)
        XCTAssertEqual(one, [DateInterval(start: at(6, 10), end: at(8, 11))])
        let joined = EventMoveRules.searchRanges(around: [(at(9, 10), at(9, 11)), (at(7, 10), at(7, 11))], calendar: tokyo)
        XCTAssertEqual(joined, [DateInterval(start: at(6, 10), end: at(10, 11))], "overlapping: one, sorted")
        let apart = EventMoveRules.searchRanges(around: [(at(20, 10), at(20, 11)), (at(7, 10), at(7, 11))], calendar: tokyo)
        XCTAssertEqual(apart, [DateInterval(start: at(6, 10), end: at(8, 11)), DateInterval(start: at(19, 10), end: at(21, 11))], "apart: two")
        let inverted = EventMoveRules.searchRanges(around: [(at(7, 11), at(7, 10))], calendar: tokyo)
        XCTAssertEqual(inverted, one, "an inverted event's times in either order")
        XCTAssertEqual(EventMoveRules.searchRanges(around: [], calendar: tokyo), [])
    }
}
