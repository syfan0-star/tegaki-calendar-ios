import InkModel
import Layout
import UIKit

// MARK: - Content

/// Everything the paper draws for one month page (M2's `PaperContent`, renamed). Built by
/// `CalendarRootScreen` from the current `MonthPageLayout`.
struct MonthPaperContent: Equatable {
    var layout: MonthPageLayout
    var labels: [DateLabel]
    var bars: [AllDayBar]
    var chips: [TimedChip]
    var holidayNames: [DayKey: String]
}

/// The week page: the layout carries the boxes, labels and the now line (contract §1.6). Since M4b
/// the all-day band is not on the paper (`PaperContent.allDayBand`).
struct WeekPaperContent: Equatable {
    var layout: WeekPageLayout
}

/// The day page (contract §1.7).
struct DayPaperContent: Equatable {
    var layout: DayPageLayout
}

/// The year page (contract §1.8). `monthNames` ("1月"…"12月") are used by the sticky header in ja only
/// (the other languages fit the column of the zoom, `PaperWords.yearColumnTitles`); the paper does not
/// draw them.
struct YearPaperContent: Equatable {
    var layout: YearPageLayout
    var monthNames: [String]
}

/// What the paper under the ink canvas shows (contract §3.1). 担当 I only compares it with `==` and
/// hands it to `PaperView(content:)`.
enum PaperContent: Equatable {
    case month(MonthPaperContent)
    case week(WeekPaperContent)
    case day(DayPaperContent)
    case year(YearPaperContent)

    var size: CGSize { layout.size }

    var kind: PageKind { layout.kind }

    /// The page geometry behind the content, as the common protocol.
    var layout: any PageLayout {
        switch self {
        case .month(let content): return content.layout
        case .week(let content): return content.layout
        case .day(let content): return content.layout
        case .year(let content): return content.layout
        }
    }

    /// The fixed all-day band above the paper (M4B_CONTRACT §2.5): the week / day layout's band,
    /// nil on the month and year pages. The screen hands it to `AllDayBandView`.
    var allDayBand: AllDayBandLayout? {
        switch self {
        case .week(let content): return content.layout.allDayBand
        case .day(let content): return content.layout.allDayBand
        case .month, .year: return nil
        }
    }
}

// MARK: - Palette

/// The paper colours of the web version (styles/views.css). The paper is always light, also in dark mode.
enum PaperPalette {
    static let paper = color(hex: "#fffdf8")
    static let line = color(hex: "#e5e7eb")
    static let lineSoft = color(hex: "#eceef1")
    static let lineStrong = color(hex: "#d7dade")
    static let rule = color(hex: "#ebe7de")
    static let ink1 = color(hex: "#1f2937")
    static let ink2 = color(hex: "#4b5563")
    static let ink3 = color(hex: "#9ca3af")
    static let red = color(hex: "#dc2626")
    static let blue = color(hex: "#2563eb")
    static let accent = color(hex: "#2563eb")
    static let memoLabel = color(hex: "#a8a29e")
    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §4.5, 0f-23): the dots of 「ドット方眼」 (`MemoDots`), the owner's choice (a) by default: a
    /// light brownish grey a little darker than `rule` (#ebe7de, which would hardly show as a dot on `paper`).
    static let memoDot = color(hex: "#d6cfc2")
    static let fallbackEvent = color(hex: "#039be5")
    static let todayTint = UIColor(red: 37 / 255, green: 99 / 255, blue: 235 / 255, alpha: 0.06)
    static let todayTintSoft = UIColor(red: 37 / 255, green: 99 / 255, blue: 235 / 255, alpha: 0.03)
    static let weekendTint = UIColor(red: 146 / 255, green: 118 / 255, blue: 64 / 255, alpha: 0.045)
    static let weekendTintSoft = UIColor(red: 146 / 255, green: 118 / 255, blue: 64 / 255, alpha: 0.03)
    static let outTint = UIColor(red: 107 / 255, green: 114 / 255, blue: 128 / 255, alpha: 0.055)
    // Year page cells.
    static let satTint = UIColor(red: 37 / 255, green: 99 / 255, blue: 235 / 255, alpha: 0.055)
    static let sunTint = UIColor(red: 220 / 255, green: 38 / 255, blue: 38 / 255, alpha: 0.06)
    static let todayTintStrong = UIColor(red: 37 / 255, green: 99 / 255, blue: 235 / 255, alpha: 0.15)
    static let hatchBg = color(hex: "#f3f2ee")
    static let hatchLine = color(hex: "#dcd9d2")
    /// The faint paper-coloured ring around a timed event box.
    static let boxRing = UIColor(red: 255 / 255, green: 253 / 255, blue: 248 / 255, alpha: 0.9)

    /// "#rrggbb" (or "#rgb", "#rrggbbaa") → colour; the fallback event colour for anything else.
    static func color(hex: String) -> UIColor {
        guard let rgba = rgba(hex: hex) else { return fallbackEvent }
        return UIColor(red: rgba.r, green: rgba.g, blue: rgba.b, alpha: rgba.a)
    }

    /// Parsed channels (0...1) of a hex colour string; nil when it is not a hex colour.
    static func rgba(hex: String) -> (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat)? {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        if text.count == 3 {
            text = text.map { "\($0)\($0)" }.joined()
        }
        guard text.count == 6 || text.count == 8, let value = UInt64(text, radix: 16) else { return nil }
        if text.count == 6 {
            return (CGFloat((value >> 16) & 0xff) / 255, CGFloat((value >> 8) & 0xff) / 255,
                    CGFloat(value & 0xff) / 255, 1)
        }
        return (CGFloat((value >> 24) & 0xff) / 255, CGFloat((value >> 16) & 0xff) / 255,
                CGFloat((value >> 8) & 0xff) / 255, CGFloat(value & 0xff) / 255)
    }

    /// White or dark text on a coloured background, by the WCAG contrast ratio against both
    /// (same rule as the web version's `readableTextColor`).
    static func readableText(on hex: String) -> UIColor {
        guard let c = rgba(hex: hex) else { return .white }
        func channel(_ v: CGFloat) -> CGFloat {
            v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        let luminance = 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b)
        let darkTextLuminance: CGFloat = 0.0237 // #1f2937
        let contrastWhite = 1.05 / (luminance + 0.05)
        let contrastDark = (luminance + 0.05) / (darkTextLuminance + 0.05)
        return contrastWhite > contrastDark ? .white : ink1
    }

    /// Colour of a date label's text: Sunday / holiday red, Saturday blue, otherwise `normal`.
    static func toneColor(_ tone: DayTone, normal: UIColor = ink1) -> UIColor {
        switch tone {
        case .saturday: return blue
        case .sundayOrHoliday: return red
        case .normal: return normal
        }
    }
}

