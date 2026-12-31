import UIKit

/// Text and line helpers shared by the paper renderers (contract §3.1, §3.2). Everything is in paper
/// units (lu); `zoom` is the current scale so lines stay one device pixel wide and text never gets
/// smaller than its on-screen minimum. Since M4b every line of text is clipped to the rect it is
/// drawn in (M4B_CONTRACT §4.1, D4: text never leaves its bar, chip or box).
enum PaperText {
    /// A text size of the web version's `TYPE` table: lu on the paper, minimum points on screen.
    struct Size {
        var lu: CGFloat
        var minPoints: CGFloat
    }

    // Web version js/views/view-common.js TYPE (contract §3.2).
    static let weekEvent = Size(lu: 13, minPoints: 10)
    static let dayEvent = Size(lu: 14, minPoints: 11)
    static let weekTimeLabel = Size(lu: 12, minPoints: 10)
    static let dayTimeLabel = Size(lu: 13, minPoints: 10.5)
    static let memoLabel = Size(lu: 14, minPoints: 10.5)
    static let monthDate = Size(lu: 17, minPoints: 12)
    static let monthChip = Size(lu: 12.5, minPoints: 10)
    static let monthHoliday = Size(lu: 11, minPoints: 9)
    static let yearDayNum = Size(lu: 22, minPoints: 11)
    static let yearWeekday = Size(lu: 15, minPoints: 9)
    static let yearChip = Size(lu: 13, minPoints: 8)
    static let yearHoliday = Size(lu: 11, minPoints: 7.5)

    /// Event box line height relative to the font size (web version `EVENT_LINE_HEIGHT`).
    static let eventLineHeight: CGFloat = 1.25

    /// "23:00" in SF's monospaced digits (medium) measures 2.705 em (tabular digits of 0.6 em and a
    /// colon of 0.3 em; M4B_CONTRACT §4.1 estimated 2.48 em, and the first CI run showed 「10:…」 on
    /// the iPhone's week); the label gets `gutter − 8` lu, so its size is capped at that width / 2.9
    /// (the web version's divisor, 7 % of slack).
    static let gutterLabelEms: CGFloat = 2.9

    /// Font size in paper units. At or above `readable` (the page's `ZoomPolicy.readableZoom`):
    /// proportional to the zoom, at least `minPoints` on screen (M4b). Below it: the size the text
    /// had at `readable` is frozen, `max(lu, minPoints / readable)`, so on screen it shrinks in
    /// proportion with no lower limit (M4C_CONTRACT §3.1, D3 / M4C-3: the overview is the readable
    /// paper scaled down, continuous at the threshold, and nothing grows out of its bar, chip or box).
    /// `readable` 0 (the default) is the M4b rule itself.
    static func fontSize(_ size: Size, zoom: CGFloat, readable: CGFloat = 0) -> CGFloat {
        let z = max(zoom, 0.0001)
        if readable > 0, z < readable {
            return max(size.lu, size.minPoints / readable)
        }
        return max(size.lu, size.minPoints / z)
    }

    /// Size (lu) of a time label ("0:00"…"23:00") in a gutter `gutter` lu wide:
    /// `max(0, min(fontSize(size, zoom, readable), (gutter − 8) / 2.9))` — week (64 − 8) / 2.9 = 19.31 lu,
    /// day (72 − 8) / 2.9 = 22.07 lu (M4B_CONTRACT §4.1, M4B-10 with the measured width). At the
    /// iPhone's readable week zoom (0.4716) the cap bites: 19.31 lu = 9.1 pt instead of 10 pt (still
    /// ≥ 9 pt, D4), so "10:00" (24.6 pt) fits the 26.4 pt label; the day (10.5 / 0.5612 = 18.7 < 22.07)
    /// and every iPad keep their 10 / 10.5 pt. Below `readable` the frozen size is capped the same way.
    static func gutterLabelSize(_ size: Size, zoom: CGFloat, gutter: CGFloat, readable: CGFloat = 0) -> CGFloat {
        max(0, min(fontSize(size, zoom: zoom, readable: readable), (gutter - 8) / gutterLabelEms))
    }

