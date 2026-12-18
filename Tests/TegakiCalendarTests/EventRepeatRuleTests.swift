import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.6 (docs/R1_6_CONTRACT.md §3.4, §5.4 row Y 1): the rules the app builds (`EventRepeat.makeRule`).
/// - Every choice (the five repeats × the three ends, and 「しない」) put into an unsaved event reads back as itself through
///   `EventRepeat.classify` (an `EKEvent` can be made and filled without calendar access, as in EventKitServiceMoveTests;
///   nothing is saved). What the store does on a save (P0-7, P0-9) was seen in P0 only.
/// - 2 週ごと is weekly with the interval 2; the others have the interval 1 (RQ1).
/// - An end day is that day's 23:59:59 in the calendar passed (its occurrence stays, P0-8; RQ2).
/// - A count is 2...999 whatever is asked (RQ3), and no input makes the building throw.
/// - 「しない」 builds no rule.
/// The calendar is Asia/Tokyo whatever the machine's time zone is (0m-54).
final class EventRepeatRuleTests: XCTestCase {
    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? calendar.timeZone
        return calendar
    }()

    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0, _ second: Int = 0) -> Date {
        DayKey(year: year, month: month, day: day).startOfDay(in: tokyo)
            .addingTimeInterval(TimeInterval(hour * 3600 + minute * 60 + second))
    }

    /// An unsaved event of a calendar of its own: timed 10:00–11:00 or all-day on `day`, in Asia/Tokyo. EventKit already
    /// rewrites a monthly rule into the month-end shape when it is put into an unsaved event, by the day of the event's
    /// start in the event's time zone (and snaps an all-day start without a time zone to the machine's midnight), so the
    /// event gets the time zone of the calendar the test reads with, whatever the machine's is.
    private func event(on day: DayKey, allDay: Bool, store: EKEventStore) -> EKEvent {
        let event = EKEvent(eventStore: store)
        event.calendar = EKCalendar(for: .event, eventStore: store)
        event.title = "Repeat"
        event.isAllDay = allDay
        event.timeZone = tokyo.timeZone
        let midnight = day.startOfDay(in: tokyo)
        event.startDate = allDay ? midnight : midnight.addingTimeInterval(10 * 3600)
        event.endDate = allDay ? day.adding(days: 1).startOfDay(in: tokyo).addingTimeInterval(-1) : midnight.addingTimeInterval(11 * 3600)
        return event
    }

    // MARK: - Reading back

    /// The five repeats × never, a day, a count, timed and all-day: `classify` gives the same choice back. 2027-01-04 is a
    /// Monday; on 2027-01-31 and 2028-02-29 EventKit turns 毎月 (and 毎年 on 29 February) into the month-end shape when the
    /// rule is put into the event (P0-9 saw it after a save; here it is already there before one), which reads back as the
    /// same choice (§3.3 6).
    func testEveryChoiceReadsBackAsItself() throws {
        let store = EKEventStore()
        for start in [DayKey(year: 2027, month: 1, day: 4), DayKey(year: 2027, month: 1, day: 31),
                      DayKey(year: 2028, month: 2, day: 29)] {
            let ends: [RepeatEnd] = [.never, .until(start.adding(days: 60)), .until(start), .count(3), .count(999)]
            for allDay in [false, true] {
                for frequency in RepeatFrequency.allCases {
                    for end in ends {
                        let choice = RepeatChoice(frequency: frequency, end: end)
                        let event = event(on: start, allDay: allDay, store: store)
                        let rule = try XCTUnwrap(EventRepeat.makeRule(choice, start: event.startDate, calendar: tokyo), "\(choice)")
                        event.recurrenceRules = [rule]
                        let shown = EventRepeat.classify(event.recurrenceRules, start: event.startDate, allDay: allDay,
                                                         isDetached: false, calendar: tokyo)
                        XCTAssertEqual(shown, .simple(choice), "\(choice), all-day \(allDay), from \(start)")
                    }
                }
            }
        }
    }

    /// 「しない」 builds no rule, whatever the end says, and an event without rules reads as `.none`.
    func testOffBuildsNoRule() {
        XCTAssertNil(EventRepeat.makeRule(.off, start: at(2027, 1, 4, 10), calendar: tokyo))
        XCTAssertNil(EventRepeat.makeRule(RepeatChoice(frequency: nil, end: .count(5)), start: at(2027, 1, 4, 10), calendar: tokyo))
        XCTAssertNil(EventRepeat.makeRule(RepeatChoice(frequency: nil, end: .until(DayKey(year: 2027, month: 2, day: 1))),
                                          start: at(2027, 1, 4, 10), calendar: tokyo))
        let store = EKEventStore()
        let event = event(on: DayKey(year: 2027, month: 1, day: 4), allDay: false, store: store)
        XCTAssertEqual(EventRepeat.classify(event.recurrenceRules, start: event.startDate, allDay: false, isDetached: false,
                                            calendar: tokyo), .none)
    }

    // MARK: - The frequency and the interval (RQ1)

    func testTheFrequencyAndTheInterval() throws {
        let expected: [(RepeatFrequency, EKRecurrenceFrequency, Int)] = [
            (.daily, .daily, 1), (.weekly, .weekly, 1), (.biweekly, .weekly, 2), (.monthly, .monthly, 1), (.yearly, .yearly, 1),
        ]
        for (frequency, ekFrequency, interval) in expected {
            let rule = try XCTUnwrap(EventRepeat.makeRule(RepeatChoice(frequency: frequency, end: .never),
                                                          start: at(2027, 1, 4, 10), calendar: tokyo))
            XCTAssertEqual(rule.frequency, ekFrequency, "\(frequency)")
            XCTAssertEqual(rule.interval, interval, "\(frequency)")
            XCTAssertNil(rule.recurrenceEnd, "never: no end")
            XCTAssertNil(rule.daysOfTheWeek, "no detailed field is passed (§3.4)")
            XCTAssertNil(rule.daysOfTheMonth)
            XCTAssertNil(rule.monthsOfTheYear)
            XCTAssertNil(rule.setPositions)
        }
    }

    // MARK: - The end day (RQ2)

    /// The end day is its own 23:59:59 in the calendar passed (Tokyo: 14:59:59Z), not its 0:00 (which drops that day's
    /// occurrence, P0-8). Another calendar gives that calendar's 23:59:59.
    func testAnEndDayIsItsLastSecond() throws {
        let day = DayKey(year: 2027, month: 1, day: 25)
        let rule = try XCTUnwrap(EventRepeat.makeRule(RepeatChoice(frequency: .weekly, end: .until(day)),
                                                      start: at(2027, 1, 4, 10), calendar: tokyo))
        let end = try XCTUnwrap(rule.recurrenceEnd)
        XCTAssertEqual(end.endDate, at(2027, 1, 25, 23, 59, 59))
        XCTAssertEqual(end.endDate, try XCTUnwrap(ISO8601DateFormatter().date(from: "2027-01-25T14:59:59Z")))
        XCTAssertEqual(end.occurrenceCount, 0, "a date, not a count")
        XCTAssertNotEqual(end.endDate, at(2027, 1, 25), "not the day's 0:00")

        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let utcRule = try XCTUnwrap(EventRepeat.makeRule(RepeatChoice(frequency: .daily, end: .until(day)),
                                                         start: at(2027, 1, 4, 10), calendar: utc))
        XCTAssertEqual(utcRule.recurrenceEnd?.endDate, try XCTUnwrap(ISO8601DateFormatter().date(from: "2027-01-25T23:59:59Z")))
        XCTAssertEqual(EventRepeat.lastSecond(of: day, calendar: tokyo), at(2027, 1, 25, 23, 59, 59))
    }

    // MARK: - The count (RQ3)

    func testTheCountIsTwoToNineHundredNinetyNine() throws {
        let asked: [(Int, Int)] = [(2, 2), (3, 3), (10, 10), (999, 999), (1, 2), (0, 2), (-3, 2), (1000, 999), (Int.max, 999),
                                   (Int.min, 2)]
        for (count, kept) in asked {
            let rule = try XCTUnwrap(EventRepeat.makeRule(RepeatChoice(frequency: .daily, end: .count(count)),
                                                          start: at(2027, 1, 4, 10), calendar: tokyo), "\(count)")
            XCTAssertEqual(rule.recurrenceEnd?.occurrenceCount, kept, "\(count)")
            XCTAssertNil(rule.recurrenceEnd?.endDate, "a count, not a date")
        }
    }

    // MARK: - No input throws

    /// Every frequency with ends far in the past and the future, before the start and odd counts builds a rule (an
    /// Objective-C exception would end the test run).
    func testNoInputThrows() {
        let days = [DayKey(year: 1, month: 1, day: 1), DayKey(year: 1970, month: 1, day: 1), DayKey(year: 2027, month: 1, day: 3),
                    DayKey(year: 2028, month: 2, day: 29), DayKey(year: 9999, month: 12, day: 31)]
        let ends: [RepeatEnd] = [.never] + days.map { .until($0) } + [-1, 0, 1, 2, 999, 1000].map { .count($0) }
        for frequency in RepeatFrequency.allCases {
            for end in ends {
                for start in [at(2027, 1, 4, 10), at(1970, 1, 1), at(2100, 12, 31, 23, 59, 59)] {
                    XCTAssertNotNil(EventRepeat.makeRule(RepeatChoice(frequency: frequency, end: end), start: start, calendar: tokyo),
                                    "\(frequency) \(end)")
                }
            }
        }
    }
}
