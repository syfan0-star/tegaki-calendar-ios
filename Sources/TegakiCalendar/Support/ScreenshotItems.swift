import CoreGraphics
import Foundation
import InkModel
import Layout
import PDFKit
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §2, §3.15, §5.4, §6.5; 0q-31): screenshot mode's photos, PDF and text labels, for the photos of
// the step "Item shots (1.7)" and for `ItemsUITests`. `--screenshot-items <set>` (`ScreenshotMode.ItemShot`, eight sets) puts
// the set's items on the demo page of its kind (`ScreenshotMode.demoPage`'s `items`, the page the screen reads in screenshot
// mode) and, once the screen calls `prepareAtLaunch`, their bodies in the screenshot store (`MediaStore.shared`, a temporary
// folder in screenshot mode) and the focus page's items on the board (`PaperItemsBoard.shared`).
//
// Every picture is drawn here with Core Graphics (a sky over mountains and a lake, the sea, a checked cloth) and the PDF is
// made here with `UIGraphicsPDFRenderer` (three pages: a band, ruled lines and one big number each). Nothing is read from a
// file, a bundle or the network, nobody is in a picture, and the labels' words are the demo events' own (`demo.event.*`), so
// no new text. Nothing touches iCloud: the bodies are written into the store's folders and their rows are set through the
// store's own events (`MediaStore.adopt`, `apply`).

extension ScreenshotMode {
    /// `--screenshot-items <set>` (1.7, §3.15). Not a `Sheet` (its 11 cases are fixed, F-4). The month's sets are drawn on the
    /// month of `--screenshot-month` (the photos pass 2028-02), the week's and the day's on the page of its 7th.
    /// - `month`: two photos (one under a timed event's chip), a 3-page PDF and three labels of three colours and sizes.
    /// - `week`: a photo over two columns, a PDF and a label on the time grid.
    /// - `day`: a photo under one event's box (10:00 打合せ, so that a tap on the box is the event's), a PDF and a label in
    ///   the memo column, and a label in the free memo below 24:00 (`extra`).
    /// - `selected`, `label-sheet`, `pdf-pages`: the month's items; the screen starts with the first photo selected
    ///   (`ScreenshotItems.selectedItemId`), the label sheet open with words (`labelDraft`), or the PDF's 「表示するページ」
    ///   open (`chooserItemId`).
    /// - `missing`: the month's items with the second photo's and the PDF's bodies not on this device (their rows `missing`):
    ///   the frames of what has not arrived yet.
    /// - `settings`: the month's items with every body in the store, so 設定 shows 「写真と PDF」 (`opensSettings`).
    enum ItemShot: String, Equatable, Sendable, CaseIterable {
        case month, week, day, selected
        case labelSheet = "label-sheet"
        case pdfPages = "pdf-pages"
        case missing, settings

        /// The set of `--screenshot-items` in `arguments`: nil without `--screenshot-mode`, without the argument, with no value
        /// after it, or with a value that is not one of the eight (no guess: the photo is then the plain one).
        static func parse(_ arguments: [String]) -> ItemShot? {
            guard arguments.contains("--screenshot-mode"), let index = arguments.firstIndex(of: "--screenshot-items"),
                  index + 1 < arguments.count else { return nil }
            return ItemShot(rawValue: arguments[index + 1])
        }

        /// The kind of page the set's items are on (no set has items on a year: a year holds none, §3.3).
        var pageKind: PageKind {
            switch self {
            case .week: return .week
            case .day: return .day
            case .month, .selected, .labelSheet, .pdfPages, .missing, .settings: return .month
            }
        }

        /// The settings open, at 「写真と PDF」 (the screen's part).
        var opensSettings: Bool {
            self == .settings
        }
    }

    /// 1.7: `--screenshot-items` of the launch; nil in normal use and in the tests.
    static let items: ItemShot? = ItemShot.parse(ProcessInfo.processInfo.arguments)
}

enum ScreenshotItems {
    // MARK: - The items

