import XCTest
import Foundation
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.6, §3.9, §5.4; role D): the day card's pure parts — the events' order, the collapse above
/// 10 events, the highlighted event, the chips from `DayContents` (rolling in 45 ms apart), and the gathered handwriting
/// (「このページ」, the other pages, the margins, the unlinked margins).
final class DayCardModelTests: XCTestCase {
    private typealias T = ReliefDayIndexTests
    private let calendar = DayKey.deviceCalendar
    private let day = DayKey(year: 2027, month: 3, day: 3)

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func timed(_ id: String, _ title: String, _ hour: Int, on day: DayKey? = nil) -> LayoutEvent {
        let d = day ?? self.day
        return LayoutEvent(id: id, title: title, allDay: false, start: at(d, hour), end: at(d, hour + 1), colorHex: "#2563eb", calendarId: "c")
    }

    private func allDay(_ id: String, _ title: String) -> LayoutEvent {
        LayoutEvent(id: id, title: title, allDay: true, start: day.startOfDay(in: calendar),
                    end: day.adding(days: 1).startOfDay(in: calendar), colorHex: "#16a34a", calendarId: "c")
    }

    func testTheEventsInOrderAndOnlyThoseOfTheDay() {
        let events = [timed("b", "B", 14), timed("a2", "Z", 9), timed("a1", "A", 9), allDay("x", "Holiday trip"),
                      timed("other", "Other day", 9, on: day.adding(days: 1))]
        let model = DayCardModel.make(day: day, events: events, contents: DayContents(), now: at(day, 8), calendar: calendar)
        XCTAssertEqual(model.events.map(\.id), ["x", "a1", "a2", "b"], "all-day first, then by start, then by title")
        XCTAssertEqual(model.events[0].timeText, L.text("event.allDay"))
        XCTAssertEqual(model.events[1].timeText, "9:00 \u{2013} 10:00")
        XCTAssertEqual(model.events[1].startText, "9:00")
        XCTAssertFalse(model.startsCollapsed)
        XCTAssertEqual(model.title, DateText.dayTitle(day, L.language))
    }

    func testMoreThanTenEventsStartCollapsed() {
        let ten = (0..<10).map { timed("e\($0)", "E\($0)", 8 + $0) }
        XCTAssertFalse(DayCardModel.make(day: day, events: ten, contents: DayContents()).startsCollapsed, "10: open")
        let eleven = (0..<11).map { timed("e\($0)", "E\($0)", 8 + $0) }
        XCTAssertTrue(DayCardModel.make(day: day, events: eleven, contents: DayContents()).startsCollapsed, "11: collapsed")
    }

    func testTheHighlightedEvent() {
        let events = [timed("a", "A", 9), timed("b", "B", 10)]
        XCTAssertEqual(DayCardModel.make(day: day, events: events, contents: DayContents(), highlightId: "b").highlightId, "b")
        XCTAssertNil(DayCardModel.make(day: day, events: events, contents: DayContents(), highlightId: "gone").highlightId,
                     "an event not on the day is not highlighted")
    }

    func testTheChipsFromDayContents() {
        let contents = DayContents(timedEvents: 2, allDayEvents: 1, inkPageIds: ["m1-2027-03"], photos: 3, pdfs: 0, labels: 1)
        let chips = DayCardModel.chips(contents: contents, holidayName: "Holiday")
        XCTAssertEqual(chips.map(\.kind), [.holiday, .events, .ink, .photos, .labels], "no documents chip without a PDF")
        XCTAssertEqual(chips[1].text, L.plural("card.chip.events", count: 3, L.count(3)))
        XCTAssertEqual(chips[2].text, L.text("card.chip.ink"))
        XCTAssertEqual(chips.map(\.delay), [0, 0.045, 0.09, 0.135, 0.18].map { $0 }, accuracy: 1e-9)
        XCTAssertEqual(DayCardModel.chips(contents: DayContents(), holidayName: nil), [], "an empty day has no chip")
    }

    /// The numbers roll in from zero, as wide as they are, in the language's own digits; a name does not roll.
    func testAChipsNumberBeforeItRolls() {
        func before(_ text: String, _ kind: DayCardChip.Kind = .events) -> String { DayCardChip(kind: kind, text: text, delay: 0).beforeRoll }
        XCTAssertEqual(before("\u{4E88}\u{5B9A} 12"), "\u{4E88}\u{5B9A} 00")
        XCTAssertEqual(before("3 photos", .photos), "0 photos")
        XCTAssertEqual(before("\u{0663}\u{0660}"), "\u{0660}\u{0660}")
        XCTAssertEqual(before("Handwriting", .ink), "Handwriting")
        XCTAssertEqual(before("4th of July", .holiday), "4th of July")
        XCTAssertEqual(DayCardModel.chipStagger, MotionPlan.full.countRollStep)
    }

