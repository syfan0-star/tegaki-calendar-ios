import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `ToastActionTests`), §2.1, §3.11, §3.14; MS4): the toast's button 「取り消す」.
/// - Today's numbers stay (3 s, 6 s for an error, three lines; `ToastMessage(text:)` and `ToastMessage(text:isError:)` as they
///   were), and a toast with a button stays 10 s (MS4: not 3).
/// - A toast without a button has none (`action` nil) and is one element for VoiceOver, as before; with one, the button is an
///   element of its own.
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
}
