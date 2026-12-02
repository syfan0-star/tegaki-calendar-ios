import Foundation
import Layout

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.9, §3.10): what the finger's writes know of one event, read before it is lifted and
/// again just before it is saved. `EventKitService.facts(of:)` makes it from an `EKEvent`, `DemoEventBook.facts(of:)` from a
/// demo event of screenshot mode. Every value is the stored one, as it is (the title untrimmed, a timed event's end as
/// EventKit keeps it, an all-day event's end as EventKit's "end of the last day"), so two readings compare as they are.
struct EventFacts: Equatable, Sendable {
    /// The `LayoutEvent.id` it was read for (`calendarItemIdentifier@<occurrence or start, in seconds>`).
    var layoutId: String
    var calendarItemIdentifier: String
    /// `occurrenceDate` of an occurrence of a recurring event; nil for an event that does not recur.
    var occurrence: Date?
    var start: Date
    var end: Date
    var allDay: Bool
    /// `calendar.allowsContentModifications`.
    var writable: Bool
    /// `organizer != nil && !organizer.isCurrentUser`: an invitation from someone else.
    var organizerIsSomeoneElse: Bool
    /// `attendees` is not empty (0i-53).
    var hasAttendees: Bool
    /// `hasRecurrenceRules || isDetached` (the same as `EventKitService.isRecurring`).
    var recurring: Bool
    // What the undo of a duplicate compares (§3.11).
    var title: String
    var location: String?
    var notes: String?
    var url: URL?
    var calendarId: String

    /// The facts as a move to `start`–`end` wrote them, under the id the move returned (`EventKitService.move` returns the
    /// id only): what the screen keeps in its undo frame as "the values I wrote" (`EventMoveRules.mayRestore`). Nothing
    /// else changes: a move writes the start and the end only (E-3).
    func moving(id newId: String, start newStart: Date, end newEnd: Date) -> EventFacts {
        var copy = self
        copy.layoutId = newId
        copy.start = newStart
        copy.end = newEnd
        return copy
    }
}

/// 1.5 (§2.1): one item of the finger's menu, of the band's `.contextMenu` and of VoiceOver's actions (§3.5, §3.8, §3.14).
enum EventMenuItem: Equatable, Sendable {
    case open, duplicate, delete
}

/// 1.5 (§2.1, §3.10 4): the event was changed somewhere else (another device, a family member, another app) since it was
/// lifted, so nothing was written. The screen shows `toast.event.changedElsewhere` (§7.1); no text here, because the key
/// belongs to the screen's words.
enum EventMoveError: Error, Equatable {
    case changedElsewhere
}

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.9–§3.11, §4.3 E-2, E-4, E-7, E-8; 0i-12, 0i-53, 0i-55, 0i-57): the pure rules of the
/// finger's writes. Nothing here reads EventKit, UIKit or the screen; the service, the demo book of screenshot mode, the
/// screen's controller and VoiceOver ask the same functions, so the menu, the refusals and the comparisons have one answer.
enum EventMoveRules {
    /// Why an event may not be lifted on the time grid (§3.9). `canDrag` gives the first that applies, in this order.
    enum Refusal: Equatable, Sendable {
        case readOnlyCalendar, invited, hasAttendees, allDay, multiDay, zeroLength, notFound
    }

    /// What the screen's undo frame undoes (§3.11): a move, a handle's change of length, a duplicate (its copy is removed).
    enum UndoKind: Equatable, Sendable {
        case move, resize, duplicate
    }

    /// May the finger lift the event on the time grid (§3.9's table)? nil = yes. The order when several apply:
    /// `.notFound` (no facts: the event was gone when it was read) → `.readOnlyCalendar` → `.invited` → `.hasAttendees` →
    /// `.allDay` → `.multiDay` → `.zeroLength`; the last three are `EventDrag.liftable`'s answers, which never overlap.
    static func canDrag(_ facts: EventFacts?, calendar: Calendar) -> Refusal? {
        guard let facts else { return .notFound }
        if !facts.writable { return .readOnlyCalendar }
        // MUTATION ME2: canDrag does not look at the organiser (was: if facts.organizerIsSomeoneElse { return .invited })
        // MUTATION ME5: canDrag does not look at the attendees (was: if facts.hasAttendees { return .hasAttendees })
        if facts.allDay { return .allDay }
        switch EventDrag.liftable(start: facts.start, end: facts.end, allDay: facts.allDay, calendar: calendar) {
        case .yes: return nil
        case .allDay: return .allDay
        case .multiDay: return .multiDay
        case .zeroLength: return .zeroLength
        }
    }

