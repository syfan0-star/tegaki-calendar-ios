@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.4.4 (docs/R1_4_4_CONTRACT.md §3.2, §3.3, §3.4, §5.4 row Z, §5.7 MF1, MF2, MF4, MF5, MS1, MS2; 0h-2, 0h-3, 0h-12): the
// frozen canvas with `FixedRows`. Handwriting no longer makes a row of a month or a year taller, so the owner's 「土」 written
// fast across the line between 10/8 and 10/15 (the contract's M1, §3.1 5) and a word in a year's 10/07 whose lower part goes
// into 10/08 (Y2) keep their shape on the screen: the canvas still asks for room (the frozen ledger's `needsMoreRoom`,
// §3.3), and the paper it is handed back is the one it has — on the one page `CalendarRootScreen.makePaper` makes the same
// paper (MF4, MF5), on the joined path `SpanSession.relayoutPages` composes the same window (MS1, MS2) — so it keeps its
// drawing (no `setDrawing`), every stroke stays where it was on the screen, the paper, the rows, the separator line and the
// lowest zoom stay. In 1.4.3 the 8th's row grew to 213.75 lu and the 15th's bar went 38.75 lu down with it; the year's 7th
// grew to 85.75 on every month (an older version's look, kept by the engines: each test reads it from them too).
//
// The rigs are those of the frozen `InkCanvasViewTests` and `InkCanvasMonthYearTests` (neither file is touched; the parts
// these tests need are copied here): the one page is `InkCanvasContainerView` with the screen's part of the one-page path
// (`OnePageScreen`: the page the canvas writes back, `makePaper`, the relayout on the next turn), the joined path an
// `InkBandCanvasView` with a `SpanSession` of the live `SyncEngine` of `SessionTestBed` (the canvas's 0.5 s watch on its own
// `TestSleeper`, never advanced before `tearDown`). The pen touches and lifts as PencilKit tells it
// (`canvasViewDidBeginUsingTool` / `canvasViewDidEndUsingTool`), each stroke its own touch with no wait between them, then
// the settle wait (`InkCanvasView.settleDelay`, 0.3 s) passes and the queued work runs.
//
// The month: October 2026 (the 8th in its 2nd row and the 15th right under it, Monday weeks and Sunday weeks alike). The
// one page on the landscape 12.9-inch iPad (1,366 × 830 pt: the lowest zoom 830 / 1,050, the grid's), the joined months on
// the landscape 11-inch iPad (1,210 × 640: open = lowest 640 / 1,050; around 10/16, R = 2: 2026-08 … 2026-12). The year:
// 2026 on the portrait 11-inch iPad (834 × 984: open = lowest 984 / 1,860), joined 2024 … 2028; 10/07's cell is
// (1,064, 360, 112, 60) on the one page.

