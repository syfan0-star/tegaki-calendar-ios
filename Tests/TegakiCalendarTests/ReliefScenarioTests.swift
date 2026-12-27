import XCTest
import Foundation
import CoreGraphics
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.12 「確かめ表との突き合わせ」, §5.4, RF-12, RF-31, RF-50): the rows 5, 7 and 14 of the owner's
/// table, with the same sample events, lines and photo, through the screen's path (`ReliefDayIndex` with its table, the open
/// pages from the session, `ReliefDayScores`). The level before and after:
/// - row 5 (week): the event 「りったい2」 (no memo, no place) 0 → 1 level; a line written near it +1 → 2 levels;
/// - row 7 (a day card opened from the month): 3/8 with 2 events and a line in the week's column = 2 → 2 levels; a line in
///   the day card's margin `dc-` = 3 → 3 levels;
/// - row 14: a photo pasted on the empty 3/4 → 0 (flat) → 0.5 → 1 level.
@MainActor
final class ReliefScenarioTests: XCTestCase {
    private typealias T = ReliefDayIndexTests
    private let calendar = DayKey.deviceCalendar

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func event(_ id: String, _ title: String, _ day: DayKey, _ from: Int, _ to: Int) -> LayoutEvent {
        LayoutEvent(id: id, title: title, allDay: false, start: at(day, from), end: at(day, to), colorHex: "#2563eb", calendarId: "c")
    }

    private func folder() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("ReliefScenarioTests-\(UUID().uuidString)", isDirectory: true)
    }

    // MARK: - Row 5

    func testRow5ALineNearTheEventMakesItTwoLevels() throws {
        let day = T.day(2027, 3, 3)
        let shown = event("ev-5@1", "りったい2", day, 10, 11)
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [shown], inkBottoms: [:], now: at(day, 8),
                                                             calendar: calendar, weekStart: .monday))
        let box = try XCTUnwrap(layout.timedBoxes.first { $0.eventId == shown.id })
        let own = ["ev-5@1": ReliefOwnFacts(score: ReliefEventNotes.ownScore(notes: nil, hasCoordinates: false, url: nil, location: nil),
                                            cardPageId: nil)]
        func level(_ strokes: [InkStroke]) -> ReliefLevel? {
            let page = T.page(layout.pageId, strokes)
            return ReliefDayScores.eventScores(boxes: layout.timedBoxes, page: .week(layout), own: own, items: [],
                                               strokes: ReliefDayScores.strokes(of: page), cardInk: { _ in false })[shown.id]?.level
        }
        XCTAssertEqual(level([]), .one, "an event without memo or place: score 0, still 1 level")
        let near = T.stroke(1, cell: .grid, x: box.frame.midX, y: box.frame.midY)
        XCTAssertEqual(level([near]), .two, "a line in its box: score 1 → 2 levels (§3.12 row 5)")
        let far = T.stroke(2, cell: .grid, x: box.frame.midX, y: box.frame.maxY + 400)
        XCTAssertEqual(level([far]), .one, "a line far below is not near")
    }

    // MARK: - Row 7

    func testRow7TheDayCardsMarginMakesTheDayThreeLevels() async {
        let day = T.day(2027, 3, 8) // a Monday: column 0 of the Monday week w-2027-03-08
        let week = T.page("w-2027-03-08", [T.stroke(1, cell: .grid, x: 64 + 0.5 * PaperSpec.weekColumnWidth, y: 900)])
        let events = [event("a@1", "A", day, 9, 10), event("b@1", "B", day, 13, 14)]
        let index = ReliefDayIndex(fileURL: folder().appendingPathComponent("t.json"), source: CountingPages([week]),
                                   clock: { 1_900_000_000_000 })
        await index.start()
        let month = T.page("m1-2027-03", [])
        let before = index.dayScores(days: [day], events: events, openPages: [month], weekStart: .monday)[day]
        XCTAssertEqual(before, DayScore(events: 2, inkPlaces: 1, items: 0), "2 events and the week column's line (from the index)")
        XCTAssertEqual(before?.score, 2)
        XCTAssertEqual(before?.level, .two)

        let margin = T.page(CardPageKey.dayCard(day), [T.stroke(2, cell: CardPageKey.dayNoteCell)])
        let after = index.dayScores(days: [day], events: events, openPages: [month, margin], weekStart: .monday)[day]
        XCTAssertEqual(after?.score, 3, "+1 place: the day card's margin, open in its session, not saved yet")
        XCTAssertEqual(after?.level, .three, "§3.12 row 7")
        XCTAssertEqual(ReliefDayScores.dayLevels([day: after!])[day], .three)
    }

    // MARK: - Row 14

    func testRow14APhotoMakesTheEmptyDayOneLevel() async {
        let day = T.day(2027, 3, 4)
        var month = T.page("m1-2027-03", [])
        let index = ReliefDayIndex(fileURL: folder().appendingPathComponent("t.json"), source: CountingPages([]),
                                   clock: { 1_900_000_000_000 })
        await index.start()
        let empty = index.dayScores(days: [day], events: [], openPages: [month], weekStart: .monday)
        XCTAssertEqual(empty[day]?.score, 0)
        XCTAssertNil(ReliefDayScores.dayLevels(empty)[day], "an empty day stays flat")

        T.paste(&month, 1, cell: "2027-03-04", day: "2027-03-04")
        let pasted = index.dayScores(days: [day], events: [], openPages: [month], weekStart: .monday)
        XCTAssertEqual(pasted[day]?.score, 0.5)
        XCTAssertEqual(ReliefDayScores.dayLevels(pasted)[day], .one, "§3.12 row 14: the day becomes a slab")

        // The same photo on a page that is not open: counted from the index's table.
        index.pageSaved(month)
        let fromTable = index.dayScores(days: [day], events: [], openPages: [], weekStart: .monday)
        XCTAssertEqual(fromTable[day]?.items, 1)
        XCTAssertEqual(ReliefDayScores.dayLevels(fromTable)[day], .one)
    }
}
