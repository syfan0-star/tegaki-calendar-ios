import InkModel
import PencilKit
import SwiftUI
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §2, §2.1, §3.1 rows 8 and 11–15, §3.9, §3.13): the seams between the screen and the items'
// controller (role G's core) and the items' views (role G's views: `ItemHandlesView`, `LabelSheet`, `PDFPageChooser`,
// `ItemPreview`, `ItemAccessibility`; 「貼る」's `PasteMenuButton` goes through `ToolbarView`'s `paste:`). The screen wires each
// hook here once; each hook reads the controller's published state and calls its entry points, so neither half knows the
// other's insides.

/// Mirrors the item controller's state into the screen's (as `EventDragWatch`), so the canvas's selection box and ↶ follow it.
struct PaperItemWatch: View {
    @ObservedObject var controller: PaperItemDragController
    var onChange: (PaperItemDragController.Mirror) -> Void

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { onChange(controller.mirror) }
            .onChange(of: controller.mirror) { onChange(controller.mirror) }
    }
}

// MARK: - The two halves' types

extension PaperItemCorner {
    /// The controller's corner of a handle's corner (`ItemHandlesView`): the same four names.
    init(_ corner: ItemHandleCorner) {
        self = PaperItemCorner(rawValue: corner.rawValue) ?? .br
    }
}

extension PaperItemLabelDraft {
    /// The controller's draft of the label sheet's (`LabelSheet`): the words, the colour and the size as they are.
    init(_ draft: LabelDraft) {
        self.init(text: draft.text, color: draft.color, size: draft.size)
    }
}

// MARK: - ↶ (§3.1 row 15)

extension ToolbarView {
    /// The bar's ↶ also enabled for the item's last write (`PaperItemDragController.Mirror.undoable`, already false while
    /// read only); the screen's own `canUndo:` argument is kept as it is.
    func undoing(alsoItem undoable: Bool) -> ToolbarView {
        var bar = self
        if undoable { bar.canUndo = true }
        return bar
    }
}

extension ToolbarDock {
    /// As `ToolbarView.undoing(alsoItem:)`, for the folded bar's ↶.
    func undoing(alsoItem undoable: Bool) -> ToolbarDock {
        var dock = self
        if undoable { dock.canUndo = true }
        return dock
    }
}

// MARK: - Over the canvas

/// The items' layer over the canvas (the canvas's frame, top left; the points are the overlay's, `controller.geometry`):
/// the selected item's ring and four handles (`ItemHandlesView`, only while an item is selected), the raised copy that
/// follows the finger while `controller.lifted`, the long-press menu (`controller.menu`) and the confirmation of VoiceOver's
/// 「削除」 (`controller.spokenDelete`).
struct PaperItemOverlayHook: View {
    @ObservedObject var controller: PaperItemDragController
    /// VoiceOver is on: the items' mirror stands by (`PaperItemSpokenMirror.shown`, §3.13's sixth edition).
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverOn

    @State private var menuSize = CGSize(width: 200, height: 44)

