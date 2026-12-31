import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: the container gets another size while `layoutSubviews` runs. PencilKit's 「すべてを選択」 brings the keyboard's
/// notice, SwiftUI makes the paper 291.5 pt high, the zoom of that pass scrolls the canvas, PencilKit lets its selection go, and
/// the paper is 773 pt high again before the pass has ended. UIKit sends no pass for that change: the canvas stayed 291.5 pt high
/// at the smaller zoom, and what was written under it never arrived.
///
/// The rig is `InkCanvasWidthCentreTests`' (frozen; copied, not touched): a container outside a window, `layoutSubviews()` called
/// as UIKit calls it, so nothing here waits for a keyboard. The canvas is one whose zoom setter puts the container's size back once.
/// The joined pages: the rig of `InkCanvasSpanTests` (frozen; its helpers are private there) with the same canvas in the place of the
/// `InkBandCanvasView`, which only asks whether its pan may begin.
@MainActor
final class InkCanvasLayoutAgainTests: XCTestCase {
    /// PencilKit's part: after the next zoom this canvas is given, `afterZoom` runs once, inside the setter.
    private final class SpringingCanvas: PKCanvasView {
        var afterZoom: (() -> Void)?
        override var zoomScale: CGFloat {
            didSet {
                let run = afterZoom
                afterZoom = nil
                run?()
            }
        }
    }

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let canvas: SpringingCanvas

        func layout(_ size: CGSize) {
            container.frame = CGRect(origin: .zero, size: size)
            container.layoutSubviews()
        }

