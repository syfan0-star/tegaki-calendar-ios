import Layout
import PencilKit
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.8 (docs/R1_8_CONTRACT.md §2 (the Z rows), §2.1, §3.3, §3.13, §5.1 R8-1..R8-10; 0r-8, 0r-9, 0r-52, 0r-66): hold then up on a
// slab, outside the frozen canvas. The canvas (`Ink/InkCanvasView.swift`, line 1 of the frozen table `DATA_1_1`, re-based once in
// R8) only holds the lines that declare, attach, enable and wire what is here; the types and the rules live in this file, as
// 1.5's `Ink/EventPress.swift`:
// - `ReliefLiftMode`, `ReliefSlab`, `ReliefLiftEvent`: what the canvas takes from the screen and tells it (R8-1). The canvas
//   knows no card and no EventKit: a slab's kind and paper rectangle, a finger's way up.
// - `ReliefLiftTracker`: the finger's state, pure (a table tests it): the Kit's `StopUpTracker` (§3.3's numbers,
//   `ReliefNumbers`, role K) and the promise "an `.armed` is followed by exactly one end".
// - `ReliefLiftRecognizer`: the recogniser on the canvas. The paper's scroll waits for it to fail (`shouldBeRequiredToFail(by:)`,
//   the form of `EventPress.waitsForPress`; the canvas's `require(toFail:)` lines are not touched), and it fails at once where
//   there is no slab, on 6 pt before the arm, and on 10 pt down or sideways after it.
// - `ReliefLift`: the rules the canvas's delegate asks (R8-6), the paper's wait, and the desk's colour with the relief on (R8-10).

// MARK: - What the canvas takes and tells

/// Whether hold then up is on, as the screen decides it (R8-1; the screen hands `.off` with 「指でも書く」 on, while a card or a
/// sheet covers the paper and while an item is selected). The canvas keeps it off itself with the lasso, the 予定 tool, a
/// selection and the eraser (R8-5).
enum ReliefLiftMode: Equatable, Sendable {
    case off
    case on
}

/// A slab under a point (§3.3): the screen's `reliefSlabAt(point, zoom)` answers it from the paper's point (lu; the window's lu
/// on the joined path) at the canvas's zoom. Only 1.8's slabs count — the week's and the day's timed boxes, the month's and the
/// year's days with contents (an item lies on its slab: the slab is answered). nil: no slab, and the recogniser fails at the
/// touch-down, so the scroll begins as before.
struct ReliefSlab: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// A timed box of the week's or the day's grid (its layout id): the event's card.
        case event(String)
        /// A day with contents on the month or the year: the day's card. `pressed`: the event under the finger (a bar, a chip),
        /// nil on the day's empty part.
        case day(DayKey, pressed: String?)
    }

    var kind: Kind
    /// The slab's face on the paper (lu).
    var paperRect: CGRect
}

/// What the finger did on a slab (§3.3). The promise (`ReliefLiftTracker` keeps it): every `.armed` is followed by exactly one end
/// — `.flipped`, `.settled` or `.cancelled(_)` — and `.tilted` comes only between the two. A finger that fails before the arm
/// sends nothing (the scroll, the tap or 1.5's long press go on as before).
enum ReliefLiftEvent: Equatable, Sendable {
    /// Held `ReliefNumbers.armDelay` on the slab: it rises one step (the grab; the iPhone's selection haptic). The paper does not
    /// move under this finger from now on.
    case armed(ReliefSlab)
    /// The finger moved up after the arm: the slab tilts with it. `progress` is the way up to `ReliefNumbers.flipDistance`
    /// (0...1; back toward 0 when the finger goes back down).
    case tilted(ReliefSlab, progress: CGFloat)
    /// Released far or fast enough up: the slab flips open (the card).
    case flipped(ReliefSlab)
    /// Held and let go, moved back, or released short: the slab sits down again and nothing opens (§3.1 17a).
    case settled(ReliefSlab)
    /// It ended without opening (the slab springs back), for this reason.
    case cancelled(Cancel)