    var body: some View {
        GeometryReader { proxy in
            let bounds = CGRect(origin: .zero, size: proxy.size)
            ZStack(alignment: .topLeading) {
                if PaperItemSpokenMirror.shown(voiceOver: voiceOverOn) {
                    PaperItemSpokenMirror(controller: controller)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .allowsHitTesting(false)
                }
                if let geometry = controller.geometry, let selection = controller.selection, controller.sheetOnScreen == nil {
                    let frame = geometry.screenRect(paper: selection.rect)
                    if let from = controller.liftedFrom {
                        // The place it was taken from is covered, as a lifted event's (`EventDragOverlay`; the contract's
                        // 「元の場所の覆い」); only on the canvas, never over the heading.
                        let original = Self.cover(geometry.screenRect(paper: from), in: bounds)
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(uiColor: PaperPalette.paper).opacity(0.6))
                            .frame(width: max(0, original.width), height: max(0, original.height))
                            .offset(x: original.minX, y: original.minY)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    if controller.lifted {
                        PaperItemLiftedCopy(item: selection.item, zoom: geometry.zoom)
                            .frame(width: frame.width, height: frame.height)
                            .offset(x: frame.minX, y: frame.minY)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                    handles(frame)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
                if controller.importSign != nil {
                    PaperImportWheelOnPaper(paper: controller.importSignPaper) { controller.importSignSeen($0) }
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
                if let geometry = controller.geometry, let menu = controller.menu, !controller.lifted {
                    menuBar(menu, geometry: geometry, bounds: bounds)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .onAppear { controller.overlaySize = proxy.size }
            .onChange(of: proxy.size) { controller.overlaySize = proxy.size }
        }
        .confirmationDialog(spokenDeleteTitle, isPresented: spokenDeleteShown, titleVisibility: .visible) {
            Button(L.text("item.menu.delete"), role: .destructive) { controller.confirmSpokenDelete() }
            Button(L.text("event.cancel"), role: .cancel) { controller.cancelSpokenDelete() }
        }
    }

    /// The part of a lifted item's old place (`original`) that lies on the canvas (`bounds`); empty when it is scrolled away.
    static func cover(_ original: CGRect, in bounds: CGRect) -> CGRect {
        let seen = original.intersection(bounds)
        return seen.isNull ? .zero : seen
    }

    /// The four corners of the item at `frame` (the overlay's points), each drag to the controller (the ratio, the sizes and
    /// the owner page are its); the Apple Pencil on a corner ends the selection.
    private func handles(_ frame: CGRect) -> some View {
        let drag = controller
        return ItemHandlesView(
            itemFrame: frame,
            mayBegin: { !drag.isActive },
            onBegan: { corner, point in drag.resize(PaperItemCorner(corner), phase: .began, screen: point) },
            onChanged: { corner, point in drag.resize(PaperItemCorner(corner), phase: .changed, screen: point) },
            onEnded: { corner, point in drag.resize(PaperItemCorner(corner), phase: .ended, screen: point) },
            onCancelled: { corner in drag.resize(PaperItemCorner(corner), phase: .cancelled, screen: .zero) },
            onPencil: { drag.pencilTouchedHandle() },
            cancelTrigger: controller.handleCancel
        )
    }

    /// The menu above the item (below it when there is no room), offered the overlay's width inside the margins, as the
    /// events' (`EventDragOverlay.menuBar`).
    private func menuBar(_ menu: PaperItemDragController.Menu, geometry: EventOverlayGeometry, bounds: CGRect) -> some View {
        let origin = SelectionMenuView.placement(
            anchor: geometry.screenRect(paper: menu.rect),
            size: menuSize,
            bounds: bounds.insetBy(dx: SelectionMenuView.margin, dy: SelectionMenuView.margin)
        )
        return PaperItemMenuBar(actions: menu.actions) { controller.choose($0) }
            .background(
                GeometryReader { measured in
                    Color.clear
                        .onAppear { menuSize = measured.size }
                        .onChange(of: measured.size) { menuSize = measured.size }
                }
            )
            .frame(width: EventDragOverlay.fittingWidth(in: bounds), alignment: .topLeading)
            .offset(x: origin.x, y: origin.y)
    }

    private var spokenDeleteShown: Binding<Bool> {
        Binding(get: { controller.spokenDelete != nil }, set: { shown in
            if !shown { controller.cancelSpokenDelete() }
        })
    }

    /// The item's name (as VoiceOver reads it) over the confirmation.
    private var spokenDeleteTitle: String {
        guard let placed = controller.spokenDelete else { return "" }
        return ItemAccessibility.label(placed.item, arrived: true)
    }
}

// MARK: - A paste on its way (§3.19)

/// The turning wheel of a paste on its way, over the paper and in the place of the paste button's face. It keeps its size at
/// every text size, as the toolbar's icons do: at the largest text a wheel of its own size is as wide as the button.
struct PasteBusyWheel: View {
    var body: some View {
        ProgressView()
            .controlSize(.regular)
            .tint(.primary)
            .dynamicTypeSize(.large)
    }
}

/// The small sign at the place a paste will get while its import takes longer than a moment (`PaperItemDragController.importSign`):
/// a turning wheel on the menus' material. It takes no touch, so the person writes on under it; VoiceOver hears the words once
/// (the controller says them) and finds them here.
struct PaperImportWheel: View {
    static let side: CGFloat = 44
    static let identifier = "paste.importing"

    var body: some View {
        PasteBusyWheel()
            .frame(width: Self.side, height: Self.side)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08))
            )
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L.text("import.progress.reading"))
            .accessibilityIdentifier(Self.identifier)
    }
}

/// The wheel over the canvas, in the middle of the place the paste will get (`paper`, the canvas's paper units). The canvas tells
/// the screen its scroll and zoom only while something is selected on it, so this view reads the canvas itself, once a frame
/// while the wheel is up. `seen`: whether that place is on the screen (else the screen shows `PaperImportNotice`).
struct PaperImportWheelOnPaper: View {
    var paper: CGPoint?
    var seen: (Bool) -> Void
    /// The wheel's middle; nil: not on the screen (or not read yet).
    @State private var place: CGPoint?

