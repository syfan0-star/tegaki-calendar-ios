import Combine
import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.5 「カードの中の入力」, §3.10, §4 K-4, 0r-26; role M): the PencilKit of a card's margin — the ruled
// area at the bottom of the day card and the event card (role D's card views put `CardMarginView` there). A second (on the week
// and day pages a third) `PKCanvasView` on the screen, made when the card opens and let go when it closes (RP-7); only one
// surface is writable at a time (the card's curtain covers the paper and the band, role F).
//
// - The lines are kept in lu (K-4): the margin is always 1,000 lu wide with its origin at its top-left, and the card's width
//   in points (iPad 720, iPhone about 380) only sets the canvas's zoom (`CardPageKey.marginScale`). The canvas does not scroll
//   or pinch: the card's own scroll view (role F's `CardScrollView`) moves it.
// - 「指でも書く」 off: the Pencil writes and the finger reaches the card's scroll (`drawingPolicy` `.pencilOnly`). On: a finger
//   that starts in the margin writes (`.anyInput`); a second finger is role F's (`CardScrollView`, start4, which turns this
//   canvas's recognisers off and on once and drops the line being written).
// - The pen, the marker and the eraser work as on the paper; the lasso and the 予定 tool do nothing here (the drawing
//   recogniser is off with them, as on the paper). Read only (M5): no new line (`PaperCanvasView`), and the Pencil's touch is told
//   to the host.
// - No `UIPencilInteraction` of its own: the screen's one (the frozen `Ink/PencilInteraction.swift`) is on the common parent
//   and changes the one tool (§3.10, RP-11).
// - PencilKit's own undo manager is emptied after every change: the history is the ledger's, reached through the one order of
//   ↶ ↷ (`MarginUndoSurface`).

/// The margin as the card shows it: the ruled paper and the canvas, `width` points wide and as tall as its handwriting needs
/// (`CardMarginModel.height`).
struct CardMarginView: View {
    @ObservedObject var model: CardMarginModel
    /// The session's page (an update from iCloud redraws the margin).
    @ObservedObject var pageSession: OnePageSession
    /// The margin's width in points (the card's content width).
    var width: CGFloat
    /// The card's compact form (`CardSize.isCompact`): the day card's margin is 160 pt high then, else 210.
    var compact: Bool
    var tool: CanvasTool
    var allowFinger: Bool
    var readOnly: Bool

    init(model: CardMarginModel, width: CGFloat, compact: Bool, tool: CanvasTool, allowFinger: Bool, readOnly: Bool) {
        self.model = model
        pageSession = model.session.one
        self.width = width
        self.compact = compact
        self.tool = tool
        self.allowFinger = allowFinger
        self.readOnly = readOnly
    }

    var body: some View {
        let scale = CardPageKey.marginScale(cardWidth: width)
        let height = model.height(scale: scale, compact: compact)
        ZStack(alignment: .topLeading) {
            CardMarginRules(scale: scale)
            CardMarginCanvas(model: model, page: pageSession.page, scale: scale, height: height,
                             maxHeightLu: model.maxHeightLu(scale: scale, compact: compact),
                             tool: tool, allowFinger: allowFinger, readOnly: readOnly)
        }
        .frame(width: max(0, width), height: height)
    }
}

/// The margin's ruled paper: a face of the card with a faint rule every `CardMarginMetrics.ruleSpacing` lu (so the rules scale
/// with the lines); every second one where they would lie too close to write between.
struct CardMarginRules: View {
    var scale: CGFloat

    /// Rules closer than this (pt) are drawn every second one【仮】.
    static let closest: CGFloat = 28

    /// The rules of a margin `height` high (pt from its top): none that would leave less than half a line over the margin's foot.
    static func rules(height: CGFloat, scale: CGFloat) -> [CGFloat] {
        let base = CardMarginMetrics.ruleSpacing * scale
        guard base.isFinite, base >= 4, height.isFinite else { return [] }
        let step = base < closest ? base * 2 : base
        return Array(stride(from: step, to: max(step, height - step * 0.5), by: step))
    }

    var body: some View {
        Canvas { context, size in
            var rules = Path()
            for y in Self.rules(height: size.height, scale: scale) {
                rules.move(to: CGPoint(x: 0, y: y))
                rules.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(rules, with: .color(CardLook.rule), lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: CardLook.smallCorner, style: .continuous))
        .cardFace(corner: CardLook.smallCorner)
        .accessibilityHidden(true)
    }
}

/// The margin's canvas: tells when it was laid out (`CardMarginCoordinator.laidOut`).
final class MarginCanvasView: PaperCanvasView {
    var onLayout: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?()
    }
}

/// The margin's `PKCanvasView` (see the file's note).
struct CardMarginCanvas: UIViewRepresentable {
    let model: CardMarginModel
    /// The session's page: SwiftUI calls `updateUIView` when it changed, and the canvas then shows it (next turn).
    var page: InkPage
    /// Points per lu.
    var scale: CGFloat
    /// The margin's height (pt).
    var height: CGFloat
    /// The tallest the margin grows (lu): a new line centred lower is dropped.
    var maxHeightLu: CGFloat
    var tool: CanvasTool
    var allowFinger: Bool
    var readOnly: Bool

