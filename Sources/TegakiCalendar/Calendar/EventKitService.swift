import CoreGraphics
import EventKit
import Foundation
import Layout

/// Reads events from the iOS calendar database (every account the person added in
/// Settings > Calendar, Google included) through EventKit and normalises them into the
/// `LayoutEvent` shape the Layout module expects (contract §5). No Google API is involved.
/// Since M3b it also creates, updates and deletes events (M3b contract §4.1).
///
/// Normalisation (DESIGN §4.4): an all-day event's `end` becomes the *exclusive* midnight after its
/// last day (EventKit stores the end of the last day), colours are the calendar's colour as "#rrggbb",
/// and invitations the person declined are dropped.
@MainActor
final class EventKitService {
    enum AccessState: Equatable {
        case notDetermined
        case fullAccess
        /// iOS 17 "add only" permission: the app may create events but cannot read any.
        case writeOnly
        case denied
        /// Parental controls / device management forbid calendar access.
        case restricted

        var canRead: Bool { self == .fullAccess }
    }

    private(set) var accessState: AccessState
    private(set) var lastError: String?

    let store = EKEventStore()

    /// The EKEvent behind each `LayoutEvent.id` of the last fetch (for the sheets and the writes).
    private var fetched: [String: EKEvent] = [:]

    init() {
        accessState = Self.accessState(from: EKEventStore.authorizationStatus(for: .event))
    }

    /// Re-reads the authorisation status (e.g. after returning from the Settings app).
    func refreshAccessState() {
        accessState = Self.accessState(from: EKEventStore.authorizationStatus(for: .event))
    }

    /// Shows the system permission dialog (iOS 17 full-access API). Safe to call repeatedly:
    /// once the person has decided, iOS answers immediately without a dialog.
    func requestAccess() async {
        do {
            _ = try await store.requestFullAccessToEvents()
        } catch {
            lastError = error.localizedDescription
        }
        refreshAccessState()
    }

    // MARK: - Calendars

    /// Every event calendar, subscribed ones included, sorted by account then title.
    var calendars: [EKCalendar] {
        guard accessState.canRead else { return [] }
        return store.calendars(for: .event).sorted { a, b in
            let sa = a.source?.title ?? ""
            let sb = b.source?.title ?? ""
            if sa != sb { return sa < sb }
            return a.title < b.title
        }
    }

    /// Calendars hidden until the person turns them on (DESIGN §4.3): birthdays, and subscribed
    /// holiday calendars (the app draws the holidays itself, so they would show twice). Only what is
    /// hidden at first: the person can show them, and the holiday setting does not change this (§5.8).
    static func isHiddenByDefault(_ calendar: EKCalendar) -> Bool {
        if calendar.type == .birthday { return true }
        if calendar.type == .subscription {
            return isHolidayCalendarTitle(calendar.title)
        }
        return false
    }

    /// The words of a subscribed holiday calendar's title in the ten languages (1.2, §5.8), in small
    /// letters without accents; the title and the words are folded the same way before comparing, so
    /// "Jours fériés" finds "ferie" and "Feiertage" finds "feiertag". Never shown (ja-exceptions.txt).
    nonisolated static let holidayCalendarWords = ["祝日", "holiday", "feiertag", "ferie", "festiv", "feriado", "节假日", "節假日", "假日", "공휴일"]

    /// True when `title` has one of `holidayCalendarWords`, ignoring case and accents.
    nonisolated static func isHolidayCalendarTitle(_ title: String) -> Bool {
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        let folded = title.folding(options: options, locale: nil)
        return holidayCalendarWords.contains { folded.contains($0.folding(options: options, locale: nil)) }
    }

    /// The ids of the calendars hidden by default among the current ones.
    func defaultHiddenCalendarIds() -> Set<String> {
        Set(calendars.filter(Self.isHiddenByDefault).map { $0.calendarIdentifier })
    }

