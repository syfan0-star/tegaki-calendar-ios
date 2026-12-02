import Foundation
import Layout
import SwiftUI
import UIKit

// 1.5 (docs/R1_5_CONTRACT.md §2 (the S row), §2.1, §3.4–§3.6, §3.8–§3.13, §8.5; 0i-4, 0i-8–0i-13, 0i-16, 0i-17, 0i-19,
// 0i-20, 0i-54, 0i-57, 0i-58, 0i-60): the screen's side of the finger on the events. The canvas (`InkCanvasView`, R4) only
// tells what the finger does (`EventGesture`, Ink/EventPress.swift) and knows no EventKit; this controller decides what it
// means — lift, move, put back, select, the menu, the handles, the draft of a long press on an empty slot, 「ここに予定を作る」 —
// writes through the model (`EventDragModel`: `EventStoreModel`), and keeps the one undo frame of the event and the count
// of the person's own ink the toolbar's ↶ compares (§3.11). Its published state is what `EventDragOverlay` draws; the
// screen passes `holdForEvent` and `selectionRect` to the canvas and turns `onEffect` into its sheets, toasts and gates.
//
// What the lead decided before it (docs/R1_5.md, S0'' and D1a):
// - The slop latch: from the lift (and from a handle's or a selected box's touch) the controller keeps a latch that turns
//   true when the finger (or an auto scroll frame) passes `EventDrag.touchSlop` (10) screen pt from the anchor
//   (`EventDrag.isPastSlop`, with the anchor and the zoom of the began, as `EventPressTracker` does, so the latch is the
//   canvas's `.ended(moved:)`); while it is false nothing moves (the start's day and 0 minutes, which `EventDrag.moved`
//   and `resized` answer with nil: nothing is written).
// - Event hits use the screen's current layout (`layout`), never the canvas's `appliedLayout`.
// - The owner's three questions have no answer: the defaults (carry to the neighbouring week and day; a recurring event
//   moves for this occurrence only; the parts that may be cut later go through `EventFeatures`, §8.5).
// And after it (12/2):
// - Read only answers first (§0.1: in read only an event does not move and the purchase guidance shows as before): a press
//   on any box of the time grid in read only is read only's press — a move asks for `.editEvent`, a release in place shows
//   the menu (the refusal's items) — and never the refusal's haptic and toast (`useEditor`, `cannotMove`).
// - A VoiceOver action that fails (a refusal, 「ほかの所で…」, a write error) also announces its error toast's text
//   (`EventAnnouncing`): a toast without 「取り消す」 is one element VoiceOver does not read by itself (`ToastView`, as before).

// MARK: - The one switch of §8.5

/// The parts of 1.5 that the cut of §8.5 (0i-39, 0i-60) may take out to 1.5.1, each one Boolean of ONE constant
/// (`current`): the code and the keys stay, the cut parts stop here, and the new tests read their expectations from
/// `current` (1.4.3's `SpanKinds.joined`). Every part is on.
struct EventFeatures: Equatable, Sendable {
    /// 1: carry an event to the neighbouring week or day of the joined window (question 1's default). Off: it stays on its
    /// own page (`EventDrag.target(…, keepingPage:)`), question 1's B.
    var carryAcrossPages: Bool
    /// 2: 「ここに予定を作る」 after a long press on an empty slot let go in place with 「指でも書く」 on (P-3 D). Off: the
    /// press only writes, as P-3 A.
    var createHere: Bool
    /// 3: VoiceOver's 「15分早く」「15分遅く」「前の日へ」「次の日へ」. Off: the name, 「開く」 and 「削除」 only.
    var spokenMoves: Bool
    /// 4: the long press while 「指でも書く」 is on (the iPhone's default). Off: the press works with it off only.
    var fingerDrawingPress: Bool

    /// The shipped switches: all on.
    static let current = EventFeatures(carryAcrossPages: true, createHere: true, spokenMoves: true, fingerDrawingPress: true)
}

// MARK: - What the controller needs from outside

/// The finger's writes as the controller asks for them (`EventStoreModel` is one; the tests pass a fake that counts).
@MainActor
protocol EventDragModel: AnyObject {
    /// Moves on with every reload of the events (the band's menu reads the facts again then).
    var revision: Int { get }
    func facts(eventId: String) -> EventFacts?
    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String
    func duplicate(eventId: String) throws -> (id: String, written: EventFacts)
    func find(id: String, near: Date) -> EventFacts?
    func delete(eventId: String, span: EventSpan) throws
}

extension EventStoreModel: EventDragModel {}

/// A timer of the controller; `cancel()` keeps it from firing.
@MainActor
final class EventDragTimer {
    private var onCancel: (() -> Void)?

    init(onCancel: @escaping () -> Void) {
        self.onCancel = onCancel
    }

    func cancel() {
        onCancel?()
        onCancel = nil
    }
}

/// The controller's time: now, and work after a delay (the main queue; the tests move a fake clock and fire by hand).
@MainActor
protocol EventDragClock: AnyObject {
    var now: Date { get }
    func schedule(after seconds: TimeInterval, _ work: @escaping () -> Void) -> EventDragTimer
}

/// The real clock: `Date()` and the main queue.
@MainActor
final class EventDragMainClock: EventDragClock {
    var now: Date { Date() }

    func schedule(after seconds: TimeInterval, _ work: @escaping () -> Void) -> EventDragTimer {
        let item = DispatchWorkItem(block: work)
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0, seconds), execute: item)
        return EventDragTimer { item.cancel() }
    }
}

/// What VoiceOver says without being asked (§3.14): the text of the error toast a VoiceOver action ended with (the tests pass
/// a fake that keeps the texts).
@MainActor
protocol EventAnnouncing: AnyObject {
    func announce(_ text: String)
}

/// The real announcer: VoiceOver's announcement, queued after what it is saying (the action's own answer), not cutting it.
/// Nothing is heard while VoiceOver is off.
@MainActor
final class EventVoiceAnnouncer: EventAnnouncing {
    func announce(_ text: String) {
        UIAccessibility.post(notification: .announcement,
                             argument: NSAttributedString(string: text, attributes: [.accessibilitySpeechQueueAnnouncement: true]))
    }
}

// MARK: - What the controller tells the screen

/// A toast of the finger's operations (§3.4, §3.5, §3.9–§3.11). The screen shows its text (`text`: the keys of §7.1, also
/// named in `key`) and, with `undo`, the button 「取り消す」 (`toast.event.undo`).
enum EventDragNotice: Equatable, Sendable {
    /// 「予定を移動しました」, with 「取り消す」.
    case moved
    /// 「予定の時間を変えました」, with 「取り消す」.
    case resized
    /// 「予定を複製しました」, with 「取り消す」.
    case duplicated
    /// 「元に戻しました」.
    case undone
    /// 「ほかの所で予定が変わっていたため、変更しませんでした」 (the check before a write and before an undo).
    case changedElsewhere
    /// 「この予定は変更できません」 (a calendar that cannot be changed, an invitation).
    case cannotMove
    /// 「この予定は、編集画面で変えてください」 (over two days, zero length, with attendees).
    case useEditor
    /// 「予定を削除しました」 (today's key).
    case deleted
    /// A write failed: today's words of `EventWriteError` (its `errorDescription`).
    case failed(EventWriteError)

    /// The key of the text (§7.1); nil for `failed`, whose text is the error's own.
    var key: String? {
        switch self {
        case .moved: return "toast.event.moved"
        case .resized: return "toast.event.resized"
        case .duplicated: return "toast.event.duplicated"
        case .undone: return "toast.event.undone"
        case .changedElsewhere: return "toast.event.changedElsewhere"
        case .cannotMove: return "toast.event.cannotMove"
        case .useEditor: return "toast.event.useEditor"
        case .deleted: return "toast.event.deleted"
        case .failed: return nil
        }
    }

    /// The toast's text in the app's language: the keys of §7.1 (and today's `toast.event.deleted`), or the error's own words.
    var text: String {
        switch self {
        case .moved: return L.text("toast.event.moved")
        case .resized: return L.text("toast.event.resized")
        case .duplicated: return L.text("toast.event.duplicated")
        case .undone: return L.text("toast.event.undone")
        case .changedElsewhere: return L.text("toast.event.changedElsewhere")
        case .cannotMove: return L.text("toast.event.cannotMove")
        case .useEditor: return L.text("toast.event.useEditor")
        case .deleted: return L.text("toast.event.deleted")
        case .failed(let error): return error.errorDescription ?? error.localizedDescription
        }
    }

    /// An error toast (6 s and the error colour; a toast with 「取り消す」 is 10 s whatever it is).
    var isError: Bool {
        switch self {
        case .changedElsewhere, .failed: return true
        default: return false
        }
    }
}

/// What the screen does for the controller.
enum EventDragEffect: Equatable {
    /// 「開く」 and VoiceOver's 「開く」: today's `openEdit` (read only opens the sheet to look).
    case openEditor(String)
    /// The draft of a long press on an empty slot and 「ここに予定を作る」: today's `openCreate(range:…)` with the range and,
    /// on the joined path, the page it belongs to. Nothing is written until the sheet saves (§3.6).
    case openCreate(EventRange, pageId: String?)
    /// 「ここに予定を作る」 takes the finger's dot away (today's `send(.removeStrokes(ids))`, one ↶ step; §3.6).
    case removeStrokes([String])
    /// Read only stopped it (today's `blocked`; §3.9's second table).
    case blocked(GatedAction)
    /// A toast; `undo` is the undo frame's id when it carries 「取り消す」 (`undoFromToast`).
    case toast(EventDragNotice, undo: UUID?)
    /// A short mark for the trace (`probeNote` → `InkTrace`; never an id, a title, a time or a date, §2.1) of what the screen
    /// decided: `EL` an event lifted (the canvas's `EP` is every press), `EW` a move or a handle written (its `EM` is every
    /// end), `EX` put back by the screen (its own cancel, the recurring question's 「キャンセル」 or close; the canvas's own
    /// cancels are its `EPx`), `EHx` 「ここに予定を作る」 opened without the dot's id. The canvas's marks of the gesture (`EP`,
    /// `ED`, `EM`, `EPx`, `EPp`, `EH<n>`, `Ea`) are never repeated here, so each mark has one writer.
    case trace(String)
}

/// Where a point of the time grid is: the page (its real id) and its day and minute (`EventDrag.day`, `minute`, and on the
/// joined path `EventDrag.target`).
struct EventDragPlace: Equatable, Sendable {
    var pageId: String
    var day: DayKey
    var minute: Double
}

/// A start and an end.
struct EventDragRange: Equatable, Sendable {
    var start: Date
    var end: Date
}

// MARK: - The controller

/// The finger's operations on the events, on the screen's side (§2, §3.4–§3.13). States:
/// - idle;
/// - a press over an event that is lifted (`lifted`: it floats under the finger, `holdForEvent`), over one that is not
///   (a menu on release in place: month, year, a refusal, read only), on an empty slot (the draft with 「指でも書く」 off,
///   the finger writing with it on);
/// - selected (released in place over a movable event: the frame, the handles and the menu; a drag without a long press
///   moves it, a handle changes its length — both float as a lift does);
/// - asking (a recurring event let go: 「この回だけ」 or nothing);
/// - after a write, the box stays where it landed until the canvas applies the new paper (`.paperApplied`, 1 s at most).
@MainActor
final class EventDragController: ObservableObject {
    // MARK: Numbers

