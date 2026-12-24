import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.3, §5.1 R8-1..R8-9, §5.4 `ReliefLiftTests`; role Z): hold then up on a slab.
// - The finger's state (`ReliefLiftTracker` on the Kit's `StopUpTracker`), pure: every row of §3.3's table at its edges, the
//   Pencil's quiet time, and the promise "an `.armed` is followed by exactly one end".
// - The recogniser (`ReliefLiftRecognizer`): fingers only, the paper's scroll and PencilKit's own taps and long presses wait for it
//   (`shouldBeRequiredToFail(by:)`; it ends with a lift from its slab, so PencilKit's menu does not open over the card),
//   what `touchesBegan` takes, its own moves, lift-off and cancel (`touchesMoved`, `touchesEnded`, `touchesCancelled`), its
//   timers, and what reaches the screen.
// - The canvas's lines (R8-1..R8-9), built as the frozen `InkCanvasViewTests` builds the one page (that file is not touched; the
//   parts of its rig these tests need are copied here): `InkCanvasContainerView`, `Coordinator.attach`, a layout pass, the
//   next-turn deliveries let run. What UIKit alone does — deliver real touches, time them, settle who wins — is the D1 local run's
//   (§8.1, 1); here the delegate is asked directly and the recogniser's touches are stood in for, one canvas per touch sequence.

@MainActor
final class ReliefLiftTests: XCTestCase {
    // MARK: The finger's state (§3.3's table)

    private let slab = ReliefSlab(kind: .event("e1"), paperRect: CGRect(x: 300, y: 800, width: 150, height: 80))
    private let origin = CGPoint(x: 200, y: 400)
    private let t0: TimeInterval = 100

    private func at(_ dx: CGFloat, _ dy: CGFloat) -> CGPoint {
        CGPoint(x: origin.x + dx, y: origin.y + dy)
    }

    private func waiting(pencilDown: Bool = false, since: TimeInterval? = nil) -> ReliefLiftTracker {
        var tracker = ReliefLiftTracker()
        tracker.down(on: slab, at: origin, time: t0, pencilDown: pencilDown, sincePencilUp: since)
        return tracker
    }

    /// Held still to the arm: `.armed` sent once.
    private func armed() -> ReliefLiftTracker {
        var tracker = waiting()
        XCTAssertEqual(tracker.time(t0 + ReliefNumbers.armDelay), [.armed(slab)])
        return tracker
    }

    /// Armed, then up 10 pt at 0.3 s: tilting.
    private func tilting() -> ReliefLiftTracker {
        var tracker = armed()
        XCTAssertEqual(tracker.move(to: at(0, -10), time: t0 + 0.3), [.tilted(slab, progress: 10 / 44)])
        return tracker
    }

    /// Row 1: before `armDelay`, `earlyFailDistance` (6 pt) any way fails, and sends nothing (the scroll goes on); 5.9 pt waits.
    func testBeforeTheArmSixPointsAnyWayFails() {
        let ways: [(CGFloat, CGFloat)] = [(0, -6), (0, 6), (6, 0), (-6, 0), (4.3, -4.3)]
        for (dx, dy) in ways {
            var tracker = waiting()
            XCTAssertEqual(tracker.move(to: at(dx, dy), time: t0 + 0.1), [], "(\(dx), \(dy))")
            XCTAssertEqual(tracker.phase, .failed, "(\(dx), \(dy)) before the arm")
            XCTAssertEqual(tracker.time(t0 + 0.3), [], "a failed finger never arms")
            XCTAssertFalse(tracker.isActive)
        }
        var still = waiting()
        XCTAssertEqual(still.move(to: at(0, -5.9), time: t0 + 0.1), [])
        XCTAssertEqual(still.phase, .waiting, "5.9 pt: still waiting")
        XCTAssertEqual(still.time(t0 + 0.25), [.armed(slab)])
        XCTAssertEqual(ReliefNumbers.earlyFailDistance, 6)
    }

    /// Row 2: still at 0.25 s, the slab rises one step: `.armed` once; not at 0.249 s.
    func testHeldToTheArmDelayArmsOnce() {
        var tracker = waiting()
        XCTAssertEqual(tracker.time(t0 + 0.249), [])
        XCTAssertEqual(tracker.phase, .waiting)
        XCTAssertEqual(tracker.time(t0 + 0.25), [.armed(slab)])
        XCTAssertTrue(tracker.isActive, "one end is owed")
        XCTAssertEqual(tracker.time(t0 + 0.3), [], "armed once")
        XCTAssertEqual(tracker.phase, .armed)
        XCTAssertEqual(ReliefNumbers.armDelay, 0.25)
    }

    /// Row 3: after the arm, up 10 pt with vertical ≥ horizontal × 1.5 tilts with the finger (and back toward 0); 9.9 pt up does
    /// not yet; up 10 with 6.6 sideways tilts, with 7 sideways it does not (10 < 10.5) and, being 12.2 pt away, fails.
    func testUpTenPointsAfterTheArmTilts() {
        var tracker = armed()
        XCTAssertEqual(tracker.move(to: at(0, -9.9), time: t0 + 0.3), [])
        XCTAssertEqual(tracker.phase, .armed)
        XCTAssertEqual(tracker.move(to: at(0, -10), time: t0 + 0.32), [.tilted(slab, progress: 10 / 44)])
        XCTAssertEqual(tracker.move(to: at(0, -10), time: t0 + 0.33), [], "a finger at rest sends no tilt again")
        XCTAssertEqual(tracker.move(to: at(0, -22), time: t0 + 0.34), [.tilted(slab, progress: 0.5)])
        XCTAssertEqual(tracker.move(to: at(0, 4), time: t0 + 0.36), [.tilted(slab, progress: 0)], "back down: the tilt follows to 0")
        XCTAssertTrue(tracker.isActive)

        var steep = armed()
        XCTAssertEqual(steep.move(to: at(6.6, -10), time: t0 + 0.3), [.tilted(slab, progress: 10 / 44)])
        var slanted = armed()
        XCTAssertEqual(slanted.move(to: at(7, -10), time: t0 + 0.3), [.cancelled(.moved)])
        XCTAssertEqual(slanted.phase, .failed)
    }

