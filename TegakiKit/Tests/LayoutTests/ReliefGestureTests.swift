import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.3, §3.5, §5.4, RF-3〜RF-7, RF-32, RF-35〜RF-37, RF-58; L288 4, L288 11, L289): the hand's numbers and
/// the pure decisions of hold-then-up, the header's swipe and the card's dismiss and step.
final class ReliefGestureTests: XCTestCase {
    private typealias N = ReliefNumbers
    private let origin = CGPoint(x: 200, y: 400)

    func testTheNumbersOfSection21() {
        XCTAssertEqual(N.armDelay, 0.25)
        XCTAssertEqual(N.startDistance, 10)
        XCTAssertEqual(N.earlyFailDistance, 6)
        XCTAssertEqual(N.postArmFailDistance, 10, "RP-1: one number of 6 broke hold-then-up; the two stay apart")
        XCTAssertEqual(N.verticalRatio, 1.5)
        XCTAssertEqual(N.flipDistance, 44)
        XCTAssertEqual(N.flipShortDistance, 22)
        XCTAssertEqual(N.flipVelocity, 500)
        XCTAssertEqual(N.headerUpDistance, 22)
        XCTAssertEqual(N.headerFailDistance, 10, "RP-5's form")
        XCTAssertEqual(N.dismissHeader, 60)
        XCTAssertEqual(N.dismissVelocity, 500)
        XCTAssertEqual(N.dismissContent, 90)
        XCTAssertEqual(N.swipeDistance, 70)
        XCTAssertEqual(N.swipeShortDistance, 40)
        XCTAssertEqual(N.swipeVelocity, 400)
        XCTAssertEqual(N.swipeRatio, 2)
        XCTAssertEqual(N.swipeStartWithin, 0.4)
        XCTAssertEqual(N.screenEdge, 16)
        XCTAssertEqual(N.pencilQuiet, 0.5)
        XCTAssertEqual(N.liftPencilQuiet, 1.5)
        XCTAssertEqual(N.fingerLineQuiet, 1.0)
        XCTAssertEqual(N.holdNoOpen, 0.25)
        XCTAssertEqual(N.secondTapWithin, 0.3, "the frozen double tap's wait (L289; measured at D1)")
        XCTAssertEqual(N.smallScreenDateTarget, 44)
        XCTAssertLessThan(N.earlyFailDistance, N.postArmFailDistance)
        XCTAssertLessThan(N.flipShortDistance, N.flipDistance)
    }

    // MARK: - Hold, then up

    /// A tracker armed at `origin`: down at 0, the time passed to the arm.
    private func armed() -> StopUpTracker {
        var t = StopUpTracker()
        t.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
        XCTAssertEqual(t.phase, .waiting)
        XCTAssertEqual(t.timeReached(0.249), .waiting)
        XCTAssertEqual(t.timeReached(0.25), .armed)
        return t
    }

    private func moved(_ dx: CGFloat, _ dy: CGFloat) -> CGPoint { CGPoint(x: origin.x + dx, y: origin.y + dy) }

    func testHoldThenUpFlipsOpen() {
        var t = armed()
        XCTAssertEqual(t.move(to: moved(0, -10), time: 0.3), .tilting(progress: 10.0 / 44))
        XCTAssertEqual(t.move(to: moved(0, -30), time: 0.35), .tilting(progress: 30.0 / 44))
        XCTAssertEqual(t.move(to: moved(0, -80), time: 0.4), .tilting(progress: 1), "the progress stops at 1")
        XCTAssertEqual(t.move(to: moved(0, 20), time: 0.45), .tilting(progress: 0), "back below the start: 0, never negative")
        XCTAssertEqual(t.move(to: moved(0, -44), time: 0.5), .tilting(progress: 1))
        XCTAssertEqual(t.up(at: moved(0, -44), velocity: .zero, time: 0.55), .flipped, "44 up flips")
        XCTAssertTrue(t.phase.isFinal)
        XCTAssertEqual(t.move(to: moved(0, 0), time: 0.6), .flipped, "no more input after the end")
    }

