import XCTest
import Foundation
import CoreGraphics
import InkModel

/// 1.8 (docs/R1_8_CONTRACT.md §1.5 row 6, §3.11, §5.4, RF-50, 0r-68): `DayContents.inkPageIds` reads the four new pages by the
/// same rule as the cards (the old four keep their answers), `WeekStartImpact.weekPages` counts the week bands, and the
/// week column of `InkGather` is the one of 1.7's items.
final class DayContentsReliefTests: XCTestCase {
    private let colW = PaperSpec.weekColumnWidth
    private let ec = "ec-" + String(repeating: "5a", count: 16)

    private func stroke(_ n: Int, cell: String, x: CGFloat = 20) -> InkStroke {
        let points = (0..<3).map { InkPoint(x: x + CGFloat($0), y: 30, dtMs: $0 * 16, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", n), cell: CellKey(raw: cell), tool: .pen, color: "#1f2937",
                         t: 1_800_000_000_000, dev: "tests", points: points)
    }

    private func page(_ id: String, _ strokes: [InkStroke]) -> InkPage {
        var p = InkPage.empty(pageId: id)
        for s in strokes { p.add(s, at: 1_800_000_000_000) }
        return p
    }

    private func inkPages(_ day: String, _ pages: [InkPage]) -> [String] {
        DayContents.make(day: day, events: [], pages: pages).inkPageIds
    }

    func testTheFourNewPages() {
        let pages = [
            page("wa-2027-03-01", [stroke(1, cell: "band:2027-03-03"), stroke(2, cell: "band:2027-03-09"), stroke(3, cell: "band")]),
            page("da-2027-03-04", [stroke(4, cell: "band")]),
            page("dc-2027-03-05", [stroke(5, cell: "note")]),
            page(ec, [stroke(6, cell: "note:2027-03-06"), stroke(7, cell: "note")]),
            page("wb-2027-03-01", [stroke(8, cell: "band:2027-03-03")]),
            page("db-2027-03-04", [stroke(9, cell: "band")]),
        ]
        XCTAssertEqual(inkPages("2027-03-03", pages), ["wa-2027-03-01"])
        XCTAssertEqual(inkPages("2027-03-09", pages), [], "a cell outside the band's week is no day's")
        XCTAssertEqual(inkPages("2027-03-04", pages), ["da-2027-03-04"])
        XCTAssertEqual(inkPages("2027-03-05", pages), ["dc-2027-03-05"])
        XCTAssertEqual(inkPages("2027-03-06", pages), [ec])
        XCTAssertEqual(inkPages("2027-03-07", pages), [])
        // Empty or erased pages hold nothing.
        var erased = page("dc-2027-03-05", [stroke(5, cell: "note")])
        erased.remove(ids: erased.liveStrokeIds, at: 1_800_000_001_000)
        XCTAssertEqual(inkPages("2027-03-05", [erased, page("da-2027-03-05", [])]), [])
    }

    func testTheOldFourKeepTheirAnswers() {
        let pages = [
            page("d-2027-03-03", [stroke(1, cell: "extra")]),
            page("w-2027-03-01", [stroke(2, cell: "grid", x: 64 + 2.5 * colW), stroke(3, cell: "extra", x: 64 + 3.5 * colW)]),
            page("m1-2027-03", [stroke(4, cell: "2027-03-03"), stroke(5, cell: "memo")]),
            page("y-2027", [stroke(6, cell: "03-03")]),
        ]
        XCTAssertEqual(inkPages("2027-03-03", pages), ["d-2027-03-03", "m1-2027-03", "w-2027-03-01", "y-2027"])
        XCTAssertEqual(inkPages("2027-03-04", pages), [], "the week memo is no day's")
        // DayContents and the table of the slabs give the same pages for every day (one rule).
        let table = ReliefDayTable(reading: pages)
        for d in 1...7 {
            let key = DayKey(year: 2027, month: 3, day: d)
            XCTAssertEqual(table.day(key, weekStart: .monday).inkPageIds, inkPages(key.description, pages), key.description)
        }
    }

    /// RF-31 / §1.6 6: the slabs' table, `DayContents` and the day card count the same pages (one rule), old and new forms,
    /// with pages of one week form.
    func testTheTableDayContentsAndTheCardAgree() {
        var month = page("m1-2027-03", [stroke(1, cell: "2027-03-03"), stroke(2, cell: "memo")])
        let photo = PaperItem(id: "0f0e0d0c-0b0a-4000-8000-000000000001", kind: .photo, cell: "2027-03-03", rect: CGRect(x: 4, y: 4, width: 40, height: 30),
                              t: 1_800_000_000_001, day: "2027-03-03", img: String(repeating: "ab", count: 32))
        month = PaperItemEdit.add(photo.jsonValue, id: photo.id, to: month, now: photo.t)
        let pages = [
            month,
            page("y-2027", [stroke(3, cell: "03-04")]),
            page("w-2027-03-01", [stroke(4, cell: "grid", x: 64 + 2.5 * colW), stroke(5, cell: "grid", x: 30)]),
            page("d-2027-03-05", [stroke(6, cell: "grid")]),
            page("wa-2027-03-01", [stroke(7, cell: "band:2027-03-06")]),
            page("da-2027-03-07", [stroke(8, cell: "band")]),
            page("dc-2027-03-03", [stroke(9, cell: "note")]),
            page(ec, [stroke(10, cell: "note:2027-03-04")]),
        ]
        let table = ReliefDayTable(reading: pages)
        let gathered = pages.map { p in
            InkGather.Page(pageId: p.pageId, strokes: p.liveStrokes.map { InkGather.Stroke(id: $0.id, cell: $0.cell, bounds: $0.paperBounds(cellOrigin: .zero)) })
        }
        var seen = 0
        for d in 1...8 {
            let key = DayKey(year: 2027, month: 3, day: d)
            let contents = DayContents.make(day: key.description, events: [], pages: pages)
            XCTAssertEqual(table.day(key, weekStart: .monday).inkPageIds, contents.inkPageIds, key.description)
            XCTAssertEqual(table.day(key, weekStart: .monday).items, contents.photos + contents.pdfs + contents.labels, key.description)
            XCTAssertEqual(InkGather.dayCard(key, pages: gathered, opener: .none, weekStart: .monday).inkPageIds, contents.inkPageIds, key.description)
            seen += contents.inkPageIds.count
        }
        XCTAssertEqual(seen, 9, "every page is some day's (the week page twice: March 1 and 3)")
    }

    func testTheWeekColumnIsTheOneOfTheItems() {
        // `PaperItems.day(pageId:cell:rect:)` is 1.7's week column of an item; InkGather's must give the same day.
        var x: CGFloat = -40
        while x <= 1450 {
            let rect = CGRect(x: x - 5, y: 100, width: 10, height: 10)
            let itemDay = PaperItems.day(pageId: "w-2027-03-01", cell: "grid", rect: rect)
            let inkDay = DayKey(year: 2027, month: 3, day: 1).adding(days: InkGather.weekColumn(atX: x)).description
            XCTAssertEqual(itemDay, inkDay, "x \(x)")
            x += 7.3
        }
        for edge in 0...7 {
            let x = 64 + CGFloat(edge) * colW
            XCTAssertEqual(PaperItems.day(pageId: "w-2027-03-01", cell: "grid", rect: CGRect(x: x - 1, y: 0, width: 2, height: 2)),
                           DayKey(year: 2027, month: 3, day: 1).adding(days: InkGather.weekColumn(atX: x)).description, "edge \(edge)")
        }
    }

    func testTheWeekBandsCountInTheWeekStartsPages() {
        let counts = WeekStartImpact.weekPages(["w-2027-03-01", "wa-2027-03-01", "wa-2027-02-28", "wa-2027-03-03", "da-2027-03-01", "dc-2027-02-28",
                                                "wb-2027-03-01", ec])
        XCTAssertEqual(counts.monday, 2)
        XCTAssertEqual(counts.sunday, 1, "only Monday and Sunday bands; da-, dc-, ec- and wb- are not week pages")
        // The 1.2 answers are the same.
        let old = WeekStartImpact.weekPages(["w-2026-11-02", "w-2026-11-09", "w-2026-11-01", "w-2026-11-04", "wb-2026-11-02", "m1-2026-11", "d-2026-11-01", "y-2026", "w-2026-13-01", ""])
        XCTAssertEqual([old.monday, old.sunday], [2, 1])
    }
}
