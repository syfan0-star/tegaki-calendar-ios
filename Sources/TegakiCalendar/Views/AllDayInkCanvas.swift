import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.8 (docs/R1_8_CONTRACT.md §3.11, 0r-28, 0r-29, 0r-30; role B): the all-day band with handwriting. From the bottom: the columns of
// today's band (`AllDayBandView`, `.columns`), its bars (`.bars`: today's SwiftUI buttons), and the band's own `PKCanvasView`: the
// handwriting lies over the bars, as it lies over the events on the paper. The canvas's x and zoom are the paper's (`PaperViewport`,
// also while a pinch runs), y is the band's own: 0 lu is the band's top (K-4), and the band scrolls up and down inside itself past the
// 35 % cap.
//
// - The canvas is over the bars, so every touch is its own: a finger's (or a pointer's) tap on a bar goes on to the bar
//   (`BandBars`, `barTapRecognizer`), and held there it opens the bar's menu; the Pencil writes on a bar as beside it. VoiceOver
//   does not see the canvas: the bars below are read and pressed as today.
// - The canvas is new (0r-29: the frozen `InkCanvasView` is not used a second time); its ledger, its lasso (`InkOverlayView` with its
//   two recognisers) and its pictures (`InkSnapshot`) are the frozen ones. What it writes goes to `BandInkModel` in the turn it
//   happens, and from there to the band's session alone.
// - While a pen is on the band, and 0.3 s after, the canvas keeps its place and its drawing: what moved meanwhile (the paper's fling,
//   an update from iCloud, the row's height) comes when the pen has left (`BandInkModel.isBusy`).
// - The pen, the marker, the eraser and the lasso work here; the 予定 tool does nothing (0r-30: 1.11). A finger's tap on a column is
//   today's `onColumnTap`, a double tap on a week's column its day (`UITapGestureRecognizer`s that take fingers and pointers); the
//   dot 「指でも書く」 drew for the tap goes. The Pencil writes, so its taps are dots.
// - While the Pencil writes, and a moment after, a finger or the palm opens nothing (`BandPencil`): no card, no menu, no create sheet.

// MARK: - The heights

/// The band's heights with the writable row (pt), and how far it is scrolled inside itself: what the three layers share.
struct BandInkFrame: Equatable {
    /// Today's lanes, with the band's whole content height (the columns' tint goes down to it).
    var lanes: AllDayBandMetrics.Metrics
    var contentHeight: CGFloat
    var visibleHeight: CGFloat
    /// The writable row alone, below the bars.
    var row: CGFloat
    /// The band's own vertical scroll (pt).
    var scrollY: CGFloat = 0
    /// The deepest place of the band (lu) at this zoom: a new line centred below it is outside the band.
    var maxDepth: CGFloat

    var scrollsInside: Bool { contentHeight > visibleHeight }

    /// `BandInkLayout.metrics` at `laneZoom` (the zoom the heights are frozen at while a pinch runs) for the band's lines at `zoom`.
    /// The content reaches the lowest line whatever the zoom is (K-4: the lines are lu, so zoomed in they lie lower in points than
    /// the row's most): it never makes the band taller, it can only be scrolled to.
    ///
    /// `before` is the row as it was last drawn, `under` what stands between the band and the paper (the old handwriting's row),
    /// `headingPlay` by how much the heading above may get lower (`headingPlay(relief:joined:)`): see `settledRow`.
    init(kind: PageKind, laneCount: Int, zoom: CGFloat, laneZoom: CGFloat?, pageHeight: CGFloat, inkBottom: CGFloat?, before: CGFloat? = nil, under: CGFloat = 0,
         headingPlay: CGFloat = 0) {
        let z = zoom.isFinite && zoom > 0 ? zoom : 1
        var metrics = BandInkLayout.metrics(kind: kind, laneCount: laneCount, zoom: laneZoom ?? zoom, pageHeight: pageHeight, inkBottomLu: inkBottom)
        if let before, before > metrics.writable {
            let row = Self.settledRow(metrics, before: before, pageHeight: pageHeight, under: under, headingPlay: headingPlay) { ratio in
                BandInkLayout.metrics(kind: kind, laneCount: laneCount, zoom: (laneZoom ?? zoom) * ratio, pageHeight: pageHeight, inkBottomLu: inkBottom).writable
            }
            let content = metrics.bars.contentHeight + row, visible = Self.capped(content, pageHeight)
            metrics = BandInkLayout.Metrics(bars: metrics.bars, writable: row, contentHeight: content, visibleHeight: visible, scrollsInside: content > visible)
        }
        let reach = inkBottom.map { $0.isFinite ? $0 * z + BandInkLayout.growMarginPoints : 0 } ?? 0
        contentHeight = max(metrics.contentHeight, reach)
        visibleHeight = metrics.visibleHeight
        var lanes = metrics.bars
        lanes.contentHeight = contentHeight
        self.lanes = lanes
        row = metrics.writable
        maxDepth = max(contentHeight, metrics.bars.contentHeight + BandInkLayout.maxWritablePoints) / z
    }

    /// The row on its way down from `before`. A taller row leaves the paper less height, and at the overview the paper's zoom goes
    /// with it: the lines lie higher in points, so a line near the edge of a step would make the row low again, the paper larger,
    /// the row tall again, and so on without end (and what is written meanwhile is lost). So the row gets lower only as far as the
    /// lines also fit at the zoom the paper has with the lower row (`rowAt`: the row at so many times the zoom of now) and with the
    /// heading at its lowest: the larger zoom may make the heading lower too, and that much more is the paper's (0r-127).
    private static func settledRow(
        _ low: BandInkLayout.Metrics, before: CGFloat, pageHeight: CGFloat, under: CGFloat, headingPlay: CGFloat, rowAt: (CGFloat) -> CGFloat
    ) -> CGFloat {
        func paper(_ row: CGFloat) -> CGFloat { max(1, pageHeight - under - capped(low.bars.contentHeight + row, pageHeight)) }
        var row = low.writable
        while row < before {
            let need = rowAt((paper(row) + headingPlay) / paper(before) * 1.002) // and a hair, so that no rounding decides
            if need <= row { break }
            row = min(before, need)
        }
        return row
    }

