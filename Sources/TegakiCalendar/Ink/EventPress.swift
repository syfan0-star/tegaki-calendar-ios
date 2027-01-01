import Layout
import PencilKit
import QuartzCore
import UIKit
import UIKit.UIGestureRecognizerSubclass

// 1.5 (docs/R1_5_CONTRACT.md §2 (the Z row), §2.1, §3.2–§3.7, §3.12, §3.14, §4.5 R4, §5.5; 0i-3, 0i-6, 0i-7, 0i-59,
// 0i-61, 0i-64): the finger's long press on the events of the paper, outside the frozen canvas. The canvas
// (`Ink/InkCanvasView.swift`, line 1 of the frozen table, re-based once in R4) only holds the lines that attach,
// enable and wire what is here; the types, the numbers and the pure rules live in this file:
// - `EventPress`: the press's numbers, the palm rule (`pressAllowed`), the finger's own stroke (`pressStrokeIds`),
//   the rule of §3.7 (a) and where a selected box and its handles are touched.
// - `EventPressRecognizer` / `EventSelectionPanRecognizer`: the long press and the drag of a selected box without a
//   long press, both refusing a palm when a touch comes down (`admits(_:otherTouches:)`) and while it moves. The press
//   also makes PencilKit's own long presses and taps inside the canvas wait for it to fail (`EventPress.waitsForPress`,
//   §14.33: PencilKit's 「すべてを選択」「空白を挿入」 menu no longer opens over a press).
// - `EventPressTracker`: the pressing finger's state (when and where it came down, whether an Apple Pencil touched
//   meanwhile, the 10 pt slop latch) and the promise "one began, exactly one ended or cancelled" (pure; a table tests it).
// - `EventGesture` and its parts (`EventHit`, `EventPressMode`, `EventOverlayGeometry`): what the canvas tells the
//   screen. The canvas knows no EventKit: event ids, paper rectangles and finger moves only.
// - `EventAutoScroll` / `EventAutoScrollClock`: the auto scroll's step and the display link that drives it (R4-12).
// - `EventSpokenAction` / `EventSpokenItem`: VoiceOver's types (V's; here because the canvas's arguments use them, 0i-64).
//
// What the lead decided before this file (docs/R1_5.md, S0'' and D1a):
// - §3.7 is built with (a): on the press's `.began` over an event, PencilKit's `drawingGestureRecognizer` is switched
//   off and on, which drops the stroke the finger has been drawing (run 46714477690; `dropsFingerStroke`).
// - The canvas finds the event under a point with the screen's current layout (`InkCanvasView.eventAt`, built on
//   `parent.layout`), never with the canvas's `appliedLayout`, which is replaced on geometry changes only and does
//   not hold the events loaded after it.
// - The 10 pt slop latch (`EventDrag.touchSlop`, `EventDrag.isPastSlop`): `EventPressTracker.pastSlop`, which is the
//   `moved` of `.ended(paper:screen:moved:)`; the auto scroll starts only once it is true.

// MARK: - The numbers and the pure rules

/// The long press's numbers and pure rules (§2.1, §3.2, §3.3, §3.5–§3.7). Nothing here keeps state.
enum EventPress {
    /// The press with 「指でも書く」 off (the iPad's default; s).
    static let duration: TimeInterval = 0.5
    /// The press with 「指でも書く」 on (the iPhone's default; s). Longer, because the finger writes too.
    static let durationWithFinger: TimeInterval = 0.7
    /// How far the finger may move before the press is recognised (pt; `UILongPressGestureRecognizer.allowableMovement`).
    static let allowableMovement: CGFloat = 10
    /// After an Apple Pencil lifts, no press begins for this long (s; §3.3). Another number than the band's
    /// `InkCanvasView.palmHold` (0.5 s, the paper flowing sideways): an event lifted is nearer to how a writer pauses.
    static let palmHold: TimeInterval = 1.5
    /// How far past `palmHold` the press over an item is recognised (s; `itemHold`): the second asking must not come before it.
    static let itemHoldMargin: TimeInterval = 0.05
    /// A touch whose `majorRadius` is larger than this (pt) is taken for a palm (§3.3, §14.32): halfway between the reported
    /// steps 62.6 (12 mm) and 73.1 (14 mm) of a 132 pt-per-inch iPad; a flat finger pad is up to about 52 and the side of a
    /// writing hand about 94 or more (public measurements on older devices, scaled: an inference). 32 until D1, whose
    /// 13-inch iPad simulator touches were 37.15 (run 46895704366). Provisional: the owner's check table rows 3, 9–14, 23
    /// and 34–36 may change it, as `palmHold` (§14.32's rules, decided beforehand).
    static let palmRadius: CGFloat = 68
    /// The finger's own stroke (`pressStrokeIds`): created from this long before the touch-down (s; the clocks of the touch
    /// and of the stroke) …
    static let strokeTimeWindow: TimeInterval = 0.1
    /// … to this long after it (s; §14.34, 0.1 until D1''). PencilKit may begin the finger's stroke late while the main thread
    /// is busy: in the D1'' run 47005343720 its Begin came 109 ms after the finger's touch, and the button left the dot (its
    /// id never came, `EHx`). Not longer than the shortest press (`duration`): a press is recognised at least this long after
    /// the touch-down and the finger lifts after that, so a stroke begun after the lift (a Pencil's) is never taken.
    static let strokeTimeAfter: TimeInterval = duration
    /// … and starting within this distance of where the finger touched (screen pt).
    static let strokeReach: CGFloat = 10
    /// The side of a selected box's handle as a target (screen pt; the handle looks smaller, §3.5).
    static let handleTarget: CGFloat = 44

    /// The press's duration for the setting 「指でも書く」 (§3.15: the setting decides, not the kind of device).
    static func duration(allowFinger: Bool) -> TimeInterval {
        allowFinger ? durationWithFinger : duration
    }

    /// What the palm rule reads of the Apple Pencil (the canvas's `pencilsDown` and `lastPencilUpAt`).
    struct PencilState: Equatable, Sendable {
        /// Pencils touching the paper now.
        var pencilsDown = 0
        /// When a Pencil last lifted (the canvas's clock); nil when none has yet.
        var lastPencilUp: Date?
    }

    /// Why a finger's touch is not taken for a press or a drag (§3.3), in the order `refusal` asks.
    enum Refusal: Equatable, Sendable {
        /// An Apple Pencil touches the paper.
        case pencilDown
        /// An Apple Pencil lifted less than `palmHold` ago.
        case pencilRecent
        /// The touch is larger than `palmRadius` (or its size is not a number).
        case palmSized
        /// Another finger, a Pencil or a palm touches the paper too.
        case otherTouches
        /// A Pencil touched the paper between the finger's touch-down and the press (`EventPressTracker.pencilTouched`;
        /// the second asking, when the press is recognised).
        case pencilTouched
    }

    /// Is a touch of this `majorRadius` a palm? Larger than `palmRadius`; a radius that is not a number counts as one
    /// (the safe side).
    static func isPalmSized(_ radius: CGFloat) -> Bool {
        !(radius <= palmRadius)
    }

    /// The short mark of a size that decided (§14.32), for `InkTrace` alone (TestFlight's 「記録」; never the UI tests'
    /// probe): `name` (`EPd`/`EPb`/`EPg`/`EPw` for the long press, `ESd`/`ESb`/`ESg` for the selected event's drag), the
    /// touch's `majorRadius` with one decimal (`?` when it is not a finite number) and the refusal's letter, none when
    /// admitted: `s` palm-sized, `p` a Pencil down, `h` a Pencil lifted less than `palmHold` ago, `o` other touches,
    /// `t` a Pencil touched since the touch-down (no call site gives `t` today: `refusal` never answers `.pencilTouched`,
    /// which `EventPressTracker.mayBegin` reads after `EPb` is written). ASCII only; no id, title, time, date or point (§2.1).
    static func sizeMark(_ name: String, _ radius: CGFloat, _ refusal: Refusal?) -> String {
        let size = radius.isFinite ? String(format: "%.1f", Double(radius)) : "?"
        let letter: String
        switch refusal {
        case nil: letter = ""
        case .palmSized: letter = "s"
        case .pencilDown: letter = "p"
        case .pencilRecent: letter = "h"
        case .otherTouches: letter = "o"
        case .pencilTouched: letter = "t"
        }
        return name + size + letter
    }

    /// The palm rule's answer (§3.3): nil when the touch may become a press or a drag, else the first reason, in this
    /// order: a Pencil touches the paper (`pencilsDown` > 0); a Pencil lifted less than `palmHold` before `now`
    /// (0 ≤ now − lastPencilUp < 1.5; a `lastPencilUp` after `now`, the clock set back, holds nothing, as
    /// `InkCanvasView.horizontalPanMayBegin`); `touchRadius` (`UITouch.majorRadius`) is larger than `palmRadius`;
    /// `otherTouches` ≥ 1 (`otherTouches(excluding:in:)`).
    static func refusal(touchRadius: CGFloat, pencilsDown: Int, otherTouches: Int, lastPencilUp: Date?, now: Date) -> Refusal? {
        if pencilsDown > 0 { return .pencilDown }
        if let up = lastPencilUp {
            let elapsed = now.timeIntervalSince(up)
            if elapsed >= 0, elapsed < palmHold { return .pencilRecent }
        }
        if isPalmSized(touchRadius) { return .palmSized }
        if otherTouches > 0 { return .otherTouches }
        return nil
    }

