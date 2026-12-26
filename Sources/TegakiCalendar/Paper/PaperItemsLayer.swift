import InkModel
import Layout
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §2, §3.3, §3.10, §3.19; 0q-17, 0q-21, 0q-59, 0q-61, 0q-64, 0q-69, 0q-70, 0q-71): the items
// (photos, PDFs, text labels) on the paper.
//
// - The screen (0q-59): a paper that shows items is three parts inside its `PaperView` — the view's own `draw` paints the
//   paper and the events no item touches, the child layer `itemsLayer` holds one `CALayer` per item in the order (t, id)
//   (`PaperItems.drawsBefore`), and the child layer `eventsLayer` above it holds the events (and the now line) that items
//   touch, each in a small picture made with the renderers' own code (`PaperEventsPiece`, `MonthPaper.drawEvents` …). Under
//   the items, `mendsLayer` holds the places of the paper that a moved item changed (`PaperMendLayer`). A paper without
//   items makes no layer at all and is 1.6.1's picture (RI-15). The handwriting (the frozen `PKCanvasView`) stays above the
//   `PaperView`.
// - The page's PDF (CPU, `PDFPageRenderer`): the same order — paper, items (`PaperItemsCPU`), events with the underlay,
//   handwriting — the photos made smaller to their frame × 2 px/pt and written as JPEG (0q-64).
// - Nothing here decodes a picture file (`ItemWiringTests`: only `Media/` does). The pictures come from a
//   `PaperItemImageSource` (the media store, `MediaStore.image(sha:pixels:)` / `loadImage`), asked outside `draw`.

// MARK: - Pictures

/// What the paper shows for a photo or a PDF whose picture is not in memory (§3.7, §3.10).
enum PaperItemImageStatus: Equatable, Sendable {
    /// On this device and being decoded: the frame and the mark, no words (the picture follows in a moment).
    case loading
    /// Neither the body nor the thumbnail is on this device yet: the frame, the mark and 「まだ届いていません」. Also after the
    /// first empty answers of iCloud: a page often comes before its photo.
    case notArrived
    /// Asked for long enough and not in iCloud either (`MediaStore.isMissingInCloud`): the frame, the mark and 「元の写真が
    /// iCloud にありません」.
    case missingInCloud
}

/// 1.7 (§2.1): where the paper takes the pictures of its items — the media store (`MediaStore`, role M, conforms; the screen
/// sets `PaperItemImages.source` at the start), the screenshot mode's store, or a test's.
///
/// The rules a source keeps (§3.10, 0q-61, 0q-62), so that the paper neither waits nor asks without end:
/// - Everything here is called on the main thread (the type is `@MainActor`). `PaperItemImages.didArrive` is posted on the
///   main thread too, and only once the picture is held, so that the next `image(sha:pixels:)` at the same size gives it.
///   (A post from another thread still reaches the paper on the main thread — `PaperView` hops there — but a source should
///   not rely on that.)
/// - `pixels` is a whole number of px for the long side, from `PaperImageBudget.pixels` (the sum over the window stays within
///   the 64 MB memory, so the window's pictures all fit at once). At or below `PaperImageBudget.thumbnailPixels` the
///   picture is decoded from the 512 px thumbnail, made smaller to `pixels` when that is smaller (§3.6, §3.10).
/// - A held picture of at least `pixels` on its long side is given at once. A decode that cannot reach `pixels` (the
///   original is smaller) is held as the whole picture (`PaperImageCache.insert(_:sha:whole:)`) and given for any bigger
///   ask, never decoded again for it.
/// - One decode in flight per sha: asking again while it runs starts no second one.
@MainActor
protocol PaperItemImageSource: AnyObject {
    /// The picture of `sha` when it is in memory at about `pixels` px on its long side (`PaperImageBudget`), else nil — and
    /// then it is decoded behind (or fetched) and `PaperItemImages.didArrive` is posted when it is ready. Never decodes on the
    /// caller's thread.
    func image(sha: String, pixels: CGFloat) -> CGImage?
    /// The same memory, waited for (the page's PDF, the big view, the export). `fetchBody`: fetch the body when it is not on
    /// this device; without it (offline) the thumbnail, and nil when there is neither.
    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage?
    /// What to show while `image` gives nil. The default is `.loading` (the frame and the mark, no words): a source says
    /// `.notArrived` or `.missingInCloud` only when it knows the picture is not on this device.
    func status(sha: String) -> PaperItemImageStatus
}

extension PaperItemImageSource {
    func status(sha: String) -> PaperItemImageStatus { .loading }
}

/// 1.7 (§2.1, §3.10): the paper's door to the pictures.
@MainActor
enum PaperItemImages {
    /// The source every paper uses unless its own `PaperView.itemImageSource` is set. nil (not wired yet, the unit tests):
    /// every photo and PDF shows its frame.
    static var source: (any PaperItemImageSource)?

    /// Posted on the main thread when a picture asked through `image(sha:pixels:)` is ready and held (`userInfo[shaKey]`:
    /// its sha, optional). The media store's `MediaStore.imageDidArrive` is this name, so the paper takes it without knowing
    /// the store. `PaperView` takes it on the main thread whatever thread posted it.
    nonisolated static let didArrive = Notification.Name("MediaStore.imageDidArrive")
    /// The key of `didArrive`'s sha.
    nonisolated static let shaKey = "sha"
    /// Posted on the main thread when what the source says of a picture it does not give changed (`status(sha:)`: the words in
    /// the frame), or its file came (`userInfo[shaKey]`). `MediaStore.statusDidChange` is this name.
    nonisolated static let statusDidChange = Notification.Name("MediaStore.statusDidChange")

    /// How many pictures the paper has asked for (RI-16: `PaperItemsDrawTests` sees that `draw` asks for none).
    private(set) static var requestCount = 0

    /// The one way the paper asks for a picture (from the layout of the item layers, never from `draw`).
    static func image(sha: String, pixels: CGFloat, source: (any PaperItemImageSource)?) -> CGImage? {
        requestCount += 1
        return source?.image(sha: sha, pixels: pixels)
    }
}

/// 1.7 (§3.10, 0q-61): how many pixels a picture is decoded at. The memory of decoded pictures holds at most `bytes` (64 MB,
/// 4 bytes a pixel); each picture of the window gets an equal share of it and at most what it covers on the screen (zoom ×
/// the screen's scale). Decided again once the zoom settles (the layout of the layers runs only then: a pinch stretches the
/// window, `PaperView.show(live:)`).
///
/// The sum over the window always stays within `bytes` (§3.10: 「合計はいつも 64 MB 以下」), also with more than 64
/// pictures over a joined window (up to 3 × 30): the share is a square of the share's area, so a picture of any ratio
/// decoded with that long side fits it, and a share below the 512 px thumbnail is the thumbnail made smaller to the share
/// (「縮小版で描く」: the thumbnail is what is decoded, `decodesFromThumbnail`), not the whole 512 px. Otherwise the window's
/// pictures would push one another out of the memory and be decoded again without end.
enum PaperImageBudget {
    /// The memory of the decoded pictures (64 MB).
    static let bytes = 64 * 1024 * 1024
    /// The long side of the thumbnail (§3.6).
    static let thumbnailPixels: CGFloat = 512

    /// The long side, in whole px, to decode a picture at that covers `screenPixels` (width × height in px) on the screen
    /// while `visibleItems` pictures are over the window: the smaller of the screen's long side (rounded up) and the share's
    /// side (the square root of `bytes / 4 / visibleItems`, rounded down). Always at least 1. A whole number, so a picture
    /// decoded at it is found again at it (`PaperImageCache.image(sha:pixels:)`).
    static func pixels(screenPixels: CGSize, visibleItems: Int) -> CGFloat {
        let w = max(1, screenPixels.width.isFinite ? screenPixels.width : 1)
        let h = max(1, screenPixels.height.isFinite ? screenPixels.height : 1)
        let long = max(w, h).rounded(.up)
        return max(1, min(long, shareSide(visibleItems: visibleItems)))
    }

    /// The share's side in whole px: a picture whose long side is at most this costs at most `bytes / visibleItems`.
    static func shareSide(visibleItems: Int) -> CGFloat {
        let share = CGFloat(bytes) / 4 / CGFloat(max(1, visibleItems))
        return max(1, share.squareRoot().rounded(.down))
    }

    /// True when a picture asked at `pixels` is decoded from the 512 px thumbnail (made smaller when `pixels` is smaller),
    /// not from the body (§3.6, §3.10).
    static func decodesFromThumbnail(pixels: CGFloat) -> Bool {
        pixels <= thumbnailPixels
    }

    /// The bytes of a decoded picture as the memory counts them: its pixels × the bytes of a pixel (4 for the baked
    /// pictures, §3.8; the contract's 64 MB ÷ 4 bytes).
    static func cost(of image: CGImage) -> Int {
        image.width * image.height * max(4, image.bitsPerPixel / 8)
    }
}