    /// By how much (pt) the heading above the band may get lower as the zoom grows: nothing where it has one height at every zoom (0r-119:
    /// the joined pages and the relief). One page without the relief keeps 1.7's heading, whose day block wraps in a narrow column: 52 pt, or
    /// 59 to 89 in ja near a holiday.
    static func headingPlay(relief: Bool, joined: Bool) -> CGFloat { relief || joined ? 0 : 48 }

    /// The band's cap (as `BandInkLayout.metrics` has it).
    private static func capped(_ content: CGFloat, _ pageHeight: CGFloat) -> CGFloat {
        min(content, floor(AllDayBandMetrics.heightCap * (pageHeight.isFinite && pageHeight > 0 ? pageHeight : 0)))
    }

    func scrolled(_ y: CGFloat) -> BandInkFrame {
        var out = self
        out.scrollY = min(max(0, y.isFinite ? y : 0), max(0, contentHeight - visibleHeight))
        return out
    }
}

// MARK: - The band as the screen puts it

/// What the screen gives the band's canvas.
struct BandInkHost {
    var model: BandInkModel
    var tool: CanvasTool
    var allowFinger: Bool
    var readOnly: Bool
    /// The row 「以前この欄に書いた手書きがあります（戻す）」 (P-7); nil: none.
    var restore: BandRestoreRow?
    /// A pen or a writing finger touched the band.
    var onPenDown: () -> Void = {}
    /// The Pencil touched the band while read only.
    var onBlockedInput: () -> Void = {}
    var pencil = BandPencil()
    /// 1.9 (§3.2): a finger writes with a pen or a marker, so its taps wait for the next stroke, on a bar and on a day's column too.
    var tapWaits = false

    /// The band's height with this host (the band and the row), for the paper's area. An estimate: a band on its way to a lower row may
    /// stand one step taller (`BandInkFrame.settledRow`), which this does not know; the canvas takes what is left all the same.
    static func height(kind: PageKind, laneCount: Int, zoom: CGFloat, pageHeight: CGFloat, inkBottom: CGFloat?, restore: Bool) -> CGFloat {
        BandInkFrame(kind: kind, laneCount: laneCount, zoom: zoom, laneZoom: nil, pageHeight: pageHeight, inkBottom: inkBottom).visibleHeight
            + (restore ? BandRestoreRow.height : 0)
    }
}

/// The Pencil anywhere in the window (`PencilRecency`), for the band's taps and menus.
struct BandPencil {
    /// It writes, or lifted less than so many seconds ago.
    var writes: (TimeInterval) -> Bool = { _ in false }
    /// The finger that just tapped was the writing hand's (`PencilRecency.tapIsTheWritingHands`).
    var handTapped: () -> Bool = { false }
    /// The same of a double tap (`PencilRecency.doubleTapIsTheWritingHands`).
    var handDoubleTapped: () -> Bool = { false }
    /// The finger that just tapped writes one of two strokes in a row (`PencilRecency.tapIsOneOfTwoStrokes`).
    var twoStrokes: () -> Bool = { false }
    /// 1.9: it tapped twice in one place (`PencilRecency.tappedAgain`): where a double tap goes nowhere those are one tap.
    var tappedAgain: () -> Bool = { false }
    /// 1.9: runs its block when no stroke follows the tap (`PencilRecency.whenNoStrokeFollows`).
    var whenNoStrokeFollows: (@escaping () -> Void) -> Void = { $0() }
    /// How long ago (s) that tap came down, of two in one place the first (`PencilRecency.tapsBegan`).
    var tapped: () -> TimeInterval = { 0 }
    /// 1.9: the marks that the tap told now at a point (lu) of a canvas may have left there, of one tap or two (`PencilRecency.marks`); nil: not
    /// known.
    var marks: (CGPoint, CGFloat, Int) -> [TouchMark]? = { _, _, _ in nil }
}

extension AllDayBandView {
    /// This band, written on (`host`); without a host this band as it is.
    @ViewBuilder
    func bandInk(_ host: BandInkHost?) -> some View {
        if let host {
            // The lasso's menu and the old handwriting's question may lie over the paper below the band.
            AllDayInkBand(view: self, host: host).zIndex(1)
        } else {
            self
        }
    }

    /// One layer of this band with the writable row's heights.
    fileprivate func layered(_ part: BandLayer, _ frame: BandInkFrame) -> AllDayBandView {
        var copy = self
        copy.layer = part
        copy.ink = frame
        return copy
    }
}

/// The bars under the canvas, for the touches that are theirs.
struct BandBars {
    struct Place: Equatable {
        var eventId: String
        /// Where the bar shows (pt from the canvas's corner).
        var rect: CGRect
    }

    /// The bar at a point (pt from the canvas's corner).
    var at: (CGPoint) -> Place? = { _ in nil }
    /// The bar's tap (`AllDayBandView.onBarTap`).
    var open: (String) -> Void = { _ in }
    /// The bar's menu (`AllDayBandView.barMenu`); nil or empty: none.
    var menu: (String) -> UIMenu? = { _ in nil }
}

/// The three layers and what lies over them (the lasso's menu, the row of the old handwriting).
struct AllDayInkBand: View {
    let view: AllDayBandView
    let host: BandInkHost
    @ObservedObject private var model: BandInkModel
    @State private var scrollY: CGFloat = 0
    @State private var row = RowMemory()
    @State private var menuSize = CGSize(width: 200, height: 44)

    /// The writable row as it was last drawn (`BandInkFrame`'s `before`): a box, set while SwiftUI draws.
    private final class RowMemory {
        var height: CGFloat?
    }

    init(view: AllDayBandView, host: BandInkHost) {
        self.view = view
        self.host = host
        model = host.model
    }

    private var width: CGFloat { view.viewport.width.isFinite ? max(0, view.viewport.width) : 0 }

