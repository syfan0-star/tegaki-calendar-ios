import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.4 「板の沈み」, §18.3; int3): the slab under a resting finger sinks (0.08 s, 0.985), a short tap's as
/// it lifts, and stays down until its card; never for the Pencil, a scroll, a pinch or a double tap's second touch, never with
/// reduced motion; the same picture goes on into the lift and the card.
@MainActor
final class ReliefSinkTests: XCTestCase {
    private typealias Book = ReliefSinkBook
    private let at = CGPoint(x: 100, y: 200)

    private func began(_ book: inout Book, _ id: Int = 1, _ kind: PencilRecencyBook.Kind = .finger, time: TimeInterval = 10,
                       quiet: Bool = false) -> [Book.Step] {
        book.began(id: id, kind: kind, at: at, time: time, pencilQuiet: quiet)
    }

    // MARK: The book

    func testARestingFingerSinksItsSlabAndATapKeepsItDown() {
        var book = Book()
        XCTAssertEqual(began(&book), [.drop, .wait(10 + Book.rest)])
        XCTAssertEqual(book.tick(at: 10 + Book.rest - 0.02, moved: 0), [], "not yet")
        XCTAssertEqual(book.tick(at: 10 + Book.rest, moved: 1), [.sink(at, lifted: false), .wait(10 + Book.holdUp)])
        XCTAssertEqual(book.moved(id: 1, to: CGPoint(x: 103, y: 203)), [], "a finger is never quite still")
        XCTAssertEqual(book.ended(id: 1, time: 10.12, moved: 4, cancelled: false), [.wait(10.12 + Book.keepFor)], "down through the double tap's wait")
        XCTAssertEqual(book.tick(at: 10.12 + Book.keepFor, moved: 0), [.rise], "no card came")
        XCTAssertEqual(book.tick(at: 20, moved: 0), [])
        XCTAssertGreaterThanOrEqual(Book.rest, 0.0667, "RP-1: a slow finger's scroll has begun by then")
        XCTAssertGreaterThan(Book.keepFor, ReliefNumbers.secondTapWithin, "the single tap has come by then")
        XCTAssertGreaterThan(Book.holdUp, ReliefNumbers.armDelay, "the lift takes it first")
    }

    func testAShortTapSinksItsSlabAsItLifts() {
        var book = Book()
        _ = began(&book)
        XCTAssertEqual(book.ended(id: 1, time: 10.04, moved: 2, cancelled: false), [.sink(at, lifted: true), .wait(10.04 + Book.keepFor)])
        // A tap that slid a little (under the tap's 10 pt) still opens the card: it sinks as it lifts, never before.
        var slid = Book()
        _ = began(&slid)
        XCTAssertEqual(slid.moved(id: 1, to: CGPoint(x: 105, y: 200)), [])
        XCTAssertEqual(slid.tick(at: 10 + Book.rest, moved: 5), [], "it moves: this may be a scroll")
        XCTAssertEqual(slid.ended(id: 1, time: 10.1, moved: 5, cancelled: false), [.sink(at, lifted: true), .wait(10.1 + Book.keepFor)])
    }

    func testAScrollNeverSinksOrLetsGoAtOnce() {
        for points in [[4, 12, 40], [2, 6, 11, 30]] as [[CGFloat]] {
            var book = Book()
            _ = began(&book)
            var steps: [Book.Step] = []
            for (i, y) in points.enumerated() {
                steps += book.moved(id: 1, to: CGPoint(x: at.x, y: at.y - y))
                if i == 0 { steps += book.tick(at: 10 + Book.rest, moved: y) }
            }
            steps += book.ended(id: 1, time: 10.2, moved: points.last ?? 0, cancelled: false)
            XCTAssertFalse(steps.contains { if case .sink = $0 { return true } else { return false } }, "\(points)")
        }
        XCTAssertLessThan(Book.still, 40 * CGFloat(Book.rest), "a slow finger")
        // It rested first, then began to scroll: the slab is gone before the paper moves (the scroll begins at 10 pt).
        var book = Book()
        _ = began(&book)
        _ = book.tick(at: 10 + Book.rest, moved: 0)
        XCTAssertEqual(book.moved(id: 1, to: CGPoint(x: at.x, y: at.y - 5)), [])
        XCTAssertEqual(book.moved(id: 1, to: CGPoint(x: at.x, y: at.y - 6)), [.drop])
        XCTAssertLessThan(Book.leaves, 10)
        XCTAssertEqual(book.ended(id: 1, time: 10.4, moved: 80, cancelled: false), [])
    }

