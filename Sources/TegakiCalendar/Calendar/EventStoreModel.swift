import Combine
import EventKit
import Foundation
import Layout

/// A snapshot of one loaded event for the sheets (contract §5, M3b §4.1).
struct EventDetail: Identifiable, Equatable {
    var id: String
    /// The event's own title (may be empty; the layout shows 「（無題）」 for it).
    var title: String
    var allDay: Bool
    var start: Date
    /// All-day: exclusive next midnight (same as `LayoutEvent`).
    var end: Date
    var calendarId: String
    var calendarTitle: String
    var colorHex: String
    var location: String?
    var notes: String?
    var url: URL?
    /// `hasRecurrenceRules || isDetached` (DESIGN §4.6).
    var isRecurring: Bool
    /// `calendar.allowsContentModifications`.
    var isEditable: Bool
}

/// The screen's view of the calendar (contract §5): permission status, the events of the shown
/// page (normalised), the calendars and which of them the person hid; since M3b also the calendar
/// options for the sheets and the settings, the default calendar, and the writes.
///
/// Reloads when EventKit reports a change (`.EKEventStoreChanged`, debounced 1 s — DESIGN §4.2).
@MainActor
final class EventStoreModel: ObservableObject {
    typealias AccessStatus = EventKitService.AccessState

    @Published private(set) var status: AccessStatus
    @Published private(set) var events: [LayoutEvent] = []
    @Published private(set) var calendars: [EKCalendar] = []
    /// 1.3 (wave C, the lead's decision C3-m8): moves on at the end of every `reload()` (whatever way it ends), so the
    /// screen's joined path reads the events of its window again (`SpanSession.reloadEvents`) after a change of the
    /// calendar, a calendar shown or hidden, a permission change or a write; the screen remembers the value after
    /// opening a window, so the `load` of the opening does not read them twice.
    @Published private(set) var revision = 0
    /// Calendars the person turned off (persisted in UserDefaults). Changing it reloads the page.
    @Published var hiddenCalendarIds: Set<String> {
        didSet {
            guard hiddenCalendarIds != oldValue else { return }
            defaults.set(Array(hiddenCalendarIds).sorted(), forKey: Self.hiddenKey)
            reload()
        }
    }
    /// The page whose events are loaded (`PageNavigation.dayRange(kind, focus:, weekStart:)`).
    private(set) var kind: PageKind?
    private(set) var focus: DayKey?
    /// 1.2 (§10.5): the week start of the page: the days of a week page and of a month grid follow it.
    private(set) var weekStart: WeekStart = .monday

    let service: EventKitService
    private let defaults: UserDefaults
    private var cancellables: Set<AnyCancellable> = []
    /// CI screenshot mode (`ScreenshotMode`): demo events instead of EventKit, no permission request.
    private let screenshot: Bool
    /// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.10, §5.5, 0i-24, E-6): screenshot mode's writable demo (`DemoEventBook`), with
    /// `--screenshot-event-writes` only; nil otherwise and always outside screenshot mode. With it
    /// the two readings of screenshot mode (`reload()` and `events(from:to:allDayOnly:)`) read the book, and the finger's
    /// writes and `delete` write it; EventKit is never asked. Without it screenshot mode is 1.4.4's: the demo month, and
    /// writes that do nothing.
    private var demoBook: DemoEventBook?
    /// 1.8 (role S; int3): what the cards read beside the page (`eventsForCard(from:to:)`), by their days, until the page is read
    /// again; empty until a card asks for days the page does not hold.
    private var cardEvents: [Range<DayKey>: [LayoutEvent]] = [:]
    /// 1.8 (§3.10): which events' margins have an event on another day (`movedEventPages`), until the page is read again.
    private let marginSearch = EventMarginSearch()
    /// How many times a card's days were read from the calendar (the tests).
    private(set) var cardReadings = 0

    static let hiddenKey = AppSettings.hiddenCalendarIdsKey
    /// The demo calendar new events go to in screenshot mode (a plain constant: tests read it too).
    nonisolated static let demoDefaultCalendarId = "demo-personal"

