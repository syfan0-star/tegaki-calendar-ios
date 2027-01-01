import Layout
import UIKit

/// The day page's paper (contract §3.4, M4B_CONTRACT §2.5): the timeline column (tinted on today /
/// weekends), the hour grid, the memo area on the right with its ruled lines, the timed event boxes
/// and the now line. The date header and, since M4b, the all-day band are the fixed views above
/// the paper (`StickyHeaderView`, `AllDayBandView`): the paper starts at 0:00. Since 1.1
/// (M7A_CONTRACT §3.3) the paper goes on below 24:00 with the free memo area 「自由メモ」 (`extra`, the
/// whole width): the timeline's tint and its vertical lines stop at 24:00, a strong line marks
/// 24:00, ruled lines every 50 lu run to the bottom of the paper, as in the month's memo area.
enum DayPaper: PaperRenderer {
    static func draw(_ content: DayPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        drawPaper(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
        drawEvents(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
    }

    /// 1.7 (docs/R1_7_CONTRACT.md §3.10, 0q-59): the paper part of `draw` — steps 1 to 5 (the timeline, the hour grid, the
    /// memo column and the free memo below 24:00), the same calls in the same order. A paper that shows items draws this in
    /// `PaperView.draw`, the items above it and the events part (`drawEvents`) above them; `draw` is the two parts in a row,
    /// so a paper without items is 1.6.1's, pixel for pixel.
    static func drawPaper(_ content: DayPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if view.relief != nil { return ReliefPaper.drawDayPaper(content, in: ctx, dirty: dirty, zoom: zoom, view: view) }
        let layout = content.layout
        let scale = view.contentScaleFactor
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §4.3, §4.4): the memo paper's pattern, read once here and passed down.
        let style = view.memoPaper
        let gutter = PaperSpec.dayGutter
        let timelineRight = PaperSpec.dayTimelineRight
        // 1.1: the 24 hours (0:00–24:00), not the whole paper.
        let height = layout.grid.maxY

        // 1. Timeline column tint (today over weekend / holiday), 0:00–24:00.
        let tint: UIColor?
        if layout.isToday {
            tint = PaperPalette.todayTintSoft
        } else if layout.dateLabels.first?.tone != .normal {
            tint = PaperPalette.weekendTintSoft
        } else {
            tint = nil
        }
        if let tint = tint {
            let rect = CGRect(x: gutter, y: 0, width: timelineRight - gutter, height: height)
            if rect.intersects(dirty) {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(rect)
            }
        }

        // 2. The gutter's and the timeline's right lines run 0:00–24:00.
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.setStrokeColor(PaperPalette.lineStrong.cgColor)
        ctx.beginPath()
        PaperText.addVertical(ctx, x: gutter, from: 0, to: height, zoom: zoom, scale: scale)
        PaperText.addVertical(ctx, x: timelineRight, from: 0, to: height, zoom: zoom, scale: scale)
        ctx.strokePath()

        // 3. Hour grid in the timeline column, labels right-aligned at x = 64.
        let grid = layout.grid
        let readable = ZoomPolicy.readableZoom(.day)
        TimeGridPaper.drawHourGrid(ctx, gridTop: grid.minY, hourHeight: PaperSpec.dayHourHeight, x0: gutter, x1: timelineRight,
                                   labelX: gutter - 8, labelSize: PaperText.dayTimeLabel, dirty: dirty, zoom: zoom, scale: scale,
                                   readable: readable)

        // 4. Memo area: ruled lines every 50 lu and the 「メモ」 label (same look as the month's memo area).
        // 1.4.2 (§4.4, 0f-22): the lines as before for the ruled paper (the same calls in the same order); 「ドット方眼」's dots
        // on the same rows (the grid's columns 680…980, above the free memo's); nothing on blank paper. The label always.
        let memo = layout.memo
        ctx.setLineWidth(PaperText.hairline(zoom))
        switch style {
        case .ruled:
            ctx.setStrokeColor(PaperPalette.rule.cgColor)
            ctx.beginPath()
            var y = grid.minY + PaperSpec.dayRuleStep
            while y < grid.maxY {
                if y >= dirty.minY - 1, y <= dirty.maxY + 1 {
                    PaperText.addHorizontal(ctx, y: y, from: memo.minX + PaperSpec.dayRuleInset, to: memo.maxX - PaperSpec.dayRuleInset,
                                            zoom: zoom, scale: scale)
                }
                y += PaperSpec.dayRuleStep
            }
            ctx.strokePath()
        case .dots:
            MemoDots.draw(ctx, top: grid.minY, bottom: grid.maxY, left: memo.minX, right: memo.maxX, inset: PaperSpec.dayRuleInset,
                          rowStep: PaperSpec.dayRuleStep, dirty: dirty, zoom: zoom, scale: scale)
        case .plain:
            break
        }
        let labelSize = PaperText.fontSize(PaperText.memoLabel, zoom: zoom, readable: readable)
        let labelFont = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
        let labelRect = CGRect(x: memo.minX + PaperSpec.dayRuleInset, y: grid.minY + 6, width: 200, height: labelFont.lineHeight + 2)
        if labelRect.intersects(dirty) {
            PaperText.drawLine(L.text("paper.memo"), in: labelRect, font: labelFont, color: PaperPalette.memoLabel, kern: labelSize * 0.15)
        }

        // 5. 1.1: the free memo area below 24:00 (`extra`).
        drawExtra(ctx, layout: layout, dirty: dirty, zoom: zoom, scale: scale, readable: readable, style: style)
    }

    /// 1.7 (§3.10, 0q-59, 0q-70): the events part of `draw` — today's step 6 (the timed boxes, then the now line across the
    /// timeline column), the same calls in the same order. `under` are the items' rects (paper units of this page): where a box
    /// meets one, the paper's colour at 0.85 is laid under the box first (`PaperItemUnderlay`). Empty (the default, every paper
    /// without items): nothing is laid. `onClear`: `ctx` is empty (`PaperEventsPiece`); `beside`: slabs
    /// that are not drawn here, the relief paper lays no shadow on them.
    static func drawEvents(_ content: DayPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView,
                           under items: [CGRect] = [], onClear: Bool = false, beside: [CGRect] = []) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if let relief = view.relief {
            return ReliefPaper.drawTimedEvents(content.layout, kind: .day, relief: relief, in: ctx, dirty: dirty, zoom: zoom, under: items,
                                               onClear: onClear, beside: beside)
        }
        let layout = content.layout
        let readable = ZoomPolicy.readableZoom(.day)
        if !items.isEmpty {
            PaperItemUnderlay.fill(ctx, events: layout.timedBoxes.map(\.frame), corner: 6, items: items, dirty: dirty, onClear: onClear)
        }

        // 6. Timed boxes, then the now line across the timeline column.
        TimeGridPaper.drawBoxes(ctx, boxes: layout.timedBoxes, textSize: PaperText.dayEvent, dirty: dirty, zoom: zoom, readable: readable)
        if let line = layout.nowLine, line.y >= dirty.minY - 8, line.y <= dirty.maxY + 8 {
            TimeGridPaper.drawNowLine(ctx, line: line, dotRadius: nowDotRadius(zoom), zoom: zoom)
        }
    }

