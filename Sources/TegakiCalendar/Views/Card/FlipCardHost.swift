import Combine
import Layout
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §2.1, §3.4, §3.5, §3.16 1, 3, 4, 6; 0r-10, 0r-11, 0r-12, 0r-56; L288 1, L289; role F):
// くるり and the card's frame. The host turns a slab over into a card (600 ms open, 470 ms close, `MotionPlan`), keeps one card
// (a day's card may hold one event's card over it), closes it on ×, the header pulled down, the content pulled down at its top,
// the curtain's tap, Esc, ⌘W and VoiceOver's escape, steps to the next or the previous card (the header swiped sideways, ‹ ›,
// ← →), and builds the slab's picture and the card's face in the double tap's wait (§3.4). What a card shows is not the host's:
// the screen gives `content` (role D's `DayCardView` / `EventCardView` plug in there); without it an empty card is shown.
// The decisions are pure (`FlipCardState`, `FlipPrebuild`, `CardChrome`); `FlipCardController` holds them and drives the UIKit
// view (`FlipCardHostView`) that the screen lays over everything (`ReliefCardLayer`).

// MARK: - What a card is about

/// The subject of a card.
enum ReliefCardSubject: Hashable {
    /// A day (`pressed`: the event pressed on the month or the year, which the card scrolls to and lights once).
    case day(DayKey, pressed: String?)
    /// An event (its layout id).
    case event(String)

    /// The same subject regardless of `pressed` (the steps' list holds days without it).
    var stepKey: ReliefCardSubject {
        if case .day(let day, _) = self { return .day(day, pressed: nil) }
        return self
    }
}

/// Where an opening came from (`InkTrace`'s `relief.card.opened source=…`, §5.2 row 10).
enum ReliefCardSource: String, Equatable {
    /// A timed box of the week or the day.
    case box
    /// A bar of the all-day band.
    case bar
    /// A day's slab (the month, the year: its empty part, 「+n件」, a bar or a chip).
    case slab
    /// Hold then up (§3.3).
    case lift
    /// The header's date swiped up (§3.3).
    case header
    /// An item's menu 「この日の中身」, a VoiceOver action, another way in.
    case other
}

/// One opening: what, from where (`from`: the slab on the screen, window pt; nil opens from the middle with a fade) and its
/// neighbours for the steps (`steps`, in order; the subject among them).
struct ReliefCardOpening: Equatable {
    var subject: ReliefCardSubject
    var source: ReliefCardSource
    var from: CGRect?
    var steps: [ReliefCardSubject] = []
    /// How thick the slab is on the paper: the side it shows as it turns (`.flat`: none, 「立体のマス」 off).
    var level: ReliefLevel = .flat
    /// How round its corners are (pt): the paper's own (`FlipCardController.corner`) for a slab of the paper, the heading's for its date.
    var corner: CGFloat = 0
}

// MARK: - The card's state (pure)

/// The host's state (§3.5): one card at a time (an opening while one is shown is refused), a day's card may hold one event's
/// card over it (「開く ›」; 「‹ 12月19日」 goes back), the steps along the neighbours.
struct FlipCardState: Equatable {
    enum Phase: Equatable {
        case closed
        case opening
        case open
        case closing
    }

    private(set) var phase: Phase = .closed
    /// The cards, the base first; at most two (a day's, then one event's over it).
    private(set) var stack: [ReliefCardSubject] = []
    /// The base card's neighbours (step keys), in order.
    private(set) var steps: [ReliefCardSubject] = []
    /// Where the base card came from (window pt); where it goes back to while it shows what it opened with (`ReliefWayBack`).
    private(set) var from: CGRect?
    /// What the base card opened with (‹ › change the base, not this).
    private(set) var first: ReliefCardSubject?
    /// How the base card was opened.
    private(set) var source: ReliefCardSource?

    /// Something of the host is on the screen (the paper is covered).
    var isShown: Bool { phase != .closed }

    /// Does the card keep the finger's long press off the paper (`EventPressMode`, 0r-135)? Not while it goes back: the paper's touches are
    /// its own again (`FlipCardController.takesTouches`), and a press takes longer than the rest of the way. But after the Pencil
    /// (`pencilWrites`) it does: the canvas saw nothing of a Pencil on the card, and the next to come down may be the hand that holds it.
    func stopsPress(pencilWrites: Bool) -> Bool {
        isShown && (phase != .closing || pencilWrites)
    }

    /// The card on top.
    var top: ReliefCardSubject? { stack.last }

    /// One card begins only from the closed state (§3.5 「1 枚だけ」): true when it begins.
    @discardableResult
    mutating func open(_ opening: ReliefCardOpening) -> Bool {
        guard phase == .closed else { return false }
        phase = .opening
        stack = [opening.subject]
        steps = opening.steps.map(\.stepKey)
        from = opening.from
        first = opening.subject
        source = opening.source
        return true
    }

    /// The opening's motion ended.
    mutating func opened() {
        if phase == .opening { phase = .open }
    }

    /// 「開く ›」 of a day's card: the event's card over it (once; never a third).
    @discardableResult
    mutating func push(event id: String) -> Bool {
        guard phase == .open || phase == .opening, stack.count == 1, case .day = stack[0] else { return false }
        stack.append(.event(id))
        return true
    }

    /// 「‹ 12月19日」: back to the day's card.
    @discardableResult
    mutating func back() -> Bool {
        guard phase == .open || phase == .opening, stack.count == 2 else { return false }
        stack.removeLast()
        return true
    }

    /// The card begins to close (from opening or open).
    @discardableResult
    mutating func close() -> Bool {
        guard phase == .opening || phase == .open else { return false }
        phase = .closing
        return true
    }

    /// The closing's motion ended: nothing is shown.
    mutating func closed() {
        guard phase == .closing else { return }
        self = FlipCardState()
    }

    /// Where the base card is among its steps (0-based) and how many there are; nil without steps or with a card over it.
    var position: (index: Int, count: Int)? {
        guard stack.count == 1, let key = stack.first?.stepKey, let index = steps.firstIndex(of: key) else { return nil }
        return (index, steps.count)
    }

    /// The neighbour `step` gives, nil at an end (the card bounces and stays) or without steps.
    func neighbour(_ step: CardStep) -> ReliefCardSubject? {
        guard phase == .open, let position else { return nil }
        let next = step == .next ? position.index + 1 : position.index - 1
        guard steps.indices.contains(next) else { return nil }
        return steps[next]
    }

    /// Steps the base card to its neighbour (true when it moved).
    @discardableResult
    mutating func step(_ step: CardStep) -> Bool {
        guard let subject = neighbour(step) else { return false }
        stack = [subject]
        return true
    }

    /// An edit gave an event another layout id (its time moved: `calendarItemIdentifier@start`): its card and its place among
    /// the steps follow it (true when something changed). The face stays: the margin of the card is still open.
    @discardableResult
    mutating func rename(event old: String, to new: String) -> Bool {
        guard phase != .closed, old != new else { return false }
        let from = ReliefCardSubject.event(old), to = ReliefCardSubject.event(new)
        guard stack.contains(from) || steps.contains(from) else { return false }
        stack = stack.map { $0 == from ? to : $0 }
        steps = steps.map { $0 == from ? to : $0 }
        if first == from { first = to }
        return true
    }

    /// The base card's neighbours as they are now (events came, went or moved while the card shows). Without the base card
    /// among them (its day holds nothing any more) the old ones stay.
    mutating func restep(_ steps: [ReliefCardSubject]) {
        guard phase != .closed, phase != .closing, let base = stack.first?.stepKey else { return }
        let keys = steps.map(\.stepKey)
        if keys.contains(base) { self.steps = keys }
    }

    /// The events changed (an edit saved, an event deleted): an event's card whose event is gone closes, an event card over a
    /// day's goes back to the day (true when something was taken off).
    @discardableResult
    mutating func keep(where exists: (ReliefCardSubject) -> Bool) -> Bool {
        guard phase != .closed, phase != .closing else { return false }
        if stack.count == 2, !exists(stack[1]) {
            stack.removeLast()
            return true
        }
        if let base = stack.first, !exists(base) {
            phase = .closing
            return true
        }
        return false
    }
}

// MARK: - Where a closing card goes (pure)

/// The slab a closing card turns back into (0r-103): the one of what it shows, when that one's middle is on the paper; else the one it
/// came out of, where that is now; else none (the card fades). A card that came out of no slab fades unless ‹ › went on to one.
struct ReliefWayBack: Equatable {
    /// Whose slab it is.
    var subject: ReliefCardSubject?
    var place: ReliefSlabPlace?
    /// The opening's own slab, where it was: the picture it turned comes round again. Else a new one is taken from the paper.
    var isOpenings = true

    /// - `opening`: where the card came from; `origin`: where the paper had that slab then (nil: the paper does not know it).
    /// - `near`: the last slab's middle (an event over midnight has two boxes: the nearest one).
    static func make(_ state: FlipCardState, opening: ReliefSlabPlace?, origin: ReliefSlabPlace?, near: CGPoint?,
                     places: (ReliefCardSubject) -> [ReliefSlabPlace]) -> ReliefWayBack {
        if let base = state.stack.first, base.stepKey != state.first?.stepKey,
           let place = nearest(places(base).filter(\.isMiddleShown), to: near) {
            return ReliefWayBack(subject: base, place: place, isOpenings: false)
        }
        guard let first = state.first, let opening else { return ReliefWayBack(subject: state.first, place: nil) }
        let now = nearest(places(first), to: near)
        if let now, origin.map({ now.isAt($0) }) != true { return ReliefWayBack(subject: first, place: now, isOpenings: false) }
        return ReliefWayBack(subject: first, place: now == nil && origin != nil ? nil : opening)
    }

    static func nearest(_ places: [ReliefSlabPlace], to point: CGPoint?) -> ReliefSlabPlace? {
        guard let point else { return places.first }
        return places.min { $0.distance(to: point) < $1.distance(to: point) }
    }
}

// MARK: - Built in the double tap's wait (pure)

/// The slab's picture and the card's face are built when a finger lifts on a slab (a tap candidate), in the frozen double tap's
/// wait (§3.4, L289). A touch that begins within `ReliefNumbers.secondTapWithin` of that lift (the touches' own times) makes
/// it a double tap: what was built is dropped (the day's page goes the frozen double tap's way).
struct FlipPrebuild: Equatable {
    /// What was built, and when its finger lifted (the touch's time).
    private(set) var built: (subject: ReliefCardSubject, liftedAt: TimeInterval)?
    /// Built while the finger rests on the slab (hold then up, §3.3): good until that finger ends.
    private(set) var held: ReliefCardSubject?

    static func == (a: FlipPrebuild, b: FlipPrebuild) -> Bool {
        a.built?.subject == b.built?.subject && a.built?.liftedAt == b.built?.liftedAt && a.held == b.held
    }

    /// What was built stays good this long after its finger lifted (s): the frozen double tap's wait and a little more for
    /// the single tap to arrive. Older, the opening makes its face anew (the paper, the time and the tools may have changed).
    static var keepFor: TimeInterval { ReliefNumbers.secondTapWithin + 0.25 }

    /// A tap candidate on `subject`'s slab, its finger lifted at `time`: build (true) unless this very lift built it already.
    /// A later lift on the same subject builds anew (what was built for an earlier tap is never shown for this one).
    @discardableResult
    mutating func candidate(_ subject: ReliefCardSubject, liftedAt time: TimeInterval) -> Bool {
        if let built, built.subject == subject, built.liftedAt == time { return false }
        built = (subject, time)
        held = nil
        return true
    }

    /// The finger armed on `subject`'s slab: what is built now stays good while that finger is down.
    mutating func hold(_ subject: ReliefCardSubject) {
        built = nil
        held = subject
    }

    /// A touch began at `time`: within the second tap's time of the built one's lift it is a double tap — dropped (true).
    @discardableResult
    mutating func touchBegan(at time: TimeInterval) -> Bool {
        guard let built, time >= built.liftedAt, time - built.liftedAt <= ReliefNumbers.secondTapWithin else { return false }
        self.built = nil
        return true
    }

    /// The opening at `time` (the touches' clock) takes what was built for `subject` (true) when its finger lifted at most
    /// `keepFor` before, or while its finger is still held; nothing stays built.
    mutating func take(_ subject: ReliefCardSubject, at time: TimeInterval) -> Bool {
        defer { drop() }
        if held == subject { return true }
        guard let built, built.subject == subject else { return false }
        return time >= built.liftedAt && time - built.liftedAt <= Self.keepFor
    }

