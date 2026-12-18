import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.7, §3.8, §5.4 row S 2; 0m-12, 0m-13, 0m-21, 0m-43): the repeat rows of the pure form behind
/// the event sheet.
/// - Too long for the repeat (RQ11): an all-day event of 2 days × 毎日 and a timed one of 25 hours × 毎日 are refused, 7 days
///   × 毎週 passes (and the edges: 1 day × 毎日, 24 hours × 毎日, 28 days × 毎月).
/// - An end day before the start's day is refused, the same day passes (RQ12).
/// - The defaults (0m-12): end なし, 日付 one month after the start (the month's last day when it has no such day), 回数 10;
///   the count stays in 2...999 (RQ3).
/// - `draft(calendarId:)` hands `repeatNow` and `repeatEdit` over; the checks of 1.5.1 (the title, the dates) come first.
/// - The notes: 1.5.1's `event.recurringNote` while the repeat is not changed, `event.repeat.note.future` while it is.
/// - A new event saved at 「しない」 is `.keep` (§9 row 2's record `set=keep`).
/// The form's calendar is Asia/Tokyo here, so the days do not depend on the CI machine's time zone.
@MainActor
final class EventRepeatFormTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private func day(_ month: Int, _ d: Int, year: Int = 2027) -> DayKey { DayKey(year: year, month: month, day: d) }

    private func at(_ month: Int, _ d: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        day(month, d).startOfDay(in: tokyo).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    /// An all-day draft from `first` over `days` days (the end is the exclusive next midnight).
    private func allDayDraft(_ month: Int, _ first: Int, days: Int) -> EventDraft {
        let start = day(month, first).startOfDay(in: tokyo)
        let end = day(month, first).adding(days: days).startOfDay(in: tokyo)
        return EventDraft(title: "Trip", allDay: true, start: start, end: end, calendarId: "cal")
    }

    private func timedDraft(_ start: Date, hours: Double) -> EventDraft {
        EventDraft(title: "Meeting", allDay: false, start: start, end: start.addingTimeInterval(hours * 3600), calendarId: "cal")
    }

    private func form(_ draft: EventDraft) -> EventEditorForm {
        EventEditorForm(draft: draft, calendar: tokyo)
    }

    private func error(_ form: EventEditorForm) -> EventFormError? {
        if case .failure(let error) = form.draft(calendarId: "cal") { return error }
        return nil
    }

    private func saved(_ form: EventEditorForm, file: StaticString = #filePath, line: UInt = #line) throws -> EventDraft {
        switch form.draft(calendarId: "cal") {
        case .success(let draft): return draft
        case .failure(let error):
            XCTFail("refused: \(error)", file: file, line: line)
            throw error
        }
    }

    // MARK: - Too long (§3.8 1, RQ11)

    func testAllDayTwoDaysDailyIsTooLong() {
        var two = form(allDayDraft(1, 4, days: 2))
        two.repeatPick = .daily
        XCTAssertEqual(error(two), .repeatTooLong)
        XCTAssertTrue(EventFormError.repeatTooLong.isRepeatError)

        var one = form(allDayDraft(1, 4, days: 1))
        one.repeatPick = .daily
        XCTAssertNil(error(one), "1 day × 毎日 passes")
    }

    func testAllDaySevenDaysWeeklyPasses() throws {
        var seven = form(allDayDraft(1, 4, days: 7))
        seven.repeatPick = .weekly
        let draft = try saved(seven)
        XCTAssertEqual(draft.repeatEdit, .set(RepeatChoice(frequency: .weekly, end: .never)))

        var eight = form(allDayDraft(1, 4, days: 8))
        eight.repeatPick = .weekly
        XCTAssertEqual(error(eight), .repeatTooLong, "8 days × 毎週 (P0-12)")

        var february = form(allDayDraft(2, 1, days: 28))
        february.repeatPick = .monthly
        XCTAssertNil(error(february), "28 days (February) × 毎月 passes")
        var long = form(allDayDraft(1, 1, days: 29))
        long.repeatPick = .monthly
        XCTAssertEqual(error(long), .repeatTooLong, "29 days × 毎月 (P0-12)")
    }

    func testTimedTwentyFiveHoursDailyIsTooLong() {
        var long = form(timedDraft(at(1, 4, 10), hours: 25))
        long.repeatPick = .daily
        XCTAssertEqual(error(long), .repeatTooLong)

        var day = form(timedDraft(at(1, 4, 10), hours: 24))
        day.repeatPick = .daily
        XCTAssertNil(error(day), "24 hours × 毎日 passes")

        var weekly = form(timedDraft(at(1, 4, 10), hours: 25))
        weekly.repeatPick = .weekly
        XCTAssertNil(error(weekly), "25 hours × 毎週 passes")
    }

    // MARK: - The end day (§3.8 2, RQ12)

    func testAnEndDayBeforeTheStartIsRefused() throws {
        var before = form(timedDraft(at(1, 7, 10), hours: 1))
        before.repeatPick = .weekly
        before.repeatEndKind = .date
        before.repeatEndDay = day(1, 6)
        XCTAssertEqual(error(before), .repeatEndBeforeStart)
        XCTAssertTrue(EventFormError.repeatEndBeforeStart.isRepeatError)
        XCTAssertFalse(EventFormError.endBeforeStart.isRepeatError)
        XCTAssertFalse(EventFormError.emptyTitle.isRepeatError)

        var same = before
        same.repeatEndDay = day(1, 7)
        let draft = try saved(same)
        XCTAssertEqual(draft.repeatEdit, .set(RepeatChoice(frequency: .weekly, end: .until(day(1, 7)))), "the same day passes")

        var allDay = form(allDayDraft(1, 7, days: 1))
        allDay.repeatPick = .daily
        allDay.repeatEndKind = .date
        allDay.repeatEndDay = day(1, 6)
        XCTAssertEqual(error(allDay), .repeatEndBeforeStart)
    }

    /// The day the screenshot argument `end-before` starts with (UI test 2): the day before the start.
    func testTheDayBeforeTheStartIsRefusedWhenSetAsAChoice() {
        var form = form(allDayDraft(1, 7, days: 1))
        form.setRepeat(RepeatChoice(frequency: .weekly, end: .until(form.startDay.adding(days: -1))))
        XCTAssertEqual(form.repeatPick, .weekly)
        XCTAssertEqual(form.repeatEndKind, .date)
        XCTAssertEqual(error(form), .repeatEndBeforeStart)
    }

    // MARK: - The defaults (0m-12) and the count (RQ3)

    func testDefaults() {
        let new = form(timedDraft(at(1, 31, 10), hours: 1))
        XCTAssertEqual(new.repeatNow, RepeatNow())
        XCTAssertEqual(new.repeatPick, .never, "a new event starts at 「しない」")
        XCTAssertEqual(new.repeatEndKind, .never, "end なし")
        XCTAssertNil(new.repeatEndDay)
        XCTAssertEqual(new.repeatCount, 10, "回数 10")
        XCTAssertEqual(EventEditorForm.defaultRepeatCount, 10)
        XCTAssertEqual(new.repeatUntilDay, day(2, 28), "1/31 → 2/28: the month's last day when it has no such day")
        XCTAssertEqual(new.repeatMenu, [.never, .daily, .weekly, .biweekly, .monthly, .yearly], "no 「カスタム」")

        XCTAssertEqual(EventEditorForm.defaultEndDay(after: day(1, 15)), day(2, 15), "one month after")
        XCTAssertEqual(EventEditorForm.defaultEndDay(after: day(12, 31, year: 2027)), day(1, 31, year: 2028), "over the year")
        XCTAssertEqual(EventEditorForm.defaultEndDay(after: day(1, 31, year: 2028)), day(2, 29, year: 2028), "a leap year")
        XCTAssertEqual(EventEditorForm.defaultEndDay(after: day(3, 31)), day(4, 30))

        // The default date follows the start until a day is picked.
        var moved = new
        moved.setStart(at(3, 10, 10))
        XCTAssertEqual(moved.repeatUntilDay, day(4, 10))
        moved.repeatEndDay = day(5, 1)
        moved.setStart(at(3, 12, 10))
        XCTAssertEqual(moved.repeatUntilDay, day(5, 1), "a picked day stays")
    }

    func testTheChoicesOfTheRows() {
        var rows = form(timedDraft(at(1, 4, 10), hours: 1))
        rows.repeatPick = .biweekly
        XCTAssertEqual(rows.repeatChoice, RepeatChoice(frequency: .biweekly, end: .never))
        rows.repeatEndKind = .date
        XCTAssertEqual(rows.repeatChoice, RepeatChoice(frequency: .biweekly, end: .until(day(2, 4))), "the default date")
        rows.repeatEndKind = .count
        XCTAssertEqual(rows.repeatChoice, RepeatChoice(frequency: .biweekly, end: .count(10)), "the default count")
        rows.repeatPick = .never
        XCTAssertEqual(rows.repeatChoice, .off, "「しない」 has no end")
        XCTAssertEqual(RepeatPick.allCases.map(\.frequency), [nil, nil, .daily, .weekly, .biweekly, .monthly, .yearly])
        for frequency in RepeatFrequency.allCases {
            XCTAssertEqual(RepeatPick(frequency).frequency, frequency)
        }
        XCTAssertEqual(RepeatPick(nil), .never)
    }

    func testTheCountStaysInTwoToNineHundredNinetyNine() {
        XCTAssertEqual(EventEditorForm.repeatCounts, 2...999)
        var rows = form(timedDraft(at(1, 4, 10), hours: 1))
        rows.repeatPick = .daily
        rows.repeatEndKind = .count
        for (given, kept) in [(0, 2), (1, 2), (2, 2), (3, 3), (998, 998), (999, 999), (1000, 999), (-5, 2)] {
            rows.setRepeatCount(given)
            XCTAssertEqual(rows.repeatCount, kept, "\(given)")
            XCTAssertEqual(rows.repeatChoice.end, .count(kept), "\(given)")
        }
        rows.setRepeat(RepeatChoice(frequency: .daily, end: .count(0)))
        XCTAssertEqual(rows.repeatCount, 2, "a choice set with 0 is kept at 2")
        // The rule written for the lowest count ends after 2 occurrences (one occurrence is not a repeat).
        let rule = EventRepeat.makeRule(RepeatChoice(frequency: .daily, end: .count(0)), start: at(1, 4, 10), calendar: tokyo)
        XCTAssertEqual(rule?.recurrenceEnd?.occurrenceCount, 2)
    }

    // MARK: - draft(calendarId:) (§3.1 2)

    func testDraftHandsTheRepeatOver() throws {
        var rows = form(timedDraft(at(1, 4, 10), hours: 1))
        rows.repeatPick = .monthly
        rows.repeatEndKind = .count
        rows.setRepeatCount(5)
        let draft = try saved(rows)
        XCTAssertEqual(draft.repeatEdit, .set(RepeatChoice(frequency: .monthly, end: .count(5))))
        XCTAssertEqual(draft.repeatNow, RepeatNow())

        // An opened repeat: repeatNow goes through, the same choice is .keep, another one is written.
        var opened = timedDraft(at(1, 4, 10), hours: 1)
        let shown = RepeatChoice(frequency: .weekly, end: .until(day(3, 31)))
        opened.repeatNow = RepeatNow(shown: .simple(shown), lock: .open)
        var again = form(opened)
        XCTAssertEqual(again.repeatPick, .weekly)
        XCTAssertEqual(again.repeatEndKind, .date)
        XCTAssertEqual(again.repeatEndDay, day(3, 31))
        XCTAssertEqual(try saved(again).repeatNow, opened.repeatNow)
        XCTAssertEqual(try saved(again).repeatEdit, .keep, "the same choice as it showed")
        again.repeatPick = .never
        XCTAssertEqual(try saved(again).repeatEdit, .set(.off), "「しない」 takes the repeat away")
        again.repeatPick = .weekly
        again.repeatEndKind = .never
        XCTAssertEqual(try saved(again).repeatEdit, .set(RepeatChoice(frequency: .weekly, end: .never)))

        // The fields of 1.5.1 are what they were.
        let plain = try saved(form(timedDraft(at(1, 4, 10), hours: 1)))
        XCTAssertEqual(plain.title, "Meeting")
        XCTAssertEqual(plain.start, at(1, 4, 10))
        XCTAssertEqual(plain.end, at(1, 4, 11))
    }

    /// A draft that already carries a choice (the screenshot's first choice) opens with it.
    func testADraftsChoiceIsWhatTheRowsShow() {
        var draft = timedDraft(at(1, 4, 10), hours: 1)
        draft.repeatEdit = .set(RepeatChoice(frequency: .weekly, end: .count(10)))
        let rows = form(draft)
        XCTAssertEqual(rows.repeatPick, .weekly)
        XCTAssertEqual(rows.repeatEndKind, .count)
        XCTAssertEqual(rows.repeatCount, 10)
    }

    /// A new event left at 「しない」 is `.keep` (its RepeatNow() shows no repeat; §9 row 2's `set=keep`).
    func testCreateAtNeverIsKeep() throws {
        let draft = try saved(form(timedDraft(at(1, 4, 10), hours: 1)))
        XCTAssertEqual(draft.repeatEdit, .keep)
        var picked = form(timedDraft(at(1, 4, 10), hours: 1))
        picked.repeatPick = .daily
        picked.repeatPick = .never
        XCTAssertEqual(try saved(picked).repeatEdit, .keep, "picked and put back to 「しない」")
    }

    /// 「カスタム」: only on top of the menu while the event shows one; while it is picked the rules are kept and no check runs.
    func testCustom() throws {
        var opened = allDayDraft(1, 4, days: 3)
        opened.repeatNow = RepeatNow(shown: .custom, lock: .open)
        var rows = form(opened)
        XCTAssertEqual(rows.repeatPick, .custom)
        XCTAssertEqual(rows.repeatMenu, [.custom, .never, .daily, .weekly, .biweekly, .monthly, .yearly])
        XCTAssertEqual(try saved(rows).repeatEdit, .keep, "3 days kept with a custom repeat: no repeat check")
        rows.repeatPick = .daily
        XCTAssertEqual(error(rows), .repeatTooLong, "replaced by 毎日: checked")
        rows.repeatPick = .weekly
        XCTAssertEqual(try saved(rows).repeatEdit, .set(RepeatChoice(frequency: .weekly, end: .never)))
    }

    // MARK: - The order of the checks (§3.8: 1.5.1's first)

    func testTheChecksOf151ComeFirst() {
        var untitled = form(allDayDraft(1, 4, days: 2))
        untitled.title = "  "
        untitled.repeatPick = .daily
        XCTAssertEqual(error(untitled), .emptyTitle, "the title first")

        var reversed = form(timedDraft(at(1, 4, 10), hours: 30))
        reversed.repeatPick = .daily
        // setEnd would correct an end before the start; set the day and the minute directly to reach the check of the dates.
        reversed.endDay = day(1, 4)
        reversed.endMinute = 9 * 60
        XCTAssertEqual(error(reversed), .endBeforeStart, "the dates before the repeat")

        var allDayReversed = form(allDayDraft(1, 7, days: 3))
        allDayReversed.endDay = day(1, 6)
        allDayReversed.repeatPick = .weekly
        allDayReversed.repeatEndKind = .date
        allDayReversed.repeatEndDay = day(1, 1)
        XCTAssertEqual(error(allDayReversed), .endDayBeforeStart)
    }

    /// 「しない」 is never checked: a 30-day event without a repeat saves as before.
    func testNoCheckWithoutARepeat() {
        XCTAssertNil(error(form(allDayDraft(1, 1, days: 30))))
        var off = allDayDraft(1, 1, days: 30)
        off.repeatNow = RepeatNow(shown: .simple(RepeatChoice(frequency: .yearly, end: .never)), lock: .open)
        var rows = form(off)
        rows.repeatPick = .never
        XCTAssertNil(error(rows), "taking the repeat away is not checked")
    }

    // MARK: - The notes (§3.7, 0m-21)

    func testTheScopeNoteSwitchesWhileTheRepeatIsChanged() {
        var opened = timedDraft(at(1, 4, 10), hours: 1)
        opened.repeatNow = RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .never)), lock: .open)
        var rows = form(opened)
        var keys = EventRepeat.note(recurringEdit: true, now: rows.repeatNow, edit: rows.repeatEdit)
        XCTAssertEqual(EventRepeatSection.scopeNote(keys), "event.recurringNote", "not changed: 1.5.1's note")
        XCTAssertEqual(EventRepeatSection.rowNotes(keys), [])

        rows.repeatPick = .daily
        keys = EventRepeat.note(recurringEdit: true, now: rows.repeatNow, edit: rows.repeatEdit)
        XCTAssertEqual(EventRepeatSection.scopeNote(keys), "event.repeat.note.future", "changed: the new note")

        rows.repeatEndKind = .count
        keys = EventRepeat.note(recurringEdit: true, now: rows.repeatNow, edit: rows.repeatEdit)
        XCTAssertEqual(EventRepeatSection.scopeNote(keys), "event.repeat.note.future")
        XCTAssertEqual(EventRepeatSection.rowNotes(keys), ["event.repeat.note.count"], "the count starts from this event")

        rows.repeatPick = .weekly
        rows.repeatEndKind = .never
        keys = EventRepeat.note(recurringEdit: true, now: rows.repeatNow, edit: rows.repeatEdit)
        XCTAssertEqual(EventRepeatSection.scopeNote(keys), "event.recurringNote", "back to what it showed")
    }

    func testTheRowNotes() {
        // Not a repeating event's edit: no scope note.
        let new = form(timedDraft(at(1, 4, 10), hours: 1))
        XCTAssertNil(EventRepeatSection.scopeNote(EventRepeat.note(recurringEdit: false, now: new.repeatNow, edit: new.repeatEdit)))
        // The edit-custom photo: 「カスタム」, open, not a recurring edit (screenshot mode) → the custom note only.
        let custom = RepeatNow(shown: .custom, lock: .open)
        XCTAssertEqual(EventRepeatSection.rowNotes(EventRepeat.note(recurringEdit: false, now: custom, edit: .keep)),
                       ["event.repeat.note.custom"])
        // The view-only sheet (the calendar may be writable, so the lock is open): no note under the rows, as for a calendar
        // that cannot be changed; the custom note's last sentence offers a replacement no row there can make (the D1 review).
        let customKeys = EventRepeat.note(recurringEdit: false, now: custom, edit: .keep)
        XCTAssertEqual(EventRepeatSection.rowNotes(customKeys, readOnly: true), [], "the view-only sheet")
        let lockedCustom = RepeatNow(shown: .custom, lock: .readOnly)
        XCTAssertEqual(EventRepeatSection.rowNotes(EventRepeat.note(recurringEdit: false, now: lockedCustom, edit: .keep)), [],
                       "a calendar that cannot be changed")
        // Locked rows.
        let invite = RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .never)), lock: .invitation)
        XCTAssertEqual(EventRepeatSection.rowNotes(EventRepeat.note(recurringEdit: true, now: invite, edit: .keep)),
                       ["event.repeat.note.locked"])
        let detached = RepeatNow(shown: .custom, lock: .detached)
        let keys = EventRepeat.note(recurringEdit: true, now: detached, edit: .keep)
        XCTAssertEqual(EventRepeatSection.scopeNote(keys), "event.recurringNote")
        XCTAssertEqual(EventRepeatSection.rowNotes(keys), ["event.repeat.note.detached"])
        XCTAssertEqual(EventRepeatSection.rowNotes(keys, readOnly: true), [], "the view-only sheet")
        let inviteKeys = EventRepeat.note(recurringEdit: false, now: invite, edit: .keep)
        XCTAssertEqual(EventRepeatSection.rowNotes(inviteKeys), ["event.repeat.note.locked"])
        XCTAssertEqual(EventRepeatSection.rowNotes(inviteKeys, readOnly: true), [], "the view-only sheet")
    }
}
