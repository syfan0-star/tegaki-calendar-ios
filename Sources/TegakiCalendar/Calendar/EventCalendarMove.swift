import EventKit
import Foundation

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
///   all, and the fields after it, before anything is committed (`EventKitService.runMove`).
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

    /// Why a move is refused before anything is written (the raw value is the log's code).
    enum Refusal: String {
        /// The new calendar takes no events (it was changed since the sheet opened).
        case target
        /// The event itself may not move (`isLocked`; it was changed since the sheet opened).
        case lock
        /// A series to another account together with other fields: EventKit may make the event anew there, and the second
        /// step would write the old one. The calendar alone is one save and goes through. The edit sheet's form says it
        /// first (`EventFormError.calendarAlone`); this is for a calendar whose account changed since the sheet opened.
        case account

        var error: EventWriteError {
            switch self {
            case .target, .lock: return .readOnlyCalendar
            case .account: return .calendarAlone
            }
        }
    }

    static func refusal(targetAccepts: Bool, lock: RepeatLock, recurring: Bool, sameAccount: Bool, move: EventCalendarMove) -> Refusal? {
        if isLocked(lock) { return .lock }
        if !targetAccepts { return .target }
        if recurring, !sameAccount, move == .withOthers { return .account }
        return nil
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
    /// are never two events, and a refusal leaves the event where it was (`runMove`). After a reset every object read from
    /// the store is invalid: the fetched ones are forgotten and the model reads anew, as after plan S's failure.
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
                try Self.runMove(item, to: target, series: recurring, others: fields, writer: StoreSplitWriter(store: store))
            }
        } catch {
            EventCalendarLog.failed(EventCalendarLog.code(error), reset: recurring)
            if recurring {
                forgetFetched()
                onStoreReset?()
            }
            throw error as? EventWriteError ?? EventWriteError.failed(error.localizedDescription)
        }
        EventCalendarLog.moved(series: recurring, move: draft.calendarMove, sameAccount: sameAccount)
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
    ///   without `others`; else not committed until `others` (`update`, which commits) has written the fields. Any throw
    ///   resets the store: `rollback()` of an occurrence would leave the placed calendar there, and the next save of any
    ///   other event would commit it.
    /// - one event: its calendar is set on the object the fields are written to, and one save writes both. A throw takes it
    ///   back from the object (`rollback()`; the calendar by hand too, for an event the store does not have yet).
    static func runMove(_ event: EKEvent, to target: EKCalendar, series: Bool, others: (() throws -> Void)?,
                        writer: RepeatSplitWriting) throws {
        let from = event.calendar
        event.calendar = target
        do {
            if series {
                try writer.save(event, span: .futureEvents, commit: others == nil)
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
/// - `event calendar fail code=<code> reset=<0|1>` when it was refused or threw: `target`, `lock`, `account` (before any
///   write), `gone` (no item), `fields` (the second step; its own `event repeat fail …` line says more), an EventKit
///   error's number, or `other`; `reset=1` for a series: the store was reset and the page read anew (a split that stopped before
///   its first write only reads the page anew).
@MainActor
enum EventCalendarLog {
    nonisolated static let codeWords: Set<String> = ["target", "lock", "account", "gone", "fields"]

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
        if error is EventWriteError { return "fields" }
        let error = error as NSError
        guard error.domain == EKErrorDomain || error.domain == "EKCADErrorDomain" else { return "other" }
        return EventRepeatLog.code(String(error.code))
    }
}