    /// Nothing stays built.
    mutating func drop() {
        built = nil
        held = nil
    }
}

extension ReliefCardOpening {
    /// A paper rect (lu) on the window (pt), from one point known on both (`paperPoint` on the paper is `windowPoint` on the
    /// window) at `zoom`; nil when the zoom is not a positive number.
    static func windowRect(of rect: CGRect, paperPoint: CGPoint, windowPoint: CGPoint, zoom: CGFloat) -> CGRect? {
        guard zoom.isFinite, zoom > 0, !rect.isNull, !rect.isInfinite else { return nil }
        return CGRect(x: windowPoint.x + (rect.minX - paperPoint.x) * zoom, y: windowPoint.y + (rect.minY - paperPoint.y) * zoom,
                      width: rect.width * zoom, height: rect.height * zoom)
    }
}

// MARK: - The chrome's inputs (pure)

/// What the card's chrome does with an input (§3.5).
enum CardChrome {
    enum Input: Equatable {
        case closeButton
        /// The header pulled (translation, velocity; pt, pt/s, y down) at its end.
        case headerPulled(translation: CGVector, velocity: CGVector)
        /// The header swiped sideways: the swipe's values (`CardGesture.swipe`).
        case headerSwiped(translation: CGVector, velocity: CGVector, startedAfter: TimeInterval, startX: CGFloat, screenWidth: CGFloat)
        /// The content pulled down while it was at its top.
        case contentPulledAtTop(CGVector)
        /// The curtain tapped: the window's watch of that tap, whether the touch was a Pencil's, its radius (pt).
        case curtainTapped(PencilRecency.Snapshot, pencil: Bool, radius: CGFloat)
        case escape
        case commandW
        /// VoiceOver's two-finger Z.
        case accessibilityEscape
        case arrowLeft
        case arrowRight
        /// ‹ or › of the header.
        case stepButton(CardStep)
        /// 「‹ 12月19日」.
        case backButton
    }

    enum Action: Equatable {
        case none
        case close
        case step(CardStep)
        case back
    }

    /// A touch bigger than this (its radius, pt) is a palm (1.5's number): the curtain's tap does not close.
    static let palmRadius: CGFloat = 68

    static func action(_ input: Input) -> Action {
        switch input {
        case .closeButton, .escape, .commandW, .accessibilityEscape:
            return .close
        case .headerPulled(let translation, let velocity):
            return CardGesture.dismiss(fromHeader: translation, velocity: velocity) ? .close : .none
        case .headerSwiped(let translation, let velocity, let startedAfter, let startX, let screenWidth):
            return CardGesture.swipe(translation: translation, velocity: velocity, startedAfter: startedAfter, startX: startX,
                                     screenWidth: screenWidth).map(Action.step) ?? .none
        case .contentPulledAtTop(let translation):
            return CardGesture.dismiss(fromContentAtTop: translation) ? .close : .none
        case .curtainTapped(let snapshot, let pencil, let radius):
            return pencil || snapshot.pencilQuiet || radius > palmRadius ? .none : .close
        case .arrowLeft:
            return .step(.previous)
        case .arrowRight:
            return .step(.next)
        case .stepButton(let step):
            return .step(step)
        case .backButton:
            return .back
        }
    }

    /// The header's counter 「2 / 7」 (the card's words, `card.position`, with the language's numbers; nil without steps).
    static func counter(_ position: (index: Int, count: Int)?) -> String? {
        guard let position, position.count > 1 else { return nil }
        return L.format("card.position", L.count(position.index + 1), L.count(position.count))
    }

    static let counterFont = UIFont.monospacedDigitSystemFont(ofSize: 13, weight: .medium)

    /// The counter's room (pt): 80, so ‹ › stand still from card to card; more only for words that ask for it (never cut).
    static func counterWidth(_ text: String?) -> CGFloat {
        max(80, ceil(((text ?? "") as NSString).size(withAttributes: [.font: counterFont]).width) + 4)
    }

    /// The curtain's darkness: black 35 %, 60 % with Reduce Transparency (§3.5).
    static func curtainAlpha(reduceTransparency: Bool) -> CGFloat {
        reduceTransparency ? 0.6 : 0.35
    }
}

// MARK: - What the card's content can ask

/// The content's ways out (role D's cards call these).
struct ReliefCardActions {
    /// 「開く ›」 of an event in a day's card.
    var openEvent: (String) -> Void = { _ in }
    /// 「‹ 12月19日」.
    var back: () -> Void = {}
    /// ×.
    var close: () -> Void = {}
    /// 「この日のページへ」 (the card closes first).
    var showDay: (DayKey) -> Void = { _ in }
    /// 「編集」 of an event (today's edit sheet over the card).
    var edit: (String) -> Void = { _ in }
    /// 「複製」 of an event (1.5's way: the copy, its toast and its undo).
    var duplicate: (String) -> Void = { _ in }
    /// 「元のページで見る」 of handwriting: its page's id and the day of the card (the card closes first).
    var showSource: (String, DayKey) -> Void = { _, _ in }
    /// A time in a memo pressed: that minute of the day's page (the card closes first, a blue line lights once, §3.7).
    var goToTime: (DayKey, Int) -> Void = { _, _ in }
    /// The content's height (pt) as it lays itself out: the frame's `CardScrollView` scrolls over it (§3.5; the content has
    /// no scroll of its own). The host wraps it.
    var contentHeight: (CGFloat) -> Void = { _ in }
    /// Where the content's parts stand (`CardMark`, the content's points from its top): when something is added above what is being
    /// read, the frame scrolls with it, so that stays where it is (§3.9). The host wraps it.
    var contentMarks: ([String: CGFloat]) -> Void = { _ in }
    /// A place of the content (its own points, from its top) to bring to the middle of what the frame shows (the pressed
    /// event of a day's card, §3.6). The host wraps it.
    var reveal: (CGRect) -> Void = { _ in }
}

/// Where the frame's scroll is (pt): from the content's top to the top of what shows under the header, what shows, and the
/// content's height (the event card's read bar, §3.7).
struct CardScrollPosition: Equatable {
    var offset: CGFloat
    var viewport: CGFloat
    var content: CGFloat
}

/// The empty card shown until the cards' content is given (role D's at the integration): no words, only the card's paper.
struct ReliefCardPlaceholder: View {
    var body: some View {
        Color.clear.frame(minHeight: 200)
    }
}

// MARK: - The controller

/// The host's state and its view; the screen holds one (`@StateObject`).
@MainActor
final class FlipCardController: ObservableObject {
    @Published private(set) var state = FlipCardState() {
        didSet { if state.phase == .closing, oldValue.phase != .closing { closingSince = uptime() } }
    }
    private var closingSince: TimeInterval = 0
    private(set) var prebuild = FlipPrebuild()
    /// The card's content for a subject (role D's views; an empty card without them).
    var content: (ReliefCardSubject, ReliefCardActions) -> AnyView = { _, _ in AnyView(ReliefCardPlaceholder()) }
    /// The content's ways out (the screen's).
    var actions = ReliefCardActions()
    /// The motion (`MotionPlan.make(reduceMotion:)`), read at each opening.
    var reduceMotion: () -> Bool = { UIAccessibility.isReduceMotionEnabled }
    var reduceTransparency: () -> Bool = { UIAccessibility.isReduceTransparencyEnabled }
    /// The curtain's tap reads the window's watch (the Pencil before it).
    var recency: () -> PencilRecency.Snapshot = { .calm }
    /// ⌘Z and ⇧⌘Z while the card shows (§3.10: one row of undo; the screen's book). nil: the card takes neither key.
    var onUndo: (() -> Void)?
    var onRedo: (() -> Void)?
    /// The touches' clock (`UITouch.timestamp` is the system's uptime): the opening takes a face built in the wait only while it
    /// is fresh (`FlipPrebuild.keepFor`).
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    /// The frame's scroll moved or its content changed (the shown face's read bar listens; nil: nobody).
    var onScroll: ((CardScrollPosition) -> Void)?
    /// Has the shown face's margin lines written since it opened (while it is in sight it is what stays, `CardAnchor`)?
    var marginWritten: () -> Bool = { false }
    /// How many times a card's face was made (the tests: one per opening, none at the closing, §3.4).
    private(set) var facesMade = 0
    /// The face made in the wait, with its subject.
    private var builtFace: (subject: ReliefCardSubject, view: UIViewController)?
    /// The view on the screen (none in the tests: the motions end at once).
    weak var host: FlipCardHostView? { didSet { sink.host = host } }
    /// The slab under the finger sinks (§3.4): it goes on into the lift or the card, the same picture.
    let sink = ReliefSink()
    /// The slabs that became thicker by what was just written bounce once (§3.16 2).
    let bouncer = ReliefBouncer()
    /// What shows of a slab's place (window pt; nil: nothing of it): a slab that goes on under the header or the band is lifted and
    /// turned by its part on the paper only (the screen's).
    var onPaper: (CGRect) -> CGRect? = { $0 }
    /// How thick the subject's slab is on the paper now (the screen's; flat where none is drawn).
    var level: (ReliefCardSubject) -> ReliefLevel = { _ in .flat }
    /// How round the corners of the paper's slabs are now (pt; the screen's; 0 where none is drawn).
    var corner: () -> CGFloat = { 0 }
    /// Where the subject's slabs show now, on the paper or in the heading (the screen's). nil: the screen does not say, and the card goes
    /// back to where it came from.
    var places: ((ReliefCardSubject) -> [ReliefSlabPlace])?
    /// The opening's slab as it turned, where the paper had it then, and the middle of the slab the empty place was last at.
    private var opening: ReliefSlabPlace?
    private var origin: ReliefSlabPlace?
    private var near: CGPoint?
    private var looking: Task<Void, Never>?
    /// Runs its work after so many seconds (the tests run it by hand).
    var after: (TimeInterval, @escaping @MainActor () -> Void) -> Void = { delay, work in
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { MainActor.assumeIsolated { work() } }
    }
    /// 1.9: the writing finger's tap that opened the card, while its next stroke may come, and who is told how it ended (true: it was a tap).
    private var late: (stroke: LateStroke, settled: (Bool) -> Void)?
    /// 1.9: the writing finger's tap that opened the card that shows (nil: something else did). What it drew on the paper is no handwriting to the
    /// card, whether it has gone from the page or not (`PaperItemDragController.withoutTapsDot`).
    var tap: TapsMarks?
    /// The time of the touch that asked last (`letsThrough`).
    private var lateAsked: TimeInterval?
    /// The days are counted again once the card rests (`daysChanged`).
    private(set) var countsDays = false
    /// The paper point the canvas last asked about (`reliefSlabAt` at a finger's touch-down, `target` at a tap), its zoom, the
    /// slab's subject there and when it was asked (the touches' clock): the flip's start on the screen and the face built in the
    /// double tap's wait read it.
    var anchor: (paper: CGPoint, zoom: CGFloat, subject: ReliefCardSubject?, time: TimeInterval)?

    init() {
        sink.plan = { [weak self] in MotionPlan.make(reduceMotion: self?.reduceMotion() ?? true) }
        bouncer.pop = { [weak self] rect in
            guard let self, !self.state.isShown else { return }
            self.host?.pop(at: rect, plan: MotionPlan.make(reduceMotion: self.reduceMotion()))
        }
    }

    var isShown: Bool { state.isShown }

    /// Do the touches come to the card? Once it goes back they are the paper's (who writes at once loses nothing), but for the second tap of a
    /// double tap that closed it (`ReliefNumbers.secondTapWithin`): on the paper it would leave a dot or select something.
    var takesTouches: Bool {
        state.isShown && (state.phase != .closing || uptime() - closingSince <= ReliefNumbers.secondTapWithin)
    }

    /// The content's ways out, with the host's own (back, close) wrapped in.
    private var wrappedActions: ReliefCardActions {
        var actions = self.actions
        actions.back = { [weak self] in self?.back() }
        actions.close = { [weak self] in self?.close() }
        actions.openEvent = { [weak self] id in self?.push(event: id) }
        actions.contentHeight = { [weak self] height in self?.host?.contentHeight(height) }
        actions.contentMarks = { [weak self] marks in self?.host?.contentMarks(marks) }
        actions.reveal = { [weak self] rect in self?.host?.reveal(rect) }
        return actions
    }