    var body: some View {
        let frame = currentFrame()
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                view.layered(.columns, frame)
                view.layered(.bars, frame)
                AllDayInkCanvas(model: model, settings: settings(frame), bars: bars(frame), onScroll: { scrollY = $0 }, onColumnTap: view.onColumnTap,
                                onColumnDoubleTap: view.onColumnDoubleTap, onPenDown: host.onPenDown, onBlockedInput: host.onBlockedInput,
                                pencil: host.pencil)
                    .frame(width: width, height: frame.visibleHeight)
                    .accessibilityHidden(ScreenshotMode.current?.probe != true)
            }
            .frame(width: width, height: frame.visibleHeight, alignment: .topLeading)
            .overlay(alignment: .topLeading) { selectionMenu(frame) }
            if let restore = host.restore {
                placed(restore).frame(width: width, height: BandRestoreRow.height)
            }
        }
    }

    /// The row of the old handwriting on this band's ground.
    private func placed(_ restore: BandRestoreRow) -> BandRestoreRow {
        var row = restore
        row.ground = BandRestoreGround(relief: view.relief != nil, paperWidth: view.paperWidth, viewport: view.viewport)
        return row
    }

    private func currentFrame() -> BandInkFrame {
        let frame = view.inkFrame(inkBottom: model.inkBottom, before: row.height, under: host.restore == nil ? 0 : BandRestoreRow.height)
        row.height = frame.row
        return frame.scrolled(scrollY)
    }

    /// The bars as this frame draws them.
    private func bars(_ frame: BandInkFrame) -> BandBars {
        BandBars(
            at: { point in
                view.bar(at: CGPoint(x: point.x, y: point.y + frame.scrollY), frame.lanes).map {
                    BandBars.Place(eventId: $0.eventId, rect: $0.rect.offsetBy(dx: 0, dy: -frame.scrollY))
                }
            },
            open: view.onBarTap, menu: { view.uiMenu(of: $0) })
    }

    private func settings(_ frame: BandInkFrame) -> AllDayInkCoordinator.Settings {
        AllDayInkCoordinator.Settings(offsetX: view.viewport.offsetX, zoom: view.viewport.zoom, width: width, contentHeight: frame.contentHeight,
                                      visibleHeight: frame.visibleHeight, maxDepth: frame.maxDepth, tool: host.tool, allowFinger: host.allowFinger,
                                      readOnly: host.readOnly, doubleTap: view.band.kind == .week, tapWaits: host.tapWaits)
    }

    /// 「削除」「選択解除」 under the lasso's lines (over them when they are at the screen's edge; the paper's menu has 「予定にする」 too,
    /// which the band has not, 0r-30).
    @ViewBuilder
    private func selectionMenu(_ frame: BandInkFrame) -> some View {
        if let selection = model.selection, host.tool == .lasso, !host.readOnly {
            let z = view.viewport.zoom
            let box = CGRect(x: view.viewport.x(ofPaper: selection.bounds.minX), y: selection.bounds.minY * z - frame.scrollY,
                             width: selection.bounds.width * z, height: selection.bounds.height * z)
            BandSelectionMenu(onDelete: { model.deleteSelection() }, onDeselect: { model.clearSelection() })
                .fixedSize()
                .background(GeometryReader { measured in
                    Color.clear
                        .onAppear { menuSize = measured.size }
                        .onChange(of: measured.size) { menuSize = measured.size }
                })
                .offset(x: min(max(8, box.midX - menuSize.width / 2), max(8, width - menuSize.width - 8)), y: max(0, box.maxY) + 12)
        }
    }
}

/// The lasso's menu on the band.
struct BandSelectionMenu: View {
    var onDelete: () -> Void
    var onDeselect: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(role: .destructive, action: onDelete) {
                Label(L.text("selection.delete"), systemImage: "trash").padding(.horizontal, 12).frame(minHeight: 44)
            }
            Divider().frame(height: 24)
            Button(action: onDeselect) {
                Text(L.text("selection.deselect")).padding(.horizontal, 12).frame(minHeight: 44)
            }
        }
        .font(.subheadline)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
    }
}

// MARK: - The canvas

/// The band's `PKCanvasView` (see the file's note).
struct AllDayInkCanvas: UIViewRepresentable {
    let model: BandInkModel
    var settings: AllDayInkCoordinator.Settings
    var bars = BandBars()
    var onScroll: (CGFloat) -> Void
    var onColumnTap: (DayKey) -> Void
    var onColumnDoubleTap: (DayKey) -> Void
    var onPenDown: () -> Void
    var onBlockedInput: () -> Void
    var pencil = BandPencil()

    func makeCoordinator() -> AllDayInkCoordinator {
        AllDayInkCoordinator(model: model)
    }

    func makeUIView(context: Context) -> BandInkContainer {
        let container = BandInkContainer()
        take(context.coordinator)
        context.coordinator.attach(container, settings: settings)
        return container
    }

    func updateUIView(_ container: BandInkContainer, context: Context) {
        take(context.coordinator)
        context.coordinator.update(settings)
    }

    static func dismantleUIView(_ container: BandInkContainer, coordinator: AllDayInkCoordinator) {
        coordinator.detach()
    }

    private func take(_ coordinator: AllDayInkCoordinator) {
        coordinator.bars = bars
        coordinator.onScroll = onScroll
        coordinator.onColumnTap = onColumnTap
        coordinator.onColumnDoubleTap = onColumnDoubleTap
        coordinator.onPenDown = onPenDown
        coordinator.onBlockedInput = onBlockedInput
        coordinator.pencil = pencil
    }
}

/// The canvas and, over it, the lasso's view (it takes no touch: the two recognisers on this view bring them).
@MainActor
final class BandInkContainer: UIView {
    let canvas = PaperCanvasView()
    let overlay = InkOverlayView()
    var onLayout: (() -> Void)?
    /// The UI tests' probe (`--screenshot-probe`): read when it is asked for.
    var probe: (() -> String)?

    init() {
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        clipsToBounds = true
        addSubview(canvas)
        addSubview(overlay)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if canvas.frame != bounds { canvas.frame = bounds }
        if overlay.frame != bounds { overlay.frame = bounds }
        onLayout?()
    }

    override var accessibilityValue: String? {
        get { probe?() ?? super.accessibilityValue }
        set { super.accessibilityValue = newValue }
    }

