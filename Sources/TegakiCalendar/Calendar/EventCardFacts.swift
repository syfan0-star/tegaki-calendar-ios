import CoreLocation
import EventKit
import Foundation
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2 row D, §3.7, §3.10, 0r-14, 0r-27, 0r-63, 0r-71; role D): what an event card shows of one
/// event, read from EventKit when the card opens, for that event alone (`EventKitService.cardFacts(eventId:)`). Plain
/// values: the card views and their tests take it as it is. `EventFacts` (1.5) is not changed — the frozen
/// `EventDragControllerTests` build it memberwise — so the card's facts are this new value.
///
/// EventKit has no door to an event's attachments (D78 §8.4), so the card's "attachments" are the app's own photos, PDFs,
/// labels and handwriting; nothing of them is here.
struct EventCardFacts: Equatable {
    /// The `LayoutEvent.id` it was read for (`calendarItemIdentifier@<occurrence or start>`).
    var layoutId: String
    /// `calendarItemExternalIdentifier` (nil or empty when EventKit gives none).
    var externalId: String?
    /// `calendarItemIdentifier` (this device's id; the fallback of the card margin's key, §3.10).
    var calendarItemIdentifier: String
    /// `occurrenceDate` (the occurrence's original date and time; the start for an event that does not repeat).
    var occurrenceDate: Date?
    /// The event's own time zone; nil for a floating event (and for every all-day event).
    var timeZone: TimeZone?
    var title: String
    var allDay: Bool
    var start: Date
    /// As the layout reads it: an all-day event's end is the next day's midnight, exclusive (`LayoutEvent.end`).
    var end: Date
    var location: String?
    /// `structuredLocation?.geoLocation`, when EventKit holds coordinates.
    var coordinate: CardCoordinate?
    var notes: String?
    var url: URL?
    /// The alarms, as EventKit keeps them (relative to the start, or at a fixed time).
    var alarms: [CardAlarm]
    var calendarId: String
    var calendarTitle: String
    var colorHex: String
    /// `hasRecurrenceRules || isDetached`: an occurrence of a repeating event (the card margin's key takes the day, §3.10).
    var repeats: Bool
    /// What the 「繰り返し」 row of the sheet would show (`EventKitService.repeatNow(of:)`).
    var repeatShown: RepeatShown
    var hasAttendees: Bool
    /// `calendar.allowsContentModifications`.
    var writable: Bool
    /// The event is saved in the store (`!isNew`): only a saved event has a card margin (its external id changes when it is
    /// first saved, RP-8 (1)).
    var isSaved: Bool

    /// The page id of the event card's margin (`ec-…`, §3.10, 0r-27, 0r-71): the external id (the series' id and the
    /// occurrence's day when the event repeats); `calendarItemIdentifier` when EventKit gives no external id (that device
    /// alone then finds the margin; the other one shows it among the day's unlinked handwriting). nil before the event is
    /// saved.
    func cardPageId(deviceTimeZone: TimeZone = .current) -> String? {
        let external = (externalId ?? "").isEmpty ? calendarItemIdentifier : (externalId ?? "")
        return CardPageKey.eventCard(externalId: external, occurrenceDate: occurrenceDate ?? start, timeZone: timeZone,
                                     allDay: allDay, repeats: repeats, isSaved: isSaved, deviceTimeZone: deviceTimeZone)
    }

    /// The event's own facts as the score of its slab counts them (§3.12: the memo, its length, coordinates, a URL, the
    /// place's text). The screen adds what lies near the box (items, handwriting) and the card's margin.
    var ownScore: EventScore {
        ReliefEventNotes.ownScore(notes: notes, hasCoordinates: coordinate != nil, url: url, location: location)
    }

    // MARK: - Making