/// 1.7 (§3.10, 0q-61): the memory of decoded pictures, for the media store to hold (one per app): at most `limit` bytes
/// (64 MB), the least recently used first out, emptied on a memory warning. One picture per sha (a bigger decode replaces a
/// smaller one). It never decodes: the store puts what it baked (§3.8, 0q-62).
@MainActor
final class PaperImageCache {
    let limit: Int
    private struct Entry {
        var image: CGImage
        var cost: Int
        var used: UInt64
        /// The picture at the original's own size: it serves any bigger ask.
        var whole: Bool
    }
    private var entries: [String: Entry] = [:]
    private var clock: UInt64 = 0
    private(set) var totalCost = 0
    private let center: NotificationCenter
    private var warning: NSObjectProtocol?

    /// `center`: where the memory warning (`UIApplication.didReceiveMemoryWarningNotification`) is heard (the tests hand
    /// their own, so the app's other observers are not woken).
    init(limit: Int = PaperImageBudget.bytes, followsMemoryWarnings: Bool = true, center: NotificationCenter = .default) {
        self.limit = max(0, limit)
        self.center = center
        if followsMemoryWarnings {
            warning = center.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification,
                                         object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.handleMemoryWarning() }
            }
        }
    }

    deinit {
        if let warning { center.removeObserver(warning) }
    }

    /// A memory warning: everything goes (§3.10).
    func handleMemoryWarning() {
        removeAll()
    }

    /// The picture of `sha` when it is held at `pixels` px on its long side or more, or held whole (marked as just used);
    /// else nil.
    func image(sha: String, pixels: CGFloat) -> CGImage? {
        guard var entry = entries[sha],
              entry.whole || CGFloat(max(entry.image.width, entry.image.height)) + 0.5 >= pixels else { return nil }
        clock += 1
        entry.used = clock
        entries[sha] = entry
        return entry.image
    }

    /// The picture of `sha` held at any size (to keep showing while a sharper one is decoded); nil when none.
    func anyImage(sha: String) -> CGImage? {
        entries[sha]?.image
    }

    /// Holds `image` as the picture of `sha` (replacing the one held), then lets the least recently used go until the total
    /// is at most `limit`. A picture bigger than `limit` is not held. `whole`: the decode could not be bigger (the original
    /// is smaller than the size asked), so this picture serves any bigger ask and is not decoded again for it.
    func insert(_ image: CGImage, sha: String, whole: Bool = false) {
        let cost = PaperImageBudget.cost(of: image)
        if let old = entries.removeValue(forKey: sha) {
            totalCost -= old.cost
        }
        guard cost <= limit else { return }
        clock += 1
        entries[sha] = Entry(image: image, cost: cost, used: clock, whole: whole)
        totalCost += cost
        while totalCost > limit, let oldest = entries.min(by: { $0.value.used < $1.value.used }) {
            entries.removeValue(forKey: oldest.key)
            totalCost -= oldest.value.cost
        }
    }

    /// Lets the picture of `sha` go.
    func remove(sha: String) {
        if let old = entries.removeValue(forKey: sha) {
            totalCost -= old.cost
        }
    }

    /// Empties the memory (a memory warning, 全て消す).
    func removeAll() {
        entries = [:]
        totalCost = 0
    }

    /// How many pictures are held.
    var count: Int { entries.count }
}

// MARK: - Where the items lie

/// 1.7 (§3.5, §3.10): one item placed on a paper view: its page (`pageId`, the slot of the joined window), where it is drawn
/// in its page's paper units (`pageRect`, `PaperItems.paperRect(of:layout:)`: moved inside its page) and in the view's paper
/// units (`rect`: the page's at its slot's x).
struct PaperItemPlacement: Equatable {
    let pageId: String
    let slot: Int
    let item: PaperItem
    let pageRect: CGRect
    let rect: CGRect

    /// The key of the item's layer: the page and the item's id.
    var key: String { pageId + "#" + item.id }
}

/// 1.7 (§3.3, 0q-46, 0q-52): how deep the growing memo needs to be with the items in it.
enum PaperItemsGrowth {
    /// The screen's bottoms (cell-relative) for the layout: `page.inkBottoms()` (the strokes, frozen) with the week's and the
    /// day's free memo (`extra`) as deep as the deeper of its handwriting and its items (the stored rects, `rect.maxY`). The
    /// month's memo and the year do not grow on the screen (1.4.4): their bottoms are the handwriting's. The screen passes this
    /// where it passes `page.inkBottoms()` today (`CalendarRootScreen.makePaper`, `SpanSession`; role G wires it).
    static func screenBottoms(of page: InkPage, kind: PageKind) -> [CellKey: CGFloat] {
        var bottoms = page.inkBottoms()
        switch kind {
        case .week, .day:
            let tail = CellKey.extra.raw
            if let items = PaperItems.items(in: page).filter({ $0.cell == tail }).map(\.rect.maxY).max() {
                bottoms[.extra] = max(bottoms[.extra] ?? 0, max(0, items))
            }
        case .month, .year:
            break
        }
        return bottoms
    }

    /// The page's PDF's `itemBottoms` (`PDFPageRenderer`): the items' bottom in the growing memo (the month's `memo`, the
    /// week's and the day's `extra`) by `PaperItems.bottom(of:layout:)`; nil when there is none.
    static func pdfBottoms(of page: InkPage, layout: any PageLayout) -> [CellKey: CGFloat]? {
        guard let bottom = PaperItems.bottom(of: page, layout: layout) else { return nil }
        switch layout.kind {
        case .month: return [.memo: bottom]
        case .week, .day: return [.extra: bottom]
        case .year: return nil
        }
    }
}

// MARK: - The look (§3.10)

/// 1.7 (§3.10, 0q-21, 0q-69, 0q-71): the colours and sizes of the items, in lu.
enum PaperItemStyle {
    /// The photo's and the PDF's white border.
    static let border: CGFloat = 3
    /// The corner of a photo, a PDF and a label.
    static let corner: CGFloat = 2
    /// The warm shadow: colour, opacity, blur and the offset down (lu).
    static let shadowColor = UIColor(red: 0.36, green: 0.27, blue: 0.16, alpha: 1)
    static let shadowOpacity: Float = 0.22
    static let shadowBlur: CGFloat = 2.5
    static let shadowOffset: CGFloat = 1
    /// The frame of a picture that has not arrived (#e6e2da, 1 lu, dashed) and the grey of its mark and words and of the
    /// PDF's badge (#5f5a52: 6.73:1 on the paper, 0q-71).
    static let frameHex = "#e6e2da"
    static let greyHex = "#5f5a52"
    static let badgeHex = "#ffffff"
    static let frame = PaperPalette.color(hex: frameHex)
    static let grey = PaperPalette.color(hex: greyHex)
    static let badge = PaperPalette.color(hex: badgeHex)
    /// The label's words (#3a3226), its default width (a month cell, 192 lu) and its padding (6 lu), its darker bottom edge
    /// (1 lu).
    static let labelTextHex = "#3a3226"
    static let labelText = PaperPalette.color(hex: labelTextHex)
    static let labelWidth: CGFloat = 192
    static let labelPadding: CGFloat = 6
    static let labelEdge: CGFloat = 1
    /// The paper's colour laid under an event where it meets an item (0q-70).
    static let underlayAlpha: CGFloat = 0.85

    /// The face of a label of `color` (the table of §3.10).
    static func faceHex(_ color: LabelColor) -> String {
        switch color {
        case .yellow: return "#f6ecc9"
        case .rose: return "#f4dcd8"
        case .sage: return "#e0e9d4"
        case .sky: return "#d9e7f1"
        case .stone: return "#e8e4dc"
        }
    }

    /// The darker bottom edge of a label of `color`.
    static func edgeHex(_ color: LabelColor) -> String {
        switch color {
        case .yellow: return "#e3cf98"
        case .rose: return "#ddb3ad"
        case .sage: return "#b9c9a6"
        case .sky: return "#adc5d9"
        case .stone: return "#c8c1b4"
        }
    }

    static func face(_ color: LabelColor) -> UIColor { PaperPalette.color(hex: faceHex(color)) }
    static func edge(_ color: LabelColor) -> UIColor { PaperPalette.color(hex: edgeHex(color)) }

