import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7: a repeating event that turns between timed and all-day (`EventDayTurn`, `EventKitService.turnWrite`). What EventKit itself does was
// measured outside the repository with calendars of the simulator (the unit tests' host has no calendar access, 0m-18); held here are
// what is looked at before the commit, the repeat a series goes on with, the order of the saves and what is taken back.
// The mutations it must notice: DT-1 (the turn is saved at once: two days, or the day doubled), DT-2 (a doubled day, a lost one or a
// changed earlier one goes through), DT-3 (a wrong save is committed), DT-4 (no reset after a refused step), DT-5 (a count is not cut, or
// 「1 回」 stays a repeat), DT-6 (a series with a gap is written as if it had none), DT-7 (the title's mark stays), DT-8 (`update` goes the old
// way), DT-9 (the end kept in UTC is not looked at), DT-10 (what only the commit shows is not known: `willStay`), DT-11 (the
// ends that slip in a part split off before are not known: `endSlips`), DT-12 (an all-day part that ends on the opened day in UTC goes
// through), DT-13 (an all-day event's days are not compared), DT-14 (the series is looked for by its name only), DT-15 (the opened day's
// clock instead of the first one's), DT-16 (the time of one changed on its own is not compared), DT-17 (a series whose first ones were
// deleted counts as opened on its first one), DT-18 (one changed on its own with none left before it goes by that first day too, and not
// by the stricter look at an item's first one); AL-5, AL-6 (the alarms of plan S's new event; AL-1 to AL-4: `EventAlarmCopyTests`).

@MainActor
final class EventDayTurnTests: XCTestCase {
    private typealias Seen = EventDayTurn.Seen
    private typealias Key = EventDayTurn.Key

    private let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private func day(_ month: Int, _ day: Int, _ year: Int = 2027) -> DayKey { DayKey(year: year, month: month, day: day) }

    /// An event at 10:00 (or all-day) of `date`; `from`: the day its series has it on.
    private func seen(_ date: DayKey, allDay: Bool = false, series: String = "s", from: DayKey? = nil, minute: Int = 600,
                      long: Int = 0, slips: Bool = false) -> Seen {
        let time = TimeInterval(allDay ? 0 : minute * 60)
        return Seen(series: series, changed: from != nil, slips: slips, allDay: allDay,
                    place: (from ?? date).startOfDay(in: tokyo).addingTimeInterval(time), start: date.startOfDay(in: tokyo).addingTimeInterval(time),
                    day: date, size: allDay ? long : minute)
    }

    /// Every Monday from 1 February on.
    private func mondays(_ range: Range<Int>, allDay: Bool = false) -> [Seen] {
        range.map { seen(day(2, 1).adding(days: 7 * $0), allDay: allDay) }
    }

    // MARK: - When

    func testWhichSavesGoThisWay() {
        func turns(edit: RepeatEdit = .keep, recurring: Bool = true, detached: Bool = false, _ span: EventSpan, _ was: Bool, _ now: Bool) -> Bool {
            EventDayTurn.turns(edit: edit, recurring: recurring, detached: detached, span: span, wasAllDay: was, allDay: now)
        }
        for span in [EventSpan.thisEvent, .futureEvents] {
            for (was, now) in [(false, true), (true, false)] {
                XCTAssertTrue(turns(span, was, now))
                XCTAssertFalse(turns(recurring: false, span, was, now), "a single event")
                XCTAssertFalse(turns(edit: .set(.off), span, was, now), "a new repeat is plan S's")
                XCTAssertFalse(turns(span, was, was), "no turn: as in 1.6.1")
                XCTAssertEqual(turns(detached: true, span, was, now), span == .futureEvents, "taken out before: EventKit writes it rightly")
            }
        }
    }

    // MARK: - The look before the commit

    private func look(_ before: [Seen], _ after: [Seen], open: Seen, asked: Key, limit: DayKey? = nil) -> Bool {
        EventDayTurn.isAsAsked(before: before, after: after, opened: open, asked: asked, limit: limit ?? day(12, 31))
    }