    enum Cancel: Equatable, Sendable {
        /// After the arm, `postArmFailDistance` down or sideways: back to the scroll.
        case moved
        /// 1.5's long press reached its time: the press lifts the event (one gesture begins, never two).
        case pressTime
        /// A second finger touched the paper.
        case secondFinger
        /// An Apple Pencil touched the paper.
        case pencil
        /// The touch grew to a palm's size.
        case palm
        /// The canvas refused it as it was about to begin (R8-7: other touches on the paper, a palm-sized finger).
        case refused
        /// Another gesture took the touch, or UIKit cancelled it (the app went to the background, a system gesture).
        case inactive
        /// The screen turned it off (a sheet, a card).
        case sheet
        /// The tool changed (the lasso, the 予定 tool, the eraser) or a selection began.
        case tool
        /// The canvas left the window (`detach()`, R8-9).
        case window
    }
}

// MARK: - The finger's state

/// The finger's state of hold then up (§3.3), pure: the recogniser hands it the slab, the points (the window's coordinates, pt,
/// y down) and the touches' times (`UITouch.timestamp`, s), and sends what it answers. The decisions are the Kit's
/// `StopUpTracker` (role K); here the slab, the release velocity from the last move, 1.5's press time by the touches' own times
/// and the promise of `ReliefLiftEvent`.
struct ReliefLiftTracker: Equatable, Sendable {
    /// A lift-off this close to the last point (pt) is no move of its own: UIKit often hands the last moved point again a few ms
    /// later as the lift-off, and the release velocity stays the last move's (a fast flick flips, §3.3 row 7).
    static let liftOffStill: CGFloat = 0.5
    /// A finger that rested longer than this (s) after its last move before it lifted was no flick: its release velocity is 0.
    static let restBeforeLift: TimeInterval = 0.05

    /// The Kit's state of the finger (§3.3's table).
    private(set) var stopUp = StopUpTracker()
    /// The slab the finger came down on; nil before the first touch.
    private(set) var slab: ReliefSlab?
    /// `.armed` was sent (once per finger).
    private(set) var armedSent = false
    /// `.armed` was sent and its end was not yet: one end is owed.
    private(set) var isActive = false
    /// The last sample of the finger (point, time) and the velocity of the last move (pt/s, y down).
    private(set) var lastPoint: CGPoint = .zero
    private(set) var lastTime: TimeInterval = 0
    private(set) var velocity: CGVector = .zero
    /// The last tilt sent (not sent again while the finger rests).
    private var lastProgress: CGFloat?
    /// 1.5's press time after the touch-down (s; `EventPress.duration`, 「指でも書く」 off). A waiting or armed finger whose
    /// time, move or lift comes at or after it fails as at the press's timer, so a late timer never lets the slab tilt beside the
    /// long press (§3.3: one gesture begins, never two).
    private(set) var pressDuration: TimeInterval = EventPress.duration

    init() {}

    var phase: StopUpPhase { stopUp.phase }

    /// The recogniser may begin (R8-7): the finger is tilting the slab.
    var mayBegin: Bool {
        if case .tilting = stopUp.phase { return true }
        return false
    }

    /// A finger came down on `slab` at `point` (window pt) at `time`. While the Pencil touches and for `liftPencilQuiet` after it
    /// lifted (`sincePencilUp`), the Kit's tracker fails at once. `pressDuration`: 1.5's press time for this finger. Answers the
    /// phase (`.waiting` or `.failed`); sends nothing.
    @discardableResult
    mutating func down(on slab: ReliefSlab, at point: CGPoint, time: TimeInterval, pencilDown: Bool,
                       sincePencilUp: TimeInterval?, pressDuration: TimeInterval = EventPress.duration) -> StopUpPhase {
        self = ReliefLiftTracker()
        self.slab = slab
        self.pressDuration = pressDuration
        lastPoint = point
        lastTime = time
        stopUp.down(at: point, time: time, pencilDown: pencilDown, sincePencilUp: sincePencilUp)
        return stopUp.phase
    }

    /// The time went on with the finger still (the recogniser's timer at `armDelay`; at or after the press time it fails).
    mutating func time(_ time: TimeInterval) -> [ReliefLiftEvent] {
        pressTimeIfDue(time) + step(nil) { $0.timeReached(time) }
    }

