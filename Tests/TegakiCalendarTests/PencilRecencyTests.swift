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

    /// A moved finger (10 pt) is no tap: no candidate, and the last tap stays the one before.
    func testAMovedFingerIsNoTap() {
        _ = tap(id: 1, down: 1, up: 1.05)
        let before = book.snapshot
        let signals = tap(id: 2, down: 2, up: 2.1, moveTo: CGPoint(x: p.x, y: p.y - 10))
        XCTAssertFalse(signals.contains { if case .tapCandidate = $0 { return true } else { return false } })
        XCTAssertEqual(book.snapshot.held, before.held)
        let cancelled = book.began(id: 3, kind: .finger, at: p, time: 3) + book.ended(id: 3, kind: .finger, at: p, time: 3.05, cancelled: true)
        XCTAssertFalse(cancelled.contains { if case .tapCandidate = $0 { return true } else { return false } })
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
