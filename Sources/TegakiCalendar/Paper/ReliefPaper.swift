import Layout
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the P rows), §3.12, §3.13, §3.14; D78 §8.1, §9.1; role P): the paper in relief.
//
// - Only with `PaperView.relief` set (the canvas sets it, R8-2): each renderer's part asks here first (`MonthPaper.drawPaper`,
//   `drawEvents`, the week's and the day's, `YearPaper.draw`), one new line each, and returns. With nil (the default, the PDF,
//   every frozen test) not one of these lines runs, so today's paper is drawn by today's code, pixel for pixel (§3.14).
// - The relief page is drawn here in full, in the colours of §3.13 (`ReliefInk`, the Kit's `ReliefPalette`), because
//   `PaperPalette` and the renderers' lines are not changed (§2, §5.3): the same steps in the same order as the flat page, with
//   the slabs between the tints and the lines (the day slabs) and the events as slabs (the event slabs).
// - Layers (§3.12): paper → day slabs (the paper part) → 1.7's items → event slabs → the now line (the events part) → ink.
//   A paper without items draws both parts in a row, so the order is the same.
// - The face stays where the cell or the box is (the ink is a layer of its own and must not drift from it); the thickness (the
//   side band, `ReliefThinForm.sideBand`) and the shadow go down, inside the cell's or the box's own rectangle, so nothing
//   reaches a neighbour (§3.12). Thin form (0r-58): the side is only the band below the face; no edge line where one lu is
//   smaller than one pixel. The month's and the year's slabs are put together from a few small prepared pictures and plain
//   fills (`ReliefSlabPlan`, ReliefShade.swift); the week's and the day's events one by one, each over its soft shadow.
// - The PDF makes its own `PaperView` and leaves `relief` nil: it is flat (§3.12).

// MARK: - The colours (§3.13)

/// The relief paper's colours (§3.13), from the Kit's table `ReliefPalette` through the paper's own hex reading. The tints of
/// today, the weekend and the days outside the month are today's translucent ones (`PaperPalette`; §3.13 gives no new value).
enum ReliefInk {
    static let paper = PaperPalette.color(hex: ReliefPalette.paper)
    static let slabFace = PaperPalette.color(hex: ReliefPalette.slabFace)
    static let ink1 = PaperPalette.color(hex: ReliefPalette.ink1)
    static let ink2 = PaperPalette.color(hex: ReliefPalette.ink2)
    static let ink3 = PaperPalette.color(hex: ReliefPalette.ink3)
    static let line = PaperPalette.color(hex: ReliefPalette.line)
    static let lineStrong = PaperPalette.color(hex: ReliefPalette.lineStrong)
    static let rule = PaperPalette.color(hex: ReliefPalette.rule)
    static let red = PaperPalette.color(hex: ReliefPalette.red)
    static let blue = PaperPalette.color(hex: ReliefPalette.blue)
    static let accent = PaperPalette.color(hex: ReliefPalette.accent)
    static let nowLine = PaperPalette.color(hex: ReliefPalette.nowLine)
    /// The warm brown of the shadows and the edges ("温かい茶色", D78 §8.1), used at a low alpha.
    static let shadowBrown = UIColor(red: 56 / 255, green: 44 / 255, blue: 24 / 255, alpha: 1)
    /// The side band of a day slab: the face seen from below.
    static let slabSide = PaperPalette.color(hex: ReliefPalette.slabSide)
    /// The light from above on a face (a one-point line at its top).
    static let light = UIColor(white: 1, alpha: 0.85)
    /// The edge line of a slab (one point, only where one lu is at least one pixel).
    static let edge = shadowBrown.withAlphaComponent(0.12)
    /// The same with 「コントラストを上げる」: a day's slab has no colour of its own to darken, as an event's has (5 : 1 against the face).
    static let darkEdge = ink2

    /// A date's colour by its tone, as `PaperPalette.toneColor` in the relief colours.
    static func toneColor(_ tone: DayTone, normal: UIColor = ink1) -> UIColor {
        switch tone {
        case .saturday: return blue
        case .sundayOrHoliday: return red
        case .normal: return normal
        }
    }

    /// An event's slab colours (`EventTint`, §3.13) as colours.
    struct Tint {
        var face: UIColor
        var text: UIColor
        var edge: UIColor
        /// The event's own colour (the left stripe, the dot, the ring of the event in progress).
        var event: UIColor
        /// The title and the time on an event's slab (`ReliefPalette.wordStrength`): over, at 0.74; the time at 0.92 of its title's; each
        /// stronger where that would be under 4.5 : 1 (7 : 1).
        var title: UIColor
        var time: UIColor
    }

    static func tint(hex: String, past: Bool, increasedContrast: Bool) -> Tint {
        let tint = EventTint.of(hex: hex, past: past, increasedContrast: increasedContrast)
        let text = PaperPalette.color(hex: tint.text), wish = past ? 0.74 : 1
        func words(_ wish: Double) -> UIColor {
            text.withAlphaComponent(ReliefPalette.wordStrength(wish, on: tint, increasedContrast: increasedContrast))
        }
        return Tint(face: PaperPalette.color(hex: tint.face), text: text, edge: PaperPalette.color(hex: tint.edge),
                    event: PaperPalette.color(hex: hex), title: words(wish), time: words(0.92 * wish))
    }
}

// MARK: - The day slabs' plan (month, year)

/// 1.8 (§3.12, 0r-58, RF-48, RF-51): what is drawn for the month's or the year's day slabs: each slab from the picture of its
/// level (`ReliefPicture`), so the year's 365 days need a handful of small pictures, and the grains, a picture a colour (as one
/// path a colour they cost as much as the whole window at a big zoom: a path is worked out over all the pixels around it).
/// Pure geometry; `draw` paints it.
struct ReliefSlabPlan {
    /// A slab as it is drawn: its outline (the face and the side band below it) inside its cell.
    struct Shape: Equatable {
        var outline: CGRect
        var thickness: CGFloat
        var corner: CGFloat
        var shade: ReliefShade
    }

    /// A grain of the year: a round spot of a colour (`ReliefPicture.packed`).
    struct Grain: Equatable {
        var rect: CGRect
        var color: UInt32
    }

    var shapes: [Shape] = []
    var grains: [Grain] = []
    /// The width of the light at a face's top and of its edge (lu).
    var line: CGFloat = 0
    /// The edge line; none where one lu is smaller than one pixel.
    var hasEdge = false
    /// With 「コントラストを上げる」 the edge is a dark line, at every zoom.
    var isEdgeDark = false

    /// The look of each slab under `pixels`, and where it lies (px).
    @MainActor
    func looks(in pixels: ReliefPixels) -> [(look: ReliefPicture.Look, place: CGRect)] {
        let scale = pixels.scale
        return shapes.map { shape in
            let place = pixels.pixels(shape.outline)
            return (ReliefPicture.look(corner: shape.corner * scale, shade: ReliefShade(reach: shape.shade.reach * scale, strength: shape.shade.strength),
                                       slab: .init(thickness: shape.thickness * scale, face: Self.face, side: Self.side, edge: isEdgeDark ? Self.darkEdge : Self.edge,
                                                   edgeWidth: hasEdge ? line * scale : 0, light: line * scale), size: place.size), place)
        }
    }

    @MainActor private static let face = ReliefPicture.packed(ReliefInk.slabFace)
    @MainActor private static let side = ReliefPicture.packed(ReliefInk.slabSide)
    @MainActor private static let edge = ReliefPicture.packed(ReliefInk.edge)
    @MainActor private static let darkEdge = ReliefPicture.packed(ReliefInk.darkEdge)

    @MainActor
    func draw(in ctx: CGContext, dirty: CGRect) {
        guard !shapes.isEmpty || !grains.isEmpty else { return }
        let pixels = ReliefPixels(ctx), visible = pixels.covering(dirty)
        pixels.paint {
            for (look, place) in looks(in: pixels) + grainLooks(in: pixels) { ReliefPictures.picture(look).draw(place, in: pixels, visible: visible) }
        }
    }

    /// The same for the grains: round, a whole number of pixels across.
    @MainActor
    func grainLooks(in pixels: ReliefPixels) -> [(look: ReliefPicture.Look, place: CGRect)] {
        grains.map { grain in
            let d = max(1, (grain.rect.width * pixels.scale).rounded()), place = CGRect(origin: pixels.pixels(grain.rect).origin, size: CGSize(width: d, height: d))
            return (ReliefPicture.look(corner: d / 2, shade: ReliefShade(reach: 0, strength: 0),
                                       slab: .init(thickness: 0, face: grain.color, side: 0, edge: 0, edgeWidth: 0), size: place.size), place)
        }
    }

    /// One day's slab: the cell, its level.
    struct Slab: Equatable {
        var cell: CGRect
        var level: ReliefLevel
    }

