import SwiftUI
import XCTest
@testable import TegakiCalendar

/// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.2, §3.4, §3.6, §3.11, §5.4, §5.7): the decisions of the date rows, pure, so a
/// mutation of them fails here (the mutation branch runs no UI test):
/// - one at a time (`EventDateField.next`, RD-3): a tap opens, the same button closes, any other switches in one tap;
/// - the other ways it closes (`EventDateField.after`, RD-11, RD-12): 終日 on closes the wheels only, disabled fields and a
///   refused 「保存」 close it, the repeat's 「日付」 row going away closes `.repeatEnd` only;
/// - where the sheet scrolls (`EventDateField.scrollTarget`, RD-13): roomy, the row under the open one then the tapped
///   row; narrow, the open editor (a calendar from its top);
/// - the strikethrough (`EventDatePill.isStruck`, RD-2): the two buttons of 「終了」 while the end is not after the start;
/// - what a button reads (`EventDatePill.label`, RD-5): the row's name and the shown text, nothing joining them;
/// - what a button shows (`EventDatePill.dayText` / `timeText`, RD-14): the compact picker's text until 1.6 (DP-4).
@MainActor
final class EventDateRowsTests: XCTestCase {
    private let all: [EventDateField] = [.startDay, .startTime, .endDay, .endTime, .repeatEnd]
    private let calendars: [EventDateField] = [.startDay, .endDay, .repeatEnd]
    private let wheels: [EventDateField] = [.startTime, .endTime]

    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        calendar.locale = Locale(identifier: "ja_JP")
        return calendar
    }()

    // MARK: - One at a time (§3.2, RD-3)

    func testATapOpensClosesOrSwitches() {
        for tapped in all {
            XCTAssertEqual(EventDateField.next(open: nil, tapped: tapped), tapped, "nothing open: \(tapped) opens")
            XCTAssertNil(EventDateField.next(open: tapped, tapped: tapped), "the same button closes \(tapped)")
            for open in all where open != tapped {
                XCTAssertEqual(EventDateField.next(open: open, tapped: tapped), tapped, "\(open) → \(tapped) in one tap")
            }
        }
        // The cases of the UI tests 1 and 5 and the owner's rows 1, 3 and 4.
        XCTAssertEqual(EventDateField.next(open: .startDay, tapped: .startTime), .startTime, "the same row's other button")
        XCTAssertEqual(EventDateField.next(open: .startTime, tapped: .endDay), .endDay, "the other row")
        XCTAssertNil(EventDateField.next(open: .endDay, tapped: .endDay), "the same button again")
        XCTAssertEqual(EventDateField.next(open: .repeatEnd, tapped: .startDay), .startDay, "the repeat's 日付 → 開始")
        XCTAssertEqual(EventDateField.next(open: .startDay, tapped: .repeatEnd), .repeatEnd, "開始 → the repeat's 日付")
    }

    // MARK: - The other ways it closes (§3.2, RD-11, RD-12)

    func testWhatAChangeCloses() {
        // 終日 on closes a time wheel and keeps a calendar; 終日 off changes nothing.
        for open in wheels {
            XCTAssertNil(EventDateField.after(.allDay(true), open: open), "終日 on closes \(open)")
        }
        for open in calendars {
            XCTAssertEqual(EventDateField.after(.allDay(true), open: open), open, "終日 on keeps \(open)")
        }
        for open in all {
            XCTAssertEqual(EventDateField.after(.allDay(false), open: open), open, "終日 off keeps \(open)")
        }

        // Disabled fields (view only, saving) and a refused 「保存」 close any.
        for open in all {
            XCTAssertNil(EventDateField.after(.fieldsDisabled(true), open: open), "disabled closes \(open)")
            XCTAssertEqual(EventDateField.after(.fieldsDisabled(false), open: open), open, "enabled keeps \(open)")
            XCTAssertNil(EventDateField.after(.refused, open: open), "a refused save closes \(open)")
        }

        // The repeat's 「日付」 row going away (or disabled) closes its calendar only; the row there keeps everything.
        XCTAssertNil(EventDateField.after(.repeatEndRow(shown: false), open: .repeatEnd))
        for open in all where open != .repeatEnd {
            XCTAssertEqual(EventDateField.after(.repeatEndRow(shown: false), open: open), open, "keeps \(open)")
        }
        for open in all {
            XCTAssertEqual(EventDateField.after(.repeatEndRow(shown: true), open: open), open, "the row there keeps \(open)")
        }

        // Nothing open stays nothing open.
        for change in [EventDateChange.allDay(true), .allDay(false), .fieldsDisabled(true), .fieldsDisabled(false), .refused,
                       .repeatEndRow(shown: false), .repeatEndRow(shown: true)] {
            XCTAssertNil(EventDateField.after(change, open: nil), "\(change)")
        }
    }

    // MARK: - Where the sheet scrolls (§3.2, 0n-31, RD-13)

    func testWhereTheSheetScrolls() {
        // Roomy: the row under the open one (so 「終了」 stays in sight under a 「開始」 calendar on the iPad's card, R22),
        // then the tapped row (R26), both with the least scroll.
        XCTAssertEqual(EventDateField.scrollTarget(open: .startDay, roomy: true), EventDateScroll(ids: [.endRow, .startRow], anchor: nil))
        XCTAssertEqual(EventDateField.scrollTarget(open: .startTime, roomy: true), EventDateScroll(ids: [.endRow, .startRow], anchor: nil))
        XCTAssertEqual(EventDateField.scrollTarget(open: .endDay, roomy: true), EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil))
        XCTAssertEqual(EventDateField.scrollTarget(open: .endTime, roomy: true), EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil))
        XCTAssertEqual(EventDateField.scrollTarget(open: .repeatEnd, roomy: true),
                       EventDateScroll(ids: [.picker(.repeatEnd)], anchor: nil), "the repeat's calendar itself")

        // Narrow: the open editor itself; a calendar from its top (taller than an iPhone on its side, R27), a wheel with
        // the least scroll.
        for open in calendars {
            XCTAssertEqual(EventDateField.scrollTarget(open: open, roomy: false), EventDateScroll(ids: [.picker(open)], anchor: .top),
                           "\(open)")
        }
        for open in wheels {
            XCTAssertEqual(EventDateField.scrollTarget(open: open, roomy: false), EventDateScroll(ids: [.picker(open)], anchor: nil),
                           "\(open)")
        }
    }

    // MARK: - The strikethrough (§3.6, RD-2)

    func testOnlyTheEndIsStruck() {
        XCTAssertTrue(EventDatePill.isStruck(.endDay, endIsBeforeStart: true))
        XCTAssertTrue(EventDatePill.isStruck(.endTime, endIsBeforeStart: true))
        for field in [EventDateField.startDay, .startTime, .repeatEnd] {
            XCTAssertFalse(EventDatePill.isStruck(field, endIsBeforeStart: true), "\(field) is never struck")
        }
        for field in all {
            XCTAssertFalse(EventDatePill.isStruck(field, endIsBeforeStart: false), "\(field) without a struck end")
        }

        // From the form: an end picked before the start strikes both buttons of 「終了」; moving the start clears it.
        var form = EventEditorForm(draft: EventDraft(title: "", allDay: false, start: at(2026, 12, 20, 14), end: at(2026, 12, 20, 15),
                                                     calendarId: "cal"), calendar: tokyo)
        XCTAssertFalse(EventDatePill.isStruck(.endTime, endIsBeforeStart: form.endIsBeforeStart))
        form.setEndTime(minute: 13 * 60)
        XCTAssertTrue(EventDatePill.isStruck(.endDay, endIsBeforeStart: form.endIsBeforeStart))
        XCTAssertTrue(EventDatePill.isStruck(.endTime, endIsBeforeStart: form.endIsBeforeStart))
        XCTAssertFalse(EventDatePill.isStruck(.startTime, endIsBeforeStart: form.endIsBeforeStart))
        form.setStartTime(minute: 12 * 60)
        XCTAssertFalse(EventDatePill.isStruck(.endTime, endIsBeforeStart: form.endIsBeforeStart))
    }

    // MARK: - What a button reads (§3.11, §5.2 1, RD-5)

    func testTheLabelHoldsTheShownText() {
        XCTAssertEqual(EventDatePill.label("開始", "17:00"), "開始 17:00")
        XCTAssertEqual(EventDatePill.label("終了日", "2026/12/21"), "終了日 2026/12/21")
        XCTAssertEqual(EventDatePill.label("Start", "5:00\u{202F}PM"), "Start 5:00\u{202F}PM")

        // What the frozen EventDragUITests.sheetShows looks for: a label holding "17:00" (or 17時00分) and not 「から」.
        let seventeen = tokyo.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 17))!
        for title in ["開始", "終了"] {
            let label = EventDatePill.label(title, EventDatePill.timeText(seventeen, locale: Locale(identifier: "ja_JP"), calendar: tokyo))
            XCTAssertTrue(label.contains(String(format: "%d:%02d", 17, 0)), label)
            XCTAssertFalse(label.contains("から"), label)
            XCTAssertTrue(label.hasPrefix(title), label)
        }
    }

    // MARK: - What a button shows (§3.4, DP-4, 0n-34, RD-14)

    func testTheButtonTextsAreTheCompactPickers() {
        let nine = at(2026, 12, 20, 9)
        let ja = Locale(identifier: "ja_JP")
        let de = Locale(identifier: "de_DE")
        let en = Locale(identifier: "en_US")
        XCTAssertEqual(EventDatePill.dayText(nine, locale: ja, calendar: tokyo), "2026/12/20")
        XCTAssertEqual(EventDatePill.timeText(nine, locale: ja, calendar: tokyo), "9:00")
        XCTAssertEqual(EventDatePill.dayText(nine, locale: de, calendar: tokyo), "20.12.2026")
        XCTAssertEqual(EventDatePill.timeText(nine, locale: de, calendar: tokyo), "09:00")
        XCTAssertEqual(EventDatePill.dayText(nine, locale: en, calendar: tokyo), "Dec 20, 2026")
        XCTAssertEqual(EventDatePill.timeText(nine, locale: en, calendar: tokyo), "9:00\u{202F}AM", "U+202F before AM")

        // Any minute, as the one-minute wheel picks (0n-35): a train's 7:23, another app's 9:07.
        XCTAssertEqual(EventDatePill.timeText(at(2026, 12, 20, 7, 23), locale: ja, calendar: tokyo), "7:23")
        XCTAssertEqual(EventDatePill.timeText(at(2026, 12, 20, 9, 7), locale: ja, calendar: tokyo), "9:07")
        XCTAssertEqual(EventDatePill.timeText(at(2026, 12, 20, 17), locale: ja, calendar: tokyo), "17:00")

        // The calendar's time zone, not the machine's: the same instant is 2026-12-19 19:00 in New York.
        var newYork = Calendar(identifier: .gregorian)
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        XCTAssertEqual(EventDatePill.dayText(nine, locale: ja, calendar: newYork), "2026/12/19")
        XCTAssertEqual(EventDatePill.timeText(nine, locale: ja, calendar: newYork), "19:00")
    }

    // MARK: - Helpers

    /// The instant of a wall-clock time in Asia/Tokyo.
    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        tokyo.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