    /// The WCAG contrast ratio of two opaque colours (`PaperPalette.readableText`'s luminance).
    static func contrast(_ a: UIColor, _ b: UIColor) -> CGFloat {
        func luminance(_ c: UIColor) -> CGFloat {
            var r: CGFloat = 0, g: CGFloat = 0, bl: CGFloat = 0, al: CGFloat = 0
            c.getRed(&r, green: &g, blue: &bl, alpha: &al)
            func channel(_ v: CGFloat) -> CGFloat { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
            return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(bl)
        }
        let la = luminance(a), lb = luminance(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }
}

/// 1.7 (§3.10, 0q-69): the words of a text label — the system font (Japanese in Hiragino), 12 / 16 / 22 lu
/// (`LabelSize`), from the top left, wrapped, upright.
enum PaperLabelText {
    static func font(_ size: LabelSize) -> UIFont {
        UIFont.systemFont(ofSize: CGFloat(size.lu), weight: .regular)
    }

    static func attributed(_ text: String, size: LabelSize) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping
        return NSAttributedString(string: text, attributes: [
            .font: font(size),
            .foregroundColor: PaperItemStyle.labelText,
            .paragraphStyle: paragraph,
        ])
    }

    /// The height (lu) a label `width` lu wide needs for `text` at `size`: the wrapped lines (at least one) with the padding
    /// above and below and the bottom edge. The sheet (role G) gives a new label this height.
    static func height(text: String, width: CGFloat = PaperItemStyle.labelWidth, size: LabelSize) -> CGFloat {
        let pad = PaperItemStyle.labelPadding
        let inner = max(1, width - 2 * pad)
        let line = font(size).lineHeight
        let measured = text.isEmpty ? line : attributed(text, size: size)
            .boundingRect(with: CGSize(width: inner, height: .greatestFiniteMagnitude),
                          options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
        return ceil(max(line, measured)) + 2 * pad + PaperItemStyle.labelEdge
    }
}

// MARK: - Drawing in lu (the layers' `draw(in:)` and the PDF share it)

/// 1.7 (§3.10): the parts of an item drawn with CoreGraphics in paper units, into the current UIKit context (the layers push
/// theirs): the label, the frame of a picture that has not arrived, and the PDF's badge.
enum PaperItemDrawing {
    /// A text label in `rect`: the face (2 lu corners), the 1 lu darker bottom edge, the words from the top left inside the
    /// 6 lu padding, cut at the label's bottom.
    static func drawLabel(_ item: PaperItem, in rect: CGRect, ctx: CGContext) {
        let color = item.labelColor
        let path = UIBezierPath(roundedRect: rect, cornerRadius: PaperItemStyle.corner).cgPath
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()
        ctx.setFillColor(PaperItemStyle.face(color).cgColor)
        ctx.fill(rect)
        ctx.setFillColor(PaperItemStyle.edge(color).cgColor)
        ctx.fill(CGRect(x: rect.minX, y: rect.maxY - PaperItemStyle.labelEdge, width: rect.width, height: PaperItemStyle.labelEdge))
        let pad = PaperItemStyle.labelPadding
        let inner = CGRect(x: rect.minX + pad, y: rect.minY + pad, width: rect.width - 2 * pad,
                           height: rect.height - 2 * pad - PaperItemStyle.labelEdge)
        if let text = item.text, !text.isEmpty, inner.width > 0, inner.height > 0 {
            ctx.clip(to: inner)
            PaperLabelText.attributed(text, size: item.labelSize)
                .draw(with: inner, options: [.usesLineFragmentOrigin, .usesFontLeading, .truncatesLastVisibleLine], context: nil)
        }
        ctx.restoreGState()
    }

    /// The smallest words an item shows on the screen (pt): on an overview the PDF's badge and the frame's words are drawn this
    /// big whatever the zoom, and where they do not fit a sign without words stands for them. The page's PDF knows no zoom.
    static let minScreenWords: CGFloat = 9

    /// What the frame of a picture that is not here shows, in units `unit` lu long (1 on the paper).
    struct Placeholder: Equatable {
        var symbol: String
        var mark: CGRect
        /// The words below the mark and their line; nil: there is no room for them (or nothing to say).
        var words: String?
        var line: CGRect = .zero
        var unit: CGFloat = 1

        static let font = UIFont.systemFont(ofSize: 12, weight: .regular)
    }

    /// The mark (a photo or a document) in the middle of `rect` (lu) and, when there is room, the words of `status` below it.
    /// `zoom`: on the screen (nil: the page's PDF) the words are as large as the frame takes them, up to the paper's size, and
    /// never smaller than `minScreenWords`; where they do not fit, a cloud (`placeholderSign`) stands in the mark's place.
    static func placeholder(_ kind: PaperItemKind, status: PaperItemImageStatus, in rect: CGRect, zoom: CGFloat? = nil) -> Placeholder {
        let font = Placeholder.font
        let words = placeholderWords(kind, status: status)
        let wide = words.map { PaperText.width(of: $0, font: font) + 12 }
        let unit = zoom.map { max(minScreenWords / (font.pointSize * max($0, 0.01)), min(1, rect.width / (wide ?? 1))) } ?? 1
        let box = CGRect(x: rect.minX / unit, y: rect.minY / unit, width: rect.width / unit, height: rect.height / unit)
        let side = min(box.width, box.height)
        var markSize = min(28, max(6, side * 0.3))
        var symbol = kind == .pdf ? "doc" : "photo"
        if let words, let wide, wide <= box.width + 0.01, box.height >= markSize + font.lineHeight + 16 {
            let markY = box.midY - (markSize + font.lineHeight + 4) / 2
            return Placeholder(symbol: symbol, mark: CGRect(x: box.midX - markSize / 2, y: markY, width: markSize, height: markSize),
                               words: words, line: CGRect(x: box.minX + 6, y: markY + markSize + 4, width: box.width - 12, height: font.lineHeight),
                               unit: unit)
        }
        if zoom != nil, let sign = placeholderSign(status) {
            symbol = sign
            markSize = max(markSize, min(15, side * 0.6))
        }
        return Placeholder(symbol: symbol, mark: CGRect(x: box.midX - markSize / 2, y: box.midY - markSize / 2, width: markSize, height: markSize),
                           words: nil, unit: unit)
    }

    /// Where the mark and the words of `shown` are drawn (lu), with a little room around them.
    static func placeholderBox(_ shown: Placeholder) -> CGRect {
        // The cloud, the widest mark, is less than twice as wide as it is high.
        var box = shown.mark.insetBy(dx: -shown.mark.width / 2, dy: -2)
        if let words = shown.words {
            let free = shown.line.width - PaperText.width(of: words, font: Placeholder.font)
            box = box.union(shown.line.insetBy(dx: max(0, free / 2 - 2), dy: -2))
        }
        return CGRect(x: box.minX * shown.unit, y: box.minY * shown.unit, width: box.width * shown.unit, height: box.height * shown.unit)
    }

    /// A photo or a PDF whose picture is not here: the paper's colour, a 1 lu dashed frame (#e6e2da), and in the grey the mark and
    /// the words of `placeholder`.
    static func drawPlaceholder(_ kind: PaperItemKind, status: PaperItemImageStatus, in rect: CGRect, ctx: CGContext, zoom: CGFloat? = nil) {
        ctx.saveGState()
        ctx.setFillColor(PaperPalette.paper.cgColor)
        ctx.fill(rect)
        ctx.setStrokeColor(PaperItemStyle.frame.cgColor)
        ctx.setLineWidth(1)
        ctx.setLineDash(phase: 0, lengths: [4, 3])
        ctx.stroke(rect.insetBy(dx: 0.5, dy: 0.5))
        ctx.setLineDash(phase: 0, lengths: [])
        let shown = placeholder(kind, status: status, in: rect, zoom: zoom)
        if shown.unit != 1 { ctx.scaleBy(x: shown.unit, y: shown.unit) }
        let config = UIImage.SymbolConfiguration(pointSize: shown.mark.height, weight: .regular)
        if let mark = UIImage(systemName: shown.symbol, withConfiguration: config)?
            .withTintColor(PaperItemStyle.grey, renderingMode: .alwaysOriginal) {
            let w = shown.mark.height * mark.size.width / max(1, mark.size.height)
            mark.draw(in: CGRect(x: shown.mark.midX - w / 2, y: shown.mark.minY, width: w, height: shown.mark.height))
        }
        if let words = shown.words {
            PaperText.drawLine(words, in: shown.line, font: Placeholder.font, color: PaperItemStyle.grey, alignment: .center)
        }
        ctx.restoreGState()
    }

    /// The words of `status` under the mark (nil: none while loading). A PDF names the PDF, not the photo (D2's X2):
    /// 「元の PDF が iCloud にありません」 (`item.missingInCloud.pdf`); a photo 「元の写真が iCloud にありません」.
    static func placeholderWords(_ kind: PaperItemKind, status: PaperItemImageStatus) -> String? {
        switch status {
        case .loading: return nil
        case .notArrived: return L.text("item.notArrived")
        case .missingInCloud: return kind == .pdf ? L.text("item.missingInCloud.pdf") : L.text("item.missingInCloud")
        }
    }

    /// The sign that stands for the words of `status` where they do not fit on the screen (nil: no words, no sign): a cloud
    /// the picture still comes from, a cloud that does not have it.
    static func placeholderSign(_ status: PaperItemImageStatus) -> String? {
        switch status {
        case .loading: return nil
        case .notArrived: return "icloud.and.arrow.down"
        case .missingInCloud: return "exclamationmark.icloud"
        }
    }

    /// The words of a PDF's badge: 「PDF・12」 (`item.pdfBadge` with the page count), 「PDF」 when the count is not known.
    static func badgeText(_ item: PaperItem) -> String {
        guard let pages = item.pages else { return "PDF" }
        return L.format("item.pdfBadge", L.count(pages))
    }

    static let badgeFont = UIFont.systemFont(ofSize: 11, weight: .semibold)

    /// The badge's rectangle in the top right of a PDF item at `rect` (inside the white border, 6 lu in); nil when the item
    /// is too small to carry it.
    static func badgeRect(_ item: PaperItem, in rect: CGRect) -> CGRect? {
        let text = badgeText(item)
        let w = PaperText.width(of: text, font: badgeFont) + 10
        let h = badgeFont.lineHeight + 4
        let inset = PaperItemStyle.border + 6
        guard rect.width >= w + 2 * inset, rect.height >= h + 2 * inset else { return nil }
        return CGRect(x: rect.maxX - inset - w, y: rect.minY + inset, width: w, height: h)
    }

    /// The badge in `rect` (its own rectangle): white (#ffffff) with 3 lu corners, the words in the grey (#5f5a52).
    static func drawBadge(_ item: PaperItem, in rect: CGRect, ctx: CGContext) {
        ctx.saveGState()
        ctx.setFillColor(PaperItemStyle.badge.cgColor)
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 3).cgPath)
        ctx.fillPath()
        PaperText.drawLine(badgeText(item), in: rect, font: badgeFont, color: PaperItemStyle.grey, alignment: .center)
        ctx.restoreGState()
    }

