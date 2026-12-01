// KitChecks: the arithmetic of moving an event with a finger, 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.4–§3.6, §5.4; 0i-4, 0i-5,
// 0i-9, 0i-50, 0i-54; section "event drag (1.5)"). main.swift calls `runEventDragChecks()` right after
// `runCompatSpan143Checks()`; it uses main.swift's `section`, `check`, `checkEqual`, `passed`, `failures`, `tokyo`, `date` and
// `october`, SpanChecks.swift's `SpanFixtures` and WeekMemoChecks.swift's `WeekMemoFixtures`.
//
// `EventDrag` (TegakiKit/Sources/Layout/EventDrag.swift, role K) is pure, so every row of §5.4 and the mutations MK1–MK6 of
// §5.8 are checked here with `swift run KitChecks` on a Mac, before CI. The expectations are worked out apart from the code
// under test:
// - times in Tokyo from main.swift's `october` (Foundation's calendar): Monday 2026-10-05 is the week's Monday (its week runs to
//   Sunday 10-11; the Sunday-start week holding it is 10-04 … 10-10);
// - the DST days as UTC instants written out by hand, never through `Calendar.date(from:)` of a wall time that does not exist
//   or exists twice: Europe/Berlin 2027-03-28 (CET +1 until 01:00Z, then CEST +2; 23 hours) and 2027-10-31 (CEST until 01:00Z,
//   then CET; 25 hours), America/New_York 2027-03-14 (EST −5 until 07:00Z, then EDT −4; 23 hours) and 2027-11-07 (EDT until
//   06:00Z, then EST; 25 hours). A wall-clock minute inside a DST gap is the gap's end (2:00 … 2:59 → 3:00; EventDrag's
//   `wallClock`, recorded in K's first report), so a drag never jumps back. The fixture's own checks read the offsets back from
//   Foundation, so a change of the time-zone data shows there first;
// - columns and minutes as literals (the week's columns start at 64 + k × 1336 ÷ 7, an hour is 80 lu on the week and 100 lu on
//   the day), the joined windows' page ids and days written out.
// Where an answer must agree with the 1.4.4 path the screen keeps (the column `eventRange(for:)` uses, a window of one page,
// `SpanLayout.eventTarget(at:)`), it is compared with that path over a sweep. Zones whose rules may still change (Lord Howe's
// half-hour step, Santiago's gap at midnight) only feed the invariants (monotonic, inside the day, the length kept), which hold
// whatever the time-zone data says.
import Foundation
import CoreGraphics
import Layout

// MARK: - Fixtures

/// Tokyo, October 2026: day `n` at h:mi plus `seconds` (main.swift's `october`; `tk(5, 24, 0)` is 24:00 of Monday 10-05, that
/// is Tuesday's 0:00).
private func tk(_ n: Int, _ h: Int, _ mi: Int, _ seconds: TimeInterval = 0) -> Date {
    october(n, h, mi).addingTimeInterval(seconds)
}

/// The day key of October `n` 2026 (1 … 31).
private func oct(_ n: Int) -> DayKey {
    DayKey(year: 2026, month: 10, day: n)
}

private let utcCalendar: Calendar = {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "UTC")!
    return c
}()

/// A UTC instant.
private func utc(_ y: Int, _ mo: Int, _ d: Int, _ h: Int, _ mi: Int, _ s: Int = 0) -> Date {
    utcCalendar.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi, second: s))!
}

/// A Gregorian calendar in the time zone `id`.
private func zoned(_ id: String) -> Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: id)!
    return c
}

private let berlin = zoned("Europe/Berlin")
private let newYork = zoned("America/New_York")

/// "HH:mm" of `date` on `calendar`'s wall clock (Foundation's reading, for the fixture's own checks).
private func wall(_ date: Date, _ calendar: Calendar) -> String {
    let c = calendar.dateComponents([.hour, .minute], from: date)
    return String(format: "%02ld:%02ld", c.hour ?? -1, c.minute ?? -1)
}

/// A start and an end, printed in UTC with milliseconds when a check fails.
private struct DragTimes: Equatable, CustomStringConvertible {
    let start: Date
    let end: Date

    var description: String { "\(DragTimes.formatter.string(from: start)) – \(DragTimes.formatter.string(from: end))" }

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS'Z'"
        return f
    }()
}

private func expectTimes(_ actual: (start: Date, end: Date)?, _ expected: (Date, Date)?, _ message: String) {
    checkEqual(actual.map { DragTimes(start: $0.start, end: $0.end) }, expected.map { DragTimes(start: $0.0, end: $0.1) }, "event drag: " + message)
}

private func movedRow(_ label: String, _ start: Date, _ end: Date, to day: DayKey, by delta: Double, _ expected: (Date, Date)?,
                      _ calendar: Calendar = tokyo) {
    expectTimes(EventDrag.moved(start: start, end: end, toDay: day, deltaMinutes: delta, calendar: calendar), expected, "moved " + label)
}

private func resizedRow(_ label: String, _ start: Date, _ end: Date, _ edge: EventDrag.Edge, by delta: Double, _ expected: (Date, Date)?,
                        _ calendar: Calendar = tokyo) {
    expectTimes(EventDrag.resized(start: start, end: end, edge: edge, deltaMinutes: delta, calendar: calendar), expected, "resized " + label)
}

private func draftRow(_ label: String, _ day: DayKey, press: Double, finger: Double?, _ expected: (Date, Date), _ calendar: Calendar = tokyo) {
    expectTimes(EventDrag.draft(day: day, pressMinute: press, fingerMinute: finger, calendar: calendar), expected, "draft " + label)
}

private func liftableRow(_ label: String, _ start: Date, _ end: Date, allDay: Bool = false, _ expected: EventDrag.Liftable, _ calendar: Calendar = tokyo) {
    checkEqual(EventDrag.liftable(start: start, end: end, allDay: allDay, calendar: calendar), expected, "event drag: liftable " + label)
}

/// `n` × 15 minutes rounded from `delta` (halves away from zero), worked out with Swift's own rounding, not `EventDrag`'s.
private func quarterSteps(_ delta: Double) -> Int {
    Int((delta / 15).rounded(.toNearestOrAwayFromZero)) * 15
}

/// The pages and windows of the `day` / `minute` / `target` checks.
private enum DragPages {
    static let now = october(7, 12)

    /// The first days of three weeks around Monday 10-05 (Monday start) and Sunday 10-04 (Sunday start).
    static func firstDays(_ weekStart: WeekStart) -> [DayKey] {
        weekStart == .monday ? [DayKey(year: 2026, month: 9, day: 28), oct(5), oct(12)] : [DayKey(year: 2026, month: 9, day: 27), oct(4), oct(11)]
    }

    /// The joined week window of three pages with the week memo (the app's week since 1.3).
    static func weekWindow(_ weekStart: WeekStart) -> SpanLayout {
        SpanFixtures.window(WeekMemoFixtures.memoPages(firstDays(weekStart), weekStart: weekStart), plan: SpanFixtures.plan(.week, weekStart))
    }

    /// The joined day window of Monday 10-05, Tuesday 10-06 and Wednesday 10-07.
    static func dayWindow() -> SpanLayout {
        SpanFixtures.window(SpanFixtures.dayPages([oct(5), oct(6), oct(7)], events: [], now: now), plan: SpanFixtures.plan(.day))
    }

    static func monthPage() -> MonthPageLayout {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now, calendar: tokyo, weekStart: .monday))
    }

    static func yearPage() -> YearPageLayout {
        YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now, calendar: tokyo))
    }
}

// MARK: - The section

func runEventDragChecks() {
    section("event drag (1.5)")
    let start = passed + failures.count
    eventDragFixtureChecks()
    eventDragConstantChecks()
    eventDragSnapChecks()
    eventDragLiftableChecks()
    eventDragMovedChecks()
    eventDragMovedDSTChecks()
    eventDragResizedChecks()
    eventDragDraftChecks()
    eventDragDSTSweepChecks()
    eventDragDayMinuteChecks()
    eventDragTargetChecks()
    eventDragFingerChecks()
    eventDragSlopChecks()
    eventDragAutoScrollChecks()
    print("   \(passed + failures.count - start) checks in this section")
}

// MARK: - The fixture's own checks (Foundation reads the literals back)

private func eventDragFixtureChecks() {
    checkEqual(oct(5).weekday, 1, "event drag: fixture: 2026-10-05 is a Monday")
    checkEqual(oct(4).weekday, 0, "event drag: fixture: 2026-10-04 is a Sunday")
    checkEqual(wall(tk(5, 10, 7), tokyo), "10:07", "event drag: fixture: tk(5, 10, 7) is 10:07 in Tokyo")
    checkEqual(tk(5, 24, 0), tk(6, 0, 0), "event drag: fixture: 24:00 of 10-05 is 0:00 of 10-06")

    // The offsets around each change (seconds from GMT), as Foundation's time-zone data has them.
    let offsets: [(String, Calendar, Date, Int)] = [
        ("Berlin 2027-03-28 00:59Z is CET", berlin, utc(2027, 3, 28, 0, 59), 3600),
        ("Berlin 2027-03-28 01:00Z is CEST", berlin, utc(2027, 3, 28, 1, 0), 7200),
        ("Berlin 2027-10-31 00:59Z is CEST", berlin, utc(2027, 10, 31, 0, 59), 7200),
        ("Berlin 2027-10-31 01:00Z is CET", berlin, utc(2027, 10, 31, 1, 0), 3600),
        ("New York 2027-03-14 06:59Z is EST", newYork, utc(2027, 3, 14, 6, 59), -18000),
        ("New York 2027-03-14 07:00Z is EDT", newYork, utc(2027, 3, 14, 7, 0), -14400),
        ("New York 2027-11-07 05:59Z is EDT", newYork, utc(2027, 11, 7, 5, 59), -14400),
        ("New York 2027-11-07 06:00Z is EST", newYork, utc(2027, 11, 7, 6, 0), -18000),
    ]
    for (label, calendar, instant, seconds) in offsets {
        checkEqual(calendar.timeZone.secondsFromGMT(for: instant), seconds, "event drag: fixture: \(label)")
    }
    let walls: [(Date, Calendar, String)] = [
        (utc(2027, 3, 28, 0, 30), berlin, "01:30"), (utc(2027, 3, 28, 1, 30), berlin, "03:30"), (utc(2027, 3, 28, 1, 0), berlin, "03:00"),
        (utc(2027, 3, 27, 23, 0), berlin, "00:00"), (utc(2027, 3, 28, 22, 0), berlin, "00:00"),
        (utc(2027, 3, 14, 6, 30), newYork, "01:30"), (utc(2027, 3, 14, 7, 30), newYork, "03:30"), (utc(2027, 3, 14, 7, 0), newYork, "03:00"),
        (utc(2027, 3, 14, 5, 0), newYork, "00:00"), (utc(2027, 3, 15, 4, 0), newYork, "00:00"),
        (utc(2027, 10, 30, 22, 0), berlin, "00:00"), (utc(2027, 10, 31, 23, 0), berlin, "00:00"), (utc(2027, 10, 31, 2, 0), berlin, "03:00"),
        (utc(2027, 11, 7, 4, 0), newYork, "00:00"), (utc(2027, 11, 8, 5, 0), newYork, "00:00"), (utc(2027, 11, 7, 7, 0), newYork, "02:00"),
    ]
    for (instant, calendar, text) in walls {
        checkEqual(wall(instant, calendar), text, "event drag: fixture: \(instant) is \(text) in \(calendar.timeZone.identifier)")
    }
}

// MARK: - Constants (§2.1; K's first report)

private func eventDragConstantChecks() {
    checkEqual(EventDrag.snapMinutes, 15, "event drag: a move and a handle round their difference to 15 minutes (0i-54)")
    checkEqual(EventDrag.minimumMinutes, 15, "event drag: the shortest event a handle or the draft box leaves is 15 minutes")
    checkEqual(EventDrag.edgeBand, 44, "event drag: the auto scroll's edge band is 44 pt (0i-50)")
    checkEqual(EventDrag.autoScrollMaxSpeed, 600, "event drag: the auto scroll's top speed is 600 pt/s (provisional; K's first report)")
}

// MARK: - snappedDelta (0i-54)

private func eventDragSnapChecks() {
    let rows: [(Double, Int)] = [
        (0, 0), (-0.0, 0), (1, 0), (3, 0), (-3, 0), (7.4, 0), (-7.4, 0), (7.499_999, 0), (-7.499_999, 0),
        (7.5, 15), (-7.5, -15), (14.999_999_999_9, 15), (15, 15), (-15, -15), (15.000_000_000_1, 15), (0.1 + 0.2, 0),
        (22.4, 15), (22.5, 30), (-22.5, -30), (37, 30), (-37, -30), (52.5, 60), (60, 60), (-60, -60),
        (1440, 1440), (-1440, -1440), (5760, 5760), (5767.4, 5760), (10_000, 5760), (-10_000, -5760), (1e300, 5760), (-1e300, -5760),
        (Double.greatestFiniteMagnitude, 5760), (-Double.greatestFiniteMagnitude, -5760),
        (Double.nan, 0), (Double.infinity, 0), (-Double.infinity, 0),
    ]
    for (delta, snapped) in rows {
        checkEqual(EventDrag.snappedDelta(delta), snapped,
                   "event drag: snappedDelta(\(delta)) is \(snapped) (the nearest 15, halves away from zero; at most four days; 0 when not finite)")
    }

    // Every quarter minute from −4 days to +4 days: Swift's own rounding of the difference, odd in the sign, monotonic.
    var miss: Double?
    var last = Int.min
    for q in -23_040...23_040 {
        let m = Double(q) / 4
        let s = EventDrag.snappedDelta(m)
        if s != quarterSteps(m) || EventDrag.snappedDelta(-m) != -s || s < last {
            miss = m
            break
        }
        last = s
    }
    check(miss == nil, "event drag: snappedDelta of every quarter minute within four days is the difference rounded to 15 (first miss \(miss.map { "\($0)" } ?? "none"))")
}

