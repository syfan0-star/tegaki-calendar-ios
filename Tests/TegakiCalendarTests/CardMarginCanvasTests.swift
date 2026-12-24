import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.5 「カードの中の入力」, §3.10, K-4, RF-21; role M): the margin's real `PKCanvasView` and its
// coordinator, with no window and no touches: the settings it is made with (no scroll, no pinch, light, version 1, the input by
// 「指でも書く」, drawing off with the lasso, the 予定 tool and read only), its zoom as the card's scale and its size, the drawing it
// shows (lu, drawn at lu × scale points), a change of its drawing taken into the model (lines outside dropped, PencilKit's undo
// emptied), ↶ shown on it, and the page of an update from outside shown on the next turn. What UIKit alone does — real touches,
// the card's scroll, the second finger (role F's start4) — is the D1 local run's (§8.1).

@MainActor
final class CardMarginCanvasTests: XCTestCase {
    private var bed: CardMarginBed!
    private let d2 = DayKey(year: 2027, month: 3, day: 2)

    override func setUp() async throws {
        bed = try CardMarginBed("CardMarginCanvasTests")
    }

    override func tearDown() async throws {
        bed?.tearDown()
        bed = nil
    }

    private func settings(scale: CGFloat = 0.382, tool: CanvasTool = .ink(InkPresets.defaultPen), finger: Bool = false,
                          readOnly: Bool = false) -> CardMarginCoordinator.Settings {
        CardMarginCoordinator.Settings(scale: scale, height: 160, maxHeightLu: 640 / scale, tool: tool, allowFinger: finger, readOnly: readOnly)
    }

    private func attached(_ model: CardMarginModel, _ settings: CardMarginCoordinator.Settings) -> (PKCanvasView, CardMarginCoordinator) {
        let coordinator = CardMarginCoordinator(model: model)
        let canvas = PKCanvasView(frame: CGRect(x: 0, y: 0, width: 1000 * settings.scale, height: settings.height))
        coordinator.attach(canvas, settings: settings)
        return (canvas, coordinator)
    }

    func testTheCanvasIsMadeForAMarginThatDoesNotScroll() {
        let model = bed.model(.day(d2))
        let (canvas, coordinator) = attached(model, settings())
        XCTAssertTrue(canvas.delegate === coordinator)
        XCTAssertFalse(canvas.isScrollEnabled, "the card's scroll view moves the margin")
        XCTAssertFalse(canvas.bouncesZoom)
        XCTAssertEqual(canvas.overrideUserInterfaceStyle, .light)
        XCTAssertEqual(canvas.maximumSupportedContentVersion, .version1)
        XCTAssertEqual(canvas.drawingPolicy, .pencilOnly, "「指でも書く」 off: the finger scrolls the card")
        XCTAssertTrue(canvas.drawingGestureRecognizer.isEnabled)
        XCTAssertTrue(canvas.interactions.filter { $0 is UIPencilInteraction }.isEmpty, "the screen's one Pencil interaction, not its own")
        coordinator.update(settings: settings(finger: true), page: model.session.page)
        XCTAssertEqual(canvas.drawingPolicy, .anyInput, "on: a finger that starts in the margin writes")
    }

    /// The margin's rules (§3.10): one a line of writing, every second one where they would be closer than 28 pt, none that would lie on the
    /// margin's foot.
    func testTheRulesOfTheMargin() {
        let spacing = CardMarginMetrics.ruleSpacing
        for scale in [0.2, 0.33, 0.382, 0.5, 0.72, 1] as [CGFloat] {
            for height in [120, 160, 163, 320, 640] as [CGFloat] {
                let rules = CardMarginRules.rules(height: height, scale: scale), step = spacing * scale < 28 ? spacing * scale * 2 : spacing * scale
                XCTAssertEqual(rules.first.map { $0 / step } ?? 1, 1, accuracy: 0.001)
                for (a, b) in zip(rules, rules.dropFirst()) { XCTAssertEqual(b - a, step, accuracy: 0.001) }
                XCTAssertTrue(rules.allSatisfy { height - $0 >= step * 0.5 - 0.001 }, "\(scale) \(height): \(rules)")
                XCTAssertTrue(height - (rules.last ?? 0) <= step * 1.5 + 0.001, "\(scale) \(height): none left out but the last")
            }
        }
        XCTAssertEqual(CardMarginRules.rules(height: 160, scale: 0), [])
        XCTAssertEqual(CardMarginRules.rules(height: 160, scale: .nan), [])
    }