    /// The selection goes after this long untouched (s; §3.5).
    static let selectionTimeout: TimeInterval = 10
    /// The undo frame lives this long (s; 10 minutes, §3.11, 0i-57).
    static let undoLifetime: TimeInterval = 600
    /// The landed box waits this long for the new paper at most (s; §3.10).
    static let paperWait: TimeInterval = 1
    /// 「ここに予定を作る」 goes after this long (s; §3.6).
    static let createHereLifetime: TimeInterval = 5
    /// 「ここに予定を作る」 waits this long for the dot's id (s; §3.6).
    static let strokeWait: TimeInterval = 0.5
    /// The pause between the delete confirmation and the recurring event's scope question (s; the editor's 0.35).
    static let scopeQuestionDelay: TimeInterval = 0.35
    /// A box lower than this on the screen (pt) floats this tall (§3.4; the look only).
    static let thinBoxPoints: CGFloat = 12
    static let liftedThinHeight: CGFloat = 44

    // MARK: What the overlay draws

    /// The event floating under the finger, or landed and waiting for the paper.
    struct Floating: Equatable {
        enum Mode: Equatable {
            /// Under the finger: the original box moved by the finger's move on the paper (`fingerPaper − anchorPaper`), so it
            /// stays under a still finger while the auto scroll moves the paper (§3.4).
            case following
            /// A handle: the box at its new length (`landingRect`, else the original).
            case resizing
            /// Let go: at `landingRect` (the question, the wait for the paper, a duplicate's copy).
            case placed
        }

        var eventId: String
        var title: String
        var colorHex: String
        /// The original box (paper).
        var originalRect: CGRect
        /// Where the finger was at the began, and is now (paper: the auto scroll moves the paper under a still finger, and
        /// `fingerPaper` with it).
        var anchorPaper: CGPoint
        var fingerPaper: CGPoint
        /// Where the finger is now (screen): the time label's place.
        var fingerScreen: CGPoint
        /// Where it lands (paper): the new range's place on the time grid; nil while nothing moved.
        var landingRect: CGRect?
        /// 「10:15〜11:30」 of where it lands (the original while nothing moved).
        var timeText: String
        var mode: Mode
    }

    /// The selected event (§3.5): its id and box (paper; rebuilt from `layout` by the id).
    struct Selection: Equatable {
        var eventId: String
        var paperRect: CGRect
    }

    /// Where a menu comes from (§3.5, §3.8).
    enum MenuContext: Equatable, Sendable {
        /// A box of the week's or the day's time grid.
        case timed
        /// A bar or a chip of the month.
        case month
        /// A chip of the year.
        case year
        /// A bar of the week's or the day's all-day band (`AllDayBandView`'s `.contextMenu`).
        case allDay
    }

    /// The menu 「開く」「複製」「削除」 next to an event (§3.5, §3.8).
    struct Menu: Equatable {
        var eventId: String
        /// The event's box (paper): the menu goes above it, or below.
        var anchor: CGRect
        var items: [EventMenuItem]
        var context: MenuContext
        var recurring: Bool
    }

    /// The draft box of a long press on an empty slot with 「指でも書く」 off (§3.6).
    struct Draft: Equatable {
        var range: EventRange
        var pageId: String
        /// Its place (paper); nil when the layout has none for it.
        var paperRect: CGRect?
        var timeText: String
    }

    /// 「ここに予定を作る」 (§3.6, P-3 D).
    struct CreateHere: Equatable {
        /// Where the finger let go (paper and screen).
        var paper: CGPoint
        var screen: CGPoint
        /// The sheet's range: the pressed minute rounded down to 15, one hour.
        var range: EventRange
        var pageId: String
        /// The finger's dot (`.pressStrokes`); nil until it comes.
        var strokeIds: [String]?
    }

    /// The question before a recurring event is written (§3.9): 「この回だけ」 or 「キャンセル」.
    struct Question: Equatable {
        var eventId: String
    }

    /// The confirmation of 「削除」 (today's 「この予定を削除しますか？」, then for a recurring event today's scope question).
    struct DeleteQuestion: Equatable {
        enum Stage: Equatable {
            case confirm
            /// Between the two dialogs (one is gone before the next comes).
            case waitingScope
            case scope
        }

        var eventId: String
        var recurring: Bool
        var stage: Stage
    }

    /// The undo frame (§3.11): one, in memory only.
    struct UndoFrame: Equatable {
        var id = UUID()
        var kind: EventMoveRules.UndoKind
        /// The id after the write (a move's new id, a duplicate's copy).
        var writtenId: String
        /// The times before the write (what an undo writes back; a duplicate's own times).
        var originalStart: Date
        var originalEnd: Date
        /// What this app wrote (`EventMoveRules.mayRestore` compares the event with it).
        var written: EventFacts
        /// `inkCount` when it was written: ↶ undoes the event only while no ink came after it.
        var inkCount: Int
        var createdAt: Date
    }

    @Published private(set) var floating: Floating?
    @Published private(set) var selection: Selection?
    @Published private(set) var menu: Menu?
    @Published private(set) var draft: Draft?
    @Published private(set) var createHere: CreateHere?
    @Published private(set) var question: Question?
    @Published private(set) var deleteQuestion: DeleteQuestion?
    @Published private(set) var undoFrame: UndoFrame? {
        didSet { refreshUndoable() }
    }
    /// How the paper lies on the screen (from every gesture's paper and screen points and the canvas's `.overlay`).
    @Published private(set) var geometry: EventOverlayGeometry?
    /// The canvas's `holdForEvent` (§3.12, 0i-58): true while an event floats, a handle or a drag runs, the recurring
    /// question is up or a write runs; false while it is only selected.
    @Published private(set) var holdForEvent = false
    /// The toolbar's ↶ may undo the event (the mirror's `undoable`): an undo frame and no ink of the person's after it, not read
    /// only — `canUndoEvent` but for the age, which the frame's own timer ends (it throws the frame away at 10 minutes). It
    /// changes only when that answer flips, so the person's ink does not draw the screen again at every stroke.
    @Published private(set) var undoable = false
    /// Screenshot mode's photo of the finger shown now (`--screenshot-drag`, §6.5; `showForPhoto`), nil otherwise — always
    /// outside screenshot mode, and with no state asked for.
    @Published private(set) var photo: ScreenshotMode.DragShot?
    /// The paper rectangle a photo without a selection of its own hands the canvas as `eventSelection` (its box, its slot, its
    /// chip), so the canvas tells where the paper lies (`.overlay`, R4-10): the photo has no finger whose points would say it.
    @Published private(set) var photoAnchor: CGRect?

    /// The canvas's `eventSelection`: the selected box (paper), nil without a selection (a menu alone selects nothing); a
    /// photo's anchor (`photoAnchor`) while one without a selection is shown.
    var selectionRect: CGRect? {
        selection?.paperRect ?? photoAnchor
    }

    /// What the screen takes from the controller for the canvas and the toolbar (`EventDragWatch` hands it over when it
    /// changes): the hold, the selected box, a question up (the long press is off then, §3.2), ↶ may undo the event (`undoable`).
    /// It changes at a lift, a let go, a selection, a write — never at a move of the finger — so the screen is not drawn again
    /// at every move (the overlay alone follows the finger).
    struct Mirror: Equatable {
        var holdForEvent = false
        var selectionRect: CGRect?
        var asking = false
        var undoable = false
    }

    var mirror: Mirror {
        Mirror(holdForEvent: holdForEvent, selectionRect: selectionRect, asking: question != nil || deleteQuestion != nil,
               undoable: undoable)
    }

    // MARK: What the screen sets

    /// The writes (`EventStoreModel`); set by the screen when it appears. Nothing happens without it.
    var model: (any EventDragModel)?
    /// The screen's current layout (`layout`, on the joined path the window's `paths.span?.layout`): the day and the
    /// minute under a point, the selection's box, the landing place.
    var layout: (any PageLayout)? {
        didSet { layoutChanged() }
    }
    /// The app is read only (M5): moves, handles, 「複製」, 「削除」, the draft and the undo stop (§3.9's second table).
    var readOnly = false {
        didSet {
            if readOnly, !oldValue { becameReadOnly() }
            refreshUndoable()
        }
    }
    /// 「指でも書く」 (§3.6, §3.15): with it on, a long press on an empty slot writes and may offer 「ここに予定を作る」.
    var allowFinger = false
    /// What the screen does for the controller.
    var onEffect: (EventDragEffect) -> Void = { _ in }

    let calendar: Calendar
    let words: LayoutWords
    let features: EventFeatures
    private let clock: any EventDragClock
    private let haptics: any EventHapticsPlaying
    private let announcer: any EventAnnouncing

    // MARK: Inner state

    private enum Source: Equatable {
        case press
        case box
        case handle(EventDrag.Edge)
    }

    /// An event lifted: by the press, by a drag of the selected box, by a handle.
    private struct Moving {
        var source: Source
        var eventId: String
        var facts: EventFacts
        var rect: CGRect
        var anchor: CGPoint
        var anchorScreen: CGPoint
        var zoom: CGFloat
        var anchorPlace: EventDragPlace?
        var pastSlop = false
        var candidate: EventDragRange?
        var title: String
        var colorHex: String

        var original: EventDragRange { EventDragRange(start: facts.start, end: facts.end) }
        var effective: EventDragRange { candidate ?? original }
    }

    /// A press over an event that is not lifted: a menu on release in place.
    private struct Pressed {
        var hit: EventHit
        var items: [EventMenuItem]
        var context: MenuContext
        var recurring: Bool
        var anchor: CGPoint
        var zoom: CGFloat
        var pastSlop = false
        /// Read only over a movable box: a move asks for `.editEvent` (once).
        var blocksMove: Bool
        var blocked = false
    }

    /// A long press on an empty slot of the time grid.
    private struct EmptyPress {
        var place: EventDragPlace
        var anchor: CGPoint
        var screen: CGPoint
        var zoom: CGFloat
        var pastSlop = false
        /// 「指でも書く」 off: the draft box.
        var drafting: Bool
    }

    private enum Active {
        case lift(Moving)
        case press(Pressed)
        case empty(EmptyPress)
    }

    /// The event a landed box stands for: its id after the write and where it is now.
    private struct Landing: Equatable {
        var eventId: String
        var range: EventDragRange
    }

    /// The write a recurring event waits for (§3.9).
    private struct PendingWrite {
        var kind: EventMoveRules.UndoKind
        var eventId: String
        var expected: EventFacts
        var range: EventDragRange
        /// A VoiceOver action asked for it (`perform`): a failure is also announced.
        var spoken = false
    }

