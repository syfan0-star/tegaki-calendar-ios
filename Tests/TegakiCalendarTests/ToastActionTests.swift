import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `ToastActionTests`), §2.1, §3.11, §3.14; MS4): the toast's button 「取り消す」.
/// - Today's numbers stay (3 s, 6 s for an error, three lines; `ToastMessage(text:)` and `ToastMessage(text:isError:)` as they
///   were), and a toast with a button stays 10 s (MS4: not 3).
/// - A toast without a button has none (`action` nil) and is one element for VoiceOver, as before; with one, the button is an
///   element of its own.
/// - §7.1's widths (the lead's decision 1 of 12/2): in de, fr and the doubled pseudo language the menu 「開く」「複製」「削除」,
///   「ここに予定を作る」 and the toast's 「取り消す」 fit an iPad's Slide Over window and an iPhone in portrait, nothing cut.
@MainActor
final class ToastActionTests: XCTestCase {
    func testTheNumbers() {
        XCTAssertEqual(ToastView.duration, 3)
        XCTAssertEqual(ToastView.errorDuration, 6)
        XCTAssertEqual(ToastView.lineLimit, 3)
        XCTAssertEqual(ToastView.actionDuration, 10, "MS4: 「取り消す」 stays 10 s")
    }

    func testAToastWithoutAButtonIsAsBefore() {
        let plain = ToastMessage(text: "x")
        XCTAssertNil(plain.action)
        XCTAssertEqual(plain.lineLimit, 3)
        XCTAssertFalse(plain.isError)
        let error = ToastMessage(text: "x", isError: true)
        XCTAssertNil(error.action)
        XCTAssertEqual(error.lineLimit, 3)
        XCTAssertTrue(ToastView.isOneElement(plain), "one element, as before")
        XCTAssertTrue(ToastView.isOneElement(error))
        XCTAssertEqual(ToastView.shownDuration(plain), ToastView.duration)
        XCTAssertEqual(ToastView.shownDuration(error), ToastView.errorDuration)
    }

    func testAToastWithAButton() {
        let undo = ToastAction(title: "Undo")
        let message = ToastMessage(text: "Moved", action: undo)
        XCTAssertEqual(message.action, undo)
        XCTAssertFalse(ToastView.isOneElement(message), "the button is an element of its own")
        XCTAssertEqual(ToastView.shownDuration(message), ToastView.actionDuration)
        XCTAssertEqual(ToastView.shownDuration(ToastMessage(text: "Changed elsewhere", isError: true, action: undo)), ToastView.actionDuration,
                       "with a button, 10 s whatever it says")
        XCTAssertNotEqual(ToastAction(title: "Undo"), ToastAction(title: "Undo"), "two buttons of one title are two")
        XCTAssertNotEqual(message, ToastMessage(text: "Moved"), "a new toast replaces the old one")
    }

