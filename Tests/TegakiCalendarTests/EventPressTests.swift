import Layout
import UIKit
import UIKit.UIGestureRecognizerSubclass
import XCTest
@testable import TegakiCalendar

// 1.5 (docs/R1_5_CONTRACT.md §5.5, the Z rows; §3.2, §3.3, §3.6, §3.7, §2.1): the finger's long press outside the canvas
// (`Ink/EventPress.swift`), as tables. The numbers, the palm rule (`pressAllowed`: an Apple Pencil on the paper, the 1.5 s
// after it lifts, a palm-sized touch, another touch), the finger's own stroke (`pressStrokeIds`), the rule of §3.7 (a), the
// parts of a selected event, and the pressing finger's state (`EventPressTracker`): no press after a Pencil touched since the
// touch-down, a UIKit cancel is a cancel and never an end, one began gets exactly one ended or cancelled, the 10 pt slop
// latch is `.ended(moved:)`, the canvas leaving cancels with `.window`, the stroke of a press let go in place comes once (also
// when PencilKit began it late and it landed after the end, §14.34, with the line the UI tests' app output gets of it).
// The recognisers' own setting and their palm rule when a touch comes down and while it moves (stand-in touches,
// `touchesBegan` and `touchesMoved` read through their side effects: a recogniser's `state` set outside UIKit's delivery of
// touches is not kept, as the frozen `InkCanvasViewTests` notes), and the sizes that decide in the record (§14.32). The
// canvas's wiring of all this is `InkCanvasEventPressTests`.
//
// The mutations of §5.8 these catch: MZ1 (`pressAllowed` without the 1.5 s after a Pencil lifted), MZ8 (the second asking
// without `pencilTouched`: `mayBegin`), MZ9 (the tracker taking a recogniser's `.cancelled` for `.ended`). Of §14.32: MZ10
// (the palm's number back to 32: `testTheNumbers` and the rows from 37.15 to 68), MZ12 and MZ14 (no size check while the
// press's or the drag's touch moves: the touch that grows).