    /// Row 4: after the arm, `postArmFailDistance` (10 pt) down or sideways sends the slab back and fails to the scroll; 9.9 pt does
    /// not, and 6 pt after the arm is not the 6 pt before it (two numbers, RP-1).
    func testDownOrSidewaysTenAfterTheArmFailsToTheScroll() {
        for (dx, dy) in [(CGFloat(0), CGFloat(10)), (10, 0), (-10, 0)] {
            var tracker = armed()
            XCTAssertEqual(tracker.move(to: at(dx * 0.99, dy * 0.99), time: t0 + 0.3), [], "9.9 pt (\(dx), \(dy))")
            XCTAssertEqual(tracker.phase, .armed)
            XCTAssertEqual(tracker.move(to: at(dx, dy), time: t0 + 0.32), [.cancelled(.moved)], "10 pt (\(dx), \(dy))")
            XCTAssertEqual(tracker.phase, .failed)
            XCTAssertFalse(tracker.isActive)
        }
        var six = armed()
        XCTAssertEqual(six.move(to: at(0, 6), time: t0 + 0.3), [], "6 pt down after the arm: still armed")
        XCTAssertEqual(six.phase, .armed)
        XCTAssertEqual(ReliefNumbers.postArmFailDistance, 10)
    }

    /// Row 5: still at 1.5's press time, the long press goes on: an armed slab goes back (`.cancelled(.pressTime)`), a finger not
    /// yet armed fails with nothing sent, a tilt goes on.
    func testHeldToThePressTimeGivesWayToTheLongPress() {
        var tracker = armed()
        XCTAssertEqual(tracker.pressTime(), [.cancelled(.pressTime)])
        XCTAssertEqual(tracker.phase, .failed)
        var early = waiting()
        XCTAssertEqual(early.pressTime(), [])
        XCTAssertEqual(early.phase, .failed)
        var tilt = tilting()
        XCTAssertEqual(tilt.pressTime(), [])
        if case .tilting = tilt.phase {} else { XCTFail("a tilt goes on at the press time: \(tilt.phase)") }
    }

    /// Row 6: held and let go, moved up a little and back, or tilted and brought back down: the slab sits down, nothing opens. A
    /// finger lifted before the arm (a tap) sends nothing; one lifted after 0.25 s with no timer yet arms and sits down.
    func testHeldAndLetGoOrMovedBackSitsDown() {
        var held = armed()
        XCTAssertEqual(held.up(at: at(0, 0), time: t0 + 0.4), [.settled(slab)])
        XCTAssertEqual(held.phase, .settled)
        XCTAssertFalse(held.isActive)

        var back = armed()
        XCTAssertEqual(back.move(to: at(0, -5), time: t0 + 0.3), [])
        XCTAssertEqual(back.move(to: at(0, 0), time: t0 + 0.35), [])
        XCTAssertEqual(back.up(at: at(0, 0), time: t0 + 0.4), [.settled(slab)])

        var tiltBack = tilting()
        XCTAssertEqual(tiltBack.move(to: at(0, 0), time: t0 + 0.4), [.tilted(slab, progress: 0)])
        XCTAssertEqual(tiltBack.up(at: at(0, 0), time: t0 + 0.42), [.settled(slab)])

        var tap = waiting()
        XCTAssertEqual(tap.up(at: at(0, 0), time: t0 + 0.08), [], "a tap: nothing (the tap goes on)")
        XCTAssertEqual(tap.phase, .failed)

        var late = waiting()
        XCTAssertEqual(late.up(at: at(0, 0), time: t0 + 0.3), [.armed(slab), .settled(slab)])
    }

    /// Row 7: released at 44 pt up, or at 22 pt up moving up at 500 pt/s or more, the slab flips; 43.9 pt slowly, or 22 pt at
    /// 400 pt/s, it sits down. The velocity is the last move's.
    func testReleasedFarOrFastFlips() {
        var far = tilting()
        XCTAssertEqual(far.move(to: at(0, -44), time: t0 + 0.5), [.tilted(slab, progress: 1)])
        XCTAssertEqual(far.up(at: at(0, -44), time: t0 + 0.6), [.flipped(slab)])

        var short = tilting()
        _ = short.move(to: at(0, -43.9), time: t0 + 0.6)
        XCTAssertEqual(short.up(at: at(0, -43.9), time: t0 + 0.7), [.settled(slab)])

        var fast = tilting()
        _ = fast.move(to: at(0, -22), time: t0 + 0.32)   // 12 pt in 0.02 s: 600 pt/s up
        XCTAssertEqual(fast.velocity.dy, -600, accuracy: 0.5)
        XCTAssertEqual(fast.up(at: at(0, -22), time: t0 + 0.32), [.flipped(slab)])

        var slow = tilting()
        _ = slow.move(to: at(0, -22), time: t0 + 0.33)   // 12 pt in 0.03 s: 400 pt/s up
        XCTAssertEqual(slow.up(at: at(0, -22), time: t0 + 0.33), [.settled(slab)])
    }

    /// Row 7 as UIKit hands a flick over: the lift-off repeats the last moved point a few ms later. It adds no sample, so the
    /// release velocity stays the last move's (600 pt/s flips, 400 pt/s sits down); a lift-off that moved is the last bit's own
    /// velocity; a finger that rested longer than `restBeforeLift` before it lifted has none (30 pt up, rested: sits down).
    func testALiftOffRepeatingTheLastPointKeepsTheFlick() {
        var fast = tilting()
        _ = fast.move(to: at(0, -22), time: t0 + 0.32)   // 600 pt/s up
        XCTAssertEqual(fast.up(at: at(0, -22), time: t0 + 0.328), [.flipped(slab)], "8 ms later at the same point")
        XCTAssertEqual(fast.velocity.dy, -600, accuracy: 0.5)

        var slow = tilting()
        _ = slow.move(to: at(0, -22), time: t0 + 0.33)   // 400 pt/s up
        XCTAssertEqual(slow.up(at: at(0, -22), time: t0 + 0.338), [.settled(slab)])

        var on = tilting()
        _ = on.move(to: at(0, -22), time: t0 + 0.32)
        XCTAssertEqual(on.up(at: at(0, -27), time: t0 + 0.328), [.flipped(slab)], "5 pt more in 8 ms: 625 pt/s")
        var off = tilting()
        _ = off.move(to: at(0, -22), time: t0 + 0.32)
        XCTAssertEqual(off.up(at: at(0, -23), time: t0 + 0.34), [.settled(slab)], "1 pt more in 20 ms: 50 pt/s, its own")

        var rested = tilting()
        _ = rested.move(to: at(0, -30), time: t0 + 0.32)  // 1000 pt/s up
        XCTAssertEqual(rested.up(at: at(0, -30), time: t0 + 0.40), [.settled(slab)], "rested 80 ms: no flick")
        XCTAssertEqual(rested.velocity, .zero)
        XCTAssertEqual(ReliefLiftTracker.liftOffStill, 0.5)
        XCTAssertEqual(ReliefLiftTracker.restBeforeLift, 0.05)
    }