    /// The finger moved to `point` at `time` (at or after the press time, a finger not yet tilting fails first).
    mutating func move(to point: CGPoint, time: TimeInterval) -> [ReliefLiftEvent] {
        let press = pressTimeIfDue(time)
        sample(point, time)
        return press + step(.moved) { $0.move(to: point, time: time) }
    }

    /// The finger lifted at `point` at `time`. The release velocity is the last move's: a lift-off within `liftOffStill` of the
    /// last point adds no sample (it would make the velocity 0), one farther is the last bit's own move, and a finger that rested
    /// longer than `restBeforeLift` before it lifted has none.
    mutating func up(at point: CGPoint, time: TimeInterval) -> [ReliefLiftEvent] {
        let press = pressTimeIfDue(time)
        if MUT("RF-59") || hypot(point.x - lastPoint.x, point.y - lastPoint.y) >= Self.liftOffStill {
            sample(point, time)
        } else if time - lastTime > Self.restBeforeLift {
            velocity = .zero
        }
        let velocity = self.velocity
        return press + step(nil) { $0.up(at: point, velocity: velocity, time: time) }
    }

    /// 1.5's long press reached its time: a waiting or armed finger fails (the press goes on), a tilt goes on.
    mutating func pressTime() -> [ReliefLiftEvent] {
        step(.pressTime) { $0.pressTimeReached() }
    }

    /// A second finger, the Pencil, a palm, the screen or the tool ended it: an owed end is `.cancelled(reason)`; the Kit's tracker
    /// springs a tilt back and fails anything earlier.
    mutating func cancel(_ reason: ReliefLiftEvent.Cancel) -> [ReliefLiftEvent] {
        stopUp.cancel()
        guard isActive else { return [] }
        isActive = false
        return [.cancelled(reason)]
    }

    /// The press time by the touches' own times (§3.3 row 5): at or after `pressDuration` from the touch-down a waiting or armed
    /// finger fails as at the press's timer (`pressTime()`); a tilt goes on.
    private mutating func pressTimeIfDue(_ time: TimeInterval) -> [ReliefLiftEvent] {
        guard !MUT("RF-60.1"), time - stopUp.downTime >= pressDuration, stopUp.phase == .waiting || stopUp.phase == .armed else { return [] }
        return pressTime()
    }

    /// The canvas leaves the window (R8-9): the owed end, if any, as `.cancelled(.window)`; the tracker is emptied.
    mutating func detach() -> ReliefLiftEvent? {
        let owed = cancel(.window).first
        self = ReliefLiftTracker()
        return owed
    }

    /// One step of the Kit's tracker and what it tells: `.armed` the first time the finger is past the wait (armed, tilting or
    /// released after it — never for a finger that fails before it), then the tilt, the flip, the sitting down, or a failure after
    /// the arm as `.cancelled(failure)`.
    private mutating func step(_ failure: ReliefLiftEvent.Cancel?, _ change: (inout StopUpTracker) -> Void) -> [ReliefLiftEvent] {
        guard let slab, !stopUp.phase.isFinal, stopUp.phase != .idle else { return [] }
        change(&stopUp)
        var events: [ReliefLiftEvent] = []
        let past: Bool
        switch stopUp.phase {
        case .armed, .tilting, .settled, .flipped: past = true
        case .idle, .waiting, .failed: past = false
        }
        if past, !armedSent {
            armedSent = true
            isActive = true
            events.append(.armed(slab))
        }
        guard isActive else { return events }
        switch stopUp.phase {
        case .tilting(let progress):
            if progress != lastProgress {
                lastProgress = progress
                events.append(.tilted(slab, progress: progress))
            }
        case .flipped:
            isActive = false
            events.append(.flipped(slab))
        case .settled:
            isActive = false
            events.append(.settled(slab))
        case .failed:
            isActive = false
            events.append(.cancelled(failure ?? .inactive))
        case .idle, .waiting, .armed:
            break
        }
        return events
    }

