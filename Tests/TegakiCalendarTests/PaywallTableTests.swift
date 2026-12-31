import Access
import DayKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9: the purchase sheet's table of what is free and what the subscription adds (`PaywallTable`).
/// - The rows say what the app does: a row is free exactly when none of its operations stops while read only, and every
///   operation the app gates or allows for its sake is told in one row.
/// - No mark is a colour alone, and VoiceOver hears a sentence.
/// - In the ten languages it fits an iPhone of 375 pt with nothing cut, and low enough for the buy button; at the accessibility text
///   sizes, and where the table's words get too little room, the list stands there instead, and it fits too; between the default
///   size and those the lower of the two.
@MainActor
final class PaywallTableTests: XCTestCase {
    private typealias Row = PaywallTable.Row

    func testTheRowsSayWhatTheAppDoes() {
        XCTAssertEqual(Row.allCases.map { $0.title() }, ["予定と手書きを見る", "手書きを書き出す", "iCloud で同期（無料は受信だけ）", "書く・消す", "予定を作る・直す・消す", "写真・PDF・文字の札を貼る"])
        XCTAssertEqual(Row.allCases.map(\.isFree), [true, true, true, false, false, false])
        for row in Row.allCases {
            XCTAssertFalse(row.actions.isEmpty, "\(row)")
            XCTAssertEqual(Set(row.actions.map(\.isGated)).count, 1, "\(row): one answer for all of it, else its mark is not true")
        }
        // What is said free is allowed in every read-only state, what is said paid in none.
        for reason in [ReadOnlyReason.notSubscribed, .expired, .billingRetry, .revoked, .unknown] {
            for row in Row.allCases {
                for action in row.actions {
                    XCTAssertEqual(CalendarRootScreen.isAllowed(action, access: .readOnly(reason)), row.isFree, "\(row) \(action) \(reason)")
                }
            }
        }
    }

    func testARowIsHeardAsASentence() {
        XCTAssertEqual(Row.allCases.map { $0.spoken() }, [
            "予定と手書きを見る。無料でも購読でも使えます",
            "手書きを書き出す。無料でも購読でも使えます",
            "iCloud で同期（無料は受信だけ）。無料でも購読でも使えます",
            "書く・消す。無料では使えません。購読で使えます",
            "予定を作る・直す・消す。無料では使えません。購読で使えます",
            "写真・PDF・文字の札を貼る。無料では使えません。購読で使えます",
        ])
        for language in UILanguage.allCases {
            for row in Row.allCases {
                let spoken = row.spoken(in: language)
                XCTAssertTrue(spoken.hasPrefix(row.title(in: language)), "\(language): \(spoken)")
                XCTAssertFalse(spoken.contains("%"), "\(language): \(spoken)")
                XCTAssertGreaterThan(spoken.count, row.title(in: language).count + 4, "\(language): it says who can use it")
            }
        }
    }

    func testTheMarksAreShapes() {
        for language in UILanguage.allCases {
            XCTAssertNotEqual(PaywallTable.mark(true, in: language), PaywallTable.mark(false, in: language), "\(language)")
            for included in [true, false] {
                XCTAssertNotNil(UIImage(systemName: PaywallTable.mark(included, in: language)), "\(language)")
            }
        }
        XCTAssertEqual(PaywallTable.mark(true, in: .ja), "circle", "○")
        XCTAssertEqual(PaywallTable.mark(true, in: .de), "checkmark")
    }

    // MARK: - The widths

    /// The sheet's column on an iPhone of `screen` points (20 pt at each side).
    private func column(_ screen: CGFloat) -> CGFloat { screen - 40 }

    /// The size SwiftUI gives the table offered `width` (and room enough below).
    private func size(_ form: PaywallTable.Form, _ language: UILanguage, width: CGFloat, text: DynamicTypeSize = .large, note: String? = nil) -> CGSize {
        UIHostingController(rootView: PaywallTable(note: note, form: form, language: language).dynamicTypeSize(text)).sizeThatFits(in: CGSize(width: width, height: 5_000))
    }

    /// At the default text size the table, as long as two of its rows at the most take two lines. In French three or
    /// four would up to 402 pt, in Italian three on 375 pt: there the list stands, as it does on 320 pt in the long languages.
    func testTheTableStandsOnEveryPhoneOf375() {
        for language in UILanguage.allCases {
            for screen in [375, 393, 402, 440] as [CGFloat] {
                let shown = size(.fitting, language, width: column(screen))
                let list = (language == .fr && screen < 440) || (language == .it && screen == 375)
                XCTAssertEqual(shown, size(list ? .list : .table, language, width: column(screen)), "\(language) \(screen): \(list ? "the list" : "the table")")
                XCTAssertLessThanOrEqual(shown.width, column(screen) + 0.5, "\(language) \(screen)") // 0.5: rounded up to the pixel
            }
        }
        XCTAssertEqual(size(.fitting, .ja, width: column(320)), size(.table, .ja, width: column(320)), "ja: the table on 320 pt too")
    }