    /// The menu of an event (§3.5, §3.8): the finger's menu, the band's `.contextMenu` and VoiceOver's actions start from it.
    /// - movable (nil): open, duplicate, delete;
    /// - an invitation or a calendar that cannot be changed: open only (removing an invitation may tell its organiser);
    /// - an event with attendees: open, duplicate (the copy has no attendees);
    /// - all-day (the band, the month, the year decide by the calendar, the organiser and the attendees alone), over two
    ///   days, zero-length: open, duplicate, delete;
    /// - gone: nothing.
    /// `readOnly` (the app's read-only state, M5) does not change the list: the screen shows the same items and stops
    /// 「複製」 and 「削除」 with its `GatedAction` when they are used (§3.5, §3.9's second table).
    static func menu(for refusal: Refusal?, readOnly: Bool) -> [EventMenuItem] {
        switch refusal {
        case nil, .allDay?, .multiDay?, .zeroLength?: return [.open, .duplicate, .delete]
        case .hasAttendees?: return [.open, .duplicate]
        case .readOnlyCalendar?, .invited?: return [.open]
        case .notFound?: return []
        }
    }

    /// The check before a write (§3.10 4, E-4): is the event now what it was when it was lifted — the same
    /// `calendarItemIdentifier`, the same occurrence (nil for both when it does not recur), the same start and end to the
    /// second? false when it is gone (nil), so another device's change is never written over with an old position.
    static func mayWrite(current: EventFacts?, expected: EventFacts) -> Bool {
        // MUTATION ME7: mayWrite is always true (was: the body below alone)
        if true { return true }
        guard let current else { return false }
        return current.calendarItemIdentifier == expected.calendarItemIdentifier
            && current.occurrence.map(second) == expected.occurrence.map(second)
            && second(current.start) == second(expected.start)
            && second(current.end) == second(expected.end)
    }

    /// The check before an undo (§3.11, E-7, 0i-57): is the event still what this app wrote — `mayWrite` against the written
    /// values (identity, start and end to the second) and still writable; for the copy of a duplicate also the same title,
    /// location, notes, URL, calendar and all-day. false when it is gone. The undo itself writes through `move` (or removes
    /// the copy), which checks the rest again.
    static func mayRestore(current: EventFacts?, written: EventFacts, kind: UndoKind) -> Bool {
        // MUTATION ME3: mayRestore is always true (was: the body below alone)
        if true { return true }
        guard let current, mayWrite(current: current, expected: written), current.writable else { return false }
        switch kind {
        case .move, .resize:
            return true
        case .duplicate:
            // MUTATION ME9: the undo of a duplicate compares the times only (was: also the title, location, notes, URL, calendar
            // and all-day)
            return true
        }
    }

    /// The one candidate whose layout id is exactly `id` (§3.10 2, 0i-55); nil for none or for two or more. Never the
    /// first of the same `calendarItemIdentifier`: a daily event has three occurrences in the days searched.
    static func exactMatch(_ candidates: [EventFacts], id: String) -> EventFacts? {
        exactMatchIndex(candidates.map(\.layoutId), id: id).map { candidates[$0] }
    }

    /// `exactMatch` on the layout ids alone: the index of the one id equal to `id`, nil for none or two or more (the service
    /// keeps its `EKEvent`s next to their ids).
    static func exactMatchIndex(_ ids: [String], id: String) -> Int? {
        // MUTATION ME8: the first candidate of the same calendarItemIdentifier (another occurrence), not the one id equal to id
        // (was: the index of the one id equal to id, nil for none or two or more)
        let item = EventKitService.parseLayoutId(id)?.calendarItemIdentifier ?? id
        return ids.firstIndex { (EventKitService.parseLayoutId($0)?.calendarItemIdentifier ?? $0) == item }
    }