    // MARK: The badge on the screen

    /// The badge of a PDF item on the screen, in the item's layer (pt).
    struct ScreenBadge: Equatable {
        var rect: CGRect
        /// How many pt a lu of `drawBadge` is; nil: the page sign without words (`drawBadgeSign`).
        var scale: CGFloat?
    }

    /// The badge covers at most this share of the item's width on the screen. Half: a portrait PDF just pasted on an iPhone (114 pt
    /// wide on a 402 pt screen) says its page count, up to three digits, in every language.
    static let badgeShare: CGFloat = 0.5
    /// The page sign (pt): its white box and the mark in it.
    static let badgeSignSize = CGSize(width: 14, height: 16)
    static let badgeSignMark: CGFloat = 11

    /// The badge of `item` shown `size` big (pt) at `zoom`: as on the paper (`badgeRect`) while its words are at least
    /// `minScreenWords` and it covers at most `badgeShare` of the width; below that size the words are drawn at
    /// `minScreenWords`, over that width smaller; where not even these fit, the page sign; nil on an item too small for it.
    static func screenBadge(_ item: PaperItem, size: CGSize, zoom: CGFloat) -> ScreenBadge? {
        guard zoom > 0, size.width > 0, size.height > 0 else { return nil }
        let inset = max((PaperItemStyle.border + 6) * zoom, PaperItemStyle.border * zoom + 2)
        let room = size.width * badgeShare
        let w = PaperText.keptWidth(of: badgeText(item), font: badgeFont) + 10
        let h = badgeFont.lineHeight + 4
        let least = minScreenWords / badgeFont.pointSize
        let scale = min(max(zoom, least), room / w)
        if scale >= least, size.height >= h * scale + 2 * inset {
            return ScreenBadge(rect: CGRect(x: size.width - inset - w * scale, y: inset, width: w * scale, height: h * scale), scale: scale)
        }
        guard badgeSignSize.width <= room, size.height >= badgeSignSize.height + 2 * inset else { return nil }
        return ScreenBadge(rect: CGRect(origin: CGPoint(x: size.width - inset - badgeSignSize.width, y: inset), size: badgeSignSize), scale: nil)
    }

    /// The page sign in `rect`: the badge's white with a document's mark in the grey, no words.
    static func drawBadgeSign(in rect: CGRect, ctx: CGContext) {
        ctx.saveGState()
        ctx.setFillColor(PaperItemStyle.badge.cgColor)
        ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: 3).cgPath)
        ctx.fillPath()
        let config = UIImage.SymbolConfiguration(pointSize: badgeSignMark, weight: .semibold)
        if let mark = UIImage(systemName: "doc", withConfiguration: config)?
            .withTintColor(PaperItemStyle.grey, renderingMode: .alwaysOriginal) {
            let w = badgeSignMark * mark.size.width / max(1, mark.size.height)
            mark.draw(in: CGRect(x: rect.midX - w / 2, y: rect.midY - badgeSignMark / 2, width: w, height: badgeSignMark))
        }
        ctx.restoreGState()
    }
}

/// 1.7 (§3.10, 0q-70): the paper's colour (opacity 0.85) laid under the events where they meet an item, before they are
/// drawn: under a month chip's words (its frame, the box of its text) and bar, under a week's or a day's box (a past box is
/// drawn at about 0.64). Where an event meets no item nothing is laid, so a paper without items is unchanged.
enum PaperItemUnderlay {
    /// Lays the underlay under `events` (rounded by `corner` as the events are) inside `items`, once (the overlaps are one
    /// area), within `dirty`. Nothing when no event meets an item. `onClear`: `ctx` is empty there, so the colour is put down
    /// as it is instead of mixed with what lies below (the same pixels, about six times as fast).
    static func fill(_ ctx: CGContext, events: [CGRect], corner: CGFloat = 0, items: [CGRect], dirty: CGRect, onClear: Bool = false) {
        // (RI-39 returns here always: no underlay.)
        guard !items.isEmpty else { return }
        let hit = events.filter { event in
            event.width > 0 && event.height > 0 && event.intersects(dirty) && items.contains { $0.intersects(event) }
        }
        guard !hit.isEmpty else { return }
        // Events apart from one another are filled one by one: a cut to all the items at once is a mask as big as the window.
        let apart = !hit.indices.contains { i in hit[..<i].contains { $0.intersects(hit[i]) } }
        for group in apart ? hit.map({ [$0] }) : [hit] {
            ctx.saveGState()
            if onClear { ctx.setBlendMode(.copy) }
            if apart { ctx.clip(to: group[0].insetBy(dx: -1, dy: -1)) }
            ctx.addRects(items.filter { item in group.contains { $0.intersects(item) } })
            ctx.clip()
            ctx.setFillColor(PaperPalette.paper.withAlphaComponent(PaperItemStyle.underlayAlpha).cgColor)
            for event in group {
                if corner > 0 {
                    ctx.addPath(UIBezierPath(roundedRect: event, cornerRadius: min(corner, event.height / 2, event.width / 2)).cgPath)
                } else {
                    ctx.addRect(event)
                }
            }
            ctx.fillPath()
            ctx.restoreGState()
        }
    }
}

// MARK: - The screen: the layers (0q-59)

/// No implicit animation on the item layers (they follow the paper at once).
enum PaperItemLayerActions {
    static let none: [String: CAAction] = [
        "bounds": NSNull(), "position": NSNull(), "frame": NSNull(), "contents": NSNull(), "sublayers": NSNull(),
        "hidden": NSNull(), "shadowPath": NSNull(), "cornerRadius": NSNull(), "contentsScale": NSNull(),
        "backgroundColor": NSNull(), "onOrderIn": NSNull(), "onOrderOut": NSNull(),
        "shadowOpacity": NSNull(), "shadowRadius": NSNull(), "shadowOffset": NSNull(),
    ]
}

/// 1.7 (§3.10, 0q-59): the child layers of a `PaperView` that shows items: `itemsLayer` (one `PaperItemLayer` per item,
/// bottom first), `eventsLayer` above it and `mendsLayer` below it. Made when the first item shows and taken away with the
/// last (`PaperView.itemsDidChange`).
@MainActor
final class PaperItemsStage {
    let itemsLayer = CALayer()
    let eventsLayer = PaperEventsLayer()
    let mendsLayer = CALayer()
    private var layers: [String: PaperItemLayer] = [:]

    init(view: PaperView) {
        itemsLayer.actions = PaperItemLayerActions.none
        mendsLayer.actions = PaperItemLayerActions.none
        eventsLayer.frame = view.bounds
        itemsLayer.frame = view.bounds
        mendsLayer.frame = view.bounds
        view.layer.addSublayer(mendsLayer)
        // The items below the events and the now line (RI-21 swaps these two lines).
        view.layer.addSublayer(itemsLayer)
        view.layer.addSublayer(eventsLayer)
    }

    /// The layers of the items in their order (bottom first), for the tests.
    var itemLayers: [PaperItemLayer] {
        (itemsLayer.sublayers ?? []).compactMap { $0 as? PaperItemLayer }
    }

    /// The dark pictures, which the canvas shows under the ink (`PaperItemsInCanvas`); nothing for a view without a canvas.
    let inCanvas = PaperItemsInCanvas()

    /// The events above the items (by `PaperEventsSplit.Group.id`), each with its layer in `eventsLayer`.
    private(set) var pieces: [String: PaperEventsPiece] = [:]

    /// The pictures of the events off the screen take at most about this long (s) in one turn of the run loop: half a frame at
    /// 120 Hz.
    static let restTurn: CFTimeInterval = 0.004
    private var restIsAsked = false

    /// The screen shows another part of the window: the events that came onto it are drawn with this frame.
    func screenMoved(in view: PaperView) {
        for piece in pieces.values where piece.isWaiting && view.isOnScreen(piece.frame) { piece.stopWaiting() }
    }