    /// The items' ids: fixed lower-case UUIDs (K-10), one per item and page kind, so the UI tests can name them
    /// (`item.<id>`).
    enum ID {
        static let monthSky = "17a00000-0000-4000-8000-000000000001"
        static let monthSea = "17a00000-0000-4000-8000-000000000002"
        static let monthPDF = "17a00000-0000-4000-8000-000000000003"
        static let monthYellow = "17a00000-0000-4000-8000-000000000004"
        static let monthRose = "17a00000-0000-4000-8000-000000000005"
        static let monthSage = "17a00000-0000-4000-8000-000000000006"
        static let weekGrid = "17a00000-0000-4000-8000-000000000011"
        static let weekPDF = "17a00000-0000-4000-8000-000000000012"
        static let weekSky = "17a00000-0000-4000-8000-000000000013"
        static let daySky = "17a00000-0000-4000-8000-000000000021"
        static let dayPDF = "17a00000-0000-4000-8000-000000000022"
        static let daySage = "17a00000-0000-4000-8000-000000000023"
        static let dayStone = "17a00000-0000-4000-8000-000000000024"
    }

    /// When the items were placed (ms): after the demo strokes' fixed times, one second apart in the order of the list (the
    /// order they are drawn in, bottom first).
    static let baseTime: Int64 = 1_760_000_100_000

    /// The PDF's page count (the badge 「PDF・3」, UI test 6's 「3 ページ」).
    static let pdfPageCount = 3

    /// The items of `shot` for `page`: none when the page is not of the set's kind (or its id is not a page id). The month's
    /// sets read the page's month, the week's and the day's its first day; the cells and rects are cell-relative (K-4), each
    /// item's centre in its cell, `day` by the Kit's rule (`PaperItems.day`). Without the samples (a picture that could not
    /// be drawn) only the labels.
    static func items(_ shot: ScreenshotMode.ItemShot, on page: InkPage, language: UILanguage = L.language,
                      samples: Samples? = ScreenshotItems.samples) -> [PaperItem] {
        guard let parsed = PageNavigation.parse(pageId: page.pageId), parsed.kind == shot.pageKind else { return [] }
        var placer = Placer(pageId: page.pageId, samples: samples, language: language)
        switch parsed.kind {
        case .month:
            let month = YearMonth(year: parsed.focus.year, month: parsed.focus.month)
            func cell(_ day: Int) -> String {
                DayKey(year: month.year, month: month.month, day: min(day, DayKey.daysInMonth(year: month.year, month: month.month)))
                    .description
            }
            placer.photo(ID.monthSky, \.sky, cell: cell(2), x: 24, y: 46, width: 152)
            placer.photo(ID.monthSea, \.sea, cell: cell(24), x: 50, y: 32, width: 100)
            placer.pdf(ID.monthPDF, cell: cell(17), x: 52, y: 30, width: 96)
            placer.label(ID.monthYellow, text: L.text("demo.event.trashDay", in: language), color: .yellow, size: .medium, cell: cell(11), x: 4, y: 70,
                         width: PaperItemStyle.labelWidth)
            placer.label(ID.monthRose, text: L.text("demo.event.birthday", in: language), color: .rose, size: .small, cell: cell(26), x: 12, y: 44,
                         width: 140)
            placer.label(ID.monthSage, text: L.text("demo.event.reportDeadline", in: language) + "\n" + L.text("demo.event.meeting", in: language), color: .sage, size: .large,
                         cell: cell(19), x: 6, y: 34, width: 188)
        case .week:
            let column = PaperSpec.weekColumnWidth
            let grid = CellKey.grid.raw
            placer.photo(ID.weekGrid, \.grid, cell: grid, x: PaperSpec.weekGutter + 2 * column + 10, y: 900, width: 300)
            placer.pdf(ID.weekPDF, cell: grid, x: PaperSpec.weekGutter + 5 * column + 30, y: 1_120, width: 160)
            placer.label(ID.weekSky, text: L.text("demo.event.lunch", in: language), color: .sky, size: .medium, cell: grid,
                         x: PaperSpec.weekGutter + 4 * column + 4, y: 600, width: column - 8)
        case .day:
            let grid = CellKey.grid.raw
            // Over the 10:00–11:30 打合せ (the left of its two columns) from 9:30, its lower 95 lu on the box.
            placer.photo(ID.daySky, \.sky, cell: grid, x: 120, y: 930, width: 220)
            placer.pdf(ID.dayPDF, cell: grid, x: PaperSpec.dayTimelineRight + 60, y: 250, width: 150)
            placer.label(ID.daySage, text: L.text("demo.event.report", in: language), color: .sage, size: .medium, cell: grid,
                         x: PaperSpec.dayTimelineRight + 30, y: 520, width: PaperItemStyle.labelWidth)
            placer.label(ID.dayStone, text: L.text("demo.event.lunch", in: language), color: .stone, size: .medium, cell: CellKey.extra.raw,
                         x: 24, y: 24, width: PaperItemStyle.labelWidth)
        case .year:
            break
        }
        return placer.items
    }

