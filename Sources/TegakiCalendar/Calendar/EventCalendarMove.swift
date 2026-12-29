import EventKit
import Foundation
import Layout

/// 1.7 (the owner's request of 2026-12-25: the calendar of an event made here could not be changed here): what the save of
/// the event sheet does to the calendar of an event that is already there.
///
/// It travels in the draft (`EventDraft.calendarMove`), made by the form of the edit sheet (`EventEditorForm.calendarMove`).
/// The default, of every draft made as before, is `.keep`: the draft's `calendarId` is then not read by a write of an
/// existing event, as since M3b.
enum EventCalendarMove: Equatable {
    /// The calendar is not changed.
    case keep
    /// The calendar is changed to the draft's, and nothing else: no field is written.
    case only
    /// The calendar is changed to the draft's, and the fields (or the repeat) with it.
    case withOthers
}

/// The rules of the change (pure). What EventKit does was measured on simulators (local calendars, iOS 27.2 and 27.3):
/// - a calendar set on any occurrence, saved for any span, moves the **whole series**, the occurrences changed on their own
///   and the deleted ones with it, and the three identifiers stay (within one account);
/// - the calendar and any other field of a repeating event in one save **tear the series in two** (the earlier occurrences
///   stay in the old calendar), even a trimmed end of the notes. So for a series the calendar goes alone, first and for
///   all, and the fields after it, before anything is committed (`EventKitService.runMove`);
/// - an all-day series that comes into a calendar where a part split off it is gets another end there (`endsPutBack`).
enum EventCalendarRule {
    /// Whether the row only shows the calendar: a calendar that cannot be changed, an invitation from someone else
    /// (EventKit refuses it) and an event with guests (moving it can drop them). An occurrence changed on its own
    /// (`.detached`) is no lock here: its series moves with it.
    static func isLocked(_ lock: RepeatLock) -> Bool {
        switch lock {
        case .readOnly, .invitation, .attendees: return true
        case .open, .detached: return false
        }
    }

    /// The calendars of the edit sheet's row: every calendar that takes new events, in the settings' order, and the event's
    /// own (`current`) even when it is not among them. A locked event has its own alone, so its row stays as it was.
    static func choices(current: CalendarOption, all: [CalendarOption], lock: RepeatLock) -> [CalendarOption] {
        guard !isLocked(lock) else { return [current] }
        let writable = all.filter { $0.acceptsNewEvents }
        return writable.contains { $0.id == current.id } ? writable : [current] + writable
    }

    /// The calendars of `options` in another account than the calendar `id`'s: a series goes there with its calendar alone
    /// changed (`Refusal.account`). The edit sheet's form gets them (`EventEditorForm.openedForEdit`), so that 「保存」 says so
    /// before it asks which occurrences the other changes are for.
    static func otherAccounts(_ options: [CalendarOption], than id: String) -> Set<String> {
        guard let own = options.first(where: { $0.id == id })?.account else { return [] }
        return Set(options.filter { $0.account != own }.map(\.id))
    }

    /// 1.8: whether the calendar `id` is one of `options` and off in the settings' 「表示するカレンダー」: an event in it is not on
    /// the paper.
    static func isHidden(_ id: String, in options: [CalendarOption]) -> Bool {
        !MUT("RF-129") && (options.first { $0.id == id }?.isHidden ?? false)
    }

    /// 1.8: the toast after the sheet's save: `text`, or, for a calendar that is not shown, that the event is saved and will
    /// not be on the paper (it stays as long as an error's: it is two sentences).
    static func savedToast(_ id: String, in options: [CalendarOption], else text: String) -> (text: String, duration: TimeInterval) {
        guard let option = options.first(where: { $0.id == id }), option.isHidden, !MUT("RF-130") else { return (text, ToastView.duration) }
        return (L.format("toast.event.hiddenCalendar", option.title), ToastView.errorDuration)
    }

