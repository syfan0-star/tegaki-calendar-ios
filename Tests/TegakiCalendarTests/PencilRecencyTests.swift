import CoreGraphics
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.2, §3.3, §3.4, §5.4 PencilRecencyTests; role F): the window's watch of the touches by their own
// times (`UITouch.timestamp`). The Pencil's down and lift and the 0.5 s after it, the finger's down and lift and the 0.25 s hold,
// one Snapshot for both questions of a tap, the second tap from the touches' times (never a clock of our own), the tap candidate
// on a finger's lift, and the new touch's signal that clears the header's swallow mark.

@MainActor
final class PencilRecencyTests: XCTestCase {
    private var book = PencilRecencyBook()
    private let p = CGPoint(x: 100, y: 200)

    private func tap(id: Int, down: TimeInterval, up: TimeInterval, at point: CGPoint? = nil, moveTo: CGPoint? = nil)
        -> [PencilRecencyBook.Signal] {
        var signals = book.began(id: id, kind: .finger, at: point ?? p, time: down)
        if let moveTo { book.moved(id: id, to: moveTo) }
        signals += book.ended(id: id, kind: .finger, at: moveTo ?? point ?? p, time: up, cancelled: false)
        return signals
    }

    func testACalmTap() {
        _ = tap(id: 1, down: 10, up: 10.08)
        let snapshot = book.snapshot
        XCTAssertFalse(snapshot.quiet)
        XCTAssertEqual(snapshot.held ?? -1, 0.08, accuracy: 1e-9)
        XCTAssertNil(snapshot.sincePencilUp)
        XCTAssertEqual(book.snapshot, snapshot, "the same value for tapLeavesPage and onTap of the same tap")
    }

    /// The Pencil touching at the finger's lift, and the 0.5 s after the Pencil's lift.
    func testThePencilsTimes() {
        book.began(id: 1, kind: .pencil, at: p, time: 5)
        _ = tap(id: 2, down: 5.1, up: 5.2)
        XCTAssertTrue(book.snapshot.pencilDown)
        XCTAssertTrue(book.snapshot.quiet)
        book.ended(id: 1, kind: .pencil, at: p, time: 6, cancelled: false)
        _ = tap(id: 3, down: 6.3, up: 6.4)
        XCTAssertEqual(book.snapshot.sincePencilUp ?? -1, 0.4, accuracy: 1e-9)
        XCTAssertTrue(book.snapshot.quiet)
        _ = tap(id: 4, down: 7.0, up: 7.05)
        XCTAssertEqual(book.snapshot.sincePencilUp ?? -1, 1.05, accuracy: 1e-9)
        XCTAssertFalse(book.snapshot.quiet)
        XCTAssertEqual(book.pencil(now: 7.5).sinceUp ?? -1, 1.5, accuracy: 1e-9, "hold then up's 1.5 s reads it too")
        XCTAssertFalse(book.pencil(now: 7.5).down)
    }

    /// The finger's hold from its own times (0.25 s).
    func testTheHold() {
        let short = tap(id: 1, down: 1, up: 1.24)
        XCTAssertFalse(book.snapshot.heldStill)
        XCTAssertTrue(short.contains(.tapCandidate(p, 1.24)), "a short tap is a candidate")
        let long = tap(id: 2, down: 3, up: 3.25)
        XCTAssertTrue(book.snapshot.heldStill)
        XCTAssertTrue(book.snapshot.quiet)
        XCTAssertFalse(long.contains { if case .tapCandidate = $0 { return true } else { return false } }, "a held finger builds nothing")
    }