    var body: some View {
        ZStack {
            PaperImportFollower(paper: paper) { now in
                if place != now { place = now }
                seen(now != nil)
            }
            if let place {
                PaperImportWheel().position(place)
            }
        }
        .allowsHitTesting(false)
    }

    /// The wheel's middle over the canvas (`bounds`) for the paper point `paper`; nil when the wheel would not be wholly on it.
    static func wheelPlace(_ paper: CGPoint?, geometry: EventOverlayGeometry?, in bounds: CGRect) -> CGPoint? {
        guard let paper, let geometry else { return nil }
        let point = geometry.screenPoint(paper: paper)
        let half = PaperImportWheel.side / 2
        return bounds.insetBy(dx: half, dy: half).contains(point) ? point : nil
    }
}

/// An empty view over the canvas that tells where the paper point `paper` lies on it, whenever that changed (and once at first).
private struct PaperImportFollower: UIViewRepresentable {
    var paper: CGPoint?
    var moved: (CGPoint?) -> Void

    final class Follower: UIView {
        var paper: CGPoint?
        var moved: ((CGPoint?) -> Void)?
        private weak var canvas: PKCanvasView?
        private var link: CADisplayLink?
        private var told: CGPoint??

        override func didMoveToWindow() {
            super.didMoveToWindow()
            link?.invalidate()
            link = nil
            guard window != nil else { return }
            let link = CADisplayLink(target: self, selector: #selector(look))
            link.add(to: .main, forMode: .common)
            self.link = link
        }

        @objc private func look() {
            if canvas?.window == nil { canvas = PaperSeen.canvas() }
            var geometry: EventOverlayGeometry?
            if let canvas {
                geometry = EventOverlayGeometry(canvasOrigin: canvas.convert(canvas.bounds.origin, to: self), offset: canvas.contentOffset,
                                                zoom: canvas.zoomScale, original: nil)
            }
            let now = PaperImportWheelOnPaper.wheelPlace(paper, geometry: geometry, in: bounds)
            if let told, told == now { return }
            told = .some(now)
            moved?(now)
        }
    }

    func makeUIView(context: Context) -> Follower {
        let view = Follower()
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
        view.paper = paper
        view.moved = moved
        return view
    }

    func updateUIView(_ view: Follower, context: Context) {
        view.paper = paper
        view.moved = moved
    }

    /// The display link holds its view: it ends with it.
    static func dismantleUIView(_ view: Follower, coordinator: ()) {
        view.removeFromSuperview()
        view.moved = nil
    }
}

/// The same with its words (「取り込んでいます…」) at the bottom, where the notices appear: the place of the paste is not on the
/// screen (scrolled away, or not known yet). `toast`: another notice stands there too, `toastHeight` high (as measured: one line
/// or three, at any text size); this one goes above it, and waits while that one says the same words.
struct PaperImportNotice: View {
    var shown: Bool
    var toast: ToastMessage?
    var toastHeight: CGFloat

    /// Between the two (pt).
    static let gap: CGFloat = 8

    /// How far it is lifted over `toast` (pt).
    static func lift(over toast: ToastMessage?, height: CGFloat) -> CGFloat {
        toast == nil ? 0 : max(0, height) + gap
    }

    /// Whether it is up: not beside a notice with its own words (the answer to a second press of 「貼る」).
    static func isUp(_ shown: Bool, with toast: ToastMessage?) -> Bool {
        shown && toast?.text != L.text("import.progress.reading")
    }

    var body: some View {
        let up = Self.isUp(shown, with: toast)
        let lift = Self.lift(over: toast, height: toastHeight)
        ZStack {
            if up {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.primary)
                    Text(L.text("import.progress.reading"))
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color.primary.opacity(0.08))
                )
                .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
                .padding(.horizontal, 16)
                .padding(.bottom, lift)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L.text("import.progress.reading"))
                .accessibilityIdentifier(PaperImportWheel.identifier)
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: up)
        .animation(.easeInOut(duration: 0.2), value: lift)
        .allowsHitTesting(false)
    }
}