    /// What a move answers when no event read anew has exactly its id (§3.10 2 and 4, §0.6, §7.1; the E fixer's correction
    /// of §3.10 2's "0 件 → .eventNotFound"): the id's item (`calendarItemIdentifier`) is still stored → the event was
    /// changed somewhere else since it was lifted (an event that does not recur has a new id once its start changes, an
    /// occurrence was moved away or taken out of its series) → `EventMoveError.changedElsewhere`, the toast §0.6 promises;
    /// the item is gone → `EventWriteError.eventNotFound` (deleted, §3.12). Nothing is written either way.
    static func noExactMatchError(itemExists: Bool) -> Error {
        itemExists ? EventMoveError.changedElsewhere : EventWriteError.eventNotFound
    }

    /// Everything a move checks before it writes (§3.10 4–5, E-2, E-4, E-8), for `EventKitService.move` and the demo book:
    /// - gone (nil) → `EventWriteError.eventNotFound`;
    /// - changed since it was lifted (`mayWrite` false) → `EventMoveError.changedElsewhere`;
    /// - no longer movable now (`canDrag`): a calendar that cannot be changed → `EventWriteError.readOnlyCalendar`; an
    ///   invitation, attendees, all-day, over two days or zero-length → `EventMoveError.changedElsewhere` (it was movable
    ///   when it was lifted, so something changed it);
    /// - a new range that is not one day of the time grid (`end ≤ start`, two days, longer than 24 hours) →
    ///   `EventWriteError.invalidRange`.
    /// Returns false when the new start and end are the current ones to the second: nothing to write (E-2).
    static func checkMove(current: EventFacts?, expected: EventFacts, start: Date, end: Date, calendar: Calendar) throws -> Bool {
        guard let current else { throw EventWriteError.eventNotFound }
        guard mayWrite(current: current, expected: expected) else { throw EventMoveError.changedElsewhere }
        switch canDrag(current, calendar: calendar) {
        case nil: break
        case .readOnlyCalendar?: throw EventWriteError.readOnlyCalendar
        case .notFound?: throw EventWriteError.eventNotFound
        case .invited?, .hasAttendees?, .allDay?, .multiDay?, .zeroLength?: throw EventMoveError.changedElsewhere
        }
        guard end > start, EventDrag.liftable(start: start, end: end, allDay: false, calendar: calendar) == .yes else {
            throw EventWriteError.invalidRange
        }
        return second(start) != second(current.start) || second(end) != second(current.end)
    }

    /// The id of the event after a move (§3.10 7, 0i-15): an occurrence of a recurring event keeps its occurrence's
    /// (`calendarItemIdentifier@<occurrenceDate>`); any other event is `calendarItemIdentifier@<the written start>`, the id
    /// the next reading gives it (the saved object's `occurrenceDate` may still be the old start right after the save, so
    /// `EventKitService.layoutId(for:)` is not asked then).
    static func idAfterMove(_ current: EventFacts, writtenStart: Date) -> String {
        "\(current.calendarItemIdentifier)@\(second(current.occurrence ?? writtenStart))"
    }

    /// The time ranges searched for an event (§3.10 2): each hint (a start and an end, in either order) widened by one day
    /// on both sides, sorted, and those that overlap or touch joined, so an event found in two of them is read once.
    static func searchRanges(around hints: [(start: Date, end: Date)], calendar: Calendar) -> [DateInterval] {
        let widened = hints.compactMap { hint -> DateInterval? in
            let low = min(hint.start, hint.end)
            let high = max(hint.start, hint.end)
            guard let from = calendar.date(byAdding: .day, value: -1, to: low),
                  let until = calendar.date(byAdding: .day, value: 1, to: high), until >= from else { return nil }
            return DateInterval(start: from, end: until)
        }.sorted { $0.start < $1.start }
        var joined: [DateInterval] = []
        for range in widened {
            if let last = joined.last, range.start <= last.end {
                joined[joined.count - 1] = DateInterval(start: last.start, end: max(last.end, range.end))
            } else {
                joined.append(range)
            }
        }
        return joined
    }

    /// Whole seconds since 1970, cut as `EventKitService.layoutId(for:)` cuts them.
    static func second(_ date: Date) -> Int {
        Int(date.timeIntervalSince1970)
    }
}
