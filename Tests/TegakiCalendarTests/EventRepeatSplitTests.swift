import CoreLocation
import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.14, §5.4 row Y 4, 0m-36, 0m-37, 0m-48–0m-58, 0m-62–0m-64): plan S — a new rule from a
/// later occurrence is written as two events (the earlier part ends the day before, a new event from the occurrence) —
/// and the way `update` chooses it. Pure functions, unsaved events and a fake writer only: the test host has no calendar
/// access (F-9) and nothing is saved; the store's own answers were seen in P0 (§3.13).
/// - `writePath` for every input (RQ21, RQ22) and `isFirst` (R5, P0-25);
/// - `endBefore` in Asia/Tokyo: the day's midnight minus a second for timed and all-day events (not UTC, P0-20; RQ23,
///   RQ33), the second before the occurrence when an earlier occurrence starts on its day (P0-35; RQ44);
/// - `splitProblem` for every input, in its order (RQ39); `splitBlocked` (RQ43); `splitMonthEnd` (P0-36; RQ45);
/// - `splitRules`: every field of the old rules copied with the end from the occurrence (P0-16S, P0-28; RQ24, RQ29, RQ42),
///   the new rule `makeRule`'s with its count (P0-15S; RQ27);
/// - `splitEvent`: the occurrence's fields, a new structured location, the draft's fields and the rule given (P0-23,
///   P0-37; RQ28, RQ34); the occurrence unchanged; the new place's title `placeTitle` (P0-39; RQ50, RQ51);
/// - `runSplit`: the two saves without committing and one commit, and one reset whichever step throws (P0-5S-fail;
///   RQ25, RQ26, RQ40, RQ41);
/// - the log's code of a failed save.
/// 2027-01-04 is a Monday.
@MainActor
final class EventRepeatSplitTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? calendar.timeZone
        return calendar
    }()

    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        DayKey(year: year, month: month, day: day).startOfDay(in: tokyo)
            .addingTimeInterval(TimeInterval(hour * 3600 + minute * 60 + second))
    }

    private func utc(_ text: String) throws -> Date {
        try XCTUnwrap(ISO8601DateFormatter().date(from: text), text)
    }

    // MARK: - writePath (RQ21, RQ22)

    func testWritePathForEveryInput() {
        let set = RepeatEdit.set(RepeatChoice(frequency: .weekly, end: .count(10)))
        let off = RepeatEdit.set(.off)
        for recurring in [false, true] {
            for first in [false, true] {
                XCTAssertEqual(EventRepeat.writePath(edit: .keep, recurringNow: recurring, isFirst: first), .plain,
                               "keep, recurring \(recurring), first \(first)")
                for edit in [set, off] {
                    let expected: RepeatWritePath = !recurring ? .plain : (first ? .native : .split)
                    XCTAssertEqual(EventRepeat.writePath(edit: edit, recurringNow: recurring, isFirst: first), expected,
                                   "\(edit), recurring \(recurring), first \(first)")
                }
            }
        }
    }

    // MARK: - isFirst (R5)

    func testIsFirst() {
        let ten = at(2027, 1, 4, 10)
        XCTAssertTrue(EventRepeat.isFirst(occurrence: ten, masterStart: ten, masterHasRules: true))
        XCTAssertTrue(EventRepeat.isFirst(occurrence: ten.addingTimeInterval(0.2), masterStart: ten.addingTimeInterval(0.9),
                                          masterHasRules: true), "the same whole second")
        XCTAssertFalse(EventRepeat.isFirst(occurrence: ten, masterStart: ten.addingTimeInterval(1), masterHasRules: true))
        XCTAssertFalse(EventRepeat.isFirst(occurrence: ten.addingTimeInterval(7 * 86_400), masterStart: ten, masterHasRules: true),
                       "a later occurrence")
        XCTAssertFalse(EventRepeat.isFirst(occurrence: ten, masterStart: ten, masterHasRules: false),
                       "an occurrence changed on its own: its item has no rules (P0-25)")
        XCTAssertFalse(EventRepeat.isFirst(occurrence: nil, masterStart: ten, masterHasRules: true))
        XCTAssertFalse(EventRepeat.isFirst(occurrence: ten, masterStart: nil, masterHasRules: true))
        XCTAssertFalse(EventRepeat.isFirst(occurrence: nil, masterStart: nil, masterHasRules: true))
    }

    // MARK: - endBefore (RQ23, RQ33, RQ44)

    /// Timed and all-day: the occurrence's day 0:00 in Tokyo minus a second (1/6 23:59:59 JST = 14:59:59Z, not 23:59:59Z:
    /// an end made in UTC kept the occurrence in the earlier part, P0-20).
    func testEndBeforeIsTheSecondBeforeTheDay() throws {
        let timed = EventRepeat.endBefore(occurrence: at(2027, 1, 7, 10), previous: nil, allDay: false, calendar: tokyo)
        XCTAssertEqual(timed, at(2027, 1, 6, 23, 59, 59))
        let allDay = EventRepeat.endBefore(occurrence: at(2027, 1, 7), previous: nil, allDay: true, calendar: tokyo)
        XCTAssertEqual(allDay, at(2027, 1, 6, 23, 59, 59))
        XCTAssertEqual(allDay, try utc("2027-01-06T14:59:59Z"))
        XCTAssertNotEqual(allDay, try utc("2027-01-06T23:59:59Z"), "not UTC (P0-20)")
        XCTAssertNotEqual(timed, at(2027, 1, 7), "not the day's 0:00")
    }

    /// The exception (0m-57, P0-35): a daily 10:30 in America/New_York seen from Tokyo; on 2027-03-14 summer time starts,
    /// and the occurrences of 3/13 and 3/14 (New York) are both on 3/14 in Tokyo (0:30 and 23:30). The end is the second
    /// before the occurrence when the earlier one is given; without it the day's 0:00 minus a second; all-day ignores it.
    func testEndBeforeKeepsAnEarlierOccurrenceOfTheSameDay() {
        let occurrence = at(2027, 3, 14, 23, 30)
        let previous = at(2027, 3, 14, 0, 30)
        XCTAssertEqual(EventRepeat.endBefore(occurrence: occurrence, previous: previous, allDay: false, calendar: tokyo),
                       at(2027, 3, 14, 23, 29, 59))
        XCTAssertEqual(EventRepeat.endBefore(occurrence: occurrence, previous: nil, allDay: false, calendar: tokyo),
                       at(2027, 3, 13, 23, 59, 59))
        XCTAssertEqual(EventRepeat.endBefore(occurrence: at(2027, 1, 7), previous: at(2027, 1, 7), allDay: true, calendar: tokyo),
                       at(2027, 1, 6, 23, 59, 59), "all-day does not look at it")
        XCTAssertEqual(EventRepeat.endBefore(occurrence: at(2027, 1, 7), previous: at(2027, 1, 6, 12), allDay: true, calendar: tokyo),
                       at(2027, 1, 6, 23, 59, 59))
    }

    // MARK: - splitProblem (RQ39)

    /// Every input: gone, stale (no rules), blocked, monthEnd, then stale (no earlier occurrence left), in this order.
    func testSplitProblemForEveryInput() {
        let start = at(2027, 1, 4, 10)
        for found in [false, true] {
            for rules in [false, true] {
                for blocked in [false, true] {
                    for monthEnd in [false, true] {
                        for endBeforeStart in [false, true] {
                            let end = endBeforeStart ? start.addingTimeInterval(-1) : at(2027, 1, 20, 23, 59, 59)
                            let expected: SplitStop?
                            if !found {
                                expected = .gone
                            } else if !rules {
                                expected = .stale
                            } else if blocked {
                                expected = .blocked
                            } else if monthEnd {
                                expected = .monthEnd
                            } else if endBeforeStart {
                                expected = .stale
                            } else {
                                expected = nil
                            }
                            XCTAssertEqual(EventRepeat.splitProblem(masterFound: found, masterHasRules: rules, blocked: blocked,
                                                                    monthEnd: monthEnd, end: end, masterStart: start), expected,
                                           "found \(found) rules \(rules) blocked \(blocked) monthEnd \(monthEnd) early \(endBeforeStart)")
                        }
                    }
                }
            }
        }
        XCTAssertNil(EventRepeat.splitProblem(masterFound: true, masterHasRules: true, blocked: false, monthEnd: false, end: start,
                                              masterStart: start), "an end at the item's start keeps it")
        XCTAssertEqual(SplitStop.monthEnd.rawValue, "monthend", "the log's code")
        XCTAssertEqual(SplitStop.gone.rawValue, "gone")
        XCTAssertEqual(SplitStop.stale.rawValue, "stale")
        XCTAssertEqual(SplitStop.blocked.rawValue, "blocked")
    }

    // MARK: - splitBlocked (RQ43)

    func testSplitBlocked() {
        let two = [EKRecurrenceDayOfWeek(.monday), EKRecurrenceDayOfWeek(.thursday)]
        let one = [EKRecurrenceDayOfWeek(.monday)]
        for identifier in ["chinese", "hebrew", "japanese"] {
            XCTAssertTrue(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .yearly, calendarIdentifier: identifier)]), identifier)
        }
        XCTAssertTrue(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 2, firstDayOfTheWeek: 1,
                                                                 daysOfTheWeek: two)]))
        XCTAssertTrue(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 3, firstDayOfTheWeek: 7,
                                                                 daysOfTheWeek: two)]))
        for first in [0, 2] {
            XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 2, firstDayOfTheWeek: first,
                                                                      daysOfTheWeek: two)]), "first day \(first)")
        }
        for first in [0, 1, 2, 3] {
            XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 1, firstDayOfTheWeek: first,
                                                                      daysOfTheWeek: two)]), "interval 1, first day \(first)")
            XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 2, firstDayOfTheWeek: first,
                                                                      daysOfTheWeek: one)]), "one weekday, first day \(first)")
            XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .monthly, interval: 2, firstDayOfTheWeek: first,
                                                                      daysOfTheWeek: two)]), "monthly, first day \(first)")
        }
        XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .monthly, daysOfTheMonth: [28, 29, 30, 31],
                                                                  setPositions: [-1])]), "the month-end shape is splitMonthEnd's")
        XCTAssertFalse(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .weekly, interval: 2)]))
        XCTAssertFalse(EventRepeat.splitBlocked(rules: []))
        XCTAssertTrue(EventRepeat.splitBlocked(rules: [RuleFacts(frequency: .daily),
                                                       RuleFacts(frequency: .yearly, calendarIdentifier: "hebrew")]), "any rule")
    }

    // MARK: - splitMonthEnd (RQ45)

    func testSplitMonthEnd() {
        let monthly = RepeatChoice(frequency: .monthly, end: .count(5))
        let weekly = RepeatChoice(frequency: .weekly, end: .never)
        let yearly = RepeatChoice(frequency: .yearly, end: .never)
        let the31st = [RuleFacts(frequency: .monthly, daysOfTheMonth: [28, 29, 30, 31], setPositions: [-1])]
        XCTAssertTrue(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 4, 30, 10), choice: monthly, calendar: tokyo))
        XCTAssertTrue(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 2, 28, 10),
                                                choice: RepeatChoice(frequency: .monthly, end: .never), calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 4, 30, 10), choice: weekly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 4, 30, 10), choice: .off, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 4, 30, 10), choice: yearly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: the31st, occurrence: at(2027, 5, 31, 10), choice: monthly, calendar: tokyo),
                       "on its own day")

        let the30th = [RuleFacts(frequency: .monthly, daysOfTheMonth: [28, 29, 30], setPositions: [-1])]
        XCTAssertTrue(EventRepeat.splitMonthEnd(rules: the30th, occurrence: at(2027, 2, 28, 10), choice: monthly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: the30th, occurrence: at(2027, 3, 30, 10), choice: monthly, calendar: tokyo))

        let leapDay = [RuleFacts(frequency: .yearly, daysOfTheMonth: [28, 29], monthsOfTheYear: [2], setPositions: [-1])]
        XCTAssertTrue(EventRepeat.splitMonthEnd(rules: leapDay, occurrence: at(2027, 2, 28, 10), choice: yearly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: leapDay, occurrence: at(2028, 2, 29, 10), choice: yearly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: leapDay, occurrence: at(2027, 2, 28, 10), choice: monthly, calendar: tokyo))

        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: [RuleFacts(frequency: .monthly)], occurrence: at(2027, 4, 30, 10),
                                                 choice: monthly, calendar: tokyo), "not the month-end shape")
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: [RuleFacts(frequency: .monthly, daysOfTheMonth: [-1])],
                                                 occurrence: at(2027, 4, 30, 10), choice: monthly, calendar: tokyo))
        XCTAssertFalse(EventRepeat.splitMonthEnd(rules: [], occurrence: at(2027, 4, 30, 10), choice: monthly, calendar: tokyo))
    }

    // MARK: - splitRules (RQ24, RQ27, RQ29, RQ42)

    /// The old rules keep every field and end the day before the occurrence (1/6 23:59:59 JST; not the day before the new
    /// start 1/9, 0m-52); a count end becomes a date (P0-28); the new rule is the choice's with its own count.
    func testSplitRulesCopyTheOldFieldsAndEndThemBeforeTheOccurrence() throws {
        let everyOtherDay = EKRecurrenceRule(recurrenceWith: .daily, interval: 2, end: EKRecurrenceEnd(occurrenceCount: 10))
        let twoDays = EKRecurrenceRule(recurrenceWith: .weekly, interval: 1,
                                       daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday), EKRecurrenceDayOfWeek(.thursday)],
                                       daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil,
                                       setPositions: nil, end: EKRecurrenceEnd(end: at(2027, 3, 1)))
        let choice = RepeatChoice(frequency: .weekly, end: .count(5))
        let parts = EventRepeat.splitRules(old: [everyOtherDay, twoDays], occurrence: at(2027, 1, 7, 10), previous: nil,
                                           allDay: false, choice: choice, newStart: at(2027, 1, 9, 10), calendar: tokyo)
        XCTAssertEqual(parts.old.count, 2, "both rules")
        for rule in parts.old {
            XCTAssertEqual(rule.recurrenceEnd?.endDate, at(2027, 1, 6, 23, 59, 59))
            XCTAssertNotEqual(rule.recurrenceEnd?.endDate, at(2027, 1, 8, 23, 59, 59), "not from the new start")
            XCTAssertEqual(rule.recurrenceEnd?.occurrenceCount, 0, "a date, not a count")
        }
        XCTAssertEqual(parts.old[0].frequency, .daily)
        XCTAssertEqual(parts.old[0].interval, 2, "every other day stays")
        XCTAssertEqual(parts.old[1].frequency, .weekly)
        XCTAssertEqual(parts.old[1].daysOfTheWeek?.map(\.dayOfTheWeek), [.monday, .thursday], "both weekdays stay")
        XCTAssertFalse(parts.old.contains { $0 === everyOtherDay || $0 === twoDays }, "new rules, the item's are not changed")
        XCTAssertEqual(everyOtherDay.recurrenceEnd?.occurrenceCount, 10)

        let new = try XCTUnwrap(parts.new)
        XCTAssertEqual(new.frequency, .weekly)
        XCTAssertEqual(new.interval, 1)
        XCTAssertEqual(new.recurrenceEnd?.occurrenceCount, 5, "the count asked, from the new event")
        XCTAssertNil(new.daysOfTheWeek)
    }

    /// Every detailed field is copied.
    func testSplitRulesCopyEveryField() throws {
        let rules = [
            EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, daysOfTheWeek: [EKRecurrenceDayOfWeek(.tuesday, weekNumber: 2)],
                             daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil,
                             setPositions: [1], end: nil),
            EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, daysOfTheWeek: nil, daysOfTheMonth: [15], monthsOfTheYear: [3, 9],
                             weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: nil),
            EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday)], daysOfTheMonth: nil,
                             monthsOfTheYear: nil, weeksOfTheYear: [10, 20], daysOfTheYear: nil, setPositions: nil, end: nil),
            EKRecurrenceRule(recurrenceWith: .yearly, interval: 1, daysOfTheWeek: nil, daysOfTheMonth: nil, monthsOfTheYear: nil,
                             weeksOfTheYear: nil, daysOfTheYear: [100, -1], setPositions: nil, end: nil),
        ]
        let parts = EventRepeat.splitRules(old: rules, occurrence: at(2027, 6, 8, 10), previous: nil, allDay: false,
                                           choice: RepeatChoice(frequency: .daily, end: .never), newStart: at(2027, 6, 8, 10),
                                           calendar: tokyo)
        XCTAssertEqual(parts.old.count, 4)
        for (old, copy) in zip(rules, parts.old) {
            let a = RuleFacts(old)
            let b = RuleFacts(copy)
            XCTAssertEqual(b.frequency, a.frequency)
            XCTAssertEqual(b.interval, a.interval)
            XCTAssertEqual(b.daysOfTheWeek?.map(\.dayOfTheWeek), a.daysOfTheWeek?.map(\.dayOfTheWeek))
            XCTAssertEqual(b.daysOfTheWeek?.map(\.weekNumber), a.daysOfTheWeek?.map(\.weekNumber))
            XCTAssertEqual(b.daysOfTheMonth, a.daysOfTheMonth)
            XCTAssertEqual(b.monthsOfTheYear, a.monthsOfTheYear)
            XCTAssertEqual(b.weeksOfTheYear, a.weeksOfTheYear)
            XCTAssertEqual(b.daysOfTheYear, a.daysOfTheYear)
            XCTAssertEqual(b.setPositions, a.setPositions)
            XCTAssertEqual(b.endDate, at(2027, 6, 7, 23, 59, 59))
        }
        XCTAssertNil(try XCTUnwrap(parts.new).recurrenceEnd)
    }

    /// 「しない」: the earlier part still ends before the occurrence (its rule is not taken away, P0-5), and there is no new
    /// rule. An all-day occurrence ends the day before in the device's calendar too.
    func testSplitRulesOfOff() {
        let weekly = EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil)
        let parts = EventRepeat.splitRules(old: [weekly], occurrence: at(2027, 1, 7), previous: at(2027, 1, 7), allDay: true,
                                           choice: .off, newStart: at(2027, 1, 7), calendar: tokyo)
        XCTAssertEqual(parts.old.count, 1, "the earlier part keeps a rule")
        XCTAssertEqual(parts.old.first?.recurrenceEnd?.endDate, at(2027, 1, 6, 23, 59, 59))
        XCTAssertEqual(parts.old.first?.frequency, .weekly)
        XCTAssertNil(parts.new)
    }

    /// A timed occurrence with an earlier one on its day: the end is the second before it.
    func testSplitRulesWithAnEarlierOccurrenceOfTheSameDay() {
        let daily = EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil)
        let parts = EventRepeat.splitRules(old: [daily], occurrence: at(2027, 3, 14, 23, 30), previous: at(2027, 3, 14, 0, 30),
                                           allDay: false, choice: RepeatChoice(frequency: .weekly, end: .never),
                                           newStart: at(2027, 3, 14, 23, 30), calendar: tokyo)
        XCTAssertEqual(parts.old.first?.recurrenceEnd?.endDate, at(2027, 3, 14, 23, 29, 59))
    }

    /// The new rule is `makeRule`'s even when the old one is the month-end shape (a moved occurrence with the same frequency
    /// never comes here: `splitMonthEnd` stops it).
    func testTheNewRuleIsAlwaysMakeRules() throws {
        let lastDays = EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, daysOfTheWeek: nil, daysOfTheMonth: [28, 29, 30, 31],
                                        monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: [-1], end: nil)
        let parts = EventRepeat.splitRules(old: [lastDays], occurrence: at(2027, 5, 31, 10), previous: nil, allDay: false,
                                           choice: RepeatChoice(frequency: .monthly, end: .count(5)), newStart: at(2027, 5, 31, 10),
                                           calendar: tokyo)
        let new = try XCTUnwrap(parts.new)
        XCTAssertEqual(new.frequency, .monthly)
        XCTAssertNil(new.daysOfTheMonth)
        XCTAssertNil(new.setPositions)
        XCTAssertEqual(new.recurrenceEnd?.occurrenceCount, 5)
        XCTAssertEqual(parts.old.first?.daysOfTheMonth?.map(\.intValue), [28, 29, 30, 31], "the old one keeps its shape")
        XCTAssertEqual(parts.old.first?.setPositions?.map(\.intValue), [-1])
    }

    // MARK: - splitEvent (RQ28, RQ34)

    /// An unsaved occurrence of a weekly series with every field the new event must keep.
    private func occurrence(store: EKEventStore) -> (EKEvent, EKCalendar, EKStructuredLocation, EKAlarm, EKRecurrenceRule) {
        let calendar = EKCalendar(for: .event, eventStore: store)
        let event = EKEvent(eventStore: store)
        event.calendar = calendar
        event.title = "Weekly"
        event.location = "Office"
        let place = EKStructuredLocation(title: "Office")
        place.geoLocation = CLLocation(latitude: 35.681, longitude: 139.767)
        place.radius = 150
        event.structuredLocation = place
        event.notes = "old notes"
        event.url = URL(string: "https://example.com/weekly")
        event.isAllDay = false
        event.timeZone = TimeZone(identifier: "America/New_York")
        event.startDate = at(2027, 1, 18, 10)
        event.endDate = at(2027, 1, 18, 11)
        let alarm = EKAlarm(relativeOffset: -600)
        event.alarms = [alarm]
        event.availability = .free
        let rule = EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: EKRecurrenceEnd(occurrenceCount: 10))
        event.recurrenceRules = [rule]
        return (event, calendar, place, alarm, rule)
    }

    func testSplitEventCopiesTheOccurrenceAndAppliesTheDraft() throws {
        let store = EKEventStore()
        let (k, calendar, place, alarm, oldRule) = occurrence(store: store)
        let kPlace = try XCTUnwrap(k.structuredLocation)
        let draft = EventDraft(title: "  New title ", allDay: false, start: at(2027, 1, 18, 13), end: at(2027, 1, 18, 14, 30),
                               calendarId: "ignored", location: "Office", notes: "new notes  ")
        let rule = EKRecurrenceRule(recurrenceWith: .weekly, interval: 2, end: EKRecurrenceEnd(occurrenceCount: 5))
        let new = try EventKitService.splitEvent(from: k, draft: draft, rule: rule, store: store)

        XCTAssertFalse(new === k, "a new event")
        XCTAssertTrue(new.calendar === calendar, "the occurrence's calendar")
        XCTAssertEqual(new.title, "New title", "the draft's title, trimmed")
        XCTAssertEqual(new.location, "Office")
        XCTAssertEqual(new.notes, "new notes", "the draft's notes")
        XCTAssertEqual(new.startDate, at(2027, 1, 18, 13), "the draft's times")
        XCTAssertEqual(new.endDate, at(2027, 1, 18, 14, 30))
        XCTAssertFalse(new.isAllDay)
        XCTAssertEqual(new.url, URL(string: "https://example.com/weekly"), "the occurrence's URL (P0-23)")
        XCTAssertEqual(new.alarms?.count, 1, "the occurrence's alarm (P0-23)")
        let newAlarm = try XCTUnwrap(new.alarms?.first)
        XCTAssertFalse(newAlarm === alarm, "a copy")
        XCTAssertEqual(newAlarm.relativeOffset, -600)
        // An unsaved event of a calendar without a source reads `.notSupported` whatever is set (EventKit ignores the
        // setter there), so the copy is compared with the occurrence's value, not with `.free`. That cannot tell a copy
        // from none: EventRepeatWiringTests reads the copy's line in `splitEvent` (the D1 review).
        XCTAssertEqual(new.availability, k.availability, "the occurrence's availability")
        XCTAssertEqual(new.timeZone, TimeZone(identifier: "America/New_York"))
        let newPlace = try XCTUnwrap(new.structuredLocation, "a structured location (P0-37)")
        XCTAssertFalse(newPlace === kPlace, "not the occurrence's object (P0-37)")
        XCTAssertFalse(newPlace === place)
        XCTAssertEqual(newPlace.title, "Office")
        XCTAssertEqual(newPlace.geoLocation?.coordinate.latitude ?? 0, 35.681, accuracy: 1e-9)
        XCTAssertEqual(newPlace.geoLocation?.coordinate.longitude ?? 0, 139.767, accuracy: 1e-9)
        XCTAssertEqual(newPlace.radius, 150)
        XCTAssertEqual(new.recurrenceRules?.count, 1, "the rule given")
        XCTAssertEqual(new.recurrenceRules?.first?.interval, 2)
        XCTAssertEqual(new.recurrenceRules?.first?.recurrenceEnd?.occurrenceCount, 5)
        XCTAssertTrue(new.attendees?.isEmpty ?? true, "no attendees")
        XCTAssertNil(new.organizer)

        // The occurrence is not changed.
        XCTAssertEqual(k.title, "Weekly")
        XCTAssertEqual(k.notes, "old notes")
        XCTAssertEqual(k.url, URL(string: "https://example.com/weekly"))
        XCTAssertEqual(k.startDate, at(2027, 1, 18, 10))
        XCTAssertEqual(k.recurrenceRules?.count, 1)
        XCTAssertTrue(try XCTUnwrap(k.recurrenceRules?.first) === oldRule)
        XCTAssertTrue(try XCTUnwrap(k.structuredLocation) === kPlace, "the occurrence keeps its own place")
        XCTAssertTrue(try XCTUnwrap(k.alarms?.first) === alarm)
    }

    /// No rule given (「しない」): the new event does not repeat. No structured location on the occurrence: none on the new
    /// event.
    func testSplitEventWithoutARuleOrAPlace() throws {
        let store = EKEventStore()
        let calendar = EKCalendar(for: .event, eventStore: store)
        let k = EKEvent(eventStore: store)
        k.calendar = calendar
        k.title = "Daily"
        k.startDate = at(2027, 1, 7, 10)
        k.endDate = at(2027, 1, 7, 11)
        k.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil)]
        let draft = EventDraft(title: "Daily", allDay: false, start: at(2027, 1, 7, 10), end: at(2027, 1, 7, 11), calendarId: "c")
        let new = try EventKitService.splitEvent(from: k, draft: draft, rule: nil, store: store)
        XCTAssertFalse(new.hasRecurrenceRules)
        XCTAssertNil(new.structuredLocation)
        XCTAssertNil(new.location)
        XCTAssertTrue(k.hasRecurrenceRules, "the occurrence keeps its rule")
    }

    /// An occurrence without a calendar: `apply` throws (the error `update` passes on as it came).
    func testSplitEventThrowsWhatApplyThrows() {
        let store = EKEventStore()
        let k = EKEvent(eventStore: store)
        k.title = "No calendar"
        k.startDate = at(2027, 1, 7, 10)
        k.endDate = at(2027, 1, 7, 11)
        let draft = EventDraft(title: "x", allDay: false, start: at(2027, 1, 7, 10), end: at(2027, 1, 7, 11), calendarId: "c")
        XCTAssertThrowsError(try EventKitService.splitEvent(from: k, draft: draft, rule: nil, store: store)) { error in
            XCTAssertEqual(error as? EventWriteError, .calendarNotFound)
        }
        XCTAssertEqual(k.title, "No calendar")
    }

    // MARK: - runSplit (RQ25, RQ26, RQ40, RQ41)

    /// Records the writer's calls; throws at the n-th of them (1, 2: the saves, 3: the commit).
    private final class FakeWriter: RepeatSplitWriting {
        enum Call: Equatable {
            case save(String, EKSpan, Bool)
            case commit
            case reset
        }

        var calls: [Call] = []
        var rulesAtFirstSave: [EKRecurrenceRule]?
        let names: [ObjectIdentifier: String]
        let throwAt: Int?
        let failure = NSError(domain: EKErrorDomain, code: 4)

        init(names: [ObjectIdentifier: String], throwAt: Int?) {
            self.names = names
            self.throwAt = throwAt
        }

        func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws {
            if calls.isEmpty { rulesAtFirstSave = event.recurrenceRules }
            calls.append(.save(names[ObjectIdentifier(event)] ?? "?", span, commit))
            if throwAt == calls.count { throw failure }
        }

        func commit() throws {
            calls.append(.commit)
            if throwAt == calls.count { throw failure }
        }

        func reset() {
            calls.append(.reset)
        }
    }

    private func splitObjects(throwAt: Int?) -> (EKEvent, [EKRecurrenceRule], EKEvent, FakeWriter) {
        let store = EKEventStore()
        let master = EKEvent(eventStore: store)
        master.recurrenceRules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: EKRecurrenceEnd(occurrenceCount: 10))]
        let newEvent = EKEvent(eventStore: store)
        let old = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: EKRecurrenceEnd(end: at(2027, 1, 17, 23, 59, 59)))]
        let writer = FakeWriter(names: [ObjectIdentifier(master): "item", ObjectIdentifier(newEvent): "new"], throwAt: throwAt)
        return (master, old, newEvent, writer)
    }

    /// The item for `.futureEvents` with its old rules, then the new event for `.thisEvent`, neither committed, then one
    /// commit, and no reset.
    func testRunSplitSavesTwiceAndCommitsOnce() throws {
        let (master, old, newEvent, writer) = splitObjects(throwAt: nil)
        try EventKitService.runSplit(master: master, oldRules: old, newEvent: newEvent, writer: writer)
        XCTAssertEqual(writer.calls, [.save("item", .futureEvents, false), .save("new", .thisEvent, false), .commit])
        XCTAssertEqual(writer.calls.filter { $0 == .commit }.count, 1)
        XCTAssertFalse(writer.calls.contains(.reset))
        let atFirstSave = try XCTUnwrap(writer.rulesAtFirstSave)
        XCTAssertEqual(atFirstSave.count, 1)
        XCTAssertTrue(atFirstSave[0] === old[0], "the item has its old rules before it is saved")
        XCTAssertEqual(master.recurrenceRules?.count, 1)
    }

    /// Whichever step throws: one reset, no commit after a save threw, and the step and the error in `SplitFailure`.
    func testRunSplitResetsOnceWhereverItThrows() {
        let expected: [(Int, SplitStep, [FakeWriter.Call])] = [
            (1, .save1, [.save("item", .futureEvents, false), .reset]),
            (2, .save2, [.save("item", .futureEvents, false), .save("new", .thisEvent, false), .reset]),
            (3, .commit, [.save("item", .futureEvents, false), .save("new", .thisEvent, false), .commit, .reset]),
        ]
        for (throwAt, step, calls) in expected {
            let (master, old, newEvent, writer) = splitObjects(throwAt: throwAt)
            XCTAssertThrowsError(try EventKitService.runSplit(master: master, oldRules: old, newEvent: newEvent, writer: writer)) { error in
                let failure = error as? SplitFailure
                XCTAssertNotNil(failure, "\(error)")
                XCTAssertEqual(failure?.step, step)
                XCTAssertEqual((failure?.error as NSError?)?.code, 4)
                XCTAssertEqual((failure?.error as NSError?)?.domain, EKErrorDomain)
            }
            XCTAssertEqual(writer.calls, calls, "throw at \(throwAt)")
            XCTAssertEqual(writer.calls.filter { $0 == .reset }.count, 1, "throw at \(throwAt)")
        }
        XCTAssertEqual(SplitStep.save1.rawValue, "save1", "the log's at=")
        XCTAssertEqual(SplitStep.save2.rawValue, "save2")
        XCTAssertEqual(SplitStep.commit.rawValue, "commit")
    }

    // MARK: - The log's code

    func testTheCodeOfAFailedSave() {
        XCTAssertEqual(EventKitService.repeatFailureCode(NSError(domain: EKErrorDomain, code: 4)), "4")
        XCTAssertEqual(EventKitService.repeatFailureCode(NSError(domain: EKErrorDomain, code: 17)), "17")
        XCTAssertEqual(EventKitService.repeatFailureCode(NSError(domain: "EKCADErrorDomain", code: 1010)), "other")
        XCTAssertEqual(EventKitService.repeatFailureCode(EventWriteError.calendarNotFound), "other")
    }

    // MARK: - The new place's title (P0-39; RQ50, RQ51)

    /// The new place's title is the occurrence's place text as the sheet shows it and `apply` writes it (trimmed), not the
    /// place's own title: a place picked on the map of the Calendar app reads its title and its address on two lines as the
    /// text (P0-39 P3, D1c C1). With no text (nil, empty or white space only), the place's title; with neither, "".
    func testPlaceTitleIsThePlaceTextAsTheSheetShowsIt() {
        XCTAssertEqual(EventKitService.placeTitle(text: "東京駅\n東京都千代田区, 丸の内", title: "東京駅"),
                       "東京駅\n東京都千代田区, 丸の内", "the text the event reads, not the place's title (RQ50)")
        XCTAssertEqual(EventKitService.placeTitle(text: "  Office \n", title: "Office"), "Office", "trimmed as apply writes it (RQ51)")
        XCTAssertEqual(EventKitService.placeTitle(text: "  Elsewhere \n", title: nil), "Elsewhere", "trimmed without a title (RQ51)")
        XCTAssertEqual(EventKitService.placeTitle(text: "Office", title: "Office"), "Office", "a place whose title is its text")
        XCTAssertEqual(EventKitService.placeTitle(text: nil, title: "Office"), "Office", "no text: the place's title")
        XCTAssertEqual(EventKitService.placeTitle(text: "", title: "Office"), "Office")
        XCTAssertEqual(EventKitService.placeTitle(text: " \n", title: "Office"), "Office")
        XCTAssertEqual(EventKitService.placeTitle(text: nil, title: nil), "")
    }

    /// A changed place text leaves no old position on the new event: the place is put in before `apply` (0m-53), and
    /// `apply`'s other text makes it a place of text only (P0-37 (d), P0-39 P5). The occurrence keeps its place.
    func testSplitEventWithAChangedPlaceTextKeepsNoOldPosition() throws {
        let store = EKEventStore()
        let (k, _, _, _, _) = occurrence(store: store)
        let draft = EventDraft(title: "Weekly", allDay: false, start: at(2027, 1, 18, 10), end: at(2027, 1, 18, 11),
                               calendarId: "ignored", location: "Elsewhere")
        let new = try EventKitService.splitEvent(from: k, draft: draft, rule: nil, store: store)
        XCTAssertEqual(new.location, "Elsewhere")
        XCTAssertEqual(new.structuredLocation?.title, "Elsewhere")
        XCTAssertNil(new.structuredLocation?.geoLocation, "no old position")
        XCTAssertEqual(k.location, "Office", "the occurrence keeps its place")
        XCTAssertNotNil(k.structuredLocation?.geoLocation)
    }
}