// MARK: - liftable (§3.4, §3.9)

private func eventDragLiftableChecks() {
    liftableRow("of an all-day event is .allDay", tk(5, 0, 0), tk(6, 0, 0), allDay: true, .allDay)
    liftableRow("of an all-day event of three days is .allDay", tk(5, 0, 0), tk(8, 0, 0), allDay: true, .allDay)
    liftableRow("of an all-day event of zero length is .allDay first", tk(5, 10, 0), tk(5, 10, 0), allDay: true, .allDay)
    liftableRow("of an all-day flag on 10:00–11:00 is .allDay", tk(5, 10, 0), tk(5, 11, 0), allDay: true, .allDay)
    liftableRow("of 9:00–10:00 is .yes", tk(5, 9, 0), tk(5, 10, 0), .yes)
    liftableRow("of 10:07–11:07 is .yes", tk(5, 10, 7), tk(5, 11, 7), .yes)
    liftableRow("of 23:00–24:00 is .yes: one day, the end − 1 s is 23:59:59 (MK3)", tk(5, 23, 0), tk(5, 24, 0), .yes)
    liftableRow("of Sunday 23:00–24:00 (the week's last day) is .yes", tk(11, 23, 0), tk(11, 24, 0), .yes)
    liftableRow("of 23:59:59–24:00 is .yes", tk(5, 23, 59, 59), tk(5, 24, 0), .yes)
    liftableRow("of 0:00–0:00.5 is .yes", tk(5, 0, 0), tk(5, 0, 0, 0.5), .yes)
    liftableRow("of 0:00–24:00, 24 hours exactly on one day, is .yes", tk(5, 0, 0), tk(5, 24, 0), .yes)
    liftableRow("of 23:00 to 1:00 of the next day is .multiDay", tk(5, 23, 0), tk(5, 25, 0), .multiDay)
    liftableRow("of 23:59:59 to 24:00:01 is .multiDay", tk(5, 23, 59, 59), tk(5, 24, 0, 1), .multiDay)
    liftableRow("of 10:00 to 10:00 of the next day, 24 hours exactly over two days, is .multiDay", tk(5, 10, 0), tk(6, 10, 0), .multiDay)
    liftableRow("of 0:00 to 24:00:01, longer than 24 hours, is .multiDay", tk(5, 0, 0), tk(5, 24, 0, 1), .multiDay)
    liftableRow("of 10:00 to 11:00 of the next day (25 hours) is .multiDay", tk(5, 10, 0), tk(6, 11, 0), .multiDay)
    liftableRow("of three days is .multiDay", tk(5, 10, 0), tk(8, 10, 0), .multiDay)
    liftableRow("of 10:00–10:00, zero length, is .zeroLength (MK6)", tk(5, 10, 0), tk(5, 10, 0), .zeroLength)
    liftableRow("of 0:00–0:00, zero length at midnight, is .zeroLength (not .multiDay)", tk(5, 0, 0), tk(5, 0, 0), .zeroLength)
    liftableRow("of 24:00–24:00 is .zeroLength", tk(5, 24, 0), tk(5, 24, 0), .zeroLength)
    liftableRow("of 11:00–10:00, inverted, is .zeroLength", tk(5, 11, 0), tk(5, 10, 0), .zeroLength)
    liftableRow("of 10:00 to 9:00 of the day before, inverted over two days, is .zeroLength", tk(5, 10, 0), tk(4, 9, 0), .zeroLength)

    // DST days: the length in real time and the day by the calendar.
    liftableRow("of Berlin 2027-03-28 0:00–24:00 (23 hours) is .yes", utc(2027, 3, 27, 23, 0), utc(2027, 3, 28, 22, 0), .yes, berlin)
    liftableRow("of Berlin 2027-03-28 1:30 CET – 3:30 CEST (one real hour) is .yes", utc(2027, 3, 28, 0, 30), utc(2027, 3, 28, 1, 30), .yes, berlin)
    liftableRow("of Berlin 2027-10-31 0:00–24:00 (25 hours) is .multiDay", utc(2027, 10, 30, 22, 0), utc(2027, 10, 31, 23, 0), .multiDay, berlin)
    liftableRow("of Berlin 2027-10-31 1:00–24:00 (24 hours on one day) is .yes", utc(2027, 10, 30, 23, 0), utc(2027, 10, 31, 23, 0), .yes, berlin)
    liftableRow("of New York 2027-03-14 0:00–24:00 (23 hours) is .yes", utc(2027, 3, 14, 5, 0), utc(2027, 3, 15, 4, 0), .yes, newYork)
    liftableRow("of New York 2027-11-07 0:00–24:00 (25 hours) is .multiDay", utc(2027, 11, 7, 4, 0), utc(2027, 11, 8, 5, 0), .multiDay, newYork)
    // The calendar decides the day: Tokyo 12:00–15:00 of 10-05 is New York 23:00 of 10-04 to 2:00 of 10-05.
    liftableRow("of Tokyo 10-05 12:00–15:00 read in New York (23:00 to 2:00) is .multiDay", tk(5, 12, 0), tk(5, 15, 0), .multiDay, newYork)
    liftableRow("of Tokyo 10-05 12:00–15:00 read in Tokyo is .yes", tk(5, 12, 0), tk(5, 15, 0), .yes)
}

// MARK: - moved (§3.4, 0i-5, 0i-54)

private func eventDragMovedChecks() {
    let mon = oct(5), tue = oct(6), wed = oct(7), sun = oct(4)

    // §5.4's rows.
    movedRow("9:00–10:00 by +37 is 9:30–10:30 (the difference rounds to 30; MK1)", tk(5, 9, 0), tk(5, 10, 0), to: mon, by: 37, (tk(5, 9, 30), tk(5, 10, 30)))
    movedRow("10:07–11:07 by +3 is nil: nothing moved, nothing is written (E-2; MK5)", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 3, nil)
    movedRow("10:07–11:07 by +15 is 10:22–11:22 (the minute's remainder is kept; MK5)", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 15, (tk(5, 10, 22), tk(5, 11, 22)))
    movedRow("10:07–11:07 from Monday to Tuesday by 0 is Tuesday 10:07–11:07", tk(5, 10, 7), tk(5, 11, 7), to: tue, by: 0, (tk(6, 10, 7), tk(6, 11, 7)))
    movedRow("10:00–11:00 by +7 on the same day is nil", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: 7, nil)
    for delta in [7.5, 15, 30, 60, 600] {
        movedRow("23:30–24:00 pushed down by +\(delta) stays where it is (never past 24:00): nil (MK2)", tk(5, 23, 30), tk(5, 24, 0), to: mon, by: delta, nil)
    }
    movedRow("0:10–0:20 (10 minutes) by −15 is 0:00–0:10 (the length stays 10 minutes)", tk(5, 0, 10), tk(5, 0, 20), to: mon, by: -15, (tk(5, 0, 0), tk(5, 0, 10)))
    movedRow("10:00–11:00 from Monday to Wednesday by 0 keeps the time", tk(5, 10, 0), tk(5, 11, 0), to: wed, by: 0, (tk(7, 10, 0), tk(7, 11, 0)))
    for delta in [Double.nan, .infinity, -.infinity] {
        movedRow("10:00–11:00 by \(delta) is nil", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta, nil)
        movedRow("10:00–11:00 to Tuesday by \(delta) is nil", tk(5, 10, 0), tk(5, 11, 0), to: tue, by: delta, nil)
    }

    // The remainder off the 15-minute grid (10:07, 10:50, an imported 10:35–11:12 train): only the difference is rounded.
    movedRow("10:07–11:07 by −3 is nil", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: -3, nil)
    movedRow("10:07–11:07 by +7.4 is nil", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 7.4, nil)
    movedRow("10:07–11:07 by −7.4 is nil", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: -7.4, nil)
    movedRow("10:07–11:07 by +7.5 is 10:22–11:22 (a half goes away from zero)", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 7.5, (tk(5, 10, 22), tk(5, 11, 22)))
    movedRow("10:07–11:07 by −7.5 is 9:52–10:52", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: -7.5, (tk(5, 9, 52), tk(5, 10, 52)))
    movedRow("10:07–11:07 by +22.5 is 10:37–11:37", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 22.5, (tk(5, 10, 37), tk(5, 11, 37)))
    movedRow("10:07–11:07 by −22.5 is 9:37–10:37", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: -22.5, (tk(5, 9, 37), tk(5, 10, 37)))
    movedRow("10:07–11:07 by +37 is 10:37–11:37 (not 10:30 nor 10:45; MK5)", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 37, (tk(5, 10, 37), tk(5, 11, 37)))
    movedRow("10:07–11:07 by −37 is 9:37–10:37", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: -37, (tk(5, 9, 37), tk(5, 10, 37)))
    movedRow("10:07–11:07 by +60 is 11:07–12:07", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: 60, (tk(5, 11, 7), tk(5, 12, 7)))
    movedRow("10:07–11:07 to Tuesday by +3 only changes the day", tk(5, 10, 7), tk(5, 11, 7), to: tue, by: 3, (tk(6, 10, 7), tk(6, 11, 7)))
    movedRow("10:07–11:07 to Tuesday by −7.4 only changes the day", tk(5, 10, 7), tk(5, 11, 7), to: tue, by: -7.4, (tk(6, 10, 7), tk(6, 11, 7)))
    movedRow("10:07–11:07 to Tuesday by +15 is Tuesday 10:22–11:22", tk(5, 10, 7), tk(5, 11, 7), to: tue, by: 15, (tk(6, 10, 22), tk(6, 11, 22)))
    movedRow("10:07–11:07 to the Sunday before by −60 is Sunday 9:07–10:07", tk(5, 10, 7), tk(5, 11, 7), to: sun, by: -60, (tk(4, 9, 7), tk(4, 10, 7)))
    movedRow("the 10:35–11:12 train by +3 is nil", tk(5, 10, 35), tk(5, 11, 12), to: mon, by: 3, nil)
    movedRow("the 10:35–11:12 train by +1.9 is nil", tk(5, 10, 35), tk(5, 11, 12), to: mon, by: 1.9, nil)
    movedRow("the 10:35–11:12 train by −8 is 10:20–10:57", tk(5, 10, 35), tk(5, 11, 12), to: mon, by: -8, (tk(5, 10, 20), tk(5, 10, 57)))
    movedRow("the 10:35–11:12 train by +8 is 10:50–11:27", tk(5, 10, 35), tk(5, 11, 12), to: mon, by: 8, (tk(5, 10, 50), tk(5, 11, 27)))
    movedRow("10:50–11:20 by −3 is nil", tk(5, 10, 50), tk(5, 11, 20), to: mon, by: -3, nil)

    // Kept in the day's 0:00–24:00: an end past 24:00 moves the start up (a drop over the memo ends at 24:00).
    for delta in [30.0, 45, 60, 90] {
        movedRow("22:00–23:30 by +\(delta) is 22:30–24:00 (MK2)", tk(5, 22, 0), tk(5, 23, 30), to: mon, by: delta, (tk(5, 22, 30), tk(5, 24, 0)))
    }
    for delta in [780.0, 840, 1e300] {
        movedRow("10:00–11:00 by +\(delta) is 23:00–24:00", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta, (tk(5, 23, 0), tk(5, 24, 0)))
    }
    for delta in [-600.0, -615, -1e300] {
        movedRow("10:00–11:00 by \(delta) is 0:00–1:00", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta, (tk(5, 0, 0), tk(5, 1, 0)))
    }
    movedRow("23:50–23:55 (5 minutes) by +15 is 23:55–24:00", tk(5, 23, 50), tk(5, 23, 55), to: mon, by: 15, (tk(5, 23, 55), tk(5, 24, 0)))
    movedRow("0:00–0:10 by −15 is nil (already at 0:00)", tk(5, 0, 0), tk(5, 0, 10), to: mon, by: -15, nil)
    movedRow("0:00–1:00 by −15 is nil", tk(5, 0, 0), tk(5, 1, 0), to: mon, by: -15, nil)
    movedRow("23:30–24:00 to Tuesday by 0 is Tuesday 23:30–24:00", tk(5, 23, 30), tk(5, 24, 0), to: tue, by: 0, (tk(6, 23, 30), tk(6, 24, 0)))
    movedRow("23:30–24:00 to Tuesday by +15 is Tuesday 23:30–24:00 (kept in the day, another day)", tk(5, 23, 30), tk(5, 24, 0), to: tue, by: 15, (tk(6, 23, 30), tk(6, 24, 0)))
    movedRow("0:00–24:00 to Tuesday by 0 is Tuesday 0:00–24:00", tk(5, 0, 0), tk(5, 24, 0), to: tue, by: 0, (tk(6, 0, 0), tk(6, 24, 0)))
    movedRow("0:00–24:00 by +60 is nil", tk(5, 0, 0), tk(5, 24, 0), to: mon, by: 60, nil)
    movedRow("0:00–24:00 by −60 is nil", tk(5, 0, 0), tk(5, 24, 0), to: mon, by: -60, nil)
    movedRow("0:00–24:00 to Wednesday by −60 is Wednesday 0:00–24:00", tk(5, 0, 0), tk(5, 24, 0), to: wed, by: -60, (tk(7, 0, 0), tk(7, 24, 0)))

    // The start's seconds stay (imported events).
    movedRow("10:07:30–11:07:30 to Tuesday by +15 is Tuesday 10:22:30–11:22:30", tk(5, 10, 7, 30), tk(5, 11, 7, 30), to: tue, by: 15, (tk(6, 10, 22, 30), tk(6, 11, 22, 30)))
    movedRow("10:07:30.25–10:37:30.25 by −15 is 9:52:30.25–10:22:30.25", tk(5, 10, 7, 30.25), tk(5, 10, 37, 30.25), to: mon, by: -15, (tk(5, 9, 52, 30.25), tk(5, 10, 22, 30.25)))

    // Not liftable as a timed event, and a day that is no date: nil (E-8).
    movedRow("10:00–10:00 (zero length) to Tuesday is nil", tk(5, 10, 0), tk(5, 10, 0), to: tue, by: 0, nil)
    movedRow("11:00–10:00 (inverted) by +60 is nil", tk(5, 11, 0), tk(5, 10, 0), to: mon, by: 60, nil)
    movedRow("23:00 to 1:00 of the next day to Tuesday is nil", tk(5, 23, 0), tk(5, 25, 0), to: tue, by: 0, nil)
    movedRow("10:00 to 10:00 of the next day by +60 is nil", tk(5, 10, 0), tk(6, 10, 0), to: mon, by: 60, nil)
    for bad in [DayKey(year: 2026, month: 2, day: 30), DayKey(year: 2026, month: 13, day: 1), DayKey(year: 2026, month: 0, day: 10), DayKey(year: 2026, month: 10, day: 32)] {
        movedRow("10:00–11:00 to the day \(bad.year)-\(bad.month)-\(bad.day) (no date) is nil", tk(5, 10, 0), tk(5, 11, 0), to: bad, by: 0, nil)
    }

    // Across a month, a year and a leap day.
    movedRow("Saturday 10-31 23:00–24:00 to Sunday 11-01 by −60 is 11-01 22:00–23:00", tk(31, 23, 0), tk(31, 24, 0), to: DayKey(year: 2026, month: 11, day: 1), by: -60,
             (date(2026, 11, 1, 22, 0), date(2026, 11, 1, 23, 0)))
    movedRow("2026-12-31 10:00–11:00 to 2027-01-01 by 0", date(2026, 12, 31, 10, 0), date(2026, 12, 31, 11, 0), to: DayKey(year: 2027, month: 1, day: 1), by: 0,
             (date(2027, 1, 1, 10, 0), date(2027, 1, 1, 11, 0)))
    movedRow("2028-02-28 10:00–11:00 to 2028-02-29 by +30", date(2028, 2, 28, 10, 0), date(2028, 2, 28, 11, 0), to: DayKey(year: 2028, month: 2, day: 29), by: 30,
             (date(2028, 2, 29, 10, 30), date(2028, 2, 29, 11, 30)))

    // Every 2.5 minutes from −700 to +900: the start is 10:07 + the difference rounded to 15 (Swift's rounding), kept in the day.
    var miss: Double?
    for k in -280...360 {
        let delta = Double(k) * 2.5
        let startMinute = min(max(607 + quarterSteps(delta), 0), 1380)
        let expected: DragTimes? = startMinute == 607 ? nil : DragTimes(start: tk(5, 0, startMinute), end: tk(5, 1, startMinute))
        let got = EventDrag.moved(start: tk(5, 10, 7), end: tk(5, 11, 7), toDay: mon, deltaMinutes: delta, calendar: tokyo).map { DragTimes(start: $0.start, end: $0.end) }
        if got != expected {
            miss = delta
            break
        }
    }
    check(miss == nil, "event drag: moved 10:07–11:07 by every 2.5 minutes from −700 to +900 is 10:07 + the rounded difference, in the day (first miss \(miss.map { "\($0)" } ?? "none"))")

    // Every day of three weeks by 0 keeps 10:07–11:07 (the same wall clock, the length in seconds).
    let days = (0..<21).map { DayKey(year: 2026, month: 9, day: 28).adding(days: $0) }
    let wrongDay = days.first { d in
        let got = EventDrag.moved(start: tk(5, 10, 7), end: tk(5, 11, 7), toDay: d, deltaMinutes: 0, calendar: tokyo)
        if d == mon { return got != nil }
        let start = tokyo.date(from: DateComponents(year: d.year, month: d.month, day: d.day, hour: 10, minute: 7))!
        return got.map { $0.start == start && $0.end == start.addingTimeInterval(3600) } != true
    }
    check(wrongDay == nil, "event drag: moved 10:07–11:07 by 0 to each day of 09-28 … 10-18 is that day's 10:07–11:07, nil on its own day (first miss \(wrongDay.map { "\($0)" } ?? "none"))")
}