    /// The radius of the dot of the now line (paper units).
    static func nowDotRadius(_ zoom: CGFloat) -> CGFloat { max(6, 4 / zoom) }

    /// 1.1 (M7A_CONTRACT §3.3, M7A-10): the free memo area below 24:00 — a `lineStrong` line at its
    /// top (0…1000, like the month's line above its memo area), ruled lines every `dayRuleStep` lu
    /// over x `dayRuleInset`…1000 − `dayRuleInset` down to its bottom, and the label 「自由メモ」 at
    /// (`dayRuleInset`, top + 6) in the look of the right column's 「メモ」 (a different name, so the
    /// page does not show two 「メモ」). Only what meets `dirty`; nothing for a layout without it.
    /// 1.3 (docs/M7C_CONTRACT.md §5.2): the drawing is `FreeMemoPaper.draw`, shared with the week memo
    /// (the same calls in the same order as 1.2.3's body here). 1.4.2 (docs/R1_4_2_CONTRACT.md §4.3): `style` is the memo
    /// paper's pattern `draw` read from its view.
    private static func drawExtra(_ ctx: CGContext, layout: DayPageLayout, dirty: CGRect, zoom: CGFloat, scale: CGFloat, readable: CGFloat,
                                  style: MemoPaperStyle) {
        let extra = layout.extra
        guard layout.cells[.extra] != nil, extra.height > 0, extra.width > 0 else { return }
        FreeMemoPaper.draw(ctx, area: extra, dirty: dirty, zoom: zoom, scale: scale, readable: readable, style: style)
    }

    /// The heading of the free memo area below 24:00 (M7A_CONTRACT §6.2); since 1.3 `FreeMemoPaper.label`.
    static let freeMemoLabel = FreeMemoPaper.label
}
