import CoreGraphics
import Foundation
import Layout
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.4 「板の沈み」, §18.3; int3): the slab under the finger sinks a little (0.08 s, 0.985; none with
// reduced motion), so a press is answered before the card turns. The window's own watch (`PencilRecency`) tells the fingers, so the
// frozen canvas gets no line for it, and the watch takes no touch and holds up none: a tap, a scroll, a pinch and a stroke go on
// exactly as without it. What sinks is the paper's own picture on the screen, as the lift's (`FlipCardHostView`), and the same
// picture goes on into the lift or the card.
//
// "When the finger touches the slab" is taken as "when it rests there": a finger that begins to scroll moves within about 33 ms, a
// slow one within 67 ms (RP-1), so a slab sinks once the finger has stayed `rest` within `still`. A tap shorter than that sinks its
// slab as it lifts and keeps it down through the double tap's wait, where nothing answered it before. While a finger writes
// (「指でも書く」, an iPhone's usual state) a resting finger may begin a stroke, so only a tap sinks its slab, as it lifts. A Pencil
// never sinks one.

/// Where a slab is sunk: the part of it on the screen, and which of its sides are cut by the paper's edge there.
struct ReliefSinkPlace: Equatable {
    var subject: ReliefCardSubject
    /// What shows of the slab (window pt).
    var rect: CGRect
    /// The sides where the slab goes on under the header, the band or the screen's edge: they stay where they are.
    var cut: UIRectEdge = []
    /// How round its corners are (pt); nil: the paper's slabs'. 1.9: a bar of the all-day row has its own.
    var corner: CGFloat?

    /// The sunk form: `scale` about the middle, a cut side left in its place (both sides cut: no scale along that axis).
    static func sunk(_ size: CGSize, cut: UIRectEdge, scale: CGFloat) -> CGAffineTransform {
        func axis(_ length: CGFloat, _ low: Bool, _ high: Bool) -> (scale: CGFloat, shift: CGFloat) {
            if low, high { return (1, 0) }
            let give = length * (1 - scale) / 2
            return (scale, low ? -give : high ? give : 0)
        }
        let x = axis(size.width, cut.contains(.left), cut.contains(.right))
        let y = axis(size.height, cut.contains(.top), cut.contains(.bottom))
        return CGAffineTransform(a: x.scale, b: 0, c: 0, d: y.scale, tx: x.shift, ty: y.shift)
    }

    /// Is `other` a card of this same slab (a day whatever is pressed on it)?
    func isOf(_ other: ReliefCardSubject) -> Bool { subject.stepKey == other.stepKey }
}

/// When a finger's slab sinks and when it comes up again (pure; a table tests it). Times are the touches' own (s), points the
/// window's (pt).
struct ReliefSinkBook: Equatable {
    /// A finger rests this long before its slab sinks (RP-1: a slow finger's scroll began by 66.7 ms).
    static let rest: TimeInterval = 0.07
    /// And has moved less than this: more is the start of a scroll (drawn at 75…1,200 pt/s on the iPad's simulator nothing sank; at
    /// 40 pt/s a slab may, and it is up again before the paper begins to move).
    static let still: CGFloat = 2
    /// A sunk slab comes up at once when the finger moved this far (the lift's own early fail; the scroll begins at 10).
    static let leaves: CGFloat = ReliefNumbers.earlyFailDistance
    /// The lift takes the sunk slab at `armDelay`. A finger still held a little later, untaken, opens nothing (§3.1 17a): up.
    static let holdUp: TimeInterval = ReliefNumbers.holdNoOpen + 0.1
    /// A tapped slab waits for its card this long (the double tap's wait and a little more, as the face built in it).
    static let keepFor: TimeInterval = FlipPrebuild.keepFor

    enum Step: Equatable {
        /// The slab under this point sinks. `lifted`: the finger is up already (a short tap).
        case sink(CGPoint, lifted: Bool)
        /// It comes up (nothing opens).
        case rise
        /// It is gone at once: something else goes on with the paper.
        case drop
        /// Look again at this time (`tick`).
        case wait(TimeInterval)
    }

    private enum Phase: Equatable {
        case idle
        /// The finger is down and nothing sank yet.
        case resting(id: Int, began: TimeInterval, start: CGPoint)
        case sunk(id: Int, began: TimeInterval, start: CGPoint)
        /// The tap's finger is up; the card is coming.
        case kept(since: TimeInterval)
    }

    private var phase: Phase = .idle
    private var down: Set<Int> = []
    private var lastTapEnd: TimeInterval?

    /// A touch began. `pencilQuiet`: the Pencil touches, or lifted a moment ago (the palm's rule of hold then up). `writes`: the
    /// finger may be writing (only its tap sinks the slab).
    mutating func began(id: Int, kind: PencilRecencyBook.Kind, at point: CGPoint, time: TimeInterval, pencilQuiet: Bool,
                        writes: Bool = false) -> [Step] {
        let alone = down.isEmpty
        down.insert(id)
        phase = .idle
        // The second touch of a double tap (the paper zooms), a second finger (a pinch), the Pencil, a pointer: nothing sinks.
        let second = lastTapEnd.map { time - $0 <= ReliefNumbers.secondTapWithin } ?? false
        guard kind == .finger, alone, !second, !pencilQuiet else { return [.drop] }
        phase = .resting(id: id, began: time, start: point)
        return writes ? [.drop] : [.drop, .wait(time + Self.rest)]
    }

    mutating func moved(id: Int, to point: CGPoint) -> [Step] {
        switch phase {
        case .resting(id, _, let start) where hypot(point.x - start.x, point.y - start.y) >= PencilRecencyBook.tapSlop:
            phase = .idle
            return []
        case .sunk(id, _, let start) where hypot(point.x - start.x, point.y - start.y) >= Self.leaves:
            phase = .idle
            return [.drop]
        default:
            // A slab still on its way up must not float over a paper that scrolls.
            return phase == .idle ? [.drop] : []
        }
    }

    /// `moved`: how far that touch went (a tap's end counts for the double tap, as in `PencilRecencyBook`; a scroll's does not).
    mutating func ended(id: Int, time: TimeInterval, moved: CGFloat, cancelled: Bool) -> [Step] {
        down.remove(id)
        if !cancelled, moved < PencilRecencyBook.tapAllowance { lastTapEnd = time }
        switch phase {
        case .resting(id, let began, let start), .sunk(id, let began, let start):
            var sunk = false
            if case .sunk = phase { sunk = true }
            phase = .idle
            guard !cancelled else { return [.drop] }
            // Held: it opens nothing (a slab that never sank stays as it is).
            guard time - began < ReliefNumbers.holdNoOpen else { return sunk ? [.rise] : [] }
            phase = .kept(since: time)
            return (sunk ? [] : [.sink(start, lifted: true)]) + [.wait(time + Self.keepFor)]
        default:
            return []
        }
    }

    /// The time `now` came. `moved`: how far the finger is from where it came down (the watch's own number).
    mutating func tick(at now: TimeInterval, moved: CGFloat) -> [Step] {
        switch phase {
        case .resting(let id, let began, let start) where now >= began + Self.rest - 0.001:
            // Already moving: a scroll begins, or a tap that slides (it sinks as it lifts). Held long enough: too late.
            guard moved < Self.still, now < began + ReliefNumbers.holdNoOpen else { return [] }
            phase = .sunk(id: id, began: began, start: start)
            return [.sink(start, lifted: false), .wait(began + Self.holdUp)]
        case .sunk(_, let began, _) where now >= began + Self.holdUp - 0.001:
            phase = .idle
            return [.rise]
        case .kept(let since) where now >= since + Self.keepFor - 0.001:
            phase = .idle
            return [.rise]
        default:
            return []
        }
    }

    /// The lift or the card took the slab, or everything stops: the book forgets the finger.
    mutating func done() {
        phase = .idle
    }
}

/// Drives the book by the window's watch and the clock, and shows its steps on the card's host.
@MainActor
final class ReliefSink {
    /// The slab under a window point, when a tap there would open its card and the paper rests (the screen's; nil: nothing sinks).
    var placeAt: (CGPoint) -> ReliefSinkPlace? = { _ in nil }
    /// 「指でも書く」 on a paper that can be written on: a finger that comes down may write.
    var fingerWrites: () -> Bool = { false }
    /// The finger that comes down is the dot of the line before it (`PencilRecency.dotFollowsALine`): it opens nothing, so nothing sinks.
    var dotFollowsALine: () -> Bool = { false }
    /// `MotionPlan`'s sink now (none with reduced motion).
    var plan: () -> MotionPlan = { .full }
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    /// Runs its work after so many seconds (the tests run it by hand).
    var after: (TimeInterval, @escaping @MainActor () -> Void) -> Void = { delay, work in
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { MainActor.assumeIsolated { work() } }
    }
    weak var host: FlipCardHostView?

    private var book = ReliefSinkBook()
    private var finger: (id: Int, start: CGPoint, moved: CGFloat)?
    private var turn = 0
    /// What is sunk now.
    private(set) var place: ReliefSinkPlace?

    /// May a slab sink at all? Not while none is drawn (「立体のマス」 off), under a card, a sheet or a question, while a tap only
    /// clears a selection.
    static func may(drawn: Bool, covered: Bool, selecting: Bool) -> Bool {
        drawn && !covered && !selecting
    }

    /// One change of the window's touches. `pencil`: the Pencil now (touching, since its lift).
    func receive(_ change: PencilRecencyObserver.Change, pencil: (down: Bool, sinceUp: TimeInterval?)) {
        switch change {
        case .began(let id, let kind, let point, let time):
            finger = (id, point, 0)
            let quiet = dotFollowsALine() || pencil.down || (pencil.sinceUp.map { $0 >= 0 && $0 < ReliefNumbers.liftPencilQuiet } ?? false)
            run(book.began(id: id, kind: kind, at: point, time: time, pencilQuiet: quiet, writes: fingerWrites()))
        case .moved(let id, let point):
            if let finger, finger.id == id {
                self.finger?.moved = max(finger.moved, hypot(point.x - finger.start.x, point.y - finger.start.y))
            }
            run(book.moved(id: id, to: point))
        case .ended(let id, _, _, let time, let cancelled):
            run(book.ended(id: id, time: time, moved: finger.map { $0.id == id ? $0.moved : 0 } ?? 0, cancelled: cancelled))
        }
    }

    /// The lift or the card of `subject` begins: the sunk slab's place when it is that one (the host goes on with its picture); a
    /// slab of another subject goes at once.
    func take(_ subject: ReliefCardSubject) -> ReliefSinkPlace? {
        defer { forget() }
        guard let place, place.isOf(subject) else {
            drop()
            return nil
        }
        return place
    }

    /// Everything stops (another page, a sheet's question, the account): the slab is up at once.
    func stop() {
        forget()
        drop()
    }

    private func forget() {
        turn += 1
        book.done()
        place = nil
    }

    private func drop() {
        place = nil
        host?.rise(animated: false, plan: plan())
    }

    private func run(_ steps: [ReliefSinkBook.Step]) {
        for step in steps {
            switch step {
            case .sink(let point, let lifted):
                let plan = plan()
                guard plan.sinkScale != 1, let host, let place = placeAt(point) else {
                    // Nothing to sink there; a finger still down is not asked about again.
                    book.done()
                    return
                }
                self.place = place
                host.sink(place, plan: plan)
                // A short tap: the card's face is built next, on this same turn; the slab begins to sink before that work.
                if lifted { CATransaction.flush() }
            case .rise:
                place = nil
                host?.rise(animated: true, plan: plan())
            case .drop:
                drop()
            case .wait(let time):
                turn += 1
                let mine = turn
                after(max(0, time - uptime())) { [weak self] in
                    guard let self, self.turn == mine else { return }
                    self.run(self.book.tick(at: max(time, self.uptime()), moved: self.finger?.moved ?? 0))
                }
            }
        }
    }
}
