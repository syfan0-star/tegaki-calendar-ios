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
        /// The day and the minute of `start` on this device (an all-day one: 0).
        var day: DayKey
        var minute: Int

        var key: Key { Key(day: day, allDay: allDay, minute: minute) }
    }

    struct Key: Hashable {
        var day: DayKey
        var allDay: Bool
        var minute: Int
    }

    /// Whether `one` is `opened` or a later occurrence of its series that was not changed on its own.
    static func turnsToo(_ one: Seen, with opened: Seen) -> Bool {
        one.series == opened.series && (one.changed ? one.place == opened.place : one.place >= opened.place)
    }

    /// Whether `after` is what was asked: the opened occurrence and the later ones (`turnsToo`) are at `asked`'s time, as many days on
    /// as it is; everything before them is as it was; whatever else comes after them (changed on its own, or split off before) is there
    /// once, on its day or as many days on. Days from `limit` on are not looked at.
    static func isAsAsked(before: [Seen], after: [Seen], opened: Seen, asked: Key, limit: DayKey) -> Bool {
        let days = asked.day.dayNumber - opened.day.dayNumber
        let mine = before.filter { turnsToo($0, with: opened) }, others = before.filter { !turnsToo($0, with: opened) }
        var left = Dictionary(after.filter { $0.day < limit }.map { ($0.key, 1) }, uniquingKeysWith: +)
        let turned = mine.map { Key(day: $0.day.adding(days: days), allDay: asked.allDay, minute: asked.minute) }
        for key in others.filter({ $0.start < opened.start }).map(\.key) + turned where key.day < limit {
            guard let count = left[key], count > 0 else { return false }
            left[key] = count - 1
        }
        let rest = left.flatMap { Array(repeating: $0.key.day, count: $0.value) }.sorted()
        let expected = others.filter { $0.start >= opened.start && $0.day < limit }.map(\.day).sorted()
        return rest.count == expected.count && zip(rest, expected).allSatisfy { $0 == $1 || $0 == $1.adding(days: days) }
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
    /// - The first occurrence of an item, changed on its own: the others go to all-day a day early where the device is west of UTC; only
    ///   `start`, what the series' item has now, tells it.
    /// - A timed series without a time zone (`zone`) loses the last one before `opened` (`later`: there is one) with a count; an all-day one
    ///   with a count has the opened day twice when `opened` was changed on its own and the device is east of UTC.
    /// - The parts that were split off this series before turn with it: their ends slip (`endSlips`), and an occurrence changed on its own
    ///   is there twice wherever midnight is not UTC's.
    static func willStay(before: [Seen], after: [Seen], opened: Seen, asked: Key, allDay: Bool, zone: TimeZone?, later: Bool,
                         start: Date?, device: Calendar) -> Bool {
        let first = DayKey(opened.place, calendar: device).adding(days: asked.day.dayNumber - opened.day.dayNumber)
        if later {
            guard allDay || zone != nil else { return false }
            if allDay, opened.changed, device.timeZone.secondsFromGMT(for: opened.place) > 0,
               before.contains(where: { $0.series == opened.series && $0.slips }) { return false }
        } else if opened.changed, start.map({ DayKey($0, calendar: device) }) != first {
            return false
        }
        func turned(_ seen: [Seen]) -> Set<String> { Set(seen.filter { !$0.changed && $0.allDay == asked.allDay }.map(\.series)) }
        let parts = turned(after).subtracting(turned(before)).subtracting([opened.series])
        return !before.contains { parts.contains($0.series) && ($0.changed ? device.timeZone.secondsFromGMT(for: $0.place) != 0 : $0.slips) }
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

    /// The choice of the sheet that repeats as the series does from its later occurrence `days[0]` on, when that goes `shift` days on: a
    /// count is what is left of it. `days`: it and all after it that were not changed on their own, before `limit`. nil: it is the first one, `rules`
    /// are not one of the sheet's repeats, or a day is not there (deleted, or changed on its own).
    static func ownRepeat(rules: [RuleFacts], allDay: Bool, first: DayKey, opened: Date, days: [DayKey], shift: Int,
                          limit: DayKey, calendar: Calendar) -> RepeatChoice? {
        guard case .simple(var choice) = EventRepeat.classify(facts: rules, start: opened, allDay: allDay, isDetached: false, calendar: calendar),
              let frequency = choice.frequency, let from = days.first, let last = days.last,
              !EventRepeat.splitMonthEnd(rules: rules, occurrence: opened, choice: choice, calendar: calendar),
              let past = steps(from: first, to: from, frequency), past > 0,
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
    /// The days looked at before and after the opened occurrence: together no more than EventKit reads at once (four years).
    static let turnReach = (back: 400, on: 1_050)

    private static func seen(_ event: EKEvent) -> EventDayTurn.Seen {
        let start: Date = event.startDate ?? Date(timeIntervalSince1970: 0), calendar = DayKey.deviceCalendar
        return EventDayTurn.Seen(series: seriesName(of: event), changed: event.isDetached,
                                 slips: EventDayTurn.endSlips(event.recurrenceRules?.first, allDay: event.isAllDay, device: calendar),
                                 allDay: event.isAllDay, place: event.occurrenceDate ?? start, start: start, day: DayKey(start),
                                 minute: event.isAllDay ? 0 : EventEditorForm.minutes(of: start, calendar: calendar))
    }

    private func seen(in window: NSPredicate) -> [EventDayTurn.Seen] {
        store.events(matching: window).filter { event in
            guard event.isAllDay, !event.isDetached, let place = event.occurrenceDate else { return true }
            return !EventDayTurn.isPastEnd(place: place, end: event.recurrenceRules?.first?.recurrenceEnd?.endDate, device: DayKey.deviceCalendar)
        }.map(Self.seen)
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
        let minute = draft.allDay ? 0 : EventEditorForm.minutes(of: draft.start, calendar: device)
        let asked = EventDayTurn.Key(day: DayKey(draft.start), allDay: draft.allDay, minute: minute)
        let days = asked.day.dayNumber - opened.day.dayNumber, limit = opened.day.adding(days: Self.turnReach.on)
        let calendars = [k.calendar, calendar(withId: draft.calendarId)].compactMap { $0 }
        let window = store.predicateForEvents(withStart: opened.day.adding(days: min(days, 0) - Self.turnReach.back).startOfDay(),
                                              end: limit.adding(days: abs(days)).startOfDay(), calendars: calendars)
        let before = seen(in: window), series = seriesItem(of: k)
        let itemId = series?.calendarItemIdentifier ?? "", wasAllDay = series?.isAllDay ?? opened.allDay, zone = series?.timeZone
        let later = before.contains { $0.series == opened.series && $0.place < opened.place }
        var split = draft
        if !before.contains(where: { $0.series == opened.series && $0.changed && $0.place >= opened.place }), Self.repeatNow(of: k).lock == .open,
           let own = EventDayTurn.ownRepeat(rules: (series?.recurrenceRules ?? []).map(RuleFacts.init), allDay: opened.allDay,
                                            first: DayKey(series?.startDate ?? start), opened: start,
                                            days: before.filter { EventDayTurn.turnsToo($0, with: opened) }.map(\.day).sorted(),
                                            shift: days, limit: limit, calendar: device) {
            split.repeatEdit = .set(own)
        }
        let right = try Self.saveAsAsked(k, draft: draft, writer: StoreSplitWriter(store: store)) {
            split.turnedAlarms = (k.alarms ?? []).map { alarm in
                alarm.absoluteDate.map { EKAlarm(absoluteDate: $0) } ?? EKAlarm(relativeOffset: alarm.relativeOffset)
            }
            let after = seen(in: window), item = store.calendarItem(withIdentifier: itemId) as? EKEvent
            return EventDayTurn.isAsAsked(before: before, after: after, opened: opened, asked: asked, limit: limit)
                && EventDayTurn.willStay(before: before, after: after, opened: opened, asked: asked, allDay: wasAllDay, zone: zone, later: later,
                                         start: item?.startDate, device: device)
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
