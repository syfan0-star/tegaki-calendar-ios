import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.3, §3.5, 0r-8, 0r-9, 0r-62, 0r-65; L288 4 and 11, L289; role K): the numbers of the
/// hand and the pure decisions on them — hold then up on a slab (`StopUpTracker`), the header's date swiped up
/// (`HeaderSwipe`), and the card's dismiss and step (`CardGesture`). The recognisers (`Ink/ReliefLift.swift`,
/// `Views/HeaderSwipeUp.swift`, `Views/Card/FlipCardHost.swift`) hand points and times to these and do what they answer.
///
/// The provisional numbers are set with the owner's rows (§9, rows 2 and 3); change one and `ReliefGestureTests` in the
/// same commit.
public enum ReliefNumbers {
    /// T_arm: a finger held this long on a slab arms the flip (provisional).
    public static let armDelay: TimeInterval = MUT("RF-3") ? 0.18 : 0.25
    /// After `armDelay`, up this far (and `verticalRatio`) starts the tilt.
    public static let startDistance: CGFloat = 10
    /// Before `armDelay`, a move this far in any direction fails the recogniser, so the paper's scroll is not held up
    /// (RP-1: 6 pt left the pan no frame later than today). A number of its own: `postArmFailDistance` stays 10.
    public static let earlyFailDistance: CGFloat = MUT("RF-35") ? 10 : 6
    /// After `armDelay`, a move this far down or sideways (not up enough) fails it back to the scroll. Not the same number
    /// as `earlyFailDistance`: one number of 6 broke hold-then-up (RP-1).
    public static let postArmFailDistance: CGFloat = 10
    /// Up means vertical ≥ horizontal × 1.5.
    public static let verticalRatio: CGFloat = 1.5
    /// Released at least this far up: the slab flips open (provisional).
    public static let flipDistance: CGFloat = 44
    /// Or at least this far up while moving up at least `flipVelocity`.
    public static let flipShortDistance: CGFloat = 22
    public static let flipVelocity: CGFloat = 500
    /// The header's date swiped up this far (no wait, vertical ≥ horizontal).
    public static let headerUpDistance: CGFloat = 22
    /// Before the header's swipe is recognised: down this far, or sideways this far with sideways > up, fails it (RP-5's
    /// form).
    public static let headerFailDistance: CGFloat = 10
    /// The card's header pulled down this far, or at `dismissVelocity`, closes it (provisional).
    public static let dismissHeader: CGFloat = MUT("RF-6") ? 30 : 60
    public static let dismissVelocity: CGFloat = 500
    /// The card's content pulled down this far while at its top closes it (provisional).
    public static let dismissContent: CGFloat = 90
    /// The card swiped sideways this far steps to the next or previous card (provisional).
    public static let swipeDistance: CGFloat = 70
    /// Or this far at `swipeVelocity`.
    public static let swipeShortDistance: CGFloat = 40
    public static let swipeVelocity: CGFloat = 400
    /// Sideways means horizontal > vertical × 2.
    public static let swipeRatio: CGFloat = 2
    /// Only a finger that began to move within this time of touching steps.
    public static let swipeStartWithin: TimeInterval = 0.4
    /// A finger that began within this distance of the screen's left or right edge does not step (the system's gesture).
    public static let screenEdge: CGFloat = 16
    /// After the Pencil (touching, or lifted less than this long ago) a tap opens nothing.
    public static let pencilQuiet: TimeInterval = 0.5
    /// With 「指でも書く」: a tap whose finger comes down less than this long after a finger's line (or after a dot of one) is part of
    /// the writing (the second stroke of 「い」, a dakuten, a full stop): it stays, and opens nothing.
    public static let fingerLineQuiet: TimeInterval = MUT("RF-81") ? 0 : 1.0
    /// While the Pencil touches, and for this long after it lifts, hold-then-up does not begin.
    public static let liftPencilQuiet: TimeInterval = 1.5
    /// A finger held at least this long and lifted without moving enough is no tap: it opens nothing.
    public static let holdNoOpen: TimeInterval = 0.25
    /// From the time the first finger lifted to the start of the next touch (`UITouch` timestamps): within this the touch
    /// is the second tap (the day's page, the frozen double tap) and the card built in the wait is dropped. Provisional,
    /// matched to the frozen double tap's wait; measured at D1 (§3.4, L289).
    public static let secondTapWithin: TimeInterval = 0.3
    /// On a small screen the month's date number is hit in a square this big around it, kept inside the cell.
    public static let smallScreenDateTarget: CGFloat = 44
}

// MARK: - Hold, then up (§3.3)

public enum StopUpPhase: Equatable, Sendable {
    /// No finger.
    case idle
    /// A finger is down on a slab, not yet held `armDelay`.
    case waiting
    /// Held `armDelay` without moving `earlyFailDistance`: the slab lifts one step (the grab), the paper does not scroll.
    case armed
    /// Moving up after the arm: the slab tilts with the finger. `progress` is the way up to `flipDistance` (0…1).
    case tilting(progress: CGFloat)
    /// The recogniser fails: the scroll, the tap, 1.5's long press or nothing goes on as today.
    case failed
    /// Held and let go, moved back, or released short: the slab sits down again and nothing opens.
    case settled
    /// Released far or fast enough: the slab flips open.
    case flipped

