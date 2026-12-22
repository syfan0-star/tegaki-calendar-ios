import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.11, §5.4, K-4, K-11, RF-18, RF-19, 0r-48): the writable all-day band's page, cells,
/// origins and heights; today's cap is read, never changed.
final class BandInkLayoutTests: XCTestCase {
    private typealias B = BandInkLayout
    private let colW = PaperSpec.weekColumnWidth

    private func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

    private func weekBand(_ first: DayKey) -> AllDayBandLayout {
        AllDayBandLayout.empty(kind: .week, days: (0..<7).map { first.adding(days: $0) })
    }

    func testTheWeekBandsPageAndCells() {
        let monday = weekBand(day(2027, 3, 1))
        XCTAssertEqual(B.pageId(of: monday), "wa-2027-03-01")
        XCTAssertEqual(B.pageId(of: weekBand(day(2027, 2, 28))), "wa-2027-02-28", "K-11: the Sunday form is its own page")
        let cells = B.cells(of: monday)
        XCTAssertEqual(cells.map(\.key.raw), (1...7).map { String(format: "band:2027-03-%02d", $0) })
        XCTAssertEqual(cells.map(\.day), monday.days)
        for (i, cell) in cells.enumerated() {
            XCTAssertEqual(cell.origin.x, 64 + CGFloat(i) * colW, accuracy: 1e-9, "the column's left edge")
            XCTAssertEqual(cell.origin.y, 0, "the band's top")
            XCTAssertEqual(cell.width, colW, accuracy: 1e-9)
        }
        XCTAssertEqual(cells.last!.origin.x + cells.last!.width, 1400, accuracy: 1e-9, "the last column reaches the paper's edge")
        XCTAssertFalse(cells.contains { $0.key.raw.hasPrefix("allday") }, "K-1")
        XCTAssertEqual(B.origin(of: CellKey(raw: "band:2027-03-04"), band: monday)!.x, 64 + 3 * colW, accuracy: 1e-9)
        XCTAssertNil(B.origin(of: CellKey(raw: "band:2027-03-08"), band: monday))
        XCTAssertNil(B.origin(of: CellKey(raw: "band"), band: monday))
    }

    func testTheDayBand() {
        let band = AllDayBandLayout.empty(kind: .day, days: [day(2027, 3, 2)])
        XCTAssertEqual(B.pageId(of: band), "da-2027-03-02")
        let cells = B.cells(of: band)
        XCTAssertEqual(cells.count, 1)
        XCTAssertEqual(cells[0].key.raw, "band")
        XCTAssertEqual(cells[0].origin, CGPoint(x: 72, y: 0))
        XCTAssertEqual(cells[0].width, 928, "to the paper's right edge, past the memo column")
        XCTAssertEqual(B.inkCell(forCenterX: 900, band: band)?.key.raw, "band")
        XCTAssertEqual(B.inkCell(forCenterX: 10, band: band)?.key.raw, "band")
    }

    func testAnEmptyBandHasNoPage() {
        let band = AllDayBandLayout.empty(kind: .week, days: [])
        XCTAssertNil(B.pageId(of: band))
        XCTAssertEqual(B.cells(of: band), [])
        XCTAssertNil(B.inkCell(forCenterX: 100, band: band))
    }

    func testTheCellOfALineIsTheNearestColumn() {
        let band = weekBand(day(2027, 3, 1))
        XCTAssertEqual(B.inkCell(forCenterX: 64 + colW, band: band)?.key.raw, "band:2027-03-02", "a column's left edge is that column")
        XCTAssertEqual(B.inkCell(forCenterX: 64 + colW - 0.01, band: band)?.key.raw, "band:2027-03-01")
        XCTAssertEqual(B.inkCell(forCenterX: 20, band: band)?.key.raw, "band:2027-03-01", "the 「終日」 label is the first column")
        XCTAssertEqual(B.inkCell(forCenterX: 3000, band: band)?.key.raw, "band:2027-03-07")
        XCTAssertNil(B.inkCell(forCenterX: .nan, band: band))
        // The same column as today's double tap reads (AllDayBandLayout.day(atPaperX:)) inside the paper.
        var x: CGFloat = 64
        while x <= 1400 {
            XCTAssertEqual(B.inkCell(forCenterX: x, band: band)?.day, band.day(atPaperX: x), "x \(x)")
            x += 13.7
        }
    }

