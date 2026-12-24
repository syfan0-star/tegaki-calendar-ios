import Foundation
import Layout

/// 1.5 (docs/R1_5_CONTRACT.md §2, §2.1, §3.10, §5.5, §5.6; 0i-24, E-6, K-10): screenshot mode's writable demo, in memory
/// only. With `--screenshot-event-writes` (the UI tests of the finger; only it, 0i-24: `--screenshot-drag` alone makes no
/// book) `EventStoreModel` reads its events and writes the finger's moves, handles, duplicates and deletes into it, so the UI
/// tests can move a demo event and see it moved, on the one-page path and in the joined window. It never calls EventKit and
/// nothing is stored: every launch starts from the launch's demo month (`ScreenshotMode.demoEvents(for:)`, the same events
/// in the same order). Without the argument there is no book, and screenshot mode is 1.4.4's byte for byte.
///
/// Every demo event is writable, the user's own and without attendees (the demo calendars are, `calendarOptions`), and none
/// recurs; the rules are the real ones (`EventMoveRules`). **A demo id follows the event's start as EventKit's layout id of
/// an event that does not recur does** (`calendarItemIdentifier@<start>`, §3.10 7), so a screen that forgets to take the id
/// a move returns fails here as it would on a device: the event's item is its demo id ("demo-24", `itemId(of:)`); at its
/// home (the demo's start, or the start a copy was made at) its id is that bare item, anywhere else
/// "<item>@<whole seconds of the start>" (`EventMoveRules.idAfterMove`; "@" is allowed, K-10). Moving it back home gives
/// the bare id again, and a change of its end alone keeps its id, as EventKit's does. A copy's id is the item of the
/// source with "-copy-<n>" (`copyId`, never "|" or "~", K-10).
struct DemoEventBook: Equatable {
    /// The events, in the demo's order; a copy comes last.
    private(set) var events: [LayoutEvent]
    /// The copies made so far (the number of the next copy's id).
    private(set) var copies = 0
    /// Each item's home, by its item (`itemId(of:)`): the start at which its id is the bare item.
    private(set) var homes: [String: Date]
    /// The calendar of the rules (the device's, as the demo was built with).
    let calendar: Calendar

    /// A book of `events`; each event whose id is a bare item (every demo id) is at home where it is.
    init(events: [LayoutEvent], calendar: Calendar = DayKey.deviceCalendar) {
        self.events = events
        self.calendar = calendar
        var homes: [String: Date] = [:]
        for event in events where Self.itemId(of: event.id) == event.id && homes[event.id] == nil {
            homes[event.id] = event.start
        }
        self.homes = homes
    }

    /// The book of the demo month `month` (`ScreenshotMode.demoEvents(for:)`, with the launch's `--screenshot-empty`,
    /// `--screenshot-store-ink` and `--screenshot-month-tall` as the demo reads them).
    init(month: YearMonth) {
        self.init(events: ScreenshotMode.demoEvents(for: month))
    }

    /// The launch's book: with `--screenshot-event-writes` (`Config.usesDemoEventBook`), the demo month of
    /// `--screenshot-month`; nil otherwise (`--screenshot-drag` alone too) and outside screenshot mode.
    static func atLaunch(_ config: ScreenshotMode.Config?) -> DemoEventBook? {
        guard let config, config.usesDemoEventBook else { return nil }
        return DemoEventBook(month: config.month)
    }

    /// The id of the `number`-th copy of `id`: "demo-7" → "demo-7-copy-1" (K-10: no "|", no "~").
    static func copyId(of id: String, number: Int) -> String {
        "\(id)-copy-\(number)"
    }

    /// The item of a demo id (its `calendarItemIdentifier`): the id before "@<whole seconds>" ("demo-24@1791363600" →
    /// "demo-24", `EventKitService.parseLayoutId`), the id itself when it has none (every demo id and copy id at home).
    static func itemId(of id: String) -> String {
        EventKitService.parseLayoutId(id)?.calendarItemIdentifier ?? id
    }

    /// The facts of a demo event (`EventFacts`): its id is its layout id, its item (`itemId(of:)`) its item identifier, no
    /// occurrence, writable, the user's own, no attendees, not recurring, no location, notes or URL.
    static func facts(of event: LayoutEvent) -> EventFacts {
        EventFacts(layoutId: event.id, calendarItemIdentifier: itemId(of: event.id), occurrence: nil, start: event.start, end: event.end,
                   allDay: event.allDay, writable: true, organizerIsSomeoneElse: false, hasAttendees: false, recurring: false,
                   title: event.title, location: nil, notes: nil, url: nil, calendarId: event.calendarId)
    }

    /// The facts of the event `eventId`; nil when the book has none (or two) with this id.
    func facts(eventId: String) -> EventFacts? {
        EventMoveRules.exactMatch(events.map(Self.facts(of:)), id: eventId)
    }

    /// The event with exactly this id among those in the days around `near` (one day on both sides, as
    /// `EventKitService.find(id:near:)` searches); nil for none or two or more.
    func find(id: String, near: Date) -> EventFacts? {
        let ranges = EventMoveRules.searchRanges(around: [(near, near)], calendar: calendar)
        let nearby = events.filter { event in ranges.contains { event.start <= $0.end && event.end >= $0.start } }
        return EventMoveRules.exactMatch(nearby.map(Self.facts(of:)), id: id)
    }

