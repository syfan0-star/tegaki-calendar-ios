import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.13, 0r-20, 0r-21; DESIGN_1_7_1_8 §9.1; role K): the colours of the relief paper when
/// 「立体のマス」 is on, and the colours of an event's slab made from the event's own colour. Plain "#rrggbb" strings, so
/// the Kit stays free of UIKit; the app turns them into colours. With the setting off the app keeps today's
/// `PaperPalette` (not here, and not changed by 1.8, §5.3).
public enum ReliefPalette {
    // MARK: - The table (§3.13)

    /// The desk around the paper in light mode (today's colour, unchanged).
    public static let deskLight = "#ecebe6"
    /// The desk in dark mode, only with the relief on (R8-10). Off, the PDF and the frozen tests keep `deskLight`.
    public static let deskDark = "#1c1c1b"
    /// The paper (today #fffdf8).
    public static let paper = "#f9f8f5"
    /// The face of a slab (the light from above is drawn on it by the paper).
    public static let slabFace = "#fffefc"
    /// Text / secondary / faint (today #1f2937 / #4b5563 / #9ca3af).
    public static let ink1 = "#1d1c1a"
    public static let ink2 = "#6f6b63"
    public static let ink3 = "#9f9a90"
    /// Line / strong line / rule (today #e5e7eb / #d7dade / #ebe7de).
    public static let line = "#e8e5de"
    public static let lineStrong = "#d6d2c9"
    public static let rule = "#efede8"
    /// Sunday and holiday / Saturday / accent (today #dc2626 / #2563eb / #2563eb).
    public static let red = "#c4463c"
    public static let blue = "#3563c4"
    public static let accent = "#2f66d0"
    /// The current-time line (today #dc2626).
    public static let nowLine = "#e5463b"
    /// The side of a slab, seen under its face and as it turns: a warm grey between `line` and `lineStrong`【仮】.
    public static let slabSide = "#e6e2d9"
    /// The ground of the month's weekday row: a shade under the paper (in dark mode it is the desk)【仮】.
    public static let rowGround = "#f3f1ec"
    /// The red of small words on a ground darker than the paper (that row's Sunday, a card's chips): `red` a little deeper, so it keeps
    /// 4.5 : 1 there【仮】.
    public static let redDeep = "#be4239"
    /// The words on the dark desk (dark mode): text, secondary, Saturday, Sunday【仮】.
    public static let deskInk1 = "#f4f2ed"
    public static let deskInk2 = "#b9b4aa"
    public static let deskBlue = "#6f9bff"
    public static let deskRed = "#ff8a80"
    /// The colour of an event whose colour string is not a hex colour (the same as today's `PaperPalette.fallbackEvent`).
    public static let fallbackEvent = "#039be5"

    // MARK: - Event slabs (§3.13)

    /// The share of the event's colour in the face of its slab (the rest is `slabFace`): 12 %.
    public static let faceShare: Double = MUT("RF-11") ? 0.20 : 0.12
    /// The same for an event that is over: 6 %.
    public static let pastFaceShare: Double = 0.06
    /// The share of the event's colour in the edge ("a little darker" than the face). K's number (§3.13 gives no value).
    public static let edgeShare: Double = 0.30
    /// The same for an event that is over. K's number.
    public static let pastEdgeShare: Double = 0.15
    /// The least contrast of the text against the face: 4.5:1, and 7:1 with 「コントラストを上げる」.
    public static let textContrast: Double = 4.5
    public static let increasedTextContrast: Double = 7
    /// The solid edge drawn with 「コントラストを上げる」 (pt).
    public static let increasedEdgeWidth: CGFloat = 1
    /// The text starts at this lightness (HSL) in the event's hue and gets darker until it reaches the contrast.
    public static let textStartLightness: Double = 0.32
    /// The text's saturation is at most this (a calm dark colour of the same hue).
    public static let textMaxSaturation: Double = 0.6
    /// The darkest lightness the search tries before it gives the plain dark text `ink1`.
    public static let textLeastLightness: Double = 0.10