    /// Row 5 by the touches' own times (a late press timer): at or after 1.5's press time a finger not yet tilting fails before
    /// anything else — an armed slab goes back (`.cancelled(.pressTime)`) and never tilts, a waiting finger fails with nothing
    /// sent; a tilt begun before it goes on. The press time is the one the finger came down with (`EventPress.duration`).
    func testThePressTimeByTheTouchesOwnTimes() {
        var late = armed()
        XCTAssertEqual(late.move(to: at(0, -12), time: t0 + 0.6), [.cancelled(.pressTime)], "up 12 pt at 0.6 s, no timer yet")
        XCTAssertEqual(late.phase, .failed)
        var lifted = armed()
        XCTAssertEqual(lifted.up(at: at(0, 0), time: t0 + 0.6), [.cancelled(.pressTime)], "held and lifted at 0.6 s")
        var timer = armed()
        XCTAssertEqual(timer.time(t0 + 0.5), [.cancelled(.pressTime)], "the arm's timer itself at the press time")
        var waiting = waiting()
        XCTAssertEqual(waiting.move(to: at(0, -3), time: t0 + 0.55), [], "never armed: nothing sent")
        XCTAssertEqual(waiting.phase, .failed)

        var before = armed()
        XCTAssertEqual(before.move(to: at(0, -12), time: t0 + 0.499), [.tilted(slab, progress: 12 / 44)])
        XCTAssertEqual(before.move(to: at(0, -22), time: t0 + 0.6), [.tilted(slab, progress: 0.5)], "a tilt goes on")
        var edge = armed()
        XCTAssertEqual(edge.move(to: at(0, -12), time: t0 + 0.5), [.cancelled(.pressTime)], "at 0.5 s the press")

        var finger = ReliefLiftTracker()
        finger.down(on: slab, at: origin, time: t0, pencilDown: false, sincePencilUp: nil, pressDuration: 0.7)
        _ = finger.time(t0 + 0.25)
        XCTAssertEqual(finger.move(to: at(0, -12), time: t0 + 0.6), [.tilted(slab, progress: 12 / 44)], "its own press time")
        XCTAssertEqual(ReliefLiftTracker().pressDuration, EventPress.duration)
        XCTAssertEqual(EventPress.duration, 0.5)
    }

    /// Row 8: a second finger, the Pencil or a palm springs a tilt back (`.cancelled(reason)`, the Kit's `.settled`) and ends an
    /// armed slab; a finger not yet armed fails silently. Nothing more is sent after.
    func testASecondFingerThePencilOrAPalmSpringsBack() {
        for reason in [ReliefLiftEvent.Cancel.secondFinger, .pencil, .palm] {
            var tilt = tilting()
            XCTAssertEqual(tilt.cancel(reason), [.cancelled(reason)])
            XCTAssertEqual(tilt.phase, .settled)
            XCTAssertEqual(tilt.move(to: at(0, -50), time: t0 + 0.5), [])
            XCTAssertEqual(tilt.up(at: at(0, -50), time: t0 + 0.6), [], "no flip after it sprang back")
            var arm = armed()
            XCTAssertEqual(arm.cancel(reason), [.cancelled(reason)])
            XCTAssertEqual(arm.phase, .failed)
            var wait = waiting()
            XCTAssertEqual(wait.cancel(reason), [])
            XCTAssertEqual(wait.phase, .failed)
        }
    }

    /// §3.3: while the Pencil touches and for 1.5 s after it lifted, hold then up does not begin (a writing hand never flips a slab).
    func testThePencilKeepsItFromStarting() {
        var down = waiting(pencilDown: true)
        XCTAssertEqual(down.phase, .failed)
        XCTAssertEqual(down.time(t0 + 0.3), [])
        XCTAssertEqual(down.move(to: at(0, -30), time: t0 + 0.35), [])
        XCTAssertEqual(waiting(since: 1.49).phase, .failed, "1.49 s after the Pencil lifted")
        XCTAssertEqual(waiting(since: 1.5).phase, .waiting, "1.5 s after")
        XCTAssertEqual(waiting(since: nil).phase, .waiting, "no Pencil yet")
        XCTAssertEqual(ReliefNumbers.liftPencilQuiet, 1.5)
    }

