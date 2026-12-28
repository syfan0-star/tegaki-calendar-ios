import Layout
import QuartzCore
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §3.12 「書くと弾む」, §3.16 2; int3): a slab that became thicker by what was just written bounces once, a
// little. The paper draws the new thickness at once, as before; the bounce is the slab's picture over it (`FlipCardHostView.pop`) and
// comes when the hand rests: a word takes several strokes, and nothing may move under the pen. A touch anywhere ends it at once.

/// Which slabs rose, and which of them are still to bounce (pure; a table tests it). Times are the touches' own (s).
struct ReliefRise: Equatable {
    /// The hand rested this long (s)【仮】.
    static let rest: TimeInterval = 0.6
    /// Only what was written with a touch this recent counts: what iCloud brings raises slabs too, and nobody wrote here (s)【仮】.
    static let recent: TimeInterval = 3
    /// More than this many at once (an undo, a paste of a selection) is a change of the page, not of a slab.
    static let most = 3

    private(set) var slabs: [ReliefCardSubject] = []
    private(set) var lastTouch: TimeInterval?

    /// The paper's slabs that are thicker in `new` than in `old`: the week's and the day's events, the month's and the year's days
    /// (a day of the week's heading is no slab of the paper). In a fixed order.
    static func rises(from old: ReliefStyle, to new: ReliefStyle, kind: PageKind) -> [ReliefCardSubject] {
        switch kind {
        case .week, .day:
            return new.eventRelief.filter { id, now in old.eventRelief[id].map { $0.level < now.level } ?? false }.keys.sorted().map { .event($0) }
        case .month, .year:
            return new.dayLevels.filter { day, now in (old.dayLevels[day] ?? .flat) < now }.keys.sorted().map { .day($0, pressed: nil) }
        }
    }

    /// A touch began, moved or lifted.
    mutating func touched(at time: TimeInterval) { lastTouch = time }

    /// These slabs rose at `time`: true when they are to bounce.
    mutating func rose(_ new: [ReliefCardSubject], at time: TimeInterval) -> Bool {
        guard let lastTouch, time - lastTouch <= Self.recent else { return false }
        for slab in new where !slabs.contains(slab) { slabs.append(slab) }
        return !slabs.isEmpty
    }

    /// The time `now` came: the slabs that bounce now (given once), or when to look again (nil: nothing waits).
    mutating func due(at now: TimeInterval, touching: Bool) -> (slabs: [ReliefCardSubject], again: TimeInterval?) {
        guard !slabs.isEmpty else { return ([], nil) }
        let quiet = (lastTouch ?? now) + Self.rest
        guard !touching, now >= quiet - 0.001 else { return ([], touching ? now + Self.rest : quiet) }
        defer { slabs = [] }
        return (slabs.count > Self.most ? [] : slabs, nil)
    }

    mutating func clear() { slabs = [] }
}

/// Lets the slabs that rose bounce when the hand rests. The screen gives the places.
@MainActor
final class ReliefBouncer {
    /// Where the slab shows on the window (pt), whole; nil: not on the screen, or the paper moves or is covered.
    var place: (ReliefCardSubject) -> CGRect? = { _ in nil }
    var pop: (CGRect) -> Void = { _ in }
    var now: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    /// Runs its block after so many seconds (the tests' own clock).
    var after: (TimeInterval, @escaping @MainActor () -> Void) -> Void = { seconds, block in
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { MainActor.assumeIsolated(block) }
    }
    private var book = ReliefRise()
    private var down: Set<Int> = []
    private var waiting = false

    func receive(_ change: PencilRecencyObserver.Change) {
        switch change {
        case .began(let id, _, _, _): down.insert(id)
        case .ended(let id, _, _, _, _): down.remove(id)
        case .moved: break
        }
        book.touched(at: now())
    }

    func rose(_ slabs: [ReliefCardSubject]) {
        guard book.rose(slabs, at: now()) else { return }
        look()
    }

    /// Another page, a card: nothing bounces any more.
    func stop() { book.clear() }

    private func look() {
        guard !waiting else { return }
        let (slabs, again) = book.due(at: now(), touching: !down.isEmpty)
        for slab in slabs {
            if let rect = place(slab) { pop(rect) }
        }
        guard let again else { return }
        waiting = true
        after(max(0.05, again - now())) { [weak self] in
            self?.waiting = false
            self?.look()
        }
    }
}