    private var active: Active?
    /// After the screen cancelled a gesture of the canvas itself, the canvas's moves, end and cancel of it are dropped
    /// until the next began (§3.2: the screen throws away what comes after its own cancel).
    private var ignoringCanvas = false
    private var pendingWrite: PendingWrite?
    private var writing = false
    private var awaitingPaper = false
    /// What the landed box waits for (§3.4, §3.10): the written event (its id after the write and its new range) and whether
    /// the canvas applied its paper since (`.paperApplied`; a duplicate holds nothing, so none is owed). The box goes when
    /// both are there — the canvas's first apply after the hold may carry no new paper yet, and the screen's new layout (and
    /// on the joined path the window's) comes after it — or after `paperWait`.
    private var landing: Landing?
    private var paperCame = false
    private var inkCount = 0 {
        didSet { refreshUndoable() }
    }
    /// The photo the screen asked for (`showForPhoto`): built when the layout shows its page and event, built again at every
    /// new layout (the launch's own page opening clears what is shown), until a touch of the person's ends it (`endPhoto`).
    private var photoRequest: PhotoRequest?
    /// The photo's 「ここに予定を作る」 before the canvas's geometry places it on the screen (`placePhoto`).
    private var photoCreateHere: CreateHere?
    private var selectionTimer: EventDragTimer?
    private var paperTimer: EventDragTimer?
    private var createHereTimer: EventDragTimer?
    private var strokeTimer: EventDragTimer?
    private var undoTimer: EventDragTimer?
    private var waitingForStrokes = false
    private var bandFacts: [String: EventFacts?] = [:]
    private var bandFactsRevision: Int?

    /// - Parameters: `clock` nil = the main queue's; `haptics` nil = `EventHaptics()` (silent in screenshot mode); `announcer`
    ///   nil = `EventVoiceAnnouncer()`. Made here because a default argument expression is not actor-isolated.
    init(model: (any EventDragModel)? = nil, clock: (any EventDragClock)? = nil, haptics: (any EventHapticsPlaying)? = nil,
         announcer: (any EventAnnouncing)? = nil, calendar: Calendar = DayKey.deviceCalendar, words: LayoutWords = LayoutWords.of(L.language),
         features: EventFeatures = .current) {
        self.model = model
        self.clock = clock ?? EventDragMainClock()
        self.haptics = haptics ?? EventHaptics()
        self.announcer = announcer ?? EventVoiceAnnouncer()
        self.calendar = calendar
        self.words = words
        self.features = features
    }

    // MARK: - The canvas's gestures

    /// One gesture of the canvas (`InkCanvasView.onEventGesture`).
    func handle(_ gesture: EventGesture) {
        switch gesture {
        case .overlay, .paperApplied, .palmRefused:
            break
        default:
            // A finger or a Pencil on the paper: a photo's state goes first (screenshot mode's `--screenshot-drag`).
            endPhoto()
        }
        switch gesture {
        case .pressBegan(let hit, let paper, let screen, let zoom):
            ignoringCanvas = false
            beginPress(hit, paper: paper, screen: screen, zoom: zoom)
        case .moved(let paper, let screen):
            guard !ignoringCanvas else { return }
            pressMoved(paper: paper, screen: screen)
        case .ended(let paper, let screen, _):
            // The latch decides (the same rule as the canvas's `moved`, from the same anchor and zoom).
            guard !ignoringCanvas else {
                ignoringCanvas = false
                return
            }
            pressEnded(paper: paper, screen: screen)
        case .pressStrokes(let ids):
            strokesArrived(ids)
        case .handle(let edge, let phase, let paper, let screen):
            selectionGesture(.handle(edge), phase: phase, paper: paper, screen: screen)
        case .selectedDrag(let phase, let paper, let screen):
            selectionGesture(.box, phase: phase, paper: paper, screen: screen)
        case .cancelled(let reason):
            guard !ignoringCanvas else {
                ignoringCanvas = false
                return
            }
            cancelActive(reason)
        case .overlay(let geometry):
            self.geometry = geometry
            paperMoved(geometry)
            placePhoto()
        case .paperApplied:
            paperApplied()
        case .palmRefused:
            // The canvas notes it (`EPp`); nothing to do here (no haptic, §3.3).
            break
        }
        refreshHold()
    }

    private func beginPress(_ hit: EventHit?, paper: CGPoint, screen: CGPoint, zoom: CGFloat) {
        // A question still up (the press is off then, §3.2) closes as 「キャンセル」.
        if pendingWrite != nil {
            pendingWrite = nil
            question = nil
            putBack()
        }
        dropActive()
        hideMenu()
        hideCreateHere()
        deselect()
        haptics.prepare()
        noteGeometry(paper: paper, screen: screen, zoom: zoom)
        guard let hit else {
            beginEmpty(paper: paper, screen: screen, zoom: zoom)
            return
        }
        let facts = model?.facts(eventId: hit.eventId)
        let refusal = EventMoveRules.canDrag(facts, calendar: calendar)
        switch hit.kind {
        case .monthItem, .yearChip:
            // §3.8: never lifted; a light haptic, the menu on release in place.
            haptics.play(.press)
            active = .press(Pressed(hit: hit, items: EventMoveRules.menu(for: refusal, readOnly: readOnly),
                                    context: hit.kind == .monthItem ? .month : .year, recurring: facts?.recurring ?? false,
                                    anchor: paper, zoom: zoom, blocksMove: false))
        case .timedBox:
            // MUTATION MS5: read only does not stop the move: the event is lifted and moved (was: if readOnly {)
            if readOnly, false {
                // §0.1, §3.9: read only answers first, for any event (the lead's decision 2 of 12/2): nothing is lifted, a
                // move asks for `.editEvent` (the purchase guidance, then 「閲覧専用です…」), a release in place shows the menu
                // with the event's own items; no refusal's haptic or toast.
                haptics.play(.press)
                active = .press(Pressed(hit: hit, items: EventMoveRules.menu(for: refusal, readOnly: readOnly), context: .timed,
                                        recurring: facts?.recurring ?? false, anchor: paper, zoom: zoom, blocksMove: true))
            } else if let refusal {
                // §3.4, §3.9: not lifted; the refusal's haptic and toast; the menu on release in place.
                refuse(refusal)
                active = .press(Pressed(hit: hit, items: EventMoveRules.menu(for: refusal, readOnly: readOnly), context: .timed,
                                        recurring: facts?.recurring ?? false, anchor: paper, zoom: zoom, blocksMove: false))
            } else if let facts {
                let look = box(for: hit.eventId, at: paper)
                let moving = Moving(source: .press, eventId: hit.eventId, facts: facts, rect: hit.paperRect, anchor: paper,
                                    anchorScreen: screen, zoom: zoom, anchorPlace: place(at: paper, keepingPage: nil),
                                    title: look?.title ?? facts.title, colorHex: look?.colorHex ?? Self.fallbackColor)
                active = .lift(moving)
                floating = Floating(eventId: hit.eventId, title: moving.title, colorHex: moving.colorHex, originalRect: hit.paperRect,
                                    anchorPaper: paper, fingerPaper: paper, fingerScreen: screen, landingRect: nil,
                                    timeText: timeText(moving.original), mode: .following)
                haptics.play(.lift)
                onEffect(.trace("EL"))
            }
        }
    }

    /// A long press on an empty slot (§3.6): on the time grid between 0:00 and 24:00 only (the memo below does nothing).
    private func beginEmpty(paper: CGPoint, screen: CGPoint, zoom: CGFloat) {
        guard let place = place(at: paper, keepingPage: nil), place.minute < Double(EventGeometry.dayMinutes) else { return }
        if allowFinger {
            // The finger writes as before; let go in place, 「ここに予定を作る」 may come (never read only: it cannot write).
            guard features.createHere, !readOnly else { return }
            active = .empty(EmptyPress(place: place, anchor: paper, screen: screen, zoom: zoom, drafting: false))
            return
        }
        guard !readOnly else {
            onEffect(.blocked(.createEvent))
            return
        }
        active = .empty(EmptyPress(place: place, anchor: paper, screen: screen, zoom: zoom, drafting: true))
        showDraft(day: place.day, pressMinute: place.minute, fingerMinute: nil, pageId: place.pageId)
    }

    private func pressMoved(paper: CGPoint, screen: CGPoint) {
        switch active {
        case .lift(var moving)? where moving.source == .press:
            update(&moving, paper: paper, screen: screen)
            active = .lift(moving)
        case .press(var pressed)?:
            noteGeometry(paper: paper, screen: screen, zoom: pressed.zoom)
            latch(&pressed.pastSlop, from: pressed.anchor, to: paper, zoom: pressed.zoom)
            if pressed.blocksMove, pressed.pastSlop, !pressed.blocked {
                pressed.blocked = true
                onEffect(.blocked(.editEvent))
            }
            active = .press(pressed)
        case .empty(var empty)?:
            noteGeometry(paper: paper, screen: screen, zoom: empty.zoom)
            latch(&empty.pastSlop, from: empty.anchor, to: paper, zoom: empty.zoom)
            active = .empty(empty)
            if empty.drafting {
                let finger = empty.pastSlop ? place(at: paper, keepingPage: empty.place.pageId)?.minute : nil
                showDraft(day: empty.place.day, pressMinute: empty.place.minute, fingerMinute: finger, pageId: empty.place.pageId)
            }
        default:
            break
        }
    }

    private func pressEnded(paper: CGPoint, screen: CGPoint) {
        switch active {
        case .lift(var moving)? where moving.source == .press:
            update(&moving, paper: paper, screen: screen)
            active = nil
            if moving.pastSlop {
                letGo(moving)
            } else {
                select(moving)
            }
        case .press(var pressed)?:
            latch(&pressed.pastSlop, from: pressed.anchor, to: paper, zoom: pressed.zoom)
            active = nil
            if !pressed.pastSlop, !pressed.items.isEmpty {
                menu = Menu(eventId: pressed.hit.eventId, anchor: pressed.hit.paperRect, items: pressed.items, context: pressed.context,
                            recurring: pressed.recurring)
                startSelectionTimer()
            }
        case .empty(var empty)?:
            latch(&empty.pastSlop, from: empty.anchor, to: paper, zoom: empty.zoom)
            active = nil
            if empty.drafting {
                let finger = empty.pastSlop ? place(at: paper, keepingPage: empty.place.pageId)?.minute : nil
                showDraft(day: empty.place.day, pressMinute: empty.place.minute, fingerMinute: finger, pageId: empty.place.pageId)
                if let draft {
                    onEffect(.openCreate(draft.range, pageId: draft.pageId))
                }
                draft = nil
            } else if !empty.pastSlop, features.createHere, !readOnly {
                showCreateHere(empty, screen: screen)
            }
        default:
            break
        }
    }

    // MARK: The selected event's drag and handles

