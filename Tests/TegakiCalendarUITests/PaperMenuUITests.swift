import PencilKit
import UIKit
import XCTest

/// 1.9: PencilKit's own menu 「すべてを選択」「空白を挿入」 and the paper. iPad, 「指でも書く」 off (its default there).
/// A finger's tap on the empty paper brings no menu (day, week, month). Red in 1.8 on each of the three pages.
/// While strokes copied in another app lie on the clipboard it does, for its 「ペースト」; the other app is this runner.
/// A click of a mouse or a trackpad still brings it, as in 1.8. Read only nothing does.
/// The demo's pages, never `--screenshot-empty`: over a page without a line PencilKit has no row to show, so the test would be green in 1.8 too.
@MainActor
final class PaperMenuUITests: XCTestCase {
    private let menuWords = ["すべてを選択", "空白を挿入", "ペースト"]

    override func tearDown() async throws { UIPasteboard.general.items = [] }

    func testATapOnTheEmptyPaperBringsNoMenu() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        UIPasteboard.general.string = "text"
        for page in ["day", "week", "month"] {
            let app = launch(page), canvas = canvas(app)
            XCTAssertTrue(canvas.waitForExistence(timeout: 60), page)
            Thread.sleep(forTimeInterval: 1.5)
            let before = value(canvas, "page"), ink = value(canvas, "ink")
            XCTAssertGreaterThan(Int(ink) ?? 0, 0, "\(page): the page has ink (else there is no menu to come)")
            // Below the events: the evening of the day and the week, the month's memo.
            canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.88)).tap()
            // Quiet: a question to the screen holds the app's main thread, and the menu with it (`ItemsUITests`, test 8).
            Thread.sleep(forTimeInterval: 3)
            XCTAssertEqual(menu(app).count, 0, "\(page): PencilKit's menu")
            XCTAssertEqual(value(canvas, "page"), before, "\(page): the tap opened nothing")
            XCTAssertEqual(value(canvas, "ink"), ink, "\(page): and wrote nothing")
            app.terminate()
        }
    }

    /// The way in for strokes of another app by finger. Red when the menu is held back whatever lies on the clipboard. What is copied next while
    /// our page stays in front (an app beside it) counts from the next tap on.
    func testATapBringsTheMenuWhileStrokesLieOnTheClipboard() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        for page in ["day", "week", "month"] {
            UIPasteboard.general.setItems([[PKAppleDrawingTypeIdentifier as String: Self.strokes]])
            let app = launch(page), canvas = canvas(app)
            XCTAssertTrue(canvas.waitForExistence(timeout: 60), page)
            Thread.sleep(forTimeInterval: 1.5)
            let before = value(canvas, "page"), place = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.88))
            place.tap()
            Thread.sleep(forTimeInterval: 3)
            XCTAssertTrue(menu(app).matching(NSPredicate(format: "label == %@", menuWords[2])).firstMatch.exists, "\(page): strokes lie there, the menu has its paste")
            XCTAssertEqual(value(canvas, "page"), before, "\(page): the tap opened nothing")
            UIPasteboard.general.string = "text"
            // The first tap puts the open menu away, the second is a tap on the empty paper.
            place.tap()
            Thread.sleep(forTimeInterval: 1.5)
            place.tap()
            Thread.sleep(forTimeInterval: 3)
            XCTAssertEqual(menu(app).count, 0, "\(page): text lies there, no menu")
            app.terminate()
        }
    }

    /// Read only (no subscription, no trial), strokes of another app on the clipboard: neither a finger nor a click of either button brings the menu,
    /// and ⌘V after them writes nothing. Red in 1.8 by each of the three.
    func testReadOnlyNothingComesOntoThePage() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        for page in ["day", "month"] {
            UIPasteboard.general.setItems([[PKAppleDrawingTypeIdentifier as String: Self.strokes]])
            let app = launch(page, .portrait, ["--screenshot-readonly"]), canvas = canvas(app)
            XCTAssertTrue(canvas.waitForExistence(timeout: 60), page)
            Thread.sleep(forTimeInterval: 1.5)
            let before = value(canvas, "page"), ink = value(canvas, "ink"), place = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.88))
            XCTAssertGreaterThan(Int(ink) ?? 0, 0, "\(page): the page has ink (else there is no menu to come)")
            var ways = [("a finger", { place.tap() })]
            if XCUIDevice.shared.supportsPointerInteraction { ways += [("a click", { place.click() }), ("the second button", { place.rightClick() })] }
            for (way, act) in ways {
                act()
                Thread.sleep(forTimeInterval: 3)
                XCTAssertEqual(menu(app).count, 0, "\(page), \(way): PencilKit's menu")
                app.typeKey("v", modifierFlags: .command)
                Thread.sleep(forTimeInterval: 2)
                XCTAssertEqual(value(canvas, "ink"), ink, "\(page), \(way), then ⌘V: a line came")
            }
            XCTAssertEqual(value(canvas, "page"), before, "\(page): and nothing opened")
            app.terminate()
        }
    }

    /// The same with a subscription or in the trial: ⌘V after a click writes the line, as in 1.8. The first ⌘V for strokes of another app brings
    /// nothing on a simulator, the second does (27.2, 1.8 the same); 「ペースト」 of the menu is not tried, it brings none there.
    func testASubscribersPasteWrites() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad && XCUIDevice.shared.supportsPointerInteraction)
        UIPasteboard.general.setItems([[PKAppleDrawingTypeIdentifier as String: Self.strokes]])
        let app = launch("day"), canvas = canvas(app)
        XCTAssertTrue(canvas.waitForExistence(timeout: 60))
        Thread.sleep(forTimeInterval: 1.5)
        let ink = Int(value(canvas, "ink")) ?? -1
        canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.88)).click()
        Thread.sleep(forTimeInterval: 2)
        for _ in 0..<3 where Int(value(canvas, "ink")) == ink {
            app.typeKey("v", modifierFlags: .command)
            Thread.sleep(forTimeInterval: 3)
        }
        XCTAssertEqual(Int(value(canvas, "ink")), ink + 1)
        app.terminate()
    }

    /// The choice of 1.9: a click keeps the menu, whatever lies on the clipboard. Its 「すべてを選択」 brings the
    /// keyboard's notice, whose size comes back inside the layout pass (`InkCanvasLayoutAgainTests`): on its side, deep in the memo and off the
    /// middle of the page, the paper stays where it is. Red in 1.8 (the zoom falls to a third), and red across with y alone put back.
    func testAClickBringsTheMenuAndSelectAllLeavesThePaper() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad && XCUIDevice.shared.supportsPointerInteraction)
        defer { XCUIDevice.shared.orientation = .portrait }
        for page in ["day", "week"] {
            let app = launch(page, .landscapeLeft, ["--screenshot-offset", page == "day" ? "0,4000" : "0,3500"]), canvas = canvas(app)
            XCTAssertTrue(canvas.waitForExistence(timeout: 60), page)
            Thread.sleep(forTimeInterval: 1.5)
            let before = place(canvas)
            canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.88)).click()
            Thread.sleep(forTimeInterval: 2)
            let row = menu(app).matching(NSPredicate(format: "label == %@", menuWords[0])).firstMatch
            guard row.exists else {
                XCTFail("\(page): a click brings PencilKit's menu")
                continue
            }
            row.tap()
            Thread.sleep(forTimeInterval: 2)
            let after = place(canvas)
            XCTAssertEqual(after.zoom, before.zoom, accuracy: 0.0005, "\(page): the zoom")
            XCTAssertEqual(after.x, before.x, accuracy: 1, "\(page): the place across")
            XCTAssertEqual(after.y, before.y, accuracy: 1, "\(page): and down")
            app.terminate()
        }
    }

    /// One line, as a drawing's data.
    private static let strokes: Data = {
        let points = (0...20).map {
            PKStrokePoint(location: CGPoint(x: 100 + 5 * $0, y: 200), timeOffset: 0, size: CGSize(width: 6, height: 6), opacity: 1, force: 1, azimuth: 0, altitude: 1)
        }
        let path = PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 0))
        return PKDrawing(strokes: [PKStroke(ink: PKInk(.pen, color: .black), path: path)]).dataRepresentation()
    }()

    private func place(_ canvas: XCUIElement) -> (zoom: Double, x: Double, y: Double) {
        func number(_ key: String) -> Double { Double(value(canvas, key)) ?? -1 }
        return (number("zoom"), number("ox"), number("oy"))
    }

    private func launch(_ page: String, _ orientation: UIDeviceOrientation = .portrait, _ more: [String] = []) -> XCUIApplication {
        XCUIDevice.shared.orientation = orientation
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", page, "--screenshot-span", "on",
                               "--screenshot-probe", "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
                               "-allowFingerDrawing", "NO", "-allowFingerDrawingChosen", "YES"] + more
        app.launch()
        return app
    }

    private func canvas(_ app: XCUIApplication) -> XCUIElement { app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch }

    private func menu(_ app: XCUIApplication) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", menuWords))
    }

    private func value(_ canvas: XCUIElement, _ key: String) -> String {
        (canvas.value as? String ?? "").split(separator: ";").first { $0.hasPrefix(key + "=") }.map { String($0.dropFirst(key.count + 1)) } ?? "-"
    }
}