    func testWhatWasAskedIsSeen() {
        let before = mondays(0..<6), open = before[2], asked = Key(day: open.day, allDay: true, size: 0)
        let right = Array(before[0..<2]) + mondays(2..<6, allDay: true)
        XCTAssertTrue(look(before, right, open: open, asked: asked))
        XCTAssertTrue(look(before, right.reversed(), open: open, asked: asked), "in any order")

        XCTAssertFalse(look(before, right + [open], open: open, asked: asked), "the opened day has both (Tokyo, DT-2)")
        XCTAssertFalse(look(before, Array(right.dropLast()), open: open, asked: asked), "the last one is gone (DT-2)")
        XCTAssertFalse(look(before, Array(right.dropLast()) + [open], open: open, asked: asked), "both at once: the number is right")
        XCTAssertFalse(look(before, Array(right.dropFirst()), open: open, asked: asked), "an earlier one is gone")
        XCTAssertFalse(look(before, [seen(before[0].day, minute: 660)] + right.dropFirst(), open: open, asked: asked), "an earlier one was changed")
        XCTAssertFalse(look(before, before, open: open, asked: asked), "nothing was changed")
        XCTAssertFalse(look(before, right.dropLast() + [seen(before[5].day, allDay: true, long: 1)], open: open, asked: asked), "one is two days long")
        XCTAssertTrue(look(before, Array(before[0..<2]) + before[2...].map { seen($0.day, allDay: true, long: 1) }, open: open, asked: Key(day: open.day, allDay: true, size: 1)))
        XCTAssertFalse(look(before, right + [seen(day(4, 5), allDay: true)], open: open, asked: asked), "one too many")
        XCTAssertFalse(look(before, Array(before[0..<2]) + mondays(2..<6), open: open, asked: Key(day: open.day, allDay: false, size: 660)), "another time")
    }

    /// The days go on together; a later occurrence changed on its own is there once, on its day or as many days on.
    func testDaysOnAndTheOnesChangedOnTheirOwn() {
        let own = seen(day(3, 3), from: day(3, 1)), other = seen(day(2, 16), series: "t")
        let before = Array(mondays(0..<6).filter { $0.day != day(3, 1) }) + [own, other], open = before[2]
        XCTAssertEqual(open.day, day(2, 15))
        let asked = Key(day: open.day.adding(days: 1), allDay: true, size: 0)
        let turned = [day(2, 16), day(2, 23), day(3, 9)].map { seen($0, allDay: true) }, kept = Array(before[0..<2])
        XCTAssertTrue(look(before, kept + turned + [own, other], open: open, asked: asked))
        XCTAssertTrue(look(before, kept + turned + [seen(day(3, 4), allDay: true, from: day(3, 2)), other], open: open, asked: asked), "moved on with them")
        XCTAssertFalse(look(before, kept + turned + [other], open: open, asked: asked), "it is lost (DT-2)")
        XCTAssertFalse(look(before, kept + turned + [own, seen(day(3, 2), allDay: true), other], open: open, asked: asked), "it is there twice")
        XCTAssertFalse(look(before, kept + turned + [own], open: open, asked: asked), "another event is lost")
        // The opened one was itself changed: it goes to the asked time, the series' ones with it.
        let opened = own, all = Array(mondays(0..<6).filter { $0.day != day(3, 1) }) + [opened]
        let after = mondays(0..<4) + [seen(day(3, 3), allDay: true), seen(day(3, 8), allDay: true)]
        XCTAssertTrue(look(all, after, open: opened, asked: Key(day: day(3, 3), allDay: true, size: 0)))
        XCTAssertTrue(look(before, kept + turned.dropLast() + [own, other], open: open, asked: asked, limit: day(3, 8)), "from the limit on, nothing is compared")
    }