    private func selectionGesture(_ part: EventPress.SelectionPart, phase: EventGesture.Phase, paper: CGPoint, screen: CGPoint) {
        switch phase {
        case .began:
            ignoringCanvas = false
            beginSelectionDrag(part, paper: paper, screen: screen)
        case .changed:
            guard !ignoringCanvas, case .lift(var moving)? = active, moving.source != .press else { return }
            update(&moving, paper: paper, screen: screen)
            active = .lift(moving)
        case .ended:
            guard !ignoringCanvas else {
                ignoringCanvas = false
                return
            }
            guard case .lift(var moving)? = active, moving.source != .press else { return }
            update(&moving, paper: paper, screen: screen)
            active = nil
            if moving.candidate == nil || moving.candidate == moving.original {
                // Nothing moved: back to the selection (its frame, handles and menu).
                floating = nil
                reselect(moving)
            } else {
                letGo(moving)
            }
        case .cancelled:
            // The canvas never sends it (a cancel is `.cancelled(_)`); taken as UIKit's.
            guard !ignoringCanvas else {
                ignoringCanvas = false
                return
            }
            cancelActive(.inactive)
        }
    }

    private func beginSelectionDrag(_ part: EventPress.SelectionPart, paper: CGPoint, screen: CGPoint) {
        guard let selection else { return }
        guard pendingWrite == nil else {
            // The recurring question is up for this event: the drag waits for its answer.
            ignoringCanvas = true
            return
        }
        // The slop latch needs the canvas's zoom (with 1 instead, iPhone's 0.28 would latch after about 3 pt, the shake the
        // latch is there for). A selection always follows a press that told the geometry, so this never happens; if it
        // did, nothing lifts or changes and the rest of this gesture is dropped.
        guard let zoom = geometry?.zoom else {
            ignoringCanvas = true
            return
        }
        dropActive()
        selectionTimer?.cancel()
        hideMenu()
        hideCreateHere()
        guard !readOnly else {
            onEffect(.blocked(.editEvent))
            ignoringCanvas = true
            deselect()
            return
        }
        let facts = model?.facts(eventId: selection.eventId)
        if let refusal = EventMoveRules.canDrag(facts, calendar: calendar) {
            refuse(refusal)
            ignoringCanvas = true
            deselect()
            return
        }
        guard let facts else { return }
        haptics.prepare()
        let source: Source
        switch part {
        case .box: source = .box
        case .handle(let edge): source = .handle(edge)
        }
        let look = box(for: selection.eventId, at: nil)
        let moving = Moving(source: source, eventId: selection.eventId, facts: facts, rect: selection.paperRect, anchor: paper,
                            anchorScreen: screen, zoom: zoom, anchorPlace: place(at: paper, keepingPage: nil),
                            title: look?.title ?? facts.title, colorHex: look?.colorHex ?? Self.fallbackColor)
        active = .lift(moving)
        floating = Floating(eventId: selection.eventId, title: moving.title, colorHex: moving.colorHex, originalRect: selection.paperRect,
                            anchorPaper: paper, fingerPaper: paper, fingerScreen: screen, landingRect: nil, timeText: timeText(moving.original),
                            mode: source == .box ? .following : .resizing)
    }

    // MARK: Moving

    private func update(_ moving: inout Moving, paper: CGPoint, screen: CGPoint) {
        noteGeometry(paper: paper, screen: screen, zoom: moving.zoom)
        latch(&moving.pastSlop, from: moving.anchor, to: paper, zoom: moving.zoom)
        let before = moving.effective
        moving.candidate = candidate(for: moving, at: paper)
        if moving.effective != before {
            haptics.play(.snap)
        }
        guard var shown = floating, shown.eventId == moving.eventId else { return }
        shown.fingerPaper = paper
        shown.fingerScreen = screen
        shown.landingRect = moving.candidate.flatMap { landingRect(for: $0, original: moving.rect) }
        shown.timeText = timeText(moving.effective)
        floating = shown
    }

    /// Where the event would land now (nil = nothing moved): before the latch, nothing; after it, `EventDrag.moved` with
    /// the day under the finger and the difference of the minutes from the anchor (a handle: `EventDrag.resized`).
    private func candidate(for moving: Moving, at paper: CGPoint) -> EventDragRange? {
        guard moving.pastSlop, let anchor = moving.anchorPlace else { return nil }
        switch moving.source {
        case .press, .box:
            // Question 1's default carries it across the window's pages; the cut 1 of §8.5 keeps it on its own page.
            let keeping = features.carryAcrossPages ? nil : anchor.pageId
            guard let place = place(at: paper, keepingPage: keeping) else { return nil }
            return EventDrag.moved(start: moving.facts.start, end: moving.facts.end, toDay: place.day,
                                   deltaMinutes: place.minute - anchor.minute, calendar: calendar).map { EventDragRange(start: $0.start, end: $0.end) }
        case .handle(let edge):
            guard let place = place(at: paper, keepingPage: anchor.pageId) else { return nil }
            return EventDrag.resized(start: moving.facts.start, end: moving.facts.end, edge: edge,
                                     deltaMinutes: place.minute - anchor.minute, calendar: calendar).map { EventDragRange(start: $0.start, end: $0.end) }
        }
    }

    /// The finger let go past the slop: nothing to write when it is back where it was (§3.4); a recurring event asks
    /// first (§3.9); else the write.
    private func letGo(_ moving: Moving) {
        guard let range = moving.candidate, range != moving.original else {
            floating = nil
            if moving.source != .press {
                reselect(moving)
            }
            return
        }
        floating?.mode = .placed
        let pending = PendingWrite(kind: Self.isHandle(moving.source) ? .resize : .move, eventId: moving.eventId,
                                   expected: moving.facts, range: range)
        // MUTATION MS2: a recurring event is written without the question (was: if moving.facts.recurring {)
        if moving.facts.recurring, false {
            pendingWrite = pending
            question = Question(eventId: moving.eventId)
            return
        }
        write(pending)
    }

    /// The write of a move or a handle (§3.10, §3.11): one `move`, then the undo frame and the toast with 「取り消す」, the
    /// selection goes (§3.5, 0i-8), and the box stays where it landed until the paper comes. A failure: the refusal's
    /// haptic, the error's toast (announced too when VoiceOver asked for the write, `PendingWrite.spoken`), the box back.
    private func write(_ pending: PendingWrite) {
        guard let model else {
            floating = nil
            return
        }
        writing = true
        refreshHold()
        defer {
            writing = false
            refreshHold()
        }
        do {
            let newId = try model.move(eventId: pending.eventId, expected: pending.expected, start: pending.range.start, end: pending.range.end)
            haptics.play(.drop)
            let frame = UndoFrame(kind: pending.kind, writtenId: newId, originalStart: pending.expected.start, originalEnd: pending.expected.end,
                                  written: pending.expected.moving(id: newId, start: pending.range.start, end: pending.range.end),
                                  inkCount: inkCount, createdAt: clock.now)
            keepUndo(frame)
            onEffect(.toast(pending.kind == .resize ? .resized : .moved, undo: frame.id))
            onEffect(.trace("EW"))
            // MUTATION MS7: the selection is not cleared after the save (was: deselect())
            hideMenu()
            if floating != nil {
                floating?.mode = .placed
                awaitPaper(Landing(eventId: newId, range: pending.range), paperCame: false)
            }
        } catch {
            haptics.play(.refuse)
            let notice = Self.notice(for: error)
            onEffect(.toast(notice, undo: nil))
            if pending.spoken {
                announcer.announce(notice.text)
            }
            floating = nil
            deselect()
            hideMenu()
        }
    }

    // MARK: Selecting

    private func select(_ moving: Moving) {
        floating = nil
        selection = Selection(eventId: moving.eventId, paperRect: moving.rect)
        menu = Menu(eventId: moving.eventId, anchor: moving.rect, items: EventMoveRules.menu(for: nil, readOnly: readOnly),
                    context: .timed, recurring: moving.facts.recurring)
        startSelectionTimer()
    }

    /// After a drag or a handle that moved nothing, or was cancelled: the selection again, with its menu.
    private func reselect(_ moving: Moving) {
        guard !readOnly else { return }
        select(moving)
    }

    /// Clears the selection and its menu.
    func deselect() {
        selectionTimer?.cancel()
        selectionTimer = nil
        if selection != nil {
            selection = nil
        }
        if let menu, menu.context == .timed {
            hideMenu()
        }
    }

    private func hideMenu() {
        if menu != nil {
            menu = nil
        }
        if selection == nil {
            selectionTimer?.cancel()
            selectionTimer = nil
        }
    }

    private func startSelectionTimer() {
        selectionTimer?.cancel()
        selectionTimer = clock.schedule(after: Self.selectionTimeout) { [weak self] in
            self?.selectionTimedOut()
        }
    }

    private func selectionTimedOut() {
        selectionTimer = nil
        guard active == nil else { return }
        selection = nil
        menu = nil
        refreshHold()
    }

    // MARK: Cancels

    private func cancelActive(_ reason: EventGesture.Cancel) {
        // MUTATION MS8: a second finger does not cancel the drag of the selected box or of a handle (it goes on)
        if reason == .secondFinger, case .lift(let moving)? = active, moving.source != .press { return }
        guard let running = active else {
            // Nothing runs: an Apple Pencil on the paper still clears the selection (§3.2, §3.5).
            if Self.clearsSelection(reason) {
                deselect()
                hideMenu()
                hideCreateHere()
            }
            return
        }
        // MUTATION MS6: a second finger's cancel writes the lifted event where the finger has it (letGo: the move is called)
        if reason == .secondFinger, case .lift(let moving) = running { active = nil; letGo(moving); return }
        active = nil
        floating = nil
        draft = nil
        if case .lift(let moving) = running, moving.source != .press, !Self.clearsSelection(reason) {
            reselect(moving)
        }
        if Self.clearsSelection(reason) {
            deselect()
            hideMenu()
        }
    }

    /// The screen cancels what runs by itself (§3.2, §3.12): a button outside the paper (「‹ 今日 ›」, ◀ ▶, 等倍, the
    /// heading, the toolbar), a sheet, the settings, a change of kind or page, a new canvas. Nothing is written: a floating
    /// event goes back, the question closes as 「キャンセル」, the selection and the menu go. What the canvas sends of the
    /// gesture afterwards is dropped until its next began. A photo's state goes too, and comes back with the next layout
    /// (`photoRequest`: screenshot mode opens its page through `show`, which comes here first).
    func cancelForScreen(_ reason: EventGesture.Cancel = .window) {
        clearPhoto()
        if active != nil || pendingWrite != nil {
            onEffect(.trace("EX"))
        }
        if active != nil {
            active = nil
            ignoringCanvas = true
        }
        // Only what is shown is cleared (the toolbar's and ↷'s calls draw nothing again when nothing is).
        if floating != nil { floating = nil }
        if draft != nil { draft = nil }
        if pendingWrite != nil {
            pendingWrite = nil
            question = nil
        }
        if deleteQuestion != nil { deleteQuestion = nil }
        deselect()
        hideMenu()
        hideCreateHere()
        refreshHold()
    }

    /// The lead's decision 3 (docs/R1_5.md D1b): after a gesture ended, the canvas sends one `.overlay` without a box on the
    /// first scroll or zoom, while nothing floats, is held or is selected. A menu that selects nothing (the month's, the year's,
    /// a refusal's, read only's) and 「ここに予定を作る」 do not follow the paper, so they close on it, as Apple's context menu
    /// closes on a scroll (and the button goes at a touch of the paper, §3.6). An overlay with a box (a lift, a handle, a drag,
    /// a selection) changes nothing here.
    private func paperMoved(_ geometry: EventOverlayGeometry) {
        guard geometry.originalRect == nil, active == nil, selection == nil, pendingWrite == nil else { return }
        hideMenu()
        hideCreateHere()
    }

