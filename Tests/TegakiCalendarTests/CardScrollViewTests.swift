import CoreGraphics
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.5, §5.4 CardScrollViewTests; RF-43, RF-57, L289, 0r-64; role F): start4. When a second finger
// touches a touch group that began in the margin (「指でも書く」 on), every recogniser under the margin (the drawing one and a
// counting one added for the test) is turned off once and on again (the stroke is dropped). A group that began outside, one
// finger, and 「指でも書く」 off turn nothing off. The guard: a stand-in tree without another recogniser of the drawing
// recogniser's type is left as it is, and one line is written once (a second walk writes nothing).

/// A recogniser that counts how often it was turned off.
private final class CountingRecognizer: UIPanGestureRecognizer {
    var offs = 0
    override var isEnabled: Bool {
        didSet { if !isEnabled { offs += 1 } }
    }
}

/// The drawing recogniser's stand-in type and a twin of it (PencilKit has one beside the public one).
private final class DrawingStandIn: UIGestureRecognizer {
    var offs = 0
    override var isEnabled: Bool {
        didSet { if !isEnabled { offs += 1 } }
    }
}

@MainActor
final class CardScrollViewTests: XCTestCase {
    private var notes: [String] = []

    override func setUp() {
        super.setUp()
        CardScrollView.guardNoted = false
        notes = []
    }

    override func tearDown() {
        CardScrollView.guardNoted = false
        super.tearDown()
    }

    /// The card's scroll view with a margin (y 100…300) holding the drawing recogniser, its twin in a subview and a counting one.
    private func make(twin: Bool) -> (scroll: CardScrollView, drawing: DrawingStandIn, twin: DrawingStandIn?, counting: CountingRecognizer) {
        let scroll = CardScrollView(frame: CGRect(x: 0, y: 0, width: 400, height: 600))
        let margin = UIView(frame: CGRect(x: 0, y: 100, width: 400, height: 200))
        let inner = UIView(frame: margin.bounds)
        margin.addSubview(inner)
        scroll.addSubview(margin)
        let drawing = DrawingStandIn(target: nil, action: nil)
        margin.addGestureRecognizer(drawing)
        let counting = CountingRecognizer(target: nil, action: nil)
        margin.addGestureRecognizer(counting)
        var other: DrawingStandIn?
        if twin {
            let recognizer = DrawingStandIn(target: nil, action: nil)
            inner.addGestureRecognizer(recognizer)
            other = recognizer
        }
        scroll.margin = margin
        scroll.marginDrawing = { drawing }
        scroll.note = { [unowned self] in self.notes.append($0) }
        scroll.fingerWrites = true
        return (scroll, drawing, other, counting)
    }

    func testASecondFingerInAGroupThatBeganInTheMarginTurnsEverythingOffOnce() {
        let card = make(twin: true)
        card.scroll.touches(1, first: CGPoint(x: 50, y: 150))
        XCTAssertTrue(card.scroll.startedInMargin)
        XCTAssertEqual(card.drawing.offs, 0, "one finger writes")
        card.scroll.touches(2, first: CGPoint(x: 50, y: 150))
        XCTAssertEqual(card.drawing.offs, 1)
        XCTAssertEqual(card.twin?.offs, 1)
        XCTAssertEqual(card.counting.offs, 1, "every recogniser under the margin, not only the drawing one")
        XCTAssertTrue(card.drawing.isEnabled)
        XCTAssertTrue(card.counting.isEnabled, "on again at once")
        card.scroll.touches(3, first: CGPoint(x: 50, y: 150))
        XCTAssertEqual(card.drawing.offs, 1, "once, at the second finger")
        XCTAssertTrue(notes.isEmpty)
    }

