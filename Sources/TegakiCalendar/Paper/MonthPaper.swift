import Layout
import UIKit

/// The month page's paper (M2's `PaperView.draw`, moved here unchanged in appearance): grid lines,
/// date numbers (today / Saturday / Sunday-holiday / outside the month), holiday names, all-day bars,
/// timed chips and the memo area below the grid. Since M4b the text of a bar or a chip is clipped
/// to its frame (M4B_CONTRACT §4.2, D4): at the iPhone's readable zoom a 10 pt label is as tall as
/// a 20 lu chip, and it must never spill over its neighbours. Below the readable zoom (the M4c
/// overview) every text keeps its readable size in lu and shrinks with the paper (M4C_CONTRACT §3).
enum MonthPaper: PaperRenderer {
    private static let ruleStep: CGFloat = 50
    private static let ruleInset: CGFloat = 20
    /// Below this zoom the text keeps the size it has here and shrinks in proportion (M4c D3, §3.2).
    private nonisolated static var readable: CGFloat { ZoomPolicy.readableZoom(.month) }

    static func draw(_ content: MonthPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        drawPaper(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
        drawEvents(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
    }

    /// 1.7 (docs/R1_7_CONTRACT.md §3.10, 0q-59): the paper part of `draw` — the tints, the grid, the memo area and the date
    /// labels, the same calls in the same order. A paper that shows items draws this in `PaperView.draw`, the items above it
    /// (`PaperItemsLayer`) and the events part above them (`drawEvents`, the events layer). `draw` is the two parts in a row,
    /// so a paper without items is 1.6.1's, pixel for pixel.
    static func drawPaper(_ content: MonthPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if let relief = view.relief { return ReliefPaper.drawMonthPaper(content, relief: relief, in: ctx, dirty: dirty, zoom: zoom, view: view) }
        let scale = view.contentScaleFactor
        drawTints(ctx, content: content, dirty: dirty)
        drawGridLines(ctx, layout: content.layout, zoom: zoom, scale: scale)
        drawMemoArea(ctx, layout: content.layout, dirty: dirty, zoom: zoom, scale: scale, style: view.memoPaper)
        drawDateLabels(ctx, content: content, dirty: dirty, zoom: zoom)
    }

    /// 1.7 (§3.10, 0q-59, 0q-70): the events part of `draw` — the all-day bars and the timed chips, the same calls in the same
    /// order. `under` are the items' rects (paper units of this page): where a bar or a chip meets one, the paper's colour at
    /// 0.85 is laid first (`PaperItemUnderlay`): under a bar's box, and under a chip's words — the chip's text sits on the
    /// paper, so the box of what it draws (`chipTextBox`), not its whole frame (a photo still shows beside a short title).
    /// Empty (the default, every paper without items): nothing is laid. `onClear`: `ctx` is empty (`PaperEventsPiece`).
    static func drawEvents(_ content: MonthPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView,
                           under items: [CGRect] = [], onClear: Bool = false) {
        // 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14): the relief paper (ReliefPaper.swift); nil, the default, draws on below as today.
        if let relief = view.relief {
            return ReliefPaper.drawMonthEvents(content, relief: relief, in: ctx, dirty: dirty, zoom: zoom, under: items, onClear: onClear)
        }
        if !items.isEmpty {
            PaperItemUnderlay.fill(ctx, events: content.bars.map(\.frame), corner: 4, items: items, dirty: dirty, onClear: onClear)
            // Only the chips that meet an item here are measured (a text box lies inside its chip's place).
            let near = chips(content, meeting: items, dirty: dirty, zoom: zoom)
            PaperItemUnderlay.fill(ctx, events: near.compactMap { chipTextBox($0, zoom: zoom) }, items: items, dirty: dirty, onClear: onClear)
        }
        drawAllDayBars(ctx, content: content, dirty: dirty, zoom: zoom)
        drawTimedChips(ctx, content: content, dirty: dirty, zoom: zoom)
    }

    /// The chips drawn in `dirty` that meet one of `items`.
    static func chips(_ content: MonthPaperContent, meeting items: [CGRect], dirty: CGRect, zoom: CGFloat) -> [TimedChip] {
        content.chips.filter { chip in
            let place = chipPlace(chip.frame, zoom: zoom)
            return place.intersects(dirty) && items.contains { $0.intersects(place) }
        }
    }

    private static func drawTints(_ ctx: CGContext, content: MonthPaperContent, dirty: CGRect) {
        let layout = content.layout
        for label in content.labels {
            guard let cell = layout.cells[CellKey.day(label.day)], cell.intersects(dirty) else { continue }
            let tint: UIColor?
            if label.isToday {
                tint = PaperPalette.todayTint
            } else if !label.inMonth {
                tint = PaperPalette.outTint
            } else if label.tone != .normal {
                tint = PaperPalette.weekendTint
            } else {
                tint = nil
            }
            if let tint = tint {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(cell)
            }
        }
    }

    private static func drawGridLines(_ ctx: CGContext, layout: MonthPageLayout, zoom: CGFloat, scale: CGFloat) {
        let width = PaperSpec.monthWidth
        let gridBottom = layout.memo.minY
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.setStrokeColor(PaperPalette.line.cgColor)
        ctx.beginPath()
        for column in 1..<PaperSpec.monthColumns {
            PaperText.addVertical(ctx, x: CGFloat(column) * PaperSpec.monthColumnWidth, from: 0, to: gridBottom, zoom: zoom, scale: scale)
        }
        for row in layout.rows where row.index > 0 {
            PaperText.addHorizontal(ctx, y: row.frame.minY, from: 0, to: width, zoom: zoom, scale: scale)
        }
        ctx.strokePath()
    }

    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §4.4, 0f-22): the pattern under the separator follows `style` (`view.memoPaper`): the
    /// ruled lines exactly as before (the same calls in the same order), the dots of 「ドット方眼」 on the same rows
    /// (`MemoDots`), or nothing. The separator and the label 「メモ」 are drawn for every pattern.
    private static func drawMemoArea(_ ctx: CGContext, layout: MonthPageLayout, dirty: CGRect, zoom: CGFloat, scale: CGFloat,
                                     style: MemoPaperStyle) {
        let memo = layout.memo
        guard memo.height > 0 else { return }
        let width = PaperSpec.monthWidth

        // Separator between the grid and the memo area (a little stronger than the grid lines).
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.setStrokeColor(PaperPalette.lineStrong.cgColor)
        ctx.beginPath()
        PaperText.addHorizontal(ctx, y: memo.minY, from: 0, to: width, zoom: zoom, scale: scale)
        ctx.strokePath()

        switch style {
        case .ruled:
            // Faint ruled lines every 50 lu, inset 20 lu on both sides.
            ctx.setStrokeColor(PaperPalette.rule.cgColor)
            ctx.beginPath()
            var y = memo.minY + ruleStep
            while y < memo.maxY {
                if y >= dirty.minY - 1, y <= dirty.maxY + 1 {
                    PaperText.addHorizontal(ctx, y: y, from: ruleInset, to: width - ruleInset, zoom: zoom, scale: scale)
                }
                y += ruleStep
            }
            ctx.strokePath()
        case .dots:
            // 1.4.2: a dot on the grid's columns (x 30…1,380) on every row of the ruled lines.
            MemoDots.draw(ctx, top: memo.minY, bottom: memo.maxY, left: 0, right: width, inset: ruleInset, rowStep: ruleStep,
                          dirty: dirty, zoom: zoom, scale: scale)
        case .plain:
            break
        }

        // Small 「メモ」 label at the top-left, as on the web version.
        let labelSize = PaperText.fontSize(PaperText.memoLabel, zoom: zoom, readable: readable)
        let labelFont = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
        let labelRect = CGRect(x: ruleInset, y: memo.minY + 6, width: 200, height: labelFont.lineHeight + 2)
        if labelRect.intersects(dirty) {
            PaperText.drawLine(L.text("paper.memo"), in: labelRect, font: labelFont, color: PaperPalette.memoLabel, kern: labelSize * 0.15)
        }
    }

    private static func drawDateLabels(_ ctx: CGContext, content: MonthPaperContent, dirty: CGRect, zoom: CGFloat) {
        let dateSize = PaperText.fontSize(PaperText.monthDate, zoom: zoom, readable: readable)
        let dateFont = UIFont.monospacedDigitSystemFont(ofSize: dateSize, weight: .semibold)
        let holidaySize = PaperText.fontSize(PaperText.monthHoliday, zoom: zoom, readable: readable)
        let holidayFont = UIFont.systemFont(ofSize: holidaySize, weight: .regular)
        let holidayFit = PaperWords.monthHolidayFit(L.language) // F-3

        for label in content.labels {
            let frame = label.frame
            guard frame.intersects(dirty) else { continue }
            let alpha: CGFloat = label.inMonth ? 1 : 0.4
            let number = "\(label.day.day)"
            let numberWidth = PaperText.width(of: number, font: dateFont)

            // The number sits in a circle-sized box at the left of the header; today fills the circle.
            let box = frame.height
            let boxWidth = max(box, numberWidth + box * 0.4)
            let numberBox = CGRect(x: frame.minX, y: frame.minY, width: boxWidth, height: box)

            let numberColor: UIColor
            if label.isToday {
                ctx.setFillColor(PaperPalette.accent.withAlphaComponent(alpha).cgColor)
                ctx.addPath(UIBezierPath(roundedRect: numberBox, cornerRadius: box / 2).cgPath)
                ctx.fillPath()
                numberColor = .white
            } else {
                numberColor = PaperPalette.toneColor(label.tone)
            }
            PaperText.drawLine(number, in: numberBox, font: dateFont, color: numberColor.withAlphaComponent(alpha),
                               alignment: .center)

            // Holiday name next to the number, truncated to the rest of the header.
            let holidayName = label.holidayName ?? content.holidayNames[label.day]
            if let name = holidayName, !name.isEmpty {
                let gap: CGFloat = 4
                let nameRect = CGRect(x: numberBox.maxX + gap, y: frame.minY,
                                      width: max(0, frame.maxX - numberBox.maxX - gap - 2), height: frame.height)
                if nameRect.width > holidaySize {
                    PaperText.drawLine(name, in: nameRect, font: holidayFont, color: PaperPalette.red.withAlphaComponent(alpha), fit: holidayFit)
                }
            }
        }
    }

    private static func drawAllDayBars(_ ctx: CGContext, content: MonthPaperContent, dirty: CGRect, zoom: CGFloat) {
        let size = PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: readable)
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let radius: CGFloat = 4
        let inMonth = Set(content.labels.filter { $0.inMonth }.map { $0.day })

        for bar in content.bars {
            let frame = bar.frame
            guard frame.intersects(dirty), frame.width > 0, frame.height > 0 else { continue }
            let alpha: CGFloat = barIsOutsideMonth(bar, layout: content.layout, inMonth: inMonth) ? 0.55 : 1
            let fill = PaperPalette.color(hex: bar.colorHex)

            let path = PaperText.roundedPath(frame, radius: radius, squareLeft: bar.continuesLeft, squareRight: bar.continuesRight)
            ctx.setFillColor(fill.withAlphaComponent(alpha).cgColor)
            ctx.addPath(path)
            ctx.fillPath()

            // The title, clipped to the bar's shape (like the week / day boxes).
            let pad = size * 0.4
            let textRect = frame.insetBy(dx: pad, dy: 0)
            if textRect.width > size {
                let text = PaperPalette.readableText(on: bar.colorHex).withAlphaComponent(alpha)
                ctx.saveGState()
                ctx.addPath(path)
                ctx.clip()
                PaperText.drawLine(bar.title, in: textRect, font: font, color: text)
                ctx.restoreGState()
            }
        }
    }