    /// The promise: over many mixed sequences of steps, every `.armed` is followed by exactly one end (`.flipped`, `.settled`,
    /// `.cancelled`), a tilt comes only between them, and nothing comes before an `.armed` or after its end.
    func testEveryArmHasExactlyOneEnd() {
        var seed: UInt64 = 0x1_8_2
        func next(_ n: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(n))
        }
        var arms = 0
        for _ in 0..<600 {
            var tracker = ReliefLiftTracker()
            tracker.down(on: slab, at: origin, time: t0, pencilDown: next(10) == 0, sincePencilUp: next(4) == 0 ? 1.0 : nil)
            var events: [ReliefLiftEvent] = []
            var time = t0
            for _ in 0..<(1 + next(8)) {
                time += Double(next(20)) * 0.02
                let point = at(CGFloat(next(31) - 15), CGFloat(next(81) - 60))
                switch next(7) {
                case 0: events += tracker.time(time)
                case 1, 2: events += tracker.move(to: point, time: time)
                case 3: events += tracker.up(at: point, time: time)
                case 4: events += tracker.pressTime()
                case 5: events += tracker.cancel([.secondFinger, .pencil, .palm, .sheet][next(4)])
                default: if let owed = tracker.detach() { events.append(owed) }
                }
            }
            if tracker.isActive, let owed = tracker.detach() { events.append(owed) }
            var open = false
            var ended = false
            for event in events {
                switch event {
                case .armed:
                    XCTAssertFalse(open || ended, "one arm per finger: \(events)")
                    open = true
                case .tilted:
                    XCTAssertTrue(open, "a tilt only between the arm and its end: \(events)")
                case .flipped, .settled, .cancelled:
                    XCTAssertTrue(open, "an end only after an arm: \(events)")
                    open = false
                    ended = true
                }
            }
            XCTAssertFalse(open, "the arm ended: \(events)")
            if ended { arms += 1 }
        }
        XCTAssertGreaterThan(arms, 30, "the sequences reach the arm often enough")
    }

    /// R8-9: the canvas leaving owes the end of an arm as `.cancelled(.window)` and empties the state; nothing owed, nothing sent.
    func testDetachOwesTheWindow() {
        var tracker = tilting()
        XCTAssertEqual(tracker.detach(), .cancelled(.window))
        XCTAssertEqual(tracker.phase, .idle)
        XCTAssertNil(tracker.slab)
        XCTAssertNil(tracker.detach())
        var tap = waiting()
        XCTAssertNil(tap.detach())
    }

    // MARK: The canvas (R8-1..R8-9)

    /// What the canvas told its owner.
    private final class Log {
        var lifts: [ReliefLiftEvent] = []
        var asked: [(point: CGPoint, zoom: CGFloat)] = []
        var now = Date(timeIntervalSince1970: 1_790_000_000)
        var slabs: [ReliefSlab] = []
    }

    private struct Options {
        var tool = CanvasTool.ink(InkPresets.defaultPen)
        var mode = ReliefLiftMode.on
        var selection: CGRect?
        var relief: ReliefStyle?
        var readOnly = false
        /// Leave the four declarations at their defaults (the screen without `.withRelief(…)`).
        var defaults = false
    }

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let log: Log
        let layout: any PageLayout
        let paper: PaperContent
        var canvas: PKCanvasView { container.canvasView }
        var lift: ReliefLiftRecognizer { coordinator.reliefLiftRecognizer }
        var zoom: CGFloat { max(container.canvasView.zoomScale, 0.0001) }
        func content(_ paper: CGPoint) -> CGPoint { CGPoint(x: paper.x * zoom, y: paper.y * zoom) }
    }

    /// A touch with a type, a size, a time and a place that the test moves (`point` in `space`'s coordinates).
    private final class StandInTouch: UITouch {
        let kind: UITouch.TouchType
        var radius: CGFloat
        var point: CGPoint
        var time: TimeInterval
        weak var space: UIView?

        init(_ kind: UITouch.TouchType = .direct, radius: CGFloat = 10, at point: CGPoint, time: TimeInterval, in space: UIView?) {
            self.kind = kind
            self.radius = radius
            self.point = point
            self.time = time
            self.space = space
            super.init()
        }

        override var type: UITouch.TouchType { kind }
        override var majorRadius: CGFloat { radius }
        override var phase: UITouch.Phase { .began }
        override var timestamp: TimeInterval { time }

        override func location(in view: UIView?) -> CGPoint {
            guard let space else { return point }
            return space.convert(point, to: view)
        }

        override func preciseLocation(in view: UIView?) -> CGPoint {
            location(in: view)
        }
    }

    private final class StandInEvent: UIEvent {
        /// The event's touches (`allTouches`); nil as a plain event.
        var all: Set<UITouch>?
        override var allTouches: Set<UITouch>? { all }
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { nil }
    }

    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var today: Date { wednesday.startOfDay().addingTimeInterval(10 * 3600) }

    /// The week of 10/5: 1400 × 1920 lu.
    private func makeWeek() -> (layout: WeekPageLayout, paper: PaperContent) {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: today))
        return (layout, .week(WeekPaperContent(layout: layout)))
    }

    /// The canvas as the screen builds it; the four declarations set as `.withRelief(…)` would (on the struct value), unless
    /// `defaults`.
    private func makeView(layout: any PageLayout, paper: PaperContent, log: Log, _ o: Options) -> InkCanvasView {
        var view = InkCanvasView(
            layout: layout,
            paper: paper,
            tool: o.tool,
            allowFinger: false,
            page: .constant(InkPage.empty(pageId: layout.pageId)),
            initialScrollY: 0,
            onTap: { _, _ in },
            onInkBoundsChanged: {},
            undoTrigger: 0,
            redoTrigger: 0,
            readOnly: o.readOnly,
            clock: { log.now },
            eventPressMode: .on(duration: EventPress.duration, edgeInsets: .zero),
            eventSelection: o.selection
        )
        guard !o.defaults else { return view }
        view.paperRelief = o.relief
        view.reliefSlabAt = { point, zoom in
            log.asked.append((point, zoom))
            return log.slabs.first { $0.paperRect.contains(point) }
        }
        view.reliefLiftMode = o.mode
        view.onReliefLift = { log.lifts.append($0) }
        return view
    }

    /// A one-page canvas wired as `makeUIView` wires it, with SwiftUI's first `updateUIView`, laid out once and settled.
    private func makeRig(_ o: Options = Options()) async -> Rig {
        let (layout, paper) = makeWeek()
        let log = Log()
        log.slabs = [slab]
        let view = makeView(layout: layout, paper: paper, log: log, o)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: paper))
        coordinator.attach(container)
        coordinator.update(from: view)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await settle()
        log.lifts.removeAll()
        log.asked.removeAll()
        return Rig(coordinator: coordinator, container: container, log: log, layout: layout, paper: paper)
    }

    private func update(_ rig: Rig, _ o: Options) {
        rig.coordinator.update(from: makeView(layout: rig.layout, paper: rig.paper, log: rig.log, o))
    }

    private func settle(_ turns: Int = 24) async {
        for _ in 0..<turns {
            await Task.yield()
        }
    }

    /// A finger on the slab's middle (or `paper`), at the touch time 100 s, the recogniser's clock pinned there.
    private func touchDown(_ rig: Rig, paper: CGPoint? = nil, radius: CGFloat = 10) -> StandInTouch {
        let point = paper ?? CGPoint(x: slab.paperRect.midX, y: slab.paperRect.midY)
        let touch = StandInTouch(radius: radius, at: rig.content(point), time: t0, in: rig.canvas)
        let armAt = t0 + ReliefNumbers.armDelay
        rig.lift.uptime = { armAt }
        rig.lift.touchesBegan([touch], with: StandInEvent())
        return touch
    }

    /// R8-1: without `.withRelief(…)` the four declarations keep 1.7's canvas — no relief on the paper, today's desk, hold then up
    /// off (the recogniser is on the canvas, disabled), no slab asked.
    func testTheDeclarationsDefaultToTheCanvasOf17() async {
        var o = Options()
        o.defaults = true
        let rig = await makeRig(o)
        let view = makeView(layout: rig.layout, paper: rig.paper, log: rig.log, o)
        XCTAssertNil(view.paperRelief)
        XCTAssertEqual(view.reliefLiftMode, .off)
        XCTAssertNil(view.reliefSlabAt(CGPoint(x: 375, y: 840), 1))
        XCTAssertNil(rig.container.paperView.relief)
        for style in [UIUserInterfaceStyle.light, .dark] {
            XCTAssertEqual(rig.container.backgroundColor?.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)),
                           InkCanvasContainerView.deskColor.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)))
        }
        XCTAssertTrue(rig.lift.view === rig.canvas, "on the canvas, as the press")
        XCTAssertFalse(rig.lift.isEnabled)
        XCTAssertTrue(rig.lift.delegate === rig.coordinator)
    }

    /// R8-3, R8-4, §3.3: fingers only, no touch delayed or cancelled, and only the canvas's own pan waits for it — not the pinch,
    /// PencilKit's drawing recogniser, the taps, 1.5's press or drag, or another pan.
    func testFingersOnlyAndOnlyThePaperWaits() async {
        let rig = await makeRig()
        let lift = rig.lift
        let c = rig.coordinator
        XCTAssertEqual(lift.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)])
        XCTAssertFalse(lift.cancelsTouchesInView)
        XCTAssertFalse(lift.delaysTouchesBegan)
        XCTAssertFalse(lift.delaysTouchesEnded)
        XCTAssertTrue(lift.shouldBeRequiredToFail(by: rig.canvas.panGestureRecognizer), "the paper's scroll waits")
        let others: [UIGestureRecognizer] = [
            rig.canvas.pinchGestureRecognizer!, rig.canvas.drawingGestureRecognizer, c.tapRecognizer, c.doubleTapRecognizer,
            c.eventPressRecognizer, c.eventSelectionPan, c.touchObserver, UIPanGestureRecognizer(),
        ]
        for other in others {
            XCTAssertFalse(lift.shouldBeRequiredToFail(by: other), "\(type(of: other)) does not wait")
        }
        let loose = ReliefLiftRecognizer(target: nil, action: nil)
        XCTAssertFalse(loose.shouldBeRequiredToFail(by: rig.canvas.panGestureRecognizer), "off the canvas nothing waits")
        // PencilKit's own taps and long presses inside the canvas (its menu 「すべてを選択」「空白を挿入」), as for 1.5's press; none outside it.
        let inside = UIView(), outside = UIView()
        rig.canvas.addSubview(inside)
        rig.container.addSubview(outside)
        for own in [UITapGestureRecognizer(), UILongPressGestureRecognizer()] {
            inside.addGestureRecognizer(own)
            XCTAssertTrue(lift.shouldBeRequiredToFail(by: own), "\(type(of: own)) inside waits")
            outside.addGestureRecognizer(own)
            XCTAssertFalse(lift.shouldBeRequiredToFail(by: own), "\(type(of: own)) outside does not")
        }
    }

    /// A finger that lifts from its slab without moving is the slab's: hold then up ends with that lift, a tap's or a hold's, tells the
    /// screen nothing more, and stops PencilKit's own taps alone. Off the slabs, after a move, for a palm or at the press's time it fails.
    func testALiftFromTheSlabStopsPencilKitsTapAlone() async {
        for (what, paper, dx, seconds, radius, ends) in [
            ("a tap", nil, 3, 0.08, 10, true), ("a tap at the arm's edge", nil, 0, ReliefNumbers.armDelay - 0.01, 10, true),
            ("held and let go", nil, 2, 0.4, 10, true), ("off the slabs", CGPoint(x: 700, y: 800), 0, 0.08, 10, false),
            ("lifted away", nil, ReliefNumbers.earlyFailDistance, 0.08, 10, false), ("a palm", nil, 0, 0.08, 93.9, false),
            ("at the press's time", nil, 0, EventPress.duration, 10, false),
        ] as [(String, CGPoint?, CGFloat, TimeInterval, CGFloat, Bool)] {
            let rig = await makeRig()
            let lift = rig.lift, c = rig.coordinator, inside = UIView(), menu = UITapGestureRecognizer(), press = UILongPressGestureRecognizer()
            lift.sleep = { _ in try? await Task.sleep(for: .seconds(3600)) }
            rig.canvas.addSubview(inside)
            for own in [menu, press] { inside.addGestureRecognizer(own) }
            let touch = StandInTouch(radius: radius, at: rig.content(paper ?? CGPoint(x: slab.paperRect.midX, y: slab.paperRect.midY)), time: t0, in: rig.canvas)
            lift.touchesBegan([touch], with: StandInEvent())
            touch.point.x += dx
            touch.time = t0 + seconds
            lift.touchesEnded([touch], with: StandInEvent())
            // One that failed is reset at once here (`.possible`).
            XCTAssertEqual(lift.state == .ended, ends, what)
            XCTAssertEqual(lift.takesLift, ends, what)
            if ends {
                let stopped = [menu, press, c.tapRecognizer, c.doubleTapRecognizer, c.eventPressRecognizer, c.touchObserver, rig.canvas.panGestureRecognizer,
                               rig.canvas.drawingGestureRecognizer].map { lift.canPrevent($0) }
                XCTAssertEqual(stopped, [true, true] + Array(repeating: false, count: 6), "\(what): PencilKit's tap and long press alone")
            }
            XCTAssertEqual(rig.log.lifts, what == "held and let go" ? [.armed(slab), .settled(slab)] : [], what)
            lift.reset()
            XCTAssertFalse(lift.takesLift, what)
            withExtendedLifetime(touch) {}
        }
    }

    /// R8-6: with 1.5's press, the taps, the touch observer and the two watchers it runs alongside; with the canvas's pan and pinch,
    /// PencilKit's drawing recogniser, the selected event's drag and the lasso's finger it does not (both orders). The answers of the
    /// pairs without it stay as they were.
    func testTheDelegatePairsHoldThenUp() async {
        let rig = await makeRig()
        let c = rig.coordinator
        let lift = rig.lift
        let together: [UIGestureRecognizer] = [
            c.eventPressRecognizer, c.tapRecognizer, c.doubleTapRecognizer, c.touchObserver, c.pencilOverlayRecognizer,
            c.blockedInputRecognizer,
        ]
        for other in together {
            XCTAssertTrue(c.gestureRecognizer(lift, shouldRecognizeSimultaneouslyWith: other), "with \(type(of: other))")
            XCTAssertTrue(c.gestureRecognizer(other, shouldRecognizeSimultaneouslyWith: lift), "\(type(of: other)) with it")
        }
        let apart: [UIGestureRecognizer] = [
            rig.canvas.panGestureRecognizer, rig.canvas.pinchGestureRecognizer!, rig.canvas.drawingGestureRecognizer,
            c.eventSelectionPan, c.fingerRecognizer, lift,
        ]
        for other in apart {
            XCTAssertFalse(c.gestureRecognizer(lift, shouldRecognizeSimultaneouslyWith: other), "not with \(type(of: other))")
            XCTAssertFalse(c.gestureRecognizer(other, shouldRecognizeSimultaneouslyWith: lift), "\(type(of: other)) not with it")
        }
        let drawing = rig.canvas.drawingGestureRecognizer
        XCTAssertTrue(c.gestureRecognizer(c.tapRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertFalse(c.gestureRecognizer(c.tapRecognizer, shouldRecognizeSimultaneouslyWith: rig.canvas.panGestureRecognizer))
        XCTAssertTrue(c.gestureRecognizer(c.eventPressRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertFalse(c.gestureRecognizer(c.eventPressRecognizer, shouldRecognizeSimultaneouslyWith: c.tapRecognizer))
        XCTAssertTrue(c.gestureRecognizer(c.touchObserver, shouldRecognizeSimultaneouslyWith: rig.canvas.panGestureRecognizer))
        XCTAssertNil(ReliefLift.together(c.tapRecognizer, drawing, lift: lift, alongside: together, canvas: rig.canvas))
    }

    /// R8-5: on while the screen has it on, with the pen or the marker and nothing selected; off with the lasso, the 予定 tool, the
    /// eraser, a selected event, and when the screen hands `.off`. Read only keeps it on (R8-5 lists no read-only rule; the Pencil's
    /// rule keeps a writing hand out).
    func testTheCanvasTurnsItOnAndOff() async {
        let rig = await makeRig()
        XCTAssertTrue(rig.lift.isEnabled, "the pen, the screen's on")
        let box = slab.paperRect
        let cases: [(String, (inout Options) -> Void, Bool)] = [
            ("the lasso", { $0.tool = .lasso }, false),
            ("the 予定 tool", { $0.tool = .eventRect }, false),
            ("the eraser", { $0.tool = .eraser }, false),
            ("the marker", { $0.tool = .ink(InkPresets.defaultMarker) }, true),
            ("a selected event", { $0.selection = box }, false),
            ("the screen's off", { $0.mode = .off }, false),
            ("read only", { $0.readOnly = true }, true),
            ("the pen again", { _ in }, true),
        ]
        for (name, change, on) in cases {
            var o = Options()
            change(&o)
            update(rig, o)
            XCTAssertEqual(rig.lift.isEnabled, on, name)
        }
    }

    /// `touchesBegan`: where there is no slab, with another touch, a palm, the Pencil on the paper or lifted less than 1.5 s ago the
    /// recogniser fails at once (the scroll does not wait); a finger alone on a slab is taken, the slab asked at the paper's point.
    /// (Off a window UIKit keeps a recogniser's `state` as it was, so these tests read the finger it keeps and its state instead.)
    func testATouchComingDownOnASlab() async {
        let off = await makeRig()
        _ = touchDown(off, paper: CGPoint(x: 700, y: 300))
        XCTAssertNil(off.lift.liftTouch, "no slab")
        XCTAssertEqual(off.lift.tracker.phase, .idle)

        let palm = await makeRig()
        _ = touchDown(palm, radius: 120)
        XCTAssertNil(palm.lift.liftTouch, "a palm")
        XCTAssertEqual(palm.lift.tracker.phase, .idle)

        let pencil = await makeRig()
        pencil.coordinator.touchObserved(.down(.pencil))
        _ = touchDown(pencil)
        XCTAssertNil(pencil.lift.liftTouch, "the Pencil on the paper")
        XCTAssertEqual(pencil.lift.tracker.phase, .failed)

        let recent = await makeRig()
        recent.coordinator.touchObserved(.down(.pencil))
        recent.coordinator.touchObserved(.up(.pencil))
        recent.log.now = recent.log.now.addingTimeInterval(1.0)
        _ = touchDown(recent)
        XCTAssertNil(recent.lift.liftTouch, "1.0 s after the Pencil lifted")
        XCTAssertEqual(recent.lift.tracker.phase, .failed)

        let later = await makeRig()
        later.coordinator.touchObserved(.down(.pencil))
        later.coordinator.touchObserved(.up(.pencil))
        later.log.now = later.log.now.addingTimeInterval(1.6)
        let finger = touchDown(later)
        XCTAssertTrue(later.lift.liftTouch === finger, "1.6 s after: taken")
        XCTAssertEqual(later.lift.tracker.phase, .waiting)
        XCTAssertEqual(later.lift.tracker.slab, slab)
        let asked = try? XCTUnwrap(later.log.asked.last)
        XCTAssertEqual(asked?.point.x ?? 0, slab.paperRect.midX, accuracy: 0.01)
        XCTAssertEqual(asked?.point.y ?? 0, slab.paperRect.midY, accuracy: 0.01)
        XCTAssertEqual(asked?.zoom ?? 0, later.zoom, accuracy: 0.0001)
        XCTAssertEqual(later.log.lifts, [])
    }

    /// What the finger did reaches the screen: the arm, then 10 pt down after it — the slab back, the recogniser failed to the
    /// scroll; on another canvas the arm, then up 10 pt — the tilt, begun only while alone and not a palm (R8-7).
    func testWhatTheFingerDidReachesTheScreen() async {
        let rig = await makeRig()
        let finger = touchDown(rig)
        XCTAssertFalse(rig.coordinator.gestureRecognizerShouldBegin(rig.lift), "waiting: it may not begin (R8-7)")
        rig.lift.armTimeReached()
        XCTAssertEqual(rig.log.lifts, [.armed(slab)])
        finger.point.y += 10   // screen points: the canvas's content points are the screen's
        finger.time = t0 + 0.3
        rig.lift.touchesMoved([finger], with: StandInEvent())
        XCTAssertEqual(rig.log.lifts, [.armed(slab), .cancelled(.moved)])
        XCTAssertEqual(rig.lift.tracker.phase, .failed)

        let up = await makeRig()
        up.coordinator.touchObserved(.down(.direct))
        let upFinger = touchDown(up)
        up.lift.armTimeReached()
        XCTAssertEqual(up.lift.tracker.phase, .armed)
        XCTAssertFalse(up.lift.mayBegin(otherTouches: 0), "armed, not tilting")
        upFinger.point.y -= 10
        upFinger.time = t0 + 0.3
        var tracker = up.lift.tracker
        XCTAssertEqual(tracker.move(to: upFinger.location(in: nil), time: upFinger.time), [.tilted(slab, progress: 10 / 44)])
        XCTAssertTrue(tracker.mayBegin)
        withExtendedLifetime([finger, upFinger]) {}
    }

    /// R8-7 asked of the recogniser in its tilt: alone and finger-sized it may begin; another touch on the paper or the finger
    /// grown to a palm stops it.
    func testItBeginsOnlyAloneAndFingerSized() async {
        let rig = await makeRig()
        let finger = touchDown(rig)
        rig.lift.armTimeReached()
        finger.point.y -= 12
        finger.time = t0 + 0.3
        rig.lift.touchesMoved([finger], with: StandInEvent())
        XCTAssertEqual(rig.log.lifts.first, .armed(slab))
        if case .tilted = rig.log.lifts.dropFirst().first {} else { XCTFail("the tilt reached the screen: \(rig.log.lifts)") }
        XCTAssertEqual(rig.log.lifts.count, 2, "begun, not refused: \(rig.log.lifts)")
        XCTAssertTrue(rig.lift.tracker.mayBegin)
        XCTAssertTrue(rig.lift.mayBegin(otherTouches: 0))
        XCTAssertTrue(rig.coordinator.gestureRecognizerShouldBegin(rig.lift), "R8-7: alone, finger-sized, tilting")
        XCTAssertFalse(rig.lift.mayBegin(otherTouches: 1), "another touch on the paper")
        finger.radius = 93.9
        XCTAssertFalse(rig.lift.mayBegin(otherTouches: 0), "a palm now")
        withExtendedLifetime(finger) {}
    }

    /// The ends the canvas starts (R8-5, R8-8, R8-9) and the press time reach the screen once each: the Pencil, a second finger, the
    /// press time, the screen's off (`.sheet`, on the next turn: inside SwiftUI's update), the lasso (`.tool`), the canvas leaving
    /// (`.window`, on the next turn). One canvas per touch sequence.
    func testTheEndsTheCanvasStartsReachTheScreen() async {
        func armedRig() async -> (Rig, StandInTouch) {
            let rig = await makeRig()
            rig.coordinator.touchObserved(.down(.direct))
            let finger = touchDown(rig)
            rig.lift.armTimeReached()
            XCTAssertEqual(rig.log.lifts, [.armed(slab)])
            return (rig, finger)
        }
        var held: [StandInTouch] = []

        let (pencil, f1) = await armedRig()
        held.append(f1)
        pencil.coordinator.touchObserved(.down(.pencil))
        XCTAssertEqual(pencil.log.lifts, [.armed(slab), .cancelled(.pencil)], "the Pencil (R8-8)")
        XCTAssertNil(pencil.lift.liftTouch, "the recogniser was switched off and on")

        let (second, f2) = await armedRig()
        held.append(f2)
        second.coordinator.touchObserved(.down(.direct))
        XCTAssertEqual(second.log.lifts, [.armed(slab), .cancelled(.secondFinger)], "a second finger (R8-8)")

        let (press, f3) = await armedRig()
        held.append(f3)
        press.lift.pressTimeReached()
        XCTAssertEqual(press.log.lifts, [.armed(slab), .cancelled(.pressTime)], "the press time")
        XCTAssertEqual(press.lift.tracker.phase, .failed)

        let (sheet, f4) = await armedRig()
        held.append(f4)
        var off = Options()
        off.mode = .off
        update(sheet, off)
        XCTAssertEqual(sheet.log.lifts, [.armed(slab)], "inside SwiftUI's update nothing is sent")
        await settle()
        XCTAssertEqual(sheet.log.lifts, [.armed(slab), .cancelled(.sheet)], "the screen's off (R8-5), on the next turn")
        XCTAssertFalse(sheet.lift.isEnabled)

        let (tool, f5) = await armedRig()
        held.append(f5)
        var lasso = Options()
        lasso.tool = .lasso
        update(tool, lasso)
        await settle()
        XCTAssertEqual(tool.log.lifts, [.armed(slab), .cancelled(.tool)], "the lasso (R8-5)")

        let (window, f6) = await armedRig()
        held.append(f6)
        window.coordinator.detach()
        XCTAssertEqual(window.log.lifts, [.armed(slab)])
        await settle()
        XCTAssertEqual(window.log.lifts, [.armed(slab), .cancelled(.window)], "the canvas left (R8-9), on the next turn")
        XCTAssertEqual(window.lift.tracker.phase, .idle, "the finger's state emptied")
        window.lift.pressTimeReached()
        await settle()
        XCTAssertEqual(window.log.lifts.count, 2, "nothing after")
        withExtendedLifetime(held) {}
    }

    /// The recogniser's own lift-off (`touchesEnded`, the one way `.flipped` and `.settled` reach the screen): tilted 50 pt up and
    /// let go, the slab flips; held past the arm and let go, it sits down; let go before the arm, nothing is sent (the tap goes on).
    func testTheReleaseThroughTheRecogniser() async {
        let far = await makeRig()
        let f1 = touchDown(far)
        far.lift.armTimeReached()
        f1.point.y -= 10
        f1.time = t0 + 0.30
        far.lift.touchesMoved([f1], with: StandInEvent())
        f1.point.y -= 40
        f1.time = t0 + 0.40
        far.lift.touchesMoved([f1], with: StandInEvent())
        f1.time = t0 + 0.45
        far.lift.touchesEnded([f1], with: StandInEvent())
        XCTAssertEqual(far.log.lifts.first, .armed(slab))
        XCTAssertEqual(far.log.lifts.last, .flipped(slab), "\(far.log.lifts)")
        XCTAssertEqual(far.lift.tracker.phase, .flipped)

        let held = await makeRig()
        let f2 = touchDown(held)
        held.lift.armTimeReached()
        f2.time = t0 + 0.4
        held.lift.touchesEnded([f2], with: StandInEvent())
        XCTAssertEqual(held.log.lifts, [.armed(slab), .settled(slab)])

        let tap = await makeRig()
        let f3 = touchDown(tap)
        f3.time = t0 + 0.08
        tap.lift.touchesEnded([f3], with: StandInEvent())
        XCTAssertEqual(tap.log.lifts, [], "a tap: nothing")
        XCTAssertEqual(tap.lift.tracker.phase, .failed)
        withExtendedLifetime([f1, f2, f3]) {}
    }

    /// The recogniser's own palm rule while the finger moves (§3.3 row 8): a tilting finger grown to a palm springs the slab back
    /// (`.cancelled(.palm)`), and nothing comes after it, not even at the lift-off.
    func testAPalmDuringTheMoveSpringsBack() async {
        let rig = await makeRig()
        let finger = touchDown(rig)
        rig.lift.armTimeReached()
        finger.point.y -= 12
        finger.time = t0 + 0.30
        rig.lift.touchesMoved([finger], with: StandInEvent())
        finger.radius = 120
        finger.point.y -= 8
        finger.time = t0 + 0.32
        rig.lift.touchesMoved([finger], with: StandInEvent())
        XCTAssertEqual(rig.log.lifts.count, 3, "\(rig.log.lifts)")
        XCTAssertEqual(rig.log.lifts.last, .cancelled(.palm))
        finger.radius = 10
        finger.point.y -= 40
        finger.time = t0 + 0.4
        rig.lift.touchesEnded([finger], with: StandInEvent())
        XCTAssertEqual(rig.log.lifts.count, 3, "nothing after the palm: \(rig.log.lifts)")
        withExtendedLifetime(finger) {}
    }

    /// `touchesBegan` with another touch already on the glass (a finger or the Pencil, in the event's touches): the recogniser takes
    /// nothing (§3.3, R8-7). The same finger alone is taken.
    func testAnotherTouchAtTheTouchDownIsNotTaken() async {
        let middle = CGPoint(x: slab.paperRect.midX, y: slab.paperRect.midY)
        for kind in [UITouch.TouchType.direct, .pencil] {
            let rig = await makeRig()
            rig.lift.uptime = { [t0] in t0 + ReliefNumbers.armDelay }
            let finger = StandInTouch(at: rig.content(middle), time: t0, in: rig.canvas)
            let other = StandInTouch(kind, at: rig.content(CGPoint(x: 100, y: 100)), time: t0 - 0.2, in: rig.canvas)
            let event = StandInEvent()
            event.all = [finger, other]
            rig.lift.touchesBegan([finger], with: event)
            XCTAssertNil(rig.lift.liftTouch, "another \(kind == .pencil ? "Pencil" : "finger") on the glass")
            XCTAssertEqual(rig.lift.tracker.phase, .idle)
            withExtendedLifetime([finger, other]) {}
        }
        let alone = await makeRig()
        alone.lift.uptime = { [t0] in t0 + ReliefNumbers.armDelay }
        let finger = StandInTouch(at: alone.content(middle), time: t0, in: alone.canvas)
        let event = StandInEvent()
        event.all = [finger]
        alone.lift.touchesBegan([finger], with: event)
        XCTAssertTrue(alone.lift.liftTouch === finger, "alone: taken")
        withExtendedLifetime(finger) {}
    }

    /// UIKit cancelling the touch (`touchesCancelled`: the app went away, a system gesture) ends an armed slab exactly once
    /// (`.cancelled(.inactive)`; the reset after it finds nothing owed); before the arm it sends nothing.
    func testUIKitCancellingTheTouchEndsItOnce() async {
        let rig = await makeRig()
        let finger = touchDown(rig)
        rig.lift.armTimeReached()
        rig.lift.touchesCancelled([finger], with: StandInEvent())
        XCTAssertEqual(rig.log.lifts, [.armed(slab), .cancelled(.inactive)])
        rig.lift.reset()
        XCTAssertEqual(rig.log.lifts.count, 2, "the reset finds nothing owed")

        let early = await makeRig()
        let g = touchDown(early)
        early.lift.touchesCancelled([g], with: StandInEvent())
        XCTAssertEqual(early.log.lifts, [])
        withExtendedLifetime([finger, g]) {}
    }

    /// The recogniser's timers count the arm and 1.5's press time from the touch's own time (`UITouch.timestamp`): the finger came
    /// down 10 ms before the recogniser saw it and the arm woke 50 ms late, and the press still comes at 0.5 s from the touch —
    /// the waits asked are 0.24 s and 0.20 s, not 0.25 s twice — and reaches the screen once.
    func testTheTimersCountFromTheTouchsOwnTime() async {
        let rig = await makeRig()
        final class Clock { var now: TimeInterval = 0; var asked: [TimeInterval] = [] }
        let clock = Clock()
        clock.now = t0 + 0.01
        rig.lift.uptime = { clock.now }
        rig.lift.sleep = { seconds in
            clock.asked.append(seconds)
            clock.now += seconds + 0.05
        }
        let finger = StandInTouch(at: rig.content(CGPoint(x: slab.paperRect.midX, y: slab.paperRect.midY)), time: t0, in: rig.canvas)
        rig.lift.touchesBegan([finger], with: StandInEvent())
        for _ in 0..<400 where rig.log.lifts.count < 2 {
            try? await Task.sleep(for: .milliseconds(5))
        }
        XCTAssertEqual(clock.asked.count, 2, "\(clock.asked)")
        XCTAssertEqual(clock.asked.first ?? 0, 0.24, accuracy: 0.000_1, "the arm: 0.25 s from the touch")
        XCTAssertEqual(clock.asked.last ?? 0, 0.20, accuracy: 0.000_1, "the press: 0.5 s from the touch, not 0.25 s after the arm")
        XCTAssertEqual(rig.log.lifts, [.armed(slab), .cancelled(.pressTime)])
        withExtendedLifetime(finger) {}
    }

    /// §3.3 row 5 through the recogniser: held still past 1.5's press time with the press timer not yet run, then up 12 pt — no
    /// tilt; the slab goes back and the recogniser fails (the long press goes on). Row 7 through it: a flick whose lift-off repeats
    /// the last point 8 ms later flips.
    func testThePressTimeAndTheFlickThroughTheRecogniser() async {
        let held = await makeRig()
        let f1 = touchDown(held)
        held.lift.armTimeReached()
        f1.point.y -= 12
        f1.time = t0 + 0.6
        held.lift.touchesMoved([f1], with: StandInEvent())
        XCTAssertEqual(held.log.lifts, [.armed(slab), .cancelled(.pressTime)])
        XCTAssertEqual(held.lift.tracker.phase, .failed)

        let flick = await makeRig()
        let f2 = touchDown(flick)
        flick.lift.armTimeReached()
        f2.point.y -= 10
        f2.time = t0 + 0.30
        flick.lift.touchesMoved([f2], with: StandInEvent())
        f2.point.y -= 20   // 1000 pt/s up
        f2.time = t0 + 0.32
        flick.lift.touchesMoved([f2], with: StandInEvent())
        f2.time = t0 + 0.328
        flick.lift.touchesEnded([f2], with: StandInEvent())
        XCTAssertEqual(flick.log.lifts.last, .flipped(slab), "\(flick.log.lifts)")
        withExtendedLifetime([f1, f2]) {}
    }

    /// R8-2: the relief reaches the paper in the update, once per change (`PaperView.relief` redraws once), and goes back to nil.
    func testThePaperTakesTheRelief() async {
        let rig = await makeRig()
        let paperView = rig.container.paperView
        XCTAssertNil(paperView.relief)
        var o = Options()
        o.relief = ReliefStyle(increasedContrast: false, reduceTransparency: false, now: nil, dayLevels: [wednesday: .two])
        let before = paperView.displayRequestCount
        update(rig, o)
        XCTAssertEqual(paperView.relief, o.relief)
        XCTAssertEqual(paperView.displayRequestCount, before + 1, "one redraw")
        update(rig, o)
        XCTAssertEqual(paperView.displayRequestCount, before + 1, "the same value: none")
        update(rig, Options())
        XCTAssertNil(paperView.relief)
        XCTAssertEqual(paperView.displayRequestCount, before + 2, "back to nil: one")
    }
}
