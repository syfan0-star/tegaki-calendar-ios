import XCTest
@testable import InkModel

/// 1.8 (docs/R1_8_CONTRACT.md §3.11, §5.4, 0r-82; role X): `StrokeBudget.pageLabel` of the four new pages of `CardPageKey`
/// (the week's and the day's all-day band, the day card's and an event card's margin), and that the four pages of 1.7 and
/// the ids nobody reads keep their answers. The words go into 設定 › 情報 (the page with the most lines) and into the
/// question before an import of a very large page, where they are joined with "、" or ", " inside brackets.
final class PageLabelTests: XCTestCase {
    private let event = "ec-0123456789abcdef0123456789abcdef"
    private var others: [UILanguage] { UILanguage.allCases.filter { $0 != .ja } }

    // MARK: The new words, ja and en (the contract's words)

    func testTheFourNewPagesInJapanese() {
        XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-10-05"), "週の終日の欄（2026年10月5日〜10月11日）", "a Monday week")
        XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-11-01"), "週の終日の欄（2026年11月1日〜11月7日）", "a Sunday week: the form is read from the date")
        XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-12-28"), "週の終日の欄（2026年12月28日〜2027年1月3日）", "across the year end")
        XCTAssertEqual(StrokeBudget.pageLabel("da-2026-10-07"), "日の終日の欄（2026年10月7日）", "no weekday")
        XCTAssertEqual(StrokeBudget.pageLabel("da-2026-11-03"), "日の終日の欄（2026年11月3日）", "no holiday name")
        XCTAssertEqual(StrokeBudget.pageLabel("dc-2026-10-07"), "日のカードの余白（2026年10月7日）")
        XCTAssertEqual(StrokeBudget.pageLabel(event), "予定のカードの余白", "an ec- id has no date")
        XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-10-05", language: .ja), StrokeBudget.pageLabel("wa-2026-10-05"), "ja is the form without a language")
    }

    func testTheFourNewPagesInEnglish() {
        let oct5 = DayKey(year: 2026, month: 10, day: 5), oct7 = DayKey(year: 2026, month: 10, day: 7)
        XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-10-05", language: .en),
                       "All-day area of the week page (" + DateText.weekTitle(first: oct5, .en, compact: false) + ")")
        XCTAssertEqual(StrokeBudget.pageLabel("da-2026-10-07", language: .en), "All-day area of the day page (" + DateText.plainDay(oct7, .en) + ")")
        XCTAssertEqual(StrokeBudget.pageLabel("dc-2026-10-07", language: .en), "Margin of the day card (" + DateText.plainDay(oct7, .en) + ")")
        XCTAssertEqual(StrokeBudget.pageLabel(event, language: .en), "Margin of an event card")
    }

    // MARK: Every language

    func testEveryLanguageHasItsOwnWordsWithTheDates() {
        let oct5 = DayKey(year: 2026, month: 10, day: 5), nov1 = DayKey(year: 2026, month: 11, day: 1), oct7 = DayKey(year: 2026, month: 10, day: 7)
        for language in UILanguage.allCases {
            let monday = DateText.weekTitle(first: oct5, language, compact: false), sunday = DateText.weekTitle(first: nov1, language, compact: false)
            let day = DateText.plainDay(oct7, language)
            XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-10-05", language: language), KitStrings.format("kit.budget.page.weekBand", language, [monday]), language.rawValue)
            XCTAssertEqual(StrokeBudget.pageLabel("wa-2026-11-01", language: language), KitStrings.format("kit.budget.page.weekBand", language, [sunday]), language.rawValue)
            XCTAssertEqual(StrokeBudget.pageLabel("da-2026-10-07", language: language), KitStrings.format("kit.budget.page.dayBand", language, [day]), language.rawValue)
            XCTAssertEqual(StrokeBudget.pageLabel("dc-2026-10-07", language: language), KitStrings.format("kit.budget.page.dayCard", language, [day]), language.rawValue)
            XCTAssertEqual(StrokeBudget.pageLabel(event, language: language), KitStrings.text("kit.budget.page.eventCard", language), language.rawValue)

            // Eight pages of one week and day read as eight different pages.
            let labels = ["y-2026", "m1-2026-10", "w-2026-10-05", "d-2026-10-07", "wa-2026-10-05", "da-2026-10-07", "dc-2026-10-07", event]
                .map { StrokeBudget.pageLabel($0, language: language) }
            XCTAssertEqual(Set(labels).count, labels.count, "\(language.rawValue): \(labels)")
            // The import's question joins the names with "、" or ", ": the words around the date hold neither.
            for key in ["weekBand", "dayBand", "dayCard", "eventCard"] {
                let words = KitStrings.text("kit.budget.page." + key, language)
                XCTAssertFalse(words.contains(",") || words.contains("、") || words.contains("，"), "\(language.rawValue): \(words)")
            }
        }
        for language in others {
            for key in ["weekBand", "dayBand", "dayCard", "eventCard"] {
                XCTAssertNotNil(KitStrings.value("kit.budget.page." + key, language), "\(language.rawValue): \(key) is translated, not a fallback")
            }
        }
    }

    // MARK: What stays

    func testThePagesOfOneSevenKeepTheirWords() {
        XCTAssertEqual(StrokeBudget.pageLabel("y-2026"), "年のページ（2026年）")
        XCTAssertEqual(StrokeBudget.pageLabel("m1-2026-10"), "月のページ（2026年10月）")
        XCTAssertEqual(StrokeBudget.pageLabel("w-2026-10-05"), "週のページ（2026年10月5日〜10月11日）")
        XCTAssertEqual(StrokeBudget.pageLabel("w-2026-11-01"), "週のページ（2026年11月1日〜11月7日）")
        XCTAssertEqual(StrokeBudget.pageLabel("d-2026-10-07"), "日のページ（2026年10月7日）")
        for language in UILanguage.allCases {
            XCTAssertEqual(StrokeBudget.pageLabel("d-2026-10-07", language: language),
                           KitStrings.format("kit.budget.page.day", language, [DateText.plainDay(DayKey(year: 2026, month: 10, day: 7), language)]), language.rawValue)
        }
    }

    func testAnIdOfNoFormStaysAsItIs() {
        let ids = ["wb-2026-10-05", "db-2026-10-07",        // never made (0r-48)
                   "wa-2026-10-07",                          // a Wednesday is no week's first day
                   "wa-2026-02-30", "da-2026-02-30", "dc-2026-2-3",
                   "ec-0123456789ABCDEF0123456789ABCDEF", "ec-0123456789abcdef0123456789abcde", event + "0",
                   "proto-da-2026-10-07", "da-2026-10-07|band", " da-2026-10-07", "ec-", ""]
        for id in ids {
            XCTAssertEqual(StrokeBudget.pageLabel(id), id)
            for language in others { XCTAssertEqual(StrokeBudget.pageLabel(id, language: language), id, language.rawValue) }
        }
    }
}