    /// The toast keeps its look without a button: the 1.4.4 body is the branch without one (the screen's toasts and every
    /// photo with a toast are drawn as before).
    func testTheBodyWithoutAButtonIsTodays() throws {
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: repository.appendingPathComponent("Sources/TegakiCalendar/Views/ToastView.swift"), encoding: .utf8)
        let flat = source.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.joined(separator: " ")
        let plain = try XCTUnwrap(flat.components(separatedBy: "if Self.isOneElement(message) {").dropFirst().first?
            .components(separatedBy: "} else { withAction }").first)
        XCTAssertEqual(plain, " HStack(spacing: 8) { if message.isError { Image(systemName: \"exclamationmark.triangle.fill\") .foregroundStyle(Color.red) } "
            + "Text(message.text) .font(.subheadline) .foregroundStyle(.primary) .lineLimit(message.lineLimit) .multilineTextAlignment(.leading) } "
            + ".padding(.horizontal, 16) .padding(.vertical, 10) .background(.regularMaterial, in: Capsule()) .overlay( Capsule() "
            + ".strokeBorder(message.isError ? Color.red.opacity(0.45) : Color.primary.opacity(0.08)) ) .shadow(color: .black.opacity(0.12), radius: 8, y: 2) "
            + ".padding(.horizontal, 16) .accessibilityElement(children: .combine) .accessibilityAddTraits(.isStaticText) ")
    }

    // MARK: - The widths of section 7.1 (the lead's decision 1 of 12/2)

    /// The languages whose words are the widest: de, fr and the pseudo language of the l10n photos (`-NSDoubleLocalizedStrings
    /// YES` with en: every text of the bundle twice, joined by a space).
    private static let wideLanguages: [(name: String, text: (String) -> String)] = [
        ("de", { L.text($0, in: .de) }),
        ("fr", { L.text($0, in: .fr) }),
        ("pseudo", { key in
            let en = L.text(key, in: .en)
            return en + " " + en
        }),
    ]

    /// ja, whose menu and button keep 1.5's look at every width tested.
    private static let japanese: (name: String, text: (String) -> String) = ("ja", { L.text($0, in: .ja) })

    /// The widths offered (pt): an iPad's Slide Over window (304) and the same inside the overlay's margins (288,
    /// `EventDragOverlay.fittingWidth`), an iPhone in portrait inside them (375 − 2 × 8 = 359).
    private static let narrowWidths: [CGFloat] = [304, 288, 359]

    private static func words(_ text: (String) -> String) -> EventDragWords {
        EventDragWords(open: text("event.menu.open"), duplicate: text("event.menu.duplicate"), delete: text("event.delete"),
                       cancel: text("event.cancel"), deleteConfirm: text("event.deleteConfirm"), createHere: text("event.createHere"),
                       recurringTitle: text("recurrence.title"), recurringMessage: text("event.drag.recurring"),
                       thisEvent: text("recurrence.thisEvent"))
    }

    /// The size SwiftUI gives `view` offered `width` (and room enough below).
    private func size<V: View>(_ view: V, width: CGFloat) -> CGSize {
        UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 2_000))
    }

    func testTheOverlayOffersTheWidthInsideItsMargins() {
        XCTAssertEqual(EventDragOverlay.fittingWidth(in: CGRect(x: 0, y: 0, width: 375, height: 600)), 359)
        XCTAssertEqual(EventDragOverlay.fittingWidth(in: CGRect(x: 0, y: 0, width: 304, height: 600)), 288)
        XCTAssertEqual(EventDragOverlay.fittingWidth(in: .zero), 0)
    }

    /// The menu 「開く」「複製」「削除」 (`EventMenuBar`): at each width the first arrangement whose own size fits is shown, at
    /// that size (no word squeezed or cut, never wider than offered), and the words are shown (across or one under another,
    /// not the symbols alone). In ja the bar stays across at every width (1.5's look and photos).
    func testTheEventMenuFitsNarrowWidths() {
        let all: [EventMenuItem] = [.open, .duplicate, .delete]
        for (name, text) in Self.wideLanguages + [Self.japanese] {
            let menu = EventMenuBar(items: all, words: Self.words(text), onChoose: { _ in })
            let own = EventMenuBar.Arrangement.allCases.map { (arrangement: $0, size: size(menu.arranged($0), width: 10_000)) }
            for width in Self.narrowWidths {
                let shown = size(menu, width: width)
                let label = "\(name) at \(width) pt (across \(own[0].size.width), stacked \(own[1].size.width))"
                XCTAssertLessThanOrEqual(shown.width, width + 0.5, "\(label): never wider than offered")
                let expected = own.first { $0.size.width <= width } ?? own[own.count - 1]
                XCTAssertEqual(shown.width, expected.size.width, accuracy: 0.5, "\(label): \(expected.arrangement) at its own size")
                XCTAssertEqual(shown.height, expected.size.height, accuracy: 0.5, "\(label): \(expected.arrangement) at its own size")
                XCTAssertNotEqual(expected.arrangement, .symbols, "\(label): the words are shown")
                if name == "ja" {
                    XCTAssertEqual(expected.arrangement, .across, "\(label): ja keeps the bar across")
                }
            }
        }
        // The test does reach the other arrangement: the pseudo language's bar across is wider than an iPhone in portrait (de's
        // and fr's, about 320 pt today, are wider than Slide Over; not asserted, as their translations may change at D2).
        let pseudo = EventMenuBar(items: all, words: Self.words(Self.wideLanguages[2].text), onChoose: { _ in })
        XCTAssertGreaterThan(size(pseudo.arranged(.across), width: 10_000).width, 359, "pseudo: across is wider than an iPhone")
        XCTAssertLessThanOrEqual(size(pseudo, width: 359).width, 359)
    }

    /// 「ここに予定を作る」 (`EventCreateHereButton`): on one line, at its own size, where that fits; else its words wrap (taller,
    /// never wider than offered, no line limit, so nothing is cut). The pseudo language's one line is wider than Slide Over.
    func testCreateHereFitsNarrowWidths() {
        for (name, text) in Self.wideLanguages + [Self.japanese] {
            let button = EventCreateHereButton(title: text("event.createHere"), onPress: {})
            let oneLine = size(button.arranged(oneLine: true), width: 10_000)
            for width in Self.narrowWidths {
                let shown = size(button, width: width)
                let label = "\(name) at \(width) pt (one line \(oneLine.width))"
                XCTAssertLessThanOrEqual(shown.width, width + 0.5, "\(label): never wider than offered")
                if oneLine.width <= width {
                    XCTAssertEqual(shown.width, oneLine.width, accuracy: 0.5, "\(label): one line")
                    XCTAssertEqual(shown.height, oneLine.height, accuracy: 0.5, "\(label): one line")
                } else {
                    XCTAssertGreaterThan(shown.height, oneLine.height, "\(label): its words wrap")
                }
            }
        }
        let pseudo = EventCreateHereButton(title: Self.wideLanguages[2].text("event.createHere"), onPress: {})
        XCTAssertGreaterThan(size(pseudo.arranged(oneLine: true), width: 10_000).width, 288, "pseudo: one line is wider than Slide Over")
    }

    /// The toast with 「取り消す」 (the moved, resized and duplicated toasts): never wider than offered (the button keeps its one
    /// line, `fixedSize`), and its text not cut — as tall as the same toast with no line limit to speak of.
    func testTheToastsUndoButtonFitsNarrowWidths() {
        for (name, text) in Self.wideLanguages {
            let undo = ToastAction(title: text("toast.event.undo"))
            for key in ["toast.event.moved", "toast.event.resized", "toast.event.duplicated"] {
                let message = ToastMessage(text: text(key), action: undo)
                var unlimited = message
                unlimited.lineLimit = 20
                for width in [CGFloat(304), 359] {
                    let label = "\(name) \(key) at \(width) pt"
                    let shown = size(ToastView(message: message), width: width)
                    XCTAssertLessThanOrEqual(shown.width, width + 0.5, "\(label): never wider than offered")
                    XCTAssertEqual(shown.height, size(ToastView(message: unlimited), width: width).height, accuracy: 0.5,
                                   "\(label): the text is not cut")
                }
            }
        }
    }
}
