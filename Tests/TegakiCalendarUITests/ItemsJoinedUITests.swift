import UIKit
import XCTest

/// 1.8 (docs/R1_8_CONTRACT.md §5.5, 0r-134): a finger's long press on a pasted photo where an iPad is held most, on its side with the pages
/// joined. `ItemsUITests` (1.7, frozen) presses in portrait on the one page. The 13-inch iPad's step "Items UI on an iPad (1.7)" runs this
/// after those (`tools/ci/items-ipad.sh`); on an iPhone it skips itself.
///
/// The month and the day of 2028-02 with `--screenshot-items` and `--screenshot-span on`, in Japanese, 「指でも書く」 off: 0.6 s on the photo
/// (the app's press is 0.5 s) → its four corner handles, on its corners; a tap away from it → no handle; the same press → the handles
/// again. The day's photo lies under the 10:00 box from its middle down, so it is pressed near its top. After the Apple Pencil:
/// `ItemPressAfterPencilTests` (XCUITest has no Pencil). The steps are `items UI:` lines; a photo is kept only when the test fails.
@MainActor
final class ItemsJoinedUITests: XCTestCase {
    private let corners = ["item.handle.tl", "item.handle.tr", "item.handle.bl", "item.handle.br"]

    override func tearDown() async throws {
        XCUIDevice.shared.orientation = .portrait
    }

    func testALongPressSelectsAPhotoOnTheJoinedPagesOnTheSide() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad, "the iPad's form (§5.5)")
        for (page, id, offset) in [("month", "item.17a00000-0000-4000-8000-000000000002", "0,380"), ("day", "item.17a00000-0000-4000-8000-000000000021", "0,700")] {
            XCUIDevice.shared.orientation = .landscapeLeft
            let app = XCUIApplication()
            app.launchArguments = [
                "--screenshot-mode", "--screenshot-month", "2028-02", "--screenshot-page", page, "--screenshot-items", page, "--screenshot-span", "on",
                "--screenshot-offset", offset, "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP", "-allowFingerDrawing", "NO", "-allowFingerDrawingChosen", "YES",
            ]
            app.launch()
            defer { app.terminate() }
            let photo = element(app, id)
            guard photo.waitForExistence(timeout: 30), let frame = atRest(photo),
                  let paper = app.scrollViews.allElementsBoundByIndex.filter(\.exists).map(\.frame).max(by: { $0.width * $0.height < $1.width * $1.height }) else {
                keepScreenshot(app, "\(page): no photo")
                return XCTFail("\(page): the photo and the paper\n\(app.debugDescription)")
            }
            let screen = app.windows.firstMatch.frame, state = element(app, "span.state")
            let window = state.exists ? [state.value as? String, state.label].compactMap { $0 }.joined(separator: " ") : "no span.state"
            log("\(page) joined: the photo at \(frame), the paper at \(paper) of \(screen), \(window)")
            XCTAssertGreaterThan(screen.width, screen.height, "\(page): the iPad lies on its side")
            XCTAssertTrue(window.contains("path=span"), "\(page): the pages are joined (\(window))")
            let place = CGPoint(x: frame.midX, y: frame.minY + frame.height * 0.25), away = CGPoint(x: paper.midX, y: paper.maxY - 60)
            XCTAssertTrue(paper.contains(place) && !frame.insetBy(dx: -40, dy: -40).contains(away), "\(page): the photo is on the screen, the paper's foot is free")
            XCTAssertEqual(shown(app)?.count, 0, "\(page): no handle before the press")
            for time in ["first", "second"] {
                at(app, place).press(forDuration: 0.6)
                // The look that saw the four is the one that is measured: an untouched selection goes 10 s after the press
                // (`PaperItemDragController.selectionTimeout`), and run 52743034137's iPad came to a second look later than that.
                var handles: [String: CGRect] = [:]
                _ = wait {
                    handles = self.shown(app) ?? handles
                    return handles.count == 4
                }
                log("\(page) joined, \(time) press: handles \(handles.keys.sorted())")
                guard handles.count == 4, let first = handles["item.handle.tl"], let last = handles["item.handle.br"] else {
                    keepScreenshot(app, "\(page): the \(time) press")
                    return XCTFail("\(page): the four handles after the \(time) press (\(handles.keys.sorted()))")
                }
                for (handle, corner, side) in [(first.midX, frame.minX, "left"), (first.midY, frame.minY, "top"), (last.midX, frame.maxX, "right"),
                                               (last.midY, frame.maxY, "bottom")] {
                    XCTAssertEqual(handle, corner, accuracy: 2, "\(page): on the photo's corners (\(side))")
                }
                at(app, away).tap()
                let tapped = Date()
                XCTAssertTrue(wait { self.shown(app)?.isEmpty == true }, "\(page): a tap away from the photo clears the selection")
                log("\(page) joined, \(time) press: no handle \(String(format: "%.1f", Date().timeIntervalSince(tapped))) s after the tap away")
            }
        }
    }

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// The handles shown now, by their names, from ONE look at the whole app (a `snapshot()`): asked one by one, with `exists`
    /// and `frame` apart, four handles took 4 to 7 s on a slow runner, and a handle that went between the two failed the test by
    /// itself. nil when the app did not answer the look (that says nothing about the handles).
    private func shown(_ app: XCUIApplication) -> [String: CGRect]? {
        guard let root = try? app.snapshot() else { return nil }
        var found: [String: CGRect] = [:], left: [XCUIElementSnapshot] = [root]
        while let next = left.popLast() {
            if corners.contains(next.identifier) { found[next.identifier] = next.frame }
            left += next.children
        }
        return found
    }

    /// The element's frame once two looks agree (the paper came to rest); nil after 30 s.
    private func atRest(_ element: XCUIElement) -> CGRect? {
        var last: CGRect?
        return wait(30) {
            let now = element.frame
            defer { last = now }
            return now == last && now.width > 0
        } ? last : nil
    }

    private func wait(_ timeout: TimeInterval = 8, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: 0.35)
        }
        return condition()
    }

    private func at(_ app: XCUIApplication, _ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "items joined " + name
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
    }

    private func log(_ line: String) {
        print("items UI: \(line)")
        NSLog("items UI: %@", line)
    }
}
