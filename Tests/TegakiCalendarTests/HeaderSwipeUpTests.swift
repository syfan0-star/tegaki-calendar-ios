import CoreGraphics
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.3, §5.4 HeaderSwipeUpTests; RF-37, RF-38, RF-39, RF-58; role F): the window's recogniser of the
// header's swipe up. Its form (never prevented, simultaneous with the others, finger and pointer only, only inside the header's
// date frames, cancels the touches in the view, no delays, a second finger fails it), and the swallow tied to the touch: the
// swiped touch's own header tap is swallowed once (also after the finger was held still for a second), a tap without a swipe
// and a later touch's tap pass (a little model counts what was swallowed and what passed).

@MainActor
final class HeaderSwipeUpTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 14)
    private let frame = CGRect(x: 100, y: 60, width: 80, height: 40)

    func testTheRecognisersForm() {
        let swipe = HeaderSwipeUp()
        let recognizer = swipe.recognizer
        XCTAssertFalse(recognizer.canBePrevented(by: UIPanGestureRecognizer()))
        XCTAssertFalse(recognizer.canBePrevented(by: UITapGestureRecognizer()))
        XCTAssertTrue(swipe.gestureRecognizer(recognizer, shouldRecognizeSimultaneouslyWith: UIPanGestureRecognizer()))
        let types = Set(recognizer.allowedTouchTypes.map(\.intValue))
        XCTAssertEqual(types, [UITouch.TouchType.direct.rawValue, UITouch.TouchType.indirectPointer.rawValue])
        XCTAssertFalse(types.contains(UITouch.TouchType.pencil.rawValue), "the Pencil never swipes the header")
        XCTAssertTrue(recognizer.cancelsTouchesInView)
        XCTAssertFalse(recognizer.delaysTouchesBegan)
        XCTAssertFalse(recognizer.delaysTouchesEnded)
        XCTAssertTrue(recognizer.delegate === swipe)
    }

    /// Only inside a date frame of the header.
    func testItReceivesOnlyInsideTheDateFrames() {
        let swipe = HeaderSwipeUp()
        XCTAssertFalse(swipe.receives(CGPoint(x: 140, y: 80)), "no frames told yet")
        swipe.dateFrames = [HeaderDateFrame(day: day, frame: frame)]
        XCTAssertTrue(swipe.receives(CGPoint(x: 140, y: 80)))
        XCTAssertFalse(swipe.receives(CGPoint(x: 40, y: 80)), "the header's other buttons")
        XCTAssertFalse(swipe.receives(CGPoint(x: 140, y: 300)), "the paper")
    }

    /// Up 22 pt with vertical ≥ horizontal recognises; down or sideways 10 pt fails first.
    func testTheRecognisersMoves() {
        func run(_ to: CGPoint) -> HeaderSwipeUpRecognizer.Move {
            HeaderSwipeUpRecognizer.move(from: CGPoint(x: 140, y: 80), to: to)
        }
        XCTAssertEqual(run(CGPoint(x: 140, y: 58)), .recognized)
        XCTAssertEqual(run(CGPoint(x: 140, y: 59)), .possible, "21 pt: not yet")
        XCTAssertEqual(run(CGPoint(x: 140, y: 90)), .failed, "down 10 pt")
        XCTAssertEqual(run(CGPoint(x: 152, y: 76)), .failed, "sideways 12 > up 4")
        XCTAssertEqual(ReliefNumbers.headerUpDistance, 22)
        XCTAssertEqual(ReliefNumbers.headerFailDistance, 10)
    }

    /// The swallow: the swiped touch's tap is swallowed once (held still a second after the swipe makes no difference: no clock);
    /// a tap without a swipe, a later touch's tap and a second tap pass.
    func testTheSwallowIsTiedToTheTouch() {
        let swipe = HeaderSwipeUp()
        swipe.dateFrames = [HeaderDateFrame(day: day, frame: frame)]
        var opened: [DayKey] = []
        swipe.onSwipe = { day, _ in opened.append(day) }
        // A tap without a swipe: today's day page.
        swipe.touchBegan()
        XCTAssertTrue(swipe.dateTapPasses())
        // A swipe, the finger held still (a second goes by: nothing reads a clock), then its tap: swallowed once.
        swipe.touchBegan()
        swipe.recognized(at: CGPoint(x: 140, y: 80))
        XCTAssertEqual(opened, [day])
        XCTAssertFalse(swipe.dateTapPasses())
        XCTAssertTrue(swipe.dateTapPasses(), "a second tap is not swallowed")
        // A swipe whose touch ends without a tap; the next touch's tap passes (the new touch clears the mark).
        swipe.touchBegan()
        swipe.recognized(at: CGPoint(x: 140, y: 80))
        swipe.touchBegan()
        XCTAssertTrue(swipe.dateTapPasses())
        XCTAssertEqual(swipe.swallowed, 1)
        XCTAssertEqual(swipe.passed, 3)
    }

    /// A swipe outside every date frame opens nothing (and still marks the touch, as the Kit's `HeaderSwallow`).
    func testASwipeOutsideTheFramesOpensNothing() {
        let swipe = HeaderSwipeUp()
        var opened = 0
        swipe.onSwipe = { _, _ in opened += 1 }
        swipe.recognized(at: CGPoint(x: 10, y: 10))
        XCTAssertEqual(opened, 0)
    }

    /// One recogniser on the window.
    func testAttachOnce() throws {
        try XCTSkipIf(ProcessInfo.processInfo.isMacCatalystApp, "a window needs the app (the simulator runs it)")
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        let swipe = HeaderSwipeUp()
        swipe.attach(to: window)
        swipe.attach(to: window)
        XCTAssertEqual(window.gestureRecognizers?.filter { $0 is HeaderSwipeUpRecognizer }.count, 1)
    }
}
