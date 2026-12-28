import Foundation
import Layout

/// A validation failure of the event sheet (M3b contract §4.3). `errorDescription` is the text shown
/// under the field.
enum EventFormError: Equatable, LocalizedError {
    case emptyTitle
    case endBeforeStart
    case endDayBeforeStart
    /// 1.6 (docs/R1_6_CONTRACT.md §3.8 1, 0m-13, 0m-43): the event is longer than the repeat's shortest gap (EventKit let
    /// such repeats overlap, P0-12, so this check is the only guard). Shown under the 「繰り返し」 rows.
    case repeatTooLong
    /// 1.6 (§3.8 2): the repeat's end day is before the start's day. Shown under the 「繰り返し」 rows.
    case repeatEndBeforeStart
    /// 1.7: a repeating event is to go to another account's calendar together with other changes; the calendar has to be
    /// saved alone (`EventCalendarRule.Refusal.account` has the reason, `EventWriteError.calendarAlone` the same words).
    /// Shown under the 「繰り返し」 rows, just above the calendar's.
    case calendarAlone

    var errorDescription: String? {
        switch self {
        case .emptyTitle: return L.text("event.error.emptyTitle")
        case .endBeforeStart: return L.text("event.error.endBeforeStart")
        case .endDayBeforeStart: return L.text("event.error.endDayBeforeStart")
        case .repeatTooLong: return L.text("event.error.repeatTooLong")
        case .repeatEndBeforeStart: return L.text("event.error.repeatEndBeforeStart")
        case .calendarAlone: return L.text("event.error.calendarAlone")
        }
    }

    /// 1.6 (§3.8): the errors of the repeat rows, which the sheet shows under them (the others under the title or the dates).
    /// 1.7: `.calendarAlone` too: it is about a repeating event.
    var isRepeatError: Bool {
        self == .repeatTooLong || self == .repeatEndBeforeStart || self == .calendarAlone
    }
}

/// 1.6 (§3.7): what the 「繰り返し」 row's menu has selected: 「カスタム」 (only while the event's own repeat is one the
/// choices cannot express; picking it keeps that repeat), 「しない」, or one of the five.
enum RepeatPick: Hashable, CaseIterable {
    case custom, never, daily, weekly, biweekly, monthly, yearly

    /// The pick of a frequency (nil: 「しない」).
    init(_ frequency: RepeatFrequency?) {
        switch frequency {
        case nil: self = .never
        case .daily?: self = .daily
        case .weekly?: self = .weekly
        case .biweekly?: self = .biweekly
        case .monthly?: self = .monthly
        case .yearly?: self = .yearly
        }
    }

    /// The frequency of the pick; nil for 「しない」 and 「カスタム」.
    var frequency: RepeatFrequency? {
        switch self {
        case .custom, .never: return nil
        case .daily: return .daily
        case .weekly: return .weekly
        case .biweekly: return .biweekly
        case .monthly: return .monthly
        case .yearly: return .yearly
        }
    }

    /// The menu (§3.7): しない・毎日・毎週・2 週ごと・毎月・毎年, with 「カスタム」 on top only when the row shows a repeat the
    /// choices cannot express.
    static func menu(shown: RepeatShown) -> [RepeatPick] {
        let picks: [RepeatPick] = [.never, .daily, .weekly, .biweekly, .monthly, .yearly]
        return shown == .custom ? [.custom] + picks : picks
    }
}

/// 1.6 (§3.7): the 「終わり」 row's menu: なし・日付・回数.
enum RepeatEndKind: Hashable, CaseIterable {
    case never, date, count
}

