import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.16, 0r-10, 0r-54; DESIGN_1_7_1_8 §8.2; role K): the one table of the relief's
/// motion — open, close, step to the next card, the bounce after writing, the tip's tilt, the rolling numbers, the glow,
/// the sink of a pressed slab — with the form for 「視差効果を減らす」 as the same table's other column (`make(reduceMotion:)`).
/// The views read their times, springs and angles here and nowhere else.
///
/// Numbers from the contract: open 600 ms (lift 0–120 ms to 1.04, turn 100–420 ms from 0 to 180°, perspective 1,800 px, the
/// growth on a spring of 0.5 s and bounce 0.22), close 470 ms, the one spring character (0.55 s, bounce 0.15), the side
/// 3 / 5 / 7 px, the page behind at 0.985, bounce 0.25 s, tip 10°, numbers 45 ms apart, the rubber feel past 40°; reduced:
/// a 0.18 s cross-fade, no turn, tilt, light, receding page, replay or bounce. The numbers the contract does not give
/// (close spring, step, glow, sink) are K's provisional values, marked so below, to be set with the owner's rows.
public struct MotionPlan: Equatable, Sendable {
    /// A spring as SwiftUI's `spring(duration:bounce:)` takes it.
    public struct Spring: Equatable, Sendable {
        public var duration: TimeInterval
        public var bounce: Double

        public init(duration: TimeInterval, bounce: Double) {
            self.duration = duration
            self.bounce = bounce
        }
    }

    /// The whole opening (s): 0.6; reduced, the cross-fade 0.18.
    public var open: TimeInterval
    /// The whole closing (s): 0.47; reduced 0.18.
    public var close: TimeInterval
    /// The lift at the start of the opening: until `liftEnd` (s) the slab grows to `liftScale`. Reduced: 0 and 1.
    public var liftEnd: TimeInterval
    public var liftScale: CGFloat
    /// The turn: from `turnStart` to `turnEnd` (s) by `turnDegrees` (180°; reduced 0, no turn).
    public var turnStart: TimeInterval
    public var turnEnd: TimeInterval
    public var turnDegrees: CGFloat
    /// The perspective (px): `CATransform3D.m34 = -1 / perspective`.
    public var perspective: CGFloat
    /// The growth after 90° (the spring of the card's size).
    public var growSpring: Spring
    /// The one spring character of the relief (open), and the slightly faster close (K's provisional duration).
    public var openSpring: Spring
    public var closeSpring: Spring
    /// The side of the slab seen while it turns, by level one, two, three (px). Reduced: 0.
    public var sidePixels: [CGFloat]
    /// The light that runs once over the face while it turns. Reduced: false.
    public var lightSweep: Bool
    /// The page behind the card scales to this (reduced 1: it does not recede).
    public var pageBehindScale: CGFloat
    /// Stepping to the next or the previous card (s). K's provisional value; reduced it is the cross-fade.
    public var step: TimeInterval
    /// The bounce of a slab that became thicker after writing (s). Reduced 0 (no bounce).
    public var bounce: TimeInterval
    /// The one-time tip tilts the slab this far (degrees) and back. Reduced 0.
    public var tipTiltDegrees: CGFloat
    /// The numbers of the card's tags roll in this far apart (s). Reduced 0 (they appear).
    public var countRollStep: TimeInterval
    /// The rubber feel of a finger-led flip begins past this angle (degrees). Reduced 0 (the slab only lifts).
    public var rubberBandDegrees: CGFloat
    /// The glow of 「紙の上で見る」, of a time in the memo and of the pressed event (s). Not a motion, so it stays when
    /// reduced (K's provisional value).
    public var glow: TimeInterval
    /// The sink of a slab under the finger at touch-down (s) and its scale (K's provisional values). Reduced: 0 and 1.
    public var sink: TimeInterval
    public var sinkScale: CGFloat
    /// The handwriting replayed when the card opens (an extra, §3.16): not when reduced.
    public var replaysInk: Bool

