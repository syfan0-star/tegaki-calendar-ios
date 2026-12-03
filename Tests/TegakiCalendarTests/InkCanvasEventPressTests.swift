import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass
import XCTest
@testable import TegakiCalendar

// 1.5 (docs/R1_5_CONTRACT.md §5.5, the Z row of `InkCanvasEventPressTests`; §3.2–§3.7, §3.12, §3.14, §4.5 R4): the canvas's lines
// of the finger's long press (R4), built as the frozen `InkCanvasViewTests` builds the one page and the frozen
// `InkCanvasSpanTests` the window of joined pages (neither file is touched; the parts of their rigs these tests need are copied
// here): `InkCanvasContainerView` (with an `InkBandCanvasView` for the window), `Coordinator.attach`, a layout pass, the
// next-turn deliveries let run. What UIKit cannot do outside its own delivery of touches — recognise a press by its time, settle
// who wins between recognisers — is the UI test's (`EventDragUITests`, §5.6); here (§5.5's limits, 0i-59): the delegate's answers
// asked directly ("finger-press graph"), the recognisers' palm rule (`admits`, and `touchesBegan` with stand-in touches read
// through its side effects, one recogniser per touch sequence), the coordinator's handlers called as UIKit's actions would be
// (`eventGestureStep`, `eventTouchDown`), PencilKit's reports and the touches stood in for as the frozen tests do.
//
// The mutations of §5.8 these catch: MZ2 (`drawingPolicy` without `eventSelection`), MZ3 (no wait at the head of `applyPending`:
// the way of `requestApply` and the way of the settle wait), MZ4 (`isAtRest` without `holdForEvent`: the canvas reads it through
// `isBandMoving`, docs/R1_5.md D1b), MZ6 (the drag without the palm rule), MZ7 (the press's `touchesBegan` without it), MZ8 (the
// second asking without `pencilTouched`). MZ5 has no row: §3.7 is built with (a) (docs/R1_5.md S0''), there is no (b). Of §14.32:
// MZ10 (the palm's number back to 32: 67 and 37.15 are refused), MZ13 (the second asking without the finger's size now).
// Of §14.33: PencilKit's own long presses and taps wait for the press, asked of the press itself (`shouldBeRequiredToFail(by:)`);
// whether PencilKit's menu really stays away is the iPad's UI test (`EventDragUITests.testAHandleChangesTheLength`).

@MainActor
final class InkCanvasEventPressTests: XCTestCase {
    /// What the canvas told its owner, and what the owner answers.
    private final class Log {
        var gestures: [EventGesture] = []
        var now = Date(timeIntervalSince1970: 1_790_000_000)
        /// The events under the finger (`eventAt` answers the first that holds the point).
        var events: [EventHit] = []
        var asked: [CGPoint] = []
        var askedZooms: [CGFloat] = []
        var spoken: [(items: [EventSpokenItem], zoom: CGFloat)] = []
        var made: [UIAccessibilityElement] = []
        var stops: [SpanSession.Stop] = []

        /// The gestures without the overlay's geometry (it comes on the next turn with every scroll, R4-10).
        var flow: [EventGesture] {
            gestures.filter { if case .overlay = $0 { return false }; return true }
        }

        var overlays: [EventOverlayGeometry] {
            gestures.compactMap { if case .overlay(let geometry) = $0 { return geometry }; return nil }
        }

        func count(_ gesture: EventGesture) -> Int {
            gestures.filter { $0 == gesture }.count
        }
    }

