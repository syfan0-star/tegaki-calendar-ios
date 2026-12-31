import CoreGraphics
import Foundation

// 1.9 (§3.2): the next stroke of a small letter that comes when the tap of the first one was told already. UIKit tells a tap 0.35 s after
// its lift; between the strokes of one letter a finger is up for 0.15 to 0.5 s. To wait for the slowest would make every card late. So the
// card comes when it did, and a touch of its first moment goes to the paper under it: nobody has seen a card that began to turn 0.3 s ago
// and come down again to answer it. When that touch turns out to be a stroke the card is gone at once and both strokes stay; when it is a tap
// in the same place the card goes on, and what the two drew goes.

/// The tap of a writing finger that opened a card, and the finger that came through the card after it (pure; a table tests it). Times are the
/// touches' own (s), points the window's (pt).
struct LateStroke: Equatable {
    /// Until then (s from the tap's lift) a touch near it goes to the paper. The card begins to turn at 0.35 to 0.4 s.
    static let within: TimeInterval = 0.65
    /// How near (pt): UIKit's own reach of a double tap.
    static let reach: CGFloat = PencilRecencyBook.tapAllowance
    /// A sheet cannot go again like a card, so it waits this long after the lift (s), and comes when no stroke did.
    static let sheetAfter: TimeInterval = 0.5
    /// Then so long (s) for a touch of that time which is told late: a card's first picture may keep the app busy for a third of a second.
    static let grace: TimeInterval = 0.05

    enum Step: Equatable {
        case none
        /// The finger writes: the card goes, and the first stroke stays.
        case stroke
        /// It tapped in the same place: the card stays, what the tap drew goes.
        case tap
        /// Two fingers, which scroll the paper, or the Pencil, which writes there. The card goes, and what the tap drew goes.
        case others
    }

    /// Runs `work` once a touch that came until `time` (s from the lift) must have been told: `grace` after the app has looked at the clock again.
    @MainActor
    func after(_ time: TimeInterval, now: TimeInterval, timer: @escaping (TimeInterval, @escaping @MainActor () -> Void) -> Void, _ work: @escaping @MainActor () -> Void) {
        timer(max(0, lifted + time - now)) { timer(Self.grace, work) }
    }

    /// When the tap's finger lifted, and where it had come down.
    let lifted: TimeInterval
    let place: CGPoint
    /// The finger that came through, and where it came down.
    private(set) var id: Int?
    private var start = CGPoint.zero

    init(lifted: TimeInterval, place: CGPoint) {
        self.lifted = lifted
        self.place = place
    }

    /// Does a touch that comes down at `point` at `time` go to the paper under the card?
    func lets(_ point: CGPoint, at time: TimeInterval) -> Bool {
        id != nil || (time >= lifted && time - lifted <= Self.within && hypot(point.x - place.x, point.y - place.y) < Self.reach)
    }

    /// One change of the window's touches.
    mutating func receive(_ change: PencilRecencyObserver.Change) -> Step {
        switch change {
        case .began(let new, let kind, let point, let time):
            guard kind != .pointer, lets(point, at: time) else { return .none }
            // UIKit asks where a touch goes before it tells what touches, so the Pencil comes through the card too.
            guard kind == .finger, id == nil else { return .others }
            if hypot(point.x - place.x, point.y - place.y) >= WrittenPair.apart { return .stroke }
            (id, start) = (new, point)
        case .moved(let moved, let point):
            if moved == id, went(point) { return .stroke }
        case .ended(let ended, _, let point, _, let cancelled):
            guard ended == id else { return .none }
            id = nil
            return !cancelled && went(point) ? .stroke : .tap
        }
        return .none
    }

    private func went(_ point: CGPoint) -> Bool {
        hypot(point.x - start.x, point.y - start.y) >= WrittenPair.movement
    }
}
