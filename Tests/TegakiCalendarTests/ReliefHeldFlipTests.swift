import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.3, §3.4, §3.5, §3.7, §3.8; role F, fixes of the integration's reviews R1/R2): hold then up shows
// itself (the slab rises at the arm with its card's face made, tilts with the finger, sits down when nothing opens, goes on into
// the card when it flips), the light on the paper, ⌘Z while a card shows, a card that follows its event's new id and its
// neighbours as they are now, and a place of the paper on the window and back.

@MainActor
final class ReliefHeldFlipTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 12, day: 19)

    // MARK: The face made under the held finger

    func testAHeldFaceStaysGoodWhileTheFingerIsDown() {
        let controller = FlipCardController()
        controller.uptime = { 100 }
        controller.liftArmed(.event("e"), at: nil)
        XCTAssertEqual(controller.facesMade, 1, "made at the arm")
        controller.liftTilted(0.5)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: nil))
        XCTAssertEqual(controller.facesMade, 1, "the flip takes it, whenever it comes")
        controller.closeNow()
        controller.liftArmed(.event("e"), at: nil)
        controller.liftEnded(springs: true)
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil))
        XCTAssertEqual(controller.facesMade, 3, "let go: dropped, a later tap makes its own")
        controller.liftArmed(.event("x"), at: nil)
        XCTAssertEqual(controller.facesMade, 3, "nothing while a card shows")
    }

    func testTheHeldBook() {
        var book = FlipPrebuild()
        book.hold(.event("e"))
        XCTAssertFalse(book.touchBegan(at: 1), "a held one is no tap's wait")
        XCTAssertFalse(book.take(.event("f"), at: 2), "another subject")
        XCTAssertFalse(book.take(.event("e"), at: 2), "taking empties the book")
        book.hold(.event("e"))
        XCTAssertTrue(book.take(.event("e"), at: 1_000))
        book.hold(.event("e"))
        XCTAssertTrue(book.candidate(.event("e"), liftedAt: 3), "a tap builds its own")
        XCTAssertNil(book.held)
        book.hold(.event("e"))
        book.drop()
        XCTAssertEqual(book, FlipPrebuild())
    }

    // MARK: On the window

    private func rig() throws -> (UIWindow, FlipCardController, FlipCardHostView) {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 1180)
        window.backgroundColor = .white
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { false }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        return (window, controller, view)
    }

    func testTheSlabRisesTiltsAndSitsDown() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        XCTAssertTrue(view.isHidden)
        controller.liftArmed(.event("e"), at: slab)
        let picture = try XCTUnwrap(view.lifted, "the slab's picture rises")
        XCTAssertFalse(view.isHidden)
        XCTAssertNil(view.hitTest(CGPoint(x: 150, y: 220), with: nil), "it takes no touch: the finger is the canvas's")
        XCTAssertFalse(controller.isShown)
        controller.liftTilted(1)
        XCTAssertTrue(CATransform3DEqualToTransform(picture.transform3D, FlipCardHostView.tilted(1, plan: .full)))
        controller.liftTilted(0)
        XCTAssertTrue(CATransform3DEqualToTransform(picture.transform3D, FlipCardHostView.tilted(0, plan: .full)), "back with the finger")
        controller.liftEnded(springs: true)
        XCTAssertNil(view.lifted)
        RunLoop.main.run(until: Date().addingTimeInterval(0.7))
        XCTAssertNil(picture.superview, "it sat down")
        XCTAssertTrue(view.isHidden, "nothing is left over the paper")
        // Reduced motion: it rises (its shadow) and does not tilt.
        controller.reduceMotion = { true }
        controller.liftArmed(.event("e"), at: slab)
        controller.liftTilted(1)
        XCTAssertTrue(CATransform3DEqualToTransform(try XCTUnwrap(view.lifted).transform3D, FlipCardHostView.tilted(0, plan: .reduced)))
        controller.closeNow()
        XCTAssertNil(view.lifted, "everything stops")
    }

    func testTheLiftedSlabTurnsIntoTheCard() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        for reduced in [false, true] {
            controller.reduceMotion = { reduced }
            controller.liftArmed(.event("e"), at: slab)
            controller.liftTilted(1)
            let picture = try XCTUnwrap(view.lifted)
            controller.open(ReliefCardOpening(subject: .event("e"), source: .lift, from: slab))
            XCTAssertNil(view.lifted, "the opening has it")
            XCTAssertTrue(picture.superview === view, "the same picture turns on (\(reduced))")
            RunLoop.main.run(until: Date().addingTimeInterval(1.2))
            XCTAssertEqual(controller.state.phase, .open)
            XCTAssertNil(picture.superview)
            controller.closeNow()
            XCTAssertTrue(view.isHidden)
        }
    }

    func testTheLightOnThePaper() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        controller.glow(CGRect(x: 10, y: 300, width: 400, height: 4))
        XCTAssertEqual(view.lightFrame, CGRect(x: 10, y: 300, width: 400, height: 4))
        XCTAssertFalse(view.isHidden)
        XCTAssertNil(view.hitTest(CGPoint(x: 50, y: 302), with: nil), "it takes no touch")
        controller.closeNow()
        XCTAssertFalse(view.isHidden, "no card to close: the light stays")
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertNil(view.lightFrame, "it went out")
        XCTAssertTrue(view.isHidden)
    }

    /// Closed while it opens, then opened again: the first opening's stopped motions touch nothing of the second.
    func testClosingHalfWayLeavesTheNextOpeningAlone() throws {
        let (window, controller, view) = try rig()
        defer { window.isHidden = true }
        let slab = CGRect(x: 100, y: 200, width: 120, height: 60)
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: slab))
        RunLoop.main.run(until: Date().addingTimeInterval(0.15))
        controller.close()
        XCTAssertEqual(controller.state.phase, .closing)
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertEqual(controller.state.phase, .closed)
        XCTAssertTrue(view.isHidden)
        controller.open(ReliefCardOpening(subject: .event("b"), source: .box, from: slab))
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertEqual(controller.state.phase, .open)
        controller.closeNow()
    }

    // MARK: ⌘Z

    func testTheUndoKeysAreTheScreensBook() {
        let controller = FlipCardController()
        let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 800, height: 1000))
        view.controller = controller
        XCTAssertFalse(view.keyCommands?.contains { $0.input == "z" } == true, "no book: the keys are not the card's")
        var undone = 0, redone = 0
        controller.onUndo = { undone += 1 }
        controller.onRedo = { redone += 1 }
        let keys = (view.keyCommands ?? []).filter { $0.input == "z" }
        XCTAssertEqual(keys.map(\.modifierFlags), [.command, [.command, .shift]])
        for key in keys { _ = view.perform(key.action) }
        XCTAssertEqual([undone, redone], [1, 1])
    }

    // MARK: The events changed

    func testACardFollowsItsEventsNewId() {
        let controller = FlipCardController()
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: nil, steps: [.event("a"), .event("b")]))
        controller.rename(event: "a", to: "a2")
        XCTAssertEqual(controller.state.stack, [.event("a2")])
        XCTAssertEqual(controller.state.steps, [.event("a2"), .event("b")])
        XCTAssertEqual(controller.facesMade, 1, "the same face: its margin stays open")
        controller.keep { $0 == .event("a2") }
        XCTAssertTrue(controller.isShown)
        controller.restep([.event("b"), .event("c"), .event("a2")])
        XCTAssertEqual(controller.state.position?.index, 2)
        controller.restep([.event("b")])
        XCTAssertEqual(controller.state.steps.count, 3, "without the card among them the old ones stay")
        controller.keep { $0 != .event("a2") }
        XCTAssertFalse(controller.isShown, "its event is gone")
        var state = FlipCardState()
        XCTAssertFalse(state.rename(event: "a", to: "b"), "nothing is shown")
        state.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .slab, from: nil))
        state.opened()
        state.push(event: "a")
        XCTAssertTrue(state.rename(event: "a", to: "b"))
        XCTAssertEqual(state.stack, [.day(day, pressed: nil), .event("b")])
    }

    // MARK: The paper's place

    func testAPlaceOfThePaperOnTheWindowAndBack() throws {
        let (window, _, _) = try rig()
        defer { window.isHidden = true }
        let scroll = PKCanvasView(frame: CGRect(x: 40, y: 100, width: 600, height: 800))
        window.addSubview(scroll)
        scroll.contentSize = CGSize(width: 2_000, height: 4_000)
        scroll.contentOffset = CGPoint(x: 100, y: 500)
        let place = try XCTUnwrap(ReliefPaperPlace.paperPoint(at: CGPoint(x: 50, y: 110), scroll: scroll))
        XCTAssertEqual(place.zoom, scroll.zoomScale)
        XCTAssertEqual(place.point.x * place.zoom, 110, accuracy: 0.01)
        XCTAssertEqual(place.point.y * place.zoom, 510, accuracy: 0.01)
        let rect = try XCTUnwrap(ReliefPaperPlace.windowRect(of: CGRect(x: 110, y: 510, width: 50, height: 20), scroll: scroll))
        XCTAssertEqual(rect, CGRect(x: 50, y: 110, width: 50, height: 20))
        XCTAssertEqual(ReliefPaperPlace.windowRect(of: CGRect(x: 0, y: 510, width: 5_000, height: 0), scroll: scroll)?.width, 600, "cut to what shows")
        XCTAssertNil(ReliefPaperPlace.windowRect(of: CGRect(x: 0, y: 3_000, width: 10, height: 10), scroll: scroll), "not on screen")
        XCTAssertNil(ReliefPaperPlace.canvas(in: window), "no paper on this window")
        XCTAssertNil(ReliefPaperPlace.paperPoint(at: CGPoint(x: 50, y: 110), in: window))
    }

    func testAPlaceOnAJoinedPageStaysInsideThatPage() {
        XCTAssertEqual(ScreenPaths.onPage(CGRect(x: 0, y: 300, width: 1_000, height: 40), origin: 2_000, width: 1_000),
                       CGRect(x: 2_050, y: 300, width: 900, height: 40))
        XCTAssertEqual(ScreenPaths.onPage(CGRect(x: 400, y: 10, width: 100, height: 40), origin: 1_000, width: 1_000),
                       CGRect(x: 1_400, y: 10, width: 100, height: 40))
    }

    func testTheItemMenusDay() {
        XCTAssertNotEqual(L.text("item.menu.dayContents"), "item.menu.dayContents")
        let extra = PaperItemMenuAction.extra(id: "dayContents", title: L.text("item.menu.dayContents"))
        XCTAssertEqual(extra.identifier, "item.menu.dayContents")
        XCTAssertNil(extra.gate, "one may look while read only")
    }
}