    /// - Parameter service: the EventKit wrapper; nil = a fresh one (made here, on the main actor,
    ///   because a default argument expression is not actor-isolated).
    /// - Parameter screenshot: 1.3 (the lead's decision 8 of wave C1, docs/M7C.md): the process's screenshot mode by
    ///   default, as in 1.2.3; the unit tests pass true to read the demo month (`ScreenshotMode.current` is fixed by the
    ///   launch arguments) and false for the host's own calendar access.
    /// - Parameter demoBook: 1.5 (§5.5): screenshot mode's writable demo; nil (the default) = the launch's
    ///   (`DemoEventBook.atLaunch`: with `--screenshot-event-writes` only). The unit tests pass one.
    ///   Ignored outside screenshot mode.
    init(service: EventKitService? = nil, defaults: UserDefaults = .standard, screenshot: Bool = ScreenshotMode.isActive,
         demoBook: DemoEventBook? = nil) {
        let service = service ?? EventKitService()
        self.service = service
        self.defaults = defaults
        self.screenshot = screenshot
        self.demoBook = screenshot ? (demoBook ?? DemoEventBook.atLaunch(ScreenshotMode.current)) : nil
        status = screenshot ? .fullAccess : service.accessState
        if !screenshot, let stored = defaults.array(forKey: Self.hiddenKey) as? [String] {
            hiddenCalendarIds = Set(stored)
        } else {
            hiddenCalendarIds = []
        }

        NotificationCenter.default.publisher(for: .EKEventStoreChanged, object: nil)
            .debounce(for: .seconds(1), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.reload()
            }
            .store(in: &cancellables)
        // 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.14 3, 0m-49): after plan S failed in one of its writes the service has reset
        // its store (every object it read is then invalid) and asks for a reload: the calendars, the shown page and the
        // fetched events are read anew (`update` itself does not reload when it throws, F-11).
        service.onStoreReset = { [weak self] in self?.reload() }
    }

    // MARK: - Permission

    /// Asks for full access (after the onboarding explanation, DESIGN §4.1), then loads.
    func requestAccess() async {
        guard !screenshot else { return }
        await service.requestAccess()
        status = service.accessState
        reload()
    }

    /// Re-reads the permission (e.g. after the Settings app) and reloads if it changed.
    func refreshStatus() {
        guard !screenshot else { return }
        service.refreshAccessState()
        if status != service.accessState {
            status = service.accessState
            reload()
        }
    }

    // MARK: - Loading

    /// Loads the events of the page `(kind, focus)` from the visible calendars: one day, the week's
    /// 7 days, the month grid's 42 days, or the year's 365 / 366 days (all-day events only). The days
    /// of the week and the month are those of `weekStart` (1.2, D15: the screen always passes it).
    func load(kind: PageKind, focus: DayKey, weekStart: WeekStart) {
        self.kind = kind
        self.focus = focus
        self.weekStart = weekStart
        reload()
    }

    /// Re-fetches the current page (after a change notification, a permission change, a calendar
    /// being hidden/shown, or one of the writes below).
    func reload() {
        cardEvents = [:] // 1.8: the cards read their days again
        marginSearch.forget()
        defer { revision &+= 1 }
        guard status.canRead, let kind = kind, let focus = focus else {
            events = []
            calendars = []
            return
        }
        if screenshot {
            // 1.5: the writable demo, when there is one (its events are the launch's demo month, as written since).
            if let demoBook {
                events = demoBook.events
                calendars = []
                return
            }
            // The demo month whatever the range; the engines keep what overlaps the page.
            let month = ScreenshotMode.current?.month ?? YearMonth(year: focus.year, month: focus.month)
            events = ScreenshotMode.demoEvents(for: month)
            calendars = []
            return
        }
        let all = service.calendars
        calendars = all
        if defaults.object(forKey: Self.hiddenKey) == nil {
            // First time with access: hide holiday and birthday calendars (DESIGN §4.3). Setting the
            // property persists it and calls `reload()` again, so stop here.
            let initial = service.defaultHiddenCalendarIds()
            if !initial.isEmpty {
                hiddenCalendarIds = initial
                return
            }
            defaults.set([String](), forKey: Self.hiddenKey)
        }
        let visible = all.filter { !hiddenCalendarIds.contains($0.calendarIdentifier) }
        let range = PageNavigation.dayRange(kind, focus: focus, weekStart: weekStart)
        events = service.events(from: range.start, to: range.end, calendars: visible, allDayOnly: kind == .year)
    }