    /// The face, text and edge of an event's slab (§3.13): face = the event's colour at 12 % (6 % when `past`) over
    /// `slabFace`; text = a dark colour of the event's hue whose contrast with the face is at least 4.5:1 (7:1 with
    /// `increasedContrast`), darker step by step from `textStartLightness`, else `ink1`; edge = the event's colour at 30 %
    /// (15 % when past) over `slabFace`, or the text colour with `increasedContrast` (drawn as a 1 pt solid line). A string
    /// that is not a hex colour counts as `fallbackEvent`.
    public static func tint(eventHex: String, past: Bool, increasedContrast: Bool) -> EventTint {
        let event = RGB(hex: eventHex) ?? RGB(hex: fallbackEvent)!
        let base = RGB(hex: slabFace)!
        let face = event.over(base, share: past ? pastFaceShare : faceShare)
        let target = increasedContrast ? increasedTextContrast : textContrast
        let text = readableText(hue: event, on: face, contrast: target)
        let edge = increasedContrast ? text : event.over(base, share: past ? pastEdgeShare : edgeShare)
        return EventTint(face: face.hex, text: text.hex, edge: edge.hex)
    }

    /// The strength of an event's words on its slab where `wish` (the paper's 0.92 of a time, 0.74 of an event that is over) is only an
    /// upper wish (§3.13): the least share from `wish` up, in steps of 0.01, at which the text's colour as it is drawn (over the face)
    /// keeps the contrast of `tint`, 4.5 : 1 or 7 : 1; else 1, the text's own colour, which has it.
    public static func wordStrength(_ wish: Double, on tint: EventTint, increasedContrast: Bool) -> Double {
        if MUT("RF-82") { return wish }
        guard let text = RGB(hex: tint.text), let face = RGB(hex: tint.face) else { return 1 }
        // A drawn colour is rounded twice (its strength and its channels): a little over the contrast, so the pixels have it.
        let target = (increasedContrast ? increasedTextContrast : textContrast) + 0.05
        for step in stride(from: Int((wish * 100).rounded(.up)), to: 100, by: 1) {
            let strength = max(wish, Double(step) / 100)
            if contrast(text.over(face, share: strength), face) >= target { return strength }
        }
        return 1
    }

    /// The WCAG 2 contrast ratio of two colours (1…21). A string that is not a hex colour counts as `fallbackEvent`.
    public static func contrastRatio(_ a: String, _ b: String) -> Double {
        let x = RGB(hex: a) ?? RGB(hex: fallbackEvent)!
        let y = RGB(hex: b) ?? RGB(hex: fallbackEvent)!
        return contrast(x, y)
    }

    /// "#rrggbb" (lower case) of a hex colour ("#rgb", "#rrggbb" or "#rrggbbaa", with or without "#"; the alpha is not
    /// read); nil for anything else.
    public static func normalized(_ hex: String) -> String? {
        RGB(hex: hex)?.hex
    }

    // MARK: - Helpers

    static func contrast(_ a: RGB, _ b: RGB) -> Double {
        let la = a.luminance, lb = b.luminance
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    /// The first colour of the event's hue, from `textStartLightness` down to `textLeastLightness` in steps of 0.01,
    /// whose contrast with `face` is at least `contrast`; `ink1` when none is.
    static func readableText(hue event: RGB, on face: RGB, contrast target: Double) -> RGB {
        let hsl = event.hsl
        let saturation = min(hsl.s, textMaxSaturation)
        var step = Int((textStartLightness * 100).rounded())
        let least = Int((textLeastLightness * 100).rounded())
        while step >= least {
            let candidate = RGB(h: hsl.h, s: saturation, l: Double(step) / 100)
            if contrast(candidate, face) >= target { return candidate }
            step -= 1
        }
        return RGB(hex: ink1)!
    }
}

/// The colours of one event's slab (`ReliefPalette.tint`), "#rrggbb".
public struct EventTint: Equatable, Sendable {
    public let face: String
    public let text: String
    public let edge: String

