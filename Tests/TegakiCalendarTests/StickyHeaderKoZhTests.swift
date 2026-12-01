import Layout
import XCTest
@testable import TegakiCalendar

/// 1.5 (docs/R1_5_CONTRACT.md §5.5 (the S row `StickyHeaderKoZhTests`), §1.5, §7.2 1, 0i-30): the joined months' label in Korean
/// and Chinese never shows the number alone — 「10」 beside the Sunday 「일」「日」 read 「10일」「10日」, the 10th — so its
/// number form is the short name, the title's month (「10월」「10月」); where that does not fit there is no label. Every other
/// language keeps 1.4.3's answers (the frozen StickyHeaderMonthYearTests holds ja, en and de).
@MainActor
final class StickyHeaderKoZhTests: XCTestCase {
    private let signs: [UILanguage: String] = [.ko: "월", .zhHans: "月", .zhHant: "月"]

    func testKoreanAndChineseKeepTheMonthSign() {
        XCTAssertEqual(StickyHeaderView.monthLabelText(month: 10, form: .number, language: .ko), "10월")
        XCTAssertEqual(StickyHeaderView.monthLabelText(month: 10, form: .number, language: .zhHans), "10月")
        XCTAssertEqual(StickyHeaderView.monthLabelText(month: 10, form: .number, language: .zhHant), "10月")
        for (language, sign) in signs {
            XCTAssertTrue(StickyHeaderView.numberKeepsMonthSign(language))
            for month in 1...12 {
                for form in StickyHeaderView.MonthLabelForm.allCases {
                    let text = StickyHeaderView.monthLabelText(month: month, form: form, language: language)
                    XCTAssertNotEqual(text, String(month), "\(language.rawValue) \(month) \(form): never the number alone")
                    XCTAssertTrue(text.contains(sign), "\(language.rawValue) \(month) \(form): \(text)")
                }
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: month, form: .number, language: language), DateText.monthName(month, .short, language),
                               "the title's month, no new string")
            }
        }
    }

    /// The other languages: the number alone and the names of 1.4.3.
    func testTheOtherLanguagesStay() {
        for language in UILanguage.allCases where signs[language] == nil {
            XCTAssertFalse(StickyHeaderView.numberKeepsMonthSign(language), language.rawValue)
            for month in 1...12 {
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: month, form: .number, language: language), String(month), language.rawValue)
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: month, form: .full, language: language), DateText.monthName(month, .full, language))
                XCTAssertEqual(StickyHeaderView.monthLabelText(month: month, form: .short, language: language), DateText.monthName(month, .short, language))
            }
        }
    }

    /// In Korean and Chinese a column too narrow for 「10월」 shows no label (never the digits alone), and one wide enough shows it.
    func testANarrowColumnShowsNoLabel() {
        for language in signs.keys {
            let weekday = StickyHeaderView.monthWeekdayPoints(PaperWords.monthHeaderWeekdays(language, weekStart: .monday))
            XCTAssertNil(StickyHeaderView.monthLabelForm(columnPoints: weekday + 4, weekdayPoints: weekday, language: language), language.rawValue)
            XCTAssertNotNil(StickyHeaderView.monthLabelForm(columnPoints: 400, weekdayPoints: weekday, language: language), language.rawValue)
            var last: StickyHeaderView.MonthLabelForm?
            for tenth in stride(from: 5, through: 2_600, by: 5) {
                let found = StickyHeaderView.monthLabelForm(columnPoints: CGFloat(tenth) / 10, weekdayPoints: weekday, language: language)
                if let found {
                    XCTAssertTrue(StickyHeaderView.monthLabelText(month: 12, form: found, language: language).contains(signs[language]!))
                }
                if last != nil { XCTAssertNotNil(found, "\(language.rawValue) at \(CGFloat(tenth) / 10) pt: never gone again") }
                last = found ?? last
            }
        }
    }
}
