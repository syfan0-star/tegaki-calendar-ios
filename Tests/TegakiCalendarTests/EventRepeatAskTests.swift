import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.6, §5.4 row S 1; 0m-8, 0m-9, 0m-39): the question a save asks and the check before writing.
/// - Every row of the §3.6 table, from the rows' choice to the question: `EventRepeat.normalized` (what the save writes),
///   `EventRepeat.ask` (none, 「この回だけ／以降すべて」, 「以降すべて」 only) and the dialog's kind the sheet shows
///   (`RecurrenceScopeKind(ask:edit:)`: `.save`, `.rule`, `.ruleOff`; with or without 「この回だけ」).
/// - The same choice as the row showed is `.keep` (RQ10); 「カスタム」 kept is `.keep`.
/// - A changed repeat never offers 「この回だけ」 (RQ8), an event that does not repeat is never asked (RQ9).
/// - `writeProblem`'s four shapes (RQ18).
///
/// Why the check before writing matters (P0-4): EventKit has no rule of its own for one occurrence. A new rule saved for
/// `.thisEvent` on an occurrence of a series did not fail in the P0 tries on a local calendar: the whole series was removed
/// and only that occurrence was left. The sheet never offers it (a changed repeat asks 「以降すべて」 only), and
/// `EventKitService.update` refuses it with `.repeatChanged` (also when the event started to repeat elsewhere while the
/// sheet was open, or the row was locked), before anything is applied or saved.
final class EventRepeatAskTests: XCTestCase {
    private let weekly = RepeatChoice(frequency: .weekly, end: .never)
    private let weeklyCount5 = RepeatChoice(frequency: .weekly, end: .count(5))
    private let daily = RepeatChoice(frequency: .daily, end: .never)

    /// What the sheet does for one row of the table: the edit it saves, the question and the dialog's kind.
    private func answer(recurring: Bool, shown: RepeatShown, rows: RepeatEdit) -> (RepeatEdit, RepeatAsk, RecurrenceScopeKind?) {
        let edit = EventRepeat.normalized(rows, shown: shown)
        let ask = EventRepeat.ask(recurring: recurring, edit: edit)
        return (edit, ask, RecurrenceScopeKind(ask: ask, edit: edit))
    }

    // MARK: - The rows of §3.6

    /// 作成 × しない: no question; nothing is written to the rules (a new event gets none).
    func testCreateNeverAsksNothing() {
        let (edit, ask, kind) = answer(recurring: false, shown: .none, rows: .set(.off))
        XCTAssertEqual(edit, .keep, "「しない」 on a new event is the same choice as its RepeatNow(): .keep")
        XCTAssertEqual(ask, .nothing)
        XCTAssertNil(kind, "no dialog: the save goes with span nil")
    }

    /// 作成 × one of the five: no question; the choice is written (the create's save is `.thisEvent`).
    func testCreateWithARepeatAsksNothing() {
        for frequency in RepeatFrequency.allCases {
            let choice = RepeatChoice(frequency: frequency, end: .count(10))
            let (edit, ask, kind) = answer(recurring: false, shown: .none, rows: .set(choice))
            XCTAssertEqual(edit, .set(choice), "\(frequency)")
            XCTAssertEqual(ask, .nothing, "\(frequency): a new event is never asked (RQ9)")
            XCTAssertNil(kind, "\(frequency)")
        }
    }

    /// 編集・繰り返しでない × 替えない: no question (as 1.5.1).
    func testEditOfAnEventThatDoesNotRepeatKeptAsksNothing() {
        let (edit, ask, kind) = answer(recurring: false, shown: .none, rows: .set(.off))
        XCTAssertEqual(edit, .keep)
        XCTAssertEqual(ask, .nothing)
        XCTAssertNil(kind)
        XCTAssertEqual(EventRepeat.ask(recurring: false, edit: .keep), .nothing)
    }

    /// 編集・繰り返しでない × one of the five: no question (plain, `.thisEvent`): the series starts at that event (RQ9).
    func testAddingARepeatToAnEventThatDoesNotRepeatAsksNothing() {
        let (edit, ask, kind) = answer(recurring: false, shown: .none, rows: .set(weekly))
        XCTAssertEqual(edit, .set(weekly))
        XCTAssertEqual(ask, .nothing, "adding a repeat is not asked (RQ9)")
        XCTAssertNil(kind)
    }

    /// 編集・繰り返し × 替えない (and changed back to the same choice): 「この回だけ」「以降すべて」「キャンセル」 (`.save`).
    func testRepeatingEventKeptAsksThisOrFuture() {
        let shown = RepeatShown.simple(weeklyCount5)
        let (edit, ask, kind) = answer(recurring: true, shown: shown, rows: .set(weeklyCount5))
        XCTAssertEqual(edit, .keep, "the same choice as the row showed is .keep (RQ10)")
        XCTAssertEqual(ask, .thisOrFuture)
        XCTAssertEqual(kind, .save)
        XCTAssertTrue(kind?.offersThisEvent ?? false, "「この回だけ」 is offered while the repeat is kept")
    }

