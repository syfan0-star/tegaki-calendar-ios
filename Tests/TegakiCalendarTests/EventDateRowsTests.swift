import Layout
import SwiftUI
import XCTest
@testable import TegakiCalendar

/// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.2, §3.4, §3.6, §3.11, §5.4, §5.7): the decisions of the date rows, pure, so a
/// mutation of them fails here (the mutation branch runs no UI test):
/// - one at a time (`EventDateField.next`, RD-3): a tap opens, the same button closes, any other switches in one tap;
/// - the other ways it closes (`EventDateField.after`, RD-11, RD-12): 終日 on closes the wheels only, disabled fields and a
///   refused 「保存」 close it, the repeat's 「日付」 row going away closes `.repeatEnd` only;
/// - where the sheet scrolls (`EventDateField.scrollTarget`, RD-13): roomy, the row under the open one then the tapped
///   row; narrow, the open editor (a calendar from its top); and the least scrolls are sent again once the editor has its
///   height (`EventDateScroll.settles`, `settleDelay`, docs/R1_6_1.md L14) and, while they settle, each time the open
///   editor's or the form's height changes, until another editor opens, the person scrolls or the window ends
///   (`EventDateSettle`, `EventDateFormWatch.personScrolls`, L18), and only to its rows that are out of sight
///   (`EventDateSight.missing`, L21);
/// - the strikethrough (`EventDatePill.isStruck`, RD-2): the two buttons of 「終了」 while the end is not after the start;
/// - what a button reads (`EventDatePill.label`, RD-5): the row's name and the shown text, nothing joining them;
/// - what a button shows (`EventDatePill.dayText` / `timeText`, RD-14): the compact picker's text until 1.6 (DP-4);
/// - the time wheel (`EventTimeWheel`, RD-4): one minute at a time (the owner's decision, 0n-35), on a real `UIDatePicker`,
///   and when it puts the form's value on the wheel (`needsSet`: never for seconds alone);
/// - the calendars' week start (`WeekStartChoice.pickerCalendar`, RD-6): the app's, Monday 2 and Sunday 1;
/// - the two rows (`EventDateRow.pair`): the same templates for the same kind of button, the same names under both, the
///   strikethrough and its words on 「終了」 only, the open one selected, all-day without time buttons.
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

    /// docs/R1_6_1.md L14: a least scroll is sent once more after `settleDelay` (the first send can come before a calendar
    /// has its height, and the row under it then stays below the iPad's card: D1 run 50677518462, `DateRowsUITests` 2); an
    /// anchored one (a narrow calendar from its top) is sent once, so a sheet being scrolled is not pulled back. Read on the
    /// values `testWhereTheSheetScrolls` expects, not through `scrollTarget`, so RD-13 fails only that test.
    func testALeastScrollIsSentAgainOnceTheEditorHasItsHeight() {
        let roomy = [EventDateScroll(ids: [.endRow, .startRow], anchor: nil),
                     EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil),
                     EventDateScroll(ids: [.picker(.repeatEnd)], anchor: nil)]
        for target in roomy {
            XCTAssertTrue(target.settles, "roomy \(target.ids): sent again (the row under a calendar that grew)")
        }
        for open in wheels {
            XCTAssertTrue(EventDateScroll(ids: [.picker(open)], anchor: nil).settles, "narrow \(open): a wheel, sent again")
        }
        for open in calendars {
            XCTAssertFalse(EventDateScroll(ids: [.picker(open)], anchor: .top).settles,
                           "narrow \(open): a calendar from its top, sent once")
        }
        // Not before the open's `.snappy` (0.5 s) is over, and within a second.
        XCTAssertGreaterThanOrEqual(EventDateScroll.settleDelay, 0.5)
        XCTAssertLessThanOrEqual(EventDateScroll.settleDelay, 1.0)
    }

    /// docs/R1_6_1.md L18: an opened editor's least scroll settles (`EventDateSettle`): it starts for a target that settles
    /// (roomy, and a narrow wheel) and not for a narrow calendar from its top (R27); while it lasts, the target is sent again
    /// when the open editor's laid-out height changes (or `settleDelay` passed) for the editor that opened, still the open
    /// one, from the open to the end of `window`, and never for another editor, a closed one, an anchored target, before the
    /// open or after the window (V run 51001338929: the de calendar got its height after the first send and the one
    /// `settleDelay` later, and 「Ende」 stayed below the iPad's card). Read on targets made here, not through
    /// `scrollTarget`, so RD-13 does not fail it.
    func testAnOpenedEditorsLeastScrollSettlesForAWhile() {
        let opened: TimeInterval = 1_000
        let roomy: [(EventDateField, EventDateScroll)] = [
            (.startDay, EventDateScroll(ids: [.endRow, .startRow], anchor: nil)),
            (.startTime, EventDateScroll(ids: [.endRow, .startRow], anchor: nil)),
            (.endDay, EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil)),
            (.endTime, EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil)),
            (.repeatEnd, EventDateScroll(ids: [.picker(.repeatEnd)], anchor: nil)),
        ]
        for (field, target) in roomy {
            guard let settle = EventDateSettle.start(field, target: target, at: opened) else {
                XCTFail("\(field): a least scroll settles")
                continue
            }
            XCTAssertEqual(settle, EventDateSettle(field: field, since: opened), "\(field)")
            // The open editor's height changed (or the settling send's time came): sent again until the window ends.
            for later in [0, 0.05, EventDateScroll.settleDelay, 1.0, EventDateSettle.window] {
                XCTAssertTrue(settle.sendsAgain(field, open: field, target: target, at: opened + later), "\(field) +\(later) s")
            }
            XCTAssertFalse(settle.sendsAgain(field, open: field, target: target, at: opened + EventDateSettle.window + 0.01),
                           "\(field): not after the window (a person may be scrolling)")
            XCTAssertFalse(settle.sendsAgain(field, open: field, target: target, at: opened - 0.01), "\(field): not before the open")
            XCTAssertFalse(settle.sendsAgain(field, open: nil, target: target, at: opened + 0.1), "\(field): closed meanwhile")
            for other in all where other != field {
                XCTAssertFalse(settle.sendsAgain(field, open: other, target: target, at: opened + 0.1), "\(field): \(other) open now")
                XCTAssertFalse(settle.sendsAgain(other, open: other, target: target, at: opened + 0.1), "\(field): \(other)'s height")
            }
            let anchored = EventDateScroll(ids: [.picker(field)], anchor: .top)
            XCTAssertFalse(settle.sendsAgain(field, open: field, target: anchored, at: opened + 0.1),
                           "\(field): an anchored target (gone narrow meanwhile) is not sent again")
        }
        for open in wheels {
            XCTAssertEqual(EventDateSettle.start(open, target: EventDateScroll(ids: [.picker(open)], anchor: nil), at: opened),
                           EventDateSettle(field: open, since: opened), "narrow \(open): a wheel settles")
        }
        for open in calendars {
            XCTAssertNil(EventDateSettle.start(open, target: EventDateScroll(ids: [.picker(open)], anchor: .top), at: opened),
                         "narrow \(open): a calendar from its top is sent once")
        }
        // A person's scroll ends the settling: touched, dragged or let go; the idle sheet and a scroll the app animates
        // do not (L18; iOS 18 and later, iOS 17 has no scroll phase).
        if #available(iOS 18.0, *) {
            for phase in [ScrollPhase.tracking, .interacting, .decelerating] {
                XCTAssertTrue(EventDateFormWatch.personScrolls(phase), "\(phase)")
            }
            for phase in [ScrollPhase.idle, .animating] {
                XCTAssertFalse(EventDateFormWatch.personScrolls(phase), "\(phase)")
            }
        }
        // Each settling send goes once more after the Form's next layout pass: a few frames, well before the next timer.
        XCTAssertGreaterThanOrEqual(EventDateScroll.layoutDelay, 0.1)
        XCTAssertLessThan(EventDateScroll.layoutDelay, EventDateScroll.settleDelay)
        // Past the settling send, room for a busy device's late height, and short of a person's scroll.
        XCTAssertGreaterThan(EventDateSettle.window, EventDateScroll.settleDelay)
        XCTAssertGreaterThanOrEqual(EventDateSettle.window, 1.5)
        XCTAssertLessThanOrEqual(EventDateSettle.window, 3.0)
    }

    /// docs/R1_6_1.md L18: a busy device lays the open editor out late (its calendar grows tens of milliseconds after that
    /// first layout), so the window counts from the editor's first reported height when that is later than the open
    /// (`EventDateSettle.heightReported`): only the first report of the editor that opened, not before the open, sets it;
    /// later reports do not move it, so the window still ends.
    func testALateFirstLayoutStartsTheWindowLate() {
        let opened: TimeInterval = 1_000
        let target = EventDateScroll(ids: [.endRow, .startRow], anchor: nil)
        let started = EventDateSettle(field: .startDay, since: opened)
        XCTAssertEqual(EventDateSettle.start(.startDay, target: target, at: opened), started)
        XCTAssertNil(started.laidOut)

        // Laid out 5 s after the open (a starved main thread): sent again until 2 s after that, not after.
        let late = started.heightReported(.startDay, at: opened + 5)
        XCTAssertEqual(late.laidOut, opened + 5)
        for at in [opened + 0.5, opened + 5, opened + 5 + 0.05, opened + 5 + EventDateSettle.window] {
            XCTAssertTrue(late.sendsAgain(.startDay, open: .startDay, target: target, at: at), "+\(at - opened) s")
        }
        XCTAssertFalse(late.sendsAgain(.startDay, open: .startDay, target: target, at: opened + 5 + EventDateSettle.window + 0.01))
        XCTAssertFalse(started.sendsAgain(.startDay, open: .startDay, target: target, at: opened + 5),
                       "without the first layout the window counts from the open")
        XCTAssertFalse(late.sendsAgain(.startDay, open: .endDay, target: target, at: opened + 5.1), "another editor open now")
        XCTAssertFalse(late.sendsAgain(.startDay, open: .startDay, target: EventDateScroll(ids: [.picker(.startDay)], anchor: .top),
                                       at: opened + 5.1), "an anchored target")

        // Its later heights do not move the start; another editor's height, and one before the open, set nothing.
        XCTAssertEqual(late.heightReported(.startDay, at: opened + 6), late)
        XCTAssertEqual(started.heightReported(.endDay, at: opened + 5), started)
        XCTAssertEqual(started.heightReported(.startDay, at: opened - 0.01), started)

        // Laid out at once (the usual case): the window is the open's.
        let soon = started.heightReported(.startDay, at: opened + 0.3)
        XCTAssertTrue(soon.sendsAgain(.startDay, open: .startDay, target: target, at: opened + 0.3 + EventDateSettle.window))
        XCTAssertFalse(soon.sendsAgain(.startDay, open: .startDay, target: target, at: opened + 0.3 + EventDateSettle.window + 0.01))
    }

    /// docs/R1_6_1.md L21: a settling scroll is sent only to its rows that are out of sight or not known
    /// (`EventDateSight.missing`). None is while all are in sight: the iPhone's end day calendar with the rows around it
    /// (the logged frames; the paper jumped for a send that had nothing to do). The iPad's 「Ende」 below the card after the
    /// calendar's late growth (L18's numbers: 1021.5 to 1054 in a card that ends at 1018) is, without the tapped row, whose
    /// send would replace it; and not any more once it was brought up. The send that follows the form's report waits until
    /// the list's own layout pass is over (`EventDateScroll.reportDelay`), not as long as the one after it (`layoutDelay`).
    func testASettlingScrollIsSentOnlyToRowsOutOfSight() {
        let endDay: [EventDateRowID] = [.allDayRow, .endRow]
        let phone = EventDateSight(visible: CGRect(x: 0, y: 132, width: 402, height: 708),
                                   rows: [.startRow: CGRect(x: 36, y: 276.3, width: 330, height: 32.4),
                                          .endRow: CGRect(x: 36, y: 338.7, width: 330, height: 32.3),
                                          .picker(.endDay): CGRect(x: 36, y: 401, width: 330, height: 331),
                                          .allDayRow: CGRect(x: 36, y: 762.8, width: 330, height: 20.4)])
        XCTAssertEqual(phone.missing(endDay, open: .endDay), [])
        XCTAssertEqual(phone.missing([.picker(.endDay)], open: .endDay), [])

        // Above the visible area, cut by its upper edge, below it, cut by its lower edge, too near to it: that row alone.
        for (id, top) in [(EventDateRowID.endRow, 90.0), (.endRow, 120), (.allDayRow, 850), (.allDayRow, 825), (.allDayRow, 814)] {
            var moved = phone
            moved.rows[id]?.origin.y = top
            XCTAssertEqual(moved.missing(endDay, open: .endDay), [id], "\(id) at \(top)")
        }
        var other = phone
        other.rows[.allDayRow] = nil
        XCTAssertEqual(other.missing(endDay, open: .endDay), [.allDayRow], "a row that reported nothing")
        other.rows[.endRow] = nil
        XCTAssertEqual(other.missing(endDay, open: .endDay), endDay, "both, the tapped row last")
        XCTAssertEqual(phone.missing([.picker(.repeatEnd)], open: .repeatEnd), [.picker(.repeatEnd)], "an editor that reported nothing")
        other = phone
        other.visible = nil
        XCTAssertEqual(other.missing(endDay, open: .endDay), endDay, "the form reported nothing: all, as at the open")
        XCTAssertEqual(EventDateSight().missing(endDay, open: .endDay), endDay)

        // The least scroll leaves a row's cell at the edge, its content more than the margin inside it: that is in sight.
        let startDay: [EventDateRowID] = [.endRow, .startRow]
        var pad = EventDateSight(visible: CGRect(x: 222, y: 422, width: 580, height: 596),
                                 rows: [.startRow: CGRect(x: 258, y: 553.5, width: 508, height: 32.5),
                                        .picker(.startDay): CGRect(x: 258, y: 616, width: 508, height: 375.5),
                                        .endRow: CGRect(x: 258, y: 1021.5, width: 508, height: 32.5)])
        XCTAssertEqual(pad.missing(startDay, open: .startDay), [.endRow], "the row under a calendar that grew late (L18)")
        pad.rows[.startRow]?.origin.y -= 51
        pad.rows[.picker(.startDay)]?.origin.y -= 51
        pad.rows[.endRow]?.origin.y -= 51
        XCTAssertEqual(pad.missing(startDay, open: .startDay), [], "brought up")
        XCTAssertGreaterThan(EventDateSight.margin, 0)
        XCTAssertLessThan(EventDateSight.margin, 10, "less than a cell has around its content")

        // A window too low for the two rows and the calendar between them: the tapped row alone counts, whether the row
        // under the calendar has a cell or not, so the two do not push each other out at every send.
        var low = pad
        low.visible = CGRect(x: 222, y: 422, width: 580, height: 440)
        XCTAssertEqual(low.missing(startDay, open: .startDay), [], "the tapped row is in sight")
        low.rows[.endRow] = nil
        XCTAssertEqual(low.missing(startDay, open: .startDay), [])
        low.rows[.endRow] = pad.rows[.endRow]
        low.rows[.startRow]?.origin.y = 400
        XCTAssertEqual(low.missing(startDay, open: .startDay), [.startRow])

        // The report came up to 13.8 ms before the list's layout pass; the send comes after it, and before `layoutDelay`.
        XCTAssertGreaterThanOrEqual(EventDateScroll.reportDelay, 0.03)
        XCTAssertLessThan(EventDateScroll.reportDelay, EventDateScroll.layoutDelay)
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

    // MARK: - The time wheel (§3.4, 0n-35, RD-4)

    /// The owner's decision (2026-12-20 13:40, 0n-35): the wheel's minutes turn one at a time (00…59), so a train's 7:23 is
    /// picked as it is; Apple's Calendar's 5 is not copied. Read on the constant and on a real `UIDatePicker` that
    /// `configure` set (from 5, so a `configure` that left UIKit's default of 1 alone would fail too).
    func testTimeWheelTurnsByOneMinute() {
        XCTAssertEqual(EventTimeWheel.minuteInterval, 1)
        let picker = UIDatePicker()
        picker.minuteInterval = 5
        picker.datePickerMode = .dateAndTime
        EventTimeWheel.configure(picker)
        XCTAssertEqual(picker.minuteInterval, 1, "one minute at a time (0n-35)")
        XCTAssertEqual(picker.preferredDatePickerStyle, .wheels)
        XCTAssertEqual(picker.datePickerMode, .time)
    }

    /// The wheel is given the form's value only when nothing was put yet or it is a minute or more away from the last value
    /// put or read: seconds alone never put a value, and the wheel is never compared with itself (§3.4, R4).
    func testTheWheelIsSetOnlyAMinuteAway() {
        let seven = at(2026, 12, 20, 9, 7)
        XCTAssertTrue(EventTimeWheel.needsSet(lastSet: nil, model: seven), "nothing put yet")
        XCTAssertFalse(EventTimeWheel.needsSet(lastSet: seven, model: seven), "the same value")
        XCTAssertFalse(EventTimeWheel.needsSet(lastSet: seven, model: seven.addingTimeInterval(59)), "9:07:00 and 9:07:59")
        XCTAssertFalse(EventTimeWheel.needsSet(lastSet: seven.addingTimeInterval(59), model: seven), "the other way round")
        XCTAssertTrue(EventTimeWheel.needsSet(lastSet: seven, model: seven.addingTimeInterval(60)), "60 s")
        XCTAssertTrue(EventTimeWheel.needsSet(lastSet: seven, model: at(2026, 12, 20, 9, 8)), "9:07 and 9:08")
        XCTAssertTrue(EventTimeWheel.needsSet(lastSet: at(2026, 12, 20, 9, 8), model: seven), "9:08 and 9:07")
        XCTAssertTrue(EventTimeWheel.needsSet(lastSet: seven, model: at(2026, 12, 21, 9, 7)), "another day")
    }

    // MARK: - The calendars' week start (§3.5, 0n-9, RD-6)

    /// The calendars start their weeks on the app's week start: `Calendar`'s first weekday counts from Sunday = 1. Only that
    /// changes: the time zone, the identifier and the locale stay the form's (from either first weekday).
    func testThePickerCalendarStartsOnTheAppsWeekStart() {
        for first in [1, 2] {
            var base = tokyo
            base.firstWeekday = first
            let monday = WeekStartChoice.pickerCalendar(base, weekStart: .monday)
            let sunday = WeekStartChoice.pickerCalendar(base, weekStart: .sunday)
            XCTAssertEqual(monday.firstWeekday, 2, "from \(first)")
            XCTAssertEqual(sunday.firstWeekday, 1, "from \(first)")
            for calendar in [monday, sunday] {
                XCTAssertEqual(calendar.timeZone, base.timeZone)
                XCTAssertEqual(calendar.identifier, base.identifier)
                XCTAssertEqual(calendar.locale, base.locale)
            }
        }
        // The days do not move: the same instant is the same day in either.
        let nine = at(2026, 12, 20, 9)
        let monday = WeekStartChoice.pickerCalendar(tokyo, weekStart: .monday)
        XCTAssertEqual(monday.dateComponents([.year, .month, .day], from: nine), tokyo.dateComponents([.year, .month, .day], from: nine))
    }

    // MARK: - The two rows (§2.1, §3.1 3–5, §3.6, §3.7; 0n-6, 0n-7)

    private let titles = EventDateTitles(start: "開始", end: "終了", startDay: "開始日", endDay: "終了日")

    /// The two rows line up: a button's templates are both rows' texts of its kind (so 9:00 and 10:00 are as wide), the
    /// same for both rows, and both rows lay their name over the same two names (so `ViewThatFits` picks one shape).
    func testTheTwoRowsLineUp() {
        let ja = Locale(identifier: "ja_JP")
        let form = timed(at(2026, 12, 20, 9), at(2026, 12, 21, 10))
        let rows = EventDateRow.pair(form: form, titles: titles, open: nil, locale: ja, tap: { _ in })
        let startDay = EventDatePill.dayText(form.start, locale: ja, calendar: tokyo)
        let endDay = EventDatePill.dayText(form.end, locale: ja, calendar: tokyo)
        XCTAssertEqual([startDay, endDay], ["2026/12/20", "2026/12/21"])
        XCTAssertEqual(rows.start.day.text, startDay)
        XCTAssertEqual(rows.end.day.text, endDay)
        XCTAssertEqual(rows.start.day.templates, [startDay, endDay])
        XCTAssertEqual(rows.end.day.templates, rows.start.day.templates, "the day buttons line up")
        let startTime = rows.start.time
        let endTime = rows.end.time
        XCTAssertNotNil(startTime, "timed: a time button")
        XCTAssertNotNil(endTime)
        XCTAssertEqual(startTime?.text, "9:00")
        XCTAssertEqual(endTime?.text, "10:00")
        XCTAssertEqual(startTime?.templates, ["9:00", "10:00"])
        XCTAssertEqual(endTime?.templates, startTime?.templates, "the time buttons line up")
        XCTAssertEqual(rows.start.titleTemplates, ["開始", "終了"])
        XCTAssertEqual(rows.end.titleTemplates, rows.start.titleTemplates, "the same names under both rows")
        XCTAssertEqual(rows.start.title, "開始")
        XCTAssertEqual(rows.end.title, "終了")

        // In another language too (en: "Dec 20, 2026", "9:00 AM").
        let en = EventDateRow.pair(form: form, titles: titles, open: nil, locale: Locale(identifier: "en_US"), tap: { _ in })
        XCTAssertEqual(en.start.day.templates, ["Dec 20, 2026", "Dec 21, 2026"])
        XCTAssertEqual(en.end.time?.templates, ["9:00\u{202F}AM", "10:00\u{202F}AM"])
    }

    /// What each button is: its identifier, its spoken name, whether it is selected, struck and what it reads while struck,
    /// and the field its tap hands on.
    func testTheButtonsOfTheTwoRows() {
        let ja = Locale(identifier: "ja_JP")
        var tapped: [EventDateField] = []
        let form = timed(at(2026, 12, 20, 9), at(2026, 12, 20, 10))
        let rows = EventDateRow.pair(form: form, titles: titles, open: .endTime, locale: ja, tap: { tapped.append($0) })
        let pills: [(EventDateField, EventDatePill?)] = [(.startDay, rows.start.day), (.startTime, rows.start.time),
                                                         (.endDay, rows.end.day), (.endTime, rows.end.time)]
        for (field, pill) in pills {
            guard let pill else { XCTFail("\(field) has a button"); continue }
            XCTAssertEqual(pill.identifier, field.pillIdentifier)
            XCTAssertEqual(pill.isOpen, field == .endTime, "\(field): only the open one is selected")
            XCTAssertFalse(pill.isStruck, "\(field): the end is after the start")
            XCTAssertEqual(pill.spokenTitle, field == .startDay || field == .startTime ? "開始" : "終了")
            pill.action()
        }
        XCTAssertEqual(tapped, [.startDay, .startTime, .endDay, .endTime], "each button hands on its own field")
        XCTAssertEqual(rows.start.day.identifier, "event.date.start.day")
        XCTAssertEqual(rows.end.time?.identifier, "event.date.end.time")
        XCTAssertNil(rows.start.day.struckNote, "開始 is never struck")
        XCTAssertNil(rows.start.time?.struckNote)

        // An end before the start strikes both buttons of 「終了」, which read today's red text (§3.6).
        var struck = form
        struck.setEndTime(minute: 8 * 60)
        let after = EventDateRow.pair(form: struck, titles: titles, open: nil, locale: ja, tap: { _ in })
        XCTAssertTrue(after.end.day.isStruck)
        XCTAssertTrue(after.end.time?.isStruck == true)
        XCTAssertFalse(after.start.day.isStruck)
        XCTAssertFalse(after.start.time?.isStruck == true)
        XCTAssertEqual(after.end.day.struckNote, EventFormError.endBeforeStart.errorDescription)
        XCTAssertEqual(after.end.time?.struckNote, EventFormError.endBeforeStart.errorDescription)
        XCTAssertEqual(after.end.time?.text, "8:00", "the end is shown as picked, not corrected")
    }

    /// All-day: the names stay 「開始」 「終了」 (as Apple's Calendar, 0n-6), the day buttons are read 「開始日」 「終了日」, there is
    /// no time button, and an end day before the start day is struck with the all-day red text.
    func testAllDayRows() {
        let ja = Locale(identifier: "ja_JP")
        var form = EventEditorForm(draft: EventDraft(title: "", allDay: true, start: at(2026, 12, 20, 0), end: at(2026, 12, 23, 0),
                                                     calendarId: "cal"), calendar: tokyo)
        var rows = EventDateRow.pair(form: form, titles: titles, open: .startDay, locale: ja, tap: { _ in })
        XCTAssertEqual(rows.start.title, "開始")
        XCTAssertEqual(rows.end.title, "終了")
        XCTAssertNil(rows.start.time)
        XCTAssertNil(rows.end.time)
        XCTAssertEqual(rows.start.day.spokenTitle, "開始日")
        XCTAssertEqual(rows.end.day.spokenTitle, "終了日")
        XCTAssertEqual(rows.start.day.text, "2026/12/20")
        XCTAssertEqual(rows.end.day.text, "2026/12/22", "the inclusive last day")
        XCTAssertTrue(rows.start.day.isOpen)
        XCTAssertFalse(rows.end.day.isStruck)

        form.setEndDay(DayKey(year: 2026, month: 12, day: 19))
        rows = EventDateRow.pair(form: form, titles: titles, open: nil, locale: ja, tap: { _ in })
        XCTAssertTrue(rows.end.day.isStruck)
        XCTAssertFalse(rows.start.day.isStruck)
        XCTAssertEqual(rows.end.day.struckNote, EventFormError.endDayBeforeStart.errorDescription)
        XCTAssertEqual(rows.end.day.templates, ["2026/12/20", "2026/12/19"])
        XCTAssertEqual(rows.start.day.templates, rows.end.day.templates)
    }

    /// The identifiers the UI tests read (ASCII, never translated).
    func testTheIdentifiers() {
        XCTAssertEqual(all.map(\.pillIdentifier), ["event.date.start.day", "event.date.start.time", "event.date.end.day",
                                                    "event.date.end.time", "event.date.repeat.end"])
        XCTAssertEqual(all.map(\.pickerIdentifier), ["event.date.picker.startDay", "event.date.picker.startTime",
                                                     "event.date.picker.endDay", "event.date.picker.endTime",
                                                     "event.date.picker.repeatEnd"])
    }

    // MARK: - Helpers

    /// A timed form from `start` to `end` on the Tokyo calendar.
    private func timed(_ start: Date, _ end: Date) -> EventEditorForm {
        EventEditorForm(draft: EventDraft(title: "", allDay: false, start: start, end: end, calendarId: "cal"), calendar: tokyo)
    }

    /// The instant of a wall-clock time in Asia/Tokyo.
    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        tokyo.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