/// The menu of an item (§3.1 row 14): the events' menu's look (`EventMenuBar`), one button per entry, 「削除」 in red; across
/// where it fits, else one entry under another.
struct PaperItemMenuBar: View {
    var actions: [PaperItemMenuAction]
    var onChoose: (PaperItemMenuAction) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            arranged(stacked: false)
            arranged(stacked: true)
        }
    }

    private func arranged(stacked: Bool) -> some View {
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            ForEach(Array(actions.enumerated()), id: \.offset) { index, action in
                if index > 0 {
                    Rectangle()
                        .fill(Color.primary.opacity(0.12))
                        .frame(width: stacked ? nil : 1, height: stacked ? 1 : 24)
                }
                Button { onChoose(action) } label: {
                    HStack(spacing: 5) {
                        Image(systemName: Self.symbol(action))
                            .font(.system(size: 15, weight: .medium))
                        Text(action.title)
                            .font(.system(size: 14, weight: index == 0 ? .semibold : .regular))
                    }
                    .foregroundStyle(action.isDestructive ? Color.red : (index == 0 ? Color.accentColor : Color.primary))
                    .padding(.horizontal, 12)
                    .frame(minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(action.title)
                .accessibilityIdentifier(action.identifier)
            }
        }
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08))
        )
        .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        .accessibilityElement(children: .contain)
        .fixedSize()
    }

    /// The SF Symbol of an entry.
    static func symbol(_ action: PaperItemMenuAction) -> String {
        switch action {
        case .open: return "arrow.up.left.and.arrow.down.right"
        case .pages: return "doc.on.doc"
        case .delete: return "trash"
        case .extra: return "ellipsis.circle"
        }
    }
}

/// The item raised under the finger while it moves or is resized (the paper keeps drawing it where it was until the drop):
/// a photo's or a PDF's picture from the one decoded cache (its frame and mark while none is there), a label's face and words,
/// at the overlay's size (`zoom` × the item's lu), with a shadow.
struct PaperItemLiftedCopy: View {
    let item: PaperItem
    let zoom: CGFloat

    var body: some View {
        content
            .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
            .scaleEffect(EventDragOverlay.liftScale)
            .opacity(0.92)
    }

    @ViewBuilder
    private var content: some View {
        let scale = zoom.isFinite && zoom > 0 ? zoom : 1
        switch item.kind {
        case .text:
            let font = PaperLabelText.font(item.labelSize)
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: PaperItemStyle.corner * scale)
                    .fill(Color(PaperItemStyle.face(item.labelColor)))
                Text(item.text ?? "")
                    .font(Font(font.withSize(font.pointSize * scale)))
                    .foregroundStyle(Color(PaperItemStyle.labelText))
                    .padding(PaperItemStyle.labelPadding * scale)
            }
            .clipped()
        case .photo, .pdf:
            if let sha = item.img,
               let picture = PaperItemImages.image(sha: sha, pixels: PaperImageBudget.thumbnailPixels, source: PaperItemImages.source) {
                Image(decorative: picture, scale: 1)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .padding(PaperItemStyle.border * scale)
                    .background(Color.white)
            } else {
                ZStack {
                    Rectangle().fill(Color(PaperPalette.paper))
                    Rectangle().strokeBorder(Color(PaperItemStyle.frame), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    Image(systemName: item.kind == .pdf ? "doc" : "photo")
                        .foregroundStyle(Color(PaperItemStyle.grey))
                }
            }
        }
    }
}

// MARK: - The sheets

/// Tells when the sheet it lies in comes on the screen and leaves it: the window of its view. (`onAppear` comes also for a sheet
/// that UIKit has refused, which is on no screen.) A full-screen presentation over the sheet takes the view out of its window too,
/// and the sheet would be put away: nothing in the app presents one from an item's sheet (a page, a form or a share sheet is
/// fine, iOS 27.3).
struct PaperItemSheetPresence: UIViewRepresentable {
    var changed: (Bool) -> Void

    final class Presence: UIView {
        var changed: ((Bool) -> Void)?
        private var shown = false

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard shown != (window != nil) else { return }
            shown = window != nil
            // Not during SwiftUI's own update of the views.
            let shown = shown
            DispatchQueue.main.async { [changed] in changed?(shown) }
        }
    }

    func makeUIView(context: Context) -> Presence {
        let view = Presence()
        view.isUserInteractionEnabled = false
        view.isAccessibilityElement = false
        view.changed = changed
        return view
    }

    func updateUIView(_ view: Presence, context: Context) {
        view.changed = changed
    }
}

/// The sheets of the items (`controller.presentation`): `.preview` → `ItemPreview` (Quick Look), `.label` → `LabelSheet` (its
/// 「貼る」 → `controller.pasteLabel(_:)`, its 「完了」 → `controller.editLabel(pageId:item:draft:)`), `.pages` →
/// `PDFPageChooser` (`controller.choosePage(_:pageId:item:)`); every close → `controller.dismissPresentation()`.
struct PaperItemSheetsHook: ViewModifier {
    @ObservedObject var controller: PaperItemDragController

