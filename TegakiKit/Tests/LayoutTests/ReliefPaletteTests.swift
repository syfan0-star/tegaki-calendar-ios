import XCTest
import Foundation
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.13, §5.4, RF-11): the relief's colour table and the slab colours of an event.
final class ReliefPaletteTests: XCTestCase {
    private typealias P = ReliefPalette

    /// The seven colours of iOS Calendar's palette, grey, two yellows, near white, near black.
    private let colours = ["#ff2968", "#ff9500", "#ffcc00", "#63da38", "#1badf8", "#cc73e1", "#a2845e",
                           "#8e8e93", "#ffff00", "#fefefe", "#050505"]
    /// Strings that are not hex colours: they count as the fallback event colour.
    private let broken = ["", "zz", "#12345", "#1234567", "#ggg", "blue", "#ff00ff00ff", " # "]

    func testTheTableOfSection313() {
        XCTAssertEqual(P.deskLight, "#ecebe6")
        XCTAssertEqual(P.deskDark, "#1c1c1b")
        XCTAssertEqual(P.paper, "#f9f8f5")
        XCTAssertEqual(P.slabFace, "#fffefc")
        XCTAssertEqual([P.ink1, P.ink2, P.ink3], ["#1d1c1a", "#6f6b63", "#9f9a90"])
        XCTAssertEqual([P.line, P.lineStrong, P.rule], ["#e8e5de", "#d6d2c9", "#efede8"])
        XCTAssertEqual([P.red, P.blue, P.accent], ["#c4463c", "#3563c4", "#2f66d0"])
        XCTAssertEqual(P.nowLine, "#e5463b")
        XCTAssertEqual([P.slabSide, P.rowGround, P.redDeep], ["#e6e2d9", "#f3f1ec", "#be4239"])
        XCTAssertEqual([P.deskInk1, P.deskInk2, P.deskBlue, P.deskRed], ["#f4f2ed", "#b9b4aa", "#6f9bff", "#ff8a80"])
        XCTAssertEqual(P.fallbackEvent, "#039be5")
        XCTAssertEqual(P.faceShare, 0.12)
        XCTAssertEqual(P.pastFaceShare, 0.06)
        XCTAssertEqual(P.textContrast, 4.5)
        XCTAssertEqual(P.increasedTextContrast, 7)
        XCTAssertEqual(P.increasedEdgeWidth, 1)
    }

    func testTheContractsContrastNumbers() {
        // §3.13: paper and the dark desk 16.1:1, the light desk and the dark desk 14.3:1.
        XCTAssertEqual(P.contrastRatio(P.paper, P.deskDark), 16.1, accuracy: 0.05)
        XCTAssertEqual(P.contrastRatio(P.deskLight, P.deskDark), 14.3, accuracy: 0.05)
        XCTAssertEqual(P.contrastRatio("#000000", "#ffffff"), 21, accuracy: 1e-9)
        XCTAssertEqual(P.contrastRatio("#777777", "#777777"), 1, accuracy: 1e-9)
        XCTAssertEqual(P.contrastRatio(P.ink1, P.paper), P.contrastRatio(P.paper, P.ink1), "symmetric")
    }

    func testTheFaceIsTwelvePercentOfTheEventsColour() {
        // Worked out apart from the code (each channel rounded): colour × share + #fffefc × (1 − share).
        let expected: [String: (face: String, past: String, edge: String, pastEdge: String)] = [
            "#1badf8": ("#e4f4fc", "#f1f9fc", "#bbe6fb", "#ddf2fb"),
            "#ff2968": ("#ffe4ea", "#fff1f3", "#ffbed0", "#ffdee6"),
            "#ff9500": ("#fff1de", "#fff8ed", "#ffdeb0", "#ffeed6"),
            "#ffcc00": ("#fff8de", "#fffbed", "#ffefb0", "#fff7d6"),
            "#63da38": ("#ecfae4", "#f6fcf0", "#d0f3c1", "#e8f9df"),
            "#cc73e1": ("#f9edf9", "#fcf6fa", "#f0d4f4", "#f7e9f8"),
            "#a2845e": ("#f4efe9", "#f9f7f3", "#e3d9cd", "#f1ece4"),
            "#8e8e93": ("#f1f1ef", "#f8f7f6", "#dddcdc", "#eeedec"),
        ]
        for (hex, want) in expected {
            let now = P.tint(eventHex: hex, past: false, increasedContrast: false)
            let past = P.tint(eventHex: hex, past: true, increasedContrast: false)
            XCTAssertEqual(now.face, want.face, "\(hex): face 12 %")
            XCTAssertEqual(past.face, want.past, "\(hex): a past event's face 6 %")
            XCTAssertEqual(now.edge, want.edge, "\(hex): edge 30 %")
            XCTAssertEqual(past.edge, want.pastEdge, "\(hex): a past event's edge 15 %")
        }
    }

    func testTheTextReachesTheContrast() {
        for hex in colours + broken {
            for past in [false, true] {
                let plain = P.tint(eventHex: hex, past: past, increasedContrast: false)
                let strong = P.tint(eventHex: hex, past: past, increasedContrast: true)
                XCTAssertGreaterThanOrEqual(P.contrastRatio(plain.text, plain.face), 4.5, "\(hex) past \(past): 4.5:1")
                XCTAssertGreaterThanOrEqual(P.contrastRatio(strong.text, strong.face), 7, "\(hex) past \(past): 7:1")
                XCTAssertEqual(strong.edge, strong.text, "\(hex): the 1 pt solid edge of 「コントラストを上げる」 is the text's colour")
                XCTAssertEqual(plain.face, strong.face, "\(hex): the face does not change with the setting")
            }
        }
    }