    /// The card's frame hears of the margin's canvas (§3.5: its `CardScrollView.margin`, for 「指でも書く」 and start4).
    func testTheFrameHearsOfTheCanvasMadeAndLetGo() {
        let model = bed.model(.day(d2))
        var heard: [(PKCanvasView, Bool)] = []
        model.onCanvas = { heard.append(($0, $1)) }
        let (canvas, coordinator) = attached(model, settings())
        XCTAssertEqual(heard.count, 1)
        XCTAssertTrue(heard.first?.0 === canvas)
        XCTAssertEqual(heard.first?.1, true)
        coordinator.detach()
        XCTAssertEqual(heard.count, 2)
        XCTAssertTrue(heard.last?.0 === canvas)
        XCTAssertEqual(heard.last?.1, false)
        coordinator.detach()
        XCTAssertEqual(heard.count, 2, "let go once")
    }

    /// Read only (§3.5): the Pencil's touch gives the notice — the paper's form (Pencil only, at the touch-down, alongside
    /// everything), and only while the margin is read only.
    func testAReadOnlyMarginTellsOfThePencil() {
        let model = bed.model(.day(d2))
        var told = 0
        model.onBlockedInput = { told += 1 }
        let (canvas, coordinator) = attached(model, settings())
        let watch = coordinator.blockedInputRecognizer
        XCTAssertTrue(canvas.gestureRecognizers?.contains(watch) == true)
        XCTAssertFalse(watch.isEnabled, "the margin can be written")
        coordinator.pencilBlocked()
        XCTAssertEqual(told, 0)
        XCTAssertEqual(watch.minimumPressDuration, 0)
        XCTAssertFalse(watch.cancelsTouchesInView)
        XCTAssertEqual(watch.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.pencil.rawValue)], "never a finger's scroll")
        XCTAssertTrue(coordinator.gestureRecognizer(watch, shouldRecognizeSimultaneouslyWith: canvas.panGestureRecognizer))
        coordinator.update(settings: settings(readOnly: true), page: model.session.page)
        XCTAssertTrue(watch.isEnabled)
        coordinator.pencilBlocked()
        XCTAssertEqual(told, 1)
        coordinator.update(settings: settings(), page: model.session.page)
        XCTAssertFalse(watch.isEnabled)
    }

    func testDrawingIsOffWithTheLassoTheEventToolAndReadOnly() {
        let model = bed.model(.day(d2))
        let (canvas, coordinator) = attached(model, settings())
        for (tool, readOnly, on) in [(CanvasTool.lasso, false, false), (.eventRect, false, false), (.eraser, false, true),
                                     (.ink(InkPresets.defaultMarker), true, false), (.ink(InkPresets.defaultMarker), false, true)] {
            coordinator.update(settings: settings(tool: tool, readOnly: readOnly), page: model.session.page)
            XCTAssertEqual(canvas.drawingGestureRecognizer.isEnabled, on, "\(tool) read only \(readOnly)")
        }
        XCTAssertTrue(canvas.tool is PKInkingTool)
        coordinator.update(settings: settings(tool: .eraser), page: model.session.page)
        XCTAssertTrue(canvas.tool is PKEraserTool, "the vector eraser, as on the paper")
    }

    /// K-4, RF-21: the canvas zooms to the card's scale; its drawing stays in lu, and a line at 500 lu shows at 500 × scale points.
    func testTheZoomIsTheCardsScaleAndTheDrawingStaysInLu() throws {
        var page = InkPage.empty(pageId: "dc-2027-03-02")
        page.add(CardMarginBed.stroke("s-1", cell: CardPageKey.dayNoteCell, x: 500, y: 100))
        try bed.store.save(page)
        for scale in [0.382, 0.72] as [CGFloat] {
            let model = bed.model(.day(d2))
            let (canvas, _) = attached(model, settings(scale: scale))
            XCTAssertEqual(canvas.zoomScale, scale, accuracy: 1e-6, "scale \(scale)")
            XCTAssertEqual(canvas.minimumZoomScale, scale, accuracy: 1e-6)
            XCTAssertEqual(canvas.maximumZoomScale, scale, accuracy: 1e-6, "no pinch")
            XCTAssertEqual(canvas.contentSize.width, 1000 * scale, accuracy: 1e-6)
            XCTAssertEqual(canvas.contentSize.height, 160, accuracy: 1e-6)
            let stroke = try XCTUnwrap(canvas.drawing.strokes.first)
            let first = try XCTUnwrap(stroke.path.first).location.applying(stroke.transform)
            XCTAssertEqual(first.x, 500, accuracy: 0.05, "lu in the drawing")
            XCTAssertEqual(first.x * canvas.zoomScale, 500 * scale, accuracy: 0.05, "lu × scale points on the screen")
        }
    }

    func testAChangeOfTheDrawingIsTakenAndPencilKitsUndoEmptied() throws {
        let model = bed.model(.day(d2))
        var notes: [MarginUndoNote] = []
        model.onUndoNote = { notes.append($0) }
        let (canvas, coordinator) = attached(model, settings())
        let outside = CardMarginBed.pen(at: CGPoint(x: 1200, y: 40), second: 1)
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [CardMarginBed.pen(at: CGPoint(x: 300, y: 80)), outside])
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(model.session.page.liveStrokeCount, 1, "the line outside the margin is dropped")
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "… and leaves the canvas")
        XCTAssertFalse(canvas.undoManager?.canUndo ?? false, "the history is the ledger's")
        XCTAssertEqual(notes, [.stepped("dc-2027-03-02")])
        XCTAssertTrue(model.session.isDirty)
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "↶ shows on the canvas")
        XCTAssertEqual(model.session.page.liveStrokeCount, 0)
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(notes.count, 1, "the drawing ↶ put there is not a new step")
    }

    func testAnUpdateFromOutsideIsShownOnTheNextTurn() async throws {
        let model = bed.model(.day(d2))
        let (canvas, coordinator) = attached(model, settings())
        var remote = InkPage.empty(pageId: "dc-2027-03-02")
        remote.add(CardMarginBed.stroke("from-iphone", cell: CardPageKey.dayNoteCell))
        XCTAssertTrue(model.session.applyRemote(remote))
        coordinator.update(settings: settings(), page: model.session.page)
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "never inside SwiftUI's update")
        for _ in 0..<10 { await Task.yield() }
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
    }

    func testTheCanvasLetGoIsNoLongerShownInto() {
        let model = bed.model(.day(d2))
        let (_, coordinator) = attached(model, settings())
        XCTAssertNotNil(model.showDrawing)
        coordinator.detach()
        XCTAssertNil(model.showDrawing)
        XCTAssertNil(coordinator.canvas)
    }

    /// The view as role D's card puts it: as wide as the card's content, as tall as the margin's height at that scale.
    func testTheViewIsAsTallAsTheMargin() {
        let model = bed.model(.day(d2))
        let view = CardMarginView(model: model, width: 720, compact: false, tool: .ink(InkPresets.defaultPen), allowFinger: false, readOnly: false)
        let host = UIHostingController(rootView: view)
        let size = host.sizeThatFits(in: CGSize(width: 720, height: 2000))
        XCTAssertEqual(size.width, 720, accuracy: 0.5)
        XCTAssertEqual(size.height, 210, accuracy: 0.5)
    }
}
