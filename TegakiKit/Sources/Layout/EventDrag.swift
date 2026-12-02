import Foundation
import CoreGraphics

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.4–§3.6, §3.12; 0i-4, 0i-5, 0i-9, 0i-50, 0i-54): the pure arithmetic of
/// moving an event with a finger on the week and day time grids. The canvas and the screen own the touches,
/// the floating box and the saving; this only answers "where does it go":
/// - `liftable`: may a timed box be lifted at all (one day, not all-day, longer than 0, at most 24 hours).
/// - `moved` / `resized` / `draft`: the new start and end of a move, of a handle and of the draft box of a
///   long press on an empty slot. A move and a handle round the *difference* to 15 minutes (0i-54), so an
///   event off the 15-minute grid (10:07, an imported 10:35 train) is never rewritten by a finger that only
///   shook, and nil means "nothing moved, write nothing" (E-2). The difference is in paper minutes; the
///   promise in screen points at any zoom is `isPastSlop`'s (below).
/// - `isPastSlop`: the finger's 10 pt slop in screen points, which the screen latches from the lift.
/// - `day(in:atX:)` / `minute(in:atY:)` / `target(in:at:)`: the day and the minute under a paper point, on a
///   page and on the joined window (the page `SpanLayout.eventTarget(at:)` names, kept on the window).
/// - `autoScrollSpeed`: how fast the paper flows while a finger is near an edge.
///
/// Every time is wall-clock on the day (`EventRange.date(_:minute:calendar:)`), so the hour grid stays right
/// on a DST day (a minute inside a DST gap is the gap's end, so a drag never jumps back: `wallClock`); a
/// length is kept in seconds. Nothing here reads EventKit, UIKit or the ink.
public enum EventDrag {
    /// A move and a handle round their difference to this step (minutes; 0i-54). The draft box snaps to it.
    public static let snapMinutes = 15
    /// The shortest event a handle or the draft box leaves (minutes).
    public static let minimumMinutes = 15
    /// The edge band of the auto scroll (pt from the visible paper's edge, 0i-50).
    public static let edgeBand: CGFloat = 44
    /// The auto scroll's speed at the very edge (pt per second). A provisional number: the owner's checklist
    /// (§9) may change it, as the long-press times.
    public static let autoScrollMaxSpeed: CGFloat = 600
    /// The finger's slop (screen pt; `isPastSlop`): the same 10 pt as the long press's `allowableMovement` (§3.2).
    public static let touchSlop: CGFloat = 10

    /// Any difference beyond this many minutes (four days) lands on the same edge of the day, so it is cut
    /// here before it is rounded (keeps the `Int` conversion of a huge number from trapping).
    private static let deltaCap = 4 * EventGeometry.dayMinutes

    // MARK: May it be lifted (§3.4, §3.9)

    /// What the time grid's finger may do with an event.
    public enum Liftable: Equatable, Sendable {
        /// It may be lifted and moved.
        case yes
        /// An all-day event (not on the time grid; the band, the month and the year show a menu only).
        case allDay
        /// It runs over two days (its start's day is not the day of `end − 1 s`), or is longer than 24 hours.
        case multiDay
        /// `end ≤ start`: a zero-length event (imported or made by another app) or an inverted one.
        case zeroLength
    }

