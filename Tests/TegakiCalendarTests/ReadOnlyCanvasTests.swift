import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: read only no handwriting comes onto a page, and none goes: PencilKit's ways into a canvas are shut (`PaperCanvasView`), and a change that
/// comes all the same is neither kept nor shown. On the four canvases of the app: one page, the joined pages, the all-day band, a card's margin.
/// PencilKit is stood in for by what it does to a canvas: its drawing is another one, and the delegate hears of it. Real fingers and clicks:
/// `PaperMenuUITests`.
@MainActor
final class ReadOnlyCanvasTests: XCTestCase {
    /// A canvas as the app attaches it, with two lines the person wrote on it.
    private struct Surface {
        let name: String
        let canvas: PaperCanvasView
        /// Where a line of the page may be (lu).
        let place: CGPoint
        let readOnly: (Bool) -> Void
        /// The lines of the page as the canvas's owner has it, and as it was handed on to be saved.
        let kept: () -> Int, saved: () -> Int
        let undoable: () -> Bool
        let leave: () -> Void
    }

    private var bed: SessionTestBed!
    private var time: TimeInterval = 1_000
    private var windows: [UIWindow] = []
    private let pen = CanvasTool.ink(InkPresets.defaultPen)
    private let nov9 = DayKey(year: 2026, month: 11, day: 9), nov16 = DayKey(year: 2026, month: 11, day: 16)

    override func setUp() async throws {
        bed = try SessionTestBed("ReadOnlyCanvasTests")
        time = 1_000
    }

    override func tearDown() async throws {
        windows.forEach { $0.isHidden = true }
        windows = []
        bed?.tearDown()
        bed = nil
    }

    // MARK: What comes all the same

    /// Read only: a line that comes, one that goes, all that go and one in the place of another change nothing: not the page, not what is saved, not ↶,
    /// and the canvas shows the two lines again. With a subscription (or the trial, the same to the canvas) every one of them is the person's.
    func testAChangeThatComesReadOnlyIsNeitherKeptNorShown() async throws {
        for surface in try await surfaces() {
            let lines = surface.canvas.drawing.strokes, more = line(at: surface.place, second: 9)
            var moved = lines[0], rubbed = lines[0]
            moved.transform = moved.transform.translatedBy(x: 40, y: 0)
            rubbed.mask = UIBezierPath(rect: CGRect(origin: surface.place, size: CGSize(width: 32, height: 40)))
            XCTAssertEqual([lines.count, surface.kept(), surface.saved()], [2, 2, 2], "\(surface.name): the two lines")
            surface.readOnly(true)
            time += 60
            for (what, strokes) in [("a line more", lines + [more]), ("a line less", [lines[1]]), ("none", []), ("one for another", [lines[0], more]),
                                    ("the same line twice", lines + [lines[0]]), ("one line twice, the other gone", [lines[0], lines[0]]),
                                    ("a line moved", [moved, lines[1]]), ("a part of a line gone", [rubbed, lines[1]])] {
                tell(surface.canvas, strokes)
                XCTAssertEqual([surface.kept(), surface.saved()], [2, 2], "\(surface.name), \(what): the page")
                XCTAssertEqual(ends(surface.canvas), ends(lines), "\(surface.name), \(what): the canvas shows it as it was")
                XCTAssertTrue(surface.undoable(), "\(surface.name), \(what): the person's own last step is still there")
            }
            surface.readOnly(false)
            tell(surface.canvas, surface.canvas.drawing.strokes + [more])
            XCTAssertEqual([surface.canvas.drawing.strokes.count, surface.kept(), surface.saved()], [3, 3, 3], "\(surface.name): subscribed again, it stays")
        }
    }

