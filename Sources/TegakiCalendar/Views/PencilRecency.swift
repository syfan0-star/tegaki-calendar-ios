import CoreGraphics
import Layout
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §2.1, §3.1 rows 17 and 17a, §3.2, §3.3, §3.4; 0r-7, 0r-56, L289; role F): the
// window's watch of the touches, outside the frozen canvas (no line of the canvas is added for it, 0r-7). It sees every touch of
// the window — the Pencil, a finger, a pointer, on the paper, the header or a card — by the touches' own times
// (`UITouch.timestamp`), and gives:
// - `Snapshot`: a value fixed by the last tap-like finger touch (when it came down and lifted, the Pencil then, the touch after
//   it), so the canvas's two questions about one tap (`tapLeavesPage` and `onTap`, asked in the same turn) read the same
//   answer (§3.2: a tap after the Pencil, a finger held 0.25 s and the second of a double tap open nothing);
// - the signals: a new touch began anywhere (the header's swallow forgets its mark, `HeaderSwallow.touchBegan`), a finger came
//   down (the pressed slab sinks), and a finger lifted as a tap candidate (short, moved less than 10 pt: the flip's picture
//   and card are built in the double tap's wait, §3.4).
// The frozen `InkTouchObserver` reports only the touch's type, not its time or place, so the window gets this watch of its own
// in the same form (never recognises, lets every touch through at once, prevents nothing and is prevented by nothing).

/// The pure record of the window's touches (a table tests it). Times are the touches' own (`UITouch.timestamp`, s); points are
/// the window's (pt).
struct PencilRecencyBook: Equatable {
    /// What touched.
    enum Kind: Equatable {
        case pencil
        case finger
        case pointer
    }

    /// One finger's touch while it is down, then the last one that lifted as a tap.
    struct FingerTouch: Equatable {
        var began: TimeInterval
        var ended: TimeInterval?
        var start: CGPoint
        /// The farthest the finger went from `start` (pt).
        var moved: CGFloat = 0
        /// No other finger was down with it (a scroll's or a pinch's two fingers write nothing).
        var alone = true
        /// It came down where a finger can write (the paper, the all-day row): `PencilRecency.writesAt`.
        var onPaper = true
        /// It came down less than `ReliefNumbers.fingerLineQuiet` after a finger's line, or after a dot that belongs to one.
        var followsALine = false
        /// The same, counted from the line itself: a dot does not start the second again (`PencilRecencyBook.isRightAfterALine`).
        var isRightAfterALine = false
        /// A Pencil touched the glass when this finger lifted.
        var pencilDownAtEnd = false
        /// The last time a Pencil lifted before this finger lifted (nil: none known).
        var pencilUpBeforeEnd: TimeInterval?
    }

    /// What the watch tells the screen, in order.
    enum Signal: Equatable {
        /// Any touch began (any kind, anywhere), at this time.
        case touchBegan(TimeInterval)
        /// A finger came down at this window point.
        case fingerDown(CGPoint)
        /// A finger lifted as a tap candidate (moved less than `tapSlop`, held less than `ReliefNumbers.holdNoOpen`) at this
        /// window point, at this time.
        case tapCandidate(CGPoint, TimeInterval)
    }

    /// A finger that moved this far (pt) is no tap candidate (the flip is not built for it).
    static let tapSlop: CGFloat = 10
    /// A finger that moved less than this (pt) may still reach the canvas as a tap: `UITapGestureRecognizer`'s own allowance
    /// (`allowableMovement`, 45 pt; the canvas's tap recogniser does not change it). Its lift is the last tap, so the canvas's
    /// questions about that tap read its own Pencil, hold and double tap, never the tap before it.
    static let tapAllowance: CGFloat = 45
    /// Where a finger writes, a touch that came down this soon (s) after a tap lifted is the next stroke of the writing. UIKit takes one
    /// up to 0.35 s after it for the second tap (longer than `ReliefNumbers.secondTapWithin`), so it tells the tap once that touch went too
    /// far for one: a card or a sheet came under the finger that was drawing.
    static let nextStrokeWithin: TimeInterval = 0.4