    /// The face and the side band of a day slab in `cell` (§3.12): the face is the cell less `ReliefPaper.dayMargin` on every
    /// side and less the thickness at the bottom, the side band the thickness below it (`ReliefThinForm.sideBand`), so the
    /// slab stays inside its cell. nil when flat or when the cell is too small for it.
    static func geometry(cell: CGRect, level: ReliefLevel, kind: PageKind) -> (face: CGRect, band: CGRect)? {
        guard level != .flat, cell.width.isFinite, cell.height.isFinite else { return nil }
        let margin = ReliefPaper.dayMargin(kind)
        let thickness = ReliefLevel.thickness(level, on: kind)
        let face = CGRect(x: cell.minX + margin, y: cell.minY + margin, width: cell.width - 2 * margin,
                          height: cell.height - 2 * margin - thickness)
        guard face.width > 0, face.height > thickness else { return nil }
        return (face, ReliefThinForm.sideBand(face: face, thickness: thickness))
    }

    /// The plan of `slabs` on a page of `kind` at `zoom` on a screen of `scale` pixels a point, with the year's `grains`
    /// (each a circle and its colour).
    static func make(_ slabs: [Slab], kind: PageKind, zoom: CGFloat, scale: CGFloat, increasedContrast: Bool = false,
                     grains: [(rect: CGRect, color: String)] = []) -> ReliefSlabPlan {
        var plan = ReliefSlabPlan()
        plan.line = PaperText.hairline(zoom)
        plan.isEdgeDark = increasedContrast
        plan.hasEdge = increasedContrast || ReliefThinForm.drawsEdge(pixelsPerLu: zoom * scale)
        let radius = ReliefPaper.dayCorner(kind)
        plan.shapes = slabs.compactMap { slab in
            guard let (face, band) = geometry(cell: slab.cell, level: slab.level, kind: kind) else { return nil }
            return Shape(outline: face.union(band), thickness: band.height, corner: min(radius, face.width / 2, face.height / 2),
                         shade: ReliefPaper.dayShade(slab.level, kind: kind))
        }
        var colors: [String: UInt32] = [:]
        plan.grains = grains.map { grain in
            let color = colors[grain.color] ?? ReliefPicture.packed(PaperPalette.color(hex: ReliefPalette.normalized(grain.color) ?? ReliefPalette.fallbackEvent))
            colors[grain.color] = color
            return Grain(rect: grain.rect, color: color)
        }
        return plan
    }
}

/// The page's straight lines, where `PaperText.addHorizontal` and `addVertical` put them, one point wide, filled as thin rectangles
/// in one go: a stroked path is worked out over all the pixels of the window it crosses, which cost as much as half of a flat page.
struct ReliefRules {
    let zoom: CGFloat
    let scale: CGFloat
    private(set) var rects: [CGRect] = []

    init(zoom: CGFloat, scale: CGFloat) {
        self.zoom = zoom
        self.scale = scale
    }

    mutating func addHorizontal(y: CGFloat, from x0: CGFloat, to x1: CGFloat) {
        let width = PaperText.hairline(zoom)
        rects.append(CGRect(x: x0, y: PaperText.snap(y, zoom: zoom, scale: scale) - width / 2, width: x1 - x0, height: width))
    }

    mutating func addVertical(x: CGFloat, from y0: CGFloat, to y1: CGFloat) {
        let width = PaperText.hairline(zoom)
        rects.append(CGRect(x: PaperText.snap(x, zoom: zoom, scale: scale) - width / 2, y: y0, width: width, height: y1 - y0))
    }

    /// Fills them in `color` and forgets them.
    mutating func fill(_ ctx: CGContext, _ color: UIColor) {
        defer { rects = [] }
        guard !rects.isEmpty else { return }
        ctx.setFillColor(color.cgColor)
        ctx.fill(rects)
    }
}

// MARK: - The relief paper

@MainActor
enum ReliefPaper {
    /// The month's and the year's slabs stand this far inside their cells (lu; "2〜4 lu", §3.12): the edge and the shadow live
    /// in it, and the ink (cell-relative) does not move.
    nonisolated static func dayMargin(_ kind: PageKind) -> CGFloat {
        kind == .year ? 2 : 4
    }

    /// The corner radius of a day slab (lu). P's numbers 【仮】 (the sample's 12 px tile and 7 px year plate).
    nonisolated static func dayCorner(_ kind: PageKind) -> CGFloat {
        kind == .year ? 5 : 12
    }

    /// An event slab's corner radius (lu; today's box corner).
    nonisolated static let eventCorner: CGFloat = 6
    /// The corner radius of the slabs a page of `kind` holds (lu): its days', or its timed events'.
    nonisolated static func slabCorner(_ kind: PageKind) -> CGFloat {
        kind == .month || kind == .year ? dayCorner(kind) : eventCorner
    }
    /// An event slab's side band is at most this share of the box's height (a short box keeps its words).
    nonisolated static let eventSideShare: CGFloat = 0.25
    /// The left stripe in the event's own colour (lu; today's box edge).
    nonisolated static let eventStripe: CGFloat = 3
    /// The thin slab of an all-day bar (lu, "終日のバーは薄い板").
    nonisolated static let barThickness: CGFloat = 1.5
    /// The year's grains: diameter and gap (lu).
    nonisolated static let grainDiameter: CGFloat = 5
    nonisolated static let grainGap: CGFloat = 2

    /// The shadow of a day's slab (lu): inside the cell's margin (`dayMargin`), and lighter than the side band above it, so the
    /// page grows lighter all the way from the band to the paper. The step shows in the thickness first, here a little.
    nonisolated static func dayShade(_ level: ReliefLevel, kind: PageKind) -> ReliefShade {
        let step = CGFloat(max(1, level.rawValue))
        return ReliefShade(reach: dayMargin(kind) * (0.55 + 0.15 * step), strength: 0.06 + 0.01 * step)
    }

    /// The shadow of a timed event's slab in `frame` (lu): one and a half times the side band, so it is a part of the paper and a
    /// pinch, which only magnifies what is drawn, ends as it looked; at least 1.5, 2 and 2.5 points on the screen, and never longer
    /// than half the box is tall. An event that is over (`past`) lies lower: its shadow is half as dark.
    nonisolated static func eventShade(frame: CGRect, level: ReliefLevel, kind: PageKind, zoom: CGFloat, past: Bool = false) -> ReliefShade {
        let step = CGFloat(max(1, level.rawValue)), least = (1 + 0.5 * step) / max(zoom, 0.0001)
        let reach = max(least, eventGeometry(frame: frame, level: level, kind: kind).band.height * 1.5)
        return ReliefShade(reach: min(reach, frame.height / 2), strength: (0.06 + 0.02 * step) * (past ? 0.5 : 1))
    }

    /// The shadow of an all-day bar or a chip of the year in `frame` (lu): a trace, inside the gap to the next one (3 lu on the
    /// month, 2 on the year, half the lane where the lanes are packed).
    nonisolated static func barShade(frame: CGRect, kind: PageKind) -> ReliefShade {
        ReliefShade(reach: min(kind == .year ? 1.5 : 2, frame.height * 0.4), strength: 0.08)
    }

    /// The shadow of a date's slab in the week's or the day's heading (pt): inside its 2 points of margin.
    nonisolated static func headingShade(_ level: ReliefLevel) -> ReliefShade {
        ReliefShade(reach: 2, strength: dayShade(level, kind: .month).strength)
    }

    /// The shadow of a bar in the all-day band (pt): inside the gap to the next lane (2 pt at least).
    nonisolated static let bandShade = ReliefShade(reach: 1.5, strength: 0.08)

    /// The relief paper's colour over `dirty`: the whole window is relief paper.
    static func fillPaper(_ ctx: CGContext, dirty: CGRect) {
        ctx.setFillColor(ReliefInk.paper.cgColor)
        ctx.fill(dirty)
    }

    // MARK: Month

    private static var monthReadable: CGFloat { ZoomPolicy.readableZoom(.month) }
    private static let monthRuleStep: CGFloat = 50
    private static let monthRuleInset: CGFloat = 20

    /// The month's day slabs of `content` (the days of `relief.dayLevels` whose cell meets `dirty`).
    static func monthSlabs(_ content: MonthPaperContent, relief: ReliefStyle, dirty: CGRect) -> [ReliefSlabPlan.Slab] {
        content.labels.compactMap { label in
            guard let level = relief.dayLevels[label.day], level != .flat,
                  let cell = content.layout.cells[CellKey.day(label.day)], cell.intersects(dirty) else { return nil }
            return ReliefSlabPlan.Slab(cell: cell, level: level)
        }
    }

    /// `MonthPaper.drawPaper` in relief: the day slabs, the tints over them, the grid, the memo area and the date labels.
    static func drawMonthPaper(_ content: MonthPaperContent, relief: ReliefStyle, in ctx: CGContext, dirty: CGRect, zoom: CGFloat,
                               view: PaperView) {
        let scale = view.contentScaleFactor
        let layout = content.layout
        ReliefSlabPlan.make(monthSlabs(content, relief: relief, dirty: dirty), kind: .month, zoom: zoom, scale: scale,
                            increasedContrast: relief.increasedContrast).draw(in: ctx, dirty: dirty)

        // The tints (today's translucent ones), over the slabs.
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
            if let tint {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(cell)
            }
        }