    /// May this touch become a press or a drag (§2.1, §3.3)? `otherTouches` is the number of the touch's
    /// `event.allTouches`, this touch left out, that are a finger (`.direct`) or a Pencil (`otherTouches(excluding:in:)`;
    /// not the canvas's `fingersDown`, whose count at that moment depends on the order of the recognisers). True when
    /// `refusal` has no reason.
    static func pressAllowed(touchRadius: CGFloat, pencilsDown: Int, otherTouches: Int, lastPencilUp: Date?, now: Date) -> Bool {
        refusal(touchRadius: touchRadius, pencilsDown: pencilsDown, otherTouches: otherTouches, lastPencilUp: lastPencilUp, now: now) == nil
    }

    /// 1.8 (docs/R1_8_CONTRACT.md 0r-132): how long a finger that came down over a photo, a PDF or a label waits when only `palmHold`
    /// refuses it: until just past `palmHold` after the lift, never less than the press's own `duration`, so the second asking (the same
    /// rule) admits it. nil: the rule stays as it is (no Pencil lifted that recently, or another reason too: a Pencil down, a palm's
    /// size, another touch). Over an event and an empty slot nobody asks this: a palm there still moves and makes nothing.
    static func itemHold(duration: TimeInterval, touchRadius: CGFloat, pencilsDown: Int, otherTouches: Int, lastPencilUp: Date?,
                         now: Date) -> TimeInterval? {
        func reason(_ up: Date?) -> Refusal? {
            refusal(touchRadius: touchRadius, pencilsDown: pencilsDown, otherTouches: otherTouches, lastPencilUp: up, now: now)
        }
        guard let up = lastPencilUp, reason(up) == .pencilRecent, reason(nil) == nil else { return nil }
        return max(duration, palmHold - now.timeIntervalSince(up) + itemHoldMargin)
    }

    /// The other touches of a touch's event (§3.3): those of `touches` that are not `touch`, are a finger (`.direct`)
    /// or an Apple Pencil, and have not ended or been cancelled. A palm usually touches in several places, so it counts.
    @MainActor
    static func otherTouches(excluding touch: UITouch, in touches: Set<UITouch>) -> Int {
        touches.reduce(0) { count, other in
            guard other !== touch, other.type == .direct || other.type == .pencil,
                  other.phase != .ended, other.phase != .cancelled else { return count }
            return count + 1
        }
    }

    /// The finger's own stroke of a press (§3.6, §3.7 (b)): of `candidates` (the strokes the canvas has just added),
    /// the one created from `strokeTimeWindow` (0.1 s) before `touchDownAt` to `strokeTimeAfter` (0.5 s, §14.34) after it
    /// whose first point is within `strokeReach` (10 screen pt) of `touchDownPoint` — the points in paper coordinates
    /// (lu), the distance × `zoom`. At most one id: when several qualify, the nearest in time (either side), then in
    /// distance, then the smallest id. Empty when a Pencil touched the paper during the press (`pencilTouched`: a Pencil's
    /// stroke is never taken off nor erased), when the zoom is not a positive number, or when none qualifies.
    static func pressStrokeIds(_ candidates: [PressStrokeCandidate], touchDownAt: Date, touchDownPoint: CGPoint, zoom: CGFloat,
                               pencilTouched: Bool) -> [String] {
        guard !pencilTouched, zoom.isFinite, zoom > 0, touchDownPoint.x.isFinite, touchDownPoint.y.isFinite else { return [] }
        var best: (seconds: TimeInterval, distance: CGFloat, id: String)?
        for candidate in candidates {
            let offset = candidate.createdAt.timeIntervalSince(touchDownAt)
            guard offset.isFinite, offset >= -strokeTimeWindow, offset <= strokeTimeAfter else { continue }
            let seconds = abs(offset)
            let dx = candidate.firstPoint.x - touchDownPoint.x
            let dy = candidate.firstPoint.y - touchDownPoint.y
            let distance = (dx * dx + dy * dy).squareRoot() * zoom
            guard distance.isFinite, distance <= strokeReach else { continue }
            let entry = (seconds: seconds, distance: distance, id: candidate.id)
            if let current = best, (current.seconds, current.distance, current.id) <= (entry.seconds, entry.distance, entry.id) { continue }
            best = entry
        }
        return best.map { [$0.id] } ?? []
    }

    /// What `pressStrokeIds` read, as one line of the app's output for the UI tests (§14.34; `EventPressTracker.strokesLanded`
    /// writes it with `--screenshot-probe` only, which the UI tests' job keeps in `ui-tests-app-output.txt`): whether the
    /// press's stroke was found, the number of candidates, each one's time from the touch-down (signed ms: its
    /// `PKStroke.path.creationDate` against the canvas's clock at the touch-down) and its first point's distance from the
    /// touch-down point (screen pt), `*` after the one taken — at most four — and the rule. It tells a stroke begun late
    /// (D1'') from one whose time comes from the touch, or whose id or place did not match. No id, no time of day, no point
    /// (§2.1). ASCII.
    static func pressStrokeNote(_ candidates: [PressStrokeCandidate], touchDownAt: Date, touchDownPoint: CGPoint, zoom: CGFloat,
                                taken: [String]) -> String {
        let shown = candidates.prefix(4).map { candidate -> String in
            let ms = candidate.createdAt.timeIntervalSince(touchDownAt) * 1000
            let dx = candidate.firstPoint.x - touchDownPoint.x
            let dy = candidate.firstPoint.y - touchDownPoint.y
            let distance = Double((dx * dx + dy * dy).squareRoot() * zoom)
            let time = ms.isFinite ? String(format: "%+.0f ms", ms) : "? ms"
            let reach = distance.isFinite ? String(format: "%.1f pt", distance) : "? pt"
            return time + " " + reach + (taken.contains(candidate.id) ? " *" : "")
        }
        let more = candidates.count > shown.count ? ", ..." : ""
        let head = taken.isEmpty ? "event press: no stroke of the press" : "event press: the press's stroke found"
        let rule = String(format: "-%.0f..+%.0f ms, %.0f pt", strokeTimeWindow * 1000, strokeTimeAfter * 1000, Double(strokeReach))
        let list = shown.isEmpty ? "none" : shown.joined(separator: ", ") + more
        return "\(head) among \(candidates.count) landed (\(list); the rule \(rule))"
    }

    /// The candidates of `pressStrokeIds` among the strokes the canvas holds (R4-9): each stroke whose ledger id (`id`, the
    /// ledger's `id(of:)`) is in `added`, with `PKStroke.path.creationDate` and the path's first point with the stroke's
    /// transform applied (the canvas's paper coordinates, lu). A stroke without points is left out.
    static func strokeCandidates(_ strokes: [PKStroke], added: Set<String>, id: (PKStroke) -> String?) -> [PressStrokeCandidate] {
        strokes.compactMap { stroke in
            guard let strokeId = id(stroke), added.contains(strokeId), let first = stroke.path.first else { return nil }
            return PressStrokeCandidate(id: strokeId, createdAt: stroke.path.creationDate, firstPoint: first.location.applying(stroke.transform))
        }
    }

    /// §3.7 (a), the lead's decision after S0'' (run 46714477690): on the press's `.began`, the canvas switches
    /// `canvas.drawingGestureRecognizer.isEnabled` false and then true — PencilKit then drops the stroke the finger has
    /// been drawing, and nothing reaches the ledger — when the press is over an event (`hit` is not nil; a press on an
    /// empty slot keeps writing, §3.6) and no Apple Pencil touches the paper (its stroke is never cut, §3.3).
    static func dropsFingerStroke(hit: EventHit?, pencilsDown: Int) -> Bool {
        hit != nil && pencilsDown <= 0
    }

    /// Must `other` wait for the finger's long press (`press`, on the canvas) to fail (§14.33, the lead's decision after the iPad
    /// run 46932076951 of r15-alt-ipad2)? With 「指でも書く」 off, PencilKit answers a finger held still on the canvas and let go
    /// with its own edit menu 「すべてを選択」「空白を挿入」, about 1–2.5 s after the lift and over our menu's bottom handle; it
    /// comes from PencilKit's own long presses or taps inside the canvas (an inference: which one is not measured; both kinds are
    /// covered). Apple offers no switch for that menu, so they wait for our press: if the press begins, they fail (UIKit's failure
    /// requirement, UIGestureRecognizer.h; the subclass's own answer counts as the delegate's, UIGestureRecognizerSubclass.h).
    /// Where the press fails (a palm, a second finger, a Pencil since the finger came down) or is off, they go on as in 1.4.4.
    ///
    /// Public facts only, never a class name: a `UILongPressGestureRecognizer` or `UITapGestureRecognizer` on the canvas or a
    /// view inside it (the canvas itself counts), not the press nor another press of ours, not ours (every recogniser of the
    /// canvas's coordinator has the press's delegate as its own: the taps, `blockedInputRecognizer`), not PencilKit's
    /// `drawingGestureRecognizer`, not the scroll view's pan or pinch, and not one that already makes the press wait for it
    /// (no cycle: its own subclass or delegate answering `shouldBeRequiredToFail(by: press)`). The Pencil's own recognisers
    /// are of other kinds and take no wait; the press takes no Pencil.
    @MainActor
    static func waitsForPress(_ other: UIGestureRecognizer, press: UIGestureRecognizer) -> Bool {
        guard other !== press, !(other is EventPressRecognizer), other is UILongPressGestureRecognizer || other is UITapGestureRecognizer,
              let canvas = press.view, let place = other.view, place.isDescendant(of: canvas) else { return false }
        if let ours = press.delegate, other.delegate === ours { return false }
        if let pencilKit = canvas as? PKCanvasView, other === pencilKit.drawingGestureRecognizer { return false }
        if let scroll = canvas as? UIScrollView, other === scroll.panGestureRecognizer || other === scroll.pinchGestureRecognizer {
            return false
        }
        if other.shouldBeRequiredToFail(by: press) || other.delegate?.gestureRecognizer?(other, shouldBeRequiredToFailBy: press) == true {
            return false
        }
        return true
    }

