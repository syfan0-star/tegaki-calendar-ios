import ObjectiveC
import UIKit
import XCTest

/// 1.7 (the wide erase; the owner's report: 「広範囲を消しゴムで消そうとしても消えない事が有る」): one sweep of the eraser over all of a
/// page's lines takes them, however many, and they stay gone. The touches go through UIKit and the real PencilKit (a finger with
/// 「指でも書く」): PencilKit hands over what the whole touch erased in one change after the lift, which the unit tests only stand
/// in for (`InkCanvasEraserWayTests`). Before 1.7 these 24 lines came back 0.3 s after they went, on every kind of page.
///
/// The app runs in its screenshot mode on joined pages (`--screenshot-span on`), an empty page, nothing saved, with the canvas's
/// probe (`InkCanvasView.Coordinator.probeValue()`): `ink` the ledger's live lines, `pk` the lines PencilKit shows. The lines are
/// drawn with the real pen by XCTest's own event synthesiser (24 touches in one event; the way of `EraserAndBelowDayUITests`, whose
/// copy is private), the sweep is a plain public drag.
@MainActor
final class WideEraseUITests: XCTestCase {
    func testOneSweepTakesAllLinesOfTheDay() throws { try sweep(page: "day") }
    func testOneSweepTakesAllLinesOfTheWeek() throws { try sweep(page: "week") }
    func testOneSweepTakesAllLinesOfTheMonth() throws { try sweep(page: "month") }
    func testOneSweepTakesAllLinesOfTheYear() throws { try sweep(page: "year") }

