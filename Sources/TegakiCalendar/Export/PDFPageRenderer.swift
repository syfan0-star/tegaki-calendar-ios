import InkModel
import Layout
import UIKit

/// The PDF of one page (M6_CONTRACT §1.4, §2.3, D1 (b)): the page the screen is showing — its
/// `PaperContent` and `InkPage` as they are, no re-layout — on one PDF page at zoom 1 (1 lu = 1 pt).
/// The paper, the events and the holidays go through the same renderers as the screen
/// (`MonthPaper` … `YearPaper`, vectors with embedded fonts); the handwriting is PencilKit's own
/// picture (`InkSnapshot.image`, a 2x raster, 0-5: PencilKit has no vector output). The heading —
/// the title, the weekday / date / month-name row and the all-day band, which the screen draws as
/// SwiftUI views outside the paper (`StickyHeaderView`, `AllDayBandView`) — is drawn here (0-9).
/// The current-time line is left out (`stripNowLine`, 0-13 / M6-23); the 「今日」 tints stay.
@MainActor
enum PDFPageRenderer {
    /// Pixels per point of the handwriting picture (2x; `InkSnapshot` lowers it on its own when the
    /// paper is so tall that 2x would exceed its 12M-pixel limit, 0-5).
    static let inkScale: CGFloat = 2
    /// The title row (「2026年10月」, 20 pt semibold).
    static let titleHeight: CGFloat = 36
    /// The month's weekday row and the year's month-name row.
    static let labelRowHeight: CGFloat = 28
    /// The week's and day's date row.
    static let dateRowHeight: CGFloat = 40
    /// Below the band's last lane (the lanes start `bandPad / 2` under the band's top).
    static let bandPad: CGFloat = 6
    static let creator = L.text("app.name")

    static let titleFontSize: CGFloat = 20
    static let labelFontSize: CGFloat = 14
    static let holidayFontSize: CGFloat = 10
    static let barFontSize: CGFloat = 12
    static let gutterFontSize: CGFloat = 11
    static let titleInset: CGFloat = 16
    static let barCorner: CGFloat = 4
    static let barTextPad: CGFloat = 6

    /// The distance between two all-day lanes: `.week` → `PaperSpec.allDayLaneStep` (25), `.day` →
    /// `PaperSpec.dayLaneStep` (24); the month and year pages have no band → 0.
    static func laneStep(_ kind: PageKind) -> CGFloat {
        switch kind {
        case .week: return PaperSpec.allDayLaneStep
        case .day: return PaperSpec.dayLaneStep
        case .month, .year: return 0
        }
    }

    // MARK: - Geometry (§1.4)

