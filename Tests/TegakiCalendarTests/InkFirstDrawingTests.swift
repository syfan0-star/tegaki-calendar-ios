@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md 0k-59, docs/R1_5_1.md L74): the drawing a page opens with goes on the canvas again one
// main-actor turn after the first zoom, the empty drawing first, in one synchronous step (`redrawAfterFirstZoom`). PencilKit
// left whole tiles undrawn for good when the only drawing came before the canvas had its size and zoom (`attach`); that is
// not visible to XCTest, so these tests hold the order and the safety of the window between `attach` and that turn: the
// redraw comes after the first zoom and not inside its layout pass, empty first (PencilKit reports each assignment at once,
// here too: two reports the guard skips, `c` in the probe's trace), with nothing left on PencilKit's undo; a diff on any
// turn in between erases nothing; a stroke, ↶, a page change (also one held by an event), a detach, the pen down at that
// turn, an outside change while the screen holds an event (the redraw waits for the hold, 1.5 R4-6), and the joined window
// (its attach and detach) stay as they were. Not frozen (no table lists this file). The canvas is built as `makeUIView`
// builds it (`InkCanvasContainerView`, `Coordinator.attach`), PencilKit's reports stood in for as `InkCanvasViewTests` does.

@MainActor
final class InkFirstDrawingTests: XCTestCase {
    /// 2026-10-07 (a Wednesday) at 10:00 in the device's time zone, like the screenshot mode.
    private let now = DayKey(year: 2026, month: 10, day: 7).startOfDay().addingTimeInterval(10 * 3600)
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private let pen = CanvasTool.ink(InkPresets.defaultPen)

    /// What the canvas wrote back to its owner (`InkCanvasViewTests`' `PageWrites`, copied).
    private final class PageWrites: @unchecked Sendable {
        private(set) var page: InkPage
        private(set) var pages: [InkPage] = []

        init(_ page: InkPage) {
            self.page = page
        }

        var binding: Binding<InkPage> {
            Binding(get: { self.page }, set: { page in
                self.page = page
                self.pages.append(page)
            })
        }
    }

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let written: PageWrites
        var canvas: PKCanvasView { container.canvasView }
        var ledger: InkLedger { coordinator.ledger }

        /// The parent's layout pass at a size (the first one gives the first zoom).
        func layout(width: CGFloat = 1024, height: CGFloat = 1180) {
            container.frame = CGRect(x: 0, y: 0, width: width, height: height)
            container.layoutSubviews()
        }