    /// The second tap: by the touches' times — the tap began within 0.3 s of the previous tap's lift, or a touch began within 0.3 s
    /// after its lift (the first tap of a double tap opens nothing either).
    func testTheSecondTapFromTheTouchesTimes() {
        _ = tap(id: 1, down: 1, up: 1.05)
        XCTAssertFalse(book.snapshot.secondTap)
        book.began(id: 2, kind: .finger, at: p, time: 1.25)
        XCTAssertTrue(book.snapshot.secondTap, "a touch 0.2 s after the lift makes the first tap part of a double tap")
        book.ended(id: 2, kind: .finger, at: p, time: 1.3, cancelled: false)
        XCTAssertTrue(book.snapshot.secondTap, "the second tap itself")
        _ = tap(id: 3, down: 2.0, up: 2.05)
        XCTAssertFalse(book.snapshot.secondTap, "0.7 s after the previous lift: a new single tap")
        book.began(id: 4, kind: .finger, at: p, time: 2.35 + 0.0001)
        XCTAssertFalse(book.snapshot.secondTap, "a touch just past 0.3 s is a new tap")
    }

    /// A finger moved 10 pt is no tap candidate (nothing is built for it), yet up to `UITapGestureRecognizer`'s 45 pt it may still
    /// reach the canvas as a tap: its lift is the last tap (R1 of the integration: a 12 pt tap 0.1 s after the Pencil read the
    /// calm tap before it and opened a card). Past 45 pt, or cancelled, the last tap stays the one before.
    func testAMovedFingerIsNoCandidateButItsOwnTap() {
        _ = tap(id: 1, down: 1, up: 1.05)
        let signals = tap(id: 2, down: 2, up: 2.1, moveTo: CGPoint(x: p.x, y: p.y - 10))
        XCTAssertFalse(signals.contains { if case .tapCandidate = $0 { return true } else { return false } })
        XCTAssertEqual(book.snapshot.held ?? -1, 0.1, accuracy: 1e-9, "the moved tap's own value")
        let before = book.snapshot
        _ = tap(id: 5, down: 4, up: 4.2, moveTo: CGPoint(x: p.x, y: p.y - 45))
        XCTAssertEqual(book.snapshot, before, "45 pt: no tap for the canvas, the last tap stays")
        let cancelled = book.began(id: 3, kind: .finger, at: p, time: 3) + book.ended(id: 3, kind: .finger, at: p, time: 3.05, cancelled: true)
        XCTAssertFalse(cancelled.contains { if case .tapCandidate = $0 { return true } else { return false } })
        XCTAssertEqual(book.snapshot, before, "a cancelled touch is no tap")
    }

    /// The Pencil, then 0.1 s later a finger that moved 12 pt: quiet (its own snapshot), not the calm tap before it.
    func testASnapshotAfterAMovedTapIsThatTapsOwn() {
        _ = tap(id: 1, down: 1, up: 1.05)
        XCTAssertFalse(book.snapshot.quiet)
        book.began(id: 2, kind: .pencil, at: p, time: 3)
        book.ended(id: 2, kind: .pencil, at: p, time: 3.5, cancelled: false)
        _ = tap(id: 3, down: 3.52, up: 3.6, moveTo: CGPoint(x: p.x + 12, y: p.y))
        XCTAssertEqual(book.snapshot.sincePencilUp ?? -1, 0.1, accuracy: 1e-9)
        XCTAssertTrue(book.snapshot.quiet, "a tap 0.1 s after the Pencil opens nothing")
        // A scroll (60 pt) between two taps makes no double tap of them.
        _ = tap(id: 4, down: 6, up: 6.3, moveTo: CGPoint(x: p.x, y: p.y + 60))
        _ = tap(id: 5, down: 6.4, up: 6.45)
        XCTAssertFalse(book.snapshot.secondTap)
    }

    /// Every touch's beginning is told (any kind), a finger's down with its point.
    func testTheSignals() {
        XCTAssertEqual(book.began(id: 1, kind: .pencil, at: p, time: 1), [.touchBegan(1)])
        XCTAssertEqual(book.began(id: 2, kind: .pointer, at: p, time: 2), [.touchBegan(2)])
        XCTAssertEqual(book.began(id: 3, kind: .finger, at: p, time: 3), [.touchBegan(3), .fingerDown(p)])
        XCTAssertEqual(book.lastFingerDown, p)
        XCTAssertEqual(book.ended(id: 3, kind: .finger, at: p, time: 3.1, cancelled: false), [.tapCandidate(p, 3.1)])
    }