    func body(content: Content) -> some View {
        content
            .background {
                Color.clear
                    .sheet(item: presented) { presentation in
                        PaperItemSheet(presentation: presentation, controller: controller)
                            .background(PaperItemSheetPresence { shown in
                                if shown {
                                    controller.presentationAppeared(presentation.id)
                                } else {
                                    controller.presentationGone(presentation.id)
                                }
                            })
                    }
                    .id(controller.sheetHost)
            }
    }

    private var presented: Binding<PaperItemPresentation?> {
        Binding(get: { controller.presentation }, set: { value in
            if value == nil, controller.presentation != nil { controller.dismissPresentation() }
        })
    }
}

/// One presentation's sheet.
struct PaperItemSheet: View {
    let presentation: PaperItemPresentation
    @ObservedObject var controller: PaperItemDragController

    var body: some View {
        switch presentation {
        case .preview(_, let item):
            PaperItemPreviewSheet(item: item) { controller.dismissPresentation() }
                .modifier(PaperItemPreviewSizing())
        case .label(let pageId, let item):
            labelSheet(pageId: pageId, item: item)
        case .pages(let pageId, let item):
            PaperItemPagesSheet(item: item, onChoose: { number in
                controller.dismissPresentation()
                controller.choosePage(number, pageId: pageId, item: item)
            }, onCancel: { controller.dismissPresentation() })
        }
    }

    @ViewBuilder
    private func labelSheet(pageId: String, item: PaperItem?) -> some View {
        if let item {
            LabelSheet(mode: .edit, initial: LabelDraft(item: item), readOnly: controller.readOnly, onCommit: { draft in
                controller.dismissPresentation()
                controller.editLabel(pageId: pageId, item: item, draft: PaperItemLabelDraft(draft))
            }, onCancel: { controller.dismissPresentation() }, onBlocked: { controller.labelChangeBlocked() })
        } else {
            LabelSheet(mode: .new, initial: Self.newLabelDraft, readOnly: controller.readOnly, onCommit: { draft in
                controller.dismissPresentation()
                controller.pasteLabel(PaperItemLabelDraft(draft))
            }, onCancel: { controller.dismissPresentation() }, onBlocked: { controller.labelChangeBlocked() })
        }
    }

    /// A new label's first draft: no words, yellow, medium; screenshot mode's `label-sheet` set opens with its two lines (§3.15).
    static var newLabelDraft: LabelDraft {
        guard let shot = ScreenshotItems.labelDraft(ScreenshotMode.items) else { return .new }
        return LabelDraft(text: shot.text, color: shot.color, size: shot.size)
    }
}

/// The big view's sheet is the page sheet on an iPad (iOS 18 and later; a plain sheet is the small form sheet there). iOS 17
/// and an iPhone keep the plain sheet.
struct PaperItemPreviewSizing: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.presentationSizing(.page)
        } else {
            content
        }
    }
}

/// The body the big view waits for: its state, the fetch as the view opens (or at the tap in Low Data Mode), and
/// `MediaSync`'s own tries while the view is open. When one of them finds the photo in iCloud (`MediaStore.statusDidChange`:
/// its thumbnail came) the body is fetched; when they are used up the words change.
@MainActor
final class PaperItemBodyWait: ObservableObject {
    @Published private(set) var state: ItemPreview.State
    private let item: PaperItem
    private let store: MediaStore
    private let lowData: () -> Bool
    private let fetchBody: (_ sha: String, _ userAsked: Bool) async -> Bool
    private let pause: (TimeInterval) async throws -> Void
    /// The person asked for the body in Low Data Mode: from then on it is waited for as in any other network.
    private var asked = false
    private var fetching = false

    /// The person looks at the view and waits: asked again this long (s) after the opening and after each answer, the last over
    /// and over. (The paper's own tries are up to a day apart, `MediaRules.closeWaits`.)
    static let openWaits: [TimeInterval] = [10, 20, 30, 60]

    /// Asks (`ask`) after each of `openWaits` until the body is `here`; it ends with its task (the view closed).
    static func askWhileOpen(pause: (TimeInterval) async throws -> Void, here: () -> Bool, ask: () async -> Void) async {
        var n = 0
        while !here(), !Task.isCancelled {
            do { try await pause(openWaits[min(n, openWaits.count - 1)]) } catch { return }
            n += 1
            if !here(), !Task.isCancelled { await ask() }
        }
    }

    /// The view's pause (a task's sleep: it ends with the task).
    static func sleep(_ seconds: TimeInterval) async throws {
        try await Task.sleep(for: .seconds(seconds))
    }

