import UIKit
import XCTest

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §5.5, §3.4, §6.1; 0j-11, 0j-14): the header's ☁ and ⚙ on the real screen of an iPhone
/// (build.yml's ui-tests, iPhone 17), in screenshot mode on 2026-10's month page with `--screenshot-probe` (every toast then
/// stays 20 s, so a slow simulator cannot miss it), in Japanese and in portrait, one launch a test, every step a
/// `sync tap UI:` line (the ui-tests grep is C's, §6.1):
///
/// - `testTheCloudSyncsWithoutOpeningTheSettings`: a tap on ☁ (the button whose name starts with 「同期」, as the frozen
///   HeaderRoomUITests finds it) shows the toast 「同期済み」 (`sync.status.synced`) within 3 s, and the settings sheet (its
///   「完了」, `settings.done`) does not come, neither then nor in the 2 s after. ☁'s name is 「同期: 保存済み」 before and after
///   (C6; in screenshot mode `ForegroundPacer.header(for:)` is the status's header, 0j-12).
/// - `testTheGearOpensTheSettings`: a tap on ⚙ (「設定」, `header.settings.spoken`) opens the settings sheet, which 「完了」
///   closes.
///
/// What screenshot mode lets this test see (§3.4, §2.1): its engine is `SyncEngine.screenshotDemo` (`.synced`, inert: `syncNow`
/// does nothing) and the app passes `engineLive: SyncEngine.usesCloudKit`, false here, so the tap is
/// `ManualSync.tapAction(status: .synced, …)` → `.syncNow` → `ManualSync.run`, which comes back at once with `reached` true →
/// 「同期済み」 (1.4.4's tap opened the settings instead). What it cannot see, and where that is checked: ☁ opening the settings
/// without iCloud or with another account (`.localOnly`, `.accountMismatch`: the screenshot engine is always `.synced`, and its
/// status is the frozen engine's, so no launch argument can change it; ManualSyncTests C1), the server's wait (「同期中…」:
/// `ServerWait` is written only by `CloudKitDatabase.map`, which screenshot mode never reaches; C1, C8), a tap while a round
/// runs (C1, C7), the pacer's smoothing of ☁ (H1–H5) and a real sync (the owner's table, §9). Everything is found by the
/// labels the app shows today (no accessibility identifier, none for S to add). The waits read once more after their deadline
/// (docs/R1_4_1.md's lesson: a condition met just at the deadline is not a failure).
@MainActor
final class SyncTapUITests: XCTestCase {
    /// Every name of ☁ starts so (`header.sync.spoken` 「同期: %@」; HeaderRoomUITests reads it the same way).
    private static let cloudPrefix = "同期"
    /// ☁'s name in screenshot mode (`.synced` → `sync.header.saved`), as PaperFitTests reads it.
    private static let cloudName = "同期: 保存済み"
    /// ⚙ (`header.settings.spoken`).
    private static let settingsLabel = "設定"
    /// The settings sheet's close button (`settings.done`); while it is there, the sheet is up.
    private static let doneLabel = "完了"
    /// The toast after a round that reached iCloud, and screenshot mode's (`sync.status.synced`).
    private static let syncedToast = "同期済み"
    /// The toast of a round that did not reach iCloud or of the server's wait (`sync.status.syncing`); only logged here.
    private static let syncingToast = "同期中…"
    /// §5.5: the toast comes within 3 s of the tap.
    private static let toastWithin: TimeInterval = 3
    /// After the toast, how long the test still watches for the settings sheet (its slide-up is about 0.35 s).
    private static let sheetWatch: TimeInterval = 2