    /// Why a move is refused before anything is written, or committed (the raw value is the log's code).
    enum Refusal: String, Error {
        /// The new calendar takes no events (it was changed since the sheet opened).
        case target
        /// The event itself may not move (`isLocked`; it was changed since the sheet opened).
        case lock
        /// A series to another account together with other fields: EventKit may make the event anew there, and the second
        /// step would write the old one. The calendar alone is one save and goes through. The edit sheet's form says it
        /// first (`EventFormError.calendarAlone`); this is for a calendar whose account changed since the sheet opened.
        case account
        /// The series would not be in the new calendar as it was in the old one (`EventKitService.runMove` looks before the commit).
        case series
        /// 「以降すべて」 with other fields for a series that `showsOneMore`. From a later occurrence EventKit loses the one before it, and
        /// east of UTC the last one too; to all-day there would be one or two more (`EventDayTurn` counts the one that is only shown).
        case future

        var error: EventWriteError {
            switch self {
            case .target, .lock, .series: return .readOnlyCalendar
            case .account: return .calendarAlone
            case .future: return .repeatFutureBlocked
            }
        }
    }

    static func refusal(targetAccepts: Bool, lock: RepeatLock, recurring: Bool, sameAccount: Bool, move: EventCalendarMove) -> Refusal? {
        if isLocked(lock) { return .lock }
        if !targetAccepts { return .target }
        if recurring, !sameAccount, move == .withOthers { return .account }
        return nil
    }

    /// The days the rules end on. EventKit keeps the end of an all-day series in UTC.
    static func lastDays(_ rules: [EKRecurrenceRule]?, in calendar: Calendar = EventRepeat.utcCalendar) -> [DayKey?] {
        (rules ?? []).map { $0.recurrenceEnd?.endDate.map { DayKey($0, calendar: calendar) } }
    }

    /// The rules of an all-day series with the last days they had (`was`), to be written again when the new calendar gave them
    /// others (`now`); nil: nothing to put back, or a rule that cannot be copied (`EventRepeat.splitBlocked`). EventKit reads
    /// the end it keeps in UTC as a time of this device when it places the series, and where a part that was split off it is
    /// in the new calendar it writes that day's: east of UTC one day on, each time, so the day of the split had two events
    /// (Tokyo, London in summer); west of it an end at 0:00 loses its day (New York, the last one deleted), and is not seen
    /// before the commit either.
    static func endsPutBack(was: [EKRecurrenceRule]?, now: [EKRecurrenceRule]?, allDay: Bool, device: Calendar) -> [EKRecurrenceRule]? {
        let days = lastDays(was), early = zip(lastDays(now, in: device), days).contains { ($0?.dayNumber ?? 0) < ($1?.dayNumber ?? 0) }
        guard let was, allDay, early || lastDays(now) != days, !EventRepeat.splitBlocked(rules: was.map(RuleFacts.init)) else { return nil }
        return zip(was, days).map { rule, day in
            EventRepeat.rule(like: rule, end: day.map { EKRecurrenceEnd(end: EventRepeat.lastSecond(of: $0, calendar: device)) } ?? rule.recurrenceEnd)
        }
    }

    /// A timed series without a time zone that ends after a number of times (another app or a file makes one): the store has one
    /// occurrence less than that number, and a reading shows that one too while a save waits for its commit (measured, in every
    /// zone). The look would refuse whatever is asked for it, so it gets none: the calendar alone, 「この回だけ」 and 「以降すべて」 from its
    /// first one come out right, and the rest is refused before anything is written (`Refusal.future`).
    static func showsOneMore(_ item: EKEvent) -> Bool {
        !item.isAllDay && item.timeZone == nil && (item.recurrenceRules?.first?.recurrenceEnd?.occurrenceCount ?? 0) > 0
    }

    /// An event of a calendar as it must still be there, as often, when a series has moved.
    struct Placed: Hashable {
        var calendar: String
        var title: String
        var allDay: Bool
        var start: Date
        var end: Date
    }
}

/// The calendars of one account in the row's list. The headings are there only when the list has two accounts or more (two
/// accounts can have calendars of the same name).
struct CalendarGroup: Identifiable, Equatable {
    var id: String
    /// The account's name; nil = no heading.
    var title: String?
    var calendars: [CalendarOption]

