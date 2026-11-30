@_spi(SpanLedger) import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §3.5, §3.7, §3.9, §5.4 row P, §5.7 MP5; question 5, 0h-7; role P): a month's rows no
// longer grow with handwriting (`FixedRows`), so a grid stroke written past its row's bottom overlaps the row below and, from
// the last week (or an upper week deep enough, §3.7's A4), the memo. Before 1.4.4 the row grew under it and `memo.minY` with
// it, so every grid stroke was in the month's PDF; to keep it so, the month's PDF counts how deep this page's own grid strokes
// reach below the separator line (`PDFPageRenderer.gridMemoBottom`) as it counts the memo's handwriting: the rectangle runs to
// `memo.minY` + `PaperGrowth.exportTailHeight` of the deepest of the memo's own, the neighbours' coming in and the grid's
// reaching in (1.1.1's rule), at most the paper's bottom. Nothing reaching below the separator line: 1.4.3's rectangle (copied
// below, `frozen143MonthRect`), on the one page and on a joined month. The year's PDF stays its whole paper, which ends at the
// 31st's row (§3.5).
//
// Over `CalendarRootScreen.makePaper` (the one-page path, `FixedRows` included) and a live `SpanSession` (`SessionTestBed`,
// `JoinedLedgerStandIn`), the 11-inch iPad in portrait around 11/16/2026: November 2026 is six rows of 175 lu on either week
// start, its separator line at 1,050. A stroke's bottom is its points' lowest y + 1.75 (the 3.5 lu nib).
//
// With `TEGAKI_FIXED_ROWS_SHOT_OUT` the PDF of the overflow sample's month (`--screenshot-overflow`, §6.5) is kept there as
// `fixed-rows-pdf-month.pdf`, before any check that needs 1.4.4's rows (the shape of PDFMonthYearTests'
// `TEGAKI_SPAN_MY_SHOT_OUT`), so the same test gives the "before" PDF on a tree whose `FixedRows` hands every depth.

