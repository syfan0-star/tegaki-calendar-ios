import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.3, §3.9, §5.4 row Y 2): what the row shows for the rules of an event
/// (`EventRepeat.classify`), read from plain values (`RuleFacts`, whose `calendarIdentifier` and `firstDayOfTheWeek` no
/// initialiser of `EKRecurrenceRule` takes) and from live rules.
/// - Two rules, the interval 3, two weekdays, set positions, days of the year and a count of 1000 are `.custom` (RQ4,
///   RQ5); no rules is `.none`, or `.custom` for an occurrence changed on its own (its rules are an empty array, P0-11).
/// - One weekday that is the start's is 毎週; `firstDayOfTheWeek` 0 and 2 read the same for the five shapes (P0-7).
/// - The month-end shape EventKit stores (P0-9; RQ35): 毎月 with days 28...d and the set position -1 when the occurrence is
///   on d or on the last day of a month without d, 毎年 with 28, 29 and -1 on 29 February or 28 February of a common year;
///   a rule of the last day alone is `.custom` (0m-64).
/// - An all-day end date is read in UTC (23:59:59Z and 15:00Z, the two shapes EventKit keeps, P0-7, P0-20; RQ36), a timed
///   one in the calendar passed (Asia/Tokyo here, whatever the machine's time zone is).
/// - A rule of another calendar than the Gregorian one is `.custom` (0m-56; RQ46).
/// - The lock of the row (§3.9), the first that holds.
/// 2027-01-04 is a Monday.
final class EventRepeatClassifyTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? calendar.timeZone
        return calendar
    }()

    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 10) -> Date {
        DayKey(year: year, month: month, day: day).startOfDay(in: tokyo).addingTimeInterval(TimeInterval(hour * 3600))
    }

    private func utc(_ text: String) throws -> Date {
        try XCTUnwrap(ISO8601DateFormatter().date(from: text), text)
    }

    private func shown(_ facts: [RuleFacts]?, _ start: Date, allDay: Bool = false, detached: Bool = false) -> RepeatShown {
        EventRepeat.classify(facts: facts, start: start, allDay: allDay, isDetached: detached, calendar: tokyo)
    }

    private func simple(_ frequency: RepeatFrequency, _ end: RepeatEnd = .never) -> RepeatShown {
        .simple(RepeatChoice(frequency: frequency, end: end))
    }

    // MARK: - No rules, two rules

    func testNoRulesAndTwoRules() {
        let monday = at(2027, 1, 4)
        XCTAssertEqual(shown(nil, monday), .none)
        XCTAssertEqual(shown([], monday), .none)
        XCTAssertEqual(shown(nil, monday, detached: true), .custom, "an occurrence changed on its own (P0-11)")
        XCTAssertEqual(shown([], monday, detached: true), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .daily), RuleFacts(frequency: .weekly)], monday), .custom, "two rules (RQ4)")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly), RuleFacts(frequency: .weekly)], monday), .custom, "two equal rules")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly)], monday, detached: true), simple(.weekly),
                       "rules are read when there are some")
    }

    func testTwoLiveRulesAreCustom() {
        let rules = [EKRecurrenceRule(recurrenceWith: .daily, interval: 1, end: nil),
                     EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, end: nil)]
        XCTAssertEqual(EventRepeat.classify(rules, start: at(2027, 1, 4), allDay: false, isDetached: false, calendar: tokyo), .custom)
        XCTAssertEqual(EventRepeat.classify(Array(rules.prefix(1)), start: at(2027, 1, 4), allDay: false, isDetached: false,
                                            calendar: tokyo), simple(.daily))
    }

    // MARK: - The frequency and the interval

    func testTheFiveShapesAndOtherIntervals() {
        let monday = at(2027, 1, 4)
        XCTAssertEqual(shown([RuleFacts(frequency: .daily)], monday), simple(.daily))
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly)], monday), simple(.weekly))
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, interval: 2)], monday), simple(.biweekly))
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly)], monday), simple(.monthly))
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly)], monday), simple(.yearly))
        for (frequency, interval) in [(EKRecurrenceFrequency.daily, 2), (.daily, 3), (.weekly, 3), (.weekly, 4), (.monthly, 2),
                                      (.monthly, 3), (.yearly, 2)] {
            XCTAssertEqual(shown([RuleFacts(frequency: frequency, interval: interval)], monday), .custom, "\(frequency) \(interval)")
        }
    }

    // MARK: - The detailed fields (RQ5)

    func testTheDaysOfTheWeek() {
        let monday = at(2027, 1, 4)
        let mon = EKRecurrenceDayOfWeek(.monday)
        let wed = EKRecurrenceDayOfWeek(.wednesday)
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheWeek: [mon])], monday), simple(.weekly), "the start's weekday")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, interval: 2, daysOfTheWeek: [mon])], monday), simple(.biweekly))
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheWeek: [])], monday), simple(.weekly), "empty is nil")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheWeek: [mon, wed])], monday), .custom, "two weekdays")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, interval: 2, daysOfTheWeek: [mon, wed])], monday), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheWeek: [wed])], monday), .custom, "another weekday")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday, weekNumber: 1)])],
                             monday), .custom, "a week number")
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday, weekNumber: 1)])],
                             monday), .custom, "毎月第 1 月曜")
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, daysOfTheWeek: [mon])], monday), .custom, "days of the week for weekly only")
    }

    func testTheDaysOfTheMonthAndTheMonths() {
        let day = at(2027, 3, 15)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [15])], day), simple(.monthly))
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [16])], day), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [1, 15])], day), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, daysOfTheMonth: [15], monthsOfTheYear: [3])], day), simple(.yearly))
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, monthsOfTheYear: [3])], day), simple(.yearly))
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, monthsOfTheYear: [4])], day), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, monthsOfTheYear: [3, 9])], day), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, monthsOfTheYear: [3])], day), .custom, "months for yearly only")
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, daysOfTheMonth: [15])], day), .custom, "days of the month not for daily")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, daysOfTheMonth: [15])], day), .custom)
    }

    func testSetPositionsWeeksAndDaysOfTheYear() {
        let monday = at(2027, 1, 4)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday)], setPositions: [1])],
                             monday), .custom, "set positions")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, setPositions: [1])], monday), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, daysOfTheYear: [4])], monday), .custom, "days of the year")
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, weeksOfTheYear: [1])], monday), .custom, "weeks of the year")
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, weeksOfTheYear: [], daysOfTheYear: [], setPositions: [])], monday),
                       simple(.yearly), "empty is nil")
    }

    /// `firstDayOfTheWeek` 0 and 2 read the same for the five shapes (P0-7 read back 2 for all of them); another value with
    /// the start's weekday alone is still a shape (§3.3 5).
    func testTheFirstDayOfTheWeekDoesNotMatter() {
        let monday = at(2027, 1, 4)
        let shapes: [(EKRecurrenceFrequency, Int, RepeatFrequency)] = [(.daily, 1, .daily), (.weekly, 1, .weekly), (.weekly, 2, .biweekly),
                                                                      (.monthly, 1, .monthly), (.yearly, 1, .yearly)]
        for (frequency, interval, expected) in shapes {
            for first in [0, 2] {
                XCTAssertEqual(shown([RuleFacts(frequency: frequency, interval: interval, firstDayOfTheWeek: first)], monday),
                               simple(expected), "\(expected) first day \(first)")
            }
        }
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, interval: 2, firstDayOfTheWeek: 1,
                                        daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday)])], monday), simple(.biweekly))
    }

    // MARK: - The end

    func testCounts() {
        let monday = at(2027, 1, 4)
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, count: 2)], monday), simple(.daily, .count(2)))
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, count: 999)], monday), simple(.daily, .count(999)))
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, count: 1000)], monday), .custom, "1000")
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, count: 1)], monday), .custom, "1")
    }

    /// An all-day end is read in UTC: EventKit keeps it as the day's 23:59:59Z (made by the app) or as 15:00Z (the device's
    /// midnight in Tokyo, the shape of EventKit's own split), and both are the right day only in UTC (P0-7, P0-8, P0-20). A
    /// timed end is read in the device's calendar.
    func testTheEndDayOfAllDayAndTimedEvents() throws {
        let start = at(2027, 1, 4, 0)
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, endDate: try utc("2027-01-25T23:59:59Z"))], start, allDay: true),
                       simple(.daily, .until(DayKey(year: 2027, month: 1, day: 25))), "23:59:59Z (RQ36)")
        XCTAssertEqual(shown([RuleFacts(frequency: .daily, endDate: try utc("2027-01-06T15:00:00Z"))], start, allDay: true),
                       simple(.daily, .until(DayKey(year: 2027, month: 1, day: 6))), "15:00Z")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, endDate: try utc("2027-01-25T14:59:59Z"))], at(2027, 1, 4)),
                       simple(.weekly, .until(DayKey(year: 2027, month: 1, day: 25))), "timed: 23:59:59 in Tokyo")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly, endDate: try utc("2027-01-25T15:00:00Z"))], at(2027, 1, 4)),
                       simple(.weekly, .until(DayKey(year: 2027, month: 1, day: 26))), "timed: the next day's 0:00 in Tokyo")
        XCTAssertEqual(shown([RuleFacts(frequency: .weekly)], at(2027, 1, 4)), simple(.weekly, .never))
    }

    // MARK: - The month-end shape (§3.3 6, RQ35)

    private func monthEnd(_ last: Int, count: Int = 0) -> [RuleFacts] {
        [RuleFacts(frequency: .monthly, daysOfTheMonth: Array(28...last), setPositions: [-1], count: count)]
    }

    func testTheMonthEndShapeOfMonthly() {
        // The 29th: January 29, and 28 February 2027 (no 29th).
        XCTAssertEqual(shown(monthEnd(29), at(2027, 1, 29)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(29), at(2027, 2, 28)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(29), at(2027, 3, 28)), .custom, "March has a 29th")
        // The 30th.
        XCTAssertEqual(shown(monthEnd(30), at(2027, 3, 30)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(30), at(2027, 2, 28)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(30), at(2027, 3, 15)), .custom)
        // The 31st.
        XCTAssertEqual(shown(monthEnd(31), at(2027, 1, 31)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(31), at(2027, 4, 30)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(31), at(2027, 2, 28)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(31), at(2028, 2, 29)), simple(.monthly))
        XCTAssertEqual(shown(monthEnd(31), at(2027, 4, 29)), .custom)
        XCTAssertEqual(shown(monthEnd(31), at(2027, 1, 30)), .custom, "January has a 31st")
        // With an end.
        XCTAssertEqual(shown(monthEnd(31, count: 5), at(2027, 1, 31)), simple(.monthly, .count(5)))
        // Not the shape: not from the 28th, not in a row, another set position, another interval, another field.
        for days in [[29, 30, 31], [28, 30], [27, 28, 29], [28], [28, 29, 30, 31, 32]] {
            XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: days, setPositions: [-1])], at(2027, 1, 31)),
                           .custom, "\(days)")
        }
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [28, 29, 30, 31], setPositions: [-2])],
                             at(2027, 1, 30)), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, interval: 2, daysOfTheMonth: [28, 29, 30, 31], setPositions: [-1])],
                             at(2027, 1, 31)), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [28, 29, 30, 31], monthsOfTheYear: [1],
                                        setPositions: [-1])], at(2027, 1, 31)), .custom)
    }

    /// Another app's 「月の最後の日」 (`daysOfTheMonth == [-1]`, no set position) is not 毎月, even on a month's last day
    /// (0m-40, 0m-64).
    func testTheLastDayAloneIsCustom() {
        for day in [at(2027, 4, 30), at(2027, 1, 31), at(2027, 2, 28)] {
            XCTAssertEqual(shown([RuleFacts(frequency: .monthly, daysOfTheMonth: [-1])], day), .custom)
        }
    }

    func testTheMonthEndShapeOfYearly() {
        let withMonth = [RuleFacts(frequency: .yearly, daysOfTheMonth: [28, 29], monthsOfTheYear: [2], setPositions: [-1])]
        let withoutMonth = [RuleFacts(frequency: .yearly, daysOfTheMonth: [28, 29], setPositions: [-1])]
        for facts in [withMonth, withoutMonth] {
            XCTAssertEqual(shown(facts, at(2028, 2, 29)), simple(.yearly), "29 February")
            XCTAssertEqual(shown(facts, at(2027, 2, 28)), simple(.yearly), "28 February of a common year")
            XCTAssertEqual(shown(facts, at(2028, 2, 28)), .custom, "28 February of a leap year")
            XCTAssertEqual(shown(facts, at(2027, 3, 29)), .custom, "another month")
        }
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, daysOfTheMonth: [28, 29], monthsOfTheYear: [3], setPositions: [-1])],
                             at(2028, 2, 29)), .custom)
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, daysOfTheMonth: [28, 29, 30], setPositions: [-1])], at(2028, 2, 29)), .custom)
    }

    // MARK: - The calendar of the rule (RQ46)

    func testARuleOfAnotherCalendarIsCustom() {
        let day = at(2027, 3, 15)
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, calendarIdentifier: "gregorian")], day), simple(.yearly))
        XCTAssertEqual(shown([RuleFacts(frequency: .yearly, calendarIdentifier: EventRepeat.gregorian)], day), simple(.yearly))
        for identifier in ["chinese", "hebrew", "japanese", ""] {
            XCTAssertEqual(shown([RuleFacts(frequency: .yearly, calendarIdentifier: identifier)], day), .custom, identifier)
            XCTAssertEqual(shown([RuleFacts(frequency: .daily, calendarIdentifier: identifier)], day), .custom, identifier)
        }
    }

    // MARK: - Live rules

    /// `RuleFacts(_:)` reads every field of a live rule, so `classify` of live rules reads them too.
    func testLiveRulesWithFields() throws {
        let monday = at(2027, 1, 4)
        func live(_ rule: EKRecurrenceRule) -> RepeatShown {
            EventRepeat.classify([rule], start: monday, allDay: false, isDetached: false, calendar: tokyo)
        }
        let oneDay = EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday)],
                                      daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil,
                                      setPositions: nil, end: EKRecurrenceEnd(occurrenceCount: 4))
        XCTAssertEqual(live(oneDay), simple(.weekly, .count(4)))
        let twoDays = EKRecurrenceRule(recurrenceWith: .weekly, interval: 1,
                                       daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday), EKRecurrenceDayOfWeek(.thursday)],
                                       daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil,
                                       setPositions: nil, end: nil)
        XCTAssertEqual(live(twoDays), .custom)
        let facts = RuleFacts(twoDays)
        XCTAssertEqual(facts.frequency, .weekly)
        XCTAssertEqual(facts.interval, 1)
        XCTAssertEqual(facts.daysOfTheWeek?.map(\.dayOfTheWeek), [.monday, .thursday])
        XCTAssertEqual(facts.calendarIdentifier, twoDays.calendarIdentifier)
        XCTAssertEqual(facts.firstDayOfTheWeek, twoDays.firstDayOfTheWeek)
        XCTAssertEqual(facts.count, 0)
        XCTAssertNil(facts.endDate)
        let lastDays = EKRecurrenceRule(recurrenceWith: .monthly, interval: 1, daysOfTheWeek: nil, daysOfTheMonth: [28, 29, 30, 31],
                                        monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: [-1],
                                        end: EKRecurrenceEnd(end: at(2027, 12, 31, 23)))
        XCTAssertEqual(RuleFacts(lastDays).daysOfTheMonth, [28, 29, 30, 31])
        XCTAssertEqual(RuleFacts(lastDays).setPositions, [-1])
        XCTAssertEqual(EventRepeat.classify([lastDays], start: at(2027, 4, 30), allDay: false, isDetached: false, calendar: tokyo),
                       simple(.monthly, .until(DayKey(year: 2027, month: 12, day: 31))))
    }

    // MARK: - The lock (§3.9)

    func testTheLockIsTheFirstThatHolds() {
        XCTAssertEqual(EventRepeat.lock(writable: true, organizerIsSomeoneElse: false, hasAttendees: false, isDetached: false), .open)
        XCTAssertEqual(EventRepeat.lock(writable: false, organizerIsSomeoneElse: true, hasAttendees: true, isDetached: true), .readOnly)
        XCTAssertEqual(EventRepeat.lock(writable: true, organizerIsSomeoneElse: true, hasAttendees: true, isDetached: true), .invitation)
        XCTAssertEqual(EventRepeat.lock(writable: true, organizerIsSomeoneElse: false, hasAttendees: true, isDetached: true), .attendees)
        XCTAssertEqual(EventRepeat.lock(writable: true, organizerIsSomeoneElse: false, hasAttendees: false, isDetached: true), .detached)
        XCTAssertEqual(RepeatNow(), RepeatNow(shown: .none, lock: .open), "a new event's: no repeat, open")
    }
}
