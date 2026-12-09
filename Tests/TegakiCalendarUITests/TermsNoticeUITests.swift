import UIKit
import XCTest

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §5.5, §3.11; 0k-28, 0k-39): the notice of the revised terms on the real screen of an iPhone
/// (build.yml's ui-tests), in screenshot mode on 2026-10's month page with `--screenshot-notice` (which lifts the gates of
/// screenshot mode, of the test host and of the date, so this runs the same after 2027-02-15) and `--screenshot-probe`, in
/// Japanese and in portrait, every step a `terms notice UI:` line (the ui-tests grep is C's):
///
/// - `testTheNoticeShowsAndClosesWithX`: the row (「2027年2月15日（日本時間）に、…」 with 「内容を見る」 and an × read 「閉じる」)
///   is there; the × takes it away at once and opens nothing.
/// - `testDetailsOpensTheSheetWithTwoLinks`: 「内容を見る」 takes the row away and opens the sheet 「規約の改定のお知らせ」 with
///   its two buttons (the revised terms and privacy policy; not tapped: they open Safari) and 「閉じる」, which closes it.
/// - `testTheNoticeStaysClosedAfterRelaunch`: closed with ×, then the app launched again without the seen mark's argument
///   (`--screenshot-notice` kept): the row does not come back.
///
/// Every launch but that second one passes `-termsNotice20270215Seen NO` (the arguments' domain: no earlier run's mark is
/// read, and what the app writes in that launch is not read back in it either, so the row's close is the screen's own
/// state). Everything is found by the labels the app shows (no accessibility identifier). The waits read once more after
/// their deadline.
@MainActor
final class TermsNoticeUITests: XCTestCase {
    /// `notice.terms.banner` with `TermsNotice.dateText(.ja)`.
    private static let bannerText = "2027年2月15日（日本時間）に、利用規約とプライバシーポリシーを改定します。"
    /// `notice.terms.open`.
    private static let openLabel = "内容を見る"
    /// `event.close`: the row's × (its VoiceOver name) and the sheet's close.
    private static let closeLabel = "閉じる"
    /// `notice.terms.title`.
    private static let sheetTitle = "規約の改定のお知らせ"
    /// `notice.terms.newTerms`, `notice.terms.newPrivacy`.
    private static let newTermsLabel = "改定後の利用規約"
    private static let newPrivacyLabel = "改定後のプライバシーポリシー"
    /// ☁'s name starts so (`header.sync.spoken`; SyncTapUITests and HeaderRoomUITests read it the same way): the screen is up.
    private static let cloudPrefix = "同期"

    func testTheNoticeShowsAndClosesWithX() {
        continueAfterFailure = false
        let app = launch(seenArgument: true)
        defer { app.terminate() }
        let banner = labelled(app, Self.bannerText)
        XCTAssertTrue(banner.waitForExistence(timeout: 30), "the row 「\(Self.bannerText)」")
        let open = rowButton(app, Self.openLabel, beside: banner)
        let close = rowButton(app, Self.closeLabel, beside: banner)
        log("start: row at \(text(banner.frame)); 「\(Self.openLabel)」 \(open.map { text($0.frame) } ?? "none"), "
            + "× \(close.map { text($0.frame) } ?? "none")")
        keepScreenshot(app, "terms notice — the row")
        XCTAssertNotNil(open, "「\(Self.openLabel)」 in the row")
        guard let close else {
            XCTFail("the × (「\(Self.closeLabel)」) in the row")
            return
        }

        close.tap()
        let gone = waitUntil(timeout: 5) { !banner.exists }
        let sheet = labelled(app, Self.sheetTitle).exists || app.buttons[Self.newTermsLabel].exists
        log("× tapped: row=\(gone ? "gone" : "still there"), sheet=\(sheet ? "open" : "closed")")
        keepScreenshot(app, "terms notice — after ×")
        XCTAssertTrue(gone, "× takes the row away")
        XCTAssertFalse(sheet, "× opens nothing")
        XCTAssertFalse(app.buttons[Self.openLabel].exists, "「\(Self.openLabel)」 went with it")
    }

