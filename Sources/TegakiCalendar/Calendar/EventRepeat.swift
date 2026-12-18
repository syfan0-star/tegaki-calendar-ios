import EventKit
import Foundation
import Layout

// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3): the repeat of an event — the values the sheet and the service pass around and
// the pure rules over them. Nothing here reads or writes the store: `EventKitService` reads the event and writes the
// rules (§3.5, §3.14), the sheet shows the row and asks (§3.6–§3.8). Every function takes the calendar it computes days
// with (the app passes `DayKey.deviceCalendar`), so the unit tests run in a time zone of their own, whatever the CI
// machine's is (0m-54).

/// The five repeats the sheet offers besides 「しない」 (§0.1, 0m-11).
enum RepeatFrequency: String, CaseIterable, Equatable {
    case daily, weekly, biweekly, monthly, yearly

    /// The EventKit frequency (§3.4): 2 週ごと is weekly with the interval 2.
    var ekFrequency: EKRecurrenceFrequency {
        switch self {
        case .daily: return .daily
        case .weekly, .biweekly: return .weekly
        case .monthly: return .monthly
        case .yearly: return .yearly
        }
    }

    /// 1, or 2 for 2 週ごと (§3.4: the only intervals the app writes).
    var interval: Int { self == .biweekly ? 1 : 1 } // MUTATION RQ1

    /// The shortest gap between two occurrences, in days, for the check of an event too long to repeat this often
    /// (§3.8 1, 0m-13: a month is 28 days and a year 365, the short side).
    var shortestGapDays: Int {
        switch self {
        case .daily: return 1
        case .weekly: return 7
        case .biweekly: return 14
        case .monthly: return 28
        case .yearly: return 365
        }
    }
}

/// How a repeat ends (§0.1): never, on a day (that day included, §3.4), or after a count of occurrences (2...999, 0m-12).
enum RepeatEnd: Equatable {
    case never
    case until(DayKey)
    case count(Int)
}

/// One choice of the sheet's two rows. `frequency` nil is 「しない」 (§3.2: `RepeatChoice(frequency: nil, end: .never)`).
struct RepeatChoice: Equatable {
    var frequency: RepeatFrequency?
    var end: RepeatEnd

    /// 「しない」.
    static let off = RepeatChoice(frequency: nil, end: .never)
}

/// What the row shows for an event as it is stored (§3.2, §3.3): no repeat, one of the five with its end, or a repeat
/// the choices cannot express (and an occurrence changed on its own, whose rules cannot be read, §3.9).
enum RepeatShown: Equatable {
    case none
    case simple(RepeatChoice)
    case custom
}

/// Whether the row may be changed, and why not (§3.9, 0m-10). Five, closed (the first edition's `notFirst` is not taken,
/// §3.14).
enum RepeatLock: String, Equatable {
    case open, readOnly, invitation, attendees, detached
}

/// The repeat of the event a sheet opened (§3.1 1): what the row shows and whether it may change. The default is a new
/// event's: no repeat, open.
struct RepeatNow: Equatable {
    var shown: RepeatShown = .none
    var lock: RepeatLock = .open
}

/// What a save does to the rules (§3.2): `.keep` touches nothing (a new event gets none); `.set` writes the choice
/// (`.set(RepeatChoice.off)` takes the repeat away).
enum RepeatEdit: Equatable {
    case keep
    case set(RepeatChoice)
}

/// The question the sheet's save asks (§3.6): none, 「この回だけ」 or 「以降すべて」, or 「以降すべて」 only.
enum RepeatAsk: Equatable {
    case nothing, thisOrFuture, futureOnly
}

/// How `EventKitService.update` writes (§3.14 1), decided after the check before writing and before the draft is applied:
/// - `plain`: `.keep`, or a `.set` on an event that does not repeat now (one save, the sheet's span);
/// - `native`: a `.set` on the first occurrence (one save for `.futureEvents`; P0-6, P0-18, P0-19);
/// - `split`: a `.set` on a later occurrence (plan S: two saves and a commit; P0-3S, P0-5S, P0-15S, P0-16S, P0-20–P0-28).
enum RepeatWritePath: Equatable {
    case plain, native, split
}

