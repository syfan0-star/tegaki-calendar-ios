import Access
import DayKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: the read-only notice under the header (`NoticeRow`) and the read-only toasts, on the narrowest windows (320 pt: a narrow
/// Split View, an iPhone SE with the display zoomed; 375 pt) at the default text size, in the ten languages: no word is cut, and the
/// button of the free trial takes one line.
@MainActor
final class NoticeRowTests: XCTestCase {
    private func height(_ view: some View, _ width: CGFloat) -> CGFloat {
        UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: 5_000)).height
    }

    private func trial(_ key: String, _ language: UILanguage) -> String {
        KitStrings.fill(L.text(key + ".other", in: language), [String(ProductIDs.trialDays)])
    }

    func testNothingIsCutInTheRow() {
        for language in UILanguage.allCases {
            func text(_ key: String) -> String { L.text(key, in: language) }
            let rows = [(text("notice.readOnly.free"), text("notice.readOnly.trial")), (text("notice.readOnly.free"), text("notice.readOnly.button")),
                        (text("notice.readOnly.unchecked"), text("paywall.reload")), (PlanText.statusTitle(.readOnly(.billingRetry), language: language), text("notice.readOnly.details"))]
            for width in [320, 375] as [CGFloat] {
                for (words, button) in rows {
                    let row = height(NoticeRow(text: words, buttonTitle: button, lines: 4, action: {}), width)
                    XCTAssertEqual(row, height(NoticeRow(text: words, buttonTitle: button, lines: nil, action: {}), width), accuracy: 0.6, "\(language) \(width): \(words) [\(button)]")
                }
            }
        }
    }

    /// Measured in the row: a button of up to 139 pt stays on one line beside its words on 375 pt, one of up to 122 on 320 too; from 158 on
    /// they broke into two on 375, which takes 14 pt from the month. So the long languages say "free" and not how many days: those are in
    /// the toast and on the sheet the button opens. Japanese and English say both, in two lines on 320 pt.
    func testTheTrialButtonIsOneLine() {
        for language in UILanguage.allCases {
            let button = L.text("notice.readOnly.trial", in: language)
            let width = UIHostingController(rootView: Button(button) {}.buttonStyle(.bordered).controlSize(.small)).sizeThatFits(in: CGSize(width: 1_000, height: 500)).width
            XCTAssertLessThanOrEqual(width, [.ja, .en].contains(language) ? 139.5 : 122, "\(language): \(button)")
            // The days are written out in the text (no placeholder, which every language would need): another trial, another text.
            XCTAssertEqual(button.filter(\.isNumber), [.de, .fr, .es, .it, .ptBR].contains(language) ? "" : String(ProductIDs.trialDays), "\(language): \(button)")
        }
    }

    func testNothingIsCutInTheToasts() {
        for language in UILanguage.allCases {
            // The last one is an error (`CalendarRootScreen.checkAgain`): its icon takes room from the words.
            for (words, isError) in [(trial("toast.readOnly.trial", language), false), (L.text("toast.readOnly.kept", in: language), false), (L.text("toast.readOnly", in: language), false),
                                     (L.text("notice.readOnly.unchecked", in: language), false), (L.text("store.offline", in: language), true)] {
                for width in [320, 344, 375, 402] as [CGFloat] {
                    let toast = height(ToastView(message: ToastMessage(text: words, isError: isError)), width)
                    XCTAssertEqual(toast, height(ToastView(message: ToastMessage(text: words, isError: isError, lineLimit: 20)), width), accuracy: 0.6, "\(language) \(width): \(words)")
                }
            }
        }
    }

    /// The row's ground ends beside the closed Duo's clock, as the headings' does (`StripGround`; drawn: `ReliefHeadingTests`), and the screen draws
    /// the notice with this view alone. Held by the text: `background(color)` runs on under the clock, and looks the same everywhere else.
    func testTheRowsGroundIsAStripsGround() throws {
        let views = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/TegakiCalendar/Views")
        func code(_ file: String) throws -> String {
            let text = try String(contentsOf: views.appendingPathComponent(file), encoding: .utf8)
            return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        }
        let row = try code("NoticeRow.swift"), screen = try code("CalendarRootScreen.swift")
        XCTAssertTrue(row.contains(".background { StripGround(color: Color(uiColor: .secondarySystemBackground)) }"))
        XCTAssertEqual(row.components(separatedBy: ".background").count - 1, 1, "no other ground")
        XCTAssertTrue(screen.contains("-> some View { NoticeRow(text: text, buttonTitle: buttonTitle, lines: lines, action: action) }"))
    }
}