    /// Draws the events that wait off the screen, some in every turn from the next one on.
    private func drawTheRest() {
        guard !restIsAsked, pieces.values.contains(where: \.isWaiting) else { return }
        restIsAsked = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.restIsAsked = false
            let start = CACurrentMediaTime()
            for piece in self.pieces.values where piece.isWaiting {
                piece.drawWaiting()
                if CACurrentMediaTime() - start > Self.restTurn { break }
            }
            self.drawTheRest()
        }
    }

    /// Takes the layers off the view.
    func detach() {
        inCanvas.detach()
        mendsLayer.removeFromSuperlayer()
        itemsLayer.removeFromSuperlayer()
        eventsLayer.removeFromSuperlayer()
        eventsLayer.sublayers = nil
        layers = [:]
        pieces = [:]
    }

    /// True when an item shown here has the picture `sha`.
    func shows(sha: String) -> Bool {
        layers.values.contains { $0.placement?.item.img == sha }
    }

    /// Lays the layers out for the view's window and zoom (`PaperView.layoutSubviews`): one layer per item in the order of
    /// `itemPlacements`, each at its rect × zoom less the window's origin (a label and a frame cut to the window, so their
    /// backing store is never bigger than the window's: M4b's 2 × 2 screens); the pictures of the items over the window
    /// asked for at the size of the budget (`PaperImageBudget`, 0q-61), the others let go. Never draws a picture itself.
    func layout(in view: PaperView) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let bounds = view.bounds
        if itemsLayer.frame != bounds { itemsLayer.frame = bounds }
        if eventsLayer.frame != bounds { eventsLayer.frame = bounds }
        if mendsLayer.frame != bounds { mendsLayer.frame = bounds }
        layoutMends(in: view)
        let scale = view.contentScaleFactor
        let zoom = max(view.zoomScale, 0.01)
        let window = view.contentWindow
        let paperWindow = CGRect(x: window.minX / zoom, y: window.minY / zoom, width: window.width / zoom, height: window.height / zoom)
        let placements = view.itemPlacements
        let pictures = placements.filter { $0.item.kind != .text && $0.rect.intersects(paperWindow) }.count
        let source = view.itemImageSource ?? PaperItemImages.source
        var ordered: [PaperItemLayer] = []
        var kept: [String: PaperItemLayer] = [:]
        for placement in placements {
            let layer = layers[placement.key] ?? PaperItemLayer()
            kept[placement.key] = layer
            let frame = CGRect(x: placement.rect.minX * zoom - window.minX, y: placement.rect.minY * zoom - window.minY,
                               width: placement.rect.width * zoom, height: placement.rect.height * zoom)
            let over = placement.rect.intersects(paperWindow)
            var picture: PaperItemLayer.Picture = .none
            if placement.item.kind != .text, over, let sha = placement.item.img {
                let pixels = PaperImageBudget.pixels(screenPixels: CGSize(width: frame.width * scale, height: frame.height * scale),
                                                     visibleItems: pictures)
                if let image = PaperItemImages.image(sha: sha, pixels: pixels, source: source) {
                    picture = .image(image)
                } else {
                    picture = .missing(source?.status(sha: sha) ?? .notArrived)
                }
            }
            layer.update(placement, frame: frame, window: CGRect(origin: .zero, size: bounds.size), zoom: zoom, scale: scale,
                         picture: picture, over: over)
            ordered.append(layer)
        }
        layers = kept
        if itemsLayer.sublayers?.map(ObjectIdentifier.init) != ordered.map(ObjectIdentifier.init) {
            itemsLayer.sublayers = ordered.isEmpty ? nil : ordered
        }
        inCanvas.layout(in: view, items: ordered, events: layoutEvents(in: view, items: ordered, zoom: zoom))
        drawTheRest()
    }

    /// The mends (for the tests).
    var mends: [PaperMendLayer] {
        (mendsLayer.sublayers ?? []).compactMap { $0 as? PaperMendLayer }
    }

    /// One mend for each place where the paper's picture is out of date, places that meet as one, so that together they are
    /// never bigger than the window; each keeps its picture while it can.
    private func layoutMends(in view: PaperView) {
        let grid = PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor)
        var places: [CGRect] = []
        for outdated in view.outdatedPlaces() {
            var place = grid.pixels(over: outdated).insetBy(dx: -1, dy: -1).intersection(CGRect(x: 0, y: 0, width: grid.width, height: grid.height))
            guard !place.isEmpty else { continue }
            while let i = places.firstIndex(where: { $0.intersects(place) }) { place = place.union(places.remove(at: i)) }
            places.append(place)
        }
        let old = mends
        guard !(old.isEmpty && places.isEmpty) else { return }
        let above = view.eventsSplit().lifted.mapValues { grid.pixels(over: view.placeInView($0)) }
        mendsLayer.sublayers = places.isEmpty ? nil : places.map { place in
            let mend = old.first { $0.place == place } ?? PaperMendLayer()
            mend.show(place, of: grid, in: view, without: Set(above.filter { $0.value.intersects(place) }.keys))
            return mend
        }
    }

    /// The pieces of the events that lie on items, over the window, bottom first; each keeps its picture while it can.
    private func layoutEvents(in view: PaperView, items: [PaperItemLayer], zoom: CGFloat) -> [PaperEventsPiece] {
        let dark = inCanvas.dark(items, in: view).map(\.frame)
        var shown: [PaperEventsPiece] = []
        var kept: [String: PaperEventsPiece] = [:]
        var toDraw: [PaperEventsSplit.Group] = []
        for group in view.eventsSplit().groups {
            guard let piece = pieces[group.id] ?? PaperEventsPiece(group, in: view, zoom: zoom) else { continue }
            let version = piece.version
            guard piece.update(group, in: view, zoom: zoom, onDark: { place in dark.contains { $0.intersects(place) } }) else { continue }
            if piece.version != version { toDraw.append(group) }
            kept[group.id] = piece
            shown.append(piece)
        }
        pieces = kept
        PaperEventsPiece.measureAhead(toDraw, zoom: zoom)
        if (eventsLayer.sublayers ?? []).map(ObjectIdentifier.init) != shown.map({ ObjectIdentifier($0.layer) }) {
            eventsLayer.sublayers = shown.isEmpty ? nil : shown.map(\.layer)
        }
        return shown
    }
}

/// 1.7 (§3.10, 0q-59): the layer of one item. A photo or a PDF with its picture: white (the 3 lu border), 2 lu corners, the
/// warm shadow by `shadowPath` (no offscreen pass), the picture in `pictureLayer` (`contents`, filled to the frame) and the
/// PDF's badge as a small child layer. A label, and a picture that has not arrived, are drawn by `draw(in:)` in vectors at
/// the screen's scale (`contentsScale`), so the order of all items is one list. Those two make a backing store, so their
/// layer is only the part of the item over the view's window (the view clips to its bounds, the window, anyway): at a high
/// zoom a full-width label would otherwise ask for a picture of its whole frame × zoom × the screen's scale (hundreds of
/// MB, or more than the GPU's largest texture). `drawOffset` is where the whole item starts in the layer. A frame that is
/// big all the same is drawn in pieces (`frameParts`): thirty of them would take a picture of the window each.
final class PaperItemLayer: CALayer {
    /// What a photo's or a PDF's layer shows.
    enum Picture {
        /// A label, or an item off the window (nothing asked).
        case none
        case image(CGImage)
        case missing(PaperItemImageStatus)
    }

    private enum Mode: Equatable {
        case hidden, label, placeholder(PaperItemImageStatus), picture

        /// The label and the frame are drawn by `draw(in:)`; the picture is `contents` of a child layer.
        var drawsItself: Bool {
            switch self {
            case .label, .placeholder: return true
            case .hidden, .picture: return false
            }
        }
    }

    private(set) var placement: PaperItemPlacement?
    private var zoom: CGFloat = 1
    /// The whole item's size (pt, the view's) and where its top left lies in this layer (≤ 0 when the window cuts it).
    private(set) var itemSize: CGSize = .zero
    private(set) var drawOffset: CGPoint = .zero
    private var mode: Mode = .hidden
    private let pictureLayer = CALayer()
    private var badgeLayer: PaperItemBadgeLayer?
    private var picture: CGImage?
    /// The frame of a picture that is not here, while it shows: its pieces, and under them the paper's colour (`frameParts`).
    private var frameLayers: [PaperItemFrameLayer] = []
    private var frameFace: CALayer?

    /// The picture this layer shows (nil: none), for the tests.
    var shownImage: CGImage? {
        mode == .picture ? picture : nil
    }

    /// True while the layer shows a picture too dark for the blend of the handwriting (`PaperInkGround`).
    @MainActor var isDark: Bool {
        guard mode == .picture, let picture, let sha = placement?.item.img else { return false }
        return PaperInkGround.isDark(sha: sha, image: picture)
    }

    /// The layer of the PDF's badge, while it shows (for the tests).
    var badge: CALayer? { badgeLayer }

    /// True while the layer draws the frame of a picture that has not arrived.
    var showsPlaceholder: Bool {
        placeholderStatus != nil
    }

    /// What the frame says while it shows (nil: no frame), for the tests.
    var placeholderStatus: PaperItemImageStatus? {
        if case .placeholder(let status) = mode { return status }
        return nil
    }

