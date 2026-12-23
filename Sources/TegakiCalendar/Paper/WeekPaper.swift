import Layout
import UIKit

/// The week page's paper (contract §3.3, M4B_CONTRACT §2.5): column tints, the hour grid with the
/// gutter labels, the timed event boxes and the now line. The weekday / date headers and, since
/// M4b, the all-day band live in the fixed views above the paper (`StickyHeaderView`,
/// `AllDayBandView`), not on the paper: the paper starts at 0:00. 1.3 (docs/M7C_CONTRACT.md §5.2): a week laid
/// out with its memo (`WeekLayoutInput.freeMemo`) goes on below 24:00 with the free memo 「自由メモ」 (`extra`,
/// the whole width), drawn by the day's function (`FreeMemoPaper`): the column tints and the time column's
/// line stop at 24:00, a strong line marks 24:00, ruled lines every 50 lu run to the bottom of the paper. A week without the
/// memo is 1.2.3's paper, pixel for pixel. 1.3 drew only ruled lines (the owner's choice Q2 A); since 1.4.2
/// (docs/R1_4_2_CONTRACT.md §4.4) the memo follows 設定 › 「メモ欄の紙」 (`view.memoPaper`; ruled lines by default), as every
/// memo area does.
enum WeekPaper: PaperRenderer {
    static func draw(_ content: WeekPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        drawPaper(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
        drawEvents(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
    }

    /// 1.7 (docs/R1_7_CONTRACT.md §3.10, 0q-59): the paper part of `draw` — steps 1 to 3 and the memo below 24:00, the same
    /// calls in the same order. A paper that shows items draws this in `PaperView.draw`, the items above it and the events part
    /// (`drawEvents`) above them; `draw` is the two parts in a row, so a paper without items is 1.6.1's, pixel for pixel.
    static func drawPaper(_ content: WeekPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if view.relief != nil { return ReliefPaper.drawWeekPaper(content, in: ctx, dirty: dirty, zoom: zoom, view: view) }
        let layout = content.layout
        let scale = view.contentScaleFactor
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §4.3): the memo paper's pattern, read once here and passed to the memo.
        let style = view.memoPaper
        let gutter = PaperSpec.weekGutter
        let width = PaperSpec.weekWidth
        // 1.3: the 24 hours (0:00–24:00), not the whole paper (the same for a week without the memo).
        let height = layout.grid.maxY

        // 1. Column tints (today over weekend / holiday), 0:00–24:00.
        for (column, label) in layout.dateLabels.enumerated() {
            let tint: UIColor?
            if layout.todayColumn == column {
                tint = PaperPalette.todayTint
            } else if label.tone != .normal {
                tint = PaperPalette.weekendTint
            } else {
                tint = nil
            }
            guard let tint = tint else { continue }
            let frame = layout.columnFrame(column)
            let rect = CGRect(x: frame.minX, y: 0, width: frame.width, height: height)
            guard rect.intersects(dirty) else { continue }
            ctx.setFillColor(tint.cgColor)
            ctx.fill(rect)
        }

        // 2. The gutter's right line runs 0:00–24:00.
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.setStrokeColor(PaperPalette.lineStrong.cgColor)
        ctx.beginPath()
        PaperText.addVertical(ctx, x: gutter, from: 0, to: height, zoom: zoom, scale: scale)
        ctx.strokePath()

        // 3. Hour grid, column lines and time labels.
        let grid = layout.grid
        let readable = ZoomPolicy.readableZoom(.week)
        TimeGridPaper.drawHourGrid(ctx, gridTop: grid.minY, hourHeight: PaperSpec.weekHourHeight, x0: gutter, x1: width,
                                   labelX: gutter - 8, labelSize: PaperText.weekTimeLabel, dirty: dirty, zoom: zoom, scale: scale,
                                   readable: readable)
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.setStrokeColor(PaperPalette.line.cgColor)
        ctx.beginPath()
        for column in 1..<PaperSpec.weekColumns {
            let x = gutter + CGFloat(column) * PaperSpec.weekColumnWidth
            PaperText.addVertical(ctx, x: x, from: grid.minY, to: grid.maxY, zoom: zoom, scale: scale)
        }
        ctx.strokePath()

        // 1.3: the week memo below 24:00 (`extra`), the day's free memo.
        if layout.cells[.extra] != nil {
            FreeMemoPaper.draw(ctx, area: layout.extra, dirty: dirty, zoom: zoom, scale: scale, readable: readable, style: style)
        }
    }

    /// 1.7 (§3.10, 0q-59, 0q-70): the events part of `draw` — the timed boxes, then the now line above them (today's steps 4
    /// and 5, the same calls in the same order). `under` are the items' rects (paper units of this page): where a box meets
    /// one, the paper's colour at 0.85 is laid under the box first (`PaperItemUnderlay`; a past box is drawn at about 0.64).
    /// Empty (the default, every paper without items): nothing is laid. `onClear`: `ctx` is empty (`PaperEventsPiece`); `beside`: slabs
    /// that are not drawn here, the relief paper lays no shadow on them.
    static func drawEvents(_ content: WeekPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView,
                           under items: [CGRect] = [], onClear: Bool = false, beside: [CGRect] = []) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if let relief = view.relief {
            return ReliefPaper.drawTimedEvents(content.layout, kind: .week, relief: relief, in: ctx, dirty: dirty, zoom: zoom, under: items,
                                               onClear: onClear, beside: beside)
        }
        let layout = content.layout
        let readable = ZoomPolicy.readableZoom(.week)
        if !items.isEmpty {
            PaperItemUnderlay.fill(ctx, events: layout.timedBoxes.map(\.frame), corner: 6, items: items, dirty: dirty, onClear: onClear)
        }

        // 4. Timed boxes.
        TimeGridPaper.drawBoxes(ctx, boxes: layout.timedBoxes, textSize: PaperText.weekEvent, dirty: dirty, zoom: zoom, readable: readable)

        // 5. The now line, above the boxes.
        if let line = layout.nowLine, line.y >= dirty.minY - 8, line.y <= dirty.maxY + 8 {
            TimeGridPaper.drawNowLine(ctx, line: line, dotRadius: nowDotRadius(zoom), zoom: zoom)
        }
    }

    /// The radius of the dot of the now line (paper units).
    static func nowDotRadius(_ zoom: CGFloat) -> CGFloat { max(5, 4 / zoom) }
}