    func testThePencilThePinchAndTheDoubleTapSinkNothing() {
        // The Pencil's stroke, on a slab.
        var pencil = Book()
        XCTAssertEqual(began(&pencil, 1, .pencil), [.drop])
        XCTAssertEqual(pencil.tick(at: 11, moved: 0), [])
        XCTAssertEqual(pencil.ended(id: 1, time: 11, moved: 0, cancelled: false), [], "nor as it lifts")
        // A palm by the Pencil: it touches, or lifted a moment ago.
        var palm = Book()
        XCTAssertEqual(began(&palm, quiet: true), [.drop])
        XCTAssertEqual(palm.ended(id: 1, time: 10.05, moved: 0, cancelled: false), [])
        // The Pencil comes down after a palm: what sank is gone at once.
        var after = Book()
        _ = began(&after)
        _ = after.tick(at: 10 + Book.rest, moved: 0)
        XCTAssertEqual(began(&after, 2, .pencil, time: 10.1), [.drop])
        XCTAssertEqual(after.ended(id: 1, time: 10.2, moved: 0, cancelled: false), [])
        // A pointer has its own look; a second finger is a pinch.
        var pointer = Book()
        XCTAssertEqual(began(&pointer, 1, .pointer), [.drop])
        var pinch = Book()
        _ = began(&pinch)
        XCTAssertEqual(began(&pinch, 2, time: 10.03), [.drop])
        XCTAssertEqual(pinch.tick(at: 10 + Book.rest, moved: 0), [])
        XCTAssertEqual(pinch.ended(id: 1, time: 10.08, moved: 0, cancelled: false), [])
        XCTAssertEqual(pinch.ended(id: 2, time: 10.09, moved: 0, cancelled: false), [])
        // The second touch of a double tap: up at once, and it sinks nothing itself; nor does a third.
        var twice = Book()
        _ = began(&twice)
        _ = twice.ended(id: 1, time: 10.05, moved: 0, cancelled: false)
        XCTAssertEqual(began(&twice, 2, time: 10.2), [.drop])
        XCTAssertEqual(twice.ended(id: 2, time: 10.25, moved: 0, cancelled: false), [])
        XCTAssertEqual(began(&twice, 3, time: 10.5), [.drop])
        XCTAssertEqual(began(&twice, 4, time: 12), [.drop], "a finger that was never lifted: not alone")
        _ = twice.ended(id: 3, time: 12.1, moved: 0, cancelled: false)
        _ = twice.ended(id: 4, time: 12.1, moved: 0, cancelled: false)
        XCTAssertEqual(began(&twice, 5, time: 13), [.drop, .wait(13 + Book.rest)], "later on its own")
    }

    func testAHeldFingerNobodyTookComesUp() {
        var book = Book()
        _ = began(&book)
        _ = book.tick(at: 10 + Book.rest, moved: 0)
        XCTAssertEqual(book.tick(at: 10 + Book.holdUp, moved: 0), [.rise], "hold then up is off here (read only): held, it opens nothing")
        XCTAssertEqual(book.moved(id: 1, to: CGPoint(x: 101, y: 200)), [.drop], "one still coming up goes with the first move")
        XCTAssertEqual(book.ended(id: 1, time: 10.5, moved: 1, cancelled: false), [])
        var lifted = Book()
        _ = began(&lifted)
        _ = lifted.tick(at: 10 + Book.rest, moved: 0)
        XCTAssertEqual(lifted.ended(id: 1, time: 10.3, moved: 0, cancelled: false), [.rise], "held 0.25 s and let go")
        var cancelled = Book()
        _ = began(&cancelled)
        _ = cancelled.tick(at: 10 + Book.rest, moved: 0)
        XCTAssertEqual(cancelled.ended(id: 1, time: 10.1, moved: 0, cancelled: true), [.drop])
        var taken = Book()
        _ = began(&taken)
        _ = taken.tick(at: 10 + Book.rest, moved: 0)
        taken.done()
        XCTAssertEqual(taken.tick(at: 10 + Book.holdUp, moved: 0), [], "the lift has it")
        XCTAssertEqual(taken.ended(id: 1, time: 11, moved: 0, cancelled: false), [])
    }