    /// Can new events be put into this calendar? `allowsContentModifications`, and neither a
    /// birthday nor a subscribed calendar (M3b contract §4.1).
    static func acceptsNewEvents(_ calendar: EKCalendar) -> Bool {
        calendar.allowsContentModifications && calendar.type != .birthday && calendar.type != .subscription
    }

    /// The calendars new events can go to, in the order of `calendars`.
    func writableCalendars() -> [EKCalendar] {
        calendars.filter(Self.acceptsNewEvents)
    }

    /// Where a new event goes: `preferredId` when that calendar accepts events, else the store's
    /// `defaultCalendarForNewEvents` (when it does), else the first writable calendar.
    func calendarForNewEvents(preferredId: String?) -> EKCalendar? {
        let writable = writableCalendars()
        if let id = preferredId, let found = writable.first(where: { $0.calendarIdentifier == id }) {
            return found
        }
        if let fallback = store.defaultCalendarForNewEvents, Self.acceptsNewEvents(fallback) {
            return fallback
        }
        return writable.first
    }

    func calendar(withId id: String) -> EKCalendar? {
        store.calendar(withIdentifier: id)
    }

    // MARK: - Events

    /// Events of the days `[start, end)` (M3a contract §5), normalised for the Layout module and
    /// sorted all-day first, then by start, then by title. Empty without read access. EventKit
    /// answers ranges up to four years in one query, so the year page needs one call too.
    ///
    /// - Parameters:
    ///   - calendars: the calendars to read; nil = every calendar.
    ///   - allDayOnly: drop timed events before normalising them (the year page shows all-day events
    ///     only, DESIGN §2.6, so a year's worth of meetings is never built).
    ///   - keepingEarlier: 1.3 (wave C §7.4): the EKEvents found are added to those of the earlier calls
    ///     instead of replacing them (the pages of a joined window are read one by one, and an event of any
    ///     of them must still open for editing). false (the default) is 1.2.3's: only this call's are kept.
    func events(from start: DayKey, to end: DayKey, calendars: [EKCalendar]?, allDayOnly: Bool = false,
                keepingEarlier: Bool = false) -> [LayoutEvent] {
        guard accessState.canRead else {
            if !keepingEarlier { fetched = [:] }
            return []
        }
        if let calendars = calendars, calendars.isEmpty {
            if !keepingEarlier { fetched = [:] }
            return []
        }
        let startDate = start.startOfDay()
        let endDate = max(end, start.adding(days: 1)).startOfDay()
        let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let found = store.events(matching: predicate)

        var map: [String: EKEvent] = [:]
        var result: [LayoutEvent] = []
        result.reserveCapacity(found.count)
        for event in found {
            if allDayOnly, !event.isAllDay { continue }
            guard let layoutEvent = Self.makeLayoutEvent(event) else { continue }
            if map[layoutEvent.id] != nil { continue } // the same occurrence twice (defensive)
            map[layoutEvent.id] = event
            result.append(layoutEvent)
        }
        if keepingEarlier {
            fetched.merge(map) { _, found in found }
        } else {
            fetched = map
        }
        return result.sorted { a, b in
            if a.allDay != b.allDay { return a.allDay }
            if a.start != b.start { return a.start < b.start }
            return a.title < b.title
        }
    }

    /// The EKEvent of a `LayoutEvent.id` from the last `events(from:to:calendars:)` call.
    func event(withLayoutId id: String) -> EKEvent? {
        fetched[id]
    }

    // MARK: - Writing (M3b contract §4.1)