    /// `page` with the items of `shot` added (`PaperItemEdit.add`, each at its own time); the page itself when it is not of
    /// the set's kind. The strokes are not touched.
    static func adding(_ shot: ScreenshotMode.ItemShot, to page: InkPage, language: UILanguage = L.language) -> InkPage {
        var out = page
        for item in items(shot, on: page, language: language) {
            out = PaperItemEdit.add(item.jsonValue, id: item.id, to: out, now: item.t)
        }
        return out
    }

    /// Builds the items in the order they are drawn.
    private struct Placer {
        let pageId: String
        let samples: Samples?
        let language: UILanguage
        var items: [PaperItem] = []

        private var nextTime: Int64 {
            ScreenshotItems.baseTime + Int64(items.count) * 1_000
        }

        private func day(_ cell: String, _ rect: CGRect) -> String? {
            PaperItems.day(pageId: pageId, cell: cell, rect: rect)
        }

        /// A photo `width` lu wide, its height from the picture's own ratio.
        mutating func photo(_ id: String, _ body: KeyPath<Samples, Body>, cell: String, x: CGFloat, y: CGFloat, width: CGFloat) {
            guard let picture = samples?[keyPath: body] else { return }
            let rect = CGRect(x: x, y: y, width: width, height: width * CGFloat(picture.height) / CGFloat(picture.width))
            items.append(PaperItem(id: id, kind: .photo, cell: cell, rect: rect, t: nextTime, day: day(cell, rect),
                                   img: picture.sha, iw: picture.width, ih: picture.height, ib: picture.data.count))
        }

        /// The PDF showing its page 1, `width` lu wide (the page picture's ratio).
        mutating func pdf(_ id: String, cell: String, x: CGFloat, y: CGFloat, width: CGFloat) {
            guard let samples else { return }
            let page = samples.page
            let rect = CGRect(x: x, y: y, width: width, height: width * CGFloat(page.height) / CGFloat(page.width))
            items.append(PaperItem(id: id, kind: .pdf, cell: cell, rect: rect, t: nextTime, day: day(cell, rect),
                                   img: page.sha, iw: page.width, ih: page.height, ib: page.data.count,
                                   doc: samples.document.sha, db: samples.document.data.count, page: 1,
                                   pages: samples.document.pages, name: L.text("demo.event.report", in: language)))
        }

        /// A label of `text` (the demo's words), as tall as its words need at `width` (`PaperLabelText.height`).
        mutating func label(_ id: String, text: String, color: LabelColor, size: LabelSize, cell: String, x: CGFloat, y: CGFloat,
                            width: CGFloat) {
            let rect = CGRect(x: x, y: y, width: width, height: PaperLabelText.height(text: text, width: width, size: size))
            items.append(PaperItem(id: id, kind: .text, cell: cell, rect: rect, t: nextTime, day: day(cell, rect),
                                   text: text, color: color.rawValue, size: size.lu))
        }
    }

    // MARK: - What the screen reads (role G's part of the photos)

    /// `selected`: the item the screen starts with selected, its four handles shown (the month's first photo).
    static func selectedItemId(_ shot: ScreenshotMode.ItemShot?) -> String? {
        shot == .selected ? ID.monthSky : nil
    }

    /// `pdf-pages`: the PDF whose 「表示するページ」 the screen opens (the month's PDF).
    static func chooserItemId(_ shot: ScreenshotMode.ItemShot?) -> String? {
        shot == .pdfPages ? ID.monthPDF : nil
    }

    /// The words, the colour and the size the label sheet opens with (`label-sheet`).
    struct LabelDraft: Equatable, Sendable {
        var text: String
        var color: LabelColor
        var size: LabelSize
    }

    /// `label-sheet`: the label sheet open with two lines of the demo's words, at the sheet's own first colour and size.
    static func labelDraft(_ shot: ScreenshotMode.ItemShot?, language: UILanguage = L.language) -> LabelDraft? {
        guard shot == .labelSheet else { return nil }
        let text = L.text("demo.event.familyTrip", in: language) + "\n" + L.text("demo.event.camping", in: language)
        return LabelDraft(text: text, color: .yellow, size: .medium)
    }