    private func dropActive() {
        if active != nil {
            active = nil
            floating = nil
            draft = nil
        }
    }

    // MARK: The recurring question (§3.9)

    /// 「この回だけ」 (true) writes for this occurrence; 「キャンセル」 (false) puts it back.
    func answerRecurring(thisEvent: Bool) {
        guard let pending = pendingWrite else { return }
        pendingWrite = nil
        question = nil
        if thisEvent {
            write(pending)
        } else {
            putBack()
        }
        refreshHold()
    }

    /// The question's `isPresented` went false (any way of closing it). Unless 「この回だけ」 answered it, it is a cancel:
    /// nothing is written and the hold ends (checked on the next turn, after a button's own action).
    func recurringQuestionClosed() {
        // MUTATION MS10: the question closed without an answer cleans nothing up, the hold stays true (was: guard pendingWrite
        // != nil else { return })
        guard pendingWrite == nil else { return }
        _ = clock.schedule(after: 0) { [weak self] in
            guard let self, self.pendingWrite != nil else { return }
            self.pendingWrite = nil
            self.question = nil
            self.putBack()
            self.refreshHold()
        }
    }

    /// A floating event goes back without a write; a selected one is selected again, with its menu.
    private func putBack() {
        floating = nil
        onEffect(.trace("EX"))
        if let selected = selection, active == nil {
            menu = Menu(eventId: selected.eventId, anchor: selected.paperRect, items: EventMoveRules.menu(for: nil, readOnly: readOnly),
                        context: .timed, recurring: model?.facts(eventId: selected.eventId)?.recurring ?? false)
            startSelectionTimer()
        }
    }

    // MARK: The menu (§3.5, §3.8)

    /// A button of the shown menu.
    func menuChose(_ item: EventMenuItem) {
        guard let menu else { return }
        choose(item, eventId: menu.eventId, context: menu.context, recurring: menu.recurring, anchor: menu.anchor)
    }

    /// An item of a menu (the shown one, the band's `.contextMenu`): 「開く」 is never stopped; 「複製」 stops with
    /// `.createEvent` and 「削除」 with `.deleteEvent` while read only (§3.9's second table).
    func choose(_ item: EventMenuItem, eventId: String, context: MenuContext, recurring: Bool? = nil, anchor: CGRect? = nil) {
        endPhoto()
        hideMenu()
        switch item {
        case .open:
            deselect()
            onEffect(.openEditor(eventId))
        case .duplicate:
            duplicate(eventId, context: context, anchor: anchor)
        case .delete:
            guard !readOnly else {
                onEffect(.blocked(.deleteEvent))
                return
            }
            deleteQuestion = DeleteQuestion(eventId: eventId, recurring: recurring ?? (model?.facts(eventId: eventId)?.recurring ?? false),
                                            stage: .confirm)
        }
        refreshHold()
    }

    /// 「複製」 (§3.5, §3.10): a copy at the same time, then the undo frame (its undo removes the copy) and the toast. On the
    /// time grid the copy is selected (it moves at once) and shown where it is until its paper comes; the band, the month
    /// and the year have no selection.
    private func duplicate(_ eventId: String, context: MenuContext, anchor: CGRect?) {
        // MUTATION MS3: read only does not stop the duplicate (was: guard !readOnly else { onEffect(.blocked(.createEvent));
        // return })
        guard let model else { return }
        let look = box(for: eventId, at: nil)
        do {
            let copy = try model.duplicate(eventId: eventId)
            let frame = UndoFrame(kind: .duplicate, writtenId: copy.id, originalStart: copy.written.start, originalEnd: copy.written.end,
                                  written: copy.written, inkCount: inkCount, createdAt: clock.now)
            keepUndo(frame)
            onEffect(.toast(.duplicated, undo: frame.id))
            deselect()
            if context == .timed, let anchor, EventMoveRules.canDrag(copy.written, calendar: calendar) == nil {
                selection = Selection(eventId: copy.id, paperRect: anchor)
                menu = Menu(eventId: copy.id, anchor: anchor, items: EventMoveRules.menu(for: nil, readOnly: readOnly), context: .timed,
                            recurring: copy.written.recurring)
                startSelectionTimer()
                floating = Floating(eventId: copy.id, title: look?.title ?? copy.written.title, colorHex: look?.colorHex ?? Self.fallbackColor,
                                    originalRect: anchor, anchorPaper: .zero, fingerPaper: .zero, fingerScreen: .zero, landingRect: anchor,
                                    timeText: timeText(EventDragRange(start: copy.written.start, end: copy.written.end)), mode: .placed)
                // Nothing was held, so no `.paperApplied` is owed: the copy's box in the layout is enough.
                awaitPaper(Landing(eventId: copy.id, range: EventDragRange(start: copy.written.start, end: copy.written.end)), paperCame: true)
            }
        } catch {
            haptics.play(.refuse)
            onEffect(.toast(Self.notice(for: error), undo: nil))
        }
    }

    /// 「削除」 of the confirmation: a recurring event asks its scope next (today's question), else it is removed.
    func confirmDelete() {
        guard var asked = deleteQuestion, asked.stage == .confirm else { return }
        if asked.recurring {
            asked.stage = .waitingScope
            deleteQuestion = asked
            _ = clock.schedule(after: Self.scopeQuestionDelay) { [weak self] in
                guard let self, var waiting = self.deleteQuestion, waiting.stage == .waitingScope else { return }
                waiting.stage = .scope
                self.deleteQuestion = waiting
            }
        } else {
            removeEvent(asked.eventId, span: .thisEvent)
        }
    }

    /// The scope question's 「この回だけ」 or 「以降すべて」.
    func chooseDeleteScope(_ span: EventSpan) {
        guard let asked = deleteQuestion, asked.stage == .scope else { return }
        removeEvent(asked.eventId, span: span)
    }

    /// 「キャンセル」 of either dialog.
    func cancelDelete() {
        deleteQuestion = nil
    }

    /// A dialog's `isPresented` went false at `stage`: unless a button moved the question on, it is a cancel (checked on
    /// the next turn, after a button's own action).
    func deleteDialogClosed(_ stage: DeleteQuestion.Stage) {
        guard deleteQuestion?.stage == stage else { return }
        _ = clock.schedule(after: 0) { [weak self] in
            guard let self, self.deleteQuestion?.stage == stage else { return }
            self.deleteQuestion = nil
        }
    }

    /// Removes the event (today's `delete(eventId:span:)`) and toasts today's 「予定を削除しました」. No undo (§3.5).
    private func removeEvent(_ eventId: String, span: EventSpan) {
        deleteQuestion = nil
        guard !readOnly else {
            onEffect(.blocked(.deleteEvent))
            return
        }
        guard let model else { return }
        do {
            try model.delete(eventId: eventId, span: span)
            onEffect(.toast(.deleted, undo: nil))
            if selection?.eventId == eventId {
                deselect()
            }
            if let frame = undoFrame, frame.writtenId == eventId {
                discardUndo()
            }
        } catch {
            haptics.play(.refuse)
            onEffect(.toast(Self.notice(for: error), undo: nil))
        }
    }

    // MARK: The band's menu (§3.8)

    /// The items of an all-day bar's `.contextMenu` (§3.8): the calendar, the organiser and the attendees decide
    /// (`EventMoveRules.menu`, the all-day rule never removes an item). The facts are read once per reload of the events
    /// (the band is drawn again on every scroll).
    func bandMenu(for eventId: String) -> [EventMenuItem] {
        EventMoveRules.menu(for: EventMoveRules.canDrag(bandFact(eventId), calendar: calendar), readOnly: readOnly)
    }

    /// An item of a bar's `.contextMenu`.
    func bandChose(_ item: EventMenuItem, eventId: String) {
        choose(item, eventId: eventId, context: .allDay, recurring: bandFact(eventId)?.recurring ?? false)
    }

    /// VoiceOver's answer for an event (`EventAccessibility.items`' `refusal`, §3.14): `EventMoveRules.canDrag` of its facts,
    /// read once per reload of the events (as the band's), since the items are made again at every drawing of the screen.
    func refusal(of eventId: String) -> EventMoveRules.Refusal? {
        EventMoveRules.canDrag(bandFact(eventId), calendar: calendar)
    }

    private func bandFact(_ eventId: String) -> EventFacts? {
        guard let model else { return nil }
        if bandFactsRevision != model.revision {
            bandFacts = [:]
            bandFactsRevision = model.revision
        }
        if let known = bandFacts[eventId] {
            return known
        }
        let facts = model.facts(eventId: eventId)
        bandFacts[eventId] = .some(facts)
        return facts
    }

    // MARK: Undo (§3.11)

    /// The person's own ink (the screen's two notices of it: the page binding's writer, `paths.onOwnInk`).
    func noteOwnInk() {
        inkCount += 1
    }

    /// May the toolbar's ↶ undo the event? An undo frame younger than 10 minutes, no ink of the person's after it, not
    /// read only. The screen's ↶ is enabled by `(canUndo || undoable) && !readOnly` (the mirror's `undoable`, this but for
    /// the age, which the frame's timer ends).
    var canUndoEvent: Bool {
        guard let frame = undoFrame, !readOnly else { return false }
        // MUTATION MS1: the toolbar's undo does not look at the ink's count (was: frame.inkCount == inkCount && ...)
        return clock.now.timeIntervalSince(frame.createdAt) < Self.undoLifetime
    }

    /// `undoable` again (the frame, the person's ink or read only changed); published only when it flips.
    private func refreshUndoable() {
        let now = !readOnly && undoFrame.map { $0.inkCount == inkCount } == true
        if undoable != now { undoable = now }
    }

    /// The toolbar's ↶ (after the screen's own `.undoRedo` gate). The toolbar is a button outside the paper (§3.2, §3.12):
    /// first what runs is put back unwritten (a floating event, a handle, a drag, the recurring question) and the selection,
    /// a menu and 「ここに予定を作る」 go (`cancelForScreen`; the button would otherwise outlive the dot it names, §3.6); then
    /// true when it undid (or tried to undo) the event, false when the ink's undo is the screen's to run.
    func undo() -> Bool {
        endPhoto()
        cancelForScreen(.window)
        guard canUndoEvent, let frame = undoFrame else { return false }
        restore(frame)
        return true
    }

    /// 「取り消す」 of the toast (10 s): the frame it was shown for, whatever ink came meanwhile (it names the event).
    func undoFromToast(_ frameId: UUID) {
        endPhoto()
        guard let frame = undoFrame, frame.id == frameId else { return }
        guard clock.now.timeIntervalSince(frame.createdAt) < Self.undoLifetime else {
            discardUndo()
            return
        }
        deselect()
        hideMenu()
        restore(frame)
    }