    /// The facts of `event` as EventKit holds it now (nil without a start). `calendarTitle` and `colorHex` are the
    /// calendar's (the layout's colour rule, `EventKitService.hexString`).
    @MainActor
    static func make(_ event: EKEvent) -> EventCardFacts? {
        guard let start = event.startDate else { return nil }
        let end: Date
        if event.isAllDay {
            let first = DayKey(start).startOfDay()
            end = EventKitService.exclusiveAllDayEnd(start: first, eventEnd: event.endDate ?? start)
        } else {
            end = max(event.endDate ?? start, start)
        }
        let location = event.location?.trimmingCharacters(in: .whitespacesAndNewlines)
        let notes = event.notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        let geo = event.structuredLocation?.geoLocation?.coordinate
        return EventCardFacts(
            layoutId: EventKitService.layoutId(for: event),
            externalId: event.calendarItemExternalIdentifier,
            calendarItemIdentifier: event.calendarItemIdentifier,
            occurrenceDate: event.occurrenceDate,
            timeZone: event.isAllDay ? nil : event.timeZone,
            title: (event.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            allDay: event.isAllDay,
            start: event.isAllDay ? DayKey(start).startOfDay() : start,
            end: end,
            location: (location ?? "").isEmpty ? nil : location,
            coordinate: geo.flatMap(CardCoordinate.init),
            notes: (notes ?? "").isEmpty ? nil : notes,
            url: event.url,
            alarms: (event.alarms ?? []).map(CardAlarm.init),
            calendarId: event.calendar?.calendarIdentifier ?? "",
            calendarTitle: event.calendar?.title ?? "",
            colorHex: EventKitService.hexString(from: event.calendar?.cgColor),
            repeats: event.hasRecurrenceRules || event.isDetached,
            repeatShown: EventKitService.repeatNow(of: event).shown,
            hasAttendees: !(event.attendees ?? []).isEmpty,
            writable: event.calendar?.allowsContentModifications ?? false,
            isSaved: !event.isNew
        )
    }

    /// Screenshot mode's facts of a demo event (`DemoEventBook.facts(of:)`, which EventKit never reads): its own id is its
    /// external id (a demo event is saved and does not repeat), no place, memo, URL or alarm unless `extra` gives them (the
    /// photos of the cards put a memo and a place on one demo event, role S).
    static func demo(_ facts: EventFacts, colorHex: String, calendarTitle: String, extra: DemoExtra = DemoExtra()) -> EventCardFacts {
        EventCardFacts(layoutId: facts.layoutId, externalId: facts.calendarItemIdentifier,
                       calendarItemIdentifier: facts.calendarItemIdentifier, occurrenceDate: facts.start, timeZone: nil,
                       title: facts.title, allDay: facts.allDay, start: facts.start, end: facts.end,
                       location: extra.location ?? facts.location, coordinate: extra.coordinate, notes: extra.notes ?? facts.notes,
                       url: extra.url ?? facts.url, alarms: extra.alarms, calendarId: facts.calendarId, calendarTitle: calendarTitle,
                       colorHex: colorHex, repeats: facts.recurring, repeatShown: .none, hasAttendees: facts.hasAttendees,
                       writable: facts.writable, isSaved: true)
    }

    /// What a demo event of the photos may carry beyond `EventFacts`.
    struct DemoExtra: Equatable {
        var location: String?
        var coordinate: CardCoordinate?
        var notes: String?
        var url: URL?
        var alarms: [CardAlarm] = []
    }
}

/// A place's coordinates (degrees), as plain values.
struct CardCoordinate: Equatable, Hashable {
    var latitude: Double
    var longitude: Double

    /// nil for values that are not coordinates (not finite, out of range, or EventKit's 0,0 of "no place").
    init?(latitude: Double, longitude: Double) {
        guard latitude.isFinite, longitude.isFinite, abs(latitude) <= 90, abs(longitude) <= 180,
              !(latitude == 0 && longitude == 0) else { return nil }
        self.latitude = latitude
        self.longitude = longitude
    }

