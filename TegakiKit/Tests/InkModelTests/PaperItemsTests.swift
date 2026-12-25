import XCTest
import Foundation
import CoreGraphics
import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.3, §5.4; 0q-22, 0q-46): gathering the items of pages (`PaperItems`): the draw order, the
/// items of a day, the items over a rect, the rect moved inside the owner page's paper (the four kinds of cell, the month's
/// edge, the week memo), the bottom of the growing memo and the cap of 30. RI-5 and RI-24 fail here.
final class PaperItemsTests: XCTestCase {
    private let sha = String(repeating: "ab", count: 32)

    private static let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private static let layoutNow = Date(timeIntervalSince1970: 1_790_000_000)

    private func id(_ n: Int) -> String {
        String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n)
    }

    private func item(_ n: Int, kind: PaperItemKind = .photo, cell: String = "grid", rect: CGRect = CGRect(x: 10, y: 10, width: 100, height: 80),
                      t: Int64 = 1_791_700_000_000, day: String? = nil) -> PaperItem {
        PaperItem(id: id(n), kind: kind, cell: cell, rect: rect, t: t, dev: "tests", day: day,
                  img: kind == .text ? nil : sha, text: kind == .text ? "label \(n)" : nil)
    }

    private func page(_ pageId: String, _ items: [PaperItem], deleted: [String: Int] = [:]) -> InkPage {
        var page = InkPage(pageId: pageId)
        for item in items {
            page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
        }
        page.remove(ids: Array(deleted.keys), at: deleted.values.max() ?? 0)
        return page
    }

    private func month(_ weekStart: WeekStart = .monday, ink: [CellKey: CGFloat] = [:]) -> MonthPageLayout {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2028, month: 2), events: [], inkBottoms: ink, now: Self.layoutNow,
                                                  calendar: Self.tokyo, weekStart: weekStart))
    }

    private func week(freeMemo: Bool = true, ink: [CellKey: CGFloat] = [:]) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(year: 2028, month: 2, day: 7), events: [], inkBottoms: ink, now: Self.layoutNow,
                                                calendar: Self.tokyo, freeMemo: freeMemo))
    }

    private func day(ink: [CellKey: CGFloat] = [:]) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: DayKey(year: 2028, month: 2, day: 14), events: [], inkBottoms: ink, now: Self.layoutNow,
                                              calendar: Self.tokyo))
    }

    // MARK: - Order

    func testTheOrderIsTThenId() {
        let items = [item(3, t: 30), item(1, t: 50), item(2, t: 30), item(4, t: 10)]
        let p = page("d-2028-02-14", items)
        XCTAssertEqual(PaperItems.items(in: p).map(\.id), [id(4), id(2), id(3), id(1)], "bottom first: t, then id")
        XCTAssertTrue(PaperItems.drawsBefore(item(2, t: 30), item(3, t: 30)))
        XCTAssertFalse(PaperItems.drawsBefore(item(3, t: 30), item(2, t: 30)))
    }

    func testOnlyTheLiveItemsThatReadAreGathered() {
        var p = page("d-2028-02-14", [item(1), item(2)])
        p = PaperItemEdit.remove(ids: [id(2)], from: p, now: 1_791_700_000_100)
        p.unknownStrokes[id(3)] = .object(["id": .string(id(3)), "tool": .string("photo"), "cell": .string("grid")]) // no rect: not read
        p.unknownStrokes[id(4)] = .object(["id": .string(id(4)), "tool": .string("sticker"), "cell": .string("grid")]) // another tool
        XCTAssertEqual(PaperItems.items(in: p).map(\.id), [id(1)])
        XCTAssertEqual(PaperItems.count(in: p), 1)
    }

    // MARK: - The items of a day

    func testTheItemsOfADay() {
        let monthPage = page("m1-2028-02", [item(1, cell: "2028-02-14", t: 5, day: "2028-02-14"), item(2, cell: "memo", t: 6),
                                            item(3, cell: "2028-02-15", t: 7, day: "2028-02-15")])
        let weekPage = page("w-2028-02-14", [item(4, t: 4, day: "2028-02-14"), item(5, cell: "extra", t: 8)])
        let dayPage = page("d-2028-02-14", [item(6, kind: .text, t: 9, day: "2028-02-14"), item(7, kind: .pdf, cell: "extra", t: 3, day: "2028-02-14")],
                           deleted: [:])
        let gone = PaperItemEdit.remove(ids: [id(6)], from: dayPage, now: 100)
        let pages = [monthPage, weekPage, dayPage]
        XCTAssertEqual(PaperItems.items(on: "2028-02-14", pages: pages).map(\.id), [id(7), id(4), id(1), id(6)], "every page's, by t")
        XCTAssertEqual(PaperItems.items(on: "2028-02-15", pages: pages).map(\.id), [id(3)])
        XCTAssertEqual(PaperItems.items(on: "2028-02-14", pages: [monthPage, weekPage, gone]).map(\.id), [id(7), id(4), id(1)], "a deleted item is gone")
        XCTAssertEqual(PaperItems.items(on: "2028-02-16", pages: pages), [], "an item without day is on no day")
    }

    // MARK: - The items over a rect

    func testTheItemsOverARect() {
        let layout = day()
        let p = page("d-2028-02-14", [item(1, rect: CGRect(x: 100, y: 100, width: 100, height: 100)),
                                      item(2, rect: CGRect(x: 150, y: 150, width: 100, height: 100), t: 1_791_700_000_001),
                                      item(3, cell: "extra", rect: CGRect(x: 100, y: 100, width: 100, height: 100)),
                                      item(4, rect: CGRect(x: 960, y: 500, width: 100, height: 100))])
        XCTAssertEqual(PaperItems.items(in: p, layout: layout, intersecting: CGRect(x: 160, y: 160, width: 20, height: 20)).map(\.id), [id(1), id(2)])
        XCTAssertEqual(PaperItems.items(in: p, layout: layout, intersecting: CGRect(x: 120, y: 2520, width: 10, height: 10)).map(\.id), [id(3)],
                       "the memo's item in paper coordinates (its cell starts at 2,400)")
        XCTAssertEqual(PaperItems.items(in: p, layout: layout, intersecting: CGRect(x: 905, y: 550, width: 10, height: 10)).map(\.id), [id(4)],
                       "an item reaching past the page is found where it is drawn (moved inside)")
        XCTAssertEqual(PaperItems.items(in: p, layout: layout, intersecting: CGRect(x: 600, y: 1200, width: 10, height: 10)), [])
        XCTAssertEqual(PaperItems.items(in: p, layout: layout, intersecting: CGRect(x: CGFloat.nan, y: 0, width: 10, height: 10)), [])
        // On a week without its memo the memo's item is not drawn, so not found.
        let w = page("w-2028-02-07", [item(5, cell: "extra", rect: CGRect(x: 10, y: 10, width: 100, height: 100))])
        XCTAssertEqual(PaperItems.items(in: w, layout: week(freeMemo: false), intersecting: CGRect(x: 0, y: 0, width: 1400, height: 9000)), [])
        XCTAssertEqual(PaperItems.items(in: w, layout: week(), intersecting: CGRect(x: 0, y: 1920, width: 1400, height: 200)).map(\.id), [id(5)])
    }

    // MARK: - Moved inside the owner page's paper (RI-5)

    func testARectInsideThePageIsKept() {
        let r = CGRect(x: 20, y: 20, width: 160, height: 120)
        XCTAssertEqual(PaperItems.clamped(r, cell: "2028-02-10", layout: month()), r)
        XCTAssertEqual(PaperItems.clamped(r, cell: "grid", layout: week()), r)
        XCTAssertEqual(PaperItems.clamped(r, cell: "extra", layout: day()), r)
        let overCell = CGRect(x: 150, y: 100, width: 160, height: 120)
        XCTAssertEqual(PaperItems.clamped(overCell, cell: "2028-02-10", layout: month()), overCell, "only the page's edge stops an item, not its cell's")
    }

    func testTheMonthsDayCellAndEdges() {
        let m = month()
        XCTAssertEqual(m.size, CGSize(width: 1400, height: 7050))
        XCTAssertEqual(m.cells[.day(DayKey(year: 2028, month: 2, day: 13))]?.origin, CGPoint(x: 1200, y: 175))
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 150, y: 20, width: 100, height: 80), cell: "2028-02-13", layout: m),
                       CGRect(x: 100, y: 20, width: 100, height: 80), "past the right edge: moved left")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: -30, y: -20, width: 100, height: 80), cell: "2028-01-31", layout: m),
                       CGRect(x: 0, y: 0, width: 100, height: 80), "past the top-left corner: moved in")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 10, y: 5980, width: 100, height: 50), cell: "memo", layout: m),
                       CGRect(x: 10, y: 5950, width: 100, height: 50), "past the memo's bottom: moved up")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 0, y: 0, width: 2800, height: 1000), cell: "memo", layout: m),
                       CGRect(x: 0, y: 0, width: 1400, height: 500), "larger than the paper: made smaller, keeping its ratio")
        let sunday = month(.sunday)
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 150, y: 50, width: 100, height: 140), cell: "2028-03-11", layout: sunday),
                       CGRect(x: 100, y: 50, width: 100, height: 140), "the Sunday grid's last cell")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 150, y: 50, width: 100, height: 140), cell: "2028-03-11", layout: m),
                       CGRect(x: 150, y: 50, width: 100, height: 140), "on the Monday grid 2028-03-11 is not at the edge")
    }

    func testTheWeekGridAndItsMemo() {
        let w = week()
        XCTAssertEqual(w.cells[.extra]?.minY, 1920)
        XCTAssertEqual(PaperItems.clamped(CGRect(x: -20, y: 100, width: 100, height: 80), cell: "grid", layout: w),
                       CGRect(x: 0, y: 100, width: 100, height: 80), "past the time gutter's left edge")
        let bottom = w.size.height - 1920
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 1350, y: bottom - 10, width: 100, height: 50), cell: "extra", layout: w),
                       CGRect(x: 1300, y: bottom - 50, width: 100, height: 50), "the week memo's bottom-right corner")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 1350, y: 10, width: 100, height: 50), cell: "extra", layout: week(freeMemo: false)),
                       CGRect(x: 1350, y: 10, width: 100, height: 50), "no week memo on the layout: left as it is")
    }

    func testTheDayGridAndItsMemo() {
        let d = day()
        XCTAssertEqual(d.size, CGSize(width: 1000, height: 8400))
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 950, y: 2380, width: 100, height: 50), cell: "grid", layout: d),
                       CGRect(x: 900, y: 2380, width: 100, height: 50), "the grid's item may reach into the memo below, not past the side")
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 10, y: -40, width: 100, height: 50), cell: "grid", layout: d),
                       CGRect(x: 10, y: 0, width: 100, height: 50))
        XCTAssertEqual(PaperItems.clamped(CGRect(x: -5, y: 5990, width: 100, height: 50), cell: "extra", layout: d),
                       CGRect(x: 0, y: 5950, width: 100, height: 50))
        // Taller ink makes the memo taller, and the paper with it.
        let tall = day(ink: [.extra: 7000])
        XCTAssertEqual(PaperItems.clamped(CGRect(x: 10, y: 6900, width: 100, height: 50), cell: "extra", layout: tall),
                       CGRect(x: 10, y: 6900, width: 100, height: 50))
    }

    func testWhatCannotBeClampedIsLeft() {
        let r = CGRect(x: 10, y: 10, width: 100, height: 80)
        XCTAssertEqual(PaperItems.clamped(r, cell: "2026-01-01", layout: month()), r, "a cell the layout does not have")
        let nan = CGRect(x: CGFloat.nan, y: 10, width: 100, height: 80)
        XCTAssertTrue(PaperItems.clamped(nan, cell: "grid", layout: day()).origin.x.isNaN)
        let flat = CGRect(x: 2000, y: 10, width: 0, height: 80)
        XCTAssertEqual(PaperItems.clamped(flat, cell: "grid", layout: day()), flat)
    }

    func testTheDrawnRectIsTheClampedRectInPaperCoordinates() throws {
        let d = day()
        let reaching = item(1, cell: "extra", rect: CGRect(x: 950, y: 100, width: 100, height: 80))
        XCTAssertEqual(PaperItems.paperRect(of: reaching, layout: d), CGRect(x: 900, y: 2500, width: 100, height: 80))
        XCTAssertNil(PaperItems.paperRect(of: item(2, cell: "extra"), layout: week(freeMemo: false)))
        // The 1.3 fixture's photo reaches past the left edge (x −80): drawn inside, its JSON unchanged.
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Fixtures/compat-span/w-2026-12-07.photo-text-neighbor.json")
        let data = try Data(contentsOf: folder)
        let page = try InkPageCodec.decode(data)
        let w = WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(year: 2026, month: 12, day: 7), events: [], inkBottoms: page.inkBottoms(),
                                                        now: Self.layoutNow, calendar: Self.tokyo, freeMemo: true))
        for it in PaperItems.items(in: page) {
            let drawn = try XCTUnwrap(PaperItems.paperRect(of: it, layout: w))
            XCTAssertGreaterThanOrEqual(drawn.minX, 0)
            XCTAssertLessThanOrEqual(drawn.maxX, w.size.width)
        }
        XCTAssertEqual(try InkPageCodec.encode(page), data)
    }

    // MARK: - The bottom of the growing memo (RI-24)

    func testTheBottomOfTheItemsInTheMemo() {
        let p = page("d-2028-02-14", [item(1, cell: "extra", rect: CGRect(x: 10, y: 100, width: 100, height: 200)),
                                      item(2, cell: "extra", rect: CGRect(x: 10, y: 50, width: 100, height: 120)),
                                      item(3, cell: "grid", rect: CGRect(x: 10, y: 2000, width: 100, height: 300))])
        XCTAssertEqual(PaperItems.bottom(of: p, layout: day()), 300, "the memo's items only (the grid's is not the memo's)")
        XCTAssertNil(PaperItems.bottom(of: page("d-2028-02-14", [item(3)]), layout: day()), "no item in the memo")
        XCTAssertNil(PaperItems.bottom(of: InkPage(pageId: "d-2028-02-14"), layout: day()))
        let deep = page("d-2028-02-14", [item(4, cell: "extra", rect: CGRect(x: 10, y: 6400, width: 100, height: 200))])
        XCTAssertEqual(PaperItems.bottom(of: deep, layout: day()), 6600, "the stored rect: what the memo has to hold")
        let w = page("w-2028-02-07", [item(5, cell: "extra", rect: CGRect(x: 10, y: 40, width: 100, height: 60))])
        XCTAssertEqual(PaperItems.bottom(of: w, layout: week()), 100)
        XCTAssertNil(PaperItems.bottom(of: w, layout: week(freeMemo: false)), "a week without its memo")
        let m = page("m1-2028-02", [item(6, cell: "memo", rect: CGRect(x: 10, y: 400, width: 100, height: 60)),
                                    item(7, cell: "2028-02-10", rect: CGRect(x: 10, y: 100, width: 100, height: 60), day: "2028-02-10")])
        XCTAssertEqual(PaperItems.bottom(of: m, layout: month()), 460, "the month's memo (for its PDF; the screen does not grow it, 0q-46)")
        let negative = page("d-2028-02-14", [item(8, cell: "extra", rect: CGRect(x: 10, y: -300, width: 100, height: 100))])
        XCTAssertEqual(PaperItems.bottom(of: negative, layout: day()), 0, "never below 0")
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2028, events: [], inkBottoms: [:], now: Self.layoutNow, calendar: Self.tokyo))
        XCTAssertNil(PaperItems.bottom(of: page("y-2028", [item(9, cell: "02-14")]), layout: year))
    }

    // MARK: - The cap

    func testTheCapIs30() {
        XCTAssertEqual(PaperItems.maxPerPage, 30)
        let full = page("d-2028-02-14", (1...30).map { item($0, t: 1_791_700_000_000 + Int64($0)) })
        XCTAssertEqual(PaperItems.count(in: full), 30)
        XCTAssertEqual(PaperItems.room(in: full), 0)
        XCTAssertEqual(PaperItems.room(in: page("d-2028-02-14", [item(1)])), 29)
        XCTAssertEqual(full.budgetCount, 30, "the items count in the stroke budget (K-9)")
    }
}