    private(set) var pencilsDown = 0
    private(set) var lastPencilUp: TimeInterval?
    private(set) var fingers: [Int: FingerTouch] = [:]
    /// The last finger touch that lifted tap-like (moved less than `tapAllowance`).
    private(set) var lastTap: FingerTouch?
    /// When the tap before `lastTap` lifted.
    private(set) var previousTapEnd: TimeInterval?
    /// When the first touch after `lastTap` began (nil: none yet).
    private(set) var touchAfterTap: TimeInterval?
    /// A pointer clicked after `lastTap`: the tap told next is the click (the all-day row takes one), and no finger wrote it.
    private(set) var clicked = false
    /// Where the last finger came down (window pt): the canvas's point of the same touch is on the paper, so the two give the
    /// paper's place on the screen (the flip starts from the slab there).
    private(set) var lastFingerDown: CGPoint?
    /// When the last line of one finger on the paper lifted (moved `tapSlop` or more, however far), or the last dot that followed one.
    /// Only where a finger writes does it mean anything (the readers ask 「指でも書く」).
    private(set) var lastLineEnd: TimeInterval?
    /// When that line itself lifted.
    private(set) var lastLineItselfEnd: TimeInterval?

    /// A touch `id` of `kind` began at `point` at `time`; `onPaper`: where a finger can write.
    @discardableResult
    mutating func began(id: Int, kind: Kind, at point: CGPoint, time: TimeInterval, onPaper: Bool = true) -> [Signal] {
        if let tapEnd = lastTap?.ended, touchAfterTap == nil, time >= tapEnd { touchAfterTap = time }
        switch kind {
        case .pencil:
            pencilsDown += 1
            return [.touchBegan(time)]
        case .finger:
            let alone = fingers.isEmpty
            for other in fingers.keys { fingers[other]?.alone = false }
            fingers[id] = FingerTouch(began: time, start: point, alone: alone, onPaper: onPaper, followsALine: alone && onPaper && followsALine(at: time),
                                      isRightAfterALine: alone && onPaper && isRightAfterALine(at: time))
            lastFingerDown = point
            return [.touchBegan(time), .fingerDown(point)]
        case .pointer:
            clicked = true
            return [.touchBegan(time)]
        }
    }

    /// A finger `id` moved to `point`.
    mutating func moved(id: Int, to point: CGPoint) {
        guard var finger = fingers[id] else { return }
        finger.moved = max(finger.moved, hypot(point.x - finger.start.x, point.y - finger.start.y))
        fingers[id] = finger
    }

    /// A touch `id` of `kind` lifted (or was cancelled) at `point` at `time`.
    @discardableResult
    mutating func ended(id: Int, kind: Kind, at point: CGPoint, time: TimeInterval, cancelled: Bool) -> [Signal] {
        switch kind {
        case .pencil:
            pencilsDown = max(0, pencilsDown - 1)
            lastPencilUp = time
            return []
        case .pointer:
            return []
        case .finger:
            guard var finger = fingers.removeValue(forKey: id) else { return [] }
            finger.moved = max(finger.moved, hypot(point.x - finger.start.x, point.y - finger.start.y))
            // A line, or a dot of the same writing (「い」, a dakuten): the next dot within `fingerLineQuiet` belongs to it too.
            if !cancelled, finger.alone, finger.onPaper, finger.moved >= Self.tapSlop || finger.followsALine { lastLineEnd = time }
            if !cancelled, finger.alone, finger.onPaper, finger.moved >= Self.tapSlop { lastLineItselfEnd = time }
            guard !cancelled, finger.moved < Self.tapAllowance else { return [] }
            finger.ended = time
            finger.pencilDownAtEnd = pencilsDown > 0
            finger.pencilUpBeforeEnd = lastPencilUp.flatMap { $0 <= time ? $0 : nil }
            previousTapEnd = lastTap?.ended
            lastTap = finger
            touchAfterTap = nil
            clicked = false
            guard finger.moved < Self.tapSlop, time - finger.began < ReliefNumbers.holdNoOpen else { return [] }
            return [.tapCandidate(point, time)]
        }
    }

    /// The value of the last tap (`Snapshot.calm` before any, and for a click).
    var snapshot: PencilRecency.Snapshot {
        guard let tap = lastTap, let end = tap.ended, !clicked else { return .calm }
        let sincePencil = tap.pencilUpBeforeEnd.map { end - $0 }
        let afterPrevious = previousTapEnd.map { tap.began - $0 }
        let untilNext = touchAfterTap.map { $0 - end }
        let second = (afterPrevious.map { $0 >= 0 && $0 <= ReliefNumbers.secondTapWithin } ?? false)
            || (untilNext.map { $0 >= 0 && $0 <= ReliefNumbers.secondTapWithin } ?? false)
        return PencilRecency.Snapshot(pencilDown: tap.pencilDownAtEnd, sincePencilUp: sincePencil, held: end - tap.began,
                                      secondTap: second, moved: tap.moved, followsALine: tap.followsALine, isRightAfterALine: tap.isRightAfterALine,
                                      strokeCame: untilNext.map { $0 >= 0 && $0 <= Self.nextStrokeWithin } ?? false)
    }