    init(item: PaperItem, store: MediaStore? = nil, lowData: (() -> Bool)? = nil,
         fetchBody: ((_ sha: String, _ userAsked: Bool) async -> Bool)? = nil,
         pause: ((TimeInterval) async throws -> Void)? = nil) {
        self.item = item
        self.store = store ?? .shared
        self.lowData = lowData ?? { MediaSync.shared.lowDataHoldsBodies }
        self.pause = pause ?? { try await Self.sleep($0) }
        self.fetchBody = fetchBody ?? { await MediaSync.shared.fetchBody(sha: $0, userAsked: $1) }
        state = PaperItemPreviewSheet.state(of: item, store: self.store, lowData: self.lowData())
    }

    /// The view opened.
    func opened() async {
        if ItemPreview.shouldFetch(state) { await fetch(userAsked: false) }
    }

    /// While the view is open (`openWaits`): the body may reach iCloud, or the network come back, at any moment.
    func staysOpen() async {
        await Self.askWhileOpen(pause: pause, here: { isReady }) {
            readState()
            if ItemPreview.shouldFetch(state) { await fetch(userAsked: asked) }
        }
    }

    private var isReady: Bool {
        if case .ready = state { return true }
        return false
    }

    /// The tap on Low Data Mode's sentence.
    func tapped() async {
        await fetch(userAsked: true)
    }

    /// `MediaStore.statusDidChange` (`changed`: its sha).
    func statusChanged(_ changed: String?) async {
        guard let changed, changed == PaperItemPreviewSheet.bodySha(item) else { return }
        readState()
        if state == .notArrived { await fetch(userAsked: asked) }
    }

    private func fetch(userAsked: Bool) async {
        guard !fetching, let sha = PaperItemPreviewSheet.bodySha(item) else { return }
        fetching = true
        if userAsked {
            asked = true
            readState()
        }
        _ = await fetchBody(sha, userAsked)
        fetching = false
        readState()
    }

    private func readState() {
        let now = PaperItemPreviewSheet.state(of: item, store: store, lowData: !asked && lowData())
        if now != state { state = now }
    }
}

/// The big view of a photo or a PDF (§3.1 row 8, §3.6): Quick Look on the body on this device (a PDF's document, a photo's
/// picture); without it, the words of its state over the thumbnail, and the body fetched (as the view opens, or at the tap
/// in Low Data Mode), after which the state is read again (`PaperItemBodyWait`).
struct PaperItemPreviewSheet: View {
    let item: PaperItem
    let onDone: () -> Void

    @StateObject private var wait: PaperItemBodyWait
    /// Counts the pictures that arrived for this item (its thumbnail behind the words).
    @State private var arrivals = 0

    init(item: PaperItem, onDone: @escaping () -> Void) {
        self.item = item
        self.onDone = onDone
        _wait = StateObject(wrappedValue: PaperItemBodyWait(item: item))
    }

    /// The body Quick Look opens: a PDF's document, a photo's picture.
    static func bodySha(_ item: PaperItem) -> String? {
        item.kind == .pdf ? item.doc : item.img
    }

    /// The state of the item's body now (`ItemPreview.state`).
    @MainActor
    static func state(of item: PaperItem, store: MediaStore? = nil, lowData: Bool? = nil) -> ItemPreview.State {
        let store = store ?? MediaStore.shared
        let lowData = lowData ?? MediaSync.shared.lowDataHoldsBodies
        guard let sha = bodySha(item) else { return .missingInCloud }
        return ItemPreview.state(bodyURL: store.fileURL(sha: sha), lowData: lowData, missingInCloud: store.isMissingInCloud(sha))
    }

    var body: some View {
        let state = wait.state
        ItemPreview(state: state, kind: item.kind, title: item.kind == .pdf ? (item.name ?? "") : "", thumbnail: thumbnail,
                    onFetch: { Task { await wait.tapped() } }, onDone: onDone)
            .task {
                await wait.opened()
                await wait.staysOpen()
            }
            .onReceive(NotificationCenter.default.publisher(for: MediaStore.statusDidChange)) { note in
                let sha = note.userInfo?[PaperItemImages.shaKey] as? String
                Task { await wait.statusChanged(sha) }
            }
            .onReceive(NotificationCenter.default.publisher(for: PaperItemImages.didArrive)) { note in
                if let img = item.img, note.userInfo?[PaperItemImages.shaKey] as? String == img { arrivals &+= 1 }
            }
    }

    private var thumbnail: CGImage? {
        _ = arrivals
        return item.img.flatMap { PaperItemImages.image(sha: $0, pixels: PaperImageBudget.thumbnailPixels, source: PaperItemImages.source) }
    }
}

