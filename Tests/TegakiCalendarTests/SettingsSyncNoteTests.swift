import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.9 O4, §5.4 the U rows SN1–SN2): 設定 › 同期's footer gets one sentence on the calendars'
// events (`sync.footer.events`): how they come (iOS brings them) and when the app asks iOS to fetch them. It is part of the
// footer, not a section or a row of its own (SettingsPageSectionTests and SyncWiringTests W2, frozen, read the section's
// shape), and it is not in screenshot mode (06-settings, sheet-sync and J-4's photos stay). Read from the source in code
// only, as SyncWiringTests reads the same section.

@MainActor
final class SettingsSyncNoteTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    private static let path = "Sources/TegakiCalendar/Views/SettingsScreen.swift"

    /// SN1 (MO4): the sentence sits in the 同期 section's footer, under the status's footer, in one `VStack`: still one
    /// `Section {`, two `Button(` (「今すぐ同期」 and the account's answer) and two `HStack {` (the status and the last sync).
    func testNoNewSection() throws {
        let code = try Self.flatCode()
        let section = try Self.body(of: "private var syncSection: some View {", in: code)
        XCTAssertEqual(Self.count("Section {", in: section), 1, section)
        XCTAssertEqual(Self.count("Button(", in: section), 2, section)
        XCTAssertEqual(Self.count("HStack {", in: section), 2, section)
        XCTAssertTrue(section.hasSuffix("} header: { Text(L.text( )) } footer: { VStack(alignment: .leading, spacing: 4) { "
                                        + "Text(status.settingsFooter) if showsEventsNote { Text(L.text( )) } } } }"), section)
        let raw = try String(contentsOf: Self.repository.appendingPathComponent(Self.path), encoding: .utf8)
        XCTAssertEqual(Self.count("L.text(\"sync.footer.events\")", in: raw), 1, "the sentence once")
        let footer = try XCTUnwrap(raw.range(of: "Text(status.settingsFooter)"))
        let sentence = try XCTUnwrap(raw.range(of: "L.text(\"sync.footer.events\")"))
        XCTAssertLessThan(footer.upperBound, sentence.lowerBound, "under the status's footer")
        XCTAssertFalse(L.text("sync.footer.events").isEmpty)
    }

    /// SN2 (MO3): outside screenshot mode only (the sheet's own `showsEventsNote`, read from `ScreenshotMode.isActive`).
    func testHiddenInScreenshotMode() throws {
        XCTAssertTrue(SettingsScreen.showsEventsNote(screenshot: false))
        XCTAssertFalse(SettingsScreen.showsEventsNote(screenshot: true))
        let code = try Self.flatCode()
        XCTAssertEqual(Self.count("private var showsEventsNote: Bool { Self.showsEventsNote(screenshot: ScreenshotMode.isActive) }",
                                  in: code), 1)
        XCTAssertEqual(Self.count("static func showsEventsNote(screenshot: Bool) -> Bool { !screenshot }", in: code), 1)
        XCTAssertEqual(Self.count("if showsEventsNote {", in: code), 1, "the footer's one use")
    }

    // MARK: - The source

    /// SettingsScreen.swift in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode() throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The body of the first declaration whose head (to its "{") is `head`, to its closing "}" (included), one space
    /// between words.
    private static func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return code[start.upperBound..<end].split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