    /// The finger's move and handle (`EventKitService.move`'s rules): no event with exactly `eventId` → the item decides
    /// (`EventMoveRules.noExactMatchError`: still in the book under another id → `changedElsewhere`, gone →
    /// `.eventNotFound`); then `EventMoveRules.checkMove` (the event must still be what was lifted and the new range one day
    /// of the time grid); then its start and end change, nothing else, and its id follows the new start (the bare item at
    /// home, else `EventMoveRules.idAfterMove`). Returns the id after the move, as `EventKitService.move` does; a range equal
    /// to the current one changes nothing and returns `eventId`.
    @discardableResult
    mutating func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        guard let index = Self.index(of: eventId, in: events) else {
            let item = Self.itemId(of: eventId)
            throw EventMoveRules.noExactMatchError(itemExists: events.contains { Self.itemId(of: $0.id) == item })
        }
        let current = Self.facts(of: events[index])
        guard try EventMoveRules.checkMove(current: current, expected: expected, start: start, end: end, calendar: calendar) else {
            return eventId
        }
        let home = homes[current.calendarItemIdentifier].map(EventMoveRules.second)
        let id = home == EventMoveRules.second(start)
            ? current.calendarItemIdentifier
            : EventMoveRules.idAfterMove(current, writtenStart: start)
        events[index].id = id
        events[index].start = start
        events[index].end = end
        return id
    }

    /// 「複製」: a copy of the event at the same time in the same calendar, last in the book, with the next copy id (of the
    /// source's item, at home where it is made). Returns its id and its facts. `.eventNotFound` without the event;
    /// `.readOnlyCalendar` when the menu's rule does not offer 「複製」 (never for a demo event).
    mutating func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {
        guard let index = Self.index(of: eventId, in: events) else { throw EventWriteError.eventNotFound }
        let source = events[index]
        let refusal = EventMoveRules.canDrag(Self.facts(of: source), calendar: calendar)
        guard EventMoveRules.menu(for: refusal, readOnly: false).contains(.duplicate) else { throw EventWriteError.readOnlyCalendar }
        copies += 1
        var copy = source
        copy.id = Self.copyId(of: Self.itemId(of: source.id), number: copies)
        homes[copy.id] = copy.start
        events.append(copy)
        return (copy.id, Self.facts(of: copy))
    }

    /// 1.7: the edit sheet's save, written as `EventKitService` writes it: the calendar (and its colour) when the draft moves the
    /// event, the title and the times unless the calendar alone is changed (a demo event has no place and no notes, and
    /// does not repeat: the draft's are not kept). The id follows a changed start as `move`'s does. `.eventNotFound` without the event.
    mutating func update(eventId: String, with draft: EventDraft) throws {
        guard let index = Self.index(of: eventId, in: events) else { throw EventWriteError.eventNotFound }
        if draft.calendarMove != .keep {
            guard let option = ScreenshotMode.calendarOptions.first(where: { $0.id == draft.calendarId }) else {
                throw EventWriteError.calendarNotFound
            }
            events[index].calendarId = option.id
            events[index].colorHex = option.colorHex
        }
        guard draft.calendarMove != .only else { return }
        let current = Self.facts(of: events[index])
        events[index].title = draft.title
        events[index].allDay = draft.allDay
        events[index].start = draft.start
        events[index].end = draft.end
        if draft.start != current.start {
            events[index].id = homes[current.calendarItemIdentifier] == draft.start
                ? current.calendarItemIdentifier
                : EventMoveRules.idAfterMove(current, writtenStart: draft.start)
        }
    }

    /// Removes the event (`.eventNotFound` without it).
    mutating func delete(eventId: String) throws {
        guard let index = Self.index(of: eventId, in: events) else { throw EventWriteError.eventNotFound }
        events.remove(at: index)
    }

    /// The events that touch the days [start, end) (all-day ones alone with `allDayOnly`), as screenshot mode's window
    /// reads the demo month (`EventStoreModel.events(from:to:allDayOnly:)`).
    func events(from start: DayKey, to end: DayKey, allDayOnly: Bool = false) -> [LayoutEvent] {
        let from = start.startOfDay(in: calendar)
        let until = end.startOfDay(in: calendar)
        return events.filter { $0.start < until && $0.end > from && (!allDayOnly || $0.allDay) }
    }

    /// What the UI tests read (`events.state`, §5.6): "count=<n>" and then, for every event in the book's order,
    /// ";<id> <start>/<end>" with the times as "yyyy-MM-dd'T'HH:mm" on the book's calendar. ASCII only.
    var stateText: String {
        Self.stateText(events, calendar: calendar)
    }

    /// `stateText` of any events.
    static func stateText(_ events: [LayoutEvent], calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        let rows = events.map { ";\($0.id) \(formatter.string(from: $0.start))/\(formatter.string(from: $0.end))" }
        return "count=\(events.count)" + rows.joined()
    }

    /// The index of the one event with this id (none or two or more → nil, as `EventMoveRules.exactMatch`).
    private static func index(of id: String, in events: [LayoutEvent]) -> Int? {
        EventMoveRules.exactMatchIndex(events.map(\.id), id: id)
    }
}