    /// The words of an event on its slab (§3.13): the wished strengths are only upper wishes; as drawn over the face they keep the contrast,
    /// and where the colour is dark enough the wish stays.
    func testTheWordsKeepTheContrastAtTheirStrength() throws {
        var kept = 0, raised = 0
        for hex in colours + broken {
            for past in [false, true] {
                for strong in [false, true] {
                    let tint = P.tint(eventHex: hex, past: past, increasedContrast: strong)
                    let face = channels(tint.face), text = channels(tint.text)
                    for wish in [1, 0.92, 0.74, 0.6808] {
                        let strength = P.wordStrength(wish, on: tint, increasedContrast: strong)
                        XCTAssertGreaterThanOrEqual(strength, wish)
                        XCTAssertLessThanOrEqual(strength, 1)
                        func mix(_ a: Double, _ b: Double) -> Int { Int(((a * strength + b * (1 - strength)) * 255).rounded()) }
                        let drawn = String(format: "#%02x%02x%02x", mix(text.0, face.0), mix(text.1, face.1), mix(text.2, face.2))
                        XCTAssertGreaterThanOrEqual(P.contrastRatio(drawn, tint.face), strong ? 7 : 4.5, "\(hex) past \(past) strong \(strong) \(wish)")
                        if wish < 1 { if strength == wish { kept += 1 } else { raised += 1 } }
                    }
                }
            }
        }
        XCTAssertGreaterThan(kept, 0, "a dark colour keeps the wish")
        XCTAssertGreaterThan(raised, 0, "a light one is raised")
        // One step less would be too faint: no more than needed.
        let tint = P.tint(eventHex: "#8e8e93", past: true, increasedContrast: true)
        XCTAssertGreaterThan(P.wordStrength(0.74, on: tint, increasedContrast: true), 0.9)
    }

    func testTheTextKeepsTheEventsHue() {
        for hex in ["#ff2968", "#1badf8", "#63da38", "#cc73e1", "#ff9500"] {
            let text = P.tint(eventHex: hex, past: false, increasedContrast: false).text
            XCTAssertLessThan(hueDistance(hue(hex), hue(text)), 12, "\(hex) → \(text): the same hue, darker")
            XCTAssertLessThan(lightness(text), 0.33, "\(hex) → \(text): a dark colour")
        }
        // Grey gives a neutral dark text.
        let grey = P.tint(eventHex: "#8e8e93", past: false, increasedContrast: false).text
        XCTAssertLessThan(lightness(grey), 0.33)
    }

    func testABrokenColourIsTheFallbackEventColour() {
        let fallback = P.tint(eventHex: P.fallbackEvent, past: false, increasedContrast: false)
        for hex in broken {
            XCTAssertEqual(P.tint(eventHex: hex, past: false, increasedContrast: false), fallback, hex.debugDescription)
        }
        XCTAssertEqual(P.contrastRatio("zz", P.fallbackEvent), 1, accuracy: 1e-9)
    }

    func testTheHexForms() {
        XCTAssertEqual(P.normalized("#ABC"), "#aabbcc")
        XCTAssertEqual(P.normalized("abcdef"), "#abcdef")
        XCTAssertEqual(P.normalized(" #1BADF8 "), "#1badf8")
        XCTAssertEqual(P.normalized("#1badf880"), "#1badf8", "the alpha is not read")
        XCTAssertNil(P.normalized("#1badf"))
        XCTAssertNil(P.normalized("#+1badf8"))
        XCTAssertEqual(EventTint.of(hex: "#1badf8", past: true, increasedContrast: true),
                       P.tint(eventHex: "#1badf8", past: true, increasedContrast: true))
        for hex in colours {
            let t = P.tint(eventHex: hex, past: false, increasedContrast: false)
            for value in [t.face, t.text, t.edge] {
                XCTAssertEqual(value.count, 7)
                XCTAssertEqual(value, value.lowercased())
                XCTAssertTrue(value.hasPrefix("#"))
            }
        }
    }

    // MARK: - Helpers

    private func channels(_ hex: String) -> (Double, Double, Double) {
        let v = Int(hex.dropFirst(), radix: 16)!
        return (Double((v >> 16) & 0xff) / 255, Double((v >> 8) & 0xff) / 255, Double(v & 0xff) / 255)
    }

    private func lightness(_ hex: String) -> Double {
        let (r, g, b) = channels(hex)
        return (max(r, g, b) + min(r, g, b)) / 2
    }

    private func hue(_ hex: String) -> Double {
        let (r, g, b) = channels(hex)
        let mx = max(r, g, b), mn = min(r, g, b), d = mx - mn
        guard d > 0 else { return 0 }
        var h: Double
        if mx == r { h = ((g - b) / d).truncatingRemainder(dividingBy: 6) } else if mx == g { h = (b - r) / d + 2 } else { h = (r - g) / d + 4 }
        h *= 60
        return h < 0 ? h + 360 : h
    }

    private func hueDistance(_ a: Double, _ b: Double) -> Double {
        let d = abs(a - b).truncatingRemainder(dividingBy: 360)
        return min(d, 360 - d)
    }
}