    /// PencilKit tells of a line after the pen has lifted. Written before the app became read only it is the person's, up to `InkStays.flight`; on a
    /// canvas that was read only from the start there is no such line.
    func testALineWrittenBeforeIsNotLost() async throws {
        for surface in try await surfaces() {
            surface.readOnly(true)
            time += InkStays.flight - 0.1
            tell(surface.canvas, surface.canvas.drawing.strokes + [line(at: surface.place, second: 9)])
            XCTAssertEqual([surface.canvas.drawing.strokes.count, surface.kept(), surface.saved()], [3, 3, 3], "\(surface.name): the pen's last line")
            surface.readOnly(true)
            time += 0.2
            tell(surface.canvas, surface.canvas.drawing.strokes + [line(at: surface.place, second: 10)])
            XCTAssertEqual([surface.canvas.drawing.strokes.count, surface.kept(), surface.saved()], [3, 3, 3], "\(surface.name): too late for one")
        }
        let opened = PaperCanvasView()
        opened.readOnly = true
        XCTAssertTrue(opened.refusesChange, "made read only")
        let used = PaperCanvasView()
        used.readOnly = false
        used.readOnly = true
        XCTAssertFalse(used.refusesChange, "made to be written on")
    }

    /// The canvas shows the page's lines again: the answer to that is no further change, should PencilKit tell of it.
    func testPuttingBackIsDoneOnce() {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: nov16, events: [], inkBottoms: [:], now: nov16.startOfDay()))
        let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
        _ = ledger.applyCanvasChange(PKDrawing(strokes: [line(at: CGPoint(x: 330, y: 400), second: 0), line(at: CGPoint(x: 330, y: 420), second: 1)]), allowRemovals: false)
        let canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        var shown = 0
        for expected in [1, 1, 1] {
            canvas.putBack(ledger) { canvas.drawing = $0; shown += 1; ledger.bind(to: canvas.drawing) }
            XCTAssertEqual(shown, expected)
            XCTAssertEqual(canvas.drawing.strokes.count, 2)
            XCTAssertTrue(canvas.drawing.strokes.allSatisfy { ledger.id(of: $0) != nil }, "the eraser and the lasso find them")
        }
        // PencilKit may round what it holds: near enough is the same line, and the ledger knows it as the canvas has it.
        canvas.drawing = PKDrawing(strokes: [line(at: CGPoint(x: 330.2, y: 400), second: 0), line(at: CGPoint(x: 330.2, y: 420), second: 1)])
        canvas.putBack(ledger) { _ in shown += 1 }
        XCTAssertEqual(shown, 1)
        XCTAssertTrue(canvas.drawing.strokes.allSatisfy { ledger.id(of: $0) != nil })
    }

    /// Another page opens and the canvas goes: what it holds and has not told of is not taken read only.
    func testWhatTheCanvasHoldsWhenItGoesIsNotTaken() async throws {
        for surface in try await surfaces() {
            surface.readOnly(true)
            time += 60
            let delegate = surface.canvas.delegate
            surface.canvas.delegate = nil
            surface.canvas.drawing = PKDrawing(strokes: surface.canvas.drawing.strokes + [line(at: surface.place, second: 9)])
            surface.canvas.delegate = delegate
            surface.leave()
            XCTAssertEqual(surface.saved(), 2, surface.name)
        }
    }

    // MARK: The ways in

    /// A touch, a click and a drop go where `hitTest` says: read only to the canvas, never to a view of PencilKit's. The scroll bar stays a pointer's.
    func testATouchFindsNothingOfPencilKits() throws {
        final class StandInIndicator: UIView {}
        let canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        show(canvas)
        canvas.contentSize = CGSize(width: 400, height: 2_000)
        let bar = StandInIndicator(frame: CGRect(x: 380, y: 0, width: 20, height: 100)), knob = UIView(frame: CGRect(x: 5, y: 0, width: 10, height: 100))
        bar.addSubview(knob)
        canvas.addSubview(bar)
        let middle = CGPoint(x: 200, y: 200)
        XCTAssertFalse(try XCTUnwrap(canvas.hitTest(middle, with: nil)) === canvas, "PencilKit's own view takes the touch: else this test sees nothing")
        canvas.readOnly = true
        XCTAssertTrue(canvas.hitTest(middle, with: nil) === canvas)
        XCTAssertTrue(canvas.hitTest(CGPoint(x: 390, y: 50), with: nil) === knob, "the scroll bar")
        XCTAssertNil(canvas.hitTest(CGPoint(x: -5, y: 50), with: nil), "beside the canvas")
        canvas.readOnly = false
        XCTAssertFalse(canvas.hitTest(middle, with: nil) === canvas)
    }

    /// Strokes on the clipboard: ⌘V and a menu ask the canvas whether it pastes, and then paste. Not read only; with a subscription as PencilKit's own
    /// canvas does. The general clipboard, because PencilKit reads no other; the app put the strokes there itself, so nobody is asked.
    func testTheCanvasPastesOnlyWhereThePageCanBeWritten() async throws {
        let paste = #selector(UIResponderStandardEditActions.paste(_:))
        UIPasteboard.general.setItems([[PKAppleDrawingTypeIdentifier as String: PKDrawing(strokes: [line(at: CGPoint(x: 100, y: 100), second: 0)]).dataRepresentation()]])
        defer { UIPasteboard.general.items = [] }
        let canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400)), plain = PKCanvasView(frame: canvas.frame)
        show(plain)
        show(canvas)
        XCTAssertTrue(plain.canPerformAction(paste, withSender: nil), "PencilKit takes these strokes: else this test sees nothing")
        canvas.readOnly = true
        XCTAssertFalse(canvas.canPerformAction(paste, withSender: nil))
        XCTAssertFalse(canvas.target(forAction: paste, withSender: nil) as? UIView === canvas)
        canvas.paste(nil)
        for _ in 0..<20 { try await Task.sleep(for: .milliseconds(50)) }
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "nothing came")
        canvas.readOnly = false
        XCTAssertTrue(canvas.canPerformAction(paste, withSender: nil))
        canvas.paste(nil)
        for _ in 0..<100 where canvas.drawing.strokes.isEmpty { try await Task.sleep(for: .milliseconds(50)) }
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "the subscriber's paste")
    }

    /// Read only the canvas has no drop interaction, whenever PencilKit adds it, and has them again afterwards.
    func testNothingCanBeDroppedOnTheCanvas() {
        let canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        show(canvas)
        func drops() -> [ObjectIdentifier] { canvas.interactions.filter { $0 is UIDropInteraction }.map { ObjectIdentifier($0) } }
        final class Host: NSObject, UIDropInteractionDelegate {}
        let own = drops(), host = Host(), later = UIDropInteraction(delegate: host), gone = UIDropInteraction(delegate: host), other = UIPencilInteraction()
        XCTAssertFalse(own.isEmpty, "PencilKit takes a drop by the canvas: else look where it does")
        canvas.readOnly = true
        XCTAssertEqual(drops(), [])
        for interaction in [later, gone, other] as [any UIInteraction] { canvas.addInteraction(interaction) }
        XCTAssertEqual(drops(), [], "one that is added now waits")
        XCTAssertTrue(canvas.interactions.contains { $0 === other }, "only a drop")
        canvas.removeInteraction(gone)
        canvas.readOnly = false
        XCTAssertEqual(Set(drops()), Set(own + [ObjectIdentifier(later)]))
    }

    /// A selection of PencilKit's lives in its view as the first responder (「すべてを選択」 and what ⌘V, ⌘X and ⌫ go to). Read only it is let go.
    func testASelectionIsLetGo() throws {
        let canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        show(canvas)
        func inside(_ view: UIView) -> [UIView] { view.subviews.flatMap { [$0] + inside($0) } }
        let theirs = try XCTUnwrap(inside(canvas).first { $0.canBecomeFirstResponder }, "PencilKit's view that is the first responder: else look which")
        XCTAssertTrue(theirs.becomeFirstResponder())
        canvas.readOnly = true
        XCTAssertFalse(theirs.isFirstResponder)
    }

    /// Every canvas the app itself makes is one that can be shut, and is told: opened read only, then subscribed, then not.
    func testTheAppsCanvasesAreMadeForIt() async throws {
        let session = bed.session(.week, focus: nov16)
        let week = try XCTUnwrap(session.layout.pages.first as? WeekPageLayout)
        let model = CardMarginModel(session: CardMarginSession(target: .day(nov16), sync: bed.engine))
        for (name, make) in [
            ("one page", { AnyView(self.paper(week, nil, page: .constant(InkPage.empty(pageId: week.pageId)), readOnly: $0)) }),
            ("the joined pages", { AnyView(self.paper(week, session, page: .constant(InkPage(pageId: session.layout.pageId)), readOnly: $0)) }),
            ("a card's margin", { AnyView(CardMarginView(model: model, width: 380, compact: true, tool: self.pen, allowFinger: false, readOnly: $0)) }),
        ] as [(String, (Bool) -> AnyView)] {
            let host = UIHostingController(rootView: make(true))
            show(host)
            func canvas() throws -> PaperCanvasView {
                func all(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap(all) }
                host.view.layoutIfNeeded()
                return try XCTUnwrap(all(host.view).compactMap { $0 as? PKCanvasView }.first as? PaperCanvasView, name)
            }
            for _ in 0..<40 where (try? canvas()) == nil { try await Task.sleep(for: .milliseconds(25)) }
            XCTAssertTrue(try canvas().readOnly, "\(name): opened read only")
            for readOnly in [false, true] {
                host.rootView = make(readOnly)
                for _ in 0..<40 where try canvas().readOnly != readOnly { try await Task.sleep(for: .milliseconds(25)) }
                XCTAssertEqual(try canvas().readOnly, readOnly, name)
            }
        }
    }

    // MARK: The four canvases

    private func surfaces() async throws -> [Surface] {
        let all = [try onePage(), try await joined(), band(), margin()]
        for surface in all {
            surface.canvas.uptime = { [weak self] in self?.time ?? 0 }
            for k in 0..<2 { tell(surface.canvas, surface.canvas.drawing.strokes + [line(at: CGPoint(x: surface.place.x + 30, y: surface.place.y + 6 * CGFloat(k)), second: Double(k))]) }
        }
        return all
    }

    private func onePage() throws -> Surface {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: nov16, events: [], inkBottoms: [:], now: nov16.startOfDay()))
        final class Owner { var page: InkPage; init(_ page: InkPage) { self.page = page } }
        let owner = Owner(InkPage.empty(pageId: layout.pageId))
        func view(_ readOnly: Bool) -> InkCanvasView {
            InkCanvasView(layout: layout, paper: .day(DayPaperContent(layout: layout)), tool: pen, allowFinger: false,
                          page: Binding(get: { owner.page }, set: { owner.page = $0 }), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                          undoTrigger: 0, redoTrigger: 0, readOnly: readOnly)
        }
        let canvas = PaperCanvasView()
        let coordinator = attached(view(false), canvas)
        return Surface(name: "one page", canvas: canvas, place: CGPoint(x: 300, y: 400), readOnly: { coordinator.update(from: view($0)) },
                       kept: { coordinator.ledger.page.liveStrokeCount }, saved: { owner.page.liveStrokeCount }, undoable: { coordinator.ledger.canUndo },
                       leave: { coordinator.detach() })
    }

    private func joined() async throws -> Surface {
        let session = bed.session(.week, focus: nov16), bed = bed!
        await session.prefetch()
        let week = try XCTUnwrap(session.layout.pages.first { $0.pageId == "w-2026-11-16" } as? WeekPageLayout)
        let from = try XCTUnwrap(session.layout.cells[SpanName.prefixed(.grid, page: "w-2026-11-16")]).origin
        func view(_ readOnly: Bool) -> InkCanvasView { paper(week, session, page: .constant(InkPage(pageId: session.layout.pageId)), readOnly: readOnly) }
        let canvas = InkBandCanvasView()
        let coordinator = attached(view(false), canvas)
        return Surface(name: "the joined pages", canvas: canvas, place: CGPoint(x: from.x + 300, y: from.y + 400), readOnly: { coordinator.update(from: view($0)) },
                       kept: { coordinator.ledger.page.liveStrokeCount },
                       saved: { _ = session.saveAll(); return bed.store.load("w-2026-11-16").liveStrokeCount }, undoable: { coordinator.ledger.canUndo },
                       leave: { coordinator.detach() })
    }

    private func band() -> Surface {
        let session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3_600)) }, clock: { BandBed.now }), bed = bed!
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0), (band: BandBed.week(nov16), origin: PaperSpec.weekWidth)]))
        let model = BandInkModel(session: session, deviceId: "read-only", nowMs: { BandBed.nowMs }, uptime: { [weak self] in self?.time ?? 0 }, sleep: { _ in })
        let coordinator = AllDayInkCoordinator(model: model), container = BandInkContainer(), pen = pen
        func settings(_ readOnly: Bool) -> AllDayInkCoordinator.Settings {
            .init(offsetX: 0, zoom: 0.6, width: 840, contentHeight: 60, visibleHeight: 60, maxDepth: 400, tool: pen, allowFinger: false, readOnly: readOnly, doubleTap: true)
        }
        coordinator.attach(container, settings: settings(false))
        container.frame = CGRect(x: 0, y: 0, width: 840, height: 60)
        container.layoutIfNeeded()
        return Surface(name: "the all-day band", canvas: container.canvas, place: CGPoint(x: PaperSpec.weekWidth + 300, y: 20),
                       readOnly: { [container] in coordinator.update(settings($0)); _ = container }, kept: { model.liveIds.count },
                       saved: { _ = session.saveAll(); return bed.store.load("wa-2026-11-16").liveStrokeCount }, undoable: { model.canUndo },
                       leave: { coordinator.detach() })
    }

    private func margin() -> Surface {
        let session = CardMarginSession(target: .day(nov16), sync: bed.engine), pen = pen
        let model = CardMarginModel(session: session, deviceId: "read-only", nowMs: { BandBed.nowMs })
        let coordinator = CardMarginCoordinator(model: model), canvas = PaperCanvasView(frame: CGRect(x: 0, y: 0, width: 382, height: 160))
        func settings(_ readOnly: Bool) -> CardMarginCoordinator.Settings {
            .init(scale: 0.382, height: 160, maxHeightLu: 640 / 0.382, tool: pen, allowFinger: false, readOnly: readOnly)
        }
        coordinator.attach(canvas, settings: settings(false))
        return Surface(name: "a card's margin", canvas: canvas, place: CGPoint(x: 300, y: 60), readOnly: { coordinator.update(settings: settings($0), page: session.page) },
                       kept: { model.ledger.page.liveStrokeCount }, saved: { session.page.liveStrokeCount }, undoable: { model.canUndo },
                       leave: { coordinator.detach(); model.close() })
    }

    // MARK: Helpers

    private var containers: [InkCanvasContainerView] = []

    private func attached(_ view: InkCanvasView, _ canvas: PKCanvasView) -> InkCanvasView.Coordinator {
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: canvas)
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutIfNeeded()
        containers.append(container)
        return coordinator
    }

    private func paper(_ week: WeekPageLayout, _ span: SpanSession?, page: Binding<InkPage>, readOnly: Bool) -> InkCanvasView {
        InkCanvasView(layout: span?.layout ?? week, paper: .week(WeekPaperContent(layout: week)), tool: pen, allowFinger: false, page: page, initialScrollY: 0,
                      onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, readOnly: readOnly, span: span)
    }

    /// PencilKit's part: the canvas holds `strokes`, and its delegate hears of it.
    private func tell(_ canvas: PKCanvasView, _ strokes: [PKStroke]) {
        canvas.drawing = PKDrawing(strokes: strokes)
        canvas.delegate?.canvasViewDrawingDidChange?(canvas)
    }

    private func line(at point: CGPoint, second: TimeInterval) -> PKStroke { BandBed.pen(at: point, second: second) }

    private func ends(_ canvas: PKCanvasView) -> [String] { ends(canvas.drawing.strokes) }

    /// Where each line begins and ends (lu, to a tenth).
    private func ends(_ strokes: [PKStroke]) -> [String] {
        strokes.map { stroke in
            [stroke.path.first, stroke.path.last].compactMap { $0?.location.applying(stroke.transform) }.map { String(format: "%.1f %.1f", $0.x, $0.y) }.joined(separator: " > ")
                + (stroke.mask == nil ? "" : ", a part")
        }.sorted()
    }

    private func show(_ view: UIView) {
        let root = UIViewController()
        root.view.addSubview(view)
        show(root)
        view.layoutIfNeeded()
    }

    private func show(_ root: UIViewController) {
        let window = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first.map(UIWindow.init(windowScene:)) ?? UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = root
        window.makeKeyAndVisible()
        windows.append(window)
    }
}