@MainActor
final class PDFFixedRowsTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!

    /// Records what `TransferGuard` refuses (its default stops a Debug build).
    private final class Recorder {
        var lines: [String] = []
    }

    private var recorder = Recorder()
    private var savedRefused: ((String) -> Void)?

    private let november = YearMonth(year: 2026, month: 11)
    private let nov = "m1-2026-11"
    private let dec = "m1-2026-12"
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    /// November's 25th: the 5th row on a Monday week (11/23–11/29, its top at 700), the 3rd column (x 400).
    private let nov25 = DayKey(year: 2026, month: 11, day: 25)
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let plainGrid: CGFloat = 1_050

    override func setUp() async throws {
        bed = try SessionTestBed("PDFFixedRowsTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        let recorder = Recorder()
        self.recorder = recorder
        savedRefused = TransferGuard.onRefused
        TransferGuard.onRefused = { recorder.lines.append($0) }
    }

    override func tearDown() async throws {
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        XCTAssertEqual(recorder.lines, [], "every page passes the door")
        SpanSession.onFault = savedOnFault
        if let hook = savedRefused {
            TransferGuard.onRefused = hook
        }
        bed?.tearDown()
        bed = nil
    }

    // MARK: - Helpers

    /// A pen stroke of `cell` through `points` (cell-relative), 3.5 lu wide.
    private func stroke(_ id: String, cell: CellKey, _ points: [CGPoint], t: Int = 1_790_000_001_000) -> InkStroke {
        let ink = points.enumerated().map { i, p in
            InkPoint(x: p.x, y: p.y, dtMs: i * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, points: ink)
    }

    /// The points of the straight line from `a` to `b`, `count` of them.
    private func line(_ a: CGPoint, _ b: CGPoint, count: Int = 12) -> [CGPoint] {
        (0..<count).map { i in
            let t = CGFloat(i) / CGFloat(count - 1)
            return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        }
    }

    /// The one page's paper (`CalendarRootScreen.makePaper`, as the screen makes it: `FixedRows` included) for `page`'s
    /// handwriting.
    private func paper(_ kind: PageKind, _ page: InkPage, focus: DayKey? = nil, events: [LayoutEvent] = [], weekStart: WeekStart = .monday,
                       at instant: Date? = nil) -> PaperContent {
        CalendarRootScreen.makePaper(kind: kind, focus: focus ?? nov16, events: events, inkBottoms: page.inkBottoms(), now: instant ?? now,
                                     holidays: .japan, weekStart: weekStart)
    }

    private func month(_ paper: PaperContent, file: StaticString = #filePath, line: UInt = #line) throws -> MonthPageLayout {
        guard case .month(let content) = paper else { return try XCTUnwrap(nil, "a month's paper", file: file, line: line) }
        return content.layout
    }

    /// The day in column `column` of November's last row on `weekStart` (Monday: 11/30 … 12/6; Sunday: 12/6 … 12/12).
    private func lastRowDay(_ column: Int, weekStart: WeekStart) throws -> DayKey {
        let row = try XCTUnwrap(MonthLayout.grid(for: november, weekStart: weekStart).allRows.last)
        XCTAssertEqual(row.count, 7)
        return row[column]
    }

    /// 1.4.3's month rectangle (ebf8e8b's `PDFPageRenderer.paperRect`, its month branch, copied): the reference of what the PDF
    /// was before 1.4.4 and still is while no grid stroke reaches below the separator line. Never change it to follow the app.
    private static func frozen143MonthRect(_ paper: PaperContent, page: InkPage, neighborInk: [SpanPDFInk] = []) -> CGRect? {
        guard case .month(let content) = paper else { return nil }
        let memoHasInk = page.liveStrokes.contains { $0.cell.isMemo }
        let incoming = neighborInk.isEmpty ? nil : PDFPageRenderer.neighborMemoBottom(neighborInk, memo: content.layout.memo, pageWidth: content.layout.size.width)
        guard memoHasInk || incoming != nil else { return CGRect(origin: .zero, size: ZoomPolicy.overviewSize(content.layout)) }
        guard let incoming = incoming else {
            let tail = PaperGrowth.exportTailHeight(inkBottom: page.inkBottoms()[.memo] ?? 0)
            return CGRect(x: 0, y: 0, width: content.layout.size.width, height: content.layout.memo.minY + tail)
        }
        let tail = PaperGrowth.exportTailHeight(inkBottom: max(page.inkBottoms()[.memo] ?? 0, incoming))
        return CGRect(x: 0, y: 0, width: content.layout.size.width,
                      height: min(content.layout.memo.minY + tail, content.layout.size.height))
    }

    private struct Bitmap {
        var bytes: [UInt8]
        var width: Int
        var height: Int

        func pixel(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
            let i = (y * width + x) * 4
            guard x >= 0, y >= 0, x < width, y < height, i + 2 < bytes.count else { return (-1, -1, -1) }
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        }

        /// The pixels of x × y that are dark in every channel (below 120: the pen's #1f2937).
        func darkPixels(x: Range<Int>, y: Range<Int>) -> Int {
            var count = 0
            for yy in y {
                for xx in x {
                    let p = pixel(xx, yy)
                    if p.r >= 0, p.r < 120, p.g < 120, p.b < 120 { count += 1 }
                }
            }
            return count
        }
    }

    /// The first page of a PDF at 1 px per point, row 0 at the top (PaperViewTests' reading).
    private func render(pdf data: Data) throws -> Bitmap {
        let provider = try XCTUnwrap(CGDataProvider(data: data as CFData))
        let document = try XCTUnwrap(CGPDFDocument(provider))
        let page = try XCTUnwrap(document.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        let width = Int(box.width.rounded(.up))
        let height = Int(box.height.rounded(.up))
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            ctx.translateBy(x: -box.minX, y: -box.minY)
            ctx.drawPDFPage(page)
        }
        return Bitmap(bytes: bytes, width: width, height: height)
    }

    /// The PDF bytes without what CoreGraphics derives from the clock (PaperSpanTests' `stableBytes`).
    private static func stableBytes(_ data: Data) -> Data {
        guard var text = String(data: data, encoding: .isoLatin1) else { return data }
        for pattern in ["/CreationDate\\s*\\(D:[^)]*\\)", "/ModDate\\s*\\(D:[^)]*\\)", "/ID\\s*\\[[^\\]]*\\]"] {
            text = text.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
        }
        return text.data(using: .isoLatin1) ?? data
    }

    // MARK: - How deep the grid reaches

    /// §2.1, §3.7, §3.9: `gridMemoBottom` is how deep the page's own day-cell strokes reach below the separator line, in lu
    /// from `memo.minY`, the deepest of them, any week: the last week's line 40 lu below its row (41.75 with the nib), §3.7's
    /// A4 (three lines in the 5th row's 25th, the third 370 lu down: 21.75 lu into the memo), an old device's line 1,075 lu
    /// down the last row (901.75). nil for a line inside its cell (its bottom 174.75, 0.25 lu above the separator line), for
    /// the memo's own strokes, for the time grid's key and for a day the month's table on this week start lacks (12/10 is in
    /// Sunday's table only: not drawn on Monday's either).
    func testHowDeepTheGridReachesIntoTheMemo() throws {
        let plain = try month(paper(.month, InkPage.empty(pageId: nov)))
        XCTAssertEqual(plain.rows.map(\.frame.height), Array(repeating: PaperSpec.monthRowBase, count: 6))
        XCTAssertEqual(plain.memo.minY, plainGrid)
        let last = try lastRowDay(2, weekStart: .monday)
        XCTAssertEqual(last, DayKey(year: 2026, month: 12, day: 2))
        XCTAssertEqual(plain.cells[.day(last)]?.minY, 875)
        XCTAssertEqual(plain.cells[.day(nov25)]?.minY, 700)

        func reach(_ strokes: [InkStroke]) -> CGFloat? {
            var page = InkPage.empty(pageId: nov)
            for s in strokes {
                page.add(s)
            }
            return PDFPageRenderer.gridMemoBottom(page, layout: plain)
        }
        let below = stroke("below", cell: .day(last), line(CGPoint(x: 100, y: 120), CGPoint(x: 100, y: 215)))
        XCTAssertEqual(below.bottom, 216.75, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(reach([below])), 41.75, accuracy: 1e-9, "the last week's line, 40 lu + the nib below")
        let a4 = [110, 215, 370].enumerated().map { n, y in
            stroke("a4-\(n + 1)", cell: .day(nov25), line(CGPoint(x: 24, y: CGFloat(y)), CGPoint(x: 170, y: CGFloat(y))), t: 1_790_000_001_000 + n)
        }
        XCTAssertEqual(try XCTUnwrap(reach(a4)), 21.75, accuracy: 1e-9, "§3.7's A4: the 5th row's third line")
        let old = stroke("old", cell: .day(last), line(CGPoint(x: 60, y: 300), CGPoint(x: 90, y: 1_075)))
        XCTAssertEqual(try XCTUnwrap(reach([below, old] + a4)), 901.75, accuracy: 1e-9, "the deepest of them")

        XCTAssertNil(reach([]))
        let inside = stroke("inside", cell: .day(last), line(CGPoint(x: 100, y: 120), CGPoint(x: 100, y: 173)))
        XCTAssertEqual(plain.cells[.day(last)].map { $0.minY + inside.bottom } ?? -1, plainGrid - 0.25, accuracy: 1e-9)
        XCTAssertNil(reach([inside]), "above the separator line")
        XCTAssertNil(reach([stroke("memo", cell: .memo, line(CGPoint(x: 200, y: 300), CGPoint(x: 700, y: 900)))]), "the memo's own")
        XCTAssertNil(reach([stroke("grid", cell: .grid, line(CGPoint(x: 200, y: 900), CGPoint(x: 700, y: 1_400)))]), "not a day's cell")
        let sundayOnly = DayKey(year: 2026, month: 12, day: 10)
        XCTAssertNil(plain.cells[.day(sundayOnly)], "12/10 is not in Monday's table")
        XCTAssertNotNil(try month(paper(.month, InkPage.empty(pageId: nov), weekStart: .sunday)).cells[.day(sundayOnly)])
        XCTAssertNil(reach([stroke("sunday", cell: .day(sundayOnly), line(CGPoint(x: 100, y: 100), CGPoint(x: 100, y: 600)))]), "not drawn here")
        XCTAssertNil(reach([inside, stroke("memo-2", cell: .memo, line(CGPoint(x: 200, y: 300), CGPoint(x: 700, y: 900)))]))
    }

    // MARK: - The one page (MP5)

    /// §3.9, MP5 (the contract's row): the one page's month, its memo empty, with the last week's line reaching 40 lu below
    /// the separator line (41.75 with the nib) — on 1.4.4's paper no row grew under it — goes to `memo.minY` +
    /// `exportTailHeight(40 + 1.75)` (700: 1,750), on either week start; 1.4.3's rectangle would stop at the separator line
    /// (the overview, 1,050) and cut it. The PDF is that tall under its 64 pt heading and holds the line's part below the
    /// separator line.
    func testTheLastWeeksLineIntoTheMemoIsInTheOnePagesPDF() throws {
        for weekStart in WeekStart.allCases {
            let day = try lastRowDay(2, weekStart: weekStart)
            var page = InkPage.empty(pageId: nov)
            page.add(stroke("below", cell: .day(day), line(CGPoint(x: 100, y: 120), CGPoint(x: 100, y: 215))))
            let paper = paper(.month, page, weekStart: weekStart)
            let layout = try month(paper)
            let what = "\(weekStart)"
            XCTAssertEqual(layout.rows.map(\.frame.height), Array(repeating: PaperSpec.monthRowBase, count: 6), "\(what): no row grew")
            XCTAssertEqual(layout.memo.minY, plainGrid, what)
            let cell = try XCTUnwrap(layout.cells[.day(day)], what)
            XCTAssertEqual(cell.minX, 400, what)
            XCTAssertEqual(cell.maxY, plainGrid, what)
            XCTAssertEqual(cell.minY + (page.inkBottoms()[.day(day)] ?? 0), plainGrid + 40 + 1.75, accuracy: 1e-9, what)

            let expected = CGRect(x: 0, y: 0, width: 1_400, height: plainGrid + PaperGrowth.exportTailHeight(inkBottom: 40 + 1.75))
            XCTAssertEqual(expected.height, plainGrid + 700, what)
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page), expected, "\(what): down to the line's tail")
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page, neighborInk: []), expected, what)
            XCTAssertEqual(Self.frozen143MonthRect(paper, page: page), CGRect(x: 0, y: 0, width: 1_400, height: plainGrid),
                           "\(what): 1.4.3's rectangle stops at the separator line")
            XCTAssertEqual(PDFPageRenderer.pageSize(paper, page: page), CGSize(width: 1_400, height: 64 + expected.height), what)

            let data = PDFPageRenderer.render(paper, page: page, title: "2026年11月")
            XCTAssertEqual(Self.stableBytes(data), Self.stableBytes(PDFPageRenderer.render(paper, page: page, title: "2026年11月", neighborInk: [])), what)
            let picture = try render(pdf: data)
            let heading = Int(PDFPageRenderer.headingHeight(paper))
            XCTAssertEqual(heading, 64)
            XCTAssertEqual(picture.height, heading + Int(expected.height), what)
            // The line runs down x 500 (the 3rd column's 400 + 100); PencilKit's curve covers its inner points, down to 1,081.4.
            XCTAssertGreaterThan(picture.darkPixels(x: 495..<506, y: (heading + 1_056)..<(heading + 1_076)), 0, "\(what): the part below the separator line")
            XCTAssertEqual(picture.darkPixels(x: 900..<1_300, y: (heading + 1_056)..<(heading + 1_076)), 0, "\(what): the memo is blank beside it")
        }
    }

    /// §3.7 (A4), §3.9: lines of an upper week deep enough to reach the memo count too ("どの週の物でも"): §3.7's three lines in
    /// the 5th row's 25th (an old device's page whose row had grown to 389.75) — the second over the 6th row, the third 21.75
    /// lu into the memo — make the rectangle 1,050 + 700; the third is drawn below the separator line. A page whose lines
    /// stay above it keeps 1.4.3's overview.
    func testAnUpperWeeksLinesReachingTheMemoAreInThePDF() throws {
        var page = InkPage.empty(pageId: nov)
        for (n, y) in [CGFloat(110), 215, 370].enumerated() {
            page.add(stroke("a4-\(n + 1)", cell: .day(nov25), line(CGPoint(x: 24, y: y), CGPoint(x: 170, y: y)), t: 1_790_000_001_000 + n))
        }
        let paper = paper(.month, page)
        let layout = try month(paper)
        XCTAssertEqual(layout.memo.minY, plainGrid, "no row grew")
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page), CGRect(x: 0, y: 0, width: 1_400, height: plainGrid + 700))
        XCTAssertEqual(Self.frozen143MonthRect(paper, page: page)?.height, plainGrid)
        let picture = try render(pdf: PDFPageRenderer.render(paper, page: page, title: "2026年11月"))
        let heading = Int(PDFPageRenderer.headingHeight(paper))
        XCTAssertEqual(picture.height, heading + Int(plainGrid) + 700)
        // The third line at y 700 + 370 = 1,070, x 424 … 570 (its inner points 437 … 557).
        XCTAssertGreaterThan(picture.darkPixels(x: 450..<550, y: (heading + 1_067)..<(heading + 1_074)), 0, "the third line, over the memo")

        var upper = InkPage.empty(pageId: nov)
        upper.add(stroke("a4-1", cell: .day(nov25), line(CGPoint(x: 24, y: 110), CGPoint(x: 170, y: 110))))
        upper.add(stroke("a4-2", cell: .day(nov25), line(CGPoint(x: 24, y: 215), CGPoint(x: 170, y: 215)), t: 1_790_000_001_001))
        let upperPaper = self.paper(.month, upper)
        XCTAssertNil(PDFPageRenderer.gridMemoBottom(upper, layout: try month(upperPaper)), "the second line stays over the 6th row")
        XCTAssertEqual(PDFPageRenderer.paperRect(upperPaper, page: upper), Self.frozen143MonthRect(upperPaper, page: upper))
        XCTAssertEqual(PDFPageRenderer.paperRect(upperPaper, page: upper), CGRect(x: 0, y: 0, width: 1_400, height: plainGrid), "the overview")
    }

    /// §2.1 (`max(メモ欄の深さ, 隣の深さ, b)`), §3.9: the memo's own handwriting and the grid's reaching in take the deeper of
    /// the two through 1.1.1's steps: a memo line 650 lu down (1,100) over the last week's 41.75 (700) → 1,050 + 1,100, as
    /// 1.4.3's; a memo line 100 lu down (700) under an old line 901.75 lu into the memo (1,500) → 1,050 + 1,500 where 1.4.3's
    /// stopped at 1,750. The rectangle never runs past the paper's bottom (the memo's 6,000: a line reaching 5,979.75 lu into it gives
    /// 1,050 + 6,000, not + 6,029.75).
    func testTheMemoAndTheGridTakeTheDeeper() throws {
        let last = try lastRowDay(2, weekStart: .monday)
        let below = stroke("below", cell: .day(last), line(CGPoint(x: 100, y: 120), CGPoint(x: 100, y: 215)))
        let old = stroke("old", cell: .day(last), line(CGPoint(x: 60, y: 300), CGPoint(x: 90, y: 1_075)), t: 1_790_000_001_001)
        let memo650 = stroke("memo-650", cell: .memo, line(CGPoint(x: 200, y: 610), CGPoint(x: 700, y: 650)), t: 1_790_000_001_002)
        let memo100 = stroke("memo-100", cell: .memo, line(CGPoint(x: 200, y: 60), CGPoint(x: 700, y: 100)), t: 1_790_000_001_003)
        let cases: [(String, [InkStroke], CGFloat, CGFloat)] = [
            ("the memo's 650 over the grid's 41.75", [below, memo650], 1_100, 1_100),
            ("the grid's 901.75 over the memo's 100", [old, memo100], 1_500, 700),
            ("the grid's 901.75 alone", [old], 1_500, 0),
        ]
        for (what, strokes, tail, before) in cases {
            var page = InkPage.empty(pageId: nov)
            for s in strokes {
                page.add(s)
            }
            let paper = paper(.month, page)
            XCTAssertEqual(try month(paper).memo.minY, plainGrid, what)
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page), CGRect(x: 0, y: 0, width: 1_400, height: plainGrid + tail), what)
            XCTAssertEqual(Self.frozen143MonthRect(paper, page: page)?.height, plainGrid + before, "\(what): 1.4.3's")
        }

        var deepest = InkPage.empty(pageId: nov)
        deepest.add(stroke("deepest", cell: .day(last), line(CGPoint(x: 60, y: 300), CGPoint(x: 90, y: 6_153))))
        let paper = paper(.month, deepest)
        let layout = try month(paper)
        XCTAssertEqual(try XCTUnwrap(PDFPageRenderer.gridMemoBottom(deepest, layout: layout)), 5_979.75, accuracy: 1e-6)
        XCTAssertEqual(layout.size.height, plainGrid + 6_000, "the memo is not taller for a grid line")
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: deepest), CGRect(origin: .zero, size: layout.size), "at most the paper")
    }

    /// §3.9 ("届かなければ 1.4.3 と同じ矩形（1 ページの道と横の道の PDF のバイトも同じ）"): when no grid stroke reaches below the
    /// separator line the rectangle is 1.4.3's — the frozen ExportBuilderTests' demo month (2026-10, its events, the dot in its
    /// memo and its waves inside their cells), the same without its memo dot (the overview), the 1.1.1 sample of a deep memo
    /// (`grown`), November with no handwriting, a shallow grid line and memo lines 100, 650 and 5,990 lu down, each with and
    /// without a neighbour's grid stroke (never counted) — and `render` reads the rectangle through `paperRect` alone, so the
    /// PDF is 1.4.3's: its media box is the heading over that rectangle and two calls give the same bytes.
    func testNothingReachingTheMemoKeeps143sRectangle() throws {
        let october = YearMonth(year: 2026, month: 10)
        let wednesday = ScreenshotMode.focusDay(for: october)
        let instant = ScreenshotMode.todayInstant(for: october)
        let events = ScreenshotMode.demoEvents(for: october, empty: false, storeInk: false, monthTall: false)
        var pages: [(String, PaperContent, InkPage)] = []
        let demo = ScreenshotMode.demoPage(for: october)
        XCTAssertTrue(demo.liveStrokes.contains { $0.cell.isMemo }, "the demo page has a dot in its memo")
        var noDot = demo
        noDot.remove(ids: ["demo-stroke-dot"], at: 1_760_000_010_000)
        let grown = ScreenshotMode.demoPage(for: october, grown: true)
        for (name, page) in [("demo", demo), ("demo without its dot", noDot), ("grown", grown)] {
            pages.append((name, paper(.month, page, focus: wednesday, events: events, at: instant), page))
        }
        var gridOnly = InkPage.empty(pageId: nov)
        gridOnly.add(stroke("grid", cell: .day(DayKey(year: 2026, month: 11, day: 11)), [CGPoint(x: 50, y: 40), CGPoint(x: 90, y: 60)]))
        let last = try lastRowDay(2, weekStart: .monday)
        gridOnly.add(stroke("inside", cell: .day(last), line(CGPoint(x: 100, y: 120), CGPoint(x: 100, y: 173)), t: 1_790_000_001_001))
        pages.append(("empty", paper(.month, InkPage.empty(pageId: nov)), InkPage.empty(pageId: nov)))
        pages.append(("grid only", paper(.month, gridOnly), gridOnly))
        for depth in [CGFloat(100), 650, 5_990] {
            var memoPage = gridOnly
            memoPage.add(stroke("memo-\(Int(depth))", cell: .memo, line(CGPoint(x: 200, y: depth - 40), CGPoint(x: 700, y: depth)), t: 1_790_000_002_000))
            pages.append(("memo \(Int(depth))", paper(.month, memoPage), memoPage))
        }
        let neighbourGrid = SpanPDFInk(pageId: "m1-2026-10", stroke: stroke("grid-in", cell: .day(DayKey(year: 2026, month: 11, day: 1)),
                                                                            line(CGPoint(x: 100, y: 100), CGPoint(x: 400, y: 1_300))),
                                       cellRect: CGRect(x: -200, y: 0, width: 200, height: 175))
        for (name, paper, page) in pages {
            let layout = try month(paper, file: #filePath, line: #line)
            XCTAssertNil(PDFPageRenderer.gridMemoBottom(page, layout: layout), name)
            let frozen = try XCTUnwrap(Self.frozen143MonthRect(paper, page: page), name)
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page), frozen, name)
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page, neighborInk: []), frozen, name)
            XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page, neighborInk: [neighbourGrid]), frozen, "\(name): a neighbour's grid stroke")
            XCTAssertEqual(PDFPageRenderer.pageSize(paper, page: page), CGSize(width: frozen.width, height: 64 + frozen.height), name)
        }
        // The frozen ExportBuilderTests' numbers on this paper: the demo month to its memo.minY + 700, the grown one + 1,500.
        let demoLayout = try month(pages[0].1)
        XCTAssertEqual(PDFPageRenderer.paperRect(pages[0].1, page: demo), CGRect(x: 0, y: 0, width: 1_400, height: demoLayout.memo.minY + 700))
        XCTAssertEqual(PDFPageRenderer.paperRect(pages[1].1, page: noDot).size, ZoomPolicy.overviewSize(demoLayout))
        XCTAssertEqual(try month(pages[2].1).memo.minY, 1_063, accuracy: 0.01)
        XCTAssertEqual(PDFPageRenderer.paperRect(pages[2].1, page: grown), CGRect(x: 0, y: 0, width: 1_400, height: 1_063 + 1_500))
        for index in [0, 1, 4] {
            let (name, paper, page) = pages[index]
            let plain = PDFPageRenderer.render(paper, page: page, title: "t")
            let again = PDFPageRenderer.render(paper, page: page, title: "t", neighborInk: [])
            XCTAssertFalse(plain.isEmpty, name)
            XCTAssertEqual(Self.stableBytes(plain), Self.stableBytes(again), name)
            let frozen = try XCTUnwrap(Self.frozen143MonthRect(paper, page: page))
            XCTAssertEqual(try render(pdf: plain).height, 64 + Int(frozen.height.rounded(.up)), name)
        }
    }

    // MARK: - The joined month (MP5)

    /// §3.9 ("横の道の月も同じ"), A5: in the window 2026-09 … 2027-01 a line written past the bottom of November's last row
    /// (its 3rd column, 12/2's cell; its centre inside the cell) moves no row and no separator line on any month (1,050), and
    /// November's PDF (`pdfInput`, the window page) counts it: without December's memo line that comes in 900 lu down
    /// November's memo (the one page's call, or the neighbours but December's) it runs to 1,050 + 700 where 1.4.3's stopped at
    /// the separator line; with it, the deeper of the two, December's: 1,050 + 1,500, as 1.4.3's. Both are drawn.
    func testAJoinedMonthsPDFCountsItsGridLineReachingTheMemo() async throws {
        var december = InkPage.empty(pageId: dec)
        december.add(stroke("dec-memo", cell: .memo, line(CGPoint(x: -250, y: 300), CGPoint(x: -100, y: 900), count: 7)
            + line(CGPoint(x: -100, y: 900), CGPoint(x: 200, y: 500), count: 7).dropFirst(), t: 1_790_000_003_000))
        try bed.store.save(december)
        let session = bed.session(.month, focus: nov16)
        await session.prefetch()
        XCTAssertEqual(session.focusPageId, nov)
        let ledger = JoinedLedgerStandIn(session)
        let last = try lastRowDay(2, weekStart: .monday)
        let window = try XCTUnwrap(session.layout.cells[SpanName.prefixed(.day(last), page: nov)])
        let cells = session.layout.cells
        let floors = session.floors
        let version = session.windowVersion
        let written = try XCTUnwrap(ledger.draw(line(CGPoint(x: window.minX + 100, y: window.minY + 120),
                                                     CGPoint(x: window.minX + 100, y: window.minY + 215))))
        XCTAssertEqual(written.cell, SpanName.prefixed(.day(last), page: nov), "filed in 12/2's cell of November")
        ledger.put()
        session.relayoutPages()
        XCTAssertEqual(session.windowVersion, version + 1)
        XCTAssertEqual(session.layout.cells, cells, "no row and no separator line moved")
        XCTAssertEqual(session.floors, floors)

        let slot = try XCTUnwrap(session.layout.slot(ofPage: nov))
        let layout = try XCTUnwrap(session.layout.pages[slot] as? MonthPageLayout)
        XCTAssertEqual(layout.memo.minY, plainGrid)
        XCTAssertEqual(layout.rows.map(\.frame.height), Array(repeating: PaperSpec.monthRowBase, count: 6))
        let paper = try XCTUnwrap(ScreenPaths.paper(of: layout), "a joined month's paper")
        let input = try XCTUnwrap(session.pdfInput(for: nov))
        XCTAssertEqual(input.page.liveStrokes.map(\.cell), [.day(last)], "November's own line, in its grid")
        XCTAssertEqual(try XCTUnwrap(PDFPageRenderer.gridMemoBottom(input.page, layout: layout)), 41.75, accuracy: 0.01)
        let fromDecember = try XCTUnwrap(input.neighborInk.first { $0.pageId == dec })
        let incoming = fromDecember.cellRect.minY + 900 + 1.75 - layout.memo.minY
        XCTAssertEqual(incoming, 901.75, accuracy: 1e-6)
        XCTAssertEqual(try XCTUnwrap(PDFPageRenderer.neighborMemoBottom(input.neighborInk, memo: layout.memo, pageWidth: 1_400)), incoming, accuracy: 1e-6)

        let gridOnly = CGRect(x: 0, y: 0, width: 1_400, height: plainGrid + 700)
        let others = input.neighborInk.filter { $0.pageId != dec }
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: input.page), gridOnly, "the one page's call: the grid's line")
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: input.page, neighborInk: others), gridOnly, "the neighbours but December's")
        XCTAssertEqual(Self.frozen143MonthRect(paper, page: input.page, neighborInk: others)?.height, plainGrid, "1.4.3's stopped at the separator line")
        let deeper = CGRect(x: 0, y: 0, width: 1_400, height: plainGrid + PaperGrowth.exportTailHeight(inkBottom: incoming))
        XCTAssertEqual(deeper.height, plainGrid + 1_500)
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: input.page, neighborInk: input.neighborInk), deeper, "the deeper: December's")
        XCTAssertEqual(Self.frozen143MonthRect(paper, page: input.page, neighborInk: input.neighborInk), deeper, "as 1.4.3's")

        let directory = bed.directory.appendingPathComponent("pdf", isDirectory: true)
        let result = try ExportBuilder(store: bed.store, directory: directory)
            .exportPDF(paper: paper, page: input.page, kind: .month, focus: session.focusDay, neighborInk: input.neighborInk)
        XCTAssertEqual(result.pageCount, 1)
        let picture = try render(pdf: try Data(contentsOf: result.url))
        let heading = Int(PDFPageRenderer.headingHeight(paper))
        XCTAssertEqual(picture.height, heading + Int(deeper.height))
        XCTAssertGreaterThan(picture.darkPixels(x: 495..<506, y: (heading + 1_056)..<(heading + 1_076)), 0, "November's line below the separator line")
        let alone = try render(pdf: PDFPageRenderer.render(paper, page: input.page, title: "2026年11月"))
        XCTAssertEqual(alone.height, heading + Int(gridOnly.height))
        XCTAssertGreaterThan(alone.darkPixels(x: 495..<506, y: (heading + 1_056)..<(heading + 1_076)), 0, "and on the one page's call")
    }

    // MARK: - The year

    /// §3.5, §3.9 (question 5: the year's PDF is its whole paper, as before): a year whose handwriting spills over the next
    /// date's row (the overflow sample's word in 10/07 and 10/08) and past the paper's bottom (an old line 150 lu down 12/31's
    /// cell) is 31 rows of 60 — 1,860 lu, the paper's end the 31st's row's bottom — and its PDF is that whole paper; the part
    /// below the paper is not in it. The joined year's window page likewise.
    func testTheYearsPDFIsItsWholePaperWhateverItsHandwriting() async throws {
        var page = InkPage.empty(pageId: "y-2026")
        for s in ScreenshotMode.overflowYearStrokes(month: 10) {
            page.add(s)
        }
        page.add(stroke("y-old", cell: .yearDay(month: 12, day: 31), line(CGPoint(x: 20, y: 10), CGPoint(x: 60, y: 150)), t: 1_790_000_009_000))
        let paper = paper(.year, page)
        guard case .year(let content) = paper else { return XCTFail("a year's paper") }
        let layout = content.layout
        XCTAssertEqual(layout.size, CGSize(width: 1_400, height: 31 * PaperSpec.yearRowBase), "no row grew")
        XCTAssertGreaterThan((layout.cells[.yearDay(month: 12, day: 31)]?.minY ?? 0) + 151.75, layout.size.height, "the old line runs past the paper")
        XCTAssertEqual(PDFPageRenderer.paperRect(paper, page: page), CGRect(origin: .zero, size: layout.size))
        XCTAssertEqual(PDFPageRenderer.pageSize(paper, page: page), CGSize(width: 1_400, height: 64 + 1_860))
        let picture = try render(pdf: PDFPageRenderer.render(paper, page: page, title: "2026年"))
        XCTAssertEqual(picture.height, 64 + 1_860)

        try bed.store.save(page)
        let session = bed.session(.year, focus: nov16)
        await session.prefetch()
        let slot = try XCTUnwrap(session.layout.slot(ofPage: "y-2026"))
        let year = try XCTUnwrap(session.layout.pages[slot] as? YearPageLayout)
        XCTAssertEqual(year.size, CGSize(width: 1_400, height: 1_860), "the window's rows do not grow either")
        guard let joined = ScreenPaths.paper(of: year) else {
            XCTAssertFalse(SpanKinds.joined.contains(.year), "the year is one page (0g-3)")
            return
        }
        let input = try XCTUnwrap(session.pdfInput(for: "y-2026"))
        XCTAssertEqual(PDFPageRenderer.paperRect(joined, page: input.page, neighborInk: input.neighborInk), CGRect(origin: .zero, size: year.size))
    }

    // MARK: - The overflow sample's PDF (§6.5)

    /// §6.5 (the month's PDF of the overflow photos): the overflow sample's month (`--screenshot-overflow`: the demo month
    /// 2026-10 with 「土」 across the 8th and the 15th and a line from the last week's row into the memo, its events, Monday
    /// weeks) on the one page's paper. With `TEGAKI_FIXED_ROWS_SHOT_OUT` its PDF is kept there as `fixed-rows-pdf-month.pdf`
    /// first. Then, on 1.4.4's paper: the rows and the separator line are the demo month's without the sample (the sample
    /// grows nothing), the line reaches below the separator line (36.75 lu) and its part there is drawn, and the rectangle runs
    /// to `memo.minY` + 700 (the demo's memo dot already took it there in 1.4.3).
    func testTheOverflowSamplesMonthPDFRunsIntoTheMemo() throws {
        let october = YearMonth(year: 2026, month: 10)
        let focus = ScreenshotMode.focusDay(for: october)
        let instant = ScreenshotMode.todayInstant(for: october)
        let events = ScreenshotMode.demoEvents(for: october, empty: false, storeInk: false, monthTall: false)
        let page = ScreenshotMode.demoPage(kind: .month, focus: focus, grown: false, empty: false, tallYear: false, weekStart: .monday,
                                           storeInk: false, weekMemo: false, overflow: true)
        let paper = paper(.month, page, focus: focus, events: events, at: instant)
        let data = PDFPageRenderer.render(paper, page: page, title: "2026年10月")
        XCTAssertFalse(data.isEmpty)
        if let out = ProcessInfo.processInfo.environment["TEGAKI_FIXED_ROWS_SHOT_OUT"], !out.isEmpty {
            let folder = URL(fileURLWithPath: out, isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let target = folder.appendingPathComponent("fixed-rows-pdf-month.pdf")
            try? FileManager.default.removeItem(at: target)
            try data.write(to: target)
            print("fixed-rows PDF: wrote fixed-rows-pdf-month.pdf (\(data.count) bytes)")
        }

        let layout = try month(paper)
        let plain = try month(self.paper(.month, ScreenshotMode.demoPage(for: october), focus: focus, events: events, at: instant))
        XCTAssertEqual(layout, plain, "the sample grows no row")
        let line = try XCTUnwrap(page.strokes[ScreenshotMode.overflowMonthStrokeIds.memo])
        let cell = try XCTUnwrap(layout.cells[line.cell])
        XCTAssertEqual(cell.maxY, layout.memo.minY, accuracy: 1e-9, "the line is in the last week's row")
        XCTAssertEqual(try XCTUnwrap(PDFPageRenderer.gridMemoBottom(page, layout: layout)), 36.75, accuracy: 0.01)
        let rect = PDFPageRenderer.paperRect(paper, page: page)
        XCTAssertEqual(rect, CGRect(x: 0, y: 0, width: 1_400, height: layout.memo.minY + 700))
        let picture = try render(pdf: data)
        let heading = Int(PDFPageRenderer.headingHeight(paper))
        XCTAssertEqual(picture.height, heading + Int(rect.height.rounded(.up)))
        // The line from (40, 130) to (160, 210) of its cell: 15 lu below the separator line it is at x cell + 130.
        let x = Int(cell.minX) + 130
        let y = heading + Int(layout.memo.minY.rounded()) + 15
        XCTAssertGreaterThan(picture.darkPixels(x: (x - 8)..<(x + 9), y: (y - 6)..<(y + 7)), 0, "the line's part over the memo")
    }
}