    func testOutsideTheMarginOneFingerAndFingerDrawingOffTurnNothingOff() {
        let outside = make(twin: true)
        outside.scroll.touches(1, first: CGPoint(x: 50, y: 450))
        outside.scroll.touches(2, first: CGPoint(x: 50, y: 450))
        XCTAssertFalse(outside.scroll.startedInMargin)
        XCTAssertEqual(outside.drawing.offs + outside.counting.offs, 0)
        let off = make(twin: true)
        off.scroll.fingerWrites = false
        off.scroll.touches(1, first: CGPoint(x: 50, y: 150))
        off.scroll.touches(2, first: CGPoint(x: 50, y: 150))
        XCTAssertEqual(off.drawing.offs + off.counting.offs, 0)
    }

    /// 1.9: two fingers that land at the same instant, one of them in the margin, and a second finger that lands there beside a first one outside:
    /// the margin's line is dropped and the two scroll. Two fingers outside, and one, are as before.
    func testTwoFingersAtOneInstant() {
        let margin = CGPoint(x: 50, y: 150), beside = CGPoint(x: 50, y: 450)
        for landed in [[margin, beside], [beside, margin], [margin, margin]] {
            let card = make(twin: true)
            card.scroll.touches(1, first: beside, landed: [beside]) // the group before
            card.scroll.touches(2, first: landed[0], landed: landed)
            XCTAssertEqual(card.drawing.offs, 1, "\(landed)")
            XCTAssertEqual(card.twin?.offs, 1, "\(landed)")
            card.scroll.touches(3, first: landed[0], landed: [margin])
            XCTAssertEqual(card.drawing.offs, 1, "once")
        }
        let second = make(twin: true)
        second.scroll.touches(1, first: beside, landed: [beside])
        XCTAssertFalse(second.scroll.startedInMargin)
        second.scroll.touches(2, first: beside, landed: [margin])
        XCTAssertEqual(second.drawing.offs, 1)
        XCTAssertFalse(second.scroll.startedInMargin, "the first finger scrolls on when it is left alone")
        let outside = make(twin: true)
        outside.scroll.touches(2, first: beside, landed: [beside, beside])
        outside.scroll.touches(1, first: margin, landed: [margin])
        XCTAssertEqual(outside.drawing.offs, 0)
    }

    /// The guard: no twin of the drawing recogniser's type → nothing is turned off; one line, once.
    func testTheGuard() {
        let card = make(twin: false)
        card.scroll.touches(1, first: CGPoint(x: 50, y: 150))
        card.scroll.touches(2, first: CGPoint(x: 50, y: 150))
        XCTAssertEqual(card.drawing.offs, 0)
        XCTAssertEqual(card.counting.offs, 0)
        XCTAssertEqual(notes.count, 1)
        let again = make(twin: false)
        again.scroll.touches(1, first: CGPoint(x: 50, y: 150))
        again.scroll.touches(2, first: CGPoint(x: 50, y: 150))
        XCTAssertEqual(notes.count, 1, "the line is written once")
        XCTAssertEqual(CardScrollView.start4(margin: again.scroll.margin!, drawing: again.drawing, note: { _ in }), .guarded)
    }

    /// One finger that began in the margin does not start the scroll (「指でも書く」 on).
    func testTheScrollsPanDoesNotBeginForOneFingerInTheMargin() {
        let card = make(twin: true)
        card.scroll.touches(1, first: CGPoint(x: 50, y: 150))
        XCTAssertFalse(card.scroll.gestureRecognizerShouldBegin(card.scroll.panGestureRecognizer))
        card.scroll.touches(1, first: CGPoint(x: 50, y: 450))
        XCTAssertTrue(card.scroll.gestureRecognizerShouldBegin(card.scroll.panGestureRecognizer))
    }

    func testTheTrackersForm() {
        let tracker = CardTouchTracker(target: nil, action: nil)
        XCTAssertFalse(tracker.cancelsTouchesInView)
        XCTAssertFalse(tracker.delaysTouchesBegan)
        XCTAssertFalse(tracker.canPrevent(UIPanGestureRecognizer()))
        XCTAssertFalse(tracker.canBePrevented(by: UIPanGestureRecognizer()))
    }
}