    /// Writes back the times, or removes the copy, when the event is still what this app wrote (`mayRestore`); else
    /// nothing and 「ほかの所で…」. Read only stops it (`.editEvent`) and the frame goes.
    private func restore(_ frame: UndoFrame) {
        guard !readOnly else {
            onEffect(.blocked(.editEvent))
            discardUndo()
            return
        }
        guard let model else { return }
        let current = model.find(id: frame.writtenId, near: frame.written.start)
        guard EventMoveRules.mayRestore(current: current, written: frame.written, kind: frame.kind) else {
            discardUndo()
            haptics.play(.refuse)
            onEffect(.toast(.changedElsewhere, undo: nil))
            return
        }
        do {
            switch frame.kind {
            case .move, .resize:
                _ = try model.move(eventId: frame.writtenId, expected: frame.written, start: frame.originalStart, end: frame.originalEnd)
            case .duplicate:
                try model.delete(eventId: frame.writtenId, span: .thisEvent)
                if selection?.eventId == frame.writtenId {
                    deselect()
                }
            }
            discardUndo()
            onEffect(.toast(.undone, undo: nil))
        } catch {
            discardUndo()
            haptics.play(.refuse)
            onEffect(.toast(Self.notice(for: error), undo: nil))
        }
    }

    private func keepUndo(_ frame: UndoFrame) {
        undoTimer?.cancel()
        undoFrame = frame
        let id = frame.id
        undoTimer = clock.schedule(after: Self.undoLifetime) { [weak self] in
            guard let self, self.undoFrame?.id == id else { return }
            self.discardUndo()
        }
    }

    /// Forgets the undo frame (§3.11): the screen's page or kind changes, the account, 全て消す, an import.
    func discardUndo() {
        undoTimer?.cancel()
        undoTimer = nil
        if undoFrame != nil {
            undoFrame = nil
        }
    }

    /// The editor saved or deleted an event (`handleSubmit`): the frame of that event goes (a copy whose contents the
    /// person changed is never removed by an undo, 0i-57).
    func eventEdited(eventId: String) {
        guard let frame = undoFrame else { return }
        if frame.writtenId == eventId || frame.written.calendarItemIdentifier == Self.item(of: eventId) {
            // MUTATION MS9: the editor's save (or delete) of the event keeps its undo frame (was: discardUndo())
        }
    }

    /// The editor's answer (`handleSubmit`'s one line, §3.11, 0i-57): an event saved or deleted in the editor drops its undo
    /// frame (`eventEdited`); a cancel, a new event and the sheet that only looks keep it.
    func editorAnswered(_ request: EventEditorRequest, _ result: EventEditorResult) {
        guard case .edit(let eventId, _) = request.mode else { return }
        switch result {
        case .save, .delete:
            eventEdited(eventId: eventId)
        case .cancel:
            break
        }
    }

    /// The screen opens a page (`show`: ◀ ▶ on one page, a kind, a date of the heading, 「今日」 far away, a double tap): what
    /// runs is put back and the selection goes (§3.2, §3.12); the undo frame goes with the kind, or with the one page's page
    /// (`dropsUndo`, §3.11; on the joined path it goes when its day leaves the window, `layoutChanged`).
    func pageWillOpen(dropsUndo: Bool) {
        cancelForScreen(.window)
        if dropsUndo {
            discardUndo()
        }
    }

    /// The app went to the background: the frame goes (§3.11), an open question is a cancel, the button goes.
    func appWentToBackground() {
        clearPhoto()
        discardUndo()
        if pendingWrite != nil {
            pendingWrite = nil
            question = nil
            putBack()
        }
        hideCreateHere()
        refreshHold()
    }

    private func becameReadOnly() {
        cancelForScreen(.window)
        discardUndo()
    }

    // MARK: Taps and touches of the screen

    /// A finger's single tap on the paper, before the screen's own (`handleTap`, `joinedTap`): with a selection or a menu
    /// shown, the tap only clears it (Apple's way) — true: do nothing else; a tap on that event itself opens the editor as
    /// before (false). Without one, false.
    func tap(on eventId: String?) -> Bool {
        let shown = selection?.eventId ?? menu?.eventId
        endPhoto()
        hideCreateHere()
        guard let shown else { return false }
        deselect()
        hideMenu()
        return !(eventId != nil && eventId == shown)
    }

    /// A stroke began on the paper (`onPenDown`; while a selection exists only a Pencil writes): the selection, the menu
    /// and 「ここに予定を作る」 go.
    func penDown() {
        endPhoto()
        deselect()
        hideMenu()
        hideCreateHere()
    }

    // MARK: 「ここに予定を作る」 (§3.6)

    private func showCreateHere(_ empty: EmptyPress, screen: CGPoint) {
        let range = EventDrag.draft(day: empty.place.day, pressMinute: empty.place.minute, fingerMinute: nil, calendar: calendar)
        createHere = CreateHere(paper: empty.anchor, screen: screen, range: EventRange(start: range.start, end: range.end, allDay: false),
                                pageId: empty.place.pageId, strokeIds: nil)
        createHereTimer?.cancel()
        createHereTimer = clock.schedule(after: Self.createHereLifetime) { [weak self] in
            guard let self, !self.waitingForStrokes else { return }
            self.hideCreateHere()
        }
    }

    private func strokesArrived(_ ids: [String]) {
        guard features.createHere, var button = createHere, button.strokeIds == nil else { return }
        button.strokeIds = ids
        createHere = button
        if waitingForStrokes {
            finishCreateHere()
        }
    }

    /// The button: the dot goes (`.removeStrokes`, one ↶ step) and the sheet opens with the pressed time; without the
    /// dot's id yet it waits 0.5 s, then opens without taking the dot away (`EHx`).
    func pressCreateHere() {
        guard let button = createHere, !waitingForStrokes else { return }
        // The photo's button works as the real one (its dot never came: the sheet opens after 0.5 s, `EHx`).
        forgetPhoto()
        createHereTimer?.cancel()
        createHereTimer = nil
        if button.strokeIds != nil {
            finishCreateHere()
            return
        }
        waitingForStrokes = true
        strokeTimer = clock.schedule(after: Self.strokeWait) { [weak self] in
            self?.finishCreateHere()
        }
    }

    private func finishCreateHere() {
        strokeTimer?.cancel()
        strokeTimer = nil
        waitingForStrokes = false
        guard let button = createHere else { return }
        createHere = nil
        if let ids = button.strokeIds {
            if !ids.isEmpty {
                onEffect(.removeStrokes(ids))
            }
        } else {
            onEffect(.trace("EHx"))
        }
        onEffect(.openCreate(button.range, pageId: button.pageId))
    }

    private func hideCreateHere() {
        guard !waitingForStrokes else { return }
        createHereTimer?.cancel()
        createHereTimer = nil
        if createHere != nil {
            createHere = nil
        }
    }

    // MARK: VoiceOver (§3.14)

    /// One of VoiceOver's actions on an event (`EventAccessibility.elements`' `perform`): 「開く」, 「削除」 (always through
    /// the confirmation, E-1) and the moves of `EventSpokenAction.step`, which go the finger's way (the recurring question,
    /// read only's `.editEvent`, the toast with 「取り消す」) and only where a finger could take the event
    /// (`spokenMoveIsInReach`). false when it did nothing.
    ///
    /// A move that fails — a refusal (「この予定は変更できません」, 「この予定は、編集画面で変えてください」), 「ほかの所で…」 or a
    /// write error, also after the recurring question it asked — announces its error toast's text (`announcer`, the lead's
    /// decision 3 of 12/2): that toast has no 「取り消す」, so it is one element VoiceOver does not read by itself. A move that
    /// is written needs none (its toast with 「取り消す」 announces itself, `ToastView`).
    ///
    /// Recorded, not changed (12/2): the moves keep the event in its day's 0:00–24:00 as a finger's do (`EventDrag.moved`),
    /// so near midnight 「15分遅く」 may move it less than 15 minutes (23:50–23:59 → 23:51–24:00) and 「15分早く」 likewise
    /// stops at 0:00 (0:10–0:40 → 0:00–0:30); an event already at the edge does not move (false).
    func perform(_ action: EventSpokenAction, eventId: String) -> Bool {
        endPhoto()
        switch action {
        case .open:
            choose(.open, eventId: eventId, context: .timed)
            return true
        case .delete:
            // MUTATION MV3: VoiceOver's delete calls the delete door without the confirmation (was: choose(.delete, eventId:
            // eventId, context: .timed))
            removeEvent(eventId, span: .thisEvent)
            return true
        case .earlier, .later, .previousDay, .nextDay:
            guard features.spokenMoves, let step = action.step, let model else { return false }
            guard !readOnly else {
                onEffect(.blocked(.editEvent))
                return true
            }
            let facts = model.facts(eventId: eventId)
            if let refusal = EventMoveRules.canDrag(facts, calendar: calendar) {
                refuse(refusal, spoken: true)
                return true
            }
            guard let facts else { return false }
            let day = DayKey(facts.start, calendar: calendar).adding(days: step.days)
            guard let moved = EventDrag.moved(start: facts.start, end: facts.end, toDay: day, deltaMinutes: Double(step.minutes),
                                              calendar: calendar) else { return false }
            let range = EventDragRange(start: moved.start, end: moved.end)
            guard spokenMoveIsInReach(from: EventDragRange(start: facts.start, end: facts.end), to: range) else { return false }
            let pending = PendingWrite(kind: .move, eventId: eventId, expected: facts, range: range, spoken: true)
            deselect()
            hideMenu()
            // MUTATION MS2: VoiceOver's move of a recurring event is written without the question too (was: if facts.recurring {)
            if facts.recurring, false {
                pendingWrite = pending
                question = Question(eventId: eventId)
                refreshHold()
            } else {
                write(pending)
            }
            return true
        }
    }

    /// Where VoiceOver may take an event: where a finger could (§3.4).
    /// - On the joined path, inside the window (「窓の外へは運ばない」): the undo frame of an event whose day left the window is
    ///   thrown away at the next layout (§3.11), so the toast's 「取り消す」 and ↶ would do nothing.
    /// - With the cut 1 of §8.5 (question 1's B, `carryAcrossPages` false), on the event's own page.
    /// - On the one-page path with pages carried, anywhere: the day page's 「前の日へ」「次の日へ」 leave the page (§3.14) and
    ///   the frame stays (that path throws it away only when the person changes the page).
    /// Without a layout (the screen has none yet) nothing stops it.
    private func spokenMoveIsInReach(from original: EventDragRange, to moved: EventDragRange) -> Bool {
        guard let layout else { return true }
        let target = page(showing: moved, in: layout)
        if layout is SpanLayout, target == nil {
            return false
        }
        if !features.carryAcrossPages, target == nil || target != page(showing: original, in: layout) {
            return false
        }
        return true
    }

    /// The page of `layout` whose time grid shows `range` (on the joined path one of the window's pages), nil for none.
    private func page(showing range: EventDragRange, in layout: any PageLayout) -> String? {
        let timed = EventRange(start: range.start, end: range.end, allDay: false)
        if let span = layout as? SpanLayout {
            return span.pages.first { $0.snapRect(for: timed, calendar: calendar) != nil }?.pageId
        }
        return layout.snapRect(for: timed, calendar: calendar) != nil ? layout.pageId : nil
    }