    func testDetailsOpensTheSheetWithTwoLinks() {
        continueAfterFailure = false
        let app = launch(seenArgument: true)
        defer { app.terminate() }
        let banner = labelled(app, Self.bannerText)
        XCTAssertTrue(banner.waitForExistence(timeout: 30), "the row 「\(Self.bannerText)」")
        let open = rowButton(app, Self.openLabel, beside: banner)
        log("start: row at \(text(banner.frame)); 「\(Self.openLabel)」 \(open.map { text($0.frame) } ?? "none")")
        guard let open else {
            XCTFail("「\(Self.openLabel)」 in the row")
            return
        }

        open.tap()
        let terms = app.buttons[Self.newTermsLabel]
        let privacy = app.buttons[Self.newPrivacyLabel]
        let title = labelled(app, Self.sheetTitle)
        let opened = waitUntil(timeout: 10) { title.exists && terms.exists && privacy.exists }
        log("「\(Self.openLabel)」 tapped: sheet=\(opened ? "open" : "closed"), title=\(title.exists), "
            + "terms=\(terms.exists ? text(terms.frame) : "none"), privacy=\(privacy.exists ? text(privacy.frame) : "none"), "
            + "row=\(banner.exists ? "still there" : "gone")")
        keepScreenshot(app, "terms notice — the sheet")
        XCTAssertTrue(opened, "the sheet 「\(Self.sheetTitle)」 with 「\(Self.newTermsLabel)」 and 「\(Self.newPrivacyLabel)」")
        XCTAssertFalse(banner.exists, "「\(Self.openLabel)」 took the row away")
        log("hittable: terms=\(terms.isHittable), privacy=\(privacy.isHittable)")
        let body = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@ AND label != %@", Self.bannerText, Self.bannerText)).firstMatch
        log("body: \(body.exists ? "「\(body.label.prefix(40))…」 (\(body.label.count) characters)" : "none")")
        XCTAssertTrue(body.exists, "the body begins with the date of the revision")

        guard let close = sheetClose(app) else {
            XCTFail("the sheet's 「\(Self.closeLabel)」")
            return
        }
        log("the sheet's 「\(Self.closeLabel)」 at \(text(close.frame))")
        close.tap()
        let closed = waitUntil(timeout: 10) { !terms.exists && !privacy.exists }
        log("「\(Self.closeLabel)」 tapped: sheet=\(closed ? "closed" : "open"), row=\(banner.exists ? "back" : "gone")")
        XCTAssertTrue(closed, "「\(Self.closeLabel)」 closed the sheet")
        XCTAssertFalse(banner.exists, "the row does not come back")
    }

    func testTheNoticeStaysClosedAfterRelaunch() {
        continueAfterFailure = false
        let first = launch(seenArgument: true)
        let banner = labelled(first, Self.bannerText)
        XCTAssertTrue(banner.waitForExistence(timeout: 30), "the row 「\(Self.bannerText)」 (first launch)")
        guard let close = rowButton(first, Self.closeLabel, beside: banner) else {
            first.terminate()
            XCTFail("the × (「\(Self.closeLabel)」) in the row")
            return
        }
        close.tap()
        let gone = waitUntil(timeout: 5) { !banner.exists }
        log("first launch: × tapped, row=\(gone ? "gone" : "still there")")
        XCTAssertTrue(gone, "× takes the row away")
        // The mark goes to the defaults' daemon at once; a moment before the app is ended.
        Thread.sleep(forTimeInterval: 1)
        first.terminate()

        let second = launch(seenArgument: false)
        defer { second.terminate() }
        let cloud = second.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Self.cloudPrefix)).firstMatch
        XCTAssertTrue(cloud.waitForExistence(timeout: 30), "the screen is up (☁)")
        let again = labelled(second, Self.bannerText)
        let came = waitUntil(timeout: 3) { again.exists }
        log("second launch (no -termsNotice20270215Seen): row=\(came ? "back" : "not there")")
        keepScreenshot(second, "terms notice — after the relaunch")
        XCTAssertFalse(came, "the row stays closed after a relaunch (the mark this device kept)")
    }

    // MARK: - Steps

    /// The app in screenshot mode on 2026-10's month page with the notice forced, in Japanese; `seenArgument` adds
    /// `-termsNotice20270215Seen NO` (the arguments' domain), so no earlier mark is read.
    private func launch(seenArgument: Bool) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        var arguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-probe", "--screenshot-notice",
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
        ]
        if seenArgument {
            arguments += ["-termsNotice20270215Seen", "NO"]
        }
        app.launchArguments = arguments
        app.launch()
        return app
    }

    /// The element of any type whose name is exactly `label`.
    private func labelled(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    /// The button named `label` on the row of `row` (its middle within the row's height, to the right of its text), so
    /// another 「閉じる」 elsewhere on the screen is never taken for the row's ×.
    private func rowButton(_ app: XCUIApplication, _ label: String, beside row: XCUIElement) -> XCUIElement? {
        let frame = row.frame
        return buttons(app, label).first { button in
            let mid = button.frame.midY
            return mid >= frame.minY - 12 && mid <= frame.maxY + 12 && button.frame.minX >= frame.midX
        }
    }

    /// Every button named `label` that is there now.
    private func buttons(_ app: XCUIApplication, _ label: String) -> [XCUIElement] {
        let query = app.buttons.matching(NSPredicate(format: "label == %@", label))
        return (0..<query.count).map { query.element(boundBy: $0) }.filter { $0.exists }
    }

    /// The sheet's 「閉じる」 (in its navigation bar): the one that can be tapped (the screen under the sheet cannot).
    private func sheetClose(_ app: XCUIApplication) -> XCUIElement? {
        buttons(app, Self.closeLabel).first { $0.isHittable }
    }

    /// Whether `condition` held within `timeout` (polled every 0.2 s), read once more after the deadline.
    private func waitUntil(timeout: TimeInterval, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: 0.2)
        }
        return condition()
    }

    private func text(_ rect: CGRect) -> String {
        String(format: "%.1f,%.1f,%.1f,%.1f", rect.minX, rect.minY, rect.width, rect.height)
    }

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func log(_ line: String) {
        print("terms notice UI: \(line)")
        NSLog("terms notice UI: %@", line)
    }
}