        // The grid.
        let width = PaperSpec.monthWidth
        var rules = ReliefRules(zoom: zoom, scale: scale)
        for column in 1..<PaperSpec.monthColumns {
            rules.addVertical(x: CGFloat(column) * PaperSpec.monthColumnWidth, from: 0, to: layout.memo.minY)
        }
        for row in layout.rows where row.index > 0 {
            rules.addHorizontal(y: row.frame.minY, from: 0, to: width)
        }
        rules.fill(ctx, ReliefInk.line)

        // The memo area.
        let memo = layout.memo
        if memo.height > 0 {
            rules.addHorizontal(y: memo.minY, from: 0, to: width)
            rules.fill(ctx, ReliefInk.lineStrong)
            drawMemoPattern(ctx, top: memo.minY, bottom: memo.maxY, left: 0, right: width, inset: monthRuleInset, step: monthRuleStep,
                            dirty: dirty, zoom: zoom, scale: scale, style: view.memoPaper)
            let labelSize = PaperText.fontSize(PaperText.memoLabel, zoom: zoom, readable: monthReadable)
            let labelFont = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
            let labelRect = CGRect(x: monthRuleInset, y: memo.minY + 6, width: 200, height: labelFont.lineHeight + 2)
            if labelRect.intersects(dirty) {
                PaperText.drawLine(L.text("paper.memo"), in: labelRect, font: labelFont, color: PaperPalette.memoLabel, kern: labelSize * 0.15)
            }
        }