    /// The part of a selected event a finger touches (§3.2, §3.5).
    enum SelectionPart: Equatable, Sendable {
        /// The box itself: a drag without a long press moves it.
        case box
        /// The round handle on its top (`.start`) or bottom (`.end`) edge: a drag changes its length.
        case handle(EventDrag.Edge)
    }

    /// Where a handle sits (paper): the middle of the box's top edge (`.start`) or of its bottom edge (`.end`). The
    /// screen's overlay draws the handles here, and `selectionPart` finds them here.
    static func handleCentre(_ edge: EventDrag.Edge, of rect: CGRect) -> CGPoint {
        CGPoint(x: rect.midX, y: edge == .start ? rect.minY : rect.maxY)
    }

    /// The part of `selection` (the selected event's paper rectangle, the canvas's `eventSelection`) under `point`
    /// (paper) at `zoom`: a handle when the point is within `handleTarget` / 2 (22 screen pt) of its centre sideways
    /// and within 22 pt of its edge outside the box — inside the box, within a quarter of the box's height at most,
    /// so the middle half of a box always moves the box, however short — the nearer handle when both qualify; else
    /// the box when it contains the point; else nil (the finger scrolls, taps or writes as without a selection).
    /// nil for no selection, an empty or infinite rectangle, a point or a zoom that is not a (positive) number.
    static func selectionPart(at point: CGPoint, selection: CGRect?, zoom: CGFloat) -> SelectionPart? {
        guard let rect = selection?.standardized, !rect.isNull, !rect.isInfinite,
              rect.minX.isFinite, rect.minY.isFinite, rect.maxX.isFinite, rect.maxY.isFinite,
              point.x.isFinite, point.y.isFinite, zoom.isFinite, zoom > 0 else { return nil }
        let half = handleTarget / 2 / zoom
        let inward = min(half, rect.height / 4)
        var nearest: (edge: EventDrag.Edge, distance: CGFloat)?
        if abs(point.x - rect.midX) <= half {
            if point.y >= rect.minY - half, point.y <= rect.minY + inward {
                nearest = (.start, abs(point.y - rect.minY))
            }
            if point.y >= rect.maxY - inward, point.y <= rect.maxY + half {
                let distance = abs(point.y - rect.maxY)
                if let start = nearest, start.distance <= distance {} else { nearest = (.end, distance) }
            }
        }
        if let edge = nearest?.edge { return .handle(edge) }
        // The box's edges count as the box (CGRect.contains leaves out its right and bottom edges).
        let inside = point.x >= rect.minX && point.x <= rect.maxX && point.y >= rect.minY && point.y <= rect.maxY
        return inside ? .box : nil
    }
}

/// A stroke the canvas has just added, as `EventPress.pressStrokeIds` reads it (§2.1): its id, `PKStroke.path.creationDate`
/// and its first point in the canvas's paper coordinates (the path's first location with the stroke's transform applied).
struct PressStrokeCandidate: Equatable, Sendable {
    var id: String
    var createdAt: Date
    var firstPoint: CGPoint
}

// MARK: - What the canvas tells the screen

/// The event under a finger (§2.1, §3.2): the screen's `eventAt(point, zoom)` answers it with the same answer as a tap
/// (the one-page path's `tapTarget`, the joined path's `ScreenPaths.tapTarget`, on the screen's current layout — never
/// the canvas's `appliedLayout`, docs/R1_5.md S0''). nil is an empty slot.
struct EventHit: Equatable, Sendable {
    /// The event's layout id (`LayoutEvent.id`).
    var eventId: String
    /// Its box (or bar, or chip) on the paper (lu; on the joined path the window's lu).
    var paperRect: CGRect
    var kind: Kind

    enum Kind: Equatable, Sendable {
        /// A timed box of the week's or the day's time grid: it may be lifted (§3.4).
        case timedBox
        /// A bar or a chip of the month: a menu only (§3.8).
        case monthItem
        /// A chip of the year whose tap opens the event: a menu only (§3.8).
        case yearChip
        /// 1.7 (docs/R1_7_CONTRACT.md §3.2 R5): a photo, a PDF or a text label on the paper (no event above it). Its
        /// `eventId` is `ItemHit.eventIdPrefix` + the item's id (`ItemHit.itemId(of:)`), its `paperRect` the item's on the
        /// paper. The finger's press goes to `PaperItemDragController`, never to the events' moves.
        case item
    }
}

/// Whether the canvas's long press is on, as the screen decides it (§2.1, §3.2): `.off` while a sheet, the settings,
/// a question or the account question is up (on both paths), with the lasso or the 予定 tool, with a lasso selection,
/// and with the eraser while 「指でも書く」 is on; else `.on`. Read only keeps it on (「開く」 works, §3.9).
enum EventPressMode: Equatable {
    case off
    /// `duration`: `EventPress.duration(allowFinger:)`. `edgeInsets`: what the folded round button, the peeking bar and
    /// an open toolbar hide of the paper (pt), left out of the auto scroll's edges (§3.4).
    case on(duration: TimeInterval, edgeInsets: UIEdgeInsets)

    var isOn: Bool {
        if case .on = self { return true }
        return false
    }

    /// The press's duration; nil when off.
    var duration: TimeInterval? {
        if case .on(let duration, _) = self { return duration }
        return nil
    }

    /// The hidden insets; zero when off.
    var edgeInsets: UIEdgeInsets {
        if case .on(_, let insets) = self { return insets }
        return .zero
    }
}

/// How the paper lies on the screen while an event floats or is selected (§2.1, R4-10): the zoom, where the paper's
/// origin is in the screen's coordinates (the canvas container's; the same space as every gesture's `screen` point),
/// and the original box there. Sent again with every scroll and zoom (the lasso's `viewRect` has the same shape).
struct EventOverlayGeometry: Equatable, Sendable {
    var zoom: CGFloat
    var paperOrigin: CGPoint
    /// The original box's rectangle on the screen; nil when there is none (an empty slot).
    var originalRect: CGRect?

    /// A paper point (lu) on the screen.
    func screenPoint(paper point: CGPoint) -> CGPoint {
        CGPoint(x: paperOrigin.x + point.x * zoom, y: paperOrigin.y + point.y * zoom)
    }

    /// A screen point on the paper (lu); the point itself when the zoom is not a positive number.
    func paperPoint(screen point: CGPoint) -> CGPoint {
        guard zoom.isFinite, zoom > 0 else { return point }
        return CGPoint(x: (point.x - paperOrigin.x) / zoom, y: (point.y - paperOrigin.y) / zoom)
    }

    /// A paper rectangle (lu) on the screen.
    func screenRect(paper rect: CGRect) -> CGRect {
        CGRect(origin: screenPoint(paper: rect.origin), size: CGSize(width: rect.width * zoom, height: rect.height * zoom))
    }
}

extension EventOverlayGeometry {
    /// The geometry of the canvas (R4-10): its frame's origin `canvasOrigin` in the screen's coordinates (the container's),
    /// scrolled to `offset`, at `zoom` — the paper's origin is `canvasOrigin − offset` — and the original box `original`
    /// (paper lu; nil: none) on the screen.
    init(canvasOrigin: CGPoint, offset: CGPoint, zoom: CGFloat, original: CGRect?) {
        self.init(zoom: zoom, paperOrigin: CGPoint(x: canvasOrigin.x - offset.x, y: canvasOrigin.y - offset.y), originalRect: nil)
        originalRect = original.map { screenRect(paper: $0) }
    }
}

/// What the canvas tells the screen (§2.1). The canvas knows no EventKit: ids, paper rectangles and the finger only.
/// `paper` points are in lu (on the joined path the window's lu), `screen` points in the canvas container's coordinates
/// (they stay put while the paper scrolls under a still finger).
///
/// The promise (`EventPressTracker` keeps it): every `.pressBegan`, `.selectedDrag(phase: .began, …)` and
/// `.handle(_, phase: .began, …)` is followed by exactly one end — `.ended` for the press, `phase: .ended` for the
/// other two — or one `.cancelled(_)`, whichever began it. A cancel is always `.cancelled(_)` (it carries the reason);
/// `Phase.cancelled` keeps the contract's shape and the tracker never sends it.
enum EventGesture: Equatable, Sendable {
    /// The long press was recognised over `EventHit` (nil: an empty slot), at `zoom`.
    case pressBegan(EventHit?, paper: CGPoint, screen: CGPoint, zoom: CGFloat)
    /// The pressing finger moved, or the auto scroll moved the paper under it (one frame).
    case moved(paper: CGPoint, screen: CGPoint)
    /// The pressing finger lifted. `moved`: the 10 pt slop latch (`EventPressTracker.pastSlop`) — false is "pressed and
    /// let go in place" (the menu, §3.5; 「ここに予定を作る」, §3.6).
    case ended(paper: CGPoint, screen: CGPoint, moved: Bool)
    /// After a press on an empty slot let go in place, the finger's stroke landed in the ledger: its id (empty when a
    /// Pencil touched meanwhile). Once at most; it may never come (§3.6).
    case pressStrokes([String])
    /// A selected event's handle (§3.5). The `.began` is at the touch-down point.
    case handle(EventDrag.Edge, phase: Phase, paper: CGPoint, screen: CGPoint)
    /// A selected event moved without a long press (§3.2). The `.began` is at the touch-down point.
    case selectedDrag(phase: Phase, paper: CGPoint, screen: CGPoint)
    /// The press, the handle or the drag ended without a write.
    case cancelled(Cancel)
    /// The paper moved under a floating or selected event (every scroll and zoom).
    case overlay(EventOverlayGeometry)
    /// After `holdForEvent` went back to false, the canvas applied the paper it was holding (on the next turn).
    case paperApplied
    /// A touch was refused as a palm (no haptic; the trace only).
    case palmRefused

