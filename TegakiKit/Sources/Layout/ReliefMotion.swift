import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.4, §3.16, 0r-10, 0r-54; DESIGN_1_7_1_8 §8.2; role K): the one table of the relief's
/// motion — open, close, step to the next card, the bounce after writing, the tip's tilt, the rolling numbers, the glow,
/// the sink of a pressed slab — with the form for 「視差効果を減らす」 as the same table's other column (`make(reduceMotion:)`).
/// The views read their times, springs and angles here and nowhere else.
///
/// Numbers from the contract: open 600 ms (lift 0–120 ms to 1.04, turn 100–420 ms from 0 to 180°, perspective 1,800 px, the
/// growth on a spring of 0.5 s and bounce 0.22), close 470 ms, the side 3 / 5 / 7 px, bounce 0.25 s, tip 10°, numbers 45 ms
/// apart, the rubber feel past 40°; reduced: a 0.18 s cross-fade, no turn, tilt, light, slide or bounce. The numbers the contract
/// does not give (close spring, step, glow, sink, the small ones at the end) are provisional, to be set with the owner's rows.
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
    /// The closing's first part (s): the card grows small and turns on its edge; in the rest its other side, the slab, comes round and
    /// sits down with `closeSpring`'s bounce. Reduced 0.
    public var closeTurn: TimeInterval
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
    /// The closing's second part: the slab comes round and sits down (with `closeTurn` it is `close`).
    public var closeSpring: Spring
    /// The side of the slab seen while it turns, by level one, two, three (px). Reduced: 0.
    public var sidePixels: [CGFloat]
    /// The light that runs once over the face while it turns. Reduced: false.
    public var lightSweep: Bool
    /// A face turned right away from the light is this much darker (0…1); the light brings it back. Reduced 0.
    public var turnShade: CGFloat
    /// Stepping to the next or the previous card (s). K's provisional value; reduced it is the cross-fade.
    public var step: TimeInterval
    /// The bounce of a slab that became thicker after writing (s) and its scale at the top. Reduced 0 and 1 (no bounce).
    public var bounce: TimeInterval
    public var bounceScale: CGFloat
    /// The one-time tip tilts the slab this far (degrees) and back, in this time (s). Reduced 0.
    public var tipTiltDegrees: CGFloat
    public var tipTilt: TimeInterval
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
    /// A lifted slab let go sits down in `settle` (s); one another gesture took is gone in `yield`.
    public var settle: TimeInterval
    public var yield: TimeInterval
    /// The slab's place fills again once the card is back in it (s).
    public var hollowFade: TimeInterval
    /// A step past the last card: the card goes this far (pt) and comes back (s). Reduced 0.
    public var edgeShift: CGFloat
    public var edge: TimeInterval
    /// What stands below something that comes to a shown card slides down in this time (s). Reduced 0 (it is there at once).
    public var arrive: TimeInterval

    public init(open: TimeInterval, close: TimeInterval, closeTurn: TimeInterval, liftEnd: TimeInterval, liftScale: CGFloat, turnStart: TimeInterval,
                turnEnd: TimeInterval, turnDegrees: CGFloat, perspective: CGFloat, growSpring: Spring,
                closeSpring: Spring, sidePixels: [CGFloat], lightSweep: Bool, turnShade: CGFloat, step: TimeInterval,
                bounce: TimeInterval, bounceScale: CGFloat, tipTiltDegrees: CGFloat, tipTilt: TimeInterval, countRollStep: TimeInterval,
                rubberBandDegrees: CGFloat, glow: TimeInterval, sink: TimeInterval, sinkScale: CGFloat, settle: TimeInterval,
                yield: TimeInterval, hollowFade: TimeInterval, edgeShift: CGFloat, edge: TimeInterval, arrive: TimeInterval) {
        self.open = open
        self.close = close
        self.closeTurn = closeTurn
        self.liftEnd = liftEnd
        self.liftScale = liftScale
        self.turnStart = turnStart
        self.turnEnd = turnEnd
        self.turnDegrees = turnDegrees
        self.perspective = perspective
        self.growSpring = growSpring
        self.closeSpring = closeSpring
        self.sidePixels = sidePixels
        self.lightSweep = lightSweep
        self.turnShade = turnShade
        self.step = step
        self.bounce = bounce
        self.bounceScale = bounceScale
        self.tipTiltDegrees = tipTiltDegrees
        self.tipTilt = tipTilt
        self.countRollStep = countRollStep
        self.rubberBandDegrees = rubberBandDegrees
        self.glow = glow
        self.sink = sink
        self.sinkScale = sinkScale
        self.settle = settle
        self.yield = yield
        self.hollowFade = hollowFade
        self.edgeShift = edgeShift
        self.edge = edge
        self.arrive = arrive
    }

    /// The cross-fade that replaces every move when 「視差効果を減らす」 is on (s).
    public static let crossFade: TimeInterval = 0.18

    /// The full motion (`reduceMotion` false) or the reduced one.
    public static func make(reduceMotion: Bool) -> MotionPlan {
        reduceMotion ? reduced : full
    }

    /// The full motion.
    public static let full = MotionPlan(
        open: 0.6, close: 0.47, closeTurn: 0.22,
        liftEnd: 0.12, liftScale: 1.04,
        turnStart: 0.10, turnEnd: 0.42, turnDegrees: 180,
        perspective: 1800,
        growSpring: Spring(duration: 0.5, bounce: 0.22),
        closeSpring: Spring(duration: 0.25, bounce: 0.15),
        sidePixels: [3, 5, 7],
        lightSweep: true, turnShade: 0.16,
        step: 0.35,
        bounce: 0.25, bounceScale: 1.03,
        tipTiltDegrees: 10, tipTilt: 0.9,
        countRollStep: 0.045,
        rubberBandDegrees: 40,
        glow: 0.8,
        sink: 0.08, sinkScale: 0.985,
        settle: 0.25, yield: 0.1, hollowFade: 0.12,
        edgeShift: 12, edge: 0.32,
        arrive: 0.3)

    /// The reduced motion: everything is the cross-fade or nothing; the judgements (when a card opens) are the same.
    public static let reduced = MotionPlan(
        open: crossFade, close: crossFade, closeTurn: 0,
        liftEnd: 0, liftScale: 1,
        turnStart: 0, turnEnd: 0, turnDegrees: MUT("RF-23") ? 180 : 0,
        perspective: 1800,
        growSpring: Spring(duration: crossFade, bounce: 0),
        closeSpring: Spring(duration: crossFade, bounce: 0),
        sidePixels: [0, 0, 0],
        lightSweep: false, turnShade: 0,
        step: crossFade,
        bounce: 0, bounceScale: 1,
        tipTiltDegrees: 0, tipTilt: 0,
        countRollStep: 0,
        rubberBandDegrees: 0,
        glow: 0.8,
        sink: 0, sinkScale: 1,
        settle: crossFade, yield: 0.1, hollowFade: 0.12,
        edgeShift: 0, edge: 0,
        arrive: 0)

    /// `CATransform3D.m34` of the turn: −1 / perspective.
    public var m34: CGFloat { -1 / perspective }

    /// The side (px) seen while a slab of `level` turns; 0 for a flat one.
    public func side(_ level: ReliefLevel) -> CGFloat {
        guard level != .flat else { return 0 }
        return sidePixels[level.rawValue - 1]
    }

    /// How long the slab turns on to its edge (s) when a finger brought it to `degrees` and let it go at `speed` (degrees a second,
    /// up is more): at the finger's own speed while that is faster than the opening's, never faster than a third of it.
    public func turnTime(from degrees: CGFloat, speed: CGFloat) -> TimeInterval {
        let half = max(0.05, (turnEnd - turnStart) / 2)
        guard speed.isFinite, speed > 0 else { return half }
        return min(half, max(half / 3, Double(max(0, turnDegrees / 2 - degrees) / speed)))
    }

    /// Does anything turn, tilt or roll? (false for the reduced form.)
    public var moves: Bool {
        turnDegrees != 0 || tipTiltDegrees != 0 || countRollStep != 0 || rubberBandDegrees != 0 || liftScale != 1
            || bounce != 0 || bounceScale != 1 || tipTilt != 0 || lightSweep || turnShade != 0 || edgeShift != 0 || arrive != 0
            || sidePixels.contains { $0 != 0 }
    }
}
