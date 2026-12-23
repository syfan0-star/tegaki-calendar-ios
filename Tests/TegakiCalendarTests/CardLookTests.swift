import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.13): what is written on a card can be read: 4.5 : 1 or more on every ground the card gives it.
@MainActor
final class CardLookTests: XCTestCase {
    private typealias P = ReliefPalette

    private func rgb(_ color: Color) -> (r: Double, g: Double, b: Double, a: Double) {
        var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)).getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b), Double(a))
    }

    private func hex(_ color: Color, over ground: String? = nil) -> String {
        let c = rgb(color)
        guard let ground else { return Self.hex(c.r, c.g, c.b) }
        let g = rgb(Color(uiColor: PaperPalette.color(hex: ground)))
        return Self.hex(c.r * c.a + g.r * (1 - c.a), c.g * c.a + g.g * (1 - c.a), c.b * c.a + g.b * (1 - c.a))
    }

    private static func hex(_ r: Double, _ g: Double, _ b: Double) -> String {
        String(format: "#%02x%02x%02x", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
    }

    private func reads(_ words: Color, on ground: String, _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(P.contrastRatio(hex(words), ground), 4.5, "\(what): \(hex(words)) on \(ground)", file: file, line: line)
    }

    func testTheCardsWordsOnItsPaperAndItsFaces() {
        for ground in [P.paper, P.slabFace] {
            for (name, color) in [("ink", CardLook.ink1), ("grey", CardLook.ink2), ("link", CardLook.accent), ("red", CardLook.red)] {
                reads(color, on: ground, "\(name) on \(ground)")
            }
        }
    }

    func testAChipsWords() {
        let chip = hex(CardLook.chip, over: P.paper)
        reads(CardLook.red, on: chip, "a holiday's name")
        reads(CardLook.ink1, on: chip, "a count")
        reads(CardLook.ink2, on: chip, "where handwriting comes from")
        reads(CardLook.ink1, on: hex(CardLook.red.opacity(0.15), over: P.paper), "now")
        reads(.white, on: hex(CardLook.red), "「いまここ」")
        reads(.white, on: hex(CardLook.accent), "the main button")
    }

    /// The quiet button: the system's bordered ground is its tint at 15 to 18 %.
    func testAQuietButtonsWords() {
        let tint = rgb(CardLook.buttonTint).a
        for share in [0.15, 0.18] {
            reads(CardLook.accent, on: hex(CardLook.accent.opacity(tint * share), over: P.paper), "a bordered button, \(share)")
        }
    }

    /// An event's row, coming or over: over, its ground is the bare face and its band is paler; its words keep their colour.
    func testAnEventsRowComingOrOver() {
        for past in [false, true] {
            for event in ["#ff2968", "#ff9500", "#ffcc00", "#63da38", "#1badf8", "#cc73e1", "#a2845e", "#8e8e93", "#2563eb", "#050505"] {
                let ground = hex(Color(uiColor: PaperPalette.color(hex: event)).opacity(CardLook.rowShare(past: past)), over: P.slabFace)
                if past { XCTAssertEqual(ground, P.slabFace) }
                for color in [CardLook.ink1, CardLook.ink2, CardLook.accent] { reads(color, on: ground, "\(event) past \(past)") }
            }
        }
        XCTAssertLessThan(CardLook.bandStrength(past: true), CardLook.bandStrength(past: false))
        XCTAssertLessThan(CardLook.rowShare(past: true), CardLook.rowShare(past: false))
    }

    /// No card sets its words back with an opacity over the whole row.
    func testNoRowFadesItsWords() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let code = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/Card/DayCardView.swift"), encoding: .utf8)
        XCTAssertFalse(code.contains(".opacity(event.isPast"))
    }
}