    /// One changed on its own that is of the asked kind already is there with its own time, or its own days, on its day or as many days
    /// on (DT-16). An all-day series with one at 9:00, all of it turned to 9:00: EventKit put that one at 18:00 in Tokyo.
    func testAChangedOneKeepsItsTime() {
        let own = seen(day(3, 1), from: day(3, 1), minute: 540)
        let before = mondays(0..<6, allDay: true).filter { $0.day != day(3, 1) } + [own], open = before[0]
        func turned(_ days: Int) -> [Seen] { [0, 1, 2, 3, 5].map { seen(day(2, 1).adding(days: 7 * $0 + days), minute: 540) } }
        func alone(_ date: DayKey, _ minute: Int) -> Seen { seen(date, from: date, minute: minute) }
        for days in [0, 1] {
            let asked = Key(day: open.day.adding(days: days), allDay: false, size: 540)
            XCTAssertTrue(look(before, turned(days) + [own], open: open, asked: asked), "as it was")
            XCTAssertTrue(look(before, turned(days) + [alone(day(3, 1 + days), 540)], open: open, asked: asked), "moved on with them")
            XCTAssertFalse(look(before, turned(days) + [alone(day(3, 1), 1_080)], open: open, asked: asked), "at 18:00 (DT-16)")
            XCTAssertFalse(look(before, turned(days) + [alone(day(3, 1 + days), 1_080)], open: open, asked: asked), "at 18:00, \(days) days on")
        }
        let asked = Key(day: open.day, allDay: false, size: 540), twin = own
        XCTAssertTrue(look(before + [twin], turned(0) + [own, twin], open: open, asked: asked), "two at one time")
        XCTAssertFalse(look(before + [twin], turned(0) + [own, alone(day(3, 1), 1_080)], open: open, asked: asked), "one of the two is at 18:00")

        // A timed series with one of two all-day days, turned to all-day: its days are compared; one of the other kind: only its day.
        let long = seen(day(3, 1), allDay: true, from: day(3, 1), long: 1), late = seen(day(3, 8), from: day(3, 8), minute: 900)
        let all = mondays(0..<4) + [long, late], after = mondays(0..<4, allDay: true), whole = Key(day: day(2, 1), allDay: true, size: 0)
        XCTAssertTrue(look(all, after + [long, late], open: all[0], asked: whole))
        XCTAssertFalse(look(all, after + [seen(day(3, 1), allDay: true, from: day(3, 1)), late], open: all[0], asked: whole), "one day long")
        XCTAssertTrue(look(all, after + [long, seen(day(3, 8), allDay: true, from: day(3, 8))], open: all[0], asked: whole), "turned with them")
    }

    /// A series whose first ones were deleted still has an earlier part when it is split at the first one that is left (DT-17).
    func testAnEarlierPart() {
        let open = seen(day(2, 15), allDay: true), next = seen(day(2, 22), allDay: true)
        func earlier(_ one: Seen, _ start: Date?, _ before: [Seen]) -> Bool { EventDayTurn.hasEarlier(one, start: start, before: before, device: tokyo) }
        XCTAssertTrue(earlier(open, day(2, 1).startOfDay(in: tokyo), [open, next]), "the ones before it were deleted")
        XCTAssertFalse(earlier(open, open.place, [open, next]), "it is the first one")
        let own = seen(day(2, 15), from: day(2, 15), minute: 540)
        XCTAssertFalse(earlier(own, day(2, 1).startOfDay(in: tokyo), [own, next]), "changed on its own, none is left before it: as the first one (DT-18)")
        XCTAssertTrue(earlier(own, day(2, 1).startOfDay(in: tokyo), [seen(day(2, 8), allDay: true), own, next]))
        XCTAssertTrue(earlier(open, nil, [seen(day(2, 8), allDay: true), open]), "no item was found: by what is there")
        XCTAssertFalse(earlier(open, nil, [seen(day(2, 8), allDay: true, series: "t"), open, next]), "of another series")
        // Two on one day here: the clock of the event's own time zone went forward between them.
        let morning = seen(day(3, 15), minute: 30), night = seen(day(3, 15), minute: 1_410)
        XCTAssertTrue(earlier(night, morning.place, [morning, night]))
    }

    /// The end of an all-day series is kept in UTC (DT-9): before the commit EventKit shows an occurrence that is after it.
    func testTheEndIsInUTC() {
        let midnight = day(2, 8).startOfDay(in: tokyo), utc = day(2, 8).startOfDay(in: EventRepeat.utcCalendar)
        XCTAssertFalse(EventDayTurn.isPastEnd(place: midnight, end: utc, device: tokyo))
        XCTAssertTrue(EventDayTurn.isPastEnd(place: midnight, end: utc.addingTimeInterval(-1), device: tokyo))
        XCTAssertTrue(EventDayTurn.isPastEnd(place: midnight, end: midnight, device: tokyo), "nine hours too early: what EventKit writes in Tokyo")
        XCTAssertFalse(EventDayTurn.isPastEnd(place: midnight, end: nil, device: tokyo), "a count, or no end")
        var newYork = tokyo
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        XCTAssertFalse(EventDayTurn.isPastEnd(place: day(2, 8).startOfDay(in: newYork), end: utc, device: newYork))
    }