    /// The watch hands the signals to the screen (the header's swallow, the flip's build).
    func testTheWatchCallsTheScreen() {
        let watch = PencilRecency()
        var began: [TimeInterval] = [], downs: [CGPoint] = [], candidates: [TimeInterval] = []
        watch.onTouchBegan = { began.append($0) }
        watch.onFingerDown = { downs.append($0) }
        watch.onTapCandidate = { _, time in candidates.append(time) }
        watch.receive(.began(id: 1, kind: .finger, at: p, time: 4))
        watch.receive(.moved(id: 1, to: CGPoint(x: p.x + 2, y: p.y)))
        watch.receive(.ended(id: 1, kind: .finger, at: p, time: 4.1, cancelled: false))
        XCTAssertEqual(began, [4])
        XCTAssertEqual(downs, [p])
        XCTAssertEqual(candidates, [4.1])
        XCTAssertFalse(watch.snapshot().quiet)
        XCTAssertEqual(watch.lastFingerDown, p)
    }

    /// The band's rules (§3.11): a finger that rests is asked now, a tap by its own finger's lift.
    func testTheWritingHand() {
        let watch = PencilRecency()
        var now: TimeInterval = 5
        watch.uptime = { now }
        func finger(_ id: Int, lifted time: TimeInterval) {
            watch.receive(.began(id: id, kind: .finger, at: .zero, time: time - 0.1))
            watch.receive(.ended(id: id, kind: .finger, at: .zero, time: time, cancelled: false))
        }
        XCTAssertFalse(watch.pencilWrites(within: 9))
        finger(1, lifted: 5)
        XCTAssertFalse(watch.tapIsTheWritingHands)
        now = 10
        watch.receive(.began(id: 2, kind: .pencil, at: .zero, time: now))
        XCTAssertTrue(watch.pencilWrites(within: 0))
        XCTAssertTrue(watch.tapIsTheWritingHands, "the Pencil is down now")
        now = 12
        watch.receive(.ended(id: 2, kind: .pencil, at: .zero, time: now, cancelled: false))
        XCTAssertFalse(watch.pencilWrites(within: 0))
        now = 12.4
        XCTAssertTrue(watch.pencilWrites(within: 0.5))
        finger(3, lifted: now)
        now = 12.8
        XCTAssertFalse(watch.pencilWrites(within: 0.5))
        XCTAssertTrue(watch.tapIsTheWritingHands, "its finger lifted 0.4 s after the Pencil")
        finger(4, lifted: now)
        XCTAssertFalse(watch.tapIsTheWritingHands)
    }

    /// The dot right after a writing finger's line is the writing hand's on the band too (no card, no create sheet), and sinks no slab;
    /// only while a finger writes.
    func testTheDotOfAWritingFinger() {
        let watch = PencilRecency()
        watch.uptime = { 99 }
        var writes = true
        watch.fingerWrites = { writes }
        watch.receive(.began(id: 1, kind: .finger, at: p, time: 1))
        XCTAssertFalse(watch.dotFollowsALine)
        watch.receive(.ended(id: 1, kind: .finger, at: CGPoint(x: p.x + 30, y: p.y), time: 1.2, cancelled: false))
        XCTAssertFalse(watch.tapIsTheWritingHands, "the line itself: the band's recogniser gives no tap for it")
        watch.receive(.began(id: 2, kind: .finger, at: p, time: 1.7))
        XCTAssertTrue(watch.dotFollowsALine, "while the dot's finger is down")
        watch.receive(.ended(id: 2, kind: .finger, at: p, time: 1.75, cancelled: false))
        XCTAssertFalse(watch.dotFollowsALine)
        XCTAssertTrue(watch.tapIsTheWritingHands)
        writes = false
        XCTAssertFalse(watch.tapIsTheWritingHands, "「指でも書く」 off, or read only")
        writes = true
        watch.receive(.began(id: 3, kind: .finger, at: p, time: 2.76))
        XCTAssertFalse(watch.dotFollowsALine)
        watch.receive(.ended(id: 3, kind: .finger, at: p, time: 2.8, cancelled: false))
        XCTAssertFalse(watch.tapIsTheWritingHands)
    }