    // MARK: - The bodies

    /// One body drawn here: its bytes, the picture its thumbnail is made from (a PDF's page 1), and its sizes.
    struct Body {
        var use: MediaUse
        /// "jpg" or "pdf".
        var ext: String
        var data: Data
        var picture: CGImage
        /// Pixels (a PDF: its page picture's).
        var width: Int
        var height: Int
        /// A PDF's page count (0 for a picture).
        var pages: Int
        var sha: String
    }

    /// The bodies of every set, drawn once per launch.
    struct Samples {
        /// Landscape, 4:3: a sky over mountains and a lake.
        var sky: Body
        /// Portrait, 3:4: the sea and the sand.
        var sea: Body
        /// Landscape, 4:3: a checked cloth.
        var grid: Body
        /// The 3-page PDF (`use` pdf).
        var document: Body
        /// Its page 1's picture, 2,048 px on the long side as `PDFImport` draws it (`use` pdfPage).
        var page: Body
    }

    /// Drawn on first use (the first demo page with items); nil only when a picture could not be drawn.
    static let samples: Samples? = makeSamples()

    static func makeSamples() -> Samples? {
        guard let sky = drawPicture(width: 1_280, height: 960, drawSky).flatMap({ pictureBody($0, use: .photo) }),
              let sea = drawPicture(width: 960, height: 1_280, drawSea).flatMap({ pictureBody($0, use: .photo) }),
              let grid = drawPicture(width: 1_280, height: 960, drawGrid).flatMap({ pictureBody($0, use: .photo) }) else { return nil }
        let pdf = samplePDF()
        guard let document = PDFDocument(data: pdf), document.pageCount == pdfPageCount,
              let picture = try? PDFImport.drawPage(document, index: 0, side: PDFImport.pictureSide),
              let page = pictureBody(picture, use: .pdfPage, data: try? PDFImport.encodePicture(picture)) else { return nil }
        let doc = Body(use: .pdf, ext: "pdf", data: pdf, picture: picture, width: picture.width, height: picture.height,
                       pages: document.pageCount, sha: PhotoImport.sha256(pdf))
        return Samples(sky: sky, sea: sea, grid: grid, document: doc, page: page)
    }

    /// A picture as a JPEG body (quality 0.8, `PhotoImport.encode`), or the given bytes.
    private static func pictureBody(_ picture: CGImage, use: MediaUse, data given: Data? = nil) -> Body? {
        guard let data = given ?? PhotoImport.encode(picture, type: "public.jpeg") else { return nil }
        return Body(use: use, ext: "jpg", data: data, picture: picture, width: picture.width, height: picture.height, pages: 0,
                    sha: PhotoImport.sha256(data))
    }

    /// The bodies `shot` points at: those of its items on a page of its kind (the date does not change them), in order.
    static func bodies(_ shot: ScreenshotMode.ItemShot, samples: Samples) -> [Body] {
        let page = InkPage.empty(pageId: PageNavigation.pageId(shot.pageKind, focus: DayKey(year: 2028, month: 2, day: 7),
                                                               weekStart: .monday))
        let shas = items(shot, on: page, samples: samples).flatMap { [$0.img, $0.doc].compactMap { $0 } }
        let all = [samples.sky, samples.sea, samples.grid, samples.page, samples.document]
        return all.filter { shas.contains($0.sha) }
    }

    /// The bodies `shot` leaves off this device (`missing`: the second photo, the PDF's page picture and the PDF).
    static func absentShas(_ shot: ScreenshotMode.ItemShot, samples: Samples) -> Set<String> {
        shot == .missing ? [samples.sea.sha, samples.page.sha, samples.document.sha] : []
    }

    /// What `install` did: the bodies written (sent, as the demo sync's 「保存済み」 says) and the ones left missing.
    struct Installed: Equatable {
        var written: [String]
        var missing: [String]
    }

