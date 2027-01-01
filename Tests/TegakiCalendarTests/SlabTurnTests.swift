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

    /// The card on its way back has its round corners' own back behind it: the straight side ends where they begin, and the dark over its
    /// face is as round. The shadow it had goes on under it and fades; a slab with straight corners has a clear back (its shadow's).
    func testTheCardsSideEndsAtItsCorners() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        let slab = try XCTUnwrap(slabs(in: view).last)
        XCTAssertEqual(slab.sideHeight, place.height)
        XCTAssertEqual(slab.subviews[0].backgroundColor, .clear)
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        controller.close()
        let back = try XCTUnwrap(slabs(in: view).last)
        XCTAssertEqual(back.sideHeight, back.bounds.height - 2 * FlipCardHostView.corner)
        XCTAssertEqual(back.subviews.map(\.layer.cornerRadius), [FlipCardHostView.corner, 0, FlipCardHostView.corner], "its back, its face (cut by itself), its dark")
        XCTAssertEqual(back.subviews[0].layer.zPosition, -back.depth)
        let shadow = try XCTUnwrap(back.subviews[0].layer.animation(forKey: "shadowOpacity") as? CABasicAnimation, "it fades with the turn")
        XCTAssertEqual(shadow.fromValue as? Float ?? 0, 0.25, accuracy: 0.001)
        XCTAssertEqual(back.shadow, 0)
    }

    /// A slab of the paper flies as the paper draws it: its corners round (the paper around them stays), its back, its dark and the place it
    /// leaves as round; sunk, lifted, turned by a tap, tipped and swelling. A corner where the slab goes on under the header is not round.
    func testAPapersSlabFliesWithItsOwnCorners() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        controller.corner = { 9 }
        func check(_ slab: SlabPicture?, _ what: String) throws {
            let slab = try XCTUnwrap(slab, what)
            XCTAssertEqual(slab.subviews.map(\.layer.cornerRadius), [9, 9, 9], what)
            XCTAssertTrue(slab.face.layer.masksToBounds, "\(what): cut to them")
            XCTAssertFalse(slab.subviews[0].layer.masksToBounds, "\(what): its shadow is not cut")
            if slab.depth > 0 { XCTAssertEqual(slab.sideHeight, place.height - 18, what) }
        }
        let hollow = try XCTUnwrap(view.subviews.first)
        view.sink(ReliefSinkPlace(subject: .event("e"), rect: place), plan: .full)
        XCTAssertEqual(view.pressed?.layer.cornerRadius, 9)
        XCTAssertEqual(view.pressed?.layer.masksToBounds, true)
        XCTAssertEqual(hollow.layer.cornerRadius, 9)
        controller.liftArmed(.event("e"), at: place)
        try check(view.lifted, "lifted")
        XCTAssertEqual(view.lifted?.shadow, 0.3)
        controller.liftEnded(springs: false)
        view.pop(at: place, plan: .full)
        try check(slabs(in: view).last, "swelling")
        controller.nod(at: place.offsetBy(dx: 0, dy: 100), level: .two)
        try check(slabs(in: view).last, "tipped")
        controller.touchBegan(at: 1)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        try check(slabs(in: view).last, "turned")
        XCTAssertEqual(hollow.layer.cornerRadius, 9)
        controller.closeNow()
        // A date of the heading has its own corners.
        controller.open(ReliefCardOpening(subject: .event("e"), source: .header, from: place, corner: 7))
        XCTAssertEqual(slabs(in: view).last?.face.layer.cornerRadius, 7)

        let cut = SlabPicture(UIView(frame: place), depth: 5, shape: SlabShape(corner: 9, cut: .top))
        XCTAssertEqual(cut.sideHeight, place.height - 9)
        XCTAssertEqual(cut.subviews[0].layer.maskedCorners, [.layerMinXMaxYCorner, .layerMaxXMaxYCorner])
        XCTAssertEqual(SlabPicture(UIView(frame: place), depth: 5, shape: SlabShape(corner: 9, cut: .left)).sideHeight, place.height)
    }

    /// The card is drawn from the moment its slab begins to turn, on its edge where nobody sees it: its first drawing does not stand in the
    /// middle of the turn. Until it comes round it takes no touch and is not spoken.
    func testTheCardIsDrawnOnItsEdgeFromTheStart() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        window.layer.speed = 0.2
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        let card = try XCTUnwrap(view.subviews.first { !($0 is SlabPicture) && $0.layer.cornerRadius == FlipCardHostView.corner })
        XCTAssertFalse(card.isHidden)
        XCTAssertEqual(card.alpha, 1)
        // Behind the slab's picture, a line in its middle and shorter than it: nothing of it is seen, also as the slab turns.
        let slab = try XCTUnwrap(slabs(in: view).last)
        XCTAssertEqual(FlipCardHostView.degrees(card.layer.transform), -89.5, accuracy: 0.01)
        XCTAssertLessThan(card.frame.width, 1.5)
        XCTAssertTrue(place.insetBy(dx: 40, dy: 5).contains(card.frame), "\(card.frame) in \(place)")
        XCTAssertLessThan(card.layer.zPosition, slab.layer.zPosition - 200)
        XCTAssertGreaterThan(card.layer.zPosition, try XCTUnwrap(view.subviews.first { $0.backgroundColor == .black }).layer.zPosition + 500, "over the curtain")
        XCTAssertTrue(card.accessibilityElementsHidden)
        XCTAssertTrue(view.hitTest(CGPoint(x: view.bounds.midX, y: view.bounds.midY), with: nil)?.isDescendant(of: card) == false, "the curtain")
        wait { controller.state.phase == .open }
        XCTAssertFalse(card.accessibilityElementsHidden)
        XCTAssertEqual(card.layer.zPosition, 0)
        XCTAssertTrue(view.hitTest(CGPoint(x: view.bounds.midX, y: view.bounds.midY), with: nil)?.isDescendant(of: card) == true)
        controller.close()
        wait { view.isHidden }
        XCTAssertFalse(controller.state.isShown)
    }

    /// The turn as it is on the screen now; nil before the first picture of it.
    private func turn(of view: UIView) -> CGFloat? { (view.layer.presentation()?.transform).map(FlipCardHostView.degrees) }

    /// Lets the turn go on until `there` says it is where the test wants it (these tests' window runs five times slower).
    private func wait(until there: () -> Bool) {
        for _ in 0..<1_500 where !there() { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
    }

    /// Where the motion just given to `view` begins, as its first picture shows it.
    private func begins(_ view: UIView) throws -> CGFloat {
        let old = view.layer.presentation()?.transform ?? CATransform3DIdentity
        CATransaction.flush()
        wait { view.layer.presentation().map { !CATransform3DEqualToTransform($0.transform, old) } == true }
        return try XCTUnwrap(turn(of: view))
    }

    func testTheTurnsAngle() {
        let card = CGRect(x: 50, y: 60, width: 700, height: 900)
        for degrees in [-90.0, -50, 0, 30, 90] as [CGFloat] {
            let t = FlipCardHostView.transform(from: card, to: CGRect(x: 600, y: 100, width: 100, height: 80), m34: MotionPlan.full.m34, degrees: degrees)
            XCTAssertEqual(FlipCardHostView.degrees(t), degrees, accuracy: 0.01)
        }
    }

    /// The card on its way back goes straight to its slab: the way is its centre's and only the turn its transform's. With both in the transform
    /// the screen showed it swing out as far as an iPad's edge and come back (seen in the pictures; the layer's own presentation did not show it,
    /// so what the motion is given is looked at first).
    func testTheCardGoesStraightBack() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        window.layer.speed = 0.2
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        let card = try XCTUnwrap(view.subviews.first { !($0 is SlabPicture) && $0.layer.cornerRadius == FlipCardHostView.corner })
        wait { controller.state.phase == .open }
        XCTAssertEqual(try XCTUnwrap(turn(of: card)), 0, accuracy: 0.5)
        controller.close()
        let picture = try XCTUnwrap(slabs(in: view).last)
        XCTAssertEqual(picture.bounds.size, card.bounds.size)
        let from = card.center, to = CGPoint(x: place.midX, y: place.midY)
        XCTAssertEqual(picture.center.x, to.x, accuracy: 0.01)
        XCTAssertEqual(picture.center.y, to.y, accuracy: 0.01)
        XCTAssertEqual(picture.layer.transform.m41, 0, accuracy: 0.01, "no way in the turn")
        XCTAssertEqual(picture.layer.transform.m42, 0, accuracy: 0.01)
        var seen = 0
        wait {
            guard picture.superview != nil, let shown = picture.layer.presentation() else { return picture.superview == nil }
            // Where the middle of the card is on the screen: its place and what its transform still moves it.
            let turned = FlipCardHostView.settled(shown.transform)
            let middle = CGPoint(x: shown.position.x + turned.move.x, y: shown.position.y + turned.move.y)
            let along = (middle.y - from.y) / (to.y - from.y)
            XCTAssertEqual(middle.x, from.x + (to.x - from.x) * along, accuracy: 3, "at \(along)")
            XCTAssertGreaterThan(along, -0.01)
            XCTAssertLessThan(along, 1.01)
            seen += 1
            return false
        }
        XCTAssertGreaterThan(seen, 10)
    }

    /// Closed while the slab is still turning over: the same slab turns back from where it is and sits down on its place.
    func testClosedOnItsFirstHalfTheSlabTurnsBack() throws {
        let (window, controller, view) = try rig()
        defer { controller.closeNow(); window.isHidden = true }
        window.layer.speed = 0.2
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
        let slab = try XCTUnwrap(slabs(in: view).last)
        wait { turn(of: slab).map { $0 > 20 } == true }
        let before = try XCTUnwrap(turn(of: slab))
        XCTAssertGreaterThan(before, 20)
        XCTAssertLessThan(before, 80, "its first half")
        controller.close()
        XCTAssertEqual(slabs(in: view), [slab], "it does not go at once")
        XCTAssertEqual(FlipCardHostView.degrees(slab.layer.transform), 0, accuracy: 0.01)
        XCTAssertEqual(try begins(slab), before, accuracy: 25, "from where it was")
        wait { view.isHidden }
        XCTAssertTrue(slabs(in: view).isEmpty)
        XCTAssertTrue(view.isHidden, "nothing is left over the paper")
        XCTAssertFalse(controller.state.isShown)
    }

    /// Closed while the card is still coming round: its picture begins at the card's own turn, not flat, and turns back the way it came;
    /// the slab comes round from the other side. One that had come round goes on as every card.
    func testClosedOnItsSecondHalfTheCardGoesOnFromItsTurn() throws {
        for way in [CGFloat(-1), 1] {
            let (window, controller, view) = try rig()
            defer { controller.closeNow(); window.isHidden = true }
            window.layer.speed = 0.2
            controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: place))
            let slab = try XCTUnwrap(slabs(in: view).last)
            let card = try XCTUnwrap(view.subviews.first { !($0 is SlabPicture) && $0.layer.cornerRadius == FlipCardHostView.corner })
            wait { way < 0 ? !card.isHidden && turn(of: card).map { $0 > -75 && $0 < -35 } == true : controller.state.phase == .open }
            XCTAssertFalse(card.isHidden)
            let before = try XCTUnwrap(turn(of: card)), shade = SlabLight.strength(over: card)
            if way < 0 {
                XCTAssertLessThan(before, -32, "still coming round")
                XCTAssertGreaterThan(shade, 0.05)
            }
            controller.close()
            let picture = try XCTUnwrap(slabs(in: view).last)
            XCTAssertEqual(picture.bounds.size, card.bounds.size, "not the box around the turned card")
            XCTAssertEqual(FlipCardHostView.degrees(picture.layer.transform), 90 * way, accuracy: 0.01)
            XCTAssertEqual(try begins(picture), before, accuracy: 12)
            wait { slabs(in: view) == [slab] }
            XCTAssertEqual(slabs(in: view), [slab], "its other side")
            XCTAssertEqual(try begins(slab), -90 * way, accuracy: 50, "from its other side")
            wait { view.isHidden }
            XCTAssertTrue(view.isHidden)
        }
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