    init?(_ coordinate: CLLocationCoordinate2D) {
        self.init(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    var location: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

/// One alarm of an event, as plain values: before (or after) the start, or at a fixed time.
enum CardAlarm: Equatable {
    /// Seconds from the start (negative: before it).
    case relative(TimeInterval)
    case absolute(Date)

    init(_ alarm: EKAlarm) {
        if let date = alarm.absoluteDate {
            self = .absolute(date)
        } else {
            self = .relative(alarm.relativeOffset)
        }
    }
}

// MARK: - What the EventKit loop keeps for the slabs (§3.12, 0r-19)

/// 1.8 (§2 row D, §3.12, 0r-19): what the readings of `EventKitService.events(from:to:…)` keep for the paper's slabs, with
/// no query of their own.
///
/// - The year page reads its all-day events alone (`allDayOnly`), and EventKit gives the timed ones too, which the loop
///   dropped: it now counts them by day before dropping them (`noteTimed`): how many, and up to three colours (the slab's
///   grains). No `LayoutEvent` is built for them (the paper's content type is not touched) and no `EKEvent` is kept.
/// - The week's and the day's events: the memo, its length, coordinates, a URL and the place's text are read from the
///   `EKEvent`s the loop keeps anyway (`EventKitService.fetched`), when the screen asks for the shown page's events
///   (`EventKitService.reliefFacts(layoutIds:)`), so the month's and the windows' readings do not read them for nothing.
struct ReliefEventNotes: Equatable {
    /// The year's timed events the readings noted, each occurrence once (the same layout id twice counts once, as the
    /// loop's `map` does; a joined window's pages read one by one add only what is new).
    private(set) var timed: [TimedNote] = []
    private var seen: Set<String> = []
    /// The own facts of each event the readings kept (week and day pages: the richness of their slabs, §3.12), by layout
    /// id, taken in the same loop.
    private(set) var own: [String: ReliefOwnFacts] = [:]

    /// One timed event of the year's reading: its occurrence's id, its range and its calendar's colour.
    struct TimedNote: Equatable {
        var id: String
        var start: Date
        var end: Date
        var colorHex: String
        /// The event's own score (`ownScore`: memo, coordinates, URL, place), for the day's richness.
        var ownScore: Double = 0
    }

    /// One day's timed events on the year page.
    struct YearTimedNote: Equatable {
        var count: Int = 0
        /// The colours (`#rrggbb`) of the day's first events (by start, then id), each once, at most three.
        var colors: [String] = []
        /// The day's richness: the sum of its timed events' own scores (§3.12 「豊かさ」).
        var richness: Double = 0

        static let maxColors = 3
    }

    /// Notes one timed event the year page's reading dropped (`allDayOnly`): skipped as the loop skips an event it does not
    /// show (no start, an invitation the person declined).
    @MainActor
    mutating func noteTimed(_ event: EKEvent) {
        guard let start = event.startDate, !EventKitService.isDeclined(event) else { return }
        addTimed(id: EventKitService.layoutId(for: event), start: start, end: max(event.endDate ?? start, start),
                 colorHex: EventKitService.hexString(from: event.calendar?.cgColor), ownScore: Self.ownScore(of: event).score)
    }

    /// Notes the own facts of an event the loop keeps (`map`): its slab's score and its card's margin key.
    @MainActor
    mutating func noteOwn(_ layoutId: String, _ event: EKEvent) {
        own[layoutId] = ReliefOwnFacts(event)
    }

    /// The pure part of `noteOwn`.
    mutating func addOwn(_ layoutId: String, _ facts: ReliefOwnFacts) {
        own[layoutId] = facts
    }

    /// The pure part of `noteTimed`.
    mutating func addTimed(id: String, start: Date, end: Date, colorHex: String, ownScore: Double = 0) {
        guard seen.insert(id).inserted else { return }
        timed.append(TimedNote(id: id, start: start, end: max(end, start), colorHex: colorHex, ownScore: ownScore))
    }

    /// The notes of a later reading added to these (the joined window reads its pages one by one, `keepingEarlier`).
    mutating func merge(_ other: ReliefEventNotes) {
        for note in other.timed {
            addTimed(id: note.id, start: note.start, end: note.end, colorHex: note.colorHex, ownScore: note.ownScore)
        }
        own.merge(other.own) { _, found in found }
    }

    /// The year's timed events by day, as `DayContents` counts a day's events: on every day an event touches (`[start,
    /// end)`; at least its start's day), at most 400 days for one event. Colours by start, then id.
    func yearTimed(calendar: Calendar = DayKey.deviceCalendar) -> [DayKey: YearTimedNote] {
        var out: [DayKey: YearTimedNote] = [:]
        let ordered = timed.sorted { a, b in a.start != b.start ? a.start < b.start : a.id < b.id }
        for note in ordered {
            for day in Self.days(of: note, calendar: calendar) {
                var entry = out[day] ?? YearTimedNote()
                entry.count += 1
                entry.richness += note.ownScore
                if entry.colors.count < YearTimedNote.maxColors, !entry.colors.contains(note.colorHex) {
                    entry.colors.append(note.colorHex)
                }
                out[day] = entry
            }
        }
        return out
    }

    /// The days an event touches: its start's day, then each next day whose start is before the event's end.
    static func days(of note: TimedNote, calendar: Calendar = DayKey.deviceCalendar) -> [DayKey] {
        let first = DayKey(note.start, calendar: calendar)
        var out = [first]
        var day = first.adding(days: 1)
        while out.count < 400, day.startOfDay(in: calendar) < note.end {
            out.append(day)
            day = day.adding(days: 1)
        }
        return out
    }

    /// Screenshot mode's notes of the demo events (EventKit is never asked): the timed ones of `events`, as the year's
    /// reading notes them.
    static func demo(_ events: [LayoutEvent]) -> ReliefEventNotes {
        var notes = ReliefEventNotes()
        for event in events where !event.allDay {
            notes.addTimed(id: event.id, start: event.start, end: event.end, colorHex: event.colorHex)
        }
        return notes
    }

    /// The event's own facts as its slab's score counts them (§3.12, `EventScore`): the memo's length in characters
    /// (white space at both ends left out), coordinates, a URL, the place's text (not empty after trimming).
    static func ownScore(notes: String?, hasCoordinates: Bool, url: URL?, location: String?) -> EventScore {
        let memo = notes?.trimmingCharacters(in: .whitespacesAndNewlines)
        let place = location?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return EventScore(memoLength: EventScore.memoLength(memo), hasCoordinates: hasCoordinates, hasURL: url != nil,
                          hasLocationText: !place.isEmpty)
    }

    /// `ownScore` of an `EKEvent`.
    @MainActor
    static func ownScore(of event: EKEvent) -> EventScore {
        ownScore(notes: event.notes, hasCoordinates: event.structuredLocation?.geoLocation.flatMap { CardCoordinate($0.coordinate) } != nil,
                 url: event.url, location: event.location)
    }
}

/// 1.8 (§3.12): one week or day event's own part of its slab's score, and the page id of its card's margin (whose
/// handwriting counts +1). Plain values.
struct ReliefOwnFacts: Equatable {
    var score: EventScore
    /// `ec-…` (nil before the event is saved).
    var cardPageId: String?

    init(score: EventScore, cardPageId: String?) {
        self.score = score
        self.cardPageId = cardPageId
    }

    @MainActor
    init(_ event: EKEvent) {
        score = ReliefEventNotes.ownScore(of: event)
        let external = (event.calendarItemExternalIdentifier ?? "").isEmpty
            ? event.calendarItemIdentifier : (event.calendarItemExternalIdentifier ?? "")
        let start = event.startDate ?? Date(timeIntervalSince1970: 0)
        cardPageId = CardPageKey.eventCard(externalId: external, occurrenceDate: event.occurrenceDate ?? start,
                                           timeZone: event.isAllDay ? nil : event.timeZone, allDay: event.isAllDay,
                                           repeats: event.hasRecurrenceRules || event.isDetached, isSaved: !event.isNew,
                                           deviceTimeZone: .current)
    }
}

// MARK: - The service and the model

extension EventKitService {
    /// 1.8 (§3.7, 0r-14): the card's facts of the event `eventId`, read anew from the store for this event alone
    /// (`facts(eventId:)`, which puts the fresh object in place of the fetched one); the fetched object when it can no
    /// longer be found anew (the card still shows what the page showed). nil without read access or when neither has it.
    func cardFacts(eventId: String) -> EventCardFacts? {
        guard accessState.canRead else { return nil }
        _ = facts(eventId: eventId)
        return event(withLayoutId: eventId).flatMap(EventCardFacts.make)
    }

    /// 1.8 (§3.12, 0r-19): the own facts of the fetched events `layoutIds` (those the screen shows on a week or day page)
    /// as their slabs count them, kept by the readings' loop (`reliefNotes.own`); an id the readings did not keep is left
    /// out (no query).
    func reliefFacts(layoutIds: [String]) -> [String: ReliefOwnFacts] {
        var out: [String: ReliefOwnFacts] = [:]
        for id in layoutIds {
            if let facts = reliefNotes.own[id] { out[id] = facts }
        }
        return out
    }
}
