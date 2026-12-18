import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.5, §5.4 row Y 3, 0m-4, 0m-6): writing the repeat into an event before a save, on unsaved
/// events (no calendar access is needed and nothing is saved, as in EventKitServiceMoveTests).
/// - `applyRepeat(.keep)` touches no rule, a custom one included (RQ6);
/// - a choice replaces every rule with its own one (RQ7: not added to them), 「しない」 takes them away;
/// - `apply` alone never touches the rules, whatever the draft's repeat says (0m-6);
/// - the draft's two new fields have defaults, so every draft made as before is unchanged (F-2);
/// - `repeatNow(of:)` reads what the row shows from the event's rules.
@MainActor
final class EventRepeatApplyTests: XCTestCase {
    private func at(_ day: Int, _ hour: Int) -> Date {
        DayKey(year: 2027, month: 1, day: day).startOfDay().addingTimeInterval(TimeInterval(hour * 3600))
    }

    /// An unsaved timed event on 2027-01-04 (a Monday), 10:00–11:00, in a calendar of its own.
    private func event(store: EKEventStore) -> (EKEvent, EKCalendar) {
        let calendar = EKCalendar(for: .event, eventStore: store)
        let event = EKEvent(eventStore: store)
        event.calendar = calendar
        event.title = "Repeat"
        event.startDate = at(4, 10)
        event.endDate = at(4, 11)
        return (event, calendar)
    }

    /// 毎週 on Monday and Thursday every two weeks: a repeat the sheet cannot express.
    private func customRule() -> EKRecurrenceRule {
        EKRecurrenceRule(recurrenceWith: .weekly, interval: 2,
                         daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday), EKRecurrenceDayOfWeek(.thursday)],
                         daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil,
                         setPositions: nil, end: EKRecurrenceEnd(occurrenceCount: 8))
    }

    // MARK: - .keep (RQ6)

    func testKeepTouchesNoRule() throws {
        let store = EKEventStore()
        let (event, _) = event(store: store)
        let custom = customRule()
        event.recurrenceRules = [custom]
        EventKitService.applyRepeat(.keep, to: event)
        XCTAssertEqual(event.recurrenceRules?.count, 1)
        XCTAssertTrue(try XCTUnwrap(event.recurrenceRules?.first) === custom, "the same rule, untouched")
        XCTAssertEqual(event.recurrenceRules?.first?.daysOfTheWeek?.count, 2)

        let two = [EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil), customRule()]
        event.recurrenceRules = two
        EventKitService.applyRepeat(.keep, to: event)
        XCTAssertEqual(event.recurrenceRules?.count, 2, "two rules stay two")

        let (plain, _) = self.event(store: store)
        EventKitService.applyRepeat(.keep, to: plain)
        XCTAssertFalse(plain.hasRecurrenceRules, "an event without a repeat gets none")
    }

    // MARK: - .set (RQ7)

    func testAChoiceReplacesEveryRule() throws {
        let store = EKEventStore()
        let (event, _) = event(store: store)
        event.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil), customRule()]
        EventKitService.applyRepeat(.set(RepeatChoice(frequency: .weekly, end: .count(3))), to: event)
        XCTAssertEqual(event.recurrenceRules?.count, 1, "replaced, not added")
        let rule = try XCTUnwrap(event.recurrenceRules?.first)
        XCTAssertEqual(rule.frequency, .weekly)
        XCTAssertEqual(rule.interval, 1)
        XCTAssertEqual(rule.recurrenceEnd?.occurrenceCount, 3)
        XCTAssertNil(rule.daysOfTheWeek, "the custom fields are gone")

        let (single, _) = self.event(store: store)
        single.recurrenceRules = [customRule()]
        EventKitService.applyRepeat(.set(RepeatChoice(frequency: .biweekly, end: .never)), to: single)
        XCTAssertEqual(single.recurrenceRules?.count, 1)
        XCTAssertEqual(single.recurrenceRules?.first?.interval, 2)
        XCTAssertNil(single.recurrenceRules?.first?.recurrenceEnd)

        let (plain, _) = self.event(store: store)
        EventKitService.applyRepeat(.set(RepeatChoice(frequency: .monthly, end: .never)), to: plain)
        XCTAssertEqual(plain.recurrenceRules?.count, 1, "a rule for an event without one")
        XCTAssertEqual(plain.recurrenceRules?.first?.frequency, .monthly)
    }

    func testOffTakesTheRulesAway() {
        let store = EKEventStore()
        let (event, _) = event(store: store)
        event.recurrenceRules = [customRule()]
        EventKitService.applyRepeat(.set(.off), to: event)
        XCTAssertFalse(event.hasRecurrenceRules)
        XCTAssertTrue(event.recurrenceRules?.isEmpty ?? true)
    }

    // MARK: - apply (0m-6)

    /// `apply` writes the draft's fields only: the rules stay as they are whatever `repeatEdit` says (`applyRepeat` is the
    /// only writer of the rules).
    func testApplyAloneNeverTouchesTheRules() throws {
        let store = EKEventStore()
        let (event, calendar) = event(store: store)
        let custom = customRule()
        event.recurrenceRules = [custom]
        for edit in [RepeatEdit.keep, .set(.off), .set(RepeatChoice(frequency: .daily, end: .count(5)))] {
            var draft = EventDraft(title: "New title", allDay: false, start: at(4, 13), end: at(4, 14), calendarId: "c")
            draft.repeatEdit = edit
            try EventKitService.apply(draft, to: event, calendar: calendar)
            XCTAssertEqual(event.title, "New title")
            XCTAssertEqual(event.startDate, at(4, 13))
            XCTAssertEqual(event.recurrenceRules?.count, 1, "\(edit)")
            XCTAssertTrue(try XCTUnwrap(event.recurrenceRules?.first) === custom, "\(edit)")
        }
    }

    // MARK: - The draft (F-2)

    func testTheDraftsNewFieldsHaveDefaults() {
        let range = EventDraft(range: EventRange(start: at(4, 10), end: at(4, 11), allDay: false), calendarId: "c")
        XCTAssertEqual(range.repeatNow, RepeatNow())
        XCTAssertEqual(range.repeatEdit, .keep)
        let plain = EventDraft(allDay: false, start: at(4, 10), end: at(4, 11), calendarId: "c")
        XCTAssertEqual(range, plain, "two drafts made as before are equal")
        var edited = plain
        edited.repeatEdit = .set(RepeatChoice(frequency: .weekly, end: .never))
        XCTAssertNotEqual(edited, plain, "the repeat is part of the draft")
        var opened = plain
        opened.repeatNow = RepeatNow(shown: .custom, lock: .open)
        XCTAssertNotEqual(opened, plain)
    }

    // MARK: - repeatNow(of:)

    /// What the row shows for an unsaved event (the lock depends on the calendar's own answers and is seen on a device).
    func testRepeatNowReadsTheRules() {
        let store = EKEventStore()
        let (event, _) = event(store: store)
        XCTAssertEqual(EventKitService.repeatNow(of: event).shown, .none)
        event.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: EKRecurrenceEnd(occurrenceCount: 3))]
        XCTAssertEqual(EventKitService.repeatNow(of: event).shown, .simple(RepeatChoice(frequency: .weekly, end: .count(3))))
        event.recurrenceRules = [customRule()]
        XCTAssertEqual(EventKitService.repeatNow(of: event).shown, .custom)
    }
}