// MARK: - Renderers

/// One page kind's drawing (contract §3.1): `MonthPaper`, `WeekPaper`, `DayPaper`, `YearPaper`.
@MainActor
protocol PaperRenderer {
    associatedtype Content
    /// Draws `content` into `ctx`, which is already scaled by `zoom` (paper units). `dirty` is the
    /// area to redraw in paper units; `view` gives the device scale for pixel snapping.
    static func draw(_ content: Content, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView)
}

// MARK: - View

/// Draws the paper of the current page under the PencilKit canvas: grid lines, date numbers, event
/// bars / chips / boxes, the now line … everything that is not ink.
///
/// Everything is drawn in paper units (lu) through a CoreGraphics transform scaled by `zoomScale`.
/// Since M4b the view does not cover the whole paper (at the year page's minimum zoom that would be
/// a 1875 × 2491 pt backing store, M4B_CONTRACT §1.6 / M4B-25): it holds a **window** of at most
/// 2 × 2 screens around the visible part, in content coordinates (paper × zoom, pt). The owner
/// (`InkCanvasView`) calls `show(visible:zoom:contentSize:live:)` on every scroll, zoom and layout
/// pass; while the visible rect stays inside the window at the same zoom only the frame moves (no
/// redraw), otherwise a new window is made around it and drawn once. While the canvas is pinching
/// or bouncing (`live`) the window is only stretched with a transform and redrawn once at the end
/// (M4C_CONTRACT §2.2 F3: no 2 × 2-screen backing store per frame).
@MainActor
final class PaperView: UIView {
    var content: PaperContent {
        didSet {
            setNeedsDisplay()
            itemsDidChange(redrawing: true)
            earlyMarksDidChange()
        }
    }

    var zoomScale: CGFloat {
        didSet {
            if zoomScale != oldValue { setNeedsDisplay() }
            if zoomScale != oldValue, itemStage != nil { setNeedsLayout() }
        }
    }

