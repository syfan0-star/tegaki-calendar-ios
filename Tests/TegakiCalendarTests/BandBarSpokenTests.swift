import Layout
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.1 row 5, §3.7, §3.15, §5.2 row 9, RF-26; role P): once the bar's tap opens the event's card, the
/// bar's VoiceOver activation stays the edit (`onBarSpokenOpen`) and a named action 「この予定の中身」 opens the card
/// (`onBarSpokenContent`). Without them (the default) the bar is 1.7's. The bar's view gains one modifier on a new line after its
/// spoken name; the frozen read words of `barView` and the band's one `onBarTap(` and one `.contextMenu {` stay.
@MainActor
final class BandBarSpokenTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent()

    private func bandSource() throws -> String {
        let source = try String(contentsOf: Self.repository.appendingPathComponent("Sources/TegakiCalendar/Views/AllDayBandView.swift"),
                                encoding: .utf8)
        return source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
    }

    func testTheDefaultAddsNothing() {
        let band = AllDayBandLayout(kind: .week, days: [], tones: [], paperWidth: 1_400, gutter: 64, columnMinX: [], columnWidth: 190,
                                    laneCount: 0, bars: [], todayColumn: nil)
        let view = AllDayBandView(band: band, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 700), pageHeight: 400,
                                  onBarTap: { _ in }, onColumnTap: { _ in })
        XCTAssertNil(view.onBarSpokenOpen, "1.7's bar: the button's own activation")
        XCTAssertNil(view.onBarSpokenContent)
    }

    func testTheSpokenModifierFollowsTheSpokenNameAndTheReadWordsStay() throws {
        let flat = try bandSource()
        let barView = try XCTUnwrap(flat.components(separatedBy: "private func barView(").dropFirst().first?
            .components(separatedBy: "// MARK: - Helpers").first)
        let read = ".buttonStyle(.plain) .modifier(BandBarMenu(eventId: bar.eventId, items: barMenu, title: menuTitle, onChoose: onBarMenu)) "
            + ".accessibilityLabel(Self.barLabel(bar))"
        XCTAssertEqual(barView.components(separatedBy: read + " .modifier(BandBarSpoken(eventId: bar.eventId, open: onBarSpokenOpen, "
                                          + "content: onBarSpokenContent))").count - 1, 1, "one new line after the spoken name")
        XCTAssertEqual(barView.components(separatedBy: "return Button { onBarTap(bar.eventId) } label: {").count - 1, 1)
        XCTAssertEqual(flat.components(separatedBy: "onBarTap(").count - 1, 1, "the band's one onBarTap(")
        XCTAssertEqual(flat.components(separatedBy: ".contextMenu {").count - 1, 1)
    }
}