    func testTheEventRowReadsItsFacts() {
        let event = timed("a@1", "A", 9)
        let facts = EventCardFacts(layoutId: "a@1", externalId: "EXT-A", calendarItemIdentifier: "a", occurrenceDate: event.start,
                                   timeZone: nil, title: "A", allDay: false, start: event.start, end: event.end, location: "Hall",
                                   coordinate: CardCoordinate(latitude: 35.68, longitude: 139.76), notes: "■ 9:00 開始", url: nil,
                                   alarms: [.relative(0)], calendarId: "c", calendarTitle: "Work", colorHex: "#2563eb", repeats: false,
                                   repeatShown: .none, hasAttendees: false, writable: true, isSaved: true)
        let model = DayCardModel.make(day: day, events: [event], facts: ["a@1": facts], contents: DayContents())
        let row = model.events[0]
        XCTAssertEqual(row.line, "Hall \u{00B7} " + L.text("card.alarm.atStart"), "the place, then the first alarm")
        XCTAssertEqual(row.spoken, EventCardModel.timeText(facts) + ", A", "VoiceOver's one element: the time, then the title")
        XCTAssertTrue(row.writable)
        XCTAssertFalse(DayCardModel.make(day: day, events: [event], contents: DayContents()).events[0].writable, "no facts: no editing offered")
        XCTAssertEqual(row.coordinate, CardCoordinate(latitude: 35.68, longitude: 139.76))
        XCTAssertEqual(row.memo?.blocks.first?.kind, .heading)
        XCTAssertEqual(row.cardPageId, facts.cardPageId())
        XCTAssertEqual(model.cardPageIds, [facts.cardPageId()!])
    }

    // MARK: - The gathered handwriting

    func testTheGatheredHandwritingAndTheUnlinkedMargins() {
        let colW = PaperSpec.weekColumnWidth
        let linked = CardPageKey.eventCard(seriesExternalId: "EXT-A", occurrenceDay: nil)
        let gone = CardPageKey.eventCard(seriesExternalId: "EXT-GONE", occurrenceDay: nil)
        let pages = [
            T.page("m1-2027-03", [T.stroke(1, cell: .day(day))]),
            T.page("y-2027", [T.stroke(2, cell: .yearDay(month: 3, day: 3))]),
            T.page("w-2027-03-01", [T.stroke(3, cell: .grid, x: 64 + 2.5 * colW, y: 300), T.stroke(4, cell: .grid, x: 64 + 4.5 * colW, y: 300)]),
            T.page(CardPageKey.dayCard(day), [T.stroke(5, cell: CardPageKey.dayNoteCell)]),
            T.page(linked, [T.stroke(6, cell: CardPageKey.eventNoteCell(day))]),
            T.page(gone, [T.stroke(7, cell: CardPageKey.eventNoteCell(day))]),
            T.page("w-2027-02-28", [T.stroke(8, cell: .grid, x: 64 + 3.5 * colW, y: 300)]),
        ]
        let ink = CardInk.dayCard(day, pages: pages, opener: .cell(pageId: "m1-2027-03"), weekStart: .monday)
        XCTAssertEqual(ink.thisPage?.pageId, "m1-2027-03", "opened from the month cell: its lines first")
        XCTAssertEqual(ink.otherPages.map(\.pageId), ["y-2027", "w-2027-03-01"], "the other pages by place; not the Sunday week")
        XCTAssertEqual(ink.otherPages[1].strokes.map(\.id), [T.stroke(3, cell: .grid).id], "the week page's line of the day's column only")
        XCTAssertEqual(ink.otherPages.map(\.source), [.year, .week])
        XCTAssertEqual(ink.margin?.pageId, CardPageKey.dayCard(day))
        XCTAssertEqual(ink.eventMargins.map(\.pageId), [linked, gone].sorted())
        XCTAssertEqual(CardMarginOrphans.unlinked(ink.eventMargins, liveKeys: [linked]).map(\.pageId), [gone], "the margin of an event no longer on the day")

        let fromHeader = CardInk.dayCard(day, pages: pages, opener: .paper(pageId: "w-2027-03-01"), weekStart: .monday)
        XCTAssertNil(fromHeader.thisPage)
        XCTAssertEqual(fromHeader.otherPages.map(\.pageId), ["y-2027", "m1-2027-03"], "the paper behind the card is not shown")
    }

    func testTheDayExtraIsDrawnBelowTheGrid() {
        let group = CardInkGroup(pageId: "d-2027-03-03", source: .day,
                                 strokes: [T.stroke(1, cell: .grid), T.stroke(2, cell: .extra)])
        XCTAssertEqual(group.cells[.grid]?.minY, 0)
        XCTAssertEqual(group.cells[.extra]?.minY, 24 * PaperSpec.dayHourHeight)
    }

    func testTheDayCardReadsTheNamedPages() {
        let ids = CardInkPages.ids(forDay: day, weekStart: .monday, table: nil)
        for id in ["y-2027", "m1-2027-02", "m1-2027-03", "m1-2027-04", "w-2027-03-01", "d-2027-03-03", "wa-2027-03-01",
                   "da-2027-03-03", "dc-2027-03-03"] {
            XCTAssertTrue(ids.contains(id), id)
        }
        XCTAssertFalse(ids.contains("w-2027-02-28"), "the week of the other form is not read (K-11)")
        let margin = CardPageKey.eventCard(seriesExternalId: "EXT-A", occurrenceDay: nil)
        let table = ReliefDayTable(reading: [T.page(margin, [T.stroke(1, cell: CardPageKey.eventNoteCell(day))])])
        XCTAssertTrue(CardInkPages.ids(forDay: day, weekStart: .monday, table: table).contains(margin),
                      "an event's margin of the day is found through the index's table")
    }
}

private func XCTAssertEqual(_ a: [Double], _ b: [Double], accuracy: Double, file: StaticString = #filePath, line: UInt = #line) {
    XCTAssertEqual(a.count, b.count, file: file, line: line)
    for (x, y) in zip(a, b) { XCTAssertEqual(x, y, accuracy: accuracy, file: file, line: line) }
}