/// The pure state of the event sheet (M3b contract §4.3): the same rules as the web version's
/// event-dialog.js (`formFromInput` / `inputFromForm` / `toggleAllDay` / `moveStart`), but not its
/// `moveEnd` since 1.6.1 (below).
///
/// - All-day: `startDay`…`endDay`, the end day **inclusive** (what the pickers show); the draft's end
///   is the exclusive next midnight.
/// - Timed: `startDay` + `startMinute` … `endDay` + `endMinute` (wall-clock minutes 0…1439). The
///   minutes are kept while the form is all-day, so switching back restores them.
/// - A start change keeps the duration (minutes, or whole days): `setStart`, `setStartDay`, `setStartTime`.
/// - 1.6.1 (docs/R1_6_1_CONTRACT.md §3.3, 0n-4, 0n-19): an end change is put as picked and never
///   corrected (`setEnd`, `setEndDay`, `setEndTime`), so picking the end's day and time in either
///   order gives the same end. An end not after the start is shown, not fixed: `endIsBeforeStart`
///   (the sheet strikes the 「終了」 row's buttons, as Apple's Calendar) and `draft` refuses it
///   (`endBeforeStart` / `endDayBeforeStart`, today's red text). Only `init` (an event that opens
///   with such an end) and `setAllDay` still correct it. The web version's `moveEnd` still corrects
///   (it is not changed; no test ties the web and the app).
struct EventEditorForm: Equatable {
    var title: String
    var location: String
    var notes: String
    var allDay: Bool
    var startDay: DayKey
    var endDay: DayKey
    var startMinute: Int
    var endMinute: Int
    /// The calendar that turns days + minutes into instants (the device calendar in the app).
    var calendar: Calendar
    /// 1.6 (docs/R1_6_CONTRACT.md §3.1 2, §3.7): the repeat the rows showed when the sheet opened (the draft's; a new
    /// event's is no repeat, open). Never changed by the rows: `repeatEdit` is measured against it.
    var repeatNow = RepeatNow()
    /// The 「繰り返し」 row.
    var repeatPick: RepeatPick = .never
    /// The 「終わり」 row (shown while `repeatPick` is one of the five).
    var repeatEndKind: RepeatEndKind = .never
    /// The end day the person picked or the row showed; nil = the default, `defaultEndDay(after: startDay)`, which follows
    /// the start until a day is picked (0m-12).
    var repeatEndDay: DayKey?
    /// The count of 「回数」, kept in `repeatCounts` (`setRepeatCount`); 10 by default (0m-12).
    var repeatCount = EventEditorForm.defaultRepeatCount
    /// 1.7: what the edit sheet opened with, as this form writes it (`openedForEdit`); nil for a new event and the view-only
    /// sheet. `calendarMove` measures the save against it.
    private(set) var opened: EventDraft?
    /// 1.7: the calendars a repeating event goes to with its calendar alone changed (`openedForEdit`): another account's.
    private(set) var calendarsAlone: Set<String> = []
    /// 1.7: the calendar whose row the person came back to from the list, taken over by the sheet once it is in front again
    /// (`EventEditorSheet.cameBackWithCalendar`); nil until another one was chosen. Nothing is written from it (`draft` gets
    /// the calendar as its argument); being one of the form's values it ends the settling of an open date editor's scroll,
    /// as every change of the person's does.
    var calendarSeen: String?

    static let defaultStartMinute = 9 * 60
    static let defaultEndMinute = 10 * 60
    static let hourSeconds: TimeInterval = 3600
    /// 1.6 (§3.7, §3.8 3, 0m-12): the counts the stepper offers (one occurrence is not a repeat; 999 as Apple's Calendar)
    /// and the default.
    static let repeatCounts = 2...999
    static let defaultRepeatCount = 10

    /// All-day: `endDay` = the day before the exclusive end (an end that is not a midnight still
    /// covers its own day; an end not after the start → the start day). Timed: `end ≤ start` → start + 1 h.
    init(draft: EventDraft, calendar: Calendar = DayKey.deviceCalendar) {
        self.calendar = calendar
        title = draft.title
        location = draft.location
        notes = draft.notes
        allDay = draft.allDay
        if draft.allDay {
            let first = DayKey(draft.start, calendar: calendar)
            var last = DayKey(draft.end.addingTimeInterval(-1), calendar: calendar)
            if last < first { last = first }
            startDay = first
            endDay = last
            startMinute = Self.defaultStartMinute
            endMinute = Self.defaultEndMinute
        } else {
            let start = draft.start
            var end = draft.end
            if end <= start { end = start.addingTimeInterval(Self.hourSeconds) }
            startDay = DayKey(start, calendar: calendar)
            startMinute = Self.minutes(of: start, calendar: calendar)
            endDay = DayKey(end, calendar: calendar)
            endMinute = Self.minutes(of: end, calendar: calendar)
        }
        // 1.6 (§3.1, §3.7): the rows start as the event's repeat (a choice the draft already carries wins).
        repeatNow = draft.repeatNow
        switch draft.repeatNow.shown {
        case .none: break
        case .custom: repeatPick = .custom
        case .simple(let choice): setRepeat(choice)
        }
        if case .set(let choice) = draft.repeatEdit { setRepeat(choice) }
    }

