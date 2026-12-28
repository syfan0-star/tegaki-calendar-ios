import UIKit
import XCTest

/// 1.7 (docs/R1_7_CONTRACT.md §6.4, §6.5, §3.15): two new photos of the pasted items on the iPhone Duo's narrow and wide
/// screens, for the lead's eye (a label's words not cut in the narrow width, a photo's white edge seen): the outer screen's
/// month (`--screenshot-items month`) and the inner screen's day (`--screenshot-items day` on the day page). The app runs in
/// its screenshot mode (no onboarding, no EventKit, nothing saved; 2028-02, the day 2028-02-07) in Japanese, portrait.
///
/// Only on the Duo, in the same way as DuoLayoutUITests: `TEGAKI_DEVICE=duo` (xcodebuild hands `TEST_RUNNER_TEGAKI_DEVICE=duo`
/// to the runner without its prefix; duo.yml's duo-shots sets it). Anywhere else — build.yml's job "UI tests (iPhone)" on the
/// iPhone 17, an iPad — both tests skip (`XCTSkip`), counted with the skipped ones there (§5.6). On the Duo, the inner
/// screen's test runs only in the run with the inner screen open (`TEGAKI_DUO_INNER=1`, paths 1 and 2) and the outer screen's
/// only in the other run (DuoLayoutUITests' header, §4.2 of docs/M7D_CONTRACT.md): on path 3 (the outer screen only) one
/// runs and one skips.
///
/// Each test waits for the items' elements (`item.<id>`, the photo read 「写真」 once its picture is there), checks the window
/// is on its screen's side of `wideShortSide` (600 pt) and keeps one photo of the screen (`keepAlways`). The steps are the
/// `duo items UI:` lines.
@MainActor
final class DuoItemsUITests: XCTestCase {
    /// The Duo's two screens.
    private enum Screen: String {
        case outer, inner
    }

    /// `WindowClass.wideShortSide` (pt): the least short side of a wide window.
    private static let wideShortSide: CGFloat = 600
    /// The month's second photo and its first label (`ScreenshotItems.ID`), the day's photo and its label below 24:00.
    private static let monthPhoto = "item.17a00000-0000-4000-8000-000000000002"
    private static let monthLabel = "item.17a00000-0000-4000-8000-000000000004"
    private static let dayPhoto = "item.17a00000-0000-4000-8000-000000000021"
    private static let dayLabel = "item.17a00000-0000-4000-8000-000000000023"
    /// spoken.item.photo and spoken.item.notArrived.
    private static let photoLabel = "写真"
    private static let notArrived = "、まだ届いていません"

    // MARK: - Tests

    /// The outer screen (narrow): the month with its photos, PDF and labels.
    func testOuterMonthItems() throws {
        try requireScreen(.outer)
        continueAfterFailure = true
        let name = "outer month items"
        let app = launch(["--screenshot-month", "2028-02", "--screenshot-page", "month", "--screenshot-items", "month"], name)
        defer { app.terminate() }
        guard waitForItems(app, photo: Self.monthPhoto, label: Self.monthLabel, name) else { return }
        checkWindow(app, .outer, name)
        keepScreenshot(app, "duo items \(name)")
        log("\(name): OK")
    }

    /// The inner screen (wide; paths 1 and 2 only): the day with its photo under the 打合せ box, its PDF and labels.
    func testInnerDayItems() throws {
        try requireScreen(.inner)
        continueAfterFailure = true
        let name = "inner day items"
        let app = launch(["--screenshot-month", "2028-02", "--screenshot-page", "day", "--screenshot-items", "day"], name)
        defer { app.terminate() }
        guard waitForItems(app, photo: Self.dayPhoto, label: Self.dayLabel, name) else { return }
        checkWindow(app, .inner, name)
        keepScreenshot(app, "duo items \(name)")
        log("\(name): OK")
    }

    // MARK: - The screen

    /// The screen this run is on; skips off the Duo.
    private func currentScreen() throws -> Screen {
        let environment = ProcessInfo.processInfo.environment
        guard environment["TEGAKI_DEVICE"] == "duo" else {
            throw XCTSkip("the iPhone Duo's tests (TEST_RUNNER_TEGAKI_DEVICE=duo, duo.yml)")
        }
        return environment["TEGAKI_DUO_INNER"] == "1" ? .inner : .outer
    }

    /// Skips unless this run is on `screen`.
    private func requireScreen(_ screen: Screen) throws {
        let now = try currentScreen()
        guard now == screen else {
            throw XCTSkip("a test of the \(screen.rawValue) screen; this run is on the \(now.rawValue) one (TEGAKI_DUO_INNER)")
        }
    }

    /// The app's window is on its screen's side of `wideShortSide`: the outer screen not wide, the inner wide.
    private func checkWindow(_ app: XCUIApplication, _ screen: Screen, _ name: String) {
        let window = app.windows.firstMatch.frame
        let short = min(window.width, window.height)
        log("\(name): window \(window) (short side \(short), \(screen.rawValue) screen)")
        XCTAssertGreaterThan(short, 0, "\(name): the window")
        switch screen {
        case .outer:
            XCTAssertLessThan(short, Self.wideShortSide, "\(name): the outer screen's window is not wide")
        case .inner:
            XCTAssertGreaterThanOrEqual(short, Self.wideShortSide, "\(name): the inner screen's window is wide")
        }
    }

    // MARK: - The items

    /// The photo's and the label's elements, the photo read 「写真」 once its picture is there (at most 15 s more); false
    /// (failed, with the tree) when an element is not there.
    private func waitForItems(_ app: XCUIApplication, photo: String, label: String, _ name: String) -> Bool {
        let photoElement = element(app, photo)
        let labelElement = element(app, label)
        guard photoElement.waitForExistence(timeout: 30), labelElement.waitForExistence(timeout: 10) else {
            XCTFail("\(name): the items' elements \(photo) and \(label). Elements:\n\(app.debugDescription)")
            return false
        }
        var read = photoElement.label
        let deadline = Date().addingTimeInterval(15)
        while read.hasSuffix(Self.notArrived), Date() < deadline {
            Thread.sleep(forTimeInterval: 0.5)
            read = photoElement.label
        }
        log("\(name): the photo reads 「\(read)」 at \(photoElement.frame); the label 「\(labelElement.label)」 at \(labelElement.frame)")
        XCTAssertEqual(read, Self.photoLabel, "\(name): the photo's picture is there (「写真」)")
        // The screen settles (the pictures drawn) before the photo.
        Thread.sleep(forTimeInterval: 1)
        return true
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", identifier)).firstMatch
    }

    // MARK: - Launching, photos, logs

    private func launch(_ arguments: [String], _ name: String) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode"] + arguments + ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()
        log("\(name): launched \(arguments.joined(separator: " "))")
        return app
    }

    /// The photo for the lead's eye, kept whatever the result (as DuoLayoutUITests').
    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func log(_ line: String) {
        print("duo items UI: \(line)")
        NSLog("duo items UI: %@", line)
    }
}
