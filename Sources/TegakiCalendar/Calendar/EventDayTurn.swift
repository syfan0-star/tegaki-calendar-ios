import EventKit
import Foundation
import Layout

/// 1.7: the save of a repeating event that turns between timed and all-day (`EventKitService.turnWrite`). Measured on simulators
/// (local calendars, iOS 27.2 and 27.3): when the save that takes occurrences out of a series also turns them, EventKit reads
/// their day **in UTC**. In Tokyo one occurrence alone becomes two days long, and with 「以降すべて」 the opened day has both
/// events while another occurrence is gone.
/// - 「この回だけ」: a save of the title alone takes the occurrence out rightly everywhere; then the sheet's fields go to it.
/// - 「以降すべて」: EventKit's own save first, not committed, and a look at what it would store (`isAsAsked`). As it was asked: it is
///   committed, as in 1.6.1. If not, it is taken back and written as a new repeat is (plan S), with the repeat the series has
///   (`ownRepeat`). Where that is not right either (a later occurrence changed or deleted on its own, a repeat that is not one of the
///   sheet's), nothing is written and the sheet says so (`EventWriteError.repeatFutureBlocked`).
enum EventDayTurn {
    /// Whether a save goes this way. A new repeat (plan S) and one occurrence that was taken out before stay as they were.
    static func turns(edit: RepeatEdit, recurring: Bool, detached: Bool, span: EventSpan, wasAllDay: Bool, allDay: Bool) -> Bool {
        edit == .keep && recurring && wasAllDay != allDay && (span == .futureEvents || !detached)
    }

    // MARK: The look

    /// An event of the calendar, as values (the objects change with the save).
    struct Seen {
        /// The series' name (`EventKitService.seriesName`), and whether it was changed on its own.
        var series: String
        var changed: Bool
        /// Whether the end of its series is wrong when EventKit turns it without its being opened (`endSlips`).
        var slips: Bool
        var allDay: Bool
        /// Where the series has it (`occurrenceDate`), and where it is.
        var place: Date
        var start: Date
        /// The day of `start` on this device.
        var day: DayKey
        /// An all-day one's days after `day`, a timed one's minute of `start`.
        var size: Int
        /// The item it belongs to (`calendarItemIdentifier`).
        var item = ""

        var key: Key { Key(day: day, allDay: allDay, size: size) }
    }

    struct Key: Hashable {
        var day: DayKey
        var allDay: Bool
        var size: Int
    }

    /// Whether `one` is `opened` or a later occurrence of its series that was not changed on its own.
    static func turnsToo(_ one: Seen, with opened: Seen) -> Bool {
        one.series == opened.series && (one.changed ? one.place == opened.place : one.place >= opened.place)
    }

    /// Whether `after` is what was asked: the opened occurrence and the later ones (`turnsToo`) are as `asked` is, as many days on
    /// as it is; everything before them is as it was; whatever else comes after them (changed on its own, or split off before) is there
    /// once, on its day or as many days on, and one changed on its own that is already of the asked kind has its own time and length
    /// there (EventKit moved one of 9:00 to 18:00 in Tokyo). Days from `limit` on are not looked at.
    static func isAsAsked(before: [Seen], after: [Seen], opened: Seen, asked: Key, limit: DayKey) -> Bool {
        let days = asked.day.dayNumber - opened.day.dayNumber
        let mine = before.filter { turnsToo($0, with: opened) }, others = before.filter { !turnsToo($0, with: opened) }
        var left = Dictionary(after.filter { $0.day < limit }.map { ($0.key, 1) }, uniquingKeysWith: +)
        let turned = mine.map { Key(day: $0.day.adding(days: days), allDay: asked.allDay, size: asked.size) }
        for key in others.filter({ $0.start < opened.start }).map(\.key) + turned where key.day < limit {
            guard let count = left[key], count > 0 else { return false }
            left[key] = count - 1
        }
        var own = left
        for one in others where one.changed && one.allDay == asked.allDay && one.start >= opened.start && one.day < limit {
            let moved = Key(day: one.day.adding(days: days), allDay: one.allDay, size: one.size)
            guard let key = [one.key, moved].first(where: { own[$0, default: 0] > 0 }) else { return false }
            own[key, default: 0] -= 1
        }
        let rest = left.flatMap { Array(repeating: $0.key.day, count: $0.value) }.sorted()
        let expected = others.filter { $0.start >= opened.start && $0.day < limit }.map(\.day).sorted()
        return rest.count == expected.count && zip(rest, expected).allSatisfy { $0 == $1 || $0 == $1.adding(days: days) }
    }