    /// May the time grid lift the event (§3.4): not all-day, `end > start` (else `.zeroLength`), the day of
    /// the start is the day of `max(start, end − 1 s)` (so 23:00–24:00 is one day) and the length is at most
    /// 24 hours (else `.multiDay`). The four answers never overlap: a zero-length or inverted event is
    /// `.zeroLength` even at midnight (its `end − 1 s` falls on the day before), so the refusal order of
    /// `EventMoveRules.canDrag` (`.allDay` → `.multiDay` → `.zeroLength`, §3.9) is never decided here.
    /// 0:00–24:00 of a 24-hour day is `.yes`; 10:00 to 10:00 of the next day is `.multiDay`; 0:00–24:00 of a
    /// 25-hour day (DST ends) is `.multiDay` (25 hours).
    public static func liftable(start: Date, end: Date, allDay: Bool, calendar: Calendar) -> Liftable {
        if allDay { return .allDay }
        // MUTATION MK6: liftable says a zero-length event is .yes (was: guard end > start else { return .zeroLength })
        guard end >= start else { return .zeroLength }
        if end.timeIntervalSince(start) > 24 * 3600 { return .multiDay }
        // MUTATION MK3: liftable says 23:00-24:00 runs over two days (was: let last = max(start, end.addingTimeInterval(-1)))
        let last = max(start, end)
        guard DayKey(start, calendar: calendar) == DayKey(last, calendar: calendar) else { return .multiDay }
        return .yes
    }

    // MARK: Snapping (0i-54)

    /// `deltaMinutes` rounded to the nearest multiple of 15, halves away from zero (+7.5 → +15, −7.5 → −15,
    /// ±7.4 → 0), with `EventGeometry.roundMinutes`'s tolerance for floating-point noise. 0 when not finite.
    /// The screen may compare it between two finger moves to know when the box crossed a step (the
    /// selection haptic, §3.13).
    public static func snappedDelta(_ deltaMinutes: Double) -> Int {
        guard deltaMinutes.isFinite else { return 0 }
        let magnitude = min(abs(deltaMinutes), Double(deltaCap))
        let rounded = EventGeometry.roundMinutes(magnitude, step: snapMinutes, .nearest)
        return deltaMinutes < 0 ? -rounded : rounded
    }

    // MARK: The finger's slop (§3.2, §3.4, §3.5, 0i-54)

    /// Is `finger` at least `touchSlop` (10) screen points from `press`? Both are paper points, so the distance
    /// is the paper distance (Euclidean) × `zoom`. false when a point or the zoom is not finite, or the zoom is
    /// not positive (nothing is moved on a sample the screen cannot place).
    ///
    /// Why the screen needs it: `moved` and `resized` take paper minutes (`minute(in:atY:)`), and on the iPhone
    /// a point of the screen is several lu. On the week at 等倍 (zoom 393 ÷ 1400 ≈ 0.28) a 3 pt shake is about
    /// 10.7 lu, 8 minutes, past the half step, so `moved` alone would move the event 15 minutes; across a column
    /// edge it would also change the day. So the screen keeps the promise "a finger that shook does not rewrite
    /// it" (§3.4) in screen points: from the lift (and from a handle's or a selected box's touch) it keeps a
    /// latch, false at first and true from the first sample (a finger move or an auto-scroll frame) where this
    /// is true. While the latch is false it passes the start's day and 0 minutes (`moved` and `resized` give
    /// nil); once it is true, the finger's day and difference, even back near the start.
    ///
    /// A latch, not a test of every sample: a band on every sample would hide the first steps at a small zoom
    /// (at 0.28 the band's edge is 35.7 lu, 26.8 minutes, so +15 would never show; on the iPhone's week in
    /// landscape, about 0.17, neither would +30).
    public static func isPastSlop(from press: CGPoint, to finger: CGPoint, zoom: CGFloat) -> Bool {
        guard press.x.isFinite, press.y.isFinite, finger.x.isFinite, finger.y.isFinite, zoom.isFinite, zoom > 0 else { return false }
        let dx = finger.x - press.x
        let dy = finger.y - press.y
        return (dx * dx + dy * dy).squareRoot() * zoom >= touchSlop
    }

    // MARK: Moving (§3.4)

