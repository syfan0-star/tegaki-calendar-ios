import XCTest
import Foundation
import CoreGraphics
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.16, §5.4, RF-23; 0r-10, 0r-54): the one table of the relief's motion and its
/// reduced column.
final class MotionPlanTests: XCTestCase {
    func testTheFullMotionsNumbers() {
        let m = MotionPlan.make(reduceMotion: false)
        XCTAssertEqual(m, MotionPlan.full)
        XCTAssertEqual(m.open, 0.6)
        XCTAssertEqual(m.close, 0.47)
        XCTAssertEqual(m.closeTurn, 0.22)
        XCTAssertLessThan(m.closeTurn, m.close)
        XCTAssertEqual(m.liftEnd, 0.12)
        XCTAssertEqual(m.liftScale, 1.04)
        XCTAssertEqual(m.turnStart, 0.10)
        XCTAssertEqual(m.turnEnd, 0.42)
        XCTAssertEqual(m.turnDegrees, 180)
        XCTAssertEqual(m.perspective, 1800)
        XCTAssertEqual(m.m34, -1.0 / 1800, accuracy: 1e-15)
        XCTAssertEqual(m.growSpring, MotionPlan.Spring(duration: 0.5, bounce: 0.22))
        XCTAssertEqual(m.closeSpring, MotionPlan.Spring(duration: 0.25, bounce: 0.15))
        for plan in [m, MotionPlan.reduced] { XCTAssertEqual(plan.closeTurn + plan.closeSpring.duration, plan.close, accuracy: 1e-9) }
        XCTAssertEqual(m.sidePixels, [3, 5, 7])
        XCTAssertEqual([m.side(.flat), m.side(.one), m.side(.two), m.side(.three)], [0, 3, 5, 7])
        XCTAssertTrue(m.lightSweep)
        XCTAssertEqual(m.turnShade, 0.16)
        XCTAssertEqual(m.bounce, 0.25)
        XCTAssertEqual(m.bounceScale, 1.03)
        XCTAssertEqual(m.tipTiltDegrees, 10)
        XCTAssertEqual(m.countRollStep, 0.045)
        XCTAssertEqual(m.rubberBandDegrees, 40)
        XCTAssertEqual([m.settle, m.yield, m.hollowFade, m.edge, m.arrive], [0.25, 0.1, 0.12, 0.32, 0.3])
        XCTAssertEqual(m.edgeShift, 12)
        XCTAssertEqual(m.tipTilt, 0.9)
        XCTAssertTrue(m.moves)
        // The opening's parts fit in it.
        XCTAssertLessThan(m.turnStart, m.liftEnd)
        XCTAssertLessThanOrEqual(m.turnEnd, m.open)
        XCTAssertLessThan(m.close, m.open, "closing is a little faster")
        XCTAssertLessThan(m.closeSpring.duration, m.growSpring.duration)
    }

    /// The slab let go goes on at the finger's speed: a still finger's in the opening's own time, a quick one's sooner, never at once.
    func testTheTurnGoesOnAtTheFingersSpeed() {
        let m = MotionPlan.full
        let half = 0.16
        XCTAssertEqual(m.turnTime(from: 0, speed: 0), half, accuracy: 1e-9)
        XCTAssertEqual(m.turnTime(from: 40, speed: 0), half, accuracy: 1e-9)
        XCTAssertEqual(m.turnTime(from: 40, speed: -300), half, accuracy: 1e-9, "going down as it was let go")
        XCTAssertEqual(m.turnTime(from: 40, speed: 100), half, accuracy: 1e-9, "slower than the opening")
        XCTAssertEqual(m.turnTime(from: 40, speed: 500), 0.1, accuracy: 1e-9)
        XCTAssertEqual(m.turnTime(from: 40, speed: 50_000), half / 3, accuracy: 1e-9)
        XCTAssertEqual(m.turnTime(from: 40, speed: .infinity), half, accuracy: 1e-9)
        XCTAssertEqual(m.turnTime(from: 90, speed: 500), half / 3, accuracy: 1e-9)
    }

    func testTheReducedMotion() {
        // RF-23: with 「視差効果を減らす」 nothing turns, tilts, rolls, recedes or replays; every move is the cross-fade.
        let r = MotionPlan.make(reduceMotion: true)
        XCTAssertEqual(r, MotionPlan.reduced)
        XCTAssertEqual(MotionPlan.crossFade, 0.18)
        XCTAssertEqual(r.open, 0.18)
        XCTAssertEqual(r.close, 0.18)
        XCTAssertEqual(r.closeTurn, 0)
        XCTAssertEqual(r.step, 0.18)
        XCTAssertEqual(r.turnDegrees, 0)
        XCTAssertEqual(r.liftScale, 1)
        XCTAssertEqual(r.sidePixels, [0, 0, 0])
        XCTAssertEqual([r.side(.one), r.side(.three)], [0, 0])
        XCTAssertFalse(r.lightSweep)
        XCTAssertEqual(r.turnShade, 0)
        XCTAssertEqual(r.bounce, 0)
        XCTAssertEqual(r.bounceScale, 1)
        XCTAssertEqual(r.edgeShift, 0)
        XCTAssertEqual(r.arrive, 0)
        XCTAssertEqual(r.tipTiltDegrees, 0)
        XCTAssertEqual(r.countRollStep, 0)
        XCTAssertEqual(r.rubberBandDegrees, 0)
        XCTAssertEqual(r.sinkScale, 1)
        XCTAssertFalse(r.moves)
        XCTAssertEqual(r.growSpring.bounce, 0)
        XCTAssertEqual(r.closeSpring.bounce, 0)
        // The glow is not a move: it stays.
        XCTAssertEqual(r.glow, MotionPlan.full.glow)
        XCTAssertGreaterThan(r.glow, 0)
    }
}