    override init() {
        super.init()
        actions = PaperItemLayerActions.none
        pictureLayer.actions = PaperItemLayerActions.none
        pictureLayer.contentsGravity = .resizeAspectFill
        pictureLayer.masksToBounds = true
        needsDisplayOnBoundsChange = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// Puts the layer at `frame` (the view's coordinates) for `placement` at `zoom`, showing `picture`. `over`: the item lies
    /// over the view's window (an item off it is hidden and lets its picture go). `window`: the view's bounds — a label and a
    /// frame are cut to it (their layer is `frame ∩ window`, drawn from `drawOffset`); a picture's layer is the whole `frame`
    /// (it has no backing store of its own).
    func update(_ placement: PaperItemPlacement, frame: CGRect, window: CGRect, zoom: CGFloat, scale: CGFloat, picture: Picture,
                over: Bool) {
        let previousItem = self.placement?.item
        let samePicture = self.placement?.item.img == placement.item.img
        self.placement = placement
        if contentsScale != scale {
            contentsScale = scale
            pictureLayer.contentsScale = scale
        }
        var next: Mode
        switch placement.item.kind {
        case .text:
            next = over ? .label : .hidden
        case .photo, .pdf:
            switch picture {
            case .image(let image):
                show(image)
                next = .picture
            case .missing(let status):
                // A picture asked again at another size keeps the one it had until the new one arrives.
                if mode == .picture, self.picture != nil, samePicture {
                    next = .picture
                } else {
                    show(nil)
                    next = .placeholder(status)
                }
            case .none:
                if !over {
                    show(nil)
                    next = .hidden
                } else {
                    next = mode == .hidden ? .placeholder(.loading) : mode
                }
            }
        }
        // A label and a frame draw themselves: only their part over the window (the must of the review of role P).
        var layerFrame = frame
        if next.drawsItself {
            let cut = frame.intersection(window)
            if cut.isNull || cut.width <= 0 || cut.height <= 0 {
                next = .hidden
            } else {
                layerFrame = cut
            }
        }
        let offset = CGPoint(x: frame.minX - layerFrame.minX, y: frame.minY - layerFrame.minY)
        let changed = previousItem != placement.item || self.zoom != zoom || bounds.size != layerFrame.size
            || drawOffset != offset || itemSize != frame.size
        self.zoom = zoom
        itemSize = frame.size
        drawOffset = offset
        if self.frame != layerFrame { self.frame = layerFrame }
        let modeChanged = next != mode
        mode = next
        isHidden = next == .hidden
        applyMode(scale: scale)
        if modeChanged, next != .label {
            contents = nil
        }
        if next.drawsItself, changed || modeChanged {
            setNeedsDisplay()
            frameLayers.forEach { $0.setNeedsDisplay() }
        }
    }

    private func show(_ image: CGImage?) {
        guard picture !== image else { return }
        picture = image
        pictureLayer.contents = image
    }

    /// Only a label has a picture of its own: a photo's layer makes no backing store (its picture is the child layer's
    /// `contents`), nor does a frame's (its pieces do).
    override func display() {
        guard mode == .label else {
            contents = nil
            return
        }
        super.display()
    }

    /// A frame up to this many pixels is one piece (1 MB: a photo's on an overview, or a small one's).
    static let wholeFramePixels: CGFloat = 512 * 512

    /// The pieces the frame of a picture that is not here is drawn in, on the pixels one picture of this layer (`size`, whole
    /// pixels) would have: a big one has its four sides and the place of the mark and the words (`parts`, the lowest first), and
    /// between them nothing but the paper's colour (`face`).
    private func frameParts(_ placement: PaperItemPlacement, status: PaperItemImageStatus, size: CGSize, scale: CGFloat) -> (face: CGRect, parts: [CGRect]) {
        let whole = CGRect(origin: .zero, size: size)
        let rect = CGRect(origin: .zero, size: placement.rect.size), line = rect.insetBy(dx: 1, dy: 1)
        guard size.width * size.height * scale * scale > Self.wholeFramePixels, line.width * zoom * scale > 8, line.height * zoom * scale > 8 else {
            return (.zero, [whole])
        }
        /// The whole pixels of the picture `place` (lu) lies in and `more` on each side: the pieces lie over each other where both
        /// are the same, and the colour stays off the line, whose outer edge lets the paper through.
        func part(_ place: CGRect, more: CGFloat) -> CGRect {
            let pixels = CGRect(x: drawOffset.x + place.minX * zoom, y: drawOffset.y + place.minY * zoom, width: place.width * zoom, height: place.height * zoom)
                .applying(CGAffineTransform(scaleX: scale, y: scale)).insetBy(dx: -more, dy: -more).integral
            return pixels.applying(CGAffineTransform(scaleX: 1 / scale, y: 1 / scale)).intersection(whole)
        }
        let box = PaperItemDrawing.placeholderBox(PaperItemDrawing.placeholder(placement.item.kind, status: status, in: rect, zoom: zoom))
        let parts = [CGRect(x: rect.minX, y: line.minY, width: 1, height: line.height), CGRect(x: line.maxX, y: line.minY, width: 1, height: line.height),
                     CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: 1), CGRect(x: rect.minX, y: line.maxY, width: rect.width, height: 1), box]
        return (part(line, more: -1), parts.map { part($0, more: 2) }.filter { !$0.isEmpty })
    }

    private func showFrame(_ placement: PaperItemPlacement, status: PaperItemImageStatus, scale: CGFloat) {
        // A layer's picture has whole pixels and is fitted to the layer: the pieces are fitted as one picture would be.
        let size = CGSize(width: (bounds.width * scale).rounded() / scale, height: (bounds.height * scale).rounded() / scale)
        let fit = CGAffineTransform(scaleX: bounds.width / max(size.width, 1 / scale), y: bounds.height / max(size.height, 1 / scale))
        let (face, parts) = frameParts(placement, status: status, size: size, scale: scale)
        if face.isEmpty {
            frameFace?.removeFromSuperlayer()
            frameFace = nil
        } else {
            let layer = frameFace ?? CALayer()
            if frameFace == nil {
                layer.actions = PaperItemLayerActions.none
                layer.backgroundColor = PaperPalette.paper.cgColor
                insertSublayer(layer, at: 0)
                frameFace = layer
            }
            let place = face.applying(fit)
            if layer.frame != place { layer.frame = place }
        }
        while frameLayers.count > parts.count { frameLayers.removeLast().removeFromSuperlayer() }
        while frameLayers.count < parts.count {
            let piece = PaperItemFrameLayer(of: self)
            addSublayer(piece)
            frameLayers.append(piece)
        }
        for (piece, part) in zip(frameLayers, parts) {
            piece.contentsScale = scale
            piece.part = part
            piece.above = bounds.height - size.height
            let place = part.applying(fit)
            if piece.frame != place { piece.frame = place }
        }
    }

    private func hideFrame() {
        frameFace?.removeFromSuperlayer()
        frameFace = nil
        frameLayers.forEach { $0.removeFromSuperlayer() }
        frameLayers = []
    }

    private func applyMode(scale: CGFloat) {
        guard let placement else { return }
        let z = zoom
        let corner = PaperItemStyle.corner * z
        if case .placeholder(let status) = mode { showFrame(placement, status: status, scale: scale) } else { hideFrame() }
        switch mode {
        case .hidden:
            pictureLayer.removeFromSuperlayer()
            badgeLayer?.removeFromSuperlayer()
            badgeLayer = nil
            shadowOpacity = 0
        case .label:
            pictureLayer.removeFromSuperlayer()
            badgeLayer?.removeFromSuperlayer()
            badgeLayer = nil
            backgroundColor = nil
            cornerRadius = 0
            // The shadow of the whole label, in this (cut) layer's coordinates.
            setShadow(CGRect(origin: drawOffset, size: itemSize), corner: corner, opacity: PaperItemStyle.shadowOpacity * 0.7)
        case .placeholder:
            pictureLayer.removeFromSuperlayer()
            badgeLayer?.removeFromSuperlayer()
            badgeLayer = nil
            backgroundColor = nil
            cornerRadius = 0
            shadowOpacity = 0
            shadowPath = nil
        case .picture:
            backgroundColor = PaperItemStyle.badge.cgColor
            cornerRadius = corner
            setShadow(bounds, corner: corner, opacity: PaperItemStyle.shadowOpacity)
            if pictureLayer.superlayer !== self { addSublayer(pictureLayer) }
            let inner = bounds.insetBy(dx: PaperItemStyle.border * z, dy: PaperItemStyle.border * z)
            pictureLayer.frame = inner.width > 0 && inner.height > 0 ? inner : bounds
            if placement.item.kind == .pdf, let shown = PaperItemDrawing.screenBadge(placement.item, size: bounds.size, zoom: z) {
                let badge = badgeLayer ?? PaperItemBadgeLayer()
                if badgeLayer == nil {
                    badgeLayer = badge
                }
                if badge.superlayer !== self { addSublayer(badge) }
                badge.contentsScale = scale
                badge.set(item: placement.item, scale: shown.scale)
                if badge.frame != shown.rect { badge.frame = shown.rect }
            } else {
                badgeLayer?.removeFromSuperlayer()
                badgeLayer = nil
            }
        }
    }

    private func setShadow(_ rect: CGRect, corner: CGFloat, opacity: Float) {
        shadowColor = PaperItemStyle.shadowColor.cgColor
        shadowOpacity = opacity
        shadowRadius = PaperItemStyle.shadowBlur * zoom
        shadowOffset = CGSize(width: 0, height: PaperItemStyle.shadowOffset * zoom)
        shadowPath = UIBezierPath(roundedRect: rect, cornerRadius: corner).cgPath
    }