    /// Where a lifted event lands (§3.4, 0i-54). `deltaMinutes` is the finger's vertical difference in
    /// minutes (`minute(in:atY:)` now − at the press); `day` is the day under the finger (`day(in:atX:)` or
    /// `target(in:at:)`).
    /// - `snapped = snappedDelta(deltaMinutes)`. `snapped == 0` and `day` = the start's day → nil (nothing
    ///   moved; a finger that shook 1–3 lu over 10:07 does not rewrite it. Those are screen points at zoom 1
    ///   only: at a smaller zoom the screen's latch of `isPastSlop` keeps the promise in screen points).
    /// - Else the start is `day`'s wall clock at (the start's minute of its day + `snapped`; in a DST gap the
    ///   gap's end), keeping the start's seconds (10:07 moved 15 minutes down is 10:22; a move sideways only
    ///   keeps the time and changes the day), and the end is the start + the original length in seconds (a
    ///   box shorter than its 15-minute look moves by the same amount: its real times are moved, not the
    ///   look's).
    /// - Kept in `day`'s 0:00–24:00: a start before 0:00 is 0:00; an end past 24:00 is 24:00 and the start
    ///   moves up by the overflow (a drop over the memo below 24:00 lands so that it ends at 24:00).
    /// - nil also when: the result is the original start and end (a 23:30–24:00 pushed down), `deltaMinutes`
    ///   is not finite, `day` is not a real date, the event is not `liftable` as a timed event (`.yes`), or
    ///   the event is longer than `day` (a 24-hour event onto a 23-hour DST day).
    public static func moved(start: Date, end: Date, toDay day: DayKey, deltaMinutes: Double, calendar: Calendar) -> (start: Date, end: Date)? {
        guard deltaMinutes.isFinite, day.isValid,
              liftable(start: start, end: end, allDay: false, calendar: calendar) == .yes else { return nil }
        // MUTATION MK1: moved does not round the difference to 15 minutes, only to the whole minute, cut at deltaCap as
        // snappedDelta cuts it (was: let snapped = snappedDelta(deltaMinutes))
        let snapped = Int(min(max(deltaMinutes, -Double(deltaCap)), Double(deltaCap)).rounded())
        // MUTATION MK5: (the guard 'if snapped == 0 && day == DayKey(start, calendar: calendar) { return nil }' taken out)
        let length = end.timeIntervalSince(start)
        let dayStart = day.startOfDay(in: calendar)
        let dayEnd = day.adding(days: 1).startOfDay(in: calendar)
        guard dayEnd.timeIntervalSince(dayStart) >= length else { return nil }
        // MUTATION MK5: moved rounds the absolute time after the move to 15 minutes, not the difference (10:07 moved 3 minutes
        // is 10:00; was: minute + snapped, keeping the start's seconds)
        var newStart = wallClock(day, minute: EventGeometry.roundMinutes(Double(TimedEventEngine.minutesOfDay(start, calendar: calendar) + snapped), step: snapMinutes),
                                 seconds: 0, calendar: calendar)
        var newEnd = newStart.addingTimeInterval(length)
        // MUTATION MK2: moved passes 24:00 (was: if newEnd > dayEnd {, the end kept at 24:00 and the start moved up)
        if newEnd > dayEnd, false {
            newEnd = dayEnd
            newStart = dayEnd.addingTimeInterval(-length)
        }
        if newStart == start && newEnd == end { return nil }
        return (newStart, newEnd)
    }

    // MARK: Handles (§3.5)

    /// The end of the event a handle moves.
    public enum Edge: Equatable, Sendable {
        case start, end
    }