    enum Phase: Equatable, Sendable { case began, changed, ended, cancelled }

    enum Cancel: Equatable, Sendable {
        /// A second finger touched the paper.
        case secondFinger
        /// An Apple Pencil touched the paper.
        case pencil
        /// The touch grew to a palm's size.
        case palm
        /// The canvas scrolled away (the scroll took the touch).
        case scroll
        /// UIKit cancelled the touch (the app went to the background, a notification, the Control Center, the bottom
        /// edge's system gesture).
        case inactive
        /// A sheet came up.
        case sheet
        /// The tool changed.
        case tool
        /// The canvas left the window (`detach()`, R4-14).
        case window
    }

    /// Does this gesture begin a press, a handle or a drag?
    var begins: Bool {
        switch self {
        case .pressBegan: return true
        case .handle(_, let phase, _, _), .selectedDrag(let phase, _, _): return phase == .began
        default: return false
        }
    }

    /// Does this gesture end one (an end or a cancel)?
    var ends: Bool {
        switch self {
        case .ended, .cancelled: return true
        case .handle(_, let phase, _, _), .selectedDrag(let phase, _, _): return phase == .ended || phase == .cancelled
        default: return false
        }
    }
}

// MARK: - The pressing finger's state

/// The pressing finger's state (§2.1, §3.3, §5.5), pure: the canvas feeds it what its two recognisers, its touch observer
/// and its ledger tell, and sends what it answers. It keeps:
/// - when and where the finger came down (`touchDown`), and whether an Apple Pencil touched the paper since
///   (`pencilTouched`: the press may then not begin, §3.3's second asking);
/// - the gesture running (`phase`), so that one began gets exactly one ended or cancelled: a recogniser's `.cancelled`
///   (UIKit's) is a cancel, never an end; an end or a cancel with nothing running sends nothing; and a cancel the canvas
///   sends first (a Pencil, a sheet) makes the recogniser's own `.cancelled` that follows send nothing;
/// - the 10 pt slop latch (`pastSlop`, docs/R1_5.md D1a): false at the began, true from the first sample — a finger move
///   or an auto scroll frame — at least `EventDrag.touchSlop` screen pt from the anchor (`EventDrag.isPastSlop`), and
///   true until the end. The anchor is the press's began point (where the event is lifted) and, for a selected box or
///   a handle, the touch-down point. The screen keeps the same latch from the same points.
/// - after a press on an empty slot let go in place, what `strokesLanded` needs to find the finger's stroke (§3.6).
struct EventPressTracker: Equatable, Sendable {
    /// Which recogniser's gesture.
    enum Source: Equatable, Sendable {
        /// `EventPressRecognizer`.
        case press
        /// `EventSelectionPanRecognizer` on the selected box.
        case selectedDrag
        /// `EventSelectionPanRecognizer` on a handle.
        case handle(EventDrag.Edge)

        init(_ part: EventPress.SelectionPart) {
            switch part {
            case .box: self = .selectedDrag
            case .handle(let edge): self = .handle(edge)
            }
        }
    }

    enum Phase: Equatable, Sendable {
        /// No finger of ours.
        case idle
        /// A finger came down and was admitted; nothing began yet.
        case touching
        /// A gesture began; one end or one cancel will follow.
        case active(Source)
    }

    /// What finds the finger's stroke after a press on an empty slot let go in place (`strokesLanded`).
    struct PendingStrokes: Equatable, Sendable {
        var touchDownAt: Date
        var touchDownPoint: CGPoint
        var zoom: CGFloat
        var pencilTouched: Bool
    }

    private(set) var phase: Phase = .idle
    /// When the finger came down (the canvas's clock; compared with `PKStroke.path.creationDate`).
    private(set) var touchDownAt: Date?
    /// Where it came down (paper).
    private(set) var touchDownPoint: CGPoint?
    /// … and on the screen.
    private(set) var touchDownScreen: CGPoint?
    /// An Apple Pencil touched the paper since the touch-down.
    private(set) var pencilTouched = false
    /// The press's event (nil: an empty slot, or not a press).
    private(set) var hit: EventHit?
    /// The slop latch's anchor (paper).
    private(set) var anchor: CGPoint?
    /// The zoom at the began (a pinch cannot run during a gesture).
    private(set) var zoom: CGFloat = 1
    /// The 10 pt slop latch.
    private(set) var pastSlop = false
    /// The last sample (paper and screen).
    private(set) var lastPaper: CGPoint?
    private(set) var lastScreen: CGPoint?
    private(set) var pendingStrokes: PendingStrokes?

    init() {}

    var isActive: Bool {
        if case .active = phase { return true }
        return false
    }

    /// The running gesture's source; nil when none runs.
    var source: Source? {
        if case .active(let source) = phase { return source }
        return nil
    }

    /// The second asking, when a recogniser is about to begin (`gestureRecognizerShouldBegin`, §3.3, R4-7): the palm rule
    /// asked again (`admitted`: the recogniser's `admitsNow`), no Pencil since the touch-down, nothing running.
    func mayBegin(admitted: Bool) -> Bool {
        admitted && !pencilTouched && !isActive
    }

    /// May the auto scroll run (§3.4)? While the screen holds the event (`holding`: the canvas's `holdForEvent` — a
    /// floating event, a handle or a drag; never a finger writing on an empty slot), a gesture runs and the slop latch
    /// is true.
    func mayAutoScroll(holding: Bool) -> Bool {
        holding && isActive && pastSlop
    }

    /// A finger came down and a recogniser admitted it (`onTouchDown`): a new sequence (the Pencil mark, the latch and
    /// a waiting stroke forgotten). Nothing while a gesture runs; the same touch-down told twice (both recognisers
    /// admit it) changes nothing.
    mutating func touchDown(at time: Date, paper: CGPoint, screen: CGPoint) {
        guard !isActive else { return }
        if phase == .touching, touchDownAt == time, touchDownPoint == paper { return }
        phase = .touching
        touchDownAt = time
        touchDownPoint = paper
        touchDownScreen = screen
        pencilTouched = false
        hit = nil
        anchor = nil
        pastSlop = false
        lastPaper = nil
        lastScreen = nil
        pendingStrokes = nil
    }

    /// An Apple Pencil touched the paper (the touch observer's `.down(.pencil)`, R4-8): a running gesture is cancelled
    /// (`.cancelled(.pencil)`); a finger that has not begun is marked (`pencilTouched`), so it never begins.
    mutating func pencilDown() -> EventGesture? {
        switch phase {
        case .active: return cancel(.pencil)
        case .touching:
            pencilTouched = true
            return nil
        case .idle: return nil
        }
    }

    /// One action call of a recogniser of `source` in `state`, as gestures to send in order (§2.1):
    /// - `.began` → `begin` (for a selected box or a handle, the began at the touch-down point and then the move to
    ///   this sample when it differs);
    /// - `.changed` → `move`; `.ended` → `end`; `.cancelled` → `cancel(reason ?? .inactive)` (`reason`: the recogniser's
    ///   `cancelReason`; UIKit's own cancel has none) — only when `source`'s gesture is the one running;
    /// - `.possible`, `.failed` → nothing.
    mutating func step(_ state: UIGestureRecognizer.State, _ source: Source, paper: CGPoint, screen: CGPoint, zoom: CGFloat,
                       hit: EventHit? = nil, reason: EventGesture.Cancel? = nil) -> [EventGesture] {
        switch state {
        case .began:
            guard source != .press, let downPaper = touchDownPoint, let downScreen = touchDownScreen,
                  phase == .touching, downPaper != paper else {
                return begin(source, hit: hit, paper: paper, screen: screen, zoom: zoom).map { [$0] } ?? []
            }
            guard let began = begin(source, hit: nil, paper: downPaper, screen: downScreen, zoom: zoom) else { return [] }
            return [began] + (move(paper: paper, screen: screen).map { [$0] } ?? [])
        case .changed:
            guard phase == .active(source) else { return [] }
            return move(paper: paper, screen: screen).map { [$0] } ?? []
        case .ended:
            guard phase == .active(source) else { return [] }
            return end(paper: paper, screen: screen).map { [$0] } ?? []
        case .cancelled:
            guard phase == .active(source) else { return [] }
            return cancel(reason ?? .inactive).map { [$0] } ?? []
        default:
            return []
        }
    }

    /// A gesture of `source` begins at `paper` / `screen` (the press over `hit`; nil an empty slot). Nothing (nil) while
    /// one runs, after a Pencil touched since the touch-down, or at a zoom that is not a positive number. The latch's
    /// anchor is `paper` for the press and the touch-down point for a selected box or a handle.
    mutating func begin(_ source: Source, hit: EventHit?, paper: CGPoint, screen: CGPoint, zoom: CGFloat) -> EventGesture? {
        guard !isActive, !pencilTouched, zoom.isFinite, zoom > 0 else { return nil }
        phase = .active(source)
        self.hit = source == .press ? hit : nil
        self.zoom = zoom
        anchor = source == .press ? paper : (touchDownPoint ?? paper)
        pastSlop = false
        pendingStrokes = nil
        noteSample(paper: paper, screen: screen)
        switch source {
        case .press: return .pressBegan(self.hit, paper: paper, screen: screen, zoom: zoom)
        case .selectedDrag: return .selectedDrag(phase: .began, paper: paper, screen: screen)
        case .handle(let edge): return .handle(edge, phase: .began, paper: paper, screen: screen)
        }
    }