    /// The phases after which the tracker takes no more input.
    public var isFinal: Bool {
        switch self {
        case .failed, .settled, .flipped: return true
        case .idle, .waiting, .armed, .tilting: return false
        }
    }
}

/// The state of one finger's hold-then-up (§3.3), pure: the recogniser hands it points (in the view's coordinates, y down)
/// and times (the touches' timestamps, s) and does what the phase says. Distances are from where the finger came down.
public struct StopUpTracker: Equatable, Sendable {
    public private(set) var phase: StopUpPhase = .idle
    public private(set) var start: CGPoint = .zero
    public private(set) var downTime: TimeInterval = 0

    public init() {}

    /// A finger came down on a slab. While the Pencil touches (`pencilDown`), and for `liftPencilQuiet` after it lifted
    /// (`sincePencilUp` < 1.5 s), the tracker fails at once (a writing hand's finger or palm never flips a slab).
    public mutating func down(at point: CGPoint, time: TimeInterval, pencilDown: Bool, sincePencilUp: TimeInterval?) {
        start = point
        downTime = time
        if pencilDown || !MUT("RF-32") && (sincePencilUp.map { $0 < ReliefNumbers.liftPencilQuiet } ?? false) {
            phase = .failed
        } else {
            phase = .waiting
        }
    }

    /// The time went on with the finger where it is (the recogniser's timer): at `armDelay` the waiting finger arms.
    @discardableResult
    public mutating func timeReached(_ time: TimeInterval) -> StopUpPhase {
        if phase == .waiting, time - downTime >= ReliefNumbers.armDelay { phase = .armed }
        return phase
    }

    /// The finger moved to `point` at `time`. Waiting: `earlyFailDistance` in any direction fails. Armed: up
    /// `startDistance` with vertical ≥ horizontal × 1.5 tilts, `postArmFailDistance` otherwise fails. Tilting: the
    /// progress follows the finger (back down to 0, never below).
    @discardableResult
    public mutating func move(to point: CGPoint, time: TimeInterval) -> StopUpPhase {
        timeReached(time)
        let dx = point.x - start.x, dy = point.y - start.y
        let up = -dy
        switch phase {
        case .waiting:
            if hypot(dx, dy) >= ReliefNumbers.earlyFailDistance { phase = .failed }
        case .armed:
            if up >= ReliefNumbers.startDistance, MUT("RF-4") || up >= abs(dx) * ReliefNumbers.verticalRatio {
                phase = .tilting(progress: Self.progress(up: up))
            } else if hypot(dx, dy) >= (MUT("RF-36") ? ReliefNumbers.earlyFailDistance : ReliefNumbers.postArmFailDistance) {
                phase = .failed
            }
        case .tilting:
            phase = .tilting(progress: Self.progress(up: up))
        case .idle, .failed, .settled, .flipped:
            break
        }
        return phase
    }

    /// The finger lifted at `point` with `velocity` (pt/s, y down). Tilting: up `flipDistance`, or `flipShortDistance`
    /// at `flipVelocity` up, flips; less sits down. Armed (held and let go, or moved back): sits down and opens nothing.
    /// Waiting (lifted before the arm): fails, so the tap goes on as today.
    @discardableResult
    public mutating func up(at point: CGPoint, velocity: CGVector, time: TimeInterval) -> StopUpPhase {
        timeReached(time)
        let up = start.y - point.y
        let upSpeed = -velocity.dy
        switch phase {
        case .tilting:
            let far = up >= ReliefNumbers.flipDistance
            let fast = up >= ReliefNumbers.flipShortDistance && (MUT("RF-5") || upSpeed >= ReliefNumbers.flipVelocity)
            phase = far || fast ? .flipped : .settled
        case .armed:
            phase = .settled
        case .waiting:
            phase = .failed
        case .idle, .failed, .settled, .flipped:
            break
        }
        return phase
    }

    /// 1.5's long press reached its time (0.5 s) with the finger not tilting: the tracker fails and the long press lifts
    /// the event or item (one gesture begins, never two).
    @discardableResult
    public mutating func pressTimeReached() -> StopUpPhase {
        if phase == .waiting || phase == .armed { phase = .failed }
        return phase
    }

    /// A second finger, the Pencil or a palm touched: a tilt springs back (`settled`), anything earlier fails.
    @discardableResult
    public mutating func cancel() -> StopUpPhase {
        switch phase {
        case .tilting: phase = .settled
        case .waiting, .armed: phase = .failed
        case .idle, .failed, .settled, .flipped: break
        }
        return phase
    }

    /// The way up to `flipDistance`, 0…1.
    static func progress(up: CGFloat) -> CGFloat {
        min(1, max(0, up / ReliefNumbers.flipDistance))
    }
}

// MARK: - The header's date swiped up (§3.3, 0r-62)