    /// What comes down within 1.0 s after a finger's line, or after a dot of one, follows it: the same answer before the watch is told of
    /// that touch and after it (a double tap's recogniser asks in either order).
    func testWhatFollowsALine() {
        var book = PencilRecencyBook()
        XCTAssertFalse(book.followsALine(at: 1), "nothing was written")
        book.began(id: 1, kind: .finger, at: p, time: 1)
        book.ended(id: 1, kind: .finger, at: CGPoint(x: p.x + 12, y: p.y), time: 1.2, cancelled: false)
        XCTAssertTrue(book.followsALine(at: 1.2))
        XCTAssertTrue(book.followsALine(at: 2.19))
        XCTAssertFalse(book.followsALine(at: 2.21))
        XCTAssertFalse(book.followsALine(at: 1.1), "a touch from before the line's end")
        XCTAssertTrue(book.followsALine(at: 1.9))
        book.began(id: 2, kind: .finger, at: p, time: 1.9)
        XCTAssertTrue(book.followsALine(at: 1.9), "the watch heard of it first")
        XCTAssertTrue(book.fingerFollowsALine)
        book.ended(id: 2, kind: .finger, at: p, time: 1.95, cancelled: false)
        XCTAssertTrue(book.followsALine(at: 2.9), "from the dot on, another second")
        XCTAssertFalse(book.followsALine(at: 2.96))
    }

    /// A tap told although another touch came right before or after it: two strokes, where a finger writes. A lone tap is none.
    func testATapBesideAnotherTouchIsAStroke() {
        let watch = PencilRecency()
        var writes = true
        watch.fingerWrites = { writes }
        func finger(_ id: Int, from: TimeInterval, to: TimeInterval) {
            watch.receive(.began(id: id, kind: .finger, at: p, time: from))
            watch.receive(.ended(id: id, kind: .finger, at: p, time: to, cancelled: false))
        }
        XCTAssertFalse(watch.tapIsOneOfTwoStrokes)
        finger(1, from: 1, to: 1.05)
        XCTAssertFalse(watch.tapIsOneOfTwoStrokes, "alone")
        watch.receive(.began(id: 2, kind: .finger, at: p, time: 1.3))
        XCTAssertTrue(watch.tapIsOneOfTwoStrokes, "the next stroke is on its way (「う」)")
        writes = false
        XCTAssertFalse(watch.tapIsOneOfTwoStrokes, "「指でも書く」 off, or read only")
        writes = true
        watch.receive(.ended(id: 2, kind: .finger, at: CGPoint(x: p.x + 60, y: p.y), time: 1.5, cancelled: false))
        finger(3, from: 3, to: 3.05)
        XCTAssertFalse(watch.tapIsOneOfTwoStrokes, "a tap later on")
        // UIKit waits a little longer for a second tap than `secondTapWithin`: the stroke that comes then has it tell this tap too.
        for (wait, stroke) in [(0.33, true), (0.35, true), (0.45, false)] {
            let next = PencilRecency()
            next.fingerWrites = { true }
            next.receive(.began(id: 1, kind: .finger, at: p, time: 1))
            next.receive(.ended(id: 1, kind: .finger, at: p, time: 1.05, cancelled: false))
            next.receive(.began(id: 2, kind: .finger, at: p, time: 1.05 + wait))
            XCTAssertEqual(next.tapIsOneOfTwoStrokes, stroke, "\(wait) s")
            XCTAssertFalse(next.snapshot().secondTap, "\(wait) s: no second tap for a finger that does not write")
        }
        XCTAssertGreaterThan(PencilRecencyBook.nextStrokeWithin, ReliefNumbers.secondTapWithin)
        finger(4, from: 3.3, to: 3.35)
        XCTAssertTrue(watch.tapIsOneOfTwoStrokes, "the third of three short strokes")
    }