    /// The finger moved, or an auto scroll frame moved the paper under it (R4-12): the move of the running gesture
    /// (`.moved` for the press), the latch updated first. Nothing when none runs.
    mutating func move(paper: CGPoint, screen: CGPoint) -> EventGesture? {
        guard let source else { return nil }
        noteSample(paper: paper, screen: screen)
        switch source {
        case .press: return .moved(paper: paper, screen: screen)
        case .selectedDrag: return .selectedDrag(phase: .changed, paper: paper, screen: screen)
        case .handle(let edge): return .handle(edge, phase: .changed, paper: paper, screen: screen)
        }
    }

    /// The finger lifted (the recogniser's `.ended`): the end of the running gesture, the latch updated first — the
    /// press's `moved` is the latch. A press on an empty slot let go in place leaves `pendingStrokes` for its stroke.
    /// Nothing when none runs.
    mutating func end(paper: CGPoint, screen: CGPoint) -> EventGesture? {
        guard let source else { return nil }
        noteSample(paper: paper, screen: screen)
        let gesture: EventGesture
        switch source {
        case .press:
            gesture = .ended(paper: paper, screen: screen, moved: pastSlop)
            if hit == nil, !pastSlop, let at = touchDownAt {
                pendingStrokes = PendingStrokes(touchDownAt: at, touchDownPoint: touchDownPoint ?? anchor ?? paper, zoom: zoom,
                                                pencilTouched: pencilTouched)
            }
        case .selectedDrag: gesture = .selectedDrag(phase: .ended, paper: paper, screen: screen)
        case .handle(let edge): gesture = .handle(edge, phase: .ended, paper: paper, screen: screen)
        }
        finish()
        return gesture
    }

    /// The running gesture is cancelled for `reason` (`.cancelled(reason)`; nothing is written). Nothing (nil) and no
    /// change when none runs: a finger that has not begun keeps its touch-down and its Pencil mark (the recogniser the
    /// canvas cancels fails, and the next touch-down starts afresh).
    mutating func cancel(_ reason: EventGesture.Cancel) -> EventGesture? {
        guard isActive else { return nil }
        finish()
        return .cancelled(reason)
    }

    /// The canvas leaves the window (`detach()`, R4-14): `.cancelled(.window)` when a gesture runs; everything forgotten.
    mutating func detach() -> EventGesture? {
        let gesture: EventGesture? = isActive ? .cancelled(.window) : nil
        self = EventPressTracker()
        return gesture
    }

    /// The canvas just added these strokes to the ledger (after the screening, on both paths, R4-9): once a press on an
    /// empty slot was let go in place, `.pressStrokes` with the finger's stroke (`EventPress.pressStrokeIds`), once —
    /// empty at once when a Pencil touched during the press. Nothing while no such press waits, or while none of
    /// `candidates` is its stroke (it may come with a later batch). With `--screenshot-probe` (the UI tests) what it read goes to
    /// the app's output (`EventPress.pressStrokeNote`, §14.34).
    mutating func strokesLanded(_ candidates: [PressStrokeCandidate]) -> EventGesture? {
        guard let pending = pendingStrokes else { return nil }
        if pending.pencilTouched {
            pendingStrokes = nil
            return .pressStrokes([])
        }
        let ids = EventPress.pressStrokeIds(candidates, touchDownAt: pending.touchDownAt, touchDownPoint: pending.touchDownPoint,
                                            zoom: pending.zoom, pencilTouched: false)
        if ScreenshotMode.current?.probe == true {
            NSLog("%@", EventPress.pressStrokeNote(candidates, touchDownAt: pending.touchDownAt, touchDownPoint: pending.touchDownPoint,
                                                   zoom: pending.zoom, taken: ids))
        }
        guard !ids.isEmpty else { return nil }
        pendingStrokes = nil
        return .pressStrokes(ids)
    }

    private mutating func noteSample(paper: CGPoint, screen: CGPoint) {
        lastPaper = paper
        lastScreen = screen
        if !pastSlop, let anchor, EventDrag.isPastSlop(from: anchor, to: paper, zoom: zoom) {
            pastSlop = true
        }
    }

    /// Back to idle; `pendingStrokes` stays for `strokesLanded`.
    private mutating func finish() {
        let pending = pendingStrokes
        self = EventPressTracker()
        pendingStrokes = pending
    }
}

// MARK: - The recognisers

/// The finger's long press on the paper (§3.2, §3.3, R4-3): one finger (`.direct` only: a Pencil, a trackpad and a mouse
/// never reach it), `allowableMovement` 10 pt, `minimumPressDuration` 0.5 s or 0.7 s (`use(duration:)`). It lets every
/// touch through (`cancelsTouchesInView` off), so the only thing it does to PencilKit's stroke is the canvas's switch of
/// §3.7 (a). The canvas adds it to `canvas` (as `tapRecognizer`) and is its delegate (R4-7).
///
/// The palm (§3.3): when a touch comes down, `admits(_:otherTouches:)` asks `EventPress.pressAllowed` with the canvas's
/// Pencil state (`pencil`, `clock`); a refused touch fails the recogniser at once (`onRefused`: the canvas's
/// `.palmRefused`). A second touch before the press fails it too; one after it cancels it (`cancelReason`
/// `.secondFinger`). A touch that grows larger than `EventPress.palmRadius` fails it before the press and cancels it
/// after (`.palm`). The second asking, when the press is recognised, is the canvas's `gestureRecognizerShouldBegin`
/// with `admitsNow(otherTouches:)` and `EventPressTracker.mayBegin`.
///
/// The sizes that decide go to `InkTrace` alone (`EventPress.sizeMark`, §14.32): `EPd` a touch refused as palm-sized when
/// it comes down, `EPb` the second asking (with the refusal's letter, none when it admits), `EPg` a touch that grew past
/// `EventPress.palmRadius` while it moved and is refused or cancelled for it (nothing when UIKit has already ended the
/// recogniser in the same call). A touch refused for a Pencil or another touch when it comes down writes nothing, so a palm
/// that rests while the Pencil writes does not fill the record; a finger kept until the press and refused then for a Pencil
/// or another touch writes one `EPb` with that letter (`p`, `h`, `o`).
///
/// 1.8 (docs/R1_8_CONTRACT.md 0r-132): over a photo, a PDF or a label (`eventAt` of the canvas, its delegate) a finger refused for
/// `EventPress.palmHold` alone is taken and waits it out: this sequence's press comes later (`EventPress.itemHold`; UIKit reads
/// `minimumPressDuration` in its own `touchesBegan`, so it is set before that), `reset()` gives the press's own time back, and the
/// record gets `EPw` with the size and the letter `h`. Everything asked while the finger waits stays: the second asking, a Pencil
/// that touches meanwhile, a second finger, a palm's size, 10 pt; and the second asking wants an item under the finger still.
///
/// `cancelReason` tells the action's `.cancelled` why: `.secondFinger`, `.palm`, or what `cancel(_:)` was given; nil
/// is UIKit's own cancel (`.inactive`). It is kept until the next sequence's first touch, so the action reads it
/// whenever UIKit resets the recogniser.
///
/// PencilKit's own long presses and taps inside the canvas wait for this one to fail (`shouldBeRequiredToFail(by:)`,
/// `EventPress.waitsForPress`, §14.33), so its edit menu 「すべてを選択」「空白を挿入」 does not open over a press.
final class EventPressRecognizer: UILongPressGestureRecognizer {
    /// The canvas's Pencil state (`pencilsDown`, `lastPencilUpAt`).
    var pencil: () -> EventPress.PencilState = { EventPress.PencilState() }
    /// The canvas's clock (`InkCanvasView.clock`).
    var clock: () -> Date = Date.init
    /// A touch was admitted: the start of a sequence (`EventPressTracker.touchDown`).
    var onTouchDown: (UITouch) -> Void = { _ in }
    /// A touch was refused by the palm rule.
    var onRefused: (EventPress.Refusal) -> Void = { _ in }
    /// The finger of this sequence.
    private(set) weak var pressTouch: UITouch?
    /// Why the gesture was cancelled (above).
    private(set) var cancelReason: EventGesture.Cancel?
    /// A duration given while a touch was down, used from the next sequence (§3.15: a press keeps its own).
    private var waitingDuration: TimeInterval?
    /// The press's own duration while a finger waits longer over an item (0r-132); nil: `minimumPressDuration` is it.
    private var ownDuration: TimeInterval?

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        numberOfTouchesRequired = 1
        numberOfTapsRequired = 0
        allowableMovement = EventPress.allowableMovement
        minimumPressDuration = EventPress.duration
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    /// Sets the press's duration (`EventPressMode.duration`); while a finger is down, from the next sequence.
    func use(duration: TimeInterval) {
        guard duration.isFinite, duration > 0 else { return }
        if pressTouch == nil, state == .possible {
            minimumPressDuration = duration
            waitingDuration = nil
        } else {
            waitingDuration = duration
        }
    }

    /// The palm rule's answer for `touch` now (`EventPress.refusal`).
    func refusal(_ touch: UITouch, otherTouches: Int) -> EventPress.Refusal? {
        let state = pencil()
        return EventPress.refusal(touchRadius: touch.majorRadius, pencilsDown: state.pencilsDown, otherTouches: otherTouches,
                                  lastPencilUp: state.lastPencilUp, now: clock())
    }

    /// May `touch` become a press (§5.5: what `touchesBegan` asks)?
    func admits(_ touch: UITouch, otherTouches: Int) -> Bool {
        refusal(touch, otherTouches: otherTouches) == nil
    }