/// The window's one recogniser of the header's date swiped up (UIKit, iOS 17–27 one path; `canBePrevented(by:)` false,
/// recognised with the others, `allowedTouchTypes` direct and indirect pointer). Its pure decisions: where it receives,
/// when it is recognised and when it fails; the swallowed tap is `HeaderSwallow`.
public enum HeaderSwipe {
    /// It receives only touches inside a date frame of the header (`StickyHeaderView.onDateFrames`).
    public static func receives(point: CGPoint, dateFrames: [CGRect]) -> Bool {
        guard point.x.isFinite, point.y.isFinite else { return false }
        return dateFrames.contains { $0.contains(point) }
    }

    /// Up `headerUpDistance` or more with vertical ≥ horizontal (translation in points, y down).
    public static func recognized(translation: CGVector) -> Bool {
        let up = -translation.dy
        return up.isFinite && up >= ReliefNumbers.headerUpDistance && up >= abs(translation.dx)
    }

    /// Before it is recognised, the swipe fails on a move down `headerFailDistance`, or sideways `headerFailDistance` with
    /// sideways > up (RP-5's form; never true where `recognized` is). A translation that is not a number fails.
    public static func fails(translation: CGVector) -> Bool {
        let up = -translation.dy, side = abs(translation.dx)
        guard up.isFinite, side.isFinite else { return true }
        return -up >= ReliefNumbers.headerFailDistance || (!MUT("RF-58") && side >= ReliefNumbers.headerFailDistance && side > up)
    }
}

/// The header button's tap that ends the touch the swipe was recognised on is swallowed once, so a swipe never also goes
/// to the day's page (§3.3, L289: tied to the touch, not to a clock). The mark is set when the swipe is recognised and
/// cleared when any new touch begins in the window (`PencilRecency` tells it) or when one tap was swallowed. So a finger
/// held still for a second after the swipe and then lifted is still swallowed; a later touch's tap, a second tap and a tap
/// without a swipe are not.
public struct HeaderSwallow: Equatable, Sendable {
    /// Is a swallow due (a swipe was recognised on the touch that is still on the glass)?
    public private(set) var marked = false

    public init() {}

    /// A new touch began anywhere in the window: the mark is cleared.
    public mutating func touchBegan() {
        if !MUT("RF-37.3") { marked = false }
    }

    /// The header's swipe was recognised: the mark is set.
    public mutating func recognized() {
        marked = true
    }

    /// A header button's tap arrived: true (swallow it) when marked, and the mark is cleared; false (today's tap, the
    /// day's page) otherwise.
    public mutating func tapArrived() -> Bool {
        let swallow = marked && !MUT("RF-37.1")
        if !MUT("RF-37.2") { marked = false }
        return swallow
    }
}

// MARK: - The card (§3.5)

/// The next or the previous card.
public enum CardStep: Equatable, Sendable {
    case next, previous
}

public enum CardGesture {
    /// The header pulled down (translation and velocity in points, y down): down at least `dismissHeader`, or down at
    /// `dismissVelocity`, mostly vertical (down ≥ |horizontal|).
    public static func dismiss(fromHeader translation: CGVector, velocity: CGVector) -> Bool {
        let down = translation.dy
        guard down.isFinite, down > 0, down >= abs(translation.dx) else { return false }
        return down >= ReliefNumbers.dismissHeader || velocity.dy >= ReliefNumbers.dismissVelocity
    }

    /// The content pulled down while it is at its top: down at least `dismissContent`, mostly vertical.
    public static func dismiss(fromContentAtTop translation: CGVector) -> Bool {
        let down = translation.dy
        guard down.isFinite, down > 0, down >= abs(translation.dx) else { return false }
        return down >= ReliefNumbers.dismissContent
    }

    /// The card swiped sideways: a finger that began at `startX` (points from the screen's left edge, the screen
    /// `screenWidth` wide) at least `screenEdge` from both edges and began to move within `swipeStartWithin` of touching
    /// (`startedAfter`); horizontal > vertical × 2; `swipeDistance`, or `swipeShortDistance` at `swipeVelocity` the same
    /// way. To the left → the next card, to the right → the previous one; nil otherwise.
    public static func swipe(translation: CGVector, velocity: CGVector, startedAfter: TimeInterval,
                             startX: CGFloat, screenWidth: CGFloat) -> CardStep? {
        let dx = translation.dx, dy = translation.dy
        guard dx.isFinite, dy.isFinite, startX.isFinite, screenWidth.isFinite, startedAfter.isFinite else { return nil }
        guard MUT("RF-7") || (startX >= ReliefNumbers.screenEdge && startX <= screenWidth - ReliefNumbers.screenEdge) else { return nil }
        guard startedAfter <= ReliefNumbers.swipeStartWithin else { return nil }
        guard abs(dx) > abs(dy) * ReliefNumbers.swipeRatio else { return nil }
        let sameWay = (dx < 0 && velocity.dx < 0) || (dx > 0 && velocity.dx > 0)
        let far = abs(dx) >= ReliefNumbers.swipeDistance
        let fast = abs(dx) >= ReliefNumbers.swipeShortDistance && sameWay && abs(velocity.dx) >= ReliefNumbers.swipeVelocity
        guard far || fast else { return nil }
        return dx < 0 ? .next : .previous
    }
}