    /// The lines stand over a photo and a text label (the row of the 24th of `--screenshot-items month`, its photo and the label two days
    /// on): the sweep, ↶ and ↷ are the lines' alone. The photo and the label stay where they are, nothing opens and nothing is selected.
    func testOneSweepOverAPhotoAndALabelTakesTheLinesOnly() throws {
        let ids = ["item.17a00000-0000-4000-8000-000000000002", "item.17a00000-0000-4000-8000-000000000005"]
        func items(_ app: XCUIApplication) -> [XCUIElement] { ids.map { app.descendants(matching: .any).matching(identifier: $0).firstMatch } }
        var before: [CGRect] = []
        try sweep(page: "month", month: "2028-02", extra: ["--screenshot-items", "month"], over: { app in
            for item in items(app) { XCTAssertTrue(item.waitForExistence(timeout: 30), "month: \(item)") }
            before = items(app).map(\.frame)
            return CGPoint(x: (before[0].midX + before[1].midX) / 2, y: before[1].midY)
        }, after: { app, step in
            XCTAssertEqual(items(app).map { $0.exists ? $0.frame : .null }, before, "month: the photo and the label stay, \(step)")
            XCTAssertFalse(app.descendants(matching: .any).matching(identifier: "item.preview").firstMatch.exists, "month: no big view, \(step)")
            XCTAssertEqual(app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'item.handle.'")).count, 0, "month: nothing selected, \(step)")
        })
    }

    /// One line over a photo and a short stroke of the eraser across it (30 pt; UIKit takes up to about 45 pt for a tap): the line goes and
    /// stays gone, and the photo does not open. Before 1.7's `PaperTapRecognizer` the photo opened and the line came back. A tap with the
    /// eraser still opens the photo.
    func testAShortStrokeOverAPhotoErasesAndOpensNothing() throws {
        continueAfterFailure = false
        if let missing = TouchSynthesizer.missing { throw XCTSkip("XCTest's event synthesiser is missing \(missing)") }
        let app = launch(page: "week", month: "2028-02", extra: ["--screenshot-items", "week"])
        let canvas = app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
        let photo = app.descendants(matching: .any).matching(identifier: "item.17a00000-0000-4000-8000-000000000011").firstMatch
        let big = app.descendants(matching: .any).matching(identifier: "item.preview").firstMatch
        XCTAssertTrue(photo.waitForExistence(timeout: 60), "the week's photo")
        XCTAssertTrue(wait(canvas, 20) { $0("page").hasPrefix("span") && $0("ink") == "0" }, "joined pages, no line (\(raw(canvas)))")
        Thread.sleep(forTimeInterval: 1.5)

        let middle = CGPoint(x: photo.frame.midX, y: photo.frame.midY), origin = app.coordinate(withNormalizedOffset: .zero)
        app.buttons["ペン"].firstMatch.tap()
        try TouchSynthesizer.perform([.init(points: [CGPoint(x: middle.x, y: middle.y - half), CGPoint(x: middle.x, y: middle.y + half)], start: 0, duration: 0.2)],
                                     name: "a line over the photo", in: self)
        XCTAssertTrue(wait(canvas, 20) { $0("ink") == "1" }, "the line is drawn (\(raw(canvas)))")
        Thread.sleep(forTimeInterval: 0.8)

        app.buttons["消しゴム"].firstMatch.tap()
        origin.withOffset(CGVector(dx: middle.x - 15, dy: middle.y))
            .press(forDuration: 0.05, thenDragTo: origin.withOffset(CGVector(dx: middle.x + 15, dy: middle.y)), withVelocity: 100, thenHoldForDuration: 0.05)
        // Well after a tap would have opened the photo (it waits 0.35 s for the double tap).
        Thread.sleep(forTimeInterval: 2)
        print("wide-erase UI: a short stroke over a photo \(raw(canvas))")
        XCTAssertFalse(big.exists, "the photo does not open")
        XCTAssertTrue(wait(canvas, 5) { $0("ink") == "0" && $0("pk") == "0" }, "the line is gone and stays gone (\(raw(canvas)))")

        app.buttons["消しゴム"].firstMatch.tap()
        origin.withOffset(CGVector(dx: middle.x, dy: middle.y)).tap()
        XCTAssertTrue(big.waitForExistence(timeout: 15), "a tap with the eraser still opens the photo (\(raw(canvas)))")
    }

    /// 20 lines that are all of a page were enough for the loss.
    private let count = 24
    /// Between two lines (pt), and from a line's middle to its end: longer than a tap may move, or the week, month and year pages
    /// would take a line for a tap.
    private let gap: CGFloat = 9, half: CGFloat = 32

    /// `over`: the middle of the lines where it is not the page's own; `after`: what else holds after each step.
    private func sweep(page: String, month: String = "2026-10", extra: [String] = [], over: ((XCUIApplication) -> CGPoint)? = nil,
                       after: (XCUIApplication, String) -> Void = { _, _ in }) throws {
        continueAfterFailure = false
        if let missing = TouchSynthesizer.missing { throw XCTSkip("XCTest's event synthesiser is missing \(missing)") }
        let app = launch(page: page, month: month, extra: extra)
        let canvas = app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
        XCTAssertTrue(canvas.waitForExistence(timeout: 60), "\(page): the canvas's probe")
        XCTAssertTrue(wait(canvas, 20) { $0("page").hasPrefix("span") && $0("ink") == "0" }, "\(page): joined pages, no line (\(raw(canvas)))")
        Thread.sleep(forTimeInterval: 1.5)

        let frame = canvas.frame, room = gap * CGFloat(count - 1) / 2, place = over?(app) ?? CGPoint(x: frame.midX, y: frame.midY)
        // Beside the place asked for where the sweep would leave the canvas.
        let left = min(max(place.x, frame.minX + room + 20), frame.maxX - room - 20) - room, middle = place.y
        app.buttons["ペン"].firstMatch.tap()
        let lines = (0..<count).map { i -> TouchSynthesizer.Path in
            let x = left + gap * CGFloat(i)
            return .init(points: [CGPoint(x: x, y: middle - half), CGPoint(x: x, y: middle + half)], start: 0.45 * Double(i), duration: 0.2)
        }
        try TouchSynthesizer.perform(lines, name: "\(count) lines on the \(page)", in: self)
        XCTAssertTrue(wait(canvas, 20) { $0("ink") == "\(self.count)" && $0("pk") == "\(self.count)" }, "\(page): the lines are drawn (\(raw(canvas)))")
        Thread.sleep(forTimeInterval: 0.8) // The pen's settle wait (0.3 s) is over.

        app.buttons["消しゴム"].firstMatch.tap()
        let origin = app.coordinate(withNormalizedOffset: .zero)
        origin.withOffset(CGVector(dx: left - 14, dy: middle))
            .press(forDuration: 0.05, thenDragTo: origin.withOffset(CGVector(dx: left + gap * CGFloat(count - 1) + 14, dy: middle)),
                   withVelocity: 160, thenHoldForDuration: 0.05)
        // Well after the canvas would have put refused lines back (0.3 s after the lift).
        Thread.sleep(forTimeInterval: 2)
        print("wide-erase UI: \(page)\(extra.isEmpty ? "" : " over items") swept \(raw(canvas))")
        XCTAssertTrue(wait(canvas, 5) { $0("ink") == "0" && $0("pk") == "0" }, "\(page): every line the eraser went over is gone (\(raw(canvas)))")
        after(app, "after the sweep")

        // One sweep is one ↶, and one ↷.
        app.buttons["元に戻す"].firstMatch.tap()
        XCTAssertTrue(wait(canvas, 10) { $0("ink") == "\(self.count)" && $0("pk") == "\(self.count)" }, "\(page): ↶ brings all of them back (\(raw(canvas)))")
        after(app, "after ↶")
        app.buttons["やり直す"].firstMatch.tap()
        XCTAssertTrue(wait(canvas, 10) { $0("ink") == "0" && $0("pk") == "0" }, "\(page): ↷ takes them again (\(raw(canvas)))")
        after(app, "after ↷")
    }

    private func launch(page: String, month: String, extra: [String]) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode", "--screenshot-month", month, "--screenshot-page", page, "--screenshot-span", "on",
                               "--screenshot-empty", "--screenshot-probe", "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
                               "-allowFingerDrawing", "YES", "-allowFingerDrawingChosen", "YES"] + extra
        app.launch()
        return app
    }

    private func raw(_ canvas: XCUIElement) -> String { canvas.value as? String ?? "-" }

    /// Waits until the probe's values (asked by key) are as `until` wants them.
    private func wait(_ canvas: XCUIElement, _ timeout: TimeInterval, until: @escaping ((String) -> String) -> Bool) -> Bool {
        let end = Date().addingTimeInterval(timeout)
        repeat {
            let parts = raw(canvas).split(separator: ";")
            if until({ key in parts.first { $0.hasPrefix(key + "=") }.map { String($0.dropFirst(key.count + 1)) } ?? "-" }) { return true }
            Thread.sleep(forTimeInterval: 0.2)
        } while Date() < end
        return false
    }
}

