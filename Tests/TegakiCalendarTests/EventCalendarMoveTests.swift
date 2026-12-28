import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (the owner's request of 2026-12-25): the calendar of an event that is already there can be changed in the edit
// sheet. The rules, the question, the way of writing (over a writer that throws where it is told), the demo book and the
// log lines. The unit tests' host has no calendar access (0m-18), so what EventKit itself does was measured outside the
// repository with calendars of the simulator; what a unit test can hold is the order of the steps, what is undone, and
// that nothing of the old way changed (the frozen classes).
// The mutations of docs/R1_7_CONTRACT.md §5.7 it must notice: CM-1 (the calendar and the fields in one save: the series is
// torn in two), CM-2 (no reset after a refused second step), CM-3 (an invitation's calendar can be picked), CM-4 (one
// occurrence offered for the calendar alone), CM-5 (another account with other fields goes through), CM-6 (every edit moves
// the calendar), CM-7 (the calendar alone is written with the fields), CM-8 (the new calendar is never written),
// CM-9 (a new repeat from a later occurrence leaves both parts in the old calendar), CM-10 (`updateMoving` hands a series on as
// one event: torn in two), CM-11 (every calendar counts as of the same account), CM-12 (another account with other fields is
// refused only after the question), CM-13 (a refused save's red text stays out of sight), CM-14 (the sheet does not come back
// to the calendar's row); the look before a series is committed: CM-15 (an end that the new calendar changed is not put back: the
// day of an earlier split has two events), CM-16 (it is put back as a time in UTC: a day late again), CM-17 (another last day
// is not seen), CM-18 (a series that is not as it was is committed), CM-19 (the commit does not wait for the look), CM-20 (a
// rule that cannot be copied is written anew), CM-21 (`updateMoving` asks for no look), CM-22 (the look does not see in which
// calendar an event is), CM-23 (this refusal is told as an unknown error), CM-24 (an end that is read as the day before, west of
// UTC, is not put back), CM-25 (the log does not say that the look refused), CM-26 (a series that shows one occurrence more before
// the commit is looked at too: its calendar can never be changed), CM-27 (one with a time zone is not looked at either), CM-28 (nor an
// all-day one), CM-29 (「以降すべて」 with other fields goes through for that series: two occurrences are lost), CM-30 (it does when the
// series turns to all-day: one more), CM-31 (this refusal does not say 「この回だけ」).

@MainActor
final class EventCalendarMoveTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0, _ second: Int = 0) -> Date {
        tokyo.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute, second: second))!
    }

    private func draft(title: String = "Meeting", notes: String = "first line", start: Date? = nil) -> EventDraft {
        EventDraft(title: title, allDay: false, start: start ?? at(18, 10), end: at(18, 11), calendarId: "a",
                   location: "Room A", notes: notes)
    }

    /// The form as the edit sheet makes it.
    private func editForm(_ draft: EventDraft) -> EventEditorForm {
        var form = EventEditorForm(draft: draft, calendar: tokyo)
        form.openedForEdit(calendarId: draft.calendarId)
        return form
    }

    private func saved(_ form: EventEditorForm, _ calendarId: String, line: UInt = #line) throws -> EventDraft {
        try XCTUnwrap(try? form.draft(calendarId: calendarId).get(), line: line)
    }

    private func option(_ id: String, source: String = "S", writable: Bool = true, subscribed: Bool = false,
                        birthday: Bool = false, account: String = "") -> CalendarOption {
        var option = CalendarOption(id: id, title: id.uppercased(), colorHex: "#000000", sourceTitle: source, isWritable: writable,
                                    isSubscribed: subscribed, isBirthday: birthday)
        option.sourceId = account
        return option
    }

    // MARK: - What the save does to the calendar

    /// A new event's form, and every form made as before, never moves the calendar: it is where the event is created.
    func testAFormThatWasNotOpenedForEditNeverMoves() throws {
        let form = EventEditorForm(draft: draft(), calendar: tokyo)
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
        XCTAssertEqual(try saved(form, "b").calendarMove, .keep)
        XCTAssertEqual(draft().calendarMove, .keep, "every draft of before")
        XCTAssertEqual(EventDraft(range: EventRange(start: at(18, 10), end: at(18, 11), allDay: false), calendarId: "a").calendarMove, .keep)
    }

    /// The same calendar: the old way, whatever else changed (CM-6).
    func testTheSameCalendarIsKept() throws {
        var form = editForm(draft())
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
        form.title = "Another title"
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
    }

    /// Another calendar and nothing else: `.only`. What the form itself tidies (the end of the notes, white space round the
    /// title and the place, the seconds of the start) is no change of the person's: writing it back tore a series in two.
    func testTheCalendarAloneIsTold() throws {
        XCTAssertEqual(try saved(editForm(draft()), "b").calendarMove, .only)
        XCTAssertEqual(try saved(editForm(draft(title: " Meeting ", notes: "first line\n\n")), "b").calendarMove, .only)
        XCTAssertEqual(try saved(editForm(draft(start: at(18, 10, 0, 30))), "b").calendarMove, .only)
        let kept = try saved(editForm(draft()), "b")
        XCTAssertEqual(kept.calendarId, "b")
        XCTAssertEqual(kept.repeatEdit, .keep)

        var back = editForm(draft())
        back.title = "x"
        back.title = "Meeting"
        XCTAssertEqual(try saved(back, "b").calendarMove, .only, "typed and typed back")
    }

    /// Another calendar and any one field: `.withOthers`.
    func testAnyOtherFieldIsTold() throws {
        let changes: [(String, (inout EventEditorForm) -> Void)] = [
            ("title", { $0.title = "New" }),
            ("location", { $0.location = "Room B" }),
            ("notes", { $0.notes = "second line" }),
            ("start", { $0.setStartTime(minute: 9 * 60) }),
            ("end", { $0.setEndTime(minute: 12 * 60) }),
            ("all-day", { $0.setAllDay(true) }),
            ("repeat", { $0.setRepeat(RepeatChoice(frequency: .weekly, end: .never)) }),
        ]
        for (name, change) in changes {
            var form = editForm(draft())
            change(&form)
            XCTAssertEqual(try saved(form, "b").calendarMove, .withOthers, name)
            XCTAssertEqual(form.calendarMove(to: "b"), .withOthers, name)
            XCTAssertEqual(form.calendarMove(to: "a"), .keep, name)
        }
    }

    /// The calendar alone: nothing of the form is written, so nothing of it is refused. An event without a title, or without a
    /// length, made elsewhere, can be moved as it is; with any other change, and in its own calendar, today's checks hold.
    func testTheCalendarAloneIsNotCheckedLikeTheFields() throws {
        let untitled = try saved(editForm(draft(title: "")), "b")
        XCTAssertEqual(untitled.calendarMove, .only)
        XCTAssertEqual(untitled.calendarId, "b")
        XCTAssertEqual(editForm(draft(title: "")).draft(calendarId: "a"), .failure(.emptyTitle), "its own calendar")
        var emptied = editForm(draft())
        emptied.title = " "
        XCTAssertEqual(emptied.draft(calendarId: "b"), .failure(.emptyTitle), "a title taken away is a change")
        var ended = editForm(draft())
        ended.setEndTime(minute: 9 * 60)
        XCTAssertEqual(ended.draft(calendarId: "b"), .failure(.endBeforeStart))
        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {",
                                  in: try Self.flatCode("Calendar/EventCalendarMove.swift"))
        XCTAssertEqual(Self.count("guard !others || draft.end > draft.start else { throw EventWriteError.invalidRange }", in: body), 1, body)
    }

    // MARK: - Another account

    /// The calendars of the other accounts; two accounts of one name are two (their ids tell them).
    func testTheCalendarsOfAnotherAccount() {
        let options = [option("a"), option("b"), option("c", source: "T")]
        XCTAssertEqual(EventCalendarRule.otherAccounts(options, than: "a"), ["c"])
        XCTAssertEqual(EventCalendarRule.otherAccounts(options, than: "c"), ["a", "b"])
        XCTAssertEqual(EventCalendarRule.otherAccounts([option("a"), option("b")], than: "a"), [])
        XCTAssertEqual(EventCalendarRule.otherAccounts(options, than: "x"), [], "not in the list: the service checks it")
        let twins = [option("a", account: "1"), option("b", account: "2"), option("c", account: "1")]
        XCTAssertEqual(EventCalendarRule.otherAccounts(twins, than: "a"), ["b"], "of one name, but another account")
    }

    /// A repeating event that is to go to another account together with other changes is refused by the form, before the
    /// question, in words of its own under the 「繰り返し」 rows (CM-12); the calendar alone goes through, and so do other
    /// changes within the account.
    func testAnotherAccountTakesTheCalendarAlone() throws {
        var form = EventEditorForm(draft: draft(), calendar: tokyo)
        form.openedForEdit(calendarId: "a", alone: ["c"])
        XCTAssertEqual(try saved(form, "c").calendarMove, .only)
        form.title = "New"
        XCTAssertEqual(form.draft(calendarId: "c"), .failure(.calendarAlone))
        XCTAssertEqual(try saved(form, "b").calendarMove, .withOthers)
        XCTAssertEqual(try saved(form, "a").calendarMove, .keep)
        form.title = ""
        XCTAssertEqual(form.draft(calendarId: "c"), .failure(.emptyTitle), "today's checks come first")

        XCTAssertTrue(EventFormError.calendarAlone.isRepeatError)
        XCTAssertEqual(EventFormError.calendarAlone.errorDescription, EventWriteError.calendarAlone.errorDescription)
        XCTAssertTrue(L.text("event.error.calendarAlone").hasPrefix("まだ保存していません。繰り返しの予定を"), L.text("event.error.calendarAlone"))
        let sheet = try Self.flatCode("Views/EventEditorSheet.swift")
        XCTAssertEqual(Self.count("if case .edit(_, let recurring) = mode { form.openedForEdit(calendarId: draft.calendarId, "
                                  + "alone: recurring ? EventCalendarRule.otherAccounts(calendars, than: draft.calendarId) : []) }", in: sheet), 1,
                       "an edit alone, and a repeating event alone")
    }

    // MARK: - The list

    /// Every calendar that takes events, in the settings' order, the event's own among them.
    func testTheChoicesOfAnOpenEvent() {
        let all = [option("a"), option("feed", writable: false, subscribed: true), option("b"),
                   option("days", writable: false, birthday: true), option("c", source: "T")]
        for lock in [RepeatLock.open, .detached] {
            XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: all, lock: lock).map(\.id), ["a", "b", "c"],
                           "\(lock): an occurrence changed on its own moves with its series")
        }
        XCTAssertEqual(EventCalendarRule.choices(current: option("x"), all: all, lock: .open).map(\.id), ["x", "a", "b", "c"],
                       "the event's own calendar is always there")
        XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [option("a")], lock: .open).map(\.id), ["a"])
        XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [], lock: .open).map(\.id), ["a"])
    }

    /// Where EventKit refuses, or guests would be lost, the row only shows the calendar (CM-3).
    func testALockedEventHasItsOwnCalendarOnly() {
        for lock in [RepeatLock.readOnly, .invitation, .attendees] {
            XCTAssertTrue(EventCalendarRule.isLocked(lock), "\(lock)")
            XCTAssertEqual(EventCalendarRule.choices(current: option("a"), all: [option("a"), option("b")], lock: lock).map(\.id), ["a"], "\(lock)")
        }
        XCTAssertFalse(EventCalendarRule.isLocked(.open))
        XCTAssertFalse(EventCalendarRule.isLocked(.detached))
    }

    /// The headings are the accounts, only when there are two or more; the order stays.
    func testTheListIsGroupedByAccount() {
        let one = CalendarGroup.groups([option("a"), option("b")])
        XCTAssertEqual(one.map(\.title), [nil])
        XCTAssertEqual(one.map { $0.calendars.map(\.id) }, [["a", "b"]])
        let two = CalendarGroup.groups([option("a"), option("b", source: "T"), option("c")])
        XCTAssertEqual(two.map(\.title), ["S", "T"])
        XCTAssertEqual(two.map { $0.calendars.map(\.id) }, [["a", "c"], ["b"]])
        XCTAssertEqual(CalendarGroup.groups([]), [])
        XCTAssertEqual(CalendarGroup.groups([option("a"), option("b", source: "")]).map(\.title), ["S", nil], "no empty heading")
        let twins = CalendarGroup.groups([option("a", account: "1"), option("b", account: "2"), option("c", account: "1")])
        XCTAssertEqual(twins.map(\.title), ["S", "S"], "two accounts of one name")
        XCTAssertEqual(twins.map { $0.calendars.map(\.id) }, [["a", "c"], ["b"]])
    }

    // MARK: - The question

    /// The calendar alone: one sentence, one way on (CM-4); with other fields the two ways, which are about those fields; with
    /// the repeat its own question, the calendar's sentence before it.
    func testTheQuestionOfASeries() {
        let kinds: [(EventCalendarMove, RecurrenceScopeKind, RecurrenceScopeKind, Bool)] = [
            (.keep, .save, .save, true), (.keep, .rule, .rule, false), (.keep, .ruleOff, .ruleOff, false),
            (.only, .save, .calendar, false), (.withOthers, .save, .calendarAndMore, true),
            (.withOthers, .rule, .calendarAndRule, false), (.withOthers, .ruleOff, .calendarAndRuleOff, false),
        ]
        for (move, asked, shown, both) in kinds {
            XCTAssertEqual(asked.with(move), shown, "\(move) \(asked)")
            XCTAssertEqual(shown.offersThisEvent, both, "\(shown)")
        }
        XCTAssertEqual(RecurrenceScopeKind.delete.with(.keep), .delete)

        let calendar = L.text("recurrence.message.calendar")
        XCTAssertEqual(RecurrenceScopeKind.calendar.message, calendar)
        XCTAssertEqual(RecurrenceScopeKind.calendarAndMore.message, L.text("recurrence.message.calendarAndMore"))
        XCTAssertEqual(RecurrenceScopeKind.calendarAndRule.message, calendar + "\n" + L.text("recurrence.message.rule"))
        XCTAssertEqual(RecurrenceScopeKind.calendarAndRuleOff.message, calendar + "\n" + L.text("recurrence.message.ruleOff"))
        XCTAssertEqual(RecurrenceScopeKind.save.message, L.text("recurrence.message.save"))
        XCTAssertEqual(RecurrenceScopeKind.delete.message, L.text("recurrence.message.delete"))
        XCTAssertEqual(RecurrenceScopeKind.rule.message, L.text("recurrence.message.rule"))
        XCTAssertEqual(RecurrenceScopeKind.ruleOff.message, L.text("recurrence.message.ruleOff"))
        XCTAssertEqual(RecurrenceScopeKind.calendar.goOn, L.text("recurrence.allEvents"))
        for kind in [RecurrenceScopeKind.save, .delete, .rule, .ruleOff, .calendarAndMore, .calendarAndRule, .calendarAndRuleOff] {
            XCTAssertEqual(kind.goOn, L.text("recurrence.futureEvents"), "\(kind)")
        }
    }

    // MARK: - What is refused before anything is written

    func testTheRefusals() {
        func refusal(accepts: Bool = true, lock: RepeatLock = .open, recurring: Bool = false, same: Bool = true,
                     move: EventCalendarMove = .only) -> EventCalendarRule.Refusal? {
            EventCalendarRule.refusal(targetAccepts: accepts, lock: lock, recurring: recurring, sameAccount: same, move: move)
        }
        XCTAssertNil(refusal())
        XCTAssertNil(refusal(recurring: true, move: .withOthers))
        XCTAssertNil(refusal(lock: .detached, recurring: true))
        XCTAssertNil(refusal(same: false, move: .withOthers), "one event: one save")
        XCTAssertNil(refusal(recurring: true, same: false, move: .only), "the calendar alone: one save")
        XCTAssertEqual(refusal(recurring: true, same: false, move: .withOthers), .account)
        XCTAssertEqual(refusal(accepts: false), .target)
        for lock in [RepeatLock.readOnly, .invitation, .attendees] {
            XCTAssertEqual(refusal(lock: lock), .lock, "\(lock)")
        }
        XCTAssertEqual(EventCalendarRule.Refusal.account.error, .calendarAlone)
        XCTAssertEqual(EventCalendarRule.Refusal.target.error, .readOnlyCalendar)
        XCTAssertEqual(EventCalendarRule.Refusal.lock.error, .readOnlyCalendar)
        XCTAssertEqual(EventCalendarRule.Refusal.series.error, .readOnlyCalendar)
        XCTAssertEqual(EventCalendarRule.Refusal.future.error, .repeatFutureBlocked, "it says 「この回だけ」, which goes through (CM-31)")
        XCTAssertEqual(EventWriteError.calendarAlone.errorDescription, L.text("event.error.calendarAlone"))
    }

    // MARK: - The steps of the write

    /// Records the calls and throws at the n-th save.
    private final class FakeWriter: RepeatSplitWriting {
        var calls: [String] = []
        var calendars: [String?] = []
        var throwsAt: Int?
        /// What the store makes of the event in a save, by its number.
        var slips: ((EKEvent, Int) -> Void)?
        let failure = NSError(domain: EKErrorDomain, code: 6)

        func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws {
            calls.append("save \(span == .futureEvents ? "future" : "this") commit=\(commit)")
            calendars.append(event.calendar?.title)
            if throwsAt == calendars.count { throw failure }
            slips?(event, calendars.count)
        }

        func commit() throws { calls.append("commit") }
        func reset() { calls.append("reset") }
    }

    private func stored(_ store: EKEventStore = EKEventStore()) -> (EKEvent, EKCalendar) {
        let from = EKCalendar(for: .event, eventStore: store)
        from.title = "A"
        let target = EKCalendar(for: .event, eventStore: store)
        target.title = "B"
        let event = EKEvent(eventStore: store)
        event.calendar = from
        event.title = "Meeting"
        return (event, target)
    }

    /// A series: the calendar goes alone and first, for all; the other fields come after it, before anything is committed
    /// (CM-1: both in one save left the earlier occurrences in the old calendar and the later ones in the new one).
    func testASeriesMovesWholeBeforeTheOtherFieldsAreWritten() throws {
        let (event, target) = stored()
        let writer = FakeWriter()
        try EventKitService.runMove(event, to: target, series: true, others: {
            writer.calls.append("others in \(event.calendar?.title ?? "none")")
        }, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false", "others in B"])
        XCTAssertEqual(writer.calendars, ["B"])

        let (alone, there) = stored()
        let one = FakeWriter()
        try EventKitService.runMove(alone, to: there, series: true, others: nil, writer: one)
        XCTAssertEqual(one.calls, ["save future commit=true"], "the calendar alone to another account: one save, no field written")
        XCTAssertEqual(alone.title, "Meeting")
    }

    /// `yyyy-MM-ddTHH:mm:ssZ`.
    private func utc(_ text: String) throws -> Date { try XCTUnwrap(ISO8601DateFormatter().date(from: text)) }

    private func calendar(_ zone: String) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return calendar
    }

    private func everyOtherMonday(until end: String?) throws -> EKRecurrenceRule {
        EKRecurrenceRule(recurrenceWith: .weekly, interval: 2, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday)], daysOfTheMonth: nil,
                         monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil,
                         end: try end.map { EKRecurrenceEnd(end: try utc($0)) })
    }

    /// The last day of an all-day series, as EventKit keeps it (in UTC), is put back when the new calendar gave it another one, as
    /// the repeat's own editor writes it: the last second of that day on this device (CM-16).
    func testTheLastDayOfAnAllDaySeriesIsPutBack() throws {
        let kept = "2027-04-21T23:59:59Z", slipped = "2027-04-22T23:59:59Z", midnight = "2027-04-21T00:00:00Z"
        for (zone, end) in [("Asia/Tokyo", "2027-04-21T14:59:59Z"), ("Europe/London", "2027-04-21T22:59:59Z"),
                            ("America/New_York", "2027-04-22T03:59:59Z"), ("Pacific/Kiritimati", "2027-04-21T09:59:59Z")] {
            let device = try calendar(zone)
            func back(_ was: String?, _ now: String?, allDay: Bool = true) throws -> [EKRecurrenceRule]? {
                EventCalendarRule.endsPutBack(was: [try everyOtherMonday(until: was)], now: [try everyOtherMonday(until: now)], allDay: allDay, device: device)
            }
            let rule = try XCTUnwrap(try back(kept, slipped)?.first, zone)
            XCTAssertEqual(rule.recurrenceEnd?.endDate, try utc(end), zone)
            XCTAssertEqual([rule.frequency.rawValue, rule.interval, rule.daysOfTheWeek?.first?.dayOfTheWeek.rawValue], [1, 2, 2], "the rest of the rule")
            XCTAssertEqual(try back(midnight, slipped)?.first?.recurrenceEnd?.endDate, try utc(end), "as a split leaves it, \(zone)")
            XCTAssertNotNil(try back(kept, nil), "an end that is gone")
            XCTAssertNil(try back("2027-04-21T04:00:00Z", kept), "the same day at another time is nothing (New York)")
            XCTAssertEqual(try back(midnight, midnight) != nil, zone == "America/New_York", "read here as the day before (CM-24)")
            XCTAssertNil(try back(nil, nil), "without an end")
            XCTAssertNil(try back(kept, slipped, allDay: false), "a series with times keeps its end as it is")
        }
        let tokyo = try calendar("Asia/Tokyo"), now = [try everyOtherMonday(until: slipped)]
        XCTAssertNil(EventCalendarRule.endsPutBack(was: nil, now: now, allDay: true, device: tokyo))
        let count = EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: EKRecurrenceEnd(occurrenceCount: 9))
        XCTAssertNil(EventCalendarRule.endsPutBack(was: [count], now: [count], allDay: true, device: tokyo), "a count is no day")
        XCTAssertEqual(EventCalendarRule.endsPutBack(was: [count], now: now, allDay: true, device: tokyo)?.first?.recurrenceEnd?.occurrenceCount, 9)
    }

    /// A rule of another app that a copy would change (its week starts on Sunday, which no copy can say) is not written anew: the
    /// move is refused then (CM-20).
    func testARuleThatCannotBeCopiedIsNotWrittenAnew() throws {
        final class SundayWeeks: EKRecurrenceRule { override var firstDayOfTheWeek: Int { 1 } }
        let rule = SundayWeeks(recurrenceWith: .weekly, interval: 2, daysOfTheWeek: [.init(.sunday), .init(.monday)], daysOfTheMonth: nil, monthsOfTheYear: nil,
                               weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: EKRecurrenceEnd(end: try utc("2027-04-21T23:59:59Z")))
        XCTAssertNil(EventCalendarRule.endsPutBack(was: [rule], now: [try everyOtherMonday(until: "2027-04-22T23:59:59Z")], allDay: true,
                                                   device: try calendar("Asia/Tokyo")))
    }

    private func series(allDay: Bool = true, until end: String? = "2027-04-21T23:59:59Z") throws -> (EKEvent, EKCalendar) {
        let (event, target) = stored()
        event.isAllDay = allDay
        event.startDate = try utc("2027-04-19T12:00:00Z")
        event.endDate = event.startDate
        event.recurrenceRules = [try everyOtherMonday(until: end)]
        return (event, target)
    }

    /// A series within the account: nothing is committed before the look, and an end that the save changed is put back first, in a
    /// save of its own (CM-15, CM-18, CM-19).
    func testASeriesIsLookedAtBeforeTheCommit() throws {
        func moved(allDay: Bool = true, slips: String? = nil, again: String? = nil, asAsked: Bool = true,
                   others: Bool = false) throws -> (calls: [String], end: Date?) {
            let (event, target) = try series(allDay: allDay)
            let late = [try everyOtherMonday(until: slips)], kept = [try everyOtherMonday(until: again ?? "2027-04-21T23:59:59Z")]
            let writer = FakeWriter()
            var written: Date?
            writer.slips = { event, save in
                if save == 2 { written = event.recurrenceRules?.first?.recurrenceEnd?.endDate }
                if save == 2 || slips != nil { event.recurrenceRules = save == 1 ? late : kept }
            }
            do {
                try EventKitService.runMove(event, to: target, series: true, others: others ? { writer.calls.append("others") } : nil, writer: writer) {
                    writer.calls.append("look")
                    return asAsked
                }
            } catch {
                XCTAssertEqual(error as? EventCalendarRule.Refusal, .series)
                writer.calls.append("refused")
            }
            XCTAssertEqual(Set(writer.calendars), ["B"])
            return (writer.calls, written)
        }
        let save = "save future commit=false", day = "2027-04-22T23:59:59Z"
        XCTAssertEqual(try moved().calls, [save, "look", "commit"], "the calendar alone")
        XCTAssertEqual(try moved(others: true).calls, [save, "look", "others"], "with other fields: they commit")
        let back = try moved(slips: day)
        XCTAssertEqual(back.calls, [save, save, "look", "commit"], "the end is put back")
        XCTAssertEqual(back.end, DayKey(year: 2027, month: 4, day: 22).startOfDay().addingTimeInterval(-1))
        XCTAssertEqual(try moved(slips: day, others: true).calls, [save, save, "look", "others"])

        XCTAssertEqual(try moved(asAsked: false).calls, [save, "look", "reset", "refused"], "not as it was: nothing is committed")
        XCTAssertEqual(try moved(asAsked: false, others: true).calls, [save, "look", "reset", "refused"])
        XCTAssertEqual(try moved(allDay: false, slips: day).calls, [save, "reset", "refused"], "another last day, however far it is (CM-17)")
        XCTAssertEqual(try moved(slips: day, again: day).calls, [save, save, "reset", "refused"], "and after it was put back")
    }

    /// Before the commit a timed series without a time zone and with a count shows one occurrence more than there will be: with a
    /// look its calendar could never be changed (CM-26). Every other series is looked at (CM-27, CM-28).
    func testOnlyASeriesThatShowsOneMoreIsNotLookedAt() throws {
        func showsOneMore(zone: String?, allDay: Bool = false, end: EKRecurrenceEnd?) throws -> Bool {
            let event = stored().0
            event.isAllDay = allDay
            event.timeZone = zone.flatMap(TimeZone.init(identifier:))
            event.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: end)]
            return EventCalendarRule.showsOneMore(event)
        }
        let count = EKRecurrenceEnd(occurrenceCount: 5), day = EKRecurrenceEnd(end: try utc("2027-04-21T23:59:59Z"))
        XCTAssertTrue(try showsOneMore(zone: nil, end: count))
        XCTAssertFalse(try showsOneMore(zone: "Asia/Tokyo", end: count), "this app gives every timed event a time zone")
        XCTAssertFalse(try showsOneMore(zone: nil, allDay: true, end: count), "an all-day one never has a time zone")
        XCTAssertFalse(try showsOneMore(zone: nil, end: day))
        XCTAssertFalse(try showsOneMore(zone: nil, end: nil))
        XCTAssertFalse(EventCalendarRule.showsOneMore(stored().0), "one event")
    }

    /// The look, word for word: the unit tests' host has no calendar access.
    func testWhatTheLookCompares() throws {
        let body = try Self.block(after: "private func look(around opened: EKEvent, from: EKCalendar, to target: EKCalendar) -> () -> Bool {",
                                  in: try Self.flatCode("Calendar/EventCalendarMove.swift"))
        XCTAssertEqual(body.trimmingCharacters(in: .whitespaces),
                       "let days = [-31, 370].map { DayKey(opened.startDate).adding(days: $0) }, name = Self.seriesName(of: opened) "
                           + "func placed(_ calendar: (EKEvent) -> EKCalendar?) -> [EventCalendarRule.Placed: Int] { "
                           + "Dictionary(stored(from: days, in: [from, target]).map { event in "
                           + "(EventCalendarRule.Placed(calendar: calendar(event)?.calendarIdentifier ?? , title: event.title ?? , "
                           + "allDay: event.isAllDay, start: event.startDate, end: event.endDate), 1) }, uniquingKeysWith: +) } "
                           + "let asked = placed { Self.seriesName(of: $0) == name ? target : $0.calendar } "
                           + "return { placed { $0.calendar } == asked } }")
    }

    /// One event: the calendar and the fields in one save, never two.
    func testOneEventIsSavedOnce() throws {
        let (event, target) = stored()
        let writer = FakeWriter()
        try EventKitService.runMove(event, to: target, series: false, others: nil, writer: writer)
        XCTAssertEqual(writer.calls, ["save this commit=true"])
        XCTAssertEqual(writer.calendars, ["B"])

        let (second, there) = stored()
        let none = FakeWriter()
        var wrote = 0
        try EventKitService.runMove(second, to: there, series: false, others: {
            wrote += 1
            XCTAssertEqual(second.calendar?.title, "B", "the one save writes the calendar too")
        }, writer: none)
        XCTAssertEqual(wrote, 1)
        XCTAssertEqual(none.calls, [], "the save is the others' own")
    }

    /// A refused step of a series drops the calendar that was already placed (CM-2: left in the store, the next save of any
    /// other event committed it) and nothing goes on after it.
    func testARefusedSeriesIsReset() {
        let (event, target) = stored()
        let first = FakeWriter()
        first.throwsAt = 1
        XCTAssertThrowsError(try EventKitService.runMove(event, to: target, series: true, others: { XCTFail("not after a refusal") },
                                                         writer: first)) { error in
            XCTAssertEqual((error as NSError).code, 6)
        }
        XCTAssertEqual(first.calls, ["save future commit=false", "reset"])

        let (second, there) = stored()
        let later = FakeWriter()
        XCTAssertThrowsError(try EventKitService.runMove(second, to: there, series: true, others: {
            throw EventWriteError.repeatChanged
        }, writer: later)) { error in
            XCTAssertEqual(error as? EventWriteError, .repeatChanged, "the error as it came")
        }
        XCTAssertEqual(later.calls, ["save future commit=false", "reset"])
    }

    /// A new repeat from a later occurrence (plan S) with a new calendar: the series' calendar goes alone and first here too,
    /// then the two parts, then one commit; both parts are of the new calendar (CM-9: the split reads the item anew, which
    /// dropped a calendar placed before it, and its new part is a copy of the occurrence: both stayed in the old one).
    func testASplitSeriesIsPlacedWithinItsOwnWrite() throws {
        let store = EKEventStore()
        let (series, target) = stored(store)
        let later = EKEvent(eventStore: store)
        later.calendar = series.calendar
        let writer = FakeWriter()
        try EventKitService.placeSplit(master: series, newEvent: later, in: target, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false"], "the series' calendar alone, not committed")
        XCTAssertEqual(later.calendar?.title, "B", "the new part")
        try EventKitService.runSplit(master: series, oldRules: [], newEvent: later, writer: writer)
        XCTAssertEqual(writer.calls, ["save future commit=false", "save future commit=false", "save this commit=false", "commit"])
        XCTAssertEqual(writer.calendars, ["B", "B", "B"])

        let (refused, there) = stored(store)
        let none = FakeWriter()
        none.throwsAt = 1
        XCTAssertThrowsError(try EventKitService.placeSplit(master: refused, newEvent: EKEvent(eventStore: store), in: there, writer: none)) { error in
            XCTAssertEqual((error as? SplitFailure)?.step, .save1)
        }
        XCTAssertEqual(none.calls, ["save future commit=false", "reset"], "a refused first step leaves nothing behind")
    }

    /// The split places the calendar after it has read the item anew and after its stops, only for a draft that moves; a
    /// move that will split is not placed before.
    func testASplitPlacesTheCalendarItself() throws {
        let split = try Self.block(after: "private func splitWrite(k: EKEvent, master: EKEvent?, draft: EventDraft, span: EventSpan, was: RepeatShown) throws {",
                                   in: try Self.flatCode("Calendar/EventKitService.swift"))
        let place = try XCTUnwrap(split.range(of: "if let target { try Self.placeSplit(master: item, newEvent: newEvent, in: target,"), split)
        for before in [".refresh()", "EventRepeat.splitProblem(", "Self.splitEvent(",
                       "draft.calendarMove == .withOthers", "throw EventWriteError.calendarNotFound"] {
            XCTAssertLessThan(try XCTUnwrap(split.range(of: before), before).upperBound, place.lowerBound, before)
        }
        XCTAssertLessThan(place.upperBound, try XCTUnwrap(split.range(of: "Self.runSplit(")).lowerBound)

        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {",
                                  in: try Self.flatCode("Calendar/EventCalendarMove.swift"))
        XCTAssertEqual(Self.count("if splits { try fields?() } else { let odd = ", in: body), 1, body)
    }

    /// A refused change of one event is taken back from the event itself; the store is not reset for it.
    func testARefusedEventIsRolledBack() {
        for others in [nil, { () throws -> Void in throw EventWriteError.invalidRange }] {
            let (event, target) = stored()
            let writer = FakeWriter()
            writer.throwsAt = 1
            XCTAssertThrowsError(try EventKitService.runMove(event, to: target, series: false, others: others, writer: writer))
            XCTAssertFalse(writer.calls.contains("reset"), "\(writer.calls)")
            XCTAssertNotEqual(event.calendar?.title, "B", "the calendar is not left changed")
        }
    }

    /// Without access, or without the event, nothing is asked of the store and the words are today's.
    func testNothingIsWrittenWithoutTheEvent() {
        let service = EventKitService()
        var draft = draft()
        draft.calendarMove = .only
        let first: EventWriteError = service.accessState.canRead ? .eventNotFound : .noAccess
        XCTAssertThrowsError(try service.updateMoving(eventId: "gone@1", with: draft, span: .futureEvents)) { error in
            XCTAssertEqual(error as? EventWriteError, first)
        }
    }

    // MARK: - The log

    /// The lines hold words and numbers only: no name, no id, no date.
    func testTheLogLines() {
        XCTAssertEqual(EventCalendarLog.movedLine(series: true, move: .only, sameAccount: true),
                       "event calendar move span=all other=0 src=same")
        XCTAssertEqual(EventCalendarLog.movedLine(series: true, move: .withOthers, sameAccount: true),
                       "event calendar move span=all other=1 src=same")
        XCTAssertEqual(EventCalendarLog.movedLine(series: false, move: .only, sameAccount: false),
                       "event calendar move span=one other=0 src=other")
        XCTAssertEqual(EventCalendarLog.failedLine("lock", reset: false), "event calendar fail code=lock reset=0")
        XCTAssertEqual(EventCalendarLog.failedLine("1013", reset: true), "event calendar fail code=1013 reset=1")
        for word in ["My calendar", "2027-01-18", "id@1790000000", "", "１２"] {
            XCTAssertEqual(EventCalendarLog.failedLine(word, reset: false), "event calendar fail code=other reset=0", word)
        }
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: EKErrorDomain, code: 6)), "6")
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: "EKCADErrorDomain", code: 1013)), "1013")
        XCTAssertEqual(EventCalendarLog.code(NSError(domain: "NSCocoaErrorDomain", code: 4)), "other")
        XCTAssertEqual(EventCalendarLog.code(EventWriteError.failed("x")), "fields")
        for refusal in [EventCalendarRule.Refusal.series, .future] {
            XCTAssertEqual(EventCalendarLog.code(refusal), refusal.rawValue)
            XCTAssertEqual(EventCalendarLog.failedLine(refusal.rawValue, reset: true), "event calendar fail code=\(refusal.rawValue) reset=1")
        }
        XCTAssertFalse(EventCalendarLog.writes, "never under XCTest")
    }

    // MARK: - The demo book (the UI tests and the photos)

    private var october: YearMonth { YearMonth(year: 2026, month: 10) }

    func testTheDemoBookWritesTheEditSheetsSave() throws {
        var book = DemoEventBook(month: october)
        let id = ScreenshotMode.editDemoEventId
        let before = try XCTUnwrap(book.events.first { $0.id == id })
        XCTAssertEqual(before.calendarId, "demo-family")

        var only = EventDraft(title: "not written", allDay: before.allDay, start: before.start, end: before.end, calendarId: "demo-work")
        only.calendarMove = .only
        try book.update(eventId: id, with: only)
        let moved = try XCTUnwrap(book.events.first { $0.id == id })
        XCTAssertEqual(moved.calendarId, "demo-work")
        XCTAssertEqual(moved.colorHex, "#4285f4", "the new calendar's colour")
        XCTAssertEqual(moved.title, before.title, "the calendar alone writes nothing else")
        XCTAssertEqual(book.events.count, DemoEventBook(month: october).events.count, "one event, no copy")

        var fields = only
        fields.title = "Trip"
        fields.calendarId = "demo-events"
        fields.calendarMove = .keep
        try book.update(eventId: id, with: fields)
        XCTAssertEqual(book.events.first { $0.id == id }?.title, "Trip")
        XCTAssertEqual(book.events.first { $0.id == id }?.calendarId, "demo-work", "kept: the draft's calendar is not read")

        fields.calendarMove = .withOthers
        fields.start = before.start.addingTimeInterval(86_400)
        try book.update(eventId: id, with: fields)
        let later = try XCTUnwrap(book.events.first { DemoEventBook.itemId(of: $0.id) == id })
        XCTAssertEqual(later.calendarId, "demo-events")
        XCTAssertNotEqual(later.id, id, "the id follows the start, as EventKit's")
        XCTAssertThrowsError(try book.update(eventId: "nowhere", with: fields)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
    }

    /// The model in screenshot mode: with the book the sheet's save is written there, without it nothing is; no write of
    /// the service is entered, and the calendar for new events is not the moved event's.
    func testTheModelWritesTheBook() throws {
        let suite = "EventCalendarMoveTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let id = ScreenshotMode.editDemoEventId
        let writes = EventKitService.writeEntriesForTesting
        for book in [DemoEventBook(month: october), nil] {
            let model = EventStoreModel(defaults: defaults, screenshot: true, demoBook: book)
            model.load(kind: .month, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday)
            let event = try XCTUnwrap(model.layoutEvent(id: id))
            var draft = EventDraft(title: event.title, allDay: event.allDay, start: event.start, end: event.end, calendarId: "demo-work")
            draft.calendarMove = .only
            try model.update(eventId: id, with: draft, span: .futureEvents)
            XCTAssertEqual(model.layoutEvent(id: id)?.calendarId, book == nil ? "demo-family" : "demo-work")
            XCTAssertEqual(model.defaultCalendarId, EventStoreModel.demoDefaultCalendarId)
        }
        XCTAssertEqual(EventKitService.writeEntriesForTesting, writes)
    }

    /// `--screenshot-calendar <state>`: what the edit sheet's event is, for the photos and the UI tests.
    func testTheScreenshotStates() {
        typealias Shot = ScreenshotMode.CalendarShot
        XCTAssertNil(Shot.parse(["--screenshot-calendar", "repeating"]), "screenshot mode only")
        XCTAssertNil(Shot.parse(["--screenshot-mode"]))
        XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-calendar"]))
        XCTAssertNil(Shot.parse(["--screenshot-mode", "--screenshot-calendar", "x"]))
        let words = ["repeating": Shot.repeating, "read-only": .readOnly, "invited": .invited, "accounts": .accounts,
                     "repeating-accounts": .repeatingAccounts, "gone": .gone, "hidden": .hidden]
        XCTAssertEqual(words.count, Shot.allCases.count)
        for (word, shot) in words {
            XCTAssertEqual(Shot.parse(["--screenshot-mode", "--screenshot-calendar", word]), shot)
        }
        let id = ScreenshotMode.editDemoEventId
        XCTAssertEqual(Shot.repeating.repeatNow(eventId: id), RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .never)), lock: .open))
        XCTAssertEqual(Shot.invited.repeatNow(eventId: id), RepeatNow(shown: .none, lock: .invitation))
        XCTAssertNil(Shot.readOnly.repeatNow(eventId: id))
        XCTAssertNil(Shot.repeating.repeatNow(eventId: "demo-1"))
        XCTAssertEqual(Shot.repeatingAccounts.repeatNow(eventId: id), Shot.repeating.repeatNow(eventId: id))
        XCTAssertNil(Shot.gone.repeatNow(eventId: id))
        for shot in Shot.allCases {
            XCTAssertEqual(shot.isRecurring(eventId: id), shot == .repeating || shot == .repeatingAccounts, "\(shot)")
            XCTAssertEqual(shot.isEditable(eventId: id), shot != .readOnly, "\(shot)")
            XCTAssertFalse(shot.isRecurring(eventId: "demo-1"))
            XCTAssertTrue(shot.isEditable(eventId: "demo-1"))
            let sources = Set(shot.options(ScreenshotMode.calendarOptions).map(\.sourceTitle))
            XCTAssertEqual(sources.count, shot == .accounts || shot == .repeatingAccounts ? 2 : 1, "\(shot)")
            XCTAssertEqual(shot.options(ScreenshotMode.calendarOptions).map(\.id),
                           ScreenshotMode.calendarOptions.map { shot == .gone && $0.id == "demo-work" ? "demo-gone" : $0.id })
        }
    }

    // MARK: - The wiring (read in code only, as EventRepeatWiringTests)

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent("Sources/TegakiCalendar/" + path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func block(after head: String, in text: String) throws -> String {
        let start = try XCTUnwrap(text.range(of: head), "\(head) is in the code")
        var depth = 1
        var end = start.upperBound
        while end < text.endIndex, depth > 0 {
            if text[end] == "{" { depth += 1 } else if text[end] == "}" { depth -= 1 }
            end = text.index(after: end)
        }
        return String(text[start.upperBound..<end])
    }

    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }

    /// `updateMoving`, word for word: what it hands to the rules, to the split's decision and to `runMove` is nowhere else held
    /// by a test (the unit tests' host has no calendar access). With `series: false` or `recurring = false` a series is torn in two (CM-10);
    /// with every calendar of the same account, a series goes to another one in two steps (CM-11); with another way for the
    /// split both its parts stay in the old calendar; without a look a series is committed as the new calendar changed it (CM-21); a series that
    /// shows one occurrence more is refused only for what goes wrong with it (CM-26, CM-29, CM-30).
    private static let updateMovingBody = "guard accessState.canRead else { throw EventWriteError.noAccess } "
        + "guard let opened = event(withLayoutId: eventId) else { throw EventWriteError.eventNotFound } "
        + "guard let from = opened.calendar, from.allowsContentModifications else { throw EventWriteError.readOnlyCalendar } "
        + "let others = draft.calendarMove == .withOthers "
        + "guard !others || draft.end > draft.start else { throw EventWriteError.invalidRange } "
        + "guard let target = calendar(withId: draft.calendarId) else { throw EventWriteError.calendarNotFound } "
        + "if target.calendarIdentifier == from.calendarIdentifier { "
        + "if others { try update(eventId: eventId, with: draft, span: span) } return } "
        + "let recurring = isRecurring(eventId: eventId) "
        + "let sameAccount = from.source?.sourceIdentifier == target.source?.sourceIdentifier "
        + "if let refusal = EventCalendarRule.refusal(targetAccepts: Self.acceptsNewEvents(target), lock: Self.repeatNow(of: opened).lock, "
        + "recurring: recurring, sameAccount: sameAccount, move: draft.calendarMove) { "
        + "EventCalendarLog.failed(refusal.rawValue, reset: false) throw refusal.error } "
        + "guard let item = recurring ? seriesItem(of: opened) : opened else { "
        + "EventCalendarLog.failed( , reset: false) throw EventWriteError.eventNotFound } "
        + "let first = EventRepeat.isFirst(occurrence: opened.occurrenceDate, masterStart: item.startDate, masterHasRules: item.hasRecurrenceRules) "
        + "let splits = others && EventRepeat.writePath(edit: draft.repeatEdit, recurringNow: recurring, isFirst: first) == .split "
        + "do { let fields: (() throws -> Void)? = others ? { try self.update(eventId: eventId, with: draft, span: span) } : nil "
        + "if splits { try fields?() } else { "
        + "let odd = EventCalendarRule.showsOneMore(item) "
        + "if odd, others, span == .futureEvents, !first || draft.allDay { throw EventCalendarRule.Refusal.future } "
        + "let isAsAsked = recurring && sameAccount && !odd ? look(around: opened, from: from, to: target) : nil "
        + "try Self.runMove(item, to: target, series: recurring, others: fields, writer: StoreSplitWriter(store: store), isAsAsked: isAsAsked) } } "
        + "catch { EventCalendarLog.failed(EventCalendarLog.code(error), reset: recurring) "
        + "if recurring { forgetFetched() onStoreReset?() } "
        + "throw (error as? EventCalendarRule.Refusal)?.error ?? error as? EventWriteError ?? EventWriteError.failed(error.localizedDescription) } "
        + "EventCalendarLog.moved(series: recurring, move: draft.calendarMove, sameAccount: sameAccount) }"

    func testUpdateMovingHandsOnWhatItRead() throws {
        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {",
                                  in: try Self.flatCode("Calendar/EventCalendarMove.swift"))
        XCTAssertEqual(body.trimmingCharacters(in: .whitespaces), Self.updateMovingBody)
    }

    /// What the sheet brings into sight by itself: a refused save's red text (its last row; CM-13), each time and for
    /// VoiceOver in words; the calendar's row, and its sentence for a repeating event, after another one was chosen (CM-14).
    func testTheSheetShowsWhatChanged() throws {
        let sheet = try Self.flatCode("Views/EventEditorSheet.swift")
        XCTAssertEqual(Self.count(".onChange(of: refusals) { scroll([.footerError], anchor: nil, proxy) }", in: sheet), 1)
        XCTAssertEqual(Self.count(".onAppear { cameBackWithCalendar(proxy) }", in: sheet), 1)
        XCTAssertEqual(Self.count(".onChange(of: repeatError) { _, error in Self.speak(error) }", in: sheet), 1)
        XCTAssertEqual(Self.count(".onChange(of: form) { _, _ in calendarAloneIsStale() }", in: sheet), 1)
        XCTAssertEqual(try Self.block(after: "private func calendarAloneIsStale() {", in: sheet).trimmingCharacters(in: .whitespaces),
                       "if repeatError == EventFormError.calendarAlone.errorDescription { repeatError = nil } }",
                       "a refusal that no longer fits goes, so the next one is shown and spoken again")
        for row in ["footerError", "calendarRow", "calendarNote", "hiddenNote"] {
            XCTAssertEqual(Self.count(".id(EventDateRowID.\(row))", in: sheet), 1, row)
        }
        let submit = try Self.block(after: "private func submit(_ result: EventEditorResult) {", in: sheet)
        let shown = try XCTUnwrap(submit.range(of: "footerError = (error as? LocalizedError)?.errorDescription ??"), submit)
        XCTAssertEqual(Self.count("refusals += 1 Self.speak(footerError)", in: String(submit[shown.upperBound...])), 1, submit)
        XCTAssertEqual(Self.count("refusals += 1", in: sheet), 1)
        let back = try Self.block(after: "private func cameBackWithCalendar(_ proxy: ScrollViewProxy) {", in: sheet)
        XCTAssertEqual(back.trimmingCharacters(in: .whitespaces),
                       "guard calendarId != form.calendarSeen ?? draft.calendarId else { return } form.calendarSeen = calendarId "
                       + "let notes: [EventDateRowID] = (showsHiddenNote ? [.hiddenNote] : []) + (showsCalendarNote ? [.calendarNote] : []) "
                       + "if showsHiddenNote { Self.speak(L.text( )) } "
                       + "DispatchQueue.main.async { scroll(notes + [.calendarRow, .calendarRow], anchor: nil, proxy) } }")
    }

    /// Every check comes before the first write; a reset forgets what was read and lets the model read again.
    func testTheChecksComeBeforeTheWrite() throws {
        let code = try Self.flatCode("Calendar/EventCalendarMove.swift")
        let body = try Self.block(after: "func updateMoving(eventId: String, with draft: EventDraft, span: EventSpan) throws {", in: code)
        let run = try XCTUnwrap(body.range(of: "Self.runMove("), body)
        for check in ["accessState.canRead", "event(withLayoutId: eventId)", "draft.end > draft.start", "calendar(withId: draft.calendarId)",
                      "EventCalendarRule.refusal(", "Self.acceptsNewEvents(target)", "Self.repeatNow(of:", ".sourceIdentifier"] {
            XCTAssertLessThan(try XCTUnwrap(body.range(of: check), check).upperBound, run.lowerBound, check)
        }
        XCTAssertEqual(Self.count("Self.runMove(", in: body), 1)
        XCTAssertEqual(Self.count("forgetFetched() onStoreReset?()", in: body), 1, body)
        XCTAssertEqual(Self.count("update(eventId: eventId, with: draft, span: span)", in: body), 2, "the fields go the old way: \(body)")
        XCTAssertEqual(Self.count(".save(", in: body), 0, "runMove alone writes")
        XCTAssertEqual(Self.count("store.remove", in: code) + Self.count("EKEvent(eventStore:", in: code) + Self.count("copyFields", in: code), 0,
                       "nothing is copied and nothing is removed")
    }

    /// The model takes the new way only for a draft that moves; the sheet arms the form for an edit alone; the row's list
    /// comes from the rule; the move does not touch the calendar for new events.
    func testTheNewWayIsTakenOnlyForAMove() throws {
        let model = try Self.flatCode("Calendar/EventStoreModel.swift")
        let update = try Self.block(after: "func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {", in: model)
        XCTAssertEqual(Self.count("if draft.calendarMove == .keep { try service.update(eventId: eventId, with: draft, span: span) } "
                                  + "else { try service.updateMoving(eventId: eventId, with: draft, span: span) } reload()", in: update), 1, update)

        let sheet = try Self.flatCode("Views/EventEditorSheet.swift")
        XCTAssertEqual(Self.count("openedForEdit(", in: sheet), 1)
        XCTAssertEqual(Self.count("scopeAsked = newValue.with(pendingDraft?.calendarMove ?? .keep)", in: sheet), 1)

        let root = try Self.flatCode("Views/CalendarRootScreen.swift")
        let openEdit = try Self.block(after: "private func openEdit(eventId: String) {", in: root)
        XCTAssertEqual(Self.count("calendars: EventCalendarRule.choices(current: option, all: model.calendarOptions, lock: draft.repeatNow.lock)",
                                  in: openEdit), 1, openEdit)
        XCTAssertEqual(Self.count("setDefaultCalendarId(", in: root), 1, "a new event's calendar alone is remembered")
    }
}
