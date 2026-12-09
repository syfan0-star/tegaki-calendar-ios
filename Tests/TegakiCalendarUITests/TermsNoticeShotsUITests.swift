import UIKit
import XCTest

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §5.5, §5.6, §6.4, 0k-29; C): the iPhone's three photos of the notice of the revised terms
/// in each of l10n-shots' ten languages, for the lead's eyes (the row stays within three lines, the sheet's words and the
/// date on the right of 設定 › 情報's row are not cut; de, fr and pt-BR are the widest). Only the l10n-shots job's step
/// "Terms notice shots (1.5.1)" runs it (tools/ci/terms-notice-shots.sh, which takes the 13-inch iPad's row with simctl): it
/// passes the folder of the photos (`TEST_RUNNER_TEGAKI_NOTICE_SHOT_OUT`), the string catalogue
/// (`TEST_RUNNER_TEGAKI_NOTICE_SHOT_STRINGS`) and the languages (`TEST_RUNNER_TEGAKI_NOTICE_SHOT_LANGS`, "<language>|<region>"
/// pairs; xcodebuild hands them to the runner without the prefix). Anywhere else the test skips itself, and the ui-tests job
/// leaves the class out (`-skip-testing`), so the iPhone's UI test count stays 120 (§5.6).
///
/// Every launch is screenshot mode on 2026-10 with `--screenshot-notice` (the notice although this is screenshot mode,
/// whatever the date) and `-termsNotice20270215Seen NO` (the arguments' domain: the mark an earlier tap wrote is not read),
/// in the language with its region's holidays and week start, as l10n-shots' other photos. The seen mark's pair comes
/// first, so it is a key and its value whichever way the arguments' domain pairs the flags without a value that follow.
///
/// - The month page: `<language>/iphone-portrait-month-notice.png` (the row with its 「内容を見る」 and ×), then the row's
///   「内容を見る」 tapped: `<language>/iphone-portrait-sheet-notice.png` (the sheet 「規約の改定のお知らせ」 from its top).
/// - `--screenshot-sheet info` (設定 at 「情報」): `<language>/iphone-portrait-sheet-info-notice.png` (the row
///   「規約の改定のお知らせ」 with the date on its right), dragged into the screen when it is not.
///
/// The words are the catalogue's (`notice.terms.open`, `notice.terms.title`, `notice.terms.newTerms`,
/// `notice.terms.newPrivacy`, `settings.info.termsNotice`, and the part of `notice.terms.banner` and of `notice.terms.body`
/// beside the date). A photo is written whatever a check finds; a check that failed fails the test, which fails the step
/// only (the step is continue-on-error). The waits read once more after their deadline. The steps are the
/// `notice shots UI:` lines.
@MainActor
final class TermsNoticeShotsUITests: XCTestCase {
    /// l10n-shots' ten languages with their regions (build.yml's `LANGS` with ja|ja_JP first, as LanguageUITests'
    /// `shotLanguages`). The step passes its own list (tools/ci/terms-notice-shots.sh); this is the list without it.
    private static let defaultLanguages: [(language: String, region: String)] = [
        ("ja", "ja_JP"), ("en", "en_US"), ("zh-Hans", "zh_CN"), ("zh-Hant", "zh_TW"), ("ko", "ko_KR"),
        ("fr", "fr_FR"), ("de", "de_DE"), ("it", "it_IT"), ("es", "es_MX"), ("pt-BR", "pt_BR"),
    ]
    /// The row, the sheet and 設定 › 情報's row.
    private static let photosPerLanguage = 3
    /// The keys whose words the photos are taken by.
    private static let keys = [
        "notice.terms.open", "notice.terms.title", "notice.terms.newTerms", "notice.terms.newPrivacy",
        "notice.terms.banner", "notice.terms.body", "settings.info.termsNotice",
    ]

    /// The words of one language, from the catalogue (nil without it).
    private struct Words {
        /// The row's 「内容を見る」.
        let open: String?
        /// The sheet's title 「規約の改定のお知らせ」.
        let title: String?
        let newTerms: String?
        let newPrivacy: String?
        /// A part of the row's text and of the sheet's text without the date (`fixedPart`).
        let banner: String?
        let body: String?
        /// 設定 › 情報's row 「規約の改定のお知らせ」.
        let infoRow: String?