    /// 1.3 (docs/M7C_CONTRACT.md §3.8; wave C §7.4): the events of the days [start, end) of one page of a joined window
    /// (`SpanSession.eventSource`; the session cuts the queries under four years): from the visible calendars, nothing
    /// without read access, and in screenshot mode the demo month's events that touch the days. The EKEvents stay
    /// known next to the shown page's (`EventKitService.events(…, keepingEarlier: true)`), so the event of any page of
    /// the window opens in the sheet and can be edited. The shown page's own `events` and `load` are not touched.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §3.9, §5.5, 0g-24): `allDayOnly` (false by default: 1.3's answer, so the frozen
    /// EventStoreModelSpanTests read what they read) keeps the all-day events alone, as the one-page year reads them
    /// (`reload`'s `allDayOnly: kind == .year`): EventKit is asked with it (`EventKitService.events(…, allDayOnly:,
    /// keepingEarlier: true)`, so a window of five to seven years keeps no timed EKEvent it never shows), and screenshot
    /// mode's demo events are cut to the all-day ones too. The window of years asks for it (`ScreenPaths.yearEventSource`).
    func events(from start: DayKey, to end: DayKey, allDayOnly: Bool = false) -> [LayoutEvent] {
        events(from: start, to: end, allDayOnly: allDayOnly, noting: true)
    }

    private func events(from start: DayKey, to end: DayKey, allDayOnly: Bool, noting: Bool) -> [LayoutEvent] {
        guard status.canRead else { return [] }
        if screenshot {
            // 1.5: the writable demo, when there is one (the window shows what the finger wrote, §3.10).
            if let demoBook {
                return demoBook.events(from: start, to: end, allDayOnly: allDayOnly)
            }
            let month = ScreenshotMode.current?.month ?? YearMonth(year: start.year, month: start.month)
            let from = start.startOfDay()
            let until = end.startOfDay()
            return ScreenshotMode.demoEvents(for: month).filter { $0.start < until && $0.end > from && (!allDayOnly || $0.allDay) }
        }
        let visible = service.calendars.filter { !hiddenCalendarIds.contains($0.calendarIdentifier) }
        return service.events(from: start, to: end, calendars: visible, allDayOnly: allDayOnly, keepingEarlier: true, noting: noting)
    }

    /// 1.8 (§3.6, §3.12; role S): the events of `day` for its card opened on the year page, whose own events are the all-day ones
    /// only.
    func eventsForCard(on day: DayKey) -> [LayoutEvent] {
        eventsForCard(from: day, to: day.adding(days: 1))
    }

    /// 1.8 (§3.6, §3.9; int3): the events of the days [start, end) for a card, when the page does not hold them. The calendar is
    /// asked once and what it said is kept until the page is read again (EventKit answers on the main actor: a card asks as its face
    /// is made and as it reads the page of the other form); a day of a week read already is taken from that week. 「編集」 on one of
    /// them finds it (`layoutEvent(id:among:)`), and the paper's slabs are not counted from it.
    func eventsForCard(from start: DayKey, to end: DayKey) -> [LayoutEvent] {
        let days = start..<max(end, start.adding(days: 1))
        if let read = cardEvents[days] { return read }
        if let wider = cardEvents.first(where: { $0.key.lowerBound <= days.lowerBound && $0.key.upperBound >= days.upperBound }) {
            let from = days.lowerBound.startOfDay(), until = days.upperBound.startOfDay()
            return wider.value.filter { $0.overlaps(from, until) }
        }
        cardReadings += 1
        let read = events(from: start, to: end, allDayOnly: false, noting: false)
        cardEvents[days] = read
        return read
    }

    // MARK: - Calendars (settings, sheets)

    func isHidden(_ calendar: EKCalendar) -> Bool {
        hiddenCalendarIds.contains(calendar.calendarIdentifier)
    }

    func isHidden(calendarId: String) -> Bool {
        hiddenCalendarIds.contains(calendarId)
    }

    func setHidden(_ hidden: Bool, calendar: EKCalendar) {
        setHidden(hidden, calendarId: calendar.calendarIdentifier)
    }

    func setHidden(_ hidden: Bool, calendarId: String) {
        if hidden {
            hiddenCalendarIds.insert(calendarId)
        } else {
            hiddenCalendarIds.remove(calendarId)
        }
    }

    /// Every calendar as the settings screen and the sheets show it (grouping by `sourceTitle` is the
    /// screen's job). Screenshot mode: the four demo calendars, all writable, source 「見本」.
    var calendarOptions: [CalendarOption] {
        if screenshot {
            let demo = ScreenshotMode.calendarOptions
            return ScreenshotMode.calendarShot?.options(demo) ?? demo
        }
        return calendars.map {
            var option = CalendarOption(calendar: $0)
            option.isHidden = isHidden($0) // 1.8
            return option
        }
    }