/// 「表示するページ」 (§3.9): the pages of the PDF's document on this device, drawn one by one; the document is fetched first
/// when it is not here (the person asked), then the pages are drawn.
struct PaperItemPagesSheet: View {
    let item: PaperItem
    let onChoose: (Int) -> Void
    let onCancel: () -> Void

    @State private var thumbnails: PDFPageThumbnails
    @State private var fetching = false

    init(item: PaperItem, onChoose: @escaping (Int) -> Void, onCancel: @escaping () -> Void) {
        self.item = item
        self.onChoose = onChoose
        self.onCancel = onCancel
        _thumbnails = State(initialValue: Self.thumbnails(for: item))
    }

    /// The pictures of the document's pages; none (each cell its number) while the document is not on this device.
    @MainActor
    static func thumbnails(for item: PaperItem, store: MediaStore? = nil) -> PDFPageThumbnails {
        let store = store ?? MediaStore.shared
        guard let doc = item.doc, let url = store.fileURL(sha: doc) else { return PDFPageThumbnails(load: { _ in nil }) }
        return PDFPageThumbnails(documentURL: url)
    }

    var body: some View {
        PDFPageChooser(name: item.name ?? "", pageCount: max(1, item.pages ?? 1), current: max(1, item.page ?? 1),
                       thumbnails: thumbnails, onChoose: onChoose, onCancel: onCancel)
            .task {
                await fetchDocument()
                await PaperItemBodyWait.askWhileOpen(pause: PaperItemBodyWait.sleep, here: { isHere }) { await fetchDocument() }
            }
            .onReceive(NotificationCenter.default.publisher(for: MediaStore.statusDidChange)) { note in
                guard let doc = item.doc, note.userInfo?[PaperItemImages.shaKey] as? String == doc,
                      MediaStore.shared.status(sha: doc) == .loading else { return }
                Task { await fetchDocument() }
            }
    }

    /// Nothing is left to fetch.
    private var isHere: Bool {
        item.doc.map { MediaStore.shared.fileURL(sha: $0) != nil } ?? true
    }

    /// Fetches the document when it is not here; also when `MediaSync` found it in iCloud while the sheet is open.
    private func fetchDocument() async {
        guard let doc = item.doc, !fetching, MediaStore.shared.fileURL(sha: doc) == nil else { return }
        fetching = true
        if await MediaSync.shared.fetchBody(sha: doc, userAsked: true) {
            thumbnails = Self.thumbnails(for: item)
        }
        fetching = false
    }
}

// MARK: - VoiceOver (§3.13)

/// The items' VoiceOver: their entries of the canvas's `eventSpoken` (ids `ItemHit.eventIdPrefix` + the item's id, RI-18)
/// and their elements (`makeEventElements` gives those ids here), made by `ItemAccessibility`; every action goes to the
/// controller (`PaperItemDragController.perform(_:itemId:)`).
@MainActor
enum PaperItemAccessibilityHook {
    /// The spoken entries of the items on the canvas's paper (`placed`, bottom first). Read only: 「開く」 alone.
    static func spokenItems(_ placed: [ItemHit.Placed], readOnly: Bool) -> [EventSpokenItem] {
        ItemAccessibility.spoken(entries(placed), readOnly: readOnly)
    }

    /// The elements of the items' entries (`items`: the canvas's `eventSpoken` entries whose id is an item's), every action
    /// through `controller`.
    static func elements(_ items: [EventSpokenItem], zoom: CGFloat, container: UIView,
                         controller: PaperItemDragController) -> [UIAccessibilityElement] {
        ItemAccessibility.elements(items, zoom: zoom, container: container,
                                   values: ItemAccessibility.values(entries(controller.placements())),
                                   performEvent: { _, _ in false },
                                   performItem: { id, action in controller.perform(action, itemId: id) })
    }

    /// The items as VoiceOver's entries: their paper rectangles, whether their picture is here (`source`'s status: a label
    /// always is) and their page's order from the left (the order the placements come in).
    static func entries(_ placed: [ItemHit.Placed], source: (any PaperItemImageSource)? = nil) -> [ItemSpokenEntry] {
        let source = source ?? PaperItemImages.source
        var order: [String: Int] = [:]
        for one in placed where order[one.pageId] == nil {
            order[one.pageId] = order.count
        }
        return placed.map { one in
            var arrived = true
            if one.item.kind != .text, let sha = one.item.img, let source {
                arrived = source.status(sha: sha) == .loading
            }
            return ItemSpokenEntry(item: one.item, paperRect: one.rect, arrived: arrived, pageOrder: order[one.pageId] ?? 0)
        }
    }
}