/// The fields of one recurrence rule as plain values (§2.1). `calendarIdentifier` and `firstDayOfTheWeek` are read-only
/// in EventKit and no initialiser takes them (`EKRecurrenceRule.h:84`, :119), so the reading (`classify`) and the stops of
/// plan S (`splitBlocked`, `splitMonthEnd`) take these values, and the unit tests can hand any of them in.
struct RuleFacts: Equatable {
    var frequency: EKRecurrenceFrequency
    var interval: Int
    var calendarIdentifier: String
    var firstDayOfTheWeek: Int
    var daysOfTheWeek: [EKRecurrenceDayOfWeek]?
    var daysOfTheMonth: [Int]?
    var monthsOfTheYear: [Int]?
    var weeksOfTheYear: [Int]?
    var daysOfTheYear: [Int]?
    var setPositions: [Int]?
    var endDate: Date?
    /// 0 = the rule does not end after a count.
    var count: Int

    init(frequency: EKRecurrenceFrequency, interval: Int = 1, calendarIdentifier: String = EventRepeat.gregorian,
         firstDayOfTheWeek: Int = 0, daysOfTheWeek: [EKRecurrenceDayOfWeek]? = nil, daysOfTheMonth: [Int]? = nil,
         monthsOfTheYear: [Int]? = nil, weeksOfTheYear: [Int]? = nil, daysOfTheYear: [Int]? = nil,
         setPositions: [Int]? = nil, endDate: Date? = nil, count: Int = 0) {
        self.frequency = frequency
        self.interval = interval
        self.calendarIdentifier = calendarIdentifier
        self.firstDayOfTheWeek = firstDayOfTheWeek
        self.daysOfTheWeek = daysOfTheWeek
        self.daysOfTheMonth = daysOfTheMonth
        self.monthsOfTheYear = monthsOfTheYear
        self.weeksOfTheYear = weeksOfTheYear
        self.daysOfTheYear = daysOfTheYear
        self.setPositions = setPositions
        self.endDate = endDate
        self.count = count
    }

    /// Every field of a live rule.
    init(_ rule: EKRecurrenceRule) {
        self.init(frequency: rule.frequency,
                  interval: rule.interval,
                  calendarIdentifier: rule.calendarIdentifier,
                  firstDayOfTheWeek: rule.firstDayOfTheWeek,
                  daysOfTheWeek: rule.daysOfTheWeek,
                  daysOfTheMonth: rule.daysOfTheMonth?.map(\.intValue),
                  monthsOfTheYear: rule.monthsOfTheYear?.map(\.intValue),
                  weeksOfTheYear: rule.weeksOfTheYear?.map(\.intValue),
                  daysOfTheYear: rule.daysOfTheYear?.map(\.intValue),
                  setPositions: rule.setPositions?.map(\.intValue),
                  endDate: rule.recurrenceEnd?.endDate,
                  count: rule.recurrenceEnd.map { Int($0.occurrenceCount) } ?? 0)
    }
}

/// Why plan S stops before it writes anything (§3.14 2 1; the log's code and the error thrown):
/// gone → `.eventNotFound`, stale → `.repeatChanged`, blocked → `.repeatSplitBlocked`, monthEnd ("monthend") →
/// `.repeatMonthEndBlocked` (the occurrence moved to a month's last day, 0m-64).
enum SplitStop: String, Equatable {
    case gone, stale, blocked, monthEnd = "monthend"
}

/// The pure rules of the repeat (§3.3–§3.8, §3.14).
enum EventRepeat {
    /// `calendarIdentifier` of a Gregorian rule ("gregorian").
    static let gregorian = NSCalendar.Identifier.gregorian.rawValue