    /// `options` by account (`CalendarOption.account`: two accounts of one name are two), the accounts and the calendars in
    /// the order they come.
    static func groups(_ options: [CalendarOption]) -> [CalendarGroup] {
        var accounts: [String] = []
        for option in options where !accounts.contains(option.account) { accounts.append(option.account) }
        return accounts.map { account in
            let calendars = options.filter { $0.account == account }
            let title = calendars.first?.sourceTitle ?? ""
            return CalendarGroup(id: account, title: accounts.count > 1 && !title.isEmpty ? title : nil, calendars: calendars)
        }
    }
}

// MARK: - The write

extension EventKitService {
    /// 1.7: `update` for a draft whose `calendarMove` is not `.keep`: moves the fetched event `eventId` to the calendar
    /// `draft.calendarId` and writes the draft's fields for `span` when there are any (`.withOthers`). `update` itself is not
    /// changed and never changes the calendar: it is called here with the calendar already placed
    /// (a split of the series places it itself, `placeSplit`).
    ///
    /// Everything is checked before the first write, on the event as the sheet's check read it anew: access, the event, its
    /// calendar (after the placing `update` would see the new one), the range (when fields are written), the new calendar
    /// (still there, still taking events), the lock and the account (`EventCalendarRule.refusal`). Another device may have moved it there meanwhile:
    /// then only the fields are written, or nothing.
    ///
    /// Nothing is copied and nothing is removed: the calendar of the stored event is changed and committed once, so there
    /// are never two events, and a refusal leaves the event where it was (`runMove`; for a series also when it would not be as
    /// it was, `look`). After a reset every object read from the store is invalid: the fetched ones are forgotten and the model
    /// reads anew, as after plan S's failure.
    /// The log gets `event calendar move …` or `event calendar fail …`, besides `update`'s own line.
    func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {
        guard accessState.canRead else { throw EventWriteError.noAccess }
        guard let opened = event(withLayoutId: eventId) else { throw EventWriteError.eventNotFound }
        guard let from = opened.calendar, from.allowsContentModifications else { throw EventWriteError.readOnlyCalendar }
        let others = draft.calendarMove == .withOthers
        guard !others || draft.end > draft.start else { throw EventWriteError.invalidRange }
        guard let target = calendar(withId: draft.calendarId) else { throw EventWriteError.calendarNotFound }
        if target.calendarIdentifier == from.calendarIdentifier {
            if others { try update(eventId: eventId, with: draft, span: span) }
            return
        }
        let recurring = isRecurring(eventId: eventId)
        let sameAccount = from.source?.sourceIdentifier == target.source?.sourceIdentifier
        if let refusal = EventCalendarRule.refusal(targetAccepts: Self.acceptsNewEvents(target), lock: Self.repeatNow(of: opened).lock,
                                                   recurring: recurring, sameAccount: sameAccount, move: draft.calendarMove) {
            EventCalendarLog.failed(refusal.rawValue, reset: false)
            throw refusal.error
        }
        guard let item = recurring ? seriesItem(of: opened) : opened else {
            EventCalendarLog.failed("gone", reset: false)
            throw EventWriteError.eventNotFound
        }
        // A new repeat from a later occurrence: `update` splits the series and places the calendar itself (`placeSplit`).
        let first = EventRepeat.isFirst(occurrence: opened.occurrenceDate, masterStart: item.startDate, masterHasRules: item.hasRecurrenceRules)
        let splits = others && EventRepeat.writePath(edit: draft.repeatEdit, recurringNow: recurring, isFirst: first) == .split
        do {
            let fields: (() throws -> Void)? = others ? { try self.update(eventId: eventId, with: draft, span: span) } : nil
            if splits {
                try fields?()
            } else {
                let odd = EventCalendarRule.showsOneMore(item)
                if odd, others, span == .futureEvents, !first || draft.allDay { throw EventCalendarRule.Refusal.future }
                let isAsAsked = recurring && sameAccount && !odd ? look(around: opened, from: from, to: target) : nil
                try Self.runMove(item, to: target, series: recurring, others: fields, writer: StoreSplitWriter(store: store), isAsAsked: isAsAsked)
            }
        } catch {
            EventCalendarLog.failed(EventCalendarLog.code(error), reset: recurring)
            if recurring {
                forgetFetched()
                onStoreReset?()
            }
            throw (error as? EventCalendarRule.Refusal)?.error ?? error as? EventWriteError ?? EventWriteError.failed(error.localizedDescription)
        }
        EventCalendarLog.moved(series: recurring, move: draft.calendarMove, sameAccount: sameAccount)
    }

