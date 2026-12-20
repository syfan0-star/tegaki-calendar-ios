import Layout
import XCTest
@testable import TegakiCalendar

/// The pure form behind the event sheet (M3b contract §4.3, §6.3): initial values from a draft,
/// the all-day ⇄ timed conversion, duration-preserving start changes, and the validation of
/// `draft(calendarId:)`.
///
/// 1.6.1 (docs/R1_6_1_CONTRACT.md §3.3, §5.4, 0n-4, 0n-19): the rows' four setters (`setStartDay`,
/// `setStartTime(minute:)`, `setEndDay`, `setEndTime(minute:)`); an end is put as picked, never corrected
/// (`setEnd` too), and `endIsBeforeStart` marks it (the struck 「終了」 buttons) exactly when `draft` refuses
/// it; the end's day and time picked in either order give the same end (mutation RD-1). The calendar is
/// Asia/Tokyo here (the daylight-saving test: America/New_York), so the days and hours do not depend on the
/// CI machine's time zone.
final class EventEditorFormTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        calendar.locale = Locale(identifier: "ja_JP")
        return calendar
    }()

    private func day(_ d: Int, month: Int = 10) -> DayKey { DayKey(year: 2026, month: month, day: d) }

    private func at(_ d: Int, _ hour: Int, _ minute: Int = 0, month: Int = 10) -> Date {
        day(d, month: month).startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func form(_ draft: EventDraft) -> EventEditorForm {
        EventEditorForm(draft: draft, calendar: calendar)
    }

    private func allDayDraft(_ first: Int, days: Int = 1) -> EventDraft {
        EventDraft(range: .allDay(day(first), calendar: calendar), calendarId: "cal")
            .with { $0.end = day(first).adding(days: days).startOfDay(in: calendar) }
    }

    private func timedDraft(_ d: Int, _ h0: Int, _ m0: Int, _ h1: Int, _ m1: Int) -> EventDraft {
        EventDraft(title: "", allDay: false, start: at(d, h0, m0), end: at(d, h1, m1), calendarId: "cal")
    }

    // MARK: Initial values

    func testAllDayInitialValues() {
        // One day: the exclusive end (the 15th 0:00) → the end day is the same day.
        let one = EventEditorForm(draft: allDayDraft(14), calendar: calendar)
        XCTAssertTrue(one.allDay)
        XCTAssertEqual(one.startDay, day(14))
        XCTAssertEqual(one.endDay, day(14))
        XCTAssertEqual(one.startMinute, 9 * 60)
        XCTAssertEqual(one.endMinute, 10 * 60)
        XCTAssertEqual(one.end, day(15).startOfDay(in: calendar))
        XCTAssertEqual(one.endPickerDate, day(14).startOfDay(in: calendar))

        // Three days (9th–11th, end = the 12th 0:00): the end day is the third day.
        let three = EventEditorForm(draft: allDayDraft(9, days: 3), calendar: calendar)
        XCTAssertEqual(three.startDay, day(9))
        XCTAssertEqual(three.endDay, day(11))

        // A broken draft whose end is not after the start still covers its own day.
        var broken = allDayDraft(9)
        broken.end = broken.start
        XCTAssertEqual(EventEditorForm(draft: broken, calendar: calendar).endDay, day(9))
    }

    func testTimedInitialValuesAndEndCorrection() {
        let form = EventEditorForm(draft: timedDraft(7, 10, 15, 11, 45), calendar: calendar)
        XCTAssertFalse(form.allDay)
        XCTAssertEqual(form.startDay, day(7))
        XCTAssertEqual(form.startMinute, 10 * 60 + 15)
        XCTAssertEqual(form.endDay, day(7))
        XCTAssertEqual(form.endMinute, 11 * 60 + 45)
        XCTAssertEqual(form.start, at(7, 10, 15))
        XCTAssertEqual(form.end, at(7, 11, 45))

        // end ≤ start → start + 1 h.
        let inverted = EventEditorForm(draft: timedDraft(7, 10, 0, 9, 0), calendar: calendar)
        XCTAssertEqual(inverted.end, at(7, 11, 0))
        let zero = EventEditorForm(draft: timedDraft(7, 23, 30, 23, 30), calendar: calendar)
        XCTAssertEqual(zero.endDay, day(8))
        XCTAssertEqual(zero.endMinute, 30)
    }

    // MARK: 終日 on / off

    func testSetAllDayOn() {
        // 10:00〜11:00 → the same day.
        var same = EventEditorForm(draft: timedDraft(7, 10, 0, 11, 0), calendar: calendar)
        same.setAllDay(true)
        XCTAssertTrue(same.allDay)
        XCTAssertEqual(same.startDay, day(7))
        XCTAssertEqual(same.endDay, day(7))
        // The minutes are kept for the way back.
        XCTAssertEqual(same.startMinute, 10 * 60)
        XCTAssertEqual(same.endMinute, 11 * 60)

        // 23:00〜翌 0:00 is a one-day event: the midnight end does not touch the next day.
        var midnight = EventEditorForm(draft: EventDraft(title: "", allDay: false, start: at(7, 23, 0), end: at(8, 0, 0), calendarId: "cal"), calendar: calendar)
        midnight.setAllDay(true)
        XCTAssertEqual(midnight.startDay, day(7))
        XCTAssertEqual(midnight.endDay, day(7))

        // 22:00〜翌 1:00 touches the next day.
        var overnight = EventEditorForm(draft: EventDraft(title: "", allDay: false, start: at(7, 22, 0), end: at(8, 1, 0), calendarId: "cal"), calendar: calendar)
        overnight.setAllDay(true)
        XCTAssertEqual(overnight.endDay, day(8))

        // Already all-day: nothing changes.
        var unchanged = EventEditorForm(draft: allDayDraft(14), calendar: calendar)
        let before = unchanged
        unchanged.setAllDay(true)
        XCTAssertEqual(unchanged, before)
    }

    func testSetAllDayOff() {
        // An all-day draft remembers 9:00〜10:00 and goes back to them on the start day.
        var form = EventEditorForm(draft: allDayDraft(14, days: 3), calendar: calendar)
        form.setAllDay(false)
        XCTAssertFalse(form.allDay)
        XCTAssertEqual(form.start, at(14, 9, 0))
        XCTAssertEqual(form.end, at(14, 10, 0))

        // Timed → all-day → timed restores the original minutes.
        var roundTrip = EventEditorForm(draft: timedDraft(7, 13, 30, 15, 0), calendar: calendar)
        roundTrip.setAllDay(true)
        roundTrip.setAllDay(false)
        XCTAssertEqual(roundTrip.start, at(7, 13, 30))
        XCTAssertEqual(roundTrip.end, at(7, 15, 0))

        // Remembered end ≤ start (23:30〜翌 0:30 became all-day) → start + 1 h on the way back.
        var late = EventEditorForm(draft: EventDraft(title: "", allDay: false, start: at(7, 23, 30), end: at(8, 0, 30), calendarId: "cal"), calendar: calendar)
        late.setAllDay(true)
        late.setAllDay(false)
        XCTAssertEqual(late.start, at(7, 23, 30))
        XCTAssertEqual(late.end, at(8, 0, 30))
    }

    // MARK: Start keeps the duration, end is put as picked

    func testSetStartKeepsDuration() {
        // Timed, 90 minutes.
        var timed = EventEditorForm(draft: timedDraft(7, 10, 0, 11, 30), calendar: calendar)
        timed.setStart(at(9, 14, 15))
        XCTAssertEqual(timed.start, at(9, 14, 15))
        XCTAssertEqual(timed.end, at(9, 15, 45))
        // Seconds from a picker are dropped (minute-aligned).
        timed.setStart(at(9, 8, 0).addingTimeInterval(20))
        XCTAssertEqual(timed.start, at(9, 8, 0))
        XCTAssertEqual(timed.end, at(9, 9, 30))

        // All-day, three days.
        var allDay = EventEditorForm(draft: allDayDraft(9, days: 3), calendar: calendar)
        allDay.setStart(day(20).startOfDay(in: calendar))
        XCTAssertEqual(allDay.startDay, day(20))
        XCTAssertEqual(allDay.endDay, day(22))
    }

    /// 1.6.1 (§3.3, 0n-4, 0n-19): `testSetEndCorrections` until 1.6, when an end not after the start became start + 1 h
    /// (all-day: the start day). Now `setEnd`, `setEndDay` and `setEndTime` put the end as picked and `endIsBeforeStart`
    /// tells it: timed `<` and `==`, all-day `<` (the same day is a one-day event). RD-1.
    func testSetEndKeepsAnEarlierEnd() {
        var timed = form(timedDraft(7, 10, 0, 11, 0))
        timed.setEnd(at(7, 12, 45))
        XCTAssertEqual(timed.end, at(7, 12, 45))
        XCTAssertFalse(timed.endIsBeforeStart)
        // An end before the start stays as picked (1.6: 11:00), and the start does not move.
        timed.setEnd(at(7, 9, 0))
        XCTAssertEqual(timed.end, at(7, 9, 0), "not corrected to start + 1 h")
        XCTAssertEqual(timed.start, at(7, 10, 0))
        XCTAssertTrue(timed.endIsBeforeStart, "timed: an end before the start is struck")
        // An end at the start stays too, and is struck (the save refuses end <= start).
        timed.setEnd(at(7, 10, 0))
        XCTAssertEqual(timed.end, at(7, 10, 0))
        XCTAssertTrue(timed.endIsBeforeStart, "timed: an end at the start is struck")
        timed.setEnd(at(7, 10, 1))
        XCTAssertFalse(timed.endIsBeforeStart, "one minute after the start")
        // The day before, at a later hour, is before the start too.
        timed.setEnd(at(6, 23, 0))
        XCTAssertEqual(timed.endDay, day(6))
        XCTAssertEqual(timed.endMinute, 23 * 60)
        XCTAssertTrue(timed.endIsBeforeStart)

        // The rows' two setters are not corrected either.
        var rows = form(timedDraft(7, 10, 0, 11, 0))
        rows.setEndTime(minute: 8 * 60)
        XCTAssertEqual(rows.end, at(7, 8, 0), "the time alone")
        XCTAssertTrue(rows.endIsBeforeStart)
        rows.setEndDay(day(5))
        XCTAssertEqual(rows.end, at(5, 8, 0), "the day alone: the end's minute is kept")
        XCTAssertTrue(rows.endIsBeforeStart)
        rows.setEndDay(day(7))
        rows.setEndTime(minute: 10 * 60)
        XCTAssertEqual(rows.end, at(7, 10, 0))
        XCTAssertTrue(rows.endIsBeforeStart, "at the start")
        rows.setEndTime(minute: 11 * 60 + 59)
        XCTAssertEqual(rows.end, at(7, 11, 59), "one minute at a time (0n-35)")
        XCTAssertFalse(rows.endIsBeforeStart)
        XCTAssertEqual(rows.start, at(7, 10, 0), "no end change moves the start")

        var allDay = form(allDayDraft(14))
        allDay.setEnd(day(16).startOfDay(in: calendar))
        XCTAssertEqual(allDay.endDay, day(16))
        XCTAssertFalse(allDay.endIsBeforeStart)
        // An end day before the start day stays (1.6: the start day) and is struck.
        allDay.setEnd(day(2).startOfDay(in: calendar))
        XCTAssertEqual(allDay.endDay, day(2), "not corrected to the start day")
        XCTAssertEqual(allDay.startDay, day(14))
        XCTAssertTrue(allDay.endIsBeforeStart, "all-day: an end day before the start day is struck")
        // The same day is a one-day event: not struck.
        allDay.setEnd(day(14).startOfDay(in: calendar))
        XCTAssertEqual(allDay.endDay, day(14))
        XCTAssertFalse(allDay.endIsBeforeStart, "all-day: the same day is not struck")
        allDay.setEndDay(day(13))
        XCTAssertEqual(allDay.endDay, day(13))
        XCTAssertTrue(allDay.endIsBeforeStart)
        allDay.setEndDay(day(14))
        XCTAssertFalse(allDay.endIsBeforeStart)
    }

    /// 1.6.1 (§3.3): the 「開始」 row's calendar keeps the start's minute and the duration (timed, also over midnight), and
    /// an all-day event's days; the all-day draft still ends at the exclusive next midnight.
    func testSetStartDayKeepsMinuteAndDuration() throws {
        var timed = form(timedDraft(7, 10, 15, 11, 45))
        timed.setStartDay(day(9))
        XCTAssertEqual(timed.start, at(9, 10, 15))
        XCTAssertEqual(timed.end, at(9, 11, 45))
        XCTAssertEqual(timed.startMinute, 10 * 60 + 15)

        // 22:00〜翌 1:00 keeps its three hours.
        var overnight = form(EventDraft(title: "", allDay: false, start: at(7, 22, 0), end: at(8, 1, 0), calendarId: "cal"))
        overnight.setStartDay(day(20))
        XCTAssertEqual(overnight.start, at(20, 22, 0))
        XCTAssertEqual(overnight.end, at(21, 1, 0))
        XCTAssertEqual(overnight.endDay, day(21))

        // All-day, three days (14th–16th) moved to the 9th: the 9th–11th, saved with the exclusive end, the 12th 0:00.
        var allDay = form(allDayDraft(14, days: 3))
        allDay.title = "旅行"
        allDay.setStartDay(day(9))
        XCTAssertEqual(allDay.startDay, day(9))
        XCTAssertEqual(allDay.endDay, day(11))
        XCTAssertEqual(allDay.startMinute, 9 * 60, "the minutes kept for 終日 off are not touched")
        XCTAssertEqual(allDay.endMinute, 10 * 60)
        let draft = try allDay.draft(calendarId: "cal").get()
        XCTAssertEqual(draft.start, day(9).startOfDay(in: calendar))
        XCTAssertEqual(draft.end, day(12).startOfDay(in: calendar))
    }

    /// 1.6.1 (§3.3, 0n-35): the 「開始」 row's wheel keeps the start's day and the duration; over midnight 22:00〜23:00 moved
    /// to 23:30 ends at the next day's 0:30. Any minute, as a train's 7:23.
    func testSetStartTimeKeepsDayAndDuration() {
        var late = form(timedDraft(7, 22, 0, 23, 0))
        late.setStartTime(minute: 23 * 60 + 30)
        XCTAssertEqual(late.startDay, day(7))
        XCTAssertEqual(late.start, at(7, 23, 30))
        XCTAssertEqual(late.end, at(8, 0, 30))
        XCTAssertEqual(late.endDay, day(8))
        XCTAssertEqual(late.endMinute, 30)
        XCTAssertFalse(late.endIsBeforeStart)

        var train = form(timedDraft(7, 9, 0, 10, 30))
        train.setStartTime(minute: 7 * 60 + 23)
        XCTAssertEqual(train.start, at(7, 7, 23))
        XCTAssertEqual(train.end, at(7, 8, 53))
        train.setStartTime(minute: 7 * 60 + 24)
        XCTAssertEqual(train.start, at(7, 7, 24), "one minute later")
        XCTAssertEqual(train.end, at(7, 8, 54))
    }

    /// 1.6.1 (§3.3): 12/20 22:00〜23:00 to end at 翌 1:00, by the end's time then day, or day then time: the same 12/21 1:00
    /// (until 1.6 the time first was corrected to 23:00 and ended at 12/21 23:00). The rows' setters and `setEnd` (one
    /// instant a pick, as 1.6's pickers handed over) alike. RD-1.
    func testEndDayAndTimeInEitherOrder() throws {
        let start = form(EventDraft(title: "", allDay: false, start: at(20, 22, 0, month: 12), end: at(20, 23, 0, month: 12),
                                    calendarId: "cal"))
        let goal = at(21, 1, 0, month: 12)

        var timeFirst = start
        timeFirst.setEndTime(minute: 60)
        XCTAssertEqual(timeFirst.end, at(20, 1, 0, month: 12), "1:00 on the 20th for a moment: not corrected")
        XCTAssertTrue(timeFirst.endIsBeforeStart, "struck meanwhile")
        timeFirst.setEndDay(day(21, month: 12))
        XCTAssertEqual(timeFirst.end, goal)
        XCTAssertFalse(timeFirst.endIsBeforeStart)

        var dayFirst = start
        dayFirst.setEndDay(day(21, month: 12))
        XCTAssertEqual(dayFirst.end, at(21, 23, 0, month: 12))
        dayFirst.setEndTime(minute: 60)
        XCTAssertEqual(dayFirst.end, goal)
        XCTAssertEqual(timeFirst, dayFirst, "the same form either way")

        var viaSetEnd = start
        viaSetEnd.setEnd(EventEditorForm.date(viaSetEnd.endDay, minute: 60, calendar: calendar))
        XCTAssertEqual(viaSetEnd.end, at(20, 1, 0, month: 12))
        viaSetEnd.setEnd(EventEditorForm.date(day(21, month: 12), minute: viaSetEnd.endMinute, calendar: calendar))
        XCTAssertEqual(viaSetEnd.end, goal, "setEnd: the time first, then the day")
        XCTAssertEqual(viaSetEnd, timeFirst)

        var saved = timeFirst
        saved.title = "夜行バス"
        let draft = try saved.draft(calendarId: "cal").get()
        XCTAssertEqual(draft.start, at(20, 22, 0, month: 12))
        XCTAssertEqual(draft.end, goal)
    }

    /// 1.6.1 (§3.1 16–17, §3.3): a struck end and 終日. On compares the days (the timed 14:00〜13:00 becomes a one-day
    /// event, not struck); an all-day end day before the start is struck; off goes back by `setAllDay`'s rule
    /// (the remembered minutes on the start day, an end not after the start → start + 1 h).
    func testAllDayWithAStruckEnd() {
        var struck = form(timedDraft(20, 14, 0, 15, 0))
        struck.setEndTime(minute: 13 * 60)
        XCTAssertTrue(struck.endIsBeforeStart)

        struck.setAllDay(true)
        XCTAssertEqual(struck.startDay, day(20))
        XCTAssertEqual(struck.endDay, day(20))
        XCTAssertFalse(struck.endIsBeforeStart, "all-day compares the days: the same day")

        struck.setEndDay(day(18))
        XCTAssertTrue(struck.endIsBeforeStart, "all-day: the 18th before the 20th")

        struck.setAllDay(false)
        XCTAssertEqual(struck.start, at(20, 14, 0))
        XCTAssertEqual(struck.end, at(20, 15, 0), "the remembered 13:00 is not after 14:00: start + 1 h")
        XCTAssertFalse(struck.endIsBeforeStart)
    }

    /// 1.6.1 (§3.1 15, §3.3): moving the start while the end is struck clears it, by `setStart`'s rule (a broken length is
    /// 1 h; all-day 0 days): §9 row 2, 14:00 with the end at 13:00, then the start at 12:00 → 12:00〜13:00.
    func testStartMoveClearsAStruckEnd() {
        var row2 = form(timedDraft(9, 14, 0, 15, 0))
        row2.setEndTime(minute: 13 * 60)
        XCTAssertTrue(row2.endIsBeforeStart)
        row2.setStartTime(minute: 12 * 60)
        XCTAssertEqual(row2.start, at(9, 12, 0))
        XCTAssertEqual(row2.end, at(9, 13, 0))
        XCTAssertFalse(row2.endIsBeforeStart)

        var byDay = form(timedDraft(9, 14, 0, 15, 0))
        byDay.setEndDay(day(8))
        XCTAssertTrue(byDay.endIsBeforeStart)
        byDay.setStartDay(day(10))
        XCTAssertEqual(byDay.start, at(10, 14, 0))
        XCTAssertEqual(byDay.end, at(10, 15, 0), "the broken length counts as 1 h")
        XCTAssertFalse(byDay.endIsBeforeStart)

        var allDay = form(allDayDraft(14, days: 2))
        allDay.setEndDay(day(12))
        XCTAssertTrue(allDay.endIsBeforeStart)
        allDay.setStartDay(day(20))
        XCTAssertEqual(allDay.startDay, day(20))
        XCTAssertEqual(allDay.endDay, day(20), "the broken days count as 0")
        XCTAssertFalse(allDay.endIsBeforeStart)
    }

    /// 1.6.1 (§3.6, 0n-12): a struck end is refused by `draft` with today's two errors and their red texts, and struck ⇔
    /// refused (the save stays tappable; the sheet's `save()` is not changed).
    func testDraftRefusesAStruckEnd() {
        var timed = form(timedDraft(7, 10, 0, 11, 0))
        timed.title = "会議"
        timed.setEndTime(minute: 9 * 60)
        XCTAssertEqual(timed.draft(calendarId: "cal"), .failure(.endBeforeStart))
        timed.setEndTime(minute: 10 * 60)
        XCTAssertEqual(timed.draft(calendarId: "cal"), .failure(.endBeforeStart), "an end at the start")

        // Struck ⇔ refused, minute by minute around the start and over midnight.
        for minute in [0, 9 * 60, 10 * 60 - 1, 10 * 60, 10 * 60 + 1, 11 * 60, 23 * 60 + 59] {
            for endDay in [day(6), day(7), day(8)] {
                var probe = timed
                probe.setEndDay(endDay)
                probe.setEndTime(minute: minute)
                let refused = probe.draft(calendarId: "cal") == .failure(.endBeforeStart)
                XCTAssertEqual(probe.endIsBeforeStart, refused, "\(endDay) \(minute)")
            }
        }

        var allDay = form(allDayDraft(14))
        allDay.title = "旅行"
        allDay.setEndDay(day(13))
        XCTAssertEqual(allDay.draft(calendarId: "cal"), .failure(.endDayBeforeStart))
        allDay.setEndDay(day(14))
        XCTAssertNotNil(try? allDay.draft(calendarId: "cal").get(), "the same day saves")

        XCTAssertEqual(EventFormError.endBeforeStart.errorDescription, "終了は開始より後にしてください")
        XCTAssertEqual(EventFormError.endDayBeforeStart.errorDescription, "終了日は開始日以降にしてください")
    }

    /// 1.6.1 (§3.3, R7): the 「開始」 row's calendar over the day the clocks go forward (America/New_York, 2027-03-14): a
    /// timed 9:00〜10:00 keeps its clock times and its hour; an all-day event of three days keeps three days (71 hours over
    /// the jump), saved with the exclusive next midnight.
    func testSetStartDayAcrossDaylightSaving() throws {
        var newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        func nyDay(_ d: Int) -> DayKey { DayKey(year: 2027, month: 3, day: d) }
        func nyAt(_ d: Int, _ hour: Int) -> Date {
            newYork.date(from: DateComponents(year: 2027, month: 3, day: d, hour: hour))!
        }

        var timed = EventEditorForm(draft: EventDraft(title: "Run", allDay: false, start: nyAt(13, 9), end: nyAt(13, 10),
                                                      calendarId: "cal"), calendar: newYork)
        timed.setStartDay(nyDay(14))
        XCTAssertEqual(timed.start, nyAt(14, 9))
        XCTAssertEqual(timed.end, nyAt(14, 10))
        XCTAssertEqual(timed.startMinute, 9 * 60)
        XCTAssertEqual(timed.endMinute, 10 * 60)
        XCTAssertEqual(timed.end.timeIntervalSince(timed.start), 3600)

        var allDay = EventEditorForm(draft: EventDraft(title: "Trip", allDay: true, start: nyDay(11).startOfDay(in: newYork),
                                                       end: nyDay(14).startOfDay(in: newYork), calendarId: "cal"),
                                     calendar: newYork)
        XCTAssertEqual(allDay.endDay, nyDay(13))
        allDay.setStartDay(nyDay(14))
        XCTAssertEqual(allDay.startDay, nyDay(14))
        XCTAssertEqual(allDay.endDay, nyDay(16))
        let draft = try allDay.draft(calendarId: "cal").get()
        XCTAssertEqual(draft.start, nyDay(14).startOfDay(in: newYork))
        XCTAssertEqual(draft.end, nyDay(17).startOfDay(in: newYork))
        XCTAssertEqual(draft.end.timeIntervalSince(draft.start), 71 * 3600)
    }

    // MARK: draft(calendarId:)

    func testDraftErrors() {
        var form = EventEditorForm(draft: timedDraft(7, 10, 0, 11, 0), calendar: calendar)
        form.title = "   "
        XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.emptyTitle))

        form.title = "会議"
        form.endDay = day(7)
        form.endMinute = 9 * 60 // forced past the setters
        XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.endBeforeStart))
        form.endMinute = 10 * 60
        XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.endBeforeStart))

        var allDay = EventEditorForm(draft: allDayDraft(14), calendar: calendar)
        allDay.title = "旅行"
        allDay.endDay = day(13)
        XCTAssertEqual(allDay.draft(calendarId: "cal"), .failure(.endDayBeforeStart))

        XCTAssertEqual(EventFormError.emptyTitle.errorDescription, "タイトルを入力してください")
        XCTAssertEqual(EventFormError.endBeforeStart.errorDescription, "終了は開始より後にしてください")
        XCTAssertEqual(EventFormError.endDayBeforeStart.errorDescription, "終了日は開始日以降にしてください")
    }

    func testDraftValuesAndAllDayExclusiveEnd() throws {
        var allDay = EventEditorForm(draft: allDayDraft(9, days: 3), calendar: calendar)
        allDay.title = "  家族旅行 "
        allDay.location = " 箱根 "
        allDay.notes = "温泉\n\n  "
        let draft = try allDay.draft(calendarId: "family").get()
        XCTAssertEqual(draft.title, "家族旅行")
        XCTAssertEqual(draft.location, "箱根")
        XCTAssertEqual(draft.notes, "温泉")
        XCTAssertTrue(draft.allDay)
        XCTAssertEqual(draft.calendarId, "family")
        XCTAssertEqual(draft.start, day(9).startOfDay(in: calendar))
        // The inclusive end day (the 11th) becomes the exclusive next midnight (the 12th 0:00).
        XCTAssertEqual(draft.end, day(12).startOfDay(in: calendar))

        var timed = EventEditorForm(draft: timedDraft(7, 10, 0, 11, 30), calendar: calendar)
        timed.title = "打合せ"
        let timedDraft = try timed.draft(calendarId: "work").get()
        XCTAssertFalse(timedDraft.allDay)
        XCTAssertEqual(timedDraft.start, at(7, 10, 0))
        XCTAssertEqual(timedDraft.end, at(7, 11, 30))

        // A draft → form → draft round trip is the identity for a clean draft.
        let again = try EventEditorForm(draft: timedDraft, calendar: calendar).draft(calendarId: "work").get()
        XCTAssertEqual(again, timedDraft)
    }

    func testTrailingWhitespaceTrimming() {
        XCTAssertEqual(EventEditorForm.trimmingTrailingWhitespace("a b \n\t "), "a b")
        XCTAssertEqual(EventEditorForm.trimmingTrailingWhitespace("  lead"), "  lead")
        XCTAssertEqual(EventEditorForm.trimmingTrailingWhitespace("   "), "")
        XCTAssertEqual(EventEditorForm.trimmingTrailingWhitespace(""), "")
    }
}

private extension EventDraft {
    func with(_ change: (inout EventDraft) -> Void) -> EventDraft {
        var copy = self
        change(&copy)
        return copy
    }
}