    /// Keeps the finger's last point and time and the velocity of the move to `point` (when time went on).
    private mutating func sample(_ point: CGPoint, _ time: TimeInterval) {
        let seconds = time - lastTime
        if seconds > 0.001, seconds.isFinite, point.x.isFinite, point.y.isFinite {
            velocity = CGVector(dx: (point.x - lastPoint.x) / seconds, dy: (point.y - lastPoint.y) / seconds)
        }
        lastPoint = point
        lastTime = time
    }
}

// MARK: - The recogniser

/// Hold then up on a slab (§3.3, R8-3, R8-4): one finger (`.direct` only), on the canvas. It stays `.possible` while the finger
/// waits and while it is armed — the scroll waits for it meanwhile, so the paper does not move under a held finger — begins when
/// the slab tilts, and fails, sending the scroll on, where there is no slab, on another touch or a palm at the touch-down, while
/// the Pencil touches or lifted less than `liftPencilQuiet` ago, on `earlyFailDistance` before the arm and on
/// `postArmFailDistance` down or sideways after it, and at 1.5's press time. Its target and action are not used: it tells the
/// canvas through `onLift`. A finger that lifts from its slab without moving is the slab's too (`takesLift`): this one ends with it
/// and tells nothing, so PencilKit's own tap in the canvas, which waits for it, does not open its menu 「すべてを選択」「空白を挿入」 over
/// the card.
final class ReliefLiftRecognizer: UIGestureRecognizer {
    /// The canvas's Pencil state (`pencilsDown`, `lastPencilUpAt`) and clock (`InkCanvasView.clock`), as 1.5's press reads them.
    var pencil: () -> EventPress.PencilState = { EventPress.PencilState() }
    var clock: () -> Date = Date.init
    /// The slab under a paper point (lu) at a zoom (the screen's `reliefSlabAt`).
    var slabAt: (CGPoint, CGFloat) -> ReliefSlab? = { _, _ in nil }
    /// What the finger did (the canvas hands it to the screen's `onReliefLift`).
    var onLift: (ReliefLiftEvent) -> Void = { _ in }
    /// The clock of `UITouch.timestamp` (s), read by the timers; the tests pin it.
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    /// The timers' wait (s); the tests record it and go on at once.
    var sleep: (TimeInterval) async -> Void = { seconds in try? await Task.sleep(for: .seconds(seconds)) }
    /// 1.5's press time with 「指でも書く」 off (hold then up is off with it on).
    var pressDuration: TimeInterval = EventPress.duration
    /// The finger's state.
    private(set) var tracker = ReliefLiftTracker()
    /// The finger of this sequence.
    private(set) weak var liftTouch: UITouch?
    /// The finger lifted from the slab it came down on, as a tap or after a hold (§3.1 17a): this recogniser ends with that lift.
    private(set) var takesLift = false
    /// The newest timers (an older one does nothing).
    private var timerGeneration = 0

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    /// The paper's scroll (§3.3; `ReliefLift.paperWaits`) and PencilKit's own long presses and taps inside the canvas (1.5's
    /// `EventPress.waitsForPress`) wait for this recogniser to fail; nothing else does.
    override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        ReliefLift.paperWaits(otherGestureRecognizer, lift: self) || !MUT("RF-94") && EventPress.waitsForPress(otherGestureRecognizer, press: self)
    }

    /// Ending with a tap or a hold's lift stops PencilKit's own taps and nothing else: the canvas's taps, the scroll and whatever watches
    /// the paper from outside go on as when it fails.
    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        guard takesLift, !MUT("RF-93.2") else { return super.canPrevent(preventedGestureRecognizer) }
        return EventPress.waitsForPress(preventedGestureRecognizer, press: self)
    }

    /// R8-7: may it begin now? The finger tilts the slab (or lifts from it, `takesLift`), nothing else touches the paper
    /// (`otherTouches`, the canvas's count) and the finger is not palm-sized now.
    func mayBegin(otherTouches: Int) -> Bool {
        guard let touch = liftTouch, otherTouches == 0, !EventPress.isPalmSized(touch.majorRadius) else { return false }
        return takesLift || tracker.mayBegin
    }

    /// Ends it for `reason` (a Pencil, a second finger the canvas saw, a sheet, a tool): the owed end goes first, then the
    /// recogniser lets the finger go and is switched off and on (it fails or cancels, and its reset finds nothing owed).
    func cancel(_ reason: ReliefLiftEvent.Cancel) {
        send(tracker.cancel(reason))
        guard isEnabled, liftTouch != nil || state == .began || state == .changed else { return }
        liftTouch = nil
        timerGeneration += 1
        isEnabled = false
        isEnabled = true
    }

    /// R8-9: the canvas leaves the window. The owed end, if any, as `.cancelled(.window)` for the canvas to send on the next turn;
    /// the finger's state is emptied and the timers do nothing more.
    func detach() -> ReliefLiftEvent? {
        timerGeneration += 1
        return tracker.detach()
    }

    /// The arm's timer (also the tests' stand-in for it).
    func armTimeReached() {
        guard liftTouch != nil, state == .possible else { return }
        send(tracker.time(max(uptime(), tracker.stopUp.downTime + ReliefNumbers.armDelay)))
        if tracker.phase == .failed { state = .failed }
    }

    /// The press's timer (also the tests' stand-in for it).
    func pressTimeReached() {
        guard liftTouch != nil, state == .possible else { return }
        send(tracker.pressTime())
        if tracker.phase == .failed { state = .failed }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        guard state == .possible, liftTouch == nil else {
            return end(.secondFinger)
        }
        guard touches.count == 1, let touch = touches.first, let view else {
            state = .failed
            return
        }
        let all = touches.union(event.allTouches ?? [])
        let zoom = max((view as? UIScrollView)?.zoomScale ?? 1, 0.0001)
        let point = touch.location(in: view)
        guard MUT("RF-61.3") || EventPress.otherTouches(excluding: touch, in: all) == 0, !EventPress.isPalmSized(touch.majorRadius),
              let slab = slabAt(CGPoint(x: point.x / zoom, y: point.y / zoom), zoom) else {
            state = .failed
            return
        }
        let pencil = self.pencil()
        let since = pencil.lastPencilUp.map { clock().timeIntervalSince($0) }.flatMap { $0 >= 0 ? $0 : nil }
        guard tracker.down(on: slab, at: touch.location(in: nil), time: touch.timestamp, pencilDown: pencil.pencilsDown > 0,
                           sincePencilUp: since, pressDuration: pressDuration) != .failed else {
            state = .failed
            return
        }
        liftTouch = touch
        startTimers()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        guard let touch = liftTouch, touches.contains(touch) else { return }
        guard MUT("RF-61.2") || !EventPress.isPalmSized(touch.majorRadius) else { return end(.palm) }
        send(tracker.move(to: touch.location(in: nil), time: touch.timestamp))
        switch tracker.phase {
        case .failed:
            state = state == .possible ? .failed : .cancelled
        case .tilting:
            if state == .possible {
                state = .began
                // The canvas refused it (R8-7): UIKit failed it; the owed end goes now. (Still `.possible`: UIKit holds the
                // begin back; the next move asks again.)
                if state == .failed { send(tracker.cancel(.refused)) }
            } else {
                state = .changed
            }
        default:
            break
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        guard let touch = liftTouch, touches.contains(touch) else { return }
        let point = touch.location(in: nil), waited = tracker.phase == .waiting
        send(MUT("RF-61.1") ? tracker.cancel(.inactive) : tracker.up(at: point, time: touch.timestamp))
        guard state == .possible else {
            switch tracker.phase {
            case .flipped, .settled: state = .ended
            default: state = .cancelled
            }
            return
        }
        // Never begun: a hold let go in its place, or a tap (the finger left in the wait, near where it came down, before the press's time).
        let start = tracker.stopUp.start
        takesLift = tracker.phase == .settled || waited && (MUT("RF-93.4") || touch.timestamp - tracker.stopUp.downTime < pressDuration)
            && (MUT("RF-93.3") || hypot(point.x - start.x, point.y - start.y) < ReliefNumbers.earlyFailDistance)
        state = takesLift && !MUT("RF-93.1") ? .ended : .failed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        if MUT("RF-61.4") { return }
        guard let touch = liftTouch, touches.contains(touch) else { return }
        end(.inactive)
    }

    override func reset() {
        super.reset()
        // Another gesture took the touch (UIKit failed this one without a call): the owed end, if any.
        send(tracker.cancel(.inactive))
        tracker = ReliefLiftTracker()
        liftTouch = nil
        takesLift = false
        timerGeneration += 1
    }

    /// Ends it from inside its own touches: the owed end, then failed (not begun) or cancelled.
    private func end(_ reason: ReliefLiftEvent.Cancel) {
        send(tracker.cancel(reason))
        if state == .possible {
            state = .failed
        } else if state == .began || state == .changed {
            state = .cancelled
        }
    }

    private func send(_ events: [ReliefLiftEvent]) {
        for event in events { onLift(event) }
    }

    /// The arm at `armDelay` and 1.5's press time after the touch-down, on the main actor (the canvas's watches' form). Both are
    /// counted from the touch's own time (`uptime` is `UITouch.timestamp`'s clock), so a late arm does not move the press later;
    /// a timer later still is met by the tracker, which reads the press time from the touches' times too.
    private func startTimers() {
        timerGeneration += 1
        let generation = timerGeneration
        let down = tracker.stopUp.downTime
        let arm = down + ReliefNumbers.armDelay, press = down + pressDuration
        let sleep = self.sleep, uptime = self.uptime
        Task { @MainActor [weak self] in
            await sleep(max(0, arm - uptime()))
            guard let self, self.timerGeneration == generation else { return }
            self.armTimeReached()
            await sleep(MUT("RF-60.2") ? press - down : max(0, press - uptime()))
            guard self.timerGeneration == generation else { return }
            self.pressTimeReached()
        }
    }
}