        // The date labels.
        let dateSize = PaperText.fontSize(PaperText.monthDate, zoom: zoom, readable: monthReadable)
        let dateFont = UIFont.monospacedDigitSystemFont(ofSize: dateSize, weight: .semibold)
        let holidaySize = PaperText.fontSize(PaperText.monthHoliday, zoom: zoom, readable: monthReadable)
        let holidayFont = UIFont.systemFont(ofSize: holidaySize, weight: .regular)
        let holidayFit = PaperWords.monthHolidayFit(L.language)
        for label in content.labels {
            let frame = label.frame
            guard frame.intersects(dirty) else { continue }
            let alpha: CGFloat = label.inMonth ? 1 : 0.4
            let number = "\(label.day.day)"
            let numberWidth = PaperText.width(of: number, font: dateFont)
            let box = frame.height
            let numberBox = CGRect(x: frame.minX, y: frame.minY, width: max(box, numberWidth + box * 0.4), height: box)
            let numberColor: UIColor
            if label.isToday {
                ctx.setFillColor(ReliefInk.accent.withAlphaComponent(alpha).cgColor)
                ctx.addPath(UIBezierPath(roundedRect: numberBox, cornerRadius: box / 2).cgPath)
                ctx.fillPath()
                numberColor = .white
            } else {
                numberColor = ReliefInk.toneColor(label.tone)
            }
            PaperText.drawLine(number, in: numberBox, font: dateFont, color: numberColor.withAlphaComponent(alpha), alignment: .center)
            if let name = label.holidayName ?? content.holidayNames[label.day], !name.isEmpty {
                let gap: CGFloat = 4
                let nameRect = CGRect(x: numberBox.maxX + gap, y: frame.minY, width: max(0, frame.maxX - numberBox.maxX - gap - 2),
                                      height: frame.height)
                if nameRect.width > holidaySize {
                    PaperText.drawLine(name, in: nameRect, font: holidayFont, color: ReliefInk.red.withAlphaComponent(alpha), fit: holidayFit)
                }
            }
        }
    }

    /// `MonthPaper.drawEvents` in relief: the all-day bars as thin slabs in the event's tint, the timed chips in the relief ink
    /// (the dot in the event's colour), with 1.7's underlay where they meet an item.
    static func drawMonthEvents(_ content: MonthPaperContent, relief: ReliefStyle, in ctx: CGContext, dirty: CGRect, zoom: CGFloat,
                                under items: [CGRect], onClear: Bool = false) {
        if !items.isEmpty {
            PaperItemUnderlay.fill(ctx, events: content.bars.map(\.frame), corner: 4, items: items, dirty: dirty, onClear: onClear)
            let near = MonthPaper.chips(content, meeting: items, dirty: dirty, zoom: zoom)
            PaperItemUnderlay.fill(ctx, events: near.compactMap { MonthPaper.chipTextBox($0, zoom: zoom) }, items: items, dirty: dirty, onClear: onClear)
        }
        let size = PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: monthReadable)
        let inMonth = Set(content.labels.filter { $0.inMonth }.map { $0.day })
        let barFont = UIFont.systemFont(ofSize: size, weight: .semibold)
        let pixels = ReliefPixels(ctx), visible = pixels.covering(dirty)
        for bar in content.bars {
            let frame = bar.frame
            guard barPlace(frame, kind: .month, relief: relief, zoom: zoom).intersects(dirty), frame.width > 0, frame.height > 0 else { continue }
            let alpha: CGFloat = barOutsideMonth(bar, layout: content.layout, inMonth: inMonth) ? 0.55 : 1
            let tint = ReliefTints.tint(hex: bar.colorHex, past: false, increasedContrast: relief.increasedContrast)
            ctx.saveGState()
            ctx.setAlpha(alpha)
            let square: UIRectCorner = [bar.continuesLeft ? [.topLeft, .bottomLeft] : [], bar.continuesRight ? [.topRight, .bottomRight] : []]
            let face = drawBarSlab(pixels, frame: frame, kind: .month, tint: tint, square: square, corner: 4, stripe: bar.continuesLeft ? 0 : eventStripe,
                                   letters: barFont.lineHeight, relief: relief, zoom: zoom, visible: visible)
            let pad = size * 0.4
            let textRect = CGRect(x: face.minX + pad + (bar.continuesLeft ? 0 : eventStripe), y: face.minY,
                                  width: face.width - 2 * pad - (bar.continuesLeft ? 0 : eventStripe), height: face.height)
            if textRect.width > size {
                // On a page made small a line is higher than the face: the feet of g and p end in it, not on the side band.
                let whole = PaperText.wholeLetters(bar.title, in: textRect, font: barFont)
                PaperText.drawLine(bar.title, in: whole.rect, font: whole.font, color: tint.text, wholeLetters: true)
            }
            ctx.restoreGState()
        }

        let titleFont = UIFont.systemFont(ofSize: size, weight: .medium)
        let timeFont = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .regular)
        let moreFont = UIFont.systemFont(ofSize: size, weight: .semibold)
        for chip in content.chips {
            let frame = chip.frame, place = MonthPaper.chipPlace(frame, zoom: zoom)
            guard place.intersects(dirty), frame.width > 0, frame.height > 0 else { continue }
            let alpha: CGFloat = inMonth.contains(chip.day) ? 1 : 0.55
            let pad = size * 0.35
            var x = frame.minX + pad
            ctx.saveGState()
            ctx.clip(to: place)
            defer { ctx.restoreGState() }
            if chip.moreCount > 0 {
                let text = chip.title.isEmpty ? LayoutWords.of(L.language).more(chip.moreCount) : chip.title
                PaperText.drawLine(text, in: CGRect(x: x, y: frame.minY, width: max(0, frame.maxX - pad - x), height: frame.height),
                                   font: moreFont, color: ReliefInk.ink2.withAlphaComponent(alpha), wholeLetters: true)
                continue
            }
            let dot = size * 0.55
            let dotRect = CGRect(x: x, y: frame.midY - dot / 2, width: dot, height: dot)
            ctx.setFillColor(PaperPalette.color(hex: chip.colorHex).withAlphaComponent(alpha).cgColor)
            ctx.fillEllipse(in: dotRect)
            x = dotRect.maxX + size * 0.3
            if !chip.timeText.isEmpty {
                let timeWidth = PaperText.width(of: chip.timeText, font: timeFont)
                let timeRect = CGRect(x: x, y: frame.minY, width: min(timeWidth, max(0, frame.maxX - pad - x)), height: frame.height)
                PaperText.drawLine(chip.timeText, in: timeRect, font: timeFont, color: ReliefInk.ink2.withAlphaComponent(alpha), wholeLetters: true)
                x = timeRect.maxX + size * 0.3
            }
            let titleRect = CGRect(x: x, y: frame.minY, width: max(0, frame.maxX - pad - x), height: frame.height)
            if titleRect.width > size {
                PaperText.drawLine(chip.title, in: titleRect, font: titleFont, color: ReliefInk.ink1.withAlphaComponent(alpha), wholeLetters: true)
            }
        }
    }

    /// `MonthPaper`'s reading of a bar whose days all lie outside the month (faded like its cells).
    private static func barOutsideMonth(_ bar: AllDayBar, layout: MonthPageLayout, inMonth: Set<DayKey>) -> Bool {
        guard bar.row >= 0, bar.row < layout.rows.count else { return false }
        let days = layout.rows[bar.row].days
        guard !days.isEmpty else { return false }
        let columnWidth = PaperSpec.monthColumnWidth
        let first = max(0, min(days.count - 1, Int(floor(bar.frame.minX / columnWidth))))
        let last = max(0, min(days.count - 1, Int(floor((bar.frame.maxX - 1) / columnWidth))))
        guard first <= last else { return false }
        return !(first...last).contains { inMonth.contains(days[$0]) }
    }

    /// What an all-day bar or a year chip in `frame` covers when it is drawn (lu): the slab, its edge and its shadow.
    static func barPlace(_ frame: CGRect, kind: PageKind, relief: ReliefStyle, zoom: CGFloat) -> CGRect {
        // Its line can lie wholly outside (`barLine`): the other half of it too.
        let more = relief.increasedContrast ? edgeReach(relief, zoom: zoom) : 0
        let slab = slabPlace(frame, relief: relief, zoom: zoom).insetBy(dx: -more, dy: -more)
        guard !relief.reduceTransparency else { return slab }
        return slab.union(barShade(frame: frame, kind: kind).place(under: frame, slack: pixelSlack(zoom)))
    }

    /// What the slab of an event in `frame` covers without its shadow (lu): with its edge, half of which lies outside.
    static func slabPlace(_ frame: CGRect, relief: ReliefStyle, zoom: CGFloat) -> CGRect {
        let out = edgeReach(relief, zoom: zoom) + pixelSlack(zoom)
        return frame.insetBy(dx: -out, dy: -out)
    }

    /// What laying a slab on whole pixels can add to its place (lu): half a pixel, half a point at most.
    private static func pixelSlack(_ zoom: CGFloat) -> CGFloat { 0.5 / max(zoom, 0.0001) }

    /// A thin slab of an all-day bar or a year chip in `frame`: the side band below, the face in the tint, the event's stripe on
    /// the left (0: none, on a side that continues), the edge, the shadow. It is one small picture for all of a size and a colour.
    /// `letters`: how high the line of its title is (lu); nil: it has none. Returns the face.
    @discardableResult
    static func drawBarSlab(_ pixels: ReliefPixels, frame: CGRect, kind: PageKind, tint: ReliefInk.Tint, square: UIRectCorner, corner: CGFloat, stripe: CGFloat,
                            letters: CGFloat? = nil, relief: ReliefStyle, zoom: CGFloat, visible: CGRect) -> CGRect {
        let thickness = min(barThickness, frame.height * 0.2), scale = pixels.scale, place = pixels.pixels(frame)
        let line = barLine(kind, room: letters.map { (frame.height - thickness - $0) / 2 }, relief: relief, zoom: zoom, scale: scale)
        let shade = barShade(frame: frame, kind: kind), edge = ReliefPicture.packed(tint.edge)
        let slab = ReliefPicture.Look.Slab(thickness: line.isMoved ? (thickness * scale).rounded(.down) : thickness * scale, face: ReliefPicture.packed(tint.face), side: edge,
                                           edge: edge, edgeWidth: line.inside + line.outside, edgeShift: (line.outside - line.inside) / 2, stripe: ReliefPicture.packed(tint.event),
                                           stripeWidth: stripe * scale, square: square.rawValue)
        let look = ReliefPicture.look(corner: min(corner * scale, place.width / 2, place.height / 2),
                                      shade: relief.reduceTransparency ? ReliefShade(reach: 0, strength: 0) : ReliefShade(reach: shade.reach * scale, strength: shade.strength),
                                      slab: slab, size: place.size)
        pixels.paint { ReliefPictures.picture(look).draw(place, in: pixels, visible: visible) }
        return CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: frame.height - thickness)
    }

    /// The line around a bar's or a chip's face (px): how far it reaches into the face and out of it. Half of it each way; but the dark line of
    /// 「コントラストを上げる」 has the colour of the letters, and where it would touch them it moves out of the face: in only as far as they
    /// leave free above and below them (`room`, lu; nil: no letters), out as far as the gap to the next one holds with a pixel left over.
    /// The side band below, in the same colour, is then whole pixels, so none of it lies in the letters' last row.
    static func barLine(_ kind: PageKind, room: CGFloat?, relief: ReliefStyle, zoom: CGFloat, scale: CGFloat) -> (inside: CGFloat, outside: CGFloat, isMoved: Bool) {
        let half = edgeReach(relief, zoom: zoom) * scale
        guard relief.increasedContrast, let room, room * scale < half else { return (half, half, false) }
        let inside = max(0, (room * scale).rounded(.down)), gap = (kind == .year ? PaperSpec.yearLaneGap : PaperSpec.allDayGap) * scale
        return (inside, min(2 * half - inside, max(1, gap.rounded(.down) - 1)), true)
    }

    /// The stripe in the event's own colour down the left of the face `path` of `slab` (which lies on whole pixels): the face again,
    /// cut to a few columns of pixels.
    private static func fillStripe(_ pixels: ReliefPixels, of slab: CGRect, width: CGFloat, path: CGPath, color: UIColor) {
        let ctx = pixels.ctx
        ctx.saveGState()
        ctx.clip(to: pixels.snapped(CGRect(x: slab.minX, y: slab.minY, width: min(width, slab.width), height: slab.height)))
        ctx.setFillColor(color.cgColor)
        ctx.addPath(path)
        ctx.fillPath()
        ctx.restoreGState()
    }

    /// How far the edge of an event's face reaches out of it (lu): half the line's width. The line is half a point in the tint's
    /// edge colour (`EventTint`: the event's colour at `ReliefPalette.edgeShare` over the ground, `pastEdgeShare` when over, the
    /// text's colour with 「コントラストを上げる」, §3.13), `ReliefPalette.increasedEdgeWidth` wide with 「コントラストを上げる」.
    static func edgeReach(_ relief: ReliefStyle, zoom: CGFloat) -> CGFloat {
        (relief.increasedContrast ? ReliefPalette.increasedEdgeWidth : 0.5) / 2 / max(zoom, 0.0001)
    }

    // MARK: Year

    /// The year's grains of the days of `relief.yearSummaries` whose cell meets `dirty` and that show no all-day chip: up to three
    /// circles at the right end of the cell, vertically centred (`grainDiameter`, `grainGap`). The style has the days of every year the
    /// window holds, and a cell knows its month and day only: just this year's (0r-136).
    static func yearGrains(_ layout: YearPageLayout, relief: ReliefStyle, dirty: CGRect) -> [(rect: CGRect, color: String)] {
        guard !relief.yearSummaries.isEmpty else { return [] }
        let chipDays = Set(layout.chips.map(\.day))
        var grains: [(rect: CGRect, color: String)] = []
        for (day, summary) in relief.yearSummaries.sorted(by: { $0.key < $1.key }) where day.year == layout.year && !summary.colors.isEmpty && !chipDays.contains(day) {
            guard let cell = layout.cells[.yearDay(month: day.month, day: day.day)], cell.intersects(dirty) else { continue }
            let colors = Array(summary.colors.prefix(YearDaySummary.maxColors))
            let d = grainDiameter
            var x = cell.maxX - dayMargin(.year) - 4 - CGFloat(colors.count) * d - CGFloat(colors.count - 1) * grainGap
            let y = cell.midY - d / 2
            for color in colors {
                grains.append((CGRect(x: x, y: y, width: d, height: d), color))
                x += d + grainGap
            }
        }
        return grains
    }

    /// The year's day slabs (the days of `relief.dayLevels` whose cell meets `dirty`; a date that does not exist has no cell).
    static func yearSlabs(_ layout: YearPageLayout, relief: ReliefStyle, dirty: CGRect) -> [ReliefSlabPlan.Slab] {
        layout.dateLabels.compactMap { label in
            guard let level = relief.dayLevels[label.day], level != .flat,
                  let cell = layout.cells[.yearDay(month: label.day.month, day: label.day.day)], cell.intersects(dirty) else { return nil }
            return ReliefSlabPlan.Slab(cell: cell, level: level)
        }
    }

    /// `YearPaper.draw` in relief: the slabs, the tints and the hatch, the lines, today's ring, the numbers and the labels in the
    /// relief ink, the chips as thin slabs, and the grains of the timed events.
    static func drawYear(_ content: YearPaperContent, relief: ReliefStyle, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        let layout = content.layout
        let scale = view.contentScaleFactor
        let gutter = PaperSpec.yearGutter
        let width = PaperSpec.yearWidth
        let height = layout.size.height
        let pad = PaperSpec.yearPad
        let readable = ZoomPolicy.readableZoom(.year)

        // The slabs and the grains of the timed events: a handful of pictures for the whole year.
        yearPlan(layout, relief: relief, dirty: dirty, zoom: zoom, scale: scale).draw(in: ctx, dirty: dirty)

        // 1. The tints and the hatch.
        for label in layout.dateLabels {
            guard let cell = layout.cells[.yearDay(month: label.day.month, day: label.day.day)], cell.intersects(dirty) else { continue }
            let tint: UIColor?
            if label.isToday {
                tint = PaperPalette.todayTintStrong
            } else if label.tone == .sundayOrHoliday {
                tint = PaperPalette.sunTint
            } else if label.tone == .saturday {
                tint = PaperPalette.satTint
            } else {
                tint = nil
            }
            if let tint {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(cell)
            }
        }
        for key in layout.invalidCells {
            guard let cell = layout.cells[key], cell.intersects(dirty) else { continue }
            drawHatch(ctx, in: cell)
        }

        // 2. The lines.
        var rules = ReliefRules(zoom: zoom, scale: scale)
        for row in layout.rows where row.dayNumber > 1 {
            let y = row.frame.minY
            guard y >= dirty.minY - 1, y <= dirty.maxY + 1 else { continue }
            rules.addHorizontal(y: y, from: 0, to: width)
        }
        rules.fill(ctx, ReliefInk.line)
        for month in 1..<PaperSpec.yearColumns {
            rules.addVertical(x: gutter + CGFloat(month) * PaperSpec.yearColumnWidth, from: 0, to: height)
        }
        rules.addVertical(x: gutter, from: 0, to: height)
        rules.fill(ctx, ReliefInk.lineStrong)
        let pixels = ReliefPixels(ctx), visible = pixels.covering(dirty)
        if let today = layout.dateLabels.first(where: { $0.isToday })?.day, let cell = layout.cells[.yearDay(month: today.month, day: today.day)],
           cell.insetBy(dx: -dayMargin(.year) - 1 / zoom, dy: -dayMargin(.year) - 1 / zoom).intersects(dirty) {
            todayRing(cell: cell, level: relief.dayLevels[today] ?? .flat, chips: layout.chips.filter { $0.day == today }, page: layout.size, relief: relief, zoom: zoom,
                      on: pixels).draw(in: pixels)
        }

        // 3. The gutter's numbers.
        let numberSize = PaperText.fontSize(PaperText.yearDayNum, zoom: zoom, readable: readable)
        let numberFont = UIFont.monospacedDigitSystemFont(ofSize: numberSize, weight: .semibold)
        let todayNumberFont = UIFont.monospacedDigitSystemFont(ofSize: numberSize, weight: .bold)
        let todayDay = layout.todayCell?.yearMonthDay?.day
        for row in layout.rows {
            let rect = CGRect(x: 0, y: row.frame.minY, width: gutter, height: row.frame.height)
            guard rect.intersects(dirty) else { continue }
            let isToday = row.dayNumber == todayDay
            PaperText.drawLine("\(row.dayNumber)", in: rect, font: isToday ? todayNumberFont : numberFont,
                               color: isToday ? ReliefInk.accent : ReliefInk.ink2, alignment: .center)
        }

        // 4. Each cell's number, weekday sign and holiday name.
        let weekdaySize = PaperText.fontSize(PaperText.yearWeekday, zoom: zoom, readable: readable)
        let weekdayFont = UIFont.systemFont(ofSize: weekdaySize, weight: .semibold)
        let todayWeekdayFont = UIFont.systemFont(ofSize: weekdaySize, weight: .heavy)
        let dayNumberFont = UIFont.monospacedDigitSystemFont(ofSize: weekdaySize, weight: .semibold)
        let todayDayNumberFont = UIFont.monospacedDigitSystemFont(ofSize: weekdaySize, weight: .heavy)
        let holidaySize = PaperText.fontSize(PaperText.yearHoliday, zoom: zoom, readable: readable)
        let holidayFont = UIFont.systemFont(ofSize: holidaySize, weight: .regular)
        let leftWidth = PaperSpec.yearColumnWidth * PaperSpec.yearChipLeft
        let language = L.language
        let letters = (0..<7).map { PaperWords.yearWeekday($0, language) }
        let boxWidth = YearPaper.weekdayBoxWidth(weekdaySize: weekdaySize, pad: pad, language)
        let letterScale = PaperWords.yearWeekdayScale(boxWidth: boxWidth, fontSize: weekdaySize, language)
        let holidayFit = PaperWords.yearHolidayFit(language)
        for label in layout.dateLabels {
            let frame = label.frame
            guard frame.intersects(dirty) else { continue }
            let letter = letters[max(0, min(6, label.day.weekday))]
            let color = label.isToday ? ReliefInk.accent : ReliefInk.toneColor(label.tone, normal: ReliefInk.ink2)
            PaperText.drawLine("\(label.day.day)",
                               in: YearPaper.numberRect(frame: frame, pad: pad, weekdaySize: weekdaySize, lineHeight: weekdayFont.lineHeight,
                                                        isToday: label.isToday),
                               font: label.isToday ? todayDayNumberFont : dayNumberFont, color: color, alignment: .right)
            let letterRect = CGRect(x: frame.minX + pad + weekdaySize * 1.6, y: frame.minY + pad, width: boxWidth, height: weekdayFont.lineHeight)
            let letterFont = label.isToday ? todayWeekdayFont : weekdayFont
            if let letterScale {
                PaperText.drawFittedLine(letter, in: letterRect, font: letterFont, color: color, minScale: letterScale, scale: letterScale)
            } else {
                PaperText.drawLine(letter, in: letterRect, font: letterFont, color: color)
            }
            if let name = label.holidayName, !name.isEmpty {
                let nameRect = YearPaper.holidayNameRect(frame: frame, pad: pad, leftWidth: leftWidth, lineHeight: holidayFont.lineHeight, language)
                if nameRect.width > holidaySize {
                    PaperText.drawLine(name, in: nameRect, font: holidayFont, color: ReliefInk.red, fit: holidayFit)
                }
            }
        }

        // 5. The chips as thin slabs in the event's tint, the link band in the event's colour.
        let chipSize = PaperText.fontSize(PaperText.yearChip, zoom: zoom, readable: readable)
        let linkWidth = max(2 / zoom, 4)
        for chip in layout.chips {
            let frame = chip.frame
            let reach = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: max(frame.height, (chip.linkToY ?? frame.maxY) - frame.minY))
                .union(barPlace(frame, kind: .year, relief: relief, zoom: zoom))
            guard reach.intersects(dirty), frame.width > 0, frame.height > 0 else { continue }
            let tint = ReliefTints.tint(hex: chip.colorHex, past: false, increasedContrast: relief.increasedContrast)
            if let linkToY = chip.linkToY, linkToY > frame.maxY {
                ctx.setFillColor(tint.event.withAlphaComponent(0.45).cgColor)
                ctx.fill(CGRect(x: frame.minX, y: frame.maxY, width: linkWidth, height: linkToY - frame.maxY))
            }
            let square: UIRectCorner = [chip.continuesUp ? [.topLeft, .topRight] : [], chip.continuesDown ? [.bottomLeft, .bottomRight] : []]
            let size = chipSize * max(0.1, min(1, chip.fontScale)), font = UIFont.systemFont(ofSize: size, weight: .semibold)
            let face = drawBarSlab(pixels, frame: frame, kind: .year, tint: tint, square: square, corner: chipCorner(chip), stripe: chip.isThin ? 0 : 2,
                                   letters: font.lineHeight, relief: relief, zoom: zoom, visible: visible)
            guard face.height >= size * 0.8 else { continue }
            let textPad = size * (chip.isThin ? 0.2 : 0.15)
            let textRect = face.insetBy(dx: textPad, dy: 0).offsetBy(dx: chip.isThin ? 0 : 1, dy: 0)
            if textRect.width > size * 0.6 {
                ctx.saveGState()
                ctx.clip(to: face)
                PaperText.drawLine(chip.title, in: textRect, font: font, color: tint.text)
                ctx.restoreGState()
            }
        }
    }

    /// The year's plan: its slabs and its grains (`ReliefPaperTests` counts the pictures).
    static func yearPlan(_ layout: YearPageLayout, relief: ReliefStyle, dirty: CGRect, zoom: CGFloat, scale: CGFloat) -> ReliefSlabPlan {
        ReliefSlabPlan.make(yearSlabs(layout, relief: relief, dirty: dirty), kind: .year, zoom: zoom, scale: scale,
                            increasedContrast: relief.increasedContrast, grains: yearGrains(layout, relief: relief, dirty: dirty))
    }

    /// How round a chip's corners are (lu).
    private static func chipCorner(_ chip: YearChip) -> CGFloat { chip.isThin ? 1 : 3 }

    /// Today's ring on the year (§3.12), on whole pixels: one line around the face of today's slab, with the slab's corners, or around a flat
    /// today. At the left, the top and the right it grows outwards, into the gap to the next slabs, never on one; at the bottom it lies on
    /// the face's lower edge, so that the side band and the shade are seen below it. It is 1.5 pt wide, or as much as the gap holds. The day's
    /// words and chips are never under it: where one is nearer than the slab's edge, the ring goes round it.
    struct TodayRing {
        /// What the line encloses (px) and how wide it is.
        var inner: CGRect
        var width: CGFloat
        /// The radii of its inner corners (px).
        var corners: ReliefPixels.Corners
        /// The words and the chips (px), where the gap has not one pixel for the line beside one of them: nothing of it is drawn there.
        var spared: [CGRect]

        @MainActor
        func draw(in pixels: ReliefPixels) {
            pixels.paint {
                for place in spared { pixels.clip(outside: place, in: inner.insetBy(dx: -width, dy: -width)) }
                pixels.ctx.setStrokeColor(ReliefInk.accent.cgColor)
                pixels.stroke(inner.insetBy(dx: -width / 2, dy: -width / 2), corners: corners.grown(by: width / 2), width: width)
            }
        }
    }

    /// The words of a year's cell are this far below its top (lu) in every language: `yearPad` and the room over the tallest letters.
    static let yearWordsTop: CGFloat = 5

    /// `chips`: today's. `page`: the page's size (the line stays on it where the slab leaves the room).
    static func todayRing(cell: CGRect, level: ReliefLevel, chips: [YearChip], page: CGSize, relief: ReliefStyle, zoom: CGFloat, on pixels: ReliefPixels) -> TodayRing {
        let margin = dayMargin(.year), scale = pixels.scale, slab = pixels.pixels(cell.insetBy(dx: margin, dy: margin))
        let thickness = ReliefSlabPlan.geometry(cell: cell, level: level, kind: .year)?.band.height ?? 0
        let face = CGRect(x: slab.minX, y: slab.minY, width: slab.width, height: max(1, slab.height - (thickness * scale).rounded(.down)))
        // As far as the next slabs' edges and the page's, and what stays clear of the line.
        let hair = 0.01 / scale
        var paper = pixels.covering(CGRect(origin: .zero, size: page).insetBy(dx: hair, dy: hair))
        // The heading's rule lies on the page's first pixel.
        paper.origin.y += 1
        paper.size.height -= 1
        let room = pixels.pixels(cell.insetBy(dx: -margin, dy: -margin)).intersection(paper)
        let edge = barLine(.year, room: 0, relief: relief, zoom: zoom, scale: scale).outside.rounded(.up)
        let words = pixels.covering(CGRect(x: cell.minX + PaperSpec.yearPad + hair, y: cell.minY + yearWordsTop + hair, width: PaperSpec.yearPad, height: PaperSpec.yearPad))
        let kept = [words] + chips.map { pixels.pixels($0.frame).insetBy(dx: -edge, dy: -edge) }, clear = kept.dropFirst().reduce(words) { $0.union($1) }

        let least = min(clear.minX - room.minX, clear.minY - room.minY, room.maxX - clear.maxX, room.maxY - clear.maxY)
        let width = max(1, min((1.5 * scale / max(zoom, 0.0001)).rounded(.down), (2 * margin * scale).rounded(.down), least))
        let left = min(clear.minX, max(face.minX, room.minX + width)), top = min(clear.minY, max(face.minY, room.minY + width))
        let right = max(clear.maxX, min(face.maxX, room.maxX - width)), bottom = max(clear.maxY, face.maxY - width)
        var inner = CGRect(x: left, y: top, width: right - left, height: bottom - top)
        if least < 1 { inner = inner.intersection(room.insetBy(dx: width, dy: width)) }

        // As round as the slab, less where a corner would cut a number's or the lowest chip's.
        let round = min(dayCorner(.year) * scale, face.width / 2, face.height / 2)
        func most(_ dx: CGFloat, _ dy: CGFloat, own: CGFloat) -> CGFloat {
            let dx = max(0, dx), dy = max(0, dy)
            return min(round, dx + dy + max(0, own - 1) + (2 * dx * dy).squareRoot())
        }
        let lowest = chips.max { $0.frame.maxY < $1.frame.maxY }, own = lowest.map { $0.continuesDown ? 0 : chipCorner($0) * scale } ?? 0
        let corners = ReliefPixels.Corners(topLeft: most(words.minX - inner.minX, words.minY - inner.minY, own: 0), topRight: round,
                                           bottomRight: lowest == nil ? round : most(inner.maxX - clear.maxX, inner.maxY - clear.maxY, own: own), bottomLeft: round)
        return TodayRing(inner: inner, width: width, corners: corners, spared: least < 1 ? kept : [])
    }

    /// `YearPaper`'s hatch of a date that does not exist (the same pattern and colours: the hatch is not a relief colour).
    private static func drawHatch(_ ctx: CGContext, in rect: CGRect) {
        ctx.saveGState()
        ctx.clip(to: rect)
        ctx.setFillColor(PaperPalette.hatchBg.cgColor)
        ctx.fill(rect)
        ctx.setStrokeColor(PaperPalette.hatchLine.cgColor)
        ctx.setLineWidth(2.5)
        ctx.beginPath()
        let period: CGFloat = 10
        let span = rect.width + rect.height
        var offset: CGFloat = -rect.height
        while offset < span {
            ctx.move(to: CGPoint(x: rect.minX + offset + rect.height, y: rect.minY))
            ctx.addLine(to: CGPoint(x: rect.minX + offset, y: rect.maxY))
            offset += period * sqrt(2)
        }
        ctx.strokePath()
        ctx.restoreGState()
    }

    // MARK: Week and day: the paper part

    /// `WeekPaper.drawPaper` in relief: the column tints, the gutter's line, the hour grid, the column lines and the memo below
    /// 24:00, in the relief ink.
    static func drawWeekPaper(_ content: WeekPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        let layout = content.layout
        let scale = view.contentScaleFactor
        let gutter = PaperSpec.weekGutter
        let height = layout.grid.maxY
        for (column, label) in layout.dateLabels.enumerated() {
            let tint: UIColor?
            if layout.todayColumn == column {
                tint = PaperPalette.todayTint
            } else if label.tone != .normal {
                tint = PaperPalette.weekendTint
            } else {
                tint = nil
            }
            guard let tint else { continue }
            let frame = layout.columnFrame(column)
            let rect = CGRect(x: frame.minX, y: 0, width: frame.width, height: height)
            guard rect.intersects(dirty) else { continue }
            ctx.setFillColor(tint.cgColor)
            ctx.fill(rect)
        }
        var rules = ReliefRules(zoom: zoom, scale: scale)
        rules.addVertical(x: gutter, from: 0, to: height)
        rules.fill(ctx, ReliefInk.lineStrong)
        let grid = layout.grid
        let readable = ZoomPolicy.readableZoom(.week)
        drawHourGrid(ctx, gridTop: grid.minY, hourHeight: PaperSpec.weekHourHeight, x0: gutter, x1: PaperSpec.weekWidth,
                     labelX: gutter - 8, labelSize: PaperText.weekTimeLabel, dirty: dirty, zoom: zoom, scale: scale, readable: readable)
        for column in 1..<PaperSpec.weekColumns {
            rules.addVertical(x: gutter + CGFloat(column) * PaperSpec.weekColumnWidth, from: grid.minY, to: grid.maxY)
        }
        rules.fill(ctx, ReliefInk.line)
        if layout.cells[.extra] != nil {
            drawFreeMemo(ctx, area: layout.extra, dirty: dirty, zoom: zoom, scale: scale, readable: readable, style: view.memoPaper)
        }
    }

    /// `DayPaper.drawPaper` in relief: the timeline's tint and lines, the hour grid, the memo column and the free memo below 24:00.
    static func drawDayPaper(_ content: DayPaperContent, in ctx: CGContext, dirty: CGRect, zoom: CGFloat, view: PaperView) {
        let layout = content.layout
        let scale = view.contentScaleFactor
        let style = view.memoPaper
        let gutter = PaperSpec.dayGutter
        let timelineRight = PaperSpec.dayTimelineRight
        let height = layout.grid.maxY
        // Today has no tint of its own: its heading has it and the day its line, and today's blue over the whole page turns the warm
        // paper cold. A Saturday, a Sunday and a holiday keep their thin one, today too.
        if let tone = layout.dateLabels.first?.tone, tone != .normal {
            let tint = PaperPalette.weekendTintSoft
            let rect = CGRect(x: gutter, y: 0, width: timelineRight - gutter, height: height)
            if rect.intersects(dirty) {
                ctx.setFillColor(tint.cgColor)
                ctx.fill(rect)
            }
        }
        var rules = ReliefRules(zoom: zoom, scale: scale)
        rules.addVertical(x: gutter, from: 0, to: height)
        rules.addVertical(x: timelineRight, from: 0, to: height)
        rules.fill(ctx, ReliefInk.lineStrong)
        let grid = layout.grid
        let readable = ZoomPolicy.readableZoom(.day)
        drawHourGrid(ctx, gridTop: grid.minY, hourHeight: PaperSpec.dayHourHeight, x0: gutter, x1: timelineRight,
                     labelX: gutter - 8, labelSize: PaperText.dayTimeLabel, dirty: dirty, zoom: zoom, scale: scale, readable: readable)
        let memo = layout.memo
        drawMemoPattern(ctx, top: grid.minY, bottom: grid.maxY, left: memo.minX, right: memo.maxX, inset: PaperSpec.dayRuleInset,
                        step: PaperSpec.dayRuleStep, dirty: dirty, zoom: zoom, scale: scale, style: style)
        let labelSize = PaperText.fontSize(PaperText.memoLabel, zoom: zoom, readable: readable)
        let labelFont = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
        let labelRect = CGRect(x: memo.minX + PaperSpec.dayRuleInset, y: grid.minY + 6, width: 200, height: labelFont.lineHeight + 2)
        if labelRect.intersects(dirty) {
            PaperText.drawLine(L.text("paper.memo"), in: labelRect, font: labelFont, color: PaperPalette.memoLabel, kern: labelSize * 0.15)
        }
        let extra = layout.extra
        if layout.cells[.extra] != nil, extra.height > 0, extra.width > 0 {
            drawFreeMemo(ctx, area: extra, dirty: dirty, zoom: zoom, scale: scale, readable: readable, style: style)
        }
    }

    /// `TimeGridPaper.drawHourGrid` in the relief ink: the half hours dashed in `rule`, the hours in `line`, the labels in `ink3`.
    private static func drawHourGrid(_ ctx: CGContext, gridTop: CGFloat, hourHeight: CGFloat, x0: CGFloat, x1: CGFloat, labelX: CGFloat,
                                     labelSize: PaperText.Size, dirty: CGRect, zoom: CGFloat, scale: CGFloat, readable: CGFloat) {
        ctx.setLineWidth(PaperText.hairline(zoom))
        ctx.saveGState()
        ctx.setStrokeColor(ReliefInk.rule.cgColor)
        ctx.setLineDash(phase: 0, lengths: [3 / zoom, 4 / zoom])
        ctx.beginPath()
        for hour in 0..<24 {
            let y = gridTop + (CGFloat(hour) + 0.5) * hourHeight
            guard y >= dirty.minY - 1, y <= dirty.maxY + 1 else { continue }
            PaperText.addHorizontal(ctx, y: y, from: x0, to: x1, zoom: zoom, scale: scale)
        }
        ctx.strokePath()
        ctx.restoreGState()
        var rules = ReliefRules(zoom: zoom, scale: scale)
        for hour in 1..<24 {
            let y = gridTop + CGFloat(hour) * hourHeight
            guard y >= dirty.minY - 1, y <= dirty.maxY + 1 else { continue }
            rules.addHorizontal(y: y, from: x0, to: x1)
        }
        rules.fill(ctx, ReliefInk.line)
        let size = PaperText.gutterLabelSize(labelSize, zoom: zoom, gutter: labelX + 8, readable: readable)
        let font = UIFont.monospacedDigitSystemFont(ofSize: size, weight: .medium)
        for hour in 0..<24 {
            let rect = CGRect(x: 0, y: gridTop + CGFloat(hour) * hourHeight + 3, width: labelX, height: font.lineHeight)
            guard rect.intersects(dirty) else { continue }
            PaperText.drawLine("\(hour):00", in: rect, font: font, color: ReliefInk.ink3, alignment: .right)
        }
    }

    /// The ruled lines, the dots or nothing of a memo area (`MemoPaperStyle`), the ruling in the relief `rule`.
    private static func drawMemoPattern(_ ctx: CGContext, top: CGFloat, bottom: CGFloat, left: CGFloat, right: CGFloat, inset: CGFloat,
                                        step: CGFloat, dirty: CGRect, zoom: CGFloat, scale: CGFloat, style: MemoPaperStyle) {
        switch style {
        case .ruled:
            var rules = ReliefRules(zoom: zoom, scale: scale)
            var y = top + step
            while y < bottom {
                if y >= dirty.minY - 1, y <= dirty.maxY + 1 { rules.addHorizontal(y: y, from: left + inset, to: right - inset) }
                y += step
            }
            rules.fill(ctx, ReliefInk.rule)
        case .dots:
            MemoDots.draw(ctx, top: top, bottom: bottom, left: left, right: right, inset: inset, rowStep: step, dirty: dirty, zoom: zoom, scale: scale)
        case .plain:
            break
        }
    }

    /// `FreeMemoPaper.draw` in the relief ink.
    private static func drawFreeMemo(_ ctx: CGContext, area: CGRect, dirty: CGRect, zoom: CGFloat, scale: CGFloat, readable: CGFloat,
                                     style: MemoPaperStyle) {
        guard area.height > 0, area.width > 0 else { return }
        if area.minY >= dirty.minY - 1, area.minY <= dirty.maxY + 1 {
            var rules = ReliefRules(zoom: zoom, scale: scale)
            rules.addHorizontal(y: area.minY, from: area.minX, to: area.maxX)
            rules.fill(ctx, ReliefInk.lineStrong)
        }
        drawMemoPattern(ctx, top: area.minY, bottom: area.maxY, left: area.minX, right: area.maxX, inset: PaperSpec.dayRuleInset,
                        step: PaperSpec.dayRuleStep, dirty: dirty, zoom: zoom, scale: scale, style: style)
        let labelSize = PaperText.fontSize(PaperText.memoLabel, zoom: zoom, readable: readable)
        let labelFont = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
        let labelRect = CGRect(x: area.minX + PaperSpec.dayRuleInset, y: area.minY + 6, width: 200, height: labelFont.lineHeight + 2)
        if labelRect.intersects(dirty) {
            PaperText.drawLine(FreeMemoPaper.label, in: labelRect, font: labelFont, color: PaperPalette.memoLabel, kern: labelSize * 0.15)
        }
    }

    // MARK: Week and day: the events part

    /// What the drawing of some of a page's events takes from the relief (`PaperEventsSplit.Look`): one of 1.7's small pictures of
    /// them stays while this does. The minute of `relief.now` is not in it, only what it makes of a box.
    struct EventsLook: Equatable {
        /// What a slab shows besides its box.
        struct Slab: Equatable {
            var level: ReliefLevel
            var past: Bool
            var current: Bool
        }

        var increasedContrast: Bool
        var reduceTransparency: Bool
        var slabs: [Slab]

        @MainActor
        init(_ boxes: [TimedEventBox], relief: ReliefStyle) {
            increasedContrast = relief.increasedContrast
            reduceTransparency = relief.reduceTransparency
            slabs = boxes.map { box in
                let state = ReliefPaper.state(of: box, relief: relief)
                return Slab(level: ReliefPaper.level(of: box, relief: relief), past: state.past, current: state.current)
            }
        }
    }

    /// The level of an event's slab: at least one.
    private static func level(of box: TimedEventBox, relief: ReliefStyle) -> ReliefLevel {
        relief.eventRelief[box.eventId]?.level ?? .one
    }

    /// Where the shadow of `box` falls (lu): around the box, below it and at its sides; nil: it has none.
    static func shadow(of box: TimedEventBox, kind: PageKind, relief: ReliefStyle, zoom: CGFloat) -> CGRect? {
        guard !relief.reduceTransparency, box.frame.width > 0, box.frame.height > 0 else { return nil }
        return eventShade(frame: box.frame, level: level(of: box, relief: relief), kind: kind, zoom: zoom).place(under: box.frame, slack: pixelSlack(zoom))
    }

    /// `WeekPaper.drawEvents` / `DayPaper.drawEvents` in relief: 1.7's underlay, the event slabs, then the now line above them.
    /// `beside`: slabs of the page that are not drawn here (1.7's small pictures of the events on items): no shadow lies on them.
    static func drawTimedEvents(_ layout: any PageLayout, kind: PageKind, relief: ReliefStyle, in ctx: CGContext, dirty: CGRect,
                                zoom: CGFloat, under items: [CGRect], onClear: Bool = false, beside: [CGRect] = []) {
        let boxes = layout.timedBoxes
        if !items.isEmpty {
            PaperItemUnderlay.fill(ctx, events: boxes.map(\.frame), corner: eventCorner, items: items, dirty: dirty, onClear: onClear)
        }
        let textSize = kind == .day ? PaperText.dayEvent : PaperText.weekEvent
        let readable = ZoomPolicy.readableZoom(kind)
        let pixels = ReliefPixels(ctx), visible = pixels.covering(dirty)
        // The shadows first, all of them, so no shadow lies on another event's slab (§3.12: not over the event below).
        for box in boxes {
            guard let place = shadow(of: box, kind: kind, relief: relief, zoom: zoom), place.intersects(dirty) else { continue }
            let others = beside.filter { $0.intersects(place) }
            if !others.isEmpty {
                ctx.saveGState()
                // With their edges, which cover half of the pixels they reach out to: half of the shadow stays there.
                let edge = edgeReach(relief, zoom: zoom)
                for other in others.map({ pixels.snapped($0).insetBy(dx: -edge, dy: -edge) }) {
                    let corner = min(eventCorner + edge, other.width / 2, other.height / 2)
                    ctx.addRect(place.insetBy(dx: -1, dy: -1).union(other))
                    ctx.addPath(CGPath(roundedRect: other, cornerWidth: corner, cornerHeight: corner, transform: nil))
                    ctx.clip(using: .evenOdd)
                }
            }
            let state = state(of: box, relief: relief)
            let shade = eventShade(frame: box.frame, level: level(of: box, relief: relief), kind: kind, zoom: zoom, past: state.past && !state.current)
            pixels.paint { shade.draw(under: box.frame, corner: eventCorner, in: pixels, visible: visible) }
            if !others.isEmpty { ctx.restoreGState() }
        }
        for box in boxes {
            drawEventSlab(pixels, box: box, kind: kind, relief: relief, textSize: textSize, dirty: dirty, zoom: zoom, readable: readable)
        }
        if let line = layout.nowLine, nowLinePlace(line, kind: kind, zoom: zoom).insetBy(dx: 0, dy: -1).intersects(dirty) {
            drawNowLine(ctx, line: line, kind: kind, zoom: zoom)
        }
    }

    /// Whether `box` is over and whether it is in progress: the event's entry when it says, else the box's `isPast` and
    /// `relief.now` between its start and its end (the week and the day only; nil `now`: never in progress).
    static func state(of box: TimedEventBox, relief: ReliefStyle, calendar: Calendar = DayKey.deviceCalendar) -> (past: Bool, current: Bool) {
        let entry = relief.eventRelief[box.eventId]
        let past = entry?.past ?? box.isPast
        if let current = entry?.current { return (past, current) }
        guard let now = relief.now else { return (past, false) }
        let start = box.day.startOfDay(in: calendar)
        let minute = now.timeIntervalSince(start) / 60
        let current = minute >= Double(box.startMinute) && minute < Double(box.endMinute)
        return (past && !current, current)
    }

    /// The geometry of an event slab in `frame` at `level` on a page of `kind`: the face (the box less its thickness at the
    /// bottom; the thickness is at most `eventSideShare` of the box) and the side band below it.
    nonisolated static func eventGeometry(frame: CGRect, level: ReliefLevel, kind: PageKind) -> (face: CGRect, band: CGRect) {
        let thickness = min(ReliefLevel.thickness(max(.one, level), on: kind), frame.height * eventSideShare)
        let face = CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: max(0, frame.height - thickness))
        return (face, ReliefThinForm.sideBand(face: face, thickness: thickness))
    }

    /// One event slab (§3.12, §3.13; 74 % and 92 % are wishes, `ReliefInk.Tint.title`): the side band in the edge colour, the face in the tint, the
    /// stripe, the light, the edge, the ring of the event in progress, and the words in the tint's text colour (the three forms
    /// of `TimeGridPaper.drawBoxes`); an event that is over has the 6 % face and its words at 74 %.
    private static func drawEventSlab(_ pixels: ReliefPixels, box: TimedEventBox, kind: PageKind, relief: ReliefStyle, textSize: PaperText.Size,
                                      dirty: CGRect, zoom: CGFloat, readable: CGFloat) {
        let frame = box.frame
        guard slabPlace(frame, relief: relief, zoom: zoom).intersects(dirty), frame.width > 0, frame.height > 0 else { return }
        let state = state(of: box, relief: relief)
        let level = level(of: box, relief: relief)
        let tint = ReliefTints.tint(hex: box.colorHex, past: state.past, increasedContrast: relief.increasedContrast)
        let (face, band) = eventGeometry(frame: frame, level: level, kind: kind)
        let ctx = pixels.ctx

        // The slab on whole pixels: the side band (its shadow is drawn before every slab, `drawTimedEvents`), the face, the stripe,
        // the light at the top, the edge.
        let slab = pixels.snapped(frame)
        let plate = CGRect(x: slab.minX, y: slab.minY, width: slab.width, height: max(0, slab.height - band.height))
        let shape = ReliefPlate(plate, corner: eventCorner, pixels: pixels), radius = shape.corner
        ctx.setFillColor(tint.edge.cgColor)
        // The face again, lower by the thickness (as much of it as shows): a sheet of even thickness.
        let side = min(plate.height, 2 * radius + band.height)
        ctx.addPath(CGPath(roundedRect: CGRect(x: slab.minX, y: slab.maxY - side, width: slab.width, height: side), cornerWidth: radius, cornerHeight: radius, transform: nil))
        ctx.fillPath()
        ctx.setFillColor(tint.face.cgColor)
        shape.fill(ctx)
        fillStripe(pixels, of: slab, width: eventStripe, path: shape.path, color: tint.event)
        ctx.setFillColor(ReliefInk.light.cgColor)
        ctx.fill(CGRect(x: plate.minX + radius, y: plate.minY, width: max(0, plate.width - 2 * radius), height: min(PaperText.hairline(zoom), plate.height)))
        ctx.setStrokeColor(tint.edge.cgColor)
        ctx.setFillColor(tint.edge.cgColor)
        shape.stroke(ctx, width: edgeReach(relief, zoom: zoom) * 2)
        if state.current {
            let ring = ringPoints(zoom: zoom) / max(zoom, 0.0001)
            ctx.saveGState()
            ctx.addPath(shape.path)
            ctx.clip()
            ctx.setStrokeColor(tint.event.withAlphaComponent(0.7).cgColor)
            ctx.setLineWidth(ring * 2)
            ctx.addPath(shape.path)
            ctx.strokePath()
            ctx.restoreGState()
        }

        // The words.
        let fontLu = PaperText.fontSize(textSize, zoom: zoom, readable: readable)
        let lineHeight = fontLu * PaperText.eventLineHeight
        let titleFont = UIFont.systemFont(ofSize: fontLu, weight: .semibold)
        let timeFont = UIFont.monospacedDigitSystemFont(ofSize: fontLu * 0.85, weight: .regular)
        let padY = max(3, 1 / zoom)
        let padX = max(6, 3 / zoom)
        let text = tint.title
        let inner = CGRect(x: face.minX + eventStripe + padX, y: face.minY + padY, width: face.width - eventStripe - 2 * padX,
                           height: face.height - 2 * padY)
        guard inner.width > fontLu * 0.5 else { return }
        ctx.saveGState()
        // The words begin and end inside the rounded corners (`padX` ≥ `eventCorner`): cut to the rows of the face.
        ctx.clip(to: CGRect(x: plate.minX, y: plate.minY, width: plate.width, height: pixels.rowBelow(plate.maxY) - plate.minY))
        defer { ctx.restoreGState() }
        if box.endMinute - box.startMinute < 30 {
            PaperText.drawLine(box.title, in: CGRect(x: inner.minX, y: face.minY, width: inner.width, height: face.height), font: titleFont, color: text)
        } else if face.height < lineHeight * 2 + 4 / zoom {
            let rect = CGRect(x: inner.minX, y: face.minY, width: inner.width, height: face.height)
            var x = rect.minX
            if !box.startText.isEmpty {
                let timeWidth = min(PaperText.width(of: box.startText, font: timeFont), rect.width)
                PaperText.drawLine(box.startText, in: CGRect(x: x, y: rect.minY, width: timeWidth, height: rect.height), font: timeFont,
                                   color: tint.time)
                x += timeWidth + fontLu * 0.35
            }
            PaperText.drawLine(box.title, in: CGRect(x: x, y: rect.minY, width: max(0, rect.maxX - x), height: rect.height), font: titleFont, color: text)
        } else {
            let timeLine = lineHeight * 0.85
            PaperText.drawLine(box.timeText, in: CGRect(x: inner.minX, y: inner.minY, width: inner.width, height: timeLine), font: timeFont,
                               color: tint.time)
            let titleRect = CGRect(x: inner.minX, y: inner.minY + timeLine, width: inner.width, height: max(0, inner.maxY - inner.minY - timeLine))
            PaperText.drawLines(box.title, in: titleRect, font: titleFont, color: text, maxLines: 2, lineHeight: lineHeight)
        }
    }

    /// The ring of the event in progress (pt on the screen): 2, thinner on a page made small, where a box is hardly 20 pt wide【仮】.
    static func ringPoints(zoom: CGFloat) -> CGFloat { min(2, max(1.25, 4 * zoom)) }

    /// The dot at the now line's left end (lu): 4 pt around the column's edge, at least 1.7's 5 (the day: 6). Beside the time column it stays
    /// clear of the hours, whose last digit ends 8 lu before the edge (up to 1.8 it covered the last 0 of 「10:00」): it moves to the right, and
    /// where that would lay it on an event's first letters (`nowDotRoom`) it is smaller, at least 3 pt.
    static func nowDot(_ line: NowLine, kind: PageKind, zoom: CGFloat) -> CGRect {
        let point = 1 / max(zoom, 0.0001), gutter = kind == .day ? PaperSpec.dayGutter : PaperSpec.weekGutter
        var radius = max(kind == .day ? 6 : 5, 4 * point), left = line.x0 - radius
        if line.x0 <= gutter + 0.5, radius > hourLabelPad - 0.5 * point {
            left = line.x0 - hourLabelPad + 0.5 * point
            radius = max(3 * point, min(radius, (line.x0 + nowDotRoom - left) / 2))
        }
        return CGRect(x: left, y: line.y - radius, width: 2 * radius, height: 2 * radius)
    }

    /// Between the hours and the edge of the time column (lu), as `TimeGridPaper.drawHourGrid` has it.
    static let hourLabelPad: CGFloat = 8
    /// How far an event's words are from the edge of its column (lu).
    private static let nowDotRoom: CGFloat = 20

    /// What `drawNowLine` covers.
    static func nowLinePlace(_ line: NowLine, kind: PageKind, zoom: CGFloat) -> CGRect {
        let half = PaperSpec.nowLineWidthPoints / max(zoom, 0.0001) / 2
        return nowDot(line, kind: kind, zoom: zoom).union(CGRect(x: line.x0, y: line.y - half, width: max(0, line.x1 - line.x0), height: 2 * half))
    }

    /// The now line in the relief red (`ReliefPalette.nowLine`), 2 pt with its dot, above the event slabs (§3.12, RF-29).
    static func drawNowLine(_ ctx: CGContext, line: NowLine, kind: PageKind, zoom: CGFloat) {
        ctx.setStrokeColor(ReliefInk.nowLine.cgColor)
        ctx.setLineWidth(PaperSpec.nowLineWidthPoints / max(zoom, 0.0001))
        ctx.setLineCap(.butt)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: line.x0, y: line.y))
        ctx.addLine(to: CGPoint(x: line.x1, y: line.y))
        ctx.strokePath()
        ctx.setFillColor(ReliefInk.nowLine.cgColor)
        ctx.fillEllipse(in: nowDot(line, kind: kind, zoom: zoom))
    }
}
