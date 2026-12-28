import XCTest
import Foundation
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §2 row D, §3.12 「年の時刻の予定」, §5.4, 0r-19; role D): the year's timed events kept from
/// the existing EventKit loop — how many each day, up to three colours by start, the richness, each occurrence once, the
/// joined window's readings merged without counting twice — and the loop asks EventKit no more than before (one query in
/// `events(from:to:…)`; the notes are taken before `allDayOnly` drops an event).
final class YearSummaryTests: XCTestCase {
    private let calendar = DayKey.deviceCalendar
    private let day = DayKey(year: 2027, month: 3, day: 3)

    private func at(_ day: DayKey, _ hour: Int) -> Date {
        day.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600))
    }

    func testCountsColoursAndRichnessByDay() {
        var notes = ReliefEventNotes()
        notes.addTimed(id: "c@1", start: at(day, 15), end: at(day, 16), colorHex: "#cccccc", ownScore: 1)
        notes.addTimed(id: "a@1", start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa", ownScore: 0.5)
        notes.addTimed(id: "b@1", start: at(day, 11), end: at(day, 12), colorHex: "#aaaaaa")
        notes.addTimed(id: "d@1", start: at(day, 13), end: at(day, 14), colorHex: "#bbbbbb")
        notes.addTimed(id: "e@1", start: at(day, 17), end: at(day, 18), colorHex: "#dddddd")
        notes.addTimed(id: "a@1", start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa", ownScore: 0.5)
        let summary = notes.yearTimed(calendar: calendar)[day]
        XCTAssertEqual(summary?.count, 5, "each occurrence once (the same id twice counts once)")
        XCTAssertEqual(summary?.colors, ["#aaaaaa", "#bbbbbb", "#cccccc"], "three colours at most, each once, by start")
        XCTAssertEqual(summary?.richness, 1.5)
    }

    func testAnEventOverMidnightCountsOnEveryDayItTouches() {
        var notes = ReliefEventNotes()
        notes.addTimed(id: "night@1", start: at(day, 22), end: at(day.adding(days: 1), 2), colorHex: "#aaaaaa")
        notes.addTimed(id: "zero@1", start: at(day, 10), end: at(day, 10), colorHex: "#bbbbbb")
        notes.addTimed(id: "toMidnight@1", start: at(day, 23), end: at(day.adding(days: 1), 0), colorHex: "#cccccc")
        let byDay = notes.yearTimed(calendar: calendar)
        XCTAssertEqual(byDay[day]?.count, 3)
        XCTAssertEqual(byDay[day.adding(days: 1)]?.count, 1, "an event ending at midnight does not touch the next day")
        XCTAssertNil(byDay[day.adding(days: 2)])
    }

    func testTheJoinedWindowsReadingsMergeWithoutCountingTwice() {
        var first = ReliefEventNotes()
        first.addTimed(id: "a@1", start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa")
        var second = ReliefEventNotes()
        second.addTimed(id: "a@1", start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa")
        second.addTimed(id: "b@1", start: at(day, 11), end: at(day, 12), colorHex: "#bbbbbb")
        first.merge(second)
        XCTAssertEqual(first.yearTimed(calendar: calendar)[day]?.count, 2)
        XCTAssertEqual(first.timed.map(\.id), ["a@1", "b@1"])
    }

    func testTheOwnFactsOfTheKeptEventsMergeLikeTheReadings() {
        var first = ReliefEventNotes()
        first.addOwn("a@1", ReliefOwnFacts(score: EventScore(memoLength: 10), cardPageId: "ec-a"))
        var second = ReliefEventNotes()
        second.addOwn("a@1", ReliefOwnFacts(score: EventScore(memoLength: 400), cardPageId: "ec-a"))
        second.addOwn("b@1", ReliefOwnFacts(score: EventScore(), cardPageId: nil))
        first.merge(second)
        XCTAssertEqual(first.own["a@1"]?.score.memoLength, 400, "the newer reading's facts, as `fetched` merges")
        XCTAssertEqual(Set(first.own.keys), ["a@1", "b@1"])
        XCTAssertTrue(first.timed.isEmpty, "own facts are not the year's timed events")
    }

    func testTheDemoNotesTakeTheTimedEventsOnly() {
        let events = [
            LayoutEvent(id: "t@1", title: "T", allDay: false, start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa", calendarId: "c"),
            LayoutEvent(id: "x@1", title: "X", allDay: true, start: day.startOfDay(in: calendar), end: day.adding(days: 1).startOfDay(in: calendar),
                        colorHex: "#bbbbbb", calendarId: "c"),
        ]
        XCTAssertEqual(ReliefEventNotes.demo(events).timed.map(\.id), ["t@1"])
    }

    func testTheYearsSummaryCountsInTheDaysScore() {
        var notes = ReliefEventNotes()
        notes.addTimed(id: "a@1", start: at(day, 9), end: at(day, 10), colorHex: "#aaaaaa")
        notes.addTimed(id: "b@1", start: at(day, 11), end: at(day, 12), colorHex: "#bbbbbb")
        let scores = ReliefDayScores.dayScores(days: [day], events: [], yearTimed: notes.yearTimed(calendar: calendar), openPages: [],
                                               table: ReliefDayTable(), weekStart: .monday, calendar: calendar)
        XCTAssertEqual(scores[day]?.events, 2, "the year's timed events count as the day's events")
        XCTAssertEqual(scores[day]?.level, .two)
    }

    // MARK: - No new query

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func flat(_ path: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(path), encoding: .utf8)
        // The code without its line comments (the files read here have no block comments).
        let code = text.components(separatedBy: "\n").map { line -> Substring in
            guard let cut = line.range(of: "//") else { return Substring(line) }
            return line[..<cut.lowerBound]
        }.joined(separator: " ")
        return code.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    func testTheLoopAsksEventKitNoMoreThanBefore() throws {
        let service = try Self.flat("Sources/TegakiCalendar/Calendar/EventKitService.swift")
        let head = "func events(from start: DayKey, to end: DayKey, calendars: [EKCalendar]?, allDayOnly: Bool = false, "
            + "keepingEarlier: Bool = false, noting: Bool = true) -> [LayoutEvent] {"
        let start = try XCTUnwrap(service.range(of: head), "the loop's function")
        let next = service.range(of: "func event(withLayoutId", range: start.upperBound..<service.endIndex)
        let body = String(service[start.upperBound..<(next?.lowerBound ?? service.endIndex)])
        XCTAssertEqual(Self.count("store.events(matching:", in: body), 1, "one query, as before")
        XCTAssertEqual(Self.count("predicateForEvents(", in: body), 1)
        XCTAssertTrue(body.contains("if allDayOnly, !event.isAllDay { notes.noteTimed(event); continue }"),
                      "the year's timed events are noted before they are dropped")
        XCTAssertTrue(body.contains("map[layoutEvent.id] = event notes.noteOwn(layoutEvent.id, event)"),
                      "the week and day slabs' own facts are taken where the loop keeps the event")
        XCTAssertTrue(body.contains("if noting { reliefNotes.merge(notes) }") && body.contains("reliefNotes = notes"), "kept as `fetched` is")

        let facts = try Self.flat("Sources/TegakiCalendar/Calendar/EventCardFacts.swift")
        for query in ["store.events(", "predicateForEvents(", "store.event(", "calendarItem(withIdentifier"] {
            XCTAssertEqual(Self.count(query, in: facts), 0, "no query of its own: \(query)")
        }
    }
}