    /// The ends EventKit leaves wrong in a part that turns without being opened (DT-11).
    func testTheEndsThatSlip() {
        var newYork = tokyo
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        func slips(_ frequency: EKRecurrenceFrequency, _ end: EKRecurrenceEnd?, allDay: Bool = false, device: Calendar, days: [EKRecurrenceDayOfWeek]? = nil) -> Bool {
            EventDayTurn.endSlips(EKRecurrenceRule(recurrenceWith: frequency, interval: 1, daysOfTheWeek: days, daysOfTheMonth: nil, monthsOfTheYear: nil,
                                                   weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: end), allDay: allDay, device: device)
        }
        func last(_ device: Calendar) -> EKRecurrenceEnd { EKRecurrenceEnd(end: EventRepeat.lastSecond(of: day(3, 6), calendar: device)) }
        XCTAssertTrue(slips(.weekly, EKRecurrenceEnd(occurrenceCount: 6), allDay: true, device: tokyo), "all-day with a count")
        XCTAssertFalse(slips(.weekly, EKRecurrenceEnd(occurrenceCount: 6), device: newYork))
        XCTAssertTrue(slips(.daily, last(newYork), device: newYork), "the last second of the day is the next day in UTC: one day over")
        XCTAssertFalse(slips(.daily, last(tokyo), device: tokyo))
        XCTAssertFalse(slips(.weekly, last(newYork), device: newYork), "the next one is a week on")
        XCTAssertTrue(slips(.weekly, last(newYork), device: newYork, days: [EKRecurrenceDayOfWeek(.saturday), EKRecurrenceDayOfWeek(.sunday)]))
        XCTAssertFalse(slips(.daily, last(newYork), allDay: true, device: newYork))
        XCTAssertFalse(slips(.daily, nil, device: newYork))
        XCTAssertFalse(EventDayTurn.endSlips(nil, allDay: true, device: tokyo), "it does not repeat")
    }