    public init(face: String, text: String, edge: String) {
        self.face = face
        self.text = text
        self.edge = edge
    }

    /// `ReliefPalette.tint(eventHex:past:increasedContrast:)` (the name of the contract's table, §2).
    public static func of(hex: String, past: Bool, increasedContrast: Bool) -> EventTint {
        ReliefPalette.tint(eventHex: hex, past: past, increasedContrast: increasedContrast)
    }
}

/// An sRGB colour with channels 0…255 (whole numbers, as the hex strings hold them).
struct RGB: Equatable {
    var r: Int, g: Int, b: Int

    init(r: Int, g: Int, b: Int) {
        self.r = min(255, max(0, r))
        self.g = min(255, max(0, g))
        self.b = min(255, max(0, b))
    }

    /// Parses "#rgb", "#rrggbb" or "#rrggbbaa" (the "#" may be left out, surrounding white space is ignored, the alpha is
    /// not read); nil for anything else.
    init?(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        guard text.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        if text.count == 3 { text = text.map { "\($0)\($0)" }.joined() }
        guard text.count == 6 || text.count == 8, let value = UInt64(text, radix: 16) else { return nil }
        let rgb = text.count == 8 ? value >> 8 : value
        self.init(r: Int((rgb >> 16) & 0xff), g: Int((rgb >> 8) & 0xff), b: Int(rgb & 0xff))
    }

    /// From hue (degrees), saturation and lightness (0…1).
    init(h: Double, s: Double, l: Double) {
        let c = (1 - abs(2 * l - 1)) * s
        let hp = (h.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360) / 60
        let x = c * (1 - abs(hp.truncatingRemainder(dividingBy: 2) - 1))
        var (r1, g1, b1) = (0.0, 0.0, 0.0)
        switch hp {
        case 0..<1: (r1, g1, b1) = (c, x, 0)
        case 1..<2: (r1, g1, b1) = (x, c, 0)
        case 2..<3: (r1, g1, b1) = (0, c, x)
        case 3..<4: (r1, g1, b1) = (0, x, c)
        case 4..<5: (r1, g1, b1) = (x, 0, c)
        default: (r1, g1, b1) = (c, 0, x)
        }
        let m = l - c / 2
        self.init(r: Int(((r1 + m) * 255).rounded()), g: Int(((g1 + m) * 255).rounded()), b: Int(((b1 + m) * 255).rounded()))
    }

    var hex: String { String(format: "#%02x%02x%02x", r, g, b) }

    /// WCAG 2 relative luminance.
    var luminance: Double {
        func channel(_ v: Int) -> Double {
            let c = Double(v) / 255
            return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)
    }

    /// Hue (degrees 0..<360), saturation and lightness (0…1).
    var hsl: (h: Double, s: Double, l: Double) {
        let rf = Double(r) / 255, gf = Double(g) / 255, bf = Double(b) / 255
        let maxC = max(rf, gf, bf), minC = min(rf, gf, bf)
        let l = (maxC + minC) / 2
        let d = maxC - minC
        guard d > 0 else { return (0, 0, l) }
        let s = d / (1 - abs(2 * l - 1))
        var h: Double
        if maxC == rf {
            h = ((gf - bf) / d).truncatingRemainder(dividingBy: 6)
        } else if maxC == gf {
            h = (bf - rf) / d + 2
        } else {
            h = (rf - gf) / d + 4
        }
        h *= 60
        if h < 0 { h += 360 }
        return (h, s, l)
    }

    /// This colour at `share` (0…1) over `base`, each channel rounded.
    func over(_ base: RGB, share: Double) -> RGB {
        func mix(_ a: Int, _ b: Int) -> Int { Int((Double(a) * share + Double(b) * (1 - share)).rounded()) }
        return RGB(r: mix(r, base.r), g: mix(g, base.g), b: mix(b, base.b))
    }
}