    /// The margin's canvas of the shown face (role M's `PKCanvasView`, §3.5): the frame's `CardScrollView` lets a finger that
    /// began in it write (「指でも書く」 on) and runs start4 for a second finger.
    func setMargin(_ canvas: UIView, fingerWrites: Bool) {
        host?.setMargin(canvas, fingerWrites: fingerWrites)
    }

    /// The margin's canvas was let go (only that one is forgotten: the next face's may be set already).
    func marginGone(_ canvas: UIView) {
        host?.marginGone(canvas)
    }

    /// A finger or the Pencil is on the card's content, or it still scrolls: what comes to the card waits (§3.9).
    var isHeld: Bool { host?.isHeld ?? false }

    /// The card turns over or goes back (its motion runs): nothing heavy on the main actor now.
    var isTurning: Bool { host?.isTurning ?? false }

    /// Handwriting or items come to the shown card now, not by a tap on it: what is being read stays where it is (§3.9).
    func arrives() {
        host?.arrives()
    }

    /// What comes to the card now slides what stands below it (else it is there at once: reduced motion, the card still turning
    /// over, or it comes above what is being read).
    var arrivalSlides: Bool { !reduceMotion() && host?.arrivalSlides == true }

    /// 「指でも書く」 changed while a card shows.
    func setFingerWrites(_ on: Bool) {
        host?.setFingerWrites(on)
    }

    /// The face on top made again (an edit saved: the content reads its facts anew), without motion.
    func reloadTop() {
        guard state.phase == .open || state.phase == .opening, let top = state.top else { return }
        host?.showTop(makeFace(top), stacked: state.stack.count == 2)
    }

    /// A card's face for `subject` (counted).
    func makeFace(_ subject: ReliefCardSubject) -> UIViewController {
        facesMade += 1
        let link = CardFaceLink()
        let controller = UIHostingController(rootView: AnyView(CardFaceRoot(link: link, content: content(subject, wrappedActions))))
        controller.view.backgroundColor = .clear
        // The frame keeps the card off the clock and the home line itself (`cardFrame`): no second margin inside the face.
        controller.safeAreaRegions = []
        // A face is made before it lies on the card (under the resting finger, in the double tap's wait): light from its first drawing.
        controller.overrideUserInterfaceStyle = .light
        link.face = controller
        link.tell = { [weak self] headings, face in self?.host?.show(headings: headings, of: face) }
        link.show = { [weak self] id in self?.host?.show(heading: id) }
        return controller
    }

    /// A tap candidate on `subject`'s slab (its finger lifted at `time`): the face is made now, in the double tap's wait.
    func prepare(_ subject: ReliefCardSubject, liftedAt time: TimeInterval, tap: TapsMarks? = nil) {
        guard !state.isShown else { return }
        self.tap = tap
        if prebuild.candidate(subject, liftedAt: time) {
            let made = makeFace(subject)
            builtFace = (subject, made)
            // The first card's first layout takes 70 ms and more: done in the wait too, a turn later, for the wait's clock starts after this one.
            DispatchQueue.main.async { [weak self] in
                guard let self, self.builtFace?.view === made else { return }
                self.host?.measure(made)
            }
        }
    }

    /// A touch began (the window's watch, its time): a double tap drops what was built.
    func touchBegan(at time: TimeInterval) {
        if prebuild.touchBegan(at: time) { builtFace = nil }
        host?.stopPlaying()
    }

    // MARK: Hold then up (§3.3)

    /// The finger armed on `subject`'s slab at `rect` (window pt; nil: not known, nothing rises): the slab rises one step (the
    /// iPhone's selection haptic) and the card's face is made under the resting finger, so the flip starts at once.
    func liftArmed(_ subject: ReliefCardSubject, at rect: CGRect?) {
        guard !state.isShown else { return }
        prebuild.hold(subject)
        let sunk = sink.take(subject)
        builtFace = (subject, makeFace(subject))
        host?.lift(at: sunk?.rect ?? rect.flatMap(onPaper), level: level(subject), plan: MotionPlan.make(reduceMotion: reduceMotion()))
    }

    /// The slab tilts with the finger (`progress` 0…1, the way up to the flip; none with reduced motion).
    func liftTilted(_ progress: CGFloat) {
        guard !state.isShown else { return }
        host?.tilt(progress, plan: MotionPlan.make(reduceMotion: reduceMotion()))
    }

    /// The finger ended without opening: the slab sits down again (`springs`: let go or put back; else another gesture took it)
    /// and what was made for it is dropped.
    func liftEnded(springs: Bool) {
        guard !state.isShown else { return }
        prebuild.drop()
        builtFace = nil
        host?.settle(springs: springs)
    }

    /// Lights `rect` (window pt) once in the app's blue (§3.7 a memo's time, §3.8 「紙の上で見る」): over the paper, no touch.
    func glow(_ rect: CGRect) {
        host?.glow(rect, plan: MotionPlan.make(reduceMotion: reduceMotion()))
    }

    /// The one-time tip's slab tilts once (§3.16 11).
    func nod(at rect: CGRect, level: ReliefLevel) {
        host?.nod(at: rect, level: level, plan: MotionPlan.make(reduceMotion: reduceMotion()))
    }

    // MARK: The next stroke that comes late (1.9, `LateStroke`)

    /// Does a touch at `point` (window pt) at `time` go to the paper under the card that has just begun to turn? Without a time (a view that
    /// asks what lies at a point): as the last touch, the clock before any.
    func letsThrough(_ point: CGPoint, at time: TimeInterval?) -> Bool {
        guard let late else { return false }
        if let time { lateAsked = time }
        return late.stroke.lets(point, at: lateAsked ?? uptime())
    }

    /// One change of the window's touches (the watch's).
    func receive(_ change: PencilRecencyObserver.Change) {
        guard var stroke = late?.stroke else { return }
        let step = stroke.receive(change)
        late?.stroke = stroke
        switch step {
        case .none: break
        case .tap: settleTap(true)
        case .stroke, .others:
            settleTap(step == .others)
            closeNow()
        }
    }

    /// The app goes to the background: no stroke comes to the card that just opened, and what its tap drew goes before the pages are saved.
    func tapEnds() { settleTap(true) }

    private func settleTap(_ wasATap: Bool) {
        guard let settled = late?.settled else { return }
        late = nil
        lateAsked = nil
        settled(wasATap)
    }

    /// The card is up and no finger came through it: the tap was one.
    private func waitForAStroke(_ stroke: LateStroke, settled: @escaping (Bool) -> Void) {
        late = (stroke, settled)
        lateAsked = nil
        stroke.after(LateStroke.within, now: uptime(), timer: after) { [weak self] in
            guard let self, let late = self.late, late.stroke.lifted == stroke.lifted, late.stroke.id == nil else { return }
            self.settleTap(true)
        }
    }

    /// Opens a card (false while one is shown: one at a time). `late`: the writing finger's tap that opens it; `settled` hears whether it was a
    /// tap (true: what it drew goes) or the first stroke of a letter (false: the card has gone again, 1.9). `tap`: what that one drew.
    @discardableResult
    func open(_ opening: ReliefCardOpening, tap: TapsMarks? = nil, late: LateStroke? = nil, settled: @escaping (Bool) -> Void = { _ in }) -> Bool {
        var opening = opening
        if let sunk = sink.take(opening.subject) {
            // A bar's card comes from the middle: the sunk bar fades as it comes.
            if opening.source != .bar { opening.from = sunk.rect }
        } else if [.box, .slab, .lift].contains(opening.source) {
            opening.from = opening.from.flatMap(onPaper)
        }
        opening.level = level(opening.subject)
        if [.box, .slab, .lift].contains(opening.source) { opening.corner = corner() }
        guard state.open(opening) else {
            if late != nil { settled(true) }
            return false
        }
        self.tap = tap
        if let late { waitForAStroke(late, settled: settled) }
        self.opening = opening.from.map { ReliefSlabPlace(rect: $0, corner: opening.corner) }
        near = opening.from.map { CGPoint(x: $0.midX, y: $0.midY) }
        origin = opening.from == nil ? nil : ReliefWayBack.nearest(places?(opening.subject) ?? [], to: near)
        InkTrace.note("relief.card.opened source=\(opening.source.rawValue)")
        let face: UIViewController
        if prebuild.take(opening.subject, at: uptime()), let built = builtFace, built.subject == opening.subject {
            face = built.view
        } else {
            face = makeFace(opening.subject)
        }
        builtFace = nil
        if let host {
            host.present(opening, face: face, plan: MotionPlan.make(reduceMotion: reduceMotion())) { [weak self] in
                self?.state.opened()
            }
        } else {
            state.opened()
        }
        return true
    }

    /// 「開く ›」: an event's card over the day's.
    func push(event id: String) {
        guard state.push(event: id) else { return }
        host?.showTop(makeFace(.event(id)), stacked: true)
    }

    /// 「‹ 12月19日」.
    func back() {
        guard state.back(), let top = state.top else { return }
        host?.showTop(makeFace(top), stacked: false)
    }

    /// Closes the card (from opening or open); the slab goes back to its place.
    func close() {
        guard state.close() else { return }
        prebuild.drop()
        builtFace = nil
        goBack()
    }

    /// The card turns back into its slab as it is now (what was written in the card may have made it thicker).
    private func goBack() {
        looking?.cancel()
        guard let host else { return state.closed() }
        let way = wayBack
        host.dismiss(to: way.place, isOpenings: way.isOpenings, level: way.subject.map(level) ?? .flat,
                     plan: MotionPlan.make(reduceMotion: reduceMotion())) { [weak self] in
            self?.state.closed()
        }
    }

    /// The slab the card would turn back into now.
    var wayBack: ReliefWayBack {
        guard let places else { return ReliefWayBack(subject: state.first, place: opening) }
        return ReliefWayBack.make(state, opening: opening, origin: origin, near: near, places: places)
    }

    /// The empty place on the paper is that slab's, and no other's (`within`: how long the change takes).
    private func moveHollow(within seconds: TimeInterval) {
        guard places != nil, state.phase == .open, let host else { return }
        let place = wayBack.place
        if let place { near = CGPoint(x: place.rect.midX, y: place.rect.midY) }
        host.hollowGoes(to: place, within: seconds)
    }

    /// The screen has another size while the card shows (turned): the paper lays itself out in its own time, so the empty place waits until
    /// two looks give the same.
    func screenChanged() {
        guard places != nil, state.phase == .opening || state.phase == .open else { return }
        host?.hollowGoes(to: nil)
        looking?.cancel()
        looking = Task { @MainActor [weak self] in
            var last: ReliefWayBack?
            for _ in 0..<50 {
                try? await Task.sleep(for: .milliseconds(60))
                guard !Task.isCancelled, let self, self.state.isShown, self.state.phase != .closing else { return }
                guard self.state.phase == .open else { continue }
                let now = self.wayBack
                if now == last { return self.moveHollow(within: 0) }
                last = now
            }
        }
    }

    /// Steps to the next or the previous card (a bounce at an end).
    func step(_ step: CardStep) {
        guard state.step(step), let top = state.top else {
            host?.bounce(step)
            return
        }
        host?.showTop(makeFace(top), stacked: false, step: step)
        moveHollow(within: MotionPlan.make(reduceMotion: reduceMotion()).step)
    }

    /// One input of the chrome.
    func input(_ input: CardChrome.Input) {
        switch CardChrome.action(input) {
        case .none: break
        case .close: close()
        case .step(let step): self.step(step)
        case .back: back()
        }
    }

    /// An edit gave the event another id: its card follows it, its face and its margin as they are.
    func rename(event old: String, to new: String) {
        guard state.rename(event: old, to: new) else { return }
        host?.setNeedsLayout()
    }

    /// The base card's neighbours as they are now (the events changed while the card shows).
    func restep(_ steps: [ReliefCardSubject]) {
        let before = state.steps
        state.restep(steps)
        if state.steps != before { host?.setNeedsLayout() }
        // An edit moved what the card shows, or took the slab it came out of away.
        moveHollow(within: 0)
    }