    /// What only the commit shows (DT-10): a timed series without a time zone, one whose first occurrence was changed on its own, the clock
    /// that goes back, and the parts split off before, which turn with the opened one's.
    func testWhatTheStoreWillSay() {
        func stays(_ opened: Seen, others: [Seen] = [], after: [Seen] = [], allDay: Bool = false, to: Bool? = nil,
                   zone: TimeZone? = TimeZone(identifier: "Asia/Tokyo"), days: Int = 0, long: Int = 0, later: Bool = false, whole: Bool = true,
                   start: Date? = nil, end: Date? = nil, device: Calendar? = nil) -> Bool {
            EventDayTurn.willStay(before: [opened] + others, after: after, opened: opened,
                                  asked: Key(day: opened.day.adding(days: days), allDay: to ?? !allDay, size: to ?? !allDay ? long : 600), allDay: allDay, zone: zone, later: later,
                                  whole: whole, start: start, end: end, device: device ?? tokyo)
        }
        let open = seen(day(2, 15)), own = seen(day(2, 1), from: day(2, 1))
        XCTAssertTrue(stays(open))
        XCTAssertTrue(stays(open, later: true))
        XCTAssertFalse(stays(open, zone: nil, later: true), "without a time zone")
        XCTAssertTrue(stays(open, zone: nil), "from its first one on")
        XCTAssertTrue(stays(seen(day(2, 15), allDay: true), allDay: true, zone: nil, later: true), "an all-day one has none")

        XCTAssertFalse(stays(own), "a timed series: the others are a day early, or longer")
        XCTAssertFalse(stays(seen(day(2, 1), allDay: true, from: day(2, 1)), allDay: true), "to a time: the others get another one")
        XCTAssertTrue(stays(own, allDay: true, to: true), "back to all-day, as its series is")
        XCTAssertFalse(stays(own, allDay: true, to: true, whole: false), "one that was deleted comes back")
        XCTAssertFalse(stays(own, allDay: true, to: true, days: 1), "the others go on by another day")
        XCTAssertFalse(stays(seen(day(2, 2), from: day(2, 1)), allDay: true, to: true), "it was moved to another day")
        XCTAssertTrue(stays(own, later: true, whole: false))
        let earlier = seen(day(1, 25), allDay: true, slips: true), last = seen(day(2, 2), allDay: true, from: day(2, 1))
        XCTAssertFalse(stays(last, others: [earlier], allDay: true, later: true), "all-day with a count, opened on a changed one: its day twice")
        XCTAssertTrue(stays(last, others: [seen(day(1, 25), allDay: true)], allDay: true, later: true), "with a last day, or without an end")
        XCTAssertTrue(stays(seen(day(2, 1), allDay: true, slips: true), others: [earlier], allDay: true, later: true), "opened on one that was not changed")

        // The clock goes back on 7 November in New York, and forward on 14 March.
        var newYork = tokyo
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        func from(_ month: Int, _ date: Int) -> Date { day(month, date).startOfDay(in: newYork) }
        let winter = Seen(series: "s", changed: false, slips: false, allDay: true, place: from(11, 8), start: from(11, 8), day: day(11, 8), size: 0)
        for (hours, right) in [(-24.0, true), (-1 / 3_600, true), (0, false), (4, false)] {
            let end = day(11, 8).startOfDay(in: EventRepeat.utcCalendar).addingTimeInterval(hours * 3_600)
            XCTAssertEqual(stays(winter, allDay: true, later: true, end: end, device: newYork), right, "\(hours) hours: the earlier part has its day too")
            XCTAssertTrue(stays(winter, allDay: true, end: end, device: newYork), "there is no earlier part")
        }
        var own8 = winter, first = winter
        own8.changed = true
        first.place = from(11, 1); first.slips = true
        XCTAssertFalse(stays(own8, others: [first], allDay: true, later: true, start: from(11, 1), device: newYork), "a count, opened on a changed one, from the summer on")
        XCTAssertTrue(stays(own8, others: [first], allDay: true, later: true, start: from(11, 8), device: newYork))
        XCTAssertTrue(stays(winter, others: [first], allDay: true, later: true, start: from(11, 1), device: newYork), "opened on one that was not changed")
        var london = tokyo
        london.timeZone = TimeZone(identifier: "Europe/London")!
        for (start, opened, right) in [(day(2, 1), day(7, 1), true), (day(5, 6), day(12, 6), false), (day(5, 6), day(6, 6), false), (day(2, 1), day(3, 1), true)] {
            var one = first, last = first
            one.place = start.startOfDay(in: london)
            last.place = opened.startOfDay(in: london); last.day = opened; last.changed = true
            XCTAssertEqual(stays(last, others: [one], allDay: true, later: true, start: one.place, device: london), right, "\(start) \(opened): what counts is the first one's day")
        }
        for (date, long, right) in [(day(11, 7), 0, false), (day(11, 6), 0, true), (day(11, 6), 1, false), (day(11, 8), 0, true), (day(3, 14), 0, true)] {
            XCTAssertEqual(stays(seen(date), long: long, later: true, device: newYork), right, "\(date) \(long): a day longer")
        }
        XCTAssertTrue(stays(seen(day(11, 7)), device: newYork), "from the first one on")

        // The part from 1 March on was split off before; the save turned it too, or left it.
        let part = [seen(day(3, 1), series: "t"), seen(day(3, 8), series: "t")], changed = seen(day(3, 15), series: "t", from: day(3, 15))
        let turned = [seen(day(3, 1), allDay: true, series: "t"), seen(day(3, 8), allDay: true, series: "t")]
        XCTAssertTrue(stays(open, others: part, after: turned))
        XCTAssertFalse(stays(open, others: part + [changed], after: turned + [changed]), "its changed one comes twice")
        XCTAssertTrue(stays(open, others: part + [changed], after: part + [changed]), "it did not turn")
        XCTAssertFalse(stays(open, others: [changed], after: [seen(day(3, 15), allDay: true, series: "t", from: day(3, 15))]), "there is only the changed one")
        XCTAssertFalse(stays(open, others: part + [changed], after: turned + [changed], device: newYork), "and in the west")
        XCTAssertTrue(stays(open, others: part + [changed], after: turned + [changed], device: EventRepeat.utcCalendar), "midnight is UTC's")
        let six = [day(3, 1), day(3, 8)].map { seen($0, allDay: true, series: "t", slips: true) }, all = seen(day(2, 15), allDay: true)
        XCTAssertFalse(stays(all, others: six, after: part, allDay: true), "its end slips: its last one is lost, or one more comes")
        XCTAssertTrue(stays(all, others: turned, after: part, allDay: true))
    }

    // MARK: - The series' own repeat

    func testSteps() {
        XCTAssertEqual(EventDayTurn.steps(from: day(2, 1), to: day(2, 5), .daily), 4)
        XCTAssertEqual(EventDayTurn.steps(from: day(2, 1), to: day(2, 15), .weekly), 2)
        XCTAssertNil(EventDayTurn.steps(from: day(2, 1), to: day(2, 16), .weekly))
        XCTAssertEqual(EventDayTurn.steps(from: day(2, 1), to: day(3, 1), .biweekly), 2)
        XCTAssertEqual(EventDayTurn.steps(from: day(11, 30), to: day(2, 28, 2028), .monthly), 3, "a shorter month")
        XCTAssertEqual(EventDayTurn.steps(from: day(2, 1), to: day(2, 1, 2029), .yearly), 2)
        XCTAssertNil(EventDayTurn.steps(from: day(2, 1), to: day(3, 1, 2029), .yearly))
    }