        /// The keyboard's size arrives, and is taken back inside the pass, after `meanwhile`.
        func layoutAndSpringBack(_ short: CGSize, to whole: CGSize, meanwhile: @escaping () -> Void = {}) {
            canvas.afterZoom = { [container] in
                meanwhile()
                container.frame = CGRect(origin: .zero, size: whole)
            }
            layout(short)
            XCTAssertNil(canvas.afterZoom, "the pass set a zoom (else this test tests nothing)")
        }
    }

    private let now = DayKey(year: 2026, month: 10, day: 7).startOfDay().addingTimeInterval(10 * 3600)
    /// The iPad's landscape paper and what the keyboard's notice left of it (measured: 773 and 291.5 pt high).
    private let whole = CGSize(width: 1376, height: 773), short = CGSize(width: 1376, height: 291.5)
    private let open: CGFloat = 773.0 / 2400

    /// The day of 10/7 (1000 × 8400 lu: the 24 hours, 2400, and the free memo area) at its opening zoom.
    private func makeRig() async -> Rig {
        let view = dayView(7)
        XCTAssertGreaterThan(view.layout.size.height, 8000, "the memo area is there to scroll into")
        let coordinator = InkCanvasView.Coordinator(parent: view), canvas = SpringingCanvas()
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: canvas)
        coordinator.attach(container)
        let rig = Rig(coordinator: coordinator, container: container, canvas: canvas)
        rig.layout(whole)
        await settle()
        XCTAssertEqual(canvas.zoomScale, open, accuracy: 1e-4)
        return rig
    }

    private func dayView(_ day: Int, bottomClearance: CGFloat = 0) -> InkCanvasView {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: DayKey(year: 2026, month: 10, day: day), events: [], inkBottoms: [:], now: now))
        var view = InkCanvasView(layout: layout, paper: .day(DayPaperContent(layout: layout)), tool: .eraser, allowFinger: false,
                                 page: .constant(InkPage.empty(pageId: layout.pageId)), initialScrollY: 0, initialScrollX: 0, onTap: { _, _ in },
                                 onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, onZoomRatioChange: { _ in })
        view.bottomClearance = bottomClearance
        return view
    }

    private func settle(_ turns: Int = 8) async { for _ in 0..<turns { await Task.yield() } }

    private func assertWhole(_ rig: Rig, _ step: String, line: UInt = #line) {
        XCTAssertEqual(rig.canvas.frame, rig.container.bounds, "\(step): the canvas covers the paper", line: line)
        XCTAssertEqual(rig.container.overlayView.frame, rig.container.bounds, "\(step): the overlay too", line: line)
        XCTAssertEqual(rig.canvas.zoomScale, open, accuracy: 1e-4, "\(step): the opening zoom", line: line)
    }

    /// Red in 1.8: the canvas stays 291.5 pt high at 0.1215.
    func testTheCanvasFollowsASizeThatComesBackDuringThePass() async {
        let rig = await makeRig()
        for step in ["once", "again"] {
            rig.layoutAndSpringBack(short, to: whole)
            assertWhole(rig, step)
            XCTAssertEqual(rig.canvas.contentOffset.y, 0, accuracy: 0.5, "\(step): the top")
        }
    }

    /// The top of the view at 4,000 lu, in the memo area. Red in 1.8, and red with a second pass alone: the first pass clamps y with
    /// the small zoom and the whole height (at most 2,036 lu), and the second starts from there.
    func testThePlaceInTheMemoAreaIsKept() async {
        let rig = await makeRig()
        rig.canvas.contentOffset = CGPoint(x: rig.canvas.contentOffset.x, y: 4000 * open)
        rig.coordinator.scrollViewDidScroll(rig.canvas)
        let before = rig.canvas.contentOffset
        rig.layoutAndSpringBack(short, to: whole)
        assertWhole(rig, "scrolled")
        XCTAssertEqual(rig.canvas.contentOffset.y, before.y, accuracy: 0.5, "the same hours and lines at the top")
        XCTAssertEqual(rig.canvas.contentOffset.x, before.x, accuracy: 0.5)
    }

    /// What is put back lies on the paper: from a pull past the top it is the top, and at the paper's end it is the new end once the round
    /// button's clearance went inside the pass. Red without the clamp (-90, and 60 pt under the end).
    func testThePlacePutBackLiesOnThePaper() async {
        let rig = await makeRig()
        rig.canvas.contentOffset.y = -90
        rig.layoutAndSpringBack(short, to: whole)
        assertWhole(rig, "pulled")
        XCTAssertEqual(rig.canvas.contentOffset.y, 0, accuracy: 0.5, "the top")

        rig.coordinator.update(from: dayView(7, bottomClearance: 60))
        await settle()
        let end = rig.canvas.contentSize.height - whole.height
        rig.canvas.contentOffset.y = end + 60
        rig.layoutAndSpringBack(short, to: whole) { [self] in rig.coordinator.update(from: dayView(7)) }
        assertWhole(rig, "the clearance gone")
        XCTAssertEqual(rig.canvas.contentOffset.y, end, accuracy: 0.5, "the paper's end")
    }

    /// Another page came inside the pass: the place of the page before is not put on it. Red without the page in the question (4,000 lu).
    func testAPageTurnedInsideThePassDoesNotTakeTheOldPlace() async {
        let rig = await makeRig()
        rig.canvas.contentOffset = CGPoint(x: rig.canvas.contentOffset.x, y: 4000 * open)
        rig.coordinator.scrollViewDidScroll(rig.canvas)
        rig.layoutAndSpringBack(short, to: whole) { [self] in rig.coordinator.update(from: dayView(8)) }
        await settle()
        assertWhole(rig, "turned")
        XCTAssertLessThan(rig.canvas.contentOffset.y / open, 2100, "not the old page's 4,000 lu")
    }

    /// Green in 1.8 too: a turn, Split View, a keyboard that stays (the event sheet) and its going are one pass each, and the place stays.
    /// Red if the second pass ran whenever the size changed. The top at 1,500 lu, not deeper than about 2,036: from there on UIKit
    /// itself moves the offset when the frame gets taller at the small zoom, before the pass (`offsetBeforeNewFrame`), in 1.8 as here.
    func testAnOrdinaryChangeIsOnePass() async {
        let rig = await makeRig()
        rig.canvas.contentOffset = CGPoint(x: rig.canvas.contentOffset.x, y: 1500 * open)
        rig.coordinator.scrollViewDidScroll(rig.canvas)
        var passes = 0
        let pass = rig.container.onLayout
        rig.container.onLayout = { passes += 1; pass?() }
        for (size, what) in [(short, "the keyboard stays"), (whole, "it goes"), (CGSize(width: 684, height: 773), "Split View"), (whole, "back"),
                             (CGSize(width: 1032, height: 1117), "a turn"), (whole, "turned back"), (whole, "the same size again")] {
            passes = 0
            rig.layout(size)
            XCTAssertEqual(passes, 1, what)
            XCTAssertEqual(rig.canvas.frame, rig.container.bounds, what)
            XCTAssertEqual(rig.canvas.contentOffset.y / rig.canvas.zoomScale, 1500, accuracy: 12, "\(what): the top of the view (lu)")
        }
    }

    /// A size that changes in every pass gets two passes, not more. Red with `while` in the place of `guard` (it would never end: the
    /// size stops changing after 20), and in 1.8 (one pass).
    func testNeverAThirdPass() async {
        let rig = await makeRig()
        var passes = 0
        let pass = rig.container.onLayout
        rig.container.onLayout = { [container = rig.container] in
            passes += 1
            pass?()
            if passes < 20 { container.frame.size.height -= 10 }
        }
        rig.layout(CGSize(width: 1376, height: 700))
        XCTAssertEqual(passes, 2)
    }

    /// The joined pages (the default): five days, or the weeks, on their side, opened at the top and in the memo area. The size springs back
    /// inside the pass, twice: the whole canvas, the same page in the middle, the same place at the top of the view.
    /// Red in 1.8 (the canvas stays short), and red in the memo area with a second pass alone.
    func testTheJoinedPagesKeepThePageAndThePlace() async throws {
        let bed = try SessionTestBed("InkCanvasLayoutAgainTests"), sleeper = TestSleeper()
        var faults: [String] = []
        let saved = SpanSession.onFault
        SpanSession.onFault = { faults.append($0) }
        defer {
            SpanSession.onFault = saved
            bed.tearDown()
        }
        for kind in [PageKind.day, .week] {
            let session = bed.session(kind, focus: DayKey(year: 2026, month: 11, day: 16), number: 1, radius: nil, deviceClass: .iPad13,
                                      orientation: .landscape, overviewCap: false)
            await session.prefetch()
            let rig = try joinedRig(session, sleeper: sleeper)
            rig.layout(whole)
            await settle(24)
            let page = session.focusPageId, zoom = rig.canvas.zoomScale
            XCTAssertGreaterThan(session.pageIds.count, 1, "\(kind): a window of joined pages")
            for top in [CGFloat(0), 4000] {
                rig.canvas.contentOffset = CGPoint(x: rig.canvas.contentOffset.x, y: top * zoom)
                rig.coordinator.scrollViewDidScroll(rig.canvas)
                await settle(24)
                let before = rig.canvas.contentOffset
                for step in ["once", "again"] {
                    let name = "\(kind) at \(Int(top)) lu, \(step)"
                    rig.layoutAndSpringBack(short, to: whole)
                    await settle(24)
                    XCTAssertEqual(rig.canvas.frame, rig.container.bounds, "\(name): the canvas covers the paper")
                    XCTAssertEqual(rig.container.overlayView.frame, rig.container.bounds, "\(name): the overlay too")
                    XCTAssertEqual(rig.canvas.zoomScale, zoom, accuracy: 1e-4, "\(name): the opening zoom")
                    XCTAssertEqual(session.focusPageId, page, "\(name): the same page")
                    XCTAssertEqual(rig.canvas.contentOffset.x, before.x, accuracy: 1, "\(name): its middle where it was")
                    XCTAssertEqual(rig.canvas.contentOffset.y, before.y, accuracy: 0.5, "\(name): the same hours and lines at the top")
                }
            }
            rig.coordinator.detach()
            await sleeper.advance()
        }
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
    }

    /// The joined pages at rest off the middle of a page (a slow drag stops where the finger leaves it): x too is where it was, so a line being
    /// written at that moment stays under the pen. Red with y alone put back: the pass takes the page to its middle (858 > 761.7 pt).
    func testJoinedPagesOffTheirMiddleStayThere() async throws {
        let bed = try SessionTestBed("InkCanvasLayoutAgainTests"), sleeper = TestSleeper()
        defer { bed.tearDown() }
        for kind in [PageKind.day, .week] {
            for (part, top) in [(CGFloat(0.3), CGFloat(0)), (-0.35, 4000)] {
                let session = bed.session(kind, focus: DayKey(year: 2026, month: 11, day: 16), number: 1, radius: nil, deviceClass: .iPad13,
                                          orientation: .landscape, overviewCap: false)
                await session.prefetch()
                let rig = try joinedRig(session, sleeper: sleeper)
                rig.layout(whole)
                await settle(24)
                let zoom = rig.canvas.zoomScale, middle = rig.canvas.contentOffset.x, name = "\(kind), \(part) of a page, \(Int(top)) lu"
                rig.canvas.contentOffset = CGPoint(x: middle + part * session.plan.pageWidth * zoom, y: top * zoom)
                rig.coordinator.scrollViewDidScroll(rig.canvas)
                await settle(40)
                await sleeper.advance()
                await settle(40)
                let before = rig.canvas.contentOffset, page = session.focusPageId
                XCTAssertGreaterThan(abs(before.x - middle), 40, "\(name): it rests off the middle (else this test tests nothing)")
                rig.layoutAndSpringBack(short, to: whole)
                await settle(40)
                XCTAssertEqual(rig.canvas.frame, rig.container.bounds, "\(name): the canvas covers the paper")
                XCTAssertEqual(rig.canvas.zoomScale, zoom, accuracy: 1e-4, "\(name): the opening zoom")
                XCTAssertEqual(rig.canvas.contentOffset.x, before.x, accuracy: 0.5, "\(name): the same place across")
                XCTAssertEqual(rig.canvas.contentOffset.y, before.y, accuracy: 0.5, "\(name): and down")
                XCTAssertEqual(session.focusPageId, page, "\(name): the same page")
                rig.coordinator.detach()
                await sleeper.advance()
            }
        }
    }

    /// The canvas of a window of joined pages as `makeUIView` builds it, the springing canvas in it; not laid out.
    private func joinedRig(_ session: SpanSession, sleeper: TestSleeper) throws -> Rig {
        let layout = session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)], paper: PaperContent
        if let week = layout as? WeekPageLayout {
            paper = .week(WeekPaperContent(layout: week))
        } else {
            paper = .day(DayPaperContent(layout: try XCTUnwrap(layout as? DayPageLayout)))
        }
        let view = InkCanvasView(layout: session.layout, paper: paper, tool: .ink(InkPresets.defaultPen), allowFinger: false,
                                 page: .constant(InkPage(pageId: session.layout.pageId)), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                                 undoTrigger: 0, redoTrigger: 0, onZoomRatioChange: { _ in }, span: session, sleep: { await sleeper.sleep($0) })
        let coordinator = InkCanvasView.Coordinator(parent: view), canvas = SpringingCanvas()
        let container = InkCanvasContainerView(paperView: PaperView(content: paper), canvasView: canvas)
        coordinator.attach(container)
        return Rig(coordinator: coordinator, container: container, canvas: canvas)
    }
}