    /// 1.9: the second of two taps in one place, neither of them a stroke, and no third touch yet.
    func testAFingerThatTapsAgain() {
        func again(_ gap: TimeInterval = 0.2, dx: CGFloat = 0, moves: [CGFloat] = [0, 0], third: Bool = false) -> PencilRecency {
            let watch = PencilRecency()
            watch.fingerWrites = { true }
            var time: TimeInterval = 1
            for (n, move) in moves.enumerated() {
                let start = CGPoint(x: p.x + dx * CGFloat(n), y: p.y)
                watch.receive(.began(id: n, kind: .finger, at: start, time: time))
                watch.receive(.ended(id: n, kind: .finger, at: CGPoint(x: start.x, y: start.y + move), time: time + 0.05, cancelled: false))
                time += 0.05 + gap
            }
            if third { watch.receive(.began(id: 9, kind: .finger, at: p, time: time)) }
            return watch
        }
        for (watch, is2nd, what) in [(again(), true, "one place"), (again(dx: 7, moves: [3, 5]), true, "nearly"), (again(dx: 8), false, "two dots"),
                                     (again(moves: [0, 6]), false, "a stroke"), (again(moves: [7, 0]), false, "after a stroke"), (again(moves: [0]), false, "alone"),
                                     (again(third: true), false, "a third touch"), (again(0.4), true, "slowly"), (again(5), false, "much later")] {
            XCTAssertEqual(watch.tappedAgain, is2nd, what)
        }
        let tap = again().snapshot()
        XCTAssertTrue(tap.secondTap)
        XCTAssertTrue(tap.quiet, "the week, the month and the year have their double tap")
        XCTAssertFalse(tap.quietWhereOnlyWaiting)
        XCTAssertTrue(again(dx: 8).snapshot().quietWhereOnlyWaiting, "two dots")
        for quiet in [PencilRecency.Snapshot(pencilDown: true, sincePencilUp: nil, held: 0.05, secondTap: true, again: true),
                      PencilRecency.Snapshot(pencilDown: false, sincePencilUp: 0.2, held: 0.05, secondTap: false),
                      PencilRecency.Snapshot(pencilDown: false, sincePencilUp: nil, held: 0.3, secondTap: true, again: true)] {
            XCTAssertTrue(quiet.quietWhereOnlyWaiting, "the Pencil and a held finger as everywhere")
        }
    }

    /// What opens the day's page counts the second from the line itself: a double tap made again comes through, while the dots' own taps
    /// (`followsALine`) are the writing's as long as they go on.
    func testADoubleTapMadeAgainAfterALine() {
        let watch = PencilRecency()
        var now: TimeInterval = 1, writes = true
        watch.uptime = { now }
        watch.fingerWrites = { writes }
        func finger(_ id: Int, _ moved: CGFloat, at time: TimeInterval) {
            watch.receive(.began(id: id, kind: .finger, at: p, time: time))
            now = time + 0.05
            watch.receive(.ended(id: id, kind: .finger, at: CGPoint(x: p.x + moved, y: p.y), time: now, cancelled: false))
        }
        finger(1, 26, at: 1)
        XCTAssertTrue(watch.book.isRightAfterALine(at: 2.04))
        XCTAssertFalse(watch.book.isRightAfterALine(at: 2.06))
        XCTAssertFalse(watch.book.isRightAfterALine(at: 1), "from before its end")
        for (id, time, hands) in [(2, 1.5, true), (3, 1.7, true), (4, 2.2, false), (5, 2.4, false)] {
            finger(id, 0, at: time)
            XCTAssertEqual(watch.doubleTapIsTheWritingHands, hands, "\(time) s")
            XCTAssertTrue(watch.tapIsTheWritingHands, "\(time) s: the dots go on")
            writes = false
            XCTAssertFalse(watch.doubleTapIsTheWritingHands, "no finger writes")
            writes = true
        }
        // The Pencil's hand, as for the single tap.
        now = 10
        watch.receive(.began(id: 6, kind: .pencil, at: p, time: now))
        XCTAssertTrue(watch.doubleTapIsTheWritingHands)
        watch.receive(.ended(id: 6, kind: .pencil, at: p, time: now, cancelled: false))
        finger(7, 0, at: 10.3)
        XCTAssertTrue(watch.doubleTapIsTheWritingHands, "it lifted 0.35 s after the Pencil")
        finger(8, 0, at: 12)
        XCTAssertFalse(watch.doubleTapIsTheWritingHands)
    }

