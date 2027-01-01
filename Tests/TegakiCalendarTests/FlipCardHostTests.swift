import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.5, §3.15; role F, fixes of the integration's reviews R1/R2): the frame scrolls the card's
// content (the content tells its height and a place to show; the margin's canvas and 「指でも書く」 go to the frame's
// `CardScrollView`), names its buttons (‹ › of days or events, 「‹ 12月19日」 with the day's title), and a motion's completion
// does nothing once another motion began (an opening closed half way does not mark the next card open).

@MainActor
final class FlipCardHostTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 12, day: 19)

    func testTheBackTitleAndTheStepsNames() {
        XCTAssertEqual(FlipCardHostView.backTitle([.day(day, pressed: nil), .event("e")]), EventDateText.dayTitle(day, language: L.language))
        XCTAssertNil(FlipCardHostView.backTitle([.day(day, pressed: nil)]), "no card over the day's: no back button")
        XCTAssertNil(FlipCardHostView.backTitle([.event("e")]))
        let days = FlipCardHostView.stepNames(.day(day, pressed: "a"))
        XCTAssertEqual(days.previous, L.text("header.previous.day"))
        XCTAssertEqual(days.next, L.text("header.next.day"))
        let events = FlipCardHostView.stepNames(.event("e"))
        XCTAssertEqual(events.previous, L.text("card.previous.event"))
        XCTAssertEqual(events.next, L.text("card.next.event"))
    }

    /// The day's title of the way back stands on one line, all of it, and leaves × free, on the narrowest iPhone too (it was cut at half the
    /// card for ‹ ›, which a card over another has not: 「2026年」 and 「10月8日(木)」 stood on two lines in a button for one).
    func testTheWayBackHasRoomForItsDay() throws {
        for width in [320, 402, 820] as [CGFloat] {
            let controller = FlipCardController()
            controller.reduceMotion = { true }
            let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: width, height: 874))
            view.controller = controller
            controller.host = view
            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .slab, from: nil)))
            controller.push(event: "e")
            view.setNeedsLayout()
            view.layoutIfNeeded()
            func buttons(_ root: UIView) -> [UIButton] { root.subviews.flatMap { [$0 as? UIButton].compactMap { $0 } + buttons($0) } }
            let back = try XCTUnwrap(buttons(view).first { $0.accessibilityIdentifier == "card.back" })
            let close = try XCTUnwrap(buttons(view).first { $0.accessibilityIdentifier == "card.close" })
            XCTAssertFalse(back.isHidden)
            XCTAssertEqual(back.configuration?.title, EventDateText.dayTitle(day, language: L.language))
            XCTAssertGreaterThanOrEqual(back.frame.width, back.sizeThatFits(CGSize(width: 400, height: back.frame.height)).width, "all of it at \(width) pt")
            XCTAssertEqual(back.configuration?.titleLineBreakMode, .byTruncatingTail, "one line, whatever the language and the size of the text")
            XCTAssertLessThanOrEqual(back.frame.maxX, close.frame.minX - 8, "× is free at \(width) pt")
        }
    }

    /// The margin's canvas and 「指でも書く」 reach the frame's scroll; a canvas let go is forgotten only if it is the frame's.
    func testTheMarginGoesToTheFramesScroll() {
        let controller = FlipCardController()
        let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 800, height: 1000))
        view.controller = controller
        controller.host = view
        let first = UIView(), second = UIView()
        controller.setMargin(first, fingerWrites: true)
        XCTAssertTrue(view.scrollMargin === first)
        XCTAssertTrue(view.scrollFingerWrites)
        controller.setMargin(second, fingerWrites: false)
        controller.marginGone(first)
        XCTAssertTrue(view.scrollMargin === second, "the old face's canvas went after the new one came")
        XCTAssertFalse(view.scrollFingerWrites)
        controller.setFingerWrites(true)
        XCTAssertTrue(view.scrollFingerWrites)
        controller.marginGone(second)
        XCTAssertNil(view.scrollMargin)
        // Closing takes the margin off the scroll at once (its canvas may be let go later, with its face).
        controller.setMargin(first, fingerWrites: true)
        view.removeAll()
        XCTAssertNil(view.scrollMargin, "the card closed")
    }

    /// A card that goes back leaves the paper to the hand at once, but for the second tap of a double tap that closed it.
    func testAClosingCardLeavesThePaperToTheHand() throws {
        for reduced in [true, false] {
            let controller = FlipCardController()
            var now: TimeInterval = 50
            controller.uptime = { now }
            controller.reduceMotion = { reduced }
            let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            view.controller = controller
            controller.host = view
            let window = try XCTUnwrap((UIApplication.shared.connectedScenes.first as? UIWindowScene).map(UIWindow.init(windowScene:)))
            window.rootViewController = UIViewController()
            window.rootViewController?.view.addSubview(view)
            window.isHidden = false
            defer { window.isHidden = true }
            let places = [CGPoint(x: 200, y: 700), CGPoint(x: 4, y: 400)]
            func takes() -> Bool { places.contains { view.hitTest($0, with: nil) != nil } }

            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: CGRect(x: 40, y: 200, width: 120, height: 60))))
            now += 10
            XCTAssertTrue(places.allSatisfy { view.hitTest($0, with: nil) != nil })
            controller.input(.closeButton)
            XCTAssertEqual(controller.state.phase, .closing)
            now += 0.3
            XCTAssertTrue(places.allSatisfy { view.hitTest($0, with: nil) != nil }, "a second tap, 0.3 s at most after the first")
            now += 0.01
            XCTAssertFalse(takes(), "the card is still on its way: what is written now is the paper's")
            controller.closeNow()
            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("b"), source: .box, from: nil)))
            XCTAssertTrue(places.allSatisfy { view.hitTest($0, with: nil) != nil }, "the next card takes its touches")
            controller.closeNow()
            XCTAssertFalse(takes())
        }
    }

    /// The finger's long press on the paper (0r-135): off under a card, on again as soon as the card goes back (a finger that came down then
    /// opened the photo under it instead of lifting it), but not after the Pencil until the card is gone.
    func testThePressIsThePapersAgainOnceTheCardGoesBack() throws {
        let window = try XCTUnwrap((UIApplication.shared.connectedScenes.first as? UIWindowScene).map(UIWindow.init(windowScene:)))
        window.isHidden = false
        defer { window.isHidden = true }
        for reduced in [true, false] {
            let controller = FlipCardController()
            controller.reduceMotion = { reduced }
            let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            view.controller = controller
            controller.host = view
            window.addSubview(view)
            func press(afterPencil: Bool) -> EventPressMode {
                EventDragController.pressMode(covered: controller.state.stopsPress(pencilWrites: afterPencil), overlayTool: false, lassoSelection: false,
                                              eraser: false, allowFinger: false, hidden: .zero)
            }
            func ways() -> [Bool] { [false, true].map { press(afterPencil: $0).isOn } }
            let opening = ReliefCardOpening(subject: .event("a"), source: .box, from: CGRect(x: 40, y: 200, width: 120, height: 60))
            XCTAssertEqual(ways(), [true, true], "no card")
            XCTAssertTrue(controller.open(opening))
            XCTAssertEqual(controller.state.phase, .opening)
            XCTAssertEqual(ways(), [false, false], "it comes")
            for _ in 0..<300 where controller.state.phase == .opening { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
            XCTAssertEqual(controller.state.phase, .open)
            XCTAssertEqual(ways(), [false, false], "it lies over the paper")
            controller.input(.closeButton)
            XCTAssertEqual(controller.state.phase, .closing)
            XCTAssertEqual(ways(), [true, false], "it goes back: a finger's press is the paper's, the Pencil's hand is not taken for one")
            for _ in 0..<300 where controller.isShown { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
            XCTAssertFalse(controller.isShown)
            XCTAssertEqual(ways(), [true, true], "gone")
        }
    }

    /// A finger that comes down while the card goes back presses only when its slab lies still again: the first touch the paper gets is
    /// `secondTapWithin` after the closing began, the shortest press `EventPress.duration` more. So no box is lifted under a slab in flight.
    func testACardIsBackBeforeAPressCanBegin() {
        let press = ReliefNumbers.secondTapWithin + min(EventPress.duration(allowFinger: false), EventPress.duration(allowFinger: true))
        for reduced in [true, false] {
            let plan = MotionPlan.make(reduceMotion: reduced)
            // `FlipCardHostView.dismiss`: the turn, the slab sitting down, the paper showing through it; or the fade.
            let ways = [plan.closeTurn + plan.closeSpring.duration + plan.hollowFade, plan.closeSpring.duration + plan.hollowFade, plan.close]
            for way in ways { XCTAssertLessThan(way + 0.1, press, "reduced \(reduced): \(way) s") }
        }
    }

    /// The content's actions reach the frame through the controller (its height, a place to show).
    func testTheContentsActionsAreTheFrames() {
        let controller = FlipCardController()
        var given: ReliefCardActions?
        controller.content = { _, actions in
            given = actions
            return AnyView(ReliefCardPlaceholder())
        }
        _ = controller.makeFace(.event("e"))
        let actions = given
        XCTAssertNotNil(actions)
        // Without a frame on the screen they do nothing (and do not crash).
        actions?.contentHeight(1_200)
        actions?.reveal(CGRect(x: 0, y: 900, width: 10, height: 10))
    }

    /// In a window: a card closed at once while it opens, then another opened, is not marked open by the first one's motion;
    /// the frame scrolls a tall content (its height told) and brings a place to the middle.
    func testTheMotionsNumberAndTheFramesScroll() throws {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 1180)
        window.isHidden = false
        defer { window.isHidden = true }
        let controller = FlipCardController()
        controller.reduceMotion = { false }
        var told: ReliefCardActions?
        controller.content = { _, actions in
            told = actions
            return AnyView(Color.clear.frame(height: 3_000))
        }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: nil))
        controller.closeNow()
        controller.open(ReliefCardOpening(subject: .event("b"), source: .box, from: nil))
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        XCTAssertEqual(controller.state.phase, .opening, "the first card's motion does not mark the second open")
        RunLoop.main.run(until: Date().addingTimeInterval(1.0))
        XCTAssertEqual(controller.state.phase, .open)
        told?.contentHeight(3_000)
        view.layoutIfNeeded()
        let scroll = try XCTUnwrap(Self.all(view).compactMap { $0 as? CardScrollView }.first)
        XCTAssertEqual(scroll.contentSize.height, 3_000, accuracy: 0.5, "the frame scrolls the content's height")
        var positions: [CardScrollPosition] = []
        controller.onScroll = { positions.append($0) }
        told?.reveal(CGRect(x: 0, y: 2_000, width: 100, height: 40))
        RunLoop.main.run(until: Date().addingTimeInterval(0.6))
        let last = try XCTUnwrap(positions.last)
        XCTAssertEqual(last.offset + last.viewport / 2, 2_020, accuracy: 1, "the place is in the middle of what shows")
        XCTAssertEqual(last.content, 3_000, accuracy: 0.5)
        controller.closeNow()
    }

    private static func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap(all)
    }
}