        init(_ catalogue: [String: [String: String]], _ language: String) {
            func word(_ key: String) -> String? { catalogue[key]?[language] }
            open = word("notice.terms.open")
            title = word("notice.terms.title")
            newTerms = word("notice.terms.newTerms")
            newPrivacy = word("notice.terms.newPrivacy")
            banner = word("notice.terms.banner").flatMap(Words.fixedPart)
            body = word("notice.terms.body").flatMap(Words.fixedPart)
            infoRow = word("settings.info.termsNotice")
        }

        /// The first 16 characters of the longest part of a format beside its `%@` (spaces and new lines at its ends
        /// dropped); nil when there is none.
        static func fixedPart(_ format: String) -> String? {
            let parts = format.components(separatedBy: "%@").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard let longest = parts.max(by: { $0.count < $1.count }), !longest.isEmpty else { return nil }
            return String(longest.prefix(16))
        }
    }

    func testLocalizedShots() throws {
        let environment = ProcessInfo.processInfo.environment
        guard let path = environment["TEGAKI_NOTICE_SHOT_OUT"], !path.isEmpty else {
            throw XCTSkip("only in the l10n-shots job's step \"Terms notice shots (1.5.1)\" (TEST_RUNNER_TEGAKI_NOTICE_SHOT_OUT)")
        }
        // Every photo's name says portrait.
        XCUIDevice.shared.orientation = .portrait
        let out = URL(fileURLWithPath: path, isDirectory: true)
        let catalogue = Self.catalogue(environment["TEGAKI_NOTICE_SHOT_STRINGS"])
        let languages = Self.languages(environment["TEGAKI_NOTICE_SHOT_LANGS"])
        log("into \(out.path); \(languages.count) languages (\(languages.map { $0.language }.joined(separator: " "))); "
            + "the string catalogue: \(catalogue.isEmpty ? "not given, nothing is found by its words" : "\(catalogue.count) keys")")
        var written = 0
        for (language, region) in languages {
            let words = Words(catalogue, language)
            let arguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", region,
                             "--screenshot-holidays", "auto", "--screenshot-week-start", "auto"]
            written += rowAndSheet(out, folder: language, arguments: arguments, words: words)
            written += infoRow(out, folder: language, arguments: arguments, words: words)
        }
        let expected = languages.count * Self.photosPerLanguage
        log("\(written) photos written (\(expected) expected)")
        XCTAssertEqual(written, expected, "the photos written")
    }

    // MARK: - The photos

    /// One launch of the month page: the row, then its 「内容を見る」 and the sheet. The photos written (0–2).
    private func rowAndSheet(_ out: URL, folder: String, arguments: [String], words: Words) -> Int {
        let rowName = "\(folder)/iphone-portrait-month-notice.png"
        let sheetName = "\(folder)/iphone-portrait-sheet-notice.png"
        let app = shotLaunch(["--screenshot-page", "month"] + arguments)
        defer { app.terminate() }
        let open = words.open.map { app.buttons.matching(NSPredicate(format: "label == %@", $0)).firstMatch }
        let text = words.banner.map { app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", $0)).firstMatch }
        let shown = open?.waitForExistence(timeout: 30) ?? false
        if let open, shown { _ = stableFrame(of: open) }
        // The page under the row at rest (simctl's photos of the job wait 9 s after the launch).
        Thread.sleep(forTimeInterval: 2)
        var written = photo(app, out, rowName) ? 1 : 0
        let window = app.windows.firstMatch.frame
        log("\(rowName): 「\(words.open ?? "-")」 \(open.map { $0.exists ? rect($0.frame) : "-" } ?? "not looked for"); "
            + "the row's text \(text.map { $0.exists ? "\(rect($0.frame)) \"\($0.label)\"" : "-" } ?? "not looked for"); "
            + "window \(rect(window))")
        XCTAssertTrue(shown, "\(rowName): the row's 「\(words.open ?? "?")」")
        guard let open, shown, open.isHittable else {
            XCTFail("\(sheetName): the row's 「\(words.open ?? "?")」 cannot be tapped")
            return written
        }

        open.tap()
        let title = words.title.map { app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", $0)).firstMatch }
        let terms = words.newTerms.map { app.buttons.matching(NSPredicate(format: "label == %@", $0)).firstMatch }
        let privacy = words.newPrivacy.map { app.buttons.matching(NSPredicate(format: "label == %@", $0)).firstMatch }
        let opened = waitUntil(10) {
            (title?.exists ?? true) && (terms?.exists ?? true) && (privacy?.exists ?? true) && !open.exists
        }
        if let title, opened { _ = stableFrame(of: title) }
        Thread.sleep(forTimeInterval: 1)
        if photo(app, out, sheetName) { written += 1 }
        let body = words.body.map { app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", $0)).firstMatch }
        func place(_ element: XCUIElement?) -> String {
            guard let element else { return "not looked for" }
            guard element.exists else { return "-" }
            return "\(rect(element.frame))\(window.contains(element.frame) ? "" : " (not all on the screen)")"
        }
        log("\(sheetName): opened=\(opened); title \(place(title)); 「\(words.newTerms ?? "-")」 \(place(terms)); "
            + "「\(words.newPrivacy ?? "-")」 \(place(privacy)); the text \(place(body))"
            + "\(body.map { $0.exists ? " (\($0.label.count) characters)" : "" } ?? "")")
        XCTAssertTrue(opened, "\(sheetName): the sheet 「\(words.title ?? "?")」 with its two buttons")
        return written
    }

    /// One launch of 設定 at 「情報」: its row 「規約の改定のお知らせ」 in the screen. 1 when the photo was written.
    private func infoRow(_ out: URL, folder: String, arguments: [String], words: Words) -> Int {
        let name = "\(folder)/iphone-portrait-sheet-info-notice.png"
        let app = shotLaunch(["--screenshot-sheet", "info"] + arguments)
        defer { app.terminate() }
        let window = app.windows.firstMatch.frame
        var found = false
        var placed = false
        if let title = words.infoRow {
            found = waitUntil(30) { self.infoRowElement(app, title).exists }
            // The sheet's own scroll to 「情報」 (screenshot mode's `info`) at rest before the row is judged.
            if found { _ = stableFrame(of: infoRowElement(app, title)) }
            // In the screen under the sheet's bar (its top 120 pt) and above the screen's bottom; at most 6 moves, the sheet
            // sent down when the row is under the bar and up when it is below the bottom (LanguageUITests' drags).
            for attempt in 1...6 where found {
                let row = infoRowElement(app, title)
                let frame = row.exists ? row.frame : CGRect.null
                let above = row.exists && frame.minY < window.minY + 120
                let below = !row.exists || frame.maxY > window.maxY - 40
                if !above, !below, row.isHittable {
                    placed = true
                    break
                }
                let (from, to): (CGFloat, CGFloat) = above ? (0.45, 0.65) : (0.75, 0.45)
                drag(app, from: CGPoint(x: window.midX, y: window.minY + window.height * from),
                     to: CGPoint(x: window.midX, y: window.minY + window.height * to))
                log("\(name): moved the settings \(above ? "down" : "up") (attempt \(attempt)); the row "
                    + "\(row.exists ? rect(row.frame) : "not in the tree")")
            }
            if found, !placed {
                // After the sixth move: judged once more where it came to rest.
                let row = infoRowElement(app, title)
                let frame = stableFrame(of: row)
                placed = row.exists && frame.minY >= window.minY + 120 && frame.maxY <= window.maxY - 40 && row.isHittable
            }
        } else {
            Thread.sleep(forTimeInterval: 10)
        }
        Thread.sleep(forTimeInterval: 1)
        let written = photo(app, out, name) ? 1 : 0
        let row = words.infoRow.map { infoRowElement(app, $0) }
        log("\(name): the row \(row.map { $0.exists ? "\(rect($0.frame)) \"\($0.label)\"" : "-" } ?? "not looked for") "
            + "placed=\(placed); window \(rect(window))")
        XCTAssertTrue(found, "\(name): 設定 › 情報's row 「\(words.infoRow ?? "?")」")
        XCTAssertTrue(placed, "\(name): the row in the screen under the sheet's bar")
        return written
    }

    // MARK: - Steps

    /// One launch: the seen mark's pair first (see the type's note), then screenshot mode on 2026-10 with the notice forced.
    private func shotLaunch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-termsNotice20270215Seen", "NO", "--screenshot-mode", "--screenshot-month", "2026-10",
                               "--screenshot-notice"] + arguments
        app.launch()
        log("launched \(app.launchArguments.joined(separator: " "))")
        return app
    }

    /// 設定 › 情報's row: the button whose label starts with its title, else the text of its title.
    private func infoRowElement(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        let button = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
        if button.exists { return button }
        return app.staticTexts.matching(NSPredicate(format: "label == %@", title)).firstMatch
    }

    /// One finger from `from` to `to` (screen points), 0.05 s still, then 0.3 s still at the end (no fling).
    private func drag(_ app: XCUIApplication, from: CGPoint, to: CGPoint) {
        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        origin.withOffset(CGVector(dx: from.x, dy: from.y))
            .press(forDuration: 0.05, thenDragTo: origin.withOffset(CGVector(dx: to.x, dy: to.y)),
                   withVelocity: XCUIGestureVelocity(rawValue: 600), thenHoldForDuration: 0.3)
    }

    /// Writes the app's screenshot to `file` under `out` (and attaches it until the test passes). True when written.
    private func photo(_ app: XCUIApplication, _ out: URL, _ file: String) -> Bool {
        let url = out.appendingPathComponent(file)
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let shot = app.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = file
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
        let png = shot.pngRepresentation
        do {
            try png.write(to: url)
        } catch {
            XCTFail("\(file): the PNG was not written: \(error)")
            return false
        }
        log("shot: \(file) (\(png.count) bytes)")
        return true
    }

    /// The element's frame once two reads 0.5 s apart agree (a sheet that slid in, a list that scrolled), up to 15 s.
    private func stableFrame(of element: XCUIElement) -> CGRect {
        var last = CGRect.null
        let deadline = Date().addingTimeInterval(15)
        while Date() < deadline {
            let frame = element.frame
            if frame == last { return frame }
            last = frame
            Thread.sleep(forTimeInterval: 0.5)
        }
        return last
    }

    /// Whether `condition` held within `seconds` (polled every 0.3 s), read once more after the deadline.
    private func waitUntil(_ seconds: TimeInterval, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        return condition()
    }

    /// "x,y,w,h" with one decimal.
    private func rect(_ rect: CGRect) -> String {
        [rect.minX, rect.minY, rect.width, rect.height].map { String(format: "%.1f", Double($0)) }.joined(separator: ",")
    }

    /// The step's "<language>|<region>" pairs (separated by spaces), else `defaultLanguages`.
    private static func languages(_ text: String?) -> [(language: String, region: String)] {
        let pairs: [(language: String, region: String)] = (text ?? "")
            .split(whereSeparator: { $0 == " " || $0 == "\n" })
            .compactMap { pair in
                let parts = pair.split(separator: "|")
                return parts.count == 2 ? (String(parts[0]), String(parts[1])) : nil
            }
        return pairs.isEmpty ? defaultLanguages : pairs
    }

    /// key → language → text, for `keys`, from the string catalogue at `path` (Localizable.xcstrings); empty without it.
    private static func catalogue(_ path: String?) -> [String: [String: String]] {
        guard let path, !path.isEmpty, let data = FileManager.default.contents(atPath: path),
              let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let strings = root["strings"] as? [String: Any] else { return [:] }
        var table: [String: [String: String]] = [:]
        for key in keys {
            guard let entry = strings[key] as? [String: Any], let localizations = entry["localizations"] as? [String: Any] else { continue }
            var texts: [String: String] = [:]
            for (language, value) in localizations {
                guard let unit = (value as? [String: Any])?["stringUnit"] as? [String: Any], let text = unit["value"] as? String else { continue }
                texts[language] = text
            }
            table[key] = texts
        }
        return table
    }

    private func log(_ line: String) {
        print("notice shots UI: \(line)")
        NSLog("notice shots UI: %@", line)
    }
}