    /// The calendars new events can go to.
    var writableCalendarOptions: [CalendarOption] {
        calendarOptions.filter { $0.acceptsNewEvents }
    }

    /// Where a new event goes: `AppSettings.defaultCalendarId` when it is still writable, else the
    /// store's default for new events (`service.calendarForNewEvents(preferredId: nil)`); nil without
    /// any writable calendar. Screenshot mode: "demo-personal".
    var defaultCalendarId: String? {
        if screenshot { return Self.demoDefaultCalendarId }
        let writable = writableCalendarOptions
        if let stored = AppSettings.defaultCalendarId, writable.contains(where: { $0.id == stored }) {
            return stored
        }
        return service.calendarForNewEvents(preferredId: nil)?.calendarIdentifier
    }

    /// Remembers the calendar new events go to (UserDefaults; not in screenshot mode).
    func setDefaultCalendarId(_ id: String?) {
        guard !screenshot else { return }
        AppSettings.defaultCalendarId = id
        objectWillChange.send()
    }

    // MARK: - Writes (M3b contract §4.1)

    /// Creates the event, then reloads the page without waiting for `EKEventStoreChanged`.
    /// Screenshot mode: does nothing and succeeds.
    func create(_ draft: EventDraft) throws {
        guard !screenshot else { return }
        EventKitService.noteWriteEntry()
        try service.create(draft)
        reload()
    }

    /// 1.7: a draft that moves the event to another calendar goes `EventKitService.updateMoving`'s way, every other draft
    /// 1.6's. In screenshot mode with the writable demo the save is written there (the UI tests of the row 「カレンダー」; no
    /// demo event has occurrences, so `span` does not matter); without it, nothing, as before.
    func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {
        guard !screenshot else {
            guard demoBook != nil else { return }
            try demoBook?.update(eventId: eventId, with: draft)
            reload()
            return
        }
        if status.canRead { try readAgainBeforeWrite(eventId: eventId) }
        EventKitService.noteWriteEntry()
        if draft.calendarMove == .keep {
            try service.update(eventId: eventId, with: draft, span: span)
        } else {
            try service.updateMoving(eventId: eventId, with: draft, span: span)
        }
        reload()
    }

    /// 1.5: in screenshot mode with the writable demo, removes the demo event (the menu's 「削除」 and the undo of a duplicate
    /// in the UI tests; `span` does not matter there: no demo event recurs) and reloads; without it, nothing, as before.
    func delete(eventId: String, span: EventSpan) throws {
        guard !screenshot else {
            guard demoBook != nil else { return }
            try demoBook?.delete(eventId: eventId)
            reload()
            return
        }
        if status.canRead { try readAgainBeforeWrite(eventId: eventId) }
        EventKitService.noteWriteEntry()
        try service.delete(eventId: eventId, span: span)
        reload()
    }

    // MARK: - The finger's writes (1.5, docs/R1_5_CONTRACT.md §2.1, §3.9–§3.11, §4.3)

    /// The facts of the event read anew before it is lifted (`EventKitService.facts(eventId:)`). Screenshot mode: the demo
    /// book's, else the loaded demo event's (every demo event is writable, as `isEditable` says); EventKit is never asked.
    func facts(eventId: String) -> EventFacts? {
        guard screenshot else { return service.facts(eventId: eventId) }
        if let demoBook { return demoBook.facts(eventId: eventId) }
        return events.first { $0.id == eventId }.map(DemoEventBook.facts(of:))
    }

    // MARK: - The relief and the cards (1.8, docs/R1_8_CONTRACT.md §2 row D, §3.7, §3.12)

    /// What the last readings noted for the paper's slabs (`EventKitService.reliefNotes`: the year's timed events, counted in
    /// the same loop with no query of their own). Screenshot mode: the loaded demo events' timed ones (EventKit is never
    /// asked).
    var reliefNotes: ReliefEventNotes {
        guard screenshot else { return service.reliefNotes }
        return ReliefEventNotes.demo(demoBook?.events ?? events)
    }