    private func own(_ frequency: RepeatFrequency, _ end: RepeatEnd, days: [DayKey], first: DayKey? = nil, shift: Int = 0, limit: DayKey? = nil,
                     allDay: Bool = false, change: (inout [EKRecurrenceRule]) -> Void = { _ in }) -> RepeatChoice? {
        let first = first ?? day(2, 1), start = first.startOfDay(in: tokyo).addingTimeInterval(allDay ? 0 : 36_000)
        var rules = [EventRepeat.makeRule(RepeatChoice(frequency: frequency, end: end), start: start, calendar: tokyo)].compactMap { $0 }
        change(&rules)
        let opened = days[0].startOfDay(in: tokyo).addingTimeInterval(allDay ? 0 : 36_000)
        return EventDayTurn.ownRepeat(rules: rules.map(RuleFacts.init), allDay: allDay, first: first, opened: opened, days: days, shift: shift,
                                      limit: limit ?? day(12, 31, 2029), calendar: tokyo)
    }

    /// A count is what is left of it, a last day goes on with the days; one that is left alone does not repeat (DT-5).
    func testTheRepeatAsItIs() {
        let mondays = (2..<6).map { day(2, 1).adding(days: 7 * $0) }
        XCTAssertEqual(own(.weekly, .count(6), days: mondays), RepeatChoice(frequency: .weekly, end: .count(4)))
        XCTAssertEqual(own(.weekly, .count(6), days: [mondays[3]]), .off)
        XCTAssertEqual(own(.weekly, .count(6), days: [day(2, 1), day(2, 8)] + mondays), RepeatChoice(frequency: .weekly, end: .count(6)), "from the first one on")
        XCTAssertEqual(own(.weekly, .until(day(3, 8)), days: mondays, shift: 1), RepeatChoice(frequency: .weekly, end: .until(day(3, 9))))
        XCTAssertEqual(own(.weekly, .until(day(3, 10)), days: mondays), RepeatChoice(frequency: .weekly, end: .until(day(3, 10))))
        XCTAssertEqual(own(.weekly, .never, days: mondays, limit: day(3, 15)), RepeatChoice(frequency: .weekly, end: .never))
        XCTAssertEqual(own(.monthly, .count(4), days: [day(4, 1), day(5, 1)]), RepeatChoice(frequency: .monthly, end: .count(2)))
        XCTAssertEqual(own(.monthly, .until(day(5, 31)), days: [day(4, 1), day(5, 1)]), RepeatChoice(frequency: .monthly, end: .until(day(5, 31))))
        XCTAssertEqual(own(.yearly, .never, days: [day(2, 1, 2028), day(2, 1, 2029)]), RepeatChoice(frequency: .yearly, end: .never), "as far as was read")
    }

    /// An occurrence that is not there (deleted, or changed on its own) or a repeat the sheet does not have: none (DT-6).
    func testNoRepeatOfItsOwn() {
        let all = (2..<6).map { day(2, 1).adding(days: 7 * $0) }
        XCTAssertNil(own(.weekly, .count(6), days: [all[0], all[1], all[3]]), "a gap")
        XCTAssertNil(own(.weekly, .count(6), days: Array(all.dropLast())), "the last one is not there")
        XCTAssertNil(own(.weekly, .until(day(3, 8)), days: Array(all.dropLast())), "nor here")
        XCTAssertNil(own(.weekly, .never, days: all), "a series without an end that ends")
        XCTAssertNil(own(.weekly, .count(6), days: mondaysAndMore), "days that are not a step apart")
        XCTAssertNil(own(.weekly, .count(6), days: all) { rules in
            rules = [EKRecurrenceRule(recurrenceWith: .weekly, interval: 1, daysOfTheWeek: [EKRecurrenceDayOfWeek(.monday), EKRecurrenceDayOfWeek(.wednesday)],
                                      daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: nil)]
        }, "カスタム")
        XCTAssertNil(own(.monthly, .count(5), days: [day(2, 28), day(3, 31), day(4, 30)], first: day(1, 31)), "a shorter month's last day")
    }

    private var mondaysAndMore: [DayKey] { [day(2, 15), day(2, 22), day(3, 2), day(3, 8)] }

    // MARK: - The saves