    /// The second asking (R4-7): the palm rule for this sequence's finger as it is now (its size now; 0 when there is
    /// none) and `otherTouches` (the canvas's count at that moment).
    func refusalNow(otherTouches: Int) -> EventPress.Refusal? {
        let state = pencil()
        return EventPress.refusal(touchRadius: pressTouch?.majorRadius ?? 0, pencilsDown: state.pencilsDown, otherTouches: otherTouches,
                                  lastPencilUp: state.lastPencilUp, now: clock())
    }

    /// The second asking's answer; the size it read goes to the record (`EPb`, with the refusal's letter). A finger that waited over an
    /// item (0r-132) takes an item or nothing: within its 10 pt it may have slid onto an event or an empty slot, where it had been refused.
    func admitsNow(otherTouches: Int) -> Bool {
        var reason = refusalNow(otherTouches: otherTouches)
        if reason == nil, ownDuration != nil, pressTouch.map(isOverItem) != true { reason = .pencilRecent }
        if let touch = pressTouch { InkTrace.note(EventPress.sizeMark("EPb", touch.majorRadius, reason)) }
        return reason == nil
    }

    /// Ends the gesture for `reason` (a Pencil, a second finger the observer saw, a sheet, a tool): the canvas tells the
    /// tracker first (it sends `.cancelled(reason)`), then this switches the recogniser off and on; its `.cancelled`
    /// then finds the tracker idle and sends nothing. A finger that has not begun fails.
    func cancel(_ reason: EventGesture.Cancel) {
        guard isEnabled, pressTouch != nil || state == .began || state == .changed else { return }
        cancelReason = reason
        isEnabled = false
        isEnabled = true
    }

    /// §14.33: PencilKit's own long presses and taps inside the canvas wait for this press to fail (`EventPress.waitsForPress`).
    /// UIKit asks it for the recognisers that take the same touch, only while this one is on (`syncRecognizers`). The canvas's
    /// delegate answers for the selected event's drag and the scroll as before (`Ink/InkCanvasView.swift`, not changed).
    override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        EventPress.waitsForPress(otherGestureRecognizer, press: self) || super.shouldBeRequiredToFail(by: otherGestureRecognizer)
    }

    /// 0r-132: the time this finger waits over an item (`EventPress.itemHold`); nil: the palm rule as it is.
    private func itemHold(_ touches: Set<UITouch>, with event: UIEvent) -> TimeInterval? {
        guard state == .possible, pressTouch == nil, touches.count == 1, let touch = touches.first else { return nil }
        let pen = pencil(), others = EventPress.otherTouches(excluding: touch, in: touches.union(event.allTouches ?? []))
        guard let hold = EventPress.itemHold(duration: minimumPressDuration, touchRadius: touch.majorRadius, pencilsDown: pen.pencilsDown,
                                             otherTouches: others, lastPencilUp: pen.lastPencilUp, now: clock()) else { return nil }
        return isOverItem(touch) ? hold : nil
    }

    /// Does a photo, a PDF or a label lie under `touch` now, with no event over it (the canvas's `eventAt`, as the press asks it)?
    private func isOverItem(_ touch: UITouch) -> Bool {
        guard let paper = view as? UIScrollView, let canvas = (delegate as? InkCanvasView.Coordinator)?.parent else { return false }
        let at = touch.location(in: paper), zoom = max(paper.zoomScale, 0.0001)
        return canvas.eventAt(CGPoint(x: at.x / zoom, y: at.y / zoom), zoom)?.kind == .item
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        let hold = itemHold(touches, with: event)
        if let hold {
            ownDuration = minimumPressDuration
            minimumPressDuration = hold
        }
        super.touchesBegan(touches, with: event)
        switch state {
        case .possible:
            guard pressTouch == nil, touches.count == 1, let touch = touches.first else { return refuse(.otherTouches) }
            cancelReason = nil
            let all = touches.union(event.allTouches ?? [])
            if hold != nil {
                InkTrace.note(EventPress.sizeMark("EPw", touch.majorRadius, .pencilRecent))
            } else if let reason = refusal(touch, otherTouches: EventPress.otherTouches(excluding: touch, in: all)) {
                if reason == .palmSized { InkTrace.note(EventPress.sizeMark("EPd", touch.majorRadius, reason)) }
                return refuse(reason)
            }
            pressTouch = touch
            onTouchDown(touch)
        case .began, .changed:
            cancelReason = .secondFinger
            state = .cancelled
        default:
            break
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        guard let touch = pressTouch, touches.contains(touch), EventPress.isPalmSized(touch.majorRadius) else { return }
        switch state {
        case .possible:
            InkTrace.note(EventPress.sizeMark("EPg", touch.majorRadius, .palmSized))
            refuse(.palmSized)
        case .began, .changed:
            InkTrace.note(EventPress.sizeMark("EPg", touch.majorRadius, .palmSized))
            cancelReason = .palm
            state = .cancelled
        default:
            break
        }
    }

    override func reset() {
        super.reset()
        pressTouch = nil
        if let duration = waitingDuration ?? ownDuration { minimumPressDuration = duration }
        waitingDuration = nil
        ownDuration = nil
    }

    private func refuse(_ reason: EventPress.Refusal) {
        state = .failed
        onRefused(reason)
    }
}

/// 1.8 (docs/R1_8_CONTRACT.md §3.2, 0r-91): did the two touches of a double tap write, where a finger writes? They did when either went
/// `movement` from where it came down, or when the first came down right after a line (`PencilRecencyBook.isRightAfterALine`: the two
/// dots of 「が」). Told by the touches alone: PencilKit may hand the strokes over before the second lift or after it. Pure.
struct WrittenPair: Equatable {
    /// From how far (pt on the screen) a touch of a pair is a stroke. A finger held still goes 0 to 4 pt, the shorter stroke of a small
    /// 「い」 6 to 8 pt. Less than the single tap's `PencilRecencyBook.tapSlop`: such a pair opens nothing at all, never a card in the
    /// page's place, and a stroke lost with the page weighs more than a double tap made again.
    static let movement: CGFloat = 6
    /// 1.9: from how far apart (pt on the screen) two touches that went nowhere are the two dots of 「：」, where a double tap goes nowhere
    /// (`StrokePairTapRecognizer.onlyWaits`). Nearer they are a finger that taps again.
    static let apart: CGFloat = 8

    private(set) var wrote = false
    /// 1.9: the second touch came down in the first one's place, less than `apart` from it.
    private(set) var isInOnePlace = false
    /// Where the first touch came down; nil: no finger writes here.
    private var first: CGPoint?
    /// Where the touch that is down came down; nil: no finger writes here.
    private var from: CGPoint?
    /// The next touch is the first of a pair. (The answer stays until then, whenever UIKit resets the recogniser.)
    private var isOver = true

    /// A touch of the pair came down at `point` (in the window); nil: no finger writes here, the pair is a double tap as UIKit says.
    mutating func began(at point: CGPoint?, followsALine: Bool) {
        if isOver {
            wrote = point != nil && followsALine
            first = point
            isInOnePlace = false
        } else {
            isInOnePlace = first.flatMap { first in point.map { hypot($0.x - first.x, $0.y - first.y) < Self.apart } } ?? false
        }
        isOver = false
        from = point
    }

    /// That touch went to `places`.
    mutating func went(to places: [CGPoint]) {
        guard let from else { return }
        if places.contains(where: { hypot($0.x - from.x, $0.y - from.y) >= Self.movement }) { wrote = true }
    }

    /// 1.9: its first touch goes on with the writing, as it turned out after it came down.
    mutating func goesOn() {
        if first != nil { wrote = true }
    }

    /// The pair is told, or it was none.
    mutating func over() {
        isOver = true
        from = nil
    }
}

/// 1.8 (docs/R1_8_CONTRACT.md §3.2, 0r-91): a finger's tap on the paper or on the week's all-day row. With a pen or a marker under
/// 「指でも書く」 two short strokes in a row were a double tap (「い」, 「が」): the day's page came, the second stroke went and the next ones
/// landed there. Now a double tap whose touches wrote (`WrittenPair`) is taken by UIKit as before, but told to nobody: nothing opens and
/// both strokes stay. It must not fail: the single tap of the first stroke waits for that, and would open a card or a sheet in the
/// page's place, before PencilKit hands its ink over.
class StrokePairTapRecognizer: UITapGestureRecognizer {
    /// The two touches of a double tap.
    private(set) var pair = WrittenPair()
    /// Whom a tap is told (UIKit tells this recogniser).
    private weak var listener: NSObject?
    private let told: Selector?