    // MARK: Instants

    /// Timed: the start instant. All-day: the start day's 0:00.
    var start: Date {
        allDay ? startDay.startOfDay(in: calendar) : Self.date(startDay, minute: startMinute, calendar: calendar)
    }

    /// Timed: the end instant. All-day: the exclusive next midnight after `endDay`.
    var end: Date {
        allDay ? endDay.adding(days: 1).startOfDay(in: calendar) : Self.date(endDay, minute: endMinute, calendar: calendar)
    }

    /// What the 終了日 / 終了 picker shows: the inclusive last day at 0:00 (all-day) or `end`.
    var endPickerDate: Date {
        allDay ? endDay.startOfDay(in: calendar) : end
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.3, §3.6): the end is not after the start. The sheet strikes the
    /// 「終了」 row's day and time buttons while it is true (`EventDatePill.isStruck`), and `draft` refuses exactly these
    /// forms, so struck ⇔ refused. All-day compares the days (the same day is a one-day event, not struck); timed
    /// compares the instants (an end at the start is struck: `draft` refuses `end <= start`).
    var endIsBeforeStart: Bool {
        allDay ? endDay < startDay : end <= start
    }

    // MARK: Draft

    /// Form → draft with validation (web `inputFromForm`). The title and location are trimmed, the
    /// notes lose their trailing whitespace. The all-day end is the exclusive next midnight.
    /// 1.7: when the calendar alone changes nothing of the form is written, so nothing of it is checked: an event without
    /// a title, or one that ends when it begins, made elsewhere, can be moved as it is.
    func draft(calendarId: String, calendar override: Calendar? = nil) -> Result<EventDraft, EventFormError> {
        let move = calendarMove(to: calendarId)
        if move == .only {
            var draft = fields(calendarId: calendarId)
            draft.calendarMove = move
            return .success(draft)
        }
        let calendar = override ?? self.calendar
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedTitle.isEmpty { return .failure(.emptyTitle) }
        let start: Date
        let end: Date
        if allDay {
            if endDay < startDay { return .failure(.endDayBeforeStart) }
            start = startDay.startOfDay(in: calendar)
            end = endDay.adding(days: 1).startOfDay(in: calendar)
        } else {
            start = Self.date(startDay, minute: startMinute, calendar: calendar)
            end = Self.date(endDay, minute: endMinute, calendar: calendar)
            if end <= start { return .failure(.endBeforeStart) }
        }
        // 1.6 (§3.8): the repeat's checks come after the title's and the dates', and only for a repeat that is written.
        let edit = repeatEdit
        if case .set(let choice) = edit,
           let error = EventRepeat.check(choice, start: start, end: end, allDay: allDay, calendar: calendar) {
            return .failure(error)
        }
        if move == .withOthers, calendarsAlone.contains(calendarId) { return .failure(.calendarAlone) }
        var draft = EventDraft(
            title: trimmedTitle,
            allDay: allDay,
            start: start,
            end: end,
            calendarId: calendarId,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: Self.trimmingTrailingWhitespace(notes)
        )
        draft.repeatNow = repeatNow
        draft.repeatEdit = edit
        draft.calendarMove = move
        return .success(draft)
    }

    // MARK: The calendar of an event that is there (1.7)

    /// The edit sheet opened an event of the calendar `calendarId`: its fields as they are now are what a save is measured
    /// against. Without this the calendar is never changed (a new event is created in it). `alone`: for a repeating event,
    /// the calendars it cannot go to together with other changes (`EventCalendarRule.otherAccounts`).
    mutating func openedForEdit(calendarId: String, alone: Set<String> = []) {
        opened = fields(calendarId: calendarId)
        calendarsAlone = alone
    }

    /// What a save with the calendar `calendarId` does to the event's calendar: nothing when it is the one it opened with;
    /// `.only` when every field is as the form had it at the opening, else `.withOthers`. Both sides went through this form,
    /// so what the form tidies by itself (white space, the end of the notes, the seconds of a time) is no change: written
    /// back with the calendar, it would tear a series in two (`EventCalendarRule`).
    func calendarMove(to calendarId: String) -> EventCalendarMove {
        guard let opened, opened.calendarId != calendarId else { return .keep }
        return fields(calendarId: opened.calendarId) == opened ? .only : .withOthers
    }