    /// Does what comes down on the paper at `time` belong to a finger's line, or to a dot of one? The same before and after the watch
    /// was told of that touch (a double tap's recogniser may hear of it first).
    func followsALine(at time: TimeInterval) -> Bool {
        Self.isWithinTheSecond(time, after: lastLineEnd)
    }

    /// Does it come right after the line itself? What opens the day's page asks this (a double tap, a day's number): each dot starts the
    /// second of `followsALine` again, so a person who tapped once more, and once more, for a page that did not come never got it.
    func isRightAfterALine(at time: TimeInterval) -> Bool {
        Self.isWithinTheSecond(time, after: lastLineItselfEnd)
    }

    private static func isWithinTheSecond(_ time: TimeInterval, after end: TimeInterval?) -> Bool {
        end.map { time - $0 >= 0 && time - $0 < ReliefNumbers.fingerLineQuiet } ?? false
    }

    /// The finger that is down now came down right after a line (its dot sinks no slab).
    var fingerFollowsALine: Bool {
        fingers.values.contains { $0.followsALine }
    }

    /// The Pencil now (for hold then up's palm rule): touching, and how long ago it lifted.
    func pencil(now: TimeInterval) -> (down: Bool, sinceUp: TimeInterval?) {
        (pencilsDown > 0, lastPencilUp.map { now - $0 })
    }
}

/// The window's watch (`attach(to:)` once the screen knows its window, as `PencilPhone`).
@MainActor
final class PencilRecency {
    /// What one tap was, fixed when its finger lifted (and by the touch after it): the canvas's `tapLeavesPage` and `onTap` of
    /// the same tap read the same value (§3.2).
    struct Snapshot: Equatable {
        /// A Pencil touched the glass when the tap's finger lifted.
        var pencilDown: Bool
        /// From the Pencil's last lift to the tap's finger lift (s); nil: no Pencil before.
        var sincePencilUp: TimeInterval?
        /// From the tap's finger down to its lift (s); nil: not known.
        var held: TimeInterval?
        /// The tap was the second of a double tap, or a touch began within `ReliefNumbers.secondTapWithin` after it (§3.4:
        /// decided by the touches' times, never by when `onTap` arrived).
        var secondTap: Bool
        /// How far (pt) the tap's finger went from where it came down.
        var moved: CGFloat = 0
        /// The tap's finger came down less than `ReliefNumbers.fingerLineQuiet` after a finger's line (or a dot of one): where a finger
        /// writes, the tap is that writing's dot (「い」, a dakuten, a full stop), so nothing opens and the dot stays.
        var followsALine = false
        /// The same, counted from the line itself (`PencilRecencyBook.isRightAfterALine`).
        var isRightAfterALine = false
        /// A touch began within `PencilRecencyBook.nextStrokeWithin` after the tap: where a finger writes, its next stroke.
        var strokeCame = false

        /// No Pencil, no hold, no double tap (what a watch that saw nothing answers).
        static let calm = Snapshot(pencilDown: false, sincePencilUp: nil, held: nil, secondTap: false)

        /// The Pencil touches or lifted less than `ReliefNumbers.pencilQuiet` ago.
        var pencilQuiet: Bool {
            pencilDown || (sincePencilUp.map { $0 >= 0 && $0 < ReliefNumbers.pencilQuiet } ?? false)
        }

        /// The finger was held `ReliefNumbers.holdNoOpen` or longer (§3.1 17a).
        var heldStill: Bool {
            held.map { $0 >= ReliefNumbers.holdNoOpen } ?? false
        }

        /// A finger that went this far drew a line where a finger writes, for all that UIKit tells its touch as a tap up to 45 pt (the
        /// all-day row's `BandTapRecognizer` has the same reach).
        var drewALine: Bool {
            moved >= PencilRecencyBook.tapSlop
        }