    /// Puts the bodies of `shot` in `store` (only a store under the temporary folder: screenshot mode's, a test's; any other
    /// is left alone): the store is emptied first (the screenshot folder outlives a launch), then each body is written with
    /// its thumbnail and taken in (`adopt`, then sent: `synced`), and each body the set leaves out gets its row as a page
    /// pointing at it (`referenced` without a body: `missing`, the frame 「まだ届いていません」).
    @MainActor
    @discardableResult
    static func install(_ shot: ScreenshotMode.ItemShot, into store: MediaStore,
                        samples: Samples? = ScreenshotItems.samples) -> Installed {
        guard isScratch(store.folders), let samples else { return Installed(written: [], missing: []) }
        try? store.eraseAll()
        let absent = absentShas(shot, samples: samples)
        var done = Installed(written: [], missing: [])
        for body in bodies(shot, samples: samples) {
            if absent.contains(body.sha) {
                store.apply(.referenced, to: body.sha, use: body.use)
                done.missing.append(body.sha)
                continue
            }
            guard let imported = try? write(body, to: store.folders) else { continue }
            store.adopt(imported)
            store.apply(.sendStarted, to: body.sha, use: body.use)
            store.apply(.sendDone, to: body.sha, use: body.use)
            done.written.append(body.sha)
        }
        return done
    }

    /// True for folders under the temporary folder (`MediaFolders.temporary`).
    static func isScratch(_ folders: MediaFolders) -> Bool {
        let temporary = FileManager.default.temporaryDirectory.standardizedFileURL.path
        let base = temporary.hasSuffix("/") ? temporary : temporary + "/"
        return [folders.media, folders.thumbs].allSatisfy { $0.standardizedFileURL.path.hasPrefix(base) }
    }

    /// Writes a body and its 512 px thumbnail into `folders` as the importers do.
    static func write(_ body: Body, to folders: MediaFolders) throws -> MediaImported {
        guard body.use == .pdf else {
            return try PhotoImport.write(body.data, ext: body.ext, use: body.use, image: body.picture, folders: folders)
        }
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        try body.data.write(to: folders.bodyURL(sha: body.sha, ext: body.ext), options: [.atomic])
        try PhotoImport.writeThumb(of: body.picture, to: folders.thumbURL(sha: body.sha), folder: folders.thumbs)
        return MediaImported(sha: body.sha, use: .pdf, ext: body.ext, bytes: Int64(body.data.count), w: 0, h: 0, pages: body.pages)
    }

    // MARK: - At launch (role G calls it)

    @MainActor private static var prepared = false

    /// Screenshot mode with `--screenshot-items`: once, at the screen's start, the set's bodies in the screenshot store and
    /// the focus page's items on the board. Screenshot mode without the argument: the screenshot store emptied once
    /// (`clearLeftovers`). Nothing in normal use.
    @MainActor
    static func prepareAtLaunch() {
        guard !prepared, let config = ScreenshotMode.current else { return }
        prepared = true
        guard let shot = ScreenshotMode.items else {
            clearLeftovers(in: MediaStore.shared)
            return
        }
        prepare(shot, config: config, store: MediaStore.shared, board: PaperItemsBoard.shared)
    }

    /// The screenshot store of a set without items emptied: an items set run before on the same device left its bodies in
    /// the temporary folder, and the other sets (設定's 「写真と PDF」 among them) must show none. Only a store under the
    /// temporary folder (`isScratch`); never the app's own.
    @MainActor
    static func clearLeftovers(in store: MediaStore) {
        guard isScratch(store.folders) else { return }
        try? store.eraseAll()
    }

    /// `install`, then the items of the set's page around the photos' day (`config.focus`, its week start) on `board`.
    @MainActor
    static func prepare(_ shot: ScreenshotMode.ItemShot, config: ScreenshotMode.Config, store: MediaStore, board: PaperItemsBoard) {
        install(shot, into: store)
        board.set(page: ScreenshotMode.demoPage(kind: shot.pageKind, focus: config.focus, weekStart: config.weekStart, items: shot))
    }

    // MARK: - Drawing