    override func draw(in ctx: CGContext) {
        guard let placement, bounds.width > 0, bounds.height > 0 else { return }
        let mode = self.mode
        let zoom = self.zoom
        let offset = drawOffset
        MainActor.assumeIsolated {
            UIGraphicsPushContext(ctx)
            defer { UIGraphicsPopContext() }
            ctx.saveGState()
            // The whole item from its top left (outside the layer when the window cuts it), in lu.
            ctx.translateBy(x: offset.x, y: offset.y)
            ctx.scaleBy(x: zoom, y: zoom)
            let rect = CGRect(origin: .zero, size: placement.rect.size)
            switch mode {
            case .label:
                PaperItemDrawing.drawLabel(placement.item, in: rect, ctx: ctx)
            case .placeholder(let status):
                PaperItemDrawing.drawPlaceholder(placement.item.kind, status: status, in: rect, ctx: ctx, zoom: zoom)
            case .hidden, .picture:
                break
            }
            ctx.restoreGState()
        }
    }
}

/// A piece of the frame of a picture that is not here (`PaperItemLayer.frameParts`): what the item's layer draws there.
private final class PaperItemFrameLayer: CALayer {
    private weak var item: PaperItemLayer?
    /// The part of the frame's picture this piece is, and how much the picture lies above its pixels: a layer draws up from its
    /// lower edge, and the pixels may end a little below it.
    var part: CGRect = .zero
    var above: CGFloat = 0

    init(of item: PaperItemLayer) {
        self.item = item
        super.init()
        actions = PaperItemLayerActions.none
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func draw(in ctx: CGContext) {
        ctx.translateBy(x: -part.minX, y: bounds.height - part.height - above - part.minY)
        item?.draw(in: ctx)
    }
}

/// 1.7 (§3.10): the small badge 「PDF・12」 of a PDF item's layer (or the page sign: `PaperItemDrawing.screenBadge`), drawn in
/// vectors.
final class PaperItemBadgeLayer: CALayer {
    private var item: PaperItem?
    /// The badge's lu → pt (`PaperItemDrawing.ScreenBadge.scale`); nil: the page sign.
    private(set) var scale: CGFloat?

    override init() {
        super.init()
        actions = PaperItemLayerActions.none
        needsDisplayOnBoundsChange = true
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        nil
    }

    func set(item: PaperItem, scale: CGFloat?) {
        guard self.item != item || self.scale != scale else { return }
        self.item = item
        self.scale = scale
        setNeedsDisplay()
    }

    override func draw(in ctx: CGContext) {
        guard let item else { return }
        let scale = self.scale
        let bounds = self.bounds
        MainActor.assumeIsolated {
            UIGraphicsPushContext(ctx)
            defer { UIGraphicsPopContext() }
            guard let scale, scale > 0 else {
                PaperItemDrawing.drawBadgeSign(in: bounds, ctx: ctx)
                return
            }
            ctx.saveGState()
            ctx.scaleBy(x: scale, y: scale)
            PaperItemDrawing.drawBadge(item, in: CGRect(x: 0, y: 0, width: bounds.width / scale, height: bounds.height / scale), ctx: ctx)
            ctx.restoreGState()
        }
    }
}

// MARK: - The page's PDF (CPU, §3.10)

/// 1.7 (§2.1, §3.10): the items of the page a PDF is made of, and their pictures (by sha), loaded before the PDF is drawn
/// (`load`, through `loadImage`: the PDF waits). `bottoms` is the PDF's `itemBottoms` (`PaperItemsGrowth.pdfBottoms`).
/// `pictures` are the page's JPEGs already made (`PaperItemsCPU.pdfPictures`, by `PaperItemPlacement.key`): `load` makes
/// them off the main thread, so `PDFPageRenderer.render` (on the main thread) only draws them; nil (made by hand): `render`
/// makes them itself.
struct PDFPageItems {
    var items: [PaperItem]
    var images: [String: CGImage]
    var bottoms: [CellKey: CGFloat]?
    var pictures: [String: CGImage]?

    init(items: [PaperItem], images: [String: CGImage] = [:], bottoms: [CellKey: CGFloat]? = nil,
         pictures: [String: CGImage]? = nil) {
        self.items = items
        self.images = images
        self.bottoms = bottoms
        self.pictures = pictures
    }

    /// The live items of `page` (`PaperItems.items(in:)`) with the bottoms of `layout`'s growing memo.
    init(page: InkPage, layout: any PageLayout, images: [String: CGImage] = [:]) {
        self.init(items: PaperItems.items(in: page), images: images, bottoms: PaperItemsGrowth.pdfBottoms(of: page, layout: layout))
    }

    /// `init(page:layout:)` with each picture waited for at its frame × `PaperItemsCPU.pdfPixelsPerPoint` on its long side
    /// (`loadImage`; `fetchBody` true: the body is fetched when it is not on this device, and offline the thumbnail comes),
    /// then the page's JPEGs made off the main thread (`pictures`: the cutting, the shrinking and up to three
    /// JPEG passes of up to 30 photos would otherwise hold the main thread during the export). A picture that is not there
    /// stays out of `images` (its frame is drawn).
    @MainActor
    static func load(page: InkPage, layout: any PageLayout, source: (any PaperItemImageSource)?, fetchBody: Bool = true) async -> PDFPageItems {
        var out = PDFPageItems(page: page, layout: layout)
        guard let source else { return out }
        var wanted: [String: CGFloat] = [:]
        for item in out.items where item.kind != .text {
            guard let sha = item.img, let rect = PaperItems.paperRect(of: item, layout: layout) else { continue }
            wanted[sha] = max(wanted[sha] ?? 0, max(rect.width, rect.height) * PaperItemsCPU.pdfPixelsPerPoint)
        }
        for (sha, pixels) in wanted.sorted(by: { $0.key < $1.key }) {
            if let image = await source.loadImage(sha: sha, pixels: pixels, fetchBody: fetchBody) {
                out.images[sha] = image
            }
        }
        let shown = PaperItemsCPU.shown(PaperItemsCPU.placements(of: out.items, layout: layout))
        let images = out.images
        out.pictures = await PictureWork.run {
            PaperItemsCPU.pdfPictures(shown, images: images).pictures
        }
        return out
    }
}

/// 1.7 (§3.10, 0q-64): the items drawn on the CPU for the page's PDF — the photos' and the PDFs' warm shadow from one
/// 9-part picture (only the 8 edge parts: the middle is under the item), kept per size; an item wholly under a later one
/// is not drawn; the photos made smaller to their frame × 2 px/pt and written as JPEG at 0.8 (0.6, then 0.45, when the
/// page's photos are over 4.5 MB together), the labels' words in vectors, the frame for a picture that is not here.
@MainActor
enum PaperItemsCPU {
    /// The pixels per point of a photo in the page's PDF (144 dpi).
    nonisolated static let pdfPixelsPerPoint: CGFloat = 2
    /// The JPEG qualities, tried in this order while the page's photos are over `pageBudget` together.
    nonisolated static let qualities: [CGFloat] = [0.8, 0.6, 0.45]
    /// 4.5 MB: over this, the page's photos are written again at the next quality (a page stays within 5 MB).
    nonisolated static let pageBudget = 4_500_000

    /// The items of `items` placed on `layout`'s page as the page's PDF draws them (slot 0, the page's own units): where
    /// `PaperItems.paperRect(of:layout:)` puts each, bottom first (`PaperItems.drawsBefore`), as `PaperView.itemPlacements`
    /// gives them for one page; an item whose cell is not on the layout, and every item of a year page, is left out.
    nonisolated static func placements(of items: [PaperItem], layout: any PageLayout) -> [PaperItemPlacement] {
        guard layout.kind != .year else { return [] }
        return items.sorted(by: PaperItems.drawsBefore).compactMap { item in
            guard let rect = PaperItems.paperRect(of: item, layout: layout) else { return nil }
            return PaperItemPlacement(pageId: layout.pageId, slot: 0, item: item, pageRect: rect, rect: rect)
        }
    }

    /// The items of `placements` that show: an item whose rect lies wholly inside a later item's (inset by the corner) is
    /// left out (§3.10).
    nonisolated static func shown(_ placements: [PaperItemPlacement]) -> [PaperItemPlacement] {
        placements.enumerated().filter { index, placement in
            !placements[(index + 1)...].contains { later in
                later.rect.insetBy(dx: PaperItemStyle.corner, dy: PaperItemStyle.corner).contains(placement.rect)
            }
        }.map(\.element)
    }

