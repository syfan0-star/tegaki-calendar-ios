import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.16 3; int3): a turning slab has its side (3 / 5 / 7 pt by its level, none when the relief is off)
/// and its face darkens as it turns from the light; the card's light goes away by itself; a slab that moves by itself stops for a touch.
@MainActor
final class SlabTurnTests: XCTestCase {
    private let place = CGRect(x: 100, y: 200, width: 120, height: 60)

    private func rig(level: ReliefLevel = .two, reduced: Bool = false) throws -> (window: UIWindow, controller: FlipCardController, view: FlipCardHostView) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 834, height: 1112)
        let paper = UIView(frame: window.bounds)
        paper.backgroundColor = .white
        window.addSubview(paper)
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { reduced }
        controller.level = { _ in level }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        return (window, controller, view)
    }

    private func slabs(in view: UIView) -> [SlabPicture] { view.subviews.compactMap { $0 as? SlabPicture } }

    func testTheSideIsAsDeepAsTheSlab() throws {
        for (level, depth) in [(ReliefLevel.flat, 0), (.one, 3), (.two, 5), (.three, 7)] {
            let (window, controller, view) = try rig(level: level)
            defer { controller.closeNow(); window.isHidden = true }
            controller.liftArmed(.event("e"), at: place)
            XCTAssertEqual(view.lifted?.depth, CGFloat(depth), "lifted, \(level)")
            controller.liftEnded(springs: false)
            controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
            XCTAssertEqual(slabs(in: view).last?.depth, CGFloat(depth), "opening, \(level)")
            RunLoop.main.run(until: Date().addingTimeInterval(1.2))
            controller.close()
            let back = try XCTUnwrap(slabs(in: view).last, "the card on its way back")
            XCTAssertEqual(back.depth > 0, depth > 0, "closing, \(level)")
        }
    }

    /// The way back ends with the slab's own picture coming round on its place (the card's other side), then the paper as it is now.
    func testTheCardComesBackToItsSlab() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        let slab = try XCTUnwrap(slabs(in: view).last)
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertNil(slab.superview, "the card stands for it")
        controller.close()
        XCTAssertFalse(slabs(in: view).contains(slab), "first the card turns on its edge")
        RunLoop.main.run(until: Date().addingTimeInterval(MotionPlan.full.closeTurn + 0.08))
        XCTAssertEqual(slabs(in: view), [slab], "its other side")
        XCTAssertEqual(slab.center.x, place.midX, accuracy: 0.5)
        XCTAssertEqual(slab.center.y, place.midY, accuracy: 0.5)
        RunLoop.main.run(until: Date().addingTimeInterval(0.8))
        XCTAssertTrue(slabs(in: view).isEmpty)
        XCTAssertTrue(view.isHidden, "nothing is left over the paper")
        XCTAssertFalse(controller.state.isShown)
    }

    /// The slab's empty place is the paper's: it darkens under the curtain, and a tap on it is a tap beside the card.
    func testTheHollowLiesUnderTheCurtain() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        let corner = CGRect(x: 2, y: 2, width: 40, height: 30)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: corner))
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        let card = FlipCardHostView.cardFrame(in: view.bounds.size, safe: view.window?.safeAreaInsets ?? .zero)
        XCTAssertFalse(card.intersects(corner), "beside the card")
        let hit = try XCTUnwrap(view.hitTest(CGPoint(x: corner.midX, y: corner.midY), with: nil))
        XCTAssertEqual(hit.frame, view.bounds, "the curtain")
        XCTAssertEqual(hit.backgroundColor, .black)
    }

    /// Another card opened while the last one was still going back: its slab's place stays empty.
    func testAnotherCardKeepsItsHollow() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        controller.close()
        RunLoop.main.run(until: Date().addingTimeInterval(MotionPlan.full.closeTurn + 0.08))
        XCTAssertEqual(slabs(in: view).count, 1, "its other side comes round")
        controller.closeNow()
        controller.open(ReliefCardOpening(subject: .event("f"), source: .box, from: place.offsetBy(dx: 0, dy: 200)))
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        let hollow = try XCTUnwrap(view.subviews.first)
        XCTAssertEqual(hollow.frame, place.offsetBy(dx: 0, dy: 200))
        XCTAssertEqual(hollow.alpha, 1)
    }

    /// The card turns about its own middle wherever its slab is: on its edge it is one upright line there.
    func testTheTurnIsSeenFromInFrontOfTheCard() {
        let card = CGRect(x: 50, y: 60, width: 700, height: 900), slab = CGRect(x: 600, y: 100, width: 100, height: 80)
        func point(_ x: CGFloat, _ y: CGFloat, _ t: CATransform3D) -> CGPoint {
            let w = x * t.m14 + y * t.m24 + t.m44
            return CGPoint(x: (x * t.m11 + y * t.m21 + t.m41) / w + card.midX, y: (x * t.m12 + y * t.m22 + t.m42) / w + card.midY)
        }
        let edge = FlipCardHostView.transform(from: card, to: slab, m34: MotionPlan.full.m34, degrees: 90)
        for (x, y) in [(-350.0, -450.0), (350, -450), (-350, 450), (350, 450)] {
            XCTAssertEqual(point(x, y, edge).x, slab.midX, accuracy: 0.01)
        }
        let flat = FlipCardHostView.transform(from: card, to: slab, m34: MotionPlan.full.m34, degrees: 0)
        XCTAssertEqual(point(-350, -450, flat).x, slab.minX, accuracy: 0.01)
        XCTAssertEqual(point(350, 450, flat).y, slab.maxY, accuracy: 0.01)
    }

    func testReducedMotionShowsNoSideAndNoShade() throws {
        let (window, controller, view) = try rig(level: .three, reduced: true)
        defer { controller.closeNow(); window.isHidden = true }
        controller.liftArmed(.event("e"), at: place)
        XCTAssertEqual(view.lifted?.depth, 0)
        XCTAssertEqual(SlabPicture.shade(90, plan: .reduced), 0)
    }

    func testAFaceDarkensAsItTurnsAway() {
        let plan = MotionPlan.full
        XCTAssertEqual(SlabPicture.shade(0, plan: plan), 0, accuracy: 1e-9)
        XCTAssertEqual(SlabPicture.shade(90, plan: plan), plan.turnShade, accuracy: 1e-9)
        XCTAssertEqual(SlabPicture.shade(-90, plan: plan), plan.turnShade, accuracy: 1e-9)
        XCTAssertLessThan(SlabPicture.shade(20, plan: plan), SlabPicture.shade(40, plan: plan))
    }

    func testTheLightRunsOnceAndGoes() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        let card = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
        view.superview?.addSubview(card)
        SlabLight.run(over: card, corner: 18, plan: .reduced, duration: 0.1)
        XCTAssertTrue(card.subviews.isEmpty, "none with reduced motion")
        SlabLight.run(over: card, corner: 18, plan: .full, duration: 0.1)
        let light = try XCTUnwrap(card.subviews.first)
        XCTAssertFalse(light.isUserInteractionEnabled)
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertTrue(card.subviews.isEmpty)
    }

    /// The slab the finger was turning goes on at the finger's speed, a rested finger's at the opening's.
    func testTheFingersSpeedGoesOnIntoTheTurn() throws {
        for (step, sooner) in [(0.01, true), (0.5, false)] {
            let (window, controller, view) = try rig()
            defer { controller.closeNow(); window.isHidden = true }
            var now: TimeInterval = 100
            view.clock = { now }
            controller.liftArmed(.event("e"), at: place)
            for progress in [0.25, 0.5, 0.75, 1] {
                now += step
                controller.liftTilted(progress)
            }
            let slab = try XCTUnwrap(view.lifted)
            controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: place))
            let turn = try XCTUnwrap(slab.layer.animationKeys()?.compactMap { slab.layer.animation(forKey: $0) }.map(\.duration).max())
            XCTAssertEqual(turn, MotionPlan.full.turnTime(from: 40, speed: 10 / CGFloat(step)), accuracy: 0.001)
            XCTAssertEqual(turn < 0.15, sooner)
        }
    }

    func testASlabThatGrewSwellsOnceAndATouchEndsIt() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        view.pop(at: place, plan: .full)
        let slab = try XCTUnwrap(slabs(in: view).first)
        XCTAssertEqual(view.playing.count, 1)
        XCTAssertFalse(view.isHidden)
        XCTAssertNil(view.hitTest(CGPoint(x: 150, y: 220), with: nil), "it takes no touch")
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        XCTAssertNil(slab.superview, "once")
        XCTAssertTrue(view.isHidden)
        view.pop(at: place, plan: .full)
        controller.touchBegan(at: 1)
        XCTAssertTrue(slabs(in: view).isEmpty, "a touch ends it at once")
        XCTAssertTrue(view.isHidden)
        view.pop(at: place, plan: .reduced)
        XCTAssertTrue(view.playing.isEmpty, "none with reduced motion")
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil))
        view.pop(at: place, plan: .full)
        XCTAssertTrue(view.playing.isEmpty, "none under a card")
    }

    func testTheTipsSlabTiltsOnceAndComesBack() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        controller.nod(at: place, level: .three)
        let slab = try XCTUnwrap(slabs(in: view).first)
        XCTAssertEqual(slab.depth, 7)
        RunLoop.main.run(until: Date().addingTimeInterval(1.6))
        XCTAssertNil(slab.superview)
        XCTAssertTrue(view.isHidden, "nothing is left over the paper")
        controller.nod(at: place, level: .three)
        controller.liftArmed(.event("e"), at: place)
        XCTAssertTrue(view.playing.isEmpty, "a finger that lifts a slab ends it")
        XCTAssertNotNil(view.lifted)
        controller.liftEnded(springs: false)
        controller.reduceMotion = { true }
        controller.nod(at: place, level: .three)
        XCTAssertTrue(view.playing.isEmpty)
    }

    /// With 「立体のマス」 off the lift shows nothing: the screen gives no place, and the card still opens.
    func testNoSlabRisesFromAFlatPaper() throws {
        let (window, controller, view) = try rig(level: .flat)
        defer { controller.closeNow(); window.isHidden = true }
        controller.liftArmed(.event("e"), at: nil)
        XCTAssertNil(view.lifted)
        XCTAssertTrue(view.isHidden)
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: place)))
    }
}