    /// The screen's rule: the relief is drawn, nothing lies over the paper, no selection.
    func testWhenASlabMaySink() {
        for i in 0..<8 {
            let drawn = i & 1 != 0, covered = i & 2 != 0, selecting = i & 4 != 0
            XCTAssertEqual(ReliefSink.may(drawn: drawn, covered: covered, selecting: selecting), drawn && !covered && !selecting)
        }
    }

    /// 「指でも書く」 (an iPhone's usual state): a resting finger may begin a stroke, so nothing sinks under it; its tap still opens
    /// the card, so the slab sinks as the tap lifts.
    func testAFingerThatMayWriteSinksOnlyByItsTap() {
        var book = Book()
        XCTAssertEqual(book.began(id: 1, kind: .finger, at: at, time: 10, pencilQuiet: false, writes: true), [.drop])
        XCTAssertEqual(book.ended(id: 1, time: 10.12, moved: 3, cancelled: false), [.sink(at, lifted: true), .wait(10.12 + Book.keepFor)])
        var stroke = Book()
        _ = stroke.began(id: 1, kind: .finger, at: at, time: 10, pencilQuiet: false, writes: true)
        XCTAssertEqual(stroke.moved(id: 1, to: CGPoint(x: 111, y: 200)), [])
        XCTAssertEqual(stroke.ended(id: 1, time: 10.12, moved: 11, cancelled: false), [], "a short stroke")
        var slow = Book()
        _ = slow.began(id: 1, kind: .finger, at: at, time: 10, pencilQuiet: false, writes: true)
        XCTAssertEqual(slow.ended(id: 1, time: 10.4, moved: 3, cancelled: false), [], "a dot drawn slowly")
    }