    /// 1.3 (docs/M7C_CONTRACT.md §3.8): a window of joined weeks or days drawn side by side, each page at
    /// its slot's x (`PaperSpan.origin(ofSlot:)`), cut to its own rectangle — then the owner's content
    /// coordinates are the window's (`show` with `span.size` × zoom) and `content` is not drawn. nil (the
    /// default): `content` alone, 1.2.3's paper. A window of one page draws exactly what `content` draws.
    /// Only the owner reaches this view: the canvas (`InkCanvasView`, role L, a file of §6.4's table) makes it
    /// with `content` alone and swaps `content` when its own `paper` changes. The joined path therefore needs
    /// the canvas to take the window as an input of its own and set it here, comparing it as it compares
    /// `content`; the screen cannot set it.
    var span: PaperSpan? {
        didSet {
            if span != oldValue { setNeedsDisplay() }
            if span != oldValue { itemsDidChange(redrawing: true) }
            if span != oldValue { earlyMarksDidChange() }
        }
    }

    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §4.3, 0f-21): the pattern of the memo areas this view draws (設定 › 「メモ欄の紙」). Set
    /// to `MemoPaperStyle.current` by `init` (before `super.init`, so no redraw is asked there: PaperViewTests counts them),
    /// then again at every `MemoPaperStyle.didChange`; a different value redraws once (as `content`'s and `span`'s). A
    /// property of the view rather than of the content: the joined window's pages are made from the layouts alone by the
    /// canvas (`InkCanvasView.paperSpan`, a frozen file) and made again only when their shape changes, so a pattern in the
    /// content would neither reach them nor redraw them; through the view it reaches the one page, the joined window and the
    /// PDF (`PDFPageRenderer` makes its own `PaperView`) without touching the canvas, the layouts, the content or `PaperSpan`.
    /// The renderers read it once at their entry (`view.memoPaper`) and pass it down.
    var memoPaper: MemoPaperStyle {
        didSet {
            if memoPaper != oldValue { setNeedsDisplay() }
        }
    }

    /// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.12, §3.14): the relief this view draws; nil (the default) is today's flat paper, pixel for
    /// pixel. Never read from the settings here (`init` does not touch it: the frozen pixel tests run with nil); only the canvas
    /// sets it (`InkCanvasView.paperRelief`, R8-2). A different value redraws once, as `span`'s and `memoPaper`'s.
    var relief: ReliefStyle? = nil {
        didSet {
            guard relief != oldValue else { return }
            // 1.7's pictures of the events that lie on items show the relief too (`PaperEventsSplit.Look.relief`).
            madeSplit = nil
            setNeedsDisplay()
            earlySigns?.follow(self, live: shownLive)
        }
    }

    /// The range this view holds, in content coordinates (paper × zoom, pt);
    /// `frame.size == contentWindow.size`. (Named `window` in M4B_CONTRACT §1.6; `UIView.window`
    /// is taken.)
    private(set) var contentWindow: CGRect = .zero
    /// The zoom the window was made for (a different zoom makes a new window).
    private var windowZoom: CGFloat = 0
    /// How many times a redraw was requested (`setNeedsDisplay()`); the tests watch it.
    private(set) var displayRequestCount = 0

    /// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.5, §3.10, 0q-53): where the items (photos, PDFs, text labels) of the pages this view
    /// draws are read, by each page's `layout.pageId` when the view draws — not from the content (the joined window's pages
    /// are made from the layouts alone by the frozen canvas, `PaperSpan.window(for:focus:)`, so an item in the content would
    /// never reach them). Not a setting: nothing is read from it until it holds an item of a page shown here. The tests hand
    /// another board; an empty board (the frozen tests put nothing in it) leaves today's picture, pixel for pixel.
    var itemsBoard: PaperItemsBoard = .shared {
        didSet {
            if itemsBoard !== oldValue { itemsDidChange(redrawing: false) }
        }
    }

    /// 1.7 (§2.1, §3.10): the items by page id the page's PDF gives its own view (`PDFPageRenderer`); while it is set the
    /// board is not read. nil (the default): the board.
    var itemsOverride: [String: [PaperItem]]? = nil {
        didSet {
            if itemsOverride != oldValue { itemsDidChange(redrawing: false) }
        }
    }

    /// 1.7 (§2.1, §3.10): where this view takes its items' pictures; nil (the default): `PaperItemImages.source` (the media
    /// store, once the screen wired it). The tests and the screenshot mode hand their own.
    var itemImageSource: (any PaperItemImageSource)? {
        didSet {
            if itemStage != nil { setNeedsLayout() }
        }
    }

    /// 1.7 (§3.10, 0q-59): the items placed on the pages this view draws (bottom first), as last read; empty when none.
    private(set) var itemPlacements: [PaperItemPlacement] = []

    /// 1.7 (§3.10, 0q-59): the layers of the items and of the events while at least one item shows (`PaperItemsStage`); nil
    /// otherwise — then no layer is made and `draw` draws the whole page as before.
    private(set) var itemStage: PaperItemsStage?

    /// `eventsSplit()` as last made; nil after a change of the content, the relief or the items.
    private var madeSplit: PaperEventsSplit?

    /// 1.7 (§3.10, 0q-60): `eventsSplit()` when `draw` made the picture this view holds; nil: it was made without items.
    private var drawnSplit: PaperEventsSplit?

    /// 1.9 (the start hour): where this view reads which columns of its pages hold something above the start hour. Read by page id,
    /// as the items are; nothing is made for an empty board. The tests hand another.
    var earlyBoard: EarlyMarksBoard = .shared {
        didSet {
            if earlyBoard !== oldValue { earlyMarksDidChange() }
        }
    }

    /// 1.9: the signs over the paper while a page shown here has a mark; nil otherwise, and in a view `show` was never called for
    /// (the PDF's).
    private(set) var earlySigns: EarlyMarksLayer?

    /// `live` of the last `show`; nil before the first.
    private var lastShowLive: Bool?
    private var shownLive: Bool { lastShowLive ?? false }

    /// - Parameter zoomScale: the initial zoom (the owner sets it again whenever the scroll view zooms).
    /// The frame starts at `.zero`: the first `show` decides it.
    init(content: PaperContent, zoomScale: CGFloat = 1) {
        self.content = content
        self.zoomScale = zoomScale
        self.memoPaper = MemoPaperStyle.current
        super.init(frame: .zero)
        // 1.4.2 (§4.3): the settings' choice reaches every paper already made (no redraw is asked here).
        NotificationCenter.default.addObserver(self, selector: #selector(memoPaperDidChange),
                                               name: MemoPaperStyle.didChange, object: nil)
        // 1.7 (§3.10): the items of the pages shown here, and the pictures as they arrive (no redraw is asked here).
        NotificationCenter.default.addObserver(self, selector: #selector(itemsBoardDidChange(_:)),
                                               name: PaperItemsBoard.didChange, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(itemImageDidArrive(_:)),
                                               name: PaperItemImages.didArrive, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(itemImageDidArrive(_:)),
                                               name: PaperItemImages.statusDidChange, object: nil)
        // 1.9: the marks of the pages shown here.
        NotificationCenter.default.addObserver(self, selector: #selector(earlyBoardDidChange(_:)),
                                               name: EarlyMarksBoard.didChange, object: nil)
        isOpaque = true
        backgroundColor = PaperPalette.paper
        contentMode = .redraw
        isUserInteractionEnabled = false
        clipsToBounds = true
        // 1.4 (docs/M7D_CONTRACT.md §4.5, §4.1 #11): the scale is also read again when the display-scale trait
        // changes, not only when the view moves to a window — on iPhone Duo folding can take the window to the
        // other screen without moving it in the hierarchy (§4.9 5; whether the two screens' scales differ is not
        // confirmed, §4.5).
        registerForTraitChanges([UITraitDisplayScale.self]) { (view: PaperView, _: UITraitCollection) in
            view.followDisplayScale()
        }
        // 1.7 (§3.10): a board that already holds an item of this page (no redraw is asked here: the first `show` draws).
        itemsDidChange(redrawing: true)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        return nil
    }

    override func setNeedsDisplay() {
        displayRequestCount += 1
        super.setNeedsDisplay()
        // 1.7 (§3.10, 0q-60): a new picture of the paper needs no mend (`PaperItemsStage.layout`, before the picture is made).
        if itemStage != nil { setNeedsLayout() }
    }

    /// 1.7 (§3.10, 0q-59): the item layers follow the window and the zoom (no redraw of the paper).
    override func layoutSubviews() {
        super.layoutSubviews()
        itemStage?.layout(in: self)
    }

    /// 1.7 (§2.1, §3.10, 0q-53): `PaperItemsBoard.didChange` of this view's board: only when it names a page this view draws
    /// (`shownPageIds`) are the items read again; another page's change asks for nothing (`displayRequestCount` unchanged).
    @objc private func itemsBoardDidChange(_ notification: Notification) {
        guard itemsOverride == nil, (notification.object as AnyObject?) === itemsBoard else { return }
        let changed = notification.userInfo?[PaperItemsBoard.pageIdsKey] as? Set<String> ?? []
        guard !changed.isDisjoint(with: shownPageIds()) else { return }
        itemsDidChange(redrawing: false)
    }

    /// 1.7 (§3.10): a picture arrived (`PaperItemImages.didArrive`, `MediaStore.imageDidArrive`), or the words of a frame
    /// without one changed (`PaperItemImages.statusDidChange`): the item layers take it at the next layout. The paper is not
    /// redrawn (`displayRequestCount` unchanged), and nothing happens without an item shown or for a picture no item here
    /// shows. Posted on the main thread (the source's rule) it is taken at once; from another thread it is taken on the main
    /// thread a moment later (UIKit and the stage are the main thread's).
    @objc private nonisolated func itemImageDidArrive(_ notification: Notification) {
        let sha = notification.userInfo?[PaperItemImages.shaKey] as? String
        if Thread.isMainThread {
            MainActor.assumeIsolated { takeArrivedImage(sha: sha) }
        } else {
            DispatchQueue.main.async { [weak self] in
                MainActor.assumeIsolated { self?.takeArrivedImage(sha: sha) }
            }
        }
    }

    /// `itemImageDidArrive` on the main thread.
    private func takeArrivedImage(sha: String?) {
        guard let stage = itemStage else { return }
        if let sha, !stage.shows(sha: sha) { return }
        setNeedsLayout()
    }

    /// 1.7 (§3.5): the page ids this view draws: the content's page, or every page of the joined window.
    func shownPageIds() -> Set<String> {
        if let span = span {
            return Set(span.pages.map { $0.layout.pageId })
        }
        return [content.layout.pageId]
    }

    /// 1.7 (§3.10, 0q-59): the items of the pages shown here read again (`itemsOverride`, else the board). From none to some
    /// the layers are made and the paper is drawn again without the events that lie on them; from some to none the layers go
    /// and the paper is drawn again whole. When items came, went or moved, the paper's picture stays, and the places of the
    /// events they came to or left are drawn over it (`outdatedPlaces`). `redrawing`: the caller has asked for the redraw
    /// already (the content, the window), so no second one is asked. The layers are laid out at the next layout pass.
    func itemsDidChange(redrawing: Bool) {
        let placements = placedItems()
        itemPlacements = placements
        madeSplit = nil
        // No item: no layer, and `draw` paints the paper whole as before (RI-15 makes the layers even then).
        if placements.isEmpty {
            guard let stage = itemStage else { return }
            stage.detach()
            itemStage = nil
            if !redrawing { setNeedsDisplay() }
            return
        }
        if itemStage == nil {
            itemStage = PaperItemsStage(view: self)
            if !redrawing { setNeedsDisplay() }
        }
        setNeedsLayout()
    }

    /// 1.7 (§3.3, §3.5, §3.10): where the items of the pages shown here lie, in the paper units of this view (the joined
    /// window's: a page's at its slot's x), bottom first on each page (`PaperItems.drawsBefore`). Each item is drawn where
    /// `PaperItems.paperRect(of:layout:)` puts it (moved inside its own page; an item whose cell is not on the layout is not
    /// drawn). None on a year page (no item is pasted there, §1.4).
    func placedItems() -> [PaperItemPlacement] {
        if let span = span {
            var out: [PaperItemPlacement] = []
            for (slot, page) in span.pages.enumerated() {
                out += placements(of: page, slot: slot, x: span.origin(ofSlot: slot))
            }
            return out
        }
        return placements(of: content, slot: 0, x: 0)
    }

    private func placements(of page: PaperContent, slot: Int, x: CGFloat) -> [PaperItemPlacement] {
        guard page.kind != .year else { return [] }
        let layout = page.layout
        let items: [PaperItem]
        if let override = itemsOverride {
            items = override[layout.pageId] ?? []
        } else {
            items = itemsBoard.items(pageId: layout.pageId)
        }
        guard !items.isEmpty else { return [] }
        return items.sorted(by: PaperItems.drawsBefore).compactMap { item in
            guard let rect = PaperItems.paperRect(of: item, layout: layout) else { return nil }
            return PaperItemPlacement(pageId: layout.pageId, slot: slot, item: item, pageRect: rect,
                                      rect: rect.offsetBy(dx: x, dy: 0))
        }
    }

    /// 1.9: `EarlyMarksBoard.didChange` of this view's board, for a page shown here.
    @objc private func earlyBoardDidChange(_ notification: Notification) {
        guard (notification.object as AnyObject?) === earlyBoard else { return }
        let changed = notification.userInfo?[EarlyMarksBoard.pageIdsKey] as? Set<String> ?? []
        guard !changed.isDisjoint(with: shownPageIds()) else { return }
        earlyMarksDidChange()
    }

    /// 1.9: the marks of the pages shown here read again: the layer of the signs comes with the first mark and goes with the last.
    /// The paper is never drawn again for them (`displayRequestCount` unchanged).
    private func earlyMarksDidChange() {
        guard lastShowLive != nil, earlySigns != nil || !earlyBoard.isEmpty else { return }
        var marks: [(mark: EarlyMarks.Mark, pageX: CGFloat)] = []
        if let span = span {
            for (slot, page) in span.pages.enumerated() {
                marks += earlyBoard.marks(pageId: page.layout.pageId).map { ($0, span.origin(ofSlot: slot)) }
            }
        } else {
            marks = earlyBoard.marks(pageId: content.layout.pageId).map { ($0, 0) }
        }
        guard !marks.isEmpty else {
            earlySigns?.layer.removeFromSuperlayer()
            earlySigns = nil
            return
        }
        let signs = earlySigns ?? EarlyMarksLayer()
        if earlySigns == nil {
            earlySigns = signs
            layer.addSublayer(signs.layer)
        }
        signs.set(marks, kind: content.kind)
        signs.follow(self, live: shownLive)
    }

    /// 1.4.2 (§4.3): `MemoPaperStyle.didChange`, posted on the main thread by `MemoPaperStyle.set`: the pattern in force now
    /// (the same one asks for no redraw, `memoPaper`'s `didSet`).
    @objc private func memoPaperDidChange(_ notification: Notification) {
        memoPaper = MemoPaperStyle.current
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if let scale = window?.screen.scale, scale > 0, scale != contentScaleFactor {
            contentScaleFactor = scale
            layer.contentsScale = scale
            setNeedsDisplay()
            // 1.7 (§3.10): the item and events layers take the new scale at the next layout.
            if itemStage != nil { setNeedsLayout() }
            earlySigns?.follow(self, live: shownLive)
        }
    }

    /// 1.4 (§4.5): `didMoveToWindow`'s reading again, on a change of the display-scale trait, from
    /// `traitCollection.displayScale` (not the screen). Nothing when that is the scale the view already has:
    /// entering a window changes the trait too, right after `didMoveToWindow` read the same scale, and a second
    /// redraw would change the count `PaperViewTests` watches (`displayRequestCount`, a file of TESTS_1_3, §5.5).
    /// Nothing either while the view is in no window, as `didMoveToWindow` reads only inside one: a paper that
    /// is never shown keeps the scale its owner gave it (PDFPageRenderer's `dummy` sets its own for the hairline
    /// snapping).
    private func followDisplayScale() {
        guard window != nil else { return }
        let scale = traitCollection.displayScale
        guard scale > 0, scale != contentScaleFactor else { return }
        contentScaleFactor = scale
        layer.contentsScale = scale
        setNeedsDisplay()
        // 1.7 (§3.10): the item and events layers take the new scale at the next layout.
        if itemStage != nil { setNeedsLayout() }
        earlySigns?.follow(self, live: shownLive)
    }

    /// Tells the view what is visible (content coordinates). When the window already holds
    /// `visible` at the same zoom, only `frame.origin` moves (nothing is redrawn). Otherwise the
    /// window becomes `window(for:content:)`, the frame is `(window.origin − visible.origin,
    /// window.size)` and the view is redrawn — once: a zoom change requests the redraw through
    /// `zoomScale`'s `didSet`, and the new window then asks for no second one.
    ///
    /// `live` (M4C_CONTRACT §2.2 F3): the canvas is pinching or bouncing (`Coordinator.isLive`). The
    /// window is neither remade nor redrawn and `zoomScale` is left alone; the window drawn at
    /// `windowZoom` is stretched by s = zoom / windowZoom instead: `bounds.size` stays
    /// `contentWindow.size`, `transform` = scale(s), `center` = (contentWindow.midX × s − visible.minX,
    /// contentWindow.midY × s − visible.minY). Only when `windowZoom > 0 && !contentWindow.isEmpty`
    /// (right after `attach` the window is empty and s would not be finite); otherwise it falls
    /// through to the `live: false` path. `live: false` first puts `transform` back to `.identity`,
    /// then updates `zoomScale` and does the usual work (a zoom that differs from `windowZoom` makes
    /// and draws a new window once).
    func show(visible: CGRect, zoom: CGFloat, contentSize: CGSize, live: Bool = false) {
        defer { screenMoved(to: visible, zoom: zoom, live: live) }
        if live, windowZoom > 0, !contentWindow.isEmpty {
            let s = zoom / windowZoom
            if s.isFinite, s > 0 {
                let stretched = CGAffineTransform(scaleX: s, y: s)
                if transform != stretched {
                    transform = stretched
                }
                let c = CGPoint(x: contentWindow.midX * s - visible.minX, y: contentWindow.midY * s - visible.minY)
                if center != c {
                    center = c
                }
                itemStage?.inCanvas.follow(self)
                return
            }
        }
        if transform != .identity {
            transform = .identity
        }
        var redrawRequested = false
        if zoomScale != zoom {
            zoomScale = zoom // didSet → setNeedsDisplay()
            redrawRequested = true
        }
        let content = CGRect(origin: .zero, size: contentSize)
        let needed = visible.intersection(content)
        if windowZoom == zoom, !contentWindow.isEmpty, !needed.isNull, contentWindow.contains(needed) {
            let origin = CGPoint(x: contentWindow.minX - visible.minX, y: contentWindow.minY - visible.minY)
            if frame.origin != origin {
                frame.origin = origin
            }
            itemStage?.inCanvas.follow(self)
            return
        }
        contentWindow = Self.window(for: visible, content: contentSize)
        windowZoom = zoom
        frame = CGRect(x: contentWindow.minX - visible.minX, y: contentWindow.minY - visible.minY,
                       width: contentWindow.width, height: contentWindow.height)
        if !redrawRequested {
            setNeedsDisplay()
        }
        // 1.7 (§3.10): the item layers follow the new window.
        if itemStage != nil { setNeedsLayout() }
        itemStage?.inCanvas.follow(self)
    }

    /// 1.7 (§3.10, 0q-60): the part of the view the screen shows, as `show` last put it; nil before.
    private(set) var screenPart: CGRect?

    /// True when `place` (in the view) may be on the screen.
    func isOnScreen(_ place: CGRect) -> Bool {
        screenPart?.intersects(place) ?? true
    }

    private func screenMoved(to visible: CGRect, zoom: CGFloat, live: Bool) {
        let s = windowZoom > 0 ? zoom / windowZoom : 1
        let part = CGRect(x: visible.minX / s - contentWindow.minX, y: visible.minY / s - contentWindow.minY, width: visible.width / s, height: visible.height / s)
        screenPart = s.isFinite && s > 0 && !part.isEmpty ? part : nil
        itemStage?.screenMoved(in: self)
        let isFirst = lastShowLive == nil
        lastShowLive = live
        if isFirst {
            earlyMarksDidChange()
        } else {
            earlySigns?.follow(self, live: live)
        }
    }

    /// `visible` grown by half its width to the left and right and half its height above and below
    /// (at most 2 × 2 screens), intersected with `(0, 0, content)`. `.zero` when `visible` is not
    /// finite or empty.
    static func window(for visible: CGRect, content: CGSize) -> CGRect {
        guard visible.minX.isFinite, visible.minY.isFinite, visible.width.isFinite, visible.height.isFinite,
              visible.width > 0, visible.height > 0,
              content.width.isFinite, content.height.isFinite else { return .zero }
        let grown = visible.insetBy(dx: -visible.width / 2, dy: -visible.height / 2)
        let clipped = grown.intersection(CGRect(origin: .zero, size: content))
        guard !clipped.isNull, clipped.width > 0, clipped.height > 0 else { return .zero }
        return clipped
    }

    // Asks for no item's picture: the layers get theirs at layout (RI-16 asks here).
    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let zoom = max(zoomScale, 0.01)

        ctx.saveGState()
        // View coordinates → content coordinates (the window's origin) → paper units.
        ctx.translateBy(x: -contentWindow.minX, y: -contentWindow.minY)
        ctx.scaleBy(x: zoom, y: zoom)
        // The dirty area in paper units; elements outside it are skipped.
        let dirty = CGRect(x: (rect.minX + contentWindow.minX) / zoom, y: (rect.minY + contentWindow.minY) / zoom,
                           width: rect.width / zoom, height: rect.height / zoom)

        // 1.8 (docs/R1_8_CONTRACT.md §3.13): the relief paper's colour; nil (the default) keeps today's.
        if relief != nil {
            ReliefPaper.fillPaper(ctx, dirty: dirty)
        } else {
            ctx.setFillColor(PaperPalette.paper.cgColor)
            ctx.fill(dirty)
        }

        // 1.7 (§3.10, 0q-59): with items shown, the paper and the events no item touches; the rest are the layers above.
        drawnSplit = itemStage == nil ? nil : eventsSplit()
        if itemStage != nil {
            drawPaperPart(in: ctx, dirty: dirty, zoom: zoom)
            ctx.restoreGState()
            return
        }

        if let span = span {
            Self.drawSpan(span, in: ctx, dirty: dirty, zoom: zoom, view: self)
            ctx.restoreGState()
            return
        }

        switch content {
        case .month(let month):
            MonthPaper.draw(month, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case .week(let week):
            WeekPaper.draw(week, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case .day(let day):
            DayPaper.draw(day, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case .year(let year):
            YearPaper.draw(year, in: ctx, dirty: dirty, zoom: zoom, view: self)
        }

        ctx.restoreGState()
    }

    /// 1.3 (§3.8): the pages of `span` into `ctx` (already in paper units of the window): for each page whose
    /// rectangle `[x, x + pageWidth] × [0, its height]` meets `dirty`, the context cut to that rectangle and
    /// moved to the page's x, then the page kind's renderer with the dirty part in the page's own
    /// coordinates. So nothing of a page (a now line's dot, a label) reaches its neighbour, and below a
    /// shorter page there is the paper colour `draw` laid. A window of one page is neither cut nor moved: the
    /// renderer gets `dirty` itself, the very drawing of `content` (the tests compare the pixels).
    static func drawSpan(_ span: PaperSpan, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        let joined = span.pages.count > 1
        for (slot, page) in span.pages.enumerated() {
            let x = span.origin(ofSlot: slot)
            let rect = CGRect(x: x, y: 0, width: span.pageWidth, height: page.size.height)
            let part = rect.intersection(dirty)
            guard !part.isNull, part.width > 0, part.height > 0 else { continue }
            ctx.saveGState()
            if joined {
                ctx.clip(to: rect)
                ctx.translateBy(x: x, y: 0)
            }
            let local = joined ? part.offsetBy(dx: -x, dy: 0) : dirty
            switch page {
            case .month(let month):
                MonthPaper.draw(month, in: ctx, dirty: local, zoom: zoom, view: view)
            case .week(let week):
                WeekPaper.draw(week, in: ctx, dirty: local, zoom: zoom, view: view)
            case .day(let day):
                DayPaper.draw(day, in: ctx, dirty: local, zoom: zoom, view: view)
            case .year(let year):
                YearPaper.draw(year, in: ctx, dirty: local, zoom: zoom, view: view)
            }
            ctx.restoreGState()
        }
        if joined, span.kind == .month {
            drawMonthBoundaries(span, in: ctx, dirty: dirty, zoom: zoom)
        }
    }

    /// 1.7 (§3.10, 0q-59): which part of a page `drawPart` draws: the paper, or the events and the now line no item touches.
    private enum PagePart {
        case paper, events
    }

    /// 1.7 (§3.10, 0q-59): the events of the pages shown here, those that items touch apart from the others.
    func eventsSplit() -> PaperEventsSplit {
        let zoom = max(zoomScale, 0.01)
        if let made = madeSplit, made.zoom == zoom { return made }
        let split: PaperEventsSplit
        if let span = span {
            split = PaperEventsSplit(pages: span.pages.enumerated().map { ($0.element, span.origin(ofSlot: $0.offset)) },
                                     joined: span.pages.count > 1, pageWidth: span.pageWidth, items: itemPlacements, zoom: zoom, relief: relief)
        } else {
            split = PaperEventsSplit(pages: [(content, 0)], joined: false, pageWidth: content.size.width, items: itemPlacements, zoom: zoom, relief: relief)
        }
        madeSplit = split
        return split
    }

    /// 1.7 (§3.10, 0q-60): the places (in the view) of the events that items came to or left since the paper's picture was made:
    /// they are above the items now, or back in the paper. None while the paper is to be drawn again anyway. `PaperMendLayer`
    /// draws them, not `setNeedsDisplay(_:)`: UIKit gives `draw` the whole view for any part of it (seen on iOS 27.2), and
    /// every word of the window was set again for one event.
    func outdatedPlaces() -> [CGRect] {
        guard let drawn = drawnSplit, !layer.needsDisplay() else { return [] }
        let now = eventsSplit()
        guard drawn.zoom == now.zoom else { return [] }
        return (drawn.lifted.filter { now.lifted[$0.key] == nil }.map(\.value) + now.lifted.filter { drawn.lifted[$0.key] == nil }.map(\.value))
            .map(placeInView)
    }

    /// Where `rect` (paper units of the window's pages) lies in the view.
    func placeInView(_ rect: CGRect) -> CGRect {
        let zoom = max(zoomScale, 0.01)
        return CGRect(x: rect.minX * zoom - contentWindow.minX, y: rect.minY * zoom - contentWindow.minY, width: rect.width * zoom, height: rect.height * zoom)
    }

    /// 1.7 (§3.10, 0q-59): the view's own part of `draw` while items show (`ctx` already in paper units of the window): the
    /// paper and the events no item touches.
    func drawPaperPart(in ctx: CGContext, dirty: CGRect, zoom: CGFloat) {
        drawPart(.paper, in: ctx, dirty: dirty, zoom: zoom)
        drawPart(.events, in: ctx, dirty: dirty, zoom: zoom)
    }

    /// 1.7: `draw`'s page (or `drawSpan`'s pages, each cut to its rectangle and moved to its slot as there) through the part's
    /// function of each renderer (`drawPaper` / `drawEvents`); the joined months' strong lines go with the paper. A year page
    /// (no item) is drawn whole with the paper.
    private func drawPart(_ part: PagePart, in ctx: CGContext, dirty: CGRect, zoom: CGFloat) {
        guard let span = span else {
            drawPage(part == .events ? eventsSplit().paper[0] : content, part: part, in: ctx, dirty: dirty, zoom: zoom)
            return
        }
        let joined = span.pages.count > 1
        let events = part == .events ? eventsSplit().paper : []
        for (slot, page) in span.pages.enumerated() {
            let x = span.origin(ofSlot: slot)
            let rect = CGRect(x: x, y: 0, width: span.pageWidth, height: page.size.height)
            let piece = rect.intersection(dirty)
            guard !piece.isNull, piece.width > 0, piece.height > 0 else { continue }
            ctx.saveGState()
            if joined {
                ctx.clip(to: rect)
                ctx.translateBy(x: x, y: 0)
            }
            let local = joined ? piece.offsetBy(dx: -x, dy: 0) : dirty
            drawPage(part == .events ? events[slot] : page, part: part, in: ctx, dirty: local, zoom: zoom)
            ctx.restoreGState()
        }
        if part == .paper, joined, span.kind == .month {
            Self.drawMonthBoundaries(span, in: ctx, dirty: dirty, zoom: zoom)
        }
    }

    private func drawPage(_ page: PaperContent, part: PagePart, in ctx: CGContext, dirty: CGRect, zoom: CGFloat) {
        switch (page, part) {
        case (.month(let month), .paper):
            MonthPaper.drawPaper(month, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.month(let month), .events):
            MonthPaper.drawEvents(month, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.week(let week), .paper):
            WeekPaper.drawPaper(week, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.week(let week), .events):
            WeekPaper.drawEvents(week, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.day(let day), .paper):
            DayPaper.drawPaper(day, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.day(let day), .events):
            DayPaper.drawEvents(day, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.year(let year), .paper):
            YearPaper.draw(year, in: ctx, dirty: dirty, zoom: zoom, view: self)
        case (.year, .events):
            break
        }
    }

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §4.3, 0g-13): the width (pt on the screen) of the strong line between two joined months.
    static let monthBoundaryPoints: CGFloat = 2

    /// 1.4.3 (§4.3, 0g-13): where the strong line between two joined months stands (lu of the window): one per boundary,
    /// x = k × 1,400 for k = 1 … pages − 1, from the top of the grid down to the higher of the two pages' separator lines
    /// (`memo.minY`; the same on both sides when the months line up, ア and イ; the shorter one's with ウ or a month that
    /// cannot reach the floor, §4.1 4), never into the memo band (it runs on as one band). None for a window of one page
    /// or of another kind (the one page and a page alone keep 1.4.2's pixels; the year has its date column instead).
    static func monthBoundaries(of span: PaperSpan) -> [(x: CGFloat, top: CGFloat, bottom: CGFloat)] {
        guard span.kind == .month, span.pages.count > 1 else { return [] }
        var lines: [(x: CGFloat, top: CGFloat, bottom: CGFloat)] = []
        for slot in 1..<span.pages.count {
            guard case .month(let left) = span.pages[slot - 1], case .month(let right) = span.pages[slot] else { continue }
            let top = min(left.layout.rows.first?.frame.minY ?? 0, right.layout.rows.first?.frame.minY ?? 0)
            let bottom = min(left.layout.memo.minY, right.layout.memo.minY)
            guard bottom > top else { continue }
            lines.append((span.origin(ofSlot: slot), top, bottom))
        }
        return lines
    }

    /// The month boundaries of `span` into `ctx` (paper units of the window), `monthBoundaryPoints` wide on the screen at
    /// `zoom`, in `PaperPalette.lineStrong`, drawn over both pages' edges after the pages (each page is cut to its own
    /// rectangle, so a line drawn with a page would be half hidden by its neighbour).
    private static func drawMonthBoundaries(_ span: PaperSpan, in ctx: CGContext, dirty: CGRect, zoom: CGFloat) {
        let width = monthBoundaryPoints / max(zoom, 0.01)
        ctx.saveGState()
        ctx.setFillColor(PaperPalette.lineStrong.cgColor)
        for line in monthBoundaries(of: span) {
            let rect = CGRect(x: line.x - width / 2, y: line.top, width: width, height: line.bottom - line.top)
            guard rect.intersects(dirty) else { continue }
            ctx.fill(rect)
        }
        ctx.restoreGState()
    }
}