    /// 1.9: the bar a finger at `point` (window pt) touches, and where it shows on the window; nil under a card, a sheet, or beside the bars.
    static func bar(at point: CGPoint, in window: UIWindow) -> BandBars.Place? {
        var view = window.hitTest(point, with: nil)
        while let here = view {
            if let band = here as? BandInkContainer {
                guard let bar = (band.canvas.delegate as? AllDayInkCoordinator)?.bars.at(band.convert(point, from: nil)) else { return nil }
                return BandBars.Place(eventId: bar.eventId, rect: band.convert(bar.rect.intersection(band.bounds), to: nil))
            }
            view = here.superview
        }
        return nil
    }
}

/// A finger's tap on the band. UIKit lets a tap's finger go 45 pt (`allowableMovement`), so where a finger writes (「指でも書く」) every
/// short stroke of a letter would be a tap too, and a tap on a column opens the create sheet. There a finger that went `reach` from
/// where it came down has written: no tap. A double tap with the pen or the marker does not fail for it, it is not told
/// (`StrokePairTapRecognizer`): failing at the long second stroke of 「う」, it let the tap of the short first one open that sheet.
@MainActor
final class BandTapRecognizer: StrokePairTapRecognizer {
    /// How far (pt) a tap's finger may go; nil: UIKit's own rule (no finger writes here).
    var reach: CGFloat?
    /// A finger writes here with a pen or a marker (`reach` is the eraser's and the lasso's too).
    var writes = false
    override var fingerWrites: Bool { writes }
    /// 1.9: no page for a double tap here (a day's column, a bar).
    var isOnlyAWait = false
    override var onlyWaits: Bool { isOnlyAWait }
    private var start: CGPoint?

    /// The finger came down at `point` (window pt; of a double tap each one).
    func began(at point: CGPoint) { start = point }

    /// The finger at `point` (window pt) is too far from where it came down for a tap.
    func hasWritten(at point: CGPoint) -> Bool {
        guard let reach, let start else { return false }
        return hypot(point.x - start.x, point.y - start.y) >= reach
    }

    /// The finger at `point` ends this tap.
    func fails(at point: CGPoint) -> Bool {
        hasWritten(at: point) && (numberOfTapsRequired == 1 || !writes)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        if let touch = touches.first { began(at: touch.location(in: nil)) }
        super.touchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        failIfWritten(touches)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        failIfWritten(touches)
        guard state != .failed else { return }
        super.touchesEnded(touches, with: event)
    }

    private func failIfWritten(_ touches: Set<UITouch>) {
        guard state == .possible, touches.contains(where: { fails(at: $0.location(in: nil)) }) else { return }
        state = .failed
    }

    override func reset() {
        super.reset()
        start = nil
    }
}

/// The band's canvas: its place on the paper, its drawing (the model's), what the person writes, the lasso and the finger's taps.
@MainActor
final class AllDayInkCoordinator: NSObject, PKCanvasViewDelegate, UIGestureRecognizerDelegate, UIContextMenuInteractionDelegate, InkOverlayViewDelegate {
    struct Settings: Equatable {
        /// The paper's x (pt; negative while the paper is centred) and its zoom.
        var offsetX: CGFloat
        var zoom: CGFloat
        var width: CGFloat
        var contentHeight: CGFloat
        var visibleHeight: CGFloat
        var maxDepth: CGFloat
        var tool: CanvasTool
        var allowFinger: Bool
        var readOnly: Bool
        /// A double tap goes to the column's day (a week's band).
        var doubleTap: Bool
        /// A finger's tap waits for the next stroke (`BandInkHost.tapWaits`).
        var tapWaits = false
    }

    /// The invisible element of the UI tests (`--screenshot-probe`): `ink=<live lines>;pk=<the canvas's>;pages=<n>;…`.
    static let probeIdentifier = "band.probe"

    let model: BandInkModel
    var bars = BandBars()
    var onScroll: (CGFloat) -> Void = { _ in }
    var onColumnTap: (DayKey) -> Void = { _ in }
    var onColumnDoubleTap: (DayKey) -> Void = { _ in }
    var onPenDown: () -> Void = {}
    var onBlockedInput: () -> Void = {}
    var pencil = BandPencil()

    private weak var container: BandInkContainer?
    private var canvas: PaperCanvasView? { container?.canvas }
    private(set) var settings: Settings?
    /// The canvas's drawing is being set here: its change is not the person's.
    private var isApplying = false
    /// The canvas is being placed here: its scroll is not the person's.
    private var isPlacing = false
    /// The place waits for the pen to leave.
    private var placeWaits = false
    private var placed = false
    private var redrawn = false
    private var zoomingView: UIView?

