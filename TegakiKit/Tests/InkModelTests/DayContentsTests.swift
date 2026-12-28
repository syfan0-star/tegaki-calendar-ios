import XCTest
import Foundation
import CoreGraphics
import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §1.6 6): what a day holds, by table: its events (timed, all-day), the pages with its
/// handwriting (day, week column, month cell, year cell) and its photos, PDFs and labels (`day`).
final class DayContentsTests: XCTestCase {
    private let sha = String(repeating: "ab", count: 32)

    private static let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private func at(_ d: Int, _ h: Double) -> Date {
        DayKey(year: 2028, month: 2, day: d).startOfDay(in: Self.tokyo).addingTimeInterval(h * 3600)
    }

    private func event(_ id: String, allDay: Bool, _ start: Date, _ end: Date) -> LayoutEvent {
        LayoutEvent(id: id, title: id, allDay: allDay, start: start, end: end, colorHex: "#000000", calendarId: "c")
    }

    private func stroke(_ n: Int, cell: CellKey, x: CGFloat = 20, y: CGFloat = 20) -> InkStroke {
        let points = (0..<4).map { InkPoint(x: x + CGFloat($0) * 10, y: y, dtMs: $0 * 16, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", n), cell: cell, tool: .pen, color: "#1f2937", t: 1_791_700_000_000,
                         dev: "tests", points: points)
    }

    private func paste(_ page: inout InkPage, _ n: Int, _ kind: PaperItemKind, cell: String = "grid", day: String?) {
        let id = String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n)
        let item = PaperItem(id: id, kind: kind, cell: cell, rect: CGRect(x: 10, y: 10, width: 100, height: 80), t: 1_791_700_000_000 + Int64(n),
                             day: day, img: kind == .text ? nil : sha, text: kind == .text ? "label" : nil)
        page = PaperItemEdit.add(item.jsonValue, id: id, to: page, now: item.t)
    }

    private func make(_ day: String, events: [LayoutEvent] = [], pages: [InkPage]) -> DayContents {
        DayContents.make(day: day, events: events, pages: pages, calendar: Self.tokyo)
    }

    func testTheEventsOfADay() {
        let events = [
            event("timed", allDay: false, at(14, 10), at(14, 11)),
            event("from the day before", allDay: false, at(13, 23), at(14, 1)),
            event("into the next day", allDay: false, at(14, 23), at(15, 2)),
            event("all day", allDay: true, at(14, 0), at(15, 0)),
            event("three days", allDay: true, at(13, 0), at(16, 0)),
            event("the day before, all day", allDay: true, at(13, 0), at(14, 0)),
            event("the next day", allDay: false, at(15, 0), at(15, 1)),
            event("a moment at 0:00", allDay: false, at(14, 0), at(14, 0)),
        ]
        let c = make("2028-02-14", events: events, pages: [])
        XCTAssertEqual(c.timedEvents, 4)
        XCTAssertEqual(c.allDayEvents, 2)
        XCTAssertEqual(make("2028-02-15", events: events, pages: []).timedEvents, 2)
        XCTAssertEqual(make("2028-02-15", events: events, pages: []).allDayEvents, 1)
    }