// MARK: - moved on DST days (start on the wall clock, length in seconds)

private func eventDragMovedDSTChecks() {
    // Berlin 2027-03-28: 1:30 CET – 3:30 CEST is one real hour (00:30Z–01:30Z).
    let b = DayKey(year: 2027, month: 3, day: 28)
    let bs = utc(2027, 3, 28, 0, 30), be = utc(2027, 3, 28, 1, 30)
    movedRow("Berlin 03-28 1:30–3:30 by +15 is 1:45 CET – 3:45 CEST", bs, be, to: b, by: 15, (utc(2027, 3, 28, 0, 45), utc(2027, 3, 28, 1, 45)), berlin)
    for delta in [30.0, 45, 60, 75, 90] {
        movedRow("Berlin 03-28 1:30–3:30 by +\(delta) starts at the gap's end, 3:00 CEST, one real hour long", bs, be, to: b, by: delta,
                 (utc(2027, 3, 28, 1, 0), utc(2027, 3, 28, 2, 0)), berlin)
    }
    movedRow("Berlin 03-28 1:30–3:30 by +105 is 3:15–4:15 CEST", bs, be, to: b, by: 105, (utc(2027, 3, 28, 1, 15), utc(2027, 3, 28, 2, 15)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by +120 is 3:30–4:30 CEST", bs, be, to: b, by: 120, (utc(2027, 3, 28, 1, 30), utc(2027, 3, 28, 2, 30)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by −15 is 1:15 CET – 3:15 CEST", bs, be, to: b, by: -15, (utc(2027, 3, 28, 0, 15), utc(2027, 3, 28, 1, 15)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by −60 is 0:30–1:30 CET", bs, be, to: b, by: -60, (utc(2027, 3, 27, 23, 30), utc(2027, 3, 28, 0, 30)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by −90 is 0:00–1:00 CET", bs, be, to: b, by: -90, (utc(2027, 3, 27, 23, 0), utc(2027, 3, 28, 0, 0)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by −120 is 0:00–1:00 CET (kept in the day)", bs, be, to: b, by: -120, (utc(2027, 3, 27, 23, 0), utc(2027, 3, 28, 0, 0)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by +1320 ends at 24:00 CEST: 23:00–24:00", bs, be, to: b, by: 1320, (utc(2027, 3, 28, 21, 0), utc(2027, 3, 28, 22, 0)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 by +7.4 is nil", bs, be, to: b, by: 7.4, nil, berlin)
    movedRow("Berlin 03-28 1:30–3:30 to 03-29 by 0 is 1:30–2:30 CEST (the length one real hour)", bs, be, to: b.adding(days: 1), by: 0,
             (utc(2027, 3, 28, 23, 30), utc(2027, 3, 29, 0, 30)), berlin)
    movedRow("Berlin 03-28 1:30–3:30 to 03-27 by 0 is 1:30–2:30 CET", bs, be, to: b.adding(days: -1), by: 0, (utc(2027, 3, 27, 0, 30), utc(2027, 3, 27, 1, 30)), berlin)
    movedRow("Berlin 03-27 1:30–3:30 CET (two hours) to 03-28 by 0 is 1:30 CET – 4:30 CEST", utc(2027, 3, 27, 0, 30), utc(2027, 3, 27, 2, 30), to: b, by: 0,
             (utc(2027, 3, 28, 0, 30), utc(2027, 3, 28, 2, 30)), berlin)
    movedRow("Berlin 03-27 2:30–3:30 CET to 03-28 by 0 starts at the gap's end: 3:00–4:00 CEST", utc(2027, 3, 27, 1, 30), utc(2027, 3, 27, 2, 30), to: b, by: 0,
             (utc(2027, 3, 28, 1, 0), utc(2027, 3, 28, 2, 0)), berlin)
    movedRow("Berlin 03-27 2:30–3:30 CET to 03-28 by +15 (2:45, in the gap) is 3:00–4:00 CEST", utc(2027, 3, 27, 1, 30), utc(2027, 3, 27, 2, 30), to: b, by: 15,
             (utc(2027, 3, 28, 1, 0), utc(2027, 3, 28, 2, 0)), berlin)
    movedRow("Berlin 03-27 0:00–24:00 (24 hours) onto the 23-hour 03-28 is nil", utc(2027, 3, 26, 23, 0), utc(2027, 3, 27, 23, 0), to: b, by: 0, nil, berlin)
    movedRow("Berlin 03-28 0:00–24:00 (23 hours) to 03-29 is 0:00–23:00 CEST", utc(2027, 3, 27, 23, 0), utc(2027, 3, 28, 22, 0), to: b.adding(days: 1), by: 0,
             (utc(2027, 3, 28, 22, 0), utc(2027, 3, 29, 21, 0)), berlin)
    movedRow("Berlin 03-28 0:00–24:00 by +60 is nil", utc(2027, 3, 27, 23, 0), utc(2027, 3, 28, 22, 0), to: b, by: 60, nil, berlin)

    // New York 2027-03-14: 1:30 EST – 3:30 EDT is one real hour (06:30Z–07:30Z).
    let n = DayKey(year: 2027, month: 3, day: 14)
    let ns = utc(2027, 3, 14, 6, 30), ne = utc(2027, 3, 14, 7, 30)
    movedRow("New York 03-14 1:30–3:30 by +15 is 1:45 EST – 3:45 EDT", ns, ne, to: n, by: 15, (utc(2027, 3, 14, 6, 45), utc(2027, 3, 14, 7, 45)), newYork)
    for delta in [30.0, 60, 90] {
        movedRow("New York 03-14 1:30–3:30 by +\(delta) starts at the gap's end, 3:00 EDT", ns, ne, to: n, by: delta, (utc(2027, 3, 14, 7, 0), utc(2027, 3, 14, 8, 0)), newYork)
    }
    movedRow("New York 03-14 1:30–3:30 by +120 is 3:30–4:30 EDT", ns, ne, to: n, by: 120, (utc(2027, 3, 14, 7, 30), utc(2027, 3, 14, 8, 30)), newYork)
    movedRow("New York 03-14 1:30–3:30 by −60 is 0:30–1:30 EST", ns, ne, to: n, by: -60, (utc(2027, 3, 14, 5, 30), utc(2027, 3, 14, 6, 30)), newYork)
    movedRow("New York 03-14 1:30–3:30 by −90 is 0:00–1:00 EST", ns, ne, to: n, by: -90, (utc(2027, 3, 14, 5, 0), utc(2027, 3, 14, 6, 0)), newYork)
    movedRow("New York 03-14 1:30–3:30 to 03-15 by 0 is 1:30–2:30 EDT", ns, ne, to: n.adding(days: 1), by: 0, (utc(2027, 3, 15, 5, 30), utc(2027, 3, 15, 6, 30)), newYork)
    movedRow("New York 03-13 1:30–3:30 EST (two hours) to 03-14 by 0 is 1:30 EST – 4:30 EDT", utc(2027, 3, 13, 6, 30), utc(2027, 3, 13, 8, 30), to: n, by: 0,
             (utc(2027, 3, 14, 6, 30), utc(2027, 3, 14, 8, 30)), newYork)
    movedRow("New York 03-13 2:15–2:45 EST to 03-14 by 0 starts at the gap's end: 3:00–3:30 EDT", utc(2027, 3, 13, 7, 15), utc(2027, 3, 13, 7, 45), to: n, by: 0,
             (utc(2027, 3, 14, 7, 0), utc(2027, 3, 14, 7, 30)), newYork)

    // The fall-back days (25 hours), with wall times that exist once.
    let f = DayKey(year: 2027, month: 10, day: 31)
    movedRow("Berlin 10-31 4:00–5:00 CET by −60 is 3:00–4:00 CET", utc(2027, 10, 31, 3, 0), utc(2027, 10, 31, 4, 0), to: f, by: -60,
             (utc(2027, 10, 31, 2, 0), utc(2027, 10, 31, 3, 0)), berlin)
    movedRow("Berlin 10-31 0:00–1:00 CEST by +60 is 1:00 CEST plus one real hour", utc(2027, 10, 30, 22, 0), utc(2027, 10, 30, 23, 0), to: f, by: 60,
             (utc(2027, 10, 30, 23, 0), utc(2027, 10, 31, 0, 0)), berlin)
    movedRow("Berlin 10-31 1:30 CEST – 3:30 CET (three hours) by +90 is 3:00–6:00 CET", utc(2027, 10, 30, 23, 30), utc(2027, 10, 31, 2, 30), to: f, by: 90,
             (utc(2027, 10, 31, 2, 0), utc(2027, 10, 31, 5, 0)), berlin)
    movedRow("Berlin 10-31 22:00–23:00 CET by +120 ends at 24:00: 23:00–24:00 CET", utc(2027, 10, 31, 21, 0), utc(2027, 10, 31, 22, 0), to: f, by: 120,
             (utc(2027, 10, 31, 22, 0), utc(2027, 10, 31, 23, 0)), berlin)
    movedRow("Berlin 10-31 0:00–24:00 (25 hours) is nil", utc(2027, 10, 30, 22, 0), utc(2027, 10, 31, 23, 0), to: f.adding(days: 1), by: 0, nil, berlin)
    movedRow("Berlin 10-30 10:00–11:00 CEST to 10-31 by 0 is 10:00–11:00 CET", utc(2027, 10, 30, 8, 0), utc(2027, 10, 30, 9, 0), to: f, by: 0,
             (utc(2027, 10, 31, 9, 0), utc(2027, 10, 31, 10, 0)), berlin)
    let g = DayKey(year: 2027, month: 11, day: 7)
    movedRow("New York 11-07 4:00–5:00 EST by −120 is 2:00–3:00 EST", utc(2027, 11, 7, 9, 0), utc(2027, 11, 7, 10, 0), to: g, by: -120,
             (utc(2027, 11, 7, 7, 0), utc(2027, 11, 7, 8, 0)), newYork)
    movedRow("New York 11-07 23:00–24:00 EST by −60 is 22:00–23:00 EST", utc(2027, 11, 8, 4, 0), utc(2027, 11, 8, 5, 0), to: g, by: -60,
             (utc(2027, 11, 8, 3, 0), utc(2027, 11, 8, 4, 0)), newYork)
}

// MARK: - resized (§3.5)

private func eventDragResizedChecks() {
    // §5.4's rows and the remainder.
    resizedRow("10:07–11:07, the end by +2, is nil (E-2)", tk(5, 10, 7), tk(5, 11, 7), .end, by: 2, nil)
    resizedRow("10:07–11:07, the end by −2, is nil", tk(5, 10, 7), tk(5, 11, 7), .end, by: -2, nil)
    resizedRow("10:07–11:07, the start by +2, is nil", tk(5, 10, 7), tk(5, 11, 7), .start, by: 2, nil)
    resizedRow("10:07–11:07, the start by −7.4, is nil", tk(5, 10, 7), tk(5, 11, 7), .start, by: -7.4, nil)
    resizedRow("10:07–11:07, the end by +15, is 10:07–11:22", tk(5, 10, 7), tk(5, 11, 7), .end, by: 15, (tk(5, 10, 7), tk(5, 11, 22)))
    resizedRow("10:07–11:07, the end by +7.5, is 10:07–11:22", tk(5, 10, 7), tk(5, 11, 7), .end, by: 7.5, (tk(5, 10, 7), tk(5, 11, 22)))
    resizedRow("10:07–11:07, the end by −15, is 10:07–10:52", tk(5, 10, 7), tk(5, 11, 7), .end, by: -15, (tk(5, 10, 7), tk(5, 10, 52)))
    resizedRow("10:07–11:07, the start by −15, is 9:52–11:07", tk(5, 10, 7), tk(5, 11, 7), .start, by: -15, (tk(5, 9, 52), tk(5, 11, 7)))
    resizedRow("10:07–11:07, the start by +15, is 10:22–11:07", tk(5, 10, 7), tk(5, 11, 7), .start, by: 15, (tk(5, 10, 22), tk(5, 11, 7)))
    resizedRow("10:07–11:07, the end by +1e9, is 10:07–24:00", tk(5, 10, 7), tk(5, 11, 7), .end, by: 1e9, (tk(5, 10, 7), tk(5, 24, 0)))
    resizedRow("10:07–11:07, the start by −1e9, is 0:00–11:07", tk(5, 10, 7), tk(5, 11, 7), .start, by: -1e9, (tk(5, 0, 0), tk(5, 11, 7)))

    // At least 15 minutes; the other end never moves.
    for delta in [-45.0, -50, -60, -1e9] {
        resizedRow("10:00–11:00, the end by \(delta), stops at 10:15", tk(5, 10, 0), tk(5, 11, 0), .end, by: delta, (tk(5, 10, 0), tk(5, 10, 15)))
    }
    resizedRow("10:00–11:00, the end by −30, is 10:00–10:30", tk(5, 10, 0), tk(5, 11, 0), .end, by: -30, (tk(5, 10, 0), tk(5, 10, 30)))
    for delta in [45.0, 60, 90, 1e9] {
        resizedRow("10:00–11:00, the start by +\(delta) (past the end), stops at 10:45", tk(5, 10, 0), tk(5, 11, 0), .start, by: delta, (tk(5, 10, 45), tk(5, 11, 0)))
    }
    resizedRow("10:00–11:00, the start by +30, is 10:30–11:00", tk(5, 10, 0), tk(5, 11, 0), .start, by: 30, (tk(5, 10, 30), tk(5, 11, 0)))

    // 0:00–24:00 and the day's edges.
    resizedRow("0:00–24:00, the start by −15, is nil (never before 0:00)", tk(5, 0, 0), tk(5, 24, 0), .start, by: -15, nil)
    resizedRow("0:00–24:00, the end by +15, is nil (never past 24:00)", tk(5, 0, 0), tk(5, 24, 0), .end, by: 15, nil)
    resizedRow("0:00–24:00, the end by −15, is 0:00–23:45", tk(5, 0, 0), tk(5, 24, 0), .end, by: -15, (tk(5, 0, 0), tk(5, 23, 45)))
    resizedRow("0:00–24:00, the start by +15, is 0:15–24:00", tk(5, 0, 0), tk(5, 24, 0), .start, by: 15, (tk(5, 0, 15), tk(5, 24, 0)))
    resizedRow("22:00–23:00, the end by +120, is 22:00–24:00", tk(5, 22, 0), tk(5, 23, 0), .end, by: 120, (tk(5, 22, 0), tk(5, 24, 0)))
    resizedRow("1:00–2:00, the start by −120, is 0:00–2:00", tk(5, 1, 0), tk(5, 2, 0), .start, by: -120, (tk(5, 0, 0), tk(5, 2, 0)))
    resizedRow("23:00–24:00, the start by −30, is 22:30–24:00", tk(5, 23, 0), tk(5, 24, 0), .start, by: -30, (tk(5, 22, 30), tk(5, 24, 0)))
    resizedRow("23:00–24:00, the end by +30, is nil", tk(5, 23, 0), tk(5, 24, 0), .end, by: 30, nil)
    resizedRow("23:00–24:00, the end by −15, is 23:00–23:45", tk(5, 23, 0), tk(5, 24, 0), .end, by: -15, (tk(5, 23, 0), tk(5, 23, 45)))
    resizedRow("0:00–0:15, the start by −15, is nil", tk(5, 0, 0), tk(5, 0, 15), .start, by: -15, nil)

    // An event shorter than 15 minutes keeps its own length as the least (a handle pulled inward never makes it longer).
    resizedRow("10:00–10:05, the end by −15, is nil", tk(5, 10, 0), tk(5, 10, 5), .end, by: -15, nil)
    resizedRow("10:00–10:05, the end by +15, is 10:00–10:20", tk(5, 10, 0), tk(5, 10, 5), .end, by: 15, (tk(5, 10, 0), tk(5, 10, 20)))
    resizedRow("10:00–10:05, the start by +15, is nil", tk(5, 10, 0), tk(5, 10, 5), .start, by: 15, nil)
    resizedRow("10:00–10:05, the start by −15, is 9:45–10:05", tk(5, 10, 0), tk(5, 10, 5), .start, by: -15, (tk(5, 9, 45), tk(5, 10, 5)))
    resizedRow("10:07–10:20 (13 minutes), the end by −15, is nil", tk(5, 10, 7), tk(5, 10, 20), .end, by: -15, nil)

    // Seconds stay; not finite, not liftable: nil.
    resizedRow("10:07:30–11:07:30, the end by +15, is 10:07:30–11:22:30", tk(5, 10, 7, 30), tk(5, 11, 7, 30), .end, by: 15, (tk(5, 10, 7, 30), tk(5, 11, 22, 30)))
    resizedRow("10:07:30–11:07:30, the start by −15, is 9:52:30–11:07:30", tk(5, 10, 7, 30), tk(5, 11, 7, 30), .start, by: -15, (tk(5, 9, 52, 30), tk(5, 11, 7, 30)))
    for delta in [Double.nan, .infinity, -.infinity] {
        resizedRow("10:00–11:00, the end by \(delta), is nil", tk(5, 10, 0), tk(5, 11, 0), .end, by: delta, nil)
        resizedRow("10:00–11:00, the start by \(delta), is nil", tk(5, 10, 0), tk(5, 11, 0), .start, by: delta, nil)
    }
    resizedRow("10:00–10:00 (zero length), the end by +15, is nil", tk(5, 10, 0), tk(5, 10, 0), .end, by: 15, nil)
    resizedRow("23:00 to 1:00 of the next day, the start by −15, is nil", tk(5, 23, 0), tk(5, 25, 0), .start, by: -15, nil)
    resizedRow("11:00–10:00 (inverted), the start by −60, is nil", tk(5, 11, 0), tk(5, 10, 0), .start, by: -60, nil)

    // DST: Berlin 2027-03-28 1:30 CET – 3:30 CEST (00:30Z–01:30Z); a minute in the gap is 3:00 CEST.
    let bs = utc(2027, 3, 28, 0, 30), be = utc(2027, 3, 28, 1, 30)
    resizedRow("Berlin 1:30–3:30, the end by −15, is 3:15 CEST", bs, be, .end, by: -15, (bs, utc(2027, 3, 28, 1, 15)), berlin)
    for delta in [-45.0, -60, -75, -90] {
        resizedRow("Berlin 1:30–3:30, the end by \(delta) (into the gap), is 3:00 CEST, never longer", bs, be, .end, by: delta, (bs, utc(2027, 3, 28, 1, 0)), berlin)
    }
    resizedRow("Berlin 1:30–3:30, the end by −105, is 1:45 CET", bs, be, .end, by: -105, (bs, utc(2027, 3, 28, 0, 45)), berlin)
    resizedRow("Berlin 1:30–3:30, the end by −120, stops 15 minutes after the start", bs, be, .end, by: -120, (bs, utc(2027, 3, 28, 0, 45)), berlin)
    resizedRow("Berlin 1:30–3:30, the end by +15, is 3:45 CEST", bs, be, .end, by: 15, (bs, utc(2027, 3, 28, 1, 45)), berlin)
    resizedRow("Berlin 1:30–3:30, the start by +15, is 1:45 CET", bs, be, .start, by: 15, (utc(2027, 3, 28, 0, 45), be), berlin)
    for delta in [30.0, 60, 90] {
        resizedRow("Berlin 1:30–3:30, the start by +\(delta), is 3:00 CEST", bs, be, .start, by: delta, (utc(2027, 3, 28, 1, 0), be), berlin)
    }
    resizedRow("Berlin 1:30–3:30, the start by +105, is 3:15 CEST", bs, be, .start, by: 105, (utc(2027, 3, 28, 1, 15), be), berlin)
    resizedRow("Berlin 1:30–3:30, the start by +120, stops 15 minutes before the end", bs, be, .start, by: 120, (utc(2027, 3, 28, 1, 15), be), berlin)
    resizedRow("Berlin 1:30–3:30, the start by −90, is 0:00 CET", bs, be, .start, by: -90, (utc(2027, 3, 27, 23, 0), be), berlin)
    let ns = utc(2027, 3, 14, 6, 30), ne = utc(2027, 3, 14, 7, 30)
    resizedRow("New York 1:30–3:30, the end by −45, is 3:00 EDT", ns, ne, .end, by: -45, (ns, utc(2027, 3, 14, 7, 0)), newYork)
    resizedRow("New York 1:30–3:30, the start by +30, is 3:00 EDT", ns, ne, .start, by: 30, (utc(2027, 3, 14, 7, 0), ne), newYork)
    resizedRow("New York 1:30–3:30, the end by +60, is 4:30 EDT", ns, ne, .end, by: 60, (ns, utc(2027, 3, 14, 8, 30)), newYork)

    // Every 2.5 minutes from −1500 to +1500 on 10:07–11:07: the dragged end is its minute + the rounded difference, kept in
    // 0:00–24:00 and 15 minutes from the other end, which never moves.
    var missEnd: Double?
    var missStart: Double?
    for k in -600...600 {
        let delta = Double(k) * 2.5
        let endMinute = min(max(667 + quarterSteps(delta), 622), 1440)
        let wantEnd: DragTimes? = endMinute == 667 ? nil : DragTimes(start: tk(5, 10, 7), end: tk(5, 0, endMinute))
        let gotEnd = EventDrag.resized(start: tk(5, 10, 7), end: tk(5, 11, 7), edge: .end, deltaMinutes: delta, calendar: tokyo).map { DragTimes(start: $0.start, end: $0.end) }
        if missEnd == nil && gotEnd != wantEnd { missEnd = delta }
        let startMinute = min(max(607 + quarterSteps(delta), 0), 652)
        let wantStart: DragTimes? = startMinute == 607 ? nil : DragTimes(start: tk(5, 0, startMinute), end: tk(5, 11, 7))
        let gotStart = EventDrag.resized(start: tk(5, 10, 7), end: tk(5, 11, 7), edge: .start, deltaMinutes: delta, calendar: tokyo).map { DragTimes(start: $0.start, end: $0.end) }
        if missStart == nil && gotStart != wantStart { missStart = delta }
    }
    check(missEnd == nil, "event drag: resized 10:07–11:07's end by every 2.5 minutes from −1500 to +1500 (first miss \(missEnd.map { "\($0)" } ?? "none"))")
    check(missStart == nil, "event drag: resized 10:07–11:07's start by every 2.5 minutes from −1500 to +1500 (first miss \(missStart.map { "\($0)" } ?? "none"))")

    // The other end never moves and the result stays in the day, for events of every kind of edge.
    let events: [(String, Date, Date)] = [("0:00–24:00", tk(5, 0, 0), tk(5, 24, 0)), ("23:00–24:00", tk(5, 23, 0), tk(5, 24, 0)),
                                          ("0:00–0:15", tk(5, 0, 0), tk(5, 0, 15)), ("10:00–10:05", tk(5, 10, 0), tk(5, 10, 5)),
                                          ("10:07:30–11:07:30", tk(5, 10, 7, 30), tk(5, 11, 7, 30))]
    for (label, s, e) in events {
        for edge in [EventDrag.Edge.start, .end] {
            let shortest = min(900, e.timeIntervalSince(s))
            var bad: Double?
            for k in -400...400 {
                let delta = Double(k) * 3.7
                guard let r = EventDrag.resized(start: s, end: e, edge: edge, deltaMinutes: delta, calendar: tokyo) else {
                    continue
                }
                let fixed = edge == .start ? r.end == e : r.start == s
                if !fixed || r.start < tk(5, 0, 0) || r.end > tk(5, 24, 0) || r.end.timeIntervalSince(r.start) < shortest || abs(delta) < 7.5 || (r.start == s && r.end == e) {
                    bad = delta
                    break
                }
            }
            check(bad == nil, "event drag: resized \(label)'s \(edge) never moves the other end, stays in the day and keeps the least length (first miss \(bad.map { "\($0)" } ?? "none"))")
        }
    }
}

// MARK: - draft (§3.6, 0i-9)

private func eventDragDraftChecks() {
    let mon = oct(5), tue = oct(6)

    // §5.4's rows.
    draftRow("pressed at 15:07, before the finger moves, is 15:00–16:00", mon, press: 907, finger: nil, (tk(5, 15, 0), tk(5, 16, 0)))
    draftRow("pressed at 15:07, the finger at 16:31, is 15:00–16:30", mon, press: 907, finger: 991, (tk(5, 15, 0), tk(5, 16, 30)))
    draftRow("pressed at 15:07, the finger up at 14:10, swaps: 14:15–15:00", mon, press: 907, finger: 850, (tk(5, 14, 15), tk(5, 15, 0)))
    draftRow("pressed at 23:40 is 23:30–24:00", mon, press: 1420, finger: nil, (tk(5, 23, 30), tk(5, 24, 0)))
    draftRow("pressed at 15:07, the finger at 15:05, is at least 15 minutes: 15:00–15:15", mon, press: 907, finger: 905, (tk(5, 15, 0), tk(5, 15, 15)))

    // The least length, the swap and the rounding.
    draftRow("pressed at 15:07, the finger at 14:57 (rounds to 15:00), is 15:00–15:15", mon, press: 907, finger: 897, (tk(5, 15, 0), tk(5, 15, 15)))
    draftRow("pressed at 15:07, the finger at 15:00, is 15:00–15:15", mon, press: 907, finger: 900, (tk(5, 15, 0), tk(5, 15, 15)))
    draftRow("pressed at 15:07, the finger at 14:50 (rounds to 14:45), is 14:45–15:00", mon, press: 907, finger: 890, (tk(5, 14, 45), tk(5, 15, 0)))
    draftRow("pressed at 15:07, the finger at 14:52.4, is 14:45–15:00", mon, press: 907, finger: 892.4, (tk(5, 14, 45), tk(5, 15, 0)))
    draftRow("pressed at 15:07, the finger at 14:52.5 (rounds to 15:00), is 15:00–15:15", mon, press: 907, finger: 892.5, (tk(5, 15, 0), tk(5, 15, 15)))
    draftRow("pressed at 15:07, the finger at 15:07.5, is 15:00–15:15", mon, press: 907, finger: 907.5, (tk(5, 15, 0), tk(5, 15, 15)))
    draftRow("pressed at 15:07, the finger at 24:00, is 15:00–24:00", mon, press: 907, finger: 1440, (tk(5, 15, 0), tk(5, 24, 0)))
    draftRow("pressed at 15:07, the finger far below (5000), is 15:00–24:00", mon, press: 907, finger: 5000, (tk(5, 15, 0), tk(5, 24, 0)))
    draftRow("pressed at 15:07, the finger at 0:00, is 0:00–15:00", mon, press: 907, finger: 0, (tk(5, 0, 0), tk(5, 15, 0)))
    draftRow("pressed at 15:07, the finger above the paper (−50), is 0:00–15:00", mon, press: 907, finger: -50, (tk(5, 0, 0), tk(5, 15, 0)))
    draftRow("pressed at 15:00 is 15:00–16:00", mon, press: 900, finger: nil, (tk(5, 15, 0), tk(5, 16, 0)))
    draftRow("pressed at 15:14.99 is 15:00–16:00", mon, press: 914.99, finger: nil, (tk(5, 15, 0), tk(5, 16, 0)))
    draftRow("pressed at 15:15 is 15:15–16:15", mon, press: 915, finger: nil, (tk(5, 15, 15), tk(5, 16, 15)))
    draftRow("pressed at 23:00 is 23:00–24:00", mon, press: 1380, finger: nil, (tk(5, 23, 0), tk(5, 24, 0)))
    draftRow("pressed at 23:10 is 23:00–24:00", mon, press: 1390, finger: nil, (tk(5, 23, 0), tk(5, 24, 0)))
    draftRow("pressed at 23:15 is 23:15–24:00", mon, press: 1395, finger: nil, (tk(5, 23, 15), tk(5, 24, 0)))
    draftRow("pressed at 23:45 is 23:45–24:00", mon, press: 1425, finger: nil, (tk(5, 23, 45), tk(5, 24, 0)))
    draftRow("pressed at 24:00 (the memo's top) starts at 23:45 at the latest", mon, press: 1440, finger: nil, (tk(5, 23, 45), tk(5, 24, 0)))
    draftRow("pressed at 24:00, the finger at 24:00, is 23:45–24:00", mon, press: 1440, finger: 1440, (tk(5, 23, 45), tk(5, 24, 0)))
    draftRow("pressed at 24:00, the finger at 0:00, is 0:00–23:45", mon, press: 1440, finger: 0, (tk(5, 0, 0), tk(5, 23, 45)))
    draftRow("pressed at 0:00 is 0:00–1:00", mon, press: 0, finger: nil, (tk(5, 0, 0), tk(5, 1, 0)))
    draftRow("pressed at 0:00, the finger at 0:00, is 0:00–0:15", mon, press: 0, finger: 0, (tk(5, 0, 0), tk(5, 0, 15)))
    draftRow("pressed at 0:00, the finger at 0:07.5, is 0:00–0:15", mon, press: 0, finger: 7.5, (tk(5, 0, 0), tk(5, 0, 15)))
    draftRow("pressed above the paper (−30) is 0:00–1:00", mon, press: -30, finger: nil, (tk(5, 0, 0), tk(5, 1, 0)))
    for press in [Double.nan, .infinity, -.infinity] {
        draftRow("pressed at \(press) (not finite counts as 0) is 0:00–1:00", mon, press: press, finger: nil, (tk(5, 0, 0), tk(5, 1, 0)))
    }
    for finger in [Double.nan, .infinity, -.infinity] {
        draftRow("pressed at 15:07, the finger at \(finger) (not finite counts as not moved), is 15:00–16:00", mon, press: 907, finger: finger, (tk(5, 15, 0), tk(5, 16, 0)))
    }
    draftRow("on Tuesday, pressed at 9:20, the finger at 11:44, is Tuesday 9:15–11:45", tue, press: 560, finger: 704, (tk(6, 9, 15), tk(6, 11, 45)))
    draftRow("on 2027-01-01, pressed at 10:00, is 10:00–11:00", DayKey(year: 2027, month: 1, day: 1), press: 600, finger: nil, (date(2027, 1, 1, 10, 0), date(2027, 1, 1, 11, 0)))

    // DST: a minute in the gap is the gap's end; when both ends fold onto one instant the end is the start + 15 minutes.
    let b = DayKey(year: 2027, month: 3, day: 28)
    draftRow("Berlin 03-28 pressed at 1:30 is 1:30 CET – 3:00 CEST (2:30 is in the gap)", b, press: 90, finger: nil, (utc(2027, 3, 28, 0, 30), utc(2027, 3, 28, 1, 0)), berlin)
    draftRow("Berlin 03-28 pressed at 1:00 is 1:00 CET – 3:00 CEST", b, press: 60, finger: nil, (utc(2027, 3, 28, 0, 0), utc(2027, 3, 28, 1, 0)), berlin)
    draftRow("Berlin 03-28 pressed at 2:07 (in the gap) is 3:00–3:15 CEST", b, press: 127, finger: nil, (utc(2027, 3, 28, 1, 0), utc(2027, 3, 28, 1, 15)), berlin)
    draftRow("Berlin 03-28 pressed at 1:00, the finger at 3:20, is 1:00 CET – 3:15 CEST", b, press: 60, finger: 200, (utc(2027, 3, 28, 0, 0), utc(2027, 3, 28, 1, 15)), berlin)
    draftRow("Berlin 03-28 pressed at 3:20 is 3:15–4:15 CEST", b, press: 200, finger: nil, (utc(2027, 3, 28, 1, 15), utc(2027, 3, 28, 2, 15)), berlin)
    draftRow("Berlin 03-28 pressed at 2:30, the finger up at 1:00, is 1:00 CET – 3:00 CEST", b, press: 150, finger: 60, (utc(2027, 3, 28, 0, 0), utc(2027, 3, 28, 1, 0)), berlin)
    draftRow("Berlin 03-28 pressed at 23:40 is 23:30–24:00 CEST", b, press: 1420, finger: nil, (utc(2027, 3, 28, 21, 30), utc(2027, 3, 28, 22, 0)), berlin)
    let n = DayKey(year: 2027, month: 3, day: 14)
    draftRow("New York 03-14 pressed at 2:07 (in the gap) is 3:00–3:15 EDT", n, press: 127, finger: nil, (utc(2027, 3, 14, 7, 0), utc(2027, 3, 14, 7, 15)), newYork)
    draftRow("New York 03-14 pressed at 1:30 is 1:30 EST – 3:00 EDT", n, press: 90, finger: nil, (utc(2027, 3, 14, 6, 30), utc(2027, 3, 14, 7, 0)), newYork)

    // Every half minute of the finger with the press at 15:07: both ends on the 15-minute grid, 15:00 one of them, at least
    // 15 minutes, in the day, and both ends monotonic as the finger goes down.
    var miss: Double?
    var lastStart = Date.distantPast
    var lastEnd = Date.distantPast
    for k in 0...2880 {
        let finger = Double(k) / 2
        let r = EventDrag.draft(day: mon, pressMinute: 907, fingerMinute: finger, calendar: tokyo)
        let startMinute = Int(r.start.timeIntervalSince(tk(5, 0, 0)) / 60)
        let endMinute = Int(r.end.timeIntervalSince(tk(5, 0, 0)) / 60)
        let rounded = quarterSteps(finger)
        let want = rounded < 900 ? (rounded, 900) : (900, max(rounded, 915))
        if startMinute != want.0 || endMinute != want.1 || r.start < lastStart || r.end < lastEnd {
            miss = finger
            break
        }
        lastStart = r.start
        lastEnd = r.end
    }
    check(miss == nil, "event drag: draft pressed at 15:07 with the finger at every half minute is the rounded finger and 15:00, monotonic (first miss \(miss.map { "\($0)" } ?? "none"))")
}

// MARK: - DST sweeps: monotonic, in the day, the length kept (six zones and Tokyo)

private func eventDragDSTSweepChecks() {
    let zones: [(String, Int, Int, Int)] = [
        ("Europe/Berlin", 2027, 3, 28), ("America/New_York", 2027, 3, 14), ("Australia/Lord_Howe", 2027, 10, 3), ("America/Santiago", 2027, 9, 5),
        ("Europe/Berlin", 2027, 10, 31), ("America/New_York", 2027, 11, 7), ("Asia/Tokyo", 2026, 10, 5),
    ]
    for (id, y, m, d) in zones {
        let calendar = zoned(id)
        let day = DayKey(year: y, month: m, day: d)
        let label = "\(id) \(y)-\(m)-\(d)"
        let dayStart = calendar.startOfDay(for: calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!)
        let dayEnd = calendar.startOfDay(for: calendar.date(from: DateComponents(year: y, month: m, day: d + 1, hour: 12))!)
        let s = calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 1, minute: 15))!
        let e = s.addingTimeInterval(900)

        // moved 1:15–1:30 down by every 15 minutes.
        var bad: Int?
        var last = s
        for k in 0...100 {
            let r = EventDrag.moved(start: s, end: e, toDay: day, deltaMinutes: Double(k * 15), calendar: calendar)
            if k == 0 {
                if r != nil { bad = k; break }
                continue
            }
            guard let r, r.start >= last, r.start >= dayStart, r.end <= dayEnd, r.end.timeIntervalSince(r.start) == 900, DayKey(r.start, calendar: calendar) == day else {
                bad = k
                break
            }
            last = r.start
        }
        check(bad == nil, "event drag: \(label): moved 1:15–1:30 by k × 15 is monotonic, in the day, 15 minutes long (first miss k = \(bad.map { "\($0)" } ?? "none"))")

        // resized: the end from 24:00 up and the start from 1:15 down, by every 15 minutes.
        var badEnd: Int?
        var badStart: Int?
        var lastEnd = dayEnd
        var lastStart = s
        for k in 1...100 {
            let r = EventDrag.resized(start: s, end: dayEnd, edge: .end, deltaMinutes: Double(-k * 15), calendar: calendar)
            if badEnd == nil {
                if let r, r.start == s, r.end <= lastEnd, r.end.timeIntervalSince(s) >= 900 {
                    lastEnd = r.end
                } else {
                    badEnd = k
                }
            }
            let q = EventDrag.resized(start: s, end: dayEnd, edge: .start, deltaMinutes: Double(k * 15), calendar: calendar)
            if badStart == nil {
                if let q, q.end == dayEnd, q.start >= lastStart, dayEnd.timeIntervalSince(q.start) >= 900, DayKey(q.start, calendar: calendar) == day {
                    lastStart = q.start
                } else {
                    badStart = k
                }
            }
        }
        check(badEnd == nil, "event drag: \(label): resized 1:15–24:00's end up by k × 15 is monotonic and at least 15 minutes (first miss k = \(badEnd.map { "\($0)" } ?? "none"))")
        check(badStart == nil, "event drag: \(label): resized 1:15–24:00's start down by k × 15 is monotonic and at least 15 minutes (first miss k = \(badStart.map { "\($0)" } ?? "none"))")

        // draft: the finger down from the press at 1:15, the finger up from the press at 16:40, and every press alone.
        var badDown: Double?
        var badUp: Double?
        var badPress: Double?
        var lastDraftEnd = Date.distantPast
        var lastDraftStart = Date.distantPast
        for f in stride(from: 75.0, through: 1440, by: 5) {
            let r = EventDrag.draft(day: day, pressMinute: 75, fingerMinute: f, calendar: calendar)
            if r.start != s || r.end < lastDraftEnd || r.end.timeIntervalSince(r.start) < 900 || r.end > dayEnd {
                badDown = f
                break
            }
            lastDraftEnd = r.end
        }
        for f in stride(from: 0.0, through: 1000, by: 5) {
            let r = EventDrag.draft(day: day, pressMinute: 1000, fingerMinute: f, calendar: calendar)
            if r.start < lastDraftStart || r.start < dayStart || r.end.timeIntervalSince(r.start) < 900 || r.end > dayEnd {
                badUp = f
                break
            }
            lastDraftStart = r.start
        }
        lastDraftStart = .distantPast
        for p in stride(from: 0.0, through: 1440, by: 7) {
            let r = EventDrag.draft(day: day, pressMinute: p, fingerMinute: nil, calendar: calendar)
            if r.start < lastDraftStart || r.start < dayStart || r.end.timeIntervalSince(r.start) < 900 || r.end > dayEnd || DayKey(r.start, calendar: calendar) != day {
                badPress = p
                break
            }
            lastDraftStart = r.start
        }
        check(badDown == nil, "event drag: \(label): draft pressed at 1:15 with the finger going down is monotonic, at least 15 minutes (first miss \(badDown.map { "\($0)" } ?? "none"))")
        check(badUp == nil, "event drag: \(label): draft pressed at 16:40 with the finger coming from above is monotonic (first miss \(badUp.map { "\($0)" } ?? "none"))")
        check(badPress == nil, "event drag: \(label): draft pressed at every 7 minutes is monotonic, in the day, at least 15 minutes (first miss \(badPress.map { "\($0)" } ?? "none"))")
    }
}

// MARK: - day(in:atX:) and minute(in:atY:) (§3.4, K-11)

private func eventDragDayMinuteChecks() {
    // The week's columns start at 64 + k × 1336 ÷ 7: 254.857…, 445.714…, 636.571…, 827.428…, 1018.285…, 1209.142…
    let xs: [(CGFloat, Int)] = [
        (-500, 0), (-0.5, 0), (0, 0), (30, 0), (63.9, 0), (64, 0), (254.8, 0), (254.9, 1), (445.6, 1), (445.8, 2), (636.5, 2), (636.6, 3),
        (827.4, 3), (827.5, 4), (1018.2, 4), (1018.3, 5), (1209.1, 5), (1209.2, 6), (1399.9, 6), (1400, 6), (1500, 6), (99_999, 6),
    ]
    for weekStart in [WeekStart.monday, .sunday] {
        let first = weekStart == .monday ? 5 : 4
        for memo in [true, false] {
            let week = WeekMemoFixtures.week(oct(7), weekStart, memo: memo ? true : nil)
            let name = "\(weekStart) week\(memo ? " with its memo" : " of 1.2.3")"
            for (x, column) in xs {
                checkEqual(EventDrag.day(in: week, atX: x), oct(first + column), "event drag: day(in:) of the \(name) at x \(x) is column \(column) (K-11)")
            }
            for k in 1...6 {
                let x = 64 + CGFloat(k) * 1336 / 7
                checkEqual(EventDrag.day(in: week, atX: x), oct(first + k), "event drag: day(in:) of the \(name) at column \(k)'s left edge is that column")
            }
            for x in [CGFloat.nan, .infinity, -.infinity] {
                check(EventDrag.day(in: week, atX: x) == nil, "event drag: day(in:) of the \(name) at x \(x) is nil")
            }
            let ys: [(CGFloat, Double)] = [(-100, 0), (-0.1, 0), (0, 0), (1, 0.75), (3, 2.25), (40, 30), (777, 582.75), (800, 600), (1919, 1439.25),
                                          (1920, 1440), (1921, 1440), (2500, 1440), (7920, 1440), (99_999, 1440)]
            for (y, minute) in ys {
                checkEqual(EventDrag.minute(in: week, atY: y), minute, "event drag: minute(in:) of the \(name) at y \(y) is \(minute) (80 lu an hour; 24:00 and the memo below are 1440)")
            }
            for y in [CGFloat.nan, .infinity, -.infinity] {
                check(EventDrag.minute(in: week, atY: y) == nil, "event drag: minute(in:) of the \(name) at y \(y) is nil")
            }
        }
        // The last column: a Sunday with the Monday start, a Saturday with the Sunday start (K-11).
        let lastDay = EventDrag.day(in: WeekMemoFixtures.week(oct(7), weekStart, memo: true), atX: 99_999)
        checkEqual(lastDay?.weekday, weekStart == .monday ? 0 : 6, "event drag: the \(weekStart) week's last column right of the paper is a \(weekStart == .monday ? "Sunday" : "Saturday") (K-11)")

        // The column `eventRange(for:)` uses, over a sweep of x (the 1.4.4 path of the event tool).
        let week = WeekMemoFixtures.week(oct(7), weekStart, memo: true)
        var miss: CGFloat?
        for k in 0...600 {
            let x = -300 + CGFloat(k) * 3.3
            let range = week.eventRange(for: CGRect(x: x - 1, y: 799, width: 2, height: 2), now: DragPages.now, calendar: tokyo)
            if EventDrag.day(in: week, atX: x) != range.map({ DayKey($0.start, calendar: tokyo) }) {
                miss = x
                break
            }
        }
        check(miss == nil, "event drag: day(in:) of the \(weekStart) week is the column eventRange(for:) uses at every x from −300 to 1680 (first miss \(miss.map { "\($0)" } ?? "none"))")
    }

    // The day page: its day whatever x is (the memo column 660…1000 included); 100 lu an hour.
    let dayPage = SpanFixtures.dayPages([oct(6)], events: [], now: DragPages.now)[0]
    for x: CGFloat in [-800, 0, 71.9, 72, 500, 659.9, 660, 800, 999.9, 1000, 5000] {
        checkEqual(EventDrag.day(in: dayPage, atX: x), oct(6), "event drag: day(in:) of the day page at x \(x) is its day")
    }
    check(EventDrag.day(in: dayPage, atX: .nan) == nil && EventDrag.day(in: dayPage, atX: .infinity) == nil, "event drag: day(in:) of the day page at a non-finite x is nil")
    let dayYs: [(CGFloat, Double)] = [(-5, 0), (0, 0), (3, 1.8), (50, 30), (1000, 600), (1234, 740.4), (2399, 1439.4), (2400, 1440), (3000, 1440), (8400, 1440)]
    for (y, minute) in dayYs {
        checkEqual(EventDrag.minute(in: dayPage, atY: y), minute, "event drag: minute(in:) of the day page at y \(y) is \(minute) (100 lu an hour)")
    }
    check(EventDrag.minute(in: dayPage, atY: .nan) == nil && EventDrag.minute(in: dayPage, atY: -.infinity) == nil, "event drag: minute(in:) of the day page at a non-finite y is nil")

    // The month and the year have no time grid.
    let month = DragPages.monthPage(), year = DragPages.yearPage()
    check(EventDrag.day(in: month, atX: 500) == nil && EventDrag.minute(in: month, atY: 500) == nil, "event drag: day(in:) and minute(in:) of a month page are nil")
    check(EventDrag.day(in: year, atX: 500) == nil && EventDrag.minute(in: year, atY: 500) == nil, "event drag: day(in:) and minute(in:) of a year page are nil")

    // A joined window answers as its pages; an empty one and a month window have no answer.
    let span = DragPages.weekWindow(.monday)
    checkEqual(EventDrag.day(in: span, atX: 1399.9), oct(4), "event drag: day(in:) of the Monday window at x 1399.9 is the first page's Sunday")
    checkEqual(EventDrag.day(in: span, atX: 1400), oct(5), "event drag: day(in:) of the Monday window at x 1400 is the second page's Monday (a boundary goes right)")
    checkEqual(EventDrag.day(in: span, atX: -300), DayKey(year: 2026, month: 9, day: 28), "event drag: day(in:) of the Monday window left of it is the first page's first column")
    checkEqual(EventDrag.minute(in: span, atY: 800), 600, "event drag: minute(in:) of the Monday window at y 800 is 600")
    checkEqual(EventDrag.minute(in: span, atY: 2500), 1440, "event drag: minute(in:) of the Monday window over the memo is 1440")
    let empty = SpanFixtures.window([], plan: SpanFixtures.plan(.week))
    check(EventDrag.day(in: empty, atX: 100) == nil && EventDrag.minute(in: empty, atY: 100) == nil, "event drag: day(in:) and minute(in:) of an empty window are nil")
    let months = SpanFixtures.window([month], plan: SpanFixtures.plan(.month))
    check(EventDrag.day(in: months, atX: 100) == nil && EventDrag.minute(in: months, atY: 100) == nil, "event drag: day(in:) and minute(in:) of a month window are nil")
}

// MARK: - target(in:at:) (§3.4, 0i-4, D15)

private struct DragTarget: Equatable, CustomStringConvertible {
    let pageId: String
    let day: DayKey
    let minute: Double
    var description: String { "(\(pageId), \(day), \(minute))" }
}

private func expectTarget(_ span: SpanLayout, _ point: CGPoint, keeping: String? = nil, _ expected: DragTarget?, _ message: String) {
    let got = EventDrag.target(in: span, at: point, keepingPage: keeping).map { DragTarget(pageId: $0.pageId, day: $0.day, minute: $0.minute) }
    checkEqual(got, expected, "event drag: target " + message)
}

private func eventDragTargetChecks() {
    let p = { (x: CGFloat, y: CGFloat) in CGPoint(x: x, y: y) }

    // The Monday window: w-2026-09-28 | w-2026-10-05 | w-2026-10-12, 1400 lu each.
    let mon = DragPages.weekWindow(.monday)
    let (m0, m1, m2) = ("w-2026-09-28", "w-2026-10-05", "w-2026-10-12")
    expectTarget(mon, p(100, 800), DragTarget(pageId: m0, day: DayKey(year: 2026, month: 9, day: 28), minute: 600), "of the Monday window at (100, 800) is the first page's Monday")
    expectTarget(mon, p(1399.9, 800), DragTarget(pageId: m0, day: oct(4), minute: 600), "of the Monday window just left of the boundary is the first page's Sunday")
    expectTarget(mon, p(1400, 800), DragTarget(pageId: m1, day: oct(5), minute: 600), "of the Monday window on the boundary goes right (D15)")
    expectTarget(mon, p(1430, 800), DragTarget(pageId: m1, day: oct(5), minute: 600), "of the Monday window over the next page's time gutter is that page's first column")
    expectTarget(mon, p(1400 + 254.9, 777), DragTarget(pageId: m1, day: oct(6), minute: 582.75), "of the Monday window at the second page's column 1")
    expectTarget(mon, p(2000, 2500), DragTarget(pageId: m1, day: oct(7), minute: 1440), "of the Monday window over the second page's memo is 1440")
    expectTarget(mon, p(2799.9, 800), DragTarget(pageId: m1, day: oct(11), minute: 600), "of the Monday window just left of the second boundary")
    expectTarget(mon, p(2800, 800), DragTarget(pageId: m2, day: oct(12), minute: 600), "of the Monday window on the second boundary")
    expectTarget(mon, p(4199.9, 1919), DragTarget(pageId: m2, day: oct(18), minute: 1439.25), "of the Monday window at its right edge")
    expectTarget(mon, p(4200, 800), DragTarget(pageId: m2, day: oct(18), minute: 600), "of the Monday window right of it stays on the end page's last column")
    expectTarget(mon, p(99_999, 800), DragTarget(pageId: m2, day: oct(18), minute: 600), "of the Monday window far right stays on the end page")
    expectTarget(mon, p(-300, 800), DragTarget(pageId: m0, day: DayKey(year: 2026, month: 9, day: 28), minute: 600), "of the Monday window left of it stays on the first page's first column")
    expectTarget(mon, p(-300, -50), DragTarget(pageId: m0, day: DayKey(year: 2026, month: 9, day: 28), minute: 0), "of the Monday window above and left of it")
    for bad in [p(.nan, 800), p(800, .nan), p(.infinity, 800), p(800, -.infinity)] {
        expectTarget(mon, bad, nil, "of the Monday window at \(bad) is nil")
    }

    // The Sunday window: w-2026-09-27 | w-2026-10-04 | w-2026-10-11 (the last column a Saturday, K-11).
    let sun = DragPages.weekWindow(.sunday)
    let (s0, s1, s2) = ("w-2026-09-27", "w-2026-10-04", "w-2026-10-11")
    expectTarget(sun, p(1399.9, 800), DragTarget(pageId: s0, day: oct(3), minute: 600), "of the Sunday window just left of the boundary is the first page's Saturday")
    expectTarget(sun, p(1400, 800), DragTarget(pageId: s1, day: oct(4), minute: 600), "of the Sunday window on the boundary is the second page's Sunday")
    expectTarget(sun, p(2799.9, 800), DragTarget(pageId: s1, day: oct(10), minute: 600), "of the Sunday window just left of the second boundary is a Saturday")
    expectTarget(sun, p(4199.9, 800), DragTarget(pageId: s2, day: oct(17), minute: 600), "of the Sunday window at its right edge is a Saturday")
    expectTarget(sun, p(99_999, 800), DragTarget(pageId: s2, day: oct(17), minute: 600), "of the Sunday window far right stays on the end page's Saturday")
    expectTarget(sun, p(-300, 800), DragTarget(pageId: s0, day: DayKey(year: 2026, month: 9, day: 27), minute: 600), "of the Sunday window left of it is the first page's Sunday")

    // keepingPage (question 1 B, §8.5 cut 1): the named page's edge column on the point's side.
    expectTarget(mon, p(3000, 800), keeping: m1, DragTarget(pageId: m1, day: oct(11), minute: 600), "keeping w-2026-10-05 with the point on the next page is its Sunday")
    expectTarget(mon, p(99_999, 800), keeping: m1, DragTarget(pageId: m1, day: oct(11), minute: 600), "keeping w-2026-10-05 with the point far right is its Sunday")
    expectTarget(mon, p(100, 800), keeping: m1, DragTarget(pageId: m1, day: oct(5), minute: 600), "keeping w-2026-10-05 with the point on the page before is its Monday")
    expectTarget(mon, p(1900, 800), keeping: m1, DragTarget(pageId: m1, day: oct(7), minute: 600), "keeping w-2026-10-05 with the point on it is the carrying answer")
    expectTarget(mon, p(3000, 777), keeping: m0, DragTarget(pageId: m0, day: oct(4), minute: 582.75), "keeping w-2026-09-28 with the point two pages right is its Sunday")
    expectTarget(mon, p(-300, 800), keeping: m2, DragTarget(pageId: m2, day: oct(12), minute: 600), "keeping w-2026-10-12 with the point left of the window is its Monday")
    expectTarget(sun, p(3000, 800), keeping: s1, DragTarget(pageId: s1, day: oct(10), minute: 600), "keeping w-2026-10-04 with the point on the next page is its Saturday (K-11)")
    expectTarget(sun, p(100, 800), keeping: s1, DragTarget(pageId: s1, day: oct(4), minute: 600), "keeping w-2026-10-04 with the point on the page before is its Sunday")
    for missing in ["w-1999-01-04", "", "w-2026-10-04", "d-2026-10-05", "w-2026-10-05|grid"] {
        expectTarget(mon, p(1900, 800), keeping: missing, nil, "keeping \"\(missing)\" (no page of the Monday window) is nil")
    }
    expectTarget(mon, p(.nan, 800), keeping: m1, nil, "keeping w-2026-10-05 at a non-finite point is nil")

    // Across the joined window: the page eventTarget(at:) names and that page's eventRange(for:) day (the 1.4.4 path), and
    // keeping the page the point is on gives the same answer.
    for (name, span) in [("Monday", mon), ("Sunday", sun)] {
        var miss: CGFloat?
        for k in 0...570 {
            let x = -500 + CGFloat(k) * 9.1
            let point = CGPoint(x: x, y: 800)
            guard let t = EventDrag.target(in: span, at: point), let e = span.eventTarget(at: point), let slot = span.slot(ofPage: e.pageId) else {
                miss = x
                break
            }
            let range = span.pages[slot].eventRange(for: CGRect(x: e.local.x - 1, y: e.local.y - 1, width: 2, height: 2), now: DragPages.now, calendar: tokyo)
            let kept = EventDrag.target(in: span, at: point, keepingPage: e.pageId)
            if t.pageId != e.pageId || range.map({ DayKey($0.start, calendar: tokyo) }) != t.day || t.minute != 600
                || kept?.pageId != t.pageId || kept?.day != t.day || kept?.minute != t.minute {
                miss = x
                break
            }
        }
        check(miss == nil, "event drag: target of the \(name) window is eventTarget(at:)'s page and its eventRange(for:) day at every x from −500 to 4687 (first miss \(miss.map { "\($0)" } ?? "none"))")
    }

    // The day window: d-2026-10-05 | d-2026-10-06 | d-2026-10-07, 1000 lu each.
    let days = DragPages.dayWindow()
    let (d0, d1, d2) = ("d-2026-10-05", "d-2026-10-06", "d-2026-10-07")
    expectTarget(days, p(500, 1000), DragTarget(pageId: d0, day: oct(5), minute: 600), "of the day window on the first page")
    expectTarget(days, p(999.9, 1000), DragTarget(pageId: d0, day: oct(5), minute: 600), "of the day window just left of the boundary")
    expectTarget(days, p(1000, 1000), DragTarget(pageId: d1, day: oct(6), minute: 600), "of the day window on the boundary goes right")
    expectTarget(days, p(1800, 1000), DragTarget(pageId: d1, day: oct(6), minute: 600), "of the day window over the second page's memo column is its day")
    expectTarget(days, p(1999.9, 2400), DragTarget(pageId: d1, day: oct(6), minute: 1440), "of the day window at the second page's 24:00")
    expectTarget(days, p(2000, 50), DragTarget(pageId: d2, day: oct(7), minute: 30), "of the day window on the second boundary")
    expectTarget(days, p(-50, 1000), DragTarget(pageId: d0, day: oct(5), minute: 600), "of the day window left of it stays on the first page")
    expectTarget(days, p(5000, 3000), DragTarget(pageId: d2, day: oct(7), minute: 1440), "of the day window right of it and below 24:00 stays on the end page")
    expectTarget(days, p(2500, 1000), keeping: d1, DragTarget(pageId: d1, day: oct(6), minute: 600), "keeping d-2026-10-06 with the point on the next page is its day")
    expectTarget(days, p(-50, 1000), keeping: d1, DragTarget(pageId: d1, day: oct(6), minute: 600), "keeping d-2026-10-06 with the point left of the window is its day")
    expectTarget(days, p(2500, 1000), keeping: "d-2026-10-08", nil, "keeping d-2026-10-08 (not in the window) is nil")

    // A window of one page gives the page's own day and minute (the form of SpanChecks.swift:811-833).
    let onePages: [(String, any PageLayout, PageKind, WeekStart)] = [
        ("the Monday week", WeekMemoFixtures.week(oct(7), .monday, memo: true), .week, .monday),
        ("the Sunday week", WeekMemoFixtures.week(oct(7), .sunday, memo: true), .week, .sunday),
        ("the day", SpanFixtures.dayPages([oct(6)], events: [], now: DragPages.now)[0], .day, .monday),
    ]
    for (name, page, kind, weekStart) in onePages {
        let one = SpanFixtures.window([page], plan: SpanFixtures.plan(kind, weekStart))
        var miss: CGPoint?
        for k in 0...153 {
            for y: CGFloat in [-20, 0, 777, 1919, 2500] {
                let point = CGPoint(x: -300 + CGFloat(k) * 13, y: y)
                let t = EventDrag.target(in: one, at: point)
                let range = page.eventRange(for: CGRect(x: point.x - 1, y: 776, width: 2, height: 2), now: DragPages.now, calendar: tokyo)
                if t?.pageId != page.pageId || t?.day != EventDrag.day(in: page, atX: point.x) || t?.day != range.map({ DayKey($0.start, calendar: tokyo) })
                    || t?.minute != EventDrag.minute(in: page, atY: y) {
                    miss = point
                    break
                }
            }
            if miss != nil { break }
        }
        check(miss == nil, "event drag: target of a window of one page (\(name)) is the page's day and minute, the day eventRange(for:) gives (first miss \(miss.map { "\($0)" } ?? "none"))")
    }

    // No time grid, no page: nil.
    let empty = SpanFixtures.window([], plan: SpanFixtures.plan(.week))
    expectTarget(empty, p(100, 800), nil, "of an empty window is nil")
    let months = SpanFixtures.window([DragPages.monthPage()], plan: SpanFixtures.plan(.month))
    expectTarget(months, p(100, 800), nil, "of a month window is nil")
    expectTarget(months, p(100, 800), keeping: "m1-2026-10", nil, "of a month window keeping its page is nil")
    let years = SpanFixtures.window([DragPages.yearPage()], plan: SpanFixtures.plan(.year))
    expectTarget(years, p(100, 800), nil, "of a year window is nil")
}

// MARK: - From the finger to the write: paper points → minutes → moved (§3.4)

private func eventDragFingerChecks() {
    let week = WeekMemoFixtures.week(oct(7), .monday, memo: true)
    let dayPage = SpanFixtures.dayPages([oct(5)], events: [], now: DragPages.now)[0]
    let mon = oct(5)

    /// The finger's vertical difference in minutes on `page` from y0 to y1.
    func delta(_ page: any PageLayout, _ y0: CGFloat, _ y1: CGFloat) -> Double {
        (EventDrag.minute(in: page, atY: y1) ?? .nan) - (EventDrag.minute(in: page, atY: y0) ?? .nan)
    }

    // A finger that shakes 1–3 lu (and up to 9.9 lu on the week, 12.4 lu on the day) over 10:07 rewrites nothing (0i-54). These are
    // paper units, screen points at zoom 1 only; the promise in screen points at the iPhone's zoom is the slop's (eventDragSlopChecks).
    for dy: CGFloat in [-9.9, -3, -2, -1, 1, 2, 3, 9.9] {
        movedRow("10:07–11:07 with the finger \(dy) lu (pt at zoom 1) on the week is nil", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: delta(week, 850, 850 + dy), nil)
    }
    for dy: CGFloat in [-12.4, -3, 3, 12.4] {
        movedRow("10:07–11:07 with the finger \(dy) lu (pt at zoom 1) on the day is nil", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: delta(dayPage, 1060, 1060 + dy), nil)
    }
    movedRow("10:07–11:07 with the finger 10 lu down on the week (7.5 minutes) is 10:22–11:22", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: delta(week, 850, 860), (tk(5, 10, 22), tk(5, 11, 22)))
    movedRow("10:07–11:07 with the finger 10 lu up on the week is 9:52–10:52", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: delta(week, 850, 840), (tk(5, 9, 52), tk(5, 10, 52)))
    movedRow("10:07–11:07 with the finger 12.5 lu down on the day is 10:22–11:22", tk(5, 10, 7), tk(5, 11, 7), to: mon, by: delta(dayPage, 1060, 1072.5), (tk(5, 10, 22), tk(5, 11, 22)))
    movedRow("10:00–11:00 pressed at 10:30 and dropped over the week memo ends at 24:00", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta(week, 840, 2500), (tk(5, 23, 0), tk(5, 24, 0)))
    movedRow("10:00–11:00 pressed at 10:30 and dropped over the day's free memo ends at 24:00", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta(dayPage, 1050, 3000), (tk(5, 23, 0), tk(5, 24, 0)))
    movedRow("10:00–11:00 pressed at 10:30 and dropped above the paper starts at 0:00", tk(5, 10, 0), tk(5, 11, 0), to: mon, by: delta(week, 840, -200), (tk(5, 0, 0), tk(5, 1, 0)))

    // The joined window: pressed on w-2026-10-05's Monday at 10:30, the finger at (3100, 800) on w-2026-10-12's Tuesday.
    let span = DragPages.weekWindow(.monday)
    let press = EventDrag.target(in: span, at: CGPoint(x: 1400 + 100, y: 840))
    checkEqual(press.map { DragTarget(pageId: $0.pageId, day: $0.day, minute: $0.minute) }, DragTarget(pageId: "w-2026-10-05", day: mon, minute: 630),
               "event drag: target of the press at (1500, 840) is w-2026-10-05, Monday, 630")
    if let press, let carried = EventDrag.target(in: span, at: CGPoint(x: 3100, y: 800)),
       let kept = EventDrag.target(in: span, at: CGPoint(x: 3100, y: 800), keepingPage: press.pageId) {
        movedRow("10:00–11:00 carried to the next week's Tuesday and 30 minutes up is 10-13 9:30–10:30 (0i-4)", tk(5, 10, 0), tk(5, 11, 0), to: carried.day, by: carried.minute - press.minute,
                 (tk(13, 9, 30), tk(13, 10, 30)))
        movedRow("10:00–11:00 kept on its page (question 1 B) at the same point is Sunday 10-11 9:30–10:30", tk(5, 10, 0), tk(5, 11, 0), to: kept.day, by: kept.minute - press.minute,
                 (tk(11, 9, 30), tk(11, 10, 30)))
    } else {
        check(false, "event drag: the joined window gives the press's, the carried and the kept targets")
    }
    let days = DragPages.dayWindow()
    if let p0 = EventDrag.target(in: days, at: CGPoint(x: 300, y: 1050)), let p1 = EventDrag.target(in: days, at: CGPoint(x: 2100, y: 1000)) {
        movedRow("10:00–11:00 on the day window carried two pages right and 30 minutes up is 10-07 9:30–10:30", tk(5, 10, 0), tk(5, 11, 0), to: p1.day, by: p1.minute - p0.minute,
                 (tk(7, 9, 30), tk(7, 10, 30)))
    } else {
        check(false, "event drag: the day window gives the press's and the finger's targets")
    }
}

// MARK: - The finger's slop: screen points at the iPhone's zoom (§3.2, §3.4, §3.5, 0i-54)

private func eventDragSlopChecks() {
    checkEqual(EventDrag.touchSlop, 10, "event drag: the finger's slop is 10 pt, the long press's allowableMovement (§3.2)")

    // isPastSlop: the paper distance (Euclidean) × zoom against 10 pt; false for what is not finite and for a zoom ≤ 0.
    let o = CGPoint(x: 700, y: 850)
    let rows: [(String, CGPoint, CGPoint, CGFloat, Bool)] = [
        ("the press point itself at zoom 1", o, o, 1, false),
        ("9.99 lu down at zoom 1", o, CGPoint(x: 700, y: 859.99), 1, false),
        ("10 lu down at zoom 1", o, CGPoint(x: 700, y: 860), 1, true),
        ("10 lu up at zoom 1", o, CGPoint(x: 700, y: 840), 1, true),
        ("10 lu left at zoom 1", o, CGPoint(x: 690, y: 850), 1, true),
        ("10 lu right at zoom 1", o, CGPoint(x: 710, y: 850), 1, true),
        ("(6, 8) lu at zoom 1, 10 pt on the diagonal", o, CGPoint(x: 706, y: 858), 1, true),
        ("(6, 7.9) lu at zoom 1", o, CGPoint(x: 706, y: 857.9), 1, false),
        ("19.9 lu at zoom 0.5", o, CGPoint(x: 700, y: 869.9), 0.5, false),
        ("20 lu at zoom 0.5", o, CGPoint(x: 700, y: 870), 0.5, true),
        ("4.99 lu at zoom 2", o, CGPoint(x: 700, y: 854.99), 2, false),
        ("5 lu at zoom 2", o, CGPoint(x: 700, y: 855), 2, true),
        ("a NaN finger", o, CGPoint(x: CGFloat.nan, y: 850), 1, false),
        ("an infinite finger", o, CGPoint(x: 700, y: CGFloat.infinity), 1, false),
        ("a NaN press", CGPoint(x: 700, y: CGFloat.nan), CGPoint(x: 700, y: 2000), 1, false),
        ("zoom 0", o, CGPoint(x: 700, y: 2000), 0, false),
        ("a negative zoom", o, CGPoint(x: 700, y: 2000), -1, false),
        ("a NaN zoom", o, CGPoint(x: 700, y: 2000), CGFloat.nan, false),
        ("an infinite zoom", o, CGPoint(x: 700, y: 2000), CGFloat.infinity, false),
    ]
    for (label, press, finger, zoom, past) in rows {
        checkEqual(EventDrag.isPastSlop(from: press, to: finger, zoom: zoom), past, "event drag: isPastSlop of \(label) is \(past)")
    }

    // The iPhone's zooms: the week and the day at 等倍 (fit to width) for 375, 393 and 430 pt, and about 0.17 for the week in
    // landscape (its paper area is about 330 pt high: 330 ÷ 1920).
    let phoneWeek = ZoomPolicy.fitZoom(.week, viewportWidth: 393)
    let phoneDay = ZoomPolicy.fitZoom(.day, viewportWidth: 393)
    check(abs(phoneWeek - 0.280_714) < 0.000_001, "event drag: the iPhone's week at 等倍 (393 pt) is zoom 393 ÷ 1400 (\(phoneWeek))")
    check(abs(phoneDay - 0.393) < 0.000_001, "event drag: the iPhone's day at 等倍 (393 pt) is zoom 393 ÷ 1000 (\(phoneDay))")
    let zooms: [CGFloat] = [
        ZoomPolicy.fitZoom(.week, viewportWidth: 375), phoneWeek, ZoomPolicy.fitZoom(.week, viewportWidth: 430), 0.17,
        ZoomPolicy.fitZoom(.day, viewportWidth: 375), phoneDay, 0.5, 1, 2, 4,
    ]
    // A shake of up to 9.9 pt in any of 16 directions is not past the slop; 10.1 pt is, at every zoom.
    var miss: String?
    for zoom in zooms {
        for k in 0..<16 {
            let angle = CGFloat(k) * .pi / 8
            for (pt, past) in [(1, false), (3, false), (6, false), (9.9, false), (10.1, true), (40, true)] as [(CGFloat, Bool)] {
                let finger = CGPoint(x: o.x + cos(angle) * pt / zoom, y: o.y + sin(angle) * pt / zoom)
                if EventDrag.isPastSlop(from: o, to: finger, zoom: zoom) != past {
                    miss = "zoom \(zoom), \(pt) pt at \(k) × 22.5°"
                    break
                }
            }
            if miss != nil { break }
        }
        if miss != nil { break }
    }
    check(miss == nil, "event drag: isPastSlop of a finger up to 9.9 pt away in 16 directions is false and from 10.1 pt true at the iPhone's zooms and at 0.5–4 (first miss \(miss ?? "none"))")

    // Why the screen needs the slop: the paper minutes of a small shake at the iPhone's zoom are past the half step (7.5).
    let week = WeekMemoFixtures.week(oct(7), .monday, memo: true)
    let dayPage = SpanFixtures.dayPages([oct(5)], events: [], now: DragPages.now)[0]
    func delta(_ page: any PageLayout, _ y0: CGFloat, _ y1: CGFloat) -> Double {
        (EventDrag.minute(in: page, atY: y1) ?? .nan) - (EventDrag.minute(in: page, atY: y0) ?? .nan)
    }
    let weekShake = delta(week, 850, 850 + 3 / phoneWeek)
    check(weekShake > 7.5 && weekShake < 8.1, "event drag: a 3 pt shake on the iPhone's week at 等倍 is \(weekShake) paper minutes, past the half step")
    let dayShake = delta(dayPage, 1060, 1060 + 9 / phoneDay)
    check(dayShake > 7.5 && dayShake < 13.8, "event drag: a 9 pt shake on the iPhone's day at 等倍 is \(dayShake) paper minutes, past the half step")
    checkEqual(EventDrag.day(in: week, atX: 254 + 3 / phoneWeek), oct(6),
               "event drag: a 3 pt shake to the right of x 254 on the iPhone's week at 等倍 is over Tuesday's column (so the slop holds the day too)")

    // The screen's rule (§3.4, recorded in K's fix report): a latch from the lift, false at first and true from the first sample
    // past the slop. While it is false the screen passes the start's day and 0 minutes, then the finger's day and difference.
    // `samples` are the finger's offsets from the press in screen pt; the last is the release.
    func drop(_ page: any PageLayout, press: CGPoint, _ samples: [CGVector], zoom: CGFloat, _ start: Date, _ end: Date) -> (start: Date, end: Date)? {
        var latched = false
        var finger = press
        for s in samples {
            finger = CGPoint(x: press.x + s.dx / zoom, y: press.y + s.dy / zoom)
            latched = latched || EventDrag.isPastSlop(from: press, to: finger, zoom: zoom)
        }
        let startDay = DayKey(start, calendar: tokyo)
        let day = latched ? (EventDrag.day(in: page, atX: finger.x) ?? startDay) : startDay
        let minutes = latched ? delta(page, press.y, finger.y) : 0
        return EventDrag.moved(start: start, end: end, toDay: day, deltaMinutes: minutes, calendar: tokyo)
    }
    func v(_ dx: CGFloat, _ dy: CGFloat) -> CGVector { CGVector(dx: dx, dy: dy) }
    let press = CGPoint(x: 160, y: 850)
    let (s0, e0) = (tk(5, 10, 7), tk(5, 11, 7))
    let shakes: [(String, [CGVector], (Date, Date)?)] = [
        ("shaken 3 pt down and released", [v(0, 3)], nil),
        ("shaken 3 pt up and released", [v(0, -3)], nil),
        ("shaken up to 9 pt and released 2 pt down", [v(0, 3), v(0, -3), v(0, 9), v(2, -6), v(0, 2)], nil),
        ("shaken 9.9 pt down and released there", [v(0, 9.9)], nil),
        ("taken 12 pt down and released there (32 minutes)", [v(0, 12)], (tk(5, 10, 37), tk(5, 11, 37))),
        ("taken 12 pt down and brought back to 6 pt (16 minutes: the first step stays reachable)", [v(0, 12), v(0, 6)], (tk(5, 10, 22), tk(5, 11, 22))),
        ("taken 12 pt down and brought back to 3 pt (past the slop, the difference rules)", [v(0, 12), v(0, 3)], (tk(5, 10, 22), tk(5, 11, 22))),
        ("taken 12 pt down and brought back to 0.5 pt", [v(0, 12), v(0, 0.5)], nil),
    ]
    for (label, samples, expected) in shakes {
        expectTimes(drop(week, press: press, samples, zoom: phoneWeek, s0, e0), expected,
                    "moved through the slop: 10:07–11:07 on the iPhone's week at 等倍 \(label)")
    }
    expectTimes(drop(week, press: CGPoint(x: 254, y: 850), [v(3, 0)], zoom: phoneWeek, s0, e0), nil,
                "moved through the slop: 10:07–11:07 pressed at x 254 on the iPhone's week at 等倍 and shaken 3 pt right stays on Monday")
    expectTimes(drop(week, press: CGPoint(x: 254, y: 850), [v(12, 0)], zoom: phoneWeek, s0, e0), (tk(6, 10, 7), tk(6, 11, 7)),
                "moved through the slop: 10:07–11:07 pressed at x 254 on the iPhone's week at 等倍 and taken 12 pt right is Tuesday 10:07–11:07")
    expectTimes(drop(week, press: press, [v(0, 3)], zoom: 0.17, s0, e0), nil,
                "moved through the slop: 10:07–11:07 on the iPhone's week in landscape (0.17) shaken 3 pt is nil")
    expectTimes(drop(dayPage, press: CGPoint(x: 300, y: 1060), [v(0, 9)], zoom: phoneDay, s0, e0), nil,
                "moved through the slop: 10:07–11:07 on the iPhone's day at 等倍 shaken 9 pt is nil")
    expectTimes(drop(dayPage, press: CGPoint(x: 300, y: 1060), [v(0, 12)], zoom: phoneDay, s0, e0), (tk(5, 10, 22), tk(5, 11, 22)),
                "moved through the slop: 10:07–11:07 on the iPhone's day at 等倍 taken 12 pt down (18 minutes) is 10:22–11:22")
    // At zoom 1 the slop's edge (10 pt = 10 lu = 7.5 minutes on the week) is the half step itself, so the rows above hold as they are.
    expectTimes(drop(week, press: press, [v(0, 9.9)], zoom: 1, s0, e0), nil,
                "moved through the slop: 10:07–11:07 on the week at zoom 1 shaken 9.9 pt is nil")
    expectTimes(drop(week, press: press, [v(0, 10)], zoom: 1, s0, e0), (tk(5, 10, 22), tk(5, 11, 22)),
                "moved through the slop: 10:07–11:07 on the week at zoom 1 taken 10 pt down is 10:22–11:22")

    // A handle shaken 3 pt: the latch stays false, so the screen passes 0 and resized writes nothing (without the latch the
    // 8 paper minutes would pull the end 15).
    let handleFinger = CGPoint(x: press.x, y: press.y + 3 / phoneWeek)
    let handleLatched = EventDrag.isPastSlop(from: press, to: handleFinger, zoom: phoneWeek)
    check(!handleLatched, "event drag: a handle shaken 3 pt on the iPhone's week at 等倍 is not past the slop")
    resizedRow("of 10:07–11:07's end shaken 3 pt on the iPhone's week at 等倍, through the slop, is nil", s0, e0, .end,
               by: handleLatched ? delta(week, press.y, handleFinger.y) : 0, nil)
}

// MARK: - autoScrollSpeed (§3.4, 0i-50)

private func eventDragAutoScrollChecks() {
    let top = EventDrag.autoScrollMaxSpeed
    let rows: [(CGFloat, CGFloat)] = [
        (44, 0), (44.0001, 0), (45, 0), (100, 0), (.infinity, 0), (.greatestFiniteMagnitude, 0), (.nan, 0),
        (0, top), (-0.0001, top), (-20, top), (-.infinity, top), (-.greatestFiniteMagnitude, top),
        (22, top / 4), (11, top * 9 / 16), (33, top / 16),
    ]
    for (distance, speed) in rows {
        checkEqual(EventDrag.autoScrollSpeed(distanceToEdge: distance), speed, "event drag: autoScrollSpeed at \(distance) pt is \(speed) (0 from 44, the top at the edge and outside it)")
    }
    let near = EventDrag.autoScrollSpeed(distanceToEdge: 43.9)
    check(near > 0 && near < top / 1000, "event drag: autoScrollSpeed just inside the band (43.9 pt) starts gently (\(near))")
    let edge = EventDrag.autoScrollSpeed(distanceToEdge: 0.001)
    check(edge < top && edge > top * 0.999, "event drag: autoScrollSpeed at 0.001 pt is just below the top (\(edge))")

    // Monotonic: never faster farther from the edge, and strictly faster nearer inside the band.
    var bad: CGFloat?
    var last = CGFloat.infinity
    for k in 0...280 {
        let d = -10 + CGFloat(k) / 4
        let v = EventDrag.autoScrollSpeed(distanceToEdge: d)
        if v > last || v < 0 || v > top || (d > 0 && d <= 44 && v >= last) {
            bad = d
            break
        }
        last = v
    }
    check(bad == nil, "event drag: autoScrollSpeed from −10 to 60 pt is monotonic, strictly inside the band (first miss \(bad.map { "\($0)" } ?? "none"))")
}