    /// The look before the commit (`runMove`): whether the two calendars hold what they held when this was called, each as
    /// often, with the series of `opened` in `target`. From a month before `opened` to a year after it: every day more costs
    /// time, and an end that comes later is compared by itself (`EventCalendarRule.lastDays`).
    private func look(around opened: EKEvent, from: EKCalendar, to target: EKCalendar) -> () -> Bool {
        let days = [-31, 370].map { DayKey(opened.startDate).adding(days: $0) }, name = Self.seriesName(of: opened)
        func placed(_ calendar: (EKEvent) -> EKCalendar?) -> [EventCalendarRule.Placed: Int] {
            Dictionary(stored(from: days, in: [from, target]).map { event in
                (EventCalendarRule.Placed(calendar: calendar(event)?.calendarIdentifier ?? "", title: event.title ?? "", allDay: event.isAllDay,
                                          start: event.startDate, end: event.endDate), 1)
            }, uniquingKeysWith: +)
        }
        let asked = placed { Self.seriesName(of: $0) == name ? target : $0.calendar }
        return { placed { $0.calendar } == asked }
    }

    /// The series an event is of: an occurrence changed on its own has its series' external identifier, with 「/RID=…」 after it.
    static func seriesName(of event: EKEvent) -> String {
        let name = (event.calendarItemExternalIdentifier ?? "").components(separatedBy: "/RID=")[0]
        return name.isEmpty ? event.calendarItemIdentifier : name
    }

    /// The item of `opened`'s series, which has its rule: an occurrence changed on its own is an item of its own, and a calendar
    /// saved on that one gives its length (or its being all-day) to all the others too (measured). It itself when there is no such item.
    func seriesItem(of opened: EKEvent) -> EKEvent? {
        func item(_ id: String) -> EKEvent? { store.calendarItem(withIdentifier: id) as? EKEvent }
        guard opened.isDetached else { return item(opened.calendarItemIdentifier) }
        let series = store.calendarItems(withExternalIdentifier: Self.seriesName(of: opened)).compactMap { $0 as? EKEvent }
            .first { $0.hasRecurrenceRules && $0.calendar?.calendarIdentifier == opened.calendar?.calendarIdentifier }
        return series.flatMap { item($0.calendarItemIdentifier) } ?? item(opened.calendarItemIdentifier)
    }

    /// The first step of a split that moves too (plan S, `splitWrite`; after its refresh and its stops, before `runSplit`):
    /// the series' calendar alone, for all the occurrences, not committed; and the new part's, which is a copy of an
    /// occurrence of the old calendar. A throw resets the store, as one of `runSplit`'s.
    static func placeSplit(master: EKEvent, newEvent: EKEvent, in target: EKCalendar, writer: RepeatSplitWriting) throws {
        master.calendar = target
        newEvent.calendar = target
        do {
            try writer.save(master, span: .futureEvents, commit: false)
        } catch {
            writer.reset()
            throw SplitFailure(step: .save1, error: error)
        }
    }