    // MARK: Screenshot mode's photos of the finger (§6.5)

    /// A photo the screen asked for: its state and the event it shows.
    private struct PhotoRequest: Equatable {
        var state: ScreenshotMode.DragShot
        var eventId: String
    }

    /// How far a photo's event goes (§6.5): to the next day for the week (`lifted`, `undo`), on its own day for the day page
    /// (`day-lifted`), two hours later; a photo's empty slot is the next day's 17:00 (`create`, `create-here`).
    static let photoMoveMinutes: Double = 120
    static let photoSlotMinute: Double = 17 * 60

    /// Screenshot mode's photo of the finger (`--screenshot-drag`, docs/R1_5_CONTRACT.md §2.1, §6.5, 0i-24; the screen asks at
    /// its appearance, never outside screenshot mode): an XCUITest cannot stop in the middle of a long press, so the state is
    /// built here, from the screen's layout, once it shows the state's page (`DragShot.page`) and `eventId`, and again at
    /// every new layout until a touch of the person's ends it (the launch's own page opening clears it on the way, as it
    /// clears any state):
    /// - `lifted`, `day-lifted`: the event floats under a finger that took it two hours later (the next day on the week): the
    ///   cover of its place, the box a little off the snapped place as a finger holds it, the time label of where it lands;
    /// - `selected`: its frame, its handles and its menu 「開く」「複製」「削除」;
    /// - `undo`: the move written once on the next turn (the writable demo, `--screenshot-event-writes`), then the toast
    ///   「予定を移動しました」 with 「取り消す」 (the screen keeps it), the event where it landed and ↶ — the finger's own path;
    /// - `create`: the draft box of the next day's 17:00; `create-here`: 「ここに予定を作る」 there (no dot: nothing is written);
    /// - `month-menu`: the menu of the event's chip on the month.
    /// Nothing floats for the canvas (`holdForEvent` stays false, so no paper waits) and no timer takes the state away.
    func showForPhoto(_ state: ScreenshotMode.DragShot, eventId: String) {
        photoRequest = PhotoRequest(state: state, eventId: eventId)
        buildPhoto()
    }

    /// Builds the asked photo on the layout now (its places again when it is shown already); nothing until the layout shows
    /// its page and its event, or while a gesture or a question runs.
    private func buildPhoto() {
        guard let request = photoRequest, let model, let layout, layout.kind == request.state.page, active == nil, pendingWrite == nil,
              let facts = model.facts(eventId: request.eventId) else { return }
        switch request.state {
        case .lifted, .dayLifted:
            guard let box = box(for: request.eventId, at: nil),
                  let range = photoRange(facts, days: request.state == .lifted ? 1 : 0) else { return }
            let landing = landingRect(for: range, original: box.frame) ?? box.frame
            let anchor = CGPoint(x: box.frame.midX, y: box.frame.midY)
            // A finger holds the box a little off the place it snaps to (under a quarter of 15 minutes).
            let finger = CGPoint(x: anchor.x + landing.minX - box.frame.minX + box.frame.width * 0.1,
                                 y: anchor.y + landing.minY - box.frame.minY + landing.height * 0.06)
            setPhotoFloating(Floating(eventId: request.eventId, title: box.title, colorHex: box.colorHex, originalRect: box.frame,
                                      anchorPaper: anchor, fingerPaper: finger, fingerScreen: geometry?.screenPoint(paper: finger) ?? .zero,
                                      landingRect: landing, timeText: timeText(range), mode: .following))
            setPhotoAnchor(box.frame)
        case .selected:
            guard let box = box(for: request.eventId, at: nil) else { return }
            let next = Selection(eventId: request.eventId, paperRect: box.frame)
            if selection != next { selection = next }
            setPhotoMenu(Menu(eventId: request.eventId, anchor: box.frame,
                              items: EventMoveRules.menu(for: EventMoveRules.canDrag(facts, calendar: calendar), readOnly: readOnly),
                              context: .timed, recurring: facts.recurring))
        case .undo:
            // Read only writes nothing (§3.9), a photo neither.
            guard !readOnly, let range = photoRange(facts, days: 1) else { return }
            // Once: the write's reload brings new layouts, which must not write again.
            photoRequest = nil
            let pending = PendingWrite(kind: .move, eventId: request.eventId, expected: facts, range: range)
            _ = clock.schedule(after: 0) { [weak self] in
                guard let self, self.active == nil, self.pendingWrite == nil else { return }
                self.write(pending)
            }
            return
        case .create, .createHere:
            guard let box = box(for: request.eventId, at: nil) else { return }
            let day = box.day.adding(days: 1)
            let drafted = EventDrag.draft(day: day, pressMinute: Self.photoSlotMinute, fingerMinute: nil, calendar: calendar)
            let range = EventRange(start: drafted.start, end: drafted.end, allDay: false)
            guard let slot = layout.snapRect(for: range, calendar: calendar) else { return }
            let pageId = place(at: CGPoint(x: slot.midX, y: slot.midY), keepingPage: nil)?.pageId ?? layout.pageId
            if request.state == .create {
                let next = Draft(range: range, pageId: pageId, paperRect: slot,
                                 timeText: timeText(EventDragRange(start: drafted.start, end: drafted.end)))
                if draft != next { draft = next }
            } else {
                guard features.createHere else {
                    // The cut 2 of §8.5 took the button out: no photo of it.
                    photoRequest = nil
                    return
                }
                photoCreateHere = CreateHere(paper: CGPoint(x: slot.midX, y: slot.minY + slot.height / 4), screen: .zero, range: range,
                                             pageId: pageId, strokeIds: nil)
            }
            setPhotoAnchor(slot)
        case .monthMenu:
            guard let hit = Self.eventHit(target: .timedChip(request.eventId), layout: layout, point: .zero) else { return }
            setPhotoMenu(Menu(eventId: request.eventId, anchor: hit.paperRect,
                              items: EventMoveRules.menu(for: EventMoveRules.canDrag(facts, calendar: calendar), readOnly: readOnly),
                              context: .month, recurring: facts.recurring))
            setPhotoAnchor(hit.paperRect)
        }
        if photo != request.state { photo = request.state }
        placePhoto()
    }

    /// Where a photo's event goes: `days` later, two hours later (nil when the event cannot be moved there).
    private func photoRange(_ facts: EventFacts, days: Int) -> EventDragRange? {
        EventDrag.moved(start: facts.start, end: facts.end, toDay: DayKey(facts.start, calendar: calendar).adding(days: days),
                        deltaMinutes: Self.photoMoveMinutes, calendar: calendar).map { EventDragRange(start: $0.start, end: $0.end) }
    }

    private func setPhotoFloating(_ next: Floating) {
        if floating != next { floating = next }
    }

    private func setPhotoMenu(_ next: Menu) {
        if menu != next { menu = next }
    }

    private func setPhotoAnchor(_ next: CGRect) {
        if photoAnchor != next { photoAnchor = next }
    }

    /// The photo's screen points from the canvas's geometry (the canvas tells it for the anchor or the selection): the finger
    /// of a lift (its time label) and 「ここに予定を作る」, which is drawn only once it has its place.
    private func placePhoto() {
        guard photo != nil, let geometry else { return }
        if var shown = floating, shown.mode == .following, active == nil {
            let screen = geometry.screenPoint(paper: shown.fingerPaper)
            if shown.fingerScreen != screen {
                shown.fingerScreen = screen
                floating = shown
            }
        }
        if var button = photoCreateHere {
            button.screen = geometry.screenPoint(paper: button.paper)
            if createHere != button { createHere = button }
        }
    }

    /// A touch of the person's (the paper, a menu, a button, ↶, VoiceOver): the photo is not asked for any more and what it
    /// showed goes.
    private func endPhoto() {
        photoRequest = nil
        clearPhoto()
    }

    /// What a photo showed goes (its request stays: the next layout builds it again).
    private func clearPhoto() {
        guard let shown = photo else { return }
        dropPhotoMarks()
        switch shown {
        case .lifted, .dayLifted:
            if active == nil { floating = nil }
        case .create:
            if active == nil { draft = nil }
        case .createHere:
            hideCreateHere()
        case .selected:
            deselect()
            hideMenu()
        case .monthMenu:
            hideMenu()
        case .undo:
            break
        }
    }

    /// The photo is not asked for any more and its marks go, what it showed stays (its 「ここに予定を作る」 pressed works as
    /// the real one).
    private func forgetPhoto() {
        photoRequest = nil
        dropPhotoMarks()
    }

    private func dropPhotoMarks() {
        photoCreateHere = nil
        if photo != nil { photo = nil }
        if photoAnchor != nil { photoAnchor = nil }
    }

    // MARK: The paper

    /// The landed box waits for its paper (§3.4, §3.10: no flicker): see `landing`.
    private func awaitPaper(_ landing: Landing, paperCame: Bool) {
        awaitingPaper = true
        self.landing = landing
        self.paperCame = paperCame
        paperTimer?.cancel()
        paperTimer = clock.schedule(after: Self.paperWait) { [weak self] in
            self?.landed()
        }
        if paperCame, layoutShowsLanding() {
            landed()
        }
    }

    /// The canvas applied what it held (`.paperApplied`): the box goes once the screen's layout also shows the written event
    /// where it landed (`layoutChanged` looks again when it comes).
    private func paperApplied() {
        guard awaitingPaper else { return }
        paperCame = true
        if layoutShowsLanding() {
            landed()
        }
    }

    /// The landed box goes: its paper is there, or `paperWait` passed.
    private func landed() {
        guard awaitingPaper else { return }
        awaitingPaper = false
        landing = nil
        paperCame = false
        paperTimer?.cancel()
        paperTimer = nil
        if active == nil, pendingWrite == nil {
            floating = nil
        }
        layoutChanged()
    }

    /// Does the screen's layout show the written event where it landed: a box of its id on that day at those minutes (the
    /// box's visual minutes of `TimedEventEngine`)? A recurring occurrence keeps its id, so the id alone would find the box
    /// of the old place in the layout from before the write.
    private func layoutShowsLanding() -> Bool {
        guard let landing, let layout else { return false }
        let day = DayKey(landing.range.start, calendar: calendar)
        let event = LayoutEvent(id: landing.eventId, title: "", allDay: false, start: landing.range.start, end: landing.range.end,
                                colorHex: "", calendarId: "")
        let minutes = TimedEventEngine.visualMinutes(of: event, day: day, calendar: calendar)
        return layout.timedBoxes.contains {
            $0.eventId == landing.eventId && $0.day == day && $0.startMinute == minutes.start && $0.endMinute == minutes.end
        }
    }