    private(set) lazy var tapRecognizer = fingerTap(1, #selector(tapped(_:)))
    private(set) lazy var doubleTapRecognizer = fingerTap(2, #selector(doubleTapped(_:)))
    /// A finger's or a pointer's tap on a bar: at once, unless a finger writes (`barPairRecognizer`).
    private(set) lazy var barTapRecognizer = fingerTap(1, #selector(barTapped(_:)))
    /// 1.9 (§3.2): two touches of a writing finger on a bar. It opens nothing: the bar's tap waits for it, so the short first stroke of a
    /// letter on a bar opens no card before the next one comes.
    private(set) lazy var barPairRecognizer = fingerTap(2, #selector(barTapped(_:)))
    /// Whose touch was the last on the band (a Pencil held on a bar writes, it opens no menu).
    let touches = InkTouchObserver(target: nil, action: nil)
    private(set) var lastTouch: UITouch.TouchType?
    private lazy var fingerRecognizer: InkFingerGestureRecognizer = {
        let r = InkFingerGestureRecognizer()
        r.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        r.delegate = self
        r.cancelsTouchesInView = false
        return r
    }()
    private lazy var pencilRecognizer: InkPencilGestureRecognizer = {
        let r = InkPencilGestureRecognizer(target: nil, action: nil)
        r.delegate = self
        return r
    }()
    private lazy var blockedRecognizer: UILongPressGestureRecognizer = {
        let r = UILongPressGestureRecognizer(target: self, action: #selector(blocked(_:)))
        r.minimumPressDuration = 0
        r.allowableMovement = .greatestFiniteMagnitude
        r.allowedTouchTypes = [NSNumber(value: UITouch.TouchType.pencil.rawValue)]
        r.cancelsTouchesInView = false
        r.delegate = self
        return r
    }()

    /// 1.7's wide erase, on the band: where the eraser's touches go, for the ledger's guard (as `InkCanvasView`'s on the joined pages).
    let eraserWay = EraserWayRecorder(target: nil, action: nil)

    /// The lines just written, and those in view once the band is at rest, are looked for on the screen; what PencilKit left unpainted is painted
    /// again (`InkStays`), never under the pen, a settle wait, a lasso move or an event hold.
    private(set) lazy var inkStays = InkStays(InkStays.Host(
        name: "B", view: { [weak self] in self?.canvas }, ledger: { [weak self] in self?.model.ledger },
        isBusy: { [weak self] in self.map { $0.model.isBusy || $0.isApplying || $0.model.holdsEvent() } ?? true },
        show: { [weak self] rest, whole in self?.show(whole, first: rest) }))

    init(model: BandInkModel) {
        self.model = model
    }

    private func fingerTap(_ taps: Int, _ action: Selector) -> BandTapRecognizer {
        let r = BandTapRecognizer(target: self, action: action)
        r.numberOfTapsRequired = taps
        r.allowedTouchTypes = [UITouch.TouchType.direct, .indirectPointer].map { NSNumber(value: $0.rawValue) }
        r.delegate = self
        return r
    }

    // MARK: Attaching

    func attach(_ container: BandInkContainer, settings: Settings) {
        self.container = container
        let canvas = container.canvas
        canvas.delegate = self
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        // The paper is always light; never let PencilKit invert the ink (DESIGN.md §3.2).
        canvas.overrideUserInterfaceStyle = .light
        canvas.contentInsetAdjustmentBehavior = .never
        canvas.bounces = false
        canvas.bouncesZoom = false
        // A tap on the status bar stays the paper's (UIKit asks no one when two scroll views would answer).
        canvas.scrollsToTop = false
        canvas.showsHorizontalScrollIndicator = false
        // The columns and their title lie under this scroll view: the system's soft edge would blur them.
        if #available(iOS 26.0, *) {
            for edge in [canvas.topEdgeEffect, canvas.bottomEdgeEffect, canvas.leftEdgeEffect, canvas.rightEdgeEffect] { edge.isHidden = true }
        }
        canvas.isDirectionalLockEnabled = true
        canvas.maximumSupportedContentVersion = .version1
        // The paper's pinch sets the zoom; none begins here.
        canvas.pinchGestureRecognizer?.isEnabled = false
        canvas.addGestureRecognizer(tapRecognizer)
        canvas.addGestureRecognizer(doubleTapRecognizer)
        canvas.addGestureRecognizer(barTapRecognizer)
        canvas.addGestureRecognizer(barPairRecognizer)
        canvas.addGestureRecognizer(blockedRecognizer)
        tapRecognizer.require(toFail: doubleTapRecognizer)
        barTapRecognizer.require(toFail: barPairRecognizer)
        fingerRecognizer.overlay = container.overlay
        pencilRecognizer.overlay = container.overlay
        container.addGestureRecognizer(fingerRecognizer)
        container.addGestureRecognizer(pencilRecognizer)
        touches.delegate = self
        touches.onChange = { [weak self] in if case .down(let type) = $0 { self?.lastTouch = type } }
        container.addGestureRecognizer(touches)
        eraserWay.canvas = canvas
        eraserWay.erases = { [weak self] type in
            guard let settings = self?.settings else { return false }
            return settings.tool.isEraser && !settings.readOnly && (type == .pencil || type == .indirectPointer || settings.allowFinger)
        }
        container.addGestureRecognizer(eraserWay)
        container.addInteraction(UIContextMenuInteraction(delegate: self))
        canvas.panGestureRecognizer.require(toFail: fingerRecognizer)
        tapRecognizer.require(toFail: fingerRecognizer)
        container.overlay.delegate = self
        container.overlay.scrollView = canvas
        container.onLayout = { [weak self] in self?.laidOut() }

        model.canvasCame(owner: self)
        model.showDrawing = { [weak self] in
            self?.show($0)
            // Made from the ledger: nothing a lifted touch erased is still to come (the first redraw is the canvas's own drawing).
            self?.eraserWay.forgetLifted()
            self?.inkStays.windowShown()
        }
        model.heldDrawing = { [weak self] in self?.canvas.flatMap { $0.refusesChange ? nil : $0.drawing } }
        model.onRest = { [weak self] in self?.rested() }
        model.onTaken = { [weak self] in
            // A line written since is never judged by an older way.
            if !$0.isEmpty { self?.eraserWay.forgetLifted() }
            self?.inkStays.arrived($0)
        }
        model.eraserWays = { [weak self] in self?.eraserWay.ways ?? [] }
        model.onSelection = { [weak self] in self?.container?.overlay.selectionBBox = $0 }
        show(model.drawing())
        apply(settings)

        if ScreenshotMode.current?.probe == true {
            container.isAccessibilityElement = true
            container.accessibilityIdentifier = Self.probeIdentifier
            container.accessibilityLabel = "band"
            container.probe = { [weak self] in self?.probeValue() ?? "detached" }
        }
    }

    /// The canvas goes: what it holds is the model's before it does.
    func detach() {
        container?.overlay.cancelGesture()
        inkStays.stop()
        model.canvasGone(owner: self)
        eraserWay.erases = { _ in false }
        eraserWay.forgetLifted()
        canvas?.delegate = nil
        container?.onLayout = nil
        container?.overlay.delegate = nil
        container = nil
    }

    func update(_ new: Settings) {
        guard new != settings else { return }
        apply(new)
    }

    private func apply(_ new: Settings) {
        guard let container else { return }
        let old = settings
        settings = new
        let canvas = container.canvas
        model.maxDepth = new.maxDepth
        if old?.allowFinger != new.allowFinger { canvas.drawingPolicy = new.allowFinger ? .anyInput : .pencilOnly }
        if old?.tool != new.tool {
            canvas.tool = new.tool.pkTool
            model.toolChanged(new.tool)
            // The 予定 tool does nothing here (0r-30): the lasso alone is the overlay's.
            container.overlay.tool = new.tool == .lasso ? .lasso : .ink(InkPresets.defaultPen)
            if new.tool != .lasso { model.clearSelection() }
        }
        let lasso = new.tool == .lasso && !new.readOnly
        let writes = !new.tool.isOverlayTool && !new.readOnly
        canvas.readOnly = new.readOnly
        if canvas.drawingGestureRecognizer.isEnabled != writes { canvas.drawingGestureRecognizer.isEnabled = writes }
        container.overlay.allowFinger = new.allowFinger
        container.overlay.isUserInteractionEnabled = lasso
        fingerRecognizer.isEnabled = lasso && new.allowFinger
        pencilRecognizer.isEnabled = lasso
        blockedRecognizer.isEnabled = new.readOnly
        doubleTapRecognizer.isEnabled = (new.doubleTap || new.tapWaits) && !new.tool.isOverlayTool
        doubleTapRecognizer.isOnlyAWait = !new.doubleTap
        barPairRecognizer.isEnabled = new.tapWaits
        barPairRecognizer.isOnlyAWait = true
        // Where a finger writes, erases or draws the lasso, its tap hardly moves (`PencilRecencyBook`).
        let reach = new.allowFinger && !new.readOnly ? PencilRecencyBook.tapSlop : nil
        tapRecognizer.reach = reach
        doubleTapRecognizer.reach = reach
        barTapRecognizer.reach = reach
        barPairRecognizer.reach = reach
        doubleTapRecognizer.writes = reach != nil && writes && !new.tool.isEraser
        barPairRecognizer.writes = doubleTapRecognizer.writes
        // The lasso's loop must not scroll the band under it.
        let pencil = NSNumber(value: UITouch.TouchType.pencil.rawValue)
        if lasso { canvas.panGestureRecognizer.allowedTouchTypes.removeAll { $0 == pencil } }
        place()
    }

    // MARK: The place on the paper

    private func laidOut() {
        guard !placed, let container, container.bounds.width > 0, container.bounds.height > 0 else { return }
        placed = true
        place()
        scheduleRedraw()
    }

    /// The canvas at the paper's x and zoom, as tall inside as the band's content; the band's own y stays, inside the content. Not
    /// under a pen: when it has left (`rested`).
    private func place() {
        guard let canvas, let settings else { return }
        guard !model.isBusy else {
            placeWaits = true
            return
        }
        placeWaits = false
        let zoom = settings.zoom.isFinite && settings.zoom > 0 ? settings.zoom : 1
        let offsetX = settings.offsetX.isFinite ? settings.offsetX : 0
        isPlacing = true
        canvas.minimumZoomScale = min(zoom, canvas.minimumZoomScale)
        canvas.maximumZoomScale = zoom
        canvas.minimumZoomScale = zoom
        let before = (canvas.zoomScale, canvas.contentSize, canvas.contentOffset)
        if abs(canvas.zoomScale - zoom) > 0.000_001 { canvas.zoomScale = zoom }
        let size = CGSize(width: model.paper.size.width * zoom, height: max(settings.contentHeight, settings.visibleHeight))
        if canvas.contentSize != size { canvas.contentSize = size }
        // Outside the paper (a centred page) and past its right edge the offset is held by the insets.
        let insets = UIEdgeInsets(top: 0, left: max(0, -offsetX), bottom: 0, right: max(0, offsetX + settings.width - size.width))
        if canvas.contentInset != insets { canvas.contentInset = insets }
        let scrolls = settings.contentHeight > settings.visibleHeight + 0.5
        if canvas.isScrollEnabled != scrolls { canvas.isScrollEnabled = scrolls }
        let y = min(max(0, canvas.contentOffset.y), max(0, size.height - settings.visibleHeight))
        let offset = CGPoint(x: offsetX, y: scrolls ? y : 0)
        if canvas.contentOffset != offset { canvas.contentOffset = offset }
        isPlacing = false
        if before != (canvas.zoomScale, canvas.contentSize, canvas.contentOffset) { inkStays.windowShown() }
        container?.overlay.pageSize = CGSize(width: model.paper.size.width, height: settings.maxDepth)
        container?.overlay.viewportChanged()
        tellScroll()
    }

    private var toldScroll: CGFloat = 0

    /// The band's own y goes to the columns and the bars, on the next turn when it changed while SwiftUI draws.
    private func tellScroll() {
        guard let y = canvas?.contentOffset.y, y != toldScroll else { return }
        toldScroll = y
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.onScroll(self.toldScroll)
        }
    }

    /// The pen has left and the settle wait is over: what waited comes now.
    private func rested() {
        eraserWay.settled(eraser: settings?.tool.isEraser ?? false)
        if placeWaits { place() }
        if !redrawn { scheduleRedraw() }
    }

    /// 0k-59 (docs/R1_5_1.md L74): PencilKit may leave tiles of a drawing set before the canvas had its zoom undrawn for good, so
    /// the drawing goes on again one turn after the first place, the empty one first as on the paper: the same drawing again is no
    /// change to PencilKit and heals nothing.
    private func scheduleRedraw() {
        guard placed, !redrawn else { return }
        Task { @MainActor [weak self] in
            guard let self, !self.redrawn, let canvas = self.canvas, !self.model.isBusy else { return }
            self.redrawn = true
            self.show(canvas.drawing, first: PKDrawing())
            self.inkStays.windowShown()
        }
    }

    /// Shows `drawing`, and binds the ledger to what the canvas holds. With `first` (the empty drawing, or the one without the lines
    /// that are not on the screen) in the same step: nothing looks at the canvas while it holds that one.
    private func show(_ drawing: PKDrawing, first: PKDrawing? = nil) {
        guard let canvas else { return }
        isApplying = true
        if let first { canvas.drawing = first }
        canvas.drawing = drawing
        isApplying = false
        if !model.isMoving { model.bind(canvas.drawing) }
        canvas.undoManager?.removeAllActions()
        // Another window: as wide as its pages (the place comes with the paper's next values).
        if placed, abs(canvas.contentSize.width - model.paper.size.width * canvas.zoomScale) > 0.5 { place() }
    }

    // MARK: PKCanvasViewDelegate

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        guard !isApplying, let settings else { return }
        // Read only, a change that came all the same: the canvas shows the pages as they were.
        if let canvas, canvas.refusesChange { return canvas.putBack(model.ledger) { show($0) } }
        // PencilKit's own history is emptied: the ledger's is the one (↶ ↷ of the screen).
        canvasView.undoManager?.removeAllActions()
        model.canvasChanged(canvasView.drawing, tool: settings.tool)
    }

    func canvasViewDidBeginUsingTool(_ canvasView: PKCanvasView) {
        model.penTouched()
        onPenDown()
    }

    func canvasViewDidEndUsingTool(_ canvasView: PKCanvasView) {
        inkStays.lifted()
        model.penLifted()
    }

    // MARK: Scrolling

    /// The x is the paper's: a finger moves the band only up and down.
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !isPlacing, let settings else { return }
        inkStays.windowShown()
        let x = settings.offsetX.isFinite ? settings.offsetX : 0
        if !placeWaits, abs(scrollView.contentOffset.x - x) > 0.01 {
            isPlacing = true
            scrollView.contentOffset.x = x
            isPlacing = false
        }
        container?.overlay.viewportChanged()
        guard scrollView.contentOffset.y != toldScroll else { return }
        toldScroll = scrollView.contentOffset.y
        onScroll(toldScroll)
    }

    /// The canvas's own drawing view, chosen once (as the paper's canvas, `viewForZooming(in:)`).
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        if let zoomingView { return zoomingView }
        let subviews = scrollView.subviews
        zoomingView = subviews.first { NSStringFromClass(type(of: $0)).hasPrefix("PK") }
            ?? subviews.first { !($0 is UIImageView) && !NSStringFromClass(type(of: $0)).contains("Indicator") }
        return zoomingView
    }