    func makeCoordinator() -> CardMarginCoordinator {
        CardMarginCoordinator(model: model)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = MarginCanvasView()
        context.coordinator.attach(canvas, settings: settings)
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        context.coordinator.update(settings: settings, page: page)
    }

    static func dismantleUIView(_ canvas: PKCanvasView, coordinator: CardMarginCoordinator) {
        coordinator.detach()
    }

    var settings: CardMarginCoordinator.Settings {
        CardMarginCoordinator.Settings(scale: scale, height: height, maxHeightLu: maxHeightLu, tool: tool,
                                       allowFinger: allowFinger, readOnly: readOnly)
    }
}

/// The margin canvas's coordinator: the canvas's settings, its zoom (the scale) and size, the drawing it shows, and what it
/// draws taken into the model.
@MainActor
final class CardMarginCoordinator: NSObject, PKCanvasViewDelegate {
    struct Settings: Equatable {
        var scale: CGFloat
        var height: CGFloat
        var maxHeightLu: CGFloat
        var tool: CanvasTool
        var allowFinger: Bool
        var readOnly: Bool
    }

    let model: CardMarginModel
    private(set) weak var canvas: PKCanvasView?
    private(set) var settings: Settings?
    /// The canvas's drawing is being set here: its change is not the person's.
    private var isApplying = false
    /// The view the canvas zooms (its own drawing view), chosen once (as the paper's canvas, `viewForZooming(in:)`).
    private var zoomingView: UIView?
    private var refreshScheduled = false
    /// The first redraw was asked for (`laidOut`).
    private var redrawn = false
    /// The lines just written, and those in view when the margin has its drawing or its size, are looked for on the screen; what PencilKit left
    /// unpainted is painted again (`InkStays`).
    private(set) lazy var inkStays = InkStays(InkStays.Host(
        name: "M", view: { [weak self] in self?.canvas }, ledger: { [weak self] in self?.model.ledger },
        isBusy: { [weak self] in self.map { $0.model.penDown || $0.isApplying } ?? true },
        show: { [weak self] rest, whole in self?.show(whole, first: rest) }))
    /// Read only: a Pencil's touch is told to the host (`CardMarginModel.onBlockedInput`), the paper's form
    /// (`InkCanvasView.blockedInputRecognizer`): Pencil only, it reports at the touch-down, takes nothing from any other
    /// recogniser, and is off while the margin can be written.
    private(set) lazy var blockedInputRecognizer: UILongPressGestureRecognizer = {
        let r = UILongPressGestureRecognizer(target: self, action: #selector(blockedInput(_:)))
        r.minimumPressDuration = 0
        r.allowableMovement = .greatestFiniteMagnitude
        r.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.pencil.rawValue)]
        r.cancelsTouchesInView = false
        r.delegate = self
        r.isEnabled = false
        return r
    }()

    init(model: CardMarginModel) {
        self.model = model
    }

    /// Sets the canvas up and shows the model's drawing.
    func attach(_ canvas: PKCanvasView, settings: Settings) {
        self.canvas = canvas
        canvas.delegate = self
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        // The paper is always light; never let PencilKit invert the ink (DESIGN.md §3.2).
        canvas.overrideUserInterfaceStyle = .light
        canvas.contentInsetAdjustmentBehavior = .never
        // The card's scroll view moves the margin; the canvas neither scrolls nor pinches.
        canvas.isScrollEnabled = false
        canvas.bounces = false
        canvas.bouncesZoom = false
        canvas.alwaysBounceVertical = false
        canvas.alwaysBounceHorizontal = false
        canvas.showsVerticalScrollIndicator = false
        canvas.showsHorizontalScrollIndicator = false
        canvas.maximumSupportedContentVersion = .version1
        canvas.addGestureRecognizer(blockedInputRecognizer)
        (canvas as? MarginCanvasView)?.onLayout = { [weak self] in self?.laidOut() }
        model.showDrawing = { [weak self] drawing in
            self?.show(drawing)
            self?.inkStays.windowShown()
        }
        model.onTaken = { [weak self] in self?.inkStays.arrived($0) }
        apply(settings, force: true)
        show(model.drawing())
        model.onCanvas?(canvas, true)
    }

    /// SwiftUI drew again: new settings are applied; a page changed from outside is shown on the next turn (never inside the
    /// view update: the model publishes its height).
    func update(settings: Settings, page: InkPage) {
        apply(settings, force: false)
        guard !refreshScheduled, InkCanvasView.PageSignature(page) != InkCanvasView.PageSignature(model.ledger.page) else { return }
        refreshScheduled = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.refreshScheduled = false
            self.model.refreshFromSession()
        }
    }

    /// The canvas is let go (the card closed): the model no longer shows into it.
    func detach() {
        inkStays.stop()
        (canvas as? MarginCanvasView)?.onLayout = nil
        model.showDrawing = nil
        model.onTaken = nil
        canvas?.delegate = nil
        if let canvas { model.onCanvas?(canvas, false) }
        canvas = nil
    }

    /// 0k-59 (docs/R1_5_1.md L74) on the margin: PencilKit leaves tiles of a drawing set before the canvas had its size undrawn for good (on an iPad all
    /// that was written right of 512 lu was missing each time a card opened), so the drawing goes on again one turn after the first layout, the empty one
    /// first, as on the paper and the band. Not under the pen: `InkStays` finds what is missing after it.
    private func laidOut() {
        guard !redrawn, let canvas, canvas.window != nil, canvas.bounds.width > 0, canvas.bounds.height > 0 else { return }
        redrawn = true
        Task { @MainActor [weak self] in
            guard let self, let canvas = self.canvas, !self.model.penDown else { return }
            self.show(canvas.drawing, first: PKDrawing())
            self.inkStays.windowShown()
        }
    }

    private func apply(_ new: Settings, force: Bool) {
        guard let canvas else { return }
        let old = settings
        settings = new
        if force || old?.allowFinger != new.allowFinger {
            canvas.drawingPolicy = new.allowFinger ? .anyInput : .pencilOnly
        }
        if force || old?.tool != new.tool {
            canvas.tool = new.tool.pkTool
        }
        (canvas as? PaperCanvasView)?.readOnly = new.readOnly
        let drawing = !new.tool.isOverlayTool && !new.readOnly
        if canvas.drawingGestureRecognizer.isEnabled != drawing {
            canvas.drawingGestureRecognizer.isEnabled = drawing
        }
        if blockedInputRecognizer.isEnabled != new.readOnly {
            blockedInputRecognizer.isEnabled = new.readOnly
        }
        if force || old?.scale != new.scale || old?.height != new.height {
            let scale = new.scale.isFinite && new.scale > 0 ? new.scale : 1
            canvas.minimumZoomScale = scale
            canvas.maximumZoomScale = scale
            if abs(canvas.zoomScale - scale) > 0.000_001 {
                canvas.zoomScale = scale
            }
            canvas.contentSize = CGSize(width: CardPageKey.marginWidth * scale, height: max(0, new.height))
            canvas.contentOffset = .zero
            // Also the first time (`attach`, whose drawing comes in the same step).
            inkStays.windowShown()
        }
    }

    /// Shows `drawing` (the model's) on the canvas, and binds the ledger to what the canvas holds. With `first` (the drawing without
    /// the lines that are not on the screen) in the same step: nothing looks at the canvas while it holds that one.
    func show(_ drawing: PKDrawing, first: PKDrawing? = nil) {
        guard let canvas else { return }
        isApplying = true
        if let first { canvas.drawing = first }
        canvas.drawing = drawing
        isApplying = false
        model.bind(canvas.drawing)
        canvas.undoManager?.removeAllActions()
    }

    // MARK: PKCanvasViewDelegate

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        guard !isApplying else { return }
        // Read only, a change that came all the same: the margin shows the page as it was.
        if let paper = canvasView as? PaperCanvasView, paper.refusesChange { return paper.putBack(model.ledger) { show($0) } }
        canvasView.undoManager?.removeAllActions()
        if let kept = model.screened(canvasView.drawing, maxHeightLu: settings?.maxHeightLu ?? CardMarginMetrics.cellHeight) {
            isApplying = true
            canvasView.drawing = kept
            isApplying = false
            canvasView.undoManager?.removeAllActions()
        }
        model.take(canvasView.drawing)
    }

    func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
        model.penTouched()
    }

    func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
        inkStays.lifted()
        model.penLifted()
    }

    @objc private func blockedInput(_ recognizer: UILongPressGestureRecognizer) {
        if recognizer.state == .began { pencilBlocked() }
    }

    /// The Pencil touched the read-only margin.
    func pencilBlocked() {
        guard settings?.readOnly == true else { return }
        model.onBlockedInput?()
    }

    // MARK: The zoom (the scale)

    /// `PKCanvasView` is a `UIScrollView`, which zooms the view its delegate gives: the canvas's own drawing view (the first
    /// subview whose class name starts with "PK", else the first that is not a scroll indicator), chosen once — the paper's
    /// canvas does the same (`InkCanvasView` F4, M4C_CONTRACT §2.5). The drawing's coordinates stay lu.
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        if let zoomingView { return zoomingView }
        let subviews = scrollView.subviews
        zoomingView = subviews.first { NSStringFromClass(type(of: $0)).hasPrefix("PK") }
            ?? subviews.first { !($0 is UIImageView) && !NSStringFromClass(type(of: $0)).contains("Indicator") }
        return zoomingView
    }

    /// UIScrollView sets the content size from the zooming view after a zoom: the margin's own size is put back.
    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        guard let settings, let canvas, scrollView === canvas else { return }
        let scale = settings.scale.isFinite && settings.scale > 0 ? settings.scale : 1
        let size = CGSize(width: CardPageKey.marginWidth * scale, height: max(0, settings.height))
        if canvas.contentSize != size { canvas.contentSize = size }
    }
}

extension CardMarginCoordinator: UIGestureRecognizerDelegate {
    /// The read-only report runs alongside everything (the card's scroll, the canvas's own).
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        gestureRecognizer === blockedInputRecognizer
    }
}