    /// 編集・繰り返し × another choice or another end: 「以降すべて」「キャンセル」 only (`.rule`; RQ8).
    func testRepeatingEventChangedAsksFutureOnly() {
        let shown = RepeatShown.simple(weeklyCount5)
        let others: [RepeatChoice] = [
            daily,
            RepeatChoice(frequency: .biweekly, end: .count(5)),
            RepeatChoice(frequency: .weekly, end: .count(6)),
            RepeatChoice(frequency: .weekly, end: .never),
            RepeatChoice(frequency: .weekly, end: .until(DayKey(year: 2027, month: 3, day: 31))),
        ]
        for choice in others {
            let (edit, ask, kind) = answer(recurring: true, shown: shown, rows: .set(choice))
            XCTAssertEqual(edit, .set(choice), "\(choice)")
            XCTAssertEqual(ask, .futureOnly, "\(choice)")
            XCTAssertEqual(kind, .rule, "\(choice)")
            XCTAssertFalse(kind?.offersThisEvent ?? true, "\(choice): no 「この回だけ」 when the repeat changes (RQ8)")
        }
    }

    /// 編集・繰り返し × 「しない」: 「以降すべて」 (red) 「キャンセル」 only (`.ruleOff`).
    func testRepeatingEventTurnedOffAsksFutureOnlyInRed() {
        let (edit, ask, kind) = answer(recurring: true, shown: .simple(daily), rows: .set(.off))
        XCTAssertEqual(edit, .set(.off), "「しない」 on a repeating event takes its repeat away")
        XCTAssertEqual(ask, .futureOnly)
        XCTAssertEqual(kind, .ruleOff)
        XCTAssertFalse(kind?.offersThisEvent ?? true)
    }

    /// 編集・「カスタム」 × 「カスタム」 kept: 「この回だけ」「以降すべて」「キャンセル」, the rules untouched (`.keep`).
    func testCustomKeptIsKeep() {
        // The sheet's rows give .keep while 「カスタム」 is picked; normalized keeps it.
        let (edit, ask, kind) = answer(recurring: true, shown: .custom, rows: .keep)
        XCTAssertEqual(edit, .keep)
        XCTAssertEqual(ask, .thisOrFuture)
        XCTAssertEqual(kind, .save)
        var form = EventEditorForm(draft: draftShowing(.custom))
        XCTAssertEqual(form.repeatPick, .custom, "「カスタム」 is what the row shows")
        XCTAssertEqual(form.repeatEdit, .keep, "「カスタム」 kept is .keep")
        form.repeatPick = .custom
        XCTAssertEqual(form.repeatEdit, .keep, "picking 「カスタム」 again is .keep")
    }

    /// 編集・「カスタム」 × one of the five or 「しない」: `.rule` / `.ruleOff` (お尋ね 2's default: a custom repeat can be
    /// replaced, 0m-9).
    func testCustomReplacedAsksFutureOnly() {
        let (edit, ask, kind) = answer(recurring: true, shown: .custom, rows: .set(weekly))
        XCTAssertEqual(edit, .set(weekly))
        XCTAssertEqual(ask, .futureOnly)
        XCTAssertEqual(kind, .rule)
        let (off, offAsk, offKind) = answer(recurring: true, shown: .custom, rows: .set(.off))
        XCTAssertEqual(off, .set(.off))
        XCTAssertEqual(offAsk, .futureOnly)
        XCTAssertEqual(offKind, .ruleOff)
    }

    /// The same choice as the row showed is `.keep`, whatever its end (RQ10); a non-repeating event's 「しない」 too.
    func testTheSameChoiceIsKeep() {
        let ends: [RepeatEnd] = [.never, .until(DayKey(year: 2027, month: 2, day: 28)), .count(2), .count(999)]
        for frequency in RepeatFrequency.allCases {
            for end in ends {
                let choice = RepeatChoice(frequency: frequency, end: end)
                XCTAssertEqual(EventRepeat.normalized(.set(choice), shown: .simple(choice)), .keep, "\(choice)")
            }
        }
        XCTAssertEqual(EventRepeat.normalized(.set(.off), shown: .none), .keep)
        XCTAssertEqual(EventRepeat.normalized(.keep, shown: .simple(weekly)), .keep)
        XCTAssertEqual(EventRepeat.normalized(.keep, shown: .custom), .keep)
    }