    /// A handle (§3.5): the dragged end moves by `snappedDelta(deltaMinutes)` on the wall clock of the
    /// event's day (keeping its seconds, as `moved`); the other end never moves.
    /// - `snapped == 0` → nil (a 10:07–11:07 whose end moved 2 minutes is not rewritten; a shaken handle at a
    ///   small zoom is the latch of `isPastSlop`'s, as `moved`).
    /// - Kept in the day's 0:00–24:00 (the start's day; an end at 24:00 counts as minute 1440).
    /// - At least 15 minutes long; an event already shorter keeps its own length as the least, so pulling a
    ///   handle inward never makes it longer, and dragging the start past the end stops 15 minutes (or the
    ///   original length) before it.
    /// - nil also when the result is the original (the end at 24:00 pushed down), `deltaMinutes` is not
    ///   finite, or the event is not `liftable` as a timed event.
    public static func resized(start: Date, end: Date, edge: Edge, deltaMinutes: Double, calendar: Calendar) -> (start: Date, end: Date)? {
        guard deltaMinutes.isFinite, liftable(start: start, end: end, allDay: false, calendar: calendar) == .yes else { return nil }
        let snapped = snappedDelta(deltaMinutes)
        guard snapped != 0 else { return nil }
        let day = DayKey(start, calendar: calendar)
        let dayStart = day.startOfDay(in: calendar)
        let dayEnd = day.adding(days: 1).startOfDay(in: calendar)
        let shortest = min(TimeInterval(minimumMinutes * 60), end.timeIntervalSince(start))
        var newStart = start
        var newEnd = end
        switch edge {
        case .start:
            let moved = wallClock(day, minute: TimedEventEngine.minutesOfDay(start, calendar: calendar) + snapped,
                                  seconds: secondsIntoMinute(start, calendar: calendar), calendar: calendar)
            newStart = min(max(moved, dayStart), end.addingTimeInterval(-shortest))
        case .end:
            let atMidnight = end >= dayEnd
            let minute = atMidnight ? EventGeometry.dayMinutes : TimedEventEngine.minutesOfDay(end, calendar: calendar)
            let moved = wallClock(day, minute: minute + snapped,
                                  seconds: atMidnight ? 0 : secondsIntoMinute(end, calendar: calendar), calendar: calendar)
            newEnd = max(min(moved, dayEnd), start.addingTimeInterval(shortest))
        }
        if newStart == start && newEnd == end { return nil }
        return (newStart, newEnd)
    }

    // MARK: The draft box of a long press on an empty slot (§3.6, 0i-9)

    /// The draft box of a long press on an empty slot of `day` (§3.6):
    /// - The start is the pressed minute rounded down to 15 (15:07 → 15:00), at most 23:45.
    /// - Before the finger moves (`fingerMinute` nil, or not finite) the end is the start + 60, at most 24:00
    ///   (23:40 → 23:30–24:00).
    /// - After it moved, the end is the finger's minute rounded to the nearest 15 (16:31 → 16:30), at least
    ///   the start + 15 and at most 24:00. A finger above the start swaps them: the finger's rounded minute
    ///   starts it and the pressed (rounded down) minute ends it (pressed 15:07, finger 14:10 → 14:15–15:00).
    /// - Minutes are clamped to 0…1440; a pressed minute that is not finite counts as 0. Wall clock on `day`
    ///   (a minute in a DST gap is the gap's end, as `moved`); when a gap folds both ends onto one instant
    ///   (2:00 and 3:00 are both 3:00 on a spring-forward day), the end becomes the start + 15 minutes (the
    ///   start moves up if that passes 24:00).
    public static func draft(day: DayKey, pressMinute: Double, fingerMinute: Double?, calendar: Calendar) -> (start: Date, end: Date) {
        let dayMinutes = EventGeometry.dayMinutes
        let pressed = min(EventGeometry.roundMinutes(clampedMinute(pressMinute), step: snapMinutes, .floor), dayMinutes - minimumMinutes)
        var startMinute = pressed
        var endMinute: Int
        if let finger = fingerMinute, finger.isFinite {
            let rounded = EventGeometry.roundMinutes(clampedMinute(finger), step: snapMinutes, .nearest)
            if rounded < pressed {
                startMinute = rounded
                endMinute = pressed
            } else {
                endMinute = max(rounded, pressed + minimumMinutes)
            }
        } else {
            endMinute = pressed + EventGeometry.defaultDurationMinutes
        }
        endMinute = min(endMinute, dayMinutes)
        var start = wallClock(day, minute: startMinute, seconds: 0, calendar: calendar)
        var end = wallClock(day, minute: endMinute, seconds: 0, calendar: calendar)
        let shortest = TimeInterval(minimumMinutes * 60)
        if end.timeIntervalSince(start) < shortest {
            end = min(start.addingTimeInterval(shortest), day.adding(days: 1).startOfDay(in: calendar))
            start = min(start, end.addingTimeInterval(-shortest))
        }
        return (start, end)
    }