        /// Where a finger writes, this tap on a slab wrote: no card comes, and what it wrote stays.
        var wrote: Bool {
            drewALine || followsALine || strokeCame
        }

        /// The same for a tap on a day's number, which brings the day's page as a double tap does: by the double tap's rule (`WrittenPair`),
        /// for the next strokes would land on that page. The number's frame is as wide as the month's cell, so a letter in the cell's first
        /// line sets out on it.
        var wroteByTheNumber: Bool {
            moved >= WrittenPair.movement || isRightAfterALine || strokeCame || secondTap
        }

        /// A card must not open for this tap (`ReliefTarget.quiet`).
        var quiet: Bool {
            pencilQuiet || heldStill || secondTap
        }
    }

    private(set) var book = PencilRecencyBook()
    /// Any touch began in the window, at the touch's time (the header's swallow forgets its mark; a double tap drops what the
    /// flip built).
    var onTouchBegan: (TimeInterval) -> Void = { _ in }
    /// A finger came down (window point; the pressed slab sinks).
    var onFingerDown: (CGPoint) -> Void = { _ in }
    /// Every change as it comes, before the signals above (a slab sinks as its short tap lifts, before the flip starts building).
    var onChange: (PencilRecencyObserver.Change) -> Void = { _ in }
    /// A finger lifted as a tap candidate (window point, the touch's time): the flip starts building.
    var onTapCandidate: (CGPoint, TimeInterval) -> Void = { _, _ in }
    /// Can a finger write where it comes down (window point)? A swipe on the header, a card or a bar is no line.
    var writesAt: (CGPoint) -> Bool = { _ in true }
    /// 「指でも書く」 on a paper that can be written on.
    var fingerWrites: () -> Bool = { false }
    /// The clock of the touches (`UITouch.timestamp` is the system's uptime).
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }

    private weak var window: UIWindow?
    private var observer: PencilRecencyObserver?

    init() {}

    /// The value of the last tap.
    func snapshot() -> Snapshot {
        book.snapshot
    }

    /// When the last tap's finger came down (the touch's time).
    var tapBegan: TimeInterval? {
        book.lastTap?.began
    }

    /// Where the last finger came down (window pt).
    var lastFingerDown: CGPoint? {
        book.lastFingerDown
    }

    /// The Pencil now (touching, since its lift).
    func pencil() -> (down: Bool, sinceUp: TimeInterval?) {
        book.pencil(now: uptime())
    }

    /// The Pencil touches, or lifted less than `quiet` ago: a finger that rests is the writing hand's.
    func pencilWrites(within quiet: TimeInterval) -> Bool {
        let now = pencil()
        return now.down || (now.sinceUp.map { $0 >= 0 && $0 < quiet } ?? false)
    }

    /// The last tap is the writing hand's (§3.2): the Pencil touched when its finger lifted, had lifted less than
    /// `ReliefNumbers.pencilQuiet` before, or touches now; or a writing finger's dot right after its line. By the finger's own lift,
    /// for a tap that waits for a second one is told later.
    var tapIsTheWritingHands: Bool {
        tapIsThePencilHands || tapWasALinesDot
    }

    /// The same of a double tap (its second touch). By the line itself, as for the pair of touches (`WrittenPair`): made again after a line, it
    /// opens the day.
    var doubleTapIsTheWritingHands: Bool {
        tapIsThePencilHands || (fingerWrites() && snapshot().isRightAfterALine)
    }

    private var tapIsThePencilHands: Bool {
        pencil().down || snapshot().pencilQuiet
    }

    /// The last tap is a writing finger's dot right after its line.
    private var tapWasALinesDot: Bool {
        fingerWrites() && snapshot().followsALine
    }

    /// The last tap is one of two in a row where a finger writes, and was told all the same: they were no double tap, so they are
    /// strokes (the paper's `Snapshot.quiet` for the week's all-day row, whose tap opens a sheet).
    var tapIsOneOfTwoStrokes: Bool {
        guard fingerWrites() else { return false }
        let tap = snapshot()
        return tap.secondTap || tap.strokeCame
    }

    /// The finger that is down is a writing finger's dot right after its line: no slab sinks under it.
    var dotFollowsALine: Bool {
        fingerWrites() && book.fingerFollowsALine
    }

    /// The watch on `window` (once per window; a move to another window moves it).
    func attach(to window: UIWindow) {
        guard window !== self.window else { return }
        detach()
        self.window = window
        let observer = PencilRecencyObserver(target: nil, action: nil)
        observer.watch = self
        observer.onTouch = { [weak self] change in self?.receive(change) }
        window.addGestureRecognizer(observer)
        self.observer = observer
    }

    /// The watch on `window`: for the canvas's own recognisers, which the frozen canvas hands none.
    static func on(_ window: UIWindow?) -> PencilRecency? {
        window?.gestureRecognizers?.lazy.compactMap { ($0 as? PencilRecencyObserver)?.watch }.first
    }

    /// The watch off its window.
    func detach() {
        if let observer { observer.view?.removeGestureRecognizer(observer) }
        observer = nil
        window = nil
    }

    /// One change of a touch (the observer's, or a test's).
    func receive(_ change: PencilRecencyObserver.Change) {
        let signals: [PencilRecencyBook.Signal]
        switch change {
        case .began(let id, let kind, let point, let time):
            signals = book.began(id: id, kind: kind, at: point, time: time, onPaper: kind == .finger && writesAt(point))
        case .moved(let id, let point):
            book.moved(id: id, to: point)
            signals = []
        case .ended(let id, let kind, let point, let time, let cancelled):
            signals = book.ended(id: id, kind: kind, at: point, time: time, cancelled: cancelled)
        }
        onChange(change)
        for signal in signals {
            switch signal {
            case .touchBegan(let time): onTouchBegan(time)
            case .fingerDown(let point): onFingerDown(point)
            case .tapCandidate(let point, let time):
                // The dot of a line opens nothing: no face is built for it while the hand writes on.
                if !tapWasALinesDot { onTapCandidate(point, time) }
            }
        }
    }
}

