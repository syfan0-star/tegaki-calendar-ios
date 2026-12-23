import Foundation
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §7.1, §7.5; docs/i18n/REVIEW.md 31.15): the words of the ten languages that have to say the same as
/// the app does: the calendar permission and the first-run guide about the place a card's map sends to Apple, the button of the
/// band's restore, and VoiceOver's name of a day.
final class MapPlaceWordsTests: XCTestCase {
    /// The sentence that ends the calendar permission's text in `language`.
    private func permission(_ language: UILanguage) throws -> (text: String, last: String) {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language.rawValue, ofType: "lproj"), language.rawValue)
        let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "NSCalendarsFullAccessUsageDescription", value: nil, table: "InfoPlist")
        let mark: Character = text.hasSuffix("。") ? "。" : "."
        let last = try XCTUnwrap(text.split(separator: mark).last, language.rawValue)
        return (text, last.trimmingCharacters(in: .whitespaces) + String(mark))
    }

    /// The permission ends with 「nothing reaches the developer」, and the guide says the same sentence. Only the guide, and only while
    /// the cards have a map, goes on to say that the place goes to Apple.
    func testTheGuideNamesAppleAsLongAsTheCardsHaveAMap() throws {
        for language in UILanguage.allCases {
            let (permission, last) = try permission(language)
            let guide = try XCTUnwrap(L.value("onboarding.access.text", in: language), language.rawValue)
            XCTAssertTrue(guide.contains(last), "\(language.rawValue): the guide has the permission's last sentence, \(last)")
            XCTAssertFalse(permission.contains("Apple"), language.rawValue)
            XCTAssertEqual(guide.contains("Apple"), ReliefFeatures.map, "\(language.rawValue): the guide speaks of the map only while there is one")
            XCTAssertEqual(guide.hasSuffix(last), !ReliefFeatures.map, language.rawValue)
        }
        XCTAssertEqual(try permission(.ja).last.hasSuffix("予定が開発者に届くことはありません。"), true)
    }

    /// The panel's button stands next to 「やめる」: it is never the word of ↶ or ↷ (French has Annuler and Rétablir for them), and
    /// where the warning names the button, it is the button's own word.
    func testTheRestoreButtonIsNotAnUndoOrARedo() throws {
        for language in UILanguage.allCases {
            let button = try XCTUnwrap(L.value("band.restore.restore", in: language), language.rawValue)
            for other in ["toolbar.undo", "toolbar.redo", "band.restore.cancel"] {
                XCTAssertNotEqual(button, L.value(other, in: language), "\(language.rawValue): \(other)")
            }
            let warning = try XCTUnwrap(L.value("band.restore.otherDevice", in: language), language.rawValue)
            if language != .ja, language != .ko {
                XCTAssertTrue(warning.contains(button), "\(language.rawValue): \(warning)")
            }
            XCTAssertTrue(warning.contains("1.8") && warning.contains("1.7"), language.rawValue)
        }
    }

    /// A day with one of everything and a day with more: no language leaves out a part, and no two parts run together.
    func testADaysNameHasEveryPartInEveryLanguage() throws {
        let day = DayKey(year: 2026, month: 12, day: 19)
        for language in UILanguage.allCases {
            let ink = try XCTUnwrap(L.value("day.spoken.ink", in: language), language.rawValue)
            var names: [String] = []
            for n in [1, 2] {
                let name = DayAccessibility.name(day, contents: DaySpokenContents(events: n, ink: true, photos: n, documents: n, labels: n, others: n), language: language)
                XCTAssertFalse(name.contains("day.spoken") || name.contains("%"), "\(language.rawValue): \(name)")
                XCTAssertTrue(name.contains(ink), "\(language.rawValue): \(name)")
                XCTAssertGreaterThanOrEqual(name.components(separatedBy: "\(n)").count - 1, 5, "\(language.rawValue): five counts in \(name)")
                names.append(name)
            }
            XCTAssertNotEqual(names[0], names[1], language.rawValue)
        }
    }
}