    override init(target: Any?, action: Selector?) {
        listener = target as? NSObject
        told = action
        super.init(target: nil, action: nil)
        addTarget(self, action: #selector(recognised))
    }

    /// Does a finger write here now?
    var fingerWrites: Bool { false }

    /// 1.9 (§3.2): a double tap goes nowhere here (the day's page, a bar of the all-day row): this recogniser is here for its wait alone, so
    /// that the tap of a short first stroke is told after the time of the next one, as on the week. A finger that taps again in the same
    /// place taps: this fails, and the single tap is told at once. Two strokes, and two dots apart, are told to nobody.
    var onlyWaits: Bool { false }

    /// UIKit's tap. Internal: the tests stand in for UIKit with it.
    @objc func recognised() {
        // 1.9: of a touch UIKit tells the window's watch and this recogniser in any order: the first one is asked about again.
        if numberOfTapsRequired > 1, PencilRecency.on(view?.window)?.book.firstOfThePairWrote ?? false { pair.goesOn() }
        guard !pair.wrote, !(onlyWaits && numberOfTapsRequired > 1), let told else { return }
        listener?.perform(told, with: self)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        if let touch = touches.first {
            let writes = numberOfTapsRequired > 1 && fingerWrites
            pair.began(at: writes ? touch.location(in: nil) : nil, followsALine: PencilRecency.on(view?.window)?.book.isRightAfterALine(at: touch.timestamp) ?? false)
        }
        super.touchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { pair.went(to: Self.places(of: touch, with: event)) }
        super.touchesMoved(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches { pair.went(to: Self.places(of: touch, with: event)) }
        if onlyWaits, numberOfTapsRequired > 1, pair.isInOnePlace, !pair.wrote {
            state = .failed
            return
        }
        super.touchesEnded(touches, with: event)
    }

    override func reset() {
        super.reset()
        pair.over()
    }

    /// The places of `touch` since the last event (in the window).
    static func places(of touch: UITouch, with event: UIEvent) -> [CGPoint] {
        (event.coalescedTouches(for: touch) ?? [touch]).map { $0.location(in: nil) }
    }
}

/// 1.7 (docs/R1_7_CONTRACT.md 0q-153): the finger's taps on the paper, the canvas's single and double tap. UIKit takes a finger
/// that moved up to about 45 pt for a tap, so a short stroke of the eraser over a photo opened it and brought the erased line
/// back. A finger that came down with the eraser under 「指でも書く」 and went further than `eraserMovement` from there erases,
/// wherever it ends: the tap fails, nothing opens and the line stays gone. Every other tap is UIKit's own. PencilKit's own taps
/// wait for the single one everywhere on the paper, unless strokes to paste lie on the clipboard (`shouldBeRequiredToFail(by:)`).
final class PaperTapRecognizer: StrokePairTapRecognizer {
    /// How far the eraser's finger may go in a tap (pt on the screen): the side of the pen's dot, and more than a finger held
    /// still for a press may move (`EventPress.allowableMovement`).
    static let eraserMovement = PaperItemDragController.inkDotSide
    /// Where the finger came down (in the window), while it erases.
    private var erasesFrom: CGPoint?

    override var fingerWrites: Bool {
        guard let canvas = (delegate as? InkCanvasView.Coordinator)?.parent else { return false }
        return canvas.allowFinger && !canvas.readOnly && !canvas.tool.isEraser && !canvas.tool.isOverlayTool
    }

    /// 1.9: the canvas's own rule takes every small stroke of the last seconds near a tap for the tap's dot (`dotStrokeIds`), the strokes of a
    /// letter too. The screen takes the tap's own mark instead (`TouchMark`), so the canvas is left nothing to choose from.
    override func recognised() {
        (delegate as? InkCanvasView.Coordinator)?.keepsRecentStrokes()
        super.recognised()
    }

    /// The day's page has no day to go to: the screen turns its double tap on only where a finger writes.
    override var onlyWaits: Bool {
        (delegate as? InkCanvasView.Coordinator)?.parent.layout.kind == .day
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        if numberOfTouches <= touches.count { strokesThere = nil }
        guard let canvas = (delegate as? InkCanvasView.Coordinator)?.parent else { return }
        erasesFrom = canvas.tool.isEraser && canvas.allowFinger && !canvas.readOnly ? touches.first?.location(in: nil) : nil
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        if state == .possible, touches.contains(where: { erased($0, with: event) }) { state = .failed }
    }

    /// Has `touch` gone further than an eraser's tap may, at one of its places since the last event?
    func erased(_ touch: UITouch, with event: UIEvent) -> Bool {
        guard let from = erasesFrom else { return false }
        return Self.places(of: touch, with: event).contains { hypot($0.x - from.x, $0.y - from.y) > Self.eraserMovement }
    }

    /// Does the clipboard hold strokes? (`StrokeClipboard`; a test puts its own here.) Asked once a tap: PencilKit has four taps, and UIKit
    /// asks for each of them.
    var clipboard = StrokeClipboard.shared
    private var strokesThere: Bool?

    override func reset() {
        super.reset()
        strokesThere = nil
    }

    /// A finger's tap belongs to the paper. PencilKit answers the same tap with its own menu 「すべてを選択」「空白を挿入」 half a second
    /// later or more: over what a tap has opened (0q-154), and on the empty paper, where 「すべてを選択」 selects nothing that can be
    /// used and 「空白を挿入」 moves ink the page does not keep. So since 1.9 its tap waits for this one to fail wherever the finger comes
    /// down, as it does for the press (`EventPress.waitsForPress`), and no menu comes by a finger's tap.
    /// One row of that menu does work: 「ペースト」, for strokes copied in another app. While such strokes lie on the clipboard, and the page can be
    /// written on, the tap is 1.8's: PencilKit's tap waits over an event or an item alone, and the menu comes everywhere else. With 「指でも書く」 on
    /// the finger writes and PencilKit's taps are not in play: no menu comes by a finger there, whatever lies on the clipboard.
    /// A click of a mouse or a trackpad brings the menu on any page that can be written on: this recogniser takes fingers only.
    override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if numberOfTapsRequired == 1, otherGestureRecognizer is UITapGestureRecognizer, let paper = view as? UIScrollView,
           let canvas = (delegate as? InkCanvasView.Coordinator)?.parent, EventPress.waitsForPress(otherGestureRecognizer, press: self) {
            guard !canvas.readOnly else { return true }
            let there = strokesThere ?? clipboard.holdsStrokes()
            strokesThere = there
            guard (there && !MUT("M2")) || MUT("M1") else { return true }
            let at = location(in: paper), zoom = max(paper.zoomScale, 0.0001)
            if !canvas.allowFinger, canvas.eventAt(CGPoint(x: at.x / zoom, y: at.y / zoom), zoom) != nil { return true }
        }
        return super.shouldBeRequiredToFail(by: otherGestureRecognizer)
    }
}

extension InkCanvasView.Coordinator {
    /// 1.9: no stroke written until now is a tap's dot to the canvas (`PaperTapRecognizer.recognised`): an entry of no stroke, so late that every
    /// one before it is too old.
    func keepsRecentStrokes() {
        noteRecentAdd("", at: uptime() + Self.recentAddWindow + 0.001)
    }
}

/// The drag of a selected event without a long press (§3.2, §3.3, §3.5, R4-3): one finger (`.direct` only) on the
/// selected box or on one of its handles (`partAt`, from `EventPress.selectionPart`), with the same palm rule as the
/// press; any other touch fails it at once, so the scroll that waits for it goes on without a delay (the canvas answers
/// `shouldBeRequiredToFailBy` for the scroll while it is on). `part` is where the touch came down (the gesture's
/// `EventPressTracker.Source`). The second finger, the palm and `cancelReason` as `EventPressRecognizer`'s, and the sizes
/// that decide as its marks: `ESd`, `ESb`, `ESg` (§14.32; the canvas does not wire this recogniser's `onRefused`, so
/// these are its only marks in the record).
final class EventSelectionPanRecognizer: UIPanGestureRecognizer {
    var pencil: () -> EventPress.PencilState = { EventPress.PencilState() }
    var clock: () -> Date = Date.init
    var onTouchDown: (UITouch) -> Void = { _ in }
    var onRefused: (EventPress.Refusal) -> Void = { _ in }
    /// The part of the selection under a point in the recogniser's view (the canvas: paper × zoom); nil outside it.
    var partAt: (CGPoint) -> EventPress.SelectionPart? = { _ in nil }
    /// The finger of this sequence.
    private(set) weak var dragTouch: UITouch?
    /// Where it came down; kept until the next sequence's first touch.
    private(set) var part: EventPress.SelectionPart?
    private(set) var cancelReason: EventGesture.Cancel?

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        allowedTouchTypes = [NSNumber(value: UITouch.TouchType.direct.rawValue)]
        minimumNumberOfTouches = 1
        maximumNumberOfTouches = 1
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
    }

    /// An admitted finger is down and the drag has not ended: the scroll waits for this recogniser.
    var holdsTouch: Bool {
        dragTouch != nil && (state == .possible || state == .began || state == .changed)
    }

    /// The gesture's source, from `part`.
    var source: EventPressTracker.Source? {
        part.map(EventPressTracker.Source.init)
    }

    func refusal(_ touch: UITouch, otherTouches: Int) -> EventPress.Refusal? {
        let state = pencil()
        return EventPress.refusal(touchRadius: touch.majorRadius, pencilsDown: state.pencilsDown, otherTouches: otherTouches,
                                  lastPencilUp: state.lastPencilUp, now: clock())
    }

    /// May `touch` become a drag as far as the palm is concerned (§5.5: what `touchesBegan` asks, after `partAt`)?
    func admits(_ touch: UITouch, otherTouches: Int) -> Bool {
        refusal(touch, otherTouches: otherTouches) == nil
    }

    func refusalNow(otherTouches: Int) -> EventPress.Refusal? {
        let state = pencil()
        return EventPress.refusal(touchRadius: dragTouch?.majorRadius ?? 0, pencilsDown: state.pencilsDown, otherTouches: otherTouches,
                                  lastPencilUp: state.lastPencilUp, now: clock())
    }

    func admitsNow(otherTouches: Int) -> Bool {
        let reason = refusalNow(otherTouches: otherTouches)
        if let touch = dragTouch { InkTrace.note(EventPress.sizeMark("ESb", touch.majorRadius, reason)) }
        return reason == nil
    }

