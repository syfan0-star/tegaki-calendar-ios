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
        XCTAssertEqual(m.liftEnd, 0.12)
        XCTAssertEqual(m.liftScale, 1.04)
        XCTAssertEqual(m.turnStart, 0.10)
        XCTAssertEqual(m.turnEnd, 0.42)
        XCTAssertEqual(m.turnDegrees, 180)
        XCTAssertEqual(m.perspective, 1800)
        XCTAssertEqual(m.m34, -1.0 / 1800, accuracy: 1e-15)
        XCTAssertEqual(m.growSpring, MotionPlan.Spring(duration: 0.5, bounce: 0.22))
        XCTAssertEqual(m.openSpring, MotionPlan.Spring(duration: 0.55, bounce: 0.15))
        XCTAssertEqual(m.sidePixels, [3, 5, 7])
        XCTAssertEqual([m.side(.flat), m.side(.one), m.side(.two), m.side(.three)], [0, 3, 5, 7])
        XCTAssertTrue(m.lightSweep)
        XCTAssertEqual(m.pageBehindScale, 0.985)
        XCTAssertEqual(m.bounce, 0.25)
        XCTAssertEqual(m.tipTiltDegrees, 10)
        XCTAssertEqual(m.countRollStep, 0.045)
        XCTAssertEqual(m.rubberBandDegrees, 40)
        XCTAssertTrue(m.replaysInk)
        XCTAssertTrue(m.moves)
        // The opening's parts fit in it.
        XCTAssertLessThan(m.turnStart, m.liftEnd)
        XCTAssertLessThanOrEqual(m.turnEnd, m.open)
        XCTAssertLessThan(m.close, m.open, "closing is a little faster")
        XCTAssertLessThan(m.closeSpring.duration, m.openSpring.duration)
    }

    func testTheReducedMotion() {
        // RF-23: with 「視差効果を減らす」 nothing turns, tilts, rolls, recedes or replays; every move is the cross-fade.
        let r = MotionPlan.make(reduceMotion: true)
        XCTAssertEqual(r, MotionPlan.reduced)
        XCTAssertEqual(MotionPlan.crossFade, 0.18)
        XCTAssertEqual(r.open, 0.18)
        XCTAssertEqual(r.close, 0.18)
        XCTAssertEqual(r.step, 0.18)
        XCTAssertEqual(r.turnDegrees, 0)
        XCTAssertEqual(r.liftScale, 1)
        XCTAssertEqual(r.sidePixels, [0, 0, 0])
        XCTAssertEqual([r.side(.one), r.side(.three)], [0, 0])
        XCTAssertFalse(r.lightSweep)
        XCTAssertEqual(r.pageBehindScale, 1)
        XCTAssertEqual(r.bounce, 0)
        XCTAssertEqual(r.tipTiltDegrees, 0)
        XCTAssertEqual(r.countRollStep, 0)
        XCTAssertEqual(r.rubberBandDegrees, 0)
        XCTAssertEqual(r.sinkScale, 1)
        XCTAssertFalse(r.replaysInk)
        XCTAssertFalse(r.moves)
        XCTAssertEqual(r.growSpring.bounce, 0)
        XCTAssertEqual(r.openSpring.bounce, 0)
        // The glow is not a move: it stays.
        XCTAssertEqual(r.glow, MotionPlan.full.glow)
        XCTAssertGreaterThan(r.glow, 0)
    }
}