    /// The form's values as `draft` writes them, without its checks.
    private func fields(calendarId: String) -> EventDraft {
        var fields = EventDraft(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            allDay: allDay,
            start: start,
            end: end,
            calendarId: calendarId,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: Self.trimmingTrailingWhitespace(notes)
        )
        fields.repeatNow = repeatNow
        fields.repeatEdit = repeatEdit
        return fields
    }

    // MARK: Repeat (1.6, docs/R1_6_CONTRACT.md §3.1 2, §3.7, §3.8)

    /// The rows' choice: 「しない」 for 「しない」 and 「カスタム」, else the pick with its end (an end of 「日付」 is
    /// `repeatUntilDay`, of 「回数」 `repeatCount`).
    var repeatChoice: RepeatChoice {
        guard let frequency = repeatPick.frequency else { return .off }
        switch repeatEndKind {
        case .never: return RepeatChoice(frequency: frequency, end: .never)
        case .date: return RepeatChoice(frequency: frequency, end: .until(repeatUntilDay))
        case .count: return RepeatChoice(frequency: frequency, end: .count(repeatCount))
        }
    }

    /// What a save does to the rules (§3.1 2): `.keep` while 「カスタム」 is picked, else `EventRepeat.normalized` of the
    /// rows against what they showed (the same choice, and 「しない」 for an event without a repeat, are `.keep`; 0m-9).
    var repeatEdit: RepeatEdit {
        guard repeatPick != .custom else { return .keep }
        return EventRepeat.normalized(.set(repeatChoice), shown: repeatNow.shown)
    }

    /// The day of 「日付」: the one picked or shown, else the default (`defaultEndDay(after: startDay)`).
    var repeatUntilDay: DayKey {
        repeatEndDay ?? Self.defaultEndDay(after: startDay)
    }

    /// The menu of the 「繰り返し」 row (`RepeatPick.menu`).
    var repeatMenu: [RepeatPick] {
        RepeatPick.menu(shown: repeatNow.shown)
    }

    /// Sets the rows to `choice` (the event's repeat when the sheet opens, a screenshot's first choice).
    mutating func setRepeat(_ choice: RepeatChoice) {
        repeatPick = RepeatPick(choice.frequency)
        switch choice.end {
        case .never:
            repeatEndKind = .never
        case .until(let day):
            repeatEndKind = .date
            repeatEndDay = day
        case .count(let count):
            repeatEndKind = .count
            setRepeatCount(count)
        }
    }

    /// 「回数」, kept in `repeatCounts` (the stepper's range; no check error is made for it, §3.8 3).
    mutating func setRepeatCount(_ count: Int) {
        repeatCount = min(max(count, Self.repeatCounts.lowerBound), Self.repeatCounts.upperBound)
    }

    /// The default end day (0m-12): the same day of the next month, or that month's last day when it has no such day
    /// (1/31 → 2/28).
    static func defaultEndDay(after start: DayKey) -> DayKey {
        let next = YearMonth(year: start.year, month: start.month).next
        return DayKey(year: next.year, month: next.month,
                      day: min(start.day, DayKey.daysInMonth(year: next.year, month: next.month)))
    }

    // MARK: Edits

    /// 終日 on/off (web `toggleAllDay`). Timed → all-day: the last day is the day of the end instant,
    /// except that an end exactly at a midnight after the start does not touch that day (23:00〜翌 0:00
    /// is a one-day event). All-day → timed: the remembered minutes on the start day; end ≤ start → +1 h.
    mutating func setAllDay(_ on: Bool) {
        guard on != allDay else { return }
        if on {
            let s = start
            let e = end
            var last = DayKey(e, calendar: calendar)
            if e == last.startOfDay(in: calendar), e > s {
                last = last.adding(days: -1)
            }
            if last < startDay { last = startDay }
            allDay = true
            endDay = last
        } else {
            allDay = false
            let s = Self.date(startDay, minute: startMinute, calendar: calendar)
            var e = Self.date(startDay, minute: endMinute, calendar: calendar)
            if e <= s { e = s.addingTimeInterval(Self.hourSeconds) }
            endDay = DayKey(e, calendar: calendar)
            endMinute = Self.minutes(of: e, calendar: calendar)
        }
    }