    /// Creates the event of `draft` in the calendar `draft.calendarId` and returns its layout id.
    /// Requires full access, a writable calendar and `end > start`; EventKit's own failure is
    /// wrapped in `.failed`.
    @discardableResult
    func create(_ draft: EventDraft) throws -> String {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard !writableCalendars().isEmpty else { throw EventWriteError.noWritableCalendar }
        guard draft.end > draft.start else { throw EventWriteError.invalidRange }
        guard let calendar = calendar(withId: draft.calendarId) else { throw EventWriteError.calendarNotFound }
        guard Self.acceptsNewEvents(calendar) else { throw EventWriteError.readOnlyCalendar }
        let event = EKEvent(eventStore: store)
        try Self.apply(draft, to: event, calendar: calendar)
        do {
            try store.save(event, span: .thisEvent, commit: true)
        } catch {
            throw EventWriteError.failed(error.localizedDescription)
        }
        let id = Self.layoutId(for: event)
        fetched[id] = event
        return id
    }

    /// Rewrites the fetched event `eventId` (a `LayoutEvent.id`, `calendarItemIdentifier@occurrence`)
    /// with `draft` and saves it for `span`. The calendar is never changed.
    func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let event = fetched[eventId] else { throw EventWriteError.eventNotFound }
        guard event.calendar?.allowsContentModifications ?? false else { throw EventWriteError.readOnlyCalendar }
        guard draft.end > draft.start else { throw EventWriteError.invalidRange }
        try Self.apply(draft, to: event, calendar: nil)
        do {
            try store.save(event, span: span.ekSpan, commit: true)
        } catch {
            throw EventWriteError.failed(error.localizedDescription)
        }
    }

    /// Removes the fetched event `eventId` for `span`.
    func delete(eventId: String, span: EventSpan) throws {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let event = fetched[eventId] else { throw EventWriteError.eventNotFound }
        guard event.calendar?.allowsContentModifications ?? false else { throw EventWriteError.readOnlyCalendar }
        do {
            try store.remove(event, span: span.ekSpan, commit: true)
        } catch {
            throw EventWriteError.failed(error.localizedDescription)
        }
        fetched[eventId] = nil
    }

    /// `hasRecurrenceRules || isDetached` of the fetched event (false when it is not loaded).
    func isRecurring(eventId: String) -> Bool {
        guard let event = fetched[eventId] else { return false }
        return event.hasRecurrenceRules || event.isDetached
    }

    /// `calendar.allowsContentModifications` of the fetched event (false when it is not loaded).
    func isEditable(eventId: String) -> Bool {
        fetched[eventId]?.calendar?.allowsContentModifications ?? false
    }

    /// Writes the draft's fields into `event` (nothing is saved):
    /// - title trimmed (an empty title is stored empty: EventKit allows it), location trimmed (empty →
    ///   nil), notes without trailing whitespace (empty → nil);
    /// - timed: `startDate` / `endDate` as they are; all-day: `startDate` = the first day's 0:00,
    ///   `endDate` = the last day's 23:59:59 (= `draft.end` − 1 s, the shape EventKit itself returns;
    ///   `exclusiveAllDayEnd` turns it back into the next midnight when read);
    /// - `calendar`: set when given (creation). An update passes nil and keeps the event's calendar.
    ///   An event that would end up without a calendar throws `.calendarNotFound`.
    static func apply(_ draft: EventDraft, to event: EKEvent, calendar: EKCalendar?) throws {
        if let calendar = calendar {
            event.calendar = calendar
        } else if event.calendar == nil {
            throw EventWriteError.calendarNotFound
        }
        event.title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let location = draft.location.trimmingCharacters(in: .whitespacesAndNewlines)
        event.location = location.isEmpty ? nil : location
        let notes = EventEditorForm.trimmingTrailingWhitespace(draft.notes)
        event.notes = notes.isEmpty ? nil : notes
        event.isAllDay = draft.allDay
        if draft.allDay {
            let first = DayKey(draft.start).startOfDay()
            let lastMidnight = max(draft.end, first.addingTimeInterval(1))
            event.startDate = first
            event.endDate = lastMidnight.addingTimeInterval(-1)
        } else {
            event.startDate = draft.start
            event.endDate = draft.end
        }
    }

    // MARK: - The finger's writes (1.5, docs/R1_5_CONTRACT.md §2.1, §3.10, §4.3 E-2–E-8; 0i-14, 0i-15, 0i-55, 0i-56)
    //
    // `create`, `update`, `delete` and `apply` above are 1.4.4's, word for word. The finger's writes never use the fetched
    // object the sheets edit (`fetched`; `update` does not undo a failed save, so it may hold a title the person never
    // saved): they read the event anew from the store, take the one whose layout id is exactly the id
    // (`EventMoveRules.exactMatch`), compare it with what was lifted and write the start and the end only, once, for this
    // occurrence. Screenshot mode never comes here (`EventStoreModel` writes its demo book instead, E-6).

    #if DEBUG
    private static var writeEntryCount = 0
    #endif

    /// 1.5 (§5.5, E-6): how many times one of the service's writes was entered in this process — `move` and `duplicate`
    /// count themselves; `create`, `update` and `delete`, whose bodies are 1.4.4's, are counted by `EventStoreModel` just
    /// before it calls them. A Debug build's count only (the unit tests check that screenshot mode leaves it alone); 0 in a
    /// Release build.
    static var writeEntriesForTesting: Int {
        #if DEBUG
        return writeEntryCount
        #else
        return 0
        #endif
    }

    /// Counts one entry into a write (`writeEntriesForTesting`; nothing in a Release build).
    static func noteWriteEntry() {
        #if DEBUG
        writeEntryCount += 1
        #endif
    }

    /// The facts of the event `eventId` read anew from the store (§3.9, §3.10): what the screen reads before it lifts an
    /// event. nil without read access or when no event has exactly this id. The fresh object replaces the fetched one, so a
    /// sheet opened later reads the stored values.
    func facts(eventId: String) -> EventFacts? {
        guard accessState.canRead, let event = freshEvent(id: eventId, around: fetchedHint(eventId)) else { return nil }
        fetched[eventId] = event
        return Self.facts(of: event)
    }

    /// The finger's move and handle (§3.10, E-3, E-4): **always for this occurrence** (`.thisEvent`; there is no span
    /// argument, so `.futureEvents` cannot come here, 0i-56). Reads the event anew around the new and the lifted times
    /// (never the fetched object), `refresh()`es it, checks it against `expected` (what was lifted) and the rules
    /// (`EventMoveRules.checkMove`: gone → `.eventNotFound`, changed → `EventMoveError.changedElsewhere`, a calendar that
    /// cannot be changed → `.readOnlyCalendar`, a new range not of one day → `.invalidRange`), then writes `startDate` and
    /// `endDate` only (`setTimes`) and saves once. A failed save `rollback()`s the object and throws `.failed`. Returns the
    /// id after the write (`EventMoveRules.idAfterMove`); a new range equal to the current one writes nothing and returns
    /// `eventId`. When no event has exactly the id, the item decides (`EventMoveRules.noExactMatchError`): still stored →
    /// `changedElsewhere` (another device moved it, so its id changed), gone → `.eventNotFound`.
    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        Self.noteWriteEntry()
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let event = freshEvent(id: eventId, around: [(start, end), (expected.start, expected.end)]) else {
            throw EventMoveRules.noExactMatchError(itemExists: itemExists(eventId))
        }
        guard event.refresh(), let current = Self.facts(of: event) else { throw EventWriteError.eventNotFound }
        guard try EventMoveRules.checkMove(current: current, expected: expected, start: start, end: end,
                                           calendar: DayKey.deviceCalendar) else {
            fetched[eventId] = event
            return eventId
        }
        Self.setTimes(event, start: start, end: end)
        do {
            try store.save(event, span: .thisEvent, commit: true)
        } catch {
            event.rollback()
            throw EventWriteError.failed(error.localizedDescription)
        }
        let id = EventMoveRules.idAfterMove(current, writtenStart: start)
        fetched[eventId] = nil
        fetched[id] = event
        return id
    }

    /// The test seam of `move` (E-3): writes `start` and `end` into `event` and nothing else — no trimming, no calendar, no
    /// all-day, no time zone (never `apply`). Nothing is saved.
    static func setTimes(_ event: EKEvent, start: Date, end: Date) {
        event.startDate = start
        event.endDate = end
        // MUTATION ME1: setTimes goes through apply too (the title and the location trimmed, the notes' trailing spaces dropped)
        try? apply(EventDraft(title: event.title ?? "", allDay: event.isAllDay, start: start, end: end, calendarId: "",
                              location: event.location ?? "", notes: event.notes ?? ""), to: event, calendar: nil)
    }

    /// 「複製」 (§3.5, §3.10): a copy of the event `eventId` in the same calendar at the same time (`copyFields`: no
    /// attendees, no organiser, no recurrence — the copy of an occurrence does not recur), saved once. The event is read
    /// anew from the store; the menu's rule must offer 「複製」 for it (`EventMoveRules.menu`: not an invitation, not a
    /// calendar that cannot be changed) and its calendar must take new events (`acceptsNewEvents`), else
    /// `.readOnlyCalendar`. Returns the copy's id and the values written (the undo compares them, §3.11).
    func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {
        Self.noteWriteEntry()
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let source = freshEvent(id: eventId, around: fetchedHint(eventId)), source.refresh(),
              let facts = Self.facts(of: source) else { throw EventWriteError.eventNotFound }
        let refusal = EventMoveRules.canDrag(facts, calendar: DayKey.deviceCalendar)
        guard EventMoveRules.menu(for: refusal, readOnly: false).contains(.duplicate),
              let calendar = source.calendar, Self.acceptsNewEvents(calendar) else { throw EventWriteError.readOnlyCalendar }
        let copy = EKEvent(eventStore: store)
        Self.copyFields(from: source, to: copy)
        do {
            try store.save(copy, span: .thisEvent, commit: true)
        } catch {
            throw EventWriteError.failed(error.localizedDescription)
        }
        guard let written = Self.facts(of: copy) else { throw EventWriteError.eventNotFound }
        fetched[written.layoutId] = copy
        return (written.layoutId, written)
    }

    /// The test seam of `duplicate`: copies the title, location, notes, URL, all-day, start, end, time zone and calendar of
    /// `source` into `copy`, and its alarms as copies of their own (an `EKAlarm` belongs to one event). Attendees, the
    /// organiser and the recurrence rules are not copied. Nothing is saved.
    static func copyFields(from source: EKEvent, to copy: EKEvent) {
        copy.calendar = source.calendar
        copy.title = source.title
        copy.location = source.location
        copy.notes = source.notes
        copy.url = source.url
        copy.isAllDay = source.isAllDay
        copy.timeZone = source.timeZone
        copy.startDate = source.startDate
        copy.endDate = source.endDate
        copy.alarms = source.alarms?.compactMap { $0.copy() as? EKAlarm }
    }

    /// Finding an event again (§3.10, the undo and the selection): the event whose layout id is exactly `id`, read anew from
    /// the store in the days around `near` (and around the occurrence the id names); nil for none or for two or more, and
    /// without read access. The fresh object replaces the fetched one (an event of a window page that the shown page's
    /// reload dropped from `fetched` is found too).
    func find(id: String, near: Date) -> EventFacts? {
        guard accessState.canRead, let event = freshEvent(id: id, around: [(near, near)]) else { return nil }
        fetched[id] = event
        return Self.facts(of: event)
    }

    /// The facts of an `EKEvent` (`EventFacts`); nil without a start.
    static func facts(of event: EKEvent) -> EventFacts? {
        guard let start = event.startDate else { return nil }
        let recurring = event.hasRecurrenceRules || event.isDetached
        let organizerIsSomeoneElse: Bool
        if let organizer = event.organizer {
            organizerIsSomeoneElse = !organizer.isCurrentUser
        } else {
            organizerIsSomeoneElse = false
        }
        return EventFacts(
            layoutId: layoutId(for: event),
            calendarItemIdentifier: event.calendarItemIdentifier,
            occurrence: recurring ? event.occurrenceDate : nil,
            start: start,
            end: event.endDate ?? start,
            allDay: event.isAllDay,
            writable: event.calendar?.allowsContentModifications ?? false,
            organizerIsSomeoneElse: organizerIsSomeoneElse,
            hasAttendees: !(event.attendees ?? []).isEmpty,
            recurring: recurring,
            title: event.title ?? "",
            location: event.location,
            notes: event.notes,
            url: event.url,
            calendarId: event.calendar?.calendarIdentifier ?? ""
        )
    }

    /// "calendarItemIdentifier@1791360000" → the identifier and the instant; nil for an id without "@" and whole seconds
    /// after its last "@". Pure (nonisolated): `DemoEventBook.itemId(of:)` reads a demo id's item with it too.
    nonisolated static func parseLayoutId(_ id: String) -> (calendarItemIdentifier: String, occurrence: Date)? {
        guard let at = id.lastIndex(of: "@") else { return nil }
        let identifier = String(id[..<at])
        guard !identifier.isEmpty, let seconds = Int(id[id.index(after: at)...]) else { return nil }
        return (identifier, Date(timeIntervalSince1970: TimeInterval(seconds)))
    }

    /// Is the item a layout id names still in the store (`calendarItem(withIdentifier:)`, read only)? false for an id that
    /// is not a layout id. `move` asks it when no event has exactly the id (`EventMoveRules.noExactMatchError`).
    private func itemExists(_ id: String) -> Bool {
        guard let parsed = Self.parseLayoutId(id) else { return false }
        return store.calendarItem(withIdentifier: parsed.calendarItemIdentifier) != nil
    }

    /// The fetched object's start and end as a hint of where to search (an occurrence moved away from its own date); its
    /// values are never written or compared.
    private func fetchedHint(_ id: String) -> [(start: Date, end: Date)] {
        guard let event = fetched[id], let start = event.startDate else { return [] }
        return [(start, event.endDate ?? start)]
    }

    /// The event whose layout id is exactly `id`, read anew (§3.10 2, 0i-55): the store's events of the item's calendar in
    /// the days around each hint and around the occurrence the id names (`EventMoveRules.searchRanges`), those of the id's
    /// `calendarItemIdentifier`, and of them the one with exactly this layout id (`EventMoveRules.exactMatchIndex`; none or
    /// two or more → nil). An event found in two ranges counts once; two within one reading are two. When the object read is
    /// one of the fetched ones, its unsaved values are dropped first (`rollback()`).
    private func freshEvent(id: String, around hints: [(start: Date, end: Date)]) -> EKEvent? {
        guard let parsed = Self.parseLayoutId(id) else { return nil }
        let calendars = store.calendarItem(withIdentifier: parsed.calendarItemIdentifier)?.calendar.map { [$0] }
        var candidates: [EKEvent] = []
        var seen: Set<String> = []
        let ranges = EventMoveRules.searchRanges(around: hints + [(parsed.occurrence, parsed.occurrence)], calendar: DayKey.deviceCalendar)
        for range in ranges {
            let predicate = store.predicateForEvents(withStart: range.start, end: range.end, calendars: calendars)
            let found = store.events(matching: predicate).filter { $0.calendarItemIdentifier == parsed.calendarItemIdentifier }
            let ids = found.map(Self.layoutId(for:))
            for (event, eventId) in zip(found, ids) where !seen.contains(eventId) {
                candidates.append(event)
            }
            seen.formUnion(ids)
        }
        guard let index = EventMoveRules.exactMatchIndex(candidates.map(Self.layoutId(for:)), id: id) else { return nil }
        let event = candidates[index]
        if fetched.values.contains(where: { $0 === event }) {
            event.rollback()
        }
        return event
    }

    // MARK: - Mapping

    private static func accessState(from status: EKAuthorizationStatus) -> AccessState {
        switch status {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .fullAccess: return .fullAccess
        case .writeOnly: return .writeOnly
        default: return .denied // `.authorized` (pre-iOS 17) and any future value
        }
    }

    /// Stable per-occurrence id: `calendarItemIdentifier` + the occurrence's start (DESIGN §4.6;
    /// `eventIdentifier` can change when the account syncs).
    static func layoutId(for event: EKEvent) -> String {
        let base = event.calendarItemIdentifier
        let occurrence = event.occurrenceDate ?? event.startDate ?? Date(timeIntervalSince1970: 0)
        return "\(base)@\(Int(occurrence.timeIntervalSince1970))"
    }

    /// nil for events that must not be shown (declined invitations, missing dates).
    static func makeLayoutEvent(_ event: EKEvent) -> LayoutEvent? {
        guard let startDate = event.startDate else { return nil }
        if isDeclined(event) { return nil }
        let endDate = event.endDate ?? startDate

        let start: Date
        let end: Date
        if event.isAllDay {
            start = DayKey(startDate).startOfDay()
            end = exclusiveAllDayEnd(start: start, eventEnd: endDate)
        } else {
            start = startDate
            end = max(endDate, startDate)
        }

        let rawTitle = (event.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return LayoutEvent(
            id: layoutId(for: event),
            title: rawTitle.isEmpty ? L.text("event.untitled") : rawTitle,
            allDay: event.isAllDay,
            start: start,
            end: end,
            colorHex: hexString(from: event.calendar?.cgColor),
            calendarId: event.calendar?.calendarIdentifier ?? ""
        )
    }

    /// EventKit's all-day end is the end of the last day (23:59:59); the layout wants the next
    /// midnight, exclusive. An end that already is a midnight after the start is kept as such.
    static func exclusiveAllDayEnd(start: Date, eventEnd: Date) -> Date {
        let endDay = DayKey(eventEnd)
        let endMidnight = endDay.startOfDay()
        let candidate: Date
        if eventEnd == endMidnight && eventEnd > start {
            candidate = eventEnd
        } else {
            candidate = endDay.adding(days: 1).startOfDay()
        }
        let minimum = DayKey(start).adding(days: 1).startOfDay()
        return max(candidate, minimum)
    }

    static func isDeclined(_ event: EKEvent) -> Bool {
        guard let attendees = event.attendees else { return false }
        for attendee in attendees where attendee.isCurrentUser {
            if attendee.participantStatus == .declined { return true }
        }
        return false
    }

    /// "#rrggbb" of a CGColor (converted to sRGB); the web version's fallback blue when unknown.
    /// Pure, so `CalendarOption.init(calendar:)` can call it from any context.
    nonisolated static func hexString(from cgColor: CGColor?) -> String {
        let fallback = "#039be5"
        guard let cgColor = cgColor else { return fallback }
        let srgb = CGColorSpace(name: CGColorSpace.sRGB)
        let converted: CGColor
        if let srgb = srgb, let c = cgColor.converted(to: srgb, intent: .defaultIntent, options: nil) {
            converted = c
        } else {
            converted = cgColor
        }
        guard let components = converted.components, !components.isEmpty else { return fallback }
        let r: CGFloat
        let g: CGFloat
        let b: CGFloat
        if components.count >= 3 {
            r = components[0]; g = components[1]; b = components[2]
        } else {
            r = components[0]; g = components[0]; b = components[0]
        }
        func byte(_ v: CGFloat) -> Int { Int((min(max(v, 0), 1) * 255).rounded()) }
        return String(format: "#%02x%02x%02x", byte(r), byte(g), byte(b))
    }
}
