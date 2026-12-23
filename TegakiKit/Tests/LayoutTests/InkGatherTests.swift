import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.9, §5.4, RF-13, RF-14, RF-46, RF-56; L288 5, 0r-72): which lines of which pages belong to a day (the
/// day card, the slabs' scores) and to an event (form C: ±30 minutes, the box widened by 8 lu).
final class InkGatherTests: XCTestCase {
    private typealias G = InkGather
    private typealias F = M3aFixtures
    private let colW = PaperSpec.weekColumnWidth

    private func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

    private func line(_ id: String, _ cell: String, x: CGFloat = 20, y: CGFloat = 20, w: CGFloat = 10, h: CGFloat = 10) -> G.Stroke {
        G.Stroke(id: id, cell: CellKey(raw: cell), bounds: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h))
    }

    /// A grid line whose bounding box's centre is at (x, y).
    private func grid(_ id: String, x: CGFloat, y: CGFloat) -> G.Stroke {
        line(id, "grid", x: x, y: y)
    }

    // MARK: - The days of each page

    /// The days of many lines read at once are those of each line asked alone, on every form of page and on ids none reads, and
    /// `strokeIds(of:in:)` gives the lines of each of them.
    func testManyLinesAtOnceAreEachLineAlone() {
        let cells = ["grid", "extra", "band", "note", "memo", "03-02", "02-30", "2027-03-02", "2027-3-2", "2027-04-01", "band:2027-03-02", "band:2027-03-09", "band:x",
                     "note:2027-03-02", "note:2027-03-09", "note:"]
        var strokes: [G.Stroke] = []
        for (n, cell) in cells.enumerated() {
            for k in 0..<4 { strokes.append(line("s\(n)-\(k)", cell, x: CGFloat(20 + (n * 97 + k * 311) % 1500))) }
        }
        strokes.append(G.Stroke(id: "none", cell: CellKey(raw: "grid"), bounds: nil))
        let ids = ["y-2027", "y-2028", "m1-2027-03", "w-2027-03-01", "w-2027-02-28", "d-2027-03-02", "wa-2027-03-01", "da-2027-03-02", "dc-2027-03-02",
                   "ec-" + String(repeating: "a", count: 32), "x-1", ""]
        for id in ids {
            let alone = strokes.map { ($0.id, G.day(of: $0, pageId: id)) }
            XCTAssertEqual(G.inkDays(pageId: id, strokes: strokes), Set(alone.compactMap(\.1)), id)
            for day in Set(alone.compactMap(\.1)) {
                XCTAssertEqual(G.strokeIds(of: day, in: G.Page(pageId: id, strokes: strokes)), alone.filter { $0.1 == day }.map(\.0).sorted(), id)
            }
        }
        XCTAssertFalse(G.inkDays(pageId: "w-2027-03-01", strokes: strokes).isEmpty)
    }

    /// `holdsNear` is `nearStrokes` with something in it.
    func testHoldsNearIsNearStrokesNotEmpty() {
        let start = day(2027, 3, 3).startOfDay()
        let events: [LayoutEvent] = (0..<14).map { n in
            let half = n * 13 % 40, days = n % 5 - 2
            let from = start.addingTimeInterval(TimeInterval(half * 1800 + days * 86_400))
            return LayoutEvent(id: "e\(n)", title: "e", allDay: false, start: from, end: from.addingTimeInterval(3600), colorHex: "#2563eb", calendarId: "c")
        }
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: day(2027, 3, 3), events: events, inkBottoms: [:], now: start))
        let page = DayLayoutEngine.layout(DayLayoutInput(day: day(2027, 3, 3), events: events, inkBottoms: [:], now: start))
        var near = 0
        for n in 0..<400 {
            let stroke = line("s", n % 11 == 0 ? "extra" : "grid", x: CGFloat(n * 131 % 1500), y: CGFloat(n * 77 % 2000))
            for box in week.timedBoxes {
                XCTAssertEqual(G.holdsNear(box: box, week: week, strokes: [stroke]), !G.nearStrokes(box: box, week: week, strokes: [stroke]).isEmpty)
                near += G.holdsNear(box: box, week: week, strokes: [stroke]) ? 1 : 0
            }
            for box in page.timedBoxes { XCTAssertEqual(G.holdsNear(box: box, day: page, strokes: [stroke]), !G.nearStrokes(box: box, day: page, strokes: [stroke]).isEmpty) }
        }
        XCTAssertGreaterThan(near, 10)
    }

    func testTheYearsCells() {
        let strokes = [line("a", "03-02"), line("b", "02-30"), line("c", "02-29"), line("d", "memo"), line("e", "2027-03-02")]
        XCTAssertEqual(G.inkDays(pageId: "y-2027", strokes: strokes), [day(2027, 3, 2)], "02-30 and 02-29 do not exist in 2027")
        XCTAssertEqual(G.inkDays(pageId: "y-2028", strokes: strokes), [day(2028, 3, 2), day(2028, 2, 29)])
    }

    func testTheMonthsCells() {
        let strokes = [line("a", "2027-03-02"), line("b", "2027-04-01"), line("c", "memo"), line("d", "2027-3-2"), line("e", "03-02")]
        XCTAssertEqual(G.inkDays(pageId: "m1-2027-03", strokes: strokes), [day(2027, 3, 2), day(2027, 4, 1)],
                       "a neighbour month's faded day counts on this page too")
    }

    func testTheWeeksColumnIsTheLinesCentre() {
        let monday = day(2027, 3, 1)
        // Column 1 starts at 64 + 190.857… = 254.857…: a line from 240 to 270 has its centre (255) in column 1 and its
        // left edge in column 0 (RF-13).
        let wide = line("a", "grid", x: 255, y: 500, w: 30)
        XCTAssertEqual(G.inkDays(pageId: "w-2027-03-01", strokes: [wide]), [monday.adding(days: 1)])
        // The edges: exactly on a column's left edge is that column.
        XCTAssertEqual(G.weekColumn(atX: 64 + colW), 1)
        XCTAssertEqual(G.weekColumn(atX: 64 + colW - 0.001), 0)
        XCTAssertEqual(G.weekColumn(atX: 64 + 6 * colW), 6)
        // The gutter and left of the paper are the first column, right of it the last.
        XCTAssertEqual(G.weekColumn(atX: 10), 0)
        XCTAssertEqual(G.weekColumn(atX: -500), 0)
        XCTAssertEqual(G.weekColumn(atX: 5000), 6)
        XCTAssertEqual(G.weekColumn(atX: .nan), 0)
        // Only grid lines; the week memo `extra` is no day's; a line without points is no day's.
        let strokes = [grid("g", x: 64 + 3.5 * colW, y: 100), line("m", "extra", x: 300, y: 50),
                       G.Stroke(id: "p", cell: .grid, bounds: nil)]
        XCTAssertEqual(G.inkDays(pageId: "w-2027-03-01", strokes: strokes), [monday.adding(days: 3)])
    }

    func testTheDayPageAndTheBandsAndTheCards() {
        let d = day(2027, 3, 2)
        XCTAssertEqual(G.inkDays(pageId: "d-2027-03-02", strokes: [line("a", "grid"), line("b", "extra")]), [d])
        XCTAssertEqual(G.inkDays(pageId: "d-2027-03-02", strokes: []), [])
        XCTAssertEqual(G.inkDays(pageId: "da-2027-03-02", strokes: [line("a", "band")]), [d])
        XCTAssertEqual(G.inkDays(pageId: "dc-2027-03-02", strokes: [line("a", "note")]), [d])
        // The week band: the column cells of that week only.
        let band = [line("a", "band:2027-03-02"), line("b", "band:2027-03-07"), line("c", "band:2027-03-08"), line("d", "band:2027-02-28"),
                    line("e", "band"), line("f", "band:2027-3-3")]
        XCTAssertEqual(G.inkDays(pageId: "wa-2027-03-01", strokes: band), [d, day(2027, 3, 7)])
        // The event card: the day of each note cell.
        let ec = "ec-" + String(repeating: "ab", count: 16)
        XCTAssertEqual(G.inkDays(pageId: ec, strokes: [line("a", "note:2027-03-02"), line("b", "note:2027-03-09"), line("c", "note")]),
                       [d, day(2027, 3, 9)])
        // Pages none of the rules reads.
        for id in ["wb-2027-03-01", "db-2027-03-02", "x-2027", "wa-2027-03-03", "span~week~0"] {
            XCTAssertEqual(G.inkDays(pageId: id, strokes: [line("a", "band:2027-03-02"), line("b", "grid")]), [], id)
            XCTAssertNil(G.place(of: id), id)
        }
    }

    func testTheCurrentWeekForm() {
        XCTAssertTrue(G.isCurrentForm(pageId: "w-2027-03-01", weekStart: .monday))
        XCTAssertFalse(G.isCurrentForm(pageId: "w-2027-03-01", weekStart: .sunday))
        XCTAssertTrue(G.isCurrentForm(pageId: "w-2027-02-28", weekStart: .sunday))
        XCTAssertFalse(G.isCurrentForm(pageId: "wa-2027-02-28", weekStart: .monday))
        XCTAssertTrue(G.isCurrentForm(pageId: "wa-2027-02-28", weekStart: .sunday))
        for id in ["d-2027-03-02", "m1-2027-03", "y-2027", "da-2027-03-02", "dc-2027-03-02"] {
            XCTAssertTrue(G.isCurrentForm(pageId: id, weekStart: .monday) && G.isCurrentForm(pageId: id, weekStart: .sunday), id)
        }
    }

    // MARK: - The day card

    private var pages: [G.Page] {
        let d = "2027-03-03"
        return [
            G.Page(pageId: "y-2027", strokes: [line("y1", "03-03"), line("y2", "03-04")]),
            G.Page(pageId: "m1-2027-03", strokes: [line("m2", d), line("m1", d), line("m3", "2027-03-04")]),
            G.Page(pageId: "m1-2027-02", strokes: [line("n1", d)]),
            G.Page(pageId: "w-2027-03-01", strokes: [grid("w1", x: 64 + 2.5 * colW, y: 300), grid("w2", x: 64 + 0.5 * colW, y: 300)]),
            G.Page(pageId: "w-2027-02-28", strokes: [grid("s1", x: 64 + 3.5 * colW, y: 300)]),
            G.Page(pageId: "d-2027-03-03", strokes: [line("d1", "extra")]),
            G.Page(pageId: "wa-2027-03-01", strokes: [line("b1", "band:" + d)]),
            G.Page(pageId: "wa-2027-02-28", strokes: [line("b9", "band:" + d)]),
            G.Page(pageId: "da-2027-03-03", strokes: [line("b2", "band")]),
            G.Page(pageId: "dc-2027-03-03", strokes: [line("c1", "note")]),
            G.Page(pageId: "ec-" + String(repeating: "cd", count: 16), strokes: [line("e2", "note:" + d)]),
            G.Page(pageId: "ec-" + String(repeating: "ab", count: 16), strokes: [line("e1", "note:" + d), line("e3", "note:2027-03-04")]),
            G.Page(pageId: "dc-2027-03-04", strokes: [line("c2", "note")]),
        ]
    }

    func testTheDayCardFromTheMonthsCell() {
        let card = G.dayCard(day(2027, 3, 3), pages: pages, opener: .cell(pageId: "m1-2027-03"), weekStart: .monday)
        // RF-14: the opened month's lines of the day come first as 「このページ」.
        XCTAssertEqual(card.thisPage, G.Group(pageId: "m1-2027-03", place: .month, strokeIds: ["m1", "m2"]))
        XCTAssertEqual(card.otherPages.map(\.pageId), ["y-2027", "m1-2027-02", "w-2027-03-01", "d-2027-03-03", "wa-2027-03-01", "da-2027-03-03"],
                       "by place, then id; the opened page is not among them; the Sunday week's pages are not read")
        XCTAssertEqual(card.otherPages.first { $0.pageId == "w-2027-03-01" }?.strokeIds, ["w1"])
        XCTAssertEqual(card.margin?.pageId, "dc-2027-03-03")
        XCTAssertEqual(card.eventMargins.map(\.pageId), ["ec-" + String(repeating: "ab", count: 16), "ec-" + String(repeating: "cd", count: 16)])
        XCTAssertEqual(card.eventMargins.first?.strokeIds, ["e1"])
        XCTAssertEqual(card.inkPageIds.count, 10)
    }

    func testTheDayCardFromTheWeeksHeader() {
        let card = G.dayCard(day(2027, 3, 3), pages: pages, opener: .paper(pageId: "w-2027-03-01"), weekStart: .monday)
        XCTAssertNil(card.thisPage, "the open week's lines are read on the paper")
        XCTAssertFalse(card.otherPages.contains { $0.pageId == "w-2027-03-01" })
        XCTAssertTrue(card.otherPages.contains { $0.pageId == "m1-2027-03" })
        XCTAssertEqual(card.inkPageIds.count, 9)
    }

    func testTheDayCardUnderTheSundayStart() {
        let card = G.dayCard(day(2027, 3, 3), pages: pages, opener: .none, weekStart: .sunday)
        let ids = card.otherPages.map(\.pageId)
        XCTAssertTrue(ids.contains("w-2027-02-28") && ids.contains("wa-2027-02-28"))
        XCTAssertFalse(ids.contains("w-2027-03-01") || ids.contains("wa-2027-03-01"), "K-11: only the current form")
        XCTAssertEqual(card.otherPages.first { $0.pageId == "w-2027-02-28" }?.strokeIds, ["s1"])
    }

    func testAnEmptyDay() {
        let card = G.dayCard(day(2027, 3, 10), pages: pages, opener: .cell(pageId: "m1-2027-03"), weekStart: .monday)
        XCTAssertEqual(card, G.DayCard())
        XCTAssertEqual(card.inkPageIds, [])
    }

    // MARK: - An event's lines (form C)

    private var week: WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: F.day(2026, 10, 7), events: F.demo, inkBottoms: [:], now: F.demoNow, calendar: F.tokyo))
    }

    private func box(_ title: String, in layout: WeekPageLayout) -> TimedEventBox {
        layout.timedBoxes.first { $0.eventId == F.demoId(title) }!
    }

    func testTwoBoxesSideBySide() {
        // The 7th: 「打合せ」 10:00–11:30 and 「電話」 10:30–11:00 share the column.
        let w = week
        let meeting = box("打合せ", in: w), call = box("電話", in: w)
        XCTAssertEqual(meeting.day, call.day)
        XCTAssertLessThan(meeting.frame.maxX, call.frame.minX + 1, "side by side")
        // A note inside the meeting's box, more than 8 lu left of the call's box: only the meeting.
        let inside = grid("in", x: meeting.frame.minX + 10, y: meeting.frame.midY)
        XCTAssertEqual(G.nearStrokes(box: meeting, week: w, strokes: [inside]), ["in"])
        XCTAssertEqual(G.nearStrokes(box: call, week: w, strokes: [inside]), [], "form C does not bind it to the call too")
    }

    /// RF-56 / 0r-72: form C decides each event apart, so where the widened boxes of two events side by side overlap (the
    /// 2 lu gap between week boxes and 8 lu on each side) a line is bound to both; on one box's side only, to that one only.
    func testWhereTheWidenedBoxesOverlapBothEventsGetTheLine() {
        let w = week
        let meeting = box("打合せ", in: w), call = box("電話", in: w)
        XCTAssertEqual(call.frame.minX - meeting.frame.maxX, PaperSpec.weekBoxGap, accuracy: 1e-9, "the week's boxes are 2 lu apart")
        let y = call.frame.midY
        let lines = [
            grid("between", x: (meeting.frame.maxX + call.frame.minX) / 2, y: y),
            grid("callEdge", x: call.frame.minX + 5, y: y),            // inside the call, 7 lu right of the meeting
            grid("meetingEdge", x: meeting.frame.maxX - 5, y: y),      // inside the meeting, 7 lu left of the call
            grid("meetingOnly", x: call.frame.minX - 8.01, y: y),      // inside the meeting, just over 8 lu left of the call
            grid("callOnly", x: meeting.frame.maxX + 8.01, y: y),      // inside the call, just over 8 lu right of the meeting
        ]
        XCTAssertEqual(G.nearStrokes(box: meeting, week: w, strokes: lines), ["between", "callEdge", "meetingEdge", "meetingOnly"])
        XCTAssertEqual(G.nearStrokes(box: call, week: w, strokes: lines), ["between", "callEdge", "callOnly", "meetingEdge"])
    }

    func testTheEdgesOfFormC() {
        let w = week
        let b = box("歯科", in: w)
        let top = w.minutesToY(b.startMinute - 30), bottom = w.minutesToY(b.endMinute + 30)
        let x = b.frame.midX
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [grid("t", x: x, y: top), grid("b", x: x, y: bottom)]), ["b", "t"], "30 minutes out is near")
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [grid("t", x: x, y: top - 0.01), grid("b", x: x, y: bottom + 0.01)]), [])
        let y = b.frame.midY
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [grid("l", x: b.frame.minX - 8, y: y), grid("r", x: b.frame.maxX + 8, y: y)]), ["l", "r"],
                       "8 lu out is near")
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [grid("l", x: b.frame.minX - 8.01, y: y), grid("r", x: b.frame.maxX + 8.01, y: y)]), [])
        // Just right of the box, in the next day's column, is near (form A would give it to the next day only).
        let columnIndex = w.days.firstIndex(of: b.day)!
        XCTAssertEqual(w.column(atX: b.frame.maxX + 7), columnIndex + 1)
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [grid("n", x: b.frame.maxX + 7, y: y)]), ["n"])
        // RF-46: in the same column but more than 8 lu right of the box (the left one of two side by side) is not near
        // (form A, the column, would bind it).
        let meeting = box("打合せ", in: w)
        let column = w.columnFrame(w.days.firstIndex(of: meeting.day)!)
        XCTAssertLessThan(meeting.frame.maxX + 8.01, column.maxX - 1)
        XCTAssertEqual(G.nearStrokes(box: meeting, week: w, strokes: [grid("c", x: column.maxX - 1, y: meeting.frame.midY)]), [])
        // Only grid lines, and lines with points.
        XCTAssertEqual(G.nearStrokes(box: b, week: w, strokes: [line("e", "extra", x: x, y: y), G.Stroke(id: "p", cell: .grid, bounds: nil)]), [])
    }

    func testTheDayPagesMemoColumn() {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: F.day(2026, 10, 7), events: F.demo, inkBottoms: [:], now: F.demoNow, calendar: F.tokyo))
        let b = layout.timedBoxes.first { $0.eventId == F.demoId("歯科") }!
        let y = b.frame.midY
        let memo = grid("memo", x: 800, y: y)
        let memoFar = grid("far", x: 800, y: layout.minutesToY(b.endMinute + 31))
        let box = grid("box", x: b.frame.maxX + 8, y: layout.minutesToY(b.startMinute - 30))
        let away = grid("away", x: (b.frame.maxX + 8.5 + PaperSpec.dayTimelineRight) / 2, y: y)
        XCTAssertLessThan(b.frame.maxX + 8.5, PaperSpec.dayTimelineRight, "a gap between the box and the memo column")
        XCTAssertEqual(G.nearStrokes(box: b, day: layout, strokes: [memo, memoFar, box, away]), ["box", "memo"])
        XCTAssertEqual(G.nearStrokes(box: b, day: layout, strokes: [grid("edge", x: PaperSpec.dayTimelineRight, y: y), grid("right", x: 1000, y: y)]),
                       ["edge", "right"])
    }
}