    func testTheWritableRowsHeight() {
        XCTAssertEqual(B.minWritablePoints, 48)
        XCTAssertEqual(B.growStepPoints, 24)
        XCTAssertEqual(B.maxGrowPoints, 144)
        XCTAssertEqual(B.maxWritablePoints, 192)
        XCTAssertEqual(B.writableHeight(inkBottom: nil), 48, "no handwriting: 48")
        XCTAssertEqual(B.writableHeight(inkBottom: 0), 48)
        XCTAssertEqual(B.writableHeight(inkBottom: 36), 48, "36 + 12 = 48: still inside")
        XCTAssertEqual(B.writableHeight(inkBottom: 36.1), 72, "near the bottom: one step")
        XCTAssertEqual(B.writableHeight(inkBottom: 60), 72)
        XCTAssertEqual(B.writableHeight(inkBottom: 60.1), 96)
        XCTAssertEqual(B.writableHeight(inkBottom: 180), 192)
        XCTAssertEqual(B.writableHeight(inkBottom: 5000), 192, "at most +144")
        XCTAssertEqual(B.writableHeight(inkBottom: .infinity), 48)
        var last: CGFloat = 0
        var bottom: CGFloat = 0
        while bottom < 300 {
            let h = B.writableHeight(inkBottom: bottom)
            XCTAssertGreaterThanOrEqual(h, last, "never shrinks as the writing goes down")
            XCTAssertEqual((h - 48).truncatingRemainder(dividingBy: 24), 0, "in steps of 24")
            last = h
            bottom += 1.5
        }
    }

    func testTheBandsMetricsKeepTodaysCap() {
        XCTAssertEqual(AllDayBandMetrics.heightCap, 0.35, "read, not changed")
        // No events: today's band is 0 high; the writable row still shows (P-7).
        let empty = B.metrics(kind: .week, laneCount: 0, zoom: 1, pageHeight: 1000, inkBottomLu: nil)
        XCTAssertEqual(empty.bars.contentHeight, 0)
        XCTAssertEqual(empty.writable, 48)
        XCTAssertEqual(empty.writableTop, 0)
        XCTAssertEqual(empty.contentHeight, 48)
        XCTAssertEqual(empty.visibleHeight, 48)
        XCTAssertFalse(empty.scrollsInside)
        // Two lanes at zoom 1: 3 + 2 × 22 + 3 + 4 = 54 of bars, the writable row below them.
        let two = B.metrics(kind: .week, laneCount: 2, zoom: 1, pageHeight: 1000, inkBottomLu: nil)
        XCTAssertEqual(two.bars, AllDayBandMetrics.metrics(kind: .week, laneCount: 2, zoom: 1, pageHeight: 1000), "today's lanes as they are")
        XCTAssertEqual(two.bars.contentHeight, 54)
        XCTAssertEqual(two.writableTop, 54)
        XCTAssertEqual(two.contentHeight, 102)
        // The handwriting is lu from the band's top: 100 lu at zoom 1 is 46 pt into the writable row (54 + 46 + 12 > 102).
        XCTAssertEqual(B.metrics(kind: .week, laneCount: 2, zoom: 1, pageHeight: 1000, inkBottomLu: 100).writable, 72)
        // At zoom 2 the same 100 lu is 200 pt from the top: the row grows more.
        let zoomed = B.metrics(kind: .week, laneCount: 2, zoom: 2, pageHeight: 1000, inkBottomLu: 100)
        XCTAssertEqual(zoomed.bars.contentHeight, 3 + 2 * 44 + 6 + 4)
        XCTAssertEqual(zoomed.writable, 120)
        // The whole band stays under 35 % of the page and scrolls inside beyond it.
        let tall = B.metrics(kind: .week, laneCount: 8, zoom: 1, pageHeight: 600, inkBottomLu: 1000)
        XCTAssertEqual(tall.visibleHeight, floor(0.35 * 600))
        XCTAssertTrue(tall.scrollsInside)
        XCTAssertEqual(tall.contentHeight, tall.bars.contentHeight + 192)
        // Broken inputs: zoom 1, height 0.
        let broken = B.metrics(kind: .day, laneCount: -3, zoom: .nan, pageHeight: .nan, inkBottomLu: .nan)
        XCTAssertEqual(broken.writable, 48)
        XCTAssertEqual(broken.visibleHeight, 0)
    }
}