    /// Whether the series began before `opened`, so that a split there leaves an earlier part with an end of its own: by its first day
    /// (`start`; the item keeps it when the ones before `opened` were deleted), or by one that is there. One changed on its own with
    /// none left before it is looked at as the item's first one instead, which is stricter (`willStay`).
    static func hasEarlier(_ opened: Seen, start: Date?, before: [Seen], device: Calendar) -> Bool {
        if !opened.changed, let start, DayKey(start, calendar: device) < DayKey(opened.place, calendar: device) { return true }
        return before.contains { $0.series == opened.series && $0.place < opened.place }
    }

    /// An all-day occurrence that a reading before the commit shows after its series' end: EventKit keeps the days of such a series, and
    /// so the end it gives one, in UTC, and after the commit it is gone. In Tokyo that can be the last one of the earlier part.
    static func isPastEnd(place: Date, end: Date?, device: Calendar) -> Bool {
        end.map { place.addingTimeInterval(TimeInterval(device.timeZone.secondsFromGMT(for: place))) > $0 } ?? false
    }

    /// The ends that EventKit leaves wrong when it turns a series: an all-day one's count (one short, or one over), and the last day of
    /// a timed one that comes every day, or on several weekdays, where that day ends on the next one in UTC (one day over).
    static func endSlips(_ rule: EKRecurrenceRule?, allDay: Bool, device: Calendar) -> Bool {
        guard let rule, let end = rule.recurrenceEnd else { return false }
        guard !allDay else { return end.occurrenceCount > 0 }
        guard let last = end.endDate, rule.frequency == .daily || (rule.daysOfTheWeek ?? []).count > 1 else { return false }
        return DayKey(last, calendar: EventRepeat.utcCalendar) > DayKey(last, calendar: device)
    }

    /// Whether the store will say after the commit what a reading says before it (measured where it does not):
    /// - The first occurrence of an item, changed on its own: the others get another time, day or length than a reading shows, and one that
    ///   was deleted, or changed on its own too, is there again. Only one that goes back to all-day, where its all-day series has it, is
    ///   sure, when there is none of those (`whole`).
    /// - A timed series without a time zone (`zone`) loses the last one before `opened` (`later`: `hasEarlier`) with a count; an all-day one
    ///   with a count has the opened day twice when `opened` was changed on its own and the device was east of UTC at its first one
    ///   (`start`), or the clock went back since.
    /// - An all-day series can still end (`end`, in UTC) on the opened day, and so has it too: when the clock went back since its first one,
    ///   or when those after `opened` had been deleted.
    /// - When the clock goes back on the asked days, every all-day one from there on is a day longer.
    /// - The parts that were split off this series before turn with it: their ends slip (`endSlips`), and an occurrence changed on its own
    ///   is there twice wherever midnight is not UTC's.
    static func willStay(before: [Seen], after: [Seen], opened: Seen, asked: Key, allDay: Bool, zone: TimeZone?, later: Bool,
                         whole: Bool, start: Date?, end: Date?, device: Calendar) -> Bool {
        func offset(_ date: Date) -> Int { device.timeZone.secondsFromGMT(for: date) }
        if later {
            if allDay {
                if let end, DayKey(end, calendar: EventRepeat.utcCalendar) >= DayKey(opened.place, calendar: device) { return false }
                if opened.changed, offset(start ?? opened.place) > min(0, offset(opened.place)), before.contains(where: { $0.series == opened.series && $0.slips }) { return false }
            } else {
                let next = asked.day.adding(days: asked.size + 1).startOfDay(in: device)
                guard zone != nil, !asked.allDay || offset(asked.day.startOfDay(in: device)) <= offset(next) else { return false }
            }
        } else if opened.changed {
            guard whole, allDay, asked.allDay, asked.day == opened.day, DayKey(opened.place, calendar: device) == opened.day else { return false }
        }
        func asIsAsked(_ seen: [Seen]) -> [String: Int] {
            Dictionary(seen.filter { $0.allDay == asked.allDay }.map { ($0.series, 1) }, uniquingKeysWith: +)
        }
        let was = asIsAsked(before), now = asIsAsked(after)
        return !before.contains { $0.series != opened.series && was[$0.series] != now[$0.series] && ($0.changed ? offset($0.place) != 0 : $0.slips) }
    }

