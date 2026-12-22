import CoreGraphics
import Layout
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.4, §5.4 FlipPrebuildTests; L289, 0r-56; role F): the slab's picture and the card's face are built
// when a finger lifts on a slab (a tap candidate), in the frozen double tap's wait, so the flip starts at once when the single tap
// arrives. A touch that begins within `secondTapWithin` of that lift (the touches' own times) makes it a double tap: what was
// built is dropped. The opening takes what was built (no second face); another subject builds its own.

@MainActor
final class FlipPrebuildTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 14)

    func testThePrebuildsBook() {
        var book = FlipPrebuild()
        XCTAssertTrue(book.candidate(.event("e"), liftedAt: 10))
        XCTAssertFalse(book.candidate(.event("e"), liftedAt: 10.5), "the same is built already")
        XCTAssertFalse(book.touchBegan(at: 10.85), "0.35 s after the lift: a new tap, kept")
        XCTAssertTrue(book.touchBegan(at: 10.75), "0.25 s after the lift: a double tap, dropped")
        XCTAssertFalse(book.take(.event("e")))
        XCTAssertTrue(book.candidate(.day(day, pressed: nil), liftedAt: 20))
        XCTAssertFalse(book.take(.event("e")), "another subject")
        XCTAssertFalse(book.take(.day(day, pressed: nil)), "taking empties the book")
        book.candidate(.event("e"), liftedAt: 30)
        XCTAssertFalse(book.touchBegan(at: 29.9), "a touch before the lift is not after it")
        XCTAssertTrue(book.take(.event("e")))
    }

    func testTheControllerBuildsInTheWaitAndOpensWithIt() {
        let controller = FlipCardController()
        controller.prepare(.event("e"), liftedAt: 5)
        XCTAssertEqual(controller.facesMade, 1, "built at the lift")
        controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: nil))
        XCTAssertEqual(controller.facesMade, 1, "the opening takes the built face")
        controller.close()
        XCTAssertEqual(controller.facesMade, 1)
    }

    func testADoubleTapDropsWhatWasBuilt() {
        let controller = FlipCardController()
        controller.prepare(.day(day, pressed: "a"), liftedAt: 5)
        controller.touchBegan(at: 5.2)
        controller.open(ReliefCardOpening(subject: .day(day, pressed: "a"), source: .slab, from: nil))
        XCTAssertEqual(controller.facesMade, 2, "dropped: the opening makes its own")
    }

    func testNothingIsBuiltWhileACardIsShown() {
        let controller = FlipCardController()
        controller.open(ReliefCardOpening(subject: .event("a"), source: .box, from: nil))
        controller.prepare(.event("b"), liftedAt: 1)
        XCTAssertEqual(controller.facesMade, 1)
    }

    /// MotionPlan's times (§3.4): 600 ms open, 470 ms close; reduced motion cross-fades.
    func testTheMotionsTimes() {
        XCTAssertEqual(MotionPlan.make(reduceMotion: false), .full)
        XCTAssertEqual(MotionPlan.make(reduceMotion: true), .reduced)
        XCTAssertEqual(MotionPlan.full.open, 0.6, accuracy: 0.001)
        XCTAssertEqual(MotionPlan.full.close, 0.47, accuracy: 0.001)
        XCTAssertFalse(MotionPlan.reduced.moves)
    }
}