        /// The ids the canvas shows (nil for a stroke the ledger does not know).
        var shownIds: [String?] { canvas.drawing.strokes.map { ledger.id(of: $0) } }
    }

    // MARK: Fixtures

    private func month(_ number: Int) -> (layout: MonthPageLayout, paper: PaperContent) {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: number), events: [], inkBottoms: [:], now: now))
        let paper = PaperContent.month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars,
                                                         chips: layout.timedChips, holidayNames: [:]))
        return (layout, paper)
    }

    /// The month `layout` with stored strokes `ids` in `day`'s cell (a 60 lu line each, 30 lu apart).
    private func page(_ layout: MonthPageLayout, _ ids: [String], day: DayKey) -> InkPage {
        var page = InkPage.empty(pageId: layout.pageId)
        for (i, id) in ids.enumerated() {
            let y = 40 + CGFloat(i) * 30
            let points = [(CGFloat(20), y), (50, y), (80, y)].enumerated().map { j, p in
                InkPoint(x: p.0, y: p.1, dtMs: j * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571)
            }
            page.add(InkStroke(id: id, cell: .day(day), tool: .pen, color: "#1f2937", t: 1_790_000_000_000 + i, dev: "ipad-1", points: points))
        }
        return page
    }

    private func makeView(_ layout: MonthPageLayout, _ paper: PaperContent, written: PageWrites, tool: CanvasTool? = nil,
                          undoTrigger: Int = 0) -> InkCanvasView {
        InkCanvasView(layout: layout, paper: paper, tool: tool ?? pen, allowFinger: false, page: written.binding,
                      initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: undoTrigger, redoTrigger: 0)
    }

    /// October with the strokes a, b, c on 10/7, attached as `makeUIView` attaches it; not laid out, nothing awaited.
    private func attachOctober(tool: CanvasTool? = nil) -> Rig {
        let (layout, paper) = month(10)
        let written = PageWrites(page(layout, ["a", "b", "c"], day: wednesday))
        let view = makeView(layout, paper, written: written, tool: tool)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: paper))
        coordinator.attach(container)
        return Rig(coordinator: coordinator, container: container, written: written)
    }

    /// A short pen stroke (5 points 3 lu apart) at `origin` in paper coordinates.
    private func makeStroke(at origin: CGPoint) -> PKStroke {
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 3, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.01,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()), transform: .identity, mask: nil)
    }

    /// A new stroke on the canvas, reported as PencilKit reports it.
    private func draw(_ stroke: PKStroke, on canvas: PKCanvasView, _ coordinator: InkCanvasView.Coordinator) {
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [stroke])
        coordinator.canvasViewDrawingDidChange(canvas)
    }

    /// The queued main-actor work (the next-turn deliveries).
    private func settle(_ turns: Int = 8) async {
        for _ in 0..<turns {
            await Task.yield()
        }
    }

    /// The canvas changes the guard skipped as our own since `startProbe` (`c` in the probe's trace, `probeNote`).
    /// PencilKit tells of each assignment at once, so the redraw leaves two (the empty drawing, then the ledger's); the
    /// same drawing set again, which healed nothing, would leave one.
    private func ownSets(_ coordinator: InkCanvasView.Coordinator) -> Int {
        let value = coordinator.probeValue()
        guard let start = value.range(of: "trace=") else { return -1 }
        return value[start.upperBound...].split(separator: " ").filter { $0.split(separator: "@").first == "c" }.count
    }

    // MARK: The order

    /// The fault of L74: as 1.5 and earlier did, the only drawing went on in `attach` (no size, zoom 1). Now it goes on again
    /// one turn after the first zoom, not inside the layout pass (in the same pass 4 of 113 launches stayed short), the
    /// empty drawing first (the same drawing again stayed short in 20 of 40): two assignments PencilKit told of (the
    /// empty drawing, then the ledger's), and 3 strokes after them, at the first zoom's scale. Every stroke is the
    /// ledger's; nothing was written, erased or put on any undo stack; later layout passes (the same size, then a
    /// rotation) put nothing on again.
    func testTheDrawingGoesOnAgainOneTurnAfterTheFirstZoomEmptyFirst() async {
        let rig = attachOctober()
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, "attach still sets the drawing (the window holds the real strokes)")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1)
        rig.coordinator.startProbe()
        rig.layout()
        let zoom = rig.canvas.zoomScale
        XCTAssertEqual(zoom, 1024.0 / 1400, accuracy: 1e-6, "the first zoom (the iPad's month, fit to width)")
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "not inside the layout pass of the first zoom")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1)
        XCTAssertEqual(ownSets(rig.coordinator), 0, "no assignment inside the layout pass")

        await settle()
        guard let redraw = rig.coordinator.lastFirstRedraw else { return XCTFail("no redraw after the first zoom") }
        XCTAssertEqual(ownSets(rig.coordinator), 2, "the empty drawing first, then the ledger's (one report each)")
        XCTAssertEqual(redraw.drawn, 3, "the ledger's strokes")
        XCTAssertEqual(redraw.zoom, zoom, accuracy: 1e-6, "at the first zoom's scale, not at 1")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 2)
        XCTAssertEqual(Set(rig.shownIds.compactMap { $0 }), ["a", "b", "c"], "every stroke shown is the ledger's")
        XCTAssertEqual(rig.shownIds.count, 3)
        XCTAssertEqual(rig.ledger.page.liveStrokeIds.sorted(), ["a", "b", "c"])
        XCTAssertTrue(rig.ledger.page.deleted.isEmpty, "nothing erased")
        XCTAssertTrue(rig.written.pages.isEmpty, "nothing written back")
        XCTAssertFalse(rig.ledger.canUndo, "no step of the ledger's history")
        XCTAssertFalse(rig.canvas.undoManager?.canUndo ?? false, "PencilKit's undo emptied")

        rig.layout()
        rig.layout(width: 1366, height: 838)
        await settle()
        XCTAssertEqual(rig.coordinator.setDrawingCount, 2, "only the first zoom puts the drawing on again")
        XCTAssertEqual(ownSets(rig.coordinator), 2)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3)
        rig.coordinator.detach()
    }

    /// The step is one synchronous block: on every turn from `attach` to well after the redraw the canvas holds the three
    /// strokes, and a diff then (PencilKit's change, as `canvasViewDrawingDidChange`) takes nothing in and erases nothing.
    /// Split over two turns, the empty canvas would meet the full map in that diff and tombstone every stroke (the one page
    /// has no guard against it), and the page would be written.
    func testADiffOnAnyTurnAroundTheRedrawErasesNothing() async {
        let rig = attachOctober(tool: .eraser)
        rig.layout()
        for turn in 0..<12 {
            XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, "the canvas holds the strokes (turn \(turn))")
            rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
            XCTAssertEqual(rig.ledger.page.liveStrokeIds.sorted(), ["a", "b", "c"], "nothing erased (turn \(turn))")
            XCTAssertTrue(rig.ledger.page.deleted.isEmpty, "no tombstone (turn \(turn))")
            await Task.yield()
        }
        XCTAssertNotNil(rig.coordinator.lastFirstRedraw, "the redraw came in these turns")
        XCTAssertTrue(rig.written.pages.isEmpty, "nothing written back")
        XCTAssertFalse(rig.ledger.canUndo)
        rig.coordinator.detach()
    }

    // MARK: The window between attach and the redraw

    /// A stroke before the redraw's turn: the diff takes it in (the ledger and the written page hold four), and the redraw
    /// shows all four. Nothing of the stored three is lost or written as erased.
    func testAStrokeBeforeTheRedrawIsKeptAndShown() async {
        let rig = attachOctober()
        rig.layout()
        draw(makeStroke(at: CGPoint(x: 300, y: 600)), on: rig.canvas, rig.coordinator)
        XCTAssertEqual(rig.ledger.page.liveStrokeCount, 4)
        XCTAssertEqual(rig.written.page.liveStrokeCount, 4, "written back with the three stored strokes")

        await settle()
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 4)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 4)
        XCTAssertFalse(rig.shownIds.contains(nil), "every stroke shown is the ledger's")
        XCTAssertEqual(rig.ledger.page.liveStrokeCount, 4)
        XCTAssertTrue(rig.ledger.page.deleted.isEmpty)
        for write in rig.written.pages {
            XCTAssertTrue(Set(write.liveStrokeIds).isSuperset(of: ["a", "b", "c"]), "every write keeps a, b and c")
            XCTAssertTrue(write.deleted.isEmpty)
        }
        XCTAssertTrue(rig.ledger.canUndo, "the stroke is a step of the history (and nothing else)")
        rig.coordinator.detach()
    }

    /// ↶ before the redraw's turn takes the new stroke away (applied at once: the pen is up); the redraw then shows the
    /// stored three, and the ledger and the last write agree with it.
    func testUndoBeforeTheRedrawIsKept() async {
        let rig = attachOctober()
        rig.layout()
        draw(makeStroke(at: CGPoint(x: 300, y: 600)), on: rig.canvas, rig.coordinator)
        let (layout, paper) = month(10)
        rig.coordinator.update(from: makeView(layout, paper, written: rig.written, undoTrigger: 1))
        XCTAssertEqual(rig.ledger.page.liveStrokeIds.sorted(), ["a", "b", "c"], "↶ landed")

        await settle()
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 3)
        XCTAssertEqual(Set(rig.shownIds.compactMap { $0 }), ["a", "b", "c"])
        XCTAssertEqual(rig.shownIds.count, 3)
        XCTAssertEqual(rig.written.page.liveStrokeIds.sorted(), ["a", "b", "c"], "the last write is after ↶")
        XCTAssertTrue(rig.ledger.canRedo, "↷ is still there")
        rig.coordinator.detach()
    }

    /// `detach` before the redraw's turn: the redraw does nothing (no drawing set, nothing written).
    func testADetachBeforeTheRedrawSetsNothing() async {
        let rig = attachOctober()
        rig.layout()
        rig.coordinator.detach()
        await settle()
        XCTAssertNil(rig.coordinator.lastFirstRedraw)
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1, "only attach's")
        XCTAssertTrue(rig.written.pages.isEmpty)
    }

    /// Another page in the same canvas before the redraw's turn (`resetScroll`, the tests' path; the app gives each page
    /// its own canvas): the new page is built and zoomed at once, and only the newest first zoom's redraw acts — once, with
    /// November's stroke. Nothing of October reaches November or is written.
    func testAPageChangeBeforeTheRedrawRedrawsOnlyTheNewPage() async {
        let rig = attachOctober()
        rig.layout()
        let (november, novemberPaper) = month(11)
        let other = PageWrites(page(november, ["x"], day: DayKey(year: 2026, month: 11, day: 4)))
        rig.coordinator.update(from: makeView(november, novemberPaper, written: other))
        XCTAssertEqual(rig.ledger.page.pageId, november.pageId)
        XCTAssertEqual(rig.shownIds, ["x"], "November built at once (the pen is up)")
        let builds = rig.coordinator.setDrawingCount

        await settle()
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds + 1, "one redraw: October's turn found a newer first zoom")
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 1)
        XCTAssertEqual(rig.shownIds, ["x"])
        XCTAssertEqual(rig.ledger.page.liveStrokeIds, ["x"])
        XCTAssertTrue(rig.written.pages.isEmpty, "nothing written into October")
        for write in other.pages {
            XCTAssertEqual(Array(write.strokes.keys), ["x"], "nothing of October in November")
        }
        rig.coordinator.detach()
    }

    /// The same page change while the screen holds an event (1.5 R4-6: nothing lands then, so the new page waits for its
    /// rebuild with the pen up — the one time `resetScroll` outlives the update without a pen): October's redraw does
    /// nothing (the canvas keeps October's three strokes; November's ledger never goes on the old geometry). When the hold
    /// ends November is built, and its own first zoom's redraw shows its stroke.
    func testAPageChangeHeldByAnEventWaitsForItsOwnRedraw() async {
        let rig = attachOctober()
        rig.layout()
        let (november, novemberPaper) = month(11)
        let other = PageWrites(page(november, ["x"], day: DayKey(year: 2026, month: 11, day: 4)))
        var held = makeView(november, novemberPaper, written: other)
        held.holdForEvent = true
        rig.coordinator.update(from: held)
        XCTAssertEqual(rig.ledger.page.pageId, november.pageId)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, "October's drawing while the event holds the paper")

        await settle()
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "October's turn did nothing: November waits for its rebuild")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1, "only attach's")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3)

        rig.coordinator.update(from: makeView(november, novemberPaper, written: other)) // the hold ends
        XCTAssertEqual(rig.shownIds, ["x"], "November built when the hold ended")
        await settle()
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 1, "November's own redraw")
        XCTAssertEqual(rig.shownIds, ["x"])
        XCTAssertEqual(rig.ledger.page.liveStrokeIds, ["x"])
        XCTAssertTrue(rig.written.pages.isEmpty, "nothing written into October")
        for write in other.pages {
            XCTAssertEqual(Array(write.strokes.keys), ["x"], "nothing of October in November")
        }
        rig.coordinator.detach()
    }

    /// With the canvas in a window (so it has PencilKit's undo manager, as on the screen), the redraw leaves nothing to
    /// undo: a three-finger undo cannot take the canvas back to the empty drawing (a diff would then erase every stroke).
    /// In the test host PencilKit put nothing on that manager for these assignments even without `removeAllActions`
    /// (2026-12-16, iOS 27.2), so this holds the state on the screen's terms and would catch PencilKit starting to.
    func testTheRedrawLeavesNothingOnPencilKitsUndo() async throws {
        let rig = attachOctober()
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1024, height: 1180))
        window.addSubview(rig.container)
        defer { rig.container.removeFromSuperview() }
        let undo = try XCTUnwrap(rig.canvas.undoManager, "the window gives the canvas an undo manager")
        rig.layout()
        await settle()
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 3)
        XCTAssertFalse(undo.canUndo, "nothing on PencilKit's undo after the redraw")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3)
        rig.coordinator.detach()
    }

    /// The pen down at the redraw's turn: nothing is put on under it, nor in the settle wait after the lift; the redraw comes
    /// on the turn after the apply that ends the wait, with the stroke the pen wrote.
    func testThePenDownAtTheTurnPutsTheRedrawAfterTheLift() async {
        let rig = attachOctober()
        rig.coordinator.startProbe()
        rig.layout()
        rig.coordinator.canvasViewDidBeginUsingTool(rig.canvas)
        await settle()
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "not under the pen")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1)
        draw(makeStroke(at: CGPoint(x: 300, y: 600)), on: rig.canvas, rig.coordinator)
        rig.coordinator.canvasViewDidEndUsingTool(rig.canvas)
        await settle()
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "not in the settle wait")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1)

        XCTAssertEqual(ownSets(rig.coordinator), 0, "nothing set under the pen or in the settle wait")
        rig.coordinator.endSettleWaitForTesting()
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "on the next turn, not inside the apply")
        await settle()
        XCTAssertEqual(ownSets(rig.coordinator), 2, "the empty drawing first, then the ledger's")
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 4, "with the stroke written under the pen")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 4)
        XCTAssertFalse(rig.shownIds.contains(nil))
        XCTAssertEqual(rig.ledger.page.liveStrokeCount, 4)
        XCTAssertTrue(rig.ledger.page.deleted.isEmpty)
        rig.coordinator.detach()
    }

    /// A change of the same page from outside (a sync) while the screen holds an event, before the redraw's turn: `update`
    /// takes it into the ledger at once and the rebuild waits for the hold (1.5 R4-6: nothing lands while the screen
    /// holds an event). The redraw waits too; it would otherwise put the changed page on the canvas during the hold. When
    /// the hold ends the rebuild lands, and the owed redraw comes on the next turn with the four strokes. Nothing is
    /// written back or erased.
    func testAnOutsideChangeDuringAnEventHoldPutsTheRedrawAfterTheHold() async {
        let rig = attachOctober()
        rig.layout()
        let (layout, paper) = month(10)
        let outside = PageWrites(page(layout, ["a", "b", "c", "d"], day: wednesday))
        var held = makeView(layout, paper, written: outside)
        held.holdForEvent = true
        rig.coordinator.update(from: held)
        XCTAssertEqual(rig.ledger.page.liveStrokeCount, 4, "the ledger took the outside change at once")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, "the rebuild waits for the hold")

        await settle()
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "the redraw waits for the hold too")
        XCTAssertEqual(rig.coordinator.setDrawingCount, 1, "only attach's")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 3, "nothing landed during the hold")

        rig.coordinator.update(from: makeView(layout, paper, written: outside)) // the hold ends
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 4, "the rebuild landed when the hold ended")
        XCTAssertNil(rig.coordinator.lastFirstRedraw, "the owed redraw comes on the next turn, not inside the apply")
        let builds = rig.coordinator.setDrawingCount
        await settle()
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds + 1, "one redraw after the hold")
        XCTAssertEqual(rig.coordinator.lastFirstRedraw?.drawn, 4)
        XCTAssertEqual(Set(rig.shownIds.compactMap { $0 }), ["a", "b", "c", "d"], "every stroke shown is the ledger's")
        XCTAssertEqual(rig.shownIds.count, 4)
        XCTAssertTrue(rig.ledger.page.deleted.isEmpty, "nothing erased")
        XCTAssertTrue(rig.written.pages.isEmpty, "nothing written back")
        XCTAssertTrue(outside.pages.isEmpty, "nothing written back")
        rig.coordinator.detach()
    }

    // MARK: The joined window (1.3)

    private let nov16 = DayKey(year: 2026, month: 11, day: 16)

    /// The joined window's bed: the live engine of `SessionTestBed`, the canvas's own sleeper (released after the detach, as
    /// `InkCanvasSpanTests`' tearDown does) and the faults of the window's bookkeeping (none expected).
    @MainActor
    private final class WindowBed {
        let bed: SessionTestBed
        let canvasSleeper = TestSleeper()
        var faults: [String] = []
        private let savedOnFault: (String) -> Void

        init() throws {
            bed = try SessionTestBed("InkFirstDrawingTests")
            savedOnFault = SpanSession.onFault
            SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        }

        func close() async {
            await canvasSleeper.advance()
            SpanSession.onFault = savedOnFault
            bed.tearDown()
        }
    }

    /// The week session around 11/16 (iPad 11 portrait, five weeks), 11/16 and 11/23 stored with two strokes each, and its
    /// canvas attached as `makeUIView` attaches it (an `InkBandCanvasView`); not laid out, nothing awaited.
    private func attachWindow(_ window: WindowBed, tool: CanvasTool) async throws -> (InkCanvasView.Coordinator, InkCanvasContainerView, SpanSession) {
        let bed = window.bed
        for (pageId, ids) in [("w-2026-11-16", ["d", "e"]), ("w-2026-11-23", ["f", "g"])] {
            var stored = InkPage.empty(pageId: pageId)
            for (i, id) in ids.enumerated() {
                stored.add(bed.stroke(id, cell: .grid, x: 300, y: 400 + CGFloat(i) * 60, t: 1_790_000_001_000 + i))
            }
            try bed.store.save(stored)
        }
        let session = bed.session(.week, focus: nov16)
        await session.prefetch()
        let focus = try XCTUnwrap(session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)] as? WeekPageLayout)
        let sleeper = window.canvasSleeper
        let view = InkCanvasView(layout: session.layout, paper: .week(WeekPaperContent(layout: focus)),
                                 tool: tool, allowFinger: false, page: .constant(InkPage(pageId: session.layout.pageId)), initialScrollY: 0,
                                 onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, span: session,
                                 sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        return (coordinator, container, session)
    }

    /// The joined path takes the same step after its first zoom (`setDrawing`'s form, not the window's): the four strokes
    /// shown, every one the window's. With the eraser in hand (the joined path takes removals then, under 20 strokes) a
    /// diff on every turn around it takes nothing: no delta and no unrouted name reach the inbox.
    func testTheJoinedWindowIsRedrawnAfterItsFirstZoomAndLosesNothing() async throws {
        let window = try WindowBed()
        let (coordinator, container, session) = try await attachWindow(window, tool: .eraser)
        let canvas = container.canvasView
        XCTAssertEqual(canvas.drawing.strokes.count, 4)
        coordinator.startProbe()
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        XCTAssertNil(coordinator.lastFirstRedraw, "not inside the layout pass")
        XCTAssertEqual(ownSets(coordinator), 0)
        for turn in 0..<24 {
            XCTAssertEqual(canvas.drawing.strokes.count, 4, "the canvas holds the strokes (turn \(turn))")
            coordinator.canvasViewDrawingDidChange(canvas)
            await Task.yield()
        }
        XCTAssertEqual(ownSets(coordinator), 2, "the empty drawing first, then the window's")
        XCTAssertEqual(coordinator.lastFirstRedraw?.drawn, 4)
        XCTAssertEqual(coordinator.lastFirstRedraw?.zoom ?? 0, canvas.zoomScale, accuracy: 1e-6)
        XCTAssertNotEqual(canvas.zoomScale, 1, accuracy: 0.01)
        XCTAssertFalse(canvas.drawing.strokes.map { coordinator.ledger.id(of: $0) }.contains(nil), "every stroke the window's")
        XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, 4)
        XCTAssertTrue(coordinator.ledger.page.deleted.isEmpty)
        XCTAssertTrue(session.inbox.deltas.isEmpty, "no delta")
        XCTAssertTrue(session.inbox.unrouted.isEmpty)
        coordinator.detach()
        XCTAssertTrue(session.inbox.deltas.isEmpty, "the detach found nothing to send")
        await window.close()
        XCTAssertEqual(window.faults, [], "no fault of the window's bookkeeping")
    }

    /// The joined canvas taken away before the redraw's turn (`detachSpan` with the canvas as `attach` left it): no delta,
    /// the window it hands to the inbox holds all four strokes, and the redraw does nothing.
    func testTheJoinedWindowDetachedBeforeTheRedrawLosesNothing() async throws {
        let window = try WindowBed()
        let (coordinator, container, session) = try await attachWindow(window, tool: .eraser)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        coordinator.detach()
        XCTAssertTrue(session.inbox.deltas.isEmpty, "no delta")
        XCTAssertEqual(session.inbox.latestWindow?.ledgerPage.liveStrokeCount, 4, "the window in the inbox holds every stroke")
        await settle(24)
        XCTAssertNil(coordinator.lastFirstRedraw)
        XCTAssertEqual(coordinator.setDrawingCount, 1, "only attach's")
        XCTAssertTrue(session.inbox.deltas.isEmpty)
        await window.close()
        XCTAssertEqual(window.faults, [], "no fault of the window's bookkeeping")
    }
}