    /// The own facts (memo, coordinates, URL, place, the card margin's page id; §3.12) of the shown events `layoutIds`, from
    /// the EKEvents the readings kept (`EventKitService.reliefFacts`, no query). Screenshot mode: the demo facts' (no
    /// coordinates).
    func reliefFacts(layoutIds: [String]) -> [String: ReliefOwnFacts] {
        guard screenshot else { return service.reliefFacts(layoutIds: layoutIds) }
        var out: [String: ReliefOwnFacts] = [:]
        for id in layoutIds {
            guard let card = cardFacts(eventId: id) else { continue }
            out[id] = ReliefOwnFacts(score: card.ownScore, cardPageId: card.cardPageId())
        }
        return out
    }

    /// The event card's facts of `eventId` (§3.7, 0r-14): read anew for this event alone when the card opens
    /// (`EventKitService.cardFacts`). Screenshot mode: the demo event's (`EventCardFacts.demo`); EventKit is never asked.
    func cardFacts(eventId: String) -> EventCardFacts? {
        guard screenshot else { return service.cardFacts(eventId: eventId) }
        guard let facts = facts(eventId: eventId) else { return nil }
        let shown = (demoBook?.events ?? events).first { $0.id == eventId }
        return EventCardFacts.demo(facts, colorHex: shown?.colorHex ?? "#3b82f6",
                                   calendarTitle: ScreenshotMode.calendarTitle(forCalendarId: facts.calendarId),
                                   extra: ScreenshotMode.cardExtra(eventId: eventId))
    }

    /// Of the events' margins `pageIds` that no event of `day` has, those whose event is on another day: it was moved, and its card
    /// there shows the handwriting (§3.10; `EventCardKeys`). None without read access (nothing is known: every margin shows as
    /// unlinked). Screenshot mode: the demo events'; EventKit is never asked.
    func movedEventPages(_ pageIds: Set<String>, from day: DayKey, stop: CardReadStop) async -> Set<String> {
        guard !screenshot else {
            return pageIds.intersection((demoBook?.events ?? events).compactMap { cardFacts(eventId: $0.id)?.cardPageId() })
        }
        guard status.canRead else { return [] }
        return await marginSearch.moved(pageIds, from: day, hidden: hiddenCalendarIds, stop: stop)
    }

    /// The finger's move and handle, always for this occurrence (`EventKitService.move`, 0i-56), then a reload without
    /// waiting for `EKEventStoreChanged` (as `update`). Returns the id after the write. Screenshot mode writes the demo book
    /// (whose ids follow the start as EventKit's do, `DemoEventBook.move`) and never EventKit; without the book it does
    /// nothing and returns `eventId`, as `create` does.
    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String {
        guard !screenshot else {
            guard demoBook != nil else { return eventId }
            let id = try demoBook?.move(eventId: eventId, expected: expected, start: start, end: end) ?? eventId
            reload()
            return id
        }
        let id = try service.move(eventId: eventId, expected: expected, start: start, end: end)
        reload()
        return id
    }

    /// 「複製」 (`EventKitService.duplicate`), then a reload. Returns the copy's id and the values written. Screenshot mode
    /// adds a copy to the demo book (`DemoEventBook.copyId`); without the book it does nothing and answers the event itself
    /// (its id and facts), or `.eventNotFound` when it is not loaded.
    func duplicate(eventId: String) throws -> (id: String, written: EventFacts) {
        guard !screenshot else {
            guard var book = demoBook else {
                guard let facts = facts(eventId: eventId) else { throw EventWriteError.eventNotFound }
                return (eventId, facts)
            }
            let copy = try book.duplicate(eventId: eventId)
            demoBook = book
            reload()
            return copy
        }
        let copy = try service.duplicate(eventId: eventId)
        reload()
        return copy
    }

    /// Finding an event again by its exact id near `near` (`EventKitService.find(id:near:)`; the undo and the selection).
    /// Screenshot mode: in the demo book, else among the loaded demo events, with the same rule (`DemoEventBook.find`).
    func find(id: String, near: Date) -> EventFacts? {
        guard screenshot else { return service.find(id: id, near: near) }
        if let demoBook { return demoBook.find(id: id, near: near) }
        return DemoEventBook(events: events).find(id: id, near: near)
    }

    /// 1.5 (§5.6): the writable demo's events as `events.state` reads them out for the UI tests (`DemoEventBook.stateText`);
    /// nil without the book (normal use and every other screenshot, the photos of `--screenshot-drag` alone included), so
    /// in a launch it is non-nil exactly when `ScreenshotMode.current?.eventWrites` is true (the unit tests pass a book).
    var demoEventState: String? {
        demoBook?.stateText
    }

