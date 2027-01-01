import Foundation
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.7, §7.1; docs/i18n/GLOSSARY.md §14): words the lead settled when the roles came together —
/// the English name of the all-day area, and the middle dot between an event's alarms.
final class ReliefWordsTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    /// Every English text of the app and the Kit (tools/l10n/translations/en.json, from which the tables are made).
    private func english() throws -> [String: String] {
        let data = try Data(contentsOf: Self.repository.appendingPathComponent("tools/l10n/translations/en.json"))
        let file = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let entries = try XCTUnwrap((file["strings"] ?? file["keys"]) as? [String: [String: Any]])
        return entries.compactMapValues { $0["text"] as? String }
    }

    /// 「終日の欄」 is the all-day area in every English text (as in SUPPORT.en), not a row, and not a band (the code's name of it).
    func testTheAllDayAreaIsAnAreaInEveryEnglishText() throws {
        let english = try english()
        XCTAssertGreaterThan(english.count, 600)
        let other = try NSRegularExpression(pattern: "all[-\u{2010}\u{2011} ]day\\s+(row|band|strip|bar|lane|section|line)", options: [.caseInsensitive])
        let wrong = english.filter { other.firstMatch(in: $0.value, range: NSRange($0.value.startIndex..., in: $0.value)) != nil }
        XCTAssertEqual(wrong.keys.sorted(), [], "say all-day area")
        for (key, times) in ["card.source.band": 1, "kit.budget.page.weekBand": 1, "kit.budget.page.dayBand": 1, "relief.bandRestore.text": 3] {
            let text = try XCTUnwrap(english[key], key).lowercased()
            XCTAssertEqual(text.components(separatedBy: "all-day area").count - 1, times, key)
        }
    }

    /// A comma between the alarms would make 「1 hour, 30 minutes before」 read as two of them: in no language does an alarm hold
    /// what stands between two.
    func testAMiddleDotStandsBetweenTheAlarmsInEveryLanguage() {
        XCTAssertEqual(EventCardModel.alarmLine(["15 minutes before", "1 hour, 30 minutes after"]),
                       "15 minutes before \u{00B7} 1 hour, 30 minutes after")
        XCTAssertEqual(EventCardModel.alarmLine(["15 minutes before"]), "15 minutes before", "one alarm stands alone")
        for language in UILanguage.allCases {
            let alarms: [CardAlarm] = [.relative(-900), .relative(5_400), .relative(-90_000), .relative(0), .absolute(Date(timeIntervalSince1970: 1_800_000_000))]
            let texts = alarms.map { EventCardModel.alarmText($0, language: language) }
            XCTAssertEqual(EventCardModel.alarmLine(texts).components(separatedBy: " \u{00B7} "), texts, language.rawValue)
        }
    }

    /// The event card's row of alarms is that line, and nothing on the cards is joined by commas.
    func testTheEventCardShowsTheAlarmLine() throws {
        let folder = Self.repository.appendingPathComponent("Sources/TegakiCalendar/Views/Card", isDirectory: true)
        let card = try String(contentsOf: folder.appendingPathComponent("EventCardView.swift"), encoding: .utf8)
        XCTAssertEqual(card.components(separatedBy: "Label(EventCardModel.alarmLine(texts), systemImage: \"bell\")").count - 1, 1)
        for name in try FileManager.default.contentsOfDirectory(atPath: folder.path) where name.hasSuffix(".swift") {
            let source = try String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
            XCTAssertFalse(source.contains("joined(separator: \", \")"), name)
        }
    }
}