    /// Records the writer's calls and the title at each; throws at the n-th of them.
    private final class FakeWriter: RepeatSplitWriting {
        var calls: [String] = []
        var titles: [String?] = []
        var allDay: [Bool] = []
        var throwsAt: Int?

        private func note(_ call: String) throws {
            calls.append(call)
            if throwsAt == calls.count { throw NSError(domain: EKErrorDomain, code: 4) }
        }

        func save(_ event: EKEvent, span: EKSpan, commit: Bool) throws {
            titles.append(event.title)
            allDay.append(event.isAllDay)
            try note("save \(span == .thisEvent ? "this" : "future") commit=\(commit)")
        }

        func commit() throws { try note("commit") }
        func reset() { calls.append("reset") }
    }

    private func timed() -> (EKEvent, EventDraft) {
        let store = EKEventStore(), event = EKEvent(eventStore: store)
        event.calendar = EKCalendar(for: .event, eventStore: store)
        event.title = "Meeting"
        event.startDate = day(2, 15).startOfDay().addingTimeInterval(36_000)
        event.endDate = event.startDate.addingTimeInterval(3_600)
        return (event, EventDraft(title: "Meeting", allDay: true, start: day(2, 15).startOfDay(), end: day(2, 16).startOfDay(), calendarId: "a"))
    }

    /// 「この回だけ」: first the title alone (still timed), then the draft (DT-1), its title without the mark (DT-7), one commit.
    func testOneOccurrenceIsTakenOutFirst() throws {
        let (event, draft) = timed(), writer = FakeWriter()
        try EventKitService.takeOutThenWrite(event, draft: draft, writer: writer)
        XCTAssertEqual(writer.calls, ["save this commit=false", "save this commit=false", "commit"])
        XCTAssertEqual(writer.allDay, [false, true], "it turns only after it was taken out")
        XCTAssertNotEqual(writer.titles[0], "Meeting", "a change, so that EventKit takes it out")
        XCTAssertEqual(writer.titles[1], "Meeting")
        XCTAssertEqual(event.title, "Meeting")
        for step in 1...3 {
            let (event, draft) = timed(), writer = FakeWriter()
            writer.throwsAt = step
            XCTAssertThrowsError(try EventKitService.takeOutThenWrite(event, draft: draft, writer: writer))
            XCTAssertEqual(writer.calls.filter { $0 == "reset" }.count, 1, "step \(step): what was saved before it is dropped (DT-4)")
            XCTAssertEqual(writer.calls.last, "reset")
        }
    }

    /// 「以降すべて」: committed only when it is as it was asked (DT-3), else taken back.
    func testTheLaterOnesAreCommittedOnlyWhenRight() throws {
        for right in [true, false] {
            let (event, draft) = timed(), writer = FakeWriter()
            XCTAssertEqual(try EventKitService.saveAsAsked(event, draft: draft, writer: writer) {
                XCTAssertEqual(writer.calls, ["save future commit=false"], "looked at before anything is committed")
                return right
            }, right)
            XCTAssertEqual(writer.calls, ["save future commit=false", right ? "commit" : "reset"])
        }
        for step in 1...2 {
            let (event, draft) = timed(), writer = FakeWriter()
            writer.throwsAt = step
            XCTAssertThrowsError(try EventKitService.saveAsAsked(event, draft: draft, writer: writer) { true })
            XCTAssertEqual(writer.calls.filter { $0 == "reset" }.count, 1, "step \(step)")
        }
    }

    // MARK: - The wiring