    // MARK: The series' own repeat

    /// How many times the repeat goes on from `first` to `day`; nil: not by whole steps.
    static func steps(from first: DayKey, to day: DayKey, _ frequency: RepeatFrequency) -> Int? {
        switch frequency {
        case .daily, .weekly, .biweekly:
            let days = day.dayNumber - first.dayNumber
            return days % frequency.shortestGapDays == 0 ? days / frequency.shortestGapDays : nil
        case .monthly: return (day.year - first.year) * 12 + day.month - first.month
        case .yearly: return day.month == first.month ? day.year - first.year : nil
        }
    }

    /// The choice of the sheet that repeats as the series does from its occurrence `days[0]` on, when that goes `shift` days on: a
    /// count is what is left of it. `days`: it and all after it that were not changed on their own, before `limit`. nil: `rules`
    /// are not one of the sheet's repeats, or a day is not there (deleted, or changed on its own).
    static func ownRepeat(rules: [RuleFacts], allDay: Bool, first: DayKey, opened: Date, days: [DayKey], shift: Int,
                          limit: DayKey, calendar: Calendar) -> RepeatChoice? {
        guard case .simple(var choice) = EventRepeat.classify(facts: rules, start: opened, allDay: allDay, isDetached: false, calendar: calendar),
              let frequency = choice.frequency, let from = days.first, let last = days.last,
              !EventRepeat.splitMonthEnd(rules: rules, occurrence: opened, choice: choice, calendar: calendar),
              let past = steps(from: first, to: from, frequency), past >= 0,
              zip(days, days.dropFirst()).allSatisfy({ steps(from: $0, to: $1, frequency) == 1 }) else { return nil }
        let unit: Calendar.Component = [.daily: .day, .monthly: .month, .yearly: .year][frequency] ?? .weekOfYear
        guard let after = calendar.date(byAdding: unit, value: frequency.interval, to: last.startOfDay(in: calendar)) else { return nil }
        let next = DayKey(after, calendar: calendar), goesOn = next >= limit
        switch choice.end {
        case .never:
            return goesOn ? choice : nil
        case .until(let day):
            guard goesOn || day < next else { return nil }
            choice.end = .until(day.adding(days: shift))
        case .count(let count):
            guard past < count, goesOn || days.count == count - past else { return nil }
            choice = count - past == 1 ? .off : RepeatChoice(frequency: frequency, end: .count(count - past))
        }
        return choice
    }
}

// MARK: - The write

extension EventKitService {
    /// The days looked at, from the opened occurrence on: EventKit reads four years at once. A series that comes once a year: 11 years.
    static func turnReach(yearly: Bool) -> [Int] { yearly ? [-400, 1_050, 2_500, 3_950] : [-400, 1_050] }

