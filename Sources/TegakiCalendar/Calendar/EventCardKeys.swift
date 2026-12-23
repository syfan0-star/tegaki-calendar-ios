import EventKit
import Foundation
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §3.10 「結び先の無い手書き」, 0r-27; role M): which events' margins (`ec-…`) still have an event.
///
/// A margin's page is named after its event alone, and its lines carry the day the event had when they were written. An event that does
/// not repeat (and one occurrence that was moved by itself) keeps its margin on another day, so on the old day no event has it: the day's
/// card must ask the calendar whether the event is somewhere else before it calls the handwriting unlinked. The name is a hash: the
/// event cannot be looked up by it, so the events around the day are read and their names compared, off the main actor.
enum EventCardKeys {
    /// The page id of the margin of `event`'s card (`EventCardFacts.cardPageId`'s, from the event itself); nil before it is saved.
    static func pageId(of event: EKEvent) -> String? {
        let external = event.calendarItemExternalIdentifier ?? ""
        let start = event.startDate ?? Date(timeIntervalSince1970: 0)
        return CardPageKey.eventCard(externalId: external.isEmpty ? event.calendarItemIdentifier : external,
                                     occurrenceDate: event.occurrenceDate ?? start, timeZone: event.isAllDay ? nil : event.timeZone,
                                     allDay: event.isAllDay, repeats: event.hasRecurrenceRules || event.isDetached, isSaved: !event.isNew,
                                     deviceTimeZone: .current)
    }

    /// The days looked through, counted from the day whose card asks, the likely ones first: an event is moved by days or weeks far
    /// more often than by years. One of them is less than the four years EventKit answers at once. An event moved further is not found:
    /// its handwriting shows as unlinked on the old day too, as it did, and is nowhere lost.
    static let reach: [Range<Int>] = [-35..<70, -400 ..< -35, 70..<400, -1_400 ..< -400, 400..<1_400]

    /// Of `wanted`, the pages an event has around `day`; nil when it was stopped (the card closed: no answer). `events`: tells the page
    /// id of each event of the days [from, to) until its last argument answers false.
    static func found(_ wanted: Set<String>, around day: DayKey, isStopped: @escaping () -> Bool,
                      events: (_ from: DayKey, _ to: DayKey, _ next: @escaping (String) -> Bool) -> Void) -> Set<String>? {
        var missing = wanted
        for days in reach where !missing.isEmpty {
            guard !isStopped() else { return nil }
            events(day.adding(days: days.lowerBound), day.adding(days: days.upperBound)) { id in
                missing.remove(id)
                return !missing.isEmpty && !isStopped()
            }
        }
        return isStopped() ? nil : wanted.subtracting(missing)
    }

    /// The same from the calendars that are shown (all but `hidden`), with a store of its own: the screen's one belongs to the main
    /// actor. Only an event the screen shows counts (`EventKitService.makeLayoutEvent`: no declined invitation): its card is where the
    /// handwriting is reached.
    static func search(_ wanted: Set<String>, around day: DayKey, hidden: Set<String>, stop: CardReadStop) -> Set<String>? {
        let store = EKEventStore()
        let calendars = store.calendars(for: .event).filter { !hidden.contains($0.calendarIdentifier) }
        guard !calendars.isEmpty else { return [] }
        return found(wanted, around: day, isStopped: { stop.isStopped }) { from, to, next in
            let days = store.predicateForEvents(withStart: from.startOfDay(), end: to.startOfDay(), calendars: calendars)
            store.enumerateEvents(matching: days) { event, end in
                guard event.startDate != nil, !EventKitService.isDeclined(event), let id = pageId(of: event) else { return }
                if !next(id) { end.pointee = true }
            }
        }
    }
}

/// The answers of `EventCardKeys.search`, each page asked for once until the calendar changes.
@MainActor
final class EventMarginSearch {
    typealias Search = @Sendable (Set<String>, DayKey, Set<String>, CardReadStop) -> Set<String>?

    private let search: Search
    /// Whether an event has the page.
    private var known: [String: Bool] = [:]
    /// Moves on when the calendar changed: an answer from before it is not kept.
    private var turn = 0

    init(search: @escaping Search = { EventCardKeys.search($0, around: $1, hidden: $2, stop: $3) }) {
        self.search = search
    }

    func forget() {
        known = [:]
        turn += 1
    }

    /// Of `pageIds`, those an event around `day` has; none when it was stopped. The search runs off the main actor.
    func moved(_ pageIds: Set<String>, from day: DayKey, hidden: Set<String>, stop: CardReadStop) async -> Set<String> {
        let asked = pageIds.filter { known[$0] == nil }
        var out = pageIds.filter { known[$0] == true }
        guard !asked.isEmpty else { return out }
        let search = search, turn = turn
        guard let found = await Task.detached(priority: .userInitiated, operation: { search(asked, day, hidden, stop) }).value else { return [] }
        if turn == self.turn {
            for id in asked { known[id] = found.contains(id) }
        }
        out.formUnion(found)
        return out
    }
}