    func testTheCloudSyncsWithoutOpeningTheSettings() {
        continueAfterFailure = false
        let app = launch()
        defer { app.terminate() }
        let cloud = cloudButton(app)
        XCTAssertTrue(cloud.waitForExistence(timeout: 30), "the header's ☁ (a button named 「\(Self.cloudPrefix)…」)")
        let done = app.buttons[Self.doneLabel]
        let synced = labelled(app, Self.syncedToast)
        let syncing = labelled(app, Self.syncingToast)
        log("start: ☁ \"\(cloud.label)\" at \(text(cloud.frame)), hittable \(cloud.isHittable); "
            + "settings=\(done.exists ? "open" : "closed"), toast=\(synced.exists ? "「\(Self.syncedToast)」" : "none")")
        XCTAssertFalse(done.exists, "no settings sheet before the tap")
        XCTAssertFalse(synced.exists, "no 「\(Self.syncedToast)」 before the tap")
        XCTAssertEqual(cloud.label, Self.cloudName, "☁'s name before the tap")

        let tapped = Date()
        cloud.tap()
        let came = waitUntil(timeout: Self.toastWithin) { synced.exists || syncing.exists || done.exists }
        let seconds = Date().timeIntervalSince(tapped)
        let toastShown = synced.exists
        let sheetShown = done.exists
        let toast = toastShown
            ? "「\(synced.label)」 at \(text(synced.frame))"
            : (syncing.exists ? "「\(syncing.label)」 at \(text(syncing.frame)) (not 「\(Self.syncedToast)」)" : "none")
        log("☁ tapped: \(came ? "something came" : "nothing came") within \(String(format: "%.1f", seconds)) s; "
            + "toast=\(toast), settings=\(sheetShown ? "open" : "closed")")
        keepScreenshot(app, "sync tap — after ☁")
        XCTAssertFalse(sheetShown, "☁ opened the settings (1.4.4's tap) instead of syncing")
        XCTAssertTrue(toastShown, "the toast 「\(Self.syncedToast)」 within \(Int(Self.toastWithin)) s of the tap (toast=\(toast))")

        let opened = waitUntil(timeout: Self.sheetWatch) { done.exists }
        log("\(Int(Self.sheetWatch)) s on: settings=\(opened ? "open" : "closed"), toast=\(synced.exists ? "shown" : "gone"), "
            + "☁ \"\(cloud.label)\"")
        if opened { keepScreenshot(app, "sync tap — the settings came after the toast") }
        XCTAssertFalse(opened, "no settings sheet in the \(Int(Self.sheetWatch)) s after the toast")
        XCTAssertEqual(cloud.label, Self.cloudName, "☁'s name after the tap")
    }

    func testTheGearOpensTheSettings() {
        continueAfterFailure = false
        let app = launch()
        defer { app.terminate() }
        let gear = app.buttons[Self.settingsLabel]
        XCTAssertTrue(gear.waitForExistence(timeout: 30), "the header's ⚙ (「\(Self.settingsLabel)」)")
        let done = app.buttons[Self.doneLabel]
        let cloud = cloudButton(app)
        log("start: ⚙ at \(text(gear.frame)), hittable \(gear.isHittable); ☁ \"\(cloud.exists ? cloud.label : "-")\"; "
            + "settings=\(done.exists ? "open" : "closed")")
        XCTAssertFalse(done.exists, "no settings sheet before the tap")

        gear.tap()
        let opened = waitUntil(timeout: 10) { done.exists }
        log("⚙ tapped: settings=\(opened ? "open, 「\(Self.doneLabel)」 at \(text(done.frame))" : "closed")")
        keepScreenshot(app, "sync tap — after ⚙")
        XCTAssertTrue(opened, "⚙ opened the settings sheet (its 「\(Self.doneLabel)」)")

        done.tap()
        let closed = waitUntil(timeout: 10) { !done.exists }
        log("「\(Self.doneLabel)」 tapped: settings=\(closed ? "closed" : "open")")
        XCTAssertTrue(closed, "「\(Self.doneLabel)」 closed the settings")
    }

    // MARK: - Steps

    /// The app in screenshot mode on 2026-10's month page (its default page), with the probe's 20 s toasts, in Japanese.
    private func launch() -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-probe",
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
        ]
        app.launch()
        return app
    }

    /// ☁: the button whose name starts with 「同期」 (the frozen HeaderRoomUITests:62 finds it so).
    private func cloudButton(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", Self.cloudPrefix)).firstMatch
    }

    /// The element of any type whose name is exactly `label` (a toast is one element of its whole text, `ToastView`).
    private func labelled(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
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
        print("sync tap UI: \(line)")
        NSLog("sync tap UI: %@", line)
    }
}