    /// The form's rows give the same answers: opened on a repeat and left as it is, the edit is `.keep` and the question
    /// is 「この回だけ／以降すべて」; another pick is `.rule`.
    func testTheFormsRowsLeadToTheTablesQuestion() {
        var form = EventEditorForm(draft: draftShowing(.simple(weeklyCount5)))
        XCTAssertEqual(form.repeatEdit, .keep)
        XCTAssertEqual(RecurrenceScopeKind(ask: EventRepeat.ask(recurring: true, edit: form.repeatEdit), edit: form.repeatEdit), .save)
        form.repeatPick = .daily
        XCTAssertEqual(RecurrenceScopeKind(ask: EventRepeat.ask(recurring: true, edit: form.repeatEdit), edit: form.repeatEdit), .rule)
        form.repeatPick = .never
        XCTAssertEqual(RecurrenceScopeKind(ask: EventRepeat.ask(recurring: true, edit: form.repeatEdit), edit: form.repeatEdit), .ruleOff)
        form.repeatPick = .weekly
        XCTAssertEqual(form.repeatEdit, .keep, "back to the choice it showed: .keep again")
    }

    /// The dialog's kinds: only `.save` and `.delete` offer 「この回だけ」.
    func testOnlySaveAndDeleteOfferThisEvent() {
        XCTAssertTrue(RecurrenceScopeKind.save.offersThisEvent)
        XCTAssertTrue(RecurrenceScopeKind.delete.offersThisEvent)
        XCTAssertFalse(RecurrenceScopeKind.rule.offersThisEvent)
        XCTAssertFalse(RecurrenceScopeKind.ruleOff.offersThisEvent)
        XCTAssertNil(RecurrenceScopeKind(ask: .nothing, edit: .set(weekly)))
        XCTAssertEqual(RecurrenceScopeKind(ask: .thisOrFuture, edit: .keep), .save)
    }

    // MARK: - writeProblem (§3.5, RQ18)

    /// The four shapes: a repeating event's `.set` for `.thisEvent` and a locked row's `.set` are `.repeatChanged`; `.keep`
    /// always passes; a repeating event's `.set` for `.futureEvents` on an open row passes.
    func testWriteProblemsFourShapes() {
        // 1. Repeats now, a .set for this occurrence alone: refused (P0-4: the whole series would go).
        XCTAssertEqual(EventRepeat.writeProblem(edit: .set(daily), span: .thisEvent, recurringNow: true, lock: .open), .repeatChanged)
        XCTAssertEqual(EventRepeat.writeProblem(edit: .set(.off), span: .thisEvent, recurringNow: true, lock: .open), .repeatChanged)
        // 2. A lock other than .open, a .set: refused, whatever the span.
        for lock in [RepeatLock.readOnly, .invitation, .attendees, .detached] {
            for span in [EventSpan.thisEvent, .futureEvents] {
                XCTAssertEqual(EventRepeat.writeProblem(edit: .set(weekly), span: span, recurringNow: true, lock: lock),
                               .repeatChanged, "\(lock) \(span)")
                XCTAssertEqual(EventRepeat.writeProblem(edit: .set(weekly), span: span, recurringNow: false, lock: lock),
                               .repeatChanged, "\(lock) \(span), not repeating")
            }
        }
        // 3. .keep: always nil.
        for lock in [RepeatLock.open, .readOnly, .invitation, .attendees, .detached] {
            for span in [EventSpan.thisEvent, .futureEvents] {
                for recurringNow in [false, true] {
                    XCTAssertNil(EventRepeat.writeProblem(edit: .keep, span: span, recurringNow: recurringNow, lock: lock),
                                 "\(lock) \(span) \(recurringNow)")
                }
            }
        }
        // 4. Repeats now, a .set for .futureEvents on an open row: written.
        XCTAssertNil(EventRepeat.writeProblem(edit: .set(daily), span: .futureEvents, recurringNow: true, lock: .open))
        XCTAssertNil(EventRepeat.writeProblem(edit: .set(.off), span: .futureEvents, recurringNow: true, lock: .open))
        // And an event that does not repeat: its plain .thisEvent write of a new repeat passes (§3.6 row 4).
        XCTAssertNil(EventRepeat.writeProblem(edit: .set(daily), span: .thisEvent, recurringNow: false, lock: .open))
    }

    // MARK: - Helpers

    /// A timed draft of 2027-01-04 10:00–11:00 whose repeat shows `shown` (open).
    private func draftShowing(_ shown: RepeatShown) -> EventDraft {
        let start = DayKey(year: 2027, month: 1, day: 4).startOfDay().addingTimeInterval(10 * 3600)
        var draft = EventDraft(title: "Repeat", allDay: false, start: start, end: start.addingTimeInterval(3600), calendarId: "cal")
        draft.repeatNow = RepeatNow(shown: shown, lock: .open)
        return draft
    }
}