    /// The JPEG pictures of the photos and PDFs of `placements` (by `PaperItemPlacement.key`): each picture of `images` cut
    /// to its frame's ratio (filled, as on the screen) and made no bigger than the frame (inside the white border) ×
    /// `pdfPixelsPerPoint`, then written at the first of `qualities` that keeps the page within `budget` (`pageBudget`,
    /// 4.5 MB; the last quality whatever it gives). `bytes` is what the page's JPEGs weigh together and `quality` the one
    /// they were written at (0 when there is no picture). Safe off the main thread (CoreGraphics and `UIImage.jpegData`
    /// only): `PDFPageItems.load` runs it on `PictureWork`'s queue.
    nonisolated static func pdfPictures(_ placements: [PaperItemPlacement], images: [String: CGImage],
                                        budget: Int = pageBudget) -> (pictures: [String: CGImage], bytes: Int, quality: CGFloat) {
        var cut: [(key: String, image: CGImage)] = []
        for placement in placements where placement.item.kind != .text {
            guard let sha = placement.item.img, let image = images[sha] else { continue }
            let inner = placement.rect.insetBy(dx: PaperItemStyle.border, dy: PaperItemStyle.border)
            guard inner.width > 0, inner.height > 0, let small = fitted(image, to: inner.size, pixelsPerPoint: pdfPixelsPerPoint) else { continue }
            cut.append((placement.key, small))
        }
        guard !cut.isEmpty else { return ([:], 0, 0) }
        var best: ([String: CGImage], Int, CGFloat) = ([:], 0, 0)
        for quality in qualities {
            var pictures: [String: CGImage] = [:]
            var bytes = 0
            for (key, image) in cut {
                guard let data = UIImage(cgImage: image).jpegData(compressionQuality: quality),
                      let provider = CGDataProvider(data: data as CFData),
                      let jpeg = CGImage(jpegDataProviderSource: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { continue }
                pictures[key] = jpeg
                bytes += data.count
            }
            best = (pictures, bytes, quality)
            if bytes <= budget { break }
        }
        return best
    }

    /// `image` cut to the ratio of `size` (the middle kept, as `resizeAspectFill`) and drawn at most `size` × `pixelsPerPoint`
    /// (never bigger than the cut), on white (a transparent picture's see-through parts are the border's white).
    nonisolated static func fitted(_ image: CGImage, to size: CGSize, pixelsPerPoint: CGFloat) -> CGImage? {
        let iw = CGFloat(image.width), ih = CGFloat(image.height)
        guard iw > 0, ih > 0, size.width > 0, size.height > 0 else { return nil }
        let ratio = size.width / size.height
        var crop = CGRect(x: 0, y: 0, width: iw, height: ih)
        if iw / ih > ratio {
            crop.size.width = ih * ratio
            crop.origin.x = (iw - crop.width) / 2
        } else {
            crop.size.height = iw / ratio
            crop.origin.y = (ih - crop.height) / 2
        }
        // At most the frame × 2 px/pt (RI-40 keeps the picture's own size).
        let scale = min(1, size.width * pixelsPerPoint / crop.width)
        let w = max(1, Int((crop.width * scale).rounded()))
        let h = max(1, Int((crop.height * scale).rounded()))
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        ctx.setFillColor(UIColor.white.cgColor)
        ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
        ctx.interpolationQuality = .high
        // The whole picture placed so that `crop` lands on the context (CoreGraphics' y runs up: the crop's top is ih − maxY).
        let s = CGFloat(w) / crop.width
        ctx.draw(image, in: CGRect(x: -crop.minX * s, y: -(ih - crop.maxY) * s, width: iw * s, height: ih * s))
        return ctx.makeImage()
    }

    /// Draws `placements` (already in the context's paper units) into `ctx`, the current UIKit context: the items that show
    /// (`shown`), each with its shadow, white border and picture (`pictures`, by key) or its frame, the PDF's badge, the
    /// labels in vectors. Items outside `dirty` are skipped.
    static func draw(_ placements: [PaperItemPlacement], pictures: [String: CGImage], in ctx: CGContext, dirty: CGRect) {
        for placement in shown(placements) {
            let rect = placement.rect
            guard rect.intersects(dirty.insetBy(dx: -PaperItemShadow.pad, dy: -PaperItemShadow.pad)) else { continue }
            switch placement.item.kind {
            case .text:
                PaperItemShadow.drawEdges(around: rect, opacity: CGFloat(PaperItemStyle.shadowOpacity) * 0.7)
                PaperItemDrawing.drawLabel(placement.item, in: rect, ctx: ctx)
            case .photo, .pdf:
                guard let picture = pictures[placement.key] else {
                    PaperItemDrawing.drawPlaceholder(placement.item.kind, status: .notArrived, in: rect, ctx: ctx)
                    continue
                }
                PaperItemShadow.drawEdges(around: rect, opacity: CGFloat(PaperItemStyle.shadowOpacity))
                ctx.saveGState()
                ctx.setFillColor(PaperItemStyle.badge.cgColor)
                ctx.addPath(UIBezierPath(roundedRect: rect, cornerRadius: PaperItemStyle.corner).cgPath)
                ctx.fillPath()
                let inner = rect.insetBy(dx: PaperItemStyle.border, dy: PaperItemStyle.border)
                UIImage(cgImage: picture).draw(in: inner)
                ctx.restoreGState()
                if placement.item.kind == .pdf, let badge = PaperItemDrawing.badgeRect(placement.item, in: rect) {
                    PaperItemDrawing.drawBadge(placement.item, in: badge, ctx: ctx)
                }
            }
        }
    }
}

/// 1.7 (§3.10): the warm shadow of the CPU path from one 9-part picture: drawn once per scale (kept), its 8 edge parts
/// stretched around an item; the middle is not drawn (MP-2: stretching it over the item was most of the time).
@MainActor
enum PaperItemShadow {
    /// How far the shadow reaches outside the item (lu): twice the blur.
    static var pad: CGFloat { PaperItemStyle.shadowBlur * 2 }

    private struct Parts {
        var pieces: [UIImage]   // top-left, top, top-right, left, right, bottom-left, bottom, bottom-right
        var corner: CGFloat     // lu
    }

    private static var kept: [CGFloat: Parts] = [:]

    /// How many shadow pictures were made (one per scale; the tests see that a page draws it once).
    private(set) static var made = 0

    private static func parts(scale: CGFloat) -> Parts? {
        if let parts = kept[scale] { return parts }
        let corner = pad + PaperItemStyle.corner + 1
        let side = 2 * corner + 2
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let shape = CGRect(x: pad, y: pad, width: side - 2 * pad, height: side - 2 * pad)
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
            let ctx = context.cgContext
            // The shape far to the left, its shadow moved back over the picture: only the shadow lands here.
            let away: CGFloat = 10_000
            ctx.setShadow(offset: CGSize(width: away * scale, height: 0), blur: PaperItemStyle.shadowBlur * scale,
                          color: PaperItemStyle.shadowColor.cgColor)
            ctx.setFillColor(UIColor.black.cgColor)
            ctx.addPath(UIBezierPath(roundedRect: shape.offsetBy(dx: -away, dy: 0), cornerRadius: PaperItemStyle.corner).cgPath)
            ctx.fillPath()
        }
        guard let cg = image.cgImage else { return nil }
        made += 1
        let c = corner * scale
        let full = CGFloat(cg.width)
        let mid = full - 2 * c
        guard mid > 0 else { return nil }
        let rects: [CGRect] = [
            CGRect(x: 0, y: 0, width: c, height: c), CGRect(x: c, y: 0, width: mid, height: c), CGRect(x: c + mid, y: 0, width: c, height: c),
            CGRect(x: 0, y: c, width: c, height: mid), CGRect(x: c + mid, y: c, width: c, height: mid),
            CGRect(x: 0, y: c + mid, width: c, height: c), CGRect(x: c, y: c + mid, width: mid, height: c),
            CGRect(x: c + mid, y: c + mid, width: c, height: c),
        ]
        let pieces = rects.compactMap { cg.cropping(to: $0).map { UIImage(cgImage: $0, scale: scale, orientation: .up) } }
        guard pieces.count == 8 else { return nil }
        let parts = Parts(pieces: pieces, corner: corner)
        kept[scale] = parts
        return parts
    }

    /// Draws the shadow's 8 edge parts around `rect` (moved down by the offset) at `opacity` (the picture is the shadow's
    /// colour at full strength), into the current UIKit context; the picture is made at `scale` px per lu (the PDF's 2,
    /// `PDFPageRenderer.inkScale`).
    static func drawEdges(around rect: CGRect, opacity: CGFloat, scale: CGFloat = 2) {
        guard let parts = parts(scale: scale) else { return }
        let c = parts.corner
        let shape = rect.offsetBy(dx: 0, dy: PaperItemStyle.shadowOffset)
        let outer = shape.insetBy(dx: -pad, dy: -pad)
        // The 9-part picture's shape spans corner − pad on each side of its middle: keep the corners square to it.
        let midW = outer.width - 2 * c
        let midH = outer.height - 2 * c
        guard midW >= 0, midH >= 0 else { return }
        let alpha = min(1, max(0, opacity))
        let destinations: [CGRect] = [
            CGRect(x: outer.minX, y: outer.minY, width: c, height: c), CGRect(x: outer.minX + c, y: outer.minY, width: midW, height: c),
            CGRect(x: outer.maxX - c, y: outer.minY, width: c, height: c),
            CGRect(x: outer.minX, y: outer.minY + c, width: c, height: midH), CGRect(x: outer.maxX - c, y: outer.minY + c, width: c, height: midH),
            CGRect(x: outer.minX, y: outer.maxY - c, width: c, height: c), CGRect(x: outer.minX + c, y: outer.maxY - c, width: midW, height: c),
            CGRect(x: outer.maxX - c, y: outer.maxY - c, width: c, height: c),
        ]
        for (piece, destination) in zip(parts.pieces, destinations) where destination.width > 0 && destination.height > 0 {
            piece.draw(in: destination, blendMode: .normal, alpha: alpha)
        }
    }
}