    /// 320 pt (an iPhone SE with the display zoomed, a narrow Split View): never the higher of the two.
    func testTheLowerOfTheTwoStandsOn320() {
        for language in UILanguage.allCases {
            let shown = size(.fitting, language, width: column(320)).height
            XCTAssertLessThanOrEqual(shown, size(.table, language, width: column(320)).height, "\(language)")
            // 170 while the table had five rows; the sixth (iCloud) is one line, and two lines in Spanish, Italian and Portuguese; in
            // French four rows take two. An iPad, with two pixels to the point, rounds each row up further than an iPhone: 176 against
            // 172.7 in Japanese.
            XCTAssertLessThanOrEqual(shown, language == .fr ? 257 : [.es, .it, .ptBR].contains(language) ? 197 : 177, "\(language)")
        }
    }

    /// Above the default text size, up to the accessibility sizes, the lower of the two stands on every iPhone and in an iPad's form
    /// sheet: a table of rows of three and four lines had pushed the buy button off the first screen.
    func testTheLowerOfTheTwoStandsAboveTheDefaultSize() {
        for language in UILanguage.allCases {
            for text in [DynamicTypeSize.xLarge, .xxLarge, .xxxLarge] {
                for width in [column(320), column(375), column(402), 500] {
                    for note in [nil, L.text("paywall.table.note.trial", in: language)] {
                        let table = size(.table, language, width: width, text: text, note: note).height, list = size(.list, language, width: width, text: text, note: note).height
                        XCTAssertEqual(size(.fitting, language, width: width, text: text, note: note).height, min(table, list), accuracy: 0.6, "\(language) \(text) \(width): table \(table), list \(list)")
                    }
                }
            }
        }
    }

    func testTheRuleForTheTwo() {
        for text in DynamicTypeSize.allCases where !text.isAccessibilitySize {
            let above = text > .large
            XCTAssertEqual(text.isAboveDefault, above, "\(text)")
            XCTAssertTrue(PaywallTable.tableStands(table: 150, list: 170, hasRoom: true, text: text), "\(text)")
            XCTAssertEqual(PaywallTable.tableStands(table: 194, list: 171, hasRoom: true, text: text), !above, "\(text): two rows of two lines")
            XCTAssertFalse(PaywallTable.tableStands(table: 214, list: 171, hasRoom: true, text: text), "\(text): three")
            XCTAssertEqual(PaywallTable.tableStands(table: 150, list: 170, hasRoom: false, text: text), above, "\(text): too little room for the words")
        }
        // The list stands at every accessibility size; at the first one it is as close as at the sizes before it.
        for text in DynamicTypeSize.allCases where text.isAccessibilitySize { XCTAssertEqual(text.isAboveDefault, text == .accessibility1, "\(text)") }
    }

    /// Whatever stands there, no row is wider than offered.
    func testNothingIsWiderThanOffered() {
        for language in UILanguage.allCases {
            for text in [DynamicTypeSize.xSmall, .large, .xxxLarge, .accessibility1, .accessibility5] {
                for width in [column(320), column(375), column(402), 540] {
                    XCTAssertLessThanOrEqual(size(.fitting, language, width: width, text: text).width, width + 0.5, "\(language) \(text) \(width)")
                }
            }
        }
    }

    func testTheListStandsAtTheAccessibilitySizes() {
        for language in UILanguage.allCases {
            for text in [DynamicTypeSize.accessibility1, .accessibility3, .accessibility5] {
                for width in [column(375), 540] {
                    XCTAssertEqual(size(.fitting, language, width: width, text: text), size(.list, language, width: width, text: text), "\(language) \(text) \(width)")
                }
            }
        }
    }

    /// The buy button must not go down for the table: with the title in the bar and the column's spacing of 10 it stands on the
    /// first screen of an iPhone of 375 × 667 in the longest languages, as in 1.8, as long as the table is this low.
    func testTheTableIsLowEnough() {
        XCTAssertLessThanOrEqual(size(.table, .ja, width: column(375)).height, 157, "ja: one line a row")
        for language in UILanguage.allCases {
            XCTAssertLessThanOrEqual(size(.fitting, language, width: column(375)).height, 157 + 2 * 20, "\(language): two rows of two lines at the most")
        }
    }

    /// The line about the trial stands beside the headings, one line high, on an iPhone of 375 pt in the ten languages.
    func testTheNoteCostsNoHeight() {
        for language in UILanguage.allCases {
            let note = L.text("paywall.table.note.trial", in: language)
            XCTAssertLessThanOrEqual(size(.table, language, width: column(375), note: note).height, size(.table, language, width: column(375)).height + 4, "\(language)")
            // The list, at the largest of the ordinary texts: beside its first heading too, or one line under it. At the largest text
            // of all there is no room beside the heading: the list grows, so it has the line.
            let large = size(.list, language, width: column(375), text: .xxxLarge, note: note).height - size(.list, language, width: column(375), text: .xxxLarge).height
            XCTAssertLessThanOrEqual(large, [.ja, .ko, .zhHans, .zhHant].contains(language) ? 4 : 30, "\(language)")
            XCTAssertGreaterThan(size(.list, language, width: column(320), text: .accessibility5, note: note).height,
                                 size(.list, language, width: column(320), text: .accessibility5).height + 10, "\(language): the list has it too")
        }
    }
}