    // MARK: A finger's taps

    @objc private func tapped(_ r: UITapGestureRecognizer) {
        guard r.state == .ended, let canvas else { return }
        fingerTapped(at: paperPoint(r.location(in: canvas)))
    }

    @objc private func doubleTapped(_ r: UITapGestureRecognizer) {
        guard r.state == .ended, let canvas else { return }
        fingerDoubleTapped(at: paperPoint(r.location(in: canvas)))
    }

    private func paperPoint(_ location: CGPoint) -> CGPoint {
        let zoom = max(canvas?.zoomScale ?? 1, 0.0001)
        return CGPoint(x: location.x / zoom, y: location.y / zoom)
    }

    /// A finger tapped at `point` (lu): the column's create sheet, without the dot the tap drew. A tap that erased a line was the
    /// eraser's. Internal: the tests stand in for UIKit's action with it.
    func fingerTapped(at point: CGPoint) {
        guard !pencil.handTapped(), !isOneOfTwoStrokes(waiting: tapRecognizer) else { return }
        let marks = pencil.marks(point, settings?.zoom ?? 1, 1)
        guard settings?.tapWaits == true else { return openColumn(at: point, marks) }
        // A sheet cannot go again under the next stroke: a finger that went as far as a short stroke wrote (as on a day's number).
        guard marks?.contains(where: { $0.moved >= WrittenPair.movement }) != true else { return }
        pencil.whenNoStrokeFollows { [weak self] in self?.openColumn(at: point, marks) }
    }

