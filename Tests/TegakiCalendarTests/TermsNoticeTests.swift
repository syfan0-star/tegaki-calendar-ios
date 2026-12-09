import Access
import Layout
import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.11, §5.4 the U rows X1–X6; 0k-21, 0k-28, 0k-39): the notice of the revised terms.
// `now` is handed in, so these pass the same after the effective date. The UserDefaults are a suite of each test's own
// (this device's mark is never touched). The screen's lines (the row hidden by its own `@State`, the mark written by
// 「内容を見る」 and ×) are read from the source in code only, as EventFetchWiringTests reads its own.

@MainActor
final class TermsNoticeTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private var suiteName = ""
    private var defaults = UserDefaults.standard

    /// A day before the effective date, and the effective instant itself.
    private let before = TermsNotice.effective.addingTimeInterval(-86_400)
    private let after = TermsNotice.effective

    override func setUp() async throws {
        try await super.setUp()
        suiteName = "TermsNoticeTests-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
        try await super.tearDown()
    }

    /// `isDue` with every gate open but those named.
    private func due(now: Date? = nil, seen: Bool = false, screenshot: Bool = false, testHost: Bool = false, forced: Bool = false,
                     readOnly: Bool = false, coverShown: Bool = false) -> Bool {
        TermsNotice.isDue(now: now ?? before, seen: seen, screenshot: screenshot, testHost: testHost, forced: forced,
                          readOnly: readOnly, coverShown: coverShown)
    }

    /// X1 (MX1): a launch that has not closed it shows the row; after 「内容を見る」 or × (the mark written), the next launch
    /// (the mark read again) does not, and neither does any later one.
    func testItShowsOnceNotEveryLaunch() throws {
        let first = TermsNotice.wasSeen(in: defaults)
        XCTAssertFalse(first, "nothing stored yet")
        XCTAssertTrue(due(seen: first), "the first launch shows it")
        XCTAssertTrue(due(seen: TermsNotice.wasSeen(in: defaults)), "and so does the next, while it is not closed")
        TermsNotice.markSeen(in: defaults)
        for launch in 2...4 {
            let seen = TermsNotice.wasSeen(in: defaults)
            XCTAssertTrue(seen, "launch \(launch) reads the mark")
            XCTAssertFalse(due(seen: seen), "launch \(launch) does not show it again")
            XCTAssertFalse(due(seen: seen, forced: true), "not even with --screenshot-notice (the mark is not its gate)")
        }

        // The screen: shown unless this launch's read or its own close says otherwise; the mark read once a launch.
        let code = try Self.flatCode("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("TermsNotice.isDue(now: Date(), seen: TermsNotice.seenAtLaunch || termsNoticeClosed, "
                                  + "screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost, forced: TermsNotice.forced, "
                                  + "readOnly: readOnly, coverShown: showOnboarding || showPaywall)", in: code), 1)
        XCTAssertEqual(Self.count("TermsNotice.isDue(", in: code), 1)
        let notice = try Self.flatCode("Sources/TegakiCalendar/Views/TermsNotice.swift")
        XCTAssertEqual(Self.count("static let seenAtLaunch: Bool = wasSeen(in: .standard)", in: notice), 1, "read once a launch")
        XCTAssertEqual(try Self.countInApp("TermsNotice.seenAtLaunch"), 1, "the screen's row only")
    }

    /// X2 (MX2): never in screenshot mode (every photo of J-4 and every earlier UI test runs in it) nor under XCTest, but
    /// with `--screenshot-notice` (`forced`), which lifts those two gates and the date's, never the mark's or the cover's.
    /// 設定 › 情報's row follows the same rule without the mark. The flag is screenshot mode's.
    func testHiddenInScreenshotModeTheTestHostAndUITests() throws {
        XCTAssertTrue(due())
        XCTAssertFalse(due(screenshot: true), "screenshot mode (the UI tests and the photos)")
        XCTAssertFalse(due(testHost: true), "an XCTest host")
        XCTAssertFalse(due(screenshot: true, testHost: true))
        XCTAssertTrue(due(screenshot: true, forced: true), "--screenshot-notice")
        XCTAssertTrue(due(screenshot: true, testHost: true, forced: true))
        XCTAssertTrue(due(now: after, screenshot: true, forced: true), "after the effective date too (0k-28: the UI tests after E)")
        XCTAssertTrue(due(now: after.addingTimeInterval(400 * 86_400), screenshot: true, forced: true))
        XCTAssertFalse(due(screenshot: true, forced: true, coverShown: true), "the cover still hides it")
        XCTAssertFalse(due(seen: true, screenshot: true, forced: true), "the mark still hides it")

        XCTAssertTrue(TermsNotice.rowIsDue(now: before, screenshot: false, forced: false))
        XCTAssertFalse(TermsNotice.rowIsDue(now: before, screenshot: true, forced: false), "J-4's sheet-info stays")
        XCTAssertTrue(TermsNotice.rowIsDue(now: before, screenshot: true, forced: true), "the notice's fourth photo")
        XCTAssertTrue(TermsNotice.rowIsDue(now: after, screenshot: true, forced: true))

        XCTAssertEqual(ScreenshotMode.parse(["--screenshot-mode", "--screenshot-notice"])?.notice, true)
        XCTAssertEqual(ScreenshotMode.parse(["--screenshot-mode"])?.notice, false, "off by default")
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-notice"]), "the flag alone is no screenshot mode")
        XCTAssertEqual(ScreenshotMode.parse(["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-notice"])?.month,
                       ScreenshotMode.parse(["--screenshot-mode", "--screenshot-month", "2026-10"])?.month, "it changes nothing else")
        XCTAssertFalse(TermsNotice.forced, "this host has no --screenshot-notice")
        XCTAssertTrue(SyncEngine.isTestHost)
        XCTAssertFalse(TermsNotice.isDue(now: before, seen: false, screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost,
                                         forced: TermsNotice.forced, readOnly: false, coverShown: false),
                       "this test host, as the screen asks it: hidden")
    }

    /// X3 (MX3): the effective date is 2027-02-15 00:00 in Japan, and its text is the one the documents carry: the revised
    /// terms (ja 「施行日：2027年2月15日」, en "Effective date: February 15, 2027") and the support page's notice
    /// (「2027年2月15日（日本時間）」).
    func testTheDateMatchesTheDocuments() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: TermsNotice.effective)
        XCTAssertEqual([parts.year, parts.month, parts.day, parts.hour, parts.minute, parts.second], [2027, 2, 15, 0, 0, 0])
        XCTAssertEqual(TermsNotice.effective.timeIntervalSince1970, 1_802_617_200, "2027-02-14 15:00 UTC")

        let ja = TermsNotice.dateText(.ja)
        let en = TermsNotice.dateText(.en)
        XCTAssertEqual(ja, "2027年2月15日")
        XCTAssertEqual(en, "February 15, 2027")
        let terms = try Self.document("docs/TERMS_20270215.md")
        XCTAssertTrue(terms.contains("施行日：" + ja), "docs/TERMS_20270215.md")
        XCTAssertTrue(terms.contains(ja + "（日本時間）"), "docs/TERMS_20270215.md")
        let termsEn = try Self.document("docs/TERMS_20270215.en.md")
        XCTAssertTrue(termsEn.contains("Effective date: " + en), "docs/TERMS_20270215.en.md")
        let support = try Self.document("docs/SUPPORT.md")
        XCTAssertTrue(support.contains(ja + "（日本時間）"), "docs/SUPPORT.md's notice of the revision")

        // Every language has a date of its own, of the year 2027, in Japan's day (never the 14th).
        for language in UILanguage.allCases {
            let text = TermsNotice.dateText(language)
            XCTAssertTrue(text.contains("2027"), "\(language): \(text)")
            XCTAssertTrue(text.contains("15"), "\(language): \(text)")
            XCTAssertFalse(text.contains("14"), "\(language): \(text)")
        }
    }

    /// X4 (MX4): the revised pages, dated: Japanese for a Japanese screen, the English ones (app/en/) for every other
    /// language, under the same site as the current pages (`LegalLinks`, 0k-24).
    func testLinksPerLanguage() {
        let base = "https://syfan0-star.github.io/tegaki-calendar/app/"
        XCTAssertEqual(LegalLinks.base.absoluteString, base)
        XCTAssertEqual(TermsNotice.newTerms(for: .ja).absoluteString, base + "terms-20270215.html")
        XCTAssertEqual(TermsNotice.newPrivacy(for: .ja).absoluteString, base + "privacy-20270215.html")
        for language in UILanguage.allCases where language != .ja {
            XCTAssertEqual(TermsNotice.newTerms(for: language).absoluteString, base + "en/terms-20270215.html", "\(language)")
            XCTAssertEqual(TermsNotice.newPrivacy(for: language).absoluteString, base + "en/privacy-20270215.html", "\(language)")
        }
        // Not the current pages.
        for language in UILanguage.allCases {
            XCTAssertNotEqual(TermsNotice.newTerms(for: language), LegalLinks.terms(for: language))
            XCTAssertNotEqual(TermsNotice.newPrivacy(for: language), LegalLinks.privacy(for: language))
        }
    }

    /// X5 (MX5): view only is still a party to the terms: the row shows while read only, and only the date, the mark and
    /// the cover (the onboarding or the purchase screen) hide it.
    func testItShowsInViewOnly() {
        XCTAssertTrue(due(readOnly: true))
        XCTAssertTrue(due(readOnly: false))
        XCTAssertFalse(due(now: after, readOnly: true), "from the effective date: no more")
        XCTAssertFalse(due(now: after.addingTimeInterval(1), readOnly: false))
        XCTAssertTrue(due(now: after.addingTimeInterval(-1), readOnly: true), "until the last second before it")
        XCTAssertFalse(due(readOnly: true, coverShown: true), "under the onboarding or the purchase screen")
        XCTAssertFalse(due(seen: true, readOnly: true))
        XCTAssertTrue(due(screenshot: true, forced: true, readOnly: true), "the photos of a read-only screen too")
    }

    /// X6 (MX1): the close is remembered on this device (`termsNotice20270215Seen`, in UserDefaults, never iCloud): written
    /// by both 「内容を見る」 and ×, which hide the row at once by the screen's own `@State`.
    func testDismissalIsRemembered() throws {
        XCTAssertEqual(TermsNotice.seenKey, "termsNotice20270215Seen")
        XCTAssertNil(defaults.object(forKey: TermsNotice.seenKey), "reading writes nothing")
        XCTAssertFalse(TermsNotice.wasSeen(in: defaults))
        XCTAssertNil(defaults.object(forKey: TermsNotice.seenKey))
        TermsNotice.markSeen(in: defaults)
        XCTAssertEqual(defaults.object(forKey: TermsNotice.seenKey) as? Bool, true)
        XCTAssertTrue(TermsNotice.wasSeen(in: defaults))
        TermsNotice.markSeen(in: defaults)
        XCTAssertTrue(TermsNotice.wasSeen(in: defaults), "a second close changes nothing")
        let other = try XCTUnwrap(UserDefaults(suiteName: suiteName + "-other"))
        defer { other.removePersistentDomain(forName: suiteName + "-other") }
        XCTAssertFalse(TermsNotice.wasSeen(in: other), "another device's store is its own")

        let notice = try Self.flatCode("Sources/TegakiCalendar/Views/TermsNotice.swift")
        XCTAssertFalse(notice.contains("NSUbiquitousKeyValueStore"), "never sent to iCloud")
        let code = try Self.flatCode("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("private func closeTermsNotice() { termsNoticeClosed = true TermsNotice.markSeen(in: .standard) }",
                                  in: code), 1)
        XCTAssertEqual(Self.count("TermsNoticeRow(onOpen: { closeTermsNotice() termsNoticeSheetShown = true }, "
                                  + "onClose: { closeTermsNotice() })", in: code), 1, "both close it and write the mark")
        XCTAssertEqual(Self.count("closeTermsNotice()", in: code), 3, "declared once, called by 「内容を見る」 and ×")
        XCTAssertEqual(Self.count("@State private var termsNoticeClosed = false", in: code), 1)
        XCTAssertEqual(try Self.countInApp("TermsNotice.markSeen("), 1, "the screen's close only")
        XCTAssertEqual(try Self.countInApp("@AppStorage(TermsNotice.seenKey)"), 0, "never re-read while the app runs")
    }

    // MARK: - The sources

    private static func document(_ path: String) throws -> String {
        try String(contentsOf: repository.appendingPathComponent(path), encoding: .utf8)
    }

    /// The file in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// How often `needle` occurs in the code of every `.swift` of Sources/TegakiCalendar.
    private static func countInApp(_ needle: String) throws -> Int {
        let root = repository.appendingPathComponent("Sources/TegakiCalendar", isDirectory: true)
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.allObjects as? [URL])
        let swift = files.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(swift.count, 50, "the app's sources were found (\(root.path))")
        var total = 0
        for url in swift {
            let code = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
            total += count(needle, in: code)
        }
        return total
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