    /// The layout changed: the landed box goes when its paper is there (`landing`); the selection's box follows its id (and
    /// goes when the event is gone, unless its paper is still awaited); on the joined path the undo frame goes when its
    /// event's day left the window (§3.11).
    private func layoutChanged() {
        guard let layout else { return }
        if awaitingPaper, paperCame, layoutShowsLanding() {
            landed()
            return
        }
        if let selected = selection {
            if let box = layout.timedBoxes.first(where: { $0.eventId == selected.eventId }) {
                if box.frame != selected.paperRect {
                    selection?.paperRect = box.frame
                }
                if let shown = menu, shown.eventId == selected.eventId, shown.anchor != box.frame {
                    menu?.anchor = box.frame
                }
            } else if !awaitingPaper {
                deselect()
            }
        }
        if let span = layout as? SpanLayout, let frame = undoFrame, !frame.written.allDay,
           span.snapRect(for: EventRange(start: frame.written.start, end: frame.written.end, allDay: false), calendar: calendar) == nil {
            discardUndo()
        }
        buildPhoto()
    }

    // MARK: Helpers

    private func refreshHold() {
        let holding: Bool
        if case .lift? = active {
            holding = true
        } else {
            holding = pendingWrite != nil || writing
        }
        if holdForEvent != holding {
            holdForEvent = holding
        }
    }

    private func latch(_ pastSlop: inout Bool, from anchor: CGPoint, to paper: CGPoint, zoom: CGFloat) {
        if !pastSlop, EventDrag.isPastSlop(from: anchor, to: paper, zoom: zoom) {
            pastSlop = true
        }
    }

    private func noteGeometry(paper: CGPoint, screen: CGPoint, zoom: CGFloat) {
        guard zoom.isFinite, zoom > 0, paper.x.isFinite, paper.y.isFinite, screen.x.isFinite, screen.y.isFinite else { return }
        let origin = CGPoint(x: screen.x - paper.x * zoom, y: screen.y - paper.y * zoom)
        let original = floating.map { EventOverlayGeometry(zoom: zoom, paperOrigin: origin, originalRect: nil).screenRect(paper: $0.originalRect) }
        let next = EventOverlayGeometry(zoom: zoom, paperOrigin: origin, originalRect: original ?? geometry?.originalRect)
        if geometry != next {
            geometry = next
        }
    }

    /// The day and the minute under a paper point of `layout` (§3.4): on the joined path the page `EventDrag.target` names
    /// (kept on `keepingPage` when given), else the page's own.
    func place(at point: CGPoint, keepingPage: String?) -> EventDragPlace? {
        guard let layout else { return nil }
        if let span = layout as? SpanLayout {
            return ScreenPaths.eventTarget(layout: span, point: point, keepingPage: keepingPage)
        }
        guard let day = EventDrag.day(in: layout, atX: point.x), let minute = EventDrag.minute(in: layout, atY: point.y) else { return nil }
        return EventDragPlace(pageId: layout.pageId, day: day, minute: minute)
    }

    /// The box of `eventId` in `layout` (the one under `point` first): its title and colour float with it.
    private func box(for eventId: String, at point: CGPoint?) -> TimedEventBox? {
        guard let boxes = layout?.timedBoxes.filter({ $0.eventId == eventId }), !boxes.isEmpty else { return nil }
        if let point, let under = boxes.first(where: { $0.frame.contains(point) }) {
            return under
        }
        return boxes.first
    }

    /// Where a range lands on the time grid (paper): its column's place, keeping the original box's x and width when it
    /// stays in the same column.
    private func landingRect(for range: EventDragRange, original: CGRect) -> CGRect? {
        guard let layout,
              let snap = layout.snapRect(for: EventRange(start: range.start, end: range.end, allDay: false), calendar: calendar) else { return nil }
        if original.minX >= snap.minX - 0.5, original.maxX <= snap.maxX + 0.5 {
            return CGRect(x: original.minX, y: snap.minY, width: original.width, height: snap.height)
        }
        let inset = min(2, snap.width / 4)
        return CGRect(x: snap.minX + inset, y: snap.minY, width: min(original.width, snap.width - 2 * inset), height: snap.height)
    }

    private func showDraft(day: DayKey, pressMinute: Double, fingerMinute: Double?, pageId: String) {
        let range = EventDrag.draft(day: day, pressMinute: pressMinute, fingerMinute: fingerMinute, calendar: calendar)
        let eventRange = EventRange(start: range.start, end: range.end, allDay: false)
        let next = Draft(range: eventRange, pageId: pageId, paperRect: layout?.snapRect(for: eventRange, calendar: calendar),
                         timeText: timeText(EventDragRange(start: range.start, end: range.end)))
        if draft != next {
            draft = next
        }
    }

    /// 「10:15〜11:30」, as a box's `timeText` (the app's words).
    func timeText(_ range: EventDragRange) -> String {
        TimedEventEngine.timeRangeText(start: range.start, end: range.end, calendar: calendar, words: words)
    }

    /// The refusal of §3.9 at a press: the haptic and the toast; for a VoiceOver action (`spoken`) also the toast's text
    /// announced.
    private func refuse(_ refusal: EventMoveRules.Refusal, spoken: Bool = false) {
        haptics.play(.refuse)
        let notice = Self.notice(for: refusal)
        onEffect(.toast(notice, undo: nil))
        if spoken {
            announcer.announce(notice.text)
        }
    }

    /// The colour of a floating box whose box is not in the layout (the paper's grey).
    static let fallbackColor = "#8E8E93"

    private static func isHandle(_ source: Source) -> Bool {
        if case .handle = source { return true }
        return false
    }

    /// The cancels that also clear the selection (§3.2, §3.5): an Apple Pencil, a sheet, a change of tool, a new canvas.
    static func clearsSelection(_ reason: EventGesture.Cancel) -> Bool {
        switch reason {
        case .pencil, .sheet, .tool, .window: return true
        case .secondFinger, .palm, .scroll, .inactive: return false
        }
    }

    /// The toast of a refusal (§3.9): 「この予定は変更できません」 for a calendar that cannot be changed and an invitation;
    /// 「この予定は、編集画面で変えてください」 for attendees, all-day, two days, zero length; today's "not found".
    static func notice(for refusal: EventMoveRules.Refusal) -> EventDragNotice {
        switch refusal {
        case .readOnlyCalendar, .invited: return .cannotMove
        case .hasAttendees, .allDay, .multiDay, .zeroLength: return .useEditor
        case .notFound: return .failed(.eventNotFound)
        }
    }

    /// The toast of a failed write: changed elsewhere (§3.10 4), else today's words of `EventWriteError`.
    static func notice(for error: Error) -> EventDragNotice {
        if let moveError = error as? EventMoveError, moveError == .changedElsewhere { return .changedElsewhere }
        if let writeError = error as? EventWriteError { return .failed(writeError) }
        return .failed(.failed(error.localizedDescription))
    }

    /// The `calendarItemIdentifier` part of a layout id (`<item>@<seconds>`; an id without "@" is all item).
    static func item(of layoutId: String) -> String {
        guard let at = layoutId.lastIndex(of: "@") else { return layoutId }
        return String(layoutId[..<at])
    }

    // MARK: Pure helpers of the wiring

    /// The canvas's `eventPressMode` (§3.2, 0i-49): off while a sheet, the settings, a question or the account question is
    /// up (`covered`), with the lasso or the 予定 tool, with a lasso selection, with the eraser while 「指でも書く」 is on (the
    /// finger erases first), and while 「指でも書く」 is on when the cut 4 of §8.5 took that out; else on, for 0.5 s or 0.7 s,
    /// with what hides the paper's edges (`hidden`, left out of the auto scroll's edges).
    static func pressMode(covered: Bool, overlayTool: Bool, lassoSelection: Bool, eraser: Bool, allowFinger: Bool,
                          hidden: UIEdgeInsets, features: EventFeatures = .current) -> EventPressMode {
        if covered || overlayTool || lassoSelection || (eraser && allowFinger) || (allowFinger && !features.fingerDrawingPress) {
            return .off
        }
        return .on(duration: EventPress.duration(allowFinger: allowFinger), edgeInsets: hidden)
    }

    /// What hides the paper's edges from the auto scroll (§3.4, `EventPressMode`'s `edgeInsets`): the folded round button
    /// (the dock's clearance at the bottom, as the canvas's `bottomClearance`) and a peeking bar on its edge (its slot's 74 pt);
    /// the open bar has a slot of its own beside the paper, so nothing.
    static func hiddenInsets(mode: ToolbarMode, edge: PaletteEdge) -> UIEdgeInsets {
        switch mode {
        case .expanded:
            return .zero
        case .collapsed:
            return UIEdgeInsets(top: 0, left: 0, bottom: ToolbarLogic.paperBottomClearance(.collapsed), right: 0)
        case .peek:
            switch edge {
            case .bottom: return UIEdgeInsets(top: 0, left: 0, bottom: ToolbarLogic.topSlotHeight, right: 0)
            case .top: return UIEdgeInsets(top: ToolbarLogic.topSlotHeight, left: 0, bottom: 0, right: 0)
            case .left: return UIEdgeInsets(top: 0, left: ToolbarLogic.sideSlotWidth, bottom: 0, right: 0)
            case .right: return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: ToolbarLogic.sideSlotWidth)
            }
        }
    }

    /// The event a tap answers (a bar, a chip, a box), nil for 「+n件」, a date and nothing (`tap(on:)`'s argument).
    static func eventId(of target: HitTarget?) -> String? {
        switch target {
        case .allDayBar(let id)?, .timedChip(let id)?, .timedBox(let id)?: return id
        case .moreChips?, .date?, nil: return nil
        }
    }

    /// The event under a finger as a tap answers it (§3.2: `.timedBox` → a box of the time grid, a month's `.timedChip`
    /// and `.allDayBar` → `.monthItem`, a year's (thick) `.allDayBar` → `.yearChip`; 「+n件」, a date, nothing → nil), with
    /// its rectangle on `layout` (paper; the one under `point` first). The one-page path's `eventAt` is this of
    /// `tapTarget`; the joined path's is `ScreenPaths.eventAt`.
    static func eventHit(target: HitTarget?, layout: any PageLayout, point: CGPoint) -> EventHit? {
        func pick(_ frames: [CGRect]) -> CGRect? {
            frames.first { $0.contains(point) } ?? frames.first
        }
        switch target {
        case .timedBox(let id)?:
            guard let rect = pick(layout.timedBoxes.filter { $0.eventId == id }.map(\.frame)) else { return nil }
            return EventHit(eventId: id, paperRect: rect, kind: .timedBox)
        case .timedChip(let id)?:
            guard let month = layout as? MonthPageLayout,
                  let rect = pick(month.timedChips.filter { $0.eventId == id && !$0.isMore }.map(\.frame)) else { return nil }
            return EventHit(eventId: id, paperRect: rect, kind: .monthItem)
        case .allDayBar(let id)?:
            if let year = layout as? YearPageLayout {
                guard let rect = pick(year.chips.filter { $0.eventId == id && !$0.isThin }.map(\.frame)) else { return nil }
                return EventHit(eventId: id, paperRect: rect, kind: .yearChip)
            }
            guard layout.kind == .month, let rect = pick(layout.allDayBars.filter { $0.eventId == id }.map(\.frame)) else { return nil }
            return EventHit(eventId: id, paperRect: rect, kind: .monthItem)
        case .moreChips?, .date?, nil:
            return nil
        }
    }
}