/// The items' elements over the paper where the canvas loses them (§3.13's sixth edition, §5.5): the canvas's own elements
/// (`eventSpoken` → `makeEventElements` → `canvas.accessibilityElements`) do not reach the accessibility tree once the page
/// has ink, because PencilKit's canvas then answers its strokes' elements in their place (a local run on the iOS 27.2
/// simulator: 6 elements set, 3 read back, the strokes'). The same names, values, identifiers and actions
/// (`PaperItemAccessibilityHook`), each frame the canvas route's (`EventAccessibility.frame`: the paper rectangle × the zoom on
/// the paper's canvas) brought onto this view, made again when the items or the paper's place change. It stands by whenever
/// the items' elements are made (`shown`: VoiceOver outside the screenshot mode, and the items' screenshot sets, where the UI
/// tests read them) and gives its elements only while the canvas does not hand back its own items' elements
/// (`canvasCarriesItems`), so no item is read twice and VoiceOver reaches the items the way the UI tests do. Nothing without
/// VoiceOver outside those sets; it never takes a touch.
struct PaperItemSpokenMirror: UIViewRepresentable {
    let controller: PaperItemDragController

    /// When the items' elements are made (`PaperItemCanvasWiring.speaks`, as the screen's `itemsSpeak`).
    static func shown(voiceOver: Bool) -> Bool {
        PaperItemCanvasWiring.speaks(voiceOver: voiceOver, screenshot: ScreenshotMode.isActive, itemShot: ScreenshotMode.items != nil)
    }

    /// The canvas hands back its own items' elements (the canvas route reaches the tree): the mirror then gives none.
    static func canvasCarriesItems(_ elements: [Any]?) -> Bool {
        (elements ?? []).contains { $0 is ItemSpokenElement }
    }

    func makeUIView(context: Context) -> MirrorView {
        let view = MirrorView(frame: .zero)
        view.controller = controller
        return view
    }

    func updateUIView(_ view: MirrorView, context: Context) {
        view.controller = controller
    }

    /// A clear view the size of the overlay whose elements are the items' (none before the paper is laid out, none while the
    /// canvas carries them). The elements are kept until the items' entries, their values or their frames change (the
    /// accessibility tree holds them).
    final class MirrorView: UIView {
        weak var controller: PaperItemDragController?
        private var made: (spoken: [EventSpokenItem], values: [String: String], frames: [String: CGRect], elements: [Any])?

        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .clear
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }

        override var accessibilityElements: [Any]? {
            get { elements() }
            set {}
        }

        private func elements() -> [Any] {
            guard let controller, let canvas = paperCanvas() else { return [] }
            if PaperItemSpokenMirror.canvasCarriesItems(canvas.accessibilityElements) {
                made = nil
                return []
            }
            // 1.8 (docs/R1_8_CONTRACT.md §3.15): the clear view over the canvas carries them. One reading, not two.
            if !MUT("RF-74"), PaperItemSpokenMirror.canvasCarriesItems(SpokenPaperView.over(canvas)?.accessibilityElements) {
                made = nil
                return []
            }
            let placed = controller.placements()
            let spoken = PaperItemAccessibilityHook.spokenItems(placed, readOnly: controller.readOnly)
            let values = ItemAccessibility.values(PaperItemAccessibilityHook.entries(placed))
            var frames: [String: CGRect] = [:]
            for one in placed {
                frames[one.item.id] = convert(EventAccessibility.frame(of: one.rect, zoom: canvas.zoomScale), from: canvas)
            }
            if let made, made.spoken == spoken, made.values == values, made.frames == frames { return made.elements }
            let elements = PaperItemAccessibilityHook.elements(spoken, zoom: canvas.zoomScale, container: self, controller: controller)
            for element in elements {
                guard let item = element as? ItemSpokenElement, let frame = frames[item.itemId] else { continue }
                item.accessibilityFrameInContainerSpace = frame
            }
            made = (spoken, values, frames, elements)
            return elements
        }

        /// The paper's canvas: of the window's PencilKit canvases, the one this view covers most.
        private func paperCanvas() -> PKCanvasView? {
            guard let window else { return nil }
            let mine = convert(bounds, to: window)
            var best: (canvas: PKCanvasView, area: CGFloat)?
            var views: [UIView] = [window]
            while let view = views.popLast() {
                guard let canvas = view as? PKCanvasView else {
                    views.append(contentsOf: view.subviews)
                    continue
                }
                let overlap = canvas.convert(canvas.bounds, to: window).intersection(mine)
                let area = overlap.isNull ? 0 : overlap.width * overlap.height
                if area > (best?.area ?? 0) { best = (canvas, area) }
            }
            return best?.canvas
        }
    }
}