    /// The days that hold something changed while a day's card shows (the day index was built after the card had opened, or iCloud brought a
    /// page): the card takes its neighbours as they are then, once it lies still and no hand is on it. Only 「2 / 7」 and ‹ › change; the face
    /// stays and VoiceOver is told nothing. Asked again meanwhile, they are still counted once.
    func daysChanged(_ steps: @escaping (ReliefCardSubject) -> [ReliefCardSubject]) {
        guard !countsDays, state.phase == .opening || state.phase == .open, case .day? = state.stack.first else { return }
        countsDays = true
        Task { @MainActor [weak self] in
            repeat { try? await Task.sleep(for: .milliseconds(60)) } while self?.daysWait == true
            guard let self else { return }
            self.countsDays = false
            guard self.state.phase == .open, let base = self.state.stack.first, case .day = base else { return }
            var now = self.state
            now.restep(steps(base))
            if now != self.state { self.restep(now.steps) }
        }
    }

    /// The card still opens, moves or is held.
    private var daysWait: Bool {
        state.phase == .opening || (state.phase == .open && host?.isAtRest == false)
    }

    /// The events changed: a card whose event is gone closes (or goes back to its day).
    func keep(where exists: (ReliefCardSubject) -> Bool) {
        let wasClosing = state.phase == .closing
        guard state.keep(where: exists) else { return }
        if state.phase == .closing, !wasClosing {
            goBack()
        } else if let top = state.top {
            host?.showTop(makeFace(top), stacked: false)
        }
    }

    /// Everything stops (the account changed, 全て消す, the app went to the background with the card opening): the card goes
    /// at once, without motion.
    func closeNow() {
        settleTap(true)
        sink.stop()
        bouncer.stop()
        host?.stopPlaying()
        prebuild.drop()
        builtFace = nil
        guard state.isShown else {
            host?.settle(springs: false)
            return
        }
        if state.phase != .closing { state.close() }
        host?.removeAll()
        state.closed()
    }
}

// MARK: - The view

/// The UIKit layer over the screen: the curtain, the hollow at the slab's place, the card and its motion. Lets every touch
/// through while nothing is shown.
@MainActor
final class FlipCardHostView: UIView {
    weak var controller: FlipCardController?
    private let curtain = UIView()
    private let hollow = UIView()
    private let card = UIView()
    private let header = UIView()
    private let closeButton = UIButton(type: .system)
    private let previousButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let backButton = UIButton(type: .system)
    private let counter = UILabel()
    private let scroll = CardScrollView()
    /// The head's paper (what scrolls under the head does not show through it) and, under the head, the title of the section
    /// being read (§3.7).
    private let headPaper = UIView()
    private let strip = CardHeadingStrip()
    /// The shown face's headings, as its content told them.
    private var headings: [CardHeading] = []
    private var face: UIViewController?
    private var touchDownTime: TimeInterval?
    /// In the window's coordinates.
    private var touchDown: CGPoint = .zero
    private var animating = false
    /// The motion's number: each opening, closing and removal takes the next one, and a motion's completion does nothing once
    /// another has begun (an opening closed half way must not show the card again nor mark the next card open).
    private var motion = 0
    /// An opening's motion runs (its completion has not come).
    private var isOpening = false
    /// The content's height as it told it (`ReliefCardActions.contentHeight`); nil: measured by the hosting view.
    private var contentHeight: CGFloat?
    /// What the card is as tall as (its content and the head; `CardSize`: 470 to its largest); nil: as tall as it may be.
    private var tall: CGFloat?
    /// The face is new, or the screen has another size: the next height the content tells is taken as it is.
    private var isFresh = true
    private var laidOut = CGSize.zero
    /// The card has not come round yet: it stands on its edge behind the slab's picture (`edge`), seen by nobody, but drawn: its first
    /// drawing would stand in the middle of the turn.
    private var isOnEdge = false {
        didSet {
            card.layer.zPosition = isOnEdge ? -1_000 : 0
            card.isUserInteractionEnabled = !isOnEdge
            card.accessibilityElementsHidden = isOnEdge
        }
    }
    /// A place asked before the content was laid out tall enough (`reveal`), shown once at the next layout.
    private var pendingReveal: CGRect?
    /// Where the content's parts stand, as it last told (`ReliefCardActions.contentMarks`).
    private var marks: [String: CGFloat] = [:]
    /// How far the scroll goes with its content at the next layout (once the content's new height is the scroll's).
    private var pendingMove: CGFloat = 0
    /// How many arrivals (`arrives`) are being laid out: only for them the scroll goes with its content (a memo the reader opens
    /// or folds stays where it was tapped).
    private var arriving = 0
    /// The slab's picture under a held finger (hold then up, §3.3): it rises, tilts with the finger and turns into the card.
    private(set) var lifted: SlabPicture?
    /// The slab's picture the opening turned over: the card comes back to it (or a new one, of the slab it goes to).
    private var home: SlabPicture?
    /// Where the finger last tilted it to (degrees), when, and how fast it was going (degrees a second): the card goes on from there.
    private var turning = (degrees: CGFloat(0), at: TimeInterval(0), speed: CGFloat(0))
    /// The clock the finger's speed is read from.
    var clock: () -> TimeInterval = { CACurrentMediaTime() }
    /// The slab's picture sunk under the finger (§3.4), or on its way up again.
    private(set) var pressed: UIView?
    private var rising = false
    /// The slabs' pictures that move by themselves (the bounce after writing, the tip's tilt): gone at once when a finger or the
    /// Pencil comes.
    private(set) var playing: [UIView] = []
    /// The light of `glow(_:plan:)` (it stays a subview, over everything; hidden while nothing is lit).
    private let light = UIView()
    private var lights = 0