    /// The inputs of the canvas that these tests change.
    private struct Options {
        var tool = CanvasTool.ink(InkPresets.defaultPen)
        var allowFinger = false
        var doubleTapEnabled = false
        var readOnly = false
        var mode = EventPressMode.off
        var selection: CGRect?
        var hold = false
        var spoken: [EventSpokenItem] = []
        /// The page the canvas opens (empty when nil) and the strokes the screen asks it to select (`initialSelectionIds`).
        var page: InkPage?
        var select: [String] = []
    }

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let log: Log
        let layout: any PageLayout
        let paper: PaperContent
        let session: SpanSession?
        var canvas: PKCanvasView { container.canvasView }
        var zoom: CGFloat { max(container.canvasView.zoomScale, 0.0001) }
        /// The canvas's point (paper × zoom: what `location(in: canvas)` gives) of a paper point.
        func content(_ paper: CGPoint) -> CGPoint { CGPoint(x: paper.x * zoom, y: paper.y * zoom) }
        /// The paper point the canvas reads from a canvas point.
        func paper(_ content: CGPoint) -> CGPoint { CGPoint(x: content.x / zoom, y: content.y / zoom) }
        /// The container's point (the gestures' `screen`) of a canvas point.
        func screen(_ content: CGPoint) -> CGPoint { canvas.convert(content, to: container) }
    }

    /// A touch with a type, a size (`majorRadius`, the palm rule's) and a place (`point` in `space`'s coordinates).
    private final class StandInTouch: UITouch {
        let kind: UITouch.TouchType
        var radius: CGFloat
        let point: CGPoint
        weak var space: UIView?

        init(_ kind: UITouch.TouchType = .direct, radius: CGFloat = 10, at point: CGPoint = .zero, in space: UIView? = nil) {
            self.kind = kind
            self.radius = radius
            self.point = point
            self.space = space
            super.init()
        }

        override var type: UITouch.TouchType { kind }
        override var majorRadius: CGFloat { radius }
        override var phase: UITouch.Phase { .began }

        override func location(in view: UIView?) -> CGPoint {
            guard let space else { return point }
            return space.convert(point, to: view)
        }

        override func preciseLocation(in view: UIView?) -> CGPoint {
            location(in: view)
        }
    }

    /// An event without coalesced touches.
    private final class StandInEvent: UIEvent {
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { nil }
    }

    /// 2026-10-07 (a Wednesday) at 10:00 in the device's time zone, as the frozen tests.
    private let today = DayKey(year: 2026, month: 10, day: 7).startOfDay().addingTimeInterval(10 * 3600)
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let on = EventPressMode.on(duration: 0.5, edgeInsets: .zero)
    /// An event box of the week's or the day's grid (paper lu).
    private let box = CGRect(x: 300, y: 800, width: 150, height: 80)

    private var bed: SessionTestBed?
    private var savedOnFault: ((String) -> Void)?
    private var faults: [String] = []
    private var canvasSleeper: TestSleeper!
    private var spanRigs: [Rig] = []

    override func setUp() async throws {
        canvasSleeper = TestSleeper()
        spanRigs = []
        faults = []
    }

    override func tearDown() async throws {
        // As `InkCanvasSpanTests`: the watches first lose their canvas, then wake and end.
        for rig in spanRigs {
            rig.coordinator.detach()
        }
        await canvasSleeper?.advance()
        spanRigs = []
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        if let saved = savedOnFault {
            SpanSession.onFault = saved
            savedOnFault = nil
        }
        bed?.tearDown()
        bed = nil
    }

    // MARK: Fixtures

    /// The week of 10/5: 1400 × 1920 lu (`now` moves its now line only).
    private func makeWeek(now: Date? = nil) -> (layout: WeekPageLayout, paper: PaperContent) {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: now ?? today))
        return (layout, .week(WeekPaperContent(layout: layout)))
    }

    /// 10/7: 1000 × 8400 lu.
    private func makeDay() -> (layout: DayPageLayout, paper: PaperContent) {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: today))
        return (layout, .day(DayPaperContent(layout: layout)))
    }

    /// 2026, no events: 1400 × 1860 lu.
    private func makeYear() -> (layout: YearPageLayout, paper: PaperContent) {
        let layout = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: today))
        return (layout, .year(YearPaperContent(layout: layout, monthNames: (1...12).map { "\($0)" })))
    }

    /// The canvas as the screen builds it, with the arguments of 1.5 (R4-1).
    private func makeView(layout: any PageLayout, paper: PaperContent, log: Log, _ o: Options, session: SpanSession? = nil) -> InkCanvasView {
        let sleeper: TestSleeper = canvasSleeper
        return InkCanvasView(
            layout: layout,
            paper: paper,
            tool: o.tool,
            allowFinger: o.allowFinger,
            page: .constant(o.page ?? InkPage.empty(pageId: layout.pageId)),
            initialScrollY: 0,
            onTap: { _, _ in },
            onInkBoundsChanged: {},
            undoTrigger: 0,
            redoTrigger: 0,
            initialSelectionIds: o.select,
            doubleTapEnabled: o.doubleTapEnabled,
            readOnly: o.readOnly,
            span: session,
            sleep: { await sleeper.sleep($0) },
            clock: { log.now },
            onSpanStop: { log.stops.append($0) },
            eventAt: { point, zoom in
                log.asked.append(point)
                log.askedZooms.append(zoom)
                return log.events.first { $0.paperRect.contains(point) }
            },
            eventPressMode: o.mode,
            onEventGesture: { log.gestures.append($0) },
            eventSelection: o.selection,
            holdForEvent: o.hold,
            eventSpoken: o.spoken,
            makeEventElements: { items, zoom, canvas in
                log.spoken.append((items, zoom))
                log.made = items.map { _ in UIAccessibilityElement(accessibilityContainer: canvas) }
                return log.made
            }
        )
    }

    /// A one-page canvas wired like `makeUIView`, laid out once at `width` × `height` and settled; the log emptied. With
    /// `updated`, SwiftUI's `updateUIView` that follows `makeUIView` comes too, before the first layout pass as on the screen:
    /// the canvas takes the screen's tool there (`appliedTool`), so a later update with the same tool is no change of tool
    /// (one away from the lasso clears the selection). The other tests leave it out, as the frozen rigs do.
    private func makeRig(layout: any PageLayout, paper: PaperContent, width: CGFloat = 1024, height: CGFloat = 1180,
                         updated: Bool = false, _ o: Options = Options()) async -> Rig {
        let log = Log()
        let view = makeView(layout: layout, paper: paper, log: log, o)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: paper))
        coordinator.attach(container)
        if updated {
            coordinator.update(from: view)
        }
        container.frame = CGRect(x: 0, y: 0, width: width, height: height)
        container.layoutSubviews()
        await settle()
        log.gestures.removeAll()
        return Rig(coordinator: coordinator, container: container, log: log, layout: layout, paper: paper, session: nil)
    }

    /// A week session around 11/16 of the bed's live `SyncEngine` (iPad 11 portrait, five weeks), its pages read.
    private func openWeekSession() async throws -> SpanSession {
        let bed = try SessionTestBed("InkCanvasEventPressTests")
        self.bed = bed
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        let session = bed.session(.week, focus: nov16)
        await session.prefetch()
        return session
    }

    /// The window's canvas as `makeUIView` builds it (`InkBandCanvasView`), in the iPad 11's paper area, settled.
    private func attachSpan(_ session: SpanSession, _ o: Options) async throws -> Rig {
        let log = Log()
        let focus = session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)]
        let week = try XCTUnwrap(focus as? WeekPageLayout)
        let paper = PaperContent.week(WeekPaperContent(layout: week))
        let view = makeView(layout: session.layout, paper: paper, log: log, o, session: session)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        await settle()
        log.gestures.removeAll()
        let rig = Rig(coordinator: coordinator, container: container, log: log, layout: session.layout, paper: paper, session: session)
        spanRigs.append(rig)
        return rig
    }

    /// `update(from:)` with these inputs (and another layout and paper of the same page when given).
    private func update(_ rig: Rig, _ o: Options, layout: (any PageLayout)? = nil, paper: PaperContent? = nil) {
        rig.coordinator.update(from: makeView(layout: layout ?? rig.layout, paper: paper ?? rig.paper, log: rig.log, o, session: rig.session))
    }

    /// The queued main-actor work (the next-turn deliveries).
    private func settle(_ turns: Int = 24) async {
        for _ in 0..<turns {
            await Task.yield()
        }
    }

    private func recognizers(below view: UIView) -> [UIGestureRecognizer] {
        view.subviews.flatMap { ($0.gestureRecognizers ?? []) + recognizers(below: $0) }
    }

    /// A short pen stroke (5 points 3 lu apart) starting at `origin` (paper lu), created at `created`.
    private func makeStroke(at origin: CGPoint, created: Date) -> PKStroke {
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 3, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.01,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: created),
                        transform: .identity, mask: nil)
    }

    /// A stroke PencilKit finished, reported as it reports it; its ledger id.
    @discardableResult
    private func land(_ stroke: PKStroke, on rig: Rig) -> String? {
        rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes + [stroke])
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
        return rig.canvas.drawing.strokes.last.flatMap { rig.coordinator.ledger.id(of: $0) }
    }

    // MARK: The recognisers on the canvas (R4-3, R4-4)

    /// Both recognisers sit on the canvas itself (as the tap), never in its subviews (the frozen finger-tap graph's set), take
    /// fingers only, let every touch through, and are off while the screen leaves `eventPressMode` at `.off` (1.4.4's canvas).
    func testTheRecognisersSitOnTheCanvasAndAreOffByDefault() async {
        let (layout, paper) = makeWeek()
        let rig = await makeRig(layout: layout, paper: paper)
        let c = rig.coordinator
        let ours: [UIGestureRecognizer] = [c.eventPressRecognizer, c.eventSelectionPan]
        for r in ours {
            XCTAssertTrue(r.view === rig.canvas, "\(type(of: r)): on the canvas")
            XCTAssertTrue(r.delegate === c, "\(type(of: r))")
            XCTAssertEqual(r.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)], "\(type(of: r)): fingers only")
            XCTAssertFalse(r.cancelsTouchesInView, "\(type(of: r))")
            XCTAssertFalse(r.delaysTouchesBegan, "\(type(of: r))")
            XCTAssertFalse(r.delaysTouchesEnded, "\(type(of: r))")
            XCTAssertFalse(r.isEnabled, "\(type(of: r)): off by default")
        }
        XCTAssertFalse(recognizers(below: rig.canvas).contains { $0 === c.eventPressRecognizer || $0 === c.eventSelectionPan },
                       "not in the canvas's subviews")
        XCTAssertEqual(c.eventPressRecognizer.minimumPressDuration, 0.5)
        XCTAssertEqual(c.eventPressRecognizer.allowableMovement, 10)
        XCTAssertEqual(c.eventPressRecognizer.numberOfTouchesRequired, 1)
        XCTAssertEqual(c.eventSelectionPan.maximumNumberOfTouches, 1)
        XCTAssertTrue(rig.canvas.panGestureRecognizer.isEnabled)
        XCTAssertEqual(c.eventTracker, EventPressTracker(), "nothing pressed")
    }

    /// "finger-press graph" (§3.2, 0i-59; the form of the frozen finger-tap graph): on an iPhone's year page with 「指でも書く」,
    /// every enabled recogniser in the canvas's subviews that takes the finger, and PencilKit's drawing recogniser, runs alongside
    /// the long press (both ways round), each logged; the canvas's own pan and pinch, the taps, the finger recogniser of the
    /// overlay tools and the selected event's drag do not; the three that run alongside everything still do. The taps' answers
    /// are 1.4.4's. The scroll waits for the selected event's drag and for nothing else of ours; every other recogniser begins
    /// as before.
    func testFingerPressGraphOnAnIPhoneYearPage() async throws {
        let (layout, paper) = makeYear()
        var o = Options()
        o.allowFinger = true
        o.doubleTapEnabled = true
        o.mode = .on(duration: 0.7, edgeInsets: .zero)
        let rig = await makeRig(layout: layout, paper: paper, width: 402, height: 569, o)
        let c = rig.coordinator
        let canvas = rig.canvas
        let press = c.eventPressRecognizer
        XCTAssertEqual(canvas.drawingPolicy, .anyInput)
        XCTAssertEqual(canvas.zoomScale, 402.0 / 1400, accuracy: 1e-3)
        XCTAssertTrue(press.isEnabled)
        XCTAssertEqual(press.minimumPressDuration, 0.7, "「指でも書く」: 0.7 s")
        let direct = NSNumber(value: UITouch.TouchType.direct.rawValue)
        let fingerTaking = recognizers(below: canvas).filter { $0.isEnabled && $0.allowedTouchTypes.contains(direct) }
        XCTAssertFalse(fingerTaking.isEmpty, "PencilKit takes the finger inside the canvas with .anyInput")
        for g in fingerTaking + [canvas.drawingGestureRecognizer] {
            let name = "\(type(of: g)) on \(g.view.map { "\(type(of: $0))" } ?? "nil")"
            let ourSim = c.gestureRecognizer(press, shouldRecognizeSimultaneouslyWith: g)
            let back = c.gestureRecognizer(g, shouldRecognizeSimultaneouslyWith: press)
            let theirSim = g.delegate?.gestureRecognizer?(g, shouldRecognizeSimultaneouslyWith: press)
            let theirFail = g.delegate?.gestureRecognizer?(g, shouldBeRequiredToFailBy: press)
            let line = "finger-press graph: \(name) delegate=\(g.delegate.map { "\(type(of: $0))" } ?? "nil") theirSim=\(theirSim.map { "\($0)" } ?? "nil") theirFail=\(theirFail.map { "\($0)" } ?? "nil") ourSim=\(ourSim) back=\(back) public=\(g === canvas.drawingGestureRecognizer)"
            NSLog("%@", line)
            print(line)
            XCTAssertTrue(ourSim, "\(name): the press runs alongside PencilKit")
            XCTAssertTrue(back, "\(name): (the other way round)")
        }
        let pinch = try XCTUnwrap(canvas.pinchGestureRecognizer, "F4: the canvas offers a pinch")
        let exclusive: [UIGestureRecognizer] = [canvas.panGestureRecognizer, pinch, c.tapRecognizer, c.doubleTapRecognizer, c.fingerRecognizer,
                                                c.eventSelectionPan]
        for other in exclusive {
            XCTAssertFalse(c.gestureRecognizer(press, shouldRecognizeSimultaneouslyWith: other), "\(type(of: other))")
            XCTAssertFalse(c.gestureRecognizer(other, shouldRecognizeSimultaneouslyWith: press), "\(type(of: other)) (the other way round)")
        }
        let always: [UIGestureRecognizer] = [c.touchObserver, c.pencilOverlayRecognizer, c.blockedInputRecognizer]
        for other in always {
            for ours in [press, c.eventSelectionPan] as [UIGestureRecognizer] {
                XCTAssertTrue(c.gestureRecognizer(ours, shouldRecognizeSimultaneouslyWith: other), "\(type(of: other))")
                XCTAssertTrue(c.gestureRecognizer(other, shouldRecognizeSimultaneouslyWith: ours), "\(type(of: other)) (the other way round)")
            }
        }
        // The six answers of the frozen `testTapRecognizersAllowSimultaneousDrawing`, unchanged.
        let drawing = canvas.drawingGestureRecognizer
        XCTAssertTrue(c.gestureRecognizer(c.tapRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertTrue(c.gestureRecognizer(c.doubleTapRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertFalse(c.gestureRecognizer(c.tapRecognizer, shouldRecognizeSimultaneouslyWith: canvas.panGestureRecognizer))
        XCTAssertFalse(c.gestureRecognizer(c.doubleTapRecognizer, shouldRecognizeSimultaneouslyWith: canvas.panGestureRecognizer))
        XCTAssertFalse(c.gestureRecognizer(c.fingerRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertFalse(c.gestureRecognizer(c.fingerRecognizer, shouldRecognizeSimultaneouslyWith: canvas.panGestureRecognizer))
        // The scroll waits for the selected event's drag only (it fails at once outside the selection: "always required").
        XCTAssertTrue(c.gestureRecognizer(c.eventSelectionPan, shouldBeRequiredToFailBy: canvas.panGestureRecognizer))
        XCTAssertFalse(c.gestureRecognizer(c.eventSelectionPan, shouldBeRequiredToFailBy: pinch))
        XCTAssertFalse(c.gestureRecognizer(c.eventSelectionPan, shouldBeRequiredToFailBy: drawing))
        for other in [press, c.tapRecognizer, c.doubleTapRecognizer, c.fingerRecognizer, c.touchObserver, c.blockedInputRecognizer] as [UIGestureRecognizer] {
            XCTAssertFalse(c.gestureRecognizer(other, shouldBeRequiredToFailBy: canvas.panGestureRecognizer), "\(type(of: other))")
        }
        for other in [c.tapRecognizer, c.doubleTapRecognizer, c.fingerRecognizer, c.touchObserver, c.blockedInputRecognizer,
                      c.pencilOverlayRecognizer] as [UIGestureRecognizer] {
            XCTAssertTrue(c.gestureRecognizerShouldBegin(other), "\(type(of: other)) begins as before")
        }
    }

    /// `syncRecognizers` (§3.2, R4-4): the press is on while the screen turns it on, off with the lasso, the 予定 tool, the screen's
    /// off and the eraser under 「指でも書く」 (the finger erases), on with the eraser when the finger only scrolls and while read
    /// only (「開く」 works); the drag also needs a selected event; the duration is the screen's.
    func testTheScreenTurnsThePressOnAndTheToolsTurnItOff() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        func check(_ press: Bool, _ drag: Bool, _ what: String, line: UInt = #line) {
            XCTAssertEqual(c.eventPressRecognizer.isEnabled, press, "the press: \(what)", line: line)
            XCTAssertEqual(c.eventSelectionPan.isEnabled, drag, "the drag: \(what)", line: line)
        }
        check(true, false, "on, with the pen, nothing selected")
        o.selection = box
        update(rig, o)
        check(true, true, "an event selected")
        o.mode = .off
        update(rig, o)
        check(false, false, "the screen's off (a sheet, the settings, a question)")
        o.mode = on
        for tool in [CanvasTool.lasso, .eventRect] {
            o.tool = tool
            update(rig, o)
            check(false, false, "\(tool)")
        }
        o.tool = .eraser
        o.allowFinger = true
        update(rig, o)
        check(false, false, "the eraser under 「指でも書く」")
        o.allowFinger = false
        update(rig, o)
        check(true, true, "the eraser while the finger only scrolls")
        o.tool = .ink(InkPresets.defaultPen)
        o.readOnly = true
        update(rig, o)
        check(true, true, "read only")
        o.readOnly = false
        o.mode = .on(duration: 0.7, edgeInsets: .zero)
        update(rig, o)
        XCTAssertEqual(c.eventPressRecognizer.minimumPressDuration, 0.7, "the screen's duration")
        o.selection = nil
        update(rig, o)
        check(true, false, "the selection gone")
    }

    /// `syncRecognizers` with a lasso selection (§5.5's row "投げなわの選び", R4-4): the press is off while strokes are selected. The
    /// selection's own term decides it for a selection the screen asked for under the pen (`initialSelectionIds`: screenshot
    /// mode's lasso sheet; the canvas selects at its first zoom whatever the tool), which the pen keeps until the tool changes;
    /// under the lasso the overlay tool turns it off as well; back to the pen the lasso's selection is cleared and the press is on.
    /// The rig gets SwiftUI's first `updateUIView` before the first layout (`updated`), as the screen's canvas does: without it
    /// the test's first update would be the canvas's first taking of the pen, which clears the selection (CI run 46785936973).
    func testALassoSelectionTurnsThePressOff() async throws {
        let (layout, paper) = makeWeek()
        let grid = try XCTUnwrap(layout.cells[CellKey.grid], "the week's grid")
        let points = [(grid.width / 2, grid.height / 4), (grid.width / 2 + 40, grid.height / 4 + 10)].enumerated().map { i, p in
            InkPoint(x: p.0, y: p.1, dtMs: i * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571)
        }
        var page = InkPage.empty(pageId: layout.pageId)
        page.add(InkStroke(id: "s1", cell: .grid, tool: .pen, color: "#1f2937", t: 0, dev: "ipad-1", points: points))
        var o = Options()
        o.mode = on
        o.page = page
        o.select = ["s1"]
        let rig = await makeRig(layout: layout, paper: paper, updated: true, o)
        let c = rig.coordinator
        XCTAssertEqual(c.ledger.page.liveStrokes.map(\.id), ["s1"])
        XCTAssertNotNil(rig.container.overlayView.selectionBBox, "the stroke the screen asked for is selected, under the pen")
        update(rig, o)
        XCTAssertNotNil(rig.container.overlayView.selectionBBox, "the pen keeps it")
        XCTAssertFalse(c.eventPressRecognizer.isEnabled, "a lasso selection: no press")
        XCTAssertFalse(c.eventSelectionPan.isEnabled)
        o.tool = .lasso
        update(rig, o)
        XCTAssertFalse(c.eventPressRecognizer.isEnabled, "under the lasso")
        o.tool = .ink(InkPresets.defaultPen)
        update(rig, o)
        XCTAssertNil(rig.container.overlayView.selectionBBox, "back to the pen: the lasso's selection is cleared")
        XCTAssertTrue(c.eventPressRecognizer.isEnabled, "nothing selected: the press is on again")
    }

    /// §14.33 (the iPad run 46932076951: PencilKit's 「すべてを選択」「空白を挿入」 over the press's bottom handle): PencilKit's own
    /// long presses and taps inside the canvas wait for the press to fail. The press answers itself (`shouldBeRequiredToFail(by:)`,
    /// the subclass's form of the delegate's answer; the canvas's delegate is not changed): true for stand-ins of those kinds — a
    /// long press on the canvas, one on a view inside it and a tap there — and false for a pan there, a long press on the
    /// container (outside the canvas), the press, every recogniser of ours, PencilKit's drawing recogniser and the scroll's pan and
    /// pinch. The real recognisers of PencilKit and UIKit in the canvas are logged (`press-wait graph:`), not asserted: their kind,
    /// touch types, the press's answer and their delegate's answers both ways, the record on the simulator of which wait and that
    /// none makes the press wait in turn (no cycle). Visible answers only; no recogniser's state is set.
    func testPencilKitsOwnLongPressesAndTapsWaitForThePress() async throws {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        let canvas = rig.canvas
        let press = c.eventPressRecognizer
        XCTAssertEqual(canvas.drawingPolicy, .pencilOnly, "「指でも書く」 off, the iPad's default")
        XCTAssertTrue(press.isEnabled)
        let inside = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        canvas.addSubview(inside)
        let longOnCanvas = UILongPressGestureRecognizer(target: nil, action: nil)
        canvas.addGestureRecognizer(longOnCanvas)
        let longInside = UILongPressGestureRecognizer(target: nil, action: nil)
        inside.addGestureRecognizer(longInside)
        let tapInside = UITapGestureRecognizer(target: nil, action: nil)
        inside.addGestureRecognizer(tapInside)
        let panInside = UIPanGestureRecognizer(target: nil, action: nil)
        inside.addGestureRecognizer(panInside)
        let longOnContainer = UILongPressGestureRecognizer(target: nil, action: nil)
        rig.container.addGestureRecognizer(longOnContainer)
        let standIns: [UIGestureRecognizer] = [longOnCanvas, longInside, tapInside, panInside, longOnContainer]

        let waiting: [(UIGestureRecognizer, String)] = [(longOnCanvas, "a long press on the canvas"),
                                                        (longInside, "a long press on a view inside the canvas"),
                                                        (tapInside, "a tap on a view inside the canvas")]
        for (other, what) in waiting {
            XCTAssertTrue(press.shouldBeRequiredToFail(by: other), "\(what) waits for the press to fail")
        }
        let pinch = try XCTUnwrap(canvas.pinchGestureRecognizer, "F4: the canvas offers a pinch")
        let notWaiting: [(UIGestureRecognizer, String)] = [
            (panInside, "a pan inside the canvas"), (longOnContainer, "a long press on the container, outside the canvas"),
            (press, "the press itself"), (c.eventSelectionPan, "the selected event's drag"),
            (c.blockedInputRecognizer, "the read-only Pencil's long press (ours)"), (c.tapRecognizer, "the tap (ours)"),
            (c.doubleTapRecognizer, "the double tap (ours)"), (c.fingerRecognizer, "the overlay tools' finger"),
            (c.pencilOverlayRecognizer, "the overlay tools' Pencil"), (c.touchObserver, "the touch observer"),
            (canvas.drawingGestureRecognizer, "PencilKit's drawing recogniser"), (canvas.panGestureRecognizer, "the scroll"),
            (pinch, "the pinch"),
        ]
        for (other, what) in notWaiting {
            XCTAssertFalse(press.shouldBeRequiredToFail(by: other), "\(what) does not wait for the press")
        }
        // The canvas's delegate keeps R4-7's answers (§14.33 lives in `EventPress.swift`; the frozen canvas is not changed).
        XCTAssertFalse(c.gestureRecognizer(press, shouldBeRequiredToFailBy: longOnCanvas))
        XCTAssertTrue(c.gestureRecognizer(c.eventSelectionPan, shouldBeRequiredToFailBy: canvas.panGestureRecognizer))

        func kind(_ g: UIGestureRecognizer) -> String {
            if g is UILongPressGestureRecognizer { return "long-press" }
            if g is UITapGestureRecognizer { return "tap" }
            if g is UIPanGestureRecognizer { return "pan" }
            if g is UIPinchGestureRecognizer { return "pinch" }
            return "other"
        }
        func answer(_ value: Bool?) -> String { value.map { "\($0)" } ?? "nil" }
        let real = ((canvas.gestureRecognizers ?? []) + recognizers(below: canvas)).filter { g in
            !standIns.contains { $0 === g } && g.delegate !== c
        }
        for g in real {
            let line = "press-wait graph: \(type(of: g)) on \(g.view.map { "\(type(of: $0))" } ?? "nil") kind=\(kind(g)) "
                + "touchTypes=\(g.allowedTouchTypes.map(\.intValue)) enabled=\(g.isEnabled) delegate=\(g.delegate.map { "\(type(of: $0))" } ?? "nil") "
                + "waits=\(press.shouldBeRequiredToFail(by: g)) "
                + "theirRequire=\(answer(g.delegate?.gestureRecognizer?(g, shouldRequireFailureOf: press))) "
                + "theirBeRequired=\(answer(g.delegate?.gestureRecognizer?(g, shouldBeRequiredToFailBy: press))) "
                + "subclassBeRequired=\(g.shouldBeRequiredToFail(by: press))"
            NSLog("%@", line)
            print(line)
        }

        // The ring (`waitsForPress`'s last rule): a long press inside the canvas that already makes the press wait for it, by its
        // delegate's answer or by its own subclass's, does not wait in turn (each would wait for the other until the lift). Only
        // that two-way ring is looked for; a longer one (the press → another → this one → the press) is not (§14.33 7). The rows
        // above for PencilKit's drawing recogniser and the scroll's pan and pinch are refused by the kind rule already (a long
        // press or a tap only: `PKDrawingGestureRecognizer` is of neither kind on the Mac, the scroll's are a pan and a pinch), so
        // they never reach their own rules in `waitsForPress`; those rules stay as a guard and no row here reaches them.
        let thePressWaits = ThePressWaitsForIt()
        let longByDelegate = UILongPressGestureRecognizer(target: nil, action: nil)
        longByDelegate.delegate = thePressWaits
        inside.addGestureRecognizer(longByDelegate)
        let longBySubclass = LongPressThePressWaitsFor(target: nil, action: nil)
        inside.addGestureRecognizer(longBySubclass)
        withExtendedLifetime(thePressWaits) {
            XCTAssertEqual(longByDelegate.delegate?.gestureRecognizer?(longByDelegate, shouldBeRequiredToFailBy: press), true,
                           "the stand-in's delegate makes the press wait for it")
            XCTAssertTrue(longBySubclass.shouldBeRequiredToFail(by: press), "the stand-in's subclass makes the press wait for it")
            XCTAssertFalse(press.shouldBeRequiredToFail(by: longByDelegate),
                           "a long press inside the canvas whose delegate makes the press wait for it does not wait (no ring)")
            XCTAssertFalse(press.shouldBeRequiredToFail(by: longBySubclass),
                           "a long press inside the canvas whose own subclass makes the press wait for it does not wait (no ring)")
        }
    }

    /// §14.33's ring: a delegate that makes the press wait for its recogniser (`gestureRecognizer(_:shouldBeRequiredToFailBy:)`).
    @MainActor
    private final class ThePressWaitsForIt: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            otherGestureRecognizer is EventPressRecognizer
        }
    }

    /// §14.33's ring: a long press whose own subclass makes the press wait for it (`shouldBeRequiredToFail(by:)`).
    private final class LongPressThePressWaitsFor: UILongPressGestureRecognizer {
        override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            otherGestureRecognizer is EventPressRecognizer || super.shouldBeRequiredToFail(by: otherGestureRecognizer)
        }
    }

    // MARK: The palm (§3.3, R4-3, R4-7, R4-8)

    /// The two recognisers' palm rule reads the canvas's Pencil and clock: a finger alone, 67 pt and XCUITest's 37.15 (the 13-inch
    /// iPad simulator, run 46895704366) are taken; 69 pt, another touch, a Pencil on the paper, a Pencil lifted just now and
    /// 1.0 s ago are not; 1.6 s after it the finger is taken again. The one page keeps when the Pencil lifted too (R4-8; the
    /// joined path kept it alone before 1.5).
    func testThePalmRuleReadsTheCanvasPencil() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        o.selection = box
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        let log = rig.log
        let finger = StandInTouch(radius: 10)
        func admits(_ touch: UITouch, others: Int = 0) -> [Bool] {
            [c.eventPressRecognizer.admits(touch, otherTouches: others), c.eventSelectionPan.admits(touch, otherTouches: others)]
        }
        XCTAssertEqual(admits(finger), [true, true], "a finger alone")
        XCTAssertEqual(admits(StandInTouch(radius: 67)), [true, true], "67 pt")
        XCTAssertEqual(admits(StandInTouch(radius: 37.15)), [true, true], "XCUITest's finger on the 13-inch iPad (MZ10)")
        XCTAssertEqual(admits(StandInTouch(radius: 69)), [false, false], "69 pt: a palm (MZ6, MZ7)")
        XCTAssertEqual(admits(finger, others: 1), [false, false], "another touch on the paper")
        XCTAssertNil(c.lastPencilUpAt)
        c.touchObserved(.down(.pencil))
        XCTAssertEqual(admits(finger), [false, false], "a Pencil on the paper")
        c.touchObserved(.up(.pencil))
        XCTAssertEqual(c.lastPencilUpAt, log.now, "the one page keeps when the Pencil lifted")
        XCTAssertEqual(admits(finger), [false, false], "the Pencil just lifted")
        log.now = log.now.addingTimeInterval(1.0)
        XCTAssertEqual(admits(finger), [false, false], "1.0 s after the Pencil lifted")
        log.now = log.now.addingTimeInterval(0.6)
        XCTAssertEqual(admits(finger), [true, true], "1.6 s after")
    }

    /// `touchesBegan` asks the palm rule (§3.3): the press refuses a palm-sized touch at once (`.palmRefused`, no finger kept, the
    /// tracker untouched; MZ7) and takes a finger alone (the tracker's touch-down where it came down, at the canvas's clock); the
    /// drag refuses a palm on the selected box (MZ6), takes a finger there as the box, one on the bottom handle as that handle,
    /// and fails outside the selection. One canvas per touch sequence.
    func testATouchComingDownAsksThePalmRule() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        o.selection = box
        let away = CGPoint(x: 700, y: 400)

        let palmRig = await makeRig(layout: layout, paper: paper, o)
        let palm = StandInTouch(radius: 120, at: palmRig.content(away), in: palmRig.canvas)
        palmRig.coordinator.eventPressRecognizer.touchesBegan([palm], with: StandInEvent())
        XCTAssertNil(palmRig.coordinator.eventPressRecognizer.pressTouch, "the palm is not the press's finger")
        XCTAssertEqual(palmRig.log.gestures, [.palmRefused])
        XCTAssertEqual(palmRig.coordinator.eventTracker.phase, .idle)

        let fingerRig = await makeRig(layout: layout, paper: paper, o)
        let finger = StandInTouch(radius: 10, at: fingerRig.content(away), in: fingerRig.canvas)
        fingerRig.coordinator.eventPressRecognizer.touchesBegan([finger], with: StandInEvent())
        XCTAssertTrue(fingerRig.coordinator.eventPressRecognizer.pressTouch === finger)
        XCTAssertEqual(fingerRig.coordinator.eventTracker.phase, .touching)
        XCTAssertEqual(fingerRig.coordinator.eventTracker.touchDownPoint, fingerRig.paper(fingerRig.content(away)))
        XCTAssertEqual(fingerRig.coordinator.eventTracker.touchDownScreen, fingerRig.screen(fingerRig.content(away)))
        XCTAssertEqual(fingerRig.coordinator.eventTracker.touchDownAt, fingerRig.log.now)
        XCTAssertEqual(fingerRig.log.gestures, [])

        let onBox = CGPoint(x: box.midX, y: box.midY)
        let dragPalmRig = await makeRig(layout: layout, paper: paper, o)
        let dragPalm = StandInTouch(radius: 120, at: dragPalmRig.content(onBox), in: dragPalmRig.canvas)
        dragPalmRig.coordinator.eventSelectionPan.touchesBegan([dragPalm], with: StandInEvent())
        XCTAssertNil(dragPalmRig.coordinator.eventSelectionPan.dragTouch, "a palm on the selected event does not drag it")
        XCTAssertNil(dragPalmRig.coordinator.eventSelectionPan.part)
        XCTAssertEqual(dragPalmRig.coordinator.eventTracker.phase, .idle)

        let dragRig = await makeRig(layout: layout, paper: paper, o)
        let dragFinger = StandInTouch(radius: 10, at: dragRig.content(onBox), in: dragRig.canvas)
        dragRig.coordinator.eventSelectionPan.touchesBegan([dragFinger], with: StandInEvent())
        XCTAssertTrue(dragRig.coordinator.eventSelectionPan.dragTouch === dragFinger)
        XCTAssertEqual(dragRig.coordinator.eventSelectionPan.part, .box)
        XCTAssertEqual(dragRig.coordinator.eventSelectionPan.source, .selectedDrag)
        XCTAssertEqual(dragRig.coordinator.eventTracker.phase, .touching)

        let handleRig = await makeRig(layout: layout, paper: paper, o)
        let handle = StandInTouch(radius: 10, at: handleRig.content(EventPress.handleCentre(.end, of: box)), in: handleRig.canvas)
        handleRig.coordinator.eventSelectionPan.touchesBegan([handle], with: StandInEvent())
        XCTAssertEqual(handleRig.coordinator.eventSelectionPan.part, .handle(.end))
        XCTAssertEqual(handleRig.coordinator.eventSelectionPan.source, .handle(.end))

        let outsideRig = await makeRig(layout: layout, paper: paper, o)
        let outside = StandInTouch(radius: 10, at: outsideRig.content(away), in: outsideRig.canvas)
        outsideRig.coordinator.eventSelectionPan.touchesBegan([outside], with: StandInEvent())
        XCTAssertNil(outsideRig.coordinator.eventSelectionPan.dragTouch, "outside the selection the finger scrolls")
        XCTAssertNil(outsideRig.coordinator.eventSelectionPan.part)
        withExtendedLifetime([palm, finger, dragPalm, dragFinger, handle, outside]) {}
    }

    /// The second asking as a recogniser is about to begin (`gestureRecognizerShouldBegin`, §3.3, R4-7), for the press and the
    /// selected event's drag alike: a finger alone begins; a second finger on the paper by then and a Pencil on the paper stop it;
    /// a Pencil that touched since the finger came down stops it even when the palm rule alone would let it begin by then (MZ8);
    /// the next finger begins again; a Pencil already on the paper when a finger came down (no Pencil mark on that finger) stops it
    /// through the palm rule asked again alone (`admitsNow`).
    func testTheSecondAskingRefusesAfterAPencil() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        o.selection = box
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        let log = rig.log
        let t0 = log.now
        let point = rig.content(CGPoint(x: 700, y: 400))
        c.touchObserved(.down(.direct))
        c.eventTouchDown(at: point, screen: rig.screen(point))
        XCTAssertTrue(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "a finger alone")
        XCTAssertTrue(c.gestureRecognizerShouldBegin(c.eventSelectionPan))
        c.touchObserved(.down(.direct))
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "a second finger on the paper by then")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventSelectionPan), "the drag: a second finger on the paper by then")
        c.touchObserved(.up(.direct))
        log.now = t0.addingTimeInterval(0.2)
        c.touchObserved(.down(.pencil))
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "a Pencil on the paper")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventSelectionPan), "the drag: a Pencil on the paper")
        log.now = t0.addingTimeInterval(0.3)
        c.touchObserved(.up(.pencil))
        log.now = t0.addingTimeInterval(2)
        XCTAssertTrue(c.eventPressRecognizer.admitsNow(otherTouches: 0), "1.7 s after the lift the palm rule alone would let it begin")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "a Pencil touched since the finger came down (MZ8)")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventSelectionPan))
        c.eventTouchDown(at: point, screen: rig.screen(point))
        XCTAssertTrue(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "the next finger begins")
        XCTAssertTrue(c.gestureRecognizerShouldBegin(c.eventSelectionPan))
        c.touchObserved(.down(.pencil))
        log.now = t0.addingTimeInterval(2.1)
        c.eventTouchDown(at: point, screen: rig.screen(point))
        XCTAssertFalse(c.eventTracker.pencilTouched, "a new finger: no Pencil mark")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "a Pencil already on the paper when the finger came down")
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventSelectionPan), "the drag: a Pencil already on the paper")
        c.touchObserved(.up(.pencil))
        XCTAssertEqual(log.gestures, [], "nothing began, nothing was cancelled")
    }

    /// The second asking reads the finger's size now (§3.3, R4-7, §14.32): a finger of 52.2 pt comes down on an empty slot (the
    /// press) and on the selected box (the drag); as the recogniser is about to begin, `gestureRecognizerShouldBegin` lets it
    /// while the touch is 52.2 and stops it once the same touch is 93.9 (a palm that spread while it held still), and the
    /// record's last line is the size it read (`EPb52.2`, `EPb93.9s`; `ESb` for the drag). One canvas per touch sequence. MZ13.
    func testTheSecondAskingReadsTheFingersSizeNow() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        o.selection = box
        func last() -> String { InkTrace.entries.last ?? "-" }

        let pressRig = await makeRig(layout: layout, paper: paper, o)
        let c = pressRig.coordinator
        let finger = StandInTouch(radius: 52.2, at: pressRig.content(CGPoint(x: 700, y: 400)), in: pressRig.canvas)
        c.eventPressRecognizer.touchesBegan([finger], with: StandInEvent())
        XCTAssertTrue(c.eventPressRecognizer.pressTouch === finger, "52.2 pt: a finger pad")
        XCTAssertEqual(c.eventTracker.phase, .touching)
        XCTAssertTrue(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "the press: 52.2 pt as it is about to begin")
        XCTAssertTrue(last().hasPrefix("EPb52.2@"), "the size it read: \(last())")
        finger.radius = 93.9
        XCTAssertFalse(c.gestureRecognizerShouldBegin(c.eventPressRecognizer), "the same touch, 93.9 pt now: a palm (MZ13)")
        XCTAssertTrue(last().hasPrefix("EPb93.9s@"), "the size it read now: \(last())")
        XCTAssertEqual(pressRig.log.gestures, [], "nothing began")

        let dragRig = await makeRig(layout: layout, paper: paper, o)
        let d = dragRig.coordinator
        let dragFinger = StandInTouch(radius: 52.2, at: dragRig.content(CGPoint(x: box.midX, y: box.midY)), in: dragRig.canvas)
        d.eventSelectionPan.touchesBegan([dragFinger], with: StandInEvent())
        XCTAssertTrue(d.eventSelectionPan.dragTouch === dragFinger, "the drag: 52.2 pt on the selected box")
        XCTAssertEqual(d.eventSelectionPan.part, .box)
        XCTAssertTrue(d.gestureRecognizerShouldBegin(d.eventSelectionPan), "the drag: 52.2 pt as it is about to begin")
        XCTAssertTrue(last().hasPrefix("ESb52.2@"), "the drag's size: \(last())")
        dragFinger.radius = 93.9
        XCTAssertFalse(d.gestureRecognizerShouldBegin(d.eventSelectionPan), "the drag: the same touch, 93.9 pt now (MZ13)")
        XCTAssertTrue(last().hasPrefix("ESb93.9s@"), "the drag's size now: \(last())")
        XCTAssertEqual(dragRig.log.gestures, [], "nothing began")
        withExtendedLifetime([finger, dragFinger]) {}
    }

    // MARK: The handlers (R4-3, R4-4, R4-8, R4-14)

    /// The coordinator's handlers, called as UIKit's actions would be: a press over the event (the screen's `eventAt`, asked once
    /// with the paper point and the zoom) moved and let go — `.pressBegan`, `.moved`, `.ended(moved: true)`, the scroll off
    /// meanwhile, the taps back on, the day's double tap still off; UIKit's cancel (`.inactive`, never an end); a second finger;
    /// a selected event's drag (began at the touch-down point) and a Pencil; a handle and a second finger; the screen's off
    /// (`.sheet`) and a tool (`.tool`). Every began gets exactly one end or cancel, whatever the recognisers send after it.
    func testOneBeganOneEndThroughTheHandlers() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        let log = rig.log
        let event = EventHit(eventId: "e1", paperRect: box, kind: .timedBox)
        log.events = [event]
        let pan = rig.canvas.panGestureRecognizer
        let a = rig.content(CGPoint(x: box.midX, y: box.midY))
        let b = CGPoint(x: a.x, y: a.y + 40)
        func press(at point: CGPoint) {
            c.eventTouchDown(at: point, screen: rig.screen(point))
            c.eventGestureStep(.began, .press, at: point, screen: rig.screen(point))
        }

        press(at: a)
        XCTAssertEqual(log.flow, [.pressBegan(event, paper: rig.paper(a), screen: rig.screen(a), zoom: rig.zoom)])
        XCTAssertEqual(log.asked, [rig.paper(a)], "the screen's eventAt, once")
        XCTAssertEqual(log.askedZooms, [rig.zoom])
        XCTAssertFalse(pan.isEnabled, "the scroll is off while the press runs")
        XCTAssertTrue(c.tapRecognizer.isEnabled, "the tap is on again after the press began")
        XCTAssertFalse(c.doubleTapRecognizer.isEnabled, "a double tap off stays off")
        XCTAssertTrue(rig.canvas.drawingGestureRecognizer.isEnabled,
                      "PencilKit's drawing is on again after the press began (whether the switch ran: testTheSwitchOfAOnlyOverAnEventWithNoPencil)")
        c.eventGestureStep(.changed, .press, at: b, screen: rig.screen(b))
        c.eventGestureStep(.ended, .press, at: b, screen: rig.screen(b))
        XCTAssertEqual(Array(log.flow.suffix(2)), [.moved(paper: rig.paper(b), screen: rig.screen(b)),
                                                   .ended(paper: rig.paper(b), screen: rig.screen(b), moved: true)])
        XCTAssertTrue(pan.isEnabled, "the scroll is back")
        c.eventGestureStep(.ended, .press, at: b, screen: rig.screen(b))
        XCTAssertEqual(log.flow.count, 3, "nothing after the end")

        press(at: a)
        c.eventGestureStep(.cancelled, .press, at: a, screen: rig.screen(a))
        XCTAssertEqual(log.flow.last, .cancelled(.inactive), "UIKit's cancel")
        XCTAssertTrue(pan.isEnabled)

        press(at: a)
        c.touchObserved(.down(.direct))
        c.touchObserved(.down(.direct))
        XCTAssertEqual(log.flow.last, .cancelled(.secondFinger))
        c.eventGestureStep(.cancelled, .press, at: a, screen: rig.screen(a), reason: .secondFinger)
        c.touchObserved(.up(.direct))
        c.touchObserved(.up(.direct))
        XCTAssertEqual(log.count(.cancelled(.secondFinger)), 1, "the recogniser's own cancel after it sends nothing")

        o.selection = box
        update(rig, o)
        await settle()
        c.eventTouchDown(at: a, screen: rig.screen(a))
        c.eventGestureStep(.began, .selectedDrag, at: b, screen: rig.screen(b))
        XCTAssertEqual(Array(log.flow.suffix(2)), [.selectedDrag(phase: .began, paper: rig.paper(a), screen: rig.screen(a)),
                                                   .selectedDrag(phase: .changed, paper: rig.paper(b), screen: rig.screen(b))])
        c.touchObserved(.down(.pencil))
        XCTAssertEqual(log.flow.last, .cancelled(.pencil), "a Pencil cancels the drag")
        c.touchObserved(.up(.pencil))

        let h = rig.content(EventPress.handleCentre(.end, of: box))
        c.eventTouchDown(at: h, screen: rig.screen(h))
        c.eventGestureStep(.began, .handle(.end), at: h, screen: rig.screen(h))
        XCTAssertEqual(log.flow.last, .handle(.end, phase: .began, paper: rig.paper(h), screen: rig.screen(h)))
        c.touchObserved(.down(.direct))
        c.touchObserved(.down(.direct))
        XCTAssertEqual(log.flow.last, .cancelled(.secondFinger), "a second finger cancels the handle")
        c.touchObserved(.up(.direct))
        c.touchObserved(.up(.direct))

        press(at: a)
        o.mode = .off
        update(rig, o)
        await settle()
        XCTAssertEqual(log.flow.last, .cancelled(.sheet), "the screen turned the press off (a sheet came up)")
        XCTAssertTrue(pan.isEnabled)
        o.mode = on
        update(rig, o)
        press(at: a)
        o.tool = .lasso
        update(rig, o)
        await settle()
        XCTAssertEqual(log.flow.last, .cancelled(.tool), "the tool changed")

        let begins = log.flow.filter(\.begins).count
        XCTAssertEqual(begins, 7)
        XCTAssertEqual(log.flow.filter(\.ends).count, begins, "one end or cancel for each began: \(log.flow)")
    }

    /// The switch of §3.7 (a) (docs/R1_5.md S0'', `eventPressBegan`), seen through the canvas's own mark `Ea` in the probe's trace
    /// (`startProbe`, as the frozen tests read it; the mark is noted inside the guarded lines, right before the switch): a press
    /// over an event with no Pencil on the paper switches PencilKit's drawing off and on once; a press on an empty slot does not
    /// (its stroke may become 「ここに予定を作る」's dot, §3.6); a press over an event while a Pencil is on the paper — down before
    /// the finger, so the finger carries no Pencil mark and the press begins — does not either (the Pencil's stroke is never
    /// cut, §3.3). The drop itself, PencilKit ending the finger's stroke, is the UI tests' (MU1, §5.8).
    func testTheSwitchOfAOnlyOverAnEventWithNoPencil() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let event = EventHit(eventId: "e1", paperRect: box, kind: .timedBox)
        let a = CGPoint(x: box.midX, y: box.midY)
        let empty = CGPoint(x: 700, y: 400)
        func pressed(_ point: CGPoint, events: [EventHit], pencilFirst: Bool = false) async -> (gestures: [EventGesture], marks: [String]) {
            let rig = await makeRig(layout: layout, paper: paper, o)
            let c = rig.coordinator
            rig.log.events = events
            c.startProbe()
            if pencilFirst { c.touchObserved(.down(.pencil)) }
            let p = rig.content(point)
            c.eventTouchDown(at: p, screen: rig.screen(p))
            c.eventGestureStep(.began, .press, at: p, screen: rig.screen(p))
            XCTAssertTrue(rig.canvas.drawingGestureRecognizer.isEnabled, "PencilKit's drawing is on after the press began")
            return (rig.log.flow, marks(rig))
        }

        let over = await pressed(a, events: [event])
        XCTAssertEqual(over.gestures.count, 1)
        if case .pressBegan(let hit, _, _, _)? = over.gestures.first { XCTAssertEqual(hit, event) } else { XCTFail("\(over.gestures)") }
        XCTAssertEqual(over.marks.filter { $0 == "Ea" }.count, 1, "over an event: switched once: \(over.marks)")
        XCTAssertTrue(over.marks.joined(separator: " ").contains("EP Ea"), "as the press began: \(over.marks)")

        let slot = await pressed(empty, events: [event])
        XCTAssertEqual(slot.gestures.count, 1)
        if case .pressBegan(let hit, _, _, _)? = slot.gestures.first { XCTAssertNil(hit) } else { XCTFail("\(slot.gestures)") }
        XCTAssertTrue(slot.marks.contains("EP"), "\(slot.marks)")
        XCTAssertFalse(slot.marks.contains("Ea"), "an empty slot keeps the finger's stroke: \(slot.marks)")

        let pencil = await pressed(a, events: [event], pencilFirst: true)
        XCTAssertEqual(pencil.gestures.count, 1, "the press began: the Pencil came down before the finger")
        if case .pressBegan(let hit, _, _, _)? = pencil.gestures.first { XCTAssertEqual(hit, event) } else { XCTFail("\(pencil.gestures)") }
        XCTAssertEqual(Array(pencil.marks.prefix(1)), ["Dp"], "the Pencil on the paper")
        XCTAssertTrue(pencil.marks.contains("EP"), "\(pencil.marks)")
        XCTAssertFalse(pencil.marks.contains("Ea"), "a Pencil on the paper: its stroke is never cut: \(pencil.marks)")
    }

    /// The canvas's marks since `startProbe()` (the probe's `trace=`, each `<mark>@<ms>`), without their times.
    private func marks(_ rig: Rig) -> [String] {
        let value = rig.coordinator.probeValue()
        guard let range = value.range(of: "trace=") else { return [] }
        return value[range.upperBound...].split(separator: " ").map { token in String(token.split(separator: "@").first ?? "") }
    }

    /// The canvas leaving with a gesture running (`dismantleUIView` → `detach()`, R4-14): `.cancelled(.window)`, once, on the next
    /// turn (never inside SwiftUI's update); with nothing running, nothing.
    func testTheCanvasLeavingCancelsTheRunningGesture() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        rig.log.events = [EventHit(eventId: "e1", paperRect: box, kind: .timedBox)]
        let a = rig.content(CGPoint(x: box.midX, y: box.midY))
        rig.coordinator.eventTouchDown(at: a, screen: rig.screen(a))
        rig.coordinator.eventGestureStep(.began, .press, at: a, screen: rig.screen(a))
        rig.coordinator.detach()
        XCTAssertEqual(rig.log.flow.count, 1, "not inside the dismantling")
        await settle()
        XCTAssertEqual(rig.log.flow.last, .cancelled(.window))
        XCTAssertEqual(rig.log.count(.cancelled(.window)), 1)

        let idle = await makeRig(layout: layout, paper: paper, o)
        idle.coordinator.detach()
        await settle()
        XCTAssertEqual(idle.log.flow, [], "nothing ran")
    }

    // MARK: The selection and the hold (R4-5, R4-6, R4-6b, R4-11)

    /// While an event is selected the finger writes nothing (`drawingPolicy`, R4-5; MZ2); without a selection it is 1.4.4's.
    func testTheFingerWritesNothingWhileAnEventIsSelected() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.allowFinger = true
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        XCTAssertEqual(rig.canvas.drawingPolicy, .anyInput, "「指でも書く」")
        o.selection = box
        update(rig, o)
        XCTAssertEqual(rig.canvas.drawingPolicy, .pencilOnly, "an event selected: the finger moves it or scrolls")
        o.selection = nil
        update(rig, o)
        XCTAssertEqual(rig.canvas.drawingPolicy, .anyInput, "the selection gone")
        o.allowFinger = false
        o.selection = box
        update(rig, o)
        XCTAssertEqual(rig.canvas.drawingPolicy, .pencilOnly)
        o.selection = nil
        update(rig, o)
        XCTAssertEqual(rig.canvas.drawingPolicy, .pencilOnly)
    }

    /// `holdForEvent` (§3.12, R4-6, R4-6b; MZ3): nothing lands while it is true — a new paper asked through `requestApply`, and
    /// at the end of the settle wait after the pen (`endSettleWaitForTesting`, which `penDidLift`'s task does after 0.3 s) — the
    /// work stays queued; when it is false again the paper lands and `.paperApplied` follows once, on the next turn.
    func testHoldForEventHoldsThePaperAndTellsWhenItLands() async {
        let (layout, paper) = makeWeek()
        let (layout2, paper2) = makeWeek(now: today.addingTimeInterval(3600))
        let (layout3, paper3) = makeWeek(now: today.addingTimeInterval(7200))
        XCTAssertNotEqual(paper, paper2, "the now line moved")
        XCTAssertNotEqual(paper2, paper3)
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        let c = rig.coordinator
        let log = rig.log

        o.hold = true
        update(rig, o)
        update(rig, o, layout: layout2, paper: paper2)
        XCTAssertEqual(rig.container.paperView.content, paper, "held: nothing lands (requestApply)")
        o.hold = false
        update(rig, o, layout: layout2, paper: paper2)
        XCTAssertEqual(rig.container.paperView.content, paper2, "let go: it lands")
        XCTAssertEqual(log.count(.paperApplied), 0, "on the next turn")
        await settle()
        XCTAssertEqual(log.count(.paperApplied), 1)
        update(rig, o, layout: layout2, paper: paper2)
        await settle()
        XCTAssertEqual(log.count(.paperApplied), 1, "once")

        o.hold = true
        update(rig, o, layout: layout2, paper: paper2)
        c.canvasViewDidBeginUsingTool(rig.canvas)
        c.canvasViewDidEndUsingTool(rig.canvas)
        update(rig, o, layout: layout3, paper: paper3)
        c.endSettleWaitForTesting()
        XCTAssertEqual(rig.container.paperView.content, paper2, "held: nothing lands at the end of the settle wait")
        o.hold = false
        update(rig, o, layout: layout3, paper: paper3)
        XCTAssertEqual(rig.container.paperView.content, paper3)
        await settle()
        XCTAssertEqual(log.count(.paperApplied), 2)
    }

    /// `holdForEvent` on the window (§3.12, R4-11; MZ4): with a shift due, the canvas is not at rest, does not shift and tells no
    /// stop while the event is held (the band may be moving under the auto scroll; a stop may make the screen fall back to one
    /// page); let go, the window shifts.
    func testHoldForEventKeepsTheWindowStill() async throws {
        let session = try await openWeekSession()
        var o = Options()
        o.mode = on
        let rig = try await attachSpan(session, o)
        let c = rig.coordinator
        rig.canvas.contentOffset.x += session.plan.pageWidth * rig.canvas.zoomScale
        c.scrollViewDidScroll(rig.canvas)
        await settle()
        XCTAssertTrue(session.needsShift, "the paper moved a week: a shift is due")
        let stops = rig.log.stops.count
        o.hold = true
        update(rig, o)
        XCTAssertFalse(c.isAtRest, "held: not at rest")
        XCTAssertEqual(c.shiftIfAtRest(), .busy)
        await settle()
        XCTAssertEqual(c.spanShiftCount, 0, "no shift while the event is held")
        XCTAssertEqual(rig.log.stops.count, stops, "no stop told while it is held")
        o.hold = false
        update(rig, o)
        await settle()
        _ = c.shiftIfAtRest()
        XCTAssertEqual(c.spanShiftCount, 1, "let go, the window shifts")
        XCTAssertEqual(rig.log.count(.paperApplied), 1)
    }

    // MARK: The press's own stroke (R4-9, §3.6)

    /// After a press on an empty slot let go in place, the finger's stroke goes to the screen once, after the ledger took it — when
    /// it lands after the finger's `.ended`, when it landed before, and when PencilKit began it 109 ms after the touch-down and it
    /// landed after the end (§14.34, D1'') — on the one page and on the window; a stroke of another time is not it, and nothing
    /// comes twice.
    func testThePressStrokeComesOnceOnBothPaths() async throws {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.allowFinger = true
        o.mode = .on(duration: 0.7, edgeInsets: .zero)
        let page = await makeRig(layout: layout, paper: paper, o)
        check(page, at: CGPoint(x: 700, y: 900), "the one page")

        let session = try await openWeekSession()
        let grid = try XCTUnwrap(session.layout.cells[SpanName.prefixed(.grid, page: session.focusPageId)])
        let band = try await attachSpan(session, o)
        check(band, at: CGPoint(x: grid.minX + 300, y: grid.minY + 600), "the window")
    }

    private func check(_ rig: Rig, at paperPoint: CGPoint, _ path: String, line: UInt = #line) {
        let c = rig.coordinator
        let log = rig.log
        let p = rig.content(paperPoint)
        let t0 = log.now
        // The stroke lands after the finger's end.
        c.eventTouchDown(at: p, screen: rig.screen(p))
        c.eventGestureStep(.began, .press, at: p, screen: rig.screen(p))
        c.eventGestureStep(.ended, .press, at: p, screen: rig.screen(p))
        XCTAssertEqual(log.flow, [.pressBegan(nil, paper: rig.paper(p), screen: rig.screen(p), zoom: rig.zoom),
                                  .ended(paper: rig.paper(p), screen: rig.screen(p), moved: false)], path, line: line)
        land(makeStroke(at: CGPoint(x: paperPoint.x + 200, y: paperPoint.y), created: t0.addingTimeInterval(0.6)), on: rig)
        XCTAssertEqual(log.flow.count, 2, "\(path): another stroke is not the press's", line: line)
        let id = land(makeStroke(at: rig.paper(p), created: t0.addingTimeInterval(0.02)), on: rig)
        XCTAssertNotNil(id, "\(path): the ledger took the stroke", line: line)
        XCTAssertEqual(log.flow.last, .pressStrokes(id.map { [$0] } ?? []), path, line: line)
        land(makeStroke(at: rig.paper(p), created: t0.addingTimeInterval(0.03)), on: rig)
        XCTAssertEqual(log.flow.filter { if case .pressStrokes = $0 { return true }; return false }.count, 1, "\(path): once", line: line)

        // The stroke landed before the finger's end.
        log.gestures.removeAll()
        log.now = t0.addingTimeInterval(5)
        let t1 = log.now
        c.eventTouchDown(at: p, screen: rig.screen(p))
        c.eventGestureStep(.began, .press, at: p, screen: rig.screen(p))
        let early = land(makeStroke(at: rig.paper(p), created: t1.addingTimeInterval(0.01)), on: rig)
        XCTAssertEqual(log.flow.count, 1, "\(path): nothing before the end", line: line)
        c.eventGestureStep(.ended, .press, at: p, screen: rig.screen(p))
        XCTAssertEqual(log.flow, [.pressBegan(nil, paper: rig.paper(p), screen: rig.screen(p), zoom: rig.zoom),
                                  .ended(paper: rig.paper(p), screen: rig.screen(p), moved: false),
                                  .pressStrokes(early.map { [$0] } ?? [])], "\(path): right after the end", line: line)

        // §14.34, the D1'' run 47005343720: PencilKit began the finger's stroke 109 ms after the touch-down (the main thread
        // busy), and it landed after the finger's end. Until D1'' nothing came (the rule was 0.1 s either side), and the button
        // opened the sheet leaving the dot (`EHx`).
        log.gestures.removeAll()
        log.now = t0.addingTimeInterval(10)
        let t2 = log.now
        c.eventTouchDown(at: p, screen: rig.screen(p))
        c.eventGestureStep(.began, .press, at: p, screen: rig.screen(p))
        c.eventGestureStep(.ended, .press, at: p, screen: rig.screen(p))
        let late = land(makeStroke(at: rig.paper(p), created: t2.addingTimeInterval(0.109)), on: rig)
        XCTAssertNotNil(late, "\(path): the ledger took the late-begun stroke", line: line)
        XCTAssertEqual(log.flow, [.pressBegan(nil, paper: rig.paper(p), screen: rig.screen(p), zoom: rig.zoom),
                                  .ended(paper: rig.paper(p), screen: rig.screen(p), moved: false),
                                  .pressStrokes(late.map { [$0] } ?? [])], "\(path): PencilKit began it 109 ms late (§14.34)", line: line)
    }

    /// R4-9's third place (`detachSpan`): a press on an empty slot let go in place whose stroke PencilKit finished and has not told
    /// of when the window's canvas goes (`dismantleUIView` → `detach()`, which takes it into the ledger quietly, as the frozen
    /// `testInboxTakesTheLastStrokeBeforeDetach` (a) does): `.pressStrokes` with it still comes, once, on the next turn — never
    /// inside the dismantling.
    func testThePressStrokeTakenAsTheWindowGoesComesOnTheNextTurn() async throws {
        let session = try await openWeekSession()
        let grid = try XCTUnwrap(session.layout.cells[SpanName.prefixed(.grid, page: session.focusPageId)])
        var o = Options()
        o.allowFinger = true
        o.mode = .on(duration: 0.7, edgeInsets: .zero)
        let rig = try await attachSpan(session, o)
        let c = rig.coordinator
        let log = rig.log
        let p = rig.content(CGPoint(x: grid.minX + 300, y: grid.minY + 600))
        let t0 = log.now
        c.eventTouchDown(at: p, screen: rig.screen(p))
        c.eventGestureStep(.began, .press, at: p, screen: rig.screen(p))
        c.eventGestureStep(.ended, .press, at: p, screen: rig.screen(p))
        XCTAssertEqual(log.flow, [.pressBegan(nil, paper: rig.paper(p), screen: rig.screen(p), zoom: rig.zoom),
                                  .ended(paper: rig.paper(p), screen: rig.screen(p), moved: false)])
        let stroke = makeStroke(at: rig.paper(p), created: t0.addingTimeInterval(0.02))
        rig.canvas.delegate = nil
        rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes + [stroke])
        rig.canvas.delegate = c
        XCTAssertNil(rig.canvas.drawing.strokes.last.flatMap { c.ledger.id(of: $0) }, "PencilKit has not told")
        c.detach()
        let id = rig.canvas.drawing.strokes.last.flatMap { c.ledger.id(of: $0) }
        XCTAssertNotNil(id, "the detach took it into the ledger")
        XCTAssertEqual(log.flow.count, 2, "not inside the dismantling")
        await settle()
        XCTAssertEqual(log.flow.last, .pressStrokes(id.map { [$0] } ?? []), "on the next turn")
        XCTAssertEqual(log.flow.filter { if case .pressStrokes = $0 { return true }; return false }.count, 1, "once")
    }

    // MARK: The removal written back (R4-9, §3.6; docs/R1_5.md D1m)

    /// The `page` binding of a canvas that keeps every page the canvas wrote back (`publishPage`): the frozen
    /// `InkCanvasViewTests`' `PageWrites`, copied. `@unchecked Sendable` for `Binding`'s closures: only the main actor touches it.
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

    /// October 2026 (the frozen `InkCanvasViewTests`' month, copied): 10/7 is a Wednesday.
    private func makeMonth() -> (layout: MonthPageLayout, paper: PaperContent) {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: today))
        let paper = PaperContent.month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars,
                                                         chips: layout.timedChips, holidayNames: [:]))
        return (layout, paper)
    }

    /// A ledger stroke of `cell` with cell-relative `points` (a 3.5 lu nib), entered at `t` (ms); as the frozen tests.
    private func makeInkStroke(id: String, cell: CellKey, t: Int, points: [(CGFloat, CGFloat)]) -> InkStroke {
        let pts = points.enumerated().map { i, p in
            InkPoint(x: p.0, y: p.1, dtMs: i * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, dev: "ipad-1", points: pts)
    }

    /// October's page with stored strokes `ids` on 10/7 (a 60 lu line each, 30 lu apart); as the frozen tests.
    private func monthPage(strokes ids: [String]) -> InkPage {
        var page = InkPage.empty(pageId: "m1-2026-10")
        for (i, id) in ids.enumerated() {
            let y = 40 + CGFloat(i) * 30
            page.add(makeInkStroke(id: id, cell: .day(wednesday), t: 1_790_000_000_000 + i, points: [(20, y), (50, y), (80, y)]))
        }
        return page
    }

    /// The canvas as the screen builds it on an iPhone with 「指でも書く」, its `page` bound to `writes`, with the screen's
    /// command and ↶ (the inputs `update(from:)` reads for them).
    private func makeWritingView(layout: any PageLayout, paper: PaperContent, writes: PageWrites, command: CanvasCommand? = nil,
                                 commandTrigger: Int = 0, undoTrigger: Int = 0) -> InkCanvasView {
        InkCanvasView(
            layout: layout,
            paper: paper,
            tool: .ink(InkPresets.defaultPen),
            allowFinger: true,
            page: writes.binding,
            initialScrollY: 0,
            onTap: { _, _ in },
            onInkBoundsChanged: {},
            undoTrigger: undoTrigger,
            redoTrigger: 0,
            command: command,
            commandTrigger: commandTrigger
        )
    }

    /// `condition`, looked at every 0.05 s (the queued main-actor work run first) for at most `seconds` of real time; true as
    /// soon as it holds (the frozen tests' `eventually`, copied).
    private func eventually(within seconds: Double = 3, _ condition: () -> Bool) async -> Bool {
        let clock = ContinuousClock()
        let deadline = clock.now + .milliseconds(Int(seconds * 1000))
        while true {
            await settle()
            if condition() { return true }
            if clock.now >= deadline { return false }
            try? await Task.sleep(for: .milliseconds(50))
        }
    }

    /// 1.5 (R4-9, §3.6; docs/R1_5.md D1m, the CI runs 46829582585 and 46833132357: `EventDragUITests`'
    /// `testOnAPhoneALongPressOnAnEmptySlotOffersCreateHere`, the one page): 「ここに予定を作る」 sends `.removeStrokes` (the press's
    /// dot) and presents the create sheet in one action, and SwiftUI updates the canvas again before the next turn, while the
    /// owner's `page` still holds the dot (the write of the page without it waits for that turn, `deliver`). That old page is not
    /// a change from outside: the dot stays gone on the canvas and in the ledger, the write lands, and ↶ brings the dot back once
    /// (an update before the ↶ is written back keeps it: the wait ended with the first write, so the owner's page from before that
    /// write is not remembered). A page that really changed outside while a write waits is still taken. Before the fix the second
    /// update reloaded the old page (the dot back on the paper) and the write was dropped as superseded. Here and not in the frozen
    /// `InkCanvasViewTests` (tools/span/TESTS_1_2_3.sha256), its rig built the same way (`makeWritingView`, then the coordinator
    /// attached and laid out).
    func testAnUpdateBeforeTheRemovalIsWrittenBackKeepsTheStrokesRemoved() async {
        let (layout, paper) = makeMonth()
        let owner = PageWrites(monthPage(strokes: ["a", "dot"]))
        func view(_ writes: PageWrites, _ command: CanvasCommand?, _ trigger: Int, undo: Int = 0) -> InkCanvasView {
            makeWritingView(layout: layout, paper: paper, writes: writes, command: command, commandTrigger: trigger, undoTrigger: undo)
        }
        let coordinator = InkCanvasView.Coordinator(parent: view(owner, nil, 0))
        let container = InkCanvasContainerView(paperView: PaperView(content: paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await settle()
        let canvas = container.canvasView
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        XCTAssertTrue(owner.pages.isEmpty, "nothing written back yet")

        coordinator.update(from: view(owner, .removeStrokes(["dot"]), 1))
        XCTAssertEqual(coordinator.ledger.page.liveStrokeIds, ["a"])
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        XCTAssertTrue(owner.pages.isEmpty, "inside the update the write waits for the next turn")
        coordinator.update(from: view(owner, .removeStrokes(["dot"]), 1)) // the sheet's update, before that turn
        XCTAssertEqual(coordinator.ledger.page.liveStrokeIds, ["a"], "the owner's old page is not a change from outside")
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "the dot is not drawn again")

        let written = await eventually { owner.pages.count == 1 }
        XCTAssertTrue(written, "the removal reached the owner (not dropped as superseded)")
        XCTAssertEqual(owner.page.liveStrokeIds, ["a"])
        coordinator.update(from: view(owner, .removeStrokes(["dot"]), 1))
        XCTAssertEqual(coordinator.ledger.page.liveStrokeIds, ["a"])
        XCTAssertEqual(canvas.drawing.strokes.count, 1)

        coordinator.update(from: view(owner, .removeStrokes(["dot"]), 1, undo: 1))
        XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, 2, "↶ brings the dot back once")
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        // An update before the ↶ is written back: the owner still holds the page without the dot, the one written above (not
        // the page from before the first write, which a wait that never ended would still remember).
        coordinator.update(from: view(owner, .removeStrokes(["dot"]), 1, undo: 1))
        XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, 2, "the owner's page from before the ↶ is not a change from outside")
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        let undone = await eventually { owner.pages.count == 2 }
        XCTAssertTrue(undone)
        XCTAssertEqual(owner.page.liveStrokeCount, 2)

        // While a write waits, a page that changed outside (neither the canvas's nor the owner's old one) is still taken.
        coordinator.update(from: view(owner, .removeStrokes(["a"]), 2, undo: 1))
        XCTAssertFalse(coordinator.ledger.page.isLive("a"))
        var outside = owner.page
        outside.add(makeInkStroke(id: "c", cell: .day(wednesday), t: 1_790_000_000_100, points: [(20, 100), (50, 100), (80, 100)]))
        coordinator.update(from: view(PageWrites(outside), .removeStrokes(["a"]), 2, undo: 1))
        XCTAssertTrue(coordinator.ledger.page.isLive("c"), "the outside change is taken")
    }

    // MARK: The auto scroll, the overlay, VoiceOver (R4-12, R4-10, R4-13)

    /// The auto scroll (§3.4, R4-12) runs only while the screen holds the event and the finger passed the 10 pt slop: a finger 10 pt
    /// above the bottom of the paper area makes the paper flow down by `autoScrollSpeed(10)` per second, and the paper point now
    /// under the still finger is a move; the end stops it.
    func testTheAutoScrollMovesThePaperUnderAHeldEvent() async {
        let (layout, paper) = makeDay()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, width: 834, height: 1000, o)
        let c = rig.coordinator
        let log = rig.log
        let event = CGRect(x: 200, y: 900, width: 400, height: 100)
        log.events = [EventHit(eventId: "e1", paperRect: event, kind: .timedBox)]
        let a = rig.content(CGPoint(x: event.midX, y: event.midY))
        c.eventTouchDown(at: a, screen: rig.screen(a))
        c.eventGestureStep(.began, .press, at: a, screen: rig.screen(a))
        XCTAssertFalse(c.eventAutoScroll.isRunning, "the screen does not hold it yet")
        o.hold = true
        update(rig, o)
        XCTAssertFalse(c.eventAutoScroll.isRunning, "held, but within the slop")
        let finger = CGPoint(x: rig.screen(a).x, y: rig.container.bounds.maxY - 10)
        let content = rig.container.convert(finger, to: rig.canvas)
        c.eventGestureStep(.changed, .press, at: content, screen: finger)
        XCTAssertTrue(c.eventAutoScroll.isRunning, "held and past the slop")
        let before = rig.canvas.contentOffset
        c.eventAutoScroll.frame(at: 100)
        c.eventAutoScroll.frame(at: 100.05)
        let after = rig.canvas.contentOffset
        XCTAssertEqual(after.x, before.x, accuracy: 0.001, "no sideways room")
        XCTAssertEqual(after.y, before.y + EventDrag.autoScrollSpeed(distanceToEdge: 10) * 0.05, accuracy: 0.5, "down toward the edge")
        let zoom = rig.zoom
        let under = CGPoint(x: (finger.x - rig.canvas.frame.minX + after.x) / zoom, y: (finger.y - rig.canvas.frame.minY + after.y) / zoom)
        XCTAssertEqual(log.flow.last, .moved(paper: under, screen: finger), "the paper point now under the still finger")
        c.eventGestureStep(.ended, .press, at: content, screen: finger)
        XCTAssertFalse(c.eventAutoScroll.isRunning, "the end stops it")
    }

    /// The overlay's geometry (R4-10): while an event is selected, how the paper lies in the container and the box there, on the
    /// next turn — and again after a scroll up or down only (which `onViewportChange` does not report); nothing otherwise.
    func testTheOverlayFollowsEveryScroll() async {
        let (layout, paper) = makeDay()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, width: 834, height: 1000, o)
        let canvas = rig.canvas
        func expected() -> EventOverlayGeometry {
            let origin = CGPoint(x: canvas.frame.minX - canvas.contentOffset.x, y: canvas.frame.minY - canvas.contentOffset.y)
            let plain = EventOverlayGeometry(zoom: canvas.zoomScale, paperOrigin: origin, originalRect: nil)
            return EventOverlayGeometry(zoom: canvas.zoomScale, paperOrigin: origin, originalRect: plain.screenRect(paper: box))
        }
        canvas.contentOffset.y += 30
        rig.coordinator.scrollViewDidScroll(canvas)
        await settle()
        XCTAssertEqual(rig.log.overlays, [], "nothing floats, nothing is selected")
        o.selection = box
        update(rig, o)
        await settle()
        XCTAssertEqual(rig.log.overlays.last, expected())
        let count = rig.log.overlays.count
        canvas.contentOffset.y += 50
        rig.coordinator.scrollViewDidScroll(canvas)
        await settle()
        XCTAssertEqual(rig.log.overlays.count, count + 1, "a scroll up or down only")
        XCTAssertEqual(rig.log.overlays.last, expected())
        o.selection = nil
        update(rig, o)
        canvas.contentOffset.y += 50
        rig.coordinator.scrollViewDidScroll(canvas)
        await settle()
        XCTAssertEqual(rig.log.overlays.count, count + 1, "nothing selected any more")
    }

    /// The lead's decision 3 (docs/R1_5.md D1b): a press let go in place over a box the screen does not lift (read only, a refusal;
    /// the month's bar and the year's chip alike) leaves a menu that selects nothing, which does not follow the paper — so after a
    /// gesture ended, the first scroll sends one `.overlay` (how the paper lies now, no box) and the screen closes the menu on it.
    /// Not before any gesture, not while the paper has not moved (a SwiftUI update, a layout pass), not again on later scrolls; a
    /// selection after the end takes it back (its own overlays follow the paper, nothing more once it is gone); a cancel is an end.
    func testTheFirstScrollAfterAnEndSendsOneOverlay() async {
        let (layout, paper) = makeDay()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, width: 834, height: 1000, o)
        let c = rig.coordinator
        let canvas = rig.canvas
        let log = rig.log
        let event = EventHit(eventId: "e1", paperRect: box, kind: .timedBox)
        log.events = [event]
        let a = rig.content(CGPoint(x: box.midX, y: box.midY))
        func plain() -> EventOverlayGeometry {
            EventOverlayGeometry(zoom: canvas.zoomScale, paperOrigin: CGPoint(x: canvas.frame.minX - canvas.contentOffset.x,
                                                                              y: canvas.frame.minY - canvas.contentOffset.y), originalRect: nil)
        }
        func scroll(_ dy: CGFloat) async {
            canvas.contentOffset.y += dy
            c.scrollViewDidScroll(canvas)
            await settle()
        }
        func press(cancelled: Bool = false) async {
            c.eventTouchDown(at: a, screen: rig.screen(a))
            c.eventGestureStep(.began, .press, at: a, screen: rig.screen(a))
            c.eventGestureStep(cancelled ? .cancelled : .ended, .press, at: a, screen: rig.screen(a))
            await settle()
        }

        await scroll(30)
        XCTAssertEqual(log.overlays, [], "no gesture yet: 1.4.4's canvas")
        await press()
        XCTAssertEqual(log.flow, [.pressBegan(event, paper: rig.paper(a), screen: rig.screen(a), zoom: rig.zoom),
                                  .ended(paper: rig.paper(a), screen: rig.screen(a), moved: false)])
        let ended = log.overlays.count
        update(rig, o)
        rig.container.layoutSubviews()
        await settle()
        XCTAssertEqual(log.overlays.count, ended, "the paper has not moved: nothing")
        await scroll(50)
        XCTAssertEqual(log.overlays.count, ended + 1, "the first scroll after the end: one")
        XCTAssertEqual(log.overlays.last, plain(), "how the paper lies now, without a box")
        await scroll(50)
        await scroll(-20)
        XCTAssertEqual(log.overlays.count, ended + 1, "only the first scroll")

        await press()
        o.selection = box
        update(rig, o)
        await settle()
        let selected = log.overlays.count
        XCTAssertGreaterThan(selected, ended + 1, "selected after the end: its own overlay")
        XCTAssertNotNil(log.overlays.last?.originalRect, "with its box")
        await scroll(40)
        XCTAssertEqual(log.overlays.count, selected + 1, "a scroll while selected: one, as before")
        o.selection = nil
        update(rig, o)
        await scroll(40)
        XCTAssertEqual(log.overlays.count, selected + 1, "the selection took the one after the end back")

        await press(cancelled: true)
        XCTAssertEqual(log.flow.last, .cancelled(.inactive))
        let cancelled = log.overlays.count
        await scroll(40)
        XCTAssertEqual(log.overlays.count, cancelled + 1, "after a cancel too: one")
        XCTAssertEqual(log.overlays.last, plain())
    }

    /// VoiceOver's elements (§3.14, R4-13): made by the screen's `makeEventElements` with `eventSpoken`, the zoom and the canvas,
    /// again when the items or the zoom change, not for the same items at the same zoom; an empty list never given leaves the
    /// canvas alone; an empty list after some takes them away.
    func testVoiceOverElementsComeFromTheScreen() async {
        let (layout, paper) = makeWeek()
        var o = Options()
        o.mode = on
        let rig = await makeRig(layout: layout, paper: paper, o)
        let canvas = rig.canvas
        update(rig, o)
        XCTAssertEqual(rig.log.spoken.count, 0, "an empty list never given: not asked")
        let item = EventSpokenItem(eventId: "e1", paperRect: box, label: "10:00 to 11:00, Meeting",
                                   actions: [.open, .earlier, .later, .previousDay, .nextDay, .delete])
        o.spoken = [item]
        update(rig, o)
        XCTAssertEqual(rig.log.spoken.count, 1)
        XCTAssertEqual(rig.log.spoken.last?.items, [item])
        XCTAssertEqual(rig.log.spoken.last?.zoom ?? 0, canvas.zoomScale, accuracy: 1e-9)
        XCTAssertEqual(canvas.accessibilityElements?.count, 1)
        XCTAssertTrue((canvas.accessibilityElements?.first as AnyObject?) === rig.log.made.first, "the screen's element, on the canvas")
        update(rig, o)
        XCTAssertEqual(rig.log.spoken.count, 1, "the same items at the same zoom")
        canvas.setZoomScale(canvas.zoomScale * 1.25, animated: false)
        let zoomed = rig.log.spoken.count
        XCTAssertGreaterThanOrEqual(zoomed, 2, "the zoom changed")
        XCTAssertEqual(rig.log.spoken.last?.zoom ?? 0, canvas.zoomScale, accuracy: 1e-9)
        o.spoken = []
        update(rig, o)
        XCTAssertNil(canvas.accessibilityElements, "taken away")
        XCTAssertEqual(rig.log.spoken.count, zoomed, "nothing to make")
    }
}
