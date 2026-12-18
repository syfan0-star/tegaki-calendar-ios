import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.12, §5.4 row U, 0m-16, 0m-17): screenshot mode's `--screenshot-repeat`, the repeat the
/// event sheet opens with for the photos of "Repeat sheet shots (1.6)" and for `RepeatSheetUITests` (which never move the menu
/// `Picker`, the `Stepper` or the `DatePicker`).
/// - The three values are read (`create-weekly`, `edit-custom`, `end-before`); an unknown value, a missing value and no
///   argument are nil, and nothing else of the Config changes (so every earlier photo, UI test and fixture stays 1.5.1's).
/// - It is not a `Sheet` (the frozen ScreenshotModeTests keep the 11, F-4) and opens no sheet by itself.
/// - `repeatNow`: with `edit-custom` the edit sheet's event (`editDemoEventId`) is 「カスタム」 and open; anything else —
///   no argument and an unknown value included — is `RepeatNow()` (RQ17: a screenshot mode that does not read `edit-custom`).
/// - `repeatChoice`: the create sheet's start, 毎週 with 回数 10 for `create-weekly`, 毎週 ending on the day before the start
///   for `end-before`, nil otherwise.
/// - `repeatTitle` (the D1 review): the demo's weekly meeting as the create sheet's title for `create-weekly` and
///   `end-before`, so that UI tests 1 and 2 reach the repeat's check without typing (§5.5); nil otherwise.
/// Pure functions of the arguments: no clock, no simulator screen, no store. The calendar is Asia/Tokyo whatever the
/// machine's time zone is (0m-54).
@MainActor
final class EventRepeatShotsTests: XCTestCase {
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10"]
    private let october = YearMonth(year: 2026, month: 10)

    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? calendar.timeZone
        return calendar
    }()

    private func config(_ extra: [String], file: StaticString = #filePath, line: UInt = #line) throws -> ScreenshotMode.Config {
        try XCTUnwrap(ScreenshotMode.parse(base + extra), "screenshot mode is on", file: file, line: line)
    }

    // MARK: - The argument

    /// §2.1: the raw values are the contract's, in its order; no `Sheet` is added (F-4).
    func testTheValuesAreTheContracts() {
        XCTAssertEqual(ScreenshotMode.RepeatShot.allCases.map(\.rawValue), ["create-weekly", "edit-custom", "end-before"])
        XCTAssertEqual(ScreenshotMode.RepeatShot.createWeekly.rawValue, "create-weekly")
        XCTAssertEqual(ScreenshotMode.RepeatShot.editCustom.rawValue, "edit-custom")
        XCTAssertEqual(ScreenshotMode.RepeatShot.endBefore.rawValue, "end-before")
        XCTAssertEqual(ScreenshotMode.Sheet.allCases.count, 11, "the sheets stay 11 (F-4)")
        XCTAssertNil(ScreenshotMode.Sheet(rawValue: "repeat"))
        XCTAssertEqual(ScreenshotMode.repeatShotCount, 10, "回数 10, the sheet's default count (0m-12)")
    }

    /// §3.12: each value is read; with the sheet the photos and the UI tests pass, nothing else of the Config changes.
    func testTheThreeValuesAreRead() throws {
        let cases: [(String, ScreenshotMode.RepeatShot, String)] = [
            ("create-weekly", .createWeekly, "create"),
            ("edit-custom", .editCustom, "edit"),
            ("end-before", .endBefore, "create"),
        ]
        for (value, shot, sheet) in cases {
            let plain = try config(["--screenshot-page", "month", "--screenshot-sheet", sheet])
            XCTAssertNil(plain.repeatShot, "\(sheet): none without the argument")
            var given = try config(["--screenshot-page", "month", "--screenshot-sheet", sheet, "--screenshot-repeat", value])
            XCTAssertEqual(given.repeatShot, shot, value)
            XCTAssertEqual(given.sheet, ScreenshotMode.Sheet(rawValue: sheet), "\(value): the sheet asked for")
            given.repeatShot = nil
            XCTAssertEqual(given, plain, "\(value): nothing else changes")
            // Anywhere in the arguments, before the sheet or before --screenshot-mode.
            XCTAssertEqual(try config(["--screenshot-repeat", value, "--screenshot-sheet", sheet]).repeatShot, shot, value)
            XCTAssertEqual(ScreenshotMode.parse(["--screenshot-repeat", value] + base)?.repeatShot, shot, value)
        }
    }

    /// An unknown value, a value in other letters, an empty one and a missing one are nil; so is no argument at all; and
    /// without `--screenshot-mode` there is no Config.
    func testUnknownMissingAndNoArgumentAreNil() throws {
        for value in ["weekly", "Create-Weekly", "create_weekly", "create", "edit", "custom", "EDIT-CUSTOM", "end", ""] {
            XCTAssertNil(try config(["--screenshot-sheet", "create", "--screenshot-repeat", value]).repeatShot, "「\(value)」")
        }
        XCTAssertNil(try config(["--screenshot-sheet", "create", "--screenshot-repeat"]).repeatShot, "no value after it")
        XCTAssertNil(try config(["--screenshot-sheet", "create"]).repeatShot, "no argument")
        XCTAssertNil(try config([]).repeatShot, "no argument, no sheet")
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-sheet", "create", "--screenshot-repeat", "create-weekly"]),
                     "not screenshot mode: no Config")
    }

    /// The argument opens no sheet by itself (unlike `--screenshot-settings-section`) and keeps the page asked for.
    func testItOpensNoSheetByItself() throws {
        for value in ["create-weekly", "edit-custom", "end-before"] {
            let alone = try config(["--screenshot-page", "week", "--screenshot-repeat", value])
            XCTAssertNil(alone.sheet, value)
            XCTAssertEqual(alone.page, .week, value)
            var plain = alone
            plain.repeatShot = nil
            XCTAssertEqual(plain, try config(["--screenshot-page", "week"]), value)
        }
    }

    // MARK: - The edit sheet (`repeatNow`)

    /// `edit-custom` makes the edit sheet's event 「カスタム」 and open (UI test 3, the photos); every other event keeps no repeat.
    func testEditCustomIsCustomAndOpenForTheEditSheetsEvent() throws {
        let custom = try config(["--screenshot-sheet", "edit", "--screenshot-repeat", "edit-custom"])
        XCTAssertEqual(ScreenshotMode.editDemoEventId, "demo-3")
        XCTAssertEqual(ScreenshotMode.repeatNow(custom, eventId: ScreenshotMode.editDemoEventId),
                       RepeatNow(shown: .custom, lock: .open))
        for other in ["demo-1", "demo-2", "demo-30", "", "demo-3@1"] {
            XCTAssertEqual(ScreenshotMode.repeatNow(custom, eventId: other), RepeatNow(), "\(other): no demo event repeats (F-5)")
        }
    }

    /// No argument, an unknown value, the create sheet's values and normal use (no Config) are `RepeatNow()`: no repeat, open.
    func testEverythingElseIsNoRepeat() throws {
        let id = ScreenshotMode.editDemoEventId
        XCTAssertEqual(ScreenshotMode.repeatNow(nil, eventId: id), RepeatNow(), "normal use")
        XCTAssertEqual(ScreenshotMode.repeatNow(try config(["--screenshot-sheet", "edit"]), eventId: id), RepeatNow(), "no argument")
        for value in ["create-weekly", "end-before", "custom", "Edit-Custom", ""] {
            let given = try config(["--screenshot-sheet", "edit", "--screenshot-repeat", value])
            XCTAssertEqual(ScreenshotMode.repeatNow(given, eventId: id), RepeatNow(), "「\(value)」")
        }
        XCTAssertEqual(RepeatNow(), RepeatNow(shown: .none, lock: .open), "a new event's: no repeat, open")
    }

    // MARK: - The create sheet (`repeatChoice`)

    /// `create-weekly`: 毎週 with 回数 10, whatever the start (UI test 1, the photos).
    func testCreateWeeklyStartsAtEveryWeekTenTimes() throws {
        let given = try config(["--screenshot-sheet", "create", "--screenshot-repeat", "create-weekly"])
        let start = ScreenshotMode.createDemoDay(for: october).startOfDay(in: tokyo)
        let choice = try XCTUnwrap(ScreenshotMode.repeatChoice(given, start: start, calendar: tokyo))
        XCTAssertEqual(choice, RepeatChoice(frequency: .weekly, end: .count(10)))
        XCTAssertEqual(ScreenshotMode.repeatChoice(given, start: start.addingTimeInterval(86_400 * 40), calendar: tokyo), choice)
        XCTAssertNotEqual(choice, RepeatChoice.off)
    }

    /// `end-before`: 毎週 ending on the day before the start's day in the calendar passed (the demo's 14 October → the 13th,
    /// across a month's start and a year's start too, timed or all-day), so the save refuses it (UI test 2).
    func testEndBeforeEndsTheDayBeforeTheStart() throws {
        let given = try config(["--screenshot-sheet", "create", "--screenshot-repeat", "end-before"])
        XCTAssertEqual(ScreenshotMode.createDemoDay(for: october), DayKey(year: 2026, month: 10, day: 14))
        let cases: [(DayKey, TimeInterval, DayKey)] = [
            (DayKey(year: 2026, month: 10, day: 14), 0, DayKey(year: 2026, month: 10, day: 13)),
            (DayKey(year: 2026, month: 10, day: 14), 23 * 3600 + 59 * 60, DayKey(year: 2026, month: 10, day: 13)),
            (DayKey(year: 2026, month: 11, day: 1), 10 * 3600, DayKey(year: 2026, month: 10, day: 31)),
            (DayKey(year: 2027, month: 1, day: 1), 0, DayKey(year: 2026, month: 12, day: 31)),
            (DayKey(year: 2028, month: 3, day: 1), 0, DayKey(year: 2028, month: 2, day: 29)),
        ]
        for (day, offset, before) in cases {
            let start = day.startOfDay(in: tokyo).addingTimeInterval(offset)
            let choice = try XCTUnwrap(ScreenshotMode.repeatChoice(given, start: start, calendar: tokyo), "\(day)")
            XCTAssertEqual(choice, RepeatChoice(frequency: .weekly, end: .until(before)), "\(day) + \(offset) s")
            guard case .until(let end) = choice.end else { return XCTFail("\(day): an end day") }
            XCTAssertLessThan(end, DayKey(start, calendar: tokyo), "\(day): the end day is before the start's day")
        }
    }

    /// `edit-custom`, no argument, an unknown value and normal use leave the create sheet at its own start (nil).
    func testTheCreateSheetIsLeftAloneOtherwise() throws {
        let start = ScreenshotMode.createDemoDay(for: october).startOfDay(in: tokyo)
        XCTAssertNil(ScreenshotMode.repeatChoice(nil, start: start, calendar: tokyo), "normal use")
        XCTAssertNil(ScreenshotMode.repeatChoice(try config(["--screenshot-sheet", "create"]), start: start, calendar: tokyo),
                     "no argument")
        for value in ["edit-custom", "weekly", ""] {
            let given = try config(["--screenshot-sheet", "create", "--screenshot-repeat", value])
            XCTAssertNil(ScreenshotMode.repeatChoice(given, start: start, calendar: tokyo), "「\(value)」")
        }
    }

    /// `create-weekly` and `end-before` give the create sheet the demo's weekly meeting as its title, in the language asked
    /// for (a key the demo month already has: no new key), so that 「保存」 gets past the title's check (§3.8) without typing;
    /// `edit-custom`, no argument, an unknown value and normal use give none (the sheet's own title).
    func testTheCreateSheetsTitleIsTheDemosWeeklyMeeting() throws {
        for value in ["create-weekly", "end-before"] {
            let given = try config(["--screenshot-sheet", "create", "--screenshot-repeat", value])
            for language in [UILanguage.ja, .en, .de] {
                let title = try XCTUnwrap(ScreenshotMode.repeatTitle(given, language: language), "\(value), \(language)")
                XCTAssertEqual(title, L.text("demo.event.weeklyMeeting", in: language), "\(value), \(language)")
                XCTAssertFalse(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(value), \(language): not empty")
            }
        }
        XCTAssertNil(ScreenshotMode.repeatTitle(nil), "normal use")
        XCTAssertNil(ScreenshotMode.repeatTitle(try config(["--screenshot-sheet", "create"])), "no argument")
        for value in ["edit-custom", "weekly", ""] {
            let given = try config(["--screenshot-sheet", "create", "--screenshot-repeat", value])
            XCTAssertNil(ScreenshotMode.repeatTitle(given), "「\(value)」")
        }
    }
}