    func testTheHandwritingPagesOfADay() {
        var dayPage = InkPage(pageId: "d-2028-02-14")
        dayPage.add(stroke(1, cell: .extra))
        var otherDay = InkPage(pageId: "d-2028-02-15")
        otherDay.add(stroke(2, cell: .grid))
        var week = InkPage(pageId: "w-2028-02-14")
        week.add(stroke(3, cell: .grid, x: 64 + PaperSpec.weekColumnWidth * 0 + 20, y: 400)) // column 0: 2028-02-14
        week.add(stroke(4, cell: .extra, x: 20, y: 20))                                    // the week memo: no day
        var weekOther = InkPage(pageId: "w-2028-02-07")
        weekOther.add(stroke(5, cell: .grid, x: 64 + PaperSpec.weekColumnWidth * 6 + 20, y: 400)) // 2028-02-13
        var month = InkPage(pageId: "m1-2028-02")
        month.add(stroke(6, cell: .day(DayKey(year: 2028, month: 2, day: 14))))
        var neighbour = InkPage(pageId: "m1-2028-03")
        neighbour.add(stroke(7, cell: .day(DayKey(year: 2028, month: 2, day: 28))))   // March's table shows 2028-02-28
        var year = InkPage(pageId: "y-2028")
        year.add(stroke(8, cell: .yearDay(month: 2, day: 14)))
        var oldYear = InkPage(pageId: "y-2027")
        oldYear.add(stroke(9, cell: .yearDay(month: 2, day: 14)))
        var erased = InkPage(pageId: "d-2028-02-16")
        erased.add(stroke(10, cell: .grid))
        erased.remove(ids: [stroke(10, cell: .grid).id], at: 1_791_700_000_001)
        let pages = [dayPage, otherDay, week, weekOther, month, neighbour, year, oldYear, erased]
        let table: [(String, [String])] = [
            ("2028-02-14", ["d-2028-02-14", "m1-2028-02", "w-2028-02-14", "y-2028"]),
            ("2028-02-15", ["d-2028-02-15"]),
            ("2028-02-13", ["w-2028-02-07"]),
            ("2028-02-28", ["m1-2028-03"]),
            ("2028-02-16", []),
            ("2027-02-14", ["y-2027"]),
        ]
        for (day, ids) in table {
            XCTAssertEqual(make(day, pages: pages).inkPageIds, ids, day)
        }
        XCTAssertEqual(make("2028-02-14", pages: pages + [dayPage]).inkPageIds.count, 4, "a page counted once")
    }

    func testTheItemsOfADay() {
        var dayPage = InkPage(pageId: "d-2028-02-14")
        paste(&dayPage, 1, .photo, day: "2028-02-14")
        paste(&dayPage, 2, .pdf, cell: "extra", day: "2028-02-14")
        paste(&dayPage, 3, .text, day: "2028-02-14")
        paste(&dayPage, 4, .text, cell: "extra", day: "2028-02-14")
        var month = InkPage(pageId: "m1-2028-02")
        paste(&month, 5, .photo, cell: "2028-02-14", day: "2028-02-14")
        paste(&month, 6, .photo, cell: "memo", day: nil)
        var week = InkPage(pageId: "w-2028-02-14")
        paste(&week, 7, .pdf, day: "2028-02-15")
        let gone = PaperItemEdit.remove(ids: [String(format: "0f0e0d0c-0b0a-4000-8000-%012x", 3)], from: dayPage, now: 1_791_800_000_000)
        let table: [(String, [InkPage], DayContents)] = [
            ("2028-02-14", [dayPage, month, week], DayContents(photos: 2, pdfs: 1, labels: 2)),
            ("2028-02-15", [dayPage, month, week], DayContents(pdfs: 1)),
            ("2028-02-14", [gone, month, week], DayContents(photos: 2, pdfs: 1, labels: 1)),
            ("2028-02-16", [dayPage, month, week], DayContents()),
            ("2028-02-14", [], DayContents()),
        ]
        for (day, pages, expected) in table {
            XCTAssertEqual(make(day, pages: pages), expected, day)
        }
    }

    func testEverythingTogetherAndTheEmptyDay() {
        var dayPage = InkPage(pageId: "d-2028-02-14")
        dayPage.add(stroke(1, cell: .grid))
        paste(&dayPage, 2, .photo, day: "2028-02-14")
        let events = [event("e", allDay: false, at(14, 9), at(14, 10)), event("a", allDay: true, at(14, 0), at(15, 0))]
        let c = make("2028-02-14", events: events, pages: [dayPage])
        XCTAssertEqual(c, DayContents(timedEvents: 1, allDayEvents: 1, inkPageIds: ["d-2028-02-14"], photos: 1))
        XCTAssertFalse(c.isEmpty)
        XCTAssertTrue(make("2028-02-20", events: events, pages: [dayPage]).isEmpty)
        XCTAssertEqual(make("2028-2-14", events: events, pages: [dayPage]), DayContents(), "a day not written YYYY-MM-DD")
        XCTAssertEqual(make("2028-02-30", events: events, pages: [dayPage]), DayContents(), "a day that does not exist")
        // The contract's form (no calendar: the device's) gives the same counts for what does not depend on the time zone.
        XCTAssertEqual(DayContents.make(day: "2028-02-14", events: [], pages: [dayPage]).inkPageIds, ["d-2028-02-14"])
    }
}