    func testAShortReleaseFlipsOnlyWhenFast() {
        for (up, speed, want) in [(43.9, 0.0, StopUpPhase.settled), (22.0, 500.0, .flipped), (22.0, 499.0, .settled), (21.9, 900.0, .settled)] {
            var t = armed()
            t.move(to: moved(0, -CGFloat(up)), time: 0.3)
            XCTAssertEqual(t.up(at: moved(0, -CGFloat(up)), velocity: CGVector(dx: 0, dy: -CGFloat(speed)), time: 0.35), want, "\(up) pt at \(speed) pt/s")
        }
        // A fast flick down never flips.
        var t = armed()
        t.move(to: moved(0, -30), time: 0.3)
        XCTAssertEqual(t.up(at: moved(0, -30), velocity: CGVector(dx: 0, dy: 900), time: 0.35), .settled)
    }

    func testAnEarlyMoveFailsAtSixPoints() {
        // RF-35 (6 pt before the arm): a finger that moves before the arm is the scroll.
        for (dx, dy, fails) in [(0.0, -5.9, false), (0.0, -6.0, true), (4.0, 4.0, false), (4.3, 4.3, true), (-6.0, 0.0, true), (0.0, 6.0, true)] {
            var t = StopUpTracker()
            t.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
            let phase = t.move(to: moved(CGFloat(dx), CGFloat(dy)), time: 0.1)
            XCTAssertEqual(phase == .failed, fails, "(\(dx), \(dy)) before the arm")
        }
        // A quick swipe up (up 30 pt at 0.1 s) is the scroll, never a flip.
        var quick = StopUpTracker()
        quick.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
        XCTAssertEqual(quick.move(to: moved(0, -30), time: 0.1), .failed)
        XCTAssertEqual(quick.up(at: moved(0, -60), velocity: CGVector(dx: 0, dy: -2000), time: 0.15), .failed)
    }

    func testAfterTheArmTenPointsDecide() {
        // RF-36: after the arm, 6–9 pt of drift does not fail (that was the one-number-of-6 failure in RP-1).
        var drift = armed()
        XCTAssertEqual(drift.move(to: moved(7, 3), time: 0.3), .armed)
        XCTAssertEqual(drift.move(to: moved(0, 9.9), time: 0.35), .armed)
        XCTAssertEqual(drift.move(to: moved(0, -40), time: 0.4), .tilting(progress: 40.0 / 44), "then up still tilts")
        // Sideways or down 10 pt fails back to the scroll.
        for (dx, dy) in [(10.0, 0.0), (-10.0, 0.0), (0.0, 10.0), (8.0, 6.0)] {
            var t = armed()
            XCTAssertEqual(t.move(to: moved(CGFloat(dx), CGFloat(dy)), time: 0.3), .failed, "(\(dx), \(dy)) after the arm")
        }
        // RF-4: up 10 but not steep enough (vertical < horizontal × 1.5): fails, not tilts.
        var slant = armed()
        XCTAssertEqual(slant.move(to: moved(8, -10), time: 0.3), .failed)
        var steep = armed()
        XCTAssertEqual(steep.move(to: moved(6.6, -10), time: 0.3), .tilting(progress: 10.0 / 44), "10 ≥ 6.6 × 1.5")
    }

    func testTheArmFollowsTheTimeOfAMove() {
        // The arm is read from the time a move arrives too (the timer may be late).
        var t = StopUpTracker()
        t.down(at: origin, time: 10, pencilDown: false, sincePencilUp: nil)
        XCTAssertEqual(t.move(to: moved(0, -20), time: 10.3), .tilting(progress: 20.0 / 44))
    }

    func testHeldAndLetGoOpensNothing() {
        // Held still and lifted: no flip, no tap (holdNoOpen).
        var t = armed()
        XCTAssertEqual(t.up(at: moved(1, 1), velocity: .zero, time: 0.6), .settled)
        // Moved up and back: settles.
        var back = armed()
        back.move(to: moved(0, -20), time: 0.3)
        XCTAssertEqual(back.up(at: moved(0, 0), velocity: .zero, time: 0.4), .settled)
        // Lifted before the arm: fails, so the tap goes on as today.
        var tap = StopUpTracker()
        tap.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
        XCTAssertEqual(tap.up(at: origin, velocity: .zero, time: 0.1), .failed)
        XCTAssertGreaterThanOrEqual(N.holdNoOpen, N.armDelay)
    }