    /// A picture drawn by `draw` in a plain sRGB bitmap, the origin at the top left.
    static func drawPicture(width: Int, height: Int, _ draw: (CGContext, CGSize) -> Void) -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(height))
        ctx.scaleBy(x: 1, y: -1)
        draw(ctx, CGSize(width: width, height: height))
        return ctx.makeImage()
    }

    private static func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
                blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
    }

    private static func vertical(_ ctx: CGContext, _ rect: CGRect, _ top: UInt32, _ bottom: UInt32) {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let gradient = CGGradient(colorsSpace: space, colors: [color(top), color(bottom)] as CFArray,
                                        locations: [0, 1]) else { return }
        ctx.saveGState()
        ctx.clip(to: rect)
        ctx.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.minY), end: CGPoint(x: rect.midX, y: rect.maxY),
                               options: [])
        ctx.restoreGState()
    }

    private static func fill(_ ctx: CGContext, _ points: [CGPoint], _ hex: UInt32, _ alpha: CGFloat = 1) {
        guard let first = points.first else { return }
        ctx.beginPath()
        ctx.move(to: first)
        for point in points.dropFirst() { ctx.addLine(to: point) }
        ctx.closePath()
        ctx.setFillColor(color(hex, alpha))
        ctx.fillPath()
    }

    /// A wavy line across the width at `y`.
    private static func wave(_ ctx: CGContext, y: CGFloat, width: CGFloat, amplitude: CGFloat, length: CGFloat) {
        ctx.beginPath()
        ctx.move(to: CGPoint(x: 0, y: y))
        var x: CGFloat = 0
        while x <= width {
            x += 8
            ctx.addLine(to: CGPoint(x: x, y: y + amplitude * sin(x / length * 2 * .pi)))
        }
        ctx.strokePath()
    }

    /// A sky over two ranges of mountains (snow on the high peak) and a lake with the light on it.
    static func drawSky(_ ctx: CGContext, _ size: CGSize) {
        let w = size.width, h = size.height
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }
        vertical(ctx, CGRect(x: 0, y: 0, width: w, height: 0.7 * h), 0x7fb8e0, 0xf3e2c4)
        if let space = CGColorSpace(name: CGColorSpace.sRGB),
           let glow = CGGradient(colorsSpace: space, colors: [color(0xfff6dc), color(0xfff6dc, 0)] as CFArray, locations: [0, 1]) {
            ctx.drawRadialGradient(glow, startCenter: p(0.76, 0.28), startRadius: 0, endCenter: p(0.76, 0.28), endRadius: 0.2 * h,
                                   options: [])
        }
        ctx.setFillColor(color(0xfffaf0))
        ctx.fillEllipse(in: CGRect(x: 0.76 * w - 0.055 * h, y: 0.28 * h - 0.055 * h, width: 0.11 * h, height: 0.11 * h))
        fill(ctx, [p(0, 0.58), p(0.12, 0.40), p(0.24, 0.50), p(0.38, 0.30), p(0.52, 0.47), p(0.64, 0.36), p(0.8, 0.52),
                   p(1, 0.42), p(1, 0.72), p(0, 0.72)], 0x9db2c6)
        fill(ctx, [p(0.38, 0.30), p(0.345, 0.355), p(0.362, 0.35), p(0.38, 0.368), p(0.398, 0.345), p(0.415, 0.352)], 0xf4f6f8)
        fill(ctx, [p(0.64, 0.36), p(0.618, 0.39), p(0.64, 0.385), p(0.66, 0.392)], 0xf4f6f8)
        fill(ctx, [p(0, 0.66), p(0.18, 0.55), p(0.34, 0.63), p(0.5, 0.56), p(0.7, 0.64), p(0.86, 0.57), p(1, 0.62), p(1, 0.75),
                   p(0, 0.75)], 0x5e8064)
        vertical(ctx, CGRect(x: 0, y: 0.72 * h, width: w, height: 0.28 * h), 0x5f97b5, 0x3d6f8c)
        ctx.setFillColor(color(0x46664c))
        ctx.fill(CGRect(x: 0, y: 0.715 * h, width: w, height: 0.012 * h))
        ctx.setStrokeColor(color(0xe2f0f6, 0.55))
        ctx.setLineWidth(0.006 * h)
        ctx.setLineCap(.round)
        for (y, from, to) in [(0.78, 0.62, 0.9), (0.83, 0.56, 0.95), (0.88, 0.66, 0.86), (0.93, 0.1, 0.3)] as [(CGFloat, CGFloat, CGFloat)] {
            ctx.beginPath()
            ctx.move(to: p(from, y))
            ctx.addLine(to: p(to, y))
            ctx.strokePath()
        }
    }

    /// The sea under a light sky with three clouds, its waves, and the sand with the foam's edge.
    static func drawSea(_ ctx: CGContext, _ size: CGSize) {
        let w = size.width, h = size.height
        vertical(ctx, CGRect(x: 0, y: 0, width: w, height: 0.5 * h), 0x9fd0f0, 0xe9f5fb)
        ctx.setFillColor(color(0xffffff, 0.9))
        for (x, y, cw, ch) in [(0.12, 0.12, 0.34, 0.06), (0.28, 0.095, 0.24, 0.06), (0.58, 0.24, 0.3, 0.05), (0.7, 0.22, 0.18, 0.05)]
            as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            ctx.fillEllipse(in: CGRect(x: x * w, y: y * h, width: cw * w, height: ch * h))
        }
        vertical(ctx, CGRect(x: 0, y: 0.5 * h, width: w, height: 0.3 * h), 0x2b78ad, 0x5bb2d8)
        ctx.setFillColor(color(0x1f5f8c))
        ctx.fill(CGRect(x: 0, y: 0.5 * h - 1, width: w, height: 3))
        ctx.setStrokeColor(color(0xe6f4fb, 0.55))
        ctx.setLineWidth(4)
        for y in [0.56, 0.62, 0.68, 0.74] as [CGFloat] {
            wave(ctx, y: y * h, width: w, amplitude: 0.006 * h + y * 6, length: 0.18 * w)
        }
        vertical(ctx, CGRect(x: 0, y: 0.8 * h, width: w, height: 0.2 * h), 0xf3e2b8, 0xe6cf98)
        ctx.setStrokeColor(color(0xffffff, 0.85))
        ctx.setLineWidth(9)
        wave(ctx, y: 0.805 * h, width: w, amplitude: 0.008 * h, length: 0.3 * w)
    }

    /// A checked cloth: bands of a warm red both ways over cream, and fine lines.
    static func drawGrid(_ ctx: CGContext, _ size: CGSize) {
        let w = size.width, h = size.height
        ctx.setFillColor(color(0xfbf4e6))
        ctx.fill(CGRect(origin: .zero, size: size))
        ctx.setFillColor(color(0xe07a5f, 0.32))
        var x: CGFloat = 32
        while x < w {
            ctx.fill(CGRect(x: x, y: 0, width: 48, height: h))
            x += 128
        }
        var y: CGFloat = 30
        while y < h {
            ctx.fill(CGRect(x: 0, y: y, width: w, height: 44))
            y += 120
        }
        ctx.setStrokeColor(color(0x3d405b, 0.12))
        ctx.setLineWidth(2)
        x = 16
        while x < w {
            ctx.beginPath()
            ctx.move(to: CGPoint(x: x, y: 0))
            ctx.addLine(to: CGPoint(x: x, y: h))
            ctx.strokePath()
            x += 32
        }
    }

    /// The PDF: `pdfPageCount` A4 pages (595 × 842 pt), each a band at the top, ruled lines, its number large in the middle
    /// and as many small squares at the bottom.
    static func samplePDF() -> Data {
        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let ink = UIColor(cgColor: color(0x2f4a6d))
        let font = UIFont.systemFont(ofSize: 300, weight: .bold)
        return UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            for number in 1...pdfPageCount {
                context.beginPage()
                let ctx = context.cgContext
                ctx.setFillColor(color(0xe8eef5))
                ctx.fill(CGRect(x: 48, y: 48, width: 499, height: 64))
                ctx.setFillColor(ink.cgColor)
                ctx.fill(CGRect(x: 48, y: 48, width: 12, height: 64))
                ctx.setStrokeColor(color(0xc9d3de))
                ctx.setLineWidth(1)
                for line in 0..<17 {
                    let y = 160 + CGFloat(line) * 36
                    ctx.move(to: CGPoint(x: 60, y: y))
                    ctx.addLine(to: CGPoint(x: 535, y: y))
                }
                ctx.strokePath()
                let digits = NSAttributedString(string: String(number), attributes: [.font: font, .foregroundColor: ink])
                let size = digits.size()
                digits.draw(at: CGPoint(x: (bounds.width - size.width) / 2, y: (bounds.height - size.height) / 2 + 20))
                ctx.setFillColor(ink.cgColor)
                for square in 0..<number {
                    ctx.fill(CGRect(x: 48 + CGFloat(square) * 22, y: 780, width: 14, height: 14))
                }
            }
        }
    }
}