    // MARK: Points → day and minute (§3.4)

    /// The day under paper x on a time-grid page: the week's column under x, the time gutter (x < 64) and the
    /// left outside the first column, the right outside the last column (`WeekPageLayout.nearestColumn`, the
    /// column `eventRange(for:)` uses; with a Sunday start the last column is a Saturday, K-11); the day page's
    /// day whatever x is (the memo column 660…1000 included). A joined window (`SpanLayout`) asks the page
    /// `eventTarget(at:)` names, at the local x (`target(in:at:)` is the joined path's whole answer). nil for
    /// the month and the year, an empty window, and an x that is not finite.
    public static func day(in layout: any PageLayout, atX x: CGFloat) -> DayKey? {
        guard x.isFinite else { return nil }
        if let week = layout as? WeekPageLayout {
            let column = week.nearestColumn(atX: x)
            return column < week.days.count ? week.days[column] : nil
        }
        if let page = layout as? DayPageLayout {
            return page.day
        }
        if let span = layout as? SpanLayout {
            guard let t = span.eventTarget(at: CGPoint(x: x, y: 0)), let slot = span.slot(ofPage: t.pageId) else { return nil }
            return day(in: span.pages[slot], atX: t.local.x)
        }
        return nil
    }

    /// The minute of the day under paper y on a time-grid page, fractional: (y − the grid's top) × 60 ÷ the
    /// page's hour height (week 80, day 100), clamped to 0…1440 (above the paper 0; 24:00 and below, the week
    /// memo and the day's free memo, 1440). A joined window answers as its pages (they share their rows). nil
    /// for the month and the year, an empty window, and a y that is not finite.
    public static func minute(in layout: any PageLayout, atY y: CGFloat) -> Double? {
        guard y.isFinite else { return nil }
        if let week = layout as? WeekPageLayout {
            return EventGeometry.minutes(forY: y - week.grid.minY, hourHeight: PaperSpec.weekHourHeight)
        }
        if let page = layout as? DayPageLayout {
            return EventGeometry.minutes(forY: y - page.grid.minY, hourHeight: PaperSpec.dayHourHeight)
        }
        if let span = layout as? SpanLayout, let slot = span.middleSlot {
            return minute(in: span.pages[slot], atY: y)
        }
        return nil
    }

    /// Where a lifted event goes on the joined window (§3.4, 0i-4): the page `span.eventTarget(at:)` names
    /// (the page owning the point's x, a boundary going right, D15; a point left or right of the window stays
    /// on the end page, as `slot(atX:)`) and that page's `day(in:atX:)` and `minute(in:atY:)` at the local
    /// point. A window of one page gives the page's own day and minute.
    ///
    /// `keepingPage` (question 1 B and the cut 1 of §8.5, `EventFeatures.carryAcrossPages` false): when it
    /// names a page of the window and the point is on another page, the answer stays on the named page, at its
    /// edge column on the point's side (a week's first or last column; a day page's day). nil when it names no
    /// page of the window. nil (the default) is the carrying answer.
    ///
    /// nil for a point that is not finite, an empty window, and a month or year window.
    public static func target(in span: SpanLayout, at point: CGPoint, keepingPage: String? = nil) -> (pageId: String, day: DayKey, minute: Double)? {
        // MUTATION MK4: target does not take the page the point is on, it stays on the window's middle page (was: var slot =
        // span.slot(ofPage: t.pageId) and var local = t.local)
        guard let t = span.eventTarget(at: point), var slot = span.middleSlot else { return nil }
        var local = span.localPoint(point, inSlot: slot)
        if let kept = keepingPage, kept != t.pageId {
            guard let keptSlot = span.slot(ofPage: kept) else { return nil }
            let left = span.origin(ofSlot: keptSlot)
            let x = min(max(point.x, left), left + span.plan.pageWidth)
            slot = keptSlot
            local = span.localPoint(CGPoint(x: x, y: point.y), inSlot: keptSlot)
        }
        let page = span.pages[slot]
        guard let d = day(in: page, atX: local.x), let m = minute(in: page, atY: local.y) else { return nil }
        return (page.pageId, d, m)
    }