    func testThePencilKeepsItShut() {
        // RF-32: while the Pencil touches, and for 1.5 s after it lifted, hold-then-up does not begin.
        for (pencilDown, since, fails) in [(true, nil, true), (false, 0.0, true), (false, 1.49, true), (false, 1.5, false), (false, nil, false)] as [(Bool, Double?, Bool)] {
            var t = StopUpTracker()
            t.down(at: origin, time: 0, pencilDown: pencilDown, sincePencilUp: since)
            XCTAssertEqual(t.phase == .failed, fails, "pencil \(pencilDown) since \(String(describing: since))")
        }
    }

    func testTheLongPressAndCancel() {
        // 1.5's long press reaches 0.5 s with the finger not tilting: the tracker gives way.
        var press = armed()
        XCTAssertEqual(press.pressTimeReached(), .failed)
        var tilting = armed()
        tilting.move(to: moved(0, -15), time: 0.3)
        XCTAssertEqual(tilting.pressTimeReached(), .tilting(progress: 15.0 / 44), "a tilt goes on")
        // A second finger or the Pencil: a tilt springs back, anything earlier fails.
        XCTAssertEqual(tilting.cancel(), .settled)
        var waiting = StopUpTracker()
        waiting.down(at: origin, time: 0, pencilDown: false, sincePencilUp: nil)
        XCTAssertEqual(waiting.cancel(), .failed)
        var idle = StopUpTracker()
        XCTAssertEqual(idle.cancel(), .idle)
        XCTAssertEqual(idle.move(to: origin, time: 1), .idle)
        XCTAssertEqual(idle.up(at: origin, velocity: .zero, time: 1), .idle)
    }

    // MARK: - The header

    func testTheHeadersSwipe() {
        let frames = [CGRect(x: 0, y: 0, width: 100, height: 44), CGRect(x: 100, y: 0, width: 100, height: 44)]
        XCTAssertTrue(HeaderSwipe.receives(point: CGPoint(x: 150, y: 20), dateFrames: frames))
        XCTAssertFalse(HeaderSwipe.receives(point: CGPoint(x: 150, y: 60), dateFrames: frames), "only inside a date frame")
        XCTAssertFalse(HeaderSwipe.receives(point: CGPoint(x: CGFloat.nan, y: 20), dateFrames: frames))
        XCTAssertFalse(HeaderSwipe.receives(point: CGPoint(x: 10, y: 10), dateFrames: []))
        XCTAssertTrue(HeaderSwipe.recognized(translation: CGVector(dx: 0, dy: -22)))
        XCTAssertTrue(HeaderSwipe.recognized(translation: CGVector(dx: 22, dy: -22)), "vertical ≥ horizontal")
        XCTAssertFalse(HeaderSwipe.recognized(translation: CGVector(dx: 22.1, dy: -22)))
        XCTAssertFalse(HeaderSwipe.recognized(translation: CGVector(dx: 0, dy: -21.9)))
        XCTAssertFalse(HeaderSwipe.recognized(translation: CGVector(dx: 0, dy: 40)), "down is not up")
    }