    /// 1.5 (§5.5): the writable demo, for the tests; nil without it.
    var demoEventBook: DemoEventBook? {
        demoBook
    }

    func isRecurring(eventId: String) -> Bool {
        screenshot ? ScreenshotMode.calendarShot?.isRecurring(eventId: eventId) ?? false : service.isRecurring(eventId: eventId)
    }

    /// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.1 1, §3.9, §3.11, §3.12; 0m-5): the repeat of the event `eventId` as its sheet
    /// opens — what the 「繰り返し」 row shows and whether it may change (`EventKitService.repeatNow(eventId:)`) — and the log
    /// line `event repeat open …` (`EventRepeatLog.opened`, written here alone; the service's own reading writes nothing,
    /// so its check before writing never adds an `open` line). `openEdit` is the only caller: one line per opened sheet.
    /// Screenshot mode never asks EventKit: no demo event repeats (`RepeatNow()`), but under `--screenshot-repeat
    /// edit-custom` the edit sheet's event shows 「カスタム」, open (`ScreenshotMode.repeatNow`; the demo book is not changed), and
    /// under 1.7's `--screenshot-calendar repeating|invited` it repeats or is an invitation (`ScreenshotMode.CalendarShot`).
    func repeatNow(eventId: String) -> RepeatNow {
        let now = screenshot
            ? ScreenshotMode.calendarShot?.repeatNow(eventId: eventId) ?? ScreenshotMode.repeatNow(ScreenshotMode.current, eventId: eventId)
            : service.repeatNow(eventId: eventId)
        EventRepeatLog.opened(now)
        return now
    }

    /// Screenshot mode: every demo event is editable (1.7: but the edit sheet's under `--screenshot-calendar read-only`).
    func isEditable(eventId: String) -> Bool {
        screenshot ? ScreenshotMode.calendarShot?.isEditable(eventId: eventId) ?? true : service.isEditable(eventId: eventId)
    }

    // MARK: - Details

    /// The loaded event with this id (an all-day bar's or a timed chip's `eventId`).
    func layoutEvent(id: String) -> LayoutEvent? {
        events.first { $0.id == id }
    }

    /// 1.3: `layoutEvent(id:)`, else the event among `others` (the joined window's pages, wave C §7.4).
    func layoutEvent(id: String, among others: [LayoutEvent]) -> LayoutEvent? {
        layoutEvent(id: id) ?? others.first { $0.id == id }
            ?? cardEvents.values.lazy.compactMap { $0.first { $0.id == id } }.first // 1.8: a year's day card's
    }

    /// Loaded events that touch `day` (all-day events spanning it included), in layout order.
    func events(on day: DayKey) -> [LayoutEvent] {
        let dayStart = day.startOfDay()
        let dayEnd = day.adding(days: 1).startOfDay()
        return events.filter { $0.start < dayEnd && $0.end > dayStart }
    }

    /// A snapshot of the event for the sheets; nil when it is no longer loaded. 1.3 (wave C §7.4): an event of
    /// another page of the joined window is found in `others` (the default, none, is 1.2.3's lookup).
    func detail(forEventId id: String, among others: [LayoutEvent] = []) -> EventDetail? {
        guard let layoutEvent = layoutEvent(id: id, among: others) else { return nil }
        let ekEvent = service.event(withLayoutId: id)
        let location = ekEvent?.location?.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = ekEvent?.notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        // The sheet edits the event's own title: an untitled event stays empty there, not 「（無題）」.
        let title = ekEvent.map { ($0.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines) } ?? layoutEvent.title
        let calendarTitle: String
        if let ekTitle = ekEvent?.calendar?.title {
            calendarTitle = ekTitle
        } else if screenshot {
            calendarTitle = ScreenshotMode.calendarTitle(forCalendarId: layoutEvent.calendarId)
        } else {
            calendarTitle = ""
        }
        return EventDetail(
            id: id,
            title: title,
            allDay: layoutEvent.allDay,
            start: layoutEvent.start,
            end: layoutEvent.end,
            calendarId: layoutEvent.calendarId,
            calendarTitle: calendarTitle,
            colorHex: layoutEvent.colorHex,
            location: (location ?? "").isEmpty ? nil : location,
            notes: (notes ?? "").isEmpty ? nil : notes,
            url: ekEvent?.url,
            isRecurring: isRecurring(eventId: id),
            isEditable: isEditable(eventId: id)
        )
    }
}