    private func openColumn(at point: CGPoint, _ marks: [TouchMark]?) {
        guard takesTap(at: point, within: settings?.tapWaits == true ? pencil.tapped() + 0.1 : nil, marks), let day = model.paper.window.day(atX: point.x) else { return }
        onColumnTap(day)
    }

    /// The tap told now is one of two strokes in a row. Two taps in one place are not, where the tap only waited for a stroke.
    private func isOneOfTwoStrokes(waiting tap: BandTapRecognizer) -> Bool {
        let pair = tap === barTapRecognizer ? barPairRecognizer : doubleTapRecognizer
        return pencil.twoStrokes() && !(pair.isEnabled && pair.isOnlyAWait && pencil.tappedAgain())
    }

    /// The dot a writing finger's tap drew goes (1.9: told in the last `seconds`, for a tap that waited); false: the tap erased a line, it was
    /// the eraser's.
    private func takesTap(at point: CGPoint, within seconds: TimeInterval? = nil, _ marks: [TouchMark]?) -> Bool {
        guard let settings else { return false }
        if settings.allowFinger, !settings.readOnly {
            if model.erasedJustNow { return false }
            model.removeDots(near: point, zoom: settings.zoom, within: seconds, marks: marks)
        }
        return true
    }

    func fingerDoubleTapped(at point: CGPoint) {
        guard let settings, !pencil.handDoubleTapped() else { return }
        if settings.allowFinger, !settings.readOnly { model.removeDots(near: point, zoom: settings.zoom, marks: pencil.marks(point, settings.zoom, 2)) }
        guard let day = model.paper.window.day(atX: point.x) else { return }
        onColumnDoubleTap(day)
    }

    // MARK: The bars under the canvas

    @objc private func barTapped(_ r: UITapGestureRecognizer) {
        guard r.state == .ended, let canvas, let container else { return }
        barTapped(at: r.location(in: container), paper: paperPoint(r.location(in: canvas)))
    }

    /// A finger tapped at `place` (pt from the container's corner; `paper` in lu): the bar there opens. Internal, as `fingerTapped`.
    func barTapped(at place: CGPoint, paper: CGPoint) {
        // 1.9: the next stroke may have gone beside the bar, where its pair does not hear of it.
        if barPairRecognizer.isEnabled, isOneOfTwoStrokes(waiting: barTapRecognizer) { return }
        guard !pencil.handTapped(), let bar = bars.at(place) else { return }
        let marks = pencil.marks(paper, settings?.zoom ?? 1, 1)
        if let settings, settings.tapWaits { return model.barTapped(at: paper, zoom: settings.zoom, marks: marks) { bars.open(bar.eventId) } }
        guard takesTap(at: paper, marks) else { return }
        bars.open(bar.eventId)
    }