    /// RF-58: before it is recognised the swipe fails on 10 pt down, or 10 pt sideways with sideways > up (RP-5's form).
    func testTheHeadersSwipeFails() {
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: 0, dy: 10)), "10 pt down")
        XCTAssertFalse(HeaderSwipe.fails(translation: CGVector(dx: 0, dy: 9.9)))
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: 10, dy: 0)), "10 pt sideways, not up")
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: -10, dy: 0)), "either side")
        XCTAssertFalse(HeaderSwipe.fails(translation: CGVector(dx: 9.9, dy: 0)))
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: 12, dy: -11)), "sideways 12 > up 11")
        XCTAssertFalse(HeaderSwipe.fails(translation: CGVector(dx: 12, dy: -12)), "sideways = up: not yet")
        XCTAssertFalse(HeaderSwipe.fails(translation: CGVector(dx: 15, dy: -18)), "more up than sideways: it may still be recognised")
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: 3, dy: 12)), "down wins over a small sideways move")
        XCTAssertTrue(HeaderSwipe.fails(translation: CGVector(dx: CGFloat.nan, dy: 0)), "not a number fails")
        // Where it is recognised it never fails.
        for dx: CGFloat in stride(from: -40, through: 40, by: 2.5) {
            for dy: CGFloat in stride(from: -60, through: 30, by: 2.5) {
                let v = CGVector(dx: dx, dy: dy)
                XCTAssertFalse(HeaderSwipe.recognized(translation: v) && HeaderSwipe.fails(translation: v), "(\(dx), \(dy))")
            }
        }
    }

    /// RF-37 / L289: the tap of the touch the swipe was recognised on is swallowed once, whatever the time; a later touch's
    /// tap, a second tap and a tap without a swipe go on (the day's page).
    func testTheSwallowIsTiedToTheTouch() {
        var s = HeaderSwallow()
        XCTAssertFalse(s.tapArrived(), "a tap without a swipe goes on")
        // Swipe, then the same touch ends on the button (also after a second held still: there is no clock).
        s.touchBegan()
        s.recognized()
        XCTAssertTrue(s.marked)
        XCTAssertTrue(s.tapArrived(), "the same touch's tap is swallowed")
        XCTAssertFalse(s.tapArrived(), "only once: a second tap goes on")
        // A swipe whose touch ended without a tap: the next touch clears the mark, its tap goes on.
        s.touchBegan()
        s.recognized()
        s.touchBegan()
        XCTAssertFalse(s.marked)
        XCTAssertFalse(s.tapArrived(), "a later touch's tap is not swallowed")
        // A plain tap after a swallowed one.
        s.touchBegan()
        XCTAssertFalse(s.tapArrived())
        XCTAssertEqual(HeaderSwallow(), HeaderSwallow(), "a new value holds no mark")
    }

    // MARK: - The card

    func testTheCardsDismiss() {
        XCTAssertTrue(CardGesture.dismiss(fromHeader: CGVector(dx: 0, dy: 60), velocity: .zero))
        XCTAssertFalse(CardGesture.dismiss(fromHeader: CGVector(dx: 0, dy: 59.9), velocity: CGVector(dx: 0, dy: 499)))
        XCTAssertTrue(CardGesture.dismiss(fromHeader: CGVector(dx: 0, dy: 10), velocity: CGVector(dx: 0, dy: 500)), "fast")
        XCTAssertFalse(CardGesture.dismiss(fromHeader: CGVector(dx: 0, dy: -80), velocity: CGVector(dx: 0, dy: 900)), "up is not down")
        XCTAssertFalse(CardGesture.dismiss(fromHeader: CGVector(dx: 70, dy: 65), velocity: .zero), "mostly sideways")
        XCTAssertTrue(CardGesture.dismiss(fromHeader: CGVector(dx: 65, dy: 65), velocity: .zero))
        XCTAssertTrue(CardGesture.dismiss(fromContentAtTop: CGVector(dx: 0, dy: 90)))
        XCTAssertFalse(CardGesture.dismiss(fromContentAtTop: CGVector(dx: 0, dy: 89.9)))
        XCTAssertFalse(CardGesture.dismiss(fromContentAtTop: CGVector(dx: 95, dy: 91)))
        XCTAssertFalse(CardGesture.dismiss(fromContentAtTop: CGVector(dx: 0, dy: CGFloat.nan)))
    }

    func testTheCardsStep() {
        func step(_ dx: CGFloat, _ dy: CGFloat = 0, v: CGFloat = 0, after: TimeInterval = 0.1, x: CGFloat = 400, width: CGFloat = 1000) -> CardStep? {
            CardGesture.swipe(translation: CGVector(dx: dx, dy: dy), velocity: CGVector(dx: v, dy: 0), startedAfter: after, startX: x, screenWidth: width)
        }
        XCTAssertEqual(step(-70), .next, "to the left: the next card")
        XCTAssertEqual(step(70), .previous)
        XCTAssertNil(step(-69.9))
        XCTAssertEqual(step(-40, v: -400), .next, "short and fast")
        XCTAssertNil(step(-40, v: -399))
        XCTAssertNil(step(-40, v: 400), "fast the other way")
        XCTAssertNil(step(-39.9, v: -900))
        XCTAssertNil(step(-80, 40), "horizontal must be more than twice the vertical")
        XCTAssertEqual(step(-80, 39.9), .next)
        // RF-7: the screen's edges belong to the system.
        XCTAssertNil(step(-80, x: 15.9))
        XCTAssertEqual(step(-80, x: 16), .next)
        XCTAssertNil(step(80, x: 984.1))
        XCTAssertEqual(step(80, x: 984), .previous)
        // A finger that rested before moving (a drawing hand) does not step.
        XCTAssertEqual(step(-80, after: 0.4), .next)
        XCTAssertNil(step(-80, after: 0.41))
        XCTAssertNil(step(.nan))
    }
}