    /// As `EventPressRecognizer.cancel(_:)`.
    func cancel(_ reason: EventGesture.Cancel) {
        guard isEnabled, dragTouch != nil || state == .began || state == .changed else { return }
        cancelReason = reason
        isEnabled = false
        isEnabled = true
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        switch state {
        case .possible:
            guard dragTouch == nil, touches.count == 1, let touch = touches.first else { return refuse(.otherTouches) }
            cancelReason = nil
            part = nil
            guard let found = partAt(touch.location(in: view)) else {
                state = .failed
                return
            }
            let all = touches.union(event.allTouches ?? [])
            if let reason = refusal(touch, otherTouches: EventPress.otherTouches(excluding: touch, in: all)) {
                if reason == .palmSized { InkTrace.note(EventPress.sizeMark("ESd", touch.majorRadius, reason)) }
                return refuse(reason)
            }
            dragTouch = touch
            part = found
            onTouchDown(touch)
        case .began, .changed:
            cancelReason = .secondFinger
            state = .cancelled
        default:
            break
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        guard let touch = dragTouch, touches.contains(touch), EventPress.isPalmSized(touch.majorRadius) else { return }
        switch state {
        case .possible:
            InkTrace.note(EventPress.sizeMark("ESg", touch.majorRadius, .palmSized))
            refuse(.palmSized)
        case .began, .changed:
            InkTrace.note(EventPress.sizeMark("ESg", touch.majorRadius, .palmSized))
            cancelReason = .palm
            state = .cancelled
        default:
            break
        }
    }

    override func reset() {
        super.reset()
        dragTouch = nil
    }

    private func refuse(_ reason: EventPress.Refusal) {
        state = .failed
        onRefused(reason)
    }
}

// MARK: - The auto scroll (§3.4, R4-12)

/// The auto scroll's step (§3.4): while an event floats, a handle or a drag runs (`EventPressTracker.mayAutoScroll`), a
/// finger near an edge of the visible paper makes the paper flow toward that edge, faster nearer it
/// (`EventDrag.autoScrollSpeed`), and the paper stops at its own edges (and the window's).
enum EventAutoScroll {
    /// The longest frame the step takes (s): after a stall the paper does not jump.
    static let longestFrame: TimeInterval = 1.0 / 20

    /// The content offset's velocity (pt per second, on the screen) for a finger at `finger` in `visible` — both in the
    /// canvas container's coordinates, `visible` its bounds without the hidden insets (`EventPressMode.edgeInsets`).
    /// Per axis, toward the nearer edge: negative (up, left) near the top or the left, positive near the bottom or the
    /// right; 0 farther than `EventDrag.edgeBand` from both. A finger outside `visible` (over a hidden part) is at
    /// the full speed. Zero for a point that is not finite and an empty or infinite `visible`.
    static func velocity(finger: CGPoint, visible: CGRect) -> CGVector {
        let rect = visible.standardized
        guard finger.x.isFinite, finger.y.isFinite, !rect.isNull, !rect.isInfinite, !rect.isEmpty,
              rect.minX.isFinite, rect.minY.isFinite, rect.maxX.isFinite, rect.maxY.isFinite else { return .zero }
        return CGVector(dx: axis(finger.x, low: rect.minX, high: rect.maxX), dy: axis(finger.y, low: rect.minY, high: rect.maxY))
    }

    /// The content offset after `seconds` (at most `longestFrame`) at `velocity`, kept in `range` (the offsets the canvas
    /// allows: the content's edges, the window's), never pulled back across `range` against the motion (an offset
    /// already outside it stays where it is on that side). `offset` itself for a time that is not a positive number.
    /// The paper flows sideways only where `range` is wider than nothing (the week widened, the joined window).
    static func offset(_ offset: CGPoint, velocity: CGVector, seconds: TimeInterval, range: CGRect) -> CGPoint {
        let bounds = range.standardized
        guard seconds.isFinite, seconds > 0, !bounds.isNull, velocity.dx.isFinite, velocity.dy.isFinite else { return offset }
        let dt = CGFloat(min(seconds, longestFrame))
        return CGPoint(x: clamp(offset.x, by: velocity.dx * dt, low: bounds.minX, high: bounds.maxX),
                       y: clamp(offset.y, by: velocity.dy * dt, low: bounds.minY, high: bounds.maxY))
    }

    /// One frame of the canvas (R4-12): where the content offset goes from `current` (where the paper is now) at `velocity`
    /// for `seconds`, kept between `low` and `high` (the canvas's `clampedOffset` of the farthest offsets: the content's
    /// edges, the window's). A frame goes on from `lastAim`, where the frame before aimed, while the paper is still within
    /// 1 pt of it on both axes — slow steps smaller than a pixel add up, whatever UIKit keeps of them — and from `current`
    /// otherwise (the paper moved since, or nothing aimed yet). `aim` is the next frame's `lastAim` in any case; `moves`
    /// is false when it is where the frame went from (the canvas then writes no offset).
    static func frame(from current: CGPoint, lastAim: CGPoint?, velocity: CGVector, seconds: TimeInterval, low: CGPoint,
                      high: CGPoint) -> (aim: CGPoint, moves: Bool) {
        let base = lastAim.flatMap { abs($0.x - current.x) < 1 && abs($0.y - current.y) < 1 ? $0 : nil } ?? current
        let aim = offset(base, velocity: velocity, seconds: seconds,
                         range: CGRect(x: low.x, y: low.y, width: high.x - low.x, height: high.y - low.y))
        return (aim, aim != base)
    }

    /// The paper point (lu) under `screen` (the container's coordinates; a still finger) once the canvas — its frame's
    /// origin at `canvasOrigin` there — is scrolled to `offset` at `zoom`: the move an auto scroll frame sends.
    static func paperPoint(screen: CGPoint, canvasOrigin: CGPoint, offset: CGPoint, zoom: CGFloat) -> CGPoint {
        CGPoint(x: (screen.x - canvasOrigin.x + offset.x) / zoom, y: (screen.y - canvasOrigin.y + offset.y) / zoom)
    }

    private static func axis(_ value: CGFloat, low: CGFloat, high: CGFloat) -> CGFloat {
        let toLow = value - low
        let toHigh = high - value
        if toLow <= toHigh { return -EventDrag.autoScrollSpeed(distanceToEdge: toLow) }
        return EventDrag.autoScrollSpeed(distanceToEdge: toHigh)
    }

    private static func clamp(_ value: CGFloat, by delta: CGFloat, low: CGFloat, high: CGFloat) -> CGFloat {
        if delta > 0 { return max(value, min(value + delta, high)) }
        if delta < 0 { return min(value, max(value + delta, low)) }
        return value
    }
}

/// The auto scroll's clock (R4-12): a `CADisplayLink` on the main run loop that calls `onFrame` with the seconds since
/// the frame before (at most `EventAutoScroll.longestFrame`; the first frame after `start()` only sets the time). The
/// canvas starts it when `EventPressTracker.mayAutoScroll` becomes true and stops it at the end, the cancel, a hold
/// that ends and `detach()`; a clock released while running stops its link on the next frame. Tests call
/// `frame(at:)` with their own times.
@MainActor
final class EventAutoScrollClock {
    /// One frame, with its seconds.
    var onFrame: (TimeInterval) -> Void = { _ in }
    private(set) var isRunning = false
    private var link: CADisplayLink?
    private var lastFrame: CFTimeInterval?

    init() {}

    func start() {
        guard !isRunning else { return }
        isRunning = true
        lastFrame = nil
        let link = CADisplayLink(target: EventAutoScrollTicker(self), selector: #selector(EventAutoScrollTicker.tick(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        isRunning = false
        lastFrame = nil
        link?.invalidate()
        link = nil
    }

    /// A frame at `timestamp` (the display link's `timestamp`, s): `onFrame` with the seconds since the last frame, when
    /// running and later than it.
    func frame(at timestamp: CFTimeInterval) {
        guard isRunning, timestamp.isFinite else { return }
        let previous = lastFrame
        lastFrame = timestamp
        guard let previous, timestamp > previous else { return }
        onFrame(min(timestamp - previous, EventAutoScroll.longestFrame))
    }
}

/// The display link's target: it holds the clock weakly (a display link holds its target), so a clock released while
/// running is not kept alive by its own link.
@MainActor
private final class EventAutoScrollTicker: NSObject {
    weak var clock: EventAutoScrollClock?

    init(_ clock: EventAutoScrollClock) {
        self.clock = clock
        super.init()
    }

    @objc func tick(_ link: CADisplayLink) {
        guard let clock, clock.isRunning else {
            link.invalidate()
            return
        }
        clock.frame(at: link.timestamp)
    }
}

// MARK: - VoiceOver's types (V's; here for the canvas's arguments, 0i-64)

/// One VoiceOver action of an event on the paper (§3.14). The order of an item's actions comes from
/// `EventMoveRules.menu(for:readOnly:)` (`Paper/EventAccessibility.swift`, V); 「削除」 always goes through the
/// confirmation (E-1).
enum EventSpokenAction: String, CaseIterable, Sendable {
    case open, earlier, later, previousDay, nextDay, delete

    /// Does the action move the event (`earlier`, `later`, `previousDay`, `nextDay`)?
    var isMove: Bool {
        step != nil
    }

    /// A move's step: `earlier` and `later` by `EventDrag.snapMinutes` (15) on the same day, `previousDay` and `nextDay`
    /// by one day at the same time; nil for `open` and `delete`.
    var step: (days: Int, minutes: Int)? {
        switch self {
        case .earlier: return (0, -EventDrag.snapMinutes)
        case .later: return (0, EventDrag.snapMinutes)
        case .previousDay: return (-1, 0)
        case .nextDay: return (1, 0)
        case .open, .delete: return nil
        }
    }
}

/// One event's VoiceOver element as the canvas receives it (`InkCanvasView.eventSpoken`; §3.14): the event's id, its box
/// on the paper (the element's frame is it × the zoom, in the canvas), its name (「10:00から11:00、会議」) and its actions.
struct EventSpokenItem: Equatable, Sendable {
    var eventId: String
    var paperRect: CGRect
    var label: String
    var actions: [EventSpokenAction]
}
