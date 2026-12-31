import Combine
import DayKit
import XCTest
@testable import TegakiCalendar

// 1.9 「表示開始時刻」: the row in the settings (`StartHourSettingsSection`): its fourteen choices, what a choice stores, and its place.

@MainActor
final class StartHourSettingsTests: XCTestCase {
    private func scratch() throws -> UserDefaults {
        let name = "StartHourSettingsTests-\(UUID().uuidString)"
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    /// Puts `current` back after a test that changes it.
    private func keepingTheChoice() {
        let before = StartHourChoice.current
        addTeardownBlock { @MainActor in StartHourChoice.set(before) }
    }

    func testTheFourteenRowsInOrder() {
        XCTAssertEqual(StartHourSettingsSection.choices, [nil, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
        XCTAssertEqual(StartHourSettingsSection.choices.dropFirst().map(StartHourSettingsSection.name),
                       ["0:00", "1:00", "2:00", "3:00", "4:00", "5:00", "6:00", "7:00", "8:00", "9:00", "10:00", "11:00", "12:00"])
        XCTAssertEqual(StartHourSettingsSection.name(nil), L.text("settings.startHour.auto"))
        XCTAssertEqual(StartHourSettingsSection.identifier, "settings.startHour")
    }

    /// The words the lead read, and that they are there in every language.
    func testTheWords() throws {
        try XCTSkipUnless(ReliefShotsTests.hasWords, "a runner without the app's words")
        XCTAssertEqual(L.text("settings.startHour.title", in: .ja), "表示開始時刻")
        XCTAssertEqual(L.text("settings.startHour.auto", in: .ja), "自動")
        let footer = L.text("settings.startHour.footer", in: .ja)
        for needle in ["週と日", "2 本の指", "写真", "▲", "端末ごと"] { XCTAssertTrue(footer.contains(needle), "\(needle): \(footer)") }
        for language in UILanguage.allCases {
            for key in ["settings.startHour.title", "settings.startHour.auto", "settings.startHour.footer", "day.spoken.early"] {
                let words = L.text(key, in: language)
                XCTAssertFalse(words.isEmpty || words == key, "\(language) \(key)")
            }
            let footer = L.text("settings.startHour.footer", in: language)
            XCTAssertTrue(footer.contains("▲"), "\(language): the sign itself")
            // Where a finger writes (an iPhone from the start), one finger draws a line and moves nothing: the footnote names the setting.
            XCTAssertTrue(footer.contains(L.text("settings.input.allowFinger", in: language)), "\(language): the finger that writes")
        }
    }

    func testAChoiceIsStoredThenPutInForce() throws {
        keepingTheChoice()
        let defaults = try scratch()
        StartHourChoice.set(nil)
        var told: [Bool] = []
        let watch = NotificationCenter.default.publisher(for: StartHourChoice.didChange).sink { _ in
            told.append(StartHourChoice.current == StartHourChoice.stored(defaults))
        }
        defer { watch.cancel() }
        for hour in [6, 0, 12] {
            StartHourSettingsSection.changed(to: hour, screenshot: false, defaults)
            XCTAssertEqual(defaults.object(forKey: "page.startHour") as? Int, hour)
            XCTAssertEqual(StartHourChoice.current, hour)
        }
        StartHourSettingsSection.changed(to: nil, screenshot: false, defaults)
        XCTAssertNil(defaults.object(forKey: "page.startHour"), "automatic keeps no value")
        XCTAssertNil(StartHourChoice.current)
        XCTAssertEqual(told, [true, true, true, true], "told after it was stored")
    }

    func testScreenshotModeStoresNothing() throws {
        keepingTheChoice()
        let defaults = try scratch()
        StartHourSettingsSection.changed(to: 6, screenshot: true, defaults)
        XCTAssertNil(defaults.object(forKey: "page.startHour"))
        XCTAssertEqual(StartHourChoice.current, 6, "a photo sees the change")
        defaults.set(9, forKey: "page.startHour")
        StartHourSettingsSection.changed(to: nil, screenshot: true, defaults)
        XCTAssertEqual(defaults.object(forKey: "page.startHour") as? Int, 9, "what the device kept stays")
        XCTAssertNil(StartHourChoice.current)
    }

    /// The sheet's wiring, which a unit test cannot drive: right after the hand's section and right before 「表示」, once; the row is a
    /// `.navigationLink` picker over the choices, starts at the value in force, and hands a choice to `changed` with screenshot mode's flag.
    func testTheSectionIsWired() throws {
        let screen = try Self.code("Sources/TegakiCalendar/Views/SettingsScreen.swift")
        XCTAssertTrue(screen.contains("Text(Self.handFooter) } StartHourSettingsSection() ReliefSettingsSection(onBandRestore: onBandRestore) } private var pageSection: some View {"))
        XCTAssertEqual(screen.components(separatedBy: "StartHour").count - 1, 1, "once, and the screen itself stores nothing")
        let section = try Self.code("Sources/TegakiCalendar/Views/StartHourSettingsSection.swift")
        for piece in ["@State private var hour: Int? = StartHourChoice.current",
                      "Picker(Self.title, selection: selection) { ForEach(Self.choices, id: \\.self) { choice in Text(Self.name(choice)).tag(choice) } }",
                      ".pickerStyle(.navigationLink)", ".accessibilityIdentifier(Self.identifier)", "} footer: { Text(Self.footer) }",
                      "Self.changed(to: next, screenshot: ScreenshotMode.isActive)"] {
            XCTAssertTrue(section.contains(piece), piece)
        }
        XCTAssertFalse(section.contains("header:"), "no header")
    }

    /// The code of a file without comments and strings, its white space made single.
    private static func code(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