/// The window's recogniser of the watch: the frozen `InkTouchObserver`'s form (stays `.possible` while something touches,
/// `.failed` when the last touch lifts, never `.began`), with each touch's place and time.
@MainActor
final class PencilRecencyObserver: UIGestureRecognizer {
    enum Change: Equatable {
        case began(id: Int, kind: PencilRecencyBook.Kind, at: CGPoint, time: TimeInterval)
        case moved(id: Int, to: CGPoint)
        case ended(id: Int, kind: PencilRecencyBook.Kind, at: CGPoint, time: TimeInterval, cancelled: Bool)
    }

    var onTouch: (Change) -> Void = { _ in }
    /// Whose it is (`PencilRecency.on`).
    weak var watch: PencilRecency?
    private var down: [ObjectIdentifier: (id: Int, kind: PencilRecencyBook.Kind)] = [:]
    private var nextId = 0

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = [UITouch.TouchType.pencil, .direct, .indirectPointer].map { NSNumber(value: $0.rawValue) }
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        requiresExclusiveTouchType = false
    }

    static func kind(of type: UITouch.TouchType) -> PencilRecencyBook.Kind {
        switch type {
        case .pencil: return .pencil
        case .indirectPointer, .indirect: return .pointer
        default: return .finger
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        for touch in touches {
            let key = ObjectIdentifier(touch)
            guard down[key] == nil else { continue }
            nextId &+= 1
            let entry = (id: nextId, kind: Self.kind(of: touch.type))
            down[key] = entry
            onTouch(.began(id: entry.id, kind: entry.kind, at: touch.location(in: nil), time: touch.timestamp))
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        for touch in touches {
            guard let entry = down[ObjectIdentifier(touch)], entry.kind == .finger else { continue }
            onTouch(.moved(id: entry.id, to: touch.location(in: nil)))
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesEnded(touches, with: event)
        lift(touches, cancelled: false)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesCancelled(touches, with: event)
        lift(touches, cancelled: true)
    }

    private func lift(_ touches: Set<UITouch>, cancelled: Bool) {
        for touch in touches {
            guard let entry = down.removeValue(forKey: ObjectIdentifier(touch)) else { continue }
            onTouch(.ended(id: entry.id, kind: entry.kind, at: touch.location(in: nil), time: touch.timestamp, cancelled: cancelled))
        }
        if down.isEmpty, state == .possible { state = .failed }
    }

    /// UIKit ended the sequence another way: what is still down lifts as cancelled (no tap).
    override func reset() {
        super.reset()
        let left = down.values
        down.removeAll()
        let now = ProcessInfo.processInfo.systemUptime
        for entry in left {
            onTouch(.ended(id: entry.id, kind: entry.kind, at: .zero, time: now, cancelled: true))
        }
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }
}