    /// The menu of the bar at `location`; none for the Pencil, which writes there, nor for the hand that holds it (as hold then up).
    func barMenu(at location: CGPoint) -> (place: BandBars.Place, menu: UIMenu)? {
        guard lastTouch != .pencil, !pencil.writes(ReliefNumbers.liftPencilQuiet), let place = bars.at(location), let menu = bars.menu(place.eventId), !menu.children.isEmpty else { return nil }
        return (place, menu)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        guard let (_, menu) = barMenu(at: location) else { return nil }
        return UIContextMenuConfiguration(identifier: NSValue(cgPoint: location), previewProvider: nil) { _ in menu }
    }

    /// The bar alone rises, with the handwriting on it.
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration,
                                highlightPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        preview(identifier)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration,
                                dismissalPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        preview(identifier)
    }

    private func preview(_ identifier: any NSCopying) -> UITargetedPreview? {
        guard let container, let window = container.window, let location = (identifier as? NSValue)?.cgPointValue, let place = bars.at(location) else { return nil }
        let rect = place.rect.intersection(container.bounds)
        guard rect.width > 1, rect.height > 1,
              let picture = window.resizableSnapshotView(from: container.convert(rect, to: window), afterScreenUpdates: false, withCapInsets: .zero) else { return nil }
        let look = UIPreviewParameters()
        look.visiblePath = UIBezierPath(roundedRect: picture.bounds, cornerRadius: AllDayBandView.barCorner)
        return UITargetedPreview(view: picture, parameters: look, target: UIPreviewTarget(container: container, center: CGPoint(x: rect.midX, y: rect.midY)))
    }

    /// The menu opens: what the holding finger drew meanwhile (「指でも書く」) is dropped, as under the paper's press (`EventPress` §3.7 (a)).
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration,
                                animator: (any UIContextMenuInteractionAnimating)?) {
        // The Pencil came down while the menu was on its way: its line goes on.
        guard !pencil.writes(0) else { return }
        for r in [canvas?.drawingGestureRecognizer, barTapRecognizer, barPairRecognizer] {
            guard let r, r.isEnabled else { continue }
            r.isEnabled = false
            r.isEnabled = true
        }
        model.penLifted()
    }

    @objc private func blocked(_ r: UILongPressGestureRecognizer) {
        guard r.state == .began else { return }
        onBlockedInput()
    }

    // MARK: UIGestureRecognizerDelegate (the paper canvas's rules, M4C_CONTRACT §4.1)

    func gestureRecognizer(_ r: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        takes(r, touch.type, at: touch.location(in: container))
    }

    /// Whether `r` takes a touch at `place` (pt from the container's corner): on a bar the bar's tap alone, beside the bars the column's.
    /// A pointer writes no letters: its click waits for nothing where a double tap goes nowhere.
    func takes(_ r: UIGestureRecognizer, _ type: UITouch.TouchType, at place: CGPoint) -> Bool {
        if type != .direct, r === barPairRecognizer || (r === doubleTapRecognizer && doubleTapRecognizer.isOnlyAWait) { return false }
        if r === barPairRecognizer { return bars.at(place) != nil }
        if r === barTapRecognizer { return type != .pencil && bars.at(place) != nil }
        guard r === tapRecognizer || r === doubleTapRecognizer else { return true }
        return type != .pencil && bars.at(place) == nil
    }

    func gestureRecognizer(_ r: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        if [pencilRecognizer, blockedRecognizer, touches].contains(where: { $0 === r || $0 === other }) { return true }
        // The lasso's finger ends every sequence as its own: a tap on a bar is the bar's all the same.
        if r === barTapRecognizer, other === fingerRecognizer { return true }
        return [tapRecognizer, doubleTapRecognizer, barTapRecognizer, barPairRecognizer].contains { $0 === r } && other === canvas?.drawingGestureRecognizer
    }

    // MARK: InkOverlayViewDelegate (the lasso)

    func overlayDidTouchOutsideSelection(_ overlay: InkOverlayView) {
        model.clearSelection()
    }

    func overlay(_ overlay: InkOverlayView, didFinishLasso polygon: [CGPoint]) {
        model.select(inside: polygon)
    }

    func overlayWillBeginMove(_ overlay: InkOverlayView) -> UIImage? {
        guard let canvas, let bounds = model.selection?.bounds else { return nil }
        let scale = container?.traitCollection.displayScale ?? 2
        let strokes = model.selectedStrokes
        guard !strokes.isEmpty,
              let image = InkSnapshot.image(strokes: strokes, cells: model.paper.cells, bounds: bounds, zoom: canvas.zoomScale, scale: scale > 0 ? scale : 2) else { return nil }
        return model.beginMove().isEmpty ? nil : image
    }

    func overlay(_ overlay: InkOverlayView, didEndMoveBy delta: CGVector) {
        model.moveSelection(by: delta)
    }

    func overlayDidCancelMove(_ overlay: InkOverlayView) {
        model.cancelMove()
    }

    func overlay(_ overlay: InkOverlayView, previewFor rect: CGRect) -> CGRect? { nil }
    func overlay(_ overlay: InkOverlayView, didEndEvent rect: CGRect, isTap: Bool) {}

    func overlay(_ overlay: InkOverlayView, isTracking: Bool) {
        if isTracking {
            model.penTouched()
            onPenDown()
        } else {
            model.penLifted()
        }
    }

    // MARK: The UI tests' probe

    private func probeValue() -> String {
        guard let canvas else { return "detached" }
        func number(_ v: CGFloat) -> String { String(format: "%.2f", Double(v)) }
        return ["ink=\(model.liveIds.count)", "pk=\(canvas.drawing.strokes.count)", "pages=\(model.paper.window.pageIds.joined(separator: ","))",
                "zoom=\(number(canvas.zoomScale))", "ox=\(number(canvas.contentOffset.x))", "oy=\(number(canvas.contentOffset.y))",
                "height=\(number(canvas.bounds.height))", "content=\(number(canvas.contentSize.height))", "busy=\(model.isBusy ? 1 : 0)"].joined(separator: ";")
    }
}