/// `EraserAndBelowDayUITests`' way to XCTest's own event synthesiser (private there): several touches in one event at their own
/// times. Every class and selector is looked up at run time; the test skips itself when one is missing.
@MainActor
private enum TouchSynthesizer {
    struct Path {
        /// Screen points (portrait); the first is the touch-down.
        var points: [CGPoint]
        /// Seconds from the start of the event to the touch-down, and from there to the lift.
        var start: TimeInterval
        var duration: TimeInterval
    }

    private static let pathClass: AnyClass? = NSClassFromString("XCPointerEventPath")
    private static let recordClass: AnyClass? = NSClassFromString("XCSynthesizedEventRecord")
    private static let allocSelector = NSSelectorFromString("alloc")
    private static let touchInitSelector = NSSelectorFromString("initForTouchAtPoint:offset:")
    private static let moveSelector = NSSelectorFromString("moveToPoint:atOffset:")
    private static let liftSelector = NSSelectorFromString("liftUpAtOffset:")
    private static let recordInitSelector = NSSelectorFromString("initWithName:interfaceOrientation:")
    private static let addPathSelector = NSSelectorFromString("addPointerEventPath:")
    private static let synthesizerSelector = NSSelectorFromString("eventSynthesizer")
    private static let synthesizeSelector = NSSelectorFromString("synthesizeEvent:completion:")

    private typealias AllocIMP = @convention(c) (AnyClass, Selector) -> OpaquePointer?
    private typealias TouchInitIMP = @convention(c) (OpaquePointer, Selector, CGPoint, Double) -> OpaquePointer?
    private typealias MoveIMP = @convention(c) (OpaquePointer, Selector, CGPoint, Double) -> Void
    private typealias LiftIMP = @convention(c) (OpaquePointer, Selector, Double) -> Void
    private typealias RecordInitIMP = @convention(c) (OpaquePointer, Selector, OpaquePointer, Int) -> OpaquePointer?

