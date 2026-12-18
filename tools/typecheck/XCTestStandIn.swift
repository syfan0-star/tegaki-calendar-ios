// A stand-in for the XCTest API the tests use, so they can be type-checked on a Mac that has only
// the Command Line Tools (tools/typecheck/typecheck.sh emits this file as module `XCTest`). Only the
// signatures matter: nothing here runs a test. Add a declaration when a test starts using another
// part of XCTest (the type-check then says what is missing).
@_exported import Foundation // the real XCTest re-exports Foundation
import CoreGraphics

open class XCTestCase: NSObject {
    public override init() { super.init() }
    open func setUp() {}
    open func tearDown() {}
    open func setUpWithError() throws {}
    open func tearDownWithError() throws {}
    open func setUp() async throws {}
    open func tearDown() async throws {}
    open func addTeardownBlock(_ block: @escaping () -> Void) {}
    open var continueAfterFailure: Bool = true
    open var name: String { "" }
    /// 1.5 (EventDragUITests.recordedFailures): the test's run and the failures recorded in it.
    open var testRun: XCTestRun? { nil }
}

open class XCTestRun: NSObject {
    open var totalFailureCount: Int { 0 }
}

public struct XCTSkip: Error {
    public init(_ message: String? = nil, file: StaticString = #filePath, line: UInt = #line) {}
}

public func XCTFail(_ message: String = "", file: StaticString = #filePath, line: UInt = #line) {}

public func XCTAssert(_ expression: @autoclosure () throws -> Bool, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertTrue(_ expression: @autoclosure () throws -> Bool, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertFalse(_ expression: @autoclosure () throws -> Bool, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertNil(_ expression: @autoclosure () throws -> Any?, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertNotNil(_ expression: @autoclosure () throws -> Any?, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}

public func XCTAssertEqual<T: Equatable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertEqual<T: FloatingPoint>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, accuracy: T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertEqual<T: Numeric>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, accuracy: T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertNotEqual<T: Equatable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertNotEqual<T: FloatingPoint>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, accuracy: T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}

public func XCTAssertGreaterThan<T: Comparable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertGreaterThanOrEqual<T: Comparable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertLessThan<T: Comparable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}
public func XCTAssertLessThanOrEqual<T: Comparable>(_ expression1: @autoclosure () throws -> T, _ expression2: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}

public func XCTAssertThrowsError<T>(_ expression: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line, _ errorHandler: (_ error: Error) -> Void = { _ in }) {}
public func XCTAssertNoThrow<T>(_ expression: @autoclosure () throws -> T, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) {}

public func XCTUnwrap<T>(_ expression: @autoclosure () throws -> T?, _ message: @autoclosure () -> String = "", file: StaticString = #filePath, line: UInt = #line) throws -> T {
    guard let value = try expression() else { throw XCTSkip("XCTUnwrap") }
    return value
}

/// The rest of the test may fail without failing the run (non-strict: passing is fine too).
public func XCTExpectFailure(_ failureReason: String? = nil, enabled: Bool? = nil, strict: Bool? = nil, file: StaticString = #filePath, line: UInt = #line) {}

// MARK: - UI testing (1.0.1: Tests/TegakiCalendarUITests, type-checked as its own module)

open class XCTAttachment: NSObject {
    public enum Lifetime: Int { case keepAlways, deleteOnSuccess }
    public init(screenshot: XCUIScreenshot) {}
    public init(string: String) {}
    open var name: String?
    open var lifetime: Lifetime = .deleteOnSuccess
}

extension XCTestCase {
    public func add(_ attachment: XCTAttachment) {}
    public func wait(for expectations: [XCTestExpectation], timeout seconds: TimeInterval) {}
}

open class XCTestExpectation: NSObject {
    public init(description expectationDescription: String) {}
    open func fulfill() {}
}

open class XCUIScreenshot: NSObject {
    public var pngRepresentation: Data { Data() }
}

/// Points per second (the real one is an NS_TYPED_EXTENSIBLE_ENUM of CGFloat).
public struct XCUIGestureVelocity: RawRepresentable, Hashable {
    public var rawValue: CGFloat
    public init(rawValue: CGFloat) { self.rawValue = rawValue }
    public init(_ rawValue: CGFloat) { self.rawValue = rawValue }
    public static let slow = XCUIGestureVelocity(rawValue: 0)
    public static let `default` = XCUIGestureVelocity(rawValue: 0)
    public static let fast = XCUIGestureVelocity(rawValue: 0)
}

open class XCUICoordinate: NSObject {
    public func withOffset(_ offsetVector: CGVector) -> XCUICoordinate { self }
    public func tap() {}
    public func doubleTap() {}
    public func press(forDuration duration: TimeInterval) {}
    public func press(forDuration duration: TimeInterval, thenDragTo otherCoordinate: XCUICoordinate) {}
    public func press(forDuration duration: TimeInterval, thenDragTo otherCoordinate: XCUICoordinate,
                      withVelocity velocity: XCUIGestureVelocity, thenHoldForDuration holdDuration: TimeInterval) {}
}

/// 1.5 D1''': the part of XCTest's `XCUIElementSnapshot` the UI tests read (since run 47202719093's fix also the type, the
/// label and the children: EventDragUITests.closeSheet finds the bar's 「キャンセル」 in the bar's snapshot; since run
/// 47284593321's fix the identifier: EventDragUITests.pressToastAction finds 「取り消す」 and `events.state` in the app's; since
/// 1.5.1 0k-50's second form (docs/R1_5_1.md L54) the value: EventDragUITests.closePencilKitMenu reads 「指でも書く」's switch).
public protocol XCUIElementSnapshot {
    var frame: CGRect { get }
    var elementType: XCUIElement.ElementType { get }
    var identifier: String { get }
    var label: String { get }
    var value: Any? { get }
    var children: [XCUIElementSnapshot] { get }
}

open class XCUIElement: NSObject {
    public enum ElementType: UInt { case any, other, application, button, staticText, window, scrollView }
    public var exists: Bool { false }
    public var frame: CGRect { .zero }
    public var label: String { "" }
    public var value: Any? { nil }
    public var isSelected: Bool { false }
    public var isHittable: Bool { false }
    public func waitForExistence(timeout: TimeInterval) -> Bool { false }
    public func coordinate(withNormalizedOffset normalizedOffset: CGVector) -> XCUICoordinate { XCUICoordinate() }
    public func tap() {}
    public func doubleTap() {}
    /// 1.4.1 (ZoomResetUITests): the iOS gesture.
    public func pinch(withScale scale: CGFloat, velocity: CGFloat) {}
    public func screenshot() -> XCUIScreenshot { XCUIScreenshot() }
    /// 1.5 D1''' (EventDragUITests.waitUntilResponsive): XCTest's snapshot, which throws instead of recording a failure.
    public func snapshot() throws -> XCUIElementSnapshot { throw NSError(domain: "XCTestStandIn", code: 1) }
    public func descendants(matching type: ElementType) -> XCUIElementQuery { XCUIElementQuery() }
    public var buttons: XCUIElementQuery { XCUIElementQuery() }
    public var staticTexts: XCUIElementQuery { XCUIElementQuery() }
    public var segmentedControls: XCUIElementQuery { XCUIElementQuery() }
    public var windows: XCUIElementQuery { XCUIElementQuery() }
    public var scrollViews: XCUIElementQuery { XCUIElementQuery() }
    public var otherElements: XCUIElementQuery { XCUIElementQuery() }
    /// 1.6 D1 (RepeatSheetUITests types the create sheet's title before 「保存」): the text fields, the keyboard and typing.
    public var textFields: XCUIElementQuery { XCUIElementQuery() }
    public var keyboards: XCUIElementQuery { XCUIElementQuery() }
    public func typeText(_ text: String) {}
    public var identifier: String { "" }
}

open class XCUIElementQuery: NSObject {
    public subscript(key: String) -> XCUIElement { XCUIElement() }
    public var firstMatch: XCUIElement { XCUIElement() }
    public var count: Int { 0 }
    public func matching(_ predicate: NSPredicate) -> XCUIElementQuery { self }
    public func matching(identifier: String) -> XCUIElementQuery { self }
    public func element(boundBy index: Int) -> XCUIElement { XCUIElement() }
}

open class XCUIApplication: XCUIElement {
    public override init() {}
    open var launchArguments: [String] = []
    open var launchEnvironment: [String: String] = [:]
    public func launch() {}
    public func terminate() {}
}

#if canImport(UIKit)
import UIKit

open class XCUIDevice: NSObject {
    public static let shared = XCUIDevice()
    open var orientation: UIDeviceOrientation = .portrait
}
#endif

public func XCTSkipIf(_ expression: @autoclosure () throws -> Bool, _ message: @autoclosure () -> String? = nil, file: StaticString = #filePath, line: UInt = #line) throws {}
public func XCTSkipUnless(_ expression: @autoclosure () throws -> Bool, _ message: @autoclosure () -> String? = nil, file: StaticString = #filePath, line: UInt = #line) throws {}
