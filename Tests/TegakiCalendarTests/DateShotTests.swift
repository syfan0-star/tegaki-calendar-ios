import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.9, §5.4 row S, §5.5, §6.5, 0n-15, 0n-16): screenshot mode's `--screenshot-date`, the
/// state the create sheet's date rows open in for the photos of "Date rows shots (1.6.1)" and for `DateRowsUITests` (which only
/// tap the date buttons and press 「保存」 and 「キャンセル」: no title typed, no switch, no wheel turned, no day picked).
/// - The five values are read (`timed`, `start-day`, `start-time`, `end-before`, `repeat-end`); an unknown value (the first
///   edition's `end-day` and `end-time` included), a missing value and no argument are nil, and nothing else of the Config
///   changes (so every earlier photo, UI test and fixture stays 1.6's).
/// - It is not a `Sheet` (the frozen ScreenshotModeTests keep the 11, F-4), opens no sheet by itself and is not the repeat's
///   `--screenshot-repeat` (whose `end-before` is another state).
/// - `dateShot(_:)` hands the create sheet's init the Config's value (nil outside screenshot mode).
/// - `DateShot.openField`: the first `openField` of each state (§3.9).
/// - `DateShot.apply(to:language:)`: what each state does to the create sheet's form, which opens on the demo's all-day day:
///   timed 9:00–10:00 for `timed`, `start-day` and `start-time`; the same, struck, with the end an hour before the start and
///   the demo's title for `end-before` (so 「保存」 is refused with the dates' red text, UI test 4); 毎週 ending on 「日付」 on
///   the all-day day for `repeat-end`. Nothing else of the form changes.
/// Pure functions of the arguments and the form: no clock, no simulator screen, no store. The calendar is Asia/Tokyo whatever
/// the machine's time zone is.
@MainActor
final class DateShotTests: XCTestCase {
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10"]
    private let october = YearMonth(year: 2026, month: 10)
    private let values = ["timed", "start-day", "start-time", "end-before", "repeat-end"]

    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? calendar.timeZone
        return calendar
    }()

    private func config(_ extra: [String], file: StaticString = #filePath, line: UInt = #line) throws -> ScreenshotMode.Config {
        try XCTUnwrap(ScreenshotMode.parse(base + extra), "screenshot mode is on", file: file, line: line)
    }

    /// The demo's create day (`createDemoDay`): the 14th of October 2026.
    private var demoDay: DayKey { ScreenshotMode.createDemoDay(for: october) }

    /// The create sheet's form as `--screenshot-sheet create` opens it (`openCreate(range: .allDay(createDemoDay))`), in Tokyo.
    private func demoCreateForm() -> EventEditorForm {
        EventEditorForm(draft: EventDraft(range: .allDay(demoDay, calendar: tokyo), calendarId: "cal"), calendar: tokyo)
    }

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: tokyo).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func applied(_ shot: ScreenshotMode.DateShot, to form: EventEditorForm,
                         language: UILanguage = .ja) -> EventEditorForm {
        var form = form
        shot.apply(to: &form, language: language)
        return form
    }

    // MARK: - The argument

    /// §2.1: the raw values are the contract's, in its order; no `Sheet` is added (F-4).
    func testTheValuesAreTheContracts() {
        XCTAssertEqual(ScreenshotMode.DateShot.allCases.map(\.rawValue), values)
        XCTAssertEqual(ScreenshotMode.DateShot.timed.rawValue, "timed")
        XCTAssertEqual(ScreenshotMode.DateShot.startDay.rawValue, "start-day")
        XCTAssertEqual(ScreenshotMode.DateShot.startTime.rawValue, "start-time")
        XCTAssertEqual(ScreenshotMode.DateShot.endBefore.rawValue, "end-before")
        XCTAssertEqual(ScreenshotMode.DateShot.repeatEnd.rawValue, "repeat-end")
        XCTAssertEqual(ScreenshotMode.Sheet.allCases.count, 11, "the sheets stay 11 (F-4)")
        XCTAssertNil(ScreenshotMode.Sheet(rawValue: "date"))
        for value in values {
            XCTAssertNil(ScreenshotMode.Sheet(rawValue: value), "\(value) is no sheet")
        }
    }

    /// §3.9: each value is read; with the create sheet the photos and the UI tests pass, nothing else of the Config changes.
    func testTheFiveValuesAreRead() throws {
        let plain = try config(["--screenshot-page", "month", "--screenshot-sheet", "create"])
        XCTAssertNil(plain.dateShot, "none without the argument")
        for shot in ScreenshotMode.DateShot.allCases {
            var given = try config(["--screenshot-page", "month", "--screenshot-sheet", "create", "--screenshot-date", shot.rawValue])
            XCTAssertEqual(given.dateShot, shot, shot.rawValue)
            XCTAssertEqual(given.sheet, .create, "\(shot.rawValue): the sheet asked for")
            given.dateShot = nil
            XCTAssertEqual(given, plain, "\(shot.rawValue): nothing else changes")
            // Anywhere in the arguments, before the sheet or before --screenshot-mode.
            XCTAssertEqual(try config(["--screenshot-date", shot.rawValue, "--screenshot-sheet", "create"]).dateShot, shot)
            XCTAssertEqual(ScreenshotMode.parse(["--screenshot-date", shot.rawValue] + base)?.dateShot, shot)
            // With the photos' other arguments (the language's week start, the pseudo language's launch) it stays the same.
            let photo = try config(["--screenshot-sheet", "create", "--screenshot-week-start", "auto", "--screenshot-date", shot.rawValue])
            XCTAssertEqual(photo.dateShot, shot, "\(shot.rawValue) with --screenshot-week-start auto")
        }
    }

    /// An unknown value (the first edition's `end-day` and `end-time` too), a value in other letters, an empty one and a
    /// missing one are nil; so is no argument at all; and without `--screenshot-mode` there is no Config.
    func testUnknownMissingAndNoArgumentAreNil() throws {
        for value in ["end-day", "end-time", "Timed", "TIMED", "start_day", "startDay", "start", "end", "repeat", "date",
                      "create", "create-weekly", "edit-custom", " timed", "timed ", ""] {
            XCTAssertNil(try config(["--screenshot-sheet", "create", "--screenshot-date", value]).dateShot, "「\(value)」")
        }
        XCTAssertNil(try config(["--screenshot-sheet", "create", "--screenshot-date"]).dateShot, "no value after it")
        XCTAssertNil(try config(["--screenshot-sheet", "create"]).dateShot, "no argument")
        XCTAssertNil(try config([]).dateShot, "no argument, no sheet")
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-sheet", "create", "--screenshot-date", "start-day"]),
                     "not screenshot mode: no Config")
    }

    /// The argument opens no sheet by itself (unlike `--screenshot-settings-section`), keeps the page asked for, and is not
    /// `--screenshot-repeat` (the two `end-before` values are two arguments' own).
    func testItOpensNoSheetByItselfAndIsNotTheRepeat() throws {
        for value in values {
            let alone = try config(["--screenshot-page", "week", "--screenshot-date", value])
            XCTAssertNil(alone.sheet, value)
            XCTAssertEqual(alone.page, .week, value)
            XCTAssertNil(alone.repeatShot, "\(value): no repeat")
            var plain = alone
            plain.dateShot = nil
            XCTAssertEqual(plain, try config(["--screenshot-page", "week"]), value)
        }
        let repeatOnly = try config(["--screenshot-sheet", "create", "--screenshot-repeat", "end-before"])
        XCTAssertEqual(repeatOnly.repeatShot, .endBefore)
        XCTAssertNil(repeatOnly.dateShot, "--screenshot-repeat end-before is the repeat's state, not the dates'")
        let dateOnly = try config(["--screenshot-sheet", "create", "--screenshot-date", "end-before"])
        XCTAssertEqual(dateOnly.dateShot, .endBefore)
        XCTAssertNil(dateOnly.repeatShot, "--screenshot-date end-before is the dates' state, not the repeat's")
        let both = try config(["--screenshot-sheet", "create", "--screenshot-repeat", "create-weekly", "--screenshot-date", "timed"])
        XCTAssertEqual(both.repeatShot, .createWeekly)
        XCTAssertEqual(both.dateShot, .timed)
    }

    /// `dateShot(_:)`, what the create sheet's init reads: the Config's value; nil without the argument, for an unknown value
    /// and in normal use (no Config).
    func testDateShotHandsOverTheConfigsValue() throws {
        XCTAssertNil(ScreenshotMode.dateShot(nil), "normal use")
        XCTAssertNil(ScreenshotMode.dateShot(try config(["--screenshot-sheet", "create"])), "no argument")
        XCTAssertNil(ScreenshotMode.dateShot(try config(["--screenshot-sheet", "create", "--screenshot-date", "end-day"])),
                     "an unknown value")
        for shot in ScreenshotMode.DateShot.allCases {
            let given = try config(["--screenshot-sheet", "create", "--screenshot-date", shot.rawValue])
            XCTAssertEqual(ScreenshotMode.dateShot(given), shot, shot.rawValue)
        }
    }

    // MARK: - The first open editor (`openField`)

    /// §3.9: `timed` opens nothing, `start-day` 「開始」's calendar, `start-time` its wheel, `end-before` 「終了」's wheel (the one
    /// a refused 「保存」 closes, UI test 4), `repeat-end` the repeat's 「日付」 calendar.
    func testTheFirstOpenEditorOfEachState() {
        let expected: [ScreenshotMode.DateShot: EventDateField?] = [
            .timed: nil,
            .startDay: .startDay,
            .startTime: .startTime,
            .endBefore: .endTime,
            .repeatEnd: .repeatEnd,
        ]
        XCTAssertEqual(expected.count, ScreenshotMode.DateShot.allCases.count)
        for shot in ScreenshotMode.DateShot.allCases {
            XCTAssertEqual(shot.openField, expected[shot] ?? nil, shot.rawValue)
        }
        // The calendars of the photos (`start-day`, `repeat-end`) and the wheels (`start-time`, `end-before`).
        XCTAssertEqual(ScreenshotMode.DateShot.allCases.compactMap(\.openField).filter(\.isTime), [.startTime, .endTime])
        XCTAssertEqual(ScreenshotMode.DateShot.allCases.compactMap(\.openField).filter { !$0.isTime }, [.startDay, .repeatEnd])
    }

    // MARK: - The form (`apply(to:language:)`)

    /// The create sheet of `--screenshot-sheet create` opens all-day on the demo's day (UI test 3 reads that shape without
    /// `--screenshot-date`): the 14th, the remembered minutes 9:00 and 10:00, no title, no repeat, open.
    func testTheDemoCreateSheetOpensAllDay() {
        let form = demoCreateForm()
        XCTAssertEqual(demoDay, DayKey(year: 2026, month: 10, day: 14))
        XCTAssertTrue(form.allDay)
        XCTAssertEqual(form.startDay, demoDay)
        XCTAssertEqual(form.endDay, demoDay)
        XCTAssertEqual(form.startMinute, 9 * 60)
        XCTAssertEqual(form.endMinute, 10 * 60)
        XCTAssertEqual(form.title, "")
        XCTAssertEqual(form.repeatPick, .never)
        XCTAssertEqual(form.repeatNow, RepeatNow())
        XCTAssertFalse(form.endIsBeforeStart)
    }

    /// `timed`, `start-day` and `start-time` turn the demo timed (`setAllDay(false)`: 9:00–10:00 on the 14th), not struck, and
    /// change nothing else: no title, the repeat at 「しない」. The three differ only in what is open.
    func testTheTimedStatesTurnTheDemoTimed() {
        var expected = demoCreateForm()
        expected.setAllDay(false)
        for shot in [ScreenshotMode.DateShot.timed, .startDay, .startTime] {
            let form = applied(shot, to: demoCreateForm())
            XCTAssertEqual(form, expected, shot.rawValue)
            XCTAssertFalse(form.allDay, shot.rawValue)
            XCTAssertEqual(form.start, at(demoDay, 9), shot.rawValue)
            XCTAssertEqual(form.end, at(demoDay, 10), shot.rawValue)
            XCTAssertFalse(form.endIsBeforeStart, "\(shot.rawValue): not struck")
            XCTAssertFalse(EventDatePill.isStruck(.endTime, endIsBeforeStart: form.endIsBeforeStart), shot.rawValue)
            XCTAssertEqual(form.title, "", "\(shot.rawValue): the sheet's own, empty title")
            XCTAssertEqual(form.repeatPick, .never, shot.rawValue)
            XCTAssertEqual(form.repeatEndKind, .never, shot.rawValue)
            XCTAssertEqual(form.repeatChoice, RepeatChoice.off, shot.rawValue)
            XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.emptyTitle), "\(shot.rawValue): never saved by a UI test")
        }
    }

    /// `end-before`: timed, the end an hour before the start on the start's day (9:00 → 8:00 on the 14th), so the 「終了」
    /// buttons are struck; the demo's title in the language asked for, so that 「保存」 is refused with the dates' red text
    /// (`endBeforeStart`, not the title's), which closes the open wheel and scrolls to the text (UI test 4, §3.2).
    func testEndBeforeIsStruckAndSavesToTheDatesRedText() throws {
        for language in [UILanguage.ja, .en, .de] {
            let form = applied(.endBefore, to: demoCreateForm(), language: language)
            let title = try XCTUnwrap(ScreenshotMode.dateTitle(.endBefore, language: language), "\(language)")
            var expected = demoCreateForm()
            expected.setAllDay(false)
            expected.setEndTime(minute: 8 * 60)
            expected.title = title
            XCTAssertEqual(form, expected, "\(language)")
            XCTAssertFalse(form.allDay)
            XCTAssertEqual(form.start, at(demoDay, 9), "\(language): the start as the timed states'")
            XCTAssertEqual(form.end, at(demoDay, 8), "\(language): an hour before the start")
            XCTAssertEqual(form.endDay, form.startDay, "\(language): on the start's day")
            XCTAssertTrue(form.endIsBeforeStart, "\(language): struck")
            XCTAssertTrue(EventDatePill.isStruck(.endDay, endIsBeforeStart: form.endIsBeforeStart), "\(language)")
            XCTAssertTrue(EventDatePill.isStruck(.endTime, endIsBeforeStart: form.endIsBeforeStart), "\(language)")
            XCTAssertFalse(EventDatePill.isStruck(.startTime, endIsBeforeStart: form.endIsBeforeStart), "\(language)")
            XCTAssertEqual(form.title, L.text("demo.event.weeklyMeeting", in: language), "\(language)")
            XCTAssertFalse(form.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(language): not empty")
            XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.endBeforeStart),
                           "\(language): the save gets past the title to the dates' red text")
            XCTAssertEqual(form.repeatPick, .never, "\(language): no repeat (its own check would come after the dates')")
        }
    }

    /// `end-before` is struck whatever the timed start (an end before 1:00 clamps to the day's 0:00, still not after the start;
    /// a start whose end was on the next day gets its end back on the start's day), and keeps a title the form already has.
    func testEndBeforeIsStruckWhateverTheStart() {
        // (start hour, minute, end hour, minute); 24:30 is the next day's 0:30.
        let starts: [(Int, Int, Int, Int)] = [(0, 0, 1, 0), (0, 30, 1, 30), (1, 0, 2, 0), (9, 0, 10, 0), (23, 30, 24, 30)]
        for (h0, m0, h1, m1) in starts {
            let start = at(demoDay, h0, m0)
            let end = at(demoDay, h1, m1)
            let draft = EventDraft(title: "Trip", allDay: false, start: start, end: end, calendarId: "cal")
            let form = applied(.endBefore, to: EventEditorForm(draft: draft, calendar: tokyo))
            let name = "\(h0):\(m0)"
            XCTAssertFalse(form.allDay, name)
            XCTAssertEqual(form.start, start, "\(name): the start is kept")
            XCTAssertEqual(form.endDay, form.startDay, "\(name): the end on the start's day")
            XCTAssertTrue(form.endIsBeforeStart, "\(name): struck")
            XCTAssertEqual(form.draft(calendarId: "cal"), .failure(.endBeforeStart), name)
            XCTAssertEqual(form.title, "Trip", "\(name): a title the form has is kept")
        }
    }

    /// `repeat-end`: the demo's all-day day is kept, and the repeat is 毎週 ending on 「日付」, as the two menus leave it
    /// (`repeatEndDay` nil: the default end day, the 14th of November). The repeat's 「日付」 row is there and enabled (the
    /// sheet's `repeatEndRowShown`, §3.2: a frequency, the end 「日付」, a new event's open repeat), so its calendar, the
    /// first `openField`, is not closed by `.repeatEndRow(shown: false)`.
    func testRepeatEndOpensTheRepeatsDayOnTheAllDayDemo() {
        let form = applied(.repeatEnd, to: demoCreateForm())
        var expected = demoCreateForm()
        expected.repeatPick = .weekly
        expected.repeatEndKind = .date
        XCTAssertEqual(form, expected)
        XCTAssertTrue(form.allDay, "all-day as the demo opens")
        XCTAssertEqual(form.startDay, demoDay)
        XCTAssertEqual(form.endDay, demoDay)
        XCTAssertFalse(form.endIsBeforeStart)
        XCTAssertEqual(form.title, "", "the sheet's own, empty title")
        XCTAssertNil(form.repeatEndDay, "the default end day, as the menus leave it")
        XCTAssertEqual(form.repeatUntilDay, DayKey(year: 2026, month: 11, day: 14))
        XCTAssertEqual(form.repeatChoice, RepeatChoice(frequency: .weekly, end: .until(DayKey(year: 2026, month: 11, day: 14))))
        XCTAssertGreaterThan(form.repeatUntilDay, form.startDay, "not refused as an end before the start (§3.8)")
        XCTAssertNotNil(form.repeatPick.frequency, "the 「終わり」 row is there")
        XCTAssertEqual(form.repeatEndKind, .date, "the 「日付」 row is there")
        XCTAssertEqual(form.repeatNow.lock, .open, "and enabled (a new event's repeat is open)")
        XCTAssertEqual(EventDateField.after(.repeatEndRow(shown: true), open: ScreenshotMode.DateShot.repeatEnd.openField),
                       .repeatEnd)
    }

    /// `dateTitle`: the demo's weekly meeting for `end-before` only (the key 1.6's `repeatTitle` gives: no key is added); the
    /// other four states, whose photos and UI tests never save, keep the sheet's own, empty title.
    func testOnlyEndBeforeGivesATitle() throws {
        for language in [UILanguage.ja, .en, .de] {
            XCTAssertEqual(ScreenshotMode.dateTitle(.endBefore, language: language), L.text("demo.event.weeklyMeeting", in: language))
            for shot in [ScreenshotMode.DateShot.timed, .startDay, .startTime, .repeatEnd] {
                XCTAssertNil(ScreenshotMode.dateTitle(shot, language: language), "\(shot.rawValue), \(language)")
                XCTAssertEqual(applied(shot, to: demoCreateForm(), language: language).title, "", "\(shot.rawValue), \(language)")
            }
        }
        let weekly = try config(["--screenshot-sheet", "create", "--screenshot-repeat", "end-before"])
        XCTAssertEqual(ScreenshotMode.dateTitle(.endBefore, language: .ja), ScreenshotMode.repeatTitle(weekly, language: .ja),
                       "the same title as 1.6's end-before")
    }

    /// Applying a state again changes nothing: each state is a shape, not a step (`end-before` puts the end an hour before the
    /// start; it does not move the end an hour back).
    func testApplyingTwiceIsTheSameAsOnce() {
        for shot in ScreenshotMode.DateShot.allCases {
            let once = applied(shot, to: demoCreateForm())
            XCTAssertEqual(applied(shot, to: once), once, shot.rawValue)
        }
    }
}