@MainActor
final class InkCanvasFixedRowsTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var canvasSleeper: TestSleeper!
    private var rigs: [SpanRig] = []
    private var strokeClock: TimeInterval = 0

    private let aug = "m1-2026-08"
    private let sep = "m1-2026-09"
    private let oct = "m1-2026-10"
    private let nov = "m1-2026-11"
    private let dec = "m1-2026-12"
    private let y2024 = "y-2024"
    private let y2025 = "y-2025"
    private let y2026 = "y-2026"
    private let y2027 = "y-2027"
    private let y2028 = "y-2028"
    private let oct16 = DayKey(year: 2026, month: 10, day: 16)
    private let oct8 = DayKey(year: 2026, month: 10, day: 8)
    private let oct15 = DayKey(year: 2026, month: 10, day: 15)
    private let oct7 = CellKey.yearDay(month: 10, day: 7)
    private let oct8InYear = CellKey.yearDay(month: 10, day: 8)
    private let pen = CanvasTool.ink(InkPresets.defaultPen)
    /// The landscape 12.9-inch iPad's paper area (the frozen `InkCanvasViewTests`' month in landscape).
    private let onePageMonth = CGSize(width: 1_366, height: 830)
    /// The landscape 11-inch iPad's paper area of the joined month.
    private let joinedMonth = CGSize(width: 1_210, height: 640)
    /// The portrait 11-inch iPad's paper area of the year (the year's `SpanPlan.referenceViewport`).
    private let yearArea = CGSize(width: 834, height: 984)
    /// 2026-10-07 (a Wednesday) at 10:00 in the device's time zone, like the screenshot mode (the one page).
    private let now = DayKey(year: 2026, month: 10, day: 7).startOfDay().addingTimeInterval(10 * 3600)

    /// The owner's 「土」 (§3.1 5, M1), relative to the 8th's cell: the top bar, the vertical (its bottom 201.75: past the
    /// 175 lu row by 26.75, its centre at 170 inside the 8th) and the bottom bar (centred at 193, below the 8th's bottom, so
    /// the 15th's, at y 18 of that cell).
    private let tsuchi: [(CGPoint, CGPoint)] = [
        (CGPoint(x: 45, y: 155), CGPoint(x: 95, y: 155)),
        (CGPoint(x: 70, y: 140), CGPoint(x: 70, y: 200)),
        (CGPoint(x: 30, y: 193), CGPoint(x: 110, y: 193)),
    ]
    /// Y2 of the contract (§3.1 5), relative to 10/07's cell: the upper part, the long stroke (its bottom 73.75, past the
    /// 60 lu row; its centre at 55 inside the 7th) and the lower part (centred at 65.5, so the 8th's, at y 1…10 of that cell).
    private let word: [(CGPoint, CGPoint)] = [
        (CGPoint(x: 11, y: 35), CGPoint(x: 86, y: 55)),
        (CGPoint(x: 46, y: 38), CGPoint(x: 48, y: 72)),
        (CGPoint(x: 16, y: 61), CGPoint(x: 81, y: 70)),
    ]

    override func setUp() async throws {
        bed = try SessionTestBed("InkCanvasFixedRowsTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        canvasSleeper = TestSleeper()
        rigs = []
        strokeClock = 0
    }

    override func tearDown() async throws {
        // As `InkCanvasSpanTests`: the watches first lose their canvas, then wake and end.
        for rig in rigs {
            rig.coordinator.detach()
        }
        await canvasSleeper?.advance()
        rigs = []
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        SpanSession.onFault = savedOnFault
        bed?.tearDown()
        bed = nil
    }

    // MARK: The rig (the one page)

    /// The page the canvas writes back (`CalendarRootScreen`'s `onePage.page`), as the frozen `InkCanvasViewTests.PageWrites`
    /// keeps it.
    private final class PageBox: @unchecked Sendable {
        var page: InkPage

        init(_ page: InkPage) {
            self.page = page
        }

        var binding: Binding<InkPage> {
            Binding(get: { self.page }, set: { page in self.page = page })
        }
    }

    /// The screen's part of the one-page path (`CalendarRootScreen`) as the canvas sees it: the paper from `makePaper` with
    /// the page's handwriting depths (the first paper as `init` makes it, from the empty page), the page the canvas writes
    /// back, and `inkBoundsChanged()` — the relayout on the next turn (`relayout()`: `makePaper` again from the page as
    /// written), handed to the canvas as SwiftUI's update does (`update(from:)` with the new paper).
    @MainActor
    private final class OnePageScreen {
        let kind: PageKind
        let focus: DayKey
        let weekStart: WeekStart
        let now: Date
        let pen: CanvasTool
        let box: PageBox
        /// The paper the screen holds (`@State paper`).
        private(set) var paper: PaperContent
        /// `onInkBoundsChanged`, as the canvas told it.
        private(set) var asked = 0
        /// `relayout()`, each one a paper handed to the canvas.
        private(set) var relayouts = 0
        weak var coordinator: InkCanvasView.Coordinator?

        init(kind: PageKind, focus: DayKey, weekStart: WeekStart, now: Date, pen: CanvasTool) {
            self.kind = kind
            self.focus = focus
            self.weekStart = weekStart
            self.now = now
            self.pen = pen
            let first = CalendarRootScreen.makePaper(kind: kind, focus: focus, events: [], inkBottoms: [:], now: now,
                                                     holidays: .japan, weekStart: weekStart)
            paper = first
            box = PageBox(InkPage.empty(pageId: first.layout.pageId))
        }

        /// The canvas as the screen builds it (`span` nil).
        func view() -> InkCanvasView {
            InkCanvasView(
                layout: paper.layout,
                paper: paper,
                tool: pen,
                allowFinger: false,
                page: box.binding,
                initialScrollY: 0,
                initialScrollX: 0,
                onTap: { _, _ in },
                onInkBoundsChanged: { [weak self] in self?.inkBoundsChanged() },
                undoTrigger: 0,
                redoTrigger: 0
            )
        }

        /// `CalendarRootScreen.inkBoundsChanged()`: the relayout is deferred one turn (the page binding is up to date by then).
        private func inkBoundsChanged() {
            asked += 1
            Task { @MainActor [weak self] in
                self?.relayout()
            }
        }

        /// `CalendarRootScreen.relayout()` and SwiftUI's update of the canvas with the paper it made.
        private func relayout() {
            relayouts += 1
            paper = CalendarRootScreen.makePaper(kind: kind, focus: focus, events: [], inkBottoms: box.page.inkBottoms(), now: now,
                                                 holidays: .japan, weekStart: weekStart)
            coordinator?.update(from: view())
        }
    }

    @MainActor
    private struct PageRig {
        let screen: OnePageScreen
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        var canvas: PKCanvasView { container.canvasView }
        var ledger: InkLedger { coordinator.ledger }
    }

    /// A one-page canvas of `kind` on `focus`'s page, as the screen opens it (its first paper from `makePaper`), laid out once
    /// at `size` and settled.
    private func onePage(_ kind: PageKind, focus: DayKey, weekStart: WeekStart = .monday, size: CGSize) async -> PageRig {
        let screen = OnePageScreen(kind: kind, focus: focus, weekStart: weekStart, now: now, pen: pen)
        let coordinator = InkCanvasView.Coordinator(parent: screen.view())
        let container = InkCanvasContainerView(paperView: PaperView(content: screen.paper))
        coordinator.attach(container)
        screen.coordinator = coordinator
        container.frame = CGRect(origin: .zero, size: size)
        container.layoutSubviews()
        await settle()
        return PageRig(screen: screen, coordinator: coordinator, container: container)
    }

    // MARK: The rig (the joined path)

    /// What the canvas told its owner.
    private final class SpanProbe {
        var inkBounds = 0
    }

    @MainActor
    private struct SpanRig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let probe: SpanProbe
        let session: SpanSession
        var canvas: PKCanvasView { container.canvasView }
        var ledger: InkLedger { coordinator.ledger }
        var zoom: CGFloat { container.canvasView.zoomScale }
        /// The paper's window (`PaperView.span`, set by the canvas's `updatePaperSpan`).
        var paper: PaperSpan? { container.paperView.span }
    }

    /// The paper of one page, as the screen makes it (the month's and the year's words do not matter to the canvas).
    private static func paper(of layout: any PageLayout) -> PaperContent {
        if let month = layout as? MonthPageLayout {
            return .month(MonthPaperContent(layout: month, labels: month.dateLabels, bars: month.allDayBars, chips: month.timedChips,
                                            holidayNames: [:]))
        }
        if let year = layout as? YearPageLayout {
            return .year(YearPaperContent(layout: year, monthNames: (1...12).map { "\($0)" }))
        }
        if let week = layout as? WeekPageLayout { return .week(WeekPaperContent(layout: week)) }
        if let day = layout as? DayPageLayout { return .day(DayPaperContent(layout: day)) }
        fatalError("a page of the four kinds")
    }

    /// The canvas as the screen builds it for a session.
    private func makeView(_ session: SpanSession, probe: SpanProbe) -> InkCanvasView {
        let focus = session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)]
        let sleeper = canvasSleeper!
        let bed = bed!
        return InkCanvasView(
            layout: session.layout,
            paper: Self.paper(of: focus),
            tool: pen,
            allowFinger: false,
            page: .constant(InkPage(pageId: session.layout.pageId)),
            initialScrollY: 0,
            initialScrollX: 0,
            onTap: { _, _ in },
            onInkBoundsChanged: { probe.inkBounds += 1 },
            undoTrigger: 0,
            redoTrigger: 0,
            span: session,
            sleep: { await sleeper.sleep($0) },
            clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }
        )
    }

    /// The canvas attached to its container as `makeUIView` does, laid out once in the paper area and settled.
    private func attach(_ session: SpanSession, size: CGSize) async -> SpanRig {
        let probe = SpanProbe()
        let view = makeView(session, probe: probe)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        container.frame = CGRect(origin: .zero, size: size)
        container.layoutSubviews()
        await settle()
        let rig = SpanRig(coordinator: coordinator, container: container, probe: probe, session: session)
        rigs.append(rig)
        return rig
    }

    /// A window of `kind` around `focus` on the 11-inch iPad whose pages are read.
    private func open(_ kind: PageKind, focus: DayKey, orientation: SpanOrientation) async -> SpanSession {
        let session = bed.session(kind, focus: focus, deviceClass: .iPad11, orientation: orientation)
        await session.prefetch()
        return session
    }

    /// The window cell (band lu) of `cell` on `pageId`.
    private func cell(_ cell: CellKey, of pageId: String, _ session: SpanSession, file: StaticString = #filePath,
                      line: UInt = #line) throws -> CGRect {
        try XCTUnwrap(session.layout.cells[SpanName.prefixed(cell, page: pageId)], "\(pageId) \(cell.raw)", file: file, line: line)
    }

    private func months(_ layout: SpanLayout) -> [MonthPageLayout] {
        layout.pages.compactMap { $0 as? MonthPageLayout }
    }

    private func years(_ layout: SpanLayout) -> [YearPageLayout] {
        layout.pages.compactMap { $0 as? YearPageLayout }
    }

    // MARK: Writing

    /// The queued main-actor work (the next-turn deliveries, the relayout).
    private func settle(_ turns: Int = 24) async {
        for _ in 0..<turns {
            await Task.yield()
        }
    }

    /// Past the settle wait after a lift (`settleDelay`, 0.3 s), with the deliveries run (the frozen `InkCanvasViewTests`').
    private func waitPastTheSettle() async {
        try? await Task.sleep(for: .seconds(InkCanvasView.settleDelay + 0.3))
        await settle()
    }

    /// A pen stroke of five points from `a` to `b` (paper or band lu), each stroke with its own creation date.
    private func makeStroke(from a: CGPoint, to b: CGPoint) -> PKStroke {
        strokeClock += 1
        let controlPoints = (0...4).map { i -> PKStrokePoint in
            let f = CGFloat(i) / 4
            return PKStrokePoint(location: CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f), timeOffset: TimeInterval(i) * 0.01,
                                 size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black),
                        path: PKStrokePath(controlPoints: controlPoints, creationDate: Date(timeIntervalSince1970: 1_790_000_000 + strokeClock)),
                        transform: .identity, mask: nil)
    }

    /// `lines` (relative to `cell`'s top left) written fast as PencilKit tells it: each its own touch — Begin, the stroke,
    /// End — with no wait between them, so no relayout comes in between (the pen is lifted for less than the settle wait).
    /// Returns the ledger's names of the strokes, in order.
    private func writeFast(_ lines: [(CGPoint, CGPoint)], over cell: CGRect, canvas: PKCanvasView,
                           coordinator: InkCanvasView.Coordinator, file: StaticString = #filePath, line: UInt = #line) throws -> [String] {
        try lines.map { a, b in
            coordinator.canvasViewDidBeginUsingTool(canvas)
            let stroke = makeStroke(from: CGPoint(x: cell.minX + a.x, y: cell.minY + a.y), to: CGPoint(x: cell.minX + b.x, y: cell.minY + b.y))
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [stroke])
            coordinator.canvasViewDrawingDidChange(canvas)
            coordinator.canvasViewDidEndUsingTool(canvas)
            let kept = try XCTUnwrap(canvas.drawing.strokes.last, "the stroke is on the canvas", file: file, line: line)
            return try XCTUnwrap(coordinator.ledger.id(of: kept), "the ledger took the stroke", file: file, line: line)
        }
    }

    /// The cell each of `names` is filed in on `page` (`-` for a name it does not hold).
    private func cells(_ names: [String], on page: InkPage) -> [CellKey] {
        names.map { page.strokes[$0]?.cell ?? CellKey(raw: "-") }
    }

    /// Where each stroke the canvas shows is on the screen (pt): its render bounds × zoom − the offset.
    private func screenRects(_ canvas: PKCanvasView, _ ledger: InkLedger) -> [String: CGRect] {
        var out: [String: CGRect] = [:]
        let zoom = canvas.zoomScale
        let offset = canvas.contentOffset
        for pk in canvas.drawing.strokes {
            guard let name = ledger.id(of: pk) else { continue }
            let r = pk.renderBounds
            out[name] = CGRect(x: r.minX * zoom - offset.x, y: r.minY * zoom - offset.y, width: r.width * zoom, height: r.height * zoom)
        }
        return out
    }

    /// Every stroke of `before` is where it was on the screen (0.5 pt).
    private func assertStill(_ before: [String: CGRect], _ after: [String: CGRect], _ what: String, file: StaticString = #filePath,
                             line: UInt = #line) {
        XCTAssertEqual(Set(after.keys), Set(before.keys), "\(what): the same strokes shown", file: file, line: line)
        for (name, rect) in before {
            guard let now = after[name] else { continue }
            XCTAssertEqual(now.minX, rect.minX, accuracy: 0.5, "\(what): \(name)", file: file, line: line)
            XCTAssertEqual(now.minY, rect.minY, accuracy: 0.5, "\(what): \(name)", file: file, line: line)
            XCTAssertEqual(now.width, rect.width, accuracy: 0.5, "\(what): \(name)", file: file, line: line)
            XCTAssertEqual(now.height, rect.height, accuracy: 0.5, "\(what): \(name)", file: file, line: line)
        }
    }

    // MARK: The one page (MF1, MF2, MF4, MF5)

    /// §3.2 1, §3.3, §3.4 (A1), K-11: 「土」 written fast across the line between October's 8th and 15th on the one-page
    /// month — the top bar and the vertical filed in the 8th, the bottom bar in the 15th (at y 18 of its cell) — on Monday
    /// weeks and on Sunday weeks. The vertical asks for room (the frozen ledger's `needsMoreRoom`: 201.75 + 12 > 175), the
    /// screen makes its paper again on the next turn (`makePaper` from the page as written) and hands it to the canvas while
    /// it waits out the settle: it is the same paper (`FixedRows`: the grid hands the engine no depth), so once the wait is
    /// over the canvas has not built its drawing again, each of the three strokes is where it was on the screen (0.5 pt), and
    /// the zoom, the lowest zoom (830 / 1,050) and the content are as they were. The engine handed every depth (an older
    /// version's look) makes the 8th's row 213.75 lu and the separator line 1,088.75: not the light path, a rebuilt drawing,
    /// the 15th's bar 38.75 lu lower, a lower lowest zoom (MF1, MF4).
    func testTsuchiOnTheOnePageMonthKeepsItsPaperAndItsLines() async throws {
        for weekStart in [WeekStart.monday, .sunday] {
            let what = "\(weekStart)"
            let rig = await onePage(.month, focus: oct8, weekStart: weekStart, size: onePageMonth)
            let opening = try XCTUnwrap(rig.screen.paper.layout as? MonthPageLayout, what)
            XCTAssertEqual(opening.memo.minY, 1_050, accuracy: 0.001, "\(what): six rows of 175")
            XCTAssertTrue(opening.rows[1].days.contains(oct8), "\(what): the 8th in the 2nd row")
            let upper = try XCTUnwrap(opening.cells[.day(oct8)], what)
            XCTAssertEqual(opening.cells[.day(oct15)]?.minY ?? .nan, upper.maxY, accuracy: 0.001, "\(what): the 15th right under the 8th")
            let zoom = rig.canvas.zoomScale
            let lowest = rig.canvas.minimumZoomScale
            XCTAssertEqual(lowest, 830.0 / 1_050, accuracy: 1e-4, "\(what): the lowest zoom, the grid's")
            let size = rig.canvas.contentSize
            let builds = rig.coordinator.setDrawingCount

            let names = try writeFast(tsuchi, over: upper, canvas: rig.canvas, coordinator: rig.coordinator)
            let shown = screenRects(rig.canvas, rig.ledger)
            XCTAssertEqual(shown.count, 3, what)
            await waitPastTheSettle()

            let page = rig.ledger.page
            XCTAssertEqual(cells(names, on: page), [.day(oct8), .day(oct8), .day(oct15)],
                           "\(what): the top bar and the vertical are the 8th's, the bottom bar the 15th's")
            let vertical = try XCTUnwrap(page.strokes[names[1]], what)
            XCTAssertEqual(vertical.bottom, 201.75, accuracy: 0.001, "\(what): the vertical's bottom")
            let bar = try XCTUnwrap(page.strokes[names[2]], what)
            XCTAssertEqual(bar.points.map(\.y).min() ?? .nan, 18, accuracy: 0.05, "\(what): the bottom bar kept where it was written")
            XCTAssertGreaterThanOrEqual(rig.screen.asked, 1, "\(what): the vertical asked for room (§3.3)")
            XCTAssertEqual(rig.screen.relayouts, rig.screen.asked, "\(what): the screen made its paper again for each")
            XCTAssertEqual(rig.screen.box.page.liveStrokeCount, 3, "\(what): the page the screen made it from")
            XCTAssertEqual(rig.screen.paper.layout.pageId, opening.pageId, what)
            XCTAssertTrue(rig.screen.paper.layout.sameGeometry(as: opening), "\(what): makePaper made the same paper")
            XCTAssertTrue(rig.ledger.layout.sameGeometry(as: opening), "\(what): the canvas's layout is the one it had")
            XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "\(what): the drawing is not built again")
            XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, what)
            assertStill(shown, screenRects(rig.canvas, rig.ledger), what)
            XCTAssertEqual(rig.canvas.zoomScale, zoom, accuracy: 1e-9, "\(what): the zoom stays")
            XCTAssertEqual(rig.canvas.minimumZoomScale, lowest, accuracy: 1e-9, "\(what): the lowest zoom stays")
            XCTAssertEqual(rig.canvas.contentSize.height, size.height, accuracy: 0.5, "\(what): the paper is as long as it was")

            let older = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [],
                                                                  inkBottoms: page.inkBottoms(), now: now, weekStart: weekStart))
            XCTAssertEqual(older.rows[1].frame.height, 213.75, accuracy: 0.001, "\(what): an older version's 8th's row")
            XCTAssertEqual(older.memo.minY, 1_088.75, accuracy: 0.001, "\(what): an older version's separator line")
            XCTAssertEqual((older.cells[.day(oct15)]?.minY ?? 0) - (opening.cells[.day(oct15)]?.minY ?? 0), 38.75, accuracy: 0.001,
                           "\(what): an older version's 15th, and its bar, 38.75 lu lower")
            XCTAssertFalse(PaperGrowth.onlyTailHeightChanged(old: opening, new: older), "\(what): an older version rebuilds the drawing")
            XCTAssertLessThan(ZoomPolicy.bounds(.month, overview: ZoomPolicy.overviewSize(older), viewport: onePageMonth).min,
                              lowest - 0.01, "\(what): and lowers the lowest zoom")
        }
    }

    /// §3.2 1, §3.3, §3.4 (A3), §3.5: Y2's word written fast in 2026's 10/07 on the one-page year — its upper part and the
    /// long stroke filed in the 7th, the lower part in the 8th (at y 1…10 of its cell). The upper part and the long stroke ask
    /// for room (56.75 + 12 and 73.75 + 12 > 60), the screen makes its paper again (`makePaper`'s `.year`) and hands it to the
    /// canvas: the same paper (`FixedRows`: a year hands the engine no depth), 1,400 × 1,860, so the canvas keeps its drawing,
    /// each stroke is where it was on the screen, and the zoom and the lowest zoom (984 / 1,860) stay. The engine handed every
    /// depth (an older version's look) makes the 7th's row 85.75 lu on every month and the paper 1,885.75: a rebuilt drawing,
    /// a lower lowest zoom (MF2, MF5).
    func testAWordOnTheOnePageYearKeepsItsPaperAndItsLines() async throws {
        let rig = await onePage(.year, focus: DayKey(year: 2026, month: 10, day: 7), size: yearArea)
        let opening = try XCTUnwrap(rig.screen.paper.layout as? YearPageLayout)
        XCTAssertEqual(opening.size, CGSize(width: 1_400, height: 1_860), "31 rows of 60")
        let upper = try XCTUnwrap(opening.cells[oct7])
        XCTAssertEqual(upper, CGRect(x: 1_064, y: 360, width: 112, height: 60))
        XCTAssertEqual(opening.cells[oct8InYear]?.minY ?? .nan, upper.maxY, accuracy: 0.001, "10/08 right under 10/07")
        let zoom = rig.canvas.zoomScale
        let lowest = rig.canvas.minimumZoomScale
        XCTAssertEqual(lowest, 984.0 / 1_860, accuracy: 1e-4, "the lowest zoom, the year's paper")
        let size = rig.canvas.contentSize
        let builds = rig.coordinator.setDrawingCount

        let names = try writeFast(word, over: upper, canvas: rig.canvas, coordinator: rig.coordinator)
        let shown = screenRects(rig.canvas, rig.ledger)
        XCTAssertEqual(shown.count, 3)
        await waitPastTheSettle()

        let page = rig.ledger.page
        XCTAssertEqual(cells(names, on: page), [oct7, oct7, oct8InYear],
                       "the upper part and the long stroke are 10/07's, the lower part 10/08's")
        XCTAssertEqual(try XCTUnwrap(page.strokes[names[1]]).bottom, 73.75, accuracy: 0.001, "the long stroke's bottom")
        let lower = try XCTUnwrap(page.strokes[names[2]])
        XCTAssertEqual(lower.points.map(\.y).min() ?? .nan, 1, accuracy: 0.05, "the lower part kept where it was written")
        XCTAssertGreaterThanOrEqual(rig.screen.asked, 1, "the long stroke asked for room (§3.3)")
        XCTAssertEqual(rig.screen.relayouts, rig.screen.asked, "the screen made its paper again for each")
        XCTAssertEqual(rig.screen.box.page.liveStrokeCount, 3, "the page the screen made it from")
        XCTAssertTrue(rig.screen.paper.layout.sameGeometry(as: opening), "makePaper made the same paper")
        XCTAssertEqual(rig.screen.paper.layout.size.height, 1_860, accuracy: 0.001)
        XCTAssertTrue(rig.ledger.layout.sameGeometry(as: opening), "the canvas's layout is the one it had")
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "the drawing is not built again")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3)
        assertStill(shown, screenRects(rig.canvas, rig.ledger), "the word")
        XCTAssertEqual(rig.canvas.zoomScale, zoom, accuracy: 1e-9, "the zoom stays")
        XCTAssertEqual(rig.canvas.minimumZoomScale, lowest, accuracy: 1e-9, "the lowest zoom stays")
        XCTAssertEqual(rig.canvas.contentSize.height, size.height, accuracy: 0.5, "the paper is as long as it was")

        let older = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: page.inkBottoms(), now: now))
        XCTAssertEqual(older.rows[6].frame.height, 85.75, accuracy: 0.001, "an older version's 7th's row")
        XCTAssertEqual(older.size.height, 1_885.75, accuracy: 0.001, "an older version's paper")
        XCTAssertEqual((older.cells[oct8InYear]?.minY ?? 0) - upper.maxY, 25.75, accuracy: 0.001,
                       "an older version's 8th, and the lower part, 25.75 lu lower")
        XCTAssertLessThan(ZoomPolicy.bounds(.year, overview: ZoomPolicy.overviewSize(older), viewport: yearArea).min,
                          lowest - 0.005, "an older version lowers the lowest zoom")
    }

    // MARK: The joined path (MS1, MS2)

    /// §3.2 2, §3.3, §3.4 (A5): 「土」 written fast across the line between October's 8th and 15th on a window of months
    /// (2026-08 … 2026-12, the landscape 11-inch iPad, October the focus). The vertical asks for room (the canvas tells its
    /// owner and the session lays the window out again, `relayoutPages`): a new `windowVersion` the canvas takes once the
    /// settle wait is over, with every cell where it was — no row of any month grows, the separator line stays at 1,050 on
    /// every month, the floors stay — so the paper (`PaperSpan`) is `==` the one it had, the drawing is not built again, each
    /// stroke is where it was on the screen, and the zoom and the lowest zoom (640 / 1,050, the window's grid) stay. In
    /// 1.4.3 the 8th's row grew to 213.75 lu and, ア, every month's separator line to 1,088.75 (MS1, MF1).
    func testTsuchiOnAWindowOfMonthsKeepsThePaperTheRowsAndTheZoom() async throws {
        let session = await open(.month, focus: oct16, orientation: .landscape)
        XCTAssertEqual(session.pageIds, [aug, sep, oct, nov, dec])
        let rig = await attach(session, size: joinedMonth)
        XCTAssertEqual(rig.zoom, 640.0 / 1_050, accuracy: 1e-4, "opens at the opening zoom")
        let before = session.layout
        let floors = session.floors
        let paper = try XCTUnwrap(rig.paper, "the canvas's paper of a window of months is the window")
        for page in months(before) {
            XCTAssertEqual(page.memo.minY, 1_050, accuracy: 0.001, "\(page.pageId): six rows of 175")
        }
        let zoom = rig.zoom
        let lowest = rig.canvas.minimumZoomScale
        XCTAssertEqual(lowest, 640.0 / 1_050, accuracy: 1e-4, "the lowest zoom, the window's grid")
        let builds = rig.coordinator.setDrawingCount
        let version = session.windowVersion
        let upper = try cell(.day(oct8), of: oct, session)
        XCTAssertEqual(upper.height, 175, accuracy: 0.001)
        XCTAssertEqual(try cell(.day(oct15), of: oct, session).minY, upper.maxY, accuracy: 0.001, "the 15th right under the 8th")

        let names = try writeFast(tsuchi, over: upper, canvas: rig.canvas, coordinator: rig.coordinator)
        let shown = screenRects(rig.canvas, rig.ledger)
        XCTAssertEqual(shown.count, 3)
        await waitPastTheSettle()

        XCTAssertEqual(cells(names, on: rig.ledger.page), [.day(oct8), .day(oct8), .day(oct15)].map { SpanName.prefixed($0, page: oct) },
                       "the top bar and the vertical are the 8th's, the bottom bar the 15th's")
        let vertical = try XCTUnwrap(rig.ledger.page.strokes[names[1]])
        XCTAssertEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: vertical.bottom), 213.75, accuracy: 0.001,
                       "the vertical would have made the 8th's row 213.75 lu (an older version's look)")
        XCTAssertGreaterThanOrEqual(rig.probe.inkBounds, 1, "the vertical asked for room (§3.3)")
        XCTAssertGreaterThan(session.windowVersion, version, "the session laid the window out again")
        XCTAssertEqual(rig.coordinator.spanAppliedWindowVersion, session.windowVersion, "the canvas took it")
        let saved = try XCTUnwrap(session.page(oct))
        XCTAssertEqual(cells(names.map { SpanName.split($0)?.local ?? $0 }, on: saved), [.day(oct8), .day(oct8), .day(oct15)],
                       "October holds the three, cell-relative")
        XCTAssertEqual(session.layout.cells, before.cells, "no cell of any month moved")
        XCTAssertEqual(session.floors, floors, "the floors stay")
        for (old, new) in zip(months(before), months(session.layout)) {
            XCTAssertEqual(new.rows.map(\.frame), old.rows.map(\.frame), "\(new.pageId): its rows")
            XCTAssertEqual(new.memo, old.memo, "\(new.pageId): its separator line and its memo")
        }
        XCTAssertEqual(rig.paper, paper, "the same paper")
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "the drawing is not built again (§3.3)")
        assertStill(shown, screenRects(rig.canvas, rig.ledger), "「土」")
        XCTAssertEqual(rig.zoom, zoom, accuracy: 1e-9, "the zoom stays")
        XCTAssertEqual(rig.canvas.minimumZoomScale, lowest, accuracy: 1e-9, "the lowest zoom stays")
    }

    /// §3.2 2, §3.3, §3.4 (A3), §3.5: Y2's word written fast in 2026's 10/07 on a window of years (2024 … 2028, the portrait
    /// 11-inch iPad). The upper part and the long stroke ask for room; the session lays the window out again (a new
    /// `windowVersion`) with the 31 rows of 60 on every year — the 7th's row grows on no year — so the paper is `==` the one
    /// the canvas had, the drawing is not built again, each stroke is where it was on the screen, and the zoom and the lowest
    /// zoom (984 / 1,860) stay. In 1.4.3 the 7th's row grew to 85.75 lu on every year of the window (MS2, MF2).
    func testAWordOnAWindowOfYearsKeepsThePaperTheRowsAndTheZoom() async throws {
        let session = await open(.year, focus: oct16, orientation: .portrait)
        guard SpanKinds.joined.contains(.year) else {
            XCTAssertNil(PaperSpan.window(for: session.layout, focus: session.focusSlot), "the year does not join: one page at a time")
            return
        }
        XCTAssertEqual(session.pageIds, [y2024, y2025, y2026, y2027, y2028])
        let rig = await attach(session, size: yearArea)
        XCTAssertEqual(rig.zoom, 984.0 / 1_860, accuracy: 1e-4, "opens at the opening zoom")
        let before = session.layout
        let floors = session.floors
        let paper = try XCTUnwrap(rig.paper, "the canvas's paper of a window of years is the window")
        for page in years(before) {
            XCTAssertEqual(page.rows.map(\.frame.height), Array(repeating: CGFloat(60), count: 31), "\(page.pageId): 31 rows of 60")
        }
        let zoom = rig.zoom
        let lowest = rig.canvas.minimumZoomScale
        XCTAssertEqual(lowest, 984.0 / 1_860, accuracy: 1e-4, "the lowest zoom, the window's paper")
        let builds = rig.coordinator.setDrawingCount
        let version = session.windowVersion
        let upper = try cell(oct7, of: y2026, session)
        XCTAssertEqual(upper.height, 60, accuracy: 0.001)
        XCTAssertEqual(try cell(oct8InYear, of: y2026, session).minY, upper.maxY, accuracy: 0.001, "10/08 right under 10/07")

        let names = try writeFast(word, over: upper, canvas: rig.canvas, coordinator: rig.coordinator)
        let shown = screenRects(rig.canvas, rig.ledger)
        XCTAssertEqual(shown.count, 3)
        await waitPastTheSettle()

        XCTAssertEqual(cells(names, on: rig.ledger.page), [oct7, oct7, oct8InYear].map { SpanName.prefixed($0, page: y2026) },
                       "the upper part and the long stroke are 10/07's, the lower part 10/08's")
        let long = try XCTUnwrap(rig.ledger.page.strokes[names[1]])
        XCTAssertEqual(YearLayoutEngine.rowHeight(laneCount: 0, inkBottom: long.bottom), 85.75, accuracy: 0.001,
                       "the long stroke would have made the 7th's row 85.75 lu (an older version's look)")
        XCTAssertGreaterThanOrEqual(rig.probe.inkBounds, 1, "the long stroke asked for room (§3.3)")
        XCTAssertGreaterThan(session.windowVersion, version, "the session laid the window out again")
        XCTAssertEqual(rig.coordinator.spanAppliedWindowVersion, session.windowVersion, "the canvas took it")
        let saved = try XCTUnwrap(session.page(y2026))
        XCTAssertEqual(cells(names.map { SpanName.split($0)?.local ?? $0 }, on: saved), [oct7, oct7, oct8InYear],
                       "2026 holds the three, cell-relative")
        XCTAssertEqual(session.layout.cells, before.cells, "no cell of any year moved")
        XCTAssertEqual(session.floors, floors, "the floors stay")
        for (old, new) in zip(years(before), years(session.layout)) {
            XCTAssertEqual(new.rows.map(\.frame), old.rows.map(\.frame), "\(new.pageId): its rows")
            XCTAssertEqual(new.size, old.size, "\(new.pageId): its paper")
        }
        XCTAssertEqual(rig.paper, paper, "the same paper")
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "the drawing is not built again (§3.3)")
        assertStill(shown, screenRects(rig.canvas, rig.ledger), "the word")
        XCTAssertEqual(rig.zoom, zoom, accuracy: 1e-9, "the zoom stays")
        XCTAssertEqual(rig.canvas.minimumZoomScale, lowest, accuracy: 1e-9, "the lowest zoom stays")
    }
}