    /// Moves the start and **keeps the duration** (timed: the minutes; all-day: the whole days). A broken length (an
    /// end not after the start, struck since 1.6.1) counts as 1 h (all-day: 0 days), so moving the start clears it.
    mutating func setStart(_ date: Date) {
        if allDay {
            let days = endDay >= startDay ? endDay.dayNumber - startDay.dayNumber : 0
            let first = DayKey(date, calendar: calendar)
            startDay = first
            endDay = first.adding(days: days)
        } else {
            let oldStart = start
            let oldEnd = end
            let duration = oldEnd > oldStart ? oldEnd.timeIntervalSince(oldStart) : Self.hourSeconds
            startDay = DayKey(date, calendar: calendar)
            startMinute = Self.minutes(of: date, calendar: calendar)
            // Re-derive the end from the minute-aligned start (a picker may hand over seconds).
            let newEnd = start.addingTimeInterval(duration)
            endDay = DayKey(newEnd, calendar: calendar)
            endMinute = Self.minutes(of: newEnd, calendar: calendar)
        }
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.3): the 「開始」 row's calendar picked `day`. Timed: `day` at the start's
    /// minute; all-day: `day`. Through `setStart`, so the duration is kept (timed: the minutes; all-day: the whole days)
    /// and a struck end is cleared (a broken length becomes 1 h, all-day 0 days).
    mutating func setStartDay(_ day: DayKey) {
        setStart(allDay ? day.startOfDay(in: calendar) : Self.date(day, minute: startMinute, calendar: calendar))
    }

    /// 1.6.1 (§2.1, §3.3): the 「開始」 row's time wheel picked `minute` (0…1439; the wheel turns one minute at a time,
    /// 0n-35). The start's day at that minute, through `setStart`, so the duration is kept: 22:00〜23:00 moved to 23:30
    /// ends at the next day's 0:30. Timed only (the sheet shows no wheel while all-day; there it keeps the days).
    mutating func setStartTime(minute: Int) {
        setStart(Self.date(startDay, minute: minute, calendar: calendar))
    }

    /// 1.6.1 (§2.1, §3.3): the 「終了」 row's calendar picked `day` (all-day: the inclusive last day). The end's minute is
    /// kept. Never corrected: a day before the start's stays as picked (`endIsBeforeStart`).
    mutating func setEndDay(_ day: DayKey) {
        endDay = day
    }

    /// 1.6.1 (§2.1, §3.3): the 「終了」 row's time wheel picked `minute` (0…1439): the end's day at that minute. Never
    /// corrected. Read back through the calendar, so the day and the minute stay what `end` is (a minute the clock
    /// skips, in a daylight-saving gap, becomes the one the calendar gives, as `setStart` does).
    mutating func setEndTime(minute: Int) {
        let picked = Self.date(endDay, minute: minute, calendar: calendar)
        endDay = DayKey(picked, calendar: calendar)
        endMinute = Self.minutes(of: picked, calendar: calendar)
    }

    /// Sets the end from one instant (all-day: the inclusive last day; timed: its day and minute). 1.6.1 (§3.3, 0n-19):
    /// put as picked, through `setEndDay` and `setEndTime`, and never corrected. Until 1.6 an end not after the start
    /// became start + 1 h (all-day: the start day), so picking the time before the day gave another end than the day
    /// before the time (22:00〜23:00 on the 20th to the 21st 1:00 ended at the 21st 23:00); `endIsBeforeStart` tells
    /// such an end now.
    mutating func setEnd(_ date: Date) {
        setEndDay(DayKey(date, calendar: calendar))
        if !allDay {
            setEndTime(minute: Self.minutes(of: date, calendar: calendar))
        }
    }

    // MARK: Helpers

    /// Wall-clock minutes of the day (0…1439).
    static func minutes(of date: Date, calendar: Calendar) -> Int {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }

    /// Wall-clock `minute` minutes into `day` (1440 and beyond roll into the next day).
    static func date(_ day: DayKey, minute: Int, calendar: Calendar) -> Date {
        let m = max(0, minute)
        let d = day.adding(days: m / 1440)
        let rest = m % 1440
        var c = DateComponents()
        c.year = d.year
        c.month = d.month
        c.day = d.day
        c.hour = rest / 60
        c.minute = rest % 60
        return calendar.date(from: c) ?? d.startOfDay(in: calendar).addingTimeInterval(TimeInterval(rest * 60))
    }

    /// Drops whitespace and newlines at the end only (web `description.replace(/\s+$/, '')`).
    static func trimmingTrailingWhitespace(_ text: String) -> String {
        var scalars = Substring(text)
        while let last = scalars.last, last.isWhitespace || last.isNewline {
            scalars.removeLast()
        }
        return String(scalars)
    }
}