    public init(open: TimeInterval, close: TimeInterval, liftEnd: TimeInterval, liftScale: CGFloat, turnStart: TimeInterval,
                turnEnd: TimeInterval, turnDegrees: CGFloat, perspective: CGFloat, growSpring: Spring, openSpring: Spring,
                closeSpring: Spring, sidePixels: [CGFloat], lightSweep: Bool, pageBehindScale: CGFloat, step: TimeInterval,
                bounce: TimeInterval, tipTiltDegrees: CGFloat, countRollStep: TimeInterval, rubberBandDegrees: CGFloat,
                glow: TimeInterval, sink: TimeInterval, sinkScale: CGFloat, replaysInk: Bool) {
        self.open = open
        self.close = close
        self.liftEnd = liftEnd
        self.liftScale = liftScale
        self.turnStart = turnStart
        self.turnEnd = turnEnd
        self.turnDegrees = turnDegrees
        self.perspective = perspective
        self.growSpring = growSpring
        self.openSpring = openSpring
        self.closeSpring = closeSpring
        self.sidePixels = sidePixels
        self.lightSweep = lightSweep
        self.pageBehindScale = pageBehindScale
        self.step = step
        self.bounce = bounce
        self.tipTiltDegrees = tipTiltDegrees
        self.countRollStep = countRollStep
        self.rubberBandDegrees = rubberBandDegrees
        self.glow = glow
        self.sink = sink
        self.sinkScale = sinkScale
        self.replaysInk = replaysInk
    }

    /// The cross-fade that replaces every move when 「視差効果を減らす」 is on (s).
    public static let crossFade: TimeInterval = 0.18

    /// The full motion (`reduceMotion` false) or the reduced one.
    public static func make(reduceMotion: Bool) -> MotionPlan {
        reduceMotion ? reduced : full
    }

    /// The full motion.
    public static let full = MotionPlan(
        open: 0.6, close: 0.47,
        liftEnd: 0.12, liftScale: 1.04,
        turnStart: 0.10, turnEnd: 0.42, turnDegrees: 180,
        perspective: 1800,
        growSpring: Spring(duration: 0.5, bounce: 0.22),
        openSpring: Spring(duration: 0.55, bounce: 0.15),
        closeSpring: Spring(duration: 0.45, bounce: 0.15),
        sidePixels: [3, 5, 7],
        lightSweep: true,
        pageBehindScale: 0.985,
        step: 0.35,
        bounce: 0.25,
        tipTiltDegrees: 10,
        countRollStep: 0.045,
        rubberBandDegrees: 40,
        glow: 0.8,
        sink: 0.08, sinkScale: 0.985,
        replaysInk: true)

    /// The reduced motion: everything is the cross-fade or nothing; the judgements (when a card opens) are the same.
    public static let reduced = MotionPlan(
        open: crossFade, close: crossFade,
        liftEnd: 0, liftScale: 1,
        turnStart: 0, turnEnd: 0, turnDegrees: 0,
        perspective: 1800,
        growSpring: Spring(duration: crossFade, bounce: 0),
        openSpring: Spring(duration: crossFade, bounce: 0),
        closeSpring: Spring(duration: crossFade, bounce: 0),
        sidePixels: [0, 0, 0],
        lightSweep: false,
        pageBehindScale: 1,
        step: crossFade,
        bounce: 0,
        tipTiltDegrees: 0,
        countRollStep: 0,
        rubberBandDegrees: 0,
        glow: 0.8,
        sink: 0, sinkScale: 1,
        replaysInk: false)

    /// `CATransform3D.m34` of the turn: −1 / perspective.
    public var m34: CGFloat { -1 / perspective }

    /// The side (px) seen while a slab of `level` turns; 0 for a flat one.
    public func side(_ level: ReliefLevel) -> CGFloat {
        guard level != .flat else { return 0 }
        return sidePixels[level.rawValue - 1]
    }

    /// Does anything turn, tilt or roll? (false for the reduced form.)
    public var moves: Bool {
        turnDegrees != 0 || tipTiltDegrees != 0 || countRollStep != 0 || rubberBandDegrees != 0 || liftScale != 1
            || pageBehindScale != 1 || bounce != 0 || lightSweep || sidePixels.contains { $0 != 0 }
    }
}