    // MARK: Auto scroll (§3.4, 0i-50)

    /// The paper's speed (pt per second) while the finger is `distance` pt inside the visible paper's edge
    /// (the edge without the hidden parts, §3.4): 0 at `edgeBand` (44) and beyond, `autoScrollMaxSpeed` at
    /// the edge and outside it (a negative distance), and in between `max × t²` with t = (44 − distance) ÷ 44,
    /// so it starts gently and is monotonic (the nearer the edge, the faster). 0 for NaN.
    public static func autoScrollSpeed(distanceToEdge distance: CGFloat) -> CGFloat {
        guard !distance.isNaN, distance < edgeBand else { return 0 }
        guard distance > 0 else { return autoScrollMaxSpeed }
        let t = (edgeBand - distance) / edgeBand
        return autoScrollMaxSpeed * t * t
    }

    // MARK: Helpers

    /// `day`'s wall clock at `minute` plus `seconds`: before 0:00 → the day's 0:00, at or after 24:00 → the
    /// next day's 0:00 (the seconds are dropped at both edges), else `EventRange.date(_:minute:calendar:)`
    /// plus the seconds, except in a DST gap (below).
    ///
    /// A DST gap: `EventRange.date` (the calendar's `date(from:)`) moves a minute that does not exist forward
    /// by the gap's length (2:45 → 3:45 on a spring-forward day), which would make a drag jump below a later
    /// minute (pulling a 1:30–3:30 end handle up 45 minutes would give 3:45, longer). Here such a minute is
    /// the first instant after the gap instead (2:00…2:59 → 3:00, the seconds dropped), so the wall clock a
    /// finger asks for never goes backwards. Found by the time zone's next transition after (the shifted date
    /// − the shift); when the calendar says otherwise (no transition in that span) `EventRange.date` stands.
    private static func wallClock(_ day: DayKey, minute: Int, seconds: TimeInterval, calendar: Calendar) -> Date {
        if minute < 0 { return day.startOfDay(in: calendar) }
        if minute >= EventGeometry.dayMinutes { return day.adding(days: 1).startOfDay(in: calendar) }
        let date = EventRange.date(day, minute: minute, calendar: calendar)
        guard DayKey(date, calendar: calendar) == day else { return date.addingTimeInterval(seconds) }
        let shift = TimedEventEngine.minutesOfDay(date, calendar: calendar) - minute
        guard shift > 0 else { return date.addingTimeInterval(seconds) }
        let before = date.addingTimeInterval(-TimeInterval(shift * 60))
        if let transition = calendar.timeZone.nextDaylightSavingTimeTransition(after: before), transition > before, transition <= date {
            return transition
        }
        return date.addingTimeInterval(seconds)
    }

    /// The seconds (with their fraction) of `date` past the start of its minute; 0 when the calendar has no
    /// such minute.
    private static func secondsIntoMinute(_ date: Date, calendar: Calendar) -> TimeInterval {
        guard let minute = calendar.dateInterval(of: .minute, for: date) else { return 0 }
        return date.timeIntervalSince(minute.start)
    }

    /// A minute clamped to 0…1440; not finite → 0.
    private static func clampedMinute(_ minute: Double) -> Double {
        guard minute.isFinite else { return 0 }
        return min(max(minute, 0), Double(EventGeometry.dayMinutes))
    }
}