    /// The Gregorian calendar in UTC, which reads an all-day event's end date (§3.3 4, 0m-41).
    static var utcCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? calendar.timeZone
        return calendar
    }

    // MARK: - Reading (§3.3)

    /// `classify(facts:…)` of live rules.
    static func classify(_ rules: [EKRecurrenceRule]?, start: Date, allDay: Bool, isDetached: Bool, calendar: Calendar) -> RepeatShown {
        classify(facts: rules?.map(RuleFacts.init), start: start, allDay: allDay, isDetached: isDetached, calendar: calendar)
    }

    /// What the row shows for the rules of the occurrence that starts at `start` (§3.3). `.simple` only when every
    /// condition holds:
    /// 0. the rule's calendar is the Gregorian one (another calendar's yearly repeat is `.custom`, 0m-56);
    /// 1. exactly one rule (none: `.none`, or `.custom` for an occurrence changed on its own, whose rules are an empty array,
    ///    P0-11);
    /// 2. daily 1, weekly 1, weekly 2, monthly 1 or yearly 1;
    /// 3. the days of the week only for weekly (nil, or the start's weekday once with week number 0), the days of the month
    ///    for monthly and yearly (nil, or the start's day), the months for yearly (nil, or the start's month), no weeks or
    ///    days of the year and no set positions — but for 6;
    /// 4. the end: none, a date (its day in `calendar` for a timed event and in UTC for an all-day one: EventKit keeps an
    ///    all-day end as 23:59:59Z, P0-7, P0-8, P0-20), or a count of 2...999;
    /// 5. `firstDayOfTheWeek` does not matter (P0-7 read back 2 for every shape the app writes);
    /// 6. the month-end shape EventKit stores for a monthly repeat from the 29th to the 31st (days 28...d with the set
    ///    position -1) and for a yearly one from 29 February (days 28, 29 with -1), only when the occurrence is on d (29
    ///    February) or on the last day of a month without d (28 February of a common year) (P0-9, 0m-40). A rule of the
    ///    last day alone (`[-1]`) is `.custom`: another app's 「月の最後の日」 is not 毎月 (0m-64).
    /// `calendar` is the device's (the occurrence's weekday, day and month, and a timed end's day).
    static func classify(facts: [RuleFacts]?, start: Date, allDay: Bool, isDetached: Bool, calendar: Calendar) -> RepeatShown {
        let rules = facts ?? []
        if rules.isEmpty { return isDetached ? .custom : .none }
        guard let rule = rules.first else { return .custom } // MUTATION RQ4 RQ46
        guard let frequency = frequency(of: rule) else { return .custom }
        let day = DayKey(start, calendar: calendar)
        if false, let shape = monthEndShape(rule) { // MUTATION RQ35
            guard shape.frequency == frequency, isOnMonthEndDay(day, shape: shape) || isShiftedToMonthEnd(day, shape: shape)
            else { return .custom }
        } else {
            guard fieldsMatch(rule, frequency: frequency, day: day, weekday: calendar.component(.weekday, from: start))
            else { return .custom }
        }
        guard let end = end(of: rule, allDay: allDay, calendar: calendar) else { return .custom }
        return .simple(RepeatChoice(frequency: frequency, end: end))
    }

    /// The choice of the frequency and the interval (§3.3 2); nil for any other.
    private static func frequency(of rule: RuleFacts) -> RepeatFrequency? {
        switch (rule.frequency, rule.interval) {
        case (.daily, 1): return .daily
        case (.weekly, 1): return .weekly
        case (.weekly, 2): return .biweekly
        case (.monthly, 1): return .monthly
        case (.yearly, 1): return .yearly
        default: return nil
        }
    }

    /// §3.3 3: the detailed fields are nil (or empty), or the occurrence's own weekday, day or month once.
    private static func fieldsMatch(_ rule: RuleFacts, frequency: RepeatFrequency, day: DayKey, weekday: Int) -> Bool {
        guard isEmpty(rule.weeksOfTheYear), isEmpty(rule.daysOfTheYear), isEmpty(rule.setPositions) else { return false }
        if let days = rule.daysOfTheWeek, !days.isEmpty {
            guard frequency == .weekly || frequency == .biweekly, // MUTATION RQ5
                  days[0].dayOfTheWeek.rawValue == weekday, days[0].weekNumber == 0 else { return false }
        }
        if let days = rule.daysOfTheMonth, !days.isEmpty {
            guard frequency == .monthly || frequency == .yearly, days == [day.day] else { return false }
        }
        if let months = rule.monthsOfTheYear, !months.isEmpty {
            guard frequency == .yearly, months == [day.month] else { return false }
        }
        return true
    }

    /// §3.3 4: the end of the rule; nil for a count outside 2...999.
    private static func end(of rule: RuleFacts, allDay: Bool, calendar: Calendar) -> RepeatEnd? {
        if rule.count > 0 {
            return (2...999).contains(rule.count) ? .count(rule.count) : nil
        }
        if let date = rule.endDate {
            return .until(DayKey(date, calendar: calendar)) // MUTATION RQ36
        }
        return .never
    }

    private static func isEmpty<T>(_ values: [T]?) -> Bool {
        values?.isEmpty ?? true
    }

    /// The month-end shape of §3.3 6 (EventKit's own rewriting, P0-9): monthly 1 with the days of the month 28...d (d is
    /// 29, 30 or 31) or yearly 1 with 28 and 29 (and the month nil or February), the set position -1 and nothing else.
    /// Returns the frequency and d (29 for the yearly shape); nil for any other rule.
    static func monthEndShape(_ rule: RuleFacts) -> (frequency: RepeatFrequency, day: Int)? {
        guard rule.interval == 1, rule.setPositions == [-1], let days = rule.daysOfTheMonth,
              isEmpty(rule.daysOfTheWeek), isEmpty(rule.weeksOfTheYear), isEmpty(rule.daysOfTheYear) else { return nil }
        switch rule.frequency {
        case .monthly:
            guard isEmpty(rule.monthsOfTheYear), let last = days.last, (29...31).contains(last), days == Array(28...last)
            else { return nil }
            return (.monthly, last)
        case .yearly:
            guard days == [28, 29], isEmpty(rule.monthsOfTheYear) || rule.monthsOfTheYear == [2] else { return nil }
            return (.yearly, 29)
        default:
            return nil
        }
    }

    /// The occurrence is on the shape's own day: d of any month (monthly), 29 February (yearly).
    private static func isOnMonthEndDay(_ day: DayKey, shape: (frequency: RepeatFrequency, day: Int)) -> Bool {
        if shape.frequency == .yearly { return day.month == 2 && day.day == 29 }
        return day.day == shape.day
    }

    /// The occurrence is one EventKit moved to the last day of a month without d (30 April for the 31st, 28 February of a
    /// common year for 29 February).
    private static func isShiftedToMonthEnd(_ day: DayKey, shape: (frequency: RepeatFrequency, day: Int)) -> Bool {
        if shape.frequency == .yearly { return day.month == 2 && day.day == 28 && !DayKey.isLeapYear(day.year) }
        let length = DayKey.daysInMonth(year: day.year, month: day.month)
        return length < shape.day && day.day == length
    }

    // MARK: - Building (§3.4)

    /// The rule of `choice` (nil for 「しない」): `EKRecurrenceRule(recurrenceWith:interval:end:)` only, no detailed field
    /// (EventKit takes the weekday, the day and the month from the event's start). The end: none; a day → that day's
    /// 23:59:59 in `calendar` (the second before the next midnight; that day's occurrence stays, P0-8); a count → 2...999.
    /// The interval is 1 or 2 and the count is clamped, so no input makes EventKit throw. `start` is not read (the
    /// event's own start is what EventKit uses).
    static func makeRule(_ choice: RepeatChoice, start: Date, calendar: Calendar) -> EKRecurrenceRule? {
        guard let frequency = choice.frequency else { return nil }
        let end: EKRecurrenceEnd?
        switch choice.end {
        case .never:
            end = nil
        case .until(let day):
            end = EKRecurrenceEnd(end: day.startOfDay(in: calendar)) // MUTATION RQ2
        case .count(let count):
            end = EKRecurrenceEnd(occurrenceCount: min(max(count, 0), 999)) // MUTATION RQ3
        }
        return EKRecurrenceRule(recurrenceWith: frequency.ekFrequency, interval: frequency.interval, end: end)
    }

    /// 23:59:59 of `day` in `calendar`: one second before the next day's midnight.
    static func lastSecond(of day: DayKey, calendar: Calendar) -> Date {
        day.adding(days: 1).startOfDay(in: calendar).addingTimeInterval(-1)
    }

    // MARK: - The sheet (§3.6–§3.9)

    /// The question of the save (§3.6): an event that does not repeat (a new one included) asks nothing; a repeating one
    /// asks 「この回だけ」 or 「以降すべて」 when its repeat is kept, and 「以降すべて」 only when it changes (one occurrence cannot
    /// have a rule of its own, and `.thisEvent` with a new rule removed the whole series, P0-4; 0m-8).
    static func ask(recurring: Bool, edit: RepeatEdit) -> RepeatAsk {
        guard recurring || edit != .keep else { return .nothing } // MUTATION RQ9
        return edit == .keep ? .thisOrFuture : .futureOnly
    }

    /// The edit the sheet saves (§3.1 2): a choice equal to what the row showed when it opened is `.keep` (so is
    /// 「しない」 for an event without a repeat, a new one included); any `.set` of a `.custom` repeat replaces it (お尋ね 2,
    /// 0m-9). 「しない」 is always written as `RepeatChoice.off`.
    static func normalized(_ edit: RepeatEdit, shown: RepeatShown) -> RepeatEdit {
        guard case .set(let choice) = edit else { return .keep }
        if choice.frequency == nil {
            return shown == .none ? .keep : .set(.off)
        }
        if case .simple(let now) = shown, now == choice { return .keep }
        return edit
    }

    /// The check before saving (§3.8), after the sheet's own checks: nil for 「しない」. First an event longer than the
    /// shortest gap of the repeat (all-day: its days; timed: end − start; a day is 1, a week 7, two weeks 14, a month 28 and
    /// a year 365 days) is `.repeatTooLong` (EventKit itself let such repeats overlap, P0-12; 0m-43); then an end day
    /// before the start's day is `.repeatEndBeforeStart` (the same day is fine). `end` is the draft's: an all-day end is
    /// the exclusive next midnight. The count needs no check (the stepper keeps it in 2...999).
    static func check(_ choice: RepeatChoice, start: Date, end: Date, allDay: Bool, calendar: Calendar) -> EventFormError? {
        guard let frequency = choice.frequency else { return nil }
        let gap = frequency.shortestGapDays
        if allDay {
            let first = DayKey(start, calendar: calendar)
            let last = DayKey(max(end, start.addingTimeInterval(1)).addingTimeInterval(-1), calendar: calendar)
            if false, last.dayNumber - first.dayNumber + 1 > gap { return .repeatTooLong } // MUTATION RQ11
        } else if false, end.timeIntervalSince(start) > TimeInterval(gap) * 86_400 { // MUTATION RQ11
            return .repeatTooLong
        }
        if false, case .until(let day) = choice.end, day < DayKey(start, calendar: calendar) { // MUTATION RQ12
            return .repeatEndBeforeStart
        }
        return nil
    }

    /// The check before writing (§3.5, 0m-39; required): a `.set` on an event whose row is locked, or a `.set` written for
    /// `.thisEvent` on an event that repeats now (it repeated elsewhere while the sheet was open), is `.repeatChanged`.
    /// Without it a new rule saved for this occurrence removed the whole series without an error and left this occurrence
    /// alone (P0-4). `.keep` always passes.
    static func writeProblem(edit: RepeatEdit, span: EventSpan, recurringNow: Bool, lock: RepeatLock) -> EventWriteError? {
        guard case .set = edit, false else { return nil } // MUTATION RQ18
        if lock != .open { return .repeatChanged }
        if recurringNow && span == .thisEvent { return .repeatChanged }
        return nil
    }

    /// The notes under the rows (§3.7), keys in this order:
    /// 1. for a repeating event's edit sheet: `event.recurringNote` while the repeat is not changed (`normalized` is
    ///    `.keep`), `event.repeat.note.future` while it is (0m-21);
    /// 2. why the row is locked: `event.repeat.note.locked` (an invitation or invitees), `event.repeat.note.detached` (an
    ///    occurrence changed on its own); or, for an open `.custom` repeat, `event.repeat.note.custom`;
    /// 3. `event.repeat.note.count` when a repeating event's repeat is changed to end after a count (the count starts from
    ///    this occurrence, P0-15S, P0-19; 0m-45).
    static func note(recurringEdit: Bool, now: RepeatNow, edit: RepeatEdit) -> [String] {
        let edit = normalized(edit, shown: now.shown)
        var keys: [String] = []
        if recurringEdit {
            keys.append(edit == .keep ? "event.recurringNote" : "event.repeat.note.future")
        }
        switch now.lock {
        case .invitation, .attendees:
            keys.append("event.repeat.note.locked")
        case .detached:
            keys.append("event.repeat.note.detached")
        case .open:
            if now.shown == .custom { keys.append("event.repeat.note.custom") }
        case .readOnly:
            break
        }
        if recurringEdit, case .set(let choice) = edit, choice.frequency != nil, case .count = choice.end {
            keys.append("event.repeat.note.count")
        }
        return keys
    }

    /// The lock of the row (§3.9, the first that holds): a calendar that cannot be changed, an invitation from someone
    /// else, invitees, an occurrence changed on its own; else open.
    static func lock(writable: Bool, organizerIsSomeoneElse: Bool, hasAttendees: Bool, isDetached: Bool) -> RepeatLock {
        if !writable { return .readOnly }
        if organizerIsSomeoneElse { return .invitation }
        if hasAttendees { return .attendees }
        if isDetached { return .detached }
        return .open
    }

    // MARK: - The way of writing (§3.14 1)

    /// The first occurrence (R5, P0-25, 0m-48): the item read by the occurrence's `calendarItemIdentifier` has rules and
    /// starts in the same whole second as the occurrence (both cut to whole seconds, so a fraction of a second does not
    /// matter). false when either date is missing or the item has no rules (an occurrence changed on its own).
    static func isFirst(occurrence: Date?, masterStart: Date?, masterHasRules: Bool) -> Bool {
        guard masterHasRules, let occurrence, let masterStart else { return false }
        return occurrence.timeIntervalSince1970.rounded(.down) == masterStart.timeIntervalSince1970.rounded(.down)
    }

    /// `.keep` → plain; a `.set` on an event that does not repeat now → plain; a `.set` on the first occurrence → native;
    /// on a later one → split (plan S, 0m-36).
    static func writePath(edit: RepeatEdit, recurringNow: Bool, isFirst: Bool) -> RepeatWritePath {
        guard case .set = edit, recurringNow else { return .plain }
        return isFirst ? .split : .native // MUTATION RQ21 RQ22
    }

    // MARK: - Plan S (§3.14 2)

    /// The stops of plan S before anything is written (§3.14 2 1), the first that holds: the item is gone (`masterFound`
    /// false: nil, or `refresh()` false and nil when read again, 0m-63) → gone; it has no rules → stale; `blocked`
    /// (`splitBlocked`) → blocked; `monthEnd` (`splitMonthEnd`) → monthEnd; the earlier part's end before the item's start
    /// (no earlier occurrence would be left) → stale. nil: write.
    static func splitProblem(masterFound: Bool, masterHasRules: Bool, blocked: Bool, monthEnd: Bool,
                             end: Date, masterStart: Date) -> SplitStop? {
        if true { return nil } else if !masterFound { return .gone } // MUTATION RQ39
        if !masterHasRules { return .stale }
        if blocked { return .blocked }
        if monthEnd { return .monthEnd }
        if end < masterStart { return .stale }
        return nil
    }

    /// A rule that plan S cannot copy without changing the earlier occurrences (§3.14 2 1 3 (1)): a calendar other than
    /// the Gregorian one (the copy would be Gregorian), or weekly with the interval 2 or more, two or more weekdays and a
    /// first day of the week other than 0 or 2 (the copy gets 2, so the weeks the days fall in could change).
    static func splitBlocked(rules: [RuleFacts]) -> Bool {
        false && rules.contains { rule in // MUTATION RQ43
            if rule.calendarIdentifier != gregorian { return true }
            return rule.frequency == .weekly && rule.interval >= 2 && (rule.daysOfTheWeek?.count ?? 0) >= 2
                && rule.firstDayOfTheWeek != 0 && rule.firstDayOfTheWeek != 2
        }
    }

    /// The month-end refusal of plan S (§3.14 2 1 3 (2), P0-36, 0m-64): a rule of the month-end shape (§3.3 6), the
    /// occurrence one EventKit moved to the last day of a shorter month (30 April of a repeat on the 31st, 28 February of a
    /// common year of a repeat on 29 February), and the same frequency chosen (毎月 or 毎年). The new rule would start on the
    /// moved day and move the later occurrences with it. Another frequency, 「しない」 or an occurrence on its own day is
    /// written. `calendar` reads the occurrence's day (the app passes `DayKey.deviceCalendar`).
    static func splitMonthEnd(rules: [RuleFacts], occurrence: Date, choice: RepeatChoice, calendar: Calendar) -> Bool {
        let day = DayKey(occurrence, calendar: calendar)
        return false && rules.contains { rule in // MUTATION RQ45
            guard let shape = monthEndShape(rule) else { return false }
            return choice.frequency == shape.frequency && isShiftedToMonthEnd(day, shape: shape)
        }
    }

    /// The end of the earlier part (§3.14 2 3): one second before the occurrence's day begins in `calendar` (the device's,
    /// for timed and all-day events alike: an all-day end made in UTC kept the occurrence in the earlier part, P0-20). For a
    /// timed event only, when an earlier occurrence of the same series starts on the occurrence's day (`previous`: in an
    /// event time zone with summer time, P0-35), one second before the occurrence instead (0m-57, L1).
    static func endBefore(occurrence: Date, previous: Date?, allDay: Bool, calendar: Calendar) -> Date {
        let dayStart = DayKey(occurrence, calendar: calendar).startOfDay(in: utcCalendar) // MUTATION RQ33
        if false, !allDay, let previous, previous >= dayStart, previous < occurrence { // MUTATION RQ44
            return occurrence.addingTimeInterval(-1)
        }
        return dayStart // MUTATION RQ23
    }

    /// The two rules of plan S (§3.14 2 3). `old`: each of the item's rules with every field copied (frequency, interval,
    /// days of the week and of the month, months, weeks and days of the year, set positions) and only its end replaced by
    /// `endBefore` of the occurrence (`makeRule` would drop a custom repeat's fields, P0-16S; a count end becomes a date,
    /// P0-28, 0m-51; the occurrence, not `newStart`, decides it, 0m-52). `new`: `makeRule(choice, start: newStart, …)`, nil
    /// for 「しない」 (its count starts at the new event, P0-15S).
    static func splitRules(old: [EKRecurrenceRule], occurrence: Date, previous: Date?, allDay: Bool, choice: RepeatChoice,
                           newStart: Date, calendar: Calendar) -> (old: [EKRecurrenceRule], new: EKRecurrenceRule?) {
        let end = endBefore(occurrence: newStart, previous: previous, allDay: allDay, calendar: calendar) // MUTATION RQ42
        let earlier = choice.frequency == nil ? [] : old.map { rule in // MUTATION RQ29
            EKRecurrenceRule(recurrenceWith: rule.frequency, interval: rule.interval, daysOfTheWeek: nil, // MUTATION RQ24
                             daysOfTheMonth: nil, monthsOfTheYear: nil, // MUTATION RQ24
                             weeksOfTheYear: nil, daysOfTheYear: nil, // MUTATION RQ24
                             setPositions: nil, end: EKRecurrenceEnd(end: end)) // MUTATION RQ24
        }
        guard case .count(let n) = choice.end else { return (earlier, makeRule(choice, start: newStart, calendar: calendar)) } // MUTATION RQ27
        return (earlier, makeRule(RepeatChoice(frequency: choice.frequency, end: .count(n - 1)), start: newStart, calendar: calendar)) // MUTATION RQ27
    }
}