    /// The first missing piece, or nil when everything is there.
    static var missing: String? {
        guard let pathClass else { return "XCPointerEventPath" }
        guard let recordClass else { return "XCSynthesizedEventRecord" }
        for selector in [touchInitSelector, moveSelector, liftSelector] where class_getInstanceMethod(pathClass, selector) == nil {
            return "XCPointerEventPath." + NSStringFromSelector(selector)
        }
        for selector in [recordInitSelector, addPathSelector] where class_getInstanceMethod(recordClass, selector) == nil {
            return "XCSynthesizedEventRecord." + NSStringFromSelector(selector)
        }
        guard let synthesizer = synthesizer() else { return "XCUIDevice.eventSynthesizer" }
        return synthesizer.responds(to: synthesizeSelector) ? nil : "synthesizeEvent:completion:"
    }

    private static func synthesizer() -> NSObject? {
        let device = XCUIDevice.shared
        guard device.responds(to: synthesizerSelector) else { return nil }
        return device.perform(synthesizerSelector)?.takeUnretainedValue() as? NSObject
    }

    /// Sends `paths` as one event and waits until XCTest says they were delivered.
    static func perform(_ paths: [Path], name: String, in testCase: XCTestCase, timeout: TimeInterval = 60) throws {
        guard let record = makeRecord(name: name), let synthesizer = synthesizer() else { throw XCTSkip("XCTest's event record could not be made") }
        for path in paths {
            guard let made = makePath(path) else { throw XCTSkip("XCTest's pointer path could not be made") }
            _ = record.perform(addPathSelector, with: made)
        }
        let delivered = XCTestExpectation(description: name)
        var failure: NSError?
        let completion: @convention(block) (ObjCBool, NSError?) -> Void = { _, error in
            failure = error
            delivered.fulfill()
        }
        _ = synthesizer.perform(synthesizeSelector, with: record, with: unsafeBitCast(completion, to: AnyObject.self))
        testCase.wait(for: [delivered], timeout: timeout)
        if let failure { XCTFail("synthesizing \(name) failed: \(failure)") }
    }

    /// `[cls alloc]`: +1, handed on to an initialiser (which consumes it).
    private static func alloc(_ cls: AnyClass) -> OpaquePointer? {
        guard let meta = object_getClass(cls), let imp = class_getMethodImplementation(meta, allocSelector) else { return nil }
        return unsafeBitCast(imp, to: AllocIMP.self)(cls, allocSelector)
    }

    /// The +1 object an initialiser returned, owned by Swift from here on.
    private static func take(_ pointer: OpaquePointer) -> NSObject? {
        Unmanaged<AnyObject>.fromOpaque(UnsafeRawPointer(pointer)).takeRetainedValue() as? NSObject
    }

    private static func makeRecord(name: String) -> NSObject? {
        guard let cls = recordClass, let raw = alloc(cls), let imp = class_getMethodImplementation(cls, recordInitSelector) else { return nil }
        let title = name as NSString
        let made = withExtendedLifetime(title) {
            unsafeBitCast(imp, to: RecordInitIMP.self)(raw, recordInitSelector, OpaquePointer(Unmanaged.passUnretained(title).toOpaque()),
                                                       UIInterfaceOrientation.portrait.rawValue)
        }
        return made.flatMap(take)
    }

    private static func makePath(_ path: Path) -> NSObject? {
        guard let cls = pathClass, let first = path.points.first, let raw = alloc(cls),
              let initIMP = class_getMethodImplementation(cls, touchInitSelector),
              let made = unsafeBitCast(initIMP, to: TouchInitIMP.self)(raw, touchInitSelector, first, path.start),
              let object = take(made),
              let moveIMP = class_getMethodImplementation(cls, moveSelector),
              let liftIMP = class_getMethodImplementation(cls, liftSelector) else { return nil }
        let pointer = OpaquePointer(Unmanaged.passUnretained(object).toOpaque())
        let move = unsafeBitCast(moveIMP, to: MoveIMP.self)
        let steps = max(path.points.count - 1, 1)
        for (index, point) in path.points.enumerated().dropFirst() {
            move(pointer, moveSelector, point, path.start + path.duration * Double(index) / Double(steps))
        }
        unsafeBitCast(liftIMP, to: LiftIMP.self)(pointer, liftSelector, path.start + path.duration + 0.001)
        return withExtendedLifetime(object) { object }
    }
}