    /// A one-point line on screen, in paper units (also below the readable zoom: M4C-2, 1 pt rather
    /// than one device pixel, which would be too faint on a 3x iPhone).
    static func hairline(_ zoom: CGFloat) -> CGFloat {
        1 / max(zoom, 0.0001)
    }

    /// Snaps a paper coordinate so a one-point line lands on whole device pixels.
    static func snap(_ value: CGFloat, zoom: CGFloat, scale: CGFloat) -> CGFloat {
        let z = max(zoom, 0.0001)
        let s = max(scale, 1)
        let pixels = floor(value * z * s) + 0.5
        return pixels / s / z
    }

    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §4.5, 0f-23): `snap`'s idea for the centre of a dot `diameter` points wide (the memo
    /// paper's dot grid, `MemoDots`): on the edge between two device pixels when the dot is an even number of pixels wide, on a
    /// pixel's centre when odd, so the dot covers its pixels the same on every side at every zoom.
    static func snapDot(_ value: CGFloat, diameter: CGFloat, zoom: CGFloat, scale: CGFloat) -> CGFloat {
        let z = max(zoom, 0.0001)
        let s = max(scale, 1)
        let pixels = value * z * s
        let odd = Int((diameter * s).rounded()) % 2 != 0
        let snapped = odd ? floor(pixels) + 0.5 : pixels.rounded()
        return snapped / s / z
    }

    /// Width of `string` in `font`, rounded up.
    static func width(of string: String, font: UIFont) -> CGFloat {
        guard !string.isEmpty else { return 0 }
        return ceil((string as NSString).size(withAttributes: [.font: font]).width)
    }

    /// `width(of:font:)`, measured once for the same words in the same font (1.7, `MonthPaper.chipTextBox`: the events on
    /// items are measured at every change of the zoom, and their type size stays the same from the readable zoom up). Any thread:
    /// two that ask for new words at once measure them twice and keep the same number.
    static func keptWidth(of string: String, font: UIFont) -> CGFloat {
        let key = WidthKey(string: string, font: font)
        if let kept = widths.object(forKey: key) { return CGFloat(kept.doubleValue) }
        let width = Self.width(of: string, font: font)
        widths.setObject(NSNumber(value: Double(width)), forKey: key)
        return width
    }

    /// True when `keptWidth(of:font:)` has the width already (for the tests).
    static func keepsWidth(of string: String, font: UIFont) -> Bool {
        widths.object(forKey: WidthKey(string: string, font: font)) != nil
    }

    private static let widths: NSCache<WidthKey, NSNumber> = {
        let cache = NSCache<WidthKey, NSNumber>()
        cache.countLimit = 2_000
        return cache
    }()

    private final class WidthKey: NSObject {
        let string: String
        let font: UIFont

        init(string: String, font: UIFont) {
            self.string = string
            self.font = font
        }

        override var hash: Int { string.hashValue ^ font.pointSize.hashValue }

        override func isEqual(_ object: Any?) -> Bool {
            guard let other = object as? WidthKey else { return false }
            return other.string == string && other.font == font
        }
    }

    /// Width of `string` in `font`, not rounded (for the fitting of F-0).
    static func naturalWidth(of string: String, font: UIFont) -> CGFloat {
        guard !string.isEmpty else { return 0 }
        return (string as NSString).size(withAttributes: [.font: font]).width
    }

    /// How a line is fitted into its box (1.2, docs/M7B_CONTRACT.md §4.1). `.oneOne` is 1.1's
    /// `drawLine`, `.fitted` is `drawFittedLine`.
    enum LineFit: Equatable {
        case oneOne
        case fitted(minScale: CGFloat)
    }

    /// F-0: the scale at which all of `strings` fit `width`: `clamp(width ÷ the widest, minScale, 1)`; 1
    /// when they fit as they are. The system font's tracking grows as the size shrinks, so a width is
    /// not proportional to the size (measured: 「dom」 heavy at 15 is 34.2 lu and at 10.5, 0.7 times it,
    /// 24.9 lu rather than 23.9) and the ratio is measured again at the smaller size. A hair under the
    /// exact ratio, so that rounding does not make the text a fraction wider than the box.
    static func fittedScale(of strings: [String], width: CGFloat, font: UIFont, minScale: CGFloat) -> CGFloat {
        var rate: CGFloat = 1
        for _ in 0..<5 {
            let sized = rate < 1 ? font.withSize(font.pointSize * rate) : font
            let widest = strings.map { naturalWidth(of: $0, font: sized) }.max() ?? 0
            guard widest > width, widest > 0 else { break }
            rate *= width / widest * 0.995
            if rate <= minScale { return minScale }
        }
        return rate
    }

    /// `fittedScale(of:width:font:minScale:)` of one text.
    static func fittedScale(of string: String, width: CGFloat, font: UIFont, minScale: CGFloat) -> CGFloat {
        fittedScale(of: [string], width: width, font: font, minScale: minScale)
    }

    /// F-0: `drawLine` at a smaller size when `string` does not fit `rect`, down to `minScale`; `scale`,
    /// when given, is used instead (the seven weekdays or twelve months at one size). What still does
    /// not fit ends in 「…」, nothing leaves `rect`. A text that fits is the picture `drawLine` makes.
    static func drawFittedLine(_ string: String, in rect: CGRect, font: UIFont, color: UIColor, minScale: CGFloat, scale: CGFloat? = nil) {
        let rate = scale ?? fittedScale(of: string, width: rect.width, font: font, minScale: minScale)
        drawLine(string, in: rect, font: rate < 1 ? font.withSize(font.pointSize * rate) : font, color: color)
    }

    /// `drawLine` or `drawFittedLine`, as `fit` says.
    static func drawLine(_ string: String, in rect: CGRect, font: UIFont, color: UIColor, fit: LineFit) {
        switch fit {
        case .oneOne:
            drawLine(string, in: rect, font: font, color: color)
        case .fitted(let minScale):
            drawFittedLine(string, in: rect, font: font, color: color, minScale: minScale)
        }
    }

    /// Draws one line of text vertically centred in `rect`, truncated with an ellipsis, and clipped
    /// to `rect` (nothing is drawn outside it, whatever the font size). Without a current graphics
    /// context (never on the paper) the text is drawn unclipped. `wholeLetters`: a line higher than `rect` is
    /// cut at its own height instead (`linePlace`), so no letter loses its foot.
    static func drawLine(_ string: String, in rect: CGRect, font: UIFont, color: UIColor,
                         alignment: NSTextAlignment = .left, kern: CGFloat = 0, wholeLetters: Bool = false) {
        guard !string.isEmpty, rect.width > 0 else { return }
        let attributed = attributedString(string, font: font, color: color, alignment: alignment, kern: kern)
        let lineHeight = font.lineHeight
        let lineRect = CGRect(x: rect.minX, y: rect.midY - lineHeight / 2, width: rect.width, height: lineHeight)
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.saveGState()
        ctx?.clip(to: wholeLetters ? linePlace(rect, font) : rect)
        attributed.draw(with: lineRect, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        ctx?.restoreGState()
    }

    /// `rect`, or as high as a line of `font` around the same middle where that is higher.
    static func linePlace(_ rect: CGRect, _ font: UIFont) -> CGRect {
        rect.insetBy(dx: 0, dy: min(0, (rect.height - font.lineHeight) / 2))
    }

    /// Where to draw `string` so that all its letters lie in `rect` from top to bottom, on a page made small, where a line of `font` is higher:
    /// moved up as far as its feet need (g, p, ç: a third of a point), and smaller only where it has marks above its capitals too (「Übung」).
    /// A line that lies in it already stays.
    static func wholeLetters(_ string: String, in rect: CGRect, font: UIFont) -> (font: UIFont, rect: CGRect) {
        guard !string.isEmpty, rect.height > 0, font.lineHeight > rect.height else { return (font, rect) }
        let ink = CTLineGetBoundsWithOptions(CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: [.font: font])), .useGlyphPathBounds)
        guard !ink.isNull, ink.height > 0, ink.height.isFinite else { return (font, rect) }
        let scale = min(1, rect.height / ink.height), fitted = scale < 1 ? font.withSize(font.pointSize * scale) : font
        let baseline = rect.midY - fitted.lineHeight / 2 + fitted.ascender
        let place = min(max(baseline, rect.minY + ink.maxY * scale), rect.maxY + ink.minY * scale)
        return (fitted, rect.offsetBy(dx: 0, dy: place - baseline))
    }

    /// Draws up to `maxLines` wrapped lines from the top of `rect`, the last visible one truncated,
    /// clipped to the box of height `min(rect.height, maxLines × lineHeight)`.
    static func drawLines(_ string: String, in rect: CGRect, font: UIFont, color: UIColor, maxLines: Int,
                          lineHeight: CGFloat? = nil) {
        guard !string.isEmpty, rect.width > 0, maxLines > 0 else { return }
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byTruncatingTail
        paragraph.lineBreakStrategy = []
        if let lineHeight = lineHeight {
            paragraph.minimumLineHeight = lineHeight
            paragraph.maximumLineHeight = lineHeight
        }
        let attributed = NSAttributedString(string: string, attributes: [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
        ])
        let height = min(rect.height, CGFloat(maxLines) * (lineHeight ?? font.lineHeight))
        let box = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: height)
        let ctx = UIGraphicsGetCurrentContext()
        ctx?.saveGState()
        ctx?.clip(to: box)
        attributed.draw(with: box, options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        ctx?.restoreGState()
    }

    private static func attributedString(_ string: String, font: UIFont, color: UIColor,
                                         alignment: NSTextAlignment, kern: CGFloat) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byTruncatingTail
        paragraph.alignment = alignment
        var attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph,
        ]
        if kern != 0 { attributes[.kern] = kern }
        return NSAttributedString(string: string, attributes: attributes)
    }

    /// Strokes a horizontal line from `x0` to `x1` at the snapped `y` (adds to the current path).
    static func addHorizontal(_ ctx: CGContext, y: CGFloat, from x0: CGFloat, to x1: CGFloat, zoom: CGFloat, scale: CGFloat) {
        let sy = snap(y, zoom: zoom, scale: scale)
        ctx.move(to: CGPoint(x: x0, y: sy))
        ctx.addLine(to: CGPoint(x: x1, y: sy))
    }

    /// Strokes a vertical line from `y0` to `y1` at the snapped `x` (adds to the current path).
    static func addVertical(_ ctx: CGContext, x: CGFloat, from y0: CGFloat, to y1: CGFloat, zoom: CGFloat, scale: CGFloat) {
        let sx = snap(x, zoom: zoom, scale: scale)
        ctx.move(to: CGPoint(x: sx, y: y0))
        ctx.addLine(to: CGPoint(x: sx, y: y1))
    }

    /// A rounded rectangle whose corners on a continuing side are square (bars and chips).
    static func roundedPath(_ rect: CGRect, radius: CGFloat, squareLeft: Bool = false, squareRight: Bool = false,
                            squareTop: Bool = false, squareBottom: Bool = false) -> CGPath {
        var corners: UIRectCorner = .allCorners
        if squareLeft { corners.subtract([.topLeft, .bottomLeft]) }
        if squareRight { corners.subtract([.topRight, .bottomRight]) }
        if squareTop { corners.subtract([.topLeft, .topRight]) }
        if squareBottom { corners.subtract([.bottomLeft, .bottomRight]) }
        let r = max(0, min(radius, rect.width / 2, rect.height / 2))
        return UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: r, height: r)).cgPath
    }
}
