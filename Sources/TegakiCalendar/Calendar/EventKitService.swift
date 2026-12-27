import CoreGraphics
import EventKit
import Foundation
import Layout

/// Reads events from the iOS calendar database (every account the person added in
/// Settings > Calendar) through EventKit and normalises them into the
/// `LayoutEvent` shape the Layout module expects (contract §5). No calendar service's own API is involved.
/// Since M3b it also creates, updates and deletes events (M3b contract §4.1); since 1.6 it writes their repeat
/// (docs/R1_6_CONTRACT.md §3.5, §3.14).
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

    /// 1.8 (§2 row D, §3.12, 0r-19): what the last readings noted for the paper's slabs, in the same loop and with no query
    /// of their own (the year's timed events, which `allDayOnly` drops); kept and merged as `fetched` is.
    private(set) var reliefNotes = ReliefEventNotes()

    /// 1.6 (§2.1, §3.14 3, 0m-49): called once after plan S failed in one of its two saves or its commit and the store was
    /// reset (every object it made or read is then invalid, `EKEventStore.h:438-446`). `EventStoreModel.init` sets it to
    /// its `reload()`, which reads the calendars, the shown page and the fetched events anew.
    var onStoreReset: (@MainActor () -> Void)?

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
    ///   - noting: 1.8 (§3.9): false for what a card reads beside the page: the EKEvents are kept, but the paper's slabs are not
    ///     counted from it (`reliefNotes` stays as the page's own readings left it).
    func events(from start: DayKey, to end: DayKey, calendars: [EKCalendar]?, allDayOnly: Bool = false,
                keepingEarlier: Bool = false, noting: Bool = true) -> [LayoutEvent] {
        guard accessState.canRead else {
            if !keepingEarlier { fetched = [:]; reliefNotes = ReliefEventNotes() }
            return []
        }
        if let calendars = calendars, calendars.isEmpty {
            if !keepingEarlier { fetched = [:]; reliefNotes = ReliefEventNotes() }
            return []
        }
        let startDate = start.startOfDay()
        let endDate = max(end, start.adding(days: 1)).startOfDay()
        let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let found = store.events(matching: predicate)

        var map: [String: EKEvent] = [:]
        var result: [LayoutEvent] = []
        var notes = ReliefEventNotes()
        result.reserveCapacity(found.count)
        for event in found {
            if allDayOnly, !event.isAllDay { notes.noteTimed(event); continue } // 1.8: counted for the year's slabs
            guard let layoutEvent = Self.makeLayoutEvent(event) else { continue }
            if map[layoutEvent.id] != nil { continue } // the same occurrence twice (defensive)
            map[layoutEvent.id] = event
            notes.noteOwn(layoutEvent.id, event) // 1.8: the slab's richness on the week and day pages
            result.append(layoutEvent)
        }
        if keepingEarlier {
            fetched.merge(map) { _, found in found }
            if noting { reliefNotes.merge(notes) }
        } else {
            fetched = map
            reliefNotes = notes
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

    /// 1.7: the store was reset after a refused move of a series (`updateMoving`): none of the events read is valid.
    func forgetFetched() {
        fetched = [:]
    }

    // MARK: - Writing (M3b contract §4.1)

    /// Creates the event of `draft` in the calendar `draft.calendarId` and returns its layout id.
    /// Requires full access, a writable calendar and `end > start`; EventKit's own failure is
    /// wrapped in `.failed`. 1.6 (§3.5): the draft's repeat is written after its fields (`.keep`: none), saved for this
    /// event (a new event with a rule is the series, P0-1), and the log gets `event repeat create …` or `… fail …` (§3.11).
    @discardableResult
    func create(_ draft: EventDraft) throws -> String {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard !writableCalendars().isEmpty else { throw EventWriteError.noWritableCalendar }
        guard draft.end > draft.start else { throw EventWriteError.invalidRange }
        guard let calendar = calendar(withId: draft.calendarId) else { throw EventWriteError.calendarNotFound }
        guard Self.acceptsNewEvents(calendar) else { throw EventWriteError.readOnlyCalendar }
        let event = EKEvent(eventStore: store)
        try Self.apply(draft, to: event, calendar: calendar)
        Self.applyRepeat(draft.repeatEdit, to: event)
        do {
            try store.save(event, span: .thisEvent, commit: true)
        } catch {
            Self.noteRepeatFailure(Self.repeatFailureCode(error))
            throw EventWriteError.failed(error.localizedDescription)
        }
        EventRepeatLog.saved(.create, was: .none, edit: draft.repeatEdit, span: .thisEvent, split: false)
        let id = Self.layoutId(for: event)
        fetched[id] = event
        return id
    }

    /// Rewrites the fetched event `eventId` (a `LayoutEvent.id`, `calendarItemIdentifier@occurrence`)
    /// with `draft` and saves it for `span`. The calendar is never changed here (1.7: `updateMoving` places it first and then
    /// calls this for the fields).
    ///
    /// 1.6 (§3.5, §3.14 1): after the four checks of before, on the event as the sheet's check read it anew (O6):
    /// 1. the check before writing (`EventRepeat.writeProblem`): a new rule on a locked row, or for this occurrence of an
    ///    event that repeats now, writes nothing and throws `.repeatChanged` (P0-4 removed the whole series);
    /// 2. the way of writing (`EventRepeat.writePath`): for a new rule on an event that repeats now, the item is read by
    ///    its identifier (the first occurrence's start, R5, P0-25) to know whether this is the first occurrence;
    /// 3. a later occurrence goes to plan S (`splitWrite`) and never comes back here: the draft is not applied to this
    ///    occurrence;
    /// 4. else the draft's fields and its repeat are written into this occurrence and saved once for `span` (the first
    ///    occurrence's new rule is the sheet's `.futureEvents`); a failed save `rollback()`s it, so nothing half-written
    ///    stays in the fetched object.
    /// The log gets `event repeat edit …` or `… fail …` (§3.11).
    func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let event = fetched[eventId] else { throw EventWriteError.eventNotFound }
        guard event.calendar?.allowsContentModifications ?? false else { throw EventWriteError.readOnlyCalendar }
        guard draft.end > draft.start else { throw EventWriteError.invalidRange }
        let now = repeatNow(eventId: eventId)
        if let problem = EventRepeat.writeProblem(edit: draft.repeatEdit, span: span,
                                                  recurringNow: event.hasRecurrenceRules || event.isDetached, lock: now.lock) {
            Self.noteRepeatFailure(now.lock == .open ? "stale" : "lock")
            throw problem
        }
        if try turnWrite(k: event, draft: draft, span: span, was: now.shown) { return } // 1.7
        let readsItem = draft.repeatEdit != .keep && (event.hasRecurrenceRules || event.isDetached)
        let m = readsItem ? store.calendarItem(withIdentifier: event.calendarItemIdentifier) as? EKEvent : nil
        let first = EventRepeat.isFirst(occurrence: event.occurrenceDate, masterStart: m?.startDate,
                                        masterHasRules: m?.hasRecurrenceRules ?? false)
        let path = EventRepeat.writePath(edit: draft.repeatEdit, recurringNow: event.hasRecurrenceRules || event.isDetached,
                                         isFirst: first)
        if path == .split {
            try splitWrite(k: event, master: m, draft: draft, span: span, was: now.shown)
            return
        }
        try Self.apply(draft, to: event, calendar: nil)
        Self.applyRepeat(draft.repeatEdit, to: event)
        do {
            try store.save(event, span: span.ekSpan, commit: true)
        } catch {
            event.rollback()
            Self.noteRepeatFailure(Self.repeatFailureCode(error))
            throw EventWriteError.failed(error.localizedDescription)
        }
        EventRepeatLog.saved(.edit, was: now.shown, edit: draft.repeatEdit, span: span, split: false)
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

    /// 1.6 (§2.1, §3.1 1, §3.9): the repeat of the fetched event `eventId` (`RepeatNow()` when it is not loaded). Writes no
    /// log line: the sheet's opening line is `EventStoreModel`'s, and `update`'s check reads this one.
    func repeatNow(eventId: String) -> RepeatNow {
        guard let event = fetched[eventId] else { return RepeatNow() }
        return Self.repeatNow(of: event)
    }

    /// The test seam of `repeatNow(eventId:)`: what the row shows (`EventRepeat.classify` of the rules, the start, all-day
    /// and detached, in the device calendar) and the lock (`EventRepeat.lock`: the calendar, the organiser read as
    /// `facts(of:)` reads it, the attendees, detached).
    static func repeatNow(of event: EKEvent) -> RepeatNow {
        let start: Date = event.startDate ?? event.occurrenceDate ?? Date(timeIntervalSince1970: 0)
        let shown = EventRepeat.classify(event.recurrenceRules, start: start, allDay: event.isAllDay,
                                         isDetached: event.isDetached, calendar: DayKey.deviceCalendar)
        let organizerIsSomeoneElse = event.organizer.map { !$0.isCurrentUser } ?? false
        let lock = EventRepeat.lock(writable: event.calendar?.allowsContentModifications ?? false,
                                    organizerIsSomeoneElse: organizerIsSomeoneElse,
                                    hasAttendees: !(event.attendees ?? []).isEmpty, isDetached: event.isDetached)
        return RepeatNow(shown: shown, lock: lock)
    }

    /// 1.6 (§3.5): writes the repeat of `edit` into `event` (nothing is saved): `.keep` touches nothing, a choice replaces
    /// every rule with its own one (`EventRepeat.makeRule`; rules are immutable, so a change is a replacement), 「しない」
    /// takes them away. `apply` never touches the rules; only the create, the plain and the first occurrence's write come
    /// here (plan S builds its own rules, §3.14).
    static func applyRepeat(_ edit: RepeatEdit, to event: EKEvent) {
        guard case .set(let choice) = edit else { return }
        let start: Date = event.startDate ?? Date(timeIntervalSince1970: 0)
        if let rule = EventRepeat.makeRule(choice, start: start, calendar: DayKey.deviceCalendar) {
            event.recurrenceRules = [rule]
        } else {
            event.recurrenceRules = nil
        }
    }

    /// The log's code of a failed save (§3.11): EventKit's error code as a number, "other" for an error of another domain.
    static func repeatFailureCode(_ error: Error) -> String {
        let error = error as NSError
        return error.domain == EKErrorDomain ? String(error.code) : "other"
    }

    /// `event repeat fail code=<code>` of a sheet's write that did not go plan S's way.
    private static func noteRepeatFailure(_ code: String) {
        EventRepeatLog.failed(code, split: false, at: nil)
    }

    /// `event repeat fail code=<code> split=1`, with ` at=<step>` when one of plan S's saves or its commit threw.
    private static func noteSplitFailure(_ code: String, at step: SplitStep?) {
        EventRepeatLog.failed(code, split: true, at: step)
    }

    // MARK: - Plan S (1.6, docs/R1_6_CONTRACT.md §3.14 2–3, 0m-36, 0m-37, 0m-49, 0m-53, 0m-62–0m-64)

    /// A new rule from a later occurrence `k` (`writePath` gave split): the earlier part of the series ends the day before
    /// `k`, and a new event from `k` carries the new rule (or none), both written by one commit. In this order:
    /// 1. the item `master` (read by `update`) is refreshed; when it cannot be (a series whose first occurrence was deleted
    ///    on its own still has its item, P0-33, P0-38 (a)), it is read again by `k`'s identifier and that object is used
    ///    (`EKObject.h:29-32`; 0m-63);
    /// 2. a timed `k` reads the start of an earlier occurrence on its own day (`previousOccurrence`), and the earlier
    ///    part's end is `EventRepeat.endBefore` of `k`'s occurrence;
    /// 3. the stops (`EventRepeat.splitProblem` with `splitBlocked` and `splitMonthEnd`): the log line
    ///    `fail code=<gone|stale|blocked|monthend> split=1` and the error, nothing written, nothing reset;
    /// 4. the rules (`EventRepeat.splitRules`) and the new event (`splitEvent`; a throw there is `fail code=other
    ///    split=1` and the error as it came, nothing written);
    /// 5. 1.7: for a draft that moves to another calendar, both parts are placed there (`placeSplit`; not before 1, whose
    ///    refresh would drop it); then the two saves and the commit (`runSplit`). Their failure has reset the store: the log line with ` at=<step>`, the
    ///    fetched objects dropped, `onStoreReset` (the model reloads) and `.failed` with EventKit's message;
    /// 6. `event repeat edit … split=1`. The fetched objects are left as they are (the model's reload replaces them).
    /// `k` itself is never changed or saved, so the commit cannot write a half-edited `k`.
    private func splitWrite(k: EKEvent, master: EKEvent?, draft: EventDraft, span: EventSpan, was: RepeatShown) throws {
        guard case .set(let choice) = draft.repeatEdit else { return }
        var m = master
        if let item = m, !item.refresh() {
            m = store.calendarItem(withIdentifier: k.calendarItemIdentifier) as? EKEvent
        }
        let occurrence: Date = k.occurrenceDate ?? k.startDate ?? Date(timeIntervalSince1970: 0)
        let previous = k.isAllDay ? nil : previousOccurrence(of: k)
        let end = EventRepeat.endBefore(occurrence: occurrence, previous: previous, allDay: k.isAllDay,
                                        calendar: DayKey.deviceCalendar)
        let rules = m?.recurrenceRules ?? []
        let facts = rules.map(RuleFacts.init)
        let blocked = EventRepeat.splitBlocked(rules: facts)
        let monthEnd = EventRepeat.splitMonthEnd(rules: facts, occurrence: occurrence, choice: choice,
                                                 calendar: DayKey.deviceCalendar)
        let itemHasRules = (m?.hasRecurrenceRules ?? false) && !rules.isEmpty
        if let stop = EventRepeat.splitProblem(masterFound: m != nil, masterHasRules: itemHasRules, blocked: blocked,
                                               monthEnd: monthEnd, end: end, masterStart: m?.startDate ?? end) {
            Self.noteSplitFailure(stop.rawValue, at: nil)
            switch stop {
            case .gone: throw EventWriteError.eventNotFound
            case .stale: throw EventWriteError.repeatChanged
            case .blocked: throw EventWriteError.repeatSplitBlocked
            case .monthEnd: throw EventWriteError.repeatMonthEndBlocked
            }
        }
        guard let item = m else { throw EventWriteError.eventNotFound }
        let target = draft.calendarMove == .withOthers ? calendar(withId: draft.calendarId) : nil // 1.7
        if draft.calendarMove == .withOthers, target == nil { throw EventWriteError.calendarNotFound }
        let newStart = draft.allDay ? DayKey(draft.start).startOfDay() : draft.start
        let parts = EventRepeat.splitRules(old: rules, occurrence: occurrence, previous: previous, allDay: k.isAllDay,
                                           choice: choice, newStart: newStart, calendar: DayKey.deviceCalendar)
        let newEvent: EKEvent
        do {
            newEvent = try Self.splitEvent(from: k, draft: draft, rule: parts.new, store: store)
            if let alarms = draft.turnedAlarms { newEvent.alarms = alarms } // 1.7
        } catch {
            Self.noteSplitFailure("other", at: nil)
            throw error
        }
        do {
            if let target { try Self.placeSplit(master: item, newEvent: newEvent, in: target, writer: StoreSplitWriter(store: store)) }
            try Self.runSplit(master: item, oldRules: parts.old, newEvent: newEvent, writer: StoreSplitWriter(store: store))
        } catch {
            let failure = error as? SplitFailure
            let cause = failure?.error ?? error
            Self.noteSplitFailure(Self.repeatFailureCode(cause), at: failure?.step)
            fetched = [:]
            onStoreReset?()
            throw EventWriteError.failed(cause.localizedDescription)
        }
        EventRepeatLog.saved(.edit, was: was, edit: draft.repeatEdit, span: span, split: true)
    }

    /// The start of the last occurrence of `k`'s series that begins on `k`'s day (from its midnight in the device
    /// calendar) and before `k` (`<`; `k` itself is not one): one reading of `k`'s calendar, the events with `k`'s
    /// identifier. nil when there is none (P0-35, 0m-57). Not read for an all-day `k` (`endBefore` does not use it).
    /// An occurrence changed on its own (moved, or edited in place) has another identifier (P0-11) and is not found here:
    /// on a summer-time day of an event in another time zone, such an occurrence before `k` on `k`'s day can then fall after
    /// the earlier part's end and be removed (the rare form of docs/R1_6_CONTRACT.md §12.1 43, left as it is).
    func previousOccurrence(of k: EKEvent) -> Date? {
        guard let occurrence = k.occurrenceDate ?? k.startDate, let calendar = k.calendar else { return nil }
        let dayStart = DayKey.deviceCalendar.startOfDay(for: occurrence)
        guard dayStart < occurrence else { return nil }
        let predicate = store.predicateForEvents(withStart: dayStart, end: occurrence, calendars: [calendar])
        return store.events(matching: predicate)
            .filter { $0.calendarItemIdentifier == k.calendarItemIdentifier }
            .compactMap { $0.startDate }
            .filter { $0 >= dayStart && $0 < occurrence }
            .max()
    }

    /// Plan S's new event, not saved (§3.14 2 2, 0m-53): a new event of the store with every field of `occurrence` copied
    /// (`copyFields`, as the duplicate: calendar, title, location, notes, URL, all-day, time zone, start, end, alarms of its
    /// own), its availability, its structured location as a new object titled `placeTitle` with the same place and radius
    /// (none when it has none: the occurrence's own object, or a copy of it, removed the earlier part's location or made
    /// the commit fail, P0-37, P0-39 P7; 0m-62), then the draft's fields (`apply`, after the location so the sheet's text
    /// wins) and `rule` (nil: no rule). No attendees or organiser (the locks keep such events away). The occurrence is not
    /// changed. Throws what `apply` throws.
    static func splitEvent(from occurrence: EKEvent, draft: EventDraft, rule: EKRecurrenceRule?,
                           store: EKEventStore) throws -> EKEvent {
        let newEvent = EKEvent(eventStore: store)
        Self.copyFields(from: occurrence, to: newEvent)
        newEvent.availability = occurrence.availability
        if let place = occurrence.structuredLocation {
            let fresh = EKStructuredLocation(title: Self.placeTitle(text: occurrence.location, title: place.title))
            fresh.geoLocation = place.geoLocation
            fresh.radius = place.radius
            newEvent.structuredLocation = fresh
        }
        try Self.apply(draft, to: newEvent, calendar: nil)
        newEvent.recurrenceRules = rule.map { [$0] }
        return newEvent
    }

    /// Plan S's two saves and its commit (§3.14 2 4, 3): the item's rules become `oldRules`, the item is saved for
    /// `.futureEvents` and the new event for `.thisEvent`, both without committing, then one commit. When any of the three
    /// throws, `writer.reset()` is called once (a save that threw is not followed by the commit: the reset drops the first
    /// save too, P0-5S-fail) and `SplitFailure` tells the step and the error.
    static func runSplit(master: EKEvent, oldRules: [EKRecurrenceRule], newEvent: EKEvent, writer: RepeatSplitWriting) throws {
        master.recurrenceRules = oldRules
        var step = SplitStep.save1
        do {
            try writer.save(master, span: .futureEvents, commit: false)
            step = .save2
            try writer.save(newEvent, span: .thisEvent, commit: false)
            step = .commit
            try writer.commit()
        } catch {
            writer.reset()
            throw SplitFailure(step: step, error: error)
        }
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

    /// The title of plan S's new place (`splitEvent`; §3.14 2 2, 0m-62, P0-39): the occurrence's place text as the sheet
    /// shows it and `apply` writes it (trimmed of white space and new lines), so that `apply`, setting the same text again,
    /// keeps the new place with its position and radius (P0-37 (f), P0-39 P4, P6a; another text makes it a place of text
    /// only, P0-37 (d), P0-39 P5); the place's own title when there is no text; "" when there is neither. A place picked on
    /// the map of the Calendar app reads its title and its address on two lines as the text but its title alone as the
    /// title: the title alone made `apply` replace the new event's place with a place of text only (P0-39 P3, D1c C1).
    static func placeTitle(text: String?, title: String?) -> String {
        let shown = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return shown.isEmpty ? (title ?? "") : shown
    }

    // MARK: - The finger's writes (1.5, docs/R1_5_CONTRACT.md §2.1, §3.10, §4.3 E-2–E-8; 0i-14, 0i-15, 0i-55, 0i-56)
    //
    // `delete` and `apply` above are 1.4.4's, word for word; `create` and `update` are 1.4.4's with 1.6's repeat added
    // (docs/R1_6_CONTRACT.md §3.5, §3.14: the repeat after `apply`, the check before writing, the way of writing, plan S,
    // and since 1.6 a failed save of `update` is undone). The finger's writes never use the fetched object the sheets
    // edit (`fetched`, which the sheet's writes change): they read the event anew from the store, take the one whose
    // layout id is exactly the id (`EventMoveRules.exactMatch`), compare it with what was lifted and write the start and
    // the end only, once, for this occurrence. Screenshot mode never comes here (`EventStoreModel` writes its demo book
    // instead, E-6).

    #if DEBUG
    private static var writeEntryCount = 0
    #endif

    /// 1.5 (§5.5, E-6): how many times one of the service's writes was entered in this process — `move` and `duplicate`
    /// count themselves; `create`, `update` and `delete` (1.4.4's bodies; 1.6 adds the repeat to the first two) are counted
    /// by `EventStoreModel` just before it calls them. A Debug build's count only (the unit tests check that screenshot
    /// mode leaves it alone); 0 in a Release build.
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
    /// id after the write (`idAfterSave`); a new range equal to the current one writes nothing and returns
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
        let id = Self.idAfterSave(of: event, before: current, start: start)
        fetched[eventId] = nil
        fetched[id] = event
        return id
    }

    /// The id the next reading gives `event`, just saved at `start` for this occurrence only (`before`: its facts before).
    /// 1.7: EventKit makes an occurrence of a series an item of its own then, with another `calendarItemIdentifier`; the
    /// saved object has it already, and its `occurrenceDate` stays (measured, iOS 27.2 and 27.3). Any other event keeps its
    /// item, and its id follows its start (`EventMoveRules.idAfterMove`).
    static func idAfterSave(of event: EKEvent, before: EventFacts, start: Date) -> String {
        before.recurring ? layoutId(for: event) : EventMoveRules.idAfterMove(before, writtenStart: start)
    }

    /// The test seam of `move` (E-3): writes `start` and `end` into `event` and nothing else — no trimming, no calendar, no
    /// all-day, no time zone (never `apply`). Nothing is saved.
    static func setTimes(_ event: EKEvent, start: Date, end: Date) {
        event.startDate = start
        event.endDate = end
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
    /// `source` into `copy`, and its alarms made anew (`newAlarms`; an `EKAlarm` belongs to one event). Attendees, the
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
        copy.alarms = Self.newAlarms(like: source.alarms)
    }

    /// 1.6.2: new alarms with the values of `alarms`, for another event: the date, else the offset from the start, and the
    /// place (made anew: title, position, radius) with the way in or out. Never the first event's own objects nor their
    /// `copy()`: saved with the other event, a `copy()` took the stored alarm away from the first (up to 1.6.1; measured on
    /// iOS 27.2 and 27.3). One for each, none left out: of an alarm that sends a mail or plays a sound (made on a Mac), iOS
    /// tells only the time, so the new one is a plain alert at that time.
    static func newAlarms(like alarms: [EKAlarm]?) -> [EKAlarm]? {
        alarms?.map { alarm in
            let new = alarm.absoluteDate.map { EKAlarm(absoluteDate: $0) } ?? EKAlarm(relativeOffset: alarm.relativeOffset)
            if let place = alarm.structuredLocation {
                let fresh = EKStructuredLocation(title: place.title ?? "")
                fresh.geoLocation = place.geoLocation
                fresh.radius = place.radius
                new.structuredLocation = fresh
            }
            new.proximity = alarm.proximity
            return new
        }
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

    nonisolated static func isDeclined(_ event: EKEvent) -> Bool {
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

// MARK: - Plan S's writer (1.6, docs/R1_6_CONTRACT.md §2.1, §3.14 2 4, 0m-54)

/// The step of plan S that threw (the log's ` at=`).
enum SplitStep: String {
    case save1, save2, commit
}

/// What plan S writes with: the store's batched save, its commit and its reset. The live one wraps the store
/// (`StoreSplitWriter`); the unit tests' records the calls and throws at the n-th.
protocol RepeatSplitWriting: AnyObject {
    func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws
    func commit() throws
    func reset()
}

/// The step and the error of a failed `EventKitService.runSplit` (the store has been reset).
struct SplitFailure: Error {
    let step: SplitStep
    let error: Error
}

/// The live writer of plan S: the service's store.
final class StoreSplitWriter: RepeatSplitWriting {
    private let store: EKEventStore

    init(store: EKEventStore) {
        self.store = store
    }

    func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws {
        try store.save(event, span: span, commit: commit)
    }

    func commit() throws {
        try store.commit()
    }

    func reset() {
        store.reset()
    }
}