    func testTheDriverAsksWhetherTheFingerWrites() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.sink.fingerWrites = { true }
        rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
        rig.clock.go(to: rig.clock.now + 0.2)
        XCTAssertNil(rig.view.pressed)
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now, cancelled: false))
        XCTAssertNotNil(rig.view.pressed)
    }

    /// The dot of a line (「い」, a dakuten) opens nothing, so its slab does not sink; the next tap's does.
    func testADotOfALineSinksNothing() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.sink.fingerWrites = { true }
        for (id, dot) in [(1, true), (2, false)] {
            rig.controller.sink.dotFollowsALine = { dot }
            rig.finger(.began(id: id, kind: .finger, at: at, time: rig.clock.now))
            rig.clock.go(to: rig.clock.now + 0.1)
            rig.finger(.ended(id: id, kind: .finger, at: at, time: rig.clock.now, cancelled: false))
            XCTAssertEqual(rig.view.pressed == nil, dot)
            rig.clock.go(to: rig.clock.now + 2)
        }
    }

    // MARK: The form

    func testACutSideStaysInItsPlace() {
        let size = CGSize(width: 200, height: 100)
        func frame(_ cut: UIRectEdge) -> CGRect {
            // A transform about the middle, as the view's.
            CGRect(x: -100, y: -50, width: 200, height: 100).applying(ReliefSinkPlace.sunk(size, cut: cut, scale: 0.9)).offsetBy(dx: 100, dy: 50)
        }
        func check(_ cut: UIRectEdge, _ expected: CGRect, line: UInt = #line) {
            let f = frame(cut)
            for (a, b) in [(f.minX, expected.minX), (f.minY, expected.minY), (f.maxX, expected.maxX), (f.maxY, expected.maxY)] {
                XCTAssertEqual(a, b, accuracy: 0.001, line: line)
            }
        }
        check([], CGRect(x: 10, y: 5, width: 180, height: 90))
        check(.top, CGRect(x: 10, y: 0, width: 180, height: 90))
        check(.bottom, CGRect(x: 10, y: 10, width: 180, height: 90))
        check(.left, CGRect(x: 0, y: 5, width: 180, height: 90))
        check(.right, CGRect(x: 20, y: 5, width: 180, height: 90))
        check([.top, .bottom], CGRect(x: 10, y: 0, width: 180, height: 100))
        check(.all, CGRect(x: 0, y: 0, width: 200, height: 100))
    }

    // MARK: On the window

    private final class Clock {
        var now: TimeInterval = 100
        var work: [(at: TimeInterval, run: @MainActor () -> Void)] = []

        @MainActor func go(to time: TimeInterval) {
            while let next = work.enumerated().filter({ $0.element.at <= time + 0.0001 }).min(by: { $0.element.at < $1.element.at }) {
                work.remove(at: next.offset)
                now = max(now, next.element.at)
                next.element.run()
            }
            now = max(now, time)
        }
    }

    private struct Rig {
        let window: UIWindow
        let controller: FlipCardController
        let view: FlipCardHostView
        let clock: Clock

        @MainActor func finger(_ change: PencilRecencyObserver.Change) {
            controller.sink.receive(change, pencil: (false, nil))
        }
    }

    private let slab = CGRect(x: 60, y: 160, width: 120, height: 80)

    private func rig(reduced: Bool = false, place: ((CGPoint) -> ReliefSinkPlace?)? = nil) throws -> Rig {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 1180)
        window.backgroundColor = .white
        window.isHidden = false
        let controller = FlipCardController()
        controller.reduceMotion = { reduced }
        controller.content = { _, _ in AnyView(Color.clear.frame(height: 400)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        window.addSubview(view)
        let clock = Clock()
        controller.uptime = { clock.now }
        controller.sink.uptime = { clock.now }
        controller.sink.after = { delay, work in clock.work.append((clock.now + delay, work)) }
        let slab = self.slab
        controller.sink.placeAt = place ?? { slab.contains($0) ? ReliefSinkPlace(subject: .event("e"), rect: slab) : nil }
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        return Rig(window: window, controller: controller, view: view, clock: clock)
    }

    private func sunk(_ rig: Rig) throws -> UIView {
        rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
        XCTAssertNil(rig.view.pressed, "not at once: it may be a scroll")
        rig.clock.go(to: rig.clock.now + Book.rest)
        return try XCTUnwrap(rig.view.pressed)
    }

    func testTheSlabsPictureSinksAndTakesNoTouch() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        let picture = try sunk(rig)
        XCTAssertFalse(rig.view.isHidden)
        XCTAssertEqual(picture.bounds.size, slab.size)
        XCTAssertEqual(picture.center, CGPoint(x: slab.midX, y: slab.midY))
        XCTAssertEqual(picture.transform.a, MotionPlan.full.sinkScale)
        XCTAssertEqual(MotionPlan.full.sinkScale, 0.985)
        XCTAssertEqual(MotionPlan.full.sink, 0.08)
        XCTAssertNil(rig.view.hitTest(at, with: nil), "the finger is the canvas's")
        XCTAssertFalse(rig.controller.isShown)
        // Let go after a hold: it comes up and nothing is left over the paper.
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now + 0.3, cancelled: false))
        XCTAssertTrue(rig.view.pressed === picture, "on its way up")
        XCTAssertEqual(picture.transform, .identity)
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertNil(picture.superview)
        XCTAssertTrue(rig.view.isHidden)
    }

    func testAScrollTakesTheSlabAwayAtOnce() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        let picture = try sunk(rig)
        rig.finger(.moved(id: 1, to: CGPoint(x: at.x, y: at.y - 7)))
        XCTAssertNil(picture.superview, "the paper scrolls under nothing")
        XCTAssertTrue(rig.view.isHidden)
        rig.clock.go(to: rig.clock.now + 2)
        XCTAssertNil(rig.view.pressed, "it does not sink again")
    }

    /// The same picture goes on: the window shows the slab sunk already, so a new picture of it would be a sunk one.
    func testTheLiftGoesOnWithTheSunkPicture() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        let picture = try sunk(rig)
        rig.controller.liftArmed(.event("e"), at: slab.offsetBy(dx: 3, dy: 0))
        let lifted = try XCTUnwrap(rig.view.lifted)
        XCTAssertTrue(lifted.face === picture)
        XCTAssertNil(rig.view.pressed)
        XCTAssertTrue(CATransform3DEqualToTransform(lifted.transform3D, FlipCardHostView.tilted(0, plan: .full)), "from the sunk form up")
        rig.finger(.moved(id: 1, to: CGPoint(x: at.x, y: at.y - 20)))
        rig.clock.go(to: rig.clock.now + 1)
        XCTAssertTrue(rig.view.lifted?.face === picture, "the sink lets it be")
        // Another slab's lift takes its own picture.
        rig.controller.liftEnded(springs: false)
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now, cancelled: false))
        rig.clock.go(to: rig.clock.now + 5)
        let second = try sunk(rig)
        rig.controller.liftArmed(.event("other"), at: slab)
        XCTAssertNil(second.superview)
        XCTAssertFalse(rig.view.lifted?.face === second)
        XCTAssertNotNil(rig.view.lifted)
    }

    func testTheCardTurnsFromTheSunkPicture() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        // A tap shorter than the rest: it sinks as it lifts, and stays through the double tap's wait.
        rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now + 0.05, cancelled: false))
        let picture = try XCTUnwrap(rig.view.pressed)
        rig.clock.go(to: rig.clock.now + 0.36)
        XCTAssertTrue(rig.view.pressed === picture)
        XCTAssertTrue(rig.controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: slab.offsetBy(dx: 4, dy: 4))))
        let turning = try XCTUnwrap(picture.superview as? SlabPicture, "the same picture turns over")
        XCTAssertTrue(turning.superview === rig.view)
        XCTAssertNil(rig.view.pressed)
        XCTAssertEqual(rig.controller.state.from, slab, "from where it lay, and back there")
        rig.clock.go(to: rig.clock.now + 2)
        RunLoop.main.run(until: Date().addingTimeInterval(1.2))
        XCTAssertEqual(rig.controller.state.phase, .open)
        XCTAssertNil(turning.superview)
    }

    func testNoCardComesTheSlabComesUp() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now + 0.05, cancelled: false))
        XCTAssertNotNil(rig.view.pressed)
        rig.clock.go(to: rig.clock.now + 0.05 + Book.keepFor)
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        XCTAssertNil(rig.view.pressed)
        XCTAssertTrue(rig.view.isHidden)
    }

    func testNothingSinksWithReducedMotionOffASlabOrUnderACard() throws {
        for reduced in [true, false] {
            let rig = try rig(reduced: reduced, place: reduced ? nil : { _ in nil })
            rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
            rig.clock.go(to: rig.clock.now + 0.1)
            XCTAssertNil(rig.view.pressed)
            rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now, cancelled: false))
            XCTAssertNil(rig.view.pressed)
            XCTAssertTrue(rig.view.isHidden)
            rig.window.isHidden = true
        }
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.open(ReliefCardOpening(subject: .event("x"), source: .bar, from: nil))
        rig.view.sink(ReliefSinkPlace(subject: .event("e"), rect: slab), plan: .full)
        XCTAssertNil(rig.view.pressed, "a card shows")
    }

    func testEverythingStopsTheSink() throws {
        let rig = try rig()
        defer { rig.window.isHidden = true }
        let picture = try sunk(rig)
        rig.controller.closeNow()
        XCTAssertNil(picture.superview)
        XCTAssertNil(rig.view.pressed)
        XCTAssertTrue(rig.view.isHidden)
        rig.clock.go(to: rig.clock.now + 2)
        XCTAssertTrue(rig.view.isHidden)
    }

    /// A slab that goes on under the header is lifted and turned by its part on the paper (`onPaper`); a header's date is not the
    /// paper's.
    func testTheLiftAndTheTurnKeepToThePaper() throws {
        let rig = try rig()
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.onPaper = { $0.intersection(CGRect(x: 0, y: 100, width: 820, height: 1_000)) }
        let long = CGRect(x: 60, y: 40, width: 120, height: 200), part = CGRect(x: 60, y: 100, width: 120, height: 140)
        rig.controller.liftArmed(.event("e"), at: long)
        XCTAssertEqual(rig.view.lifted?.bounds.size, part.size)
        rig.controller.liftEnded(springs: false)
        rig.controller.open(ReliefCardOpening(subject: .event("e"), source: .box, from: long))
        XCTAssertEqual(rig.controller.state.from, part)
        rig.controller.closeNow()
        rig.controller.open(ReliefCardOpening(subject: .event("e"), source: .header, from: long))
        XCTAssertEqual(rig.controller.state.from, long)
    }

    /// 1.9: a bar whose tap waits for the next stroke is pressed in as the finger lifts, with its own corners, and its card comes from the
    /// middle as before.
    func testABarIsPressedInAndItsCardComesFromTheMiddle() throws {
        let slab = self.slab
        let rig = try rig { _ in ReliefSinkPlace(subject: .event("bar"), rect: slab, corner: AllDayBandView.barCorner) }
        defer { rig.controller.closeNow(); rig.window.isHidden = true }
        rig.controller.sink.fingerWrites = { true }
        rig.finger(.began(id: 1, kind: .finger, at: at, time: rig.clock.now))
        XCTAssertNil(rig.view.pressed, "a finger that may write sinks by its tap alone")
        rig.finger(.ended(id: 1, kind: .finger, at: at, time: rig.clock.now + 0.06, cancelled: false))
        XCTAssertNotNil(rig.view.pressed)
        XCTAssertEqual(rig.controller.sink.place?.corner, 4)
        rig.clock.go(to: rig.clock.now + 0.42)
        XCTAssertNotNil(rig.view.pressed, "until the tap is told")
        XCTAssertTrue(rig.controller.open(ReliefCardOpening(subject: .event("bar"), source: .bar, from: nil)))
        XCTAssertNil(rig.controller.state.from)
        XCTAssertNil(rig.view.pressed)
    }

    // MARK: The watch and the screen

    /// The watch tells each change before its signals: a short tap's slab sinks before its card's face is built.
    func testTheWatchTellsTheSinkFirst() {
        let recency = PencilRecency()
        var order: [String] = []
        recency.onChange = { change in
            if case .ended = change { order.append("sink") }
        }
        recency.onTapCandidate = { _, _ in order.append("face") }
        recency.receive(.began(id: 1, kind: .finger, at: at, time: 10))
        recency.receive(.ended(id: 1, kind: .finger, at: at, time: 10.08, cancelled: false))
        XCTAssertEqual(order, ["sink", "face"])
    }

    func testTheScreenWiresTheSink() throws {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for line in ["pencilRecency.onChange = { [pencilRecency, writingHold] change in writingHold.receive(change) card.sink.receive(change, pencil: pencilRecency.pencil())",
                     "card.sink.placeAt = { [weak window] point in window.flatMap { reliefSinks(at: point, in: $0) } }",
                     "ReliefSink.may(drawn: reliefStyle(joined: joined) != nil, covered: reliefCovered, selecting: reliefSelecting), ReliefPaperPlace.rests(in: window)",
                     "card.sink.fingerWrites = { allowFinger && !readOnly }",
                     // 1.9: a bar sinks, and its face is built, only where its tap waits.
                     "if tapWaitsForAStroke, let bar = BandInkContainer.bar(at: point, in: window) { return ReliefSinkPlace(subject: .event(bar.eventId), rect: bar.rect, corner: AllDayBandView.barCorner) }",
                     "if tapWaitsForAStroke, let bar = BandInkContainer.bar(at: point, in: window) { return .event(bar.eventId) }",
                     // The lasso and 予定 with 「指でも書く」 take the fingers' taps: no slab sinks and no face is built ahead (R1 n1).
                     "private var reliefToolTakesFingers: Bool { tool.isOverlayTool && allowFinger && !readOnly }",
                     "guard !reliefToolTakesFingers, ReliefSink.may(", "guard ReliefChoice.buildsFacesAhead, !reliefToolTakesFingers else { return }"] {
            XCTAssertEqual(code.components(separatedBy: line).count, 2, line)
        }
    }
}