    /// A pointer's click on the all-day row is no finger's writing, however the last finger wrote.
    func testAClickIsNoStroke() {
        let watch = PencilRecency()
        watch.uptime = { 99 }
        watch.fingerWrites = { true }
        for (id, moved, time) in [(1, 26, 1), (2, 0, 1.4), (3, 0, 1.6)] as [(Int, CGFloat, TimeInterval)] {
            watch.receive(.began(id: id, kind: .finger, at: p, time: time))
            watch.receive(.ended(id: id, kind: .finger, at: CGPoint(x: p.x + moved, y: p.y), time: time + 0.05, cancelled: false))
        }
        XCTAssertTrue(watch.tapIsTheWritingHands)
        XCTAssertTrue(watch.tapIsOneOfTwoStrokes)
        watch.receive(.began(id: 4, kind: .pointer, at: p, time: 9))
        watch.receive(.ended(id: 4, kind: .pointer, at: p, time: 9.05, cancelled: false))
        XCTAssertFalse(watch.tapIsTheWritingHands)
        XCTAssertFalse(watch.tapIsOneOfTwoStrokes)
        watch.receive(.began(id: 5, kind: .finger, at: p, time: 20))
        watch.receive(.ended(id: 5, kind: .finger, at: CGPoint(x: p.x + 12, y: p.y), time: 20.05, cancelled: false))
        XCTAssertTrue(watch.snapshot().drewALine, "the next finger's tap is its own again")
    }

    /// The canvas's own recognisers find the watch on their window; none on another window or after it went.
    func testTheWatchOnItsWindow() throws {
        try XCTSkipIf(ProcessInfo.processInfo.isMacCatalystApp, "a window needs the app (the simulator runs it)")
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), watch = PencilRecency()
        XCTAssertNil(PencilRecency.on(window))
        XCTAssertNil(PencilRecency.on(nil))
        watch.attach(to: window)
        XCTAssertTrue(PencilRecency.on(window) === watch)
        XCTAssertNil(PencilRecency.on(UIWindow(frame: window.frame)))
        watch.detach()
        XCTAssertNil(PencilRecency.on(window))
    }

    /// The window's recogniser lets every touch through at once, prevents nothing and is prevented by nothing; it takes the
    /// Pencil, the finger and the pointer.
    func testTheObserversForm() {
        let observer = PencilRecencyObserver(target: nil, action: nil)
        XCTAssertFalse(observer.cancelsTouchesInView)
        XCTAssertFalse(observer.delaysTouchesBegan)
        XCTAssertFalse(observer.delaysTouchesEnded)
        XCTAssertFalse(observer.canPrevent(UITapGestureRecognizer()))
        XCTAssertFalse(observer.canBePrevented(by: UIPanGestureRecognizer()))
        let types = Set(observer.allowedTouchTypes.map(\.intValue))
        XCTAssertEqual(types, [UITouch.TouchType.pencil, .direct, .indirectPointer].reduce(into: Set<Int>()) { $0.insert($1.rawValue) })
        XCTAssertEqual(PencilRecencyObserver.kind(of: .pencil), .pencil)
        XCTAssertEqual(PencilRecencyObserver.kind(of: .direct), .finger)
        XCTAssertEqual(PencilRecencyObserver.kind(of: .indirectPointer), .pointer)
    }

    /// The watch attaches to a window once.
    func testAttachOnce() throws {
        try XCTSkipIf(ProcessInfo.processInfo.isMacCatalystApp, "a window needs the app (the simulator runs it)")
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        let watch = PencilRecency()
        watch.attach(to: window)
        watch.attach(to: window)
        XCTAssertEqual(window.gestureRecognizers?.filter { $0 is PencilRecencyObserver }.count, 1)
        watch.detach()
        XCTAssertEqual(window.gestureRecognizers?.filter { $0 is PencilRecencyObserver }.count ?? 0, 0)
    }
}