// MARK: - The canvas's rules

enum ReliefLift {
    /// The paper's scroll waits for hold then up to fail (§3.3; the subclass's answer, as `EventPress.waitsForPress`): the canvas's
    /// own pan alone — not its pinch, not PencilKit's recognisers, not the taps.
    @MainActor
    static func paperWaits(_ other: UIGestureRecognizer, lift: UIGestureRecognizer) -> Bool {
        guard let scroll = lift.view as? UIScrollView else { return false }
        return other === scroll.panGestureRecognizer
    }

    /// R8-6: the delegate's answer for a pair with hold then up in it; nil for a pair without it (the canvas's branches as before,
    /// none of their answers changes). Alongside `together` (1.5's long press, the taps, the touch observer and the two recognisers
    /// that only watch or report); never alongside the canvas's pan and pinch, PencilKit's drawing recogniser or anything else (the
    /// selected event's drag, the lasso's finger, PencilKit's own recognisers: one gesture at a time).
    @MainActor
    static func together(_ a: UIGestureRecognizer, _ b: UIGestureRecognizer, lift: UIGestureRecognizer,
                         alongside together: [UIGestureRecognizer], canvas: PKCanvasView?) -> Bool? {
        guard a === lift || b === lift else { return nil }
        let other = a === lift ? b : a
        guard other !== lift else { return false }
        if let canvas, other === canvas.panGestureRecognizer || other === canvas.pinchGestureRecognizer
            || other === canvas.drawingGestureRecognizer {
            return false
        }
        return together.contains { $0 === other }
    }

    /// R8-10 (§3.13, 0r-52): the desk behind the paper with the relief on — #ecebe6 (`ReliefPalette.deskLight`) in light mode,
    /// #1c1c1b (`ReliefPalette.deskDark`) in dark mode. The paper and the canvas stay light.
    static let desk = UIColor { traits in
        PaperPalette.color(hex: traits.userInterfaceStyle == .dark ? ReliefPalette.deskDark : ReliefPalette.deskLight)
    }

    /// The desk for `relief`: `desk` with the relief on, today's `InkCanvasContainerView.deskColor` (the same in dark mode) without.
    @MainActor
    static func deskColor(_ relief: ReliefStyle?) -> UIColor {
        relief == nil ? InkCanvasContainerView.deskColor : desk
    }
}