    private static func seen(_ event: EKEvent) -> EventDayTurn.Seen {
        let start: Date = event.startDate ?? Date(timeIntervalSince1970: 0), calendar = DayKey.deviceCalendar
        return EventDayTurn.Seen(series: seriesName(of: event), changed: event.isDetached,
                                 slips: EventDayTurn.endSlips(event.recurrenceRules?.first, allDay: event.isAllDay, device: calendar),
                                 allDay: event.isAllDay, place: event.occurrenceDate ?? start, start: start, day: DayKey(start),
                                 size: turnSize(allDay: event.isAllDay, start: start, end: event.endDate ?? start), item: event.calendarItemIdentifier)
    }

    private static func turnSize(allDay: Bool, start: Date, end: Date) -> Int {
        allDay ? DayKey(end.addingTimeInterval(-1)).dayNumber - DayKey(start).dayNumber : EventEditorForm.minutes(of: start, calendar: DayKey.deviceCalendar)
    }

    func stored(from days: [DayKey], in calendars: [EKCalendar]) -> [EKEvent] {
        zip(days, days.dropFirst()).flatMap { from, to in
            store.events(matching: store.predicateForEvents(withStart: from.startOfDay(), end: to.startOfDay(), calendars: calendars))
                .filter { from == days[0] || $0.startDate >= from.startOfDay() }
        }.filter { event in
            guard event.isAllDay, !event.isDetached, let place = event.occurrenceDate else { return true }
            return !EventDayTurn.isPastEnd(place: place, end: event.recurrenceRules?.first?.recurrenceEnd?.endDate, device: DayKey.deviceCalendar)
        }
    }

    /// Writes `draft` into the fetched occurrence `k` for `span` in the way of `EventDayTurn`; false: not needed, nothing was
    /// touched (`update` goes on). One commit, or none: any throw resets the store (`rollback()` would leave the first save behind, and
    /// the next save of any event would commit it); the fetched objects are read anew then, the opened one too (the sheet is still open).
    func turnWrite(k: EKEvent, draft: EventDraft, span: EventSpan, was: RepeatShown) throws -> Bool {
        guard EventDayTurn.turns(edit: draft.repeatEdit, recurring: k.hasRecurrenceRules || k.isDetached, detached: k.isDetached, span: span,
                                 wasAllDay: k.isAllDay, allDay: draft.allDay) else { return false }
        let id = Self.layoutId(for: k), start: Date = k.startDate ?? draft.start
        func readAnew() {
            forgetFetched()
            onStoreReset?()
            _ = find(id: id, near: start)
        }
        var split: EventDraft?
        do {
            if span == .thisEvent {
                try Self.takeOutThenWrite(k, draft: draft, writer: StoreSplitWriter(store: store))
            } else {
                split = try turnLater(k, draft: draft, start: start)
            }
        } catch {
            EventRepeatLog.failed(Self.repeatFailureCode(error), split: false, at: nil)
            readAnew()
            throw error as? EventWriteError ?? .failed(error.localizedDescription)
        }
        guard let split else {
            EventRepeatLog.saved(.edit, was: was, edit: draft.repeatEdit, span: span, split: false)
            return true
        }
        readAnew()
        guard split.repeatEdit != .keep else {
            EventRepeatLog.failed("blocked", split: false, at: nil)
            throw EventWriteError.repeatFutureBlocked
        }
        try update(eventId: id, with: split, span: span)
        return true
    }