    private static func drawTimedChips(_ ctx: CGContext, content: MonthPaperContent, dirty: CGRect, zoom: CGFloat) {
        let size = PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: readable)
        let titleFont = UIFont.systemFont(ofSize: size, weight: .medium)
        let timeFont = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .regular)
        let moreFont = UIFont.systemFont(ofSize: size, weight: .semibold)
        let inMonth = Set(content.labels.filter { $0.inMonth }.map { $0.day })

        for chip in content.chips {
            let frame = chip.frame, place = chipPlace(frame, zoom: zoom)
            guard place.intersects(dirty), frame.width > 0, frame.height > 0 else { continue }
            let alpha: CGFloat = inMonth.contains(chip.day) ? 1 : 0.55
            let pad = size * 0.35
            var x = frame.minX + pad

            // Everything of the chip (「+n件」, the dot, the time, the title) is clipped to its place.
            ctx.saveGState()
            ctx.clip(to: place)
            defer { ctx.restoreGState() }

            if chip.moreCount > 0 {
                let text = chip.title.isEmpty ? LayoutWords.of(L.language).more(chip.moreCount) : chip.title
                let rect = CGRect(x: x, y: frame.minY, width: max(0, frame.maxX - pad - x), height: frame.height)
                PaperText.drawLine(text, in: rect, font: moreFont, color: PaperPalette.ink2.withAlphaComponent(alpha), wholeLetters: true)
                continue
            }

            // Colour dot
            let dot = size * 0.55
            let dotRect = CGRect(x: x, y: frame.midY - dot / 2, width: dot, height: dot)
            ctx.setFillColor(PaperPalette.color(hex: chip.colorHex).withAlphaComponent(alpha).cgColor)
            ctx.fillEllipse(in: dotRect)
            x = dotRect.maxX + size * 0.3

            // "9:00"
            if !chip.timeText.isEmpty {
                let timeWidth = PaperText.width(of: chip.timeText, font: timeFont)
                let timeRect = CGRect(x: x, y: frame.minY, width: min(timeWidth, max(0, frame.maxX - pad - x)),
                                      height: frame.height)
                PaperText.drawLine(chip.timeText, in: timeRect, font: timeFont, color: PaperPalette.ink2.withAlphaComponent(alpha), wholeLetters: true)
                x = timeRect.maxX + size * 0.3
            }

            // Title, truncated with an ellipsis.
            let titleRect = CGRect(x: x, y: frame.minY, width: max(0, frame.maxX - pad - x), height: frame.height)
            if titleRect.width > size {
                PaperText.drawLine(chip.title, in: titleRect, font: titleFont, color: PaperPalette.ink1.withAlphaComponent(alpha), wholeLetters: true)
            }
        }
    }

    /// Where a chip in `frame` is drawn at `zoom`: on a page made small a line of its words is higher than the frame, and the feet of
    /// g, p and ç reach a hair into the next one's, above the letters there (up to 1.8 the frame cut them flat). The chips keep their places.
    nonisolated static func chipPlace(_ frame: CGRect, zoom: CGFloat) -> CGRect {
        guard frame.width > 0, frame.height > 0 else { return frame }
        return PaperText.linePlace(frame, UIFont.systemFont(ofSize: PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: readable), weight: .medium))
    }

    /// 1.7 (§3.10, 0q-70): the box of what `drawTimedChips` draws of `chip` at `zoom` — the text's bounding box: from the
    /// dot (or the start of 「+n件」) to the end of the last words drawn (the time, the title as far as it fits), the line's
    /// height, with a hair (0.15 of the type size) around for the glyphs' soft edges, inside the chip's place (`chipPlace`). The same
    /// x-progression as `drawTimedChips` (pad 0.35, dot 0.55, gaps 0.3 of the type size; a title only when its room is wider
    /// than the type size); `PaperItemsDrawTests` checks that nothing of the chip is drawn outside it. nil when the chip
    /// draws nothing. Any thread (`PaperEventsPiece.measureAhead`).
    nonisolated static func chipTextBox(_ chip: TimedChip, zoom: CGFloat) -> CGRect? {
        let frame = chip.frame
        guard frame.width > 0, frame.height > 0 else { return nil }
        let size = PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: readable)
        let pad = size * 0.35
        let start = frame.minX + pad
        var x = start
        var end = start
        let line: CGFloat
        if chip.moreCount > 0 {
            let moreFont = UIFont.systemFont(ofSize: size, weight: .semibold)
            let text = chip.title.isEmpty ? LayoutWords.of(L.language).more(chip.moreCount) : chip.title
            end = x + min(PaperText.keptWidth(of: text, font: moreFont), max(0, frame.maxX - pad - x))
            line = moreFont.lineHeight
        } else {
            let titleFont = UIFont.systemFont(ofSize: size, weight: .medium)
            let timeFont = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .regular)
            let dot = size * 0.55
            end = x + dot
            x += dot + size * 0.3
            if !chip.timeText.isEmpty {
                let timeWidth = min(PaperText.keptWidth(of: chip.timeText, font: timeFont), max(0, frame.maxX - pad - x))
                end = max(end, x + timeWidth)
                x += timeWidth + size * 0.3
            }
            let titleWidth = max(0, frame.maxX - pad - x)
            if titleWidth > size, !chip.title.isEmpty {
                end = max(end, x + min(PaperText.keptWidth(of: chip.title, font: titleFont), titleWidth))
            }
            line = max(titleFont.lineHeight, timeFont.lineHeight, dot)
        }
        let hair = size * 0.15
        let box = CGRect(x: start - hair, y: frame.midY - line / 2 - hair, width: end - start + 2 * hair, height: line + 2 * hair)
            .intersection(chipPlace(frame, zoom: zoom))
        guard !box.isNull, box.width > 0, box.height > 0 else { return nil }
        return box
    }

    /// True when every day the bar covers lies outside the month (the bar is then faded like its cells).
    private static func barIsOutsideMonth(_ bar: AllDayBar, layout: MonthPageLayout, inMonth: Set<DayKey>) -> Bool {
        guard bar.row >= 0, bar.row < layout.rows.count else { return false }
        let days = layout.rows[bar.row].days
        let columnWidth = PaperSpec.monthColumnWidth
        let first = max(0, min(days.count - 1, Int(floor(bar.frame.minX / columnWidth))))
        let last = max(0, min(days.count - 1, Int(floor((bar.frame.maxX - 1) / columnWidth))))
        guard first <= last else { return false }
        for column in first...last where inMonth.contains(days[column]) {
            return false
        }
        return true
    }
}