    /// The header's height (pt).
    static let headerHeight: CGFloat = 52
    /// The card's corner (pt).
    static let corner: CGFloat = 18
    /// Deeper than half of any card (pt).
    static let depth: CGFloat = 10_000

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        hollow.backgroundColor = PaperPalette.color(hex: ReliefPalette.paper)
        hollow.alpha = 0
        addSubview(hollow)
        curtain.backgroundColor = .black
        curtain.alpha = 0
        curtain.isAccessibilityElement = false
        addSubview(curtain)
        card.backgroundColor = PaperPalette.color(hex: ReliefPalette.paper)
        card.layer.cornerRadius = Self.corner
        card.layer.cornerCurve = .continuous
        card.layer.shadowColor = UIColor(red: 0.27, green: 0.2, blue: 0.13, alpha: 1).cgColor
        card.layer.shadowOpacity = 0.25
        card.layer.shadowRadius = 24
        card.layer.shadowOffset = CGSize(width: 0, height: 10)
        card.accessibilityViewIsModal = true
        card.isHidden = true
        scroll.alwaysBounceVertical = true
        scroll.delegate = self
        scroll.layer.cornerRadius = Self.corner
        scroll.layer.cornerCurve = .continuous
        scroll.clipsToBounds = true
        // The head is the only margin at the top (`layoutCard`), and its paper is the edge (no system blur under it).
        scroll.contentInsetAdjustmentBehavior = .never
        if #available(iOS 26.0, *) { scroll.topEdgeEffect.isHidden = true }
        card.addSubview(scroll)
        card.addSubview(strip)
        card.addSubview(header)
        // The card is paper in dark mode too (§3.13): its words and its sheets of glass are drawn for the light one.
        card.overrideUserInterfaceStyle = .light
        buildHeader()
        let tap = UITapGestureRecognizer(target: self, action: #selector(curtainTapped(_:)))
        tap.delegate = self
        tap.allowedTouchTypes = [UITouch.TouchType.direct, .indirectPointer, .pencil].map { NSNumber(value: $0.rawValue) }
        curtain.addGestureRecognizer(tap)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(headerPanned(_:)))
        pan.delegate = self
        header.addGestureRecognizer(pan)
        scroll.onPulledAtTop = { [weak self] translation in self?.controller?.input(.contentPulledAtTop(translation)) }
        light.isUserInteractionEnabled = false
        light.isHidden = true
        light.backgroundColor = ReliefInk.accent.withAlphaComponent(0.18)
        light.layer.borderColor = ReliefInk.accent.cgColor
        light.layer.borderWidth = 2
        light.layer.cornerRadius = 4
        addSubview(light)
        // Siblings are cut where they cross in depth: a card turning at the paper's depth lies half behind the curtain. What stays
        // flat lies deeper than any card reaches as it turns, the light nearer. The hollow is the paper's, under the curtain: it darkens
        // with the page instead of lighting up in it.
        hollow.layer.zPosition = -2 * Self.depth
        curtain.layer.zPosition = -Self.depth
        light.layer.zPosition = Self.depth
        isHidden = true
    }

    required init?(coder: NSCoder) {
        nil
    }

    private func buildHeader() {
        header.backgroundColor = .clear
        headPaper.backgroundColor = PaperPalette.color(hex: ReliefPalette.paper)
        headPaper.layer.cornerRadius = Self.corner
        headPaper.layer.cornerCurve = .continuous
        headPaper.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        headPaper.isUserInteractionEnabled = false
        header.addSubview(headPaper)
        let grabber = UIView(frame: CGRect(x: 0, y: 6, width: 36, height: 5))
        grabber.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        grabber.layer.cornerRadius = 2.5
        grabber.tag = 1
        header.addSubview(grabber)
        for (button, symbol) in [(closeButton, "xmark"), (previousButton, "chevron.left"), (nextButton, "chevron.right"),
                                 (backButton, "chevron.backward")] {
            var configuration = Self.floatingButton()
            configuration.image = UIImage(systemName: symbol)
            configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(pointSize: 15, weight: .semibold)
            configuration.baseForegroundColor = PaperPalette.color(hex: ReliefPalette.ink1)
            configuration.cornerStyle = .capsule
            configuration.titleLineBreakMode = .byTruncatingTail
            button.configuration = configuration
            header.addSubview(button)
        }
        closeButton.accessibilityLabel = L.text("event.close")
        // ‹ › and 「‹ 12月19日」 are named at each layout (a day's or an event's steps, the day's title).
        closeButton.accessibilityIdentifier = "card.close"
        previousButton.accessibilityIdentifier = "card.previous"
        nextButton.accessibilityIdentifier = "card.next"
        backButton.accessibilityIdentifier = "card.back"
        closeButton.addAction(UIAction { [weak self] _ in self?.controller?.input(.closeButton) }, for: .primaryActionTriggered)
        previousButton.addAction(UIAction { [weak self] _ in self?.controller?.input(.stepButton(.previous)) }, for: .primaryActionTriggered)
        nextButton.addAction(UIAction { [weak self] _ in self?.controller?.input(.stepButton(.next)) }, for: .primaryActionTriggered)
        backButton.addAction(UIAction { [weak self] _ in self?.controller?.input(.backButton) }, for: .primaryActionTriggered)
        counter.font = CardChrome.counterFont
        counter.textColor = PaperPalette.color(hex: ReliefPalette.ink2)
        counter.textAlignment = .center
        header.addSubview(counter)
    }

    /// The floating buttons' form: Liquid Glass on iOS 26 and later (the system's own glass button: a glass effect given as a
    /// button's background is drawn as a square with an edge, whatever its corners), the regular material before (§3.5); the
    /// paper's colour with Reduce Transparency.
    static func floatingButton() -> UIButton.Configuration {
        let reduce = UIAccessibility.isReduceTransparencyEnabled
        if !reduce, #available(iOS 26.0, *) { return .glass() }
        var configuration = UIButton.Configuration.plain()
        configuration.background = .clear()
        if reduce {
            configuration.background.backgroundColor = PaperPalette.color(hex: ReliefPalette.paper)
        } else {
            configuration.background.visualEffect = UIBlurEffect(style: .systemMaterial)
        }
        return configuration
    }

    // MARK: Touches pass through while nothing is shown

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !isHidden, let controller, controller.takesTouches else { return nil }
        // 1.9: a writing finger's next stroke may come as the card begins to turn.
        if event.map({ $0.type == .touches }) ?? true, controller.letsThrough(convert(point, to: nil), at: event?.timestamp) { return nil }
        guard let hit = super.hitTest(point, with: event) else { return curtain }
        // What the section's title hides takes no touch (a link or the margin under it); the scroll does.
        if hit !== scroll, hit.isDescendant(of: scroll), stripHides(convert(point, to: card)) { return scroll }
        return hit
    }

    /// Does the section's title lie over this point of the card?
    private func stripHides(_ point: CGPoint) -> Bool {
        (Self.headerHeight..<Self.headerHeight + strip.hides).contains(point.y)
    }

    // MARK: Layout

    private var cardFrame: CGRect {
        Self.cardFrame(in: bounds.size, safe: safe, content: tall)
    }

    /// `CardSize` on the part of the screen the card may use: all of it, but in the iPhone's form not the clock, the camera and
    /// the home line (the head's buttons would lie under them; `CardSize`'s own margins count into theirs). `content`: what the card
    /// holds, its head with it.
    static func cardFrame(in size: CGSize, safe: UIEdgeInsets, content: CGFloat? = nil) -> CGRect {
        guard CardSize.isCompact(width: size.width) else { return CardSize.frame(in: size, contentHeight: content) }
        let own = CardSize.compactVerticalMargin / 2
        let top = max(0, safe.top - own), bottom = max(0, safe.bottom - own)
        return CardSize.frame(in: CGSize(width: size.width, height: max(0, size.height - top - bottom)), contentHeight: content).offsetBy(dx: 0, dy: top)
    }

    /// The window's margins that reach into the host. Not the host's own: it is hidden until a card shows, and a hidden view has
    /// none, so the card would fly to a place under the clock and jump at the end.
    private var safe: UIEdgeInsets {
        guard let window else { return safeAreaInsets }
        let mine = convert(bounds, to: nil), all = window.bounds, margins = window.safeAreaInsets
        return UIEdgeInsets(top: max(0, margins.top - mine.minY), left: max(0, margins.left - mine.minX),
                            bottom: max(0, margins.bottom - (all.maxY - mine.maxY)), right: max(0, margins.right - (all.maxX - mine.maxX)))
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        curtain.frame = bounds
        if bounds.size != laidOut {
            if laidOut != .zero { controller?.screenChanged() }
            laidOut = bounds.size
            isFresh = true
        }
        guard !animating, !card.isHidden else { return }
        card.transform3D = CATransform3DIdentity
        card.frame = cardFrame
        layoutCard()
    }

    private func layoutCard() {
        let size = card.bounds.size
        header.frame = CGRect(x: 0, y: 0, width: size.width, height: Self.headerHeight)
        headPaper.frame = header.bounds
        scroll.frame = CGRect(origin: .zero, size: size)
        scroll.contentInset.top = Self.headerHeight
        if let grabber = header.viewWithTag(1) { grabber.center = CGPoint(x: size.width / 2, y: 8.5) }
        let side: CGFloat = 36, y: CGFloat = 12
        closeButton.frame = CGRect(x: size.width - side - 12, y: y, width: side, height: side)
        let stacked = controller?.state.stack.count == 2
        backButton.isHidden = !stacked
        let backTitle = Self.backTitle(controller?.state.stack ?? [])
        if backButton.configuration?.title != backTitle { backButton.configuration?.title = backTitle }
        backButton.accessibilityLabel = backTitle
        // Over a day's card there is no ‹ › and no counter (`position`): the day's title has the row as far as ×, on one line.
        let backWidth = backTitle == nil ? side : min(max(side, backButton.sizeThatFits(CGSize(width: 400, height: side)).width),
                                                      max(side, closeButton.frame.minX - 8 - 12))
        backButton.frame = CGRect(x: 12, y: y, width: backWidth, height: side)
        card.accessibilityIdentifier = Self.identifier(of: controller?.state.top)
        let names = Self.stepNames(controller?.state.stack.first)
        previousButton.accessibilityLabel = names.previous
        nextButton.accessibilityLabel = names.next
        let counterText = CardChrome.counter(controller?.state.position)
        counter.text = counterText
        counter.isHidden = counterText == nil
        previousButton.isHidden = counterText == nil
        nextButton.isHidden = counterText == nil
        let room = min(CardChrome.counterWidth(counterText), max(0, size.width - 2 * (12 + side + 8 + side)))
        counter.frame = CGRect(x: (size.width - room) / 2, y: y, width: room, height: side)
        previousButton.frame = CGRect(x: counter.frame.minX - side, y: y, width: side, height: side)
        nextButton.frame = CGRect(x: counter.frame.maxX, y: y, width: side, height: side)
        if let face {
            let width = size.width
            let fitted = contentHeight ?? Self.fitted(face, width: width)
            let height = max(size.height - Self.headerHeight, fitted)
            if face.view.frame.size != CGSize(width: width, height: height) {
                face.view.frame = CGRect(x: 0, y: 0, width: width, height: height)
            }
            // Read before the new size: a scroll view that shrinks moves its offset by itself.
            let offset = scroll.contentOffset.y
            if scroll.contentSize != CGSize(width: width, height: height) {
                scroll.contentSize = CGSize(width: width, height: height)
            }
            if pendingMove != 0 {
                let inset = scroll.adjustedContentInset.top
                let lowest = max(-inset, height - scroll.bounds.height)
                UIView.performWithoutAnimation { scroll.contentOffset.y = min(max(-inset, offset + pendingMove), lowest) }
                pendingMove = 0
            }
            if let rect = pendingReveal, height >= rect.maxY {
                pendingReveal = nil
                reveal(rect)
            }
            tellScroll()
        }
    }

    /// How tall the face's content is at `width`, as its hosting view measures it.
    private static func fitted(_ face: UIViewController, width: CGFloat) -> CGFloat {
        face.view.systemLayoutSizeFitting(CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
                                          withHorizontalFittingPriority: .required, verticalFittingPriority: .fittingSizeLevel).height
    }

    /// The back button's words: the day's title under an event's card opened from it (「‹ 12月19日」, §3.7); nil otherwise.
    static func backTitle(_ stack: [ReliefCardSubject]) -> String? {
        guard stack.count == 2, case .day(let day, _) = stack[0] else { return nil }
        return EventDateText.dayTitle(day, language: L.language)
    }

    /// The names of ‹ and › (§3.15: the card's buttons are named): a day's card steps to the previous and the next day, an
    /// event's to the previous and the next event.
    static func stepNames(_ base: ReliefCardSubject?) -> (previous: String, next: String) {
        if case .day = base { return (L.text("header.previous.day"), L.text("header.next.day")) }
        return (L.text("card.previous.event"), L.text("card.next.event"))
    }

    /// The card's name for the UI tests (§5.5; never spoken): what the shown face is of.
    static func identifier(of top: ReliefCardSubject?) -> String? {
        switch top {
        case .day: return "card.day"
        case .event: return "card.event"
        case nil: return nil
        }
    }

    // MARK: The content in the frame's scroll

    /// The shown face told where its headings are.
    func show(headings: [CardHeading], of face: UIViewController?) {
        guard face === self.face else { return }
        self.headings = headings
        showHeading()
    }

    /// The table of contents was pressed: the heading comes to its place under the head.
    func show(heading id: String) {
        guard let heading = headings.first(where: { $0.id == id }) else { return }
        let inset = scroll.contentInset.top
        let lowest = max(-inset, scroll.contentSize.height - scroll.bounds.height)
        scroll.setContentOffset(CGPoint(x: 0, y: min(max(-inset, CardHeadings.offset(of: heading) - inset), lowest)),
                                animated: controller?.reduceMotion() == false)
    }

    /// The title of the section being read, under the head.
    private func showHeading() {
        strip.update(headings, offset: scroll.contentOffset.y + scroll.contentInset.top, width: card.bounds.width, y: Self.headerHeight)
    }

    /// The title that stays under the head (the tests read it).
    var shownHeading: CardHeading? { strip.heading }

    /// The content told its height (`ReliefCardActions.contentHeight`): the card is laid out again when it changed.
    func contentHeight(_ height: CGFloat) {
        guard height.isFinite, height >= 0 else { return }
        if let old = contentHeight, abs(old - height) < 0.5 { return }
        contentHeight = height
        let before = cardFrame.size
        tall = Self.tall(tall, content: height + Self.headerHeight, isFresh: isFresh, isHeld: isHeld || controller?.marginWritten() == true)
        isFresh = false
        setNeedsLayout()
        // A card that lies on the screen gets taller softly; one that still turns takes its size as it comes round.
        let plan = MotionPlan.make(reduceMotion: controller?.reduceMotion() ?? false)
        guard cardFrame.size != before, !animating, !card.isHidden, plan.moves else { return }
        UIView.animate(withDuration: plan.step, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) { self.layoutIfNeeded() }
    }

    /// The height the card is as tall as once its content tells `content`: a new face's as it is; then it only gets taller, by what comes
    /// or is opened, never shorter under the reader, and it stays while a hand is on it and once the margin is written on.
    static func tall(_ shown: CGFloat?, content: CGFloat, isFresh: Bool, isHeld: Bool) -> CGFloat {
        guard let shown, !isFresh else { return content }
        return isHeld ? shown : max(shown, content)
    }

    /// Something comes to the content in this turn of the run loop.
    func arrives() {
        arriving += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in self?.arriving -= 1 }
    }

    /// The content told where its parts stand: when something came above what is being read, the scroll goes with it at once.
    func contentMarks(_ new: [String: CGFloat]) {
        let old = marks
        marks = new
        guard face != nil, !old.isEmpty, arriving > 0 else { return }
        let move = CardAnchor.shift(old: old, new: new, inView)
        guard abs(move) >= 0.5 else { return }
        pendingMove += move
        setNeedsLayout()
    }

    /// What the frame shows of the content.
    private var inView: CardAnchor.View {
        let inset = scroll.adjustedContentInset.top
        return CardAnchor.View(top: scroll.contentOffset.y + inset, height: max(0, scroll.bounds.height - inset), content: scroll.contentSize.height,
                               writing: controller?.marginWritten() == true)
    }

    var isHeld: Bool { scroll.tracker.count > 0 || scroll.isTracking || scroll.isDragging || scroll.isDecelerating }

    var isTurning: Bool { animating }

    /// The card lies still (no turn, no step to a neighbour, no bounce at an end) and no hand is on it, on its head neither.
    var isAtRest: Bool {
        !animating && !isHeld && card.layer.animationKeys() == nil && face?.view.layer.animationKeys() == nil
            && header.gestureRecognizers?.contains { [.began, .changed].contains($0.state) } != true
    }

    var arrivalSlides: Bool {
        !animating && CardAnchor.part(marks, inView) == nil
    }

    /// Brings `rect` (the content's points) to the middle of what the frame shows (`ReliefCardActions.reveal`); asked again at
    /// the next layout when the content is not yet that tall.
    func reveal(_ rect: CGRect) {
        guard !rect.isNull, !rect.isInfinite else { return }
        let inset = scroll.adjustedContentInset.top
        let viewport = scroll.bounds.height - inset
        let lowest = max(-inset, scroll.contentSize.height - scroll.bounds.height)
        guard viewport > 0 else {
            pendingReveal = rect
            return
        }
        if scroll.contentSize.height < rect.maxY { pendingReveal = rect }
        let y = min(max(-inset, rect.midY - viewport / 2 - inset), lowest)
        scroll.setContentOffset(CGPoint(x: 0, y: y), animated: controller?.reduceMotion() == false)
    }

    /// The margin's canvas (role M's) and 「指でも書く」 for the frame's scroll (§3.5).
    func setMargin(_ canvas: UIView, fingerWrites: Bool) {
        scroll.margin = canvas
        scroll.fingerWrites = fingerWrites
    }

    func marginGone(_ canvas: UIView) {
        if scroll.margin === canvas { scroll.margin = nil }
    }

    func setFingerWrites(_ on: Bool) {
        scroll.fingerWrites = on
    }

    /// The frame's margin and 「指でも書く」 (the tests read them).
    var scrollMargin: UIView? { scroll.margin }
    var scrollFingerWrites: Bool { scroll.fingerWrites }

    /// Tells the controller where the frame's scroll is.
    private func tellScroll() {
        showHeading()
        guard let onScroll = controller?.onScroll else { return }
        let inset = scroll.adjustedContentInset.top
        onScroll(CardScrollPosition(offset: scroll.contentOffset.y + inset, viewport: max(0, scroll.bounds.height - inset),
                                    content: scroll.contentSize.height))
    }

    // MARK: The sink (§3.4)

    /// The slab under the finger sinks at `place`: its picture (what the window shows there) over the hollow, `plan.sinkScale`. No
    /// shadow, no haptic; it takes no touch.
    func sink(_ place: ReliefSinkPlace, plan: MotionPlan) {
        guard pressed == nil || rising, lifted == nil, controller?.state.isShown != true, !place.rect.isEmpty, let window else { return }
        rise(animated: false, plan: plan)
        stopPlaying()
        guard let picture = window.resizableSnapshotView(from: place.rect, afterScreenUpdates: false, withCapInsets: .zero) else { return }
        let frame = convert(place.rect, from: nil)
        isHidden = false
        superview?.bringSubviewToFront(self)
        let shape = SlabShape(corner: place.corner ?? controller?.corner() ?? 0, cut: place.cut)
        showHollow(at: frame, shape: shape)
        hollow.alpha = 1
        picture.frame = frame
        picture.isUserInteractionEnabled = false
        shape.cut(picture)
        addSubview(picture)
        pressed = picture
        UIView.animate(withDuration: plan.sink, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) {
            picture.transform = ReliefSinkPlace.sunk(frame.size, cut: place.cut, scale: plan.sinkScale)
        }
    }

    /// The sunk slab comes up again (`animated`), or is gone at once: a scroll, a pinch or the Pencil goes on with the paper under
    /// it (one still coming up goes too).
    func rise(animated: Bool, plan: MotionPlan) {
        guard let picture = pressed else { return }
        guard animated else {
            pressed = nil
            rising = false
            picture.removeFromSuperview()
            if lifted == nil, controller?.state.isShown != true { hollow.alpha = 0 }
            hideWhenEmpty()
            return
        }
        guard !rising else { return }
        rising = true
        UIView.animate(withDuration: plan.sink * 2, delay: 0, options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]) {
            picture.transform = .identity
        } completion: { [weak self] _ in
            guard let self, self.pressed === picture else { return }
            self.rise(animated: false, plan: plan)
        }
    }

    /// The lift or the card goes on with the sunk slab's picture (the window's own would show the slab already sunk).
    private func takePressed() -> UIView? {
        defer {
            pressed = nil
            rising = false
        }
        return pressed
    }

    // MARK: Hold then up (§3.3)

    /// The slab under the held finger rises one step at `rect` (window pt): its picture (what the window shows there) over the
    /// hollow it leaves, `plan.liftScale` and a shadow (reduced motion: the shadow only).
    func lift(at rect: CGRect?, level: ReliefLevel, plan: MotionPlan) {
        dropLifted()
        stopPlaying()
        turning = (0, clock(), 0)
        let sunk = takePressed()
        if UIDevice.current.userInterfaceIdiom == .phone { UISelectionFeedbackGenerator().selectionChanged() }
        guard let rect, !rect.isEmpty, let window,
              let picture = sunk ?? window.resizableSnapshotView(from: rect, afterScreenUpdates: false, withCapInsets: .zero) else {
            sunk?.removeFromSuperview()
            return
        }
        let frame = convert(rect, from: nil), shape = slabShape(corner: controller?.corner() ?? 0, at: rect)
        isHidden = false
        superview?.bringSubviewToFront(self)
        showHollow(at: frame, shape: shape)
        hollow.alpha = 1
        if sunk == nil { picture.frame = frame }
        picture.isUserInteractionEnabled = false
        let slab = Self.slab(picture, depth: plan.side(level), shape: shape)
        slab.setShadow(card.layer.shadowColor, radius: 10, offset: CGSize(width: 0, height: 6), opacity: 0.3)
        addSubview(slab)
        lifted = slab
        UIView.animate(withDuration: plan.liftEnd, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) {
            slab.transform3D = Self.tilted(0, plan: plan)
        }
    }

    /// The lifted slab tilts with the finger: `progress` (0…1) of `plan.rubberBandDegrees` about the flip's axis, so the opening
    /// goes on from there (none with reduced motion).
    func tilt(_ progress: CGFloat, plan: MotionPlan) {
        guard let lifted, plan.rubberBandDegrees != 0 else { return }
        let degrees = min(1, max(0, progress)) * plan.rubberBandDegrees, now = clock()
        if now > turning.at { turning = (degrees, now, (degrees - turning.degrees) / CGFloat(now - turning.at)) }
        UIView.performWithoutAnimation {
            lifted.transform3D = Self.tilted(progress, plan: plan)
            lifted.turned(degrees, plan: plan)
        }
    }

    /// How fast the finger was turning the slab as it let go (degrees a second); a finger that rested since: 0.
    private var turningSpeed: CGFloat { clock() - turning.at < 0.1 ? turning.speed : 0 }

    /// `picture` (at its place) as a slab `depth` deep with its own corners; a sunk one keeps its smaller size for the first moment.
    private static func slab(_ picture: UIView, depth: CGFloat, shape: SlabShape) -> SlabPicture {
        let sunk = picture.transform
        picture.transform = .identity
        shape.cut(picture)
        let slab = SlabPicture(picture, depth: depth, shape: shape)
        slab.transform = sunk
        return slab
    }

    /// The shape of the slab at `rect` (window pt, what the paper shows of it): a side on the edge of the paper is cut there.
    private func slabShape(corner: CGFloat, at rect: CGRect) -> SlabShape {
        SlabShape(corner: max(0, min(corner, rect.width / 2, rect.height / 2)), cut: window.map { ReliefPaperPlace.cut(rect, in: $0) } ?? [])
    }

    /// The place the slab leaves, as round as the slab.
    private func showHollow(at frame: CGRect, shape: SlabShape) {
        hollow.frame = frame
        shape.round(hollow.layer)
    }

    /// While a card shows, the empty place goes to another slab's (nil: there is none): the old one fills as the new one empties.
    func hollowGoes(to place: ReliefSlabPlace?, within seconds: TimeInterval = 0) {
        let frame = place.map { convert($0.rect, from: nil) }
        if let frame, hollow.alpha > 0, ReliefSlabPlace(rect: frame).isAt(ReliefSlabPlace(rect: hollow.frame)) { return }
        if seconds > 0, hollow.alpha > 0 {
            let old = UIView(frame: hollow.frame)
            old.backgroundColor = hollow.backgroundColor
            old.isUserInteractionEnabled = false
            old.layer.cornerRadius = hollow.layer.cornerRadius
            old.layer.cornerCurve = hollow.layer.cornerCurve
            old.layer.maskedCorners = hollow.layer.maskedCorners
            old.layer.zPosition = hollow.layer.zPosition
            insertSubview(old, aboveSubview: hollow)
            UIView.animate(withDuration: seconds, delay: 0, options: [.allowUserInteraction], animations: { old.alpha = 0 },
                           completion: { _ in old.removeFromSuperview() })
        }
        hollow.layer.removeAllAnimations()
        hollow.alpha = 0
        guard let place, let frame, !frame.isEmpty else { return }
        showHollow(at: frame, shape: slabShape(corner: place.corner, at: place.rect))
        UIView.animate(withDuration: seconds, delay: 0, options: [.allowUserInteraction]) { self.hollow.alpha = 1 }
    }

    /// The slab at `place` as the paper has it now, under the curtain and the card.
    private func paperPicture(_ place: ReliefSlabPlace, depth: CGFloat) -> SlabPicture? {
        guard !place.rect.isEmpty, let window, let picture = ReliefPaperPlace.picture(of: place.rect, in: window) else { return nil }
        picture.frame = convert(place.rect, from: nil)
        return Self.slab(picture, depth: depth, shape: slabShape(corner: place.corner, at: place.rect))
    }

    static func tilted(_ progress: CGFloat, plan: MotionPlan) -> CATransform3D {
        var t = CATransform3DIdentity
        t.m34 = plan.m34
        t = CATransform3DScale(t, plan.liftScale, plan.liftScale, 1)
        return CATransform3DRotate(t, min(1, max(0, progress)) * plan.rubberBandDegrees * .pi / 180, 0, 1, 0)
    }

    /// The lifted slab sits down again (`springs`: with the closing's small spring; else at once, another gesture goes on).
    func settle(springs: Bool) {
        guard let picture = lifted else { return }
        lifted = nil
        let mine = motion
        let end: () -> Void = { [weak self] in
            picture.removeFromSuperview()
            guard let self, self.motion == mine, self.lifted == nil else { return }
            self.hollow.alpha = 0
            self.hideWhenEmpty()
        }
        let plan = MotionPlan.make(reduceMotion: controller?.reduceMotion() ?? false)
        UIView.animate(withDuration: springs ? plan.settle : plan.yield, delay: 0, usingSpringWithDamping: springs ? 0.8 : 1,
                       initialSpringVelocity: 0, options: [.allowUserInteraction], animations: {
            picture.transform3D = CATransform3DIdentity
            picture.turned(0, plan: plan)
            picture.shadow = 0
        }, completion: { _ in end() })
    }

    private func dropLifted() {
        lifted?.removeFromSuperview()
        lifted = nil
    }

    /// Off the screen while nothing shows: no card, no lifted slab, no light.
    private func hideWhenEmpty() {
        isHidden = controller?.state.isShown != true && lifted == nil && pressed == nil && playing.isEmpty && light.isHidden
    }

    // MARK: Slabs that move by themselves

    /// What the window shows at `rect` (window pt), over it: a slab about to move by itself. nil while a card or another picture of a
    /// slab shows.
    private func play(_ rect: CGRect, depth: CGFloat) -> SlabPicture? {
        guard controller?.state.isShown != true, lifted == nil, pressed == nil, !rect.isEmpty, let window,
              let picture = window.resizableSnapshotView(from: rect, afterScreenUpdates: false, withCapInsets: .zero) else { return nil }
        picture.frame = convert(rect, from: nil)
        let slab = Self.slab(picture, depth: depth, shape: slabShape(corner: controller?.corner() ?? 0, at: rect))
        isHidden = false
        superview?.bringSubviewToFront(self)
        addSubview(slab)
        playing.append(slab)
        return slab
    }

    private func played(_ slab: SlabPicture) {
        slab.removeFromSuperview()
        playing.removeAll { $0 === slab }
        hideWhenEmpty()
    }

    /// The slab at `rect` became thicker: it swells a little and sits down (reduced motion: nothing).
    func pop(at rect: CGRect, plan: MotionPlan) {
        guard plan.bounce > 0, let slab = play(rect, depth: 0) else { return }
        slab.setShadow(ReliefInk.shadowBrown.cgColor, radius: 5, offset: CGSize(width: 0, height: 3), opacity: 0)
        let end: () -> Void = { [weak self] in self?.played(slab) }
        UIView.animateKeyframes(withDuration: plan.bounce, delay: 0, options: [.allowUserInteraction, .calculationModeCubic], animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.4) {
                slab.transform = CGAffineTransform(scaleX: plan.bounceScale, y: plan.bounceScale)
                slab.shadow = 0.18
            }
            UIView.addKeyframe(withRelativeStartTime: 0.4, relativeDuration: 0.6) {
                slab.transform = .identity
                slab.shadow = 0
            }
        }, completion: { _ in end() })
    }

    /// The tip's slab tilts and comes back once (§3.16 11; reduced motion: nothing).
    func nod(at rect: CGRect, level: ReliefLevel, plan: MotionPlan) {
        guard plan.tipTiltDegrees != 0, let slab = play(rect, depth: plan.side(level)) else { return }
        showHollow(at: slab.frame, shape: slabShape(corner: controller?.corner() ?? 0, at: rect))
        hollow.alpha = 1
        var flat = CATransform3DIdentity
        flat.m34 = plan.m34
        slab.transform3D = flat
        let end: () -> Void = { [weak self] in
            guard let self, slab.superview === self else { return }
            self.hollow.alpha = 0
            self.played(slab)
        }
        UIView.animate(withDuration: plan.tipTilt * 0.4, delay: 0, options: [.curveEaseInOut, .allowUserInteraction], animations: {
            slab.transform3D = CATransform3DRotate(CATransform3DScale(flat, plan.liftScale, plan.liftScale, 1), plan.tipTiltDegrees * .pi / 180, 0, 1, 0)
            slab.turned(plan.tipTiltDegrees, plan: plan)
        }, completion: { [weak self] done in
            guard let self, slab.superview === self else { return }
            // Cut off (the app went to the background): no picture stays over the paper.
            guard done else { return end() }
            UIView.animate(withDuration: plan.tipTilt * 0.6, delay: 0, usingSpringWithDamping: 1 - CGFloat(plan.closeSpring.bounce), initialSpringVelocity: 0,
                           options: [.allowUserInteraction], animations: {
                slab.transform3D = flat
                slab.turned(0, plan: plan)
            }, completion: { _ in end() })
        })
    }

    /// Nothing moves by itself any more: the paper is as it is.
    func stopPlaying() {
        guard !playing.isEmpty else { return }
        for slab in playing { slab.removeFromSuperview() }
        playing = []
        if lifted == nil, pressed == nil, controller?.state.isShown != true { hollow.alpha = 0 }
        hideWhenEmpty()
    }

    // MARK: The light on the paper

    /// `rect` (window pt) lights once for `plan.glow` (it is no motion, so reduced motion keeps it, §3.4). No touch, no words.
    func glow(_ rect: CGRect, plan: MotionPlan) {
        guard !rect.isNull, !rect.isInfinite, window != nil else { return }
        lights += 1
        let mine = lights
        isHidden = false
        superview?.bringSubviewToFront(self)
        bringSubviewToFront(light)
        light.layer.removeAllAnimations()
        light.frame = convert(rect, from: nil)
        light.isHidden = false
        light.alpha = 0
        let end: () -> Void = { [weak self] in
            guard let self, self.lights == mine else { return }
            self.light.isHidden = true
            self.hideWhenEmpty()
        }
        UIView.animateKeyframes(withDuration: plan.glow, delay: 0, options: [.allowUserInteraction], animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.2) { self.light.alpha = 1 }
            UIView.addKeyframe(withRelativeStartTime: 0.6, relativeDuration: 0.4) { self.light.alpha = 0 }
        }, completion: { _ in end() })
    }

    /// The host's light (the tests read it).
    var lightFrame: CGRect? { light.isHidden ? nil : light.frame }

    // MARK: Presenting

    /// What the host keeps on itself; every other subview is a motion's picture.
    private func isOwn(_ view: UIView) -> Bool {
        view === curtain || view === hollow || view === card || view === light
    }

    /// The face's height, asked ahead of the opening (`FlipCardController.prepare`): the opening asks again and has it at once.
    func measure(_ face: UIViewController) { _ = Self.fitted(face, width: cardFrame.width) }

    private func install(_ face: UIViewController) {
        self.face?.view.removeFromSuperview()
        self.face = face
        contentHeight = nil
        isFresh = true
        marks = [:]
        pendingMove = 0
        pendingReveal = nil
        headings = []
        // Every face is made anew (a step, back, a reload): the old face's margin is not the scroll's any more, whenever its
        // canvas is let go; the new face's canvas tells itself when it is made (after this, in the window).
        scroll.margin = nil
        scroll.addSubview(face.view)
        scroll.contentOffset = CGPoint(x: 0, y: -Self.headerHeight)
    }

    /// The opening: the slab's picture turns over at `opening.from` into the card (`plan`'s times); reduced motion fades.
    func present(_ opening: ReliefCardOpening, face: UIViewController, plan: MotionPlan, done: @escaping () -> Void) {
        stopPlaying()
        isHidden = false
        superview?.bringSubviewToFront(self)
        // The card is in the tree only while it shows: hidden there, its buttons (「閉じる」, of no size) are still found by the UI tests.
        if card.superview == nil { insertSubview(card, aboveSubview: curtain) }
        install(face)
        card.transform3D = CATransform3DIdentity
        card.isHidden = false
        isOnEdge = false
        tall = Self.fitted(face, width: cardFrame.width) + Self.headerHeight
        let final = cardFrame
        card.frame = final
        layoutCard()
        layoutIfNeeded()
        let target = CardChrome.curtainAlpha(reduceTransparency: controller?.reduceTransparency() ?? false)
        let from = opening.from.map { convert($0, from: nil) }
        let shape = opening.from.map { slabShape(corner: opening.corner, at: $0) } ?? SlabShape()
        if let from, !from.isEmpty { showHollow(at: from, shape: shape) }
        animating = true
        motion += 1
        let mine = motion
        isOpening = true
        // The keys (Esc, ⌘Z) once the turn has begun: the first time this takes 50 ms and more (every view of the screen is asked).
        DispatchQueue.main.asyncAfter(deadline: .now() + 1 / 30) { [weak self] in
            guard let self, self.motion == mine else { return }
            self.becomeFirstResponder()
        }
        closePaperMenus(paperMenus, opening: mine)
        let finish: () -> Void = { [weak self] in
            guard let self, self.motion == mine else { return }
            self.isOpening = false
            self.animating = false
            self.card.transform3D = CATransform3DIdentity
            // What came to the content while the card came round makes it taller now.
            UIView.animate(withDuration: plan.moves && self.cardFrame != self.card.frame ? plan.step : 0, delay: 0, options: [.allowUserInteraction]) {
                self.card.frame = self.cardFrame
                self.layoutCard()
            }
            UIAccessibility.post(notification: .screenChanged, argument: self.face?.view ?? self.closeButton)
            done()
        }
        // The slab lifted under the finger (hold then up) goes on into the card; so does one sunk under a tap.
        let held = lifted, sunk = takePressed(), speed = turningSpeed
        lifted = nil
        if held != nil { sunk?.removeFromSuperview() }
        guard plan.turnDegrees != 0, let from, !from.isEmpty, let window else {
            card.alpha = 0
            UIView.animate(withDuration: plan.open, animations: {
                self.curtain.alpha = target
                self.card.alpha = 1
                self.hollow.alpha = from == nil ? 0 : 1
                held?.alpha = 0
                sunk?.alpha = 0
            }, completion: { _ in
                held?.removeFromSuperview()
                sunk?.removeFromSuperview()
                if self.motion == mine { self.haptic(.soft) }
                finish()
            })
            return
        }
        // The slab's picture (what the window shows there, not redrawn) turns to 90°, then the card turns from −90° and grows. A
        // lifted slab turns on from its tilt.
        let picture: SlabPicture
        if let held {
            picture = held
        } else {
            let flat = sunk ?? window.resizableSnapshotView(from: opening.from ?? from, afterScreenUpdates: false, withCapInsets: .zero) ?? UIView()
            if sunk == nil { flat.frame = from }
            picture = Self.slab(flat, depth: plan.side(opening.level), shape: shape)
            addSubview(picture)
        }
        home = picture
        card.alpha = 1
        isOnEdge = true
        card.transform3D = Self.edge(from: final, to: from)
        // A slab the finger was turning goes on at the finger's speed.
        let half = plan.turnTime(from: held == nil ? 0 : turning.degrees, speed: held == nil ? 0 : speed)
        var lift = CATransform3DIdentity
        lift.m34 = plan.m34
        UIView.animate(withDuration: plan.liftEnd, delay: 0, options: [.curveEaseOut], animations: {
            if held == nil { picture.transform3D = CATransform3DScale(lift, plan.liftScale, plan.liftScale, 1) }
            self.curtain.alpha = target
            self.hollow.alpha = 1
        })
        UIView.animate(withDuration: half, delay: held == nil ? plan.turnStart : 0, options: [.curveEaseIn], animations: {
            picture.transform3D = CATransform3DRotate(CATransform3DScale(lift, plan.liftScale, plan.liftScale, 1),
                                                      .pi / 2 * (plan.turnDegrees / 180), 0, 1, 0)
            picture.turned(90, plan: plan)
        }, completion: { _ in
            // Closed meanwhile: the picture is the closing's.
            guard self.motion == mine else { return }
            picture.removeFromSuperview()
            self.haptic(.light)
            self.isOnEdge = false
            // Its content has told its height by now.
            let final = self.cardFrame
            if final != CGRect(x: self.card.center.x - self.card.bounds.width / 2, y: self.card.center.y - self.card.bounds.height / 2,
                               width: self.card.bounds.width, height: self.card.bounds.height) {
                self.card.transform3D = CATransform3DIdentity
                self.card.frame = final
                self.layoutCard()
                self.layoutIfNeeded()
            }
            self.card.transform3D = Self.transform(from: final, to: from, m34: plan.m34, degrees: -90)
            SlabLight.run(over: self.card, corner: Self.corner, plan: plan, duration: plan.growSpring.duration)
            UIView.animate(withDuration: plan.growSpring.duration, delay: 0, usingSpringWithDamping: 1 - CGFloat(plan.growSpring.bounce),
                           initialSpringVelocity: 0, options: [], animations: {
                self.card.transform3D = CATransform3DIdentity
            }, completion: { _ in
                guard self.motion == mine else { return }
                self.haptic(.soft)
                finish()
            })
        })
    }

    /// The edit menus of what lies under the host (PencilKit's own on the paper).
    private var paperMenus: [UIEditMenuInteraction] {
        var menus: [UIEditMenuInteraction] = []
        var views: [UIView] = window.map { [$0] } ?? []
        while let view = views.popLast() {
            if view === self { continue }
            menus += view.interactions.compactMap { $0 as? UIEditMenuInteraction }
            views += view.subviews
        }
        return menus
    }

    /// The paper's own menus stay closed while the card opens: while fingers do not write, PencilKit answers the tap that opened
    /// the card with its 「すべてを選択」「空白を挿入」, a little before or after the card begins, and it would stay over the card.
    private func closePaperMenus(_ menus: [UIEditMenuInteraction], opening: Int) {
        guard !menus.isEmpty else { return }
        for menu in menus { menu.dismissMenu() }
        guard isOpening, motion == opening else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1 / 30) { [weak self] in self?.closePaperMenus(menus, opening: opening) }
    }

    /// A transform that puts a view laid out at `final` onto `rect`, turned by `degrees` about y. Seen from in front of itself: the move
    /// comes after the perspective, so a card far from its slab does not lean on its edge.
    static func transform(from final: CGRect, to rect: CGRect, m34: CGFloat, degrees: CGFloat) -> CATransform3D {
        guard final.width > 0, final.height > 0 else { return CATransform3DIdentity }
        var t = CATransform3DIdentity
        t.m34 = m34
        t = CATransform3DScale(t, rect.width / final.width, rect.height / final.height, 1)
        t = CATransform3DRotate(t, degrees * .pi / 180, 0, 1, 0)
        return CATransform3DConcat(t, CATransform3DMakeTranslation(rect.midX - final.midX, rect.midY - final.midY, 0))
    }

    /// A card that is drawn but not seen: a line behind the middle of the slab at `rect`, as good as on its edge (at 90° the system would
    /// not draw it), shorter than the slab and without perspective, so nothing of it stands out while the slab turns.
    static func edge(from final: CGRect, to rect: CGRect) -> CATransform3D {
        transform(from: final, to: rect.insetBy(dx: 0, dy: rect.height * 0.1), m34: 0, degrees: -89.5)
    }

    /// The closing: the card's picture as it is (`snapshotView(afterScreenUpdates: false)`, the card is not drawn again) turns back
    /// to the slab at `place` (`isOpenings`: the one it came out of, where it was); reduced motion fades.
    func dismiss(to place: ReliefSlabPlace?, isOpenings: Bool, level: ReliefLevel, plan: MotionPlan, done: @escaping () -> Void) {
        let to = place.map { convert($0.rect, from: nil) }
        // The slab still on its first half, and how dark the light leaves the card on its second.
        var slab: SlabPicture?, dark: CGFloat = 0
        if isOpening {
            // Closed while it opens (§3.4: from where it is): the opening's motions stop where they are, its pictures go, and its
            // completions do nothing (the motion's number moves on first).
            isOpening = false
            motion += 1
            if isOnEdge, let home, home.superview === self {
                slab = home
                home.hold()
            } else {
                dark = SlabLight.strength(over: card) * plan.turnShade
            }
            for view in subviews where !isOwn(view) && view !== slab { view.removeFromSuperview() }
            for layer in [card.layer, curtain.layer, hollow.layer] {
                if let shown = layer.presentation() {
                    layer.transform = shown.transform
                    layer.opacity = shown.opacity
                }
                layer.removeAllAnimations()
            }
        }
        animating = true
        motion += 1
        let mine = motion
        let end: () -> Void = { [weak self] in
            guard let self, self.motion == mine else { return }
            self.removeAll()
            done()
        }
        if let slab, plan.turnDegrees != 0 {
            // It turns back the way it came.
            UIView.animate(withDuration: plan.close, animations: { self.curtain.alpha = 0 })
            sit(slab, motion: mine, plan: plan, done: end)
            return
        }
        if let place { hollowGoes(to: place) }
        if !isOpenings { home = plan.turnDegrees == 0 ? nil : place.flatMap { paperPicture($0, depth: plan.side(level)) } }
        guard plan.turnDegrees != 0, let to, !to.isEmpty, !card.isHidden, !isOnEdge, let shown = card.snapshotView(afterScreenUpdates: false) else {
            UIView.animate(withDuration: plan.close, animations: {
                self.curtain.alpha = 0
                self.card.alpha = 0
                self.hollow.alpha = 0
            }, completion: { _ in end() })
            return
        }
        // The card's own place, without the turn it may still be in; its picture goes on from that turn, that dark and that shadow. A
        // card that had hardly come round turns back the way it came.
        let final = CGRect(x: card.center.x - card.bounds.width / 2, y: card.center.y - card.bounds.height / 2,
                           width: card.bounds.width, height: card.bounds.height)
        let way: CGFloat = Self.degrees(card.layer.transform) < -30 ? -1 : 1
        shown.frame = final
        // The turn makes the card as small as its slab, its side with it: a little deeper, so it is still seen at the end.
        let picture = SlabPicture(shown, depth: plan.side(level) / max(1 / 3, min(1, to.width / final.width)),
                                  shape: SlabShape(corner: Self.corner, curve: .continuous))
        picture.takeShadow(of: card.layer)
        // The way to the slab is the picture's centre's and the turn its transform's: with both in the transform the card swung out past
        // its slab and came back (Core Animation takes a move behind a perspective apart into a skew).
        let turned = Self.settled(card.transform3D)
        picture.transform3D = turned.turn
        picture.center = CGPoint(x: final.midX + turned.move.x, y: final.midY + turned.move.y)
        picture.dark = dark
        addSubview(picture)
        card.isHidden = true
        UIView.animate(withDuration: plan.close, animations: { self.curtain.alpha = 0 })
        UIView.animate(withDuration: plan.closeTurn, delay: 0, options: [.curveEaseIn], animations: {
            picture.center = CGPoint(x: to.midX, y: to.midY)
            picture.transform3D = Self.settled(Self.transform(from: final, to: to, m34: plan.m34, degrees: 90 * way)).turn
            picture.turned(90, plan: plan)
            picture.shadow = 0
        }, completion: { _ in
            picture.removeFromSuperview()
            guard self.motion == mine else { return }
            self.land(at: to, from: -90 * way, motion: mine, plan: plan, done: end)
        })
    }

    /// `transform` taken apart: where it moves the middle, and the same turn on its own place.
    static func settled(_ transform: CATransform3D) -> (turn: CATransform3D, move: CGPoint) {
        guard transform.m44 != 0 else { return (transform, .zero) }
        let move = CGPoint(x: transform.m41 / transform.m44, y: transform.m42 / transform.m44)
        return (CATransform3DConcat(transform, CATransform3DMakeTranslation(-move.x, -move.y, 0)), move)
    }

    /// The turn about y in `transform` (`transform(from:to:m34:degrees:)`'s and the slab's own; degrees).
    static func degrees(_ transform: CATransform3D) -> CGFloat {
        atan2(-transform.m13, transform.m33) * 180 / .pi
    }

    /// The other side of the card that went back: the slab as the opening took it (or as the paper has it now, another one's) comes round and
    /// sits down, and the paper as it is now shows. Without that picture, or with the place another size by now, only the paper.
    private func land(at to: CGRect, from degrees: CGFloat, motion mine: Int, plan: MotionPlan, done: @escaping () -> Void) {
        guard let slab = home, abs(slab.bounds.width - to.width) < 1, abs(slab.bounds.height - to.height) < 1 else {
            UIView.animate(withDuration: plan.hollowFade, animations: { self.hollow.alpha = 0 }, completion: { _ in done() })
            return
        }
        slab.layer.removeAllAnimations()
        slab.shadow = 0
        slab.center = CGPoint(x: to.midX, y: to.midY)
        var edge = CATransform3DIdentity
        edge.m34 = plan.m34
        slab.transform3D = CATransform3DRotate(edge, degrees * .pi / 180, 0, 1, 0)
        slab.turned(90, plan: plan)
        addSubview(slab)
        sit(slab, motion: mine, plan: plan, done: done)
    }

    /// `slab` turns from where it is to its place and sits down with the closing's small spring; the paper as it is now shows through it.
    private func sit(_ slab: SlabPicture, motion mine: Int, plan: MotionPlan, done: @escaping () -> Void) {
        UIView.animate(withDuration: plan.closeSpring.duration, delay: 0, usingSpringWithDamping: 1 - CGFloat(plan.closeSpring.bounce),
                       initialSpringVelocity: 0, options: [], animations: {
            slab.transform3D = CATransform3DIdentity
            slab.turned(0, plan: plan)
            slab.shadow = 0
        }, completion: { _ in
            // Cut off (another card opened, the page changed): the hollow is not this one's any more.
            guard self.motion == mine else { return }
            self.hollow.alpha = 0
            UIView.animate(withDuration: plan.hollowFade, animations: { slab.alpha = 0 }, completion: { _ in done() })
        })
    }

    /// Everything off the screen at once.
    func removeAll() {
        motion += 1
        isOpening = false
        animating = false
        layer.removeAllAnimations()
        card.layer.removeAllAnimations()
        curtain.layer.removeAllAnimations()
        hollow.layer.removeAllAnimations()
        lifted = nil
        pressed = nil
        home = nil
        playing = []
        rising = false
        for view in subviews where !isOwn(view) {
            view.removeFromSuperview()
        }
        face?.view.removeFromSuperview()
        face = nil
        scroll.margin = nil
        card.isHidden = true
        card.alpha = 1
        isOnEdge = false
        tall = nil
        card.transform3D = CATransform3DIdentity
        card.removeFromSuperview()
        curtain.alpha = 0
        hollow.alpha = 0
        isHidden = light.isHidden
        resignFirstResponder()
    }

    /// Another card's face on the card (a step, the event's card over the day's, back), with a short slide: a step's old face goes out on
    /// the other side as the new one comes in.
    func showTop(_ face: UIViewController, stacked: Bool, step: CardStep? = nil) {
        let gone = step == nil || card.isHidden || isOnEdge ? nil : scroll.snapshotView(afterScreenUpdates: false)
        install(face)
        layoutCard()
        // VoiceOver goes on at the new face's first words (the old face is gone, and its place with it).
        let told: () -> Void = { [weak self] in
            guard self?.face === face else { return }
            UIAccessibility.post(notification: .screenChanged, argument: face.view)
        }
        guard let step else { return told() }
        // Reduced motion: the card changes with the cross-fade, without the slide.
        let plan = MotionPlan.make(reduceMotion: controller?.reduceMotion() ?? false)
        face.view.transform = CGAffineTransform(translationX: plan.moves ? (step == .next ? 40 : -40) : 0, y: 0)
        face.view.alpha = 0
        if let gone {
            gone.frame = scroll.frame
            gone.isUserInteractionEnabled = false
            card.insertSubview(gone, aboveSubview: scroll)
        }
        UIView.animate(withDuration: plan.step, animations: {
            face.view.transform = .identity
            face.view.alpha = 1
            gone?.transform = CGAffineTransform(translationX: plan.moves ? (step == .next ? -40 : 40) : 0, y: 0)
            gone?.alpha = 0
        }, completion: { _ in
            gone?.removeFromSuperview()
            told()
        })
    }

    /// At an end the card bounces a little and stays.
    func bounce(_ step: CardStep) {
        let plan = MotionPlan.make(reduceMotion: controller?.reduceMotion() ?? false)
        guard plan.edgeShift != 0, !card.isHidden, !isOnEdge else { return }
        let dx = step == .next ? -plan.edgeShift : plan.edgeShift, out = plan.edge * 0.375
        UIView.animate(withDuration: out, animations: { self.card.transform = CGAffineTransform(translationX: dx, y: 0) },
                       completion: { _ in UIView.animate(withDuration: plan.edge - out) { self.card.transform = .identity } })
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    // MARK: Inputs

    @objc private func curtainTapped(_ tap: UITapGestureRecognizer) {
        guard tap.state == .ended else { return }
        controller?.input(.curtainTapped(controller?.recency() ?? .calm, pencil: lastCurtainTouch.pencil, radius: lastCurtainTouch.radius))
    }

    private var lastCurtainTouch: (pencil: Bool, radius: CGFloat) = (false, 0)

    @objc private func headerPanned(_ pan: UIPanGestureRecognizer) {
        if pan.state == .began, let down = touchDownTime {
            // From the touch-down to the pan's start (s): a swipe begins within `ReliefNumbers.swipeStartWithin`.
            panStartedAfter = max(0, ProcessInfo.processInfo.systemUptime - down)
        }
        guard pan.state == .ended else { return }
        controller?.input(Self.headerInput(from: touchDown, to: pan.location(in: nil), velocity: pan.velocity(in: self), startedAfter: panStartedAfter,
                                           screenWidth: window?.bounds.width ?? bounds.width))
    }

    /// What a finger did that touched the header at `down` and left it at `up` (the window's coordinates). Its own way, not the recogniser's
    /// translation (0r-120): that counts from the moment the pan is recognised, 10 to 50 pt later the faster the finger, so a quick swipe of 80 pt
    /// turned no page.
    static func headerInput(from down: CGPoint, to up: CGPoint, velocity v: CGPoint, startedAfter: TimeInterval, screenWidth: CGFloat) -> CardChrome.Input {
        let way = CGVector(dx: up.x - down.x, dy: up.y - down.y), velocity = CGVector(dx: v.x, dy: v.y)
        guard abs(way.dx) > abs(way.dy) else { return .headerPulled(translation: way, velocity: velocity) }
        return .headerSwiped(translation: way, velocity: velocity, startedAfter: startedAfter, startX: down.x, screenWidth: screenWidth)
    }

    /// From the header's touch-down to the moment its pan began (s).
    private var panStartedAfter: TimeInterval = .infinity

    override var canBecomeFirstResponder: Bool { controller?.state.isShown == true }

    override var keyCommands: [UIKeyCommand]? {
        var commands = [
            UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(keyEscape)),
            UIKeyCommand(input: "w", modifierFlags: .command, action: #selector(keyCommandW)),
            UIKeyCommand(input: UIKeyCommand.inputLeftArrow, modifierFlags: [], action: #selector(keyLeft)),
            UIKeyCommand(input: UIKeyCommand.inputRightArrow, modifierFlags: [], action: #selector(keyRight)),
        ]
        if controller?.onUndo != nil { commands.append(UIKeyCommand(input: "z", modifierFlags: .command, action: #selector(keyUndo))) }
        if controller?.onRedo != nil {
            commands.append(UIKeyCommand(input: "z", modifierFlags: [.command, .shift], action: #selector(keyRedo)))
        }
        for command in commands { command.wantsPriorityOverSystemBehavior = true }
        return commands
    }

    @objc private func keyEscape() { controller?.input(.escape) }
    @objc private func keyCommandW() { controller?.input(.commandW) }
    @objc private func keyLeft() { controller?.input(.arrowLeft) }
    @objc private func keyRight() { controller?.input(.arrowRight) }
    @objc private func keyUndo() { controller?.onUndo?() }
    @objc private func keyRedo() { controller?.onRedo?() }

    override func accessibilityPerformEscape() -> Bool {
        guard controller?.state.isShown == true else { return false }
        controller?.input(.accessibilityEscape)
        return true
    }
}

extension FlipCardHostView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        tellScroll()
    }
}

extension FlipCardHostView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if gestureRecognizer.view === curtain {
            lastCurtainTouch = (touch.type == .pencil, touch.majorRadius)
        } else if gestureRecognizer.numberOfTouches == 0 {
            touchDownTime = touch.timestamp
            touchDown = touch.location(in: nil)
            panStartedAfter = .infinity
        }
        return true
    }
}

// MARK: - The screen's layer

/// The host laid over the whole screen (`CalendarRootScreen`'s `arranged`): it takes no touch while no card is shown.
struct ReliefCardLayer: UIViewRepresentable {
    let controller: FlipCardController

    func makeUIView(context: Context) -> FlipCardHostView {
        let view = FlipCardHostView(frame: .zero)
        view.controller = controller
        controller.host = view
        return view
    }

    func updateUIView(_ view: FlipCardHostView, context: Context) {
        if view.controller !== controller {
            view.controller = controller
            controller.host = view
        }
        view.setNeedsLayout()
    }
}