    /// 「以降すべて」: nil when EventKit's own save was right and is committed; else the store was reset, and the draft for plan S comes back
    /// (`.keep`: there is no repeat for it, so nothing can be written).
    private func turnLater(_ k: EKEvent, draft: EventDraft, start: Date) throws -> EventDraft? {
        let device = DayKey.deviceCalendar, opened = Self.seen(k)
        let asked = EventDayTurn.Key(day: DayKey(draft.start), allDay: draft.allDay,
                                     size: Self.turnSize(allDay: draft.allDay, start: draft.start, end: draft.end))
        let calendars = [k.calendar, calendar(withId: draft.calendarId)].compactMap { $0 }, days = asked.day.dayNumber - opened.day.dayNumber
        var reach = Self.turnReach(yearly: false).map { opened.day.adding(days: $0) }, before = stored(from: reach, in: calendars).map(Self.seen)
        // The series' item, by one of its occurrences: while a calendar change waits for the commit (`updateMoving`), a `k` that was
        // changed on its own is still in the old calendar, where `seriesItem` finds nothing.
        let one = before.first { $0.series == opened.series && !$0.changed }
        let series = one.flatMap { store.calendarItem(withIdentifier: $0.item) as? EKEvent } ?? seriesItem(of: k)
        if series?.recurrenceRules?.first?.frequency == .yearly {
            reach = Self.turnReach(yearly: true).map { opened.day.adding(days: $0) }
            before = stored(from: reach, in: calendars).map(Self.seen)
        }
        let limit = reach[reach.count - 1].adding(days: -abs(days))
        let itemId = series?.calendarItemIdentifier ?? "", wasAllDay = series?.isAllDay ?? opened.allDay, zone = series?.timeZone
        let later = EventDayTurn.hasEarlier(opened, start: series?.startDate, before: before, device: device)
        let changed = before.contains { $0.series == opened.series && $0.changed && $0.place > opened.place }
        let first = DayKey(series?.startDate ?? start)
        let own = changed ? nil : EventDayTurn.ownRepeat(rules: (series?.recurrenceRules ?? []).map(RuleFacts.init), allDay: opened.allDay,
                                                         first: first, opened: opened.place,
                                                         days: before.filter { EventDayTurn.turnsToo($0, with: opened) }.map { DayKey($0.place) }.sorted(),
                                                         shift: days, limit: limit, calendar: device)
        var split = draft
        if let own, !opened.changed, first < opened.day, Self.repeatNow(of: k).lock == .open { split.repeatEdit = .set(own) }
        let right = try Self.saveAsAsked(k, draft: draft, writer: StoreSplitWriter(store: store)) {
            split.turnedAlarms = Self.newAlarms(like: k.alarms ?? [])
            let after = stored(from: reach, in: calendars).map(Self.seen), item = store.calendarItem(withIdentifier: itemId) as? EKEvent
            return EventDayTurn.isAsAsked(before: before, after: after, opened: opened, asked: asked, limit: limit)
                && EventDayTurn.willStay(before: before, after: after, opened: opened, asked: asked, allDay: wasAllDay, zone: zone, later: later,
                                         whole: own != nil, start: item?.startDate, end: item?.recurrenceRules?.first?.recurrenceEnd?.endDate, device: device)
        }
        return right ? nil : split
    }

    /// 「この回だけ」: the title alone, with a mark no one sees, takes `k` out of its series; then the draft's fields, the title among them.
    static func takeOutThenWrite(_ k: EKEvent, draft: EventDraft, writer: RepeatSplitWriting) throws {
        do {
            k.title = (k.title ?? "") + "\u{200B}"
            try writer.save(k, span: .thisEvent, commit: false)
            try apply(draft, to: k, calendar: nil)
            try writer.save(k, span: .thisEvent, commit: false)
            try writer.commit()
        } catch {
            writer.reset()
            throw error
        }
    }

    /// 「以降すべて」: EventKit's own save of `k`, committed only when it is as it was asked; false: the store was reset.
    static func saveAsAsked(_ k: EKEvent, draft: EventDraft, writer: RepeatSplitWriting, isAsAsked: () -> Bool) throws -> Bool {
        do {
            try apply(draft, to: k, calendar: nil)
            try writer.save(k, span: .futureEvents, commit: false)
            if isAsAsked() {
                try writer.commit()
                return true
            }
        } catch {
            writer.reset()
            throw error
        }
        writer.reset()
        return false
    }
}