    /// The steps of a move, over the store's writer (the unit tests hand one that throws).
    /// - `series`: `event` is the series' item. Its calendar is placed for all the occurrences, alone: committed at once
    ///   without `others` and a look; else not committed until `others` (`update`, which commits) has written the fields. Any throw
    ///   resets the store: `rollback()` of an occurrence would leave the placed calendar there, and the next save of any
    ///   other event would commit it.
    ///   With `isAsAsked` (within one account; what EventKit shows before the commit in another one was not measured) an end that
    ///   the new calendar changed is put back (`endsPutBack`), and nothing is committed or handed to `others` unless the series
    ///   is there as it was.
    /// - one event: its calendar is set on the object the fields are written to, and one save writes both. A throw takes it
    ///   back from the object (`rollback()`; the calendar by hand too, for an event the store does not have yet).
    static func runMove(_ event: EKEvent, to target: EKCalendar, series: Bool, others: (() throws -> Void)?,
                        writer: RepeatSplitWriting, isAsAsked: (() -> Bool)? = nil) throws {
        let from = event.calendar, rules = event.recurrenceRules
        event.calendar = target
        do {
            if series {
                try writer.save(event, span: .futureEvents, commit: others == nil && isAsAsked == nil)
                if let isAsAsked {
                    if let kept = EventCalendarRule.endsPutBack(was: rules, now: event.recurrenceRules, allDay: event.isAllDay, device: DayKey.deviceCalendar) {
                        event.recurrenceRules = kept
                        try writer.save(event, span: .futureEvents, commit: false)
                    }
                    let sameEnds = EventCalendarRule.lastDays(event.recurrenceRules) == EventCalendarRule.lastDays(rules)
                    guard sameEnds, isAsAsked() else { throw EventCalendarRule.Refusal.series }
                    if others == nil { try writer.commit() }
                }
                try others?()
            } else if let others {
                try others()
            } else {
                try writer.save(event, span: .thisEvent, commit: true)
            }
        } catch {
            if series {
                writer.reset()
            } else {
                event.rollback()
                if event.calendar?.calendarIdentifier != from?.calendarIdentifier { event.calendar = from }
            }
            throw error
        }
    }
}

// MARK: - The log

/// The move's lines of the time log (`SyncTimeLog`, its events room), behind `EventRepeatLog`'s gate (TestFlight and review
/// builds, live only). Words and numbers only: never a calendar's or an account's name, an id, a title or a date.
/// - `event calendar move span=<all|one> other=<0|1> src=<same|other>` when a move went through: a series or one event, with
///   other fields or not, within the account or to another;
/// - `event calendar fail code=<code> reset=<0|1>` when it was refused or threw: `target`, `lock`, `account`, `future` (before any
///   write), `gone` (no item), `series` (the look before the commit), `fields` (the second step; its own
///   `event repeat fail …` line says more), an EventKit error's number, or `other`; `reset=1` for a series: the store was
///   reset and the page read anew (`future`, and a split that stopped before its first write, only read the page anew).
@MainActor
enum EventCalendarLog {
    nonisolated static let codeWords: Set<String> = ["target", "lock", "account", "gone", "series", "future", "fields"]

    static var writes: Bool { EventRepeatLog.writes }

    static func moved(series: Bool, move: EventCalendarMove, sameAccount: Bool) {
        note(movedLine(series: series, move: move, sameAccount: sameAccount))
    }

    static func failed(_ code: String, reset: Bool) {
        note(failedLine(code, reset: reset))
    }

    private static func note(_ line: String) {
        guard writes else { return }
        SyncTimeLog.noteEvent(line)
    }

    nonisolated static func movedLine(series: Bool, move: EventCalendarMove, sameAccount: Bool) -> String {
        "event calendar move span=\(series ? "all" : "one") other=\(move == .withOthers ? 1 : 0) src=\(sameAccount ? "same" : "other")"
    }

    nonisolated static func failedLine(_ code: String, reset: Bool) -> String {
        "event calendar fail code=\(codeWords.contains(code) ? code : EventRepeatLog.code(code)) reset=\(reset ? 1 : 0)"
    }

    /// `fields` for the second step's own error; the number of an error of EventKit (`EKErrorDomain`, and the calendar
    /// store's `EKCADErrorDomain`, whose 1010 is "gone" and 1013 "access denied"); else `other`.
    nonisolated static func code(_ error: Error) -> String {
        if let refusal = error as? EventCalendarRule.Refusal { return refusal.rawValue }
        if error is EventWriteError { return "fields" }
        let error = error as NSError
        guard error.domain == EKErrorDomain || error.domain == "EKCADErrorDomain" else { return "other" }
        return EventRepeatLog.code(String(error.code))
    }
}