    /// The part of the paper that goes on the page, in paper units from the paper's origin. Month:
    /// the 6 rows and as much of the memo area as its handwriting needs when it holds handwriting
    /// (`PaperGrowth.exportTailHeight`), else the overview rectangle (1400 × `memo.minY`,
    /// `ZoomPolicy.overviewSize`; 0-3 / M6-3). Day (1.1, M7A_CONTRACT §3.5): the same rule for the free
    /// memo area below 24:00, else the 24 hours (1000 × 2400, `ZoomPolicy.overviewSize`). 1.1.1
    /// (docs/R1_1_1.md): the same length as 1.1's PDF: the blank of the area open to 6,000 lu stays out
    /// of the PDF, and a 1.0 device's deep line goes in (`b + 50`). Week and year: the whole paper
    /// (`layout.size`; since 1.3 a week with its memo below 24:00 follows the day's rule, below).
    ///
    /// 1.3 (docs/M7C_CONTRACT.md §3.11, D17): on a joined day the free memo also counts the strokes that come
    /// in from the neighbours' free memo areas (`neighborInk` whose cell is `extra`): the area is in the PDF
    /// when either has handwriting, as long as the deeper of the two needs (`neighborExtraBottom`: only the
    /// part over this page). Without `neighborInk` (the default) this is 1.2.3's rectangle.
    ///
    /// 1.3 (docs/M7C_CONTRACT.md §5.2, §3.11, D17): a week laid out with its memo below 24:00 (`cells[.extra]`)
    /// follows the day's rule: the memo is in the PDF only when it holds handwriting, its own or a neighbour's
    /// coming into it, as long as the deeper needs (`grid.maxY + PaperGrowth.exportTailHeight`), else the 24
    /// hours (1400 × 1920, `ZoomPolicy.overviewSize`). A `grid` stroke reaching below 24:00 alone does not
    /// bring the memo in (as on the day). A week without the memo is still the whole paper (1.2.3's 1400 × 1920).
    /// With the memo in, the handwriting picture covers the taller rectangle, so `InkSnapshot` lowers its
    /// scale below `inkScale` past 12M pixels (about 1.81 for a stroke 300 lu into the memo, about 1.05 at
    /// 5,500), as the day's has since 1.1 (the lead's decision 6 of the week memo's plan, docs/M7C.md).
    ///
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §4.7, §9.4, 0g-32): a joined month's memo counts the strokes that come in from the
    /// neighbours' memos the same way (`neighborMemoBottom`: `neighborInk` whose cell is `memo`, only the part over this page's
    /// x 0…1,400 and below its `memo.minY`): the memo is in the PDF when either has handwriting, from 0 down to `memo.minY` +
    /// `PaperGrowth.exportTailHeight` of the deeper of the two — 1.1.1's rule, measured from the window page's own separator
    /// line, so the pattern (the label, the ruled lines or the dots every 50 lu from `memo.minY`) starts at its top and runs as
    /// far as the one page's PDF would run for that depth. Coming in deeper than this page's paper (a window of ウ, whose memos
    /// are not lined up), the rectangle stops at the paper's bottom (`layout.size.height`): only the part over this page's paper
    /// is drawn. Neither: the overview rectangle, as before. Without `neighborInk` (the default, the one page) this is 1.4.2's
    /// rectangle.
    ///
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §5.6, §9.4, 0g-32; D1y): a joined year's PDF is its window page (`ScreenPaths.paper(of:)`,
    /// its rows lined up with the window's as the screen shows them) on its whole paper, `layout.size`, as the one page's: the
    /// strokes that come in from the neighbour years (`neighborInk`: from the year before's December into this year's date
    /// column and January, from the year after's date column and January into this year's December) are drawn where they lie
    /// over the page, and the rectangle does not change.
    ///
    /// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §3.9, question 5, 0h-7): a month's rows no longer grow with handwriting
    /// (`FixedRows`), so a stroke of the grid can reach below the separator line and overlap the memo — the last week's, and
    /// an upper week's deep enough (an old page's lines, §3.7). The month counts how deep this page's own grid strokes reach
    /// below `memo.minY` (`gridMemoBottom`) as it counts the memo's handwriting: the memo is in the PDF when any of the three
    /// (the memo's own, the neighbours' coming in, the grid's reaching in) has handwriting there, from 0 down to `memo.minY` +
    /// `PaperGrowth.exportTailHeight` of the deepest — 1.1.1's rule, so the pattern starts at the separator line as before — and
    /// at most the paper's bottom (`layout.size.height`), as for the neighbours'. Before 1.4.4 the grid's rows grew under their
    /// handwriting (`memo.minY` with them, up to a row's 1,200 lu cap), so the grid's strokes were in the PDF; this keeps it so
    /// ("as before", not a step back). When no grid stroke reaches below `memo.minY` the rectangle is 1.4.3's (and the PDF
    /// its bytes): every earlier branch is untouched. A neighbour's grid stroke still never counts. The year is unchanged:
    /// its whole paper, which ends at the 31st's row since 1.4.4 (§3.5).
    ///
    /// 1.7 (docs/R1_7_CONTRACT.md §3.3, 0q-52): `itemBottoms` are the bottoms of the page's items in its growing memo
    /// (`PaperItemsGrowth.pdfBottoms`: the month's `memo`, the week's and the day's `extra`, cell-relative). An item there
    /// brings the memo into the PDF as handwriting does, as deep as the deeper of the two (`PaperItems.bottom` and
    /// `InkPage.inkBottoms()`). nil (the default) or no such key: the rectangle above, unchanged.
    static func paperRect(_ paper: PaperContent, page: InkPage, neighborInk: [SpanPDFInk] = [],
                          itemBottoms: [CellKey: CGFloat]? = nil) -> CGRect {
        // The items' bottoms in the growing memo, read once (the mutation RI-30 empties this).
        let bottoms = itemBottoms ?? [:]
        switch paper {
        case .month(let content):
            let itemMemo = bottoms[.memo]
            let memoHasInk = page.liveStrokes.contains { $0.cell.isMemo } || itemMemo != nil
            let incoming = neighborInk.isEmpty ? nil : neighborMemoBottom(neighborInk, memo: content.layout.memo, pageWidth: content.layout.size.width)
            let reaching = gridMemoBottom(page, layout: content.layout)
            let memoBottom = itemMemo.map { max(page.inkBottoms()[.memo] ?? 0, $0) } ?? (page.inkBottoms()[.memo] ?? 0)
            guard memoHasInk || incoming != nil || reaching != nil else { return CGRect(origin: .zero, size: ZoomPolicy.overviewSize(content.layout)) }
            guard incoming != nil || reaching != nil else {
                let tail = PaperGrowth.exportTailHeight(inkBottom: memoBottom)
                return CGRect(x: 0, y: 0, width: content.layout.size.width, height: content.layout.memo.minY + tail)
            }
            let tail = PaperGrowth.exportTailHeight(inkBottom: max(memoBottom, incoming ?? 0, reaching ?? 0))
            return CGRect(x: 0, y: 0, width: content.layout.size.width,
                          height: min(content.layout.memo.minY + tail, content.layout.size.height))
        case .day(let content):
            let itemExtra = bottoms[.extra]
            let extraHasInk = page.liveStrokes.contains { $0.cell.isExtra } || itemExtra != nil
            let incoming = neighborInk.isEmpty ? nil : neighborExtraBottom(neighborInk, extra: content.layout.extra, pageWidth: content.layout.size.width)
            guard extraHasInk || incoming != nil else { return CGRect(origin: .zero, size: ZoomPolicy.overviewSize(content.layout)) }
            var inkBottom = itemExtra.map { max(page.inkBottoms()[.extra] ?? 0, $0) } ?? (page.inkBottoms()[.extra] ?? 0)
            if let incoming = incoming {
                inkBottom = max(inkBottom, incoming)
            }
            let tail = PaperGrowth.exportTailHeight(inkBottom: inkBottom)
            return CGRect(x: 0, y: 0, width: content.layout.size.width, height: content.layout.grid.maxY + tail)
        case .week(let content):
            guard content.layout.cells[.extra] != nil else { return CGRect(origin: .zero, size: content.layout.size) }
            let itemExtra = bottoms[.extra]
            let extraHasInk = page.liveStrokes.contains { $0.cell.isExtra } || itemExtra != nil
            let incoming = neighborInk.isEmpty ? nil : neighborExtraBottom(neighborInk, extra: content.layout.extra, pageWidth: content.layout.size.width)
            guard extraHasInk || incoming != nil else { return CGRect(origin: .zero, size: ZoomPolicy.overviewSize(content.layout)) }
            var inkBottom = itemExtra.map { max(page.inkBottoms()[.extra] ?? 0, $0) } ?? (page.inkBottoms()[.extra] ?? 0)
            if let incoming = incoming {
                inkBottom = max(inkBottom, incoming)
            }
            let tail = PaperGrowth.exportTailHeight(inkBottom: inkBottom)
            return CGRect(x: 0, y: 0, width: content.layout.size.width, height: content.layout.grid.maxY + tail)
        case .year:
            return CGRect(origin: .zero, size: paper.layout.size)
        }
    }

    /// 1.3 (D17): how deep the strokes coming in from the neighbours' free memo areas reach over this page,
    /// in lu from the top of this page's free memo area `extra` (the cell-relative bottom
    /// `PaperGrowth.exportTailHeight` takes, as `InkPage.inkBottoms()` gives it for the page's own). Only
    /// `neighborInk` whose cell is `extra`, and only the part over x 0…`pageWidth`: each point whose nib
    /// (half of its larger size on each side) reaches over the page, and where a segment between two points
    /// crosses the page's left or right edge, the y it crosses at with the larger nib of the two. nil when no
    /// such stroke reaches over the page, and when the part over the page stays above the top of `extra` (a
    /// neighbour's memo stroke that crosses only this page's 24 hours brings no memo into the PDF: the day's own
    /// rule, "in only with handwriting in it"). Points are relative to `cellRect` (the owner's cell in this
    /// page's coordinates).
    static func neighborExtraBottom(_ neighborInk: [SpanPDFInk], extra: CGRect, pageWidth: CGFloat) -> CGFloat? {
        neighborBottom(neighborInk, area: extra, pageWidth: pageWidth) { $0.isExtra }
    }

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §4.7, 0g-32): `neighborExtraBottom` for a joined month's memo: how deep the strokes
    /// coming in from the neighbours' memos (`neighborInk` whose cell is `memo`) reach over this page, in lu from the top of
    /// this page's `memo` (the separator line), only the part over x 0…`pageWidth`. nil when none reaches over the page, and
    /// when the part over it stays above `memo.minY` (with ウ, whose memos are not lined up, a neighbour's memo stroke may cross
    /// only this page's grid: it brings no memo into the PDF). A neighbour's grid stroke never counts (as on the day: only
    /// the memo's handwriting brings the memo in).
    static func neighborMemoBottom(_ neighborInk: [SpanPDFInk], memo: CGRect, pageWidth: CGFloat) -> CGFloat? {
        neighborBottom(neighborInk, area: memo, pageWidth: pageWidth) { $0.isMemo }
    }

    /// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §3.9, 0h-7): how deep this page's own grid strokes reach below the separator line,
    /// in lu from the top of `layout.memo` (the cell-relative bottom `PaperGrowth.exportTailHeight` takes, like the memo's own
    /// `InkPage.inkBottoms()[.memo]`). Each day cell (`.day`) of the page's handwriting that the layout has: its deepest
    /// stroke's bottom (`InkPage.inkBottoms()`: the points' y + half the nib) placed at the cell's top (`layout.cells`), any
    /// week of the table. nil when none reaches below `memo.minY` (on 1.4.3's paper a row grew under its handwriting up to its
    /// 1,200 lu cap, so only a line past the cap could; on 1.4.4's a stroke wholly inside its cell stays above it). A cell the
    /// layout lacks (a day of another week start's table, not drawn either), the memo's own strokes and every other key do not
    /// count.
    static func gridMemoBottom(_ page: InkPage, layout: MonthPageLayout) -> CGFloat? {
        var deepest: CGFloat?
        for (cell, bottom) in page.inkBottoms() where cell.day != nil {
            guard let rect = layout.cells[cell] else { continue }
            let y = rect.minY + bottom
            guard y.isFinite, y > layout.memo.minY else { continue }
            deepest = max(deepest ?? 0, y - layout.memo.minY)
        }
        return deepest
    }

    /// The common part of `neighborExtraBottom` and `neighborMemoBottom` (1.3's body of the former, unchanged): the strokes of
    /// `neighborInk` whose cell `counts`, measured against `area`'s top.
    private static func neighborBottom(_ neighborInk: [SpanPDFInk], area extra: CGRect, pageWidth: CGFloat,
                                       counts: (CellKey) -> Bool) -> CGFloat? {
        var deepest: CGFloat?
        func take(_ y: CGFloat) {
            guard y.isFinite else { return }
            deepest = max(deepest ?? y, y)
        }
        for item in neighborInk where counts(item.stroke.cell) {
            let origin = item.cellRect.origin
            let points = item.stroke.points
            for (index, point) in points.enumerated() {
                let x = origin.x + point.x
                let y = origin.y + point.y
                let half = max(point.sizeW, point.sizeH) / 2
                if x + half > 0, x - half < pageWidth {
                    take(y + half)
                }
                guard index > 0 else { continue }
                let previous = points[index - 1]
                let px = origin.x + previous.x
                let py = origin.y + previous.y
                let nib = max(half, max(previous.sizeW, previous.sizeH) / 2)
                for edge in [CGFloat(0), pageWidth] where (px - edge) * (x - edge) < 0 {
                    take(py + (y - py) * (edge - px) / (x - px) + nib)
                }
            }
        }
        guard let deepest = deepest, deepest > extra.minY else { return nil }
        return deepest - extra.minY
    }

    /// Height of the heading above the paper: the title row + the page's own row (month: the
    /// weekday row; week / day: the date row + the all-day band `laneCount × laneStep + bandPad`, 0
    /// without a lane; year: the month-name row). 1.8: `band` as `bandHeight`'s (nil, the default: unchanged).
    static func headingHeight(_ paper: PaperContent, band: InkPage? = nil) -> CGFloat {
        switch paper {
        case .month, .year:
            return titleHeight + labelRowHeight
        case .week, .day:
            return titleHeight + dateRowHeight + bandHeight(paper, band: band)
        }
    }

    /// `laneCount × laneStep(kind) + bandPad`; 0 without a lane (and on the month / year pages).
    /// 1.8 (docs/R1_8_CONTRACT.md §3.11, role B): `inked` is the page of the band's handwriting (`wa-…`, `da-…`); with lines in it the
    /// band is as deep as they need (their lowest point + `bandPad`), without a lane too. nil, or no line: the height above.
    static func bandHeight(_ paper: PaperContent, band inked: InkPage? = nil) -> CGFloat {
        let ink = bandInk(paper, band: inked).map { $0.stroke.bottom + bandPad }.max() ?? 0
        guard let band = paper.allDayBand, band.laneCount > 0 else { return ink }
        return max(ink, CGFloat(band.laneCount) * laneStep(paper.kind) + bandPad)
    }

    /// 1.8 (§3.11): the lines of the band's page that this paper's band has a cell for, with that cell's origin (paper x, band top).
    static func bandInk(_ paper: PaperContent, band inked: InkPage?) -> [(stroke: InkStroke, origin: CGPoint)] {
        guard let inked, let band = paper.allDayBand else { return [] }
        return inked.liveStrokes.compactMap { stroke in
            BandInkLayout.origin(of: stroke.cell, band: band).map { (stroke: stroke, origin: $0) }
        }
    }

    /// The PDF page: as wide as the paper, `headingHeight + paperRect.height` tall, no margins. 1.7: `itemBottoms` as
    /// `paperRect`'s (nil, the default: unchanged). 1.8: `band` as `bandHeight`'s.
    static func pageSize(_ paper: PaperContent, page: InkPage, neighborInk: [SpanPDFInk] = [],
                         itemBottoms: [CellKey: CGFloat]? = nil, band: InkPage? = nil) -> CGSize {
        let rect = paperRect(paper, page: page, neighborInk: neighborInk, itemBottoms: itemBottoms)
        return CGSize(width: rect.width, height: headingHeight(paper, band: band) + rect.height)
    }

    /// The week / day content with `layout.nowLine = nil` (a copy of the value-type layout, not a
    /// re-layout: everything else stays as on the screen); the month and year content as they are
    /// (their `nowLine` is always nil). Pure function (0-13, M6-23).
    static func stripNowLine(_ paper: PaperContent) -> PaperContent {
        switch paper {
        case .week(var content):
            content.layout.nowLine = nil
            return .week(content)
        case .day(var content):
            content.layout.nowLine = nil
            return .day(content)
        case .month, .year:
            return paper
        }
    }

    /// 1.3 (docs/M7C_CONTRACT.md §5.2, D17): the paper as the PDF draws it in `rect` (`paperRect`). A week laid out
    /// with its memo whose rectangle leaves the memo out (no handwriting in it, nor any coming in) is drawn without
    /// it (`cells[.extra]` left out of a copy of the layout, as `stripNowLine` does with the now line): the memo's
    /// strong line at 24:00 would otherwise leave its upper quarter (0.25 lu: the hairline snapped for `inkScale`
    /// lies over 1,919.75…1,920.75) along the bottom edge, where 1.2.3's week PDF has no line. So that PDF is
    /// 1.2.3's, pixel for pixel. The day keeps its free memo's line there, as it has since 1.1; every other paper
    /// and rectangle is drawn as it is. Pure function.
    static func paperInRect(_ paper: PaperContent, rect: CGRect) -> PaperContent {
        guard case .week(var content) = paper, content.layout.cells[.extra] != nil, rect.maxY <= content.layout.grid.maxY else { return paper }
        content.layout.cells[.extra] = nil
        return .week(content)
    }

    // MARK: - Rendering

    /// One PDF page of `paper` with the handwriting of `page`, titled `title` (`kCGPDFContextTitle`;
    /// the creator is `creator`). Order: the whole page in `PaperPalette.paper` → the heading → the
    /// paper through the page kind's `PaperRenderer` (zoom 1, a dummy `PaperView` whose
    /// `contentScaleFactor` is 2 for the hairline snapping, 0-4; 1.3: `paperInRect`) → the handwriting picture, when
    /// there is one. Empty `Data` means the renderer failed (`ExportBuilder` turns it into
    /// `ExportError.renderFailed`).
    ///
    /// 1.3 (docs/M7C_CONTRACT.md §3.11, D14, D17): `page` is the focus page's real page and goes through the
    /// door of `TransferGuard.allowsPDFPage` (`SpanGuard.checkForTransfer`; a page holding a window name gives
    /// empty data). `neighborInk` are the strokes of the window's other pages that reach into this page
    /// (`SpanComposer.neighborInk`: the real id, the owner's own cell, that cell's rect in this page's
    /// coordinates); they are drawn with the page's own strokes in one picture, in the drawing order, and only
    /// the part on the paper shows (the picture is the paper's rectangle). They are no `InkPage` and are not
    /// checked as one (`TransferGuard.cleanNeighborInk` only leaves out one with a window name). Without them
    /// (the default) the handwriting is 1.2.3's picture of `page.liveStrokes`.
    ///
    /// 1.7 (docs/R1_7_CONTRACT.md §2, §3.3, §3.10, 0q-52, 0q-64): `items` are the page's items and their pictures
    /// (`PDFPageItems.load`, waited for before this). They reach the paper through the dummy view's `itemsOverride` and are
    /// drawn in the screen's order — the paper, the items (`PaperItemsCPU`: the photos made smaller to their frame × 2
    /// px/pt and written as JPEG), the events with the paper's colour under them where they meet an item, the handwriting.
    /// `itemBottoms` (or else `items.bottoms`) bring the growing memo in (`paperRect`). nil (the default, and a page without
    /// items): 1.6.1's PDF, byte for byte.
    ///
    /// 1.8 (docs/R1_8_CONTRACT.md §3.11, role B): `band` is the page of the band's handwriting: its lines are drawn over the band at the
    /// place they have on the screen (the band is at zoom 1 here, as the paper), through the same door as `page`. The paper stays
    /// flat (no relief in a PDF). nil (the default), and a page without lines: 1.7's PDF, byte for byte.
    static func render(_ paper: PaperContent, page: InkPage, title: String, neighborInk: [SpanPDFInk] = [],
                       itemBottoms: [CellKey: CGFloat]? = nil, items: PDFPageItems? = nil, band: InkPage? = nil) -> Data {
        guard TransferGuard.allowsPDFPage(page), band.map({ TransferGuard.allowsPDFPage($0) }) ?? true else { return Data() }
        let neighborInk = neighborInk.isEmpty ? neighborInk : TransferGuard.cleanNeighborInk(neighborInk)
        let paper = stripNowLine(paper)
        let itemBottoms = itemBottoms ?? items?.bottoms
        let rect = paperRect(paper, page: page, neighborInk: neighborInk, itemBottoms: itemBottoms)
        let heading = headingHeight(paper, band: band)
        let size = pageSize(paper, page: page, neighborInk: neighborInk, itemBottoms: itemBottoms, band: band)
        guard size.width > 0, size.height > 0, size.width.isFinite, size.height.isFinite else { return Data() }

        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [
            kCGPDFContextTitle as String: title,
            kCGPDFContextCreator as String: creator,
        ]
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: size), format: format)
        let dummy = PaperView(content: paper)
        dummy.contentScaleFactor = inkScale
        // 1.7 (§3.10): the items through the view's `itemsOverride`; their JPEGs are made before the page is drawn (by
        // `PDFPageItems.load` off the main thread when it made them, else here).
        var placements: [PaperItemPlacement] = []
        var pictures: [String: CGImage] = [:]
        if let items = items, !items.items.isEmpty {
            dummy.itemsOverride = [paper.layout.pageId: items.items]
            placements = dummy.itemPlacements.filter { $0.rect.intersects(rect) }
            pictures = items.pictures ?? PaperItemsCPU.pdfPictures(PaperItemsCPU.shown(placements), images: items.images).pictures
        }

        return renderer.pdfData { context in
            context.beginPage()
            let ctx = context.cgContext
            ctx.setFillColor(PaperPalette.paper.cgColor)
            ctx.fill(CGRect(origin: .zero, size: size))

            drawHeading(paper, in: ctx, width: size.width, title: title, band: band)
            drawBandInk(paper, band: band, in: ctx, width: size.width)

            ctx.saveGState()
            ctx.translateBy(x: 0, y: heading)
            ctx.clip(to: rect)
            if !placements.isEmpty {
                drawWithItems(paperInRect(paper, rect: rect), placements: placements, pictures: pictures, in: ctx, rect: rect, view: dummy)
            } else {
                switch paperInRect(paper, rect: rect) {
                case .month(let content):
                    MonthPaper.draw(content, in: ctx, dirty: rect, zoom: 1, view: dummy)
                case .week(let content):
                    WeekPaper.draw(content, in: ctx, dirty: rect, zoom: 1, view: dummy)
                case .day(let content):
                    DayPaper.draw(content, in: ctx, dirty: rect, zoom: 1, view: dummy)
                case .year(let content):
                    YearPaper.draw(content, in: ctx, dirty: rect, zoom: 1, view: dummy)
                }
            }
            if neighborInk.isEmpty {
                if let image = InkSnapshot.image(strokes: page.liveStrokes, cells: paper.layout.cells, bounds: rect, zoom: 1, scale: inkScale) {
                    image.draw(in: rect)
                }
            } else {
                let ink = inkWithNeighbors(page, cells: paper.layout.cells, neighborInk: neighborInk)
                if let image = InkSnapshot.image(strokes: ink.strokes, cells: ink.cells, bounds: rect, zoom: 1, scale: inkScale) {
                    image.draw(in: rect)
                }
            }
            ctx.restoreGState()
        }
    }

    /// 1.7 (§3.10, 0q-70): the paper of `render` with items: the renderer's paper part, the items (`PaperItemsCPU.draw`), then
    /// its events part with the paper's colour laid where an event meets an item (the page's own rects of `placements`).
    private static func drawWithItems(_ paper: PaperContent, placements: [PaperItemPlacement], pictures: [String: CGImage],
                                      in ctx: CGContext, rect: CGRect, view: PaperView) {
        let under = placements.map(\.pageRect)
        switch paper {
        case .month(let content):
            MonthPaper.drawPaper(content, in: ctx, dirty: rect, zoom: 1, view: view)
            PaperItemsCPU.draw(placements, pictures: pictures, in: ctx, dirty: rect)
            MonthPaper.drawEvents(content, in: ctx, dirty: rect, zoom: 1, view: view, under: under)
        case .week(let content):
            WeekPaper.drawPaper(content, in: ctx, dirty: rect, zoom: 1, view: view)
            PaperItemsCPU.draw(placements, pictures: pictures, in: ctx, dirty: rect)
            WeekPaper.drawEvents(content, in: ctx, dirty: rect, zoom: 1, view: view, under: under)
        case .day(let content):
            DayPaper.drawPaper(content, in: ctx, dirty: rect, zoom: 1, view: view)
            PaperItemsCPU.draw(placements, pictures: pictures, in: ctx, dirty: rect)
            DayPaper.drawEvents(content, in: ctx, dirty: rect, zoom: 1, view: view, under: under)
        case .year(let content):
            YearPaper.draw(content, in: ctx, dirty: rect, zoom: 1, view: view)
        }
    }

    /// 1.3 (D17): the strokes and cells of one picture of the page's handwriting with the strokes coming in
    /// from its neighbours. Each neighbour stroke gets a cell of its own, a name only this picture uses
    /// ("pdf~in~<n>", never a page id's prefix or "span~", and none of the page's cells), placed at its
    /// `cellRect`; its id and points stay as they are. The order is the page's drawing order over both: the
    /// marker under the pens, then by time, then by id (`InkPage.liveStrokes`), the page's own stroke first
    /// where two are equal.
    static func inkWithNeighbors(_ page: InkPage, cells: [CellKey: CGRect], neighborInk: [SpanPDFInk]) -> (strokes: [InkStroke], cells: [CellKey: CGRect]) {
        var allCells = cells
        var entries: [(stroke: InkStroke, own: Bool)] = page.liveStrokes.map { ($0, true) }
        var number = 0
        for item in neighborInk {
            var key = CellKey(raw: "pdf~in~\(number)")
            while allCells[key] != nil {
                number += 1
                key = CellKey(raw: "pdf~in~\(number)")
            }
            number += 1
            allCells[key] = item.cellRect
            var stroke = item.stroke
            stroke.cell = key
            entries.append((stroke, false))
        }
        let ordered = entries.enumerated().sorted { a, b in
            let ka = a.element.stroke.tool == .marker ? 0 : 1
            let kb = b.element.stroke.tool == .marker ? 0 : 1
            if ka != kb { return ka < kb }
            if a.element.stroke.t != b.element.stroke.t { return a.element.stroke.t < b.element.stroke.t }
            if a.element.stroke.id != b.element.stroke.id { return a.element.stroke.id < b.element.stroke.id }
            if a.element.own != b.element.own { return a.element.own }
            return a.offset < b.offset
        }
        return (ordered.map(\.element.stroke), allCells)
    }

    // MARK: - Heading (§1.4: the title row, the page's row, the all-day band)

    private static func drawHeading(_ paper: PaperContent, in ctx: CGContext, width: CGFloat, title: String, band: InkPage?) {
        let titleFont = UIFont.systemFont(ofSize: titleFontSize, weight: .semibold)
        PaperText.drawLine(title, in: CGRect(x: titleInset, y: 0, width: max(0, width - 2 * titleInset), height: titleHeight),
                           font: titleFont, color: PaperPalette.ink1)
        let top = titleHeight
        switch paper {
        case .month(let content):
            drawMonthWeekdayRow(ctx, layout: content.layout, top: top, width: width)
        case .week(let content):
            drawWeekDateRow(ctx, layout: content.layout, top: top, width: width)
            drawBand(ctx, paper: paper, top: top + dateRowHeight, width: width, inked: band)
        case .day(let content):
            drawDayDateRow(ctx, layout: content.layout, top: top, width: width)
            drawBand(ctx, paper: paper, top: top + dateRowHeight, width: width, inked: band)
        case .year(let content):
            drawYearMonthRow(ctx, content: content, top: top, width: width)
        }
    }

    /// 月 火 水 木 金 土 日 centred over the 7 columns (200 lu), Saturday blue, Sunday red. 1.2 (§10.5):
    /// the order is the layout's and the colour goes with the weekday, as in the sticky header.
    private static func drawMonthWeekdayRow(_ ctx: CGContext, layout: MonthPageLayout, top: CGFloat, width: CGFloat) {
        let font = UIFont.systemFont(ofSize: labelFontSize, weight: .semibold)
        for (column, item) in PaperWords.monthHeaderColumns(layout, L.language).enumerated() {
            let rect = CGRect(x: CGFloat(column) * PaperSpec.monthColumnWidth, y: top, width: PaperSpec.monthColumnWidth, height: labelRowHeight)
            PaperText.drawLine(item.name, in: rect, font: font, color: PaperPalette.toneColor(item.tone), alignment: .center)
        }
        horizontalLine(ctx, y: top + labelRowHeight, from: 0, to: width, color: PaperPalette.line)
    }

    /// The 7 day headers of the week: the weekday letter and the day (「水 7」, 「10/1」 on the first
    /// of a month, the day first where the language has it so: `DateText.dayAndMonth`) 14 pt in the tone's colour, the holiday name 10 pt red under it; the column's
    /// today / weekend tint and its left line as on the screen. `language` and `region`: the app's, others in the tests.
    static func drawWeekDateRow(_ ctx: CGContext, layout: WeekPageLayout, top: CGFloat, width: CGFloat, language: UILanguage = L.language,
                                region: String? = Locale.current.region?.identifier) {
        let band = layout.allDayBand
        let font = UIFont.systemFont(ofSize: labelFontSize, weight: .semibold)
        let holidayFont = UIFont.systemFont(ofSize: holidayFontSize, weight: .regular)
        for (index, label) in layout.dateLabels.enumerated() {
            let x = index < band.columnMinX.count ? band.columnMinX[index] : label.frame.minX
            let columnWidth = band.columnWidth > 0 ? band.columnWidth : label.frame.width
            let cell = CGRect(x: x, y: top, width: columnWidth, height: dateRowHeight)
            if let tint = columnTint(todayColumn: layout.todayColumn, index: index, tone: label.tone, soft: false) {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(cell)
            }
            verticalLine(ctx, x: x, from: top, to: top + dateRowHeight, color: PaperPalette.line)
            let number = label.day.day == 1 ? DateText.dayAndMonth(label.day, language, region: region) : "\(label.day.day)"
            let text = PaperWords.weekColumnWeekday(label.day.weekday, columnWidth: columnWidth, language) + " " + number
            let color = PaperPalette.toneColor(label.tone)
            if let holiday = label.holidayName, !holiday.isEmpty {
                PaperText.drawLine(text, in: CGRect(x: x, y: top + 4, width: columnWidth, height: 18), font: font, color: color, alignment: .center)
                PaperText.drawLine(holiday, in: CGRect(x: x, y: top + 22, width: columnWidth, height: 14), font: holidayFont,
                                   color: PaperPalette.red, alignment: .center)
            } else {
                PaperText.drawLine(text, in: cell, font: font, color: color, alignment: .center)
            }
        }
        horizontalLine(ctx, y: top + dateRowHeight, from: 0, to: width, color: PaperPalette.line)
    }

    /// The day's date row: the title already carries the date, so the row only keeps the timeline
    /// column's tint and the gutter / memo lines (the 「終日」 label sits in the band's gutter).
    private static func drawDayDateRow(_ ctx: CGContext, layout: DayPageLayout, top: CGFloat, width: CGFloat) {
        let timeline = CGRect(x: PaperSpec.dayGutter, y: top, width: PaperSpec.dayTimelineRight - PaperSpec.dayGutter, height: dateRowHeight)
        let tone = layout.dateLabels.first?.tone ?? .normal
        if let tint = columnTint(todayColumn: layout.isToday ? 0 : nil, index: 0, tone: tone, soft: true) {
            ctx.setFillColor(tint.cgColor)
            ctx.fill(timeline)
        }
        verticalLine(ctx, x: PaperSpec.dayGutter, from: top, to: top + dateRowHeight, color: PaperPalette.lineStrong)
        verticalLine(ctx, x: PaperSpec.dayTimelineRight, from: top, to: top + dateRowHeight, color: PaperPalette.lineStrong)
        horizontalLine(ctx, y: top + dateRowHeight, from: 0, to: width, color: PaperPalette.line)
    }

    /// 「1月」…「12月」 centred over the 12 columns (x = 56 + i × 112), this month's in the accent
    /// colour like the sticky header's, a strong line at every column's left edge.
    private static func drawYearMonthRow(_ ctx: CGContext, content: YearPaperContent, top: CGFloat, width: CGFloat) {
        let font = UIFont.systemFont(ofSize: labelFontSize, weight: .semibold)
        let currentMonth = content.layout.todayCell?.yearMonthDay?.month
        for index in 0..<PaperSpec.yearColumns {
            let x = PaperSpec.yearGutter + CGFloat(index) * PaperSpec.yearColumnWidth
            verticalLine(ctx, x: x, from: top, to: top + labelRowHeight, color: PaperPalette.lineStrong)
            let name = DateText.monthName(index + 1, .full, L.language)
            let color = currentMonth == index + 1 ? PaperPalette.accent : PaperPalette.ink1
            PaperText.drawLine(name, in: CGRect(x: x, y: top, width: PaperSpec.yearColumnWidth, height: labelRowHeight),
                               font: font, color: color, alignment: .center)
        }
        horizontalLine(ctx, y: top + labelRowHeight, from: 0, to: width, color: PaperPalette.line)
    }

    /// The fixed all-day band (`AllDayBandLayout`, the same values as the screen's `AllDayBandView`):
    /// the column tints, 「終日」 in the gutter on the first lane, one rounded bar per event at
    /// `bar.minX … bar.maxX` (square on a side that continues past the range), lane `lane` at
    /// `bandPad / 2 + lane × laneStep(kind)`, 22 lu tall, its title in `PaperPalette.readableText`.
    /// Nothing without a lane (1.8: nor handwriting in the band, `inked`).
    private static func drawBand(_ ctx: CGContext, paper: PaperContent, top: CGFloat, width: CGFloat, inked: InkPage?) {
        let height = bandHeight(paper, band: inked)
        guard let band = paper.allDayBand, height > 0 else { return }
        let step = laneStep(paper.kind)
        let soft = paper.kind == .day
        for index in band.days.indices {
            let tone = index < band.tones.count ? band.tones[index] : .normal
            guard let tint = columnTint(todayColumn: band.todayColumn, index: index, tone: tone, soft: soft) else { continue }
            let x = index < band.columnMinX.count ? band.columnMinX[index] : 0
            ctx.setFillColor(tint.cgColor)
            ctx.fill(CGRect(x: x, y: top, width: band.columnWidth, height: height))
        }
        if paper.kind == .day {
            verticalLine(ctx, x: PaperSpec.dayGutter, from: top, to: top + height, color: PaperPalette.lineStrong)
            verticalLine(ctx, x: PaperSpec.dayTimelineRight, from: top, to: top + height, color: PaperPalette.lineStrong)
        }

        let laneTop = top + bandPad / 2
        let gutterFont = UIFont.systemFont(ofSize: gutterFontSize, weight: .regular)
        if let label = PaperWords.allDayLabel(widthPoints: band.gutter, fontSize: gutterFontSize, L.language) { // F-7
            PaperText.drawLine(label, in: CGRect(x: 0, y: laneTop, width: max(0, band.gutter - barTextPad), height: PaperSpec.allDayLane),
                               font: gutterFont, color: PaperPalette.ink3, alignment: .right)
        }

        let barFont = UIFont.systemFont(ofSize: barFontSize, weight: .semibold)
        for bar in band.bars where bar.maxX > bar.minX {
            let frame = CGRect(x: bar.minX, y: laneTop + CGFloat(bar.lane) * step, width: bar.maxX - bar.minX, height: PaperSpec.allDayLane)
            let path = PaperText.roundedPath(frame, radius: barCorner, squareLeft: bar.continuesLeft, squareRight: bar.continuesRight)
            ctx.setFillColor(PaperPalette.color(hex: bar.colorHex).cgColor)
            ctx.addPath(path)
            ctx.fillPath()
            let textRect = frame.insetBy(dx: barTextPad, dy: 0)
            guard textRect.width > barFontSize else { continue }
            ctx.saveGState()
            ctx.addPath(path)
            ctx.clip()
            PaperText.drawLine(bar.title, in: textRect, font: barFont, color: PaperPalette.readableText(on: bar.colorHex))
            ctx.restoreGState()
        }
        horizontalLine(ctx, y: top + height, from: 0, to: width, color: PaperPalette.lineStrong)
    }

    /// 1.8 (§3.11): the band's handwriting over the band.
    private static func drawBandInk(_ paper: PaperContent, band: InkPage?, in ctx: CGContext, width: CGFloat) {
        let ink = bandInk(paper, band: band)
        guard !ink.isEmpty else { return }
        let rect = CGRect(x: 0, y: 0, width: width, height: bandHeight(paper, band: band))
        let cells = Dictionary(ink.map { ($0.stroke.cell, CGRect(origin: $0.origin, size: rect.size)) }, uniquingKeysWith: { a, _ in a })
        guard let image = InkSnapshot.image(strokes: ink.map(\.stroke), cells: cells, bounds: rect, zoom: 1, scale: inkScale) else { return }
        ctx.saveGState()
        ctx.translateBy(x: 0, y: titleHeight + dateRowHeight)
        ctx.clip(to: rect)
        image.draw(in: rect)
        ctx.restoreGState()
    }

    // MARK: - Helpers

    /// Today wins (`todayTint`, the day page's `todayTintSoft`), then Saturday / Sunday / holiday
    /// (`weekendTint` / `weekendTintSoft`); nil for a plain weekday (the same rule as the paper's
    /// columns and the band view's).
    private static func columnTint(todayColumn: Int?, index: Int, tone: DayTone, soft: Bool) -> UIColor? {
        if todayColumn == index {
            return soft ? PaperPalette.todayTintSoft : PaperPalette.todayTint
        }
        guard tone != .normal else { return nil }
        return soft ? PaperPalette.weekendTintSoft : PaperPalette.weekendTint
    }

    private static func horizontalLine(_ ctx: CGContext, y: CGFloat, from x0: CGFloat, to x1: CGFloat, color: UIColor) {
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(1)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: x0, y: y - 0.5))
        ctx.addLine(to: CGPoint(x: x1, y: y - 0.5))
        ctx.strokePath()
    }

    private static func verticalLine(_ ctx: CGContext, x: CGFloat, from y0: CGFloat, to y1: CGFloat, color: UIColor) {
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(1)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: x + 0.5, y: y0))
        ctx.addLine(to: CGPoint(x: x + 0.5, y: y1))
        ctx.strokePath()
    }
}