@MainActor
final class EventPressTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_790_000_000)
    private let event = EventHit(eventId: "e1", paperRect: CGRect(x: 300, y: 800, width: 150, height: 80), kind: .timedBox)

    // MARK: The numbers and the palm rule (§2.1, §3.3)

    func testTheNumbers() {
        XCTAssertEqual(EventPress.duration, 0.5, "「指でも書く」 off")
        XCTAssertEqual(EventPress.durationWithFinger, 0.7, "「指でも書く」 on")
        XCTAssertEqual(EventPress.allowableMovement, 10)
        XCTAssertEqual(EventPress.palmHold, 1.5)
        XCTAssertEqual(EventPress.palmRadius, 68)
        XCTAssertEqual(EventPress.strokeTimeWindow, 0.1, "the press's stroke from 0.1 s before the touch-down …")
        XCTAssertEqual(EventPress.strokeTimeAfter, EventPress.duration, "… to 0.5 s after it, the shortest press (§14.34)")
        XCTAssertEqual(EventPress.strokeReach, 10, "… within 10 pt")
        XCTAssertEqual(EventPress.duration(allowFinger: false), 0.5, "the setting decides (§3.15)")
        XCTAssertEqual(EventPress.duration(allowFinger: true), 0.7)
        XCTAssertEqual(EventDrag.touchSlop, EventPress.allowableMovement, "the slop latch and the press move the same 10 pt")
        XCTAssertNotEqual(EventPress.palmHold, InkCanvasView.palmHold, "two numbers side by side: the band's 0.5 s stays")
    }

    /// `pressAllowed` (§3.3 1–4): a finger alone is a press; a Pencil on the paper, a Pencil lifted 1.0 s ago, a touch of 69 pt
    /// and another touch are not; 1.6 s after the lift, a touch of 67 pt (and XCUITest's 37.15 on the 13-inch iPad) and a clock
    /// set back (the lift "later" than now) are. The sizes of §14.32: 52.2 and 62.6 are taken, 73.1 and 93.9 are not
    /// (the 10, 12, 14 and 18 mm steps of a 132 pt-per-inch iPad, an inference).
    func testPressAllowedTable() {
        func allowed(radius: CGFloat = 10, pencils: Int = 0, others: Int = 0, lift: TimeInterval? = nil) -> Bool {
            EventPress.pressAllowed(touchRadius: radius, pencilsDown: pencils, otherTouches: others,
                                    lastPencilUp: lift.map { t0.addingTimeInterval(-$0) }, now: t0)
        }
        XCTAssertTrue(allowed(), "a finger alone")
        XCTAssertFalse(allowed(pencils: 1), "a Pencil touches the paper")
        XCTAssertFalse(allowed(lift: 0), "the Pencil lifted just now")
        XCTAssertFalse(allowed(lift: 1.0), "1.0 s after the Pencil lifted (MZ1)")
        XCTAssertFalse(allowed(lift: 1.49), "1.49 s after")
        XCTAssertTrue(allowed(lift: 1.5), "1.5 s after: no longer held")
        XCTAssertTrue(allowed(lift: 1.6), "1.6 s after")
        XCTAssertTrue(allowed(lift: -5), "the clock was set back: nothing holds")
        XCTAssertTrue(allowed(radius: 67), "67 pt")
        XCTAssertTrue(allowed(radius: 68), "68 pt: not larger than the palm's number")
        XCTAssertFalse(allowed(radius: 69), "69 pt: a palm")
        XCTAssertTrue(allowed(radius: 37.15), "XCUITest's finger on the 13-inch iPad simulator (run 46895704366)")
        XCTAssertTrue(allowed(radius: 52.2), "a flat finger pad, 10 mm on a 132 pt-per-inch iPad [inference]")
        XCTAssertTrue(allowed(radius: 62.6), "the 12 mm step")
        XCTAssertFalse(allowed(radius: 73.1), "the 14 mm step")
        XCTAssertFalse(allowed(radius: 93.9), "the side of a writing hand, 18 mm [inference]")
        XCTAssertFalse(allowed(radius: .infinity), "a size that is not finite counts as a palm")
        XCTAssertFalse(allowed(radius: .nan), "a size that is not a number counts as a palm")
        XCTAssertTrue(allowed(others: 0), "no other touch")
        XCTAssertFalse(allowed(others: 1), "another finger, Pencil or palm on the paper")
        XCTAssertEqual(EventPress.refusal(touchRadius: 120, pencilsDown: 1, otherTouches: 2, lastPencilUp: t0, now: t0), .pencilDown,
                       "the first reason in §3.3's order")
        XCTAssertEqual(EventPress.refusal(touchRadius: 120, pencilsDown: 0, otherTouches: 2, lastPencilUp: t0, now: t0), .pencilRecent)
        XCTAssertEqual(EventPress.refusal(touchRadius: 120, pencilsDown: 0, otherTouches: 2, lastPencilUp: nil, now: t0), .palmSized)
        XCTAssertEqual(EventPress.refusal(touchRadius: 10, pencilsDown: 0, otherTouches: 2, lastPencilUp: nil, now: t0), .otherTouches)
        XCTAssertNil(EventPress.refusal(touchRadius: 10, pencilsDown: 0, otherTouches: 0, lastPencilUp: nil, now: t0))
    }

    // MARK: The finger's own stroke (§3.6, §3.7)

    /// `pressStrokeIds`: created from 0.1 s before the touch-down to 0.5 s after it (§14.34; 0.1 s either side until D1'') and
    /// starting within 10 screen pt of it (paper points × zoom), at most one id; empty when a Pencil touched during the press.
    func testPressStrokeIdsTable() {
        let down = CGPoint(x: 400, y: 700)
        func stroke(_ id: String, after seconds: TimeInterval, dx: CGFloat = 0, dy: CGFloat = 0) -> PressStrokeCandidate {
            PressStrokeCandidate(id: id, createdAt: t0.addingTimeInterval(seconds), firstPoint: CGPoint(x: down.x + dx, y: down.y + dy))
        }
        func ids(_ candidates: [PressStrokeCandidate], zoom: CGFloat = 1, pencil: Bool = false) -> [String] {
            EventPress.pressStrokeIds(candidates, touchDownAt: t0, touchDownPoint: down, zoom: zoom, pencilTouched: pencil)
        }
        XCTAssertEqual(ids([stroke("a", after: 0.05)]), ["a"], "0.05 s after the touch-down")
        XCTAssertEqual(ids([stroke("a", after: -0.05)]), ["a"], "0.05 s before it (the clocks of the touch and the stroke)")
        XCTAssertEqual(ids([stroke("a", after: 0.109)]), ["a"], "0.109 s after: PencilKit began late (D1'' run 47005343720)")
        XCTAssertEqual(ids([stroke("a", after: 0.2)]), ["a"], "0.2 s after: PencilKit began later still (§14.34)")
        XCTAssertEqual(ids([stroke("a", after: 0.5)]), ["a"], "0.5 s after: the last moment taken, the shortest press")
        XCTAssertEqual(ids([stroke("a", after: 0.51)]), [], "0.51 s after: begun after a press could have been let go")
        XCTAssertEqual(ids([stroke("a", after: -0.09)]), ["a"], "0.09 s before: the side before the touch-down is as it was")
        XCTAssertEqual(ids([stroke("a", after: -0.11)]), [], "0.11 s before: a dot written just before the press is not taken")
        XCTAssertEqual(ids([stroke("a", after: 0, dx: 8)]), ["a"], "8 pt away")
        XCTAssertEqual(ids([stroke("a", after: 0, dx: 14)]), [], "14 pt away")
        XCTAssertEqual(ids([stroke("a", after: 0, dx: 8)], zoom: 2), [], "8 lu at zoom 2 is 16 pt")
        XCTAssertEqual(ids([stroke("a", after: 0, dx: 8)], zoom: 0.5), ["a"], "8 lu at zoom 0.5 is 4 pt")
        XCTAssertEqual(ids([stroke("a", after: 0)], pencil: true), [], "a Pencil touched during the press: nothing is taken")
        XCTAssertEqual(ids([stroke("pencil", after: 0.8), stroke("finger", after: 0.01, dx: 3)]), ["finger"],
                       "of two strokes, the one of the rule (0.3 s until §14.34, now inside the rule: 0.8)")
        XCTAssertEqual(ids([stroke("other", after: 0.3), stroke("finger", after: 0.109, dx: 3)]), ["finger"],
                       "both qualify since §14.34: the nearer in time")
        XCTAssertEqual(ids([stroke("late", after: 0.08), stroke("early", after: 0.01, dy: 6)]), ["early"], "both qualify: the nearer in time")
        XCTAssertEqual(ids([]), [])
        XCTAssertEqual(ids([stroke("a", after: 0)], zoom: 0), [], "no zoom, no distance")
    }

    /// §3.7 (a), the lead's decision after S0'': the switch drops the finger's stroke only over an event, never under a Pencil.
    func testTheFingerStrokeIsDroppedOverAnEventOnly() {
        XCTAssertTrue(EventPress.dropsFingerStroke(hit: event, pencilsDown: 0))
        XCTAssertFalse(EventPress.dropsFingerStroke(hit: event, pencilsDown: 1), "a Pencil writes: its stroke is never cut")
        XCTAssertFalse(EventPress.dropsFingerStroke(hit: nil, pencilsDown: 0), "an empty slot keeps writing (§3.6)")
    }

    // MARK: A selected event (§3.2, §3.5)

    func testTheSelectedEventsParts() {
        let box = CGRect(x: 100, y: 100, width: 80, height: 200)
        XCTAssertEqual(EventPress.handleCentre(.start, of: box), CGPoint(x: 140, y: 100))
        XCTAssertEqual(EventPress.handleCentre(.end, of: box), CGPoint(x: 140, y: 300))
        XCTAssertEqual(EventPress.selectionPart(at: CGPoint(x: 140, y: 200), selection: box, zoom: 1), .box)
        XCTAssertEqual(EventPress.selectionPart(at: CGPoint(x: 140, y: 85), selection: box, zoom: 1), .handle(.start), "above the top edge")
        XCTAssertEqual(EventPress.selectionPart(at: CGPoint(x: 140, y: 315), selection: box, zoom: 1), .handle(.end), "below the bottom edge")
        XCTAssertNil(EventPress.selectionPart(at: CGPoint(x: 140, y: 330), selection: box, zoom: 1), "30 pt below: outside")
        XCTAssertNil(EventPress.selectionPart(at: CGPoint(x: 140, y: 85), selection: box, zoom: 2), "15 lu at zoom 2 is 30 pt: outside")
        XCTAssertNil(EventPress.selectionPart(at: CGPoint(x: 50, y: 200), selection: box, zoom: 1))
        XCTAssertNil(EventPress.selectionPart(at: CGPoint(x: 140, y: 200), selection: nil, zoom: 1), "no selection")
        let thin = CGRect(x: 100, y: 100, width: 80, height: 6)
        XCTAssertEqual(EventPress.selectionPart(at: CGPoint(x: 140, y: 103), selection: thin, zoom: 1), .box, "the middle of a short box")
        XCTAssertEqual(EventPress.Refusal.pencilTouched, .pencilTouched)
        XCTAssertEqual(EventPressTracker.Source(.box), .selectedDrag)
        XCTAssertEqual(EventPressTracker.Source(.handle(.end)), .handle(.end))
    }

    // MARK: The pressing finger (§2.1, §3.3, §5.5)

    /// §3.3's second asking: a palm comes down, a Pencil 0.2 s later, the press would be recognised 0.6 s in — it never begins
    /// (`pencilTouched`); the next finger's touch-down starts afresh. A press may not begin while one runs.
    func testNoPressAfterAPencilTouchedSinceTheTouchDown() {
        var tracker = EventPressTracker()
        tracker.touchDown(at: t0, paper: CGPoint(x: 10, y: 10), screen: CGPoint(x: 5, y: 5))
        XCTAssertEqual(tracker.phase, .touching)
        XCTAssertTrue(tracker.mayBegin(admitted: true), "a finger alone may begin")
        XCTAssertFalse(tracker.mayBegin(admitted: false), "the palm rule asked again says no")
        XCTAssertNil(tracker.pencilDown(), "nothing runs: nothing to cancel, the finger is marked")
        XCTAssertTrue(tracker.pencilTouched)
        XCTAssertFalse(tracker.mayBegin(admitted: true), "a Pencil touched since the touch-down (MZ8)")
        XCTAssertEqual(tracker.step(.began, .press, paper: CGPoint(x: 10, y: 10), screen: CGPoint(x: 5, y: 5), zoom: 1, hit: event), [],
                       "no pressBegan")
        tracker.touchDown(at: t0.addingTimeInterval(3), paper: CGPoint(x: 20, y: 20), screen: CGPoint(x: 10, y: 10))
        XCTAssertFalse(tracker.pencilTouched, "a new touch-down forgets the mark")
        XCTAssertTrue(tracker.mayBegin(admitted: true))
        XCTAssertEqual(tracker.step(.began, .press, paper: CGPoint(x: 20, y: 20), screen: CGPoint(x: 10, y: 10), zoom: 1, hit: event),
                       [.pressBegan(event, paper: CGPoint(x: 20, y: 20), screen: CGPoint(x: 10, y: 10), zoom: 1)])
        XCTAssertFalse(tracker.mayBegin(admitted: true), "not while one runs")
    }

    /// A recogniser's `.cancelled` (UIKit's own: no reason) is `.cancelled(.inactive)`, once, and never `.ended`; the
    /// recogniser's reason when it has one (a palm while it runs: `.palm`); an end or a cancel with nothing running sends nothing.
    func testAUIKitCancelIsACancelNeverAnEnd() {
        var tracker = EventPressTracker()
        let p = CGPoint(x: 300, y: 820)
        tracker.touchDown(at: t0, paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: event)
        XCTAssertEqual(tracker.step(.cancelled, .press, paper: p, screen: p, zoom: 1), [.cancelled(.inactive)], "MZ9")
        XCTAssertEqual(tracker.step(.ended, .press, paper: p, screen: p, zoom: 1), [], "nothing runs any more")
        XCTAssertEqual(tracker.step(.cancelled, .press, paper: p, screen: p, zoom: 1), [])
        XCTAssertEqual(tracker.phase, .idle)

        tracker.touchDown(at: t0.addingTimeInterval(2), paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: event)
        XCTAssertEqual(tracker.step(.cancelled, .press, paper: p, screen: p, zoom: 1, reason: .palm), [.cancelled(.palm)],
                       "the touch grew to a palm after the press")
        // A cancel the canvas sends first (a Pencil): the recogniser's own `.cancelled` that follows sends nothing.
        tracker.touchDown(at: t0.addingTimeInterval(4), paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: event)
        XCTAssertEqual(tracker.pencilDown(), .cancelled(.pencil))
        XCTAssertEqual(tracker.step(.cancelled, .press, paper: p, screen: p, zoom: 1, reason: .pencil), [])
    }

    /// Every began — the press's, a selected event's drag's, a handle's — gets exactly one end or one cancel, whatever comes after
    /// it; a selected event's drag begins at the touch-down point and moves to where the recogniser began; the press's
    /// `moved` is the 10 screen pt latch (at the began's zoom), and it stays true once true.
    func testEveryBeganGetsExactlyOneEnd() {
        var tracker = EventPressTracker()
        var sent: [EventGesture] = []
        let a = CGPoint(x: 300, y: 820)

        // The press: 4 lu at zoom 2 is 8 pt (not moved), 6 lu is 12 pt (moved); back where it began, still moved.
        tracker.touchDown(at: t0, paper: a, screen: a)
        sent += tracker.step(.began, .press, paper: a, screen: a, zoom: 2, hit: event)
        sent += tracker.step(.changed, .press, paper: CGPoint(x: a.x, y: a.y + 4), screen: a, zoom: 2)
        XCTAssertFalse(tracker.pastSlop, "8 pt: within the slop")
        sent += tracker.step(.changed, .press, paper: CGPoint(x: a.x, y: a.y + 6), screen: a, zoom: 2)
        XCTAssertTrue(tracker.pastSlop, "12 pt")
        XCTAssertTrue(tracker.mayAutoScroll(holding: true), "held and past the slop")
        XCTAssertFalse(tracker.mayAutoScroll(holding: false), "the screen does not hold it (a finger writing on an empty slot)")
        sent += tracker.step(.ended, .press, paper: a, screen: a, zoom: 2)
        XCTAssertEqual(sent.last, .ended(paper: a, screen: a, moved: true), "moved: the latch, not where it ended")
        sent += tracker.step(.ended, .press, paper: a, screen: a, zoom: 2)

        // The press let go in place.
        tracker.touchDown(at: t0.addingTimeInterval(2), paper: a, screen: a)
        sent += tracker.step(.began, .press, paper: a, screen: a, zoom: 1, hit: nil)
        sent += tracker.step(.changed, .press, paper: CGPoint(x: a.x + 9, y: a.y), screen: a, zoom: 1)
        sent += tracker.step(.ended, .press, paper: CGPoint(x: a.x + 9, y: a.y), screen: a, zoom: 1)
        XCTAssertEqual(sent.last, .ended(paper: CGPoint(x: a.x + 9, y: a.y), screen: a, moved: false), "9 pt: in place")

        // A selected event's drag: the began at the touch-down point, then the move to where the pan began.
        let b = CGPoint(x: a.x, y: a.y + 30)
        tracker.touchDown(at: t0.addingTimeInterval(4), paper: a, screen: CGPoint(x: 1, y: 2))
        let began = tracker.step(.began, .selectedDrag, paper: b, screen: CGPoint(x: 1, y: 32), zoom: 1)
        XCTAssertEqual(began, [.selectedDrag(phase: .began, paper: a, screen: CGPoint(x: 1, y: 2)),
                               .selectedDrag(phase: .changed, paper: b, screen: CGPoint(x: 1, y: 32))])
        sent += began
        sent += tracker.step(.changed, .press, paper: b, screen: b, zoom: 1)
        XCTAssertEqual(sent.last, .selectedDrag(phase: .changed, paper: b, screen: CGPoint(x: 1, y: 32)),
                       "another recogniser's action is not this gesture's")
        sent += tracker.step(.ended, .selectedDrag, paper: b, screen: b, zoom: 1)
        XCTAssertEqual(sent.last, .selectedDrag(phase: .ended, paper: b, screen: b))

        // A handle cancelled by a second finger, then the recogniser's own cancel and end.
        tracker.touchDown(at: t0.addingTimeInterval(6), paper: a, screen: a)
        sent += tracker.step(.began, .handle(.end), paper: a, screen: a, zoom: 1)
        XCTAssertEqual(sent.last, .handle(.end, phase: .began, paper: a, screen: a))
        if let cancel = tracker.cancel(.secondFinger) { sent.append(cancel) }
        sent += tracker.step(.cancelled, .handle(.end), paper: a, screen: a, zoom: 1, reason: .secondFinger)
        sent += tracker.step(.ended, .handle(.end), paper: a, screen: a, zoom: 1)
        XCTAssertEqual(sent.last, .cancelled(.secondFinger))

        let begins = sent.filter(\.begins).count
        let ends = sent.filter(\.ends).count
        XCTAssertEqual(begins, 4)
        XCTAssertEqual(ends, begins, "one end or cancel for each began: \(sent)")
        XCTAssertFalse(EventGesture.selectedDrag(phase: .changed, paper: a, screen: a).ends)
        XCTAssertFalse(EventGesture.moved(paper: a, screen: a).begins)
    }

    /// The canvas leaving (`detach()`, R4-14): `.cancelled(.window)` when something runs, nothing otherwise; everything forgotten.
    func testTheCanvasLeavingCancelsWithWindow() {
        var tracker = EventPressTracker()
        XCTAssertNil(tracker.detach(), "nothing runs")
        let p = CGPoint(x: 300, y: 820)
        tracker.touchDown(at: t0, paper: p, screen: p)
        XCTAssertNil(tracker.detach(), "a finger that has not begun")
        tracker.touchDown(at: t0, paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: event)
        XCTAssertEqual(tracker.detach(), .cancelled(.window))
        XCTAssertEqual(tracker, EventPressTracker(), "everything forgotten")
    }

    /// §3.6: after a press on an empty slot let go in place, the finger's stroke goes to the screen once, from the batch that
    /// holds it; a press over an event, one that moved or one with a Pencil wait for none; a Pencil during the press: empty.
    func testThePressStrokeComesOnce() {
        var tracker = EventPressTracker()
        let p = CGPoint(x: 400, y: 700)
        let finger = PressStrokeCandidate(id: "finger", createdAt: t0.addingTimeInterval(0.02), firstPoint: p)
        let other = PressStrokeCandidate(id: "other", createdAt: t0.addingTimeInterval(0.6), firstPoint: CGPoint(x: 900, y: 100))
        tracker.touchDown(at: t0, paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: nil)
        XCTAssertNil(tracker.strokesLanded([finger]), "not before the end")
        _ = tracker.step(.ended, .press, paper: p, screen: p, zoom: 1)
        XCTAssertNil(tracker.strokesLanded([other]), "not this press's stroke: it may come with a later batch")
        XCTAssertEqual(tracker.strokesLanded([other, finger]), .pressStrokes(["finger"]))
        XCTAssertNil(tracker.strokesLanded([finger]), "once")

        tracker.touchDown(at: t0, paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: event)
        _ = tracker.step(.ended, .press, paper: p, screen: p, zoom: 1)
        XCTAssertNil(tracker.strokesLanded([finger]), "over an event (the menu): no stroke is looked for")

        tracker.touchDown(at: t0, paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: 1, hit: nil)
        _ = tracker.step(.ended, .press, paper: CGPoint(x: p.x, y: p.y + 40), screen: p, zoom: 1)
        XCTAssertNil(tracker.strokesLanded([finger]), "it moved (writing): no 「ここに予定を作る」")
    }

    /// §14.34, the D1'' run 47005343720 (one page): the finger came down, PencilKit began its stroke 109 ms later (the main thread
    /// busy), the press ended and the dot landed in the ledger 127 ms after the end. The dot is the press's: `.pressStrokes` with
    /// it, once (until D1'' nothing came, and 「ここに予定を作る」 opened the sheet leaving the dot, `EHx`). A stroke begun after
    /// the finger could have lifted (0.75 s, a Pencil's) and a dot written just before the touch-down (0.15 s) are not.
    func testAStrokePencilKitBeganLateThatLandsAfterTheEndIsThePresss() {
        var tracker = EventPressTracker()
        let p = CGPoint(x: 186.8, y: 433.6)
        let zoom: CGFloat = 0.5625
        let dot = PressStrokeCandidate(id: "dot", createdAt: t0.addingTimeInterval(0.109), firstPoint: p)
        let afterLift = PressStrokeCandidate(id: "after", createdAt: t0.addingTimeInterval(0.75), firstPoint: p)
        let before = PressStrokeCandidate(id: "before", createdAt: t0.addingTimeInterval(-0.15), firstPoint: p)
        tracker.touchDown(at: t0, paper: p, screen: p)
        XCTAssertEqual(tracker.step(.began, .press, paper: p, screen: p, zoom: zoom, hit: nil),
                       [.pressBegan(nil, paper: p, screen: p, zoom: zoom)])
        XCTAssertEqual(tracker.step(.ended, .press, paper: p, screen: p, zoom: zoom), [.ended(paper: p, screen: p, moved: false)])
        XCTAssertNil(tracker.strokesLanded([afterLift, before]), "begun after the lift, or before the touch-down: not the press's")
        XCTAssertEqual(tracker.strokesLanded([dot]), .pressStrokes(["dot"]), "the dot PencilKit began 109 ms late, landing after the end")
        XCTAssertNil(tracker.strokesLanded([dot]), "once")

        // Later still and a little aside: PencilKit began 0.3 s late, 4 lu away at zoom 0.5625 (2.25 pt).
        tracker.touchDown(at: t0.addingTimeInterval(10), paper: p, screen: p)
        _ = tracker.step(.began, .press, paper: p, screen: p, zoom: zoom, hit: nil)
        _ = tracker.step(.ended, .press, paper: p, screen: p, zoom: zoom)
        let late = PressStrokeCandidate(id: "late", createdAt: t0.addingTimeInterval(10.3), firstPoint: CGPoint(x: p.x + 4, y: p.y))
        XCTAssertEqual(tracker.strokesLanded([late]), .pressStrokes(["late"]), "begun 0.3 s late, 2.25 pt away at this zoom")
    }

    /// §14.34: the line of the UI tests' app output that tells what `pressStrokeIds` read — no id, the time from the touch-down
    /// (signed ms) and the distance (screen pt) of each candidate, `*` after the one taken, at most four, and the rule.
    func testThePressStrokeNote() {
        let p = CGPoint(x: 400, y: 700)
        func stroke(_ id: String, _ seconds: TimeInterval, dx: CGFloat = 0) -> PressStrokeCandidate {
            PressStrokeCandidate(id: id, createdAt: t0.addingTimeInterval(seconds), firstPoint: CGPoint(x: p.x + dx, y: p.y))
        }
        func note(_ candidates: [PressStrokeCandidate], zoom: CGFloat = 1) -> String {
            let taken = EventPress.pressStrokeIds(candidates, touchDownAt: t0, touchDownPoint: p, zoom: zoom, pencilTouched: false)
            return EventPress.pressStrokeNote(candidates, touchDownAt: t0, touchDownPoint: p, zoom: zoom, taken: taken)
        }
        XCTAssertEqual(note([stroke("dot-uuid", 0.109)]),
                       "event press: the press's stroke found among 1 landed (+109 ms 0.0 pt *; the rule -100..+500 ms, 10 pt)")
        XCTAssertEqual(note([stroke("a", 0.6), stroke("b", -0.25, dx: 20)], zoom: 0.5),
                       "event press: no stroke of the press among 2 landed (+600 ms 0.0 pt, -250 ms 10.0 pt; the rule -100..+500 ms, 10 pt)")
        XCTAssertEqual(note([]), "event press: no stroke of the press among 0 landed (none; the rule -100..+500 ms, 10 pt)",
                       "none with an id: the ledger's id did not match")
        let five = (0..<5).map { stroke("s\($0)", 1 + Double($0)) }
        XCTAssertTrue(note(five).hasPrefix("event press: no stroke of the press among 5 landed (+1000 ms 0.0 pt, +2000 ms"), note(five))
        XCTAssertTrue(note(five).contains("+4000 ms 0.0 pt, ...; the rule"), "at most four: \(note(five))")
        XCTAssertFalse(note([stroke("dot-uuid", 0.109)]).contains("dot-uuid"), "no id")
        XCTAssertTrue(note(five).allSatisfy(\.isASCII))
    }

    // MARK: The auto scroll and VoiceOver's actions (§3.4, §3.14)

    func testTheAutoScrollStep() {
        let visible = CGRect(x: 0, y: 0, width: 800, height: 1000)
        XCTAssertEqual(EventAutoScroll.velocity(finger: CGPoint(x: 400, y: 500), visible: visible), .zero, "far from the edges")
        let bottom = EventAutoScroll.velocity(finger: CGPoint(x: 400, y: 990), visible: visible)
        XCTAssertEqual(bottom.dx, 0)
        XCTAssertEqual(bottom.dy, EventDrag.autoScrollSpeed(distanceToEdge: 10), accuracy: 1e-9, "down, 10 pt from the bottom")
        XCTAssertLessThan(EventAutoScroll.velocity(finger: CGPoint(x: 400, y: 5), visible: visible).dy, 0, "up near the top")
        XCTAssertEqual(EventAutoScroll.velocity(finger: CGPoint(x: 400, y: 1100), visible: visible).dy, EventDrag.autoScrollMaxSpeed,
                       "over a hidden part: the full speed")
        let range = CGRect(x: 0, y: 0, width: 0, height: 500)
        let frame = EventAutoScroll.offset(CGPoint(x: 0, y: 100), velocity: CGVector(dx: 0, dy: 600), seconds: 0.05, range: range)
        XCTAssertEqual(frame.x, 0)
        XCTAssertEqual(frame.y, 130, accuracy: 1e-6, "600 pt/s for 1/20 s")
        let stall = EventAutoScroll.offset(CGPoint(x: 0, y: 100), velocity: CGVector(dx: 0, dy: 600), seconds: 1, range: range)
        XCTAssertEqual(stall.y, 130, accuracy: 1e-6, "at most one frame of 1/20 s after a stall")
        XCTAssertEqual(EventAutoScroll.offset(CGPoint(x: 0, y: 495), velocity: CGVector(dx: 0, dy: 600), seconds: 0.05, range: range),
                       CGPoint(x: 0, y: 500), "stops at the paper's end")
        XCTAssertEqual(EventAutoScroll.offset(CGPoint(x: 0, y: 100), velocity: CGVector(dx: 600, dy: 0), seconds: 0.05, range: range),
                       CGPoint(x: 0, y: 100), "no sideways room: no sideways flow")
    }

    /// The canvas's frame of the auto scroll (R4-12, `EventAutoScroll.frame`): it goes on from the last aim while the paper is
    /// within 1 pt of it on both axes (UIKit may keep less than a slow step), from where the paper is otherwise; it stays in
    /// `low`…`high`; a frame that goes nowhere does not move. The paper point under a still finger, and the overlay's geometry
    /// of a canvas (R4-10), are the canvas's frame origin and offset at the zoom.
    func testTheCanvasFrameOfTheAutoScrollAndTheGeometry() {
        let low = CGPoint(x: 0, y: 0)
        let high = CGPoint(x: 0, y: 500)
        let down = CGVector(dx: 0, dy: 6)
        let first = EventAutoScroll.frame(from: CGPoint(x: 0, y: 100), lastAim: nil, velocity: down, seconds: 0.05, low: low, high: high)
        XCTAssertEqual(first.aim.y, 100.3, accuracy: 1e-9, "6 pt/s for 1/20 s: less than a pixel")
        XCTAssertTrue(first.moves)
        let kept = EventAutoScroll.frame(from: CGPoint(x: 0, y: 100), lastAim: first.aim, velocity: down, seconds: 0.05, low: low, high: high)
        XCTAssertEqual(kept.aim.y, 100.6, accuracy: 1e-9, "UIKit kept 100: the next frame goes on from the aim")
        let moved = EventAutoScroll.frame(from: CGPoint(x: 0, y: 140), lastAim: first.aim, velocity: down, seconds: 0.05, low: low, high: high)
        XCTAssertEqual(moved.aim.y, 140.3, accuracy: 1e-9, "the paper moved since: from where it is")
        let sideways = EventAutoScroll.frame(from: CGPoint(x: 0, y: 100), lastAim: CGPoint(x: 1.5, y: 100.3), velocity: down, seconds: 0.05,
                                             low: low, high: high)
        XCTAssertEqual(sideways.aim.y, 100.3, accuracy: 1e-9, "1.5 pt away sideways: from where it is")
        let end = EventAutoScroll.frame(from: CGPoint(x: 0, y: 500), lastAim: nil, velocity: down, seconds: 0.05, low: low, high: high)
        XCTAssertEqual(end.aim, CGPoint(x: 0, y: 500), "at the end of the range")
        XCTAssertFalse(end.moves, "nothing to write")
        let still = EventAutoScroll.frame(from: CGPoint(x: 0, y: 100), lastAim: CGPoint(x: 0, y: 100.4), velocity: .zero, seconds: 0.05,
                                          low: low, high: high)
        XCTAssertEqual(still.aim, CGPoint(x: 0, y: 100.4), "no speed: the aim stays")
        XCTAssertFalse(still.moves)

        let origin = CGPoint(x: 0, y: 64)
        let offset = CGPoint(x: 10, y: 300)
        let under = EventAutoScroll.paperPoint(screen: CGPoint(x: 210, y: 464), canvasOrigin: origin, offset: offset, zoom: 2)
        XCTAssertEqual(under, CGPoint(x: 110, y: 350), "(screen − origin + offset) / zoom")
        let box = CGRect(x: 100, y: 340, width: 50, height: 20)
        let geometry = EventOverlayGeometry(canvasOrigin: origin, offset: offset, zoom: 2, original: box)
        XCTAssertEqual(geometry.paperOrigin, CGPoint(x: -10, y: -236), "the paper's origin is the canvas's origin less the offset")
        XCTAssertEqual(geometry.zoom, 2)
        XCTAssertEqual(geometry.originalRect, CGRect(x: 190, y: 444, width: 100, height: 40))
        XCTAssertEqual(geometry.paperPoint(screen: CGPoint(x: 210, y: 464)), under, "the same paper point as the auto scroll's")
        XCTAssertNil(EventOverlayGeometry(canvasOrigin: origin, offset: offset, zoom: 2, original: nil).originalRect)
    }

    func testVoiceOverMoves() {
        XCTAssertEqual(EventSpokenAction.allCases, [.open, .earlier, .later, .previousDay, .nextDay, .delete])
        XCTAssertEqual(EventSpokenAction.earlier.step?.minutes, -15)
        XCTAssertEqual(EventSpokenAction.later.step?.minutes, 15)
        XCTAssertEqual(EventSpokenAction.previousDay.step?.days, -1)
        XCTAssertEqual(EventSpokenAction.nextDay.step?.days, 1)
        XCTAssertNil(EventSpokenAction.open.step)
        XCTAssertFalse(EventSpokenAction.delete.isMove)
        XCTAssertTrue(EventSpokenAction.later.isMove)
    }

    // MARK: The recognisers (§3.2, §3.3)

    /// A touch with a size (`majorRadius`), as the palm rule reads it.
    private final class SizedTouch: UITouch {
        var radius: CGFloat
        let point: CGPoint

        init(radius: CGFloat, at point: CGPoint = CGPoint(x: 100, y: 100)) {
            self.radius = radius
            self.point = point
            super.init()
        }

        override var type: UITouch.TouchType { .direct }
        override var majorRadius: CGFloat { radius }
        override var phase: UITouch.Phase { .began }
        override func location(in view: UIView?) -> CGPoint { point }
        override func preciseLocation(in view: UIView?) -> CGPoint { point }
    }

    private final class PlainEvent: UIEvent {
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { nil }
    }

    /// The long press: fingers only, one, 10 pt, 0.5 s, and it lets every touch through (only the canvas's switch of §3.7 (a)
    /// touches PencilKit's stroke). A duration given while a finger is down waits for the next sequence.
    func testThePressRecognisersSetting() {
        let press = EventPressRecognizer(target: nil, action: nil)
        XCTAssertEqual(press.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)])
        XCTAssertEqual(press.numberOfTouchesRequired, 1)
        XCTAssertEqual(press.allowableMovement, 10)
        XCTAssertEqual(press.minimumPressDuration, 0.5)
        XCTAssertFalse(press.cancelsTouchesInView)
        XCTAssertFalse(press.delaysTouchesBegan)
        XCTAssertFalse(press.delaysTouchesEnded)
        press.use(duration: 0.7)
        XCTAssertEqual(press.minimumPressDuration, 0.7, "no finger down: at once")
        press.use(duration: .nan)
        XCTAssertEqual(press.minimumPressDuration, 0.7, "a duration that is not a number is ignored")
        let pan = EventSelectionPanRecognizer(target: nil, action: nil)
        XCTAssertEqual(pan.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)])
        XCTAssertEqual(pan.maximumNumberOfTouches, 1)
        XCTAssertFalse(pan.cancelsTouchesInView)
    }

    /// `touchesBegan` asks the palm rule with the canvas's Pencil state: a palm-sized touch or one after a Pencil lifted is
    /// refused (`onRefused`, no `onTouchDown`, no finger kept); a finger alone is taken. One recogniser per touch sequence
    /// (outside UIKit's delivery its `state` is not reset between them).
    func testThePressAsksThePalmRuleWhenATouchComesDown() {
        final class Log {
            var refused: [EventPress.Refusal] = []
            var downs = 0
        }
        let now = t0
        func press(_ log: Log, lift: Date? = nil) -> (EventPressRecognizer, UIView) {
            let host = UIView(frame: CGRect(x: 0, y: 0, width: 1000, height: 1000))
            let press = EventPressRecognizer(target: nil, action: nil)
            host.addGestureRecognizer(press)
            press.clock = { now }
            press.pencil = { EventPress.PencilState(pencilsDown: 0, lastPencilUp: lift) }
            press.onRefused = { log.refused.append($0) }
            press.onTouchDown = { _ in log.downs += 1 }
            return (press, host)
        }

        let palmLog = Log()
        let (palmPress, palmHost) = press(palmLog)
        let palm = SizedTouch(radius: 120)
        palmPress.touchesBegan([palm], with: PlainEvent())
        XCTAssertEqual(palmLog.refused, [.palmSized])
        XCTAssertEqual(palmLog.downs, 0)
        XCTAssertNil(palmPress.pressTouch)

        let recentLog = Log()
        let (recentPress, recentHost) = press(recentLog, lift: t0.addingTimeInterval(-1))
        let finger = SizedTouch(radius: 10)
        recentPress.touchesBegan([finger], with: PlainEvent())
        XCTAssertEqual(recentLog.refused, [.pencilRecent], "1 s after the Pencil lifted")
        XCTAssertNil(recentPress.pressTouch)

        let fingerLog = Log()
        let (fingerPress, fingerHost) = press(fingerLog, lift: t0.addingTimeInterval(-2))
        let other = SizedTouch(radius: 10)
        fingerPress.touchesBegan([other], with: PlainEvent())
        XCTAssertEqual(fingerLog.refused, [])
        XCTAssertEqual(fingerLog.downs, 1)
        XCTAssertTrue(fingerPress.pressTouch === other)
        XCTAssertTrue(fingerPress.admits(other, otherTouches: 0))
        XCTAssertFalse(fingerPress.admits(other, otherTouches: 1), "another touch on the paper")
        XCTAssertFalse(fingerPress.admits(SizedTouch(radius: 69), otherTouches: 0))
        withExtendedLifetime([palmHost, recentHost, fingerHost]) {}
    }

    /// A touch that grows while it moves (§3.3, §14.32), for the long press and the selected event's drag alike: a finger of
    /// 52.2 pt is taken; grown to 68 (not larger than the palm's number) it stays taken and nothing is written; grown to 93.9
    /// it is refused as palm-sized, and the record's last line is the size that decided (`EPg93.9s`, `ESg93.9s`). Read
    /// through the side effects only (`onRefused`, the finger kept, `InkTrace`; the state is UIKit's). The path after the
    /// press began (`.cancelled(.palm)`) needs UIKit's own delivery and is not made here (§14.32). MZ12, MZ14.
    func testATouchThatGrowsIntoAPalmIsRefusedWhileItMoves() {
        final class Log {
            var refused: [EventPress.Refusal] = []
            var downs = 0
        }
        let now = t0
        func last() -> String { InkTrace.entries.last ?? "-" }

        let pressLog = Log()
        let pressHost = UIView(frame: CGRect(x: 0, y: 0, width: 1000, height: 1000))
        let press = EventPressRecognizer(target: nil, action: nil)
        pressHost.addGestureRecognizer(press)
        press.clock = { now }
        press.onRefused = { pressLog.refused.append($0) }
        press.onTouchDown = { _ in pressLog.downs += 1 }
        let finger = SizedTouch(radius: 52.2)
        InkTrace.note("Z-sentinel")
        press.touchesBegan([finger], with: PlainEvent())
        XCTAssertEqual(pressLog.downs, 1, "52.2 pt: a finger pad")
        XCTAssertTrue(press.pressTouch === finger)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "a finger taken writes nothing when it comes down: \(last())")
        finger.radius = 68
        press.touchesMoved([finger], with: PlainEvent())
        XCTAssertEqual(pressLog.refused, [], "68 pt: not larger than the palm's number, still a finger")
        XCTAssertTrue(press.pressTouch === finger)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "the size did not decide: nothing written: \(last())")
        finger.radius = 93.9
        press.touchesMoved([finger], with: PlainEvent())
        XCTAssertEqual(pressLog.refused, [.palmSized], "93.9 pt: grown into a palm (MZ12)")
        XCTAssertTrue(last().hasPrefix("EPg93.9s@"), "the press's mark: \(last())")

        let dragLog = Log()
        let dragHost = UIView(frame: CGRect(x: 0, y: 0, width: 1000, height: 1000))
        let drag = EventSelectionPanRecognizer(target: nil, action: nil)
        dragHost.addGestureRecognizer(drag)
        drag.clock = { now }
        drag.partAt = { _ in .box }
        drag.onRefused = { dragLog.refused.append($0) }
        drag.onTouchDown = { _ in dragLog.downs += 1 }
        let dragFinger = SizedTouch(radius: 52.2)
        InkTrace.note("Z-sentinel")
        drag.touchesBegan([dragFinger], with: PlainEvent())
        XCTAssertEqual(dragLog.downs, 1, "the drag: 52.2 pt on the selected box")
        XCTAssertTrue(drag.dragTouch === dragFinger)
        XCTAssertEqual(drag.part, .box)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "the drag: nothing written when a finger is taken: \(last())")
        dragFinger.radius = 68
        drag.touchesMoved([dragFinger], with: PlainEvent())
        XCTAssertEqual(dragLog.refused, [], "the drag: 68 pt, still a finger")
        XCTAssertTrue(drag.dragTouch === dragFinger)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "the drag: nothing written: \(last())")
        dragFinger.radius = 93.9
        drag.touchesMoved([dragFinger], with: PlainEvent())
        XCTAssertEqual(dragLog.refused, [.palmSized], "the drag: 93.9 pt, grown into a palm (MZ14)")
        XCTAssertTrue(last().hasPrefix("ESg93.9s@"), "the drag's mark: \(last())")
        withExtendedLifetime([pressHost, dragHost]) {}
    }

    /// The marks of the sizes that decide (§14.32): `sizeMark` is the name, the size with one decimal (`?` when it is not a
    /// finite number) and the refusal's letter (none when admitted); every mark is a short ASCII word with no id, time or
    /// point. A palm-sized touch-down writes `EPd…s` (`ESd…s` on the selected box) and the second asking `EPb` with the
    /// refusal's letter; a touch refused for a Pencil or another touch when it comes down writes nothing, so a palm resting
    /// while the Pencil writes does not fill the record (64 lines, `InkTrace.limit`; a finger kept until the press writes the
    /// Pencil's letter at the second asking, one line per touch). "Nothing written" is read with a sentinel line, never with
    /// a count (the record may be full).
    func testTheDecidingSizesGoToTheRecordOnly() {
        let shape = "^E[PS][dbg]([0-9]+\\.[0-9]|\\?)[sphot]?$"
        var marks = [
            EventPress.sizeMark("EPd", 52.19, nil),
            EventPress.sizeMark("EPd", 93.9, .palmSized),
            EventPress.sizeMark("ESb", .nan, .palmSized),
            EventPress.sizeMark("EPb", .infinity, .palmSized),
            EventPress.sizeMark("EPb", 10, .otherTouches),
            EventPress.sizeMark("ESg", 120, .palmSized),
            EventPress.sizeMark("EPb", 30, .pencilDown),
            EventPress.sizeMark("ESb", 30, .pencilRecent),
            EventPress.sizeMark("EPb", 30, .pencilTouched),
        ]
        XCTAssertEqual(marks, ["EPd52.2", "EPd93.9s", "ESb?s", "EPb?s", "EPb10.0o", "ESg120.0s", "EPb30.0p", "ESb30.0h", "EPb30.0t"])

        final class Log {
            var refused: [EventPress.Refusal] = []
        }
        let now = t0
        func last() -> String { InkTrace.entries.last ?? "-" }
        func lastMark() -> String { String(last().prefix { $0 != "@" }) }
        func press(_ log: Log, pencils: Int = 0, lift: Date? = nil) -> (EventPressRecognizer, UIView) {
            let host = UIView(frame: CGRect(x: 0, y: 0, width: 1000, height: 1000))
            let press = EventPressRecognizer(target: nil, action: nil)
            host.addGestureRecognizer(press)
            press.clock = { now }
            press.pencil = { EventPress.PencilState(pencilsDown: pencils, lastPencilUp: lift) }
            press.onRefused = { log.refused.append($0) }
            return (press, host)
        }
        func drag(_ log: Log, pencils: Int = 0) -> (EventSelectionPanRecognizer, UIView) {
            let host = UIView(frame: CGRect(x: 0, y: 0, width: 1000, height: 1000))
            let drag = EventSelectionPanRecognizer(target: nil, action: nil)
            host.addGestureRecognizer(drag)
            drag.clock = { now }
            drag.pencil = { EventPress.PencilState(pencilsDown: pencils, lastPencilUp: nil) }
            drag.partAt = { _ in .box }
            drag.onRefused = { log.refused.append($0) }
            return (drag, host)
        }

        let palmLog = Log()
        let (palmPress, palmHost) = press(palmLog)
        palmPress.touchesBegan([SizedTouch(radius: 120)], with: PlainEvent())
        XCTAssertEqual(palmLog.refused, [.palmSized])
        XCTAssertTrue(last().hasPrefix("EPd120.0s@"), "a palm when it comes down: \(last())")
        marks.append(lastMark())

        let recentLog = Log()
        let (recentPress, recentHost) = press(recentLog, lift: t0.addingTimeInterval(-1))
        InkTrace.note("Z-sentinel")
        recentPress.touchesBegan([SizedTouch(radius: 10)], with: PlainEvent())
        XCTAssertEqual(recentLog.refused, [.pencilRecent], "1 s after the Pencil lifted")
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "refused for the Pencil: nothing written: \(last())")

        /// An event whose `allTouches` holds another finger too (the palm rule's `otherTouches`).
        final class CrowdedEvent: UIEvent {
            let crowd: Set<UITouch>
            init(_ crowd: Set<UITouch>) {
                self.crowd = crowd
                super.init()
            }

            override var allTouches: Set<UITouch>? { crowd }
            override func coalescedTouches(for touch: UITouch) -> [UITouch]? { nil }
        }
        let crowdLog = Log()
        let (crowdPress, crowdHost) = press(crowdLog)
        let crowdFinger = SizedTouch(radius: 10)
        InkTrace.note("Z-sentinel")
        crowdPress.touchesBegan([crowdFinger], with: CrowdedEvent([crowdFinger, SizedTouch(radius: 10)]))
        XCTAssertEqual(crowdLog.refused, [.otherTouches], "another finger on the paper")
        XCTAssertNil(crowdPress.pressTouch)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "refused for another touch: nothing written: \(last())")

        let fingerLog = Log()
        let (fingerPress, fingerHost) = press(fingerLog)
        let finger = SizedTouch(radius: 52.2)
        fingerPress.touchesBegan([finger], with: PlainEvent())
        XCTAssertTrue(fingerPress.pressTouch === finger)
        XCTAssertTrue(fingerPress.admitsNow(otherTouches: 0))
        XCTAssertTrue(last().hasPrefix("EPb52.2@"), "the second asking, admitted: no letter: \(last())")
        marks.append(lastMark())
        XCTAssertFalse(fingerPress.admitsNow(otherTouches: 1))
        XCTAssertTrue(last().hasPrefix("EPb52.2o@"), "the second asking, another touch: \(last())")
        marks.append(lastMark())

        let dragPalmLog = Log()
        let (dragPalm, dragPalmHost) = drag(dragPalmLog)
        dragPalm.touchesBegan([SizedTouch(radius: 120)], with: PlainEvent())
        XCTAssertEqual(dragPalmLog.refused, [.palmSized])
        XCTAssertNil(dragPalm.dragTouch)
        XCTAssertTrue(last().hasPrefix("ESd120.0s@"), "a palm on the selected box: \(last())")
        marks.append(lastMark())

        let dragPencilLog = Log()
        let (dragPencil, dragPencilHost) = drag(dragPencilLog, pencils: 1)
        InkTrace.note("Z-sentinel")
        dragPencil.touchesBegan([SizedTouch(radius: 10)], with: PlainEvent())
        XCTAssertEqual(dragPencilLog.refused, [.pencilDown], "a Pencil on the paper")
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "the drag refused for the Pencil: nothing written: \(last())")

        let dragCrowdLog = Log()
        let (dragCrowd, dragCrowdHost) = drag(dragCrowdLog)
        let dragCrowdFinger = SizedTouch(radius: 10)
        InkTrace.note("Z-sentinel")
        dragCrowd.touchesBegan([dragCrowdFinger], with: CrowdedEvent([dragCrowdFinger, SizedTouch(radius: 10)]))
        XCTAssertEqual(dragCrowdLog.refused, [.otherTouches], "the drag: another finger on the paper")
        XCTAssertNil(dragCrowd.dragTouch)
        XCTAssertTrue(last().hasPrefix("Z-sentinel@"), "the drag refused for another touch: nothing written: \(last())")

        for mark in marks {
            XCTAssertNotNil(mark.range(of: shape, options: .regularExpression), "\(mark): a short mark, no id, time or point")
        }
        XCTAssertEqual(marks.count, 13)
        withExtendedLifetime([palmHost, recentHost, crowdHost, fingerHost, dragPalmHost, dragPencilHost, dragCrowdHost, finger]) {}
    }
}