    /// `update` takes this way after its checks and before it touches the event (DT-8); plan S's new event gets the alarms (AL-6); what a
    /// reset made invalid is read anew before the refusal is told.
    func testTheWiring() throws {
        let service = try Self.flatCode("EventKitService.swift"), turn = try Self.flatCode("EventDayTurn.swift")
        let update = try Self.block(after: "func update(eventId: String, with draft: EventDraft, span: EventSpan) throws {", in: service)
        let call = try XCTUnwrap(update.range(of: "if try turnWrite(k: event, draft: draft, span: span, was: now.shown) { return }"), update)
        XCTAssertLessThan(try XCTUnwrap(update.range(of: "EventRepeat.writeProblem(")).upperBound, call.lowerBound)
        XCTAssertLessThan(call.upperBound, try XCTUnwrap(update.range(of: "Self.apply(draft, to: event")).lowerBound)
        let split = try Self.block(after: "private func splitWrite(k: EKEvent, master: EKEvent?, draft: EventDraft, span: EventSpan, was: RepeatShown) throws {", in: service)
        XCTAssertTrue(split.contains("rule: parts.new, store: store) if let alarms = draft.turnedAlarms { newEvent.alarms = alarms }"), split)

        let write = try Self.block(after: "func turnWrite(k: EKEvent, draft: EventDraft, span: EventSpan, was: RepeatShown) throws -> Bool {", in: turn)
        XCTAssertTrue(write.contains("forgetFetched() onStoreReset?() _ = find(id: id, near: start) }"), write)
        XCTAssertEqual(write.components(separatedBy: " readAnew()").count - 1, 3, "its head, after a throw, and before plan S or the refusal: \(write)")
        let anew = try XCTUnwrap(write.range(of: "return true } readAnew() guard split.repeatEdit != .keep else {"), write)
        XCTAssertLessThan(anew.upperBound, try XCTUnwrap(write.range(of: "throw EventWriteError.repeatFutureBlocked }")).lowerBound)
        XCTAssertLessThan(anew.upperBound, try XCTUnwrap(write.range(of: "try update(eventId: id, with: split, span: span)")).lowerBound)
        XCTAssertFalse(turn.contains("commit: true"), "every save waits for the one commit")

        // The rule and the kind of the series come from one of its occurrences: a changed one that is opened still says the old calendar (DT-14).
        let later = try Self.block(after: Self.turnLaterHead, in: turn)
        XCTAssertTrue(later.contains("let one = before.first { $0.series == opened.series && !$0.changed } let series = one.flatMap { store.calendarItem(withIdentifier: $0.item) as? EKEvent } ?? seriesItem(of: k)"), later)
        XCTAssertTrue(later.contains("let later = EventDayTurn.hasEarlier(opened, start: series?.startDate, before: before, device: device)"), later)
    }

    /// The alarms EventKit gives with the turn go to plan S's new event with all they hold (a place too), made anew by the one function
    /// that makes any (`newAlarms`, AL-5). An event the turn left without one gives an empty list, not nil: the new event must not keep
    /// those from before the turn. No other source that uses EventKit makes an alarm or hands one on.
    func testTheTurnedAlarmsAreMadeAnew() throws {
        let later = try Self.block(after: Self.turnLaterHead, in: try Self.flatCode("EventDayTurn.swift"))
        XCTAssertTrue(later.contains("split.turnedAlarms = Self.newAlarms(like: k.alarms ?? [])"), later)

        let files = try XCTUnwrap(FileManager.default.enumerator(at: Self.sources, includingPropertiesForKeys: nil)?.allObjects as? [URL])
        var handed: [String] = [], made: [String] = [], read = 0
        for file in files where file.pathExtension == "swift" {
            let code = try Self.flatCode(of: file)
            guard code.contains("import EventKit") else { continue }
            read += 1
            let words = code.split(separator: " ")
            for (word, next) in zip(words, words.dropFirst()) where word.hasSuffix("larms") && next == "=" { handed.append(String(word)) }
            made += words.filter { $0.contains("EKAlarm(") || $0.contains("ddAlarm(") }.map { _ in file.lastPathComponent }
        }
        XCTAssertGreaterThanOrEqual(read, 9, "the sources that use EventKit were read")
        XCTAssertEqual(handed.sorted(), ["alarms", "copy.alarms", "newEvent.alarms", "split.turnedAlarms"])
        XCTAssertEqual(made, ["EventKitService.swift", "EventKitService.swift"], "one with a date, one with an offset, both in newAlarms")
    }

    func testTheRefusalsWords() {
        XCTAssertEqual(EventWriteError.repeatFutureBlocked.errorDescription, L.text("event.error.repeatFutureBlocked"))
    }

    private static let turnLaterHead = "private func turnLater(_ k: EKEvent, draft: EventDraft, start: Date) throws -> EventDraft? {"
    private static let sources = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("Sources")

    private static func flatCode(_ file: String) throws -> String {
        try flatCode(of: sources.appendingPathComponent("TegakiCalendar/Calendar/" + file))
    }

    private static func flatCode(of url: URL) throws -> String {
        String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8))).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func block(after head: String, in code: String) throws -> String {
        let from = try XCTUnwrap(code.range(of: head), head).upperBound
        var depth = 1, index = from
        while index < code.endIndex, depth > 0 {
            if code[index] == "{" { depth += 1 } else if code[index] == "}" { depth -= 1 }
            index = code.index(after: index)
        }
        return String(code[from..<index])
    }
}
