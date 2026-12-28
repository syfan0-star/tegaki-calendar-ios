import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.5; role F's frame, fix of role Y's review): the frame's card is in the view tree only while it shows. A
// hidden card's buttons have no size and are not read, but the UI tests' tree still has them: `app.buttons["閉じる"]` of the colour panel
// found the card's 「閉じる」 (`card.close`) and could not tap it (`ColorPanelUITests.testThePanelOnTheBottomBar`).

@MainActor
final class FlipCardTreeTests: XCTestCase {
    private func buttons(_ view: UIView) -> [String] {
        ([view] + Self.all(view)).compactMap { ($0 as? UIButton)?.accessibilityIdentifier }.filter { $0.hasPrefix("card.") }.sorted()
    }

    private static func all(_ view: UIView) -> [UIView] {
        view.subviews.flatMap { [$0] + all($0) }
    }

    private func frame(reduced: Bool) -> (FlipCardController, FlipCardHostView) {
        let controller = FlipCardController()
        controller.reduceMotion = { reduced }
        controller.content = { _, _ in AnyView(Text("card")) }
        let view = FlipCardHostView(frame: CGRect(x: 0, y: 0, width: 820, height: 1_180))
        view.controller = controller
        controller.host = view
        return (controller, view)
    }

    private let four = ["card.back", "card.close", "card.next", "card.previous"]

    /// Before the first card, between two and after the last none of the frame's buttons is in the tree; while a card shows, all four.
    func testTheCardIsInTheTreeOnlyWhileItShows() {
        let (controller, view) = frame(reduced: true)
        XCTAssertEqual(buttons(view), [], "no card yet")
        for id in ["a", "b"] {
            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event(id), source: .box, from: nil)))
            XCTAssertEqual(buttons(view), four)
            controller.closeNow()
            XCTAssertEqual(buttons(view), [], "the card is gone, its buttons too")
        }
    }

    /// The card comes back under the motion's picture and over the curtain (the hollow is the paper's, under both), so a tap on the card is
    /// the card's: the curtain would take it and close the card.
    func testTheCardIsOverTheHollow() {
        let (controller, view) = frame(reduced: false)
        let before = view.subviews.count
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: CGRect(x: 40, y: 40, width: 100, height: 60))))
        let card = view.subviews.firstIndex { !buttons($0).isEmpty }
        XCTAssertEqual(card, 2, "the hollow, the curtain, the card")
        controller.closeNow()
        XCTAssertEqual(view.subviews.count, before)
    }

    /// A tap in the middle of the card is the card's, at the first opening and once it has come back into the tree; a tap beside it is the
    /// curtain's.
    func testATapOnTheCardIsNotTheCurtains() throws {
        for reduced in [true, false] {
            let (controller, view) = frame(reduced: reduced)
            for id in ["a", "b"] {
                XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event(id), source: .box, from: nil)))
                let card = try XCTUnwrap(view.subviews.first { !buttons($0).isEmpty })
                let on = try XCTUnwrap(view.hitTest(CGPoint(x: card.frame.midX, y: card.frame.midY), with: nil))
                XCTAssertTrue(on.isDescendant(of: card), "\(id), reduced \(reduced)")
                let beside = try XCTUnwrap(view.hitTest(CGPoint(x: 4, y: view.bounds.midY), with: nil))
                XCTAssertFalse(beside.isDescendant(of: card), "\(id), reduced \(reduced)")
                XCTAssertEqual(beside.frame, view.bounds, "the curtain")
                controller.closeNow()
            }
        }
    }

    /// The card is named for what its shown face is of (`card.day`, `card.event`; the UI tests of §5.5 look for them): an event's card over
    /// a day's is the event's, the way back is the day's again, and nothing of a card stays in the tree once it closed.
    func testTheCardIsNamedForItsShownFace() throws {
        for reduced in [true, false] {
            let (controller, view) = frame(reduced: reduced)
            func names() -> [String] {
                view.layoutIfNeeded()
                return view.subviews.compactMap(\.accessibilityIdentifier).filter { $0.hasPrefix("card.") }
            }
            XCTAssertEqual(names(), [], "no card yet")
            let day = try XCTUnwrap(DayKey(ymd: "2026-10-08"))
            XCTAssertTrue(controller.open(ReliefCardOpening(subject: .day(day, pressed: "a"), source: .slab, from: nil)))
            XCTAssertEqual(names(), ["card.day"], "reduced \(reduced)")
            controller.push(event: "a")
            XCTAssertEqual(names(), ["card.event"], "reduced \(reduced)")
            controller.back()
            XCTAssertEqual(names(), ["card.day"], "reduced \(reduced)")
            controller.closeNow()
            XCTAssertEqual(names(), [])
        }
    }
}
