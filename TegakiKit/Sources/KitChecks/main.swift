// KitChecks: re-runs the key checks of TegakiKit as a plain executable, so they can run on a Mac
// that has only the Command Line Tools (no XCTest). `swift run KitChecks` exits 1 on any failure.
// The XCTest targets (Tests/) cover the same ground plus edge cases and run on CI.
import Foundation
import CoreGraphics
import Layout
import Holidays
import InkModel
import Access
import Compat10
import CompatFixtures

// 1.3: the output goes out a line at a time. CI pipes it (`| tee`), so it would otherwise sit in the
// buffer and be lost with every FAIL line and section heading when a check traps (a precondition of the
// compat-span fixture maker), leaving only the trap's message in the log.
setvbuf(stdout, nil, _IOLBF, 0)

// MARK: - 1.1: --write-compat-fixtures [--out <folder>] (M7A_CONTRACT §1.4, §7.1)
//
// Writes K's golden fixtures with the new code (the small ones, the large ones made again and
// digests.json) into TegakiKit/Tests/Fixtures/compat11/ or <folder>, lists each file as new,
// unchanged or changed, and exits without running the checks. The fixtures of P (ledger-*.json) and
// U (screenshot-*.json) are never written, removed or compared (0-23).
if CommandLine.arguments.contains("--write-compat-fixtures") {
    let arguments = CommandLine.arguments
    var folder = CompatFixtures.committedFolder
    if let i = arguments.firstIndex(of: "--out") {
        guard i + 1 < arguments.count else {
            print("KitChecks: --out needs a folder")
            exit(2)
        }
        folder = URL(fileURLWithPath: arguments[i + 1], isDirectory: true)
    }
    do {
        let results = try CompatFixtures.write(to: folder)
        for (name, result) in results {
            print("\(result.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0))\(name)")
        }
        let changed = results.filter { $0.result == .changed }.count
        let new = results.filter { $0.result == .new }.count
        print("KitChecks: wrote the compat fixtures to \(folder.path) (\(results.count) files: \(new) new, \(changed) changed)")
        exit(0)
    } catch {
        print("KitChecks: writing the compat fixtures failed: \(error)")
        exit(1)
    }
}

// 1.3: --write-compat-span-fixtures [--out <folder>] does the same for TegakiKit/Tests/Fixtures/compat-span/
// (docs/M7C_CONTRACT.md §4.2, §6.3; SpanInkChecks.swift).
if CommandLine.arguments.contains("--write-compat-span-fixtures") { writeCompatSpanFixtures() }

// 1.4.3: --write-compat-span-143-fixtures [--out <folder>] does the same for TegakiKit/Tests/Fixtures/compat-span-143/
// (docs/R1_4_3_CONTRACT.md §8.3, 0g-30; CompatSpan143Checks.swift).
if CommandLine.arguments.contains("--write-compat-span-143-fixtures") { writeCompatSpan143Fixtures() }

// 1.7: --write-compat-span-17 [<folder>] does the same for TegakiKit/Tests/Fixtures/compat-span-17/, the pages with the items of
// 1.7 (docs/R1_7_CONTRACT.md §4.2, 0q-35; CompatSpan17Fixtures.swift, PaperItemChecks.swift).
if CommandLine.arguments.contains("--write-compat-span-17") { writeCompatSpan17Fixtures() }

// 1.8: --write-compat-relief [<folder>] does the same for TegakiKit/Tests/Fixtures/compat-relief/, the pages wa-, da-, dc-, ec-
// (docs/R1_8_CONTRACT.md §5.4; CompatRelief18Fixtures.swift, CompatRelief18Checks.swift).
if CommandLine.arguments.contains("--write-compat-relief") { writeCompatReliefFixtures() }

// 1.4: --span-state <kind> <class> <orientation> <w>x<h> [cap|nocap] prints one paper area's window plan and exits without
// running the checks (docs/M7D_CONTRACT.md §3.3 gate 3 (b), §4.6; DuoChecks.swift).
runSpanStateIfAsked()

// MARK: - Tiny check harness

var failures: [String] = []
var passed = 0

func check(_ condition: @autoclosure () -> Bool, _ message: String) {
    if condition() {
        passed += 1
    } else {
        failures.append(message)
        print("FAIL: \(message)")
    }
}

func checkEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String) {
    if actual == expected {
        passed += 1
    } else {
        failures.append(message)
        print("FAIL: \(message)\n      got      \(actual)\n      expected \(expected)")
    }
}

func section(_ name: String) {
    print("== \(name)")
}

// MARK: - Fixtures (a fixed calendar keeps every date deterministic)

var tokyo = Calendar(identifier: .gregorian)
tokyo.timeZone = TimeZone(identifier: "Asia/Tokyo")!
tokyo.locale = Locale(identifier: "ja_JP")

func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 0, _ mi: Int = 0) -> Date {
    var c = DateComponents()
    c.year = y
    c.month = m
    c.day = d
    c.hour = h
    c.minute = mi
    return tokyo.date(from: c)!
}

func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

/// Local midnight of October `n` 2026 (n may exceed 31).
func october(_ n: Int, _ h: Int = 0, _ mi: Int = 0) -> Date {
    let base = tokyo.date(byAdding: .day, value: n - 1, to: date(2026, 10, 1))!
    return tokyo.date(byAdding: .minute, value: h * 60 + mi, to: base)!
}

/// All-day event covering [startDay, endDayExclusive) of October 2026.
func allDay(_ id: String, _ startDay: Int, _ endDayExclusive: Int, title: String? = nil) -> LayoutEvent {
    LayoutEvent(id: id, title: title ?? id, allDay: true, start: october(startDay), end: october(endDayExclusive), colorHex: "#33b679", calendarId: "primary")
}

/// Timed event on October `d` 2026 from sh:sm to eh:em (end on `endDay` when given).
func timed(_ id: String, _ d: Int, _ sh: Int, _ sm: Int, _ eh: Int, _ em: Int, endDay: Int? = nil, title: String? = nil) -> LayoutEvent {
    LayoutEvent(id: id, title: title ?? id, allDay: false, start: october(d, sh, sm), end: october(endDay ?? d, eh, em), colorHex: "#039be5", calendarId: "primary")
}

func layout(_ events: [LayoutEvent], ink: [CellKey: CGFloat] = [:], now: Date = date(2026, 10, 12, 12)) -> MonthPageLayout {
    MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: ink, now: now, calendar: tokyo))
}

/// Deterministic xorshift64* generator.
struct Rng {
    var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed }
    mutating func next() -> UInt64 {
        state ^= state >> 12
        state ^= state << 25
        state ^= state >> 27
        return state &* 2_685_821_657_736_338_717
    }
    mutating func int(_ n: Int) -> Int { Int(next() % UInt64(max(1, n))) }
    mutating func double() -> Double { Double(next() >> 11) / Double(UInt64(1) << 53) }
}

// MARK: - Row height formula

section("row height")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: 0), 175, "empty row is the base height")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 2, maxChips: 1, inkBottom: 0), 175, "28 + 50 + 20 + 40 = 138 < 175")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 3, maxChips: 3, inkBottom: 0), 203, "28 + 75 + 60 + 40")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 10, maxChips: 3, inkBottom: 0), 378, "28 + 250 + 60 + 40")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: 300), 312, "ink bottom + 12")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: 160), 175, "ink bottom 160 + 12 < 175")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: 5000), 1200, "capped at 1200")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 60, maxChips: 3, inkBottom: 0), 1200, "content capped at 1200")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: .nan), 175, "NaN ink bottom is ignored")
checkEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: -50), 175, "negative ink bottom is ignored")
checkEqual(MonthLayoutEngine.memoHeight(inkBottom: 0), 6000, "memo: open to its full length from the start (1.1.1)")
checkEqual(MonthLayoutEngine.memoHeight(inkBottom: 900), 6000, "memo: ink bottom 900 stays inside the 6,000 (1.1.1)")
check(MonthLayoutEngine.shownChipCount(for: 3) == (3, 0), "3 timed events: all shown")
check(MonthLayoutEngine.shownChipCount(for: 4) == (2, 2), "4 timed events: 2 + 「+2件」")
check(MonthLayoutEngine.shownChipCount(for: 9) == (2, 7), "9 timed events: 2 + 「+7件」")

// MARK: - 42-day grid, October 2026

section("grid October 2026")
do {
    let page = layout([])
    checkEqual(page.rows.count, 6, "always 6 rows")
    checkEqual(page.rows[0].days.first, day(2026, 9, 28), "grid starts on Monday 9/28")
    checkEqual(page.rows[0].days[3], day(2026, 10, 1), "10/1 is the 4th cell")
    checkEqual(page.rows[5].days.last, day(2026, 11, 8), "grid ends on Sunday 11/8")
    checkEqual(page.rows.map(\.days.count), [7, 7, 7, 7, 7, 7], "7 days per row")
    checkEqual(page.rows[0].days.map(\.weekday), [1, 2, 3, 4, 5, 6, 0], "Monday ... Sunday")
    checkEqual(page.cells.count, 43, "42 days + memo")
    checkEqual(page.size, CGSize(width: 1400, height: 7050), "empty month: 6 × 175 + 6,000 (1.1.1: the memo area is open from the start)")
    checkEqual(page.rows.map { $0.frame.minY }, [0, 175, 350, 525, 700, 875], "rows stack")
    checkEqual(page.memo, CGRect(x: 0, y: 1050, width: 1400, height: 6000), "memo below the grid")
    checkEqual(page.cells[.day(day(2026, 10, 1))], CGRect(x: 600, y: 0, width: 200, height: 175), "cell rect of 10/1")
    checkEqual(page.cells[.memo], page.memo, "memo cell")
    checkEqual(page.dateLabels.count, 42, "a label per day")
    checkEqual(page.allDayBars.count, 0, "no bars")
    checkEqual(page.timedChips.count, 0, "no chips")

    let labels = Dictionary(uniqueKeysWithValues: page.dateLabels.map { ($0.day, $0) })
    checkEqual(labels[day(2026, 10, 12)]?.holidayName, "スポーツの日", "holiday name on 10/12")
    checkEqual(labels[day(2026, 10, 12)]?.tone, .sundayOrHoliday, "holiday tone")
    checkEqual(labels[day(2026, 10, 12)]?.isToday, true, "today mark")
    checkEqual(labels[day(2026, 10, 11)]?.tone, .sundayOrHoliday, "Sunday tone")
    checkEqual(labels[day(2026, 10, 10)]?.tone, .saturday, "Saturday tone")
    checkEqual(labels[day(2026, 10, 9)]?.tone, .normal, "weekday tone")
    checkEqual(labels[day(2026, 9, 30)]?.inMonth, false, "9/30 is outside the month")
    checkEqual(labels[day(2026, 10, 1)]?.inMonth, true, "10/1 is inside the month")
    checkEqual(labels[day(2026, 10, 1)]?.frame, CGRect(x: 604, y: 4, width: 192, height: 24), "date label frame")
    checkEqual(page.dateLabels.filter(\.isToday).count, 1, "exactly one today")

    checkEqual(page.cell(at: CGPoint(x: 650, y: 10)), .day(day(2026, 10, 1)), "cell(at:) in row 0")
    checkEqual(page.cell(at: CGPoint(x: 1400, y: 180)), .day(day(2026, 10, 11)), "right edge belongs to the last column")
    checkEqual(page.cell(at: CGPoint(x: 100, y: 1100)), .memo, "memo area")
    checkEqual(page.cell(at: CGPoint(x: -1, y: 10)), nil, "left of the paper")
    checkEqual(page.cell(at: CGPoint(x: 10, y: 7050)), nil, "below the paper")
    checkEqual(page.cell(at: CGPoint(x: 10, y: 7049)), .memo, "last point of the memo area")
    checkEqual(MonthLayoutEngine.paperPoint(of: .day(day(2026, 10, 6)), in: page), CGPoint(x: 200, y: 175), "paperPoint")
    checkEqual(MonthLayoutEngine.cellRelative(CGPoint(x: 250, y: 200), cell: .day(day(2026, 10, 6)), in: page), CGPoint(x: 50, y: 25), "cellRelative")
}

// MARK: - Lane packing (expectations copied from the web tests, tests/event-layout.test.mjs)

section("all-day lane packing")
let weekDays = (4...10).map { day(2026, 10, $0) } // Sun 10/4 – Sat 10/10, as in the web tests

func lanes(_ events: [LayoutEvent], days: [DayKey] = weekDays) -> [String: [Int]] {
    var out: [String: [Int]] = [:]
    for span in MonthLayoutEngine.packAllDayLanes(events: events, days: days, calendar: tokyo) {
        out[span.event.id] = [span.startCol, span.endCol, span.lane]
    }
    return out
}

func laneOrder(_ events: [LayoutEvent], days: [DayKey] = weekDays) -> [[Any]] {
    MonthLayoutEngine.packAllDayLanes(events: events, days: days, calendar: tokyo).map { [$0.event.id, $0.startCol, $0.endCol, $0.lane] }
}

checkEqual(lanes([allDay("single", 6, 7)]), ["single": [2, 2, 0]], "single day")
checkEqual(lanes([allDay("before", 1, 6)]), ["before": [0, 1, 0]], "starts before the week")
checkEqual(lanes([allDay("after", 9, 15)]), ["after": [5, 6, 0]], "continues after the week")
checkEqual(lanes([allDay("whole", 1, 20)]), ["whole": [0, 6, 0]], "covers the whole week")
checkEqual(lanes([allDay("endsAtStart", 3, 4), allDay("startsAtEnd", 11, 12)]), [:], "exclusive ends")
checkEqual(lanes([allDay("lastDay", 10, 11)]), ["lastDay": [6, 6, 0]], "last day of the week")
checkEqual(lanes([timed("48h", 4, 0, 0, 0, 0, endDay: 6), allDay("ad", 5, 6)]), ["ad": [1, 1, 0]], "long timed events are excluded")
checkEqual(
    lanes([allDay("A", 5, 8), allDay("B", 6, 7), allDay("C", 8, 9), allDay("D", 7, 8)]),
    ["A": [1, 3, 0], "B": [2, 2, 1], "D": [3, 3, 1], "C": [4, 4, 0]],
    "overlapping spans stack and free lanes are reused"
)
checkEqual(lanes([allDay("X", 4, 6), allDay("Y", 6, 8)]), ["X": [0, 1, 0], "Y": [2, 3, 0]], "adjacent spans share a lane")
checkEqual(
    laneOrder([allDay("short", 4, 5), allDay("long", 4, 8), allDay("mid", 4, 6)]).map { "\($0[0]):\($0[3])" },
    ["long:0", "mid:1", "short:2"],
    "longer span first in the same start column"
)
checkEqual(
    laneOrder([allDay("today", 4, 5), allDay("since", 1, 6)]).map { "\($0[0]):\($0[1]),\($0[2]),\($0[3])" },
    ["since:0,1,0", "today:0,0,1"],
    "a span clipped at the week start counts from column 0"
)
checkEqual(
    laneOrder([allDay("r0b", 9, 10), allDay("r1", 4, 6), allDay("r0a", 4, 7)]).map { "\($0[0]):\($0[3]),\($0[1])" },
    ["r0a:0,0", "r0b:0,5", "r1:1,0"],
    "sorted by lane then column"
)
checkEqual(lanes([allDay("a", 4, 5)], days: []), [:], "no days")
do {
    let inverted = LayoutEvent(id: "inv", title: "inv", allDay: true, start: october(6), end: october(5), colorHex: "#000000", calendarId: "c")
    checkEqual(lanes([inverted]), ["inv": [2, 2, 0]], "an inverted all-day event is a single day")
}
checkEqual(lanes([allDay("a", 1, 10), allDay("b", 4, 5)], days: [day(2026, 10, 4)]), ["a": [0, 0, 0], "b": [0, 0, 1]], "single-day range")

do {
    // Random no-overlap check (seeded, 300 rounds like the web test).
    var rng = Rng(seed: 7)
    var overlapFree = true
    var inRange = true
    for _ in 0..<300 {
        let count = 1 + rng.int(10)
        let events = (0..<count).map { i -> LayoutEvent in
            let s = 1 + rng.int(14)
            return allDay("e\(i)", s, s + 1 + rng.int(5))
        }
        let out = MonthLayoutEngine.packAllDayLanes(events: events, days: weekDays, calendar: tokyo)
        for span in out where !(span.startCol >= 0 && span.startCol <= span.endCol && span.endCol <= 6) { inRange = false }
        for i in out.indices {
            for j in out.indices where j > i && out[i].lane == out[j].lane {
                if !(out[i].endCol < out[j].startCol || out[j].endCol < out[i].startCol) { overlapFree = false }
            }
        }
    }
    check(inRange, "random spans stay inside the week")
    check(overlapFree, "random spans never overlap within a lane")
}

// MARK: - Bars, chips and hit testing

section("bars, chips, hit testing")
do {
    // Row 1 = Mon 10/5 ... Sun 10/11.
    let trip = allDay("trip", 5, 8, title: "出張") // Mon–Wed
    let dentist = allDay("dentist", 6, 7, title: "歯医者") // Tue, overlaps trip → lane 1
    let meeting = timed("meeting", 6, 9, 0, 10, 0, title: "会議")
    let page = layout([trip, dentist, meeting])

    checkEqual(page.rows[1].laneCount, 2, "two lanes in row 1")
    checkEqual(page.rows[1].maxChips, 1, "one chip in row 1")
    checkEqual(page.rows[1].frame.height, 175, "28 + 50 + 20 + 40 = 138 → base 175")
    checkEqual(page.rows[0].laneCount, 0, "row 0 untouched")

    let bars = Dictionary(uniqueKeysWithValues: page.allDayBars.map { ($0.eventId, $0) })
    checkEqual(bars["trip"]?.frame, CGRect(x: 4, y: 175 + 28, width: 592, height: 22), "trip bar frame")
    checkEqual(bars["trip"]?.lane, 0, "trip lane")
    checkEqual(bars["trip"]?.row, 1, "trip row")
    checkEqual(bars["trip"]?.continuesLeft, false, "trip starts in the row")
    checkEqual(bars["trip"]?.continuesRight, false, "trip ends in the row")
    checkEqual(bars["dentist"]?.frame, CGRect(x: 204, y: 175 + 28 + 25, width: 192, height: 22), "dentist bar frame (lane 1)")
    checkEqual(bars["trip"]?.title, "出張", "bar title")

    checkEqual(page.timedChips.count, 1, "one chip")
    let chip = page.timedChips[0]
    checkEqual(chip.frame, CGRect(x: 204, y: 175 + 28 + 50, width: 192, height: 20), "chip below the lanes")
    checkEqual(chip.timeText, "9:00", "chip time")
    checkEqual(chip.title, "会議", "chip title")
    checkEqual(chip.eventId, "meeting", "chip event")
    checkEqual(chip.day, day(2026, 10, 6), "chip day")
    checkEqual(chip.moreCount, 0, "ordinary chip")

    checkEqual(page.hit(at: CGPoint(x: 300, y: 175 + 28 + 50 + 10)), .timedChip("meeting"), "hit chip")
    checkEqual(page.hit(at: CGPoint(x: 100, y: 175 + 28 + 10)), .allDayBar("trip"), "hit bar lane 0")
    checkEqual(page.hit(at: CGPoint(x: 300, y: 175 + 28 + 25 + 10)), .allDayBar("dentist"), "hit bar lane 1")
    checkEqual(page.hit(at: CGPoint(x: 10, y: 175 + 10)), .date(day(2026, 10, 5)), "hit date label")
    checkEqual(page.hit(at: CGPoint(x: 100, y: 175 + 150)), nil, "hit empty ink area")
    checkEqual(page.hit(at: CGPoint(x: 100, y: 10)), .date(day(2026, 9, 28)), "hit date in row 0")
    checkEqual(page.hit(at: CGPoint(x: 100, y: 1100)), nil, "memo hits nothing")

    // A week-spanning event splits into two bars with open ends.
    let long = allDay("long", 9, 15, title: "長い")
    let page2 = layout([long])
    let longBars = page2.allDayBars.filter { $0.eventId == "long" }.sorted { $0.row < $1.row }
    checkEqual(longBars.count, 2, "two bars for a week-crossing event")
    checkEqual(longBars[0].row, 1, "first bar in row 1")
    checkEqual(longBars[0].frame.minX, 4 * 200 + 4, "first bar starts Friday")
    checkEqual(longBars[0].frame.maxX, 1400 - 4, "first bar runs to the right edge")
    checkEqual(longBars[0].continuesRight, true, "first bar continues right")
    checkEqual(longBars[0].continuesLeft, false, "first bar starts here")
    checkEqual(longBars[1].row, 2, "second bar in row 2")
    checkEqual(longBars[1].frame.minX, 4, "second bar starts Monday")
    checkEqual(longBars[1].frame.maxX, 3 * 200 - 4, "second bar ends Wednesday 10/14 (end 10/15 is exclusive)")
    checkEqual(longBars[1].continuesLeft, true, "second bar continues left")
    checkEqual(longBars[1].continuesRight, false, "second bar ends here")
}

do {
    // Chip cap, ordering and 「+n件」 (Web 版と同じ: 3 件までは全部、4 件以上は 2 件＋「+n件」).
    let four = [timed("e14", 6, 14, 0, 15, 0), timed("e09", 6, 9, 0, 10, 0), timed("e11", 6, 11, 0, 12, 0), timed("e08", 6, 8, 30, 9, 0)]
    let page = layout(four)
    let chips = page.timedChips.filter { $0.day == day(2026, 10, 6) }
    checkEqual(chips.count, 3, "4 events → 3 chips")
    checkEqual(chips.map(\.timeText), ["8:30", "9:00", ""], "earliest two, then the more chip")
    checkEqual(chips.map { $0.eventId ?? "-" }, ["e08", "e09", "-"], "chip ids")
    checkEqual(chips[2].title, "+2件", "more chip title")
    checkEqual(chips[2].moreCount, 2, "more count")
    checkEqual(chips[2].frame, CGRect(x: 204, y: 175 + 28 + 40, width: 192, height: 20), "more chip is the third slot")
    checkEqual(page.rows[1].maxChips, 3, "maxChips counts the more chip")
    checkEqual(page.rows[1].frame.height, 175, "28 + 0 + 60 + 40 = 128 → 175")
    checkEqual(page.hit(at: CGPoint(x: 300, y: 175 + 28 + 40 + 5)), .moreChips(day(2026, 10, 6)), "hit the more chip")

    let three = Array(four.prefix(3))
    let chips3 = layout(three).timedChips.filter { $0.day == day(2026, 10, 6) }
    checkEqual(chips3.map(\.timeText), ["9:00", "11:00", "14:00"], "3 events → all shown in start order")

    // Overnight event: "9:00" on the first day, "〜11:00" on the next, "" when it covers a whole day.
    let overnight = timed("night", 6, 21, 0, 11, 0, endDay: 7)
    let nightChips = layout([overnight]).timedChips.sorted { $0.day < $1.day }
    checkEqual(nightChips.map(\.timeText), ["21:00", "〜11:00"], "overnight event time texts")
    let threeDays = timed("3d", 6, 21, 0, 11, 0, endDay: 8)
    let threeDayChips = layout([threeDays]).timedChips.sorted { $0.day < $1.day }
    checkEqual(threeDayChips.map(\.timeText), ["21:00", "", "〜11:00"], "a day fully covered has no time text")
    checkEqual(threeDayChips.map(\.day), [day(2026, 10, 6), day(2026, 10, 7), day(2026, 10, 8)], "a chip per day")

    // Rows with many lanes and chips grow; the rows below move down by the same amount.
    var busy: [LayoutEvent] = []
    for i in 0..<3 { busy.append(allDay("ad\(i)", 13, 15, title: "ad\(i)")) } // Tue 10/13–Wed 10/14 in row 2
    for i in 0..<5 { busy.append(timed("t\(i)", 13, 8 + i, 0, 9 + i, 0)) }
    let busyPage = layout(busy)
    checkEqual(busyPage.rows[2].laneCount, 3, "three stacked lanes")
    checkEqual(busyPage.rows[2].maxChips, 3, "chips capped at 3")
    checkEqual(busyPage.rows[2].frame.height, 28 + 75 + 60 + 40, "row grows to 203")
    checkEqual(busyPage.rows[3].frame.minY, 175 * 2 + 203, "next row moves down")
    checkEqual(busyPage.rows[1].frame.minY, 175, "rows above are untouched")
    checkEqual(busyPage.size.height, 175 * 5 + 203 + 6000, "paper grows")
}

// MARK: - Ink bottoms grow rows; scroll delta

section("ink bottoms and scroll delta")
do {
    let plain = layout([])
    let inked = layout([], ink: [.day(day(2026, 10, 14)): 300, .memo: 900])
    checkEqual(inked.rows[2].frame.height, 312, "ink bottom 300 + 12 grows row 2")
    checkEqual(inked.rows[3].frame.minY, 525 + 137, "row 3 moves down by 137")
    checkEqual(inked.rows[1].frame, plain.rows[1].frame, "row 1 unchanged")
    checkEqual(inked.memo.minY, 1050 + 137, "memo moves down")
    checkEqual(inked.memo.height, 6000, "memo: ink 900 stays inside the 6,000 (1.1.1)")
    checkEqual(inked.size.height, 1050 + 137 + 6000, "paper height")
    checkEqual(inked.cells[.day(day(2026, 10, 20))]?.minY, 525 + 137, "cell rects follow the rows")

    checkEqual(MonthLayoutEngine.scrollDelta(old: plain, new: inked, topVisibleY: 600), 137, "a row below the change moves down")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plain, new: inked, topVisibleY: 100), 0, "a row above the change stays")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plain, new: inked, topVisibleY: 360), 0, "the changed row itself keeps its top")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plain, new: inked, topVisibleY: 1100), 137, "the memo area moves down")
    checkEqual(MonthLayoutEngine.scrollDelta(old: inked, new: plain, topVisibleY: 700), -137, "shrinking moves up")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plain, new: inked, topVisibleY: -5), 0, "above the paper")

    // The row never shrinks below the ink even when events disappear.
    let withEvents = layout([timed("a", 13, 9, 0, 10, 0), timed("b", 13, 10, 0, 11, 0), timed("c", 13, 11, 0, 12, 0)], ink: [.day(day(2026, 10, 13)): 250])
    checkEqual(withEvents.rows[2].frame.height, 262, "ink (250 + 12) wins over chips (128) and base (175)")
}

// MARK: - InkModel

section("ink model")

func point(_ x: Double, _ y: Double, dt: Int = 0, size: Double = 3.5, force: Double = 0.5) -> InkPoint {
    InkPoint(x: CGFloat(x), y: CGFloat(y), dtMs: dt, sizeW: CGFloat(size), sizeH: CGFloat(size), opacity: 1, force: CGFloat(force), azimuth: 1.5708, altitude: 0.7854)
}

func stroke(_ id: String, cell: CellKey = .day(day(2026, 10, 4)), tool: InkTool = .pen, color: String = "#1f2937", t: Int = 1_760_150_400_123, dev: String? = "ipad-1", points: [InkPoint]? = nil) -> InkStroke {
    InkStroke(id: id, cell: cell, tool: tool, color: color, t: t, dev: dev, points: points ?? [point(10, 20), point(30.06, 40.04, dt: 16), point(50, 90, dt: 32)])
}

do {
    // Rounding on construction.
    let p = InkPoint(x: 10.04, y: 20.06, dtMs: 5, sizeW: 3.456, sizeH: 3.454, opacity: 0.999, force: 0.123, azimuth: 1.23456, altitude: 0.98765)
    checkEqual(p.x, 10.0, "x rounded to 0.1")
    checkEqual(p.y, 20.1, "y rounded to 0.1")
    checkEqual(p.sizeW, 3.46, "size rounded to 0.01")
    checkEqual(p.sizeH, 3.45, "size rounded to 0.01 (down)")
    checkEqual(p.opacity, 1.0, "opacity rounded to 0.01")
    checkEqual(p.force, 0.12, "force rounded to 0.01")
    checkEqual(p.azimuth, 1.235, "azimuth rounded to 0.001")
    checkEqual(p.altitude, 0.988, "altitude rounded to 0.001")
    checkEqual(InkPoint.points(fromFlat: InkPoint.flat([p])), [p], "flat round trip")
    checkEqual(InkPoint.points(fromFlat: [1, 2, 3]).count, 0, "a partial point is ignored")
    checkEqual(InkPoint.points(fromFlat: [Double.nan, 2, 0, 1, 1, 1, 1, 0, 0, 5, 6, 0, 1, 1, 1, 1, 0, 0]).count, 1, "a bad point is dropped")

    checkEqual(InkStroke.normalizeColor("#ABC"), "#aabbcc", "short colour expands")
    checkEqual(InkStroke.normalizeColor("#1F2937"), "#1f2937", "colour lower-cased")
    checkEqual(InkStroke.normalizeColor("red"), nil, "named colour rejected")
    checkEqual(stroke("x", color: "garbage").color, "#1f2937", "bad colour → tool default")
    checkEqual(stroke("x", tool: .marker, color: "").color, "#fde047", "marker default colour")
    checkEqual(stroke("x", t: 1_760_150_400_123).inkStart, Date(timeIntervalSince1970: 1_760_150_400.123), "inkStart derives from t")
}

do {
    // add / remove / liveStrokes order / inkBottoms.
    var page = InkPage.empty(pageId: "m1-2026-10")
    page.add(stroke("pen-late", t: 300))
    page.add(stroke("marker", tool: .marker, t: 500, points: [point(0, 100, size: 18), point(5, 120, size: 18)]))
    page.add(stroke("pen-early", t: 100))
    page.add(stroke("memo", cell: .memo, t: 200, points: [point(0, 50), point(10, 60.5)]))
    checkEqual(page.liveStrokes.map(\.id), ["marker", "pen-early", "memo", "pen-late"], "markers first, then pens by t")
    checkEqual(page.updatedAt, 500, "updatedAt follows the latest t")
    let bottoms = page.inkBottoms()
    checkEqual(bottoms[.day(day(2026, 10, 4))], 129, "max(90 + 1.75, 120 + 9)")
    checkEqual(bottoms[.memo], 62.25, "memo bottom 60.5 + 1.75")

    page.remove(ids: ["pen-late", "ghost"], at: 900)
    checkEqual(page.liveStrokes.map(\.id), ["marker", "pen-early", "memo"], "removed stroke is gone")
    checkEqual(page.deleted, ["pen-late": 900, "ghost": 900], "tombstones, also for unknown ids")
    checkEqual(page.updatedAt, 900, "updatedAt follows removal")
    page.add(stroke("pen-late", t: 1000))
    check(page.strokes["pen-late"] == nil, "a tombstoned id never comes back")
    page.remove(ids: ["ghost"], at: 100)
    checkEqual(page.deleted["ghost"], 900, "an earlier removal time does not lower the tombstone")
    page.add(stroke("empty", points: []))
    check(page.strokes["empty"] == nil, "a stroke without points is ignored")
    page.add(stroke(""))
    check(page.strokes[""] == nil, "an empty id is ignored")

    // JSON round trip, unknown items.
    var original = InkPage.empty(pageId: "m1-2026-10")
    original.add(stroke("a"))
    original.add(stroke("b", tool: .marker, color: "#FDE047", t: 7, dev: nil))
    original.remove(ids: ["c"], at: 1_760_150_500_000)
    let data = try InkPageCodec.encode(original)
    let text = String(decoding: data, as: UTF8.self)
    check(text.hasPrefix("{\"deleted\":{\"c\":1760150500000},\"pageId\":\"m1-2026-10\",\"strokes\":{\"a\":{\"cell\":\"2026-10-04\",\"color\":\"#1f2937\",\"dev\":\"ipad-1\",\"id\":\"a\",\"pts\":[10,20,0,3.5,3.5,1,0.5,1.571,0.785,"), "JSON shape: sorted keys, flat pts: \(text.prefix(160))")
    check(text.hasSuffix(",\"updatedAt\":1760150500000,\"v\":1}"), "JSON tail")
    check(!text.contains("\"dev\":null"), "nil dev is omitted")
    let decoded = try InkPageCodec.decode(data)
    checkEqual(decoded, original, "decode(encode(page)) == page")
    checkEqual(try InkPageCodec.encode(decoded), data, "re-encoding is byte-identical")

    let foreign = """
    {"v":7,"pageId":"m1-2026-10","future":{"a":[1,2.5,"x",null,true]},"strokes":{
      "k":{"id":"k","cell":"2026-10-05","tool":"pen","color":"#ABC","t":10,"pts":[1,2,0,3,3,1,0.5,0,0]},
      "u":{"id":"u","cell":"memo","tool":"crayon","color":"#000000","t":11,"pts":[1,2,0,3,3,1,0.5,0,0],"wax":true},
      "broken":{"id":"broken","tool":"pen","pts":[]},
      "nocell":{"id":"nocell","tool":"pen","pts":[1,2,0,3,3,1,0.5,0,0]},
      "keyed":{"cell":"2026-10-06","tool":"marker","pts":[1,2,0,3,3,1,0.5,0,0]},
      "dead":{"id":"dead","cell":"2026-10-06","tool":"pen","pts":[1,2,0,3,3,1,0.5,0,0]}
    },"deleted":{"dead":123,"":5},"updatedAt":99}
    """
    let parsed = try InkPageCodec.decode(Data(foreign.utf8))
    checkEqual(parsed.v, 7, "unknown v kept")
    checkEqual(parsed.pageId, "m1-2026-10", "pageId")
    checkEqual(Set(parsed.strokes.keys), ["k", "keyed"], "broken strokes dropped, tombstoned dropped, key used as fallback id")
    checkEqual(parsed.strokes["k"]?.color, "#aabbcc", "colour normalized on read")
    checkEqual(parsed.strokes["keyed"]?.tool, .marker, "fallback id stroke")
    checkEqual(parsed.unknownStrokes.keys.sorted(), ["u"], "unknown tool kept aside")
    checkEqual(parsed.unknownStrokes["u"]?["wax"], .bool(true), "unknown stroke kept verbatim")
    checkEqual(parsed.unknown["future"], .object(["a": .array([.number(1), .number(2.5), .string("x"), .null, .bool(true)])]), "unknown top-level item kept")
    checkEqual(parsed.deleted, ["dead": 123], "invalid tombstone ids dropped")
    checkEqual(parsed.updatedAt, 99, "updatedAt")
    checkEqual(parsed.liveStrokes.count, 2, "unknown strokes are not drawn")
    let rewritten = String(decoding: try InkPageCodec.encode(parsed), as: UTF8.self)
    check(rewritten.contains("\"future\":{\"a\":[1,2.5,\"x\",null,true]}"), "unknown item written back")
    check(rewritten.contains("\"tool\":\"crayon\""), "unknown stroke written back")
    check(rewritten.contains("\"wax\":true"), "unknown stroke fields written back")
    check(rewritten.contains("\"v\":7"), "v written back")
    checkEqual(try InkPageCodec.decode(Data(rewritten.utf8)), parsed, "second round trip is stable")

    check((try? InkPageCodec.decode(Data("not json".utf8))) == nil, "invalid JSON throws")
    check((try? InkPageCodec.decode(Data("[1,2]".utf8))) == nil, "a non-object throws")
    check((try? InkPageCodec.decode(Data())) == nil, "empty data throws")
    checkEqual(try InkPageCodec.decode(Data("{}".utf8)), InkPage.empty(pageId: ""), "an empty object is an empty page")

    // Compression round trip.
    let compressed = try InkPageCodec.compress(data)
    check(!compressed.isEmpty, "compressed data is not empty")
    checkEqual(try InkPageCodec.decompress(compressed), data, "decompress(compress(data)) == data")
    checkEqual(try InkPageCodec.decode(try InkPageCodec.decompress(try InkPageCodec.compress(try InkPageCodec.encode(original)))), original, "full file round trip")
    checkEqual(try InkPageCodec.decompress(try InkPageCodec.compress(Data())), Data(), "empty data round trip")
    var big = Data()
    for i in 0..<200_000 { big.append(UInt8(truncatingIfNeeded: i &* 31)) }
    let bigCompressed = try InkPageCodec.compress(big)
    checkEqual(try InkPageCodec.decompress(bigCompressed), big, "large data round trip (multiple chunks)")
    check((try? InkPageCodec.decompress(Data("definitely not lzfse".utf8))) == nil, "garbage does not decompress")
    check((try? InkPageCodec.decompress(compressed.prefix(compressed.count / 2))) == nil, "a truncated stream does not decompress")
} catch {
    check(false, "ink model threw: \(error)")
}

do {
    // Merge laws on random pages (deterministic seed).
    let cells: [CellKey] = [.day(day(2026, 10, 4)), .day(day(2026, 10, 5)), .memo]
    let colors = ["#1f2937", "#dc2626", "#2563eb", "#fde047"]
    var rng = Rng(seed: 12_345)

    func randomStroke(_ id: String, _ rng: inout Rng) -> InkStroke {
        let count = 1 + rng.int(5)
        let points = (0..<count).map { i in point(rng.double() * 200, rng.double() * 175, dt: i * 16, size: 2 + rng.double() * 16, force: rng.double()) }
        return InkStroke(id: id, cell: cells[rng.int(cells.count)], tool: rng.int(2) == 0 ? .pen : .marker, color: colors[rng.int(colors.count)], t: 1 + rng.int(1000), dev: rng.int(2) == 0 ? nil : "dev\(rng.int(3))", points: points)
    }

    func randomPage(_ rng: inout Rng, pool: [InkStroke]) -> InkPage {
        var page = InkPage.empty(pageId: rng.int(5) == 0 ? "" : "m1-2026-10")
        for _ in 0..<rng.int(8) {
            var s = pool[rng.int(pool.count)]
            if rng.int(6) == 0 { s.t += 1 + rng.int(3) } // a divergent copy: the deterministic pick must agree everywhere
            page.add(s)
        }
        for _ in 0..<rng.int(4) {
            page.remove(ids: ["s\(rng.int(12))"], at: 1 + rng.int(2000))
        }
        if rng.int(3) == 0 { page.unknown["x\(rng.int(3))"] = .number(Double(rng.int(10))) }
        if rng.int(3) == 0 {
            let id = "u\(rng.int(3))"
            page.unknownStrokes[id] = .object(["id": .string(id), "cell": .string("memo"), "tool": .string("crayon"), "pts": .array([.number(Double(rng.int(9)))])])
        }
        if rng.int(5) == 0 { page.v = 1 + rng.int(3) }
        return page
    }

    var commutative = true
    var associative = true
    var idempotent = true
    var absorbing = true
    var neutral = true
    var roundTrips = true
    var tombstonesWin = true
    for _ in 0..<300 {
        let pool = (0..<12).map { randomStroke("s\($0)", &rng) }
        let a = randomPage(&rng, pool: pool)
        let b = randomPage(&rng, pool: pool)
        let c = randomPage(&rng, pool: pool)
        let ab = InkPage.merge(a, b)
        if ab != InkPage.merge(b, a) { commutative = false }
        if InkPage.merge(ab, c) != InkPage.merge(a, InkPage.merge(b, c)) { associative = false }
        if InkPage.merge(a, a) != a || InkPage.merge(ab, ab) != ab { idempotent = false }
        if InkPage.merge(ab, a) != ab { absorbing = false }
        if InkPage.merge(a, InkPage.empty(pageId: "")) != a { neutral = false }
        for id in ab.deleted.keys where ab.strokes[id] != nil || ab.unknownStrokes[id] != nil { tombstonesWin = false }
        if (try? InkPageCodec.decode(try InkPageCodec.encode(ab))) != ab { roundTrips = false }
    }
    check(commutative, "merge is commutative")
    check(associative, "merge is associative")
    check(idempotent, "merge is idempotent")
    check(absorbing, "merge absorbs an already merged input")
    check(neutral, "the empty page is neutral")
    check(tombstonesWin, "a tombstoned id is never live")
    check(roundTrips, "merged pages survive the JSON round trip")

    // The web test's hand-made case.
    var a = InkPage.empty(pageId: "p")
    a.add(stroke("1", t: 100))
    a.add(stroke("2", t: 100))
    a.remove(ids: ["3"], at: 150)
    var b = InkPage.empty(pageId: "p")
    b.add(stroke("2", t: 100), at: 300)
    b.add(stroke("3", t: 100), at: 300)
    b.add(stroke("4", t: 100), at: 300)
    b.remove(ids: ["1"], at: 120)
    b.remove(ids: ["3"], at: 140)
    let m = InkPage.merge(a, b)
    checkEqual(m.strokes.keys.sorted(), ["2", "4"], "union of strokes minus tombstones")
    checkEqual(m.deleted, ["1": 120, "3": 150], "union of tombstones, later time wins")
    checkEqual(m.updatedAt, 300, "updatedAt max")
    checkEqual(m.pageId, "p", "pageId kept")
}

// MARK: - Holidays 2025–2027 (vectors from the 内閣府 syukujitsu.csv, as in the web tests)

section("holidays 2025–2027")
let holidayVectors: [Int: [(String, String)]] = [
    2025: [("2025-01-01", "元日"), ("2025-01-13", "成人の日"), ("2025-02-11", "建国記念の日"), ("2025-02-23", "天皇誕生日"), ("2025-02-24", "振替休日"), ("2025-03-20", "春分の日"), ("2025-04-29", "昭和の日"), ("2025-05-03", "憲法記念日"), ("2025-05-04", "みどりの日"), ("2025-05-05", "こどもの日"), ("2025-05-06", "振替休日"), ("2025-07-21", "海の日"), ("2025-08-11", "山の日"), ("2025-09-15", "敬老の日"), ("2025-09-23", "秋分の日"), ("2025-10-13", "スポーツの日"), ("2025-11-03", "文化の日"), ("2025-11-23", "勤労感謝の日"), ("2025-11-24", "振替休日")],
    2026: [("2026-01-01", "元日"), ("2026-01-12", "成人の日"), ("2026-02-11", "建国記念の日"), ("2026-02-23", "天皇誕生日"), ("2026-03-20", "春分の日"), ("2026-04-29", "昭和の日"), ("2026-05-03", "憲法記念日"), ("2026-05-04", "みどりの日"), ("2026-05-05", "こどもの日"), ("2026-05-06", "振替休日"), ("2026-07-20", "海の日"), ("2026-08-11", "山の日"), ("2026-09-21", "敬老の日"), ("2026-09-22", "国民の休日"), ("2026-09-23", "秋分の日"), ("2026-10-12", "スポーツの日"), ("2026-11-03", "文化の日"), ("2026-11-23", "勤労感謝の日")],
    2027: [("2027-01-01", "元日"), ("2027-01-11", "成人の日"), ("2027-02-11", "建国記念の日"), ("2027-02-23", "天皇誕生日"), ("2027-03-21", "春分の日"), ("2027-03-22", "振替休日"), ("2027-04-29", "昭和の日"), ("2027-05-03", "憲法記念日"), ("2027-05-04", "みどりの日"), ("2027-05-05", "こどもの日"), ("2027-07-19", "海の日"), ("2027-08-11", "山の日"), ("2027-09-20", "敬老の日"), ("2027-09-23", "秋分の日"), ("2027-10-11", "スポーツの日"), ("2027-11-03", "文化の日"), ("2027-11-23", "勤労感謝の日")],
]
for (year, expected) in holidayVectors.sorted(by: { $0.key < $1.key }) {
    let actual = JapaneseHolidays.holidays(ofYear: year).map { "\($0.day) \($0.name)" }
    checkEqual(actual, expected.map { "\($0.0) \($0.1)" }, "holidays of \(year)")
    for (ymd, name) in expected {
        checkEqual(JapaneseHolidays.name(of: DayKey(ymd: ymd)!), name, "\(ymd) is \(name)")
    }
}
checkEqual(JapaneseHolidays.name(of: day(2026, 10, 4)), nil, "an ordinary Sunday is not a holiday")
checkEqual(JapaneseHolidays.names(for: MonthLayout.grid(year: 2026, month: 10).days).count, 2, "10/12 スポーツの日 and 11/3 文化の日 on the October 2026 grid (9/28–11/8)")

// MARK: - M3a: shared fixtures (the screenshot-mode demo events of M3A_CONTRACT §7, October 2026)

func checkClose(_ actual: CGFloat?, _ expected: CGFloat, _ message: String, tolerance: CGFloat = 1e-6) {
    if let a = actual, abs(a - expected) <= tolerance {
        passed += 1
    } else {
        failures.append(message)
        print("FAIL: \(message)\n      got      \(String(describing: actual))\n      expected \(expected)")
    }
}

func checkRect(_ actual: CGRect?, _ expected: CGRect, _ message: String, tolerance: CGFloat = 1e-6) {
    if let a = actual,
       abs(a.minX - expected.minX) <= tolerance, abs(a.minY - expected.minY) <= tolerance,
       abs(a.width - expected.width) <= tolerance, abs(a.height - expected.height) <= tolerance {
        passed += 1
    } else {
        failures.append(message)
        print("FAIL: \(message)\n      got      \(String(describing: actual))\n      expected \(expected)")
    }
}

let demoColors = ["#2563eb", "#16a34a", "#ea580c", "#7c3aed"] // work, family, personal, events

/// The demo events of ScreenshotMode.demoEvents (M2) plus the 7th's additions (M3A_CONTRACT §7).
func demoEvents() -> [LayoutEvent] {
    var out: [LayoutEvent] = []
    func timed(_ title: String, _ d: Int, _ h: Int, _ mi: Int = 0, minutes: Int = 60, cal: Int) {
        let start = october(d, h, mi)
        out.append(LayoutEvent(id: "demo-\(out.count + 1)", title: title, allDay: false, start: start, end: start.addingTimeInterval(TimeInterval(minutes * 60)), colorHex: demoColors[cal], calendarId: "cal\(cal)"))
    }
    func allDay(_ title: String, _ d: Int, days: Int = 1, cal: Int) {
        out.append(LayoutEvent(id: "demo-\(out.count + 1)", title: title, allDay: true, start: october(d), end: october(d + days), colorHex: demoColors[cal], calendarId: "cal\(cal)"))
    }
    allDay("運動会", 3, cal: 3)
    allDay("キャンプ", 4, days: 2, cal: 1)
    allDay("家族旅行", 9, days: 5, cal: 1)
    allDay("資料提出締切", 16, cal: 0)
    allDay("健康診断", 16, cal: 2)
    allDay("ゴミの日", 16, cal: 1)
    allDay("誕生日", 16, cal: 1)
    allDay("出張（大阪）", 21, days: 2, cal: 0)
    allDay("給料日", 25, cal: 2)
    timed("歯医者", 2, 10, cal: 2)
    timed("週次定例", 6, 10, cal: 0)
    timed("資料提出", 8, 15, minutes: 30, cal: 0)
    timed("通院", 9, 14, cal: 2)
    timed("週次定例", 13, 10, cal: 0)
    timed("朝会", 20, 9, minutes: 15, cal: 0)
    timed("週次定例", 20, 10, cal: 0)
    timed("面談", 20, 13, minutes: 30, cal: 0)
    timed("レビュー", 20, 15, cal: 0)
    timed("送別会", 20, 18, minutes: 120, cal: 2)
    timed("飲み会", 23, 19, minutes: 120, cal: 2)
    timed("週次定例", 27, 10, cal: 0)
    timed("ランチ", 28, 11, 30, minutes: 90, cal: 1)
    // The 7th (today in screenshot mode): overlapping timed events and an all-day one.
    allDay("締切", 7, cal: 2)
    timed("打合せ", 7, 10, minutes: 90, cal: 0)
    timed("電話", 7, 10, 30, minutes: 30, cal: 2)
    timed("歯科", 7, 14, cal: 2)
    return out
}

let demo = demoEvents()
/// The screenshot mode's "today": the 7th at 10:00.
let demoNow = october(7, 10)
func demoId(_ title: String) -> String { demo.first { $0.title == title }?.id ?? "?" }

let colW = PaperSpec.weekColumnWidth

// MARK: - PaperSpec and CellKey (M3a)

section("paper spec and cell keys (M3a)")
checkEqual(PaperSpec.weekColumnWidth, 1336.0 / 7, "week column width")
checkEqual(PaperSpec.weekGridHeight, 1920, "week grid height")
checkEqual(PaperSpec.dayGridHeight, 2400, "day grid height")
checkEqual(PaperSpec.dayLaneStep, 24, "day lane step")
checkEqual(PaperSpec.yearLaneStep, 18, "year lane step")
checkEqual(PaperSpec.allDayLaneStep, 25, "all-day lane step (M4b: the fixed band's lu)")
checkEqual(PaperSpec.weekBarInset, 3, "week bar inset (M4b: the fixed band's x)")
checkEqual(PaperSpec.dayChipPadLeft, 4, "day chip pad left (M4b: the fixed band's x)")
checkEqual(PaperSpec.dayChipPadRight, 12, "day chip pad right (M4b: the fixed band's x)")
checkEqual(CellKey.allDay(day(2026, 10, 4)).raw, "allday:2026-10-04", "week band key (read by the migration only)")
checkEqual(CellKey.allDayDay.raw, "allday", "day band key")
checkEqual(CellKey.grid.raw, "grid", "grid key")
checkEqual(CellKey.yearDay(month: 2, day: 30).raw, "02-30", "year key (an impossible date is allowed)")
checkEqual(CellKey.yearDay(month: 12, day: 31).raw, "12-31", "year key 12-31")
checkEqual(CellKey.allDay(day(2026, 10, 4)).allDayDate, day(2026, 10, 4), "allDayDate round trip")
checkEqual(CellKey(raw: "02-30").yearMonthDay?.month, 2, "yearMonthDay month")
checkEqual(CellKey(raw: "02-30").yearMonthDay?.day, 30, "yearMonthDay day")
checkEqual(CellKey.yearDay(month: 7, day: 1).yearMonthDay?.month, 7, "yearMonthDay round trip (month)")
checkEqual(CellKey.yearDay(month: 7, day: 1).yearMonthDay?.day, 1, "yearMonthDay round trip (day)")
checkEqual(CellKey(raw: "02-30").day, nil, "a year key is not a day")
checkEqual(CellKey(raw: "allday:2026-10-04").day, nil, "a band key is not a day")
checkEqual(CellKey(raw: "2026-10-04").allDayDate, nil, "a day key has no allDayDate")
checkEqual(CellKey(raw: "2026-10-04").yearMonthDay == nil, true, "a day key has no yearMonthDay")
checkEqual(CellKey(raw: "13-01").yearMonthDay == nil, true, "month 13 is not a year key")
checkEqual(CellKey(raw: "memo").yearMonthDay == nil, true, "memo is not a year key")
checkEqual(CellKey.grid.isGrid, true, "isGrid")
checkEqual(CellKey.allDayDay.isAllDayDay, true, "isAllDayDay")
checkEqual(CellKey.allDay(day(2026, 10, 4)).isAllDayDay, false, "a week band key is not the day band")
checkEqual(CellKey.memo.isGrid, false, "memo is not grid")

// MARK: - PageNavigation

section("page navigation")
checkEqual(PageNavigation.pageId(.day, focus: day(2026, 10, 4)), "d-2026-10-04", "day page id")
checkEqual(PageNavigation.pageId(.week, focus: day(2026, 10, 4)), "w-2026-09-28", "week page id (Sunday → its Monday)")
checkEqual(PageNavigation.pageId(.week, focus: day(2026, 10, 5)), "w-2026-10-05", "week page id (Monday)")
checkEqual(PageNavigation.pageId(.month, focus: day(2026, 10, 31)), "m1-2026-10", "month page id")
checkEqual(PageNavigation.pageId(.year, focus: day(2027, 1, 1)), "y-2027", "year page id")
checkEqual(PageNavigation.pageId(.year, focus: day(2026, 12, 31)), "y-2026", "year page id (Dec 31)")
checkEqual(PageNavigation.mondayOnOrBefore(day(2026, 10, 4)), day(2026, 9, 28), "monday on or before")
do {
    let w = PageNavigation.dayRange(.week, focus: day(2026, 10, 7))
    checkEqual(w.start, day(2026, 10, 5), "week range start")
    checkEqual(w.end.dayNumber - w.start.dayNumber, 7, "week range is 7 days")
    let m = PageNavigation.dayRange(.month, focus: day(2026, 10, 15))
    checkEqual(m.start, day(2026, 9, 28), "month range start")
    checkEqual(m.end, day(2026, 11, 9), "month range end (exclusive)")
    checkEqual(m.end.dayNumber - m.start.dayNumber, 42, "month range is 42 days")
    let y = PageNavigation.dayRange(.year, focus: day(2026, 10, 7))
    checkEqual(y.start, day(2026, 1, 1), "year range start")
    checkEqual(y.end, day(2027, 1, 1), "year range end")
    checkEqual(y.end.dayNumber - y.start.dayNumber, 365, "2026 has 365 days")
    let leap = PageNavigation.dayRange(.year, focus: day(2028, 6, 1))
    checkEqual(leap.end.dayNumber - leap.start.dayNumber, 366, "2028 has 366 days")
    let d = PageNavigation.dayRange(.day, focus: day(2026, 10, 7))
    checkEqual(d.end, day(2026, 10, 8), "day range end")
}
checkEqual(PageNavigation.move(.day, focus: day(2026, 10, 4), by: 1), day(2026, 10, 5), "day +1")
checkEqual(PageNavigation.move(.day, focus: day(2026, 10, 1), by: -1), day(2026, 9, 30), "day −1")
checkEqual(PageNavigation.move(.week, focus: day(2026, 10, 7), by: 1), day(2026, 10, 14), "week +1 keeps the weekday")
checkEqual(PageNavigation.move(.week, focus: day(2026, 10, 7), by: -1), day(2026, 9, 30), "week −1")
checkEqual(PageNavigation.move(.week, focus: day(2026, 12, 30), by: 1), day(2027, 1, 6), "week +1 across the year")
checkEqual(PageNavigation.move(.month, focus: day(2026, 10, 31), by: 1), day(2026, 11, 1), "month +1 is the 1st")
checkEqual(PageNavigation.move(.month, focus: day(2026, 3, 31), by: -1), day(2026, 2, 1), "month −1 from 3/31 is 2/1")
checkEqual(PageNavigation.move(.month, focus: day(2026, 12, 15), by: 1), day(2027, 1, 1), "month +1 from December")
checkEqual(PageNavigation.move(.month, focus: day(2026, 1, 15), by: -1), day(2025, 12, 1), "month −1 from January")
checkEqual(PageNavigation.move(.month, focus: day(2026, 10, 15), by: 0), day(2026, 10, 1), "month 0 normalizes to the 1st")
checkEqual(PageNavigation.move(.month, focus: day(2026, 10, 15), by: -12), day(2025, 10, 1), "month −12")
checkEqual(PageNavigation.move(.year, focus: day(2026, 10, 4), by: 1), day(2027, 1, 1), "year +1 is Jan 1")
checkEqual(PageNavigation.move(.year, focus: day(2028, 2, 29), by: -1), day(2027, 1, 1), "year −1 from a leap day")
checkEqual(PageNavigation.move(.year, focus: day(2026, 10, 4), by: 0), day(2026, 1, 1), "year 0 normalizes to Jan 1")
checkEqual(PageNavigation.title(.day, focus: day(2026, 10, 12)), "2026年10月12日(月) スポーツの日", "day title with a holiday")
checkEqual(PageNavigation.title(.day, focus: day(2026, 10, 4)), "2026年10月4日(日)", "day title without a holiday")
checkEqual(PageNavigation.title(.week, focus: day(2026, 10, 4)), "2026年9月28日〜10月4日", "week title across months")
checkEqual(PageNavigation.title(.week, focus: day(2026, 10, 7)), "2026年10月5日〜10月11日", "week title inside a month (the month on both sides)")
checkEqual(PageNavigation.title(.week, focus: day(2027, 1, 1)), "2026年12月28日〜2027年1月3日", "week title across years")
checkEqual(PageNavigation.title(.month, focus: day(2026, 10, 4)), "2026年10月", "month title")
checkEqual(PageNavigation.title(.year, focus: day(2026, 10, 4)), "2026年", "year title")
// The compact header's short titles (M4b, M4B_CONTRACT §5).
checkEqual(PageNavigation.compactTitle(.day, focus: day(2026, 10, 7)), "10月7日(水)", "compact day title")
checkEqual(PageNavigation.compactTitle(.day, focus: day(2026, 10, 12)), "10月12日(月)", "compact day title without the holiday name")
checkEqual(PageNavigation.compactTitle(.day, focus: day(2026, 1, 1)), "1月1日(木)", "compact day title on New Year's Day (no holiday name)")
checkEqual(PageNavigation.compactTitle(.day, focus: day(2026, 10, 17)), "10月17日(土)", "compact day title (Saturday)")
checkEqual(PageNavigation.compactTitle(.week, focus: day(2026, 10, 7)), "10/5〜10/11", "compact week title")
checkEqual(PageNavigation.compactTitle(.week, focus: day(2026, 10, 4)), "9/28〜10/4", "compact week title across months")
checkEqual(PageNavigation.compactTitle(.week, focus: day(2027, 1, 1)), "12/28〜1/3", "compact week title across years (no year)")
checkEqual(PageNavigation.compactTitle(.week, focus: day(2026, 12, 28)), "12/28〜1/3", "compact week title from the Monday 2026-12-28")
checkEqual(PageNavigation.compactTitle(.week, focus: day(2026, 10, 25)), "10/19〜10/25", "compact week title from a Sunday")
checkEqual(PageNavigation.compactTitle(.month, focus: day(2026, 10, 4)), "2026年10月", "compact month title = title")
checkEqual(PageNavigation.compactTitle(.month, focus: day(2026, 12, 31)), "2026年12月", "compact month title (December)")
checkEqual(PageNavigation.compactTitle(.year, focus: day(2026, 10, 4)), "2026年", "compact year title = title")
checkEqual(PageNavigation.compactTitle(.month, focus: day(2026, 10, 4)), PageNavigation.title(.month, focus: day(2026, 10, 4)), "month: compact == title")
checkEqual(PageNavigation.compactTitle(.year, focus: day(2026, 10, 4)), PageNavigation.title(.year, focus: day(2026, 10, 4)), "year: compact == title")

// MARK: - TimedEventEngine (expectations copied from the web tests, tests/event-layout.test.mjs)

section("timed event layout")
let webDay = day(2026, 10, 4)

/// layoutTimedEvents result as { id: [startMin, endMin, col, cols] }.
func layoutMap(_ events: [LayoutEvent], _ d: DayKey = webDay) -> [String: [Int]] {
    var out: [String: [Int]] = [:]
    for slot in TimedEventEngine.layout(events: events, day: d, calendar: tokyo) {
        out[slot.event.id] = [slot.startMinute, slot.endMinute, slot.column, slot.columns]
    }
    return out
}

checkEqual(layoutMap([timed("a", 4, 9, 0, 10, 30), allDay("ad", 4, 5)]), ["a": [540, 630, 0, 1]], "single event; all-day excluded")
checkEqual(TimedEventEngine.layout(events: [], day: webDay, calendar: tokyo).count, 0, "no events")
checkEqual(
    layoutMap([timed("a", 4, 9, 0, 10, 0), timed("b", 4, 10, 0, 11, 0), timed("c", 4, 11, 0, 12, 0)]),
    ["a": [540, 600, 0, 1], "b": [600, 660, 0, 1], "c": [660, 720, 0, 1]],
    "back-to-back events do not overlap"
)
checkEqual(layoutMap([timed("short", 4, 9, 0, 10, 0), timed("long", 4, 9, 0, 11, 0)]), ["long": [540, 660, 0, 2], "short": [540, 600, 1, 2]], "identical starts: longer first")
do {
    let same = TimedEventEngine.layout(events: [timed("x2", 4, 9, 0, 10, 0, title: "B"), timed("x1", 4, 9, 0, 10, 0, title: "A")], day: webDay, calendar: tokyo)
    checkEqual(same.map { "\($0.event.title):\($0.column)/\($0.columns)" }, ["A:0/2", "B:1/2"], "identical events: by title")
    let triple = layoutMap(["p", "q", "r"].map { timed($0, 4, 14, 0, 15, 0) })
    checkEqual(triple, ["p": [840, 900, 0, 3], "q": [840, 900, 1, 3], "r": [840, 900, 2, 3]], "three identical events → three columns")
}
checkEqual(layoutMap([timed("inner", 4, 10, 0, 11, 0), timed("outer", 4, 9, 0, 12, 0)]), ["outer": [540, 720, 0, 2], "inner": [600, 660, 1, 2]], "nested events")
checkEqual(
    layoutMap([timed("outer", 4, 9, 0, 12, 0), timed("inner1", 4, 10, 0, 11, 0), timed("inner2", 4, 10, 30, 11, 30)]),
    ["outer": [540, 720, 0, 3], "inner1": [600, 660, 1, 3], "inner2": [630, 690, 2, 3]],
    "two nested events"
)
checkEqual(
    layoutMap([timed("a", 4, 9, 0, 12, 0), timed("b", 4, 9, 0, 10, 0), timed("c", 4, 10, 0, 11, 0)]),
    ["a": [540, 720, 0, 2], "b": [540, 600, 1, 2], "c": [600, 660, 1, 2]],
    "greedy column reuse"
)
checkEqual(
    layoutMap([timed("a", 4, 9, 0, 10, 0), timed("b", 4, 9, 30, 10, 30), timed("c", 4, 10, 15, 11, 0), timed("d", 4, 11, 0, 12, 0)]),
    ["a": [540, 600, 0, 2], "b": [570, 630, 1, 2], "c": [615, 660, 0, 2], "d": [660, 720, 0, 1]],
    "transitive clusters"
)
do {
    let overnight = timed("overnight", 3, 22, 0, 2, 0, endDay: 4)
    checkEqual(layoutMap([overnight], day(2026, 10, 3)), ["overnight": [1320, 1440, 0, 1]], "overnight: first day clipped at 24:00")
    checkEqual(layoutMap([overnight], day(2026, 10, 4)), ["overnight": [0, 120, 0, 1]], "overnight: second day from 0:00")
    checkEqual(layoutMap([overnight], day(2026, 10, 5)), [:], "overnight: not on the third day")
    let multi = timed("multi", 3, 12, 0, 12, 0, endDay: 5)
    checkEqual(layoutMap([multi], day(2026, 10, 3)), ["multi": [720, 1440, 0, 1]], "multi-day: first day")
    checkEqual(layoutMap([multi], day(2026, 10, 4)), ["multi": [0, 1440, 0, 1]], "multi-day: whole middle day")
    checkEqual(layoutMap([multi], day(2026, 10, 5)), ["multi": [0, 720, 0, 1]], "multi-day: last day")
    let toMidnight = timed("toMidnight", 4, 23, 0, 0, 0, endDay: 5)
    checkEqual(layoutMap([toMidnight], day(2026, 10, 4)), ["toMidnight": [1380, 1440, 0, 1]], "ends at midnight")
    checkEqual(layoutMap([toMidnight], day(2026, 10, 5)), [:], "ending exactly at midnight is not on the next day")
    checkEqual(layoutMap([overnight, timed("early", 4, 1, 0, 3, 0)], day(2026, 10, 4)), ["overnight": [0, 120, 0, 2], "early": [60, 180, 1, 2]], "overnight overlaps an early event")
}
checkEqual(layoutMap([timed("tiny", 4, 9, 0, 9, 5)]), ["tiny": [540, 555, 0, 1]], "15-minute minimum")
checkEqual(layoutMap([timed("zero", 4, 9, 0, 9, 0)]), ["zero": [540, 555, 0, 1]], "zero-length event")
checkEqual(layoutMap([timed("inverted", 4, 9, 0, 8, 0)]), ["inverted": [540, 555, 0, 1]], "inverted event")
checkEqual(layoutMap([timed("lateZero", 4, 23, 55, 23, 55)]), ["lateZero": [1425, 1440, 0, 1]], "near midnight the box stays inside the day")
checkEqual(layoutMap([timed("lateShort", 4, 23, 50, 0, 0, endDay: 5)]), ["lateShort": [1425, 1440, 0, 1]], "23:50–24:00 is 15 minutes")
checkEqual(layoutMap([timed("tiny", 4, 9, 0, 9, 5), timed("next", 4, 9, 10, 10, 0)]), ["tiny": [540, 555, 0, 2], "next": [550, 600, 1, 2]], "the visual minimum counts for overlap")
checkEqual(layoutMap([timed("tiny", 4, 9, 0, 9, 5), timed("next", 4, 9, 15, 10, 0)]), ["tiny": [540, 555, 0, 1], "next": [555, 600, 0, 1]], "…but not at 9:15")
do {
    let events = [timed("c", 4, 15, 0, 16, 0), timed("a", 4, 8, 0, 9, 0), timed("b", 4, 8, 30, 9, 30)]
    checkEqual(TimedEventEngine.layout(events: events, day: webDay, calendar: tokyo).map(\.event.id), ["a", "b", "c"], "output order")
}
do {
    // Random schedules never produce visual collisions (seeded, 300 rounds like the web test).
    var rng = Rng(seed: 42)
    var ok = true
    for _ in 0..<300 {
        let n = 1 + rng.int(12)
        let events = (0..<n).map { i -> LayoutEvent in
            let startMin = rng.int(96) * 15 - 120
            let len = rng.int(16) * 15
            let start = tokyo.date(byAdding: .minute, value: startMin, to: october(4))!
            return LayoutEvent(id: "e\(i)", title: "e\(i)", allDay: false, start: start, end: start.addingTimeInterval(TimeInterval(len * 60)), colorHex: "#039be5", calendarId: "primary")
        }
        let out = TimedEventEngine.layout(events: events, day: webDay, calendar: tokyo)
        for it in out where !(it.startMinute >= 0 && it.endMinute <= 1440 && it.endMinute - it.startMinute >= 15 && it.column >= 0 && it.column < it.columns) { ok = false }
        for i in out.indices {
            for j in out.indices where j > i {
                let a = out[i], b = out[j]
                if a.startMinute < b.endMinute && b.startMinute < a.endMinute {
                    if a.column == b.column || a.columns != b.columns { ok = false }
                }
            }
        }
    }
    check(ok, "random schedules: no collisions, one cluster size per overlap")
}
checkEqual(TimedEventEngine.minutesOfDay(october(4, 9, 5), calendar: tokyo), 545, "minutesOfDay")
checkEqual(TimedEventEngine.timeText(october(4, 9, 5), calendar: tokyo), "9:05", "timeText")
checkEqual(TimedEventEngine.timeRangeText(start: october(4, 9, 0), end: october(4, 10, 30), calendar: tokyo), "9:00〜10:30", "timeRangeText")
do {
    let v = TimedEventEngine.visualMinutes(of: timed("x", 4, 23, 55, 23, 55), day: webDay, calendar: tokyo)
    checkEqual([v.start, v.end], [1425, 1440], "visualMinutes near midnight")
    // boxFrame: a week column with 2 overlap columns (inner 182.857…, gap 2, width 90.428…).
    let box = TimedEventEngine.boxFrame(columnX: 64, columnWidth: colW, startMinute: 600, endMinute: 690, column: 1, columns: 2, hourHeight: 80, padLeft: 2, padRight: 6, gap: 2)
    let inner = colW - 8
    let w = (inner - 2) / 2
    checkClose(w, 90.4285714285, "boxFrame width", tolerance: 1e-6)
    checkRect(box, CGRect(x: 64 + 2 + w + 2, y: 801, width: w, height: 118), "boxFrame of the second column")
    let single = TimedEventEngine.boxFrame(columnX: 64, columnWidth: colW, startMinute: 540, endMinute: 555, column: 0, columns: 1, hourHeight: 80, padLeft: 2, padRight: 6, gap: 2)
    checkRect(single, CGRect(x: 66, y: 721, width: inner, height: 18), "boxFrame of a 15-minute box")
    let narrow = TimedEventEngine.boxFrame(columnX: 0, columnWidth: 40, startMinute: 0, endMinute: 15, column: 1, columns: 8, hourHeight: 80, padLeft: 2, padRight: 6, gap: 2)
    checkClose(narrow.width, 4, "very narrow columns drop the gap", tolerance: 1e-9)
    checkClose(narrow.minX, 6, "narrow column x", tolerance: 1e-9)
    let tiny = TimedEventEngine.boxFrame(columnX: 0, columnWidth: 100, startMinute: 0, endMinute: 2, column: 0, columns: 1, hourHeight: 80, padLeft: 2, padRight: 6, gap: 2)
    checkEqual(tiny.height, 4, "minimum box height")
}

// MARK: - LanePacking

section("lane packing (thinning)")
checkEqual(LanePacking.metrics(laneCount: 30, lane: 22, gap: 3, available: 767), LaneMetrics(lane: 22, step: 25, gap: 3, fontScale: 1), "30 lanes fit (747 ≤ 767)")
checkEqual(LanePacking.metrics(laneCount: 0, lane: 22, gap: 3, available: 767), LaneMetrics(lane: 22, step: 25, gap: 3, fontScale: 1), "no lanes")
do {
    let m = LanePacking.metrics(laneCount: 40, lane: 22, gap: 3, available: 767)
    checkClose(m.step, 770.0 / 40, "40 lanes: step 19.25")
    checkClose(m.gap, 3, "40 lanes: gap kept")
    checkClose(m.lane, 16.25, "40 lanes: lane 16.25")
    checkClose(m.fontScale, 16.25 / 22, "40 lanes: font scale")
    let n = LanePacking.metrics(laneCount: 100, lane: 22, gap: 3, available: 767)
    let step = 767.0 / (100 - 1.0 / 3)
    checkClose(n.step, step, "100 lanes: step = available / (n − 1/3)")
    checkClose(n.gap, step / 3, "100 lanes: gap = step / 3")
    checkClose(n.lane, step - step / 3, "100 lanes: lane")
    checkClose(100 * n.step - n.gap, 767, "100 lanes fill the available height exactly")
}

// MARK: - Week page

section("week page")
func weekLayout(_ events: [LayoutEvent], focus: DayKey = day(2026, 10, 7), ink: [CellKey: CGFloat] = [:], now: Date = demoNow) -> WeekPageLayout {
    WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: events, inkBottoms: ink, now: now, calendar: tokyo))
}
do {
    let empty = weekLayout([])
    checkEqual(empty.pageId, "w-2026-10-05", "week page id")
    checkEqual(empty.kind, .week, "kind")
    checkEqual(empty.days, (5...11).map { day(2026, 10, $0) }, "Monday 10/5 … Sunday 10/11")
    checkEqual(empty.size, CGSize(width: 1400, height: 1920), "the paper is the 24-hour grid (M4b: no band on the paper)")
    checkEqual(empty.grid, CGRect(x: 0, y: 0, width: 1400, height: 1920), "the grid starts at the paper's top")
    checkEqual(empty.cells.count, 1, "one cell: the grid")
    checkEqual(empty.cells[.grid], CGRect(x: 0, y: 0, width: 1400, height: 1920), "grid cell")
    checkEqual(empty.cells[.allDay(day(2026, 10, 5))], nil, "no band cell on the paper")
    checkClose(empty.columnFrame(6).maxX, 1400, "last column ends at the right edge", tolerance: 1e-9)
    checkEqual(empty.columnFrame(0), CGRect(x: 64, y: 0, width: colW, height: 1920), "first column frame (y 0)")
    checkEqual(empty.column(atX: 10), nil, "gutter has no column")
    checkEqual(empty.column(atX: 64), 0, "column at the gutter edge")
    checkEqual(empty.column(atX: 1400), 6, "x == 1400 is the last column")
    checkEqual(empty.column(atX: 1401), nil, "right of the paper")
    checkEqual(empty.column(atX: 64 + 2 * colW), 2, "column boundary maps to its own column")
    checkEqual(empty.allDayBars.count, 0, "allDayBars is always empty")
    checkEqual(empty.allDayBand.laneCount, 0, "no lanes in the band")
    checkEqual(empty.allDayBand.bars.count, 0, "no bars in the band")
    checkEqual(empty.allDayBand.tones, [.normal, .normal, .normal, .normal, .normal, .saturday, .sundayOrHoliday], "band tones of the week 10/5")
    checkEqual(empty.allDayBand.todayColumn, 2, "band today column")
    checkEqual(empty.timedBoxes.count, 0, "no boxes")
    checkEqual(empty.dateLabels.count, 7, "7 date labels")
    checkEqual(empty.dateLabels[2].isToday, true, "Wednesday is today")
    checkEqual(empty.dateLabels[2].frame, CGRect(x: 64 + 2 * colW, y: 0, width: colW, height: 0), "date labels have no height")
    checkEqual(empty.dateLabels[5].tone, .saturday, "Saturday tone")
    checkEqual(empty.dateLabels[6].tone, .sundayOrHoliday, "Sunday tone")
    checkEqual(empty.dateLabels.map(\.inMonth), Array(repeating: true, count: 7), "inMonth is always true")
    checkEqual(empty.dateLabels.map(\.tone), empty.allDayBand.tones, "the band's tones are the labels' tones")
    checkEqual(empty.todayColumn, 2, "today column")
    checkEqual(empty.nowLine, NowLine(y: 800, x0: 64 + 2 * colW, x1: 64 + 3 * colW, minute: 600), "now line at 10:00 in Wednesday's column (y 800, no band)")
    checkEqual(empty.minutesToY(600), 800, "minutesToY(600) = 800")
    checkEqual(empty.minutesToY(0), 0, "minutesToY(0) = 0")

    let holidayWeek = weekLayout([], focus: day(2026, 10, 12))
    checkEqual(holidayWeek.dateLabels[0].holidayName, "スポーツの日", "holiday name on 10/12")
    checkEqual(holidayWeek.dateLabels[0].tone, .sundayOrHoliday, "holiday tone")
    checkEqual(holidayWeek.nowLine, nil, "no now line when today is not on the page")
    checkEqual(holidayWeek.todayColumn, nil, "no today column")
    checkEqual(holidayWeek.allDayBand.todayColumn, nil, "no today column in the band")
    checkEqual(holidayWeek.dateLabels.filter(\.isToday).count, 0, "no today mark")

    // Demo events: the band's 3 bars (outside the paper), boxes with 2 overlap columns, isPast.
    let page = weekLayout(demo)
    checkEqual(page.allDayBars.count, 0, "the paper has no bars")
    let band = page.allDayBand
    checkEqual(band.kind, .week, "band kind")
    checkEqual(band.days, page.days, "band days")
    checkEqual(band.laneCount, 1, "one lane")
    checkEqual(band.bars.count, 3, "キャンプ, 締切, 家族旅行")
    checkEqual(band.bars.map(\.title), ["キャンプ", "締切", "家族旅行"], "bars by lane, then start column")
    let bars = Dictionary(uniqueKeysWithValues: band.bars.map { ($0.title, $0) })
    checkEqual(bars["キャンプ"]?.lane, 0, "キャンプ lane 0")
    checkEqual(bars["キャンプ"]?.startCol, 0, "キャンプ starts in column 0")
    checkEqual(bars["キャンプ"]?.endCol, 0, "キャンプ ends in column 0")
    checkEqual(bars["キャンプ"]?.continuesLeft, true, "キャンプ continues left")
    checkEqual(bars["キャンプ"]?.continuesRight, false, "キャンプ ends in the week")
    checkClose(bars["キャンプ"]?.minX, 64, "キャンプ minX (no inset on the open end)")
    checkClose(bars["キャンプ"]?.maxX, 64 + colW - 3, "キャンプ maxX")
    checkEqual(bars["キャンプ"]?.colorHex, demoColors[1], "キャンプ colour")
    checkEqual(bars["締切"]?.lane, 0, "締切 lane 0")
    checkEqual(bars["締切"]?.startCol, 2, "締切 column 2")
    checkEqual(bars["締切"]?.endCol, 2, "締切 ends in column 2")
    checkEqual(bars["締切"]?.continuesLeft, false, "締切 starts in the week")
    checkEqual(bars["締切"]?.continuesRight, false, "締切 ends in the week")
    checkClose(bars["締切"]?.minX, 64 + 2 * colW + 3, "締切 minX")
    checkClose(bars["締切"]?.maxX, 64 + 3 * colW - 3, "締切 maxX")
    checkEqual(bars["締切"]?.eventId, demoId("締切"), "締切 event id")
    checkEqual(bars["締切"]?.id, demoId("締切"), "Identifiable id is the event id")
    checkEqual(bars["締切"]?.colorHex, demoColors[2], "締切 colour")
    checkEqual(bars["家族旅行"]?.lane, 0, "家族旅行 lane 0")
    checkEqual(bars["家族旅行"]?.startCol, 4, "家族旅行 starts Friday")
    checkEqual(bars["家族旅行"]?.endCol, 6, "家族旅行 ends Sunday")
    checkEqual(bars["家族旅行"]?.continuesLeft, false, "家族旅行 starts in the week")
    checkEqual(bars["家族旅行"]?.continuesRight, true, "家族旅行 continues right")
    checkClose(bars["家族旅行"]?.minX, 64 + 4 * colW + 3, "家族旅行 minX")
    checkClose(bars["家族旅行"]?.maxX, 1400, "家族旅行 maxX (open end at the paper's edge)")
    checkEqual(band.todayColumn, 2, "band today column (demo)")
    checkEqual(band.tones.count, 7, "7 tones")
    checkEqual(band.columnMinX.count, 7, "7 column origins")
    checkEqual(band.gutter, 64, "band gutter")
    checkEqual(band.paperWidth, 1400, "band paper width")
    checkEqual(band.columnWidth, colW, "band column width")

    let boxes = Dictionary(uniqueKeysWithValues: page.timedBoxes.map { ($0.eventId, $0) })
    checkEqual(page.timedBoxes.count, 6, "6 timed boxes in the week")
    let colX2 = 64 + 2 * colW
    let inner = colW - 8
    let w2 = (inner - 2) / 2
    checkRect(boxes[demoId("打合せ")]?.frame, CGRect(x: colX2 + 2, y: 801, width: w2, height: 118), "打合せ: column 0 of 2 (y from 0:00)")
    checkRect(boxes[demoId("電話")]?.frame, CGRect(x: colX2 + 2 + w2 + 2, y: 841, width: w2, height: 38), "電話: column 1 of 2")
    checkRect(boxes[demoId("歯科")]?.frame, CGRect(x: colX2 + 2, y: 1121, width: inner, height: 78), "歯科: alone")
    checkEqual(boxes[demoId("打合せ")]?.columns, 2, "打合せ cluster has 2 columns")
    checkEqual(boxes[demoId("電話")]?.column, 1, "電話 is column 1")
    checkEqual(boxes[demoId("歯科")]?.columns, 1, "歯科 cluster has 1 column")
    checkEqual(boxes[demoId("打合せ")]?.timeText, "10:00〜11:30", "box time text")
    checkEqual(boxes[demoId("打合せ")]?.startText, "10:00", "box start text")
    checkEqual(boxes[demoId("打合せ")]?.day, day(2026, 10, 7), "box day")
    checkEqual(boxes[demoId("打合せ")]?.startMinute, 600, "box start minute")
    checkEqual(boxes[demoId("打合せ")]?.endMinute, 690, "box end minute")
    checkEqual(page.timedBoxes.filter(\.isPast).map(\.day), [day(2026, 10, 6)], "only Tuesday's 週次定例 is past at Wednesday 10:00")
    checkEqual(boxes[demoId("打合せ")]?.isPast, false, "a running event is not past")

    // Hit testing: boxes only (the band's bars are the screen's buttons).
    checkEqual(page.hit(at: CGPoint(x: colX2 + 10, y: 810)), .timedBox(demoId("打合せ")), "hit a box")
    checkEqual(page.hit(at: CGPoint(x: colX2 + 2 + w2 + 10, y: 850)), .timedBox(demoId("電話")), "hit the second column")
    checkEqual(page.hit(at: CGPoint(x: colX2 + 10, y: 10)), nil, "the top of the paper is 0:00, not a bar")
    checkEqual(page.hit(at: CGPoint(x: colX2 + 10, y: 100)), nil, "hit empty grid")
    checkEqual(page.hit(at: CGPoint(x: 10, y: 10)), nil, "hit the gutter")
    checkEqual(page.hit(at: CGPoint(x: CGFloat.nan, y: 10)), nil, "NaN hits nothing")

    // Cells and ink cells: everything on the paper is the grid.
    checkEqual(page.cell(at: CGPoint(x: 10, y: 10)), .grid, "the gutter is part of the grid")
    checkEqual(page.cell(at: CGPoint(x: 1400, y: 100)), .grid, "right edge of the grid")
    checkEqual(page.cell(at: CGPoint(x: 100, y: 1920)), nil, "below the paper")
    checkEqual(page.cell(at: CGPoint(x: 100, y: 10)), .grid, "the top of the paper is the grid")
    checkEqual(page.cell(at: CGPoint(x: 1400, y: 0)), .grid, "the top-right corner is the grid")
    checkEqual(page.cell(at: CGPoint(x: -1, y: 100)), nil, "left of the paper")
    checkEqual(page.cell(at: CGPoint(x: 100, y: -1)), nil, "above the paper")
    checkEqual(page.cell(at: CGPoint(x: CGFloat.nan, y: 100)), nil, "NaN is in no cell")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 10, y: 10)), .grid, "ink in the gutter → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: -5, y: -5)), .grid, "ink above-left → grid (negative y too)")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 1500, y: 30)), .grid, "ink right of the paper → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 10, y: 500)), .grid, "ink in the time gutter → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 700, y: 5000)), .grid, "ink below the paper → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 300, y: -40)), .grid, "ink above the paper → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: CGFloat.nan, y: CGFloat.nan)), .grid, "NaN → grid")
    checkEqual(page.growsWithInk(.grid), false, "the grid never grows")
    checkEqual(page.growsWithInk(.allDay(day(2026, 10, 5))), false, "the former band cell does not grow")
    checkEqual(page.growsWithInk(.allDayDay), false, "the day band key does not grow")
    checkEqual(page.growsWithInk(.memo), false, "memo is not a week cell")

    // Bands and the scroll correction: the grid is the only band, nothing ever moves.
    checkEqual(page.band(atY: 10), PageBand(raw: "grid"), "band: grid at the top")
    checkEqual(page.band(atY: 0), PageBand(raw: "grid"), "band: grid at y 0")
    checkEqual(page.band(atY: 1919.9), PageBand(raw: "grid"), "band: last point")
    checkEqual(page.band(atY: 1920), nil, "band: below")
    checkEqual(page.band(atY: -1), nil, "band: above")
    checkEqual(page.band(atY: .nan), nil, "band: NaN")
    checkEqual(page.bandTop(PageBand(raw: "grid")), 0, "bandTop grid is 0")
    checkEqual(page.bandTop(PageBand(raw: "allday")), nil, "bandTop allday: the paper has no band")
    checkEqual(page.bandTop(PageBand(raw: "memo")), nil, "bandTop of a foreign band")
    checkEqual(page.bandTop(PageBand(raw: "row:0")), nil, "bandTop of a month band")
    let inked = weekLayout(demo, ink: [.allDay(day(2026, 10, 6)): 68, .grid: 5000])
    checkEqual(inked.size.height, 1920, "ink does not grow the paper")
    checkEqual(inked.cells[.grid]?.minY, 0, "the grid stays at the top")
    checkEqual(inked, page, "ink bottoms are not read")
    checkEqual(inked.timedBoxes.first { $0.eventId == demoId("打合せ") }?.frame.minY, 801, "boxes stay")
    checkEqual(inked.nowLine?.y, 800, "the now line stays")
    checkEqual(PageScroll.scrollDelta(old: page, new: inked, topVisibleY: 100), 0, "scrollDelta is always 0")
    checkEqual(PageScroll.scrollDelta(old: page, new: inked, topVisibleY: 10), 0, "scrollDelta at the top")
    checkEqual(PageScroll.scrollDelta(old: inked, new: page, topVisibleY: 500), 0, "scrollDelta the other way")
    checkEqual(PageScroll.scrollDelta(old: page, new: inked, topVisibleY: -5), 0, "above the paper")
    checkEqual(PageScroll.scrollDelta(old: page, new: inked, topVisibleY: 5000), 0, "below the paper")
    checkEqual(PageScroll.scrollDelta(old: page, new: weekLayout(demo, focus: day(2026, 10, 14)), topVisibleY: 700), 0, "another week: the grid is at 0 on both")
    checkEqual(page.sameGeometry(as: inked), true, "ink does not change the geometry")
    checkEqual(page.sameGeometry(as: weekLayout(demo, now: october(7, 11))), true, "only `now` changed")
    checkEqual(page.sameGeometry(as: weekLayout(demo, focus: day(2026, 10, 14))), false, "another week")
    checkEqual(page == weekLayout(demo), true, "Equatable")
    checkEqual(page == weekLayout(demo, now: october(7, 11)), false, "the now line differs")

    // 40 all-day events on Monday: the band takes 40 lanes (no thinning), the paper does not care.
    var pile: [LayoutEvent] = []
    for i in 0..<40 { pile.append(allDay("pile\(i)", 5, 6, title: "p\(i)")) }
    let piled = weekLayout(pile)
    checkEqual(piled.allDayBand.laneCount, 40, "40 lanes in the band")
    checkEqual(piled.allDayBand.bars.count, 40, "40 bars in the band")
    checkEqual(piled.allDayBand.bars.last?.lane, 39, "the last bar is in lane 39")
    checkEqual(piled.size.height, 1920, "the paper does not grow with the band")
    checkEqual(piled.allDayBars.count, 0, "the paper still has no bars")
    checkEqual(piled.sameGeometry(as: page), true, "the band does not change the paper's geometry")

    // Initial scroll (no band above the grid any more: 60 lu less than M3a–M4).
    checkEqual(PageNavigation.initialScrollY(page, now: demoNow, calendar: tokyo), 720, "today at 10:00 → 9:00")
    checkEqual(PageNavigation.initialScrollY(holidayWeek, now: demoNow, calendar: tokyo), 560, "no today → 7:00")
    checkEqual(PageNavigation.initialScrollY(page, now: october(7, 0, 30), calendar: tokyo), 0, "early morning clamps to 0:00")
    checkEqual(PageNavigation.initialScrollY(inked, now: demoNow, calendar: tokyo), 720, "ink does not move the start")
    checkClose(PageNavigation.initialScrollY(page, now: october(7, 23, 59), calendar: tokyo), 22 * 80 + CGFloat(59) * 80 / 60, "23:59 → 22:59")
}

// MARK: - Day page

section("day page")
func dayLayout(_ events: [LayoutEvent], focus: DayKey = day(2026, 10, 7), ink: [CellKey: CGFloat] = [:], now: Date = demoNow) -> DayPageLayout {
    DayLayoutEngine.layout(DayLayoutInput(day: focus, events: events, inkBottoms: ink, now: now, calendar: tokyo))
}
do {
    let page = dayLayout(demo)
    checkEqual(page.pageId, "d-2026-10-07", "day page id")
    checkEqual(page.kind, .day, "kind")
    checkEqual(page.day, day(2026, 10, 7), "day")
    checkEqual(page.isToday, true, "today")
    checkEqual(page.size, CGSize(width: 1000, height: 8400), "1000 × 8,400 (M4b: no band on the paper; 1.1.1: 24 hours + the free memo area 6,000)")
    checkEqual(page.cells.count, 2, "two cells: the grid and the free memo area (1.1)")
    checkEqual(page.cells[.allDayDay], nil, "no band cell")
    checkEqual(page.cells[.grid], CGRect(x: 0, y: 0, width: 1000, height: 2400), "grid cell")
    checkEqual(page.cells[.extra], CGRect(x: 0, y: 2400, width: 1000, height: 6000), "extra cell below 24:00 (1.1.1: open from the start)")
    checkEqual(page.extra, CGRect(x: 0, y: 2400, width: 1000, height: 6000), "extra (1.1.1)")
    checkEqual(page.grid, CGRect(x: 0, y: 0, width: 1000, height: 2400), "grid")
    checkEqual(page.timeline, CGRect(x: 72, y: 0, width: 588, height: 2400), "timeline")
    checkEqual(page.memo, CGRect(x: 660, y: 0, width: 340, height: 2400), "memo area")
    checkEqual(page.allDayBars.count, 0, "the paper has no chips")
    let band = page.allDayBand
    checkEqual(band.kind, .day, "band kind")
    checkEqual(band.days, [day(2026, 10, 7)], "band days")
    checkEqual(band.tones, [.normal], "band tones")
    checkEqual(band.paperWidth, 1000, "band paper width")
    checkEqual(band.gutter, 72, "band gutter")
    checkEqual(band.columnMinX, [72], "band column origin")
    checkEqual(band.columnWidth, 588, "band column width")
    checkEqual(band.laneCount, 1, "one all-day event")
    checkEqual(band.bars.count, 1, "one bar")
    checkEqual(band.bars[0].title, "締切", "bar title")
    checkEqual(band.bars[0].eventId, demoId("締切"), "bar event id")
    checkEqual(band.bars[0].lane, 0, "bar lane")
    checkEqual(band.bars[0].startCol, 0, "bar start column")
    checkEqual(band.bars[0].endCol, 0, "bar end column")
    checkEqual(band.bars[0].minX, 76, "bar minX = 72 + 4")
    checkEqual(band.bars[0].maxX, 648, "bar maxX = 660 − 12")
    checkEqual(band.bars[0].continuesLeft, false, "bar starts today")
    checkEqual(band.bars[0].continuesRight, false, "bar ends today")
    checkEqual(band.todayColumn, 0, "band today column")
    checkEqual(page.dateLabels.count, 1, "one label")
    checkEqual(page.dateLabels[0].frame, CGRect(x: 72, y: 0, width: 588, height: 0), "label without height")
    checkEqual(page.dateLabels[0].isToday, true, "label today")
    checkEqual(page.dateLabels[0].tone, .normal, "label tone")
    checkEqual(page.dateLabels[0].holidayName, nil, "no holiday on 10/7")
    checkEqual(page.nowLine, NowLine(y: 1000, x0: 72, x1: 660, minute: 600), "now line across the timeline (y 1000)")
    checkEqual(page.minutesToY(600), 1000, "minutesToY(600) = 1000")
    checkEqual(page.minutesToY(1440), 2400, "minutesToY(1440) = 2400")

    let boxes = Dictionary(uniqueKeysWithValues: page.timedBoxes.map { ($0.eventId, $0) })
    checkEqual(page.timedBoxes.count, 3, "3 timed boxes on the 7th")
    let w2 = (570.0 - 3) / 2
    checkRect(boxes[demoId("打合せ")]?.frame, CGRect(x: 76, y: 1001, width: w2, height: 148), "打合せ: column 0 of 2 (y from 0:00)")
    checkRect(boxes[demoId("電話")]?.frame, CGRect(x: 76 + w2 + 3, y: 1051, width: w2, height: 48), "電話: column 1 of 2")
    checkRect(boxes[demoId("歯科")]?.frame, CGRect(x: 76, y: 1401, width: 570, height: 98), "歯科: alone")
    checkEqual(boxes[demoId("電話")]?.columns, 2, "2 columns")
    checkEqual(boxes[demoId("電話")]?.column, 1, "電話 is column 1")
    checkEqual(boxes[demoId("電話")]?.timeText, "10:30〜11:00", "time text")
    checkEqual(boxes[demoId("歯科")]?.startMinute, 840, "歯科 starts at 14:00")
    checkEqual(boxes[demoId("歯科")]?.endMinute, 900, "歯科 ends at 15:00")
    checkEqual(page.timedBoxes.filter(\.isPast).count, 0, "nothing is past at 10:00")
    checkEqual(dayLayout(demo, now: october(7, 16)).timedBoxes.filter(\.isPast).count, 3, "everything is past at 16:00")
    let long = dayLayout([timed("long", 6, 20, 0, 9, 0, endDay: 8, title: "長い")])
    checkEqual(long.timedBoxes.count, 1, "a long timed event is one box")
    checkRect(long.timedBoxes[0].frame, CGRect(x: 76, y: 1, width: 570, height: 2398), "the box fills the day")
    checkEqual(long.allDayBand.laneCount, 0, "a timed event is not in the band")

    checkEqual(page.hit(at: CGPoint(x: 100, y: 1010)), .timedBox(demoId("打合せ")), "hit a box")
    checkEqual(page.hit(at: CGPoint(x: 400, y: 1060)), .timedBox(demoId("電話")), "hit the second column")
    checkEqual(page.hit(at: CGPoint(x: 100, y: 10)), nil, "the top of the paper is 0:00, not a chip")
    checkEqual(page.hit(at: CGPoint(x: 800, y: 10)), nil, "the memo area's top hits nothing")
    checkEqual(page.hit(at: CGPoint(x: 800, y: 1000)), nil, "memo area hits nothing")
    checkEqual(page.hit(at: CGPoint(x: 30, y: 1000)), nil, "the gutter hits nothing")
    checkEqual(page.cell(at: CGPoint(x: 900, y: 30)), .grid, "the memo area's top is the grid")
    checkEqual(page.cell(at: CGPoint(x: 30, y: 30)), .grid, "the gutter's top is the grid")
    checkEqual(page.cell(at: CGPoint(x: 900, y: 1000)), .grid, "grid cell (memo area)")
    checkEqual(page.cell(at: CGPoint(x: 1000, y: 0)), .grid, "the top-right corner belongs to the grid")
    checkEqual(page.cell(at: CGPoint(x: 1001, y: 60)), nil, "right of the paper")
    checkEqual(page.cell(at: CGPoint(x: 100, y: 2400)), .extra, "24:00 is the free memo area (1.1)")
    checkEqual(page.cell(at: CGPoint(x: 100, y: 8400)), nil, "below the paper")
    checkEqual(page.cell(at: CGPoint(x: -1, y: 100)), nil, "left of the paper")
    checkEqual(page.cell(at: CGPoint(x: 100, y: -0.1)), nil, "above the paper")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 900, y: 30)), .grid, "ink at the top → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 900, y: 1000)), .grid, "ink in the memo area → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 30, y: 1000)), .grid, "ink in the gutter → grid")
    checkEqual(page.inkCell(forCenter: CGPoint(x: -10, y: -10)), .grid, "ink above the paper → grid (negative y)")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 2000, y: 9000)), .extra, "ink below the paper → extra (1.1)")
    checkEqual(page.inkCell(forCenter: CGPoint(x: 500, y: CGFloat.nan)), .grid, "NaN → grid")
    checkEqual(page.growsWithInk(.allDayDay), false, "the former band cell does not grow")
    checkEqual(page.growsWithInk(.grid), false, "the grid never grows")
    checkEqual(page.growsWithInk(.memo), false, "memo is not a day cell")
    checkEqual(page.band(atY: 30), PageBand(raw: "grid"), "band grid at the top")
    checkEqual(page.band(atY: 2399), PageBand(raw: "grid"), "band grid at the bottom")
    checkEqual(page.band(atY: 2400), PageBand(raw: "extra"), "band extra at 24:00 (1.1)")
    checkEqual(page.band(atY: 8400), nil, "band below")
    checkEqual(page.band(atY: -1), nil, "band above")
    checkEqual(page.bandTop(PageBand(raw: "grid")), 0, "bandTop grid is 0")
    checkEqual(page.bandTop(PageBand(raw: "allday")), nil, "bandTop allday: the paper has no band")
    checkEqual(page.bandTop(PageBand(raw: "memo")), nil, "bandTop memo")

    let busy = dayLayout(demo + [allDay("a", 7, 8, title: "a"), allDay("b", 1, 20, title: "b")])
    checkEqual(busy.allDayBand.laneCount, 3, "3 all-day events → 3 lanes")
    checkEqual(busy.allDayBand.bars.map(\.title), ["b", "a", "締切"], "earlier start first (b since 10/1), then title")
    checkEqual(busy.allDayBand.bars.map(\.lane), [0, 1, 2], "lane = display order")
    checkEqual(busy.allDayBand.bars[0].continuesLeft, true, "b started before the day")
    checkEqual(busy.allDayBand.bars[0].continuesRight, true, "b continues after the day")
    checkEqual(busy.allDayBand.bars.map(\.minX), [76, 76, 76], "every bar spans the timeline column")
    checkEqual(busy.cells[.grid]?.minY, 0, "the grid stays at the top")
    checkEqual(busy.size.height, 8400, "the paper does not grow with the band")
    checkEqual(busy.nowLine?.y, 1000, "the now line stays")
    checkEqual(PageScroll.scrollDelta(old: page, new: busy, topVisibleY: 500), 0, "scrollDelta is always 0")
    checkEqual(PageScroll.scrollDelta(old: page, new: busy, topVisibleY: 30), 0, "scrollDelta at the top")
    checkEqual(page.sameGeometry(as: busy), true, "the band does not change the geometry")
    checkEqual(page.sameGeometry(as: dayLayout(demo, now: october(7, 15))), true, "only `now` changed")
    checkEqual(page.sameGeometry(as: dayLayout(demo, focus: day(2026, 10, 8))), false, "another day")

    let inked = dayLayout(demo, ink: [.allDayDay: 200, .grid: 9000])
    checkEqual(inked.size.height, 8400, "grid ink does not grow the paper (the free memo area stays 6,000)")
    checkEqual(inked.timeline.minY, 0, "the timeline stays at the top")
    checkEqual(inked.memo.minY, 0, "the memo area stays at the top")
    checkEqual(inked, page, "ink bottoms are not read")
    let tomorrow = dayLayout(demo, focus: day(2026, 10, 8))
    checkEqual(tomorrow.isToday, false, "not today")
    checkEqual(tomorrow.nowLine, nil, "no now line")
    checkEqual(tomorrow.allDayBand.laneCount, 0, "no all-day event on the 8th")
    checkEqual(tomorrow.allDayBand.bars.count, 0, "no bar on the 8th")
    checkEqual(tomorrow.allDayBand.todayColumn, nil, "not today in the band")
    checkEqual(tomorrow.timedBoxes.map(\.title), ["資料提出"], "the 8th's timed event")
    checkEqual(tomorrow.size.height, 8400, "the 8th's paper")
    checkEqual(PageNavigation.initialScrollY(page, now: demoNow, calendar: tokyo), 900, "today at 10:00 → 9:00 (100 lu per hour)")
    checkEqual(PageNavigation.initialScrollY(tomorrow, now: demoNow, calendar: tokyo), 700, "not today → 7:00")
    checkEqual(PageNavigation.initialScrollY(page, now: october(7, 0, 10), calendar: tokyo), 0, "clamped to 0:00")
    checkEqual(PageNavigation.initialScrollY(busy, now: demoNow, calendar: tokyo), 900, "the band does not move the start")
    let holiday = dayLayout([], focus: day(2026, 10, 12))
    checkEqual(holiday.dateLabels[0].holidayName, "スポーツの日", "holiday name")
    checkEqual(holiday.dateLabels[0].tone, .sundayOrHoliday, "holiday tone")
    checkEqual(holiday.allDayBand.tones, [.sundayOrHoliday], "holiday tone in the band")
    checkEqual(dayLayout([], focus: day(2026, 10, 10)).allDayBand.tones, [.saturday], "Saturday tone in the band")
    let trip = dayLayout(demo, focus: day(2026, 10, 11))
    checkEqual(trip.allDayBand.bars.map(\.title), ["家族旅行"], "the trip on Sunday")
    checkEqual(trip.allDayBand.bars[0].continuesLeft, true, "the trip started before")
    checkEqual(trip.allDayBand.bars[0].continuesRight, true, "the trip continues after")
    checkEqual(trip.allDayBand.tones, [.sundayOrHoliday], "Sunday tone in the band")
}

// MARK: - Year page

section("year page")
func yearLayout(_ events: [LayoutEvent], year: Int = 2026, ink: [CellKey: CGFloat] = [:], now: Date = demoNow) -> YearPageLayout {
    YearLayoutEngine.layout(YearLayoutInput(year: year, events: events, inkBottoms: ink, now: now, calendar: tokyo))
}
checkEqual(YearLayoutEngine.rowHeight(laneCount: 0, inkBottom: 0), 60, "row: base")
checkEqual(YearLayoutEngine.rowHeight(laneCount: 1, inkBottom: 0), 60, "row: 1 lane → 42 → base")
checkEqual(YearLayoutEngine.rowHeight(laneCount: 4, inkBottom: 0), 96, "row: 16 + 72 + 8")
checkEqual(YearLayoutEngine.rowHeight(laneCount: 0, inkBottom: 100), 112, "row: ink + 12")
checkEqual(YearLayoutEngine.rowHeight(laneCount: 40, inkBottom: 0), 400, "row: capped")
checkEqual(YearLayoutEngine.rowHeight(laneCount: 0, inkBottom: 5000), 400, "row: ink capped")
do {
    let plain = yearLayout([])
    checkEqual(plain.pageId, "y-2026", "year page id")
    checkEqual(plain.kind, .year, "kind")
    checkEqual(plain.year, 2026, "year")
    checkEqual(plain.rows.count, 31, "31 rows")
    checkEqual(plain.cells.count, 372, "12 × 31 cells")
    checkEqual(plain.invalidCells.map(\.raw), ["02-29", "02-30", "02-31", "04-31", "06-31", "09-31", "11-31"], "impossible dates of 2026")
    checkEqual(yearLayout([], year: 2028).invalidCells.map(\.raw), ["02-30", "02-31", "04-31", "06-31", "09-31", "11-31"], "2028 has a 2/29")
    checkEqual(plain.dateLabels.count, 365, "a label per existing day")
    checkEqual(yearLayout([], year: 2028).dateLabels.count, 366, "366 labels in a leap year")
    checkEqual(plain.size, CGSize(width: 1400, height: 1860), "31 × 60")
    checkEqual(plain.rows.map(\.frame.minY).prefix(3).map { $0 }, [0, 60, 120], "rows stack")
    checkEqual(plain.rows[30].dayNumber, 31, "last row is day 31")
    checkEqual(plain.cellFrame(month: 10, day: 7), CGRect(x: 56 + 9 * 112, y: 6 * 60, width: 112, height: 60), "cell of 10/7")
    checkEqual(plain.cellFrame(month: 1, day: 1), CGRect(x: 56, y: 0, width: 112, height: 60), "cell of 1/1")
    checkEqual(plain.cellFrame(month: 2, day: 30), CGRect(x: 168, y: 29 * 60, width: 112, height: 60), "2/30 has a cell too")
    checkEqual(plain.cellFrame(month: 13, day: 1), nil, "month 13 has no cell")
    checkEqual(plain.cellFrame(month: 1, day: 32), nil, "day 32 has no cell")
    checkEqual(plain.columnFrame(month: 12), CGRect(x: 56 + 11 * 112, y: 0, width: 112, height: 1860), "December's column")
    checkEqual(plain.chips.count, 0, "no chips")
    checkEqual(plain.allDayBars.count, 0, "no bars on the year page")
    checkEqual(plain.timedBoxes.count, 0, "no boxes on the year page")
    checkEqual(plain.nowLine, nil, "no now line on the year page")
    checkEqual(plain.todayCell, CellKey(raw: "10-07"), "today's cell")
    checkEqual(yearLayout([], year: 2025).todayCell, nil, "today is not in 2025")
    let labels = Dictionary(uniqueKeysWithValues: plain.dateLabels.map { ($0.day, $0) })
    checkEqual(labels[day(2026, 10, 7)]?.frame, CGRect(x: 56 + 9 * 112, y: 360, width: 40, height: 28), "weekday letter tap area")
    checkEqual(labels[day(2026, 10, 7)]?.isToday, true, "today label")
    checkEqual(labels[day(2026, 10, 12)]?.holidayName, "スポーツの日", "holiday name")
    checkEqual(labels[day(2026, 10, 12)]?.tone, .sundayOrHoliday, "holiday tone")
    checkEqual(labels[day(2026, 10, 10)]?.tone, .saturday, "Saturday tone")
    checkEqual(labels[day(2026, 1, 1)]?.holidayName, "元日", "New Year's Day")
    checkEqual(plain.dateLabels.filter(\.isToday).count, 1, "one today")

    checkEqual(plain.cell(at: CGPoint(x: 30, y: 100)), nil, "the day-number gutter belongs to no cell")
    checkEqual(plain.cell(at: CGPoint(x: 56, y: 100)), CellKey(raw: "01-02"), "January, day 2")
    checkEqual(plain.cell(at: CGPoint(x: 1400, y: 100)), CellKey(raw: "12-02"), "right edge is December")
    checkEqual(plain.cell(at: CGPoint(x: 100, y: 1860)), nil, "below the paper")
    checkEqual(plain.cell(at: CGPoint(x: 1401, y: 100)), nil, "right of the paper")
    checkEqual(plain.cell(at: CGPoint(x: 56 + 112, y: 100)), CellKey(raw: "02-02"), "column boundary maps to its own column")
    checkEqual(plain.cell(at: CGPoint(x: 200, y: 1800)), CellKey(raw: "02-31"), "an impossible date is a cell")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 30, y: 100)), CellKey(raw: "01-02"), "ink in the gutter → January")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: -10, y: -10)), CellKey(raw: "01-01"), "ink above-left → 1/1")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 1500, y: 100)), CellKey(raw: "12-02"), "ink right of the paper → December")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 100, y: 5000)), CellKey(raw: "01-31"), "ink below the paper → day 31")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 500, y: 100)), CellKey(raw: "04-02"), "ink inside → its cell")
    checkEqual(plain.growsWithInk(CellKey(raw: "02-30")), true, "every year cell grows")
    checkEqual(plain.growsWithInk(.memo), false, "memo is not a year cell")
    checkEqual(plain.growsWithInk(.grid), false, "grid is not a year cell")
    checkEqual(plain.row(atY: 0), 1, "row 1")
    checkEqual(plain.row(atY: 1859.9), 31, "row 31")
    checkEqual(plain.row(atY: 1860), nil, "below the rows")
    checkEqual(plain.band(atY: 100), PageBand(raw: "row:2"), "band row:2")
    checkEqual(plain.bandTop(PageBand(raw: "row:2")), 60, "bandTop row:2")
    checkEqual(plain.bandTop(PageBand(raw: "row:0")), nil, "there is no row 0")
    checkEqual(plain.bandTop(PageBand(raw: "row:32")), nil, "there is no row 32")
    checkEqual(plain.hit(at: CGPoint(x: 56 + 9 * 112 + 5, y: 365)), .date(day(2026, 10, 7)), "hit the weekday letter")
    checkEqual(plain.hit(at: CGPoint(x: 168 + 5, y: 29 * 60 + 5)), nil, "an impossible date has no weekday letter")
    checkEqual(plain.hit(at: CGPoint(x: 56 + 9 * 112 + 100, y: 400)), nil, "empty cell")

    // Demo events: the 16th grows, multi-day chips share a lane.
    let page = yearLayout(demo)
    checkEqual(page.rows[15].frame.height, 96, "10/16 has 4 all-day events → 16 + 4 × 18 + 8")
    checkEqual(page.rows[15].laneCount, 4, "4 lanes on the 16th")
    checkEqual(page.rows[16].frame.minY, plain.rows[16].frame.minY + 36, "the rows below move down by 36")
    checkEqual(page.cells[CellKey(raw: "02-16")]?.height, 96, "February's 16th cell is as tall")
    checkEqual(page.cellFrame(month: 10, day: 7), CGRect(x: 56 + 9 * 112, y: 6 * 60, width: 112, height: 60), "10/7 stays 60 with one lane")
    checkEqual(page.size.height, 1860 + 36, "paper grows by 36")
    let trip = page.chips.filter { $0.title == "家族旅行" }.sorted { $0.day < $1.day }
    checkEqual(trip.count, 5, "家族旅行 9–13: five chips")
    checkEqual(trip.map(\.day.day), [9, 10, 11, 12, 13], "one chip per day")
    checkEqual(Set(trip.map(\.lane)).count, 1, "all in the same lane")
    checkEqual(trip[0].continuesUp, false, "9th: starts there")
    checkEqual(trip[0].continuesDown, true, "9th: continues down")
    checkEqual(trip[2].continuesUp, true, "11th: continues up")
    checkEqual(trip[2].continuesDown, true, "11th: continues down")
    checkEqual(trip[4].continuesUp, true, "13th: continues up")
    checkEqual(trip[4].continuesDown, false, "13th: ends there")
    checkEqual(trip[0].linkToY, trip[1].frame.minY, "9th links to the 10th's chip")
    checkEqual(trip[3].linkToY, trip[4].frame.minY, "12th links to the 13th's chip")
    checkEqual(trip[4].linkToY, nil, "13th links nowhere")
    let cellX10 = 56.0 + 9 * 112
    checkRect(trip[0].frame, CGRect(x: cellX10 + 50.4, y: 8 * 60 + 16, width: 58.6, height: 16), "chip in the right 55 % of the cell")
    checkEqual(trip[0].isThin, false, "not thin")
    checkEqual(trip[0].fontScale, 1, "full font")
    let sixteenth = page.chips.filter { $0.day == day(2026, 10, 16) }.sorted { $0.lane < $1.lane }
    checkEqual(sixteenth.count, 4, "four chips on the 16th")
    checkEqual(sixteenth.map(\.lane), [0, 1, 2, 3], "four lanes")
    checkClose(sixteenth[3].frame.minY, page.rows[15].frame.minY + 16 + 3 * 18, "4th lane y")
    checkEqual(sixteenth.map(\.title), ["ゴミの日", "健康診断", "誕生日", "資料提出締切"], "same day and length → by title (Unicode order)")
    checkEqual(page.chips.count, 16, "運動会, キャンプ×2, 家族旅行×5, the 16th×4, 出張×2, 給料日, 締切")
    checkEqual(page.chips.filter { $0.title == "歯医者" }.count, 0, "timed events are not on the year page")
    let deadline = page.chips.first { $0.title == "締切" }
    checkEqual(page.hit(at: CGPoint(x: cellX10 + 55, y: 360 + 20)), .allDayBar(deadline?.eventId ?? "?"), "hit a chip")
    checkEqual(page.hit(at: CGPoint(x: cellX10 + 5, y: 365)), .date(day(2026, 10, 7)), "hit the weekday letter next to a chip")
    checkEqual(page.band(atY: page.rows[16].frame.minY + 5), PageBand(raw: "row:17"), "band of the 17th")
    checkEqual(PageScroll.scrollDelta(old: plain, new: page, topVisibleY: 1000), 36, "a point on the 17th moves down")
    checkEqual(PageScroll.scrollDelta(old: plain, new: page, topVisibleY: 930), 0, "a point on the 16th stays")
    checkEqual(PageScroll.scrollDelta(old: plain, new: page, topVisibleY: 100), 0, "a point above stays")
    checkEqual(PageScroll.scrollDelta(old: page, new: plain, topVisibleY: 1800), -36, "shrinking moves up")
    checkEqual(plain.sameGeometry(as: page), false, "different row heights")
    checkEqual(plain.sameGeometry(as: yearLayout([], now: october(20, 9))), true, "only `now` changed")
    checkEqual(plain.sameGeometry(as: yearLayout([], year: 2027)), false, "another year")

    // Ink grows a row (the deepest of the 12 cells of the row).
    let inked = yearLayout([], ink: [CellKey(raw: "03-05"): 100, CellKey(raw: "07-05"): 150, CellKey(raw: "02-30"): 90])
    checkEqual(inked.rows[4].frame.height, 162, "row 5: ink 150 + 12")
    checkEqual(inked.rows[29].frame.height, 102, "an impossible date's ink grows its row too")
    checkEqual(inked.rows[5].frame.minY, 300 + 102, "rows below move down")

    // Thinning at the cap: 40 all-day events on 10/20; another month's chip on the same row stays 16.
    var pile: [LayoutEvent] = [LayoutEvent(id: "march", title: "3月", allDay: true, start: date(2026, 3, 20), end: date(2026, 3, 21), colorHex: "#000000", calendarId: "c")]
    for i in 0..<40 { pile.append(allDay("pile\(i)", 20, 21, title: "p\(i)")) }
    let capped = yearLayout(pile)
    checkEqual(capped.rows[19].frame.height, 400, "row 20 capped at 400")
    checkEqual(capped.rows[19].laneCount, 40, "40 lanes")
    let thin = capped.chips.filter { $0.day == day(2026, 10, 20) }.sorted { $0.lane < $1.lane }
    checkEqual(thin.count, 40, "40 chips")
    let step = 378.0 / 40
    checkClose(thin[1].frame.minY - thin[0].frame.minY, step, "thinned step 378 / 40")
    checkClose(thin[0].frame.height, step - 2, "thinned lane")
    checkEqual(thin.allSatisfy(\.isThin), true, "lanes below 12 are thin")
    checkClose(thin[0].fontScale, (step - 2) / 16, "font scale of a thin chip")
    checkClose(thin[39].frame.maxY, capped.rows[19].frame.minY + 16 + 39 * step + step - 2, "last chip stays inside the row")
    let march = capped.chips.first { $0.eventId == "march" }
    checkEqual(march?.frame.height, 16, "March's chip on the same row is not thinned")
    checkEqual(march?.isThin, false, "March's chip is not thin")
    checkEqual(march?.frame.minY, capped.rows[19].frame.minY + 16, "March's chip y")
    checkEqual(capped.hit(at: CGPoint(x: cellX10 + 55, y: capped.rows[19].frame.minY + 17)), .date(day(2026, 10, 20)), "a thin chip opens the day")
    checkEqual(capped.hit(at: CGPoint(x: 56 + 2 * 112 + 55, y: capped.rows[19].frame.minY + 17)), .allDayBar("march"), "a normal chip opens the event")

    // 1.0.1: the screen's finger tap (`hit(at:minTarget:)`, minTarget = 44 pt ÷ zoom). The date area
    // is the cell's left 45 % × 28 lu grown to 44 pt on screen and clipped to the cell; chips first.
    let oct7 = day(2026, 10, 7)
    checkEqual(plain.hit(at: CGPoint(x: 1120, y: 390)), nil, "tap 1.0.1: the old 40 × 28 target misses the middle of 10/7")
    for zoom: CGFloat in [402.0 / 1400, 390.0 / 1400, 440.0 / 1400, 0.1237] {
        let target = 44 / zoom
        checkEqual(plain.hit(at: CGPoint(x: 1120, y: 390), minTarget: target), .date(oct7), "tap 1.0.1 zoom \(zoom): the middle of 10/7")
        checkEqual(plain.hit(at: CGPoint(x: 1174, y: 418), minTarget: target), .date(oct7), "tap 1.0.1 zoom \(zoom): the bottom-right of 10/7")
        checkEqual(plain.hit(at: CGPoint(x: 112, y: 30), minTarget: target), .date(day(2026, 1, 1)), "tap 1.0.1 zoom \(zoom): the middle of 1/1")
        checkEqual(plain.hit(at: CGPoint(x: 1344, y: 1830), minTarget: target), .date(day(2026, 12, 31)), "tap 1.0.1 zoom \(zoom): the middle of 12/31")
        checkEqual(plain.hit(at: CGPoint(x: 224, y: 1770), minTarget: target), nil, "tap 1.0.1 zoom \(zoom): 2/30")
        checkEqual(plain.hit(at: CGPoint(x: 20, y: 390), minTarget: target), nil, "tap 1.0.1 zoom \(zoom): the gutter")
        checkEqual(plain.hit(at: CGPoint(x: 1401, y: 390), minTarget: target), nil, "tap 1.0.1 zoom \(zoom): right of the paper")
        checkEqual(plain.hit(at: CGPoint(x: 700, y: 1860), minTarget: target), nil, "tap 1.0.1 zoom \(zoom): below the paper")
    }
    let ipad13Target: CGFloat = 44 / 0.6065
    checkEqual(plain.hit(at: CGPoint(x: 1134, y: 410), minTarget: ipad13Target), .date(oct7), "tap 1.0.1 13-inch overview: 70 lu in")
    checkEqual(plain.hit(at: CGPoint(x: 1145, y: 380), minTarget: ipad13Target), nil, "tap 1.0.1 13-inch overview: 81 lu is beyond 72.5 lu")
    let readableTarget = 44 / ZoomPolicy.readableZoom(.year)
    checkEqual(plain.hit(at: CGPoint(x: 1109, y: 372), minTarget: readableTarget), .date(oct7), "tap 1.0.1 1.339×: the right half of 「水」")
    checkEqual(plain.hit(at: CGPoint(x: 1164, y: 410), minTarget: readableTarget), nil, "tap 1.0.1 1.339×: the handwriting part")
    checkEqual(plain.hit(at: CGPoint(x: 1109, y: 395), minTarget: readableTarget), nil, "tap 1.0.1 1.339×: 35 lu is below 32.9 lu")
    checkEqual(plain.hit(at: CGPoint(x: 1109, y: 387), minTarget: 11), .date(oct7), "tap 1.0.1 4×: inside 50.4 × 28")
    checkEqual(plain.hit(at: CGPoint(x: 1109, y: 389), minTarget: 11), nil, "tap 1.0.1 4×: below 28 lu")
    for bad: CGFloat in [.nan, .infinity, 0, -5] {
        for p in [CGPoint(x: 1120, y: 390), CGPoint(x: 1069, y: 365), CGPoint(x: 20, y: 390), CGPoint(x: 224, y: 1770)] {
            checkEqual(plain.hit(at: p, minTarget: bad), plain.hit(at: p), "tap 1.0.1 minTarget \(bad) at \(p) == hit(at:)")
        }
    }
    let iphoneTarget: CGFloat = 44 / (402.0 / 1400)
    checkEqual(page.hit(at: CGPoint(x: cellX10 + 55, y: 360 + 20), minTarget: iphoneTarget), .allDayBar(deadline?.eventId ?? "?"), "tap 1.0.1: a chip comes first")
    checkEqual(page.hit(at: CGPoint(x: cellX10 + 45, y: 360 + 50), minTarget: iphoneTarget), .date(oct7), "tap 1.0.1: the rest of the cell at an iPhone's overview")
    checkEqual(capped.hit(at: CGPoint(x: cellX10 + 55, y: capped.rows[19].frame.minY + 17), minTarget: iphoneTarget), .date(day(2026, 10, 20)), "tap 1.0.1: a thin chip opens the day")
    checkEqual(capped.hit(at: CGPoint(x: 56 + 2 * 112 + 55, y: capped.rows[19].frame.minY + 17), minTarget: iphoneTarget), .allDayBar("march"), "tap 1.0.1: a normal chip opens the event")

    // monthSpans and initial scroll.
    let spans = YearLayoutEngine.monthSpans(events: demo, year: 2026, month: 10, calendar: tokyo)
    checkEqual(spans.first { $0.event.title == "家族旅行" }.map { [$0.startCol, $0.endCol, $0.lane] }, [8, 12, 0], "家族旅行 spans day indices 8…12")
    checkEqual(spans.filter { $0.startCol == 15 }.map(\.lane).sorted(), [0, 1, 2, 3], "four lanes on the 16th")
    checkEqual(YearLayoutEngine.monthSpans(events: demo, year: 2026, month: 9, calendar: tokyo).count, 0, "nothing in September")
    checkEqual(PageNavigation.initialScrollY(page, now: demoNow, calendar: tokyo), page.rows[4].frame.minY, "today 10/7 → the row of the 5th")
    checkEqual(PageNavigation.initialScrollY(page, now: date(2026, 1, 1, 9), calendar: tokyo), 0, "today 1/1 → top")
    checkEqual(PageNavigation.initialScrollY(page, now: date(2025, 10, 7, 9), calendar: tokyo), 0, "another year → top")
    checkEqual(PageNavigation.initialScrollY(page, now: date(2026, 10, 31, 9), calendar: tokyo), page.rows[28].frame.minY, "today 10/31 → the row of the 29th")
}

// MARK: - Month page as a PageLayout

section("month page as a PageLayout")
do {
    let plain = layout([])
    checkEqual(plain.kind, .month, "kind")
    checkEqual(plain.pageId, "m1-2026-10", "month page id")
    checkEqual(plain.month, YearMonth(year: 2026, month: 10), "month from the grid")
    checkEqual(plain.timedBoxes.count, 0, "no boxes on the month page")
    checkEqual(plain.nowLine, nil, "no now line on the month page")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 650, y: 10)), .day(day(2026, 10, 1)), "ink inside → its cell")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: -5, y: 10)), .day(day(2026, 9, 28)), "ink left of the paper → the nearest cell")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 1500, y: 200)), .day(day(2026, 10, 11)), "ink right of the paper → the last column")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 100, y: -20)), .day(day(2026, 9, 28)), "ink above the paper → row 0")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 100, y: 9000)), .memo, "ink below the paper → memo")
    checkEqual(plain.inkCell(forCenter: CGPoint(x: 100, y: 1100)), .memo, "ink in the memo area")
    checkEqual(plain.growsWithInk(.memo), true, "memo grows")
    checkEqual(plain.growsWithInk(.day(day(2026, 10, 1))), true, "day cells grow")
    checkEqual(plain.growsWithInk(.grid), false, "grid is not a month cell")
    checkEqual(plain.band(atY: 10), PageBand(raw: "row:0"), "band row:0")
    checkEqual(plain.band(atY: 1049.9), PageBand(raw: "row:5"), "band row:5")
    checkEqual(plain.band(atY: 1100), PageBand(raw: "memo"), "band memo")
    checkEqual(plain.band(atY: 7050), nil, "band below")
    checkEqual(plain.band(atY: -1), nil, "band above")
    checkEqual(plain.bandTop(PageBand(raw: "row:3")), 525, "bandTop row:3")
    checkEqual(plain.bandTop(PageBand(raw: "memo")), 1050, "bandTop memo")
    checkEqual(plain.bandTop(PageBand(raw: "row:6")), nil, "no row 6")
    checkEqual(plain.bandTop(PageBand(raw: "allday")), nil, "no allday band")
    let inked = layout([], ink: [.day(day(2026, 10, 14)): 300, .memo: 900])
    checkEqual(PageScroll.scrollDelta(old: plain, new: inked, topVisibleY: 600), 137, "PageScroll agrees with MonthLayoutEngine.scrollDelta")
    checkEqual(PageScroll.scrollDelta(old: plain, new: inked, topVisibleY: 1100), 137, "memo band")
    checkEqual(PageScroll.scrollDelta(old: plain, new: inked, topVisibleY: 360), 0, "the changed row keeps its top")
    checkEqual(plain.sameGeometry(as: layout([])), true, "same input → same geometry")
    checkEqual(plain.sameGeometry(as: inked), false, "ink changes the geometry")
    checkEqual(plain.sameGeometry(as: layout([], now: date(2026, 10, 20, 9))), true, "`now` does not change the geometry")
    checkEqual(plain.sameGeometry(as: weekLayout([])), false, "another kind")
    let erased: any PageLayout = plain
    checkEqual(erased.cell(at: CGPoint(x: 650, y: 10)), .day(day(2026, 10, 1)), "works through the existential")
}

// MARK: - M3b: rect → event range, event range → rect (M3B_CONTRACT §1 / §6.1; expectations from
// the web tests/page-geometry.test.mjs, shifted by the band height where a page has one)

section("event geometry (M3b)")

/// "2026-10-04 09:00–2026-10-04 10:30" (+ " allDay") in the fixed calendar, for readable failures.
let rangeFormatter: DateFormatter = {
    let f = DateFormatter()
    f.calendar = tokyo
    f.timeZone = tokyo.timeZone
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd HH:mm"
    return f
}()

func fmt(_ r: EventRange?) -> String {
    guard let r = r else { return "nil" }
    return "\(rangeFormatter.string(from: r.start))–\(rangeFormatter.string(from: r.end))" + (r.allDay ? " allDay" : "")
}

/// The day the range starts on ("2026-10-04"), or "nil".
func ymd(_ r: EventRange?) -> String {
    r.map { DayKey($0.start, calendar: tokyo).description } ?? "nil"
}

/// A rect from two corners; a reversed drag gives a negative size (the engines normalize it).
func rect(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> CGRect {
    CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0)
}

do {
    let d4 = day(2026, 10, 4)
    let allDay4 = EventRange.allDay(d4, calendar: tokyo)
    checkEqual(fmt(allDay4), "2026-10-04 00:00–2026-10-05 00:00 allDay", "EventRange.allDay")
    checkEqual(allDay4.isValid, true, "allDay is valid")
    let t = EventRange.timed(d4, startMinute: 540, endMinute: 630, calendar: tokyo)
    checkEqual(fmt(t), "2026-10-04 09:00–2026-10-04 10:30", "EventRange.timed(540, 630)")
    checkEqual(t.start, date(2026, 10, 4, 9), "timed start is the wall-clock time")
    checkEqual(t.allDay, false, "timed is not all-day")
    checkEqual(fmt(EventRange.timed(d4, startMinute: 1380, endMinute: 1440, calendar: tokyo)), "2026-10-04 23:00–2026-10-05 00:00", "endMinute 1440 is the next midnight")
    checkEqual(fmt(EventRange.timed(d4, startMinute: 0, endMinute: 60, calendar: tokyo)), "2026-10-04 00:00–2026-10-04 01:00", "startMinute 0")
    checkEqual(EventRange.timed(d4, startMinute: 600, endMinute: 600, calendar: tokyo).isValid, false, "zero length is invalid")
    checkEqual(EventRange(start: date(2026, 10, 4, 10), end: date(2026, 10, 4, 9), allDay: false).isValid, false, "end before start is invalid")
}

do {
    checkEqual(EventGeometry.tapMaxHeight, 12, "tapMaxHeight")
    checkEqual(EventGeometry.minDragMinutes, 30, "minDragMinutes")
    checkEqual(EventGeometry.defaultDurationMinutes, 60, "defaultDurationMinutes")
    checkEqual(EventGeometry.dayMinutes, 1440, "dayMinutes")
    checkEqual(EventGeometry.roundMinutes(547.5, step: 15), 555, "roundMinutes 547.5 → 555 (0.5 rounds up)")
    checkEqual(EventGeometry.roundMinutes(552.49, step: 15), 555, "roundMinutes 552.49 → 555")
    checkEqual(EventGeometry.roundMinutes(547.49, step: 15), 540, "roundMinutes 547.49 → 540")
    checkEqual(EventGeometry.roundMinutes(540.0000001, step: 15), 540, "roundMinutes 540.0000001 → 540")
    checkEqual(EventGeometry.roundMinutes(540.000000001, step: 15, .ceil), 540, "roundMinutes: within 1e-9 of a multiple counts as that multiple (ceil)")
    checkEqual(EventGeometry.roundMinutes(539.999999999, step: 15, .floor), 540, "roundMinutes: within 1e-9 of a multiple counts as that multiple (floor)")
    checkEqual(EventGeometry.roundMinutes(547, step: 30, .floor), 540, "roundMinutes floor")
    checkEqual(EventGeometry.roundMinutes(541, step: 30, .ceil), 570, "roundMinutes ceil")
    checkEqual(EventGeometry.roundMinutes(0, step: 15), 0, "roundMinutes 0")
    checkEqual(EventGeometry.roundMinutes(1440, step: 15), 1440, "roundMinutes 1440")
    checkEqual(EventGeometry.roundMinutes(7.5, step: 15), 15, "roundMinutes 7.5 → 15")
    checkEqual(EventGeometry.roundMinutes(7.49, step: 15), 0, "roundMinutes 7.49 → 0")
    checkEqual(EventGeometry.minutes(forY: 150, hourHeight: 100), 90, "minutes(forY:) day")
    checkEqual(EventGeometry.minutes(forY: 80, hourHeight: 80), 60, "minutes(forY:) week")
    checkEqual(EventGeometry.minutes(forY: -5, hourHeight: 100), 0, "minutes(forY:) clamped at 0")
    checkEqual(EventGeometry.minutes(forY: 3000, hourHeight: 100), 1440, "minutes(forY:) clamped at 1440")
    checkEqual(EventGeometry.minutes(forY: CGFloat.nan, hourHeight: 100), 0, "minutes(forY:) NaN → 0")
    checkEqual(EventGeometry.normalized(rect(300, 1050, 100, 900)), CGRect(x: 100, y: 900, width: 200, height: 150), "normalized: a reversed drag")
    checkEqual(EventGeometry.normalized(rect(100, 900, 300, 1050)), CGRect(x: 100, y: 900, width: 200, height: 150), "normalized: unchanged")
    checkEqual(EventGeometry.normalized(CGRect(x: 0, y: CGFloat.nan, width: 10, height: 10)), nil, "normalized: NaN → nil")
    checkEqual(EventGeometry.normalized(CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 10)), nil, "normalized: infinite → nil")

    func slot(_ y0: CGFloat, _ y1: CGFloat) -> [Int] {
        let s = EventGeometry.timelineSlot(minY: y0, maxY: y1, hourHeight: 100)
        return [s.startMinute, s.endMinute]
    }
    checkEqual(slot(900, 1050), [540, 630], "slot 9:00–10:30")
    checkEqual(slot(910, 1060), [540, 630], "slot: nearest 15 (down)")
    checkEqual(slot(915, 1065), [555, 645], "slot: nearest 15 (up)")
    checkEqual(slot(900, 950), [540, 570], "slot: exactly 30 min stays")
    checkEqual(slot(905, 925), [540, 600], "slot: shorter than 30 min → 1 hour")
    checkEqual(slot(1050, 900), [540, 630], "slot: minY/maxY in either order")
    checkEqual(slot(1398, 1504), [840, 900], "slot: slightly past the hour lines → the lines")
    checkEqual(slot(1403, 1495), [840, 900], "slot: slightly short of the hour lines → the lines")
    checkEqual(slot(1400, 1513), [840, 915], "slot: past 7.5 min the next line wins")
    checkEqual(slot(1275, 1275), [750, 810], "slot: tap → the half hour under the point")
    checkEqual(slot(1270, 1281.9), [750, 810], "slot: height 11.9 is a tap")
    checkEqual(slot(1270, 1282), [765, 825], "slot: height 12 is a drag")
    checkEqual(slot(2300, 2500), [1380, 1440], "slot: end clamped at 24:00")
    checkEqual(slot(2390, 2390), [1410, 1440], "slot: tap at 23:54")
    checkEqual(slot(2380, 2400), [1425, 1440], "slot: short drag at the bottom: +1h then clamp")
    checkEqual(slot(2400, 2400), [1380, 1440], "slot: tap exactly at 24:00 never yields 0 min")
    checkEqual(slot(2500, 2600), [1380, 1440], "slot: rect entirely below the page")
    checkEqual(slot(-100, -50), [0, 60], "slot: above the page clamps to 0:00")
    let w = EventGeometry.timelineSlot(minY: 1117, maxY: 1206, hourHeight: 80)
    checkEqual([w.startMinute, w.endMinute], [840, 900], "slot (week, hourHeight 80): 13:57.75 → 15:04.5 is 14:00–15:00")
}

// MARK: Day page

section("rect → event range: day page")
do {
    let page = dayLayout([], focus: day(2026, 10, 4))
    let g = page.grid.minY
    checkEqual(g, 0, "the band is not on the paper (M4b): the grid starts at 0 and the web expectations apply unshifted")
    func ev(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> String {
        fmt(page.eventRange(for: rect(x0, y0 + g, x1, y1 + g), now: demoNow, calendar: tokyo))
    }
    checkEqual(ev(100, 900, 300, 1050), "2026-10-04 09:00–2026-10-04 10:30", "day: 9:00–10:30")
    checkEqual(ev(100, 910, 300, 1060), "2026-10-04 09:00–2026-10-04 10:30", "day: nearest 15 (down)")
    checkEqual(ev(100, 915, 300, 1065), "2026-10-04 09:15–2026-10-04 10:45", "day: nearest 15 (up)")
    checkEqual(ev(100, 900, 300, 950), "2026-10-04 09:00–2026-10-04 09:30", "day: exactly 30 min stays")
    checkEqual(ev(100, 905, 300, 925), "2026-10-04 09:00–2026-10-04 10:00", "day: shorter than 30 min → 1 hour")
    checkEqual(ev(300, 1050, 100, 900), "2026-10-04 09:00–2026-10-04 10:30", "day: a reversed drag is normalized")
    checkEqual(ev(100, 1398, 300, 1504), "2026-10-04 14:00–2026-10-04 15:00", "day: slightly past the hour lines")
    checkEqual(ev(100, 1403, 300, 1495), "2026-10-04 14:00–2026-10-04 15:00", "day: slightly short of the hour lines")
    checkEqual(ev(100, 1400, 300, 1513), "2026-10-04 14:00–2026-10-04 15:15", "day: past 7.5 min the next line wins")
    checkEqual(ev(700, 900, 950, 1050), "2026-10-04 09:00–2026-10-04 10:30", "day: the memo area still means the day")
    checkEqual(ev(0, 900, 40, 1050), "2026-10-04 09:00–2026-10-04 10:30", "day: the time gutter still means the day")
    checkEqual(ev(200, 1275, 200, 1275), "2026-10-04 12:30–2026-10-04 13:30", "day: tap → the half hour under the point")
    checkEqual(ev(200, 1270, 205, 1281.9), "2026-10-04 12:30–2026-10-04 13:30", "day: height 11.9 is a tap")
    checkEqual(ev(200, 1270, 205, 1282), "2026-10-04 12:45–2026-10-04 13:45", "day: height 12 is a drag")
    checkEqual(ev(200, 2300, 300, 2500), "2026-10-04 23:00–2026-10-05 00:00", "day: end clamped to 24:00")
    checkEqual(ev(200, 2390, 200, 2390), "2026-10-04 23:30–2026-10-05 00:00", "day: tap at 23:54")
    checkEqual(ev(200, 2380, 300, 2400), "2026-10-04 23:45–2026-10-05 00:00", "day: short drag at the bottom")
    checkEqual(ev(200, 2400, 200, 2400), "2026-10-04 23:00–2026-10-05 00:00", "day: tap exactly at 24:00")
    checkEqual(ev(200, 2500, 300, 2600), "2026-10-04 23:00–2026-10-05 00:00", "day: rect entirely below the page")
    checkEqual(ev(200, -100, 300, -50), "2026-10-04 00:00–2026-10-04 01:00", "day: above the page clamps to 0:00")
    checkEqual(fmt(page.eventRange(for: rect(200, 0, 300, 20), now: demoNow, calendar: tokyo)), "2026-10-04 00:00–2026-10-04 01:00", "day: the paper's top is 0:00 (no band above the grid): a 20 lu drag there is 0:00–0:12 → one hour")
    checkEqual(page.eventRange(for: CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1), now: demoNow, calendar: tokyo), nil, "day: a NaN rect → nil")
    checkEqual(page.eventRange(for: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 1), now: demoNow, calendar: tokyo), nil, "day: an infinite rect → nil")
    if let dev = page.eventRange(for: rect(100, 900 + g, 300, 1050 + g), now: demoNow) {
        checkEqual(DayKey(dev.start, calendar: DayKey.deviceCalendar), day(2026, 10, 4), "day: the device-calendar overload keeps the day")
        checkEqual(TimedEventEngine.minutesOfDay(dev.start, calendar: DayKey.deviceCalendar), 540, "day: the device-calendar overload: 9:00 device time")
        checkEqual(TimedEventEngine.minutesOfDay(dev.end, calendar: DayKey.deviceCalendar), 630, "day: the device-calendar overload: 10:30 device time")
        checkEqual(page.snapRect(for: dev) != nil, true, "day: the device-calendar snapRect overload")
    } else {
        check(false, "day: the device-calendar overload returned nil")
    }

    let nine = EventRange.timed(day(2026, 10, 4), startMinute: 540, endMinute: 630, calendar: tokyo)
    checkRect(page.snapRect(for: nine, calendar: tokyo), CGRect(x: 72, y: g + 900, width: 588, height: 150), "day snapRect 9:00–10:30 = the timeline column")
    checkRect(page.previewRect(for: rect(700, 910 + g, 950, 1060 + g), now: demoNow, calendar: tokyo), CGRect(x: 72, y: g + 900, width: 588, height: 150), "day previewRect: a memo-area drag → the timeline column")
    checkEqual(page.snapRect(for: .allDay(day(2026, 10, 4), calendar: tokyo), calendar: tokyo), nil, "day snapRect all-day → nil (the band is not on the paper)")
    checkEqual(page.snapRect(for: .allDay(day(2026, 10, 5), calendar: tokyo), calendar: tokyo), nil, "day snapRect: another day → nil")
    checkEqual(page.snapRect(for: .timed(day(2026, 10, 5), startMinute: 540, endMinute: 600, calendar: tokyo), calendar: tokyo), nil, "day snapRect: timed on another day → nil")
    checkEqual(page.snapRect(for: EventRange(start: date(2026, 10, 3, 22), end: date(2026, 10, 4, 2), allDay: false), calendar: tokyo), nil, "day snapRect: starts the day before → nil")
    checkRect(page.snapRect(for: EventRange(start: date(2026, 10, 4, 23), end: date(2026, 10, 5, 2), allDay: false), calendar: tokyo), CGRect(x: 72, y: g + 2300, width: 588, height: 100), "day snapRect: ends the next day → clipped to 24:00")
    checkRect(page.snapRect(for: EventRange(start: date(2026, 10, 4, 23), end: date(2026, 10, 5, 0), allDay: false), calendar: tokyo), CGRect(x: 72, y: g + 2300, width: 588, height: 100), "day snapRect: ends exactly at midnight")
    checkEqual(page.snapRect(for: EventRange(start: date(2026, 10, 4, 10), end: date(2026, 10, 4, 10), allDay: false), calendar: tokyo), nil, "day snapRect: zero length → nil")
    checkEqual(page.snapRect(for: EventRange(start: date(2026, 10, 4, 10), end: date(2026, 10, 4, 9), allDay: false), calendar: tokyo), nil, "day snapRect: inverted → nil")
    checkRect(page.snapRect(for: EventRange(start: date(2026, 10, 4, 10, 5), end: date(2026, 10, 4, 10, 35), allDay: false), calendar: tokyo), CGRect(x: 72, y: g + 1000 + 500 / 60, width: 588, height: 50), "day snapRect: minutes that are not on the 15 grid are drawn where they are")
    // All-day events go to the fixed band: the grid stays at the paper's top and the rects do not move.
    let busy = dayLayout([allDay("a", 4, 5), allDay("b", 4, 5), allDay("c", 4, 5), allDay("d", 4, 5)], focus: day(2026, 10, 4))
    checkEqual(busy.grid.minY, 0, "a busy band does not move the grid")
    checkEqual(busy.allDayBand.laneCount, 4, "the 4 all-day events are in the fixed band")
    checkEqual(fmt(busy.eventRange(for: rect(100, 900 + busy.grid.minY, 300, 1050 + busy.grid.minY), now: demoNow, calendar: tokyo)), "2026-10-04 09:00–2026-10-04 10:30", "day: y is relative to the grid's top")
    checkRect(busy.snapRect(for: nine, calendar: tokyo), CGRect(x: 72, y: 900, width: 588, height: 150), "day snapRect 9:00–10:30 is at y 900 whatever the band holds")
}

// MARK: Week page

section("rect → event range: week page")
do {
    let page = weekLayout([]) // Mon 10/5 – Sun 10/11 2026
    let g = page.grid.minY
    checkEqual(g, 0, "the band is not on the paper (M4b): the grid starts at 0")
    func center(_ i: Int) -> CGFloat { PaperSpec.weekGutter + (CGFloat(i) + 0.5) * colW }
    func ev(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> String {
        fmt(page.eventRange(for: rect(x0, y0 + g, x1, y1 + g), now: demoNow, calendar: tokyo))
    }
    func at(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) -> String {
        ymd(page.eventRange(for: rect(x0, y0 + g, x1, y1 + g), now: demoNow, calendar: tokyo))
    }
    checkEqual(ev(700, 720, 760, 840), "2026-10-08 09:00–2026-10-08 10:30", "week: x 700 is column 3 (Thursday)")
    checkEqual(ev(center(3), 1117, center(3), 1206), "2026-10-08 14:00–2026-10-08 15:00", "week: slightly past the hour lines")
    checkRect(page.previewRect(for: rect(center(3), 1117 + g, center(3), 1206 + g), now: demoNow, calendar: tokyo), CGRect(x: page.columnFrame(3).minX, y: g + 1120, width: colW, height: 80), "week previewRect 14:00–15:00")
    checkRect(page.snapRect(for: .timed(day(2026, 10, 8), startMinute: 840, endMinute: 900, calendar: tokyo), calendar: tokyo), CGRect(x: page.columnFrame(3).minX, y: g + 1120, width: colW, height: 80), "week snapRect 14:00–15:00")
    checkEqual(ev(center(2), 1000, center(2), 1000), "2026-10-07 12:30–2026-10-07 13:30", "week: tap at 12:30")
    checkEqual(at(0, 720, 60, 840), "2026-10-05", "week: the gutter → Monday (column 0)")
    checkEqual(at(1450, 720, 1500, 840), "2026-10-11", "week: right of the paper → Sunday (column 6)")
    checkEqual(at(1300, 720, 1390, 840), "2026-10-11", "week: column 6 is Sunday")
    checkEqual(at(-100, 720, -50, 840), "2026-10-05", "week: left of the paper → Monday")
    checkEqual(ev(700, 1800, 760, 2000), "2026-10-08 22:30–2026-10-09 00:00", "week: end clamped at 24:00")
    checkEqual(ev(700, -100, 760, -50), "2026-10-08 00:00–2026-10-08 01:00", "week: above the grid clamps to 0:00")
    checkEqual(fmt(page.eventRange(for: rect(700, 0, 760, 30), now: demoNow, calendar: tokyo)), "2026-10-08 00:00–2026-10-08 00:30", "week: the paper's top is 0:00 (no band above the grid): a 30 lu drag there is 0:00–0:30")
    for i in 0..<7 {
        checkEqual(at(center(i) - 20, 720, center(i) + 20, 840), page.days[i].description, "week: column \(i)")
    }
    let c1 = page.columnFrame(1)
    checkEqual(at(c1.minX - 10, 720, c1.minX + 30, 840), "2026-10-06", "week: a rect over two columns → the column under its centre (right)")
    checkEqual(at(c1.minX - 30, 720, c1.minX + 10, 840), "2026-10-05", "week: … (left)")
    checkEqual(page.nearestColumn(atX: 0), 0, "nearestColumn 0")
    checkEqual(page.nearestColumn(atX: 63.9), 0, "nearestColumn in the gutter")
    checkEqual(page.nearestColumn(atX: 64), 0, "nearestColumn 64")
    checkEqual(page.nearestColumn(atX: 64 + colW), 1, "nearestColumn: the left edge of column 1")
    checkEqual(page.nearestColumn(atX: 64 + colW - 0.001), 0, "nearestColumn: just left of it")
    checkEqual(page.nearestColumn(atX: 1400), 6, "nearestColumn 1400")
    checkEqual(page.nearestColumn(atX: 5000), 6, "nearestColumn far right")
    checkEqual(page.nearestColumn(atX: -100), 0, "nearestColumn far left")
    checkEqual(page.nearestColumn(atX: CGFloat.nan), 0, "nearestColumn NaN → 0")
    checkRect(page.previewRect(for: rect(700, 725 + g, 760, 845 + g), now: demoNow, calendar: tokyo), CGRect(x: page.columnFrame(3).minX, y: g + 720, width: colW, height: 120), "week previewRect: 9:03.75 → 9:00, 10:33.75 → 10:30")
    checkRect(page.previewRect(for: rect(10, 1900 + g, 20, 1900 + g), now: demoNow, calendar: tokyo), CGRect(x: 64, y: g + 1880, width: colW, height: 40), "week previewRect: gutter tap at 23:45 → column 0, 23:30–24:00")
    checkEqual(page.snapRect(for: .allDay(day(2026, 10, 7), calendar: tokyo), calendar: tokyo), nil, "week snapRect all-day → nil (the band is not on the paper)")
    checkEqual(page.snapRect(for: .allDay(day(2026, 10, 12), calendar: tokyo), calendar: tokyo), nil, "week snapRect: next week → nil")
    checkEqual(page.snapRect(for: .allDay(day(2026, 10, 4), calendar: tokyo), calendar: tokyo), nil, "week snapRect: the Sunday before → nil")
    checkEqual(page.snapRect(for: .timed(day(2026, 10, 12), startMinute: 540, endMinute: 600, calendar: tokyo), calendar: tokyo), nil, "week snapRect: timed next week → nil")
    checkRect(page.snapRect(for: EventRange(start: date(2026, 10, 11, 23), end: date(2026, 10, 12, 2), allDay: false), calendar: tokyo), CGRect(x: page.columnFrame(6).minX, y: g + 1840, width: colW, height: 80), "week snapRect: ends after Sunday → clipped to 24:00")
    checkEqual(page.snapRect(for: EventRange(start: date(2026, 10, 7, 10), end: date(2026, 10, 7, 10), allDay: false), calendar: tokyo), nil, "week snapRect: zero length → nil")
    checkEqual(page.snapRect(for: EventRange(start: date(2026, 10, 4, 23), end: date(2026, 10, 5, 2), allDay: false), calendar: tokyo), nil, "week snapRect: starts before the week → nil")
}

// MARK: Month page

section("rect → event range: month page")
do {
    let page = layout([]) // October 2026, Monday start: grid 9/28 – 11/8, rows of 175, memo from 1050
    checkEqual(page.memo.minY, 1050, "memo starts at 1050")
    checkEqual(page.size.height, 7050, "page height 7,050")
    let now14 = date(2026, 10, 14, 22, 30)
    func ev(_ r: CGRect, now: Date = now14) -> String { fmt(page.eventRange(for: r, now: now, calendar: tokyo)) }
    func at(_ r: CGRect, now: Date = now14) -> String { ymd(page.eventRange(for: r, now: now, calendar: tokyo)) }
    checkEqual(ev(rect(850, 20, 950, 140)), "2026-10-02 00:00–2026-10-03 00:00 allDay", "month: row 0 col 4 = 10/02, all-day")
    checkEqual(at(rect(410, 360, 490, 380)), "2026-10-14", "month: row 2 col 2 = 10/14")
    checkEqual(at(rect(150, 150, 250, 200)), "2026-10-06", "month: centre (200, 175) → the next cell (row 1, col 1)")
    checkEqual(at(rect(-100, -100, -50, -50)), "2026-09-28", "month: outside top-left → 9/28")
    checkEqual(at(rect(1450, 1000, 1500, 1040)), "2026-11-08", "month: outside right → row 5 col 6 = 11/08")
    checkEqual(at(rect(1250, 900, 1250, 900)), "2026-11-08", "month: a tap in row 5 col 6")
    checkEqual(at(rect(1400, 1049.9, 1400, 1049.9)), "2026-11-08", "month: the right edge belongs to the last column")
    checkEqual(at(rect(0, 0, 0, 0)), "2026-09-28", "month: a tap at the origin")
    // The memo area means today when today is in the month, else the 1st.
    let memo = rect(300, 1300, 700, 1420)
    checkEqual(ev(memo), "2026-10-14 00:00–2026-10-15 00:00 allDay", "memo: today (10/14)")
    checkRect(page.previewRect(for: memo, now: now14, calendar: tokyo), CGRect(x: 400, y: 350, width: 200, height: 175), "memo preview: 10/14 = row 2 col 2")
    checkEqual(at(memo, now: date(2026, 11, 3)), "2026-10-01", "memo: today in a neighbouring month on the grid → the 1st")
    checkEqual(at(memo, now: date(2026, 9, 29)), "2026-10-01", "memo: today in September → the 1st")
    checkEqual(at(memo, now: date(2025, 10, 14)), "2026-10-01", "memo: the same month of another year → the 1st")
    checkRect(page.previewRect(for: memo, now: date(2027, 1, 1), calendar: tokyo), CGRect(x: 600, y: 0, width: 200, height: 175), "memo preview: 10/1 = row 0 col 3")
    checkEqual(at(memo, now: date(2026, 10, 31, 23, 59)), "2026-10-31", "memo: the last day of the month")
    checkEqual(at(memo, now: date(2026, 10, 1, 0, 0)), "2026-10-01", "memo: the first instant of the month")
    checkEqual(at(rect(100, 1040, 100, 1060)), "2026-10-14", "memo: a centre exactly at memo.minY is the memo")
    checkEqual(at(rect(100, 1040, 100, 1059.8)), "2026-11-02", "memo: just above it is the last row")
    for r in [rect(50, 1100, 50, 1100), rect(1390, 7049, 1395, 7050), rect(700, 7100, 720, 7200), rect(1450, 1100, 1500, 1200), rect(-50, 7300, -40, 7301)] {
        checkEqual(at(r, now: date(2026, 10, 6)), "2026-10-06", "memo: taps, the page bottom and below the page \(r)")
    }
    // snapRect: the cell of the range's first day (a timed range too), nil off the grid.
    checkRect(page.snapRect(for: .allDay(day(2026, 10, 14), calendar: tokyo), calendar: tokyo), CGRect(x: 400, y: 350, width: 200, height: 175), "month snapRect 10/14")
    checkRect(page.snapRect(for: .timed(day(2026, 10, 14), startMinute: 540, endMinute: 600, calendar: tokyo), calendar: tokyo), CGRect(x: 400, y: 350, width: 200, height: 175), "month snapRect: a timed range → its day's cell")
    checkRect(page.snapRect(for: .allDay(day(2026, 9, 28), calendar: tokyo), calendar: tokyo), CGRect(x: 0, y: 0, width: 200, height: 175), "month snapRect 9/28 (first cell)")
    checkRect(page.snapRect(for: .allDay(day(2026, 11, 8), calendar: tokyo), calendar: tokyo), CGRect(x: 1200, y: 875, width: 200, height: 175), "month snapRect 11/8 (last cell)")
    checkEqual(page.snapRect(for: .allDay(day(2026, 11, 9), calendar: tokyo), calendar: tokyo), nil, "month snapRect: 11/9 is off the grid")
    checkEqual(page.snapRect(for: .allDay(day(2026, 9, 27), calendar: tokyo), calendar: tokyo), nil, "month snapRect: 9/27 is off the grid")
    checkRect(page.previewRect(for: rect(850, 20, 950, 140), now: now14, calendar: tokyo), CGRect(x: 800, y: 0, width: 200, height: 175), "month previewRect 10/02")
    checkRect(page.previewRect(for: rect(-50, 1000, -40, 1001), now: now14, calendar: tokyo), CGRect(x: 0, y: 875, width: 200, height: 175), "month previewRect: outside left → row 5 col 0")
    checkRect(page.previewRect(for: rect(-50, 2000, -40, 2001), now: date(2027, 3, 1), calendar: tokyo), CGRect(x: 600, y: 0, width: 200, height: 175), "month previewRect: below the page → the memo day (10/1 = row 0 col 3)")
    checkEqual(page.eventRange(for: CGRect(x: 0, y: CGFloat.nan, width: 1, height: 1), now: now14, calendar: tokyo), nil, "month: a NaN rect → nil")
    // A grown row moves the cells below it; the rects follow the layout.
    let inked = layout([], ink: [.day(day(2026, 10, 7)): 300])
    let cell14 = inked.cells[.day(day(2026, 10, 14))]!
    check(cell14.minY > 350, "ink on 10/7 moves row 2 down")
    checkEqual(ymd(inked.eventRange(for: cell14.insetBy(dx: 20, dy: 20), now: now14, calendar: tokyo)), "2026-10-14", "month: a grown row moves the cells")
    checkRect(inked.previewRect(for: cell14.insetBy(dx: 20, dy: 20), now: now14, calendar: tokyo), cell14, "month: … and the preview follows")
    checkEqual(ymd(inked.eventRange(for: rect(300, inked.memo.minY + 10, 700, inked.memo.minY + 50), now: now14, calendar: tokyo)), "2026-10-14", "month: the memo area moved too")
    // February 2026 (Monday start: grid 1/26 – 3/8): the memo day is the 1st when today is in October.
    let feb = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 2), events: [], inkBottoms: [:], now: now14, calendar: tokyo))
    checkEqual(ymd(feb.eventRange(for: memo, now: now14, calendar: tokyo)), "2026-02-01", "February page: memo → 2/1")
    checkEqual(ymd(feb.eventRange(for: memo, now: date(2026, 2, 20), calendar: tokyo)), "2026-02-20", "February page: memo → today when today is in February")
    checkEqual(ymd(feb.eventRange(for: rect(0, 0, 10, 10), now: now14, calendar: tokyo)), "2026-01-26", "February page: first cell is 1/26")
    checkRect(feb.snapRect(for: .allDay(day(2026, 2, 1), calendar: tokyo), calendar: tokyo), CGRect(x: 1200, y: 0, width: 200, height: 175), "February page: 2/1 is row 0 col 6")
}

// MARK: Year page

section("rect → event range: year page")
do {
    let y2026 = yearLayout([], year: 2026)
    let y2028 = yearLayout([], year: 2028)
    func center(_ page: YearPageLayout, _ m: Int, _ d: Int) -> CGPoint {
        let c = page.cellFrame(month: m, day: d)!
        return CGPoint(x: c.midX, y: c.midY)
    }
    func tap(_ page: YearPageLayout, _ m: Int, _ d: Int) -> String {
        let c = center(page, m, d)
        return ymd(page.eventRange(for: rect(c.x, c.y, c.x, c.y), now: demoNow, calendar: tokyo))
    }
    func at(_ page: YearPageLayout, _ r: CGRect) -> String { ymd(page.eventRange(for: r, now: demoNow, calendar: tokyo)) }
    // Every day of a common and a leap year: a drag over the cell and a tap → that day, all-day; the preview is the cell.
    for page in [y2026, y2028] {
        for m in 1...12 {
            for d in 1...DayKey.daysInMonth(year: page.year, month: m) {
                let c = center(page, m, d)
                let cell = page.cellFrame(month: m, day: d)!
                let key = DayKey(year: page.year, month: m, day: d)
                let expected = "\(key) 00:00–\(key.adding(days: 1)) 00:00 allDay"
                for r in [rect(c.x - 40, c.y - 20, c.x + 30, c.y + 25), rect(c.x, c.y, c.x, c.y)] {
                    let ev = page.eventRange(for: r, now: demoNow, calendar: tokyo)
                    checkEqual(fmt(ev), expected, "year \(page.year) \(m)/\(d) \(r)")
                    checkRect(ev.flatMap { page.snapRect(for: $0, calendar: tokyo) }, cell, "year \(page.year) \(m)/\(d) snapRect")
                }
            }
        }
    }
    // Dates that do not exist become the month's last day.
    checkEqual(tap(y2026, 2, 29), "2026-02-28", "year: 2/29 of a common year → 2/28")
    checkEqual(tap(y2026, 2, 30), "2026-02-28", "year: 2/30 → 2/28")
    checkEqual(tap(y2026, 2, 31), "2026-02-28", "year: 2/31 → 2/28")
    checkEqual(tap(y2028, 2, 29), "2028-02-29", "year: 2/29 of a leap year exists")
    checkEqual(tap(y2028, 2, 30), "2028-02-29", "year: 2/30 → 2/29 in 2028")
    checkEqual(tap(y2028, 2, 31), "2028-02-29", "year: 2/31 → 2/29 in 2028")
    checkEqual(tap(y2026, 4, 31), "2026-04-30", "year: 4/31 → 4/30")
    checkEqual(tap(y2026, 6, 31), "2026-06-30", "year: 6/31 → 6/30")
    checkEqual(tap(y2026, 9, 31), "2026-09-30", "year: 9/31 → 9/30")
    checkEqual(tap(y2026, 11, 31), "2026-11-30", "year: 11/31 → 11/30")
    let c231 = center(y2026, 2, 31)
    checkRect(y2026.previewRect(for: rect(c231.x, c231.y, c231.x, c231.y), now: demoNow, calendar: tokyo), CGRect(x: 168, y: 27 * 60, width: 112, height: 60), "year preview: 2/31 → 2/28's cell")
    let c231leap = center(y2028, 2, 31)
    checkRect(y2028.previewRect(for: rect(c231leap.x, c231leap.y, c231leap.x, c231leap.y), now: demoNow, calendar: tokyo), CGRect(x: 168, y: 28 * 60, width: 112, height: 60), "year preview: 2/31 → 2/29's cell in 2028")
    checkRect(y2026.snapRect(for: .allDay(day(2026, 2, 28), calendar: tokyo), calendar: tokyo), y2026.cellFrame(month: 2, day: 28)!, "year snapRect(2/28) = cellFrame(2, 28)")
    checkRect(y2026.snapRect(for: .timed(day(2026, 7, 7), startMinute: 540, endMinute: 600, calendar: tokyo), calendar: tokyo), y2026.cellFrame(month: 7, day: 7)!, "year snapRect: a timed range → its day's cell")
    checkEqual(y2026.snapRect(for: .allDay(day(2027, 1, 1), calendar: tokyo), calendar: tokyo), nil, "year snapRect: another year → nil")
    checkEqual(y2026.snapRect(for: .allDay(day(2025, 12, 31), calendar: tokyo), calendar: tokyo), nil, "year snapRect: the year before → nil")
    // The gutter → January; beyond the right edge → December; above / below the page → day 1 / 31 (clamped to the month).
    checkEqual(at(y2026, rect(0, 130, 40, 150)), "2026-01-03", "year: the day-number gutter → January")
    checkEqual(at(y2026, rect(-100, 130, -50, 150)), "2026-01-03", "year: left of the paper → January")
    checkEqual(at(y2026, rect(1450, 130, 1500, 150)), "2026-12-03", "year: right of the paper → December")
    checkEqual(at(y2026, rect(300, -100, 320, -50)), "2026-03-01", "year: above the paper → day 1")
    checkEqual(at(y2026, rect(300, 1900, 320, 2000)), "2026-03-31", "year: below the paper → day 31")
    checkEqual(at(y2026, rect(400, 1900, 420, 2000)), "2026-04-30", "year: below the paper in April → 4/30")
    checkEqual(at(y2026, rect(200, 5000, 200, 5000)), "2026-02-28", "year: far below in February → 2/28")
    checkEqual(at(y2026, rect(1400, 1860, 1400, 1860)), "2026-12-31", "year: the bottom-right corner → 12/31")
    checkEqual(at(y2026, rect(56 + 112 * 4 - 30, 300, 56 + 112 * 4 + 50, 380)), "2026-05-06", "year: a rect over two cells → the one under its centre")
    checkEqual(y2026.eventRange(for: CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1), now: demoNow, calendar: tokyo), nil, "year: a NaN rect → nil")
    // Rows that grew (events / ink) move the cells: the rect follows the layout.
    let inked = yearLayout([], year: 2026, ink: [.yearDay(month: 3, day: 5): 200])
    let cell = inked.cellFrame(month: 7, day: 20)!
    check(cell.minY > 19 * 60, "ink on 3/5 moves row 20 down")
    checkEqual(ymd(inked.eventRange(for: cell.insetBy(dx: 10, dy: 10), now: demoNow, calendar: tokyo)), "2026-07-20", "year: a grown row moves the cells")
    checkRect(inked.previewRect(for: cell.insetBy(dx: 10, dy: 10), now: demoNow, calendar: tokyo), cell, "year: … and the preview follows")
}

// MARK: Randomized invariant: eventRange(snapRect(eventRange(r))) == eventRange(r)

section("event range ↔ snap rect (randomized)")
do {
    var rng = Rng(seed: 20_261_004)
    let now = date(2026, 10, 14, 9) // the October page's memo area means 10/14; the other months' the 1st
    let feb = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 2), events: [], inkBottoms: [:], now: now, calendar: tokyo))
    let pages: [(String, any PageLayout)] = [
        ("day", dayLayout([], focus: day(2026, 10, 4))),
        ("week", weekLayout([])),
        ("month-2026-10", layout([])),
        ("month-2026-02", feb),
        ("year-2026", yearLayout([], year: 2026)),
        ("year-2028", yearLayout([], year: 2028)),
    ]
    for (name, page) in pages {
        let W = page.size.width
        let H = page.size.height
        for i in 0..<300 {
            // Coordinates up to 100 lu beyond the paper, 30 % tap-sized rects, some tall ones, either drag direction.
            let x0 = CGFloat(rng.double()) * (W + 200) - 100
            let y0 = CGFloat(rng.double()) * (H + 200) - 100
            let tall = rng.double() < 0.3 ? CGFloat(rng.double()) * 20 : CGFloat(rng.double()) * H * 0.4
            let r = rect(x0, y0, x0 + CGFloat(rng.double()) * 300 - 150, y0 + (rng.double() < 0.5 ? tall : -tall))
            let label = "\(name) #\(i) \(r)"
            guard let ev = page.eventRange(for: r, now: now, calendar: tokyo) else {
                check(false, "\(label): eventRange is nil")
                continue
            }
            check(ev.isValid, "\(label): valid range")
            guard let snap = page.snapRect(for: ev, calendar: tokyo) else {
                check(false, "\(label): snapRect is nil for \(fmt(ev))")
                continue
            }
            check(snap.width > 0 && snap.height > 0, "\(label): the snapped rect has an area")
            checkEqual(page.eventRange(for: snap, now: now, calendar: tokyo), ev, "\(label): idempotent (\(fmt(ev)) from \(snap))")
            let startDay = DayKey(ev.start, calendar: tokyo)
            if page.kind == .month || page.kind == .year {
                check(ev.allDay, "\(label): all-day")
                checkEqual(ev.start, startDay.startOfDay(in: tokyo), "\(label): starts at midnight")
                checkEqual(DayKey(ev.end, calendar: tokyo), startDay.adding(days: 1), "\(label): one day long")
            } else {
                check(!ev.allDay, "\(label): timed")
                let startMin = TimedEventEngine.minutesOfDay(ev.start, calendar: tokyo)
                let endMin = DayKey(ev.end, calendar: tokyo) == startDay ? TimedEventEngine.minutesOfDay(ev.end, calendar: tokyo) : 1440
                check(DayKey(ev.end, calendar: tokyo) == startDay || ev.end == startDay.adding(days: 1).startOfDay(in: tokyo), "\(label): ends on the day or at the next midnight")
                check(startMin % 15 == 0 && endMin % 15 == 0, "\(label): on the 15-minute grid (\(startMin)–\(endMin))")
                check(endMin - startMin >= 15, "\(label): at least 15 minutes (\(startMin)–\(endMin))")
                check(startMin >= 0 && endMin <= 1440, "\(label): within the day")
            }
            if let m = page as? MonthPageLayout {
                let cy = min(max(r.standardized.midY, 0), H)
                if cy >= m.memo.minY {
                    let memoDay = m.month == YearMonth(year: 2026, month: 10) ? "2026-10-14" : m.month.firstDay.description
                    checkEqual(startDay.description, memoDay, "\(label): memo day")
                }
                checkEqual(m.cells[.day(startDay)], snap, "\(label): the snapped rect is the day's cell")
            } else if let y = page as? YearPageLayout {
                checkEqual(startDay.year, y.year, "\(label): same year")
                check(startDay.isValid, "\(label): an existing date")
                checkEqual(y.cellFrame(month: startDay.month, day: startDay.day), snap, "\(label): the snapped rect is the date's cell")
            } else if let w = page as? WeekPageLayout {
                let col = w.days.firstIndex(of: startDay)
                check(col != nil, "\(label): the day is in the week")
                let startMin = TimedEventEngine.minutesOfDay(ev.start, calendar: tokyo)
                let endMin = DayKey(ev.end, calendar: tokyo) == startDay ? TimedEventEngine.minutesOfDay(ev.end, calendar: tokyo) : 1440
                checkRect(snap, CGRect(x: w.columnFrame(col ?? 0).minX, y: w.minutesToY(startMin), width: colW, height: w.minutesToY(endMin) - w.minutesToY(startMin)), "\(label): column × snapped minutes")
            } else if let d = page as? DayPageLayout {
                checkEqual(startDay, d.day, "\(label): the page's day")
                let startMin = TimedEventEngine.minutesOfDay(ev.start, calendar: tokyo)
                let endMin = DayKey(ev.end, calendar: tokyo) == startDay ? TimedEventEngine.minutesOfDay(ev.end, calendar: tokyo) : 1440
                checkRect(snap, CGRect(x: 72, y: d.minutesToY(startMin), width: 588, height: d.minutesToY(endMin) - d.minutesToY(startMin)), "\(label): timeline column × snapped minutes")
            }
        }
    }
}

// MARK: - M3b: lasso geometry (M3B_CONTRACT §2 / §6.1; expectations from the web
// tests/ink-geometry.test.mjs and tests/surface.test.mjs)

section("lasso geometry (M3b)")

/// A point list from flat [x0, y0, x1, y1, …] (the web tests' polygon format).
func pts(_ v: [CGFloat]) -> [CGPoint] {
    stride(from: 0, to: v.count - 1, by: 2).map { CGPoint(x: v[$0], y: v[$0 + 1]) }
}

do {
    checkEqual(LassoGeometry.minStep, 2, "minStep")
    checkEqual(LassoGeometry.minExtent, 4, "minExtent")
    checkEqual(LassoGeometry.simplifyEpsilon, 1, "simplifyEpsilon")
    checkEqual(LassoGeometry.maxVertices, 512, "maxVertices")
    checkEqual(LassoGeometry.snapshotPadding, 12, "snapshotPadding")
    checkEqual(LassoGeometry.snapshotMaxZoom, 4, "snapshotMaxZoom")

    let square = pts([0, 0, 10, 0, 10, 10, 0, 10])
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 5, y: 5), square), true, "pointInPolygon: inside the square")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 15, y: 5), square), false, "pointInPolygon: right of the square")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: -1, y: -1), square), false, "pointInPolygon: outside top-left")
    let concave = pts([0, 0, 10, 0, 10, 10, 5, 3, 0, 10]) // a notch from the bottom
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 5, y: 8), concave), false, "pointInPolygon: in the notch")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 5, y: 1), concave), true, "pointInPolygon: inside the concave polygon")
    var star: [CGPoint] = [] // a self-intersecting five-pointed star
    for i in 0..<5 {
        let a = CGFloat(i) * 4 * .pi / 5 - .pi / 2
        star.append(CGPoint(x: cos(a) * 10, y: sin(a) * 10))
    }
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 0, y: 0), star), false, "pointInPolygon: the star's centre is outside under even-odd")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 0, y: -8), star), true, "pointInPolygon: a tip of the star is inside")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 1, y: 1), pts([0, 0, 5, 5])), false, "pointInPolygon: 2 vertices → false")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: 1, y: 1), []), false, "pointInPolygon: empty → false")
    checkEqual(LassoGeometry.pointInPolygon(CGPoint(x: CGFloat.nan, y: 1), square), false, "pointInPolygon: a NaN point → false")
}

do {
    let lasso = pts([0, 0, 100, 0, 100, 100, 0, 100])
    checkEqual(LassoGeometry.strokeInLasso(points: pts([10, 10, 20, 20, 200, 200, 300, 300]), polygon: lasso), true, "strokeInLasso: 2 of 4 inside")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([10, 10, 200, 20, 200, 200]), polygon: lasso), false, "strokeInLasso: 1 of 3 inside")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([50, 50]), polygon: lasso), true, "strokeInLasso: one point inside")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([150, 50]), polygon: lasso), false, "strokeInLasso: one point outside")
    checkEqual(LassoGeometry.strokeInLasso(points: [], polygon: lasso), false, "strokeInLasso: no points")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([50, 50]), polygon: pts([0, 0, 1, 1])), false, "strokeInLasso: a degenerate lasso")
    checkEqual(LassoGeometry.strokeInLasso(points: [CGPoint(x: 50, y: 50), CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: 500, y: 500)], polygon: lasso), true, "strokeInLasso: non-finite points are not counted")
    checkEqual(LassoGeometry.strokeInLasso(points: [CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: 0, y: CGFloat.infinity)], polygon: lasso), false, "strokeInLasso: only non-finite points → false")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([50, 50]), polygon: lasso, bounds: CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1)), true, "strokeInLasso: a non-finite bounds is ignored")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([50, 50]), polygon: lasso, bounds: CGRect(x: 0, y: 0, width: 100, height: 100)), true, "strokeInLasso: with the polygon's bounds")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([50, 50, 150, 50, 250, 50]), polygon: lasso, bounds: CGRect(x: 0, y: 0, width: 100, height: 100)), false, "strokeInLasso: 1 of 3 with bounds")
    // Randomized: precomputed bounds and the early exits give the same answer as counting every point.
    var rng = Rng(seed: 42)
    for k in 0..<200 {
        var poly: [CGPoint] = []
        let n = 3 + rng.int(12)
        for i in 0..<n {
            let a = 2 * CGFloat.pi * CGFloat(i) / CGFloat(n)
            let radius = 20 + CGFloat(rng.double()) * 80
            poly.append(CGPoint(x: 100 + radius * cos(a), y: 100 + radius * sin(a)))
        }
        var points: [CGPoint] = []
        let m = 1 + rng.int(20)
        for _ in 0..<m {
            let x: CGFloat = rng.double() < 0.05 ? CGFloat.nan : CGFloat(rng.double()) * 220 - 10
            points.append(CGPoint(x: x, y: CGFloat(rng.double()) * 220 - 10))
        }
        var valid = 0
        var inside = 0
        for p in points where p.x.isFinite && p.y.isFinite {
            valid += 1
            if LassoGeometry.pointInPolygon(p, poly) { inside += 1 }
        }
        let want = valid > 0 && inside * 2 >= valid
        checkEqual(LassoGeometry.strokeInLasso(points: points, polygon: poly), want, "random lasso #\(k)")
        checkEqual(LassoGeometry.strokeInLasso(points: points, polygon: poly, bounds: LassoGeometry.bounds(of: poly)), want, "random lasso #\(k) with bounds")
    }
}

do {
    checkEqual(LassoGeometry.closedPolygon(pts([0, 0, 10, 0, 10, 10])), pts([0, 0, 10, 0, 10, 10, 0, 0]), "closedPolygon closes the path")
    checkEqual(LassoGeometry.closedPolygon(pts([0, 0, 10, 0, 10, 10, 0, 0])), pts([0, 0, 10, 0, 10, 10, 0, 0]), "closedPolygon: already closed")
    checkEqual(LassoGeometry.closedPolygon(pts([0, 0, 1, 1])), nil, "closedPolygon: 2 vertices → nil")
    checkEqual(LassoGeometry.closedPolygon(pts([0, 0, 1, 1, 2, 0])), nil, "closedPolygon: smaller than 4 lu in both directions → a tap")
    checkEqual(LassoGeometry.closedPolygon(pts([0, 0, 5, 0, 5, 1])), pts([0, 0, 5, 0, 5, 1, 0, 0]), "closedPolygon: 4 lu in one direction is enough")
    checkEqual(LassoGeometry.closedPolygon([CGPoint(x: CGFloat.nan, y: 0), CGPoint(x: 0, y: 0), CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 10)]), pts([0, 0, 10, 0, 10, 10, 0, 0]), "closedPolygon: non-finite points are dropped")
    checkEqual(LassoGeometry.closedPolygon([]), nil, "closedPolygon: empty → nil")

    // A hand-drawn circle: one vertex every ~2 lu (as the lasso stores them), closed.
    let R: CGFloat = 500
    let n = Int(ceil(2 * CGFloat.pi * R / 2))
    var circle: [CGPoint] = []
    for i in 0..<n {
        let a = 2 * CGFloat.pi * CGFloat(i) / CGFloat(n)
        circle.append(CGPoint(x: 700 + R * cos(a), y: 900 + R * sin(a)))
    }
    let closed = LassoGeometry.closedPolygon(circle)!
    checkEqual(closed.count, n + 1, "closed circle has n + 1 vertices")
    let simple = LassoGeometry.simplified(closed, epsilon: 1)
    check(simple.count < 120, "simplified circle has fewer than 120 vertices (\(simple.count))")
    check(simple.count >= 8, "simplified circle has at least 8 vertices (\(simple.count))")
    checkEqual(simple.first, closed.first, "simplified: the first vertex is kept")
    checkEqual(simple.last, closed.last, "simplified: the last vertex is kept (still closed)")
    func segmentDistance(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let vx = b.x - a.x
        let vy = b.y - a.y
        let len2 = vx * vx + vy * vy
        let t = len2 > 0 ? min(max(((p.x - a.x) * vx + (p.y - a.y) * vy) / len2, 0), 1) : 0
        return hypot(p.x - a.x - t * vx, p.y - a.y - t * vy)
    }
    var worst: CGFloat = 0
    for p in closed {
        var best = CGFloat.infinity
        for j in 1..<simple.count { best = min(best, segmentDistance(p, simple[j - 1], simple[j])) }
        worst = max(worst, best)
    }
    check(worst <= 1 + 1e-9, "simplified: every dropped vertex is within 1 lu of the outline (worst \(worst))")
    let sq = pts([0, 0, 10, 0, 10, 10, 0, 10, 0, 0])
    checkEqual(LassoGeometry.simplified(sq, epsilon: 1), sq, "simplified: a square (5 vertices) is unchanged")
    let sliver = pts([0, 0, 50, 0.2, 100, 0, 50, -0.2, 0, 0, 0.1, 0])
    checkEqual(LassoGeometry.simplified(sliver, epsilon: 1), sliver, "simplified: would collapse below 3 vertices → unchanged")
    checkEqual(LassoGeometry.simplified([], epsilon: 1), [], "simplified: empty")
    checkEqual(LassoGeometry.simplified(closed, epsilon: 0), closed, "simplified: ε 0 → unchanged")
    checkEqual(LassoGeometry.simplified(closed, epsilon: CGFloat.nan), closed, "simplified: ε NaN → unchanged")
    check(LassoGeometry.simplified(closed, epsilon: 4).count < simple.count, "simplified: a larger ε drops more vertices (\(LassoGeometry.simplified(closed, epsilon: 4).count) < \(simple.count))")
    checkEqual(LassoGeometry.lassoPolygon(circle), simple, "lassoPolygon = closedPolygon → simplified(ε 1)")
    checkEqual(LassoGeometry.lassoPolygon(pts([0, 0, 1, 1, 2, 0])), nil, "lassoPolygon: a tap → nil")
    checkEqual(LassoGeometry.lassoPolygon(pts([0, 0, 10, 0, 10, 10])), pts([0, 0, 10, 0, 10, 10, 0, 0]), "lassoPolygon: a triangle")
    // A very wiggly lasso (4000 vertices jittering ±1.5 lu) is simplified more coarsely (ε 2, 4, 8) until it has ≤ 512 vertices.
    var wiggly: [CGPoint] = []
    for i in 0..<4000 {
        let a = 2 * CGFloat.pi * CGFloat(i) / 4000
        let radius: CGFloat = i % 2 == 0 ? 601.5 : 598.5
        wiggly.append(CGPoint(x: 700 + radius * cos(a), y: 900 + radius * sin(a)))
    }
    let wigglyClosed = LassoGeometry.closedPolygon(wiggly)!
    check(LassoGeometry.simplified(wigglyClosed, epsilon: 1).count > 512, "ε 1 keeps the jitter (\(LassoGeometry.simplified(wigglyClosed, epsilon: 1).count) vertices)")
    let coarse = LassoGeometry.lassoPolygon(wiggly)!
    check(coarse.count <= 512, "lassoPolygon: ≤ 512 vertices (\(coarse.count))")
    checkEqual(coarse.first, coarse.last, "lassoPolygon: still closed")
    var expectedCoarse = LassoGeometry.simplified(wigglyClosed, epsilon: 1)
    var eps: CGFloat = 2
    while expectedCoarse.count > LassoGeometry.maxVertices && eps <= 8 {
        expectedCoarse = LassoGeometry.simplified(wigglyClosed, epsilon: eps)
        eps *= 2
    }
    check(eps > 2, "lassoPolygon: a coarser ε was needed (stopped at ε \(eps / 2))")
    checkEqual(coarse, expectedCoarse, "lassoPolygon: the first of ε 2, 4, 8 that fits")
    checkEqual(LassoGeometry.strokeInLasso(points: pts([700, 900, 710, 910]), polygon: coarse), true, "lassoPolygon: the centre is still inside")
}

do {
    checkEqual(LassoGeometry.union([]), nil, "union: nothing → nil")
    checkEqual(LassoGeometry.union([CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1)]), nil, "union: non-finite rects are ignored")
    let a = CGRect(x: 0, y: 0, width: 10, height: 10)
    checkEqual(LassoGeometry.union([a, CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1), CGRect(x: -5, y: 3, width: 9, height: 17)]), CGRect(x: -5, y: 0, width: 15, height: 20), "union")
    checkEqual(LassoGeometry.union([a]), a, "union of one")
    checkEqual(LassoGeometry.union([CGRect(x: 10, y: 10, width: -10, height: -10)]), a, "union: a negative size is standardized")
    checkEqual(LassoGeometry.bounds(of: pts([0, 0, 10, 0, 10, 10, 0, 10])), a, "bounds(of:)")
    checkEqual(LassoGeometry.bounds(of: [CGPoint(x: 3, y: 4)]), CGRect(x: 3, y: 4, width: 0, height: 0), "bounds of one point")
    checkEqual(LassoGeometry.bounds(of: []), nil, "bounds of nothing")
    checkEqual(LassoGeometry.bounds(of: [CGPoint(x: CGFloat.nan, y: 4)]), nil, "bounds of a NaN point")

    let page = CGSize(width: 1400, height: 1920)
    let box = CGRect(x: 100, y: 100, width: 100, height: 50)
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: box, dx: 50, dy: -20, pageSize: page), CGVector(dx: 50, dy: -20), "clampedMoveDelta: a move that stays on the paper")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: box, dx: -500, dy: 5000, pageSize: page), CGVector(dx: -100, dy: 1770), "clampedMoveDelta: clamped to the edges")
    let out = CGRect(x: -3, y: 10, width: 53, height: 10) // already sticking out on the left
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: out, dx: 0, dy: 0, pageSize: page), CGVector(dx: 0, dy: 0), "clampedMoveDelta: never pushes a box in")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: out, dx: -10, dy: 0, pageSize: page), CGVector(dx: 0, dy: 0), "clampedMoveDelta: may not go further out")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: out, dx: 10, dy: 0, pageSize: page), CGVector(dx: 10, dy: 0), "clampedMoveDelta: may come back in")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1), dx: 3, dy: 4, pageSize: page), CGVector(dx: 3, dy: 4), "clampedMoveDelta: a non-finite box is not clamped")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: box, dx: CGFloat.nan, dy: 4, pageSize: page), CGVector(dx: 0, dy: 4), "clampedMoveDelta: a NaN delta counts as 0")
    checkEqual(LassoGeometry.clampedMoveDelta(bbox: box, dx: 5000, dy: 5000, pageSize: CGSize(width: 0, height: 0)), CGVector(dx: 5000, dy: 5000), "clampedMoveDelta: an empty page does not clamp")

    let l = LassoGeometry.snapshotLayout(bbox: CGRect(x: 100, y: 100, width: 376, height: 36))!
    checkRect(l.rect, CGRect(x: 88, y: 88, width: 400, height: 60), "snapshotLayout: padded by 12 lu")
    checkClose(l.zoom, 1.2, "snapshotLayout: zoom 1.2")
    checkEqual(l.size, CGSize(width: 480, height: 72), "snapshotLayout: size 480 × 72")
    let tiny = LassoGeometry.snapshotLayout(bbox: CGRect(x: 0, y: 0, width: 2, height: 2))!
    checkEqual(tiny.zoom, 4, "snapshotLayout: never enlarged more than 4×")
    check(tiny.size.width <= 480 && tiny.size.height <= 240, "snapshotLayout: tiny fits")
    checkEqual(tiny.size, CGSize(width: 104, height: 104), "snapshotLayout: tiny is 26 × 4")
    let tall = LassoGeometry.snapshotLayout(bbox: CGRect(x: 0, y: 0, width: 100, height: 2000))!
    check(tall.size.height <= 240 && tall.size.width >= 1, "snapshotLayout: a tall box fits the height")
    checkEqual(tall.size.height, 240, "snapshotLayout: a tall box uses the full height")
    check(LassoGeometry.snapshotLayout(bbox: CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1)) == nil, "snapshotLayout: a non-finite box → nil")
    let custom = LassoGeometry.snapshotLayout(bbox: CGRect(x: 0, y: 0, width: 100, height: 100), pad: 0, maxSize: CGSize(width: 50, height: 50))!
    checkEqual(custom.zoom, 0.5, "snapshotLayout: custom maxSize")
    checkEqual(custom.size, CGSize(width: 50, height: 50), "snapshotLayout: custom size")
}

// MARK: InkStroke in paper coordinates

section("ink stroke paper geometry (M3b)")
do {
    let s = stroke("s1") // (10, 20), (30.1, 40), (50, 90), nib 3.5
    let origin = CGPoint(x: 200, y: 350)
    let pp = s.paperPoints(cellOrigin: origin)
    checkEqual(pp.count, 3, "paperPoints: one per control point")
    checkEqual(pp[0], CGPoint(x: 210, y: 370), "paperPoints adds the cell origin")
    checkClose(pp[1].x, 230.1, "paperPoints x (2)")
    checkClose(pp[1].y, 390, "paperPoints y (2)")
    checkEqual(pp[2], CGPoint(x: 250, y: 440), "paperPoints (3)")
    checkRect(s.paperBounds(cellOrigin: origin), CGRect(x: 208.25, y: 368.25, width: 43.5, height: 73.5), "paperBounds: the points grown by half the nib (1.75)")
    checkRect(s.paperBounds(cellOrigin: .zero), CGRect(x: 8.25, y: 18.25, width: 43.5, height: 73.5), "paperBounds at the origin")
    let marker = stroke("m", tool: .marker, points: [point(0, 0, size: 18), point(100, 0, size: 18)])
    checkRect(marker.paperBounds(cellOrigin: origin), CGRect(x: 191, y: 341, width: 118, height: 18), "paperBounds: a marker's 18 lu nib")
    let mixed = stroke("x", points: [point(0, 0, size: 2), point(10, 10, size: 6)])
    checkRect(mixed.paperBounds(cellOrigin: .zero), CGRect(x: -3, y: -3, width: 16, height: 16), "paperBounds: the largest nib of the stroke")
    let dot = stroke("d", points: [point(5, 5, size: 2)])
    checkRect(dot.paperBounds(cellOrigin: .zero), CGRect(x: 4, y: 4, width: 2, height: 2), "paperBounds: a dot is the nib's square")
    let empty = stroke("e", points: [])
    checkEqual(empty.paperBounds(cellOrigin: origin), nil, "paperBounds: no points → nil")
    checkEqual(empty.paperPoints(cellOrigin: origin), [], "paperPoints: no points → []")

    let moved = s.translated(by: CGVector(dx: 250, dy: 10), from: origin, to: .day(day(2026, 10, 5)), newCellOrigin: CGPoint(x: 400, y: 350), at: 1_760_200_000_000)
    check(moved.id != s.id, "translated: a new id")
    checkEqual(InkStroke.isValidId(moved.id), true, "translated: a valid id")
    checkEqual(moved.cell, .day(day(2026, 10, 5)), "translated: the new cell")
    checkEqual(moved.t, 1_760_200_000_000, "translated: t = at")
    checkEqual(moved.dev, "ipad-1", "translated: dev is kept")
    checkEqual(moved.tool, s.tool, "translated: tool is kept")
    checkEqual(moved.color, s.color, "translated: color is kept")
    checkEqual(moved.points.map(\.x), [60, 80.1, 100], "translated: x relative to the new cell (250 − 200 = +50)")
    checkEqual(moved.points.map(\.y), [30, 50, 100], "translated: y (+10)")
    checkEqual(moved.points.map(\.dtMs), s.points.map(\.dtMs), "translated: dt is kept")
    checkEqual(moved.points.map(\.sizeW), s.points.map(\.sizeW), "translated: nib is kept")
    checkEqual(moved.points.map(\.force), s.points.map(\.force), "translated: force is kept")
    let before = s.paperPoints(cellOrigin: origin)
    let after = moved.paperPoints(cellOrigin: CGPoint(x: 400, y: 350))
    for (b, a) in zip(before, after) {
        checkClose(a.x - b.x, 250, "translated: paper x moved by dx", tolerance: 0.051)
        checkClose(a.y - b.y, 10, "translated: paper y moved by dy", tolerance: 0.051)
    }
    checkEqual(s.points.map(\.x), [10, 30.1, 50], "translated: the original is untouched")
    let named = s.translated(by: .zero, from: origin, to: s.cell, newCellOrigin: origin, id: "clone-1", at: 5)
    checkEqual(named.id, "clone-1", "translated: an explicit id")
    checkEqual(named.points, s.points, "translated: zero delta, same cell → the same points")
    checkEqual(named.t, 5, "translated: t = at (explicit id)")
    let fine = s.translated(by: CGVector(dx: 0.04, dy: 0.06), from: origin, to: s.cell, newCellOrigin: origin, at: 5)
    checkEqual(fine.points.map(\.x), [10, 30.1, 50], "translated: 0.04 rounds away (0.1 lu grid)")
    checkEqual(fine.points.map(\.y), [20.1, 40.1, 90.1], "translated: 0.06 rounds up")
}

// MARK: - Web import (M4)

section("web import (M4)")

/// M4_CONTRACT §1.4 見本 1 (the same text as the web version's tests/fixtures/tegaki-web-export-sample.json).
let webExportSample = #"""
{ "format": "tegaki-web-export", "v": 1, "exportedAt": "2026-10-14T09:41:00.000+09:00", "app": "web/1.0.6", "includesDemo": false,
  "pages": [
    { "v": 1, "pageId": "m1-2026-10", "updatedAt": 1760000002000, "deleted": {},
      "strokes": {
        "a1": { "id": "a1", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [410, 360, 0.4, 450, 380, 0.6, 490, 370, 0.8], "t": 1760000001000 },
        "b2": { "id": "b2", "tool": "highlighter", "color": "#fde047", "size": 18, "pts": [100, 1100, 0.5, 300, 1100, 0.5], "t": 1760000002000 } } },
    { "v": 1, "pageId": "w-2026-10-05", "updatedAt": 1760000003000, "deleted": {},
      "strokes": { "c3": { "id": "c3", "tool": "pen", "color": "#2563eb", "size": 6, "pts": [700, 720, 0.5, 760, 840, 0.5], "t": 1760000003000 } } },
    { "v": 1, "pageId": "d-2026-10-07", "updatedAt": 1760000004000, "deleted": { "zz": 1760000000500 },
      "strokes": { "d4": { "id": "d4", "tool": "pen", "color": "#1f2937", "size": 2, "pts": [100, 900, 1, 300, 1050, 1], "t": 1760000004000 } } },
    { "v": 1, "pageId": "y-2026", "updatedAt": 1760000005000, "deleted": {},
      "strokes": { "e5": { "id": "e5", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [1000, 540, 0.6, 1050, 560, 0.6], "t": 1760000005000 } } },
    { "v": 1, "pageId": "m-2026-09", "updatedAt": 1760000006000, "deleted": {},
      "strokes": { "f6": { "id": "f6", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [10, 10, 0.5, 20, 20, 0.5], "t": 1760000006000 } } },
    { "v": 1, "pageId": "d-2026-10-08", "updatedAt": 0, "deleted": {}, "strokes": {} }
  ] }
"""#

/// M4_CONTRACT §1.4 見本 2 (tests/fixtures/tegaki-web-export-expected.json).
let webExportExpected = #"""
{ "format": "tegaki-web-export", "v": 1, "exportedAt": "2026-10-14T09:41:00.000+09:00", "app": "web/1.0.6", "includesDemo": false,
  "pages": [
    { "v": 1, "pageId": "d-2026-10-07", "updatedAt": 1760000004000, "deleted": { "zz": 1760000000500 },
      "strokes": { "d4": { "id": "d4", "tool": "pen", "color": "#1f2937", "size": 2, "pts": [100, 900, 1, 300, 1050, 1], "t": 1760000004000 } } },
    { "v": 1, "pageId": "m1-2026-10", "updatedAt": 1760000002000, "deleted": {},
      "strokes": {
        "a1": { "id": "a1", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [410, 360, 0.4, 450, 380, 0.6, 490, 370, 0.8], "t": 1760000001000 },
        "b2": { "id": "b2", "tool": "highlighter", "color": "#fde047", "size": 18, "pts": [100, 1100, 0.5, 300, 1100, 0.5], "t": 1760000002000 } } },
    { "v": 1, "pageId": "w-2026-10-05", "updatedAt": 1760000003000, "deleted": {},
      "strokes": { "c3": { "id": "c3", "tool": "pen", "color": "#2563eb", "size": 6, "pts": [700, 720, 0.5, 760, 840, 0.5], "t": 1760000003000 } } },
    { "v": 1, "pageId": "y-2026", "updatedAt": 1760000005000, "deleted": {},
      "strokes": { "e5": { "id": "e5", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [1000, 540, 0.6, 1050, 560, 0.6], "t": 1760000005000 } } }
  ] }
"""#

func webDoc(_ text: String) throws -> WebImport.Document { try WebImport.parse(Data(text.utf8)) }

func webStroke(_ id: String, tool: WebImport.Stroke.Tool = .pen, color: String = "#1f2937", size: Double = 3.5, t: Int = 1_760_000_001_000, points: [(Double, Double, Double)]) -> WebImport.Stroke {
    WebImport.Stroke(id: id, tool: tool, color: color, size: size, points: points.map { WebImport.Point(x: $0.0, y: $0.1, p: $0.2) }, t: t)
}

func webParseError(_ text: String) -> WebImport.ParseError? {
    do {
        _ = try webDoc(text)
        return nil
    } catch let e as WebImport.ParseError {
        return e
    } catch {
        return nil
    }
}

/// A one-page export around `strokes` (a JSON object text).
func webExportText(pageId: String = "d-2026-10-07", strokes: String, deleted: String = "{}", updatedAt: Int = 1_760_000_004_000) -> String {
    #"{ "format": "tegaki-web-export", "v": 1, "pages": [ { "v": 1, "pageId": "\#(pageId)", "updatedAt": \#(updatedAt), "deleted": \#(deleted), "strokes": \#(strokes) } ] }"#
}

do {
    // 見本 1: six pages as written, strokes sorted by id.
    let doc = try webDoc(webExportSample)
    checkEqual(doc.pages.count, 6, "sample 1 has 6 pages")
    checkEqual(doc.pages.map(\.pageId), ["m1-2026-10", "w-2026-10-05", "d-2026-10-07", "y-2026", "m-2026-09", "d-2026-10-08"], "sample 1 pages in document order")
    checkEqual(doc.exportedAt, "2026-10-14T09:41:00.000+09:00", "exportedAt is kept as text")
    checkEqual(doc.app, "web/1.0.6", "app is kept")
    checkEqual(doc.includesDemo, false, "includesDemo")
    checkEqual(doc.pages.map(\.strokes.count), [2, 1, 1, 1, 1, 0], "stroke count per page")
    let month = doc.pages[0]
    checkEqual(month.strokes.map(\.id), ["a1", "b2"], "strokes sorted by id")
    checkEqual(month.updatedAt, 1_760_000_002_000, "page updatedAt")
    checkEqual(month.deleted, [:], "no tombstones on the month page")
    let a1 = month.strokes[0]
    checkEqual(a1.tool, .pen, "a1 tool")
    checkEqual(a1.color, "#1f2937", "a1 color")
    checkEqual(a1.size, 3.5, "a1 size")
    checkEqual(a1.t, 1_760_000_001_000, "a1 t")
    checkEqual(a1.points, [WebImport.Point(x: 410, y: 360, p: 0.4), WebImport.Point(x: 450, y: 380, p: 0.6), WebImport.Point(x: 490, y: 370, p: 0.8)], "a1 points")
    let b2 = month.strokes[1]
    checkEqual(b2.tool, .highlighter, "b2 tool")
    checkEqual(b2.color, "#fde047", "b2 color")
    checkEqual(b2.size, 18, "b2 size")
    checkEqual(b2.points.count, 2, "b2 points")
    checkEqual(doc.pages[2].deleted, ["zz": 1_760_000_000_500], "tombstone zz is read")
    checkEqual(doc.pages[2].strokes[0].size, 2, "d4 size")
    checkEqual(doc.pages[2].strokes[0].points.map(\.p), [1, 1], "d4 pressure 1")
    checkEqual(doc.pages[5].strokes, [], "the empty page has no strokes")
    checkEqual(doc.pages[5].updatedAt, 0, "the empty page's updatedAt")

    // 見本 2: four pages.
    let expected = try webDoc(webExportExpected)
    checkEqual(expected.pages.count, 4, "sample 2 has 4 pages")
    checkEqual(expected.pages.map(\.pageId), ["d-2026-10-07", "m1-2026-10", "w-2026-10-05", "y-2026"], "sample 2 pages sorted by id")
    checkEqual(expected.pages[1], month, "the month page reads the same from both samples")
    checkEqual(expected.pages[0], doc.pages[2], "the day page reads the same from both samples")

    // Reasons to throw: only format and v.
    checkEqual(webParseError(#"{ "format": "something-else", "v": 1, "pages": [] }"#), .notAnExport, "wrong format → notAnExport")
    checkEqual(webParseError(#"{ "v": 1, "pages": [] }"#), .notAnExport, "missing format → notAnExport")
    checkEqual(webParseError(#"[1, 2, 3]"#), .notAnExport, "an array → notAnExport")
    checkEqual(webParseError(#""tegaki-web-export""#), .notAnExport, "a bare string → notAnExport")
    checkEqual(webParseError(#"{ "format": "tegaki-web-export", "v": 2, "pages": [] }"#), .unsupportedVersion(2), "v 2 → unsupportedVersion(2)")
    checkEqual(webParseError(#"{ "format": "tegaki-web-export", "v": 7 }"#), .unsupportedVersion(7), "v 7 → unsupportedVersion(7)")
    checkEqual(webParseError(#"{ "format": "tegaki-web-export", "v": 1, "pages": ["#), .invalidJSON, "truncated JSON → invalidJSON")
    checkEqual(webParseError("not json at all"), .invalidJSON, "text → invalidJSON")
    checkEqual(webParseError(""), .invalidJSON, "empty data → invalidJSON")
    checkEqual(webParseError(#"{ "format": "tegaki-web-export" }"#), nil, "missing v counts as 1 and missing pages as none")
    checkEqual(try webDoc(#"{ "format": "tegaki-web-export" }"#).pages.count, 0, "no pages")
    checkEqual(try webDoc(#"{ "format": "tegaki-web-export", "v": 1, "pages": "x", "includesDemo": true, "app": 5 }"#).includesDemo, true, "includesDemo true")
    checkEqual(try webDoc(#"{ "format": "tegaki-web-export", "v": 1, "pages": "x", "app": 5 }"#).app, nil, "a non-string app is nil")
    checkEqual(try webDoc(#"{ "format": "tegaki-web-export", "v": 1, "pages": [1, "x", null] }"#).pages.count, 0, "pages that are not objects are dropped")
} catch {
    check(false, "web import parse threw: \(error)")
}

do {
    // Broken strokes are dropped, the rest normalised (web deserializePage).
    let good = ##""ok": { "id": "ok", "tool": "pen", "color": "#1f2937", "size": 3.5, "pts": [1, 2, 0.5, 3, 4, 0.5], "t": 5 }"##
    func strokes(_ extra: String, deleted: String = "{}") throws -> [WebImport.Stroke] {
        try webDoc(webExportText(strokes: "{ \(good), \(extra) }", deleted: deleted)).pages[0].strokes
    }
    checkEqual(try strokes(#""bad": { "id": "bad", "tool": "brush", "pts": [1, 2, 0.5] }"#).map(\.id), ["ok"], "unknown tool is dropped")
    checkEqual(try strokes(#""bad": { "id": "bad", "pts": [1, 2, 0.5] }"#).map(\.id), ["ok"], "missing tool is dropped")
    checkEqual(try strokes(#""bad": { "id": "bad", "tool": "pen", "pts": [1, 2] }"#).map(\.id), ["ok"], "two numbers are not a point")
    checkEqual(try strokes(#""bad": { "id": "bad", "tool": "pen", "pts": [] }"#).map(\.id), ["ok"], "no points → dropped")
    checkEqual(try strokes(#""bad": { "id": "bad", "tool": "pen" }"#).map(\.id), ["ok"], "missing pts → dropped")
    checkEqual(try strokes(#""": { "id": "", "tool": "pen", "pts": [1, 2, 0.5] }"#).map(\.id), ["ok"], "empty id (and empty key) → dropped")
    let long = String(repeating: "x", count: 129)
    checkEqual(try strokes(#""\#(long)": { "id": "\#(long)", "tool": "pen", "pts": [1, 2, 0.5] }"#).map(\.id), ["ok"], "129-character id → dropped")
    let max = String(repeating: "x", count: 128)
    checkEqual(try strokes(#""\#(max)": { "id": "\#(max)", "tool": "pen", "pts": [1, 2, 0.5] }"#).map(\.id), ["ok", max], "128-character id is fine")
    checkEqual(try strokes(#""key": { "tool": "pen", "pts": [1, 2, 0.5] }"#).map(\.id), ["key", "ok"], "a missing id falls back to the key")
    checkEqual(try strokes(#""key": { "id": 7, "tool": "pen", "pts": [1, 2, 0.5] }"#).map(\.id), ["key", "ok"], "a non-string id falls back to the key")
    checkEqual(try strokes(#""bad": 5"#).map(\.id), ["ok"], "a stroke that is not an object is dropped")
    checkEqual(try strokes(#""gone": { "id": "gone", "tool": "pen", "pts": [1, 2, 0.5] }"#, deleted: #"{ "gone": 10 }"#).map(\.id), ["ok"], "a tombstoned stroke is dropped")
    checkEqual(try webDoc(webExportText(strokes: "{ \(good) }", deleted: #"{ "": 1, "a": "x", "b": -5, "c": 1e20 }"#)).pages[0].deleted, ["a": 0, "b": 0, "c": 0], "tombstones: bad ids dropped, garbage times are 0")
    checkEqual(try webDoc(webExportText(strokes: #"[{ "id": "l1", "tool": "pen", "pts": [1, 2, 0.5] }, { "tool": "pen", "pts": [1, 2, 0.5] }]"#)).pages[0].strokes.map(\.id), ["l1"], "an array of strokes is read (no key to fall back to)")

    // Pressure.
    func points(_ pts: String, tool: String = "pen", size: String = "3.5") throws -> WebImport.Stroke? {
        try webDoc(webExportText(strokes: #"{ "s": { "id": "s", "tool": "\#(tool)", "size": \#(size), "pts": \#(pts) } }"#)).pages[0].strokes.first
    }
    checkEqual(try points("[0, 0, -1, 10, 10, 2]")?.points.map(\.p), [0, 1], "pressure clamped to 0…1")
    checkEqual(try points(#"[0, 0, "x", 10, 10, null]"#)?.points.map(\.p), [0.5, 0.5], "non-numeric pressure → 0.5")
    checkEqual(try points("[0, 0, 0.123, 10, 10, 0.456]")?.points.map(\.p), [0.12, 0.46], "pressure rounded to 0.01")
    checkEqual(try points("[0.04, 0.06, 0.5, 10.15, 10.14, 0.5]")?.points.map { [$0.x, $0.y] }, [[0, 0.1], [10.2, 10.1]], "coordinates rounded to 0.1")
    checkEqual(try points("[1, 1, 0.5, 1, 1, 0.7, 1, 1, 0.9, 2, 2, 0.5]")?.points.count, 2, "consecutive equal points are dropped")
    checkEqual(try points("[1, 1, 0.5, 2, 2, 0.5, 1, 1, 0.5]")?.points.count, 3, "a return to an earlier point is kept")
    checkEqual(try points("[1, 1, 0.5, 100001, 5, 0.5, 2, 2, 0.5]")?.points.count, 2, "|x| > 100000 is dropped")
    checkEqual(try points("[1, 1, 0.5, 5, -100000.05, 0.5, 2, 2, 0.5]")?.points.count, 2, "|y| > 100000 is dropped")
    checkEqual(try points("[1, 1, 0.5, 100000, -100000, 0.5]")?.points.count, 2, "|coordinate| = 100000 is kept")
    checkEqual(try points(#"[1, 1, 0.5, "a", 5, 0.5, 2, 2, 0.5]"#)?.points.count, 2, "a non-numeric coordinate drops the point")
    checkEqual(try points("[1, 1, 0.5, 2, 2, 0.5, 3, 3]")?.points.count, 2, "a trailing partial point is ignored")
    checkEqual(try points("[100001, 1, 0.5]"), nil, "a stroke whose only point is absurd is dropped")

    // Size.
    checkEqual(try points("[0, 0, 0.5]", size: "0.05")?.size, 0.1, "size 0.05 → 0.1")
    checkEqual(try points("[0, 0, 0.5]", size: "500")?.size, 200, "size 500 → 200")
    checkEqual(try points("[0, 0, 0.5]", size: "2.345")?.size, 2.35, "size rounded to 0.01")
    checkEqual(try points("[0, 0, 0.5]", size: "\"x\"")?.size, 3.5, "non-numeric size → pen default")
    checkEqual(try points("[0, 0, 0.5]", size: "0")?.size, 3.5, "size 0 → pen default (not 0.1)")
    checkEqual(try points("[0, 0, 0.5]", size: "-3")?.size, 3.5, "negative size → pen default")
    checkEqual(try points("[0, 0, 0.5]", tool: "highlighter", size: "null")?.size, 18, "highlighter: non-numeric size → 18")
    checkEqual(try points("[0, 0, 0.5]", tool: "highlighter", size: "0")?.size, 18, "highlighter: size 0 → 18")
    checkEqual(try points("[0, 0, 0.5]", tool: "highlighter", size: "12")?.size, 12, "highlighter: a size is kept")
    checkEqual(WebImport.normalizeSize(nil, tool: .pen), 3.5, "normalizeSize nil → 3.5")
    checkEqual(WebImport.normalizeSize(.infinity, tool: .highlighter), 18, "normalizeSize ∞ → 18")
    checkEqual(WebImport.normalizeSize(6, tool: .pen), 6, "normalizeSize 6")

    // Colour and time.
    func stroke(_ body: String) throws -> WebImport.Stroke? {
        try webDoc(webExportText(strokes: #"{ "s": { "id": "s", "pts": [0, 0, 0.5], \#(body) } }"#)).pages[0].strokes.first
    }
    checkEqual(try stroke(##""tool": "pen", "color": "#ABC""##)?.color, "#aabbcc", "colour expanded and lower-cased")
    checkEqual(try stroke(#""tool": "pen", "color": "red""#)?.color, "#1f2937", "bad colour → pen default")
    checkEqual(try stroke(#""tool": "highlighter""#)?.color, "#fde047", "missing colour → highlighter default")
    checkEqual(try stroke(#""tool": "pen", "t": -5"#)?.t, 0, "negative t → 0")
    checkEqual(try stroke(#""tool": "pen", "t": "x""#)?.t, 0, "non-numeric t → 0")
    checkEqual(try stroke(#""tool": "pen", "t": 1760000001000.4"#)?.t, 1_760_000_001_000, "t rounded")
    checkEqual(try stroke(#""tool": "pen""#)?.t, 0, "missing t → 0")
    checkEqual(try webDoc(webExportText(strokes: "{ \(good) }", updatedAt: -1)).pages[0].updatedAt, 0, "negative updatedAt → 0")
    checkEqual(try webDoc(#"{ "format": "tegaki-web-export", "v": 1, "pages": [ { "strokes": {} } ] }"#).pages[0].pageId, "", "a page without pageId reads as \"\"")
} catch {
    check(false, "web import normalisation threw: \(error)")
}

do {
    // PageId.parse: the four forms and their raw strings.
    checkEqual(WebImport.PageId.parse("m1-2026-10"), .month(YearMonth(year: 2026, month: 10)), "m1- month")
    checkEqual(WebImport.PageId.parse("w-2026-10-05"), .week(day(2026, 10, 5)), "w- Monday week")
    checkEqual(WebImport.PageId.parse("d-2026-10-07"), .day(day(2026, 10, 7)), "d- day")
    checkEqual(WebImport.PageId.parse("y-2026"), .year(2026), "y- year")
    checkEqual(WebImport.PageId.parse("m1-2026-10")?.raw, "m1-2026-10", "raw month")
    checkEqual(WebImport.PageId.parse("w-2026-10-05")?.raw, "w-2026-10-05", "raw week")
    checkEqual(WebImport.PageId.parse("d-2026-10-07")?.raw, "d-2026-10-07", "raw day")
    checkEqual(WebImport.PageId.parse("y-2026")?.raw, "y-2026", "raw year")
    checkEqual(WebImport.PageId.parse("m-2026-09"), nil, "m- (Sunday-start month) → nil")
    checkEqual(WebImport.PageId.parse("w-2026-10-04"), nil, "w- of a Sunday → nil")
    checkEqual(WebImport.PageId.parse("w-2026-10-06"), nil, "w- of a Tuesday → nil")
    checkEqual(WebImport.PageId.parse("y-26"), nil, "y-26 → nil")
    checkEqual(WebImport.PageId.parse(""), nil, "empty → nil")
    checkEqual(WebImport.PageId.parse("m1-2026-13"), nil, "month 13 → nil")
    checkEqual(WebImport.PageId.parse("m1-2026-1"), nil, "unpadded month → nil")
    checkEqual(WebImport.PageId.parse("d-2026-02-30"), nil, "impossible date → nil")
    checkEqual(WebImport.PageId.parse("d-2026-10-7"), nil, "unpadded day → nil")
    checkEqual(WebImport.PageId.parse("x-2026"), nil, "unknown prefix → nil")
    checkEqual(WebImport.PageId.parse("y-2026x"), nil, "trailing junk → nil")
    checkEqual(WebImport.PageId.parse("y-２０２６"), nil, "full-width digits → nil")
    checkEqual(WebImport.PageId.parse("w-2025-12-29"), .week(day(2025, 12, 29)), "a Monday across the year end")
    checkEqual(WebImport.PageId.parse("y-0999"), .year(999), "y-0999 → 999")
    checkEqual(WebImport.PageId.year(999).raw, "y-0999", "raw pads the year")

    // cell(for:center:): month.
    let october = WebImport.PageId.month(YearMonth(year: 2026, month: 10))
    var r = WebImport.cell(for: october, center: CGPoint(x: 450, y: 370))
    checkEqual(r.cell, .day(day(2026, 10, 14)), "a1: row 2, column 2 → 10/14")
    checkEqual(r.origin, CGPoint(x: 400, y: 350), "a1 origin")
    r = WebImport.cell(for: october, center: CGPoint(x: 200, y: 1100))
    checkEqual(r.cell, .memo, "b2: y ≥ 1050 → memo")
    checkEqual(r.origin, CGPoint(x: 0, y: 1050), "memo origin")
    r = WebImport.cell(for: october, center: CGPoint(x: -5, y: -5))
    checkEqual(r.cell, .day(day(2026, 9, 28)), "outside top-left → row 0 column 0 = 9/28")
    checkEqual(r.origin, .zero, "9/28 origin")
    r = WebImport.cell(for: october, center: CGPoint(x: 1400, y: 1049.9))
    checkEqual(r.cell, .day(day(2026, 11, 8)), "(1400, 1049.9) → row 5 column 6 = 11/8")
    checkEqual(r.origin, CGPoint(x: 1200, y: 875), "11/8 origin")
    r = WebImport.cell(for: october, center: CGPoint(x: 700, y: 1050))
    checkEqual(r.cell, .memo, "(700, 1050) → memo")
    r = WebImport.cell(for: october, center: CGPoint(x: CGFloat.nan, y: CGFloat.nan))
    checkEqual(r.cell, .day(day(2026, 9, 28)), "NaN centre counts as (0, 0)")
    r = WebImport.cell(for: october, center: CGPoint(x: 350, y: 175))
    checkEqual(r.cell, .day(day(2026, 10, 6)), "(350, 175) is on row 1 (10/6)")
    r = WebImport.cell(for: october, center: CGPoint(x: 199.9999999999, y: 174.9999999999))
    checkEqual(r.cell, .day(day(2026, 10, 6)), "1e-9 below a boundary still counts as the next cell")
    r = WebImport.cell(for: october, center: CGPoint(x: 5000, y: 100))
    checkEqual(r.cell, .day(day(2026, 10, 4)), "far right → column 6 (10/4)")
    r = WebImport.cell(for: WebImport.PageId.month(YearMonth(year: 2026, month: 2)), center: CGPoint(x: 100, y: 100))
    checkEqual(r.cell, .day(day(2026, 1, 26)), "February 2026 starts on Monday 1/26")

    // Week and day: always grid.
    r = WebImport.cell(for: .week(day(2026, 10, 5)), center: CGPoint(x: 730, y: 780))
    checkEqual(r.cell, .grid, "week → grid")
    checkEqual(r.origin, .zero, "week origin (0, 0)")
    r = WebImport.cell(for: .week(day(2026, 10, 5)), center: CGPoint(x: -100, y: 99999))
    checkEqual(r.cell, .grid, "week → grid wherever")
    r = WebImport.cell(for: .day(day(2026, 10, 7)), center: CGPoint(x: 200, y: 975))
    checkEqual(r.cell, .grid, "day → grid")
    checkEqual(r.origin, .zero, "day origin (0, 0)")
    r = WebImport.cell(for: .day(day(2026, 10, 7)), center: CGPoint(x: 900, y: 2300))
    checkEqual(r.cell, .grid, "day memo area → grid too")

    // Year.
    let year = WebImport.PageId.year(2026)
    r = WebImport.cell(for: year, center: CGPoint(x: 1025, y: 550))
    checkEqual(r.cell, .yearDay(month: 9, day: 10), "e5: month 8 → 9月, day 10")
    checkEqual(r.origin, CGPoint(x: 952, y: 540), "e5 origin (56 + 112 × 8, 60 × 9)")
    r = WebImport.cell(for: year, center: CGPoint(x: 10, y: 30))
    checkEqual(r.cell, .yearDay(month: 1, day: 1), "the date gutter → 01-01")
    checkEqual(r.origin, CGPoint(x: 56, y: 0), "01-01 origin")
    r = WebImport.cell(for: year, center: CGPoint(x: 1399, y: 1859))
    checkEqual(r.cell, .yearDay(month: 12, day: 31), "(1399, 1859) → 12-31")
    checkEqual(r.origin, CGPoint(x: 1288, y: 1800), "12-31 origin")
    r = WebImport.cell(for: year, center: CGPoint(x: 1399, y: 5000))
    checkEqual(r.cell, .yearDay(month: 12, day: 31), "below the paper → 12-31")
    r = WebImport.cell(for: year, center: CGPoint(x: 5000, y: -50))
    checkEqual(r.cell, .yearDay(month: 12, day: 1), "right of the paper, above → 12-01")
    r = WebImport.cell(for: year, center: CGPoint(x: 168 + 50, y: 1745))
    checkEqual(r.cell, .yearDay(month: 2, day: 30), "the 2/30 cell exists")
    checkEqual(r.origin, CGPoint(x: 168, y: 1740), "2/30 origin")
    r = WebImport.cell(for: year, center: CGPoint(x: 56, y: 0))
    checkEqual(r.cell, .yearDay(month: 1, day: 1), "(56, 0) → 01-01")
    r = WebImport.cell(for: year, center: CGPoint(x: 168, y: 60))
    checkEqual(r.cell, .yearDay(month: 2, day: 2), "(168, 60) → 02-02 (boundaries belong to the next cell)")

    // Nib size.
    checkClose(WebImport.nibSize(tool: .pen, size: 3.5, pressure: 0.4), 2.66, "nib 3.5 × (0.4 + 0.36)", tolerance: 1e-9)
    checkClose(WebImport.nibSize(tool: .pen, size: 3.5, pressure: 0.6), 3.29, "nib 3.5 × (0.4 + 0.54)", tolerance: 1e-9)
    checkClose(WebImport.nibSize(tool: .pen, size: 3.5, pressure: 0.8), 3.92, "nib 3.5 × (0.4 + 0.72)", tolerance: 1e-9)
    checkClose(WebImport.nibSize(tool: .pen, size: 2, pressure: 1), 2.6, "nib 2 × 1.3", tolerance: 1e-9)
    checkClose(WebImport.nibSize(tool: .pen, size: 6, pressure: 0.5), 5.1, "nib 6 × 0.85", tolerance: 1e-9)
    checkClose(WebImport.nibSize(tool: .pen, size: 3.5, pressure: 0), 1.4, "nib at zero pressure", tolerance: 1e-9)
    checkEqual(WebImport.nibSize(tool: .highlighter, size: 18, pressure: 0.5), 18, "highlighter nib = size")
    checkEqual(WebImport.nibSize(tool: .highlighter, size: 18, pressure: 1), 18, "highlighter ignores pressure")
    checkEqual(WebImport.nibSize(tool: .highlighter, size: 10, pressure: 0), 10, "highlighter nib follows size")
    checkEqual(WebImport.highlighterWidth, 18, "highlighterWidth constant")
    checkEqual(WebImport.format, "tegaki-web-export", "format constant")
    checkEqual(WebImport.supportedVersion, 1, "supportedVersion constant")
    checkEqual(WebImport.deviceId, "web", "deviceId constant")
    checkEqual(WebImport.pointStepMs, 8, "pointStepMs constant")
}

do {
    // convert(stroke:): every attribute of the §1.4 table.
    let doc = try webDoc(webExportSample)
    let october = WebImport.PageId.month(YearMonth(year: 2026, month: 10))
    let a1 = WebImport.convert(stroke: doc.pages[0].strokes[0], page: october)
    checkEqual(a1?.id, "a1", "a1: id kept")
    checkEqual(a1?.cell, .day(day(2026, 10, 14)), "a1: cell 2026-10-14")
    checkEqual(a1?.tool, .pen, "a1: pen")
    checkEqual(a1?.color, "#1f2937", "a1: color")
    checkEqual(a1?.t, 1_760_000_001_000, "a1: t")
    checkEqual(a1?.dev, "web", "a1: dev web")
    checkEqual(a1?.points.count, 3, "a1: 3 points")
    checkEqual(a1?.points.map(\.x), [10, 50, 90], "a1: x relative to the cell")
    checkEqual(a1?.points.map(\.y), [10, 30, 20], "a1: y relative to the cell")
    checkEqual(a1?.points.map(\.dtMs), [0, 8, 16], "a1: dtMs 8 × n")
    checkEqual(a1?.points.map(\.sizeW), [2.66, 3.29, 3.92], "a1: sizeW")
    checkEqual(a1?.points.map(\.sizeH), [2.66, 3.29, 3.92], "a1: sizeH")
    checkEqual(a1?.points.map(\.force), [0.4, 0.6, 0.8], "a1: force = p")
    checkEqual(a1?.points.map(\.opacity), [1, 1, 1], "a1: opacity 1")
    checkEqual(a1?.points.map(\.azimuth), [0, 0, 0], "a1: azimuth 0")
    checkEqual(a1?.points.map(\.altitude), [1.571, 1.571, 1.571], "a1: altitude π/2 → 1.571")
    checkEqual(a1?.inkStart, Date(timeIntervalSince1970: 1_760_000_001), "a1: inkStart from t")
    let b2 = WebImport.convert(stroke: doc.pages[0].strokes[1], page: october)
    checkEqual(b2?.cell, .memo, "b2: memo")
    checkEqual(b2?.tool, .marker, "b2: highlighter → marker")
    checkEqual(b2?.color, "#fde047", "b2: color")
    checkEqual(b2?.points.map(\.x), [100, 300], "b2: x")
    checkEqual(b2?.points.map(\.y), [50, 50], "b2: y − 1050")
    checkEqual(b2?.points.map(\.sizeW), [18, 18], "b2: nib 18")
    checkEqual(b2?.points.map(\.force), [0.5, 0.5], "b2: force")
    checkEqual(b2?.t, 1_760_000_002_000, "b2: t")
    let c3 = WebImport.convert(stroke: doc.pages[1].strokes[0], page: .week(day(2026, 10, 5)))
    checkEqual(c3?.cell, .grid, "c3: grid")
    checkEqual(c3?.color, "#2563eb", "c3: color")
    checkEqual(c3?.points.map(\.x), [700, 760], "c3: x unchanged")
    checkEqual(c3?.points.map(\.y), [720, 840], "c3: y unchanged")
    checkEqual(c3?.points.map(\.sizeW), [5.1, 5.1], "c3: nib 6 × 0.85")
    checkEqual(c3?.dev, "web", "c3: dev")
    let d4 = WebImport.convert(stroke: doc.pages[2].strokes[0], page: .day(day(2026, 10, 7)))
    checkEqual(d4?.cell, .grid, "d4: grid")
    checkEqual(d4?.points.map(\.x), [100, 300], "d4: x")
    checkEqual(d4?.points.map(\.y), [900, 1050], "d4: y")
    checkEqual(d4?.points.map(\.sizeW), [2.6, 2.6], "d4: nib 2 × 1.3")
    checkEqual(d4?.points.map(\.force), [1, 1], "d4: force 1")
    let e5 = WebImport.convert(stroke: doc.pages[3].strokes[0], page: .year(2026))
    checkEqual(e5?.cell, .yearDay(month: 9, day: 10), "e5: 09-10")
    checkEqual(e5?.points.map(\.x), [48, 98], "e5: x − 952")
    checkEqual(e5?.points.map(\.y), [0, 20], "e5: y − 540")
    checkEqual(e5?.points.map(\.sizeW), [3.29, 3.29], "e5: nib")
    checkEqual(e5?.t, 1_760_000_005_000, "e5: t")

    // Edge cases of convert(stroke:).
    checkEqual(WebImport.convert(stroke: webStroke("", points: [(1, 1, 0.5)]), page: october), nil, "an empty id → nil")
    checkEqual(WebImport.convert(stroke: webStroke(String(repeating: "y", count: 129), points: [(1, 1, 0.5)]), page: october), nil, "a 129-character id → nil")
    checkEqual(WebImport.convert(stroke: webStroke("p", points: []), page: october), nil, "no points → nil")
    let odd = WebImport.convert(stroke: webStroke("odd", color: "nope", t: -7, points: [(1, 2, 0.5)]), page: october)
    checkEqual(odd?.color, "#1f2937", "a bad colour → the tool default")
    checkEqual(odd?.t, 0, "a negative t → 0")
    checkEqual(odd?.points.map(\.x), [1], "a single point converts")
    let hl = WebImport.convert(stroke: webStroke("hl", tool: .highlighter, color: "bad", size: 18, points: [(1, 2, 0.5)]), page: october)
    checkEqual(hl?.color, "#fde047", "a bad highlighter colour → marker default")
    checkEqual(hl?.tool, .marker, "highlighter → marker")
    let fine = WebImport.convert(stroke: webStroke("fine", size: 3.5, points: [(410.04, 360.06, 0.123)]), page: october)
    checkEqual(fine?.points.first?.x, 10, "x rounded to 0.1 (InkPoint)")
    checkEqual(fine?.points.first?.y, 10.1, "y rounded to 0.1")
    checkEqual(fine?.points.first?.force, 0.12, "force rounded to 0.01")
    checkClose(fine?.points.first?.sizeW, 1.79, "nib 3.5 × (0.4 + 0.9 × 0.123) = 1.787 → 1.79", tolerance: 1e-9)
    // The centre decides the cell, not the first point: a stroke from 10/13 into 10/15 whose centre is on 10/14.
    let span = WebImport.convert(stroke: webStroke("span", points: [(300, 400, 0.5), (580, 400, 0.5)]), page: october)
    checkEqual(span?.cell, .day(day(2026, 10, 14)), "the bounding-box centre (440, 400) decides the cell")
    checkEqual(span?.points.map(\.x), [-100, 180], "points outside the cell keep their offset")
    let many = WebImport.convert(stroke: webStroke("many", points: (0..<50).map { (Double($0), 5, 0.5) }), page: .week(day(2026, 10, 5)))
    checkEqual(many?.points.map(\.dtMs), (0..<50).map { 8 * $0 }, "dtMs grows 8 ms per point")

    // convert(_:) on 見本 1.
    let conv = WebImport.convert(doc)
    checkEqual(conv.pages.count, 4, "sample 1 converts to 4 pages")
    checkEqual(conv.pageCount, 4, "pageCount")
    checkEqual(conv.strokeCount, 5, "strokeCount 5")
    checkEqual(conv.skipped, [WebImport.Skipped(pageId: "m-2026-09", reason: .legacyPageId), WebImport.Skipped(pageId: "d-2026-10-08", reason: .noStrokes)], "skipped pages and reasons")
    checkEqual(conv.pages.map(\.pageId), ["m1-2026-10", "w-2026-10-05", "d-2026-10-07", "y-2026"], "pages in document order")
    checkEqual(conv.pages.map(\.liveStrokeCount), [2, 1, 1, 1], "live strokes per page")
    checkEqual(conv.pages.map(\.updatedAt), [1_760_000_002_000, 1_760_000_003_000, 1_760_000_004_000, 1_760_000_005_000], "updatedAt from the web")
    checkEqual(conv.pages.map(\.v), [1, 1, 1, 1], "v 1")
    checkEqual(conv.pages[2].deleted, ["zz": 1_760_000_000_500], "the day page keeps the tombstone zz")
    checkEqual(conv.pages[2].strokes["d4"] != nil, true, "d4 is still there next to the tombstone")
    checkEqual(conv.pages[0].liveStrokeIds, ["a1", "b2"], "month page ids")
    checkEqual(conv.pages[0].strokes["a1"], a1, "the month page's a1 is the converted stroke")
    checkEqual(conv.pages[0].strokes["b2"], b2, "the month page's b2")
    checkEqual(conv.pages[1].strokes["c3"], c3, "the week page's c3")
    checkEqual(conv.pages[2].strokes["d4"], d4, "the day page's d4")
    checkEqual(conv.pages[3].strokes["e5"], e5, "the year page's e5")
    check(conv.pages.allSatisfy { $0.strokes.values.allSatisfy { $0.dev == "web" } }, "every stroke has dev web")
    check(conv.pages.allSatisfy { $0.unknown.isEmpty && $0.unknownStrokes.isEmpty }, "nothing unknown")
    checkEqual(conv.pages[0].liveStrokes.map(\.id), ["b2", "a1"], "draw order: marker first")

    // 見本 2 converts to the same pages.
    let conv2 = WebImport.convert(try webDoc(webExportExpected))
    checkEqual(conv2.pages.count, 4, "sample 2 converts to 4 pages")
    checkEqual(conv2.strokeCount, 5, "sample 2 strokeCount 5")
    checkEqual(conv2.skipped, [], "sample 2 skips nothing")
    checkEqual(conv2.pages.map(\.pageId), ["d-2026-10-07", "m1-2026-10", "w-2026-10-05", "y-2026"], "sample 2 pages in its order")
    checkEqual(conv.pages.sorted { $0.pageId < $1.pageId }, conv2.pages, "sorted by pageId the two conversions are equal")
    check(conv.pages.sorted { $0.pageId < $1.pageId } != conv.pages, "(document order differs from sorted order)")

    // Importing twice does not duplicate; a stroke erased on the iPad does not come back.
    for page in conv.pages {
        checkEqual(InkPage.merge(page, page).liveStrokeCount, page.liveStrokeCount, "merge(convert, convert) keeps the count on \(page.pageId)")
        checkEqual(InkPage.merge(page, page), page, "merge(convert, convert) is the same page on \(page.pageId)")
    }
    var local = conv.pages[0]
    local.remove(ids: ["a1"], at: 1_760_000_009_000)
    local.add(stroke("ipad-stroke", t: 1_760_000_010_000))
    let again = InkPage.merge(local, conv.pages[0])
    checkEqual(again.liveStrokeIds, ["b2", "ipad-stroke"], "a1 erased on the iPad stays erased after a re-import")
    checkEqual(again.deleted["a1"], 1_760_000_009_000, "the tombstone survives")
    checkEqual(again.updatedAt, 1_760_000_010_000, "updatedAt is the max")
    checkEqual(InkPage.merge(conv.pages[0], local), again, "merge is commutative here too")
    checkEqual(InkPage.merge(again, conv.pages[0]), again, "a third import changes nothing")
    let wiped = InkPage.merge(InkPage(pageId: "d-2026-10-07", deleted: ["d4": 1]), conv.pages[2])
    checkEqual(wiped.liveStrokeCount, 0, "a tombstone wins over the imported stroke")
    checkEqual(wiped.deleted, ["d4": 1, "zz": 1_760_000_000_500], "tombstones unite")
    checkEqual(conv.pages[2].contentDiffers(from: wiped), true, "contentDiffers after the tombstone")
    checkEqual(conv.pages[2].contentDiffers(from: InkPage.merge(conv.pages[2], conv.pages[2])), false, "contentDiffers: the same content")

    // updatedAt = max(web updatedAt, the strokes' t).
    let early = WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-07", strokes: [webStroke("s", t: 100, points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 5))
    checkEqual(early?.updatedAt, 100, "updatedAt = stroke t when the page's is older")
    let late = WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-07", strokes: [webStroke("s", t: 100, points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 200))
    checkEqual(late?.updatedAt, 200, "updatedAt = the page's when it is later")
    let two = WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-07", strokes: [webStroke("s", t: 100, points: [(1, 1, 0.5)]), webStroke("u", t: 300, points: [(2, 2, 0.5)])], deleted: ["s": 50], updatedAt: 200))
    checkEqual(two?.updatedAt, 300, "updatedAt = the latest stroke")
    checkEqual(two?.deleted, ["s": 50], "web tombstones are carried over as they are")
    checkEqual(two?.strokes.count, 2, "the strokes are not removed by the carried-over tombstone")
    checkEqual(two?.liveStrokeIds, ["u"], "but the tombstoned one is not live")
    checkEqual(two?.jsonValue["strokes"]?.objectValue?.keys.sorted(), ["u"], "and it is not written")
    let zero = WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-07", strokes: [webStroke("s", t: 0, points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 0))
    checkEqual(zero?.updatedAt, 0, "all zero stays 0")
    checkEqual(zero?.strokes["s"]?.t, 0, "t 0 is kept")

    // convert(page:) nil cases.
    checkEqual(WebImport.convert(page: WebImport.Page(pageId: "m-2026-09", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1)), nil, "legacy id → nil")
    checkEqual(WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-08", strokes: [], deleted: ["zz": 1], updatedAt: 1)), nil, "no strokes (only tombstones) → nil")
    checkEqual(WebImport.convert(page: WebImport.Page(pageId: "d-2026-10-08", strokes: [webStroke("", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1)), nil, "only an unconvertible stroke → nil")
    let reasons = WebImport.convert(WebImport.Document(exportedAt: nil, app: nil, includesDemo: false, pages: [
        WebImport.Page(pageId: "m-2026-09", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "w-2026-10-04", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "w-2026-10-06", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "q-2026", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "y-2026", strokes: [], deleted: [:], updatedAt: 1),
        WebImport.Page(pageId: "y-2026", strokes: [webStroke("s", points: [(1, 1, 0.5)])], deleted: [:], updatedAt: 1),
    ]))
    checkEqual(reasons.skipped.map(\.reason), [.legacyPageId, .legacyPageId, .unknownPageId, .unknownPageId, .unknownPageId, .noStrokes], "skip reasons: m-, Sunday w-, Tuesday w-, empty, unknown prefix, empty page")
    checkEqual(reasons.skipped.map(\.pageId), ["m-2026-09", "w-2026-10-04", "w-2026-10-06", "", "q-2026", "y-2026"], "skipped ids")
    checkEqual(reasons.pageCount, 1, "one page survives")
    checkEqual(reasons.strokeCount, 1, "one stroke survives")
    checkEqual(WebImport.convert(WebImport.Document(exportedAt: nil, app: nil, includesDemo: true, pages: [])), WebImport.Conversion(pages: [], skipped: [], strokeCount: 0, pageCount: 0), "an empty document converts to nothing")

    // Round trip through the codec: the imported page is an ordinary page.
    let data = try InkPageCodec.encode(conv.pages[0])
    checkEqual(try InkPageCodec.decode(data), conv.pages[0], "an imported page survives the codec")
    let compressed = try InkPageCodec.compress(data)
    checkEqual(try InkPageCodec.decode(try InkPageCodec.decompress(compressed)), conv.pages[0], "and the compression")
} catch {
    check(false, "web import conversion threw: \(error)")
}

// MARK: - Sync state (M4)

section("sync state (M4)")

do {
    let empty = SyncState.empty
    checkEqual(empty.v, 1, "empty: v 1")
    checkEqual(empty.dirty, [], "empty: no dirty pages")
    checkEqual(empty.zoneToken, nil, "empty: no token")
    checkEqual(empty.zoneReady, false, "empty: zone not ready")
    checkEqual(empty.subscriptionReady, false, "empty: subscription not ready")
    checkEqual(empty.account, nil, "empty: no account")
    checkEqual(empty.pendingAccount, nil, "empty: no pending account")
    checkEqual(empty.pendingCloudErase, false, "empty: no pending erase")
    checkEqual(empty.seen, [:], "empty: nothing seen")
    checkEqual(empty.lastSyncAt, nil, "empty: never synced")
    checkEqual(empty.webImportedAt, nil, "empty: never imported")
    checkEqual(empty.isDirty, false, "empty: not dirty")
    checkEqual(empty.jsonValue.serialized(), #"{"account":null,"dirty":[],"lastSyncAt":null,"pendingAccount":null,"pendingCloudErase":false,"seen":{},"subscriptionReady":false,"v":1,"webImportedAt":null,"zoneReady":false,"zoneToken":null}"#, "empty: JSON with sorted keys")
    checkEqual(SyncState(json: empty.jsonValue), empty, "empty: round trip")
    checkEqual(SyncState(json: .object([:])), empty, "{} reads as empty")
    checkEqual(SyncState(json: .array([])), empty, "an array reads as empty")
    checkEqual(SyncState(json: .null), empty, "null reads as empty")
    checkEqual(SyncState.currentVersion, 1, "currentVersion")
    checkEqual(SyncState.knownKeys.count, 11, "11 known keys")
    checkEqual(SyncState.knownKeys, ["v", "dirty", "zoneToken", "zoneReady", "subscriptionReady", "account", "pendingAccount", "pendingCloudErase", "seen", "lastSyncAt", "webImportedAt"], "the known keys of §1.1")

    // The §1.1 example.
    let example = #"""
    { "v": 1, "dirty": ["m1-2026-10", "w-2026-10-05"],
      "zoneToken": "YnBsaXN0MDDUAQID", "zoneReady": true, "subscriptionReady": true,
      "account": "_0123456789abcdef0123456789abcdef", "pendingAccount": null, "pendingCloudErase": false,
      "seen": { "m1-2026-10": { "tag": "jx3pq", "sys": "YnBsaXN0MDDUAQID" } },
      "lastSyncAt": 1760150500000, "webImportedAt": 1760150000000 }
    """#
    let state = try SyncStateCodec.decode(Data(example.utf8))
    checkEqual(state.v, 1, "example: v")
    checkEqual(state.dirty, ["m1-2026-10", "w-2026-10-05"], "example: dirty in order")
    checkEqual(state.zoneToken, Data(base64Encoded: "YnBsaXN0MDDUAQID"), "example: token decoded from base64")
    checkEqual(state.zoneReady, true, "example: zoneReady")
    checkEqual(state.subscriptionReady, true, "example: subscriptionReady")
    checkEqual(state.account, "_0123456789abcdef0123456789abcdef", "example: account")
    checkEqual(state.pendingAccount, nil, "example: pendingAccount null")
    checkEqual(state.pendingCloudErase, false, "example: pendingCloudErase")
    checkEqual(state.seen, ["m1-2026-10": SeenRecord(changeTag: "jx3pq", systemFields: Data(base64Encoded: "YnBsaXN0MDDUAQID"))], "example: seen")
    checkEqual(state.lastSyncAt, 1_760_150_500_000, "example: lastSyncAt")
    checkEqual(state.webImportedAt, 1_760_150_000_000, "example: webImportedAt")
    checkEqual(state.unknown, [:], "example: nothing unknown")
    checkEqual(state.isDirty, true, "example: dirty")
    checkEqual(SyncState(json: state.jsonValue), state, "example: jsonValue → init(json:) round trip")
    checkEqual(try SyncStateCodec.decode(try SyncStateCodec.encode(state)), state, "example: codec round trip")
    checkEqual(try JSONValue.parse(try SyncStateCodec.encode(state)), state.jsonValue, "example: encode writes jsonValue")
    let text = String(decoding: try SyncStateCodec.encode(state), as: UTF8.self)
    check(text.hasPrefix(#"{"account":"_0123456789abcdef0123456789abcdef","dirty":["m1-2026-10","w-2026-10-05"],"lastSyncAt":1760150500000,"#), "example: keys sorted, numbers plain")
    check(text.contains(#""seen":{"m1-2026-10":{"sys":"YnBsaXN0MDDUAQID","tag":"jx3pq"}}"#), "example: seen written with base64")
    check(text.contains(#""zoneToken":"YnBsaXN0MDDUAQID""#), "example: token written as base64")
    checkEqual(state.jsonValue["pendingAccount"], .null, "nil is written as null")

    // Unknown keys are written back; broken items are dropped.
    let odd = SyncState(json: try JSONValue.parse(Data(#"""
    { "v": 3, "future": { "x": [1, 2] }, "note": "hi", "dirty": ["a", "b", "a", 5, "", "c", "b"],
      "zoneToken": "***not base64***", "zoneReady": "yes", "account": "", "pendingAccount": "_other",
      "seen": { "ok": { "tag": "t1" }, "noTag": { "sys": "AAAA" }, "emptyTag": { "tag": "" }, "notObject": "x", "badSys": { "tag": "t2", "sys": "%%%" }, "": { "tag": "t3" } },
      "lastSyncAt": -5, "webImportedAt": "soon", "pendingCloudErase": true }
    """#.utf8)))
    checkEqual(odd.v, 3, "unknown version is kept")
    checkEqual(odd.unknown, ["future": .object(["x": .array([.number(1), .number(2)])]), "note": .string("hi")], "unknown keys are kept")
    checkEqual(odd.jsonValue["future"], .object(["x": .array([.number(1), .number(2)])]), "unknown keys are written back")
    checkEqual(odd.jsonValue["v"], .number(3), "the version is written back")
    checkEqual(odd.dirty, ["a", "b", "c"], "dirty: duplicates, non-strings and empty ids dropped, order kept")
    checkEqual(odd.zoneToken, nil, "a token that is not base64 → nil")
    checkEqual(odd.zoneReady, false, "a non-bool zoneReady → false")
    checkEqual(odd.account, nil, "an empty account → nil")
    checkEqual(odd.pendingAccount, "_other", "pendingAccount")
    checkEqual(odd.seen.keys.sorted(), ["badSys", "ok"], "seen: items without a tag, with an empty tag, not an object or with an empty page id are dropped")
    checkEqual(odd.seen["ok"], SeenRecord(changeTag: "t1"), "seen: sys is optional")
    checkEqual(odd.seen["badSys"], SeenRecord(changeTag: "t2", systemFields: nil), "seen: sys that is not base64 → nil")
    checkEqual(odd.jsonValue["seen"]?["ok"], .object(["tag": .string("t1"), "sys": .null]), "seen without sys is written with null")
    checkEqual(odd.lastSyncAt, nil, "a negative lastSyncAt → nil")
    checkEqual(odd.webImportedAt, nil, "a non-numeric webImportedAt → nil")
    checkEqual(odd.pendingCloudErase, true, "pendingCloudErase true")
    checkEqual(SyncState(json: odd.jsonValue), odd, "odd: round trip")
    checkEqual(SeenRecord(changeTag: "x").systemFields, nil, "SeenRecord default systemFields nil")

    // markDirty / clearDirty.
    var s = SyncState.empty
    s.markDirty("b")
    s.markDirty("a")
    s.markDirty("b")
    checkEqual(s.dirty, ["b", "a"], "markDirty keeps the order and ignores duplicates")
    s.markDirty("")
    checkEqual(s.dirty, ["b", "a"], "markDirty ignores an empty id")
    checkEqual(s.isDirty, true, "isDirty after markDirty")
    s.clearDirty("b")
    checkEqual(s.dirty, ["a"], "clearDirty removes the id")
    s.clearDirty("zzz")
    checkEqual(s.dirty, ["a"], "clearDirty of an unknown id is a no-op")
    s.clearDirty("a")
    checkEqual(s.isDirty, false, "not dirty once cleared")
    checkEqual(SyncState(dirty: ["x", "x", "y"]).dirty, ["x", "y"], "init dedupes dirty")

    // adoptAccount.
    var adopted = state
    adopted.unknown["keep"] = .bool(true)
    adopted.pendingAccount = "_new"
    adopted.pendingCloudErase = true
    adopted.adoptAccount("_new", allLocalPageIds: ["d-2026-10-07", "m1-2026-10", "d-2026-10-07"])
    checkEqual(adopted.account, "_new", "adoptAccount: account")
    checkEqual(adopted.pendingAccount, nil, "adoptAccount: pendingAccount cleared")
    checkEqual(adopted.zoneToken, nil, "adoptAccount: token dropped")
    checkEqual(adopted.seen, [:], "adoptAccount: seen dropped")
    checkEqual(adopted.zoneReady, false, "adoptAccount: zone to be made again")
    checkEqual(adopted.subscriptionReady, false, "adoptAccount: subscription to be made again")
    checkEqual(adopted.dirty, ["d-2026-10-07", "m1-2026-10"], "adoptAccount: every local page is dirty (deduped)")
    checkEqual(adopted.webImportedAt, 1_760_150_000_000, "adoptAccount: webImportedAt kept")
    checkEqual(adopted.unknown["keep"], .bool(true), "adoptAccount: unknown kept")
    checkEqual(adopted.lastSyncAt, state.lastSyncAt, "adoptAccount: lastSyncAt kept")
    checkEqual(adopted.pendingCloudErase, true, "adoptAccount: pendingCloudErase kept")

    // resetAfterErase.
    var erased = state
    erased.resetAfterErase(cloudPending: true)
    checkEqual(erased.dirty, [], "resetAfterErase: nothing dirty")
    checkEqual(erased.seen, [:], "resetAfterErase: nothing seen")
    checkEqual(erased.zoneToken, nil, "resetAfterErase: token dropped")
    checkEqual(erased.pendingCloudErase, true, "resetAfterErase: cloud erase pending")
    checkEqual(erased.webImportedAt, nil, "resetAfterErase: webImportedAt cleared")
    checkEqual(erased.account, state.account, "resetAfterErase: account kept")
    checkEqual(erased.zoneReady, true, "resetAfterErase: zoneReady kept")
    checkEqual(erased.subscriptionReady, true, "resetAfterErase: subscriptionReady kept")
    checkEqual(erased.lastSyncAt, state.lastSyncAt, "resetAfterErase: lastSyncAt kept")
    var erasedOnline = state
    erasedOnline.resetAfterErase(cloudPending: false)
    checkEqual(erasedOnline.pendingCloudErase, false, "resetAfterErase(false): nothing pending")

    // resetAfterZoneLoss.
    var lost = state
    lost.pendingCloudErase = true
    lost.resetAfterZoneLoss(allLocalPageIds: ["y-2026", "m1-2026-10"])
    checkEqual(lost.zoneToken, nil, "resetAfterZoneLoss: token dropped")
    checkEqual(lost.seen, [:], "resetAfterZoneLoss: seen dropped")
    checkEqual(lost.zoneReady, false, "resetAfterZoneLoss: zone to be made again")
    checkEqual(lost.subscriptionReady, false, "resetAfterZoneLoss: subscription to be made again")
    checkEqual(lost.dirty, ["y-2026", "m1-2026-10"], "resetAfterZoneLoss: every local page is dirty")
    checkEqual(lost.account, state.account, "resetAfterZoneLoss: account kept")
    checkEqual(lost.pendingCloudErase, true, "resetAfterZoneLoss: pendingCloudErase kept")
    checkEqual(lost.webImportedAt, state.webImportedAt, "resetAfterZoneLoss: webImportedAt kept")
    checkEqual(lost.pendingAccount, nil, "resetAfterZoneLoss: pendingAccount unchanged")

    // Codec errors.
    var threw = false
    do { _ = try SyncStateCodec.decode(Data("{ not json".utf8)) } catch { threw = true }
    checkEqual(threw, true, "decode throws for broken JSON")
    threw = false
    do { _ = try SyncStateCodec.decode(Data()) } catch { threw = true }
    checkEqual(threw, true, "decode throws for empty data")
    checkEqual(try SyncStateCodec.decode(Data("[]".utf8)), .empty, "decode of a non-object is empty")
    checkEqual(try SyncStateCodec.decode(Data("{\"v\":1}".utf8)), .empty, "decode of {\"v\":1} is empty")
    let keys = state.jsonValue.objectValue?.keys.sorted()
    checkEqual(keys, ["account", "dirty", "lastSyncAt", "pendingAccount", "pendingCloudErase", "seen", "subscriptionReady", "v", "webImportedAt", "zoneReady", "zoneToken"], "every known key is written")
    let bytes = try SyncStateCodec.encode(state)
    let sorted = try JSONValue.parse(bytes).serializedData()
    checkEqual(bytes, sorted, "encode is already the sorted, compact form")
    var token = state
    token.zoneToken = Data([0, 1, 2, 255])
    checkEqual(token.jsonValue["zoneToken"], .string("AAEC/w=="), "token base64")
    checkEqual(SyncState(json: token.jsonValue).zoneToken, Data([0, 1, 2, 255]), "token base64 round trip")

    // InkPage additions for sync (§3.6): liveStrokeIds / contentDiffers.
    var pa = InkPage(pageId: "m1-2026-10")
    pa.add(stroke("z"))
    pa.add(stroke("b"))
    pa.add(stroke("m"))
    checkEqual(pa.liveStrokeIds, ["b", "m", "z"], "liveStrokeIds is sorted")
    var pb = pa
    pb.updatedAt += 5
    pb.unknown["x"] = .bool(true)
    check(pa != pb, "== sees updatedAt / unknown")
    checkEqual(pa.contentDiffers(from: pb), false, "contentDiffers ignores updatedAt and unknown")
    checkEqual(pa.contentDiffers(from: pa), false, "contentDiffers: same page")
    pb.remove(ids: ["m"], at: 1_760_000_002_000)
    checkEqual(pb.liveStrokeIds, ["b", "z"], "liveStrokeIds after a removal")
    checkEqual(pa.contentDiffers(from: pb), true, "contentDiffers: a removed stroke")
    checkEqual(pb.contentDiffers(from: pa), true, "contentDiffers is symmetric")
    var pc = pa
    pc.deleted["ghost"] = 1
    checkEqual(pa.contentDiffers(from: pc), true, "contentDiffers: a tombstone for an id not on the page")
    var pd = pa
    pd.add(stroke("new"))
    checkEqual(pa.contentDiffers(from: pd), true, "contentDiffers: an added stroke")
    var pe = pa
    pe.strokes["z"] = stroke("z", t: 1)
    checkEqual(pa.contentDiffers(from: pe), false, "contentDiffers does not compare the strokes' contents")
    checkEqual(InkPage(pageId: "x").contentDiffers(from: InkPage(pageId: "y")), false, "contentDiffers does not compare the pageId")
    let unknownStroke = InkPage(json: .object(["pageId": .string("m1-2026-10"), "strokes": .object(["u": .object(["id": .string("u"), "tool": .string("brush"), "pts": .array([])])])]))
    checkEqual(unknownStroke.liveStrokeIds, [], "a stroke of an unknown tool is not a live stroke of this version")
    checkEqual(unknownStroke.contentDiffers(from: InkPage(pageId: "m1-2026-10")), true, "but it is content that differs (it is written back)")
} catch {
    check(false, "sync state threw: \(error)")
}

// MARK: - Sync backoff (M4)

section("sync backoff (M4)")

do {
    checkEqual((0...7).map { SyncBackoff.delay(afterFailures: $0) }, [15, 30, 60, 120, 240, 300, 300, 300], "delay doubles from 15 s and caps at 300 s")
    checkEqual(SyncBackoff.delay(afterFailures: -3), 15, "negative failures count as 0")
    checkEqual(SyncBackoff.delay(afterFailures: 30), 300, "30 failures → 300")
    checkEqual(SyncBackoff.delay(afterFailures: 1_000_000), 300, "huge failures → 300 (no overflow)")
    var b = SyncBackoff()
    checkEqual(b.failures, 0, "starts at 0")
    checkEqual(b.nextDelay, 15, "first retry after 15 s")
    b.recordFailure()
    checkEqual(b.failures, 1, "one failure")
    checkEqual(b.nextDelay, 30, "then 30 s")
    b.recordFailure()
    b.recordFailure()
    checkEqual(b.nextDelay, 120, "three failures → 120 s")
    checkEqual(b.nextDelay(serverHint: 600), 600, "a longer server hint wins")
    checkEqual(b.nextDelay(serverHint: 1), 120, "a shorter server hint loses")
    checkEqual(b.nextDelay(serverHint: nil), 120, "no hint → nextDelay")
    checkEqual(SyncBackoff().nextDelay(serverHint: 600), 600, "serverHint 600 at 0 failures = 600")
    checkEqual(SyncBackoff().nextDelay(serverHint: 1), 15, "serverHint 1 at 0 failures = 15")
    checkEqual(SyncBackoff().nextDelay(serverHint: .nan), 15, "a NaN hint is ignored")
    for _ in 0..<100 { b.recordFailure() }
    checkEqual(b.failures, 30, "failures cap at 30")
    checkEqual(b.nextDelay, 300, "capped delay")
    b.reset()
    checkEqual(b.failures, 0, "reset → 0")
    checkEqual(b.nextDelay, 15, "reset → 15 s")
    checkEqual(SyncBackoff(failures: 2).nextDelay, 60, "init with failures")
    checkEqual(SyncBackoff(failures: 99).failures, 30, "init caps at 30")
    checkEqual(SyncBackoff(failures: -1).failures, 0, "init floors at 0")
    checkEqual(SyncBackoff(failures: 2), SyncBackoff(failures: 2), "Equatable")
    checkEqual(SyncBackoff.debounce, 1.5, "debounce 1.5 s")
    checkEqual(SyncBackoff.minimum, 15, "minimum 15 s")
    checkEqual(SyncBackoff.maximum, 300, "maximum 300 s")
    checkEqual(SyncBackoff.maxConflictRetries, 3, "3 conflict retries")
    checkEqual(SyncBackoff.pageFetchCooldown, 30, "page fetch cooldown 30 s")
    checkEqual(SyncBackoff.notificationBudget, 20, "notification budget 20 s")
}

// MARK: - M4c: zoom policy (M4C_CONTRACT §1.1 / §1.2: the overview, fitAll, is the lower limit)

section("zoom policy (M4c)")
do {
    // Unchanged since M4b: the readable threshold (D3) and the paper widths.
    checkClose(ZoomPolicy.readableZoom(.month), 0.5, "readable zoom: month 100 / 200", tolerance: 1e-4)
    checkClose(ZoomPolicy.readableZoom(.week), 0.47156, "readable zoom: week 90 / 190.857", tolerance: 1e-4)
    checkClose(ZoomPolicy.readableZoom(.day), 0.56122, "readable zoom: day 330 / 588", tolerance: 1e-4)
    checkClose(ZoomPolicy.readableZoom(.year), 1.33929, "readable zoom: year 150 / 112", tolerance: 1e-4)
    checkEqual(ZoomPolicy.keyColumnWidth(.month), 200, "key column: month")
    checkEqual(ZoomPolicy.keyColumnWidth(.week), 1336.0 / 7, "key column: week")
    checkEqual(ZoomPolicy.keyColumnWidth(.day), 588, "key column: day (the timeline)")
    checkEqual(ZoomPolicy.keyColumnWidth(.year), 112, "key column: year")
    checkEqual(ZoomPolicy.readableColumnPoints(.month), 100, "readable points: month")
    checkEqual(ZoomPolicy.readableColumnPoints(.week), 90, "readable points: week")
    checkEqual(ZoomPolicy.readableColumnPoints(.day), 330, "readable points: day")
    checkEqual(ZoomPolicy.readableColumnPoints(.year), 150, "readable points: year (M4B-22)")
    checkEqual(ZoomPolicy.paperWidth(.month), 1400, "paper width: month")
    checkEqual(ZoomPolicy.paperWidth(.week), 1400, "paper width: week")
    checkEqual(ZoomPolicy.paperWidth(.day), 1000, "paper width: day")
    checkEqual(ZoomPolicy.paperWidth(.year), 1400, "paper width: year")
    checkEqual(ZoomPolicy.maxStoredRatio, 64, "the largest stored ratio (M4C-9)")

    let readableWeek: CGFloat = 90 / (1336.0 / 7)
    let readableDay: CGFloat = 330.0 / 588
    let readableYear: CGFloat = 150.0 / 112

    // The overview rectangle (D1): the month's 6 rows, the whole paper elsewhere.
    let emptyMonth = layout([])
    let busyMonth = layout(demo)
    let inkedMonth = layout([], ink: [.day(day(2026, 10, 7)): 500])
    let week = weekLayout(demo)
    let dayPage = dayLayout(demo)
    let emptyYear = yearLayout([])
    let demoYear = yearLayout(demo)
    checkEqual(ZoomPolicy.overviewSize(emptyMonth), CGSize(width: 1400, height: 1050), "overview: an empty October = 1400 × 1050 (6 × 175)")
    checkEqual(ZoomPolicy.overviewSize(emptyMonth).height, emptyMonth.memo.minY, "overview: the month's height is memo.minY")
    checkEqual(ZoomPolicy.overviewSize(busyMonth), CGSize(width: 1400, height: busyMonth.memo.minY), "overview: a busy month = 1400 × memo.minY")
    check(ZoomPolicy.overviewSize(busyMonth).height > 1050, "overview: the demo month's rows grew (\(busyMonth.memo.minY))")
    checkEqual(ZoomPolicy.overviewSize(inkedMonth), CGSize(width: 1400, height: 1050 - 175 + 512), "overview: handwriting grows a row (175 → 512) and the overview")
    check(ZoomPolicy.overviewSize(busyMonth).height < busyMonth.size.height, "overview: the memo area is not in the month's overview (M4C-12)")
    checkEqual(ZoomPolicy.overviewSize(week), CGSize(width: 1400, height: 1920), "overview: week = the whole paper")
    checkEqual(ZoomPolicy.overviewSize(weekLayout([])), CGSize(width: 1400, height: 1920), "overview: an empty week")
    checkEqual(ZoomPolicy.overviewSize(dayPage), CGSize(width: 1000, height: 2400), "overview: day = the 24-hour grid (K-6)")
    checkEqual(ZoomPolicy.overviewSize(emptyYear), CGSize(width: 1400, height: 1860), "overview: an empty year = 31 × 60")
    checkEqual(ZoomPolicy.overviewSize(demoYear), CGSize(width: 1400, height: 1896), "overview: the demo year (the 16th's row is 96) = 1896")
    checkEqual(ZoomPolicy.overviewSize(demoYear), demoYear.size, "overview: the year is layout.size")
    checkEqual(ZoomPolicy.overviewSize(yearLayout([], ink: [CellKey(raw: "03-05"): 1000])), CGSize(width: 1400, height: 1860 - 60 + 400), "overview: a year row capped at 400")

    // fitZoom, maxZoom (unchanged from M4b, M4C-16), visibleWidth and bounds at the M4b widths
    // (portrait widths, the Split View edge cases and the landscape 13 inch).
    func overview(_ kind: PageKind) -> CGSize {
        switch kind {
        case .month: return CGSize(width: 1400, height: 1050)
        case .week: return CGSize(width: 1400, height: 1920)
        case .day: return CGSize(width: 1000, height: 2400)
        case .year: return CGSize(width: 1400, height: 1860)
        }
    }
    let widths: [CGFloat] = [375, 390, 402, 664, 665, 667, 678, 690, 744, 834, 1024, 1133, 1210, 1366]
    for width in widths {
        for kind in PageKind.allCases {
            let paper = ZoomPolicy.paperWidth(kind)
            let fit = width / paper
            let readable = ZoomPolicy.readableZoom(kind)
            checkClose(ZoomPolicy.fitZoom(kind, viewportWidth: width), fit, "fitZoom \(kind) at \(width)", tolerance: 1e-9)
            let maxZ = ZoomPolicy.maxZoom(kind, viewportWidth: width)
            checkClose(maxZ, max(4 * fit, 2 * readable), "maxZoom \(kind) at \(width) = max(4 × fit, 2 × readable)", tolerance: 1e-9)
            check(maxZ >= 4 * fit - 1e-12 && maxZ >= 2 * readable - 1e-12, "maxZoom ≥ 4 × fit and ≥ 2 × readable (\(kind) at \(width))")
            checkClose(ZoomPolicy.visibleWidth(kind, viewportWidth: width, zoom: fit), paper, "visibleWidth at fit = the paper's width (\(kind) at \(width))", tolerance: 1e-9)
            checkClose(ZoomPolicy.visibleWidth(kind, viewportWidth: width, zoom: 2 * fit), paper / 2, "visibleWidth at 2 × fit = half the paper (\(kind) at \(width))", tolerance: 1e-9)
            checkClose(ZoomPolicy.visibleWidth(kind, viewportWidth: width, zoom: maxZ), min(paper, width / maxZ), "visibleWidth at maxZoom (\(kind) at \(width))", tolerance: 1e-9)
            check(ZoomPolicy.visibleWidth(kind, viewportWidth: width, zoom: fit / 2) <= paper, "visibleWidth never exceeds the paper (\(kind) at \(width))")
            // A paper area taller than the overview: the width decides, min = fit (the M4b fit-to-width).
            let tall = ZoomPolicy.bounds(kind, overview: overview(kind), viewport: CGSize(width: width, height: 100_000))
            checkClose(tall.fit, fit, "bounds.fit \(kind) at \(width)", tolerance: 1e-9)
            checkClose(tall.min, fit, "bounds.min = fit when the height does not bind (\(kind) at \(width))", tolerance: 1e-9)
            checkClose(tall.max, maxZ, "bounds.max = maxZoom (\(kind) at \(width))", tolerance: 1e-9)
            // A square paper area: the height binds the tall pages.
            let square = ZoomPolicy.bounds(kind, overview: overview(kind), viewport: CGSize(width: width, height: width))
            checkClose(square.min, min(fit, width / overview(kind).height), "bounds.min = fitAll in a square area (\(kind) at \(width))", tolerance: 1e-9)
            check(square.min <= fit + 1e-12, "fitAll ≤ fit (\(kind) at \(width))")
            check(square.max >= square.min, "bounds.max ≥ bounds.min (\(kind) at \(width))")
            checkClose(square.max, max(maxZ, square.min), "bounds.max in a square area (\(kind) at \(width))", tolerance: 1e-9)
            checkEqual(square.fit, tall.fit, "bounds.fit does not depend on the height (\(kind) at \(width))")
        }
    }

    // fitAll of the devices (M4C_CONTRACT §1.2; the week and day heights include a one-lane band, 25 pt).
    // (width, month height, week / day height, month, week, day, year)
    let devices: [(name: String, width: CGFloat, height: CGFloat, bandHeight: CGFloat, month: CGFloat, week: CGFloat, day: CGFloat, year: CGFloat)] = [
        ("iPhone 17 portrait", 402, 580, 555, 0.2871, 0.2871, 0.2313, 0.2871),
        ("iPhone 390 portrait", 390, 580, 555, 0.2786, 0.2786, 0.2313, 0.2786),
        ("iPad mini portrait", 744, 950, 925, 0.5314, 0.4818, 0.3854, 0.5108),
        ("iPad 11 portrait", 834, 1020, 995, 0.5957, 0.5182, 0.4146, 0.5484),
        ("iPad 13 portrait", 1024, 1180, 1155, 0.7314, 0.6016, 0.4813, 0.6344),
        ("iPad 13 landscape", 1366, 830, 805, 0.7905, 0.4193, 0.3354, 0.4462),
        ("iPad 11 landscape", 1210, 640, 615, 0.6095, 0.3203, 0.2563, 0.3441),
        ("iPad mini landscape", 1133, 550, 525, 0.5238, 0.2734, 0.2188, 0.2957),
        ("iPhone 17 landscape", 874, 230, 205, 0.2190, 0.1068, 0.0854, 0.1237),
    ]
    for d in devices {
        let full = CGSize(width: d.width, height: d.height)
        let band = CGSize(width: d.width, height: d.bandHeight)
        let expected: [(PageKind, CGSize, CGFloat)] = [(.month, full, d.month), (.week, band, d.week), (.day, band, d.day), (.year, full, d.year)]
        for (kind, viewport, fitAll) in expected {
            let got = ZoomPolicy.fitAll(kind, overview: overview(kind), viewport: viewport)
            checkClose(got, fitAll, "fitAll \(kind), \(d.name) (\(Int(viewport.width)) × \(Int(viewport.height)))", tolerance: 1e-3)
            check(got <= ZoomPolicy.fitZoom(kind, viewportWidth: viewport.width) + 1e-12, "fitAll ≤ fit-to-width (\(kind), \(d.name))")
            checkClose(got, min(viewport.width / overview(kind).width, viewport.height / overview(kind).height), "fitAll = min(w / W, h / H) (\(kind), \(d.name))", tolerance: 1e-9)
            let b = ZoomPolicy.bounds(kind, overview: overview(kind), viewport: viewport)
            checkClose(b.min, got, "bounds.min = fitAll (\(kind), \(d.name))", tolerance: 1e-9)
            check(b.max >= b.min && b.max >= 2 * b.min - 1e-9, "bounds: max ≥ 2 × min, a pinch always has room (\(kind), \(d.name))")
        }
    }
    // The month stays fit-to-width on every device (6 rows never hit the height first), so an iPad's month is unchanged.
    checkClose(ZoomPolicy.fitAll(.month, overview: overview(.month), viewport: CGSize(width: 1024, height: 1180)), 1024.0 / 1400, "13 inch month: fitAll = fit-to-width (unchanged from M4b)", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.month, overview: overview(.month), viewport: CGSize(width: 744, height: 950)), 744.0 / 1400, "iPad mini month: fitAll = fit-to-width", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.month, overview: overview(.month), viewport: CGSize(width: 1366, height: 830)), 830.0 / 1050, "13 inch landscape month: the height binds (0.7905)", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.month, overview: CGSize(width: 1400, height: 1275), viewport: CGSize(width: 1366, height: 830)), 830.0 / 1275, "13 inch landscape month: a row grown to 400 lowers the overview (0.651)", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.week, overview: overview(.week), viewport: CGSize(width: 1024, height: 1180)), 1180.0 / 1920, "13 inch week without a band: 0.6146", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.week, overview: overview(.week), viewport: CGSize(width: 1024, height: 1150)), 1150.0 / 1920, "13 inch week, the band grew: 0.599", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.day, overview: overview(.day), viewport: CGSize(width: 402, height: 580)), 580.0 / 2400, "iPhone day without a band: 0.2417", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.month, overview: overview(.month), viewport: CGSize(width: 402, height: 700)), 402.0 / 1400, "iPhone month 402 × 700: 0.2871", tolerance: 1e-9)
    checkClose(ZoomPolicy.fitAll(.month, overview: overview(.month), viewport: CGSize(width: 874, height: 402)), 402.0 / 1050, "iPhone landscape month 874 × 402: 0.3829", tolerance: 1e-9)
    // No height yet (the first frame): the width alone. Unusable widths and overviews: readable.
    for kind in PageKind.allCases {
        let readable = ZoomPolicy.readableZoom(kind)
        let byWidth = 402 / overview(kind).width
        for noHeight in [CGFloat.nan, 0, -1, .infinity, -.infinity] {
            checkClose(ZoomPolicy.fitAll(kind, overview: overview(kind), viewport: CGSize(width: 402, height: noHeight)), byWidth, "fitAll \(kind) with height \(noHeight) → the width alone", tolerance: 1e-9)
        }
        for bad in [CGFloat.nan, 0, -1, .infinity, -.infinity] {
            checkEqual(ZoomPolicy.fitAll(kind, overview: overview(kind), viewport: CGSize(width: bad, height: 580)), readable, "fitAll \(kind) with width \(bad) → readable")
            checkEqual(ZoomPolicy.fitAll(kind, overview: overview(kind), viewport: CGSize(width: bad, height: bad)), readable, "fitAll \(kind) with no viewport → readable")
            checkEqual(ZoomPolicy.fitAll(kind, overview: CGSize(width: bad, height: 1000), viewport: CGSize(width: 402, height: 580)), readable, "fitAll \(kind) with an overview width \(bad) → readable")
            checkEqual(ZoomPolicy.fitAll(kind, overview: CGSize(width: 1400, height: bad), viewport: CGSize(width: 402, height: 580)), readable, "fitAll \(kind) with an overview height \(bad) → readable")
            checkEqual(ZoomPolicy.fitZoom(kind, viewportWidth: bad), readable, "fitZoom \(kind) at \(bad) → readable")
            checkEqual(ZoomPolicy.maxZoom(kind, viewportWidth: bad), 4 * readable, "maxZoom \(kind) at \(bad) → 4 × readable")
            checkEqual(ZoomPolicy.visibleWidth(kind, viewportWidth: bad, zoom: 0.5), 0, "visibleWidth \(kind) at width \(bad) → 0")
            checkEqual(ZoomPolicy.visibleWidth(kind, viewportWidth: 402, zoom: bad), 0, "visibleWidth \(kind) at zoom \(bad) → 0")
            let b = ZoomPolicy.bounds(kind, overview: overview(kind), viewport: CGSize(width: bad, height: bad))
            checkEqual(b, ZoomPolicy.Bounds(fit: readable, min: readable, max: 4 * readable), "bounds \(kind) with no viewport → readable … 4 × readable")
        }
    }

    // maxZoom of the devices (width alone, no band): month / week, day, year (M4C_CONTRACT §1.2).
    let maxTable: [(name: String, width: CGFloat, monthWeek: CGFloat, day: CGFloat, year: CGFloat)] = [
        ("iPhone", 402, 1.1486, 1.608, 2.6786),
        ("iPad mini", 744, 2.1257, 2.976, 2.6786),
        ("iPad 11", 834, 2.3829, 3.336, 2.6786),
        ("iPad 13", 1024, 2.9257, 4.096, 2.9257),
    ]
    for m in maxTable {
        checkClose(ZoomPolicy.maxZoom(.month, viewportWidth: m.width), m.monthWeek, "maxZoom month, \(m.name)", tolerance: 1e-3)
        checkClose(ZoomPolicy.maxZoom(.week, viewportWidth: m.width), m.monthWeek, "maxZoom week, \(m.name)", tolerance: 1e-3)
        checkClose(ZoomPolicy.maxZoom(.day, viewportWidth: m.width), m.day, "maxZoom day, \(m.name)", tolerance: 1e-3)
        checkClose(ZoomPolicy.maxZoom(.year, viewportWidth: m.width), m.year, "maxZoom year, \(m.name)", tolerance: 1e-3)
    }
    checkClose(ZoomPolicy.maxZoom(.year, viewportWidth: 402), 2 * readableYear, "iPhone year maxZoom = 2 × readable", tolerance: 1e-9)
    checkClose(ZoomPolicy.maxZoom(.year, viewportWidth: 1024), 4 * 1024.0 / 1400, "13 inch year maxZoom = 4 × fit", tolerance: 1e-9)
    checkClose(ZoomPolicy.maxZoom(.week, viewportWidth: 402), 4 * 402.0 / 1400, "iPhone week maxZoom = 4 × fit (2 × readable 0.943 is smaller)", tolerance: 1e-9)
    checkClose(ZoomPolicy.maxZoom(.day, viewportWidth: 402), 4 * 0.402, "iPhone day maxZoom = 4 × fit", tolerance: 1e-9)
    checkClose(ZoomPolicy.maxZoom(.week, viewportWidth: 300), 2 * readableWeek, "a 300 pt week: 2 × readable wins", tolerance: 1e-9)
    checkClose(ZoomPolicy.maxZoom(.day, viewportWidth: 250), 2 * readableDay, "a 250 pt day: 2 × readable wins", tolerance: 1e-9)
    // The room a pinch has above the overview (maxZoom / fitAll, §1.2).
    let iphoneMonthBounds = ZoomPolicy.bounds(.month, overview: overview(.month), viewport: CGSize(width: 402, height: 580))
    let iphoneDayBounds = ZoomPolicy.bounds(.day, overview: overview(.day), viewport: CGSize(width: 402, height: 555))
    let iphoneYearBounds = ZoomPolicy.bounds(.year, overview: overview(.year), viewport: CGSize(width: 402, height: 580))
    let ipadWeekBounds = ZoomPolicy.bounds(.week, overview: overview(.week), viewport: CGSize(width: 1024, height: 1155))
    let ipadDayBounds = ZoomPolicy.bounds(.day, overview: overview(.day), viewport: CGSize(width: 1024, height: 1155))
    let ipadYearBounds = ZoomPolicy.bounds(.year, overview: overview(.year), viewport: CGSize(width: 1024, height: 1180))
    checkClose(iphoneMonthBounds.max / iphoneMonthBounds.min, 4.0, "iPhone month: maxZoom / fitAll = 4.0", tolerance: 0.1)
    checkClose(iphoneDayBounds.max / iphoneDayBounds.min, 7.0, "iPhone day: maxZoom / fitAll ≈ 7.0", tolerance: 0.1)
    checkClose(iphoneYearBounds.max / iphoneYearBounds.min, 9.3, "iPhone year: maxZoom / fitAll ≈ 9.3", tolerance: 0.1)
    checkClose(ipadWeekBounds.max / ipadWeekBounds.min, 4.9, "13 inch week: maxZoom / fitAll ≈ 4.9", tolerance: 0.1)
    checkClose(ipadDayBounds.max / ipadDayBounds.min, 8.5, "13 inch day: maxZoom / fitAll ≈ 8.5", tolerance: 0.1)
    checkClose(ipadYearBounds.max / ipadYearBounds.min, 4.6, "13 inch year: maxZoom / fitAll ≈ 4.6", tolerance: 0.1)
    let landscapeDay = ZoomPolicy.bounds(.day, overview: overview(.day), viewport: CGSize(width: 874, height: 205))
    check(landscapeDay.max / landscapeDay.min < ZoomPolicy.maxStoredRatio, "the largest ratio (iPhone landscape day ≈ 41) is below maxStoredRatio 64")
    checkClose(landscapeDay.max / landscapeDay.min, 41, "iPhone landscape day: maxZoom / fitAll ≈ 41", tolerance: 1)

    // Bounds (1.1.1 added `open`; without it a page opens at its lower limit).
    let b = ZoomPolicy.Bounds(fit: 0.3, min: 0.5, max: 1.2)
    checkEqual(b.fit, 0.3, "Bounds.fit")
    checkEqual(b.open, 0.5, "Bounds.open: nil is min")
    checkEqual(b.min, 0.5, "Bounds.min")
    checkEqual(b.max, 1.2, "Bounds.max")
    checkEqual(b.clamped(.nan), 0.5, "clamped: NaN → min")
    checkEqual(b.clamped(0.1), 0.5, "clamped: below → min")
    checkEqual(b.clamped(5), 1.2, "clamped: above → max")
    checkEqual(b.clamped(0.8), 0.8, "clamped: inside → itself")
    checkEqual(b.clamped(0.5), 0.5, "clamped: min → min")
    checkEqual(b.clamped(1.2), 1.2, "clamped: max → max")
    checkEqual(b.clamped(.infinity), 1.2, "clamped: +∞ → max")
    checkEqual(b.clamped(-.infinity), 0.5, "clamped: −∞ → min")
    checkEqual(b, ZoomPolicy.Bounds(fit: 0.3, min: 0.5, max: 1.2), "Bounds is Equatable")
    checkEqual(b == ZoomPolicy.Bounds(fit: 0.3, min: 0.5, max: 1.3), false, "Bounds inequality")
    checkClose(iphoneMonthBounds.clamped(0.2), 402.0 / 1400, "iPhone month: a pinch below fitAll clamps to the overview (0.2871, not M4b's 0.5)", tolerance: 1e-9)
    checkClose(iphoneMonthBounds.clamped(3), iphoneMonthBounds.max, "iPhone month: above maxZoom clamps to max")
    checkClose(iphoneMonthBounds.fit, iphoneMonthBounds.min, "iPhone month: the overview is fit-to-width", tolerance: 1e-9)
    check(iphoneDayBounds.min < iphoneDayBounds.fit, "iPhone day: the overview (0.2313) is below fit-to-width (0.402)")
    checkClose(ipadWeekBounds.min, 1155.0 / 1920, "13 inch week with a band: fitAll 0.6016", tolerance: 1e-9)
    check(ipadWeekBounds.min < ipadWeekBounds.fit, "13 inch week: the overview is below fit-to-width (M4b's minimum)")
    let degenerate = ZoomPolicy.bounds(.year, overview: CGSize(width: 1400, height: 1860), viewport: CGSize(width: 1, height: 1))
    check(degenerate.max >= degenerate.min, "a 1 pt area: max is raised to min if needed")
    checkClose(degenerate.min, 1.0 / 1860, "a 1 pt area: fitAll = 1 / 1860", tolerance: 1e-12)

    // Stored ratio ↔ zoom (D4). These pages hold nothing that grows their overview, so open = min here.
    let db = iphoneDayBounds // min 0.2313, max 1.608
    checkClose(ZoomPolicy.zoom(forRatio: 1, bounds: db), db.min, "ratio 1 → min (the overview)", tolerance: 1e-12)
    checkClose(ZoomPolicy.zoom(forRatio: 2, bounds: db), 2 * db.min, "ratio 2 → 2 × min", tolerance: 1e-12)
    checkClose(ZoomPolicy.zoom(forRatio: 100, bounds: db), db.max, "ratio 100 → clamped to max", tolerance: 1e-12)
    let ipadMonthBounds = ZoomPolicy.bounds(.month, overview: overview(.month), viewport: CGSize(width: 1024, height: 1180)) // min 0.7314 = fit, max 2.9257
    checkClose(ZoomPolicy.zoom(forRatio: 2, bounds: ipadMonthBounds), 1.4628, "13 inch month, ratio 2 → 1.4628", tolerance: 1e-3)
    checkClose(ZoomPolicy.zoom(forRatio: 3, bounds: ipadMonthBounds), 3 * 1024.0 / 1400, "13 inch month, ratio 3 → 2.1943 (inside the range: max is 4 × fit)", tolerance: 1e-9)
    checkClose(ZoomPolicy.zoom(forRatio: 4, bounds: ipadMonthBounds), 2.9257, "13 inch month, ratio 4 → max 2.9257 (the month's max is 4 × fitAll)", tolerance: 1e-3)
    checkClose(ZoomPolicy.zoom(forRatio: 5, bounds: ipadMonthBounds), 2.9257, "13 inch month, ratio 5 → clamped to 2.9257", tolerance: 1e-3)
    for bad in [CGFloat.nan, 0, -1, .infinity, -.infinity] {
        checkClose(ZoomPolicy.zoom(forRatio: bad, bounds: db), db.min, "ratio \(bad) → min", tolerance: 1e-12)
    }
    checkClose(ZoomPolicy.zoom(forRatio: 0.5, bounds: db), db.min, "ratio 0.5 → clamped to min", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: db.min, bounds: db), 1, "zoom min → ratio 1", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: db.max, bounds: db), db.max / db.min, "zoom max → max / min", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: 2 * db.min, bounds: db), 2, "zoom 2 × min → 2", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: db.min * 0.5, bounds: db), 1, "zoom below min → 1", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: db.min * 1.0005, bounds: db), 1, "zoom within 0.1 % of min → 1", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: .nan, bounds: db), 1, "zoom NaN → 1", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: db.min * 100, bounds: db), 1, "zoom 100 × min → 1 (above maxStoredRatio)", tolerance: 1e-12)
    checkEqual(ZoomPolicy.ratio(forZoom: 1, bounds: ZoomPolicy.Bounds(fit: 0, min: 0, max: 1)), 1, "min 0 → 1")
    checkEqual(ZoomPolicy.ratio(forZoom: 1, bounds: ZoomPolicy.Bounds(fit: 0, min: .nan, max: 1)), 1, "min NaN → 1")
    checkEqual(ZoomPolicy.ratio(forZoom: 1, bounds: ZoomPolicy.Bounds(fit: 0, min: -1, max: 1)), 1, "min negative → 1")
    checkClose(ZoomPolicy.ratio(forZoom: ZoomPolicy.zoom(forRatio: 2, bounds: db), bounds: db), 2, "ratio → zoom → ratio round trip (2)", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: ZoomPolicy.zoom(forRatio: 6.5, bounds: db), bounds: db), 6.5, "ratio → zoom → ratio round trip (6.5)", tolerance: 1e-12)
    checkClose(ZoomPolicy.ratio(forZoom: ZoomPolicy.zoom(forRatio: 100, bounds: db), bounds: db), db.max / db.min, "ratio 100 → clamped → max / min", tolerance: 1e-12)
    checkEqual(ZoomPolicy.sanitizedRatio(.nan), 1, "sanitizedRatio NaN → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(0), 1, "sanitizedRatio 0 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(0.5), 1, "sanitizedRatio 0.5 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(-2), 1, "sanitizedRatio −2 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(1.0005), 1, "sanitizedRatio 1.0005 → 1 (1 ± 0.001)")
    checkEqual(ZoomPolicy.sanitizedRatio(0.9995), 1, "sanitizedRatio 0.9995 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(1.001), 1, "sanitizedRatio 1.001 → 1 (the edge of the band)")
    checkEqual(ZoomPolicy.sanitizedRatio(1.002), 1.002, "sanitizedRatio 1.002 → itself")
    checkEqual(ZoomPolicy.sanitizedRatio(1), 1, "sanitizedRatio 1 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(2), 2, "sanitizedRatio 2 → 2")
    checkEqual(ZoomPolicy.sanitizedRatio(41), 41, "sanitizedRatio 41 → 41")
    checkEqual(ZoomPolicy.sanitizedRatio(64), 64, "sanitizedRatio 64 → 64 (the limit itself)")
    checkEqual(ZoomPolicy.sanitizedRatio(64.5), 1, "sanitizedRatio 64.5 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(65), 1, "sanitizedRatio 65 → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(.infinity), 1, "sanitizedRatio ∞ → 1")
    checkEqual(ZoomPolicy.sanitizedRatio(-.infinity), 1, "sanitizedRatio −∞ → 1")

    // Centring margins (the paper is always the whole paper, never the overview).
    let dayFitAll = ZoomPolicy.fitAll(.day, overview: overview(.day), viewport: CGSize(width: 402, height: 580)) // 0.2417
    let dayInset = ZoomPolicy.centeringInsets(paper: CGSize(width: 1000, height: 2400), zoom: dayFitAll, viewport: CGSize(width: 402, height: 580))
    checkClose(dayInset.width, (402 - 1000 * dayFitAll) / 2, "iPhone day: left / right margin 80.2 (≈ 80.1 of §7.1)", tolerance: 1e-9)
    checkClose(dayInset.width, 80.1, "iPhone day: left / right margin ≈ 80.1", tolerance: 0.1)
    checkClose(dayInset.height, 0, "iPhone day: no vertical margin (the paper's height is the area's)", tolerance: 1e-9)
    let ipadMonthInset = ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1750), zoom: 1024.0 / 1400, viewport: CGSize(width: 1024, height: 1180))
    checkClose(ipadMonthInset.width, 0, "13 inch month: no horizontal margin (fit-to-width)", tolerance: 1e-9)
    checkClose(ipadMonthInset.height, 0, "13 inch month: no vertical margin (the paper 1280 pt > 1180: the memo area scrolls)", tolerance: 1e-9)
    checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1750), zoom: 0.7314, viewport: CGSize(width: 1024, height: 1180)).height, 0, "13 inch month at 0.7314: no vertical margin")
    let iphoneMonthInset = ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1750), zoom: 402.0 / 1400, viewport: CGSize(width: 402, height: 580))
    checkClose(iphoneMonthInset.width, 0, "iPhone month: no horizontal margin", tolerance: 1e-9)
    checkEqual(iphoneMonthInset.height, 0, "1.1.1: the paper starts at the top")
    let ipadWeekInset = ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1920), zoom: 1180.0 / 1920, viewport: CGSize(width: 1024, height: 1180))
    checkClose(ipadWeekInset.width, 81.8, "13 inch week: left / right margin 81.8", tolerance: 0.1)
    checkClose(ipadWeekInset.height, 0, "13 inch week: no vertical margin", tolerance: 1e-9)
    checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1920), zoom: 1.2, viewport: CGSize(width: 1024, height: 1180)), .zero, "zoomed in: the paper is larger both ways → no margin")
    checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1000, height: 2400), zoom: 0.25, viewport: CGSize(width: 402, height: 580)), CGSize(width: 76, height: 0), "a 250 pt paper in 402: 76 pt each side, 600 pt tall → no vertical margin")
    for bad in [CGFloat.nan, 0, -1, .infinity, -.infinity] {
        checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1000, height: 2400), zoom: bad, viewport: CGSize(width: 402, height: 580)), .zero, "centeringInsets with zoom \(bad) → 0")
        checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1000, height: 2400), zoom: 0.2, viewport: CGSize(width: bad, height: bad)), .zero, "centeringInsets with viewport \(bad) → 0")
        checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: bad, height: bad), zoom: 0.2, viewport: CGSize(width: 402, height: 580)).width, bad.isFinite && bad <= 0 ? 201 : 0, "centeringInsets with paper \(bad): a non-finite paper → 0, an empty paper → half the viewport")
    }
    checkEqual(ZoomPolicy.centeringInsets(paper: CGSize(width: 1000, height: 2400), zoom: 0.25, viewport: CGSize(width: 402, height: 0)), CGSize(width: 76, height: 0), "no height yet: only the horizontal margin")

    // visibleWidth (lu) at a given zoom (the 3-argument form; the M4b 2-argument form is gone).
    checkClose(ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: 0.5742), 700, "visibleWidth: iPhone month at 2 × fitAll (0.5742) → 700 lu", tolerance: 0.5)
    checkClose(ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: 2 * (402.0 / 1400)), 700, "visibleWidth: iPhone month at exactly 2 × fit → 700", tolerance: 1e-9)
    checkEqual(ZoomPolicy.visibleWidth(.month, viewportWidth: 1024, zoom: 0.7314), 1400, "visibleWidth: 13 inch month at 0.7314 stops at the paper's width")
    checkEqual(ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: 0.2871), 1400, "visibleWidth: the overview shows the whole width")
    checkClose(ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: 1.1486), 350, "visibleWidth: iPhone month at maxZoom → 350 lu", tolerance: 0.1)
    checkClose(ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: 0.5), 804, "visibleWidth: iPhone month at readable → 804 (M4b's value)", tolerance: 1e-9)
    checkClose(ZoomPolicy.visibleWidth(.week, viewportWidth: 402, zoom: readableWeek), 852.5, "visibleWidth: iPhone week at readable → 852.5", tolerance: 0.5)
    checkClose(ZoomPolicy.visibleWidth(.year, viewportWidth: 402, zoom: readableYear), 300.2, "visibleWidth: iPhone year at readable → 300.2", tolerance: 0.5)
    checkClose(ZoomPolicy.visibleWidth(.year, viewportWidth: 1024, zoom: readableYear), 764.6, "visibleWidth: 13 inch year at readable → 764.6", tolerance: 0.5)
    checkClose(ZoomPolicy.visibleWidth(.year, viewportWidth: 744, zoom: readableYear), 555.5, "visibleWidth: iPad mini year at readable → 555.5", tolerance: 0.5)
    checkEqual(ZoomPolicy.visibleWidth(.day, viewportWidth: 1024, zoom: 2), 512, "visibleWidth: day at zoom 2 → 512")
    checkEqual(ZoomPolicy.visibleWidth(.day, viewportWidth: 500, zoom: 0.4), 1000, "visibleWidth: day never exceeds 1000")
    checkClose(ZoomPolicy.visibleWidth(.day, viewportWidth: 1024, zoom: 1.024), 1000, "visibleWidth: day at fit → 1000", tolerance: 1e-9)

    // PaperViewport.
    let v = PaperViewport(offsetX: 100, zoom: 0.5, width: 402)
    checkEqual(v.x(ofPaper: 400), 100, "x(ofPaper:) = lu × zoom − offsetX")
    checkEqual(v.x(ofPaper: 0), -100, "x(ofPaper: 0) = −offsetX")
    checkEqual(v.x(ofPaper: 1400), 600, "x(ofPaper: 1400)")
    checkEqual(v.width(ofPaper: 200), 100, "width(ofPaper:) = lu × zoom")
    checkEqual(v.width(ofPaper: 0), 0, "width(ofPaper: 0)")
    checkEqual(v.offsetX, 100, "offsetX")
    checkEqual(v.zoom, 0.5, "zoom")
    checkEqual(v.width, 402, "width")
    checkEqual(PaperViewport.zero, PaperViewport(offsetX: 0, zoom: 1, width: 0), ".zero")
    checkEqual(PaperViewport.zero.x(ofPaper: 50), 50, ".zero maps lu to pt 1:1")
    checkEqual(PaperViewport.zero.width, 0, ".zero has width 0 (the views substitute `initial`)")
    checkEqual(v == PaperViewport.zero, false, "PaperViewport inequality")
    checkEqual(v, PaperViewport(offsetX: 100, zoom: 0.5, width: 402), "PaperViewport is Equatable")
    let centred = PaperViewport(offsetX: -80, zoom: 0.2417, width: 402)
    checkEqual(centred.x(ofPaper: 0), 80, "a negative offsetX (the centring margin) puts the paper's left edge at 80 pt")
    checkClose(centred.x(ofPaper: 1000), 80 + 241.7, "… and its right edge at 321.7 pt", tolerance: 1e-9)
    // The first frame from the width alone: fitZoom (M4b: minZoom).
    checkEqual(PaperViewport.initial(.month, viewportWidth: 402), PaperViewport(offsetX: 0, zoom: 402.0 / 1400, width: 402), "initial(.month, 402) = (0, fit 0.2871, 402)")
    checkClose(PaperViewport.initial(.year, viewportWidth: 1024).zoom, 1024.0 / 1400, "initial(.year, 1024).zoom = fit (M4b: readable)", tolerance: 1e-9)
    checkEqual(PaperViewport.initial(.year, viewportWidth: 1024).width, 1024, "initial(.year, 1024).width")
    checkEqual(PaperViewport.initial(.year, viewportWidth: 1024).offsetX, 0, "initial offsetX is 0")
    checkEqual(PaperViewport.initial(.week, viewportWidth: 744).zoom, 744.0 / 1400, "initial(.week, 744).zoom = fit")
    checkClose(PaperViewport.initial(.day, viewportWidth: 402).zoom, 0.402, "initial(.day, 402).zoom = fit (the height is unknown)", tolerance: 1e-9)
    checkEqual(PaperViewport.initial(.month, viewportWidth: 0), PaperViewport(offsetX: 0, zoom: 0.5, width: 0), "initial at width 0: readable zoom, width 0")
    checkEqual(PaperViewport.initial(.month, viewportWidth: .nan), PaperViewport(offsetX: 0, zoom: 0.5, width: 0), "initial at NaN: no NaN in the viewport")
    checkEqual(PaperViewport.initial(.month, viewportWidth: -3), PaperViewport(offsetX: 0, zoom: 0.5, width: 0), "initial at a negative width")
    checkEqual(PaperViewport.initial(.month, viewportWidth: 402).x(ofPaper: 1400), 402, "the first frame: the paper's right edge at 402 pt (M4b: 700)")
    // The first frame with the height and the overview.
    let dayFirst = PaperViewport.initial(.day, overview: overview(.day), paperSize: CGSize(width: 1000, height: 2400), viewport: CGSize(width: 402, height: 580), ratio: 1)
    checkClose(dayFirst.zoom, 0.2417, "initial(day, 402 × 580, ratio 1).zoom = fitAll 0.2417", tolerance: 1e-3)
    checkClose(dayFirst.offsetX, -80.1, "initial(day, 402 × 580, ratio 1).offsetX = −80.1 (centred)", tolerance: 0.1)
    checkClose(dayFirst.offsetX, -dayInset.width, "initial.offsetX = −centeringInsets.width", tolerance: 1e-9)
    checkEqual(dayFirst.width, 402, "initial(day, 402 × 580).width")
    checkClose(dayFirst.x(ofPaper: 0), 80.1, "the paper's left edge at 80.1 pt", tolerance: 0.1)
    let monthTwice = PaperViewport.initial(.month, overview: overview(.month), paperSize: CGSize(width: 1400, height: 1750), viewport: CGSize(width: 1024, height: 1180), ratio: 2)
    checkClose(monthTwice.zoom, 1.4628, "initial(month, 1024 × 1180, ratio 2).zoom = 1.4628", tolerance: 1e-3)
    checkEqual(monthTwice.offsetX, 0, "initial(month, ratio 2).offsetX = 0 (the paper is wider than the area)")
    checkEqual(monthTwice.width, 1024, "initial(month, ratio 2).width")
    let weekFirst = PaperViewport.initial(.week, overview: overview(.week), paperSize: CGSize(width: 1400, height: 1920), viewport: CGSize(width: 1024, height: 1180), ratio: 1)
    checkClose(weekFirst.zoom, 1180.0 / 1920, "initial(week, 1024 × 1180, ratio 1).zoom = 0.6146", tolerance: 1e-9)
    checkClose(weekFirst.offsetX, -81.8, "initial(week, 1024 × 1180).offsetX = −81.8", tolerance: 0.1)
    let noHeight = PaperViewport.initial(.month, overview: overview(.month), paperSize: CGSize(width: 1400, height: 1750), viewport: CGSize(width: 402, height: 0), ratio: 1)
    checkEqual(noHeight.zoom, PaperViewport.initial(.month, viewportWidth: 402).zoom, "height 0 → the width alone (the zoom of initial(_:viewportWidth:))")
    checkClose(noHeight.offsetX, 0, "height 0 → no centring (fit-to-width)", tolerance: 1e-9)
    checkEqual(noHeight.width, 402, "height 0 → width 402")
    let noHeightDay = PaperViewport.initial(.day, overview: overview(.day), paperSize: CGSize(width: 1000, height: 2400), viewport: CGSize(width: 402, height: 0), ratio: 1)
    checkClose(noHeightDay.zoom, 0.402, "day, height 0 → fit-to-width (the real value comes next turn)", tolerance: 1e-9)
    checkClose(noHeightDay.offsetX, 0, "day, height 0 → no centring", tolerance: 1e-9)
    checkClose(PaperViewport.initial(.day, overview: overview(.day), paperSize: CGSize(width: 1000, height: 2400), viewport: CGSize(width: 402, height: 580), ratio: .nan).zoom, dayFirst.zoom, "ratio NaN → the overview", tolerance: 1e-12)
    checkClose(PaperViewport.initial(.day, overview: overview(.day), paperSize: CGSize(width: 1000, height: 2400), viewport: CGSize(width: 402, height: 580), ratio: 100).zoom, 1.608, "ratio 100 → maxZoom 1.608", tolerance: 1e-3)
    checkEqual(PaperViewport.initial(.day, overview: overview(.day), paperSize: CGSize(width: 1000, height: 2400), viewport: CGSize(width: 402, height: 580), ratio: 100).offsetX, 0, "ratio 100 → no centring (the paper is wider)")
    let noWidth = PaperViewport.initial(.month, overview: overview(.month), paperSize: CGSize(width: 1400, height: 1750), viewport: CGSize(width: CGFloat.nan, height: 580), ratio: 1)
    checkEqual(noWidth, PaperViewport(offsetX: 0, zoom: 0.5, width: 0), "width NaN → (0, readable, 0): no NaN in the viewport")
    checkEqual(PaperViewport.initial(.month, overview: overview(.month), paperSize: CGSize(width: 1400, height: 1750), viewport: CGSize(width: -3, height: 580), ratio: 1).width, 0, "a negative width → 0")
}

// MARK: - M4c: the double tap's target (M4C_CONTRACT §4.3, D5)

section("double tap target (M4c)")
do {
    // Month: the cell's day (a day outside the month too); the memo area, the outside and NaN → nil.
    let month = layout([]) // October 2026: the grid is 9/28 … 11/8, the memo area starts at 1050
    checkEqual(month.dayAt(point: CGPoint(x: 650, y: 10)), day(2026, 10, 1), "month: 10/1's cell")
    checkEqual(month.dayAt(point: CGPoint(x: 500, y: 225)), day(2026, 10, 7), "month: 10/7 (column 2 of row 1)")
    checkEqual(month.dayAt(point: CGPoint(x: 0, y: 0)), day(2026, 9, 28), "month: the top-left cell is 9/28 (outside the month, still a day)")
    checkEqual(month.dayAt(point: CGPoint(x: 1400, y: 180)), day(2026, 10, 11), "month: x 1400 belongs to the last column (10/11)")
    checkEqual(month.dayAt(point: CGPoint(x: 199.9, y: 174.9)), day(2026, 9, 28), "month: just inside the first cell")
    checkEqual(month.dayAt(point: CGPoint(x: 200, y: 175)), day(2026, 10, 6), "month: a cell boundary belongs to the next cell")
    checkEqual(month.dayAt(point: CGPoint(x: 100, y: 1049.9)), day(2026, 11, 2), "month: the last row (11/2)")
    checkEqual(month.dayAt(point: CGPoint(x: 1400, y: 1049.9)), day(2026, 11, 8), "month: the grid's last cell (11/8)")
    checkEqual(month.dayAt(point: CGPoint(x: 100, y: 1050)), nil, "month: the memo area → nil")
    checkEqual(month.dayAt(point: CGPoint(x: 100, y: 1100)), nil, "month: the memo area → nil (1100)")
    checkEqual(month.dayAt(point: CGPoint(x: 10, y: 7049)), nil, "month: the bottom of the memo area → nil")
    checkEqual(month.dayAt(point: CGPoint(x: -1, y: 10)), nil, "month: left of the paper → nil (a centring margin)")
    checkEqual(month.dayAt(point: CGPoint(x: 1401, y: 10)), nil, "month: right of the paper → nil")
    checkEqual(month.dayAt(point: CGPoint(x: 10, y: -1)), nil, "month: above the paper → nil")
    checkEqual(month.dayAt(point: CGPoint(x: 10, y: 7050)), nil, "month: below the paper → nil")
    checkEqual(month.dayAt(point: CGPoint(x: CGFloat.nan, y: 10)), nil, "month: NaN x → nil")
    checkEqual(month.dayAt(point: CGPoint(x: 10, y: CGFloat.nan)), nil, "month: NaN y → nil")
    checkEqual(month.dayAt(point: CGPoint(x: CGFloat.infinity, y: 10)), nil, "month: ∞ → nil")
    let busy = layout(demo)
    checkEqual(busy.dayAt(point: CGPoint(x: 500, y: busy.memo.minY - 1)), day(2026, 11, 4), "month (demo): the last row ends at memo.minY (11/4)")
    checkEqual(busy.dayAt(point: CGPoint(x: 500, y: busy.memo.minY)), nil, "month (demo): memo.minY is the memo area")
    checkEqual(busy.dayAt(point: CGPoint(x: 500, y: busy.rows[1].frame.minY + 10)), day(2026, 10, 7), "month (demo): 10/7 under a grown row")
    for cell in busy.cells where !cell.key.isMemo {
        let centre = CGPoint(x: cell.value.midX, y: cell.value.midY)
        checkEqual(busy.dayAt(point: centre), cell.key.day, "month (demo): the centre of \(cell.key) → its day")
    }
    checkEqual(busy.dayAt(point: CGPoint(x: busy.memo.midX, y: busy.memo.midY)), nil, "month (demo): the centre of the memo area → nil")
    var rng = Rng(seed: 0x4D34_6300)
    for _ in 0..<40 {
        let p = CGPoint(x: CGFloat(rng.double()) * 1500 - 50, y: CGFloat(rng.double()) * 1900 - 50)
        checkEqual(busy.dayAt(point: p), busy.cell(at: p)?.day, "month: dayAt == cell(at:)?.day at \(p)")
    }

    // Week: the column's day while 0 ≤ y < 1920; the time gutter, the outside and NaN → nil.
    let week = weekLayout(demo) // 10/5 … 10/11
    checkEqual(week.dayAt(point: CGPoint(x: 64 + 2.5 * colW, y: 100)), day(2026, 10, 7), "week: the middle of column 2 → 10/7")
    checkEqual(week.dayAt(point: CGPoint(x: 10, y: 100)), nil, "week: the time gutter → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 63.9, y: 100)), nil, "week: just left of the first column → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 64, y: 0)), day(2026, 10, 5), "week: the first column's left edge at 0:00 → 10/5")
    checkEqual(week.dayAt(point: CGPoint(x: 1400, y: 100)), day(2026, 10, 11), "week: x 1400 → Sunday")
    checkEqual(week.dayAt(point: CGPoint(x: 1401, y: 100)), nil, "week: right of the paper → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 700, y: 1920)), nil, "week: y 1920 (below the paper) → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 700, y: 1919.9)), day(2026, 10, 8), "week: the bottom of column 3 → 10/8")
    checkEqual(week.dayAt(point: CGPoint(x: 700, y: -0.1)), nil, "week: above the paper → nil (the fixed band resolves itself)")
    checkEqual(week.dayAt(point: CGPoint(x: 64 + 2 * colW, y: 500)), day(2026, 10, 7), "week: a column boundary belongs to its own column")
    checkEqual(week.dayAt(point: CGPoint(x: 64 + 2 * colW - 0.01, y: 500)), day(2026, 10, 6), "week: just left of the boundary → 10/6")
    checkEqual(week.dayAt(point: CGPoint(x: 64 + 2.1 * colW, y: 810)), day(2026, 10, 7), "week: on a box (打合せ) the column still decides")
    checkEqual(week.dayAt(point: CGPoint(x: CGFloat.nan, y: 100)), nil, "week: NaN x → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 700, y: CGFloat.nan)), nil, "week: NaN y → nil")
    checkEqual(week.dayAt(point: CGPoint(x: CGFloat.infinity, y: 100)), nil, "week: ∞ x → nil")
    checkEqual(week.dayAt(point: CGPoint(x: 700, y: CGFloat.infinity)), nil, "week: ∞ y → nil")
    for col in 0..<7 {
        checkEqual(week.dayAt(point: CGPoint(x: 64 + (CGFloat(col) + 0.5) * colW, y: 960)), day(2026, 10, 5 + col), "week: column \(col) → 10/\(5 + col)")
        checkEqual(week.dayAt(point: CGPoint(x: week.columnFrame(col).minX, y: 1)), week.days[col], "week: columnFrame(\(col)).minX → days[\(col)]")
    }
    let holidayWeek = weekLayout([], focus: day(2026, 10, 12))
    checkEqual(holidayWeek.dayAt(point: CGPoint(x: 64, y: 5)), day(2026, 10, 12), "week of 10/12: the first column → the holiday")
    checkEqual(holidayWeek.dayAt(point: CGPoint(x: 1399, y: 1919)), day(2026, 10, 18), "week of 10/12: the last column → 10/18")
    checkEqual(weekLayout([]).dayAt(point: CGPoint(x: 64 + 2.5 * colW, y: 100)), day(2026, 10, 7), "an empty week → the same column")

    // Year: the cell's date; impossible dates, the day-number gutter, the outside and NaN → nil.
    let year = yearLayout([]) // 2026, rows of 60
    let cellX10 = 56.0 + 9 * 112
    checkEqual(year.dayAt(point: CGPoint(x: cellX10 + 10, y: 6 * 60 + 10)), day(2026, 10, 7), "year: the cell of 10/7")
    checkEqual(year.dayAt(point: CGPoint(x: 168 + 10, y: 29 * 60 + 10)), nil, "year: 2/30 does not exist → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 168 + 10, y: 28 * 60 + 10)), nil, "year: 2/29 of 2026 (a common year) → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 168 + 10, y: 27 * 60 + 10)), day(2026, 2, 28), "year: 2/28 exists")
    checkEqual(year.dayAt(point: CGPoint(x: 56 + 3 * 112 + 5, y: 30 * 60 + 5)), nil, "year: 4/31 → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 56 + 10 * 112 + 5, y: 30 * 60 + 5)), nil, "year: 11/31 → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 700, y: 1859.9)), nil, "year: the last row of June (6/31) → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 1400, y: 1859.9)), day(2026, 12, 31), "year: the bottom-right cell → 12/31")
    checkEqual(year.dayAt(point: CGPoint(x: 1400, y: 10)), day(2026, 12, 1), "year: x 1400 belongs to December")
    checkEqual(year.dayAt(point: CGPoint(x: 56, y: 0)), day(2026, 1, 1), "year: the gutter's right edge at the top → 1/1")
    checkEqual(year.dayAt(point: CGPoint(x: 10, y: 400)), nil, "year: the day-number gutter → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 55.9, y: 400)), nil, "year: just inside the gutter → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 1401, y: 10)), nil, "year: right of the paper → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 700, y: 1860)), nil, "year: below the paper → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 700, y: -0.1)), nil, "year: above the paper → nil")
    checkEqual(year.dayAt(point: CGPoint(x: CGFloat.nan, y: 100)), nil, "year: NaN x → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 700, y: CGFloat.nan)), nil, "year: NaN y → nil")
    checkEqual(year.dayAt(point: CGPoint(x: 56 + 112, y: 100)), day(2026, 2, 2), "year: a column boundary belongs to February")
    checkEqual(yearLayout([], year: 2028).dayAt(point: CGPoint(x: 168 + 10, y: 28 * 60 + 10)), day(2028, 2, 29), "year 2028: 2/29 exists")
    checkEqual(yearLayout([], year: 2028).dayAt(point: CGPoint(x: 168 + 10, y: 29 * 60 + 10)), nil, "year 2028: 2/30 → nil")
    checkEqual(yearLayout([], year: 2027).dayAt(point: CGPoint(x: cellX10 + 10, y: 6 * 60 + 10)), day(2027, 10, 7), "year 2027: the same cell → 2027-10-07")
    let grown = yearLayout(demo) // the 16th's row is 96
    checkEqual(grown.dayAt(point: CGPoint(x: cellX10 + 55, y: grown.rows[15].frame.minY + 20)), day(2026, 10, 16), "year (demo): on a chip of the 16th → 10/16")
    checkEqual(grown.dayAt(point: CGPoint(x: cellX10 + 5, y: grown.rows[16].frame.minY + 5)), day(2026, 10, 17), "year (demo): the 17th under the grown row")
    checkEqual(grown.dayAt(point: CGPoint(x: 56 + 5, y: grown.rows[16].frame.minY + 5)), day(2026, 1, 17), "year (demo): January's 17th")
    for m in 1...12 {
        let daysInMonth = DayKey.daysInMonth(year: 2026, month: m)
        let x = 56 + CGFloat(m - 1) * 112 + 56
        checkEqual(year.dayAt(point: CGPoint(x: x, y: CGFloat(daysInMonth - 1) * 60 + 30)), day(2026, m, daysInMonth), "year: the last day of month \(m)")
        if daysInMonth < 31 {
            checkEqual(year.dayAt(point: CGPoint(x: x, y: CGFloat(daysInMonth) * 60 + 30)), nil, "year: month \(m) has no day \(daysInMonth + 1)")
        }
    }
    for _ in 0..<40 {
        let p = CGPoint(x: CGFloat(rng.double()) * 1500 - 50, y: CGFloat(rng.double()) * 2000 - 50)
        let expected = year.cell(at: p)?.yearMonthDay.flatMap { md -> DayKey? in
            let d = DayKey(year: 2026, month: md.month, day: md.day)
            return d.isValid ? d : nil
        }
        checkEqual(year.dayAt(point: p), expected, "year: dayAt == the valid date of cell(at:) at \(p)")
    }

    // Day: never (D5).
    let dayPage = dayLayout(demo)
    checkEqual(dayPage.dayAt(point: CGPoint(x: 100, y: 1010)), nil, "day: on a box → nil")
    checkEqual(dayPage.dayAt(point: CGPoint(x: 800, y: 1000)), nil, "day: the memo area → nil")
    checkEqual(dayPage.dayAt(point: CGPoint(x: 30, y: 1000)), nil, "day: the time gutter → nil")
    checkEqual(dayPage.dayAt(point: CGPoint(x: 0, y: 0)), nil, "day: the top-left corner → nil")
    checkEqual(dayPage.dayAt(point: CGPoint(x: 500, y: 2399)), nil, "day: the bottom → nil")
    checkEqual(dayPage.dayAt(point: CGPoint(x: CGFloat.nan, y: 100)), nil, "day: NaN → nil")
    checkEqual(dayLayout([], focus: day(2026, 10, 8)).dayAt(point: CGPoint(x: 300, y: 300)), nil, "another day → nil")
    // Through `any PageLayout` the page's own answer wins over the protocol's nil default.
    let pages: [any PageLayout] = [month, week, year, dayPage]
    checkEqual(pages[0].dayAt(point: CGPoint(x: 650, y: 10)), day(2026, 10, 1), "any PageLayout (month): dynamic dispatch")
    checkEqual(pages[1].dayAt(point: CGPoint(x: 64 + 2.5 * colW, y: 100)), day(2026, 10, 7), "any PageLayout (week): dynamic dispatch")
    checkEqual(pages[2].dayAt(point: CGPoint(x: cellX10 + 10, y: 6 * 60 + 10)), day(2026, 10, 7), "any PageLayout (year): dynamic dispatch")
    checkEqual(pages[3].dayAt(point: CGPoint(x: 100, y: 1010)), nil, "any PageLayout (day): nil")
    for page in pages {
        checkEqual(page.dayAt(point: CGPoint(x: -10, y: 100)), nil, "\(page.kind): a centring margin (negative lu) → nil")
        checkEqual(page.dayAt(point: CGPoint(x: page.size.width + 10, y: 100)), nil, "\(page.kind): right of the paper → nil")
        checkEqual(page.dayAt(point: CGPoint(x: 100, y: page.size.height)), nil, "\(page.kind): the paper's bottom edge → nil")
        checkEqual(page.dayAt(point: CGPoint(x: CGFloat.nan, y: CGFloat.nan)), nil, "\(page.kind): NaN → nil")
    }

    // The fixed all-day band: the column under paper x (lu).
    let band = week.allDayBand
    checkEqual(band.day(atPaperX: 64), day(2026, 10, 5), "band: x 64 (the first column's left edge) → Monday")
    checkEqual(band.day(atPaperX: 64 + 6.5 * colW), day(2026, 10, 11), "band: the middle of the last column → Sunday")
    checkEqual(band.day(atPaperX: 1400), day(2026, 10, 11), "band: x 1400 → Sunday")
    checkEqual(band.day(atPaperX: 10), nil, "band: the 「終日」 gutter → nil")
    checkEqual(band.day(atPaperX: 63.9), nil, "band: just left of the first column → nil")
    checkEqual(band.day(atPaperX: 1401), nil, "band: right of the paper → nil")
    checkEqual(band.day(atPaperX: -5), nil, "band: a centring margin → nil")
    checkEqual(band.day(atPaperX: .nan), nil, "band: NaN → nil")
    checkEqual(band.day(atPaperX: .infinity), nil, "band: ∞ → nil")
    checkEqual(band.day(atPaperX: 64 + 2 * colW), day(2026, 10, 7), "band: a column boundary belongs to its own column (10/7)")
    checkEqual(band.day(atPaperX: 64 + 2 * colW - 0.01), day(2026, 10, 6), "band: just left of the boundary → 10/6")
    for col in 0..<7 {
        checkEqual(band.day(atPaperX: band.columnMinX[col] + 5), day(2026, 10, 5 + col), "band: column \(col) → 10/\(5 + col)")
        checkEqual(band.day(atPaperX: band.columnMinX[col] + 5), week.dayAt(point: CGPoint(x: band.columnMinX[col] + 5, y: 100)), "band and paper agree on column \(col)")
    }
    checkEqual(AllDayBandLayout.empty(kind: .week, days: week.days).day(atPaperX: 700), day(2026, 10, 8), "an empty band has the same columns")
    checkEqual(AllDayBandLayout.empty(kind: .week, days: []).day(atPaperX: 700), nil, "a band without days → nil")
    let dayBand = dayPage.allDayBand
    checkEqual(dayBand.day(atPaperX: 72), day(2026, 10, 7), "day band: x 72 (the column's left edge) → the day")
    checkEqual(dayBand.day(atPaperX: 500), day(2026, 10, 7), "day band: x 500 → the day")
    checkEqual(dayBand.day(atPaperX: 1000), day(2026, 10, 7), "day band: x 1000 (the paper's right edge, the memo area) → the day")
    checkEqual(dayBand.day(atPaperX: 71), nil, "day band: x 71 (the gutter) → nil")
    checkEqual(dayBand.day(atPaperX: 71.9), nil, "day band: just left of the column → nil")
    checkEqual(dayBand.day(atPaperX: 1001), nil, "day band: right of the paper → nil")
    checkEqual(dayBand.day(atPaperX: .nan), nil, "day band: NaN → nil")
    checkEqual(AllDayBandEngine.day(day(2026, 10, 12), events: [], now: demoNow, calendar: tokyo).day(atPaperX: 300), day(2026, 10, 12), "another day's band → that day")
}

// MARK: - M4b: initial horizontal position (M4B_CONTRACT §1.2)

section("initial scroll x (M4b)")
do {
    func sx(_ page: any PageLayout, _ now: Date, _ visible: CGFloat) -> CGFloat {
        PageNavigation.initialScrollX(page, now: now, calendar: tokyo, visibleWidth: visible)
    }
    let month = layout([]) // October 2026: the grid is 9/28 … 11/8
    checkEqual(sx(month, demoNow, 804), 0, "month: Wednesday's column (ends at 600) fits in 804 → 0")
    checkEqual(sx(month, october(8), 804), 0, "month: Thursday's column (ends at 800) fits")
    checkEqual(sx(month, october(9), 804), 196, "month: Friday → 1000 − 804")
    checkEqual(sx(month, october(10), 804), 396, "month: Saturday → 1200 − 804")
    checkEqual(sx(month, october(11), 804), 596, "month: Sunday → 1400 − 804")
    checkEqual(sx(month, october(11), 780), 620, "month: Sunday on a 390 pt iPhone → 1400 − 780")
    checkEqual(sx(month, date(2026, 11, 8), 804), 596, "month: 11/8, the grid's last cell (Sunday)")
    checkEqual(sx(month, date(2026, 9, 28), 804), 0, "month: 9/28, the grid's first cell")
    checkEqual(sx(month, date(2026, 12, 25), 804), 0, "month: today not on the grid → 0")
    checkEqual(sx(month, date(2025, 10, 11), 804), 0, "month: the same date of another year → 0")
    checkEqual(sx(month, october(11), 1400), 0, "month: everything visible → 0")
    checkEqual(sx(month, october(11), 2000), 0, "month: a viewport wider than the paper → 0")
    checkEqual(sx(month, october(11), 1399), 1, "month: 1 lu short → 1")
    let week = weekLayout([])
    checkEqual(sx(week, demoNow, 852), 0, "week: Wednesday's column (ends at 636.6) fits in 852 → 0")
    checkEqual(sx(week, october(8), 852), 0, "week: Thursday's column (ends at 827.4) fits")
    checkClose(sx(week, october(9), 852), 64 + 5 * colW - 852, "week: Friday → 166.3")
    checkClose(sx(week, october(10), 852), 64 + 6 * colW - 852, "week: Saturday → 357.1")
    checkClose(sx(week, october(11), 852), 64 + 7 * colW - 852, "week: Sunday → 548")
    checkClose(sx(week, october(11), 852), 548, "week: Sunday → 548 (the number of §1.2)", tolerance: 0.5)
    checkEqual(sx(week, october(12), 852), 0, "week: today not in the week → 0")
    checkEqual(sx(weekLayout([], focus: day(2026, 10, 12)), demoNow, 852), 0, "week: another week's page → 0")
    checkEqual(sx(week, october(11), 1400), 0, "week: everything visible → 0")
    checkEqual(sx(week, october(11), 1600), 0, "week: a viewport wider than the paper → 0")
    let year = yearLayout([])
    checkEqual(sx(year, demoNow, 300.2), 1064, "year: October's column on an iPhone (1064 < 1400 − 300.2)")
    checkClose(sx(year, demoNow, 764.6), 1400 - 764.6, "year: 13 inch → clamped to the paper's right edge (635.4)")
    checkClose(sx(year, demoNow, 555.5), 1400 - 555.5, "year: iPad mini → 844.5")
    checkEqual(sx(year, demoNow, 1400), 0, "year: everything visible → 0")
    checkEqual(sx(year, date(2026, 1, 15), 300.2), 56, "year: January → the gutter's width")
    checkEqual(sx(year, date(2026, 2, 1), 300.2), 168, "year: February → 56 + 112")
    checkClose(sx(year, date(2026, 12, 15), 300.2), 1400 - 300.2, "year: December → clamped to the right edge")
    checkEqual(sx(year, date(2026, 6, 1), 1400), 0, "year: June, everything visible → 0")
    checkEqual(sx(year, date(2025, 10, 7), 300.2), 0, "year: last year → 0")
    checkEqual(sx(year, date(2027, 10, 7), 300.2), 0, "year: next year → 0")
    checkEqual(sx(yearLayout([], year: 2027), demoNow, 300.2), 0, "year: another year's page → 0")
    let dayPage = dayLayout([])
    checkEqual(sx(dayPage, demoNow, 716), 0, "day: always 0 (iPhone)")
    checkEqual(sx(dayPage, demoNow, 1000), 0, "day: always 0 (everything visible)")
    checkEqual(sx(dayPage, demoNow, 100), 0, "day: always 0 (narrow)")
    checkEqual(sx(dayLayout([], focus: day(2026, 10, 8)), demoNow, 716), 0, "day: not today → 0")
    for bad in [CGFloat.nan, 0, -5, .infinity] {
        checkEqual(sx(month, october(11), bad), 0, "month: visibleWidth \(bad) → 0")
        checkEqual(sx(week, october(11), bad), 0, "week: visibleWidth \(bad) → 0")
        checkEqual(sx(year, demoNow, bad), 0, "year: visibleWidth \(bad) → 0")
        checkEqual(sx(dayPage, demoNow, bad), 0, "day: visibleWidth \(bad) → 0")
    }
    checkEqual(PageNavigation.initialScrollX(dayPage, now: demoNow, visibleWidth: 716), 0, "the device-calendar overload (day)")
    // With the real `ZoomPolicy.visibleWidth` of the devices (M4c: the 3-argument form at the zoom
    // M4b's minimum used to be — readable on the iPhone and for the year, fit-to-width on the iPad
    // mini's month. The expected values are unchanged).
    checkEqual(sx(month, october(11), ZoomPolicy.visibleWidth(.month, viewportWidth: 402, zoom: ZoomPolicy.readableZoom(.month))), 596, "iPhone 17 month, Sunday → 596")
    checkClose(sx(week, october(11), ZoomPolicy.visibleWidth(.week, viewportWidth: 402, zoom: ZoomPolicy.readableZoom(.week))), 548, "iPhone 17 week, Sunday → 548", tolerance: 1)
    checkEqual(sx(year, demoNow, ZoomPolicy.visibleWidth(.year, viewportWidth: 402, zoom: ZoomPolicy.readableZoom(.year))), 1064, "iPhone 17 year → 1064")
    checkClose(sx(year, demoNow, ZoomPolicy.visibleWidth(.year, viewportWidth: 1024, zoom: ZoomPolicy.readableZoom(.year))), 635.4, "13 inch year → 635.4", tolerance: 1)
    checkClose(sx(year, demoNow, ZoomPolicy.visibleWidth(.year, viewportWidth: 744, zoom: ZoomPolicy.readableZoom(.year))), 844.5, "iPad mini year → 844.5", tolerance: 1)
    checkEqual(sx(month, october(11), ZoomPolicy.visibleWidth(.month, viewportWidth: 744, zoom: ZoomPolicy.fitZoom(.month, viewportWidth: 744))), 0, "iPad mini month: fit → 0")
}

// MARK: - M4b: the fixed all-day band (M4B_CONTRACT §2.1 / §2.2)

section("all-day band (M4b)")
do {
    let monday = day(2026, 10, 5)
    let band = AllDayBandEngine.week(monday: monday, events: demo, now: demoNow, calendar: tokyo)
    checkEqual(band, weekLayout(demo).allDayBand, "the engine and the week page agree")
    checkEqual(band.kind, .week, "kind")
    checkEqual(band.days, (5...11).map { day(2026, 10, $0) }, "days")
    checkEqual(band.tones, [.normal, .normal, .normal, .normal, .normal, .saturday, .sundayOrHoliday], "tones of 10/5 … 10/11")
    checkEqual(band.tones[5], .saturday, "10/10 → .saturday")
    checkEqual(band.tones[6], .sundayOrHoliday, "10/11 → .sundayOrHoliday")
    checkEqual(band.paperWidth, 1400, "paper width")
    checkEqual(band.gutter, 64, "gutter")
    checkEqual(band.columnWidth, colW, "column width")
    checkEqual(band.columnMinX.count, 7, "7 column origins")
    for i in 0..<7 {
        checkClose(band.columnMinX[i], 64 + CGFloat(i) * colW, "columnMinX[\(i)]")
    }
    checkEqual(band.laneCount, 1, "one lane")
    checkEqual(band.todayColumn, 2, "today column")
    checkEqual(band.bars.map(\.title), ["キャンプ", "締切", "家族旅行"], "bars by lane, then start column")
    checkEqual(band.bars.map(\.id), band.bars.map(\.eventId), "Identifiable: id == eventId")
    let expected: [(title: String, lane: Int, startCol: Int, endCol: Int, left: Bool, right: Bool, minX: CGFloat, maxX: CGFloat, color: String)] = [
        ("キャンプ", 0, 0, 0, true, false, 64, 64 + colW - 3, demoColors[1]),
        ("締切", 0, 2, 2, false, false, 64 + 2 * colW + 3, 64 + 3 * colW - 3, demoColors[2]),
        ("家族旅行", 0, 4, 6, false, true, 64 + 4 * colW + 3, 1400, demoColors[1]),
    ]
    for (i, e) in expected.enumerated() {
        let bar = band.bars[i]
        checkEqual(bar.title, e.title, "bar \(i) title")
        checkEqual(bar.eventId, demoId(e.title), "\(e.title) event id")
        checkEqual(bar.lane, e.lane, "\(e.title) lane")
        checkEqual(bar.startCol, e.startCol, "\(e.title) start column")
        checkEqual(bar.endCol, e.endCol, "\(e.title) end column")
        checkEqual(bar.continuesLeft, e.left, "\(e.title) continuesLeft")
        checkEqual(bar.continuesRight, e.right, "\(e.title) continuesRight")
        checkClose(bar.minX, e.minX, "\(e.title) minX")
        checkClose(bar.maxX, e.maxX, "\(e.title) maxX")
        checkEqual(bar.colorHex, e.color, "\(e.title) colour")
    }
    checkEqual(AllDayBandEngine.week(monday: day(2026, 10, 7), events: demo, now: demoNow, calendar: tokyo), band, "a non-Monday is normalized to its Monday")
    checkEqual(AllDayBandEngine.week(monday: day(2026, 10, 11), events: demo, now: demoNow, calendar: tokyo), band, "a Sunday is normalized to its Monday")
    let none = AllDayBandEngine.week(monday: monday, events: [], now: demoNow, calendar: tokyo)
    checkEqual(none.laneCount, 0, "empty week: no lanes")
    checkEqual(none.bars.count, 0, "empty week: no bars")
    checkEqual(none.todayColumn, 2, "empty week: today column is still set")
    checkEqual(none.tones, band.tones, "empty week: the same tones")
    checkEqual(none.days, band.days, "empty week: the same days")
    checkEqual(none == band, false, "a band with bars differs from an empty one")
    checkEqual(AllDayBandEngine.week(monday: monday, events: [timed("t", 7, 9, 0, 10, 0)], now: demoNow, calendar: tokyo).laneCount, 0, "a timed event is not in the band")
    let blank = AllDayBandLayout.empty(kind: .week, days: band.days)
    checkEqual(blank.kind, .week, "empty(): kind")
    checkEqual(blank.laneCount, 0, "empty(): no lanes")
    checkEqual(blank.bars.count, 0, "empty(): no bars")
    checkEqual(blank.todayColumn, nil, "empty(): no today column")
    checkEqual(blank.tones, band.tones, "empty(): tones from the days")
    checkEqual(blank.columnMinX, band.columnMinX, "empty(): column origins")
    checkEqual(blank.gutter, 64, "empty(): gutter")
    checkEqual(blank.paperWidth, 1400, "empty(): paper width")
    checkEqual(blank.columnWidth, colW, "empty(): column width")
    checkEqual(AllDayBandLayout.empty(kind: .month, days: band.days).gutter, 64, "empty(): any kind but .day takes the week's geometry")
    // Lanes: a second event over Wednesday, and a pile of 40 (no thinning).
    let stacked = AllDayBandEngine.week(monday: monday, events: demo + [allDay("x", 6, 9, title: "重なる")], now: demoNow, calendar: tokyo)
    checkEqual(stacked.laneCount, 2, "two lanes")
    checkEqual(stacked.bars.map(\.title), ["キャンプ", "重なる", "家族旅行", "締切"], "lane 0 first, then lane 1, each by start column")
    checkEqual(stacked.bars.map(\.lane), [0, 0, 0, 1], "the longer span takes lane 0 and 締切 moves to lane 1; 家族旅行 (from Friday) still fits in lane 0")
    checkEqual(stacked.bars[1].startCol, 1, "重なる starts Tuesday")
    checkEqual(stacked.bars[1].endCol, 3, "重なる (10/6 … 10/9 exclusive) ends Thursday")
    checkClose(stacked.bars[1].minX, 64 + colW + 3, "重なる minX")
    checkClose(stacked.bars[1].maxX, 64 + 4 * colW - 3, "重なる maxX")
    checkEqual(stacked.bars[3].lane, 1, "締切 is in lane 1")
    checkEqual(stacked.bars[3].startCol, 2, "締切 is still on Wednesday")
    var pile: [LayoutEvent] = []
    for i in 0..<40 { pile.append(allDay("pile\(i)", 5, 6, title: "p\(i)")) }
    let piled = AllDayBandEngine.week(monday: monday, events: pile, now: demoNow, calendar: tokyo)
    checkEqual(piled.laneCount, 40, "40 lanes, no thinning")
    checkEqual(piled.bars.count, 40, "40 bars")
    checkEqual(piled.bars.map(\.lane), Array(0..<40), "one lane each, in order")
    checkEqual(Set(piled.bars.map(\.startCol)), [0], "all on Monday")
    checkEqual(Set(piled.bars.map(\.endCol)), [0], "all end on Monday")
    // The holiday week (10/12 スポーツの日).
    let holidayWeek = AllDayBandEngine.week(monday: day(2026, 10, 12), events: demo, now: demoNow, calendar: tokyo)
    checkEqual(holidayWeek.tones, [.sundayOrHoliday, .normal, .normal, .normal, .normal, .saturday, .sundayOrHoliday], "tones of the week of 10/12")
    checkEqual(holidayWeek.todayColumn, nil, "no today column in another week")
    checkEqual(holidayWeek.days.first, day(2026, 10, 12), "the week starts on the holiday")
    checkEqual(holidayWeek.bars.map(\.title), ["家族旅行", "ゴミの日", "健康診断", "誕生日", "資料提出締切"], "the trip's tail, then the four events of 10/16 (one lane each, by title)")
    checkEqual(holidayWeek.bars.map(\.lane), [0, 0, 1, 2, 3], "the first 10/16 event shares lane 0 with the tail (which ends Tuesday)")
    checkEqual(holidayWeek.laneCount, 4, "4 lanes in the week of 10/12")
    checkEqual(Set(holidayWeek.bars.dropFirst().map(\.startCol)), [4], "the 10/16 events are in column 4 (Friday)")
    checkEqual(holidayWeek.bars[0].startCol, 0, "the tail starts Monday")
    checkEqual(holidayWeek.bars[0].endCol, 1, "the tail ends Tuesday 10/13")
    checkEqual(holidayWeek.bars[0].continuesLeft, true, "the tail continues left")
    checkEqual(holidayWeek.bars[0].continuesRight, false, "the tail ends in the week")
    checkClose(holidayWeek.bars[0].minX, 64, "the tail's minX (open end)")
    checkClose(holidayWeek.bars[0].maxX, 64 + 2 * colW - 3, "the tail's maxX")
    checkEqual(weekLayout([], focus: day(2026, 10, 12)).allDayBand.tones, holidayWeek.tones, "the week page carries the same tones")
    // The day band.
    let dayBand = AllDayBandEngine.day(day(2026, 10, 7), events: demo, now: demoNow, calendar: tokyo)
    checkEqual(dayBand, dayLayout(demo).allDayBand, "the engine and the day page agree")
    checkEqual(dayBand.kind, .day, "day: kind")
    checkEqual(dayBand.days, [day(2026, 10, 7)], "day: days")
    checkEqual(dayBand.tones, [.normal], "day 10/7: tones")
    checkEqual(dayBand.paperWidth, 1000, "day: paper width")
    checkEqual(dayBand.gutter, 72, "day: gutter")
    checkEqual(dayBand.columnMinX, [72], "day: column origin")
    checkEqual(dayBand.columnWidth, 588, "day: column width")
    checkEqual(dayBand.laneCount, 1, "day: one lane")
    checkEqual(dayBand.todayColumn, 0, "day: today column")
    checkEqual(dayBand.bars.count, 1, "day: one bar")
    checkEqual(dayBand.bars[0].title, "締切", "day: 締切")
    checkEqual(dayBand.bars[0].eventId, demoId("締切"), "day: event id")
    checkEqual(dayBand.bars[0].minX, 76, "day: minX 72 + 4")
    checkEqual(dayBand.bars[0].maxX, 648, "day: maxX 660 − 12")
    checkEqual(dayBand.bars[0].lane, 0, "day: lane 0")
    checkEqual(dayBand.bars[0].startCol, 0, "day: start column 0")
    checkEqual(dayBand.bars[0].endCol, 0, "day: end column 0")
    checkEqual(dayBand.bars[0].continuesLeft, false, "day: starts today")
    checkEqual(dayBand.bars[0].continuesRight, false, "day: ends today")
    checkEqual(dayBand.bars[0].colorHex, demoColors[2], "day: colour")
    let sunday = AllDayBandEngine.day(day(2026, 10, 11), events: demo, now: demoNow, calendar: tokyo)
    checkEqual(sunday.tones, [.sundayOrHoliday], "day 10/11: tones")
    checkEqual(sunday.todayColumn, nil, "day 10/11: not today")
    checkEqual(sunday.bars.map(\.title), ["家族旅行"], "day 10/11: the trip")
    checkEqual(sunday.bars[0].continuesLeft, true, "day 10/11: the trip started before")
    checkEqual(sunday.bars[0].continuesRight, true, "day 10/11: the trip continues after")
    checkEqual(AllDayBandEngine.day(day(2026, 10, 12), events: [], now: demoNow, calendar: tokyo).tones, [.sundayOrHoliday], "day 10/12 (holiday): tones")
    checkEqual(AllDayBandEngine.day(day(2026, 10, 10), events: [], now: demoNow, calendar: tokyo).tones, [.saturday], "day 10/10: tones")
    checkEqual(AllDayBandEngine.day(day(2026, 10, 8), events: demo, now: demoNow, calendar: tokyo).laneCount, 0, "day 10/8: nothing all-day")
    let busy = AllDayBandEngine.day(day(2026, 10, 7), events: demo + [allDay("a", 7, 8, title: "a"), allDay("b", 1, 20, title: "b")], now: demoNow, calendar: tokyo)
    checkEqual(busy.laneCount, 3, "busy day: 3 lanes")
    checkEqual(busy.bars.map(\.title), ["b", "a", "締切"], "busy day: earlier start first, then title")
    checkEqual(busy.bars.map(\.lane), [0, 1, 2], "busy day: lane = display order")
    checkEqual(busy.bars.map(\.minX), [76, 76, 76], "busy day: every bar spans the timeline column")
    checkEqual(busy.bars[0].continuesLeft, true, "busy day: b started before")
    checkEqual(busy.bars[0].continuesRight, true, "busy day: b continues after")
    let blankDay = AllDayBandLayout.empty(kind: .day, days: [day(2026, 10, 7)])
    checkEqual(blankDay.kind, .day, "empty(.day): kind")
    checkEqual(blankDay.tones, [.normal], "empty(.day): tones")
    checkEqual(blankDay.gutter, 72, "empty(.day): gutter")
    checkEqual(blankDay.paperWidth, 1000, "empty(.day): paper width")
    checkEqual(blankDay.columnMinX, [72], "empty(.day): column origin")
    checkEqual(blankDay.columnWidth, 588, "empty(.day): column width")
    checkEqual(blankDay.laneCount, 0, "empty(.day): no lanes")
    checkEqual(blankDay.todayColumn, nil, "empty(.day): no today column")

    // Metrics (pt) of the fixed band.
    typealias M = AllDayBandMetrics
    checkEqual(M.minLanePoints, 18, "min lane 18 pt")
    checkEqual(M.minGapPoints, 2, "min gap 2 pt")
    checkEqual(M.minTextPoints, 11, "min text 11 pt")
    checkEqual(M.topPadPoints, 3, "top pad 3 pt")
    checkEqual(M.bottomPadPoints, 4, "bottom pad 4 pt")
    checkEqual(M.labelPoints, 10, "「終日」 10 pt")
    checkEqual(M.heightCap, 0.35, "height cap 35 %")
    checkEqual(M.gapLu(.week), 3, "week gap 3 lu")
    checkEqual(M.gapLu(.day), 2, "day gap 2 lu")
    checkEqual(M.textLu(.week), 13, "week text 13 lu")
    checkEqual(M.textLu(.day), 14, "day text 14 lu")
    let iphone = M.metrics(kind: .week, laneCount: 1, zoom: 0.4716, pageHeight: 630)
    checkEqual(iphone.lane, 18, "iPhone week: lane floor 18 (10.4 lu × zoom)")
    checkEqual(iphone.gap, 2, "iPhone week: gap floor 2")
    checkEqual(iphone.text, 11, "iPhone week: text floor 11")
    checkEqual(iphone.contentHeight, 25, "iPhone week, 1 lane: 3 + 18 + 4 = 25")
    checkEqual(iphone.visibleHeight, 25, "iPhone week, 1 lane: all visible")
    checkEqual(iphone.scrollsInside, false, "iPhone week, 1 lane: no inner scroll")
    checkEqual(iphone.laneTop(0), 3, "laneTop(0) = top pad")
    checkEqual(iphone.laneTop(1), 23, "laneTop(1) = 3 + 20")
    checkEqual(iphone.laneTop(2), 43, "laneTop(2) = 3 + 40")
    checkEqual(iphone, M.Metrics(lane: 18, gap: 2, text: 11, contentHeight: 25, visibleHeight: 25, scrollsInside: false), "Metrics is Equatable (memberwise init)")
    let one = M.metrics(kind: .week, laneCount: 1, zoom: 1, pageHeight: 800)
    checkEqual(one.lane, 22, "zoom 1: lane 22")
    checkEqual(one.gap, 3, "zoom 1: gap 3")
    checkEqual(one.text, 13, "zoom 1: text 13")
    checkEqual(one.contentHeight, 29, "zoom 1, 1 lane: 3 + 22 + 4 = 29")
    checkEqual(one.laneTop(1), 28, "zoom 1: laneTop(1) = 3 + 25")
    let ipad = M.metrics(kind: .week, laneCount: 3, zoom: 0.7314, pageHeight: 1000)
    checkEqual(ipad.lane, 18, "13 inch week: lane floor 18 (16.1)")
    checkClose(ipad.gap, 2.1942, "13 inch week: gap 3 × 0.7314", tolerance: 1e-3)
    checkEqual(ipad.text, 11, "13 inch week: text floor 11 (9.5)")
    checkClose(ipad.contentHeight, 65.39, "13 inch week, 3 lanes: 3 + 54 + 4.39 + 4", tolerance: 1e-2)
    checkClose(ipad.visibleHeight, 65.39, "13 inch week, 3 lanes: all visible", tolerance: 1e-2)
    checkEqual(ipad.scrollsInside, false, "13 inch week, 3 lanes: no inner scroll")
    checkClose(ipad.laneTop(2), 3 + 2 * (18 + 3 * 0.7314), "13 inch week: laneTop(2)", tolerance: 1e-6)
    let ten = M.metrics(kind: .week, laneCount: 10, zoom: 0.4716, pageHeight: 630)
    checkEqual(ten.contentHeight, 205, "10 lanes: 3 + 180 + 18 + 4 = 205")
    checkEqual(ten.visibleHeight, 205, "10 lanes: under the cap (220)")
    checkEqual(ten.scrollsInside, false, "10 lanes: no inner scroll")
    let eleven = M.metrics(kind: .week, laneCount: 11, zoom: 0.4716, pageHeight: 630)
    checkEqual(eleven.contentHeight, 225, "11 lanes: 3 + 198 + 20 + 4 = 225")
    checkEqual(eleven.visibleHeight, 220, "11 lanes: capped at floor(0.35 × 630)")
    checkEqual(eleven.scrollsInside, true, "11 lanes: inner scroll")
    let zero = M.metrics(kind: .week, laneCount: 0, zoom: 0.4716, pageHeight: 630)
    checkEqual(zero.contentHeight, 0, "0 lanes: content 0")
    checkEqual(zero.visibleHeight, 0, "0 lanes: visible 0")
    checkEqual(zero.scrollsInside, false, "0 lanes: no inner scroll")
    checkEqual(zero.lane, 18, "0 lanes: the lane size does not depend on the count")
    checkEqual(M.metrics(kind: .week, laneCount: -2, zoom: 0.4716, pageHeight: 630), zero, "a negative lane count counts as 0")
    let dayMetrics = M.metrics(kind: .day, laneCount: 1, zoom: 0.5612, pageHeight: 600)
    checkEqual(dayMetrics.lane, 18, "iPhone day: lane floor 18")
    checkEqual(dayMetrics.gap, 2, "iPhone day: gap 2 lu × 0.5612 = 1.1 → floor 2")
    checkEqual(dayMetrics.text, 11, "iPhone day: text 14 × 0.5612 = 7.9 → floor 11")
    checkEqual(dayMetrics.contentHeight, 25, "iPhone day, 1 lane: 25")
    let dayBig = M.metrics(kind: .day, laneCount: 2, zoom: 2, pageHeight: 2000)
    checkEqual(dayBig.lane, 44, "day zoom 2: lane 44")
    checkEqual(dayBig.gap, 4, "day zoom 2: gap 4")
    checkEqual(dayBig.text, 28, "day zoom 2: text 28")
    checkEqual(dayBig.contentHeight, 99, "day zoom 2, 2 lanes: 3 + 88 + 4 + 4 = 99")
    let weekBig = M.metrics(kind: .week, laneCount: 2, zoom: 2, pageHeight: 2000)
    checkEqual(weekBig.gap, 6, "week zoom 2: gap 6")
    checkEqual(weekBig.text, 26, "week zoom 2: text 26")
    checkEqual(weekBig.contentHeight, 101, "week zoom 2, 2 lanes: 3 + 88 + 6 + 4 = 101")
    for bad in [CGFloat.nan, 0, -1, .infinity] {
        checkEqual(M.metrics(kind: .week, laneCount: 1, zoom: bad, pageHeight: 800), one, "zoom \(bad) counts as 1")
    }
    for bad in [CGFloat.nan, 0, -100, .infinity] {
        let m = M.metrics(kind: .week, laneCount: 1, zoom: 1, pageHeight: bad)
        checkEqual(m.visibleHeight, 0, "pageHeight \(bad) counts as 0: nothing visible")
        checkEqual(m.contentHeight, 29, "pageHeight \(bad): the content height is unaffected")
        checkEqual(m.scrollsInside, true, "pageHeight \(bad): the content does not fit")
    }
    let capped = M.metrics(kind: .week, laneCount: 5, zoom: 1, pageHeight: 100)
    checkEqual(capped.contentHeight, 129, "5 lanes at zoom 1: 3 + 110 + 12 + 4 = 129")
    checkEqual(capped.visibleHeight, 35, "capped at floor(0.35 × 100) = 35")
    checkEqual(capped.scrollsInside, true, "capped: inner scroll")
    checkEqual(M.metrics(kind: .week, laneCount: 11, zoom: 0.4716, pageHeight: 631).visibleHeight, 220, "the cap is floored (0.35 × 631 = 220.85)")
    checkEqual(M.metrics(kind: .month, laneCount: 1, zoom: 1, pageHeight: 800), one, "any kind but .day takes the week's lu")
}

// MARK: - M4b: moving the band's handwriting onto the grid (M4B_CONTRACT §3.1 / §3.5)

section("band migration (M4b)")
do {
    let wed = day(2026, 10, 7)
    var old = InkPage.empty(pageId: "w-2026-10-05")
    old.add(stroke("a1", cell: .allDay(wed), points: [point(12, 40), point(17, 43, dt: 16), point(22, 40, dt: 32)]))
    old.add(stroke("a2", cell: .allDay(day(2026, 10, 5)), tool: .marker, color: "#fde047", t: 1_760_150_400_200, dev: nil, points: [point(5, -5, size: 18), point(10, 2, dt: 16, size: 18)]))
    old.add(stroke("a3", cell: .grid, points: [point(300, 500)]))
    old.add(stroke("a4", cell: .allDay(day(2026, 10, 19)), points: [point(0, 0)]))
    old.add(stroke("a5", cell: CellKey(raw: "allday:xx"), points: [point(1, 1)]))
    old.remove(ids: ["zz"], at: 1_760_000_000_500)
    let updatedAt = old.updatedAt
    check(BandMigration.needsMigration(old), "the week page needs migration")
    let new = BandMigration.migrate(old)
    check(!BandMigration.needsMigration(new), "the migrated page needs nothing")
    checkEqual(new.pageId, "w-2026-10-05", "pageId kept")
    checkEqual(new.updatedAt, updatedAt, "updatedAt unchanged")
    checkEqual(new.deleted, ["zz": 1_760_000_000_500], "tombstones unchanged")
    checkEqual(new.v, old.v, "v unchanged")
    checkEqual(new.unknown, old.unknown, "unknown items unchanged")
    checkEqual(new.strokes.count, 5, "5 strokes")
    checkEqual(new.liveStrokeIds, ["a1", "a2", "a3", "a4", "a5"], "ids kept")
    checkEqual(new == old, false, "the page changed")
    func expectMoved(_ id: String, _ xs: [CGFloat], _ ys: [CGFloat]) {
        guard let o = old.strokes[id], let n = new.strokes[id] else {
            check(false, "\(id) exists before and after")
            return
        }
        checkEqual(n.cell, .grid, "\(id) → grid")
        checkEqual(n.id, o.id, "\(id): id kept")
        checkEqual(n.t, o.t, "\(id): t kept")
        checkEqual(n.dev, o.dev, "\(id): dev kept")
        checkEqual(n.tool, o.tool, "\(id): tool kept")
        checkEqual(n.color, o.color, "\(id): colour kept")
        checkEqual(n.points.count, o.points.count, "\(id): the number of points is kept")
        checkEqual(n.points.count, xs.count, "\(id): expected point count")
        for (i, p) in n.points.enumerated() where i < xs.count {
            checkClose(p.x, xs[i], "\(id) point \(i): x", tolerance: 0.11)
            checkClose(p.y, ys[i], "\(id) point \(i): y", tolerance: 0.11)
            checkEqual(p.dtMs, o.points[i].dtMs, "\(id) point \(i): dt kept")
            checkEqual(p.sizeW, o.points[i].sizeW, "\(id) point \(i): size kept")
            checkEqual(p.force, o.points[i].force, "\(id) point \(i): force kept")
        }
    }
    expectMoved("a1", [12 + 64 + 2 * colW, 17 + 64 + 2 * colW, 22 + 64 + 2 * colW], [40, 43, 40])
    expectMoved("a2", [69, 74], [-5, 2])
    expectMoved("a4", [64 + 6 * colW], [0])
    expectMoved("a5", [65], [1])
    checkClose(new.strokes["a1"]?.points.first?.x, 457.7, "a1: 12 + 64 + 2 × 190.857 = 457.714 → 457.7", tolerance: 0.11)
    checkEqual(new.strokes["a3"], old.strokes["a3"], "a grid stroke is untouched")
    checkEqual(BandMigration.migrate(new), new, "idempotent: migrate(migrate(p)) == migrate(p)")
    do {
        let decoded = try InkPageCodec.decode(try InkPageCodec.encode(new))
        checkEqual(decoded, new, "the migrated page survives the JSON round trip")
        checkEqual(BandMigration.migrate(try InkPageCodec.decode(try InkPageCodec.encode(old))), new, "migrating the decoded old page gives the same result")
        checkEqual(BandMigration.needsMigration(decoded), false, "the decoded migrated page needs nothing")
    } catch {
        check(false, "band migration codec threw: \(error)")
    }
    // Single strokes.
    checkEqual(BandMigration.migrated(old.strokes["a3"]!, pageId: "w-2026-10-05"), nil, "a grid stroke is not a target")
    checkEqual(BandMigration.migrated(old.strokes["a1"]!, pageId: "m1-2026-10"), nil, "not on a month page")
    checkEqual(BandMigration.migrated(old.strokes["a1"]!, pageId: "y-2026"), nil, "not on a year page")
    checkEqual(BandMigration.migrated(old.strokes["a1"]!, pageId: ""), nil, "not without a page id")
    checkEqual(BandMigration.migrated(old.strokes["a1"]!, pageId: "w-2026-10-05")?.cell, .grid, "a1 alone → grid")
    checkEqual(BandMigration.migrated(old.strokes["a1"]!, pageId: "w-2026-10-05"), new.strokes["a1"], "a1 alone == a1 in the migrated page")
    checkClose(BandMigration.migrated(stroke("s", cell: .allDay(day(2026, 10, 9)), points: [point(0, 0)]), pageId: "w-2026-10-07")?.points.first?.x, 64 + 2 * colW, "a non-Monday page id: 10/9 − 10/7 = column 2", tolerance: 0.11)
    checkClose(BandMigration.migrated(stroke("s", cell: .allDay(wed), points: [point(0, 0)]), pageId: "w-xxxx")?.points.first?.x, 64, "a broken week page id → column 0", tolerance: 0.11)
    checkClose(BandMigration.migrated(stroke("s", cell: .allDay(day(2026, 9, 1)), points: [point(0, 0)]), pageId: "w-2026-10-05")?.points.first?.x, 64, "a day before the week → column 0", tolerance: 0.11)
    checkClose(BandMigration.migrated(stroke("s", cell: .allDay(day(2026, 10, 11)), points: [point(0, 0)]), pageId: "w-2026-10-05")?.points.first?.x, 64 + 6 * colW, "Sunday → column 6", tolerance: 0.11)
    checkClose(BandMigration.migrated(stroke("s", cell: .allDayDay, points: [point(3, 4)]), pageId: "w-2026-10-05")?.points.first?.x, 67, "the day key on a week page (broken data) → column 0", tolerance: 0.11)
    checkEqual(BandMigration.migrated(stroke("s", cell: .allDay(wed), points: [point(3, 4)]), pageId: "d-2026-10-07")?.points.first?.x, 3, "a week key on a day page (broken data): x unchanged")
    checkEqual(BandMigration.migrated(stroke("s", cell: .allDayDay, points: [point(3, 4)]), pageId: "d-2026-10-07")?.cell, .grid, "the day key on a day page → grid")
    checkEqual(BandMigration.migrated(stroke("s", cell: .memo), pageId: "d-2026-10-07"), nil, "memo is not a band cell")
    checkEqual(BandMigration.migrated(stroke("s", cell: .yearDay(month: 1, day: 1)), pageId: "w-2026-10-05"), nil, "a year key is not a band cell")
    // isBandCell.
    checkEqual(BandMigration.isBandCell(.allDayDay), true, "isBandCell: allday")
    checkEqual(BandMigration.isBandCell(.allDay(wed)), true, "isBandCell: allday:2026-10-07")
    checkEqual(BandMigration.isBandCell(CellKey(raw: "allday:xx")), true, "isBandCell: a broken allday: key")
    checkEqual(BandMigration.isBandCell(CellKey(raw: "allday:")), true, "isBandCell: allday: without a date")
    checkEqual(BandMigration.isBandCell(.grid), false, "isBandCell: grid")
    checkEqual(BandMigration.isBandCell(.memo), false, "isBandCell: memo")
    checkEqual(BandMigration.isBandCell(.day(wed)), false, "isBandCell: a day key")
    checkEqual(BandMigration.isBandCell(CellKey(raw: "alldays")), false, "isBandCell: a key that merely starts with the letters")
    checkEqual(BandMigration.isBandCell(CellKey(raw: "02-30")), false, "isBandCell: a year key")
    checkEqual(BandMigration.isBandCell(CellKey(raw: "")), false, "isBandCell: empty")
    // The day page: only the cell changes.
    var dOld = InkPage.empty(pageId: "d-2026-10-07")
    dOld.add(stroke("b1", cell: .allDayDay, color: "#2563eb", points: [point(800, 30)]))
    dOld.add(stroke("b2", cell: .allDayDay, points: [point(100, -20), point(120, -10, dt: 16)]))
    dOld.add(stroke("b3", cell: .grid, points: [point(100, 500)]))
    check(BandMigration.needsMigration(dOld), "the day page needs migration")
    let dNew = BandMigration.migrate(dOld)
    check(!BandMigration.needsMigration(dNew), "the migrated day page needs nothing")
    checkEqual(dNew.strokes["b1"]?.cell, .grid, "b1 → grid")
    checkEqual(dNew.strokes["b1"]?.points, dOld.strokes["b1"]?.points, "b1: points unchanged (800, 30)")
    checkEqual(dNew.strokes["b1"]?.color, "#2563eb", "b1: colour kept")
    checkEqual(dNew.strokes["b2"]?.cell, .grid, "b2 → grid")
    checkEqual(dNew.strokes["b2"]?.points, dOld.strokes["b2"]?.points, "b2: points unchanged (the negative y is kept, M4B-26)")
    checkEqual(dNew.strokes["b2"]?.points.first?.y, -20, "b2: y −20 stays")
    checkEqual(dNew.strokes["b3"], dOld.strokes["b3"], "b3 (grid) untouched")
    checkEqual(dNew.updatedAt, dOld.updatedAt, "day: updatedAt unchanged")
    checkEqual(dNew.liveStrokeIds, ["b1", "b2", "b3"], "day: ids kept")
    checkEqual(BandMigration.migrate(dNew), dNew, "day: idempotent")
    // Month and year pages are never touched, even with band keys (broken data).
    var monthPage = InkPage.empty(pageId: "m1-2026-10")
    monthPage.add(stroke("c1", cell: .allDay(wed), points: [point(1, 2)]))
    checkEqual(BandMigration.needsMigration(monthPage), false, "a month page needs nothing")
    checkEqual(BandMigration.migrate(monthPage), monthPage, "a month page is returned as it is")
    checkEqual(BandMigration.migrate(monthPage).strokes["c1"]?.cell, .allDay(wed), "c1 keeps its key")
    var yearPage = InkPage.empty(pageId: "y-2026")
    yearPage.add(stroke("d1", cell: .allDayDay, points: [point(1, 2)]))
    checkEqual(BandMigration.needsMigration(yearPage), false, "a year page needs nothing")
    checkEqual(BandMigration.migrate(yearPage), yearPage, "a year page is returned as it is")
    // Nothing to move → the same page (==); unknown-tool strokes and tombstoned strokes are not read.
    var clean = InkPage.empty(pageId: "w-2026-10-05")
    clean.add(stroke("g1", cell: .grid))
    clean.unknownStrokes["u1"] = .object(["id": .string("u1"), "cell": .string("allday:2026-10-07"), "tool": .string("crayon"), "pts": .array([.number(1)])])
    checkEqual(BandMigration.needsMigration(clean), false, "a page without band strokes needs nothing")
    checkEqual(BandMigration.migrate(clean), clean, "it is returned as it is")
    checkEqual(BandMigration.migrate(clean).unknownStrokes, clean.unknownStrokes, "an unknown-tool stroke in a band cell is not touched")
    let dead = InkPage(pageId: "w-2026-10-05", strokes: ["t1": stroke("t1", cell: .allDay(wed))], deleted: ["t1": 5])
    checkEqual(BandMigration.needsMigration(dead), false, "a tombstoned band stroke is not live")
    checkEqual(BandMigration.migrate(dead), dead, "a tombstoned band stroke is not moved")
    checkEqual(BandMigration.migrate(InkPage.empty(pageId: "w-2026-10-05")), InkPage.empty(pageId: "w-2026-10-05"), "an empty page")
    checkEqual(BandMigration.needsMigration(InkPage.empty(pageId: "d-2026-10-07")), false, "an empty day page")
    // Merge (the rule is unchanged, M4B_CONTRACT §3.2): the moved stroke wins because "grid" > "allday…".
    check(InkPage.compareStrokes(old.strokes["a1"]!, new.strokes["a1"]!) < 0, "compareStrokes(old a1, new a1) < 0 ('a' < 'g')")
    check(InkPage.compareStrokes(new.strokes["a1"]!, old.strokes["a1"]!) > 0, "compareStrokes(new a1, old a1) > 0")
    check(InkPage.compareStrokes(old.strokes["a2"]!, new.strokes["a2"]!) < 0, "compareStrokes(old a2, new a2) < 0 (a marker without dev)")
    check(InkPage.compareStrokes(old.strokes["a5"]!, new.strokes["a5"]!) < 0, "compareStrokes(old a5, new a5) < 0 (a broken key)")
    check(InkPage.compareStrokes(dOld.strokes["b2"]!, dNew.strokes["b2"]!) < 0, "same points, only the cell differs: the new form still wins")
    let merged = InkPage.merge(old, new)
    checkEqual(merged, InkPage.merge(new, old), "merge(old, new) == merge(new, old)")
    checkEqual(merged, new, "merge(old, new) == new")
    check(merged.liveStrokes.allSatisfy { $0.cell == .grid }, "every live stroke is in the new form")
    checkEqual(merged.liveStrokes.count, 5, "5 live strokes after the merge")
    checkEqual(InkPage.merge(old, old), old, "merge(old, old) == old")
    checkEqual(InkPage.merge(new, new), new, "merge(new, new) == new")
    checkEqual(InkPage.merge(dOld, dNew), dNew, "day: merge(old, new) == new")
    checkEqual(InkPage.merge(dNew, dOld), dNew, "day: merge(new, old) == new")
    check(InkPage.merge(dOld, dNew).liveStrokes.allSatisfy { $0.cell == .grid }, "day: every live stroke is in the new form")
    checkEqual(InkPage.merge(dOld, dOld), dOld, "day: merge(old, old) == old")
    checkEqual(BandMigration.migrate(merged), merged, "a merged page needs no migration")
    checkEqual(InkPage.merge(merged, old), new, "a 0.5.0 device's copy of the old form does not come back")
    var erased = new
    erased.remove(ids: ["a1"], at: 1_760_150_500_000)
    checkEqual(InkPage.merge(old, erased).strokes["a1"], nil, "a tombstone on the moved id removes the old form too")
    checkEqual(InkPage.merge(old, erased).deleted["a1"], 1_760_150_500_000, "the tombstone survives the merge")
}

// MARK: - M5: access state (M5_CONTRACT §1.1–1.3, §1.5; the same checks run in Tests/AccessTests)

section("access state (M5)")

do {
    // `now` is fixed (2025-10-09T08:53:20Z); every date is a whole second so the ISO 8601 cache round-trips exactly.
    let now = Date(timeIntervalSince1970: 1_760_000_000)
    func days(_ n: Double) -> TimeInterval { n * 86_400 }
    let future = now.addingTimeInterval(days(20))
    let past = now.addingTimeInterval(-days(1))
    let monthlyID = Plan.monthly.productID
    let yearlyID = Plan.yearly.productID
    let reasons: [ReadOnlyReason] = [.notSubscribed, .expired, .billingRetry, .revoked, .unknown]
    func ent(_ id: UInt64, _ productID: String, expires: Date?, revoked: Date? = nil, intro: Bool = false) -> EntitlementInput {
        EntitlementInput(id: id, productID: productID, subscriptionGroupID: "21700001", purchaseDate: now.addingTimeInterval(-days(10)), expirationDate: expires, revocationDate: revoked, isIntroductory: intro)
    }
    func ren(_ productID: String, _ state: RenewalState, auto: Bool = true, grace: Date? = nil, renews: Date? = nil, latest: EntitlementInput? = nil) -> RenewalInput {
        RenewalInput(productID: productID, state: state, willAutoRenew: auto, gracePeriodExpirationDate: grace, renewalDate: renews, autoRenewPreference: nil, latestTransaction: latest)
    }
    func resolve(_ entitlements: [EntitlementInput], _ renewals: [RenewalInput]?) -> AccessState {
        AccessPolicy.resolve(entitlements: entitlements, renewals: renewals, now: now)
    }
    func sub(_ plan: Plan, _ until: Date, auto: Bool = true, grace: Bool = false) -> AccessState {
        .subscribed(Subscription(plan: plan, until: until, willAutoRenew: auto, inGrace: grace))
    }
    func trial(_ plan: Plan, _ until: Date, auto: Bool = true) -> AccessState {
        .trial(Trial(plan: plan, until: until, willAutoRenew: auto))
    }

    // MARK: Plan / ProductIDs (§1.1)
    checkEqual(Plan.monthly.productID, "com.syfan0.tegakicalendar.monthly", "monthly product ID")
    checkEqual(Plan.yearly.productID, "com.syfan0.tegakicalendar.yearly", "yearly product ID")
    checkEqual(Plan(productID: "com.syfan0.tegakicalendar.monthly"), .monthly, "monthly from its product ID")
    checkEqual(Plan(productID: "com.syfan0.tegakicalendar.yearly"), .yearly, "yearly from its product ID")
    for plan in Plan.allCases {
        checkEqual(Plan(productID: plan.productID), plan, "\(plan.rawValue) round-trips through its product ID")
    }
    checkEqual(Plan(productID: "com.syfan0.tegakicalendar.weekly"), nil, "an unknown product → nil")
    checkEqual(Plan(productID: "monthly"), nil, "a bare raw value → nil")
    checkEqual(Plan(productID: "com.syfan0.tegakicalendar.Monthly"), nil, "case matters → nil")
    checkEqual(Plan(productID: ""), nil, "an empty ID → nil")
    checkEqual(Plan.monthly.months, 1, "monthly: 1 month")
    checkEqual(Plan.yearly.months, 12, "yearly: 12 months")
    checkEqual(Plan.allCases, [.monthly, .yearly], "allCases in the contract's order")
    checkEqual(Plan.monthly.rawValue, "monthly", "monthly raw value (Codable)")
    checkEqual(Plan.yearly.rawValue, "yearly", "yearly raw value (Codable)")
    checkEqual(ProductIDs.prefix, "com.syfan0.tegakicalendar.", "prefix")
    checkEqual(ProductIDs.groupReferenceName, "てがきカレンダー", "group reference name")
    checkEqual(ProductIDs.all, ["com.syfan0.tegakicalendar.monthly", "com.syfan0.tegakicalendar.yearly"], "all = both product IDs")
    checkEqual(ProductIDs.all.count, 2, "2 products")
    checkEqual(ProductIDs.contractPrice[.monthly], 300, "contract price: monthly ¥300")
    checkEqual(ProductIDs.contractPrice[.yearly], 2400, "contract price: yearly ¥2,400")
    checkEqual(ProductIDs.contractPrice.count, 2, "a contract price for each plan")
    checkEqual(ProductIDs.trialDays, 14, "14 trial days")

    // MARK: AccessState (§1.2)
    let paid = sub(.yearly, now.addingTimeInterval(days(300)))
    let trying = trial(.monthly, now.addingTimeInterval(days(10)))
    checkEqual(paid.canEdit, true, "subscribed: canEdit")
    checkEqual(paid.plan, .yearly, "subscribed: plan")
    checkEqual(paid.until, now.addingTimeInterval(days(300)), "subscribed: until")
    checkEqual(trying.canEdit, true, "trial: canEdit")
    checkEqual(trying.plan, .monthly, "trial: plan")
    checkEqual(trying.until, now.addingTimeInterval(days(10)), "trial: until")
    for reason in reasons {
        checkEqual(AccessState.readOnly(reason).canEdit, false, "readOnly(\(reason.rawValue)): cannot edit")
    }
    checkEqual(AccessState.readOnly(.expired).plan, nil, "readOnly: no plan")
    checkEqual(AccessState.readOnly(.expired).until, nil, "readOnly: no date")
    checkEqual(sub(.yearly, future, grace: true).canEdit, true, "in grace: still canEdit (no badge, M5-16)")
    checkEqual(ReadOnlyReason.billingRetry.rawValue, "billingRetry", "reasons are stored by name")

    // MARK: AccessPolicy.resolve — the truth table of §1.2 (row numbers as in the contract)
    let activeYearly = ent(1, yearlyID, expires: future)
    let activeMonthly = ent(2, monthlyID, expires: now.addingTimeInterval(days(5)))
    let trialMonthly = ent(3, monthlyID, expires: now.addingTimeInterval(days(7)), intro: true)
    let expiredYearly = ent(4, yearlyID, expires: past)
    let revokedYearly = ent(5, yearlyID, expires: future, revoked: past)
    let unknownProduct = ent(6, "com.syfan0.tegakicalendar.lifetime", expires: future)
    let unknownID = "com.syfan0.tegakicalendar.lifetime"

    // 1: revoked only
    checkEqual(resolve([revokedYearly], []), .readOnly(.revoked), "1: a revoked entitlement alone → revoked")
    checkEqual(resolve([revokedYearly], nil), .readOnly(.revoked), "1: … even without renewal info")
    checkEqual(resolve([revokedYearly], [ren(yearlyID, .inGracePeriod, grace: future)]), .readOnly(.revoked), "1: comes before the grace row")
    checkEqual(resolve([], [ren(yearlyID, .expired, latest: revokedYearly)]), .readOnly(.revoked), "1: the revocation may arrive as R.latestTransaction")
    checkEqual(resolve([revokedYearly, activeMonthly], []), sub(.monthly, now.addingTimeInterval(days(5))), "1 → 10: a revoked one plus a valid one → the valid one")
    checkEqual(resolve([ent(7, "com.other.app", expires: future, revoked: past)], []), .readOnly(.notSubscribed), "an unknown product's revocation is ignored")
    // 2: nothing at all
    checkEqual(resolve([], []), .readOnly(.notSubscribed), "2: nothing, renewals known → notSubscribed")
    checkEqual(resolve([], nil), .readOnly(.unknown), "2: nothing, renewals unavailable → unknown")
    checkEqual(resolve([unknownProduct], [ren(unknownID, .subscribed, renews: future)]), .readOnly(.notSubscribed), "2: an unknown product's entitlement and status are both ignored")
    // 3: grace, no entitlement
    checkEqual(resolve([], [ren(yearlyID, .inGracePeriod, grace: future)]), sub(.yearly, future, grace: true), "3: in grace → subscribed(inGrace) until the grace date")
    checkEqual(resolve([], [ren(monthlyID, .inGracePeriod, auto: false, grace: future)]), sub(.monthly, future, auto: false, grace: true), "3: carries R.willAutoRenew")
    // 4
    checkEqual(resolve([], [ren(yearlyID, .inBillingRetryPeriod)]), .readOnly(.billingRetry), "4: billing retry, no entitlement → billingRetry")
    // 5
    checkEqual(resolve([], [ren(yearlyID, .subscribed, renews: future)]), sub(.yearly, future), "5: status subscribed with a future renewalDate → subscribed (the sandbox's empty currentEntitlements)")
    checkEqual(resolve([], [ren(monthlyID, .subscribed, auto: false, renews: future)]), sub(.monthly, future, auto: false), "5: carries R.willAutoRenew")
    // 6
    checkEqual(resolve([], [ren(yearlyID, .subscribed)]), .readOnly(.unknown), "6: status subscribed without a renewalDate (iOS 17) → unknown")
    checkEqual(resolve([], [ren(yearlyID, .subscribed, renews: now)]), .readOnly(.unknown), "6: renewalDate == now → unknown")
    checkEqual(resolve([], [ren(yearlyID, .subscribed, renews: past)]), .readOnly(.unknown), "6: renewalDate in the past → unknown")
    // 7
    checkEqual(resolve([], [ren(yearlyID, .revoked)]), .readOnly(.revoked), "7: status revoked → revoked")
    // 8
    checkEqual(resolve([], [ren(yearlyID, .expired)]), .readOnly(.expired), "8: status expired → expired")
    checkEqual(resolve([], [ren(yearlyID, .unknown)]), .readOnly(.expired), "8: status unknown → expired")
    checkEqual(resolve([], [ren(yearlyID, .inGracePeriod, grace: past)]), .readOnly(.expired), "8: grace already over → expired")
    checkEqual(resolve([], [ren(yearlyID, .inGracePeriod, grace: now)]), .readOnly(.expired), "8: grace ending exactly now → expired")
    checkEqual(resolve([], [ren(yearlyID, .inGracePeriod)]), .readOnly(.expired), "8: in grace without a date → expired")
    // 9: trial
    checkEqual(resolve([trialMonthly], []), trial(.monthly, now.addingTimeInterval(days(7))), "9: introductory → trial until its expiration, willAutoRenew true by default")
    checkEqual(resolve([trialMonthly], nil), trial(.monthly, now.addingTimeInterval(days(7))), "9: … also without renewal info")
    checkEqual(resolve([trialMonthly], [ren(monthlyID, .subscribed, auto: false)]), trial(.monthly, now.addingTimeInterval(days(7)), auto: false), "9: cancelled during the trial → willAutoRenew false")
    checkEqual(resolve([ent(8, yearlyID, expires: nil, intro: true)], []), trial(.yearly, now.addingTimeInterval(days(14))), "9: no expiration → now + 14 days")
    // 10: paid
    checkEqual(resolve([activeYearly], []), sub(.yearly, future), "10: paid and current → subscribed until its expiration")
    checkEqual(resolve([activeYearly], nil), sub(.yearly, future), "10: … also without renewal info (willAutoRenew defaults to true)")
    checkEqual(resolve([activeYearly], [ren(yearlyID, .subscribed, renews: now.addingTimeInterval(days(21)))]), sub(.yearly, now.addingTimeInterval(days(21))), "10: R.renewalDate wins over expirationDate")
    checkEqual(resolve([activeYearly], [ren(yearlyID, .subscribed, auto: false)]), sub(.yearly, future, auto: false), "10: cancelled → willAutoRenew false, until = expiration")
    checkEqual(resolve([ent(9, yearlyID, expires: nil)], []), sub(.yearly, .distantFuture), "10: no expiration → distantFuture")
    checkEqual(resolve([activeMonthly, activeYearly], []), sub(.yearly, future), "10: two entitlements → the later expiration")
    checkEqual(resolve([activeYearly, activeMonthly], []), sub(.yearly, future), "10: … in either order")
    checkEqual(resolve([activeYearly, ent(10, monthlyID, expires: nil)], []), sub(.monthly, .distantFuture), "10: a nil expiration counts as the latest")
    checkEqual(resolve([activeYearly, unknownProduct], []), sub(.yearly, future), "10: an unknown product's entitlement is ignored")
    checkEqual(resolve([activeYearly], [ren(unknownID, .subscribed, auto: false)]), sub(.yearly, future), "10: an unknown product's status is ignored")
    checkEqual(resolve([activeYearly], [ren(monthlyID, .subscribed, auto: false), ren(yearlyID, .subscribed, auto: true)]), sub(.yearly, future), "R: the status of E's product is used (yearly)")
    checkEqual(resolve([activeMonthly], [ren(monthlyID, .subscribed, auto: false), ren(yearlyID, .subscribed)]), sub(.monthly, now.addingTimeInterval(days(5)), auto: false), "R: the status of E's product is used (monthly)")
    checkEqual(resolve([activeMonthly], [ren(yearlyID, .subscribed, auto: false)]), sub(.monthly, now.addingTimeInterval(days(5)), auto: false), "R: no status for E's product → the first known one")
    checkEqual(resolve([activeYearly, revokedYearly], []), sub(.yearly, future), "a revoked copy beside a valid one does not matter")
    // dedup and the latestTransaction merge
    checkEqual(resolve([], [ren(yearlyID, .subscribed, latest: activeYearly)]), sub(.yearly, future), "R.latestTransaction fills in an empty currentEntitlements (row 10, not 5)")
    checkEqual(resolve([activeYearly], [ren(yearlyID, .subscribed, latest: ent(1, yearlyID, expires: future, revoked: past))]), sub(.yearly, future), "same id: the entitlements side wins over latestTransaction")
    checkEqual(resolve([], [ren(yearlyID, .subscribed, latest: ent(1, yearlyID, expires: future, revoked: past))]), .readOnly(.revoked), "… and without the entitlement the revoked copy counts (row 1)")
    checkEqual(resolve([trialMonthly], [ren(monthlyID, .subscribed, latest: trialMonthly)]), trial(.monthly, now.addingTimeInterval(days(7))), "the same transaction in both places is counted once")
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .subscribed, latest: activeYearly)]), sub(.yearly, future), "a newer latestTransaction outranks an expired entitlement")
    // 11
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .inGracePeriod, grace: future)]), sub(.yearly, future, grace: true), "11: expired entitlement + grace → subscribed(inGrace) until the grace date")
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .inGracePeriod, auto: false, grace: future)]), sub(.yearly, future, auto: false, grace: true), "11: carries R.willAutoRenew")
    // 12
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .inBillingRetryPeriod)]), .readOnly(.billingRetry), "12: expired entitlement + billing retry → billingRetry")
    // 13
    checkEqual(resolve([expiredYearly], []), .readOnly(.expired), "13: expired, renewals known → expired")
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .expired)]), .readOnly(.expired), "13: expired with an expired status → expired")
    checkEqual(resolve([expiredYearly], nil), .readOnly(.unknown), "13: expired, renewals unavailable → unknown (may be in grace)")
    checkEqual(resolve([ent(11, yearlyID, expires: now)], []), .readOnly(.expired), "13: expiring exactly now counts as expired")
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .inGracePeriod, grace: past)]), .readOnly(.expired), "13: grace over → expired")
    checkEqual(resolve([expiredYearly], [ren(yearlyID, .subscribed)]), .readOnly(.expired), "13: an expired entitlement with a bare subscribed status → expired (row 5 needs an empty E)")
    checkEqual(resolve([ent(12, monthlyID, expires: now, intro: true)], []), .readOnly(.expired), "13: a trial expiring exactly now → expired")

    // MARK: AccessCache (§1.3)
    let snapPaid = AccessSnapshot(state: paid, savedAt: now)
    let snapTrial = AccessSnapshot(state: trial(.monthly, now.addingTimeInterval(days(3)), auto: false), savedAt: now)
    let snapReadOnly = AccessSnapshot(state: .readOnly(.revoked), savedAt: now)
    let snapGrace = AccessSnapshot(state: sub(.monthly, future, auto: false, grace: true), savedAt: past)
    checkEqual(AccessCache.decode(AccessCache.encode(snapPaid)), snapPaid, "cache: subscribed round-trips")
    checkEqual(AccessCache.decode(AccessCache.encode(snapTrial)), snapTrial, "cache: trial round-trips")
    checkEqual(AccessCache.decode(AccessCache.encode(snapReadOnly)), snapReadOnly, "cache: readOnly round-trips")
    checkEqual(AccessCache.decode(AccessCache.encode(snapGrace)), snapGrace, "cache: inGrace round-trips")
    let json = String(decoding: AccessCache.encode(snapPaid), as: UTF8.self)
    check(json.contains("\"subscribed\""), "cache: the JSON names the case")
    check(json.contains("\"plan\":\"yearly\""), "cache: the plan is its raw value")
    check(json.contains("\"savedAt\":\"2025-10-09T08:53:20Z\""), "cache: dates are ISO 8601")
    check(json.contains("\"inGrace\":false"), "cache: inGrace is written")
    checkEqual(AccessCache.decode(Data()), nil, "cache: empty data → nil")
    checkEqual(AccessCache.decode(Data("not json".utf8)), nil, "cache: garbage → nil")
    checkEqual(AccessCache.decode(Data("{}".utf8)), nil, "cache: {} → nil")
    checkEqual(AccessCache.decode(Data(#"{"state":{"readOnly":"expired"},"savedAt":1}"#.utf8)), nil, "cache: the wrong shape → nil")
    checkEqual(AccessCache.decode(Data(json.dropLast().utf8)), nil, "cache: a truncated document → nil")

    func launch(_ state: AccessState?, at t: Date) -> AccessState {
        AccessCache.stateForLaunch(cached: state.map { AccessSnapshot(state: $0, savedAt: now) }, now: t)
    }
    checkEqual(AccessCache.offlineRenewalAllowanceDays, 3, "3 days of offline allowance (M5-30)")
    checkEqual(launch(nil, at: now), .readOnly(.unknown), "launch: no cache → unknown")
    checkEqual(launch(paid, at: now), paid, "launch: a current subscription stays")
    checkEqual(launch(trying, at: now), trying, "launch: a current trial stays")
    let autoRenewing = sub(.monthly, now)
    checkEqual(launch(autoRenewing, at: now), autoRenewing, "launch: auto-renewing, until == now → still usable (allowance)")
    checkEqual(launch(autoRenewing, at: now.addingTimeInterval(days(2))), autoRenewing, "launch: until + 2 days → still usable")
    checkEqual(launch(autoRenewing, at: now.addingTimeInterval(days(3)) - 1), autoRenewing, "launch: 1 s before until + 3 days → still usable")
    checkEqual(launch(autoRenewing, at: now.addingTimeInterval(days(3))), .readOnly(.expired), "launch: until + 3 days → expired")
    checkEqual(launch(sub(.monthly, now, auto: false), at: now), .readOnly(.expired), "launch: cancelled and past → expired at once (no allowance)")
    checkEqual(launch(sub(.monthly, now, auto: false), at: now - 1), sub(.monthly, now, auto: false), "launch: cancelled, 1 s before the end → stays")
    checkEqual(launch(sub(.monthly, now, grace: true), at: now), .readOnly(.billingRetry), "launch: grace over → billingRetry")
    checkEqual(launch(sub(.monthly, now, grace: true), at: now.addingTimeInterval(days(1))), .readOnly(.billingRetry), "launch: grace over, no allowance even with willAutoRenew")
    checkEqual(launch(sub(.monthly, future, grace: true), at: now), sub(.monthly, future, grace: true), "launch: in grace before its end → stays")
    let autoTrial = trial(.yearly, now)
    checkEqual(launch(autoTrial, at: now.addingTimeInterval(days(2))), autoTrial, "launch: a trial about to convert gets the allowance too")
    checkEqual(launch(autoTrial, at: now.addingTimeInterval(days(3))), .readOnly(.expired), "launch: … until + 3 days → expired")
    checkEqual(launch(trial(.yearly, now, auto: false), at: now), .readOnly(.expired), "launch: a cancelled trial past its end → expired")
    for reason in reasons {
        checkEqual(launch(.readOnly(reason), at: now), .readOnly(reason), "launch: readOnly(\(reason.rawValue)) stays")
    }

    // MARK: AccessPolicy.reconcile — §1.3 rows a–g
    func reconcile(_ live: AccessState, _ cached: AccessState?, reachable: Bool) -> AccessState {
        AccessPolicy.reconcile(live: live, cached: cached.map { AccessSnapshot(state: $0, savedAt: now) }, storeReachable: reachable, now: now)
    }
    checkEqual(reconcile(.readOnly(.expired), paid, reachable: true), .readOnly(.expired), "a: reachable → live, even against a valid cache")
    checkEqual(reconcile(paid, nil, reachable: true), paid, "a: reachable → live")
    checkEqual(reconcile(.readOnly(.notSubscribed), paid, reachable: true), .readOnly(.notSubscribed), "a: reachable, live not subscribed → live")
    checkEqual(reconcile(paid, .readOnly(.expired), reachable: false), paid, "b: unreachable, live can edit → live")
    checkEqual(reconcile(trying, nil, reachable: false), trying, "b: unreachable, live trial → live")
    checkEqual(reconcile(.readOnly(.revoked), paid, reachable: false), .readOnly(.revoked), "c: unreachable, live revoked → live (the cache does not undo a refund)")
    checkEqual(reconcile(.readOnly(.notSubscribed), paid, reachable: false), paid, "d: unreachable, cache valid, live not subscribed → cache")
    checkEqual(reconcile(.readOnly(.expired), sub(.monthly, future, grace: true), reachable: false), sub(.monthly, future, grace: true), "d: unreachable, live expired, cache in grace → cache")
    checkEqual(reconcile(.readOnly(.unknown), paid, reachable: false), paid, "d: unreachable, live unknown → cache")
    checkEqual(reconcile(.readOnly(.billingRetry), trying, reachable: false), trying, "d: unreachable, live billing retry, cache trial → cache")
    let justLapsed = sub(.yearly, past)
    checkEqual(reconcile(.readOnly(.notSubscribed), justLapsed, reachable: false), justLapsed, "d: the 3-day allowance applies through reconcile")
    checkEqual(reconcile(.readOnly(.notSubscribed), .readOnly(.revoked), reachable: false), .readOnly(.revoked), "e: unreachable, cache revoked, live not subscribed → revoked")
    checkEqual(reconcile(.readOnly(.unknown), .readOnly(.expired), reachable: false), .readOnly(.expired), "e: unreachable, cache expired, live unknown → expired")
    checkEqual(reconcile(.readOnly(.unknown), sub(.monthly, past, auto: false), reachable: false), .readOnly(.expired), "e: a lapsed cancelled cache reads as expired")
    checkEqual(reconcile(.readOnly(.notSubscribed), .readOnly(.billingRetry), reachable: false), .readOnly(.billingRetry), "e: keeps the cache's reason")
    checkEqual(reconcile(.readOnly(.notSubscribed), nil, reachable: false), .readOnly(.unknown), "f: unreachable, no cache, live not subscribed → unknown")
    checkEqual(reconcile(.readOnly(.unknown), nil, reachable: false), .readOnly(.unknown), "f: unreachable, no cache, live unknown → unknown")
    checkEqual(reconcile(.readOnly(.expired), nil, reachable: false), .readOnly(.unknown), "f: unreachable, no cache, live expired → unknown")
    checkEqual(reconcile(.readOnly(.billingRetry), nil, reachable: false), .readOnly(.unknown), "f: unreachable, no cache, live billing retry → unknown")
    checkEqual(reconcile(.readOnly(.expired), sub(.monthly, past, auto: false), reachable: false), .readOnly(.expired), "g: unreachable, cache lapsed, live expired → live")
    checkEqual(reconcile(.readOnly(.billingRetry), .readOnly(.expired), reachable: false), .readOnly(.billingRetry), "g: unreachable, live billing retry, cache read only → live")
    checkEqual(reconcile(.readOnly(.expired), .readOnly(.revoked), reachable: false), .readOnly(.expired), "g: live expired over a revoked cache → live")

    // MARK: PlanText (§1.5)
    checkEqual(PlanText.name(.monthly), "月額", "name: monthly")
    checkEqual(PlanText.name(.yearly), "年額", "name: yearly")
    checkEqual(PlanText.perPeriod(.monthly), "/月", "perPeriod: monthly")
    checkEqual(PlanText.perPeriod(.yearly), "/年", "perPeriod: yearly")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 2400), 4, "savings: 300 / 2400 → 4 months (0-1)")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 3600), 0, "savings: no discount → 0")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 4000), 0, "savings: dearer than 12 months → 0")
    checkEqual(PlanText.savingsMonths(monthly: 0, yearly: 2400), 0, "savings: monthly 0 → 0")
    checkEqual(PlanText.savingsMonths(monthly: -300, yearly: 2400), 0, "savings: negative monthly → 0")
    checkEqual(PlanText.savingsMonths(monthly: 250, yearly: 2000), 4, "savings: 250 / 2000 → 4")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 2300), 4, "savings: 300 / 2300 → 4 (M5-7)")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 2500), 3, "savings: 300 / 2500 → 3 (M5-7)")
    checkEqual(PlanText.savingsMonths(monthly: 300, yearly: 300), 11, "savings: a yearly price equal to one month → 11")
    checkEqual(PlanText.savingsMonths(monthly: ProductIDs.contractPrice[.monthly]!, yearly: ProductIDs.contractPrice[.yearly]!), 4, "savings: from the contract prices")
    checkEqual(PlanText.savingsText(months: 4), "4 か月分お得", "savingsText(4)")
    checkEqual(PlanText.savingsText(months: 3), "3 か月分お得", "savingsText(3)")
    checkEqual(PlanText.savingsText(months: 0), nil, "savingsText(0) → nil")
    checkEqual(PlanText.savingsText(months: -1), nil, "savingsText(-1) → nil")
    checkEqual(PlanText.savingsText(months: PlanText.savingsMonths(monthly: 300, yearly: 2400)), PlanText.yearlyBadge, "the computed text equals the fixed badge")
    checkEqual(PlanText.perMonth(yearly: 2400), 200, "perMonth(2400) → 200")
    checkEqual(PlanText.perMonth(yearly: 2300), 192, "perMonth(2300) → 192")
    checkEqual(PlanText.perMonth(yearly: 2500), 208, "perMonth(2500) → 208")
    checkEqual(PlanText.perMonth(yearly: 0), 0, "perMonth(0) → 0")
    checkEqual(PlanText.statusTitle(paid), "年額・有効", "statusTitle: yearly subscribed")
    checkEqual(PlanText.statusTitle(sub(.monthly, future)), "月額・有効", "statusTitle: monthly subscribed")
    checkEqual(PlanText.statusTitle(sub(.yearly, future, grace: true)), "年額・請求に問題（猶予中）", "statusTitle: in grace")
    checkEqual(PlanText.statusTitle(sub(.monthly, future, auto: false)), "月額・有効", "statusTitle: cancelled but current is still 有効")
    checkEqual(PlanText.statusTitle(trying), "月額・試用中", "statusTitle: monthly trial")
    checkEqual(PlanText.statusTitle(trial(.yearly, future, auto: false)), "年額・試用中", "statusTitle: yearly trial")
    checkEqual(PlanText.statusTitle(.readOnly(.notSubscribed)), "未購入（閲覧専用）", "statusTitle: notSubscribed")
    checkEqual(PlanText.statusTitle(.readOnly(.expired)), "期限切れ（閲覧専用）", "statusTitle: expired")
    checkEqual(PlanText.statusTitle(.readOnly(.billingRetry)), "お支払いに問題（閲覧専用）", "statusTitle: billingRetry")
    checkEqual(PlanText.statusTitle(.readOnly(.revoked)), "返金済み（閲覧専用）", "statusTitle: revoked")
    checkEqual(PlanText.statusTitle(.readOnly(.unknown)), "確認中（閲覧専用）", "statusTitle: unknown")
    checkEqual(PlanText.dateLabel(sub(.yearly, future)), "次回更新", "dateLabel: auto-renewing")
    checkEqual(PlanText.dateLabel(sub(.yearly, future, auto: false)), "有効期限", "dateLabel: cancelled")
    checkEqual(PlanText.dateLabel(sub(.yearly, future, grace: true)), "猶予の期限", "dateLabel: in grace")
    checkEqual(PlanText.dateLabel(sub(.yearly, future, auto: false, grace: true)), "猶予の期限", "dateLabel: inGrace wins over willAutoRenew false")
    checkEqual(PlanText.dateLabel(trial(.monthly, future)), "試用の終了（有料に移行）", "dateLabel: trial converting")
    checkEqual(PlanText.dateLabel(trial(.monthly, future, auto: false)), "試用の終了", "dateLabel: trial cancelled")
    for reason in reasons {
        checkEqual(PlanText.dateLabel(.readOnly(reason)), nil, "dateLabel: readOnly(\(reason.rawValue)) → nil")
    }
    checkEqual(PlanText.readOnlyNote(.notSubscribed), "まだ購読していません。", "readOnlyNote: notSubscribed")
    checkEqual(PlanText.readOnlyNote(.expired), "サブスクリプションの期限が切れています。", "readOnlyNote: expired")
    checkEqual(PlanText.readOnlyNote(.billingRetry), "お支払いに問題があります。「設定」›「Apple Account」›「お支払いと配送先」でお支払い方法を確認してください。", "readOnlyNote: billingRetry")
    check(PlanText.readOnlyNote(.billingRetry).contains(PlanText.paymentPath), "readOnlyNote: billingRetry names the payment path")
    checkEqual(PlanText.readOnlyNote(.revoked), "購入が返金または取り消されました。", "readOnlyNote: revoked")
    checkEqual(PlanText.readOnlyNote(.unknown), "購入の状態を確認できていません。インターネットにつながる所でアプリを開き直すと、もう一度確認します。", "readOnlyNote: unknown")
    checkEqual(PlanText.yearlyBadge, "4 か月分お得", "yearlyBadge")
    checkEqual(PlanText.readOnlyBadge, "閲覧専用", "readOnlyBadge")
    checkEqual(PlanText.cancelPath, "「設定」›「Apple Account」›「サブスクリプション」", "cancelPath (0-6)")
    checkEqual(PlanText.paymentPath, "「設定」›「Apple Account」›「お支払いと配送先」", "paymentPath")
    check(!PlanText.cancelPath.contains("Apple ID"), "the in-app path has no iPadOS 17 parenthesis (M5-29)")

    // MARK: LegalLinks (§1.5, D5)
    checkEqual(LegalLinks.base.absoluteString, "https://syfan0-star.github.io/tegaki-calendar/app/", "base URL (app/, not ios/: 0-2)")
    checkEqual(LegalLinks.terms.absoluteString, "https://syfan0-star.github.io/tegaki-calendar/app/terms.html", "terms URL")
    checkEqual(LegalLinks.privacy.absoluteString, "https://syfan0-star.github.io/tegaki-calendar/app/privacy.html", "privacy URL")
    checkEqual(LegalLinks.support.absoluteString, "https://syfan0-star.github.io/tegaki-calendar/app/support.html", "support URL")
    checkEqual(LegalLinks.appleEULA.absoluteString, "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/", "Apple standard EULA URL (M5-8)")
    checkEqual(LegalLinks.appleEULATitle, "使用許諾契約（Apple 標準 EULA）", "Apple EULA title")
    checkEqual(LegalLinks.supportEmail, "syfan0@gmail.com", "support email (M5-1)")
    check([LegalLinks.terms, LegalLinks.privacy, LegalLinks.support].allSatisfy { $0.scheme == "https" }, "every public page is https")
}

// MARK: - App export (M6_CONTRACT §1.1–§1.3, §1.5, §7.1)

section("app export (M6)")

/// `AppExport.parse(json:)`'s error, nil when it parses.
func appParseError(_ json: JSONValue) -> WebImport.ParseError? {
    do {
        _ = try AppExport.parse(json: json)
        return nil
    } catch let e as WebImport.ParseError {
        return e
    } catch {
        return nil
    }
}

/// `InkImport.parse`'s error for `text`, nil when it parses.
func importError(_ text: String) -> WebImport.ParseError? {
    do {
        _ = try InkImport.parse(Data(text.utf8))
        return nil
    } catch let e as WebImport.ParseError {
        return e
    } catch {
        return nil
    }
}

do {
    let jst = TimeZone(identifier: "Asia/Tokyo")!
    let utc = TimeZone(identifier: "UTC")!
    var utcCalendar = Calendar(identifier: .gregorian)
    utcCalendar.timeZone = utc
    func utcDate(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ mi: Int) -> Date {
        var c = DateComponents()
        c.year = y
        c.month = m
        c.day = d
        c.hour = h
        c.minute = mi
        return utcCalendar.date(from: c)!
    }
    func text(_ data: Data) -> String { String(decoding: data, as: UTF8.self) }
    /// `topLevelMembers` as key → the member's text.
    func members(_ s: String) -> [String: String]? {
        let data = Data(s.utf8)
        return InkImport.topLevelMembers(data)?.mapValues { String(decoding: data[$0], as: UTF8.self) }
    }
    /// `arrayElements` of the whole text as element texts.
    func elements(_ s: String) -> [String]? {
        let data = Data(s.utf8)
        return InkImport.arrayElements(data, in: data.startIndex..<data.endIndex)?.map { String(decoding: data[$0], as: UTF8.self) }
    }

    // The sample pages: a month page with a pen, a marker, a tombstone, unknown items; a week page
    // written before M4b (band cells, migrated on the way in and out); a day page with tombstones only.
    var month = InkPage.empty(pageId: "m1-2026-10")
    month.add(stroke("a", points: [point(10, 20), point(30.06, 40.04, dt: 16)]))
    month.add(stroke("b", cell: .memo, tool: .marker, color: "#FDE047", t: 7, dev: nil, points: [point(0, 100, size: 18), point(5, 120, dt: 16, size: 18)]))
    month.remove(ids: ["c"], at: 1_760_150_500_000)
    month.unknown["future"] = .object(["a": .array([.number(1), .number(2.5), .string("x"), .null, .bool(true)])])
    month.unknownStrokes["u"] = .object(["id": .string("u"), "cell": .string("memo"), "tool": .string("crayon"), "pts": .array([.number(1), .number(2)]), "wax": .bool(true)])
    var oldWeek = InkPage.empty(pageId: "w-2026-10-05")
    oldWeek.add(stroke("w1", cell: .allDay(day(2026, 10, 7)), points: [point(12, 40), point(17, 43, dt: 16)]))
    oldWeek.add(stroke("w2", cell: .grid, points: [point(300, 500)]))
    let week = BandMigration.migrate(oldWeek)
    var dayPage = InkPage.empty(pageId: "d-2026-10-07")
    dayPage.remove(ids: ["zz"], at: 1_760_000_000_500)
    let one = AppExport.Document(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)", pages: [month])
    let three = AppExport.Document(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)", pages: [dayPage, month, week])
    let none = AppExport.Document(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)", pages: [])

    // MARK: Constants and exportedAt (§1.1)
    checkEqual(AppExport.format, "tegaki-app-export", "format")
    checkEqual(AppExport.supportedVersion, 1, "supportedVersion")
    checkEqual(AppExport.pageSeparator, ",\n", "pageSeparator")
    checkEqual(AppExport.footer, "\n  ],\n  \"v\": 1\n}\n", "footer")
    checkEqual(AppExport.exportedAtText(date(2026, 10, 17, 21, 3), timeZone: jst), "2026-10-17T21:03:00+09:00", "exportedAtText: JST with its offset")
    checkEqual(AppExport.exportedAtText(date(2026, 10, 17, 21, 3), timeZone: utc), "2026-10-17T12:03:00Z", "exportedAtText: UTC ends in Z")
    checkEqual(AppExport.exportedAtText(date(2026, 10, 17, 21, 3), timeZone: TimeZone(identifier: "America/New_York")!), "2026-10-17T08:03:00-04:00", "exportedAtText: a negative offset")
    checkEqual(AppExport.exportedAtText(Date(timeIntervalSince1970: 1_760_000_000.7), timeZone: utc), "2025-10-09T08:53:20Z", "exportedAtText: to the second")

    // MARK: isWorthExporting
    check(!AppExport.isWorthExporting(InkPage.empty(pageId: "m1-2026-10")), "an empty page is not worth exporting")
    check(AppExport.isWorthExporting(month), "a page with strokes is")
    check(AppExport.isWorthExporting(dayPage), "a page with only tombstones is (M6-6)")
    check(AppExport.isWorthExporting(InkPage(pageId: "m1-2026-10", unknownStrokes: ["u": .object(["id": .string("u")])])), "a page with only unknown strokes is")
    check(!AppExport.isWorthExporting(InkPage(pageId: "m1-2026-10", updatedAt: 5, unknown: ["future": .bool(true)])), "unknown top-level keys alone are not")
    do {
        var erased = month
        erased.remove(ids: ["a", "b", "u"], at: 1_760_150_600_000)
        check(AppExport.isWorthExporting(erased), "a page whose strokes were all erased keeps its tombstones and is")
        checkEqual(erased.liveStrokeCount, 0, "(no live stroke left)")
    }

    // MARK: jsonValue (the 5 keys)
    do {
        let json = AppExport.jsonValue(three)
        checkEqual(json.objectValue?.keys.sorted(), ["app", "exportedAt", "format", "pages", "v"], "jsonValue has the 5 keys")
        checkEqual(json["format"], .string("tegaki-app-export"), "jsonValue format")
        checkEqual(json["v"], .number(1), "jsonValue v")
        checkEqual(json["exportedAt"], .string("2026-10-17T21:03:00+09:00"), "jsonValue exportedAt")
        checkEqual(json["app"], .string("ios/1.0 (12)"), "jsonValue app")
        checkEqual(json["pages"]?.arrayValue?.count, 3, "jsonValue pages count")
        checkEqual(json["pages"]?.arrayValue?[1], month.jsonValue, "pages[i] is InkPage.jsonValue itself")
        checkEqual(json["pages"]?.arrayValue?[0], dayPage.jsonValue, "a tombstone-only page is written")
        checkEqual(AppExport.jsonValue(none)["pages"], .array([]), "no pages → an empty array")
    }

    // MARK: encode, header, pageText, footer (§1.1 流し書き)
    do {
        let encoded = text(AppExport.encode(three))
        check(encoded.hasPrefix("{\n  \"app\": "), "encode starts with {\\n  \"app\": ")
        check(encoded.hasSuffix("  \"v\": 1\n}\n"), "encode ends with   \"v\": 1\\n}\\n")
        check(encoded.hasPrefix("{\n  \"app\": \"ios/1.0 (12)\",\n  \"exportedAt\": \"2026-10-17T21:03:00+09:00\",\n  \"format\": \"tegaki-app-export\",\n  \"pages\": [\n    {\n"), "encode: the header lines then the first page at 4 spaces")
        checkEqual(AppExport.header(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)"), "{\n  \"app\": \"ios/1.0 (12)\",\n  \"exportedAt\": \"2026-10-17T21:03:00+09:00\",\n  \"format\": \"tegaki-app-export\",\n  \"pages\": [\n", "header text")
        checkEqual(AppExport.header(exportedAt: "a\"b", app: "c\\d"), "{\n  \"app\": \"c\\\\d\",\n  \"exportedAt\": \"a\\\"b\",\n  \"format\": \"tegaki-app-export\",\n  \"pages\": [\n", "header escapes its strings")
        func streamed(_ document: AppExport.Document) -> Data {
            Data((AppExport.header(exportedAt: document.exportedAt, app: document.app) + document.pages.map(AppExport.pageText).joined(separator: AppExport.pageSeparator) + AppExport.footer).utf8)
        }
        checkEqual(streamed(one), AppExport.encode(one), "header + pageText + footer == encode (1 page)")
        checkEqual(streamed(three), AppExport.encode(three), "header + pageText + footer == encode (3 pages)")
        checkEqual(streamed(none), AppExport.encode(none), "header + footer == encode (0 pages)")
        checkEqual(AppExport.encode(one), Data((AppExport.jsonValue(one).serialized(pretty: true) + "\n").utf8), "encode == the pretty tree + newline (1 page)")
        checkEqual(AppExport.encode(three), Data((AppExport.jsonValue(three).serialized(pretty: true) + "\n").utf8), "encode == the pretty tree + newline (3 pages)")
        checkEqual(try AppExport.parse(json: try JSONValue.parse(AppExport.encode(three))), three, "encode parses back to the same document (3 pages)")
        checkEqual(try AppExport.parse(json: try JSONValue.parse(AppExport.encode(one))), one, "encode parses back (1 page)")
        checkEqual(try AppExport.parse(json: try JSONValue.parse(AppExport.encode(none))), none, "encode parses back (0 pages: the opened array is valid JSON)")
        checkEqual(try AppExport.parse(json: try JSONValue.parse(AppExport.jsonValue(three).serializedData())), three, "the compact tree parses back too")
        let pageText = AppExport.pageText(month)
        check(pageText.hasPrefix("    {\n"), "pageText starts with 4 spaces and {")
        check(pageText.hasSuffix("\n    }"), "pageText ends with } at 4 spaces, no newline")
        check(pageText.split(separator: "\n", omittingEmptySubsequences: false).allSatisfy { $0.hasPrefix("    ") }, "every line of pageText is indented 4 spaces")
        checkEqual(pageText, """
            {
              "deleted": {
                "c": 1760150500000
              },
              "future": {
                "a": [
                  1,
                  2.5,
                  "x",
                  null,
                  true
                ]
              },
              "pageId": "m1-2026-10",
              "strokes": {
                "a": {
                  "cell": "2026-10-04",
                  "color": "#1f2937",
                  "dev": "ipad-1",
                  "id": "a",
                  "pts": [10, 20, 0, 3.5, 3.5, 1, 0.5, 1.571, 0.785, 30.1, 40, 16, 3.5, 3.5, 1, 0.5, 1.571, 0.785],
                  "t": 1760150400123,
                  "tool": "pen"
                },
                "b": {
                  "cell": "memo",
                  "color": "#fde047",
                  "id": "b",
                  "pts": [0, 100, 0, 18, 18, 1, 0.5, 1.571, 0.785, 5, 120, 16, 18, 18, 1, 0.5, 1.571, 0.785],
                  "t": 7,
                  "tool": "marker"
                },
                "u": {
                  "cell": "memo",
                  "id": "u",
                  "pts": [1, 2],
                  "tool": "crayon",
                  "wax": true
                }
              },
              "updatedAt": 1760150500000,
              "v": 1
            }
        """, "pageText of the month page, line by line")
        checkEqual(AppExport.pageText(dayPage), "    {\n      \"deleted\": {\n        \"zz\": 1760000000500\n      },\n      \"pageId\": \"d-2026-10-07\",\n      \"strokes\": {},\n      \"updatedAt\": 1760000000500,\n      \"v\": 1\n    }", "pageText of a tombstone-only page: empty strokes are {}")
        // Round trip of a page's text.
        for page in [month, week, dayPage] {
            checkEqual(InkPage(json: try JSONValue.parse(Data(AppExport.pageText(page).utf8))), page, "pageText round-trips \(page.pageId)")
            checkEqual(AppExport.parsePage(try JSONValue.parse(Data(AppExport.pageText(page).utf8))), page, "parsePage of pageText is the page \(page.pageId)")
        }
        checkEqual(InkPage(json: try JSONValue.parse(Data(AppExport.pageText(month).utf8))).unknownStrokes["u"], month.unknownStrokes["u"], "unknown strokes come back")
        checkEqual(InkPage(json: try JSONValue.parse(Data(AppExport.pageText(month).utf8))).unknown["future"], month.unknown["future"], "unknown keys come back")
        checkEqual(InkPage(json: try JSONValue.parse(Data(AppExport.pageText(month).utf8))).strokes["b"]?.dev, nil, "a stroke without dev stays without")
        checkEqual(InkPage(json: try JSONValue.parse(Data(AppExport.pageText(month).utf8))).strokes["a"]?.dev, "ipad-1", "dev is kept (§1.1)")
    } catch {
        check(false, "app export encode threw: \(error)")
    }

    // MARK: serialized(pretty:) rules (§1.3) and the compact form (unchanged)
    do {
        let value: JSONValue = .object(["b": .array([.number(1), .number(2.5), .number(-0.0), .number(1e21)]), "a": .object([:]), "c": .array([.string("x"), .number(1), .null]), "d": .array([]), "e": .object(["f": .object(["g": .array([.array([.number(1)]), .object([:])])])]), "s": .string("a\"b\\c\n\u{1}"), "n": .null, "t": .bool(false)])
        checkEqual(value.serialized(pretty: true), """
        {
          "a": {},
          "b": [1, 2.5, 0, 1e+21],
          "c": [
            "x",
            1,
            null
          ],
          "d": [],
          "e": {
            "f": {
              "g": [
                [1],
                {}
              ]
            }
          },
          "n": null,
          "s": "a\\"b\\\\c\\n\\u0001",
          "t": false
        }
        """, "pretty: one key per line, number arrays on one line, {} and [] for empty, nested indentation")
        checkEqual(JSONValue.object(["n": .number(.nan)]).serialized(pretty: true), "{\n  \"n\": null\n}", "pretty: a non-finite number is null")
        checkEqual(JSONValue.array([.number(1), .number(2), .number(3)]).serialized(pretty: true), "[1, 2, 3]", "pretty: a number array is one line with \", \"")
        checkEqual(JSONValue.array([.number(3), .number(0.1), .number(.infinity)]).serialized(pretty: true), "[3, 0.1, null]", "pretty: numbers use format(_:) (3, 0.1, non-finite → null)")
        checkEqual(JSONValue.array([]).serialized(pretty: true), "[]", "pretty: empty array")
        checkEqual(JSONValue.object([:]).serialized(pretty: true), "{}", "pretty: empty object")
        checkEqual(JSONValue.array([.number(1), .string("x")]).serialized(pretty: true), "[\n  1,\n  \"x\"\n]", "pretty: a mixed array is one element per line")
        checkEqual(JSONValue.array([.array([.number(1)])]).serialized(pretty: true), "[\n  [1]\n]", "pretty: an array of arrays is one element per line")
        checkEqual(JSONValue.object(["k": .number(1)]).serialized(pretty: true), "{\n  \"k\": 1\n}", "pretty: a one-key object")
        checkEqual(JSONValue.object(["k": .object(["m": .number(1)])]).serialized(pretty: true, indent: 4), "{\n      \"k\": {\n        \"m\": 1\n      }\n    }", "pretty: indent 4 puts the inner lines at 6 / 8 spaces and the closer at 4")
        checkEqual(JSONValue.array([.array([.number(1)]), .string("x")]).serialized(pretty: true, indent: 2), "[\n    [1],\n    \"x\"\n  ]", "pretty: indent 2 for a mixed array")
        checkEqual(JSONValue.string("x").serialized(pretty: true), "\"x\"", "pretty: a string")
        checkEqual(JSONValue.null.serialized(pretty: true), "null", "pretty: null")
        checkEqual(JSONValue.bool(true).serialized(pretty: true), "true", "pretty: true")
        checkEqual(JSONValue.number(3).serialized(pretty: true), "3", "pretty: 3 not 3.0")
        checkEqual(try JSONValue.parse(Data(value.serialized(pretty: true).utf8)), value, "pretty text parses back to the same tree")
        // The compact form is exactly what M2–M5 fixed.
        checkEqual(value.serialized(), "{\"a\":{},\"b\":[1,2.5,0,1e+21],\"c\":[\"x\",1,null],\"d\":[],\"e\":{\"f\":{\"g\":[[1],{}]}},\"n\":null,\"s\":\"a\\\"b\\\\c\\n\\u0001\",\"t\":false}", "compact serialized() is unchanged")
        checkEqual(JSONValue.object(["b": .array([.number(1), .number(2.5), .number(-0.0), .number(1e21), .string("a\"b\\c\n\u{1}"), .null, .bool(false)]), "a": .object([:])]).serialized(), "{\"a\":{},\"b\":[1,2.5,0,1e+21,\"a\\\"b\\\\c\\n\\u0001\",null,false]}", "compact: the M2 fixed string")
        checkEqual(value.serialized(pretty: false), value.serialized(), "pretty: false is the compact form")
        checkEqual(value.serialized(pretty: false, indent: 4), value.serialized(), "indent is ignored in the compact form")
        checkEqual(value.serializedData(), Data(value.serialized().utf8), "serializedData() is the compact bytes")
        checkEqual(value.serializedData(pretty: true), Data(value.serialized(pretty: true).utf8), "serializedData(pretty: true) is the pretty bytes")
        let stored = text(try InkPageCodec.encode(month))
        checkEqual(stored, month.jsonValue.serialized(), "InkPageCodec.encode is still the compact form")
        check(stored.hasPrefix("{\"deleted\":{\"c\":1760150500000},\"future\":{\"a\":[1,2.5,\"x\",null,true]},\"pageId\":\"m1-2026-10\",\"strokes\":{\"a\":{\"cell\":\"2026-10-04\",\"color\":\"#1f2937\",\"dev\":\"ipad-1\",\"id\":\"a\",\"pts\":[10,20,0,3.5,3.5,1,0.5,1.571,0.785,"), "the stored page bytes are unchanged (M2 shape)")
        check(!stored.contains("\n"), "the stored page has no newline")
    } catch {
        check(false, "pretty JSON threw: \(error)")
    }

    // MARK: parse(json:) and parsePage (§1.2)
    do {
        func json(_ s: String) throws -> JSONValue { try JSONValue.parse(Data(s.utf8)) }
        checkEqual(appParseError(try json(#"[1, 2]"#)), .notAnExport, "parse(json:): an array → notAnExport")
        checkEqual(appParseError(try json(#""tegaki-app-export""#)), .notAnExport, "parse(json:): a bare string → notAnExport")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-web-export", "v": 1, "pages": [] }"#)), .notAnExport, "parse(json:): the web format → notAnExport")
        checkEqual(appParseError(try json(#"{ "v": 1, "pages": [] }"#)), .notAnExport, "parse(json:): no format → notAnExport")
        checkEqual(appParseError(try json(#"{ "format": 1, "pages": [] }"#)), .notAnExport, "parse(json:): a non-string format → notAnExport")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export", "v": 2, "pages": [] }"#)), .unsupportedVersion(2), "parse(json:): v 2 → unsupportedVersion(2)")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export", "v": 7 }"#)), .unsupportedVersion(7), "parse(json:): v 7 → unsupportedVersion(7)")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export", "v": 1.4 }"#)), nil, "parse(json:): v 1.4 rounds to 1")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export", "v": "x" }"#)), nil, "parse(json:): an unusable v counts as 1")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export", "pages": "x" }"#)), .notAnExport, "parse(json:): pages that is not an array → notAnExport")
        checkEqual(appParseError(try json(#"{ "format": "tegaki-app-export" }"#)), nil, "parse(json:): no v and no pages is fine")
        checkEqual(try AppExport.parse(json: try json(#"{ "format": "tegaki-app-export" }"#)), AppExport.Document(exportedAt: "", app: "", pages: []), "parse(json:): missing exportedAt / app read as \"\", no pages")
        checkEqual(try AppExport.parse(json: try json(#"{ "format": "tegaki-app-export", "exportedAt": 5, "app": null, "pages": [] }"#)), AppExport.Document(exportedAt: "", app: "", pages: []), "parse(json:): non-string exportedAt / app read as \"\"")
        checkEqual(try AppExport.parse(json: try json(#"{ "format": "tegaki-app-export", "v": 1, "exportedAt": "2026-10-17T21:03:00+09:00", "app": "ios/1.0 (12)", "pages": [1, "x", null, [], { "strokes": {} }, { "pageId": "" }] }"#)), AppExport.Document(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)", pages: []), "parse(json:): elements that are not objects or have no pageId are dropped")
        let long = String(repeating: "x", count: 257)
        let max = String(repeating: "x", count: 256)
        checkEqual(try AppExport.parse(json: try json(#"{ "format": "tegaki-app-export", "pages": [{ "pageId": "\#(long)" }, { "pageId": "\#(max)" }] }"#)).pages.map(\.pageId), [max], "parse(json:): a 257-character pageId is dropped, 256 is kept")
        let parsed = try AppExport.parse(json: AppExport.jsonValue(three))
        checkEqual(parsed, three, "parse(json:) of jsonValue is the document")
        checkEqual(parsed.pages.map(\.pageId), ["d-2026-10-07", "m1-2026-10", "w-2026-10-05"], "parse(json:) keeps document order")
        checkEqual(parsed.pages[1].strokes["a"], month.strokes["a"], "a pen stroke survives")
        checkEqual(parsed.pages[1].strokes["b"], month.strokes["b"], "a marker stroke without dev survives")
        checkEqual(parsed.pages[1].deleted, ["c": 1_760_150_500_000], "tombstones survive")
        checkEqual(parsed.pages[1].unknownStrokes, month.unknownStrokes, "unknown strokes survive")
        checkEqual(parsed.pages[1].unknown, month.unknown, "unknown keys survive")
        // Band migration on the way in (0-7).
        let oldDoc = AppExport.Document(exportedAt: "", app: "", pages: [oldWeek])
        let migrated = try AppExport.parse(json: AppExport.jsonValue(oldDoc))
        checkEqual(migrated.pages.count, 1, "parse(json:) keeps the old week page")
        checkEqual(migrated.pages[0], week, "parse(json:) migrates allday: cells onto the grid")
        checkEqual(migrated.pages[0].strokes["w1"]?.cell, .grid, "the band stroke is on the grid")
        checkClose(migrated.pages[0].strokes["w1"]?.points.first?.x, 12 + 64 + 2 * colW, "its x moved by the column origin", tolerance: 0.11)
        checkEqual(migrated.pages[0].strokes["w2"], oldWeek.strokes["w2"], "a grid stroke is untouched")
        check(!BandMigration.needsMigration(migrated.pages[0]), "nothing left to migrate")
        var oldDay = InkPage.empty(pageId: "d-2026-10-07")
        oldDay.add(stroke("b1", cell: .allDayDay, points: [point(800, 30)]))
        checkEqual(try AppExport.parse(json: AppExport.jsonValue(AppExport.Document(exportedAt: "", app: "", pages: [oldDay]))).pages[0].strokes["b1"]?.cell, .grid, "a day page's allday cell → grid")
        // parsePage alone.
        checkEqual(AppExport.parsePage(.number(1)), nil, "parsePage: not an object → nil")
        checkEqual(AppExport.parsePage(.array([])), nil, "parsePage: an array → nil")
        checkEqual(AppExport.parsePage(.object([:])), nil, "parsePage: no pageId → nil")
        checkEqual(AppExport.parsePage(.object(["pageId": .string("")])), nil, "parsePage: empty pageId → nil")
        checkEqual(AppExport.parsePage(.object(["pageId": .string(long)])), nil, "parsePage: 257-character pageId → nil")
        checkEqual(AppExport.parsePage(.object(["pageId": .string("m1-2026-10")])), InkPage.empty(pageId: "m1-2026-10"), "parsePage: a bare pageId is an empty page")
        checkEqual(AppExport.parsePage(oldWeek.jsonValue), week, "parsePage migrates")
        checkEqual(AppExport.parsePage(month.jsonValue), month, "parsePage reads a month page")
        let elements = AppExport.jsonValue(three)["pages"]?.arrayValue ?? []
        checkEqual(elements.compactMap(AppExport.parsePage), parsed.pages, "parsePage per element == parse(json:).pages")
    } catch {
        check(false, "app export parse threw: \(error)")
    }

    // MARK: InkImport.parse — the two formats (§1.2)
    do {
        let webData = Data(webExportSample.utf8)
        checkEqual(try InkImport.parse(webData), .web(try WebImport.parse(webData)), "InkImport.parse: the web sample → .web, the same document as WebImport.parse")
        checkEqual(try InkImport.parse(Data(webExportExpected.utf8)), .web(try WebImport.parse(Data(webExportExpected.utf8))), "InkImport.parse: web sample 2 → .web")
        checkEqual(try WebImport.parse(json: try JSONValue.parse(webData)), try WebImport.parse(webData), "WebImport.parse(json:) == parse(_ data:)")
        let appData = AppExport.encode(three)
        checkEqual(try InkImport.parse(appData), .app(three, skipped: 0), "InkImport.parse: an app export → .app with nothing skipped")
        checkEqual(try InkImport.parse(AppExport.jsonValue(three).serializedData()), .app(three, skipped: 0), "InkImport.parse: the compact form too")
        checkEqual(try InkImport.parse(AppExport.encode(none)), .app(none, skipped: 0), "InkImport.parse: no pages")
        checkEqual(try InkImport.parse(Data(#"{ "format": "tegaki-app-export" }"#.utf8)), .app(AppExport.Document(exportedAt: "", app: "", pages: []), skipped: 0), "InkImport.parse: a bare app export")
        // Errors, the same type and values as WebImport.parse(_ data:).
        checkEqual(importError(#"{ "format": "something-else", "v": 1, "pages": [] }"#), .notAnExport, "InkImport.parse: another format → notAnExport")
        checkEqual(importError(#"{ "v": 1, "pages": [] }"#), .notAnExport, "InkImport.parse: no format → notAnExport")
        checkEqual(importError(#"{ "format": 7, "pages": [] }"#), .notAnExport, "InkImport.parse: a non-string format → notAnExport")
        checkEqual(importError(#"[1, 2, 3]"#), .notAnExport, "InkImport.parse: an array → notAnExport")
        checkEqual(importError(#""tegaki-app-export""#), .notAnExport, "InkImport.parse: a bare string → notAnExport")
        checkEqual(importError(#"{ "format": "tegaki-web-export", "v": 2, "pages": [] }"#), .unsupportedVersion(2), "InkImport.parse: web v 2 → unsupportedVersion(2)")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": 2, "pages": [] }"#), .unsupportedVersion(2), "InkImport.parse: app v 2 → unsupportedVersion(2)")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": 7 }"#), .unsupportedVersion(7), "InkImport.parse: app v 7 → unsupportedVersion(7)")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": "x" }"#), nil, "InkImport.parse: an unusable v counts as 1")
        checkEqual(importError(#"{ "format": "tegaki-web-export", "v": 1, "pages": ["#), .invalidJSON, "InkImport.parse: truncated → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": 1, "pages": [ { "pageId": "m1-2026-10" "#), .invalidJSON, "InkImport.parse: a truncated app export → invalidJSON")
        checkEqual(importError("not json at all"), .invalidJSON, "InkImport.parse: text → invalidJSON")
        checkEqual(importError(""), .invalidJSON, "InkImport.parse: empty → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": "x" }"#), .notAnExport, "InkImport.parse: pages that is not an array → notAnExport")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": { "a": 1 } }"#), .notAnExport, "InkImport.parse: pages that is an object → notAnExport")
        // Whether a trailing comma is JSON is JSONSerialization's call (it differs between OS versions): the
        // page-by-page read hands such an array to the whole-tree path, so the two agree either way.
        let trailing = Data(#"{ "format": "tegaki-app-export", "v": 1, "pages": [ { "pageId": "m1-2026-10" }, ] }"#.utf8)
        if let wholeJSON = try? JSONValue.parse(trailing) {
            checkEqual(try InkImport.parse(trailing), .app(try AppExport.parse(json: wholeJSON), skipped: 0), "InkImport.parse: a trailing comma JSONSerialization accepts → the same document as the whole-tree read")
        } else {
            checkEqual(importError(String(decoding: trailing, as: UTF8.self)), .invalidJSON, "InkImport.parse: a trailing comma JSONSerialization rejects → invalidJSON")
        }
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": 1, "pages": [ { "pageId": "m1-2026-10" } { "pageId": "y-2026" } ] }"#), .invalidJSON, "InkImport.parse: elements without a comma → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": [ { "pageId": "m1-2026-10", "strokes": { "a": tru } } ] }"#), .invalidJSON, "InkImport.parse: a broken page element → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "v": tru }"#), .invalidJSON, "InkImport.parse: a broken v → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": [], "junk": abc }"#), .invalidJSON, "InkImport.parse: a broken member the reader does not use → invalidJSON (as the whole-tree read)")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": [], "junk": { "a": [1, 2] } }"#), nil, "InkImport.parse: an unknown member that is JSON is ignored")
        // Broken JSON that is not an app export: invalidJSON as WebImport.parse(_ data:), not notAnExport.
        checkEqual(importError(#"{ "v": 1, "junk": abc }"#), .invalidJSON, "InkImport.parse: no format and broken JSON → invalidJSON (the whole-tree read decides)")
        checkEqual(importError(#"{ "format": "foo", "x": abc }"#), .invalidJSON, "InkImport.parse: another format and broken JSON → invalidJSON")
        checkEqual(importError(#"{ "format": 7, "x": abc }"#), .invalidJSON, "InkImport.parse: a non-string format and broken JSON → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": abc }"#), .invalidJSON, "InkImport.parse: pages that is not JSON → invalidJSON")
        checkEqual(importError(#"{ "format": "tegaki-app-export", "pages": null }"#), .notAnExport, "InkImport.parse: pages that is null → notAnExport")
        for s in [#"{ "format": "something-else", "v": 1, "pages": [] }"#, #"{ "v": 1 }"#, #"[1]"#, #""x""#, #"{ "format": "tegaki-web-export", "v": 3 }"#, "{", "", "nope", #"{ "v": 1, "junk": abc }"#, #"{ "format": "foo", "x": abc }"#, #"{ "format": 7, "x": abc }"#] {
            checkEqual(importError(s), webParseError(s), "InkImport.parse and WebImport.parse agree on \(s.isEmpty ? "empty data" : s)")
        }
        // Dropped elements are counted.
        let mixed = #"{ "format": "tegaki-app-export", "v": 1, "exportedAt": "2026-10-17T21:03:00+09:00", "app": "ios/1.0 (12)", "pages": [ 5, { "pageId": "" }, \#(AppExport.pageText(month)), "x", \#(AppExport.pageText(oldWeek)) ] }"#
        let mixedParsed = try InkImport.parse(Data(mixed.utf8))
        checkEqual(mixedParsed, .app(AppExport.Document(exportedAt: "2026-10-17T21:03:00+09:00", app: "ios/1.0 (12)", pages: [month, week]), skipped: 3), "InkImport.parse: 3 unusable elements skipped, the band page migrated")
        if case .app(let doc, let skipped) = mixedParsed {
            checkEqual(doc, try AppExport.parse(json: try JSONValue.parse(Data(mixed.utf8))), "the page-by-page read equals the whole-tree read (with dropped elements)")
            checkEqual(skipped, 5 - doc.pages.count, "skipped = elements − pages")
        } else {
            check(false, "mixed document is .app")
        }
    } catch {
        check(false, "InkImport.parse threw: \(error)")
    }

    // MARK: InkImport.pages (§1.2, 0-12)
    do {
        let webDocument = try WebImport.parse(Data(webExportSample.utf8))
        let conversion = WebImport.convert(webDocument)
        let outcome = InkImport.pages(.web(webDocument))
        checkEqual(outcome.pages, conversion.pages, "pages(.web): the converted pages")
        checkEqual(outcome.pages.count, 4, "pages(.web): 4 pages")
        checkEqual(outcome.skipped, conversion.skipped.count, "pages(.web): skipped = skipped.count")
        checkEqual(outcome.skipped, 2, "pages(.web): 2 skipped (legacy id, no strokes)")
        checkEqual(outcome.pageCount, conversion.pageCount, "pages(.web): pageCount")
        checkEqual(outcome.pageCount, 4, "pages(.web): pageCount 4")
        checkEqual(outcome.isAppExport, false, "pages(.web): not an app export")
        let appOutcome = InkImport.pages(.app(three, skipped: 2))
        checkEqual(appOutcome.pages, three.pages, "pages(.app): the document's pages")
        checkEqual(appOutcome.skipped, 2, "pages(.app): skipped as counted by parse")
        checkEqual(appOutcome.pageCount, 5, "pages(.app): pageCount = pages + skipped")
        checkEqual(appOutcome.isAppExport, true, "pages(.app): an app export")
        checkEqual(InkImport.pages(.app(none, skipped: 0)), InkImport.Outcome(pages: [], skipped: 0, pageCount: 0, isAppExport: true), "pages(.app): nothing")
        checkEqual(InkImport.pages(try InkImport.parse(AppExport.encode(three))), InkImport.Outcome(pages: three.pages, skipped: 0, pageCount: 3, isAppExport: true), "pages(parse(encode)) — the restore path")
        // Restoring is idempotent and tombstones win (SyncEngine merges with InkPage.merge).
        for page in three.pages {
            checkEqual(InkPage.merge(page, page), page, "merge(p, p) == p for \(page.pageId)")
        }
        var local = month
        local.remove(ids: ["a"], at: 1_760_150_600_000)
        checkEqual(InkPage.merge(local, month).liveStrokeIds, ["b"], "a stroke erased after the export does not come back")
    } catch {
        check(false, "InkImport.pages threw: \(error)")
    }

    // MARK: topLevelMembers / arrayElements (0-11)
    checkEqual(members(#"{"a":1,"b":"x","c":[1,2],"d":{"e":[]},"f":null,"g":true}"#), ["a": "1", "b": "\"x\"", "c": "[1,2]", "d": "{\"e\":[]}", "f": "null", "g": "true"], "topLevelMembers: compact object")
    checkEqual(members(" \n{\n  \"a\": 1,\n  \"b\": [\n    1,\n    2\n  ],\n  \"c\": -1.5e3\n}\n"), ["a": "1", "b": "[\n    1,\n    2\n  ]", "c": "-1.5e3"], "topLevelMembers: pretty object (ranges without the surrounding whitespace)")
    checkEqual(members(#"{"s":"a}b]c{d[e","t":"q\"r\\","u":"\\\\","v":"\"{\"","w":"[\\\"]"}"#), ["s": #""a}b]c{d[e""#, "t": #""q\"r\\""#, "u": #""\\\\""#, "v": #""\"{\"""#, "w": #""[\\\"]""#], "topLevelMembers: brackets and escaped quotes inside strings")
    checkEqual(members(#"{"k\"ey":1,"k\\":2,"A":3}"#), ["k\"ey": "1", "k\\": "2", "A": "3"], "topLevelMembers: keys are decoded as JSON strings")
    checkEqual(members(#"{"a":1,"a":2}"#), ["a": "2"], "topLevelMembers: a repeated key keeps the later value")
    checkEqual(members("{}"), [:], "topLevelMembers: empty object")
    checkEqual(members(" { } "), [:], "topLevelMembers: empty object with whitespace")
    checkEqual(members(#"{"p":[{"x":[[1,[2]],{"y":{}}]}],"q":{"r":{"s":[[],{}]}}}"#), ["p": #"[{"x":[[1,[2]],{"y":{}}]}]"#, "q": #"{"r":{"s":[[],{}]}}"#], "topLevelMembers: nested containers")
    checkEqual(members(#"{"a":[],"b":{},"c":""}"#), ["a": "[]", "b": "{}", "c": "\"\""], "topLevelMembers: empty array, object and string")
    checkEqual(members("{\"a\":1}\n\n"), ["a": "1"], "topLevelMembers: trailing newlines are fine")
    checkEqual(members("\u{FEFF}{\"a\":1}"), nil, "topLevelMembers: a byte order mark is not whitespace → nil (the whole-tree path decides)")
    checkEqual(members(#"[1, 2]"#), nil, "topLevelMembers: an array → nil")
    checkEqual(members(#""x""#), nil, "topLevelMembers: a string → nil")
    checkEqual(members("1"), nil, "topLevelMembers: a number → nil")
    checkEqual(members(""), nil, "topLevelMembers: empty → nil")
    checkEqual(members("   "), nil, "topLevelMembers: whitespace → nil")
    checkEqual(members(#"{"a":[1,2}"#), nil, "topLevelMembers: a mismatched bracket → nil")
    checkEqual(members(#"{"a":{"b":1]}"#), nil, "topLevelMembers: a mismatched brace → nil")
    checkEqual(members(#"{"a":1"#), nil, "topLevelMembers: unclosed → nil")
    checkEqual(members(#"{"a":[1,2"#), nil, "topLevelMembers: unclosed array → nil")
    checkEqual(members(#"{"a":"unterminated}"#), nil, "topLevelMembers: an unterminated string → nil")
    checkEqual(members(#"{"a" 1}"#), nil, "topLevelMembers: no colon → nil")
    checkEqual(members(#"{"a":}"#), nil, "topLevelMembers: no value → nil")
    checkEqual(members(#"{"a":,"b":1}"#), nil, "topLevelMembers: a missing value before a comma → nil")
    checkEqual(members(#"{"a":1,}"#), nil, "topLevelMembers: a trailing comma → nil")
    checkEqual(members(#"{,"a":1}"#), nil, "topLevelMembers: a leading comma → nil")
    checkEqual(members(#"{a:1}"#), nil, "topLevelMembers: an unquoted key → nil")
    checkEqual(members(#"{"a":1} x"#), nil, "topLevelMembers: trailing garbage → nil")
    checkEqual(members(#"{"a":1}}"#), nil, "topLevelMembers: an extra closer → nil")
    checkEqual(members(#"{"a":1 "b":2}"#), nil, "topLevelMembers: members without a comma → nil")
    do {
        let data = AppExport.encode(three)
        let found = InkImport.topLevelMembers(data)
        checkEqual(found?.keys.sorted(), ["app", "exportedAt", "format", "pages", "v"], "topLevelMembers of an export: the 5 keys")
        checkEqual(found.flatMap { $0["format"] }.map { String(decoding: data[$0], as: UTF8.self) }, "\"tegaki-app-export\"", "topLevelMembers of an export: format range")
        checkEqual(found.flatMap { $0["v"] }.map { String(decoding: data[$0], as: UTF8.self) }, "1", "topLevelMembers of an export: v range")
        checkEqual(found.flatMap { $0["pages"] }.map { String(decoding: data[$0], as: UTF8.self) }, "[\n" + three.pages.map(AppExport.pageText).joined(separator: ",\n") + "\n  ]", "topLevelMembers of an export: the pages array")
        let pageRanges = found.flatMap { $0["pages"] }.flatMap { InkImport.arrayElements(data, in: $0) }
        checkEqual(pageRanges?.count, 3, "arrayElements of an export: 3 pages")
        checkEqual(pageRanges?.map { String(decoding: data[$0], as: UTF8.self) }, three.pages.map { String(AppExport.pageText($0).dropFirst(4)) }, "arrayElements of an export: each page's text (without the 4-space indent of its first line)")
        // A slice whose startIndex is not 0 works the same (ranges are indices of the data given).
        let padded = Data("xxxx".utf8) + data
        let slice = padded[4...]
        checkEqual(slice.startIndex, 4, "(the slice starts at 4)")
        checkEqual(InkImport.topLevelMembers(slice)?["v"].map { String(decoding: slice[$0], as: UTF8.self) }, "1", "topLevelMembers on a slice: ranges index the slice")
        checkEqual(InkImport.topLevelMembers(slice)?["pages"].flatMap { InkImport.arrayElements(slice, in: $0) }?.count, 3, "arrayElements on a slice")
    }
    checkEqual(elements("[1, 2 ,3]"), ["1", "2", "3"], "arrayElements: numbers with odd spacing")
    checkEqual(elements("[]"), [], "arrayElements: empty")
    checkEqual(elements("[ \n ]"), [], "arrayElements: empty with whitespace")
    checkEqual(elements("  [1]  "), ["1"], "arrayElements: whitespace around the array")
    checkEqual(elements("[\n    {\"a\":1},\n    {\"b\":[1,2]}\n  ]"), ["{\"a\":1}", "{\"b\":[1,2]}"], "arrayElements: pretty objects")
    checkEqual(elements(#"["a]b", "c,d", "e\"]", "\\"]"#), [#""a]b""#, #""c,d""#, #""e\"]""#, #""\\""#], "arrayElements: brackets, commas and escapes inside strings")
    checkEqual(elements(#"[[1,[2,3]],{"x":[]},[],{}]"#), ["[1,[2,3]]", #"{"x":[]}"#, "[]", "{}"], "arrayElements: nested and empty containers")
    checkEqual(elements("[true,false,null,-0.5e-3]"), ["true", "false", "null", "-0.5e-3"], "arrayElements: scalars")
    checkEqual(elements("1"), nil, "arrayElements: a number → nil")
    checkEqual(elements(#"{"a":1}"#), nil, "arrayElements: an object → nil")
    checkEqual(elements(#""x""#), nil, "arrayElements: a string → nil")
    checkEqual(elements(""), nil, "arrayElements: empty data → nil")
    checkEqual(elements("[1,2"), nil, "arrayElements: unclosed → nil")
    checkEqual(elements("[1,2}"), nil, "arrayElements: a mismatched closer → nil")
    checkEqual(elements("[[1]"), nil, "arrayElements: an unclosed inner array → nil")
    checkEqual(elements("[1,]"), nil, "arrayElements: a trailing comma → nil")
    checkEqual(elements("[,1]"), nil, "arrayElements: a leading comma → nil")
    checkEqual(elements("[1,,2]"), nil, "arrayElements: a missing element → nil")
    checkEqual(elements("[1 2]"), nil, "arrayElements: elements without a comma → nil")
    checkEqual(elements("[1] x"), nil, "arrayElements: trailing garbage → nil")
    checkEqual(elements("[\"a]"), nil, "arrayElements: an unterminated string → nil")
    do {
        let data = Data("[1,2]".utf8)
        checkEqual(InkImport.arrayElements(data, in: 0..<6), nil, "arrayElements: a range past the end → nil")
        checkEqual(InkImport.arrayElements(data, in: 0..<5)?.count, 2, "arrayElements: the exact range")
        checkEqual(InkImport.arrayElements(data, in: 1..<4)?.count, nil, "arrayElements: a range that does not start at [ → nil")
    }

    // MARK: Streamed == whole (0-11)
    do {
        for (name, data) in [("pretty", AppExport.encode(three)), ("compact", AppExport.jsonValue(three).serializedData()), ("mixed whitespace", Data(("\n\n" + text(AppExport.encode(three)).replacingOccurrences(of: "\n", with: "\r\n") + "\t\n").utf8))] {
            let streamed = try InkImport.parse(data)
            let whole = try AppExport.parse(json: try JSONValue.parse(data))
            checkEqual(streamed, .app(whole, skipped: 0), "streamed parse == whole parse (\(name))")
            checkEqual(whole, three, "whole parse is the document (\(name))")
        }
    } catch {
        check(false, "streamed parse threw: \(error)")
    }

    // MARK: File names (§1.5)
    checkEqual(AppExport.jsonFileName(exportedAt: date(2026, 10, 17, 23, 30), calendar: tokyo), "てがきカレンダー 手書き 2026-10-17.json", "jsonFileName: JST 2026-10-17 23:30")
    checkEqual(AppExport.jsonFileName(exportedAt: utcDate(2026, 10, 17, 15, 30), calendar: tokyo), "てがきカレンダー 手書き 2026-10-18.json", "jsonFileName: UTC 2026-10-17 15:30 is 10-18 in JST")
    checkEqual(AppExport.jsonFileName(exportedAt: utcDate(2026, 10, 17, 15, 30), calendar: utcCalendar), "てがきカレンダー 手書き 2026-10-17.json", "jsonFileName: the same instant in a UTC calendar is 10-17")
    checkEqual(AppExport.jsonFileName(exportedAt: date(2026, 1, 5, 0, 0), calendar: tokyo), "てがきカレンダー 手書き 2026-01-05.json", "jsonFileName: zero padded")
    checkEqual(AppExport.pdfFileName(kind: .month, focus: day(2026, 10, 7)), "てがきカレンダー 2026年10月 月.pdf", "pdfFileName: month")
    checkEqual(AppExport.pdfFileName(kind: .week, focus: day(2026, 10, 7)), "てがきカレンダー 2026年10月5日〜10月11日 週.pdf", "pdfFileName: week")
    checkEqual(AppExport.pdfFileName(kind: .week, focus: day(2026, 12, 30)), "てがきカレンダー 2026年12月28日〜2027年1月3日 週.pdf", "pdfFileName: a week across the year end")
    checkEqual(AppExport.pdfFileName(kind: .day, focus: day(2026, 10, 7)), "てがきカレンダー 2026年10月7日(水) 日.pdf", "pdfFileName: day")
    checkEqual(AppExport.pdfFileName(kind: .day, focus: day(2026, 11, 3)), "てがきカレンダー 2026年11月3日(火) 文化の日 日.pdf", "pdfFileName: a holiday")
    checkEqual(AppExport.pdfFileName(kind: .year, focus: day(2026, 10, 7)), "てがきカレンダー 2026年 年.pdf", "pdfFileName: year")
    for kind in PageKind.allCases {
        checkEqual(AppExport.pdfFileName(kind: kind, focus: day(2026, 10, 7)), "てがきカレンダー " + PageNavigation.title(kind, focus: day(2026, 10, 7)) + " " + AppExport.kindLabel(kind) + ".pdf", "pdfFileName(\(kind.rawValue)) is the title and the kind label")
    }
    checkEqual(AppExport.kindLabel(.month), "月", "kindLabel month")
    checkEqual(AppExport.kindLabel(.week), "週", "kindLabel week")
    checkEqual(AppExport.kindLabel(.day), "日", "kindLabel day")
    checkEqual(AppExport.kindLabel(.year), "年", "kindLabel year")
    checkEqual(AppExport.safeFileName("a/b:c\\d"), "a-b-c-d", "safeFileName replaces / : \\")
    checkEqual(AppExport.safeFileName("てがきカレンダー 2026年10月 月.pdf"), "てがきカレンダー 2026年10月 月.pdf", "safeFileName keeps a normal name")
    checkEqual(AppExport.safeFileName(""), "", "safeFileName of empty")
    checkEqual(AppExport.safeFileName("〜 ( ) . - _ 日"), "〜 ( ) . - _ 日", "safeFileName keeps the other characters")
    checkEqual(AppExport.safeFileName("//::\\\\"), "------", "safeFileName: every occurrence")
}

// MARK: - 1.1: the growing last cell (M7A_CONTRACT D3, §3.1–§3.6; the same checks run in Tests/LayoutTests)

section("growing paper (1.1)")
do {
    checkEqual(PaperSpec.growStep, 400, "growStep")
    checkEqual(PaperSpec.growMax, 6000, "growMax (K-9)")
    checkEqual(PaperSpec.dayExtraMin, 700, "dayExtraMin")
    checkEqual(PaperSpec.dayExtraMin, PaperSpec.memoMin, "dayExtraMin = memoMin (M7A-9)")
    checkEqual(CellKey.extra.raw, "extra", "the new cell's name")
    checkEqual(CellKey.extra.isExtra, true, "isExtra")
    checkEqual(CellKey.grid.isExtra, false, "grid is not extra")
    checkEqual(CellKey.memo.isExtra, false, "memo is not extra")
    checkEqual(CellKey(raw: "extra").isExtra, true, "a read key \"extra\" is extra")
    checkEqual(PageBand.extra.raw, "extra", "PageBand.extra")
    checkEqual(PaperGrowth.isTail(.memo), true, "isTail: memo")
    checkEqual(PaperGrowth.isTail(.extra), true, "isTail: extra")
    checkEqual(PaperGrowth.isTail(.grid), false, "isTail: grid")
    checkEqual(PaperGrowth.isTail(.day(day(2026, 10, 7))), false, "isTail: a month day")
    checkEqual(PaperGrowth.isTail(CellKey(raw: "10-07")), false, "isTail: a year cell")

    // K-1: the new name never starts with "allday", so 1.0's BandMigration never touches it.
    checkEqual(BandMigration.isBandCell(.extra), false, "K-1: extra is not a band cell")
    checkEqual("extra".hasPrefix("allday"), false, "K-1: \"extra\" does not start with allday")
    let extraStroke = stroke("x1", cell: .extra, points: [point(30, 40), point(60, 5950, dt: 16)])
    checkEqual(BandMigration.migrated(extraStroke, pageId: "d-2026-10-07"), nil, "K-1: an extra stroke is not migrated")
    var extraPage = InkPage(pageId: "d-2026-10-07")
    extraPage.add(extraStroke)
    checkEqual(BandMigration.needsMigration(extraPage), false, "K-1: a page with extra needs no migration")
    checkEqual(BandMigration.migrate(extraPage), extraPage, "K-1: migrate leaves extra unchanged")

    // The table of 1.1.1 (docs/R1_1_1.md): open to 6,000 from the start; only a line past 5,950 (a
    // 1.0 device's, say) makes it taller (b + 50).
    let table: [(CGFloat, CGFloat)] = [(0, 6000), (300, 6000), (301, 6000), (700, 6000), (701, 6000), (1100, 6000),
                                       (5500, 6000), (5600, 6000), (5601, 6000), (5950, 6000), (5990, 6040), (6420, 6470)]
    for (b, h) in table {
        checkEqual(PaperGrowth.tailHeight(inkBottom: b), h, "tailHeight(\(b)) = \(h)")
        checkEqual(MonthLayoutEngine.memoHeight(inkBottom: b), h, "memoHeight(\(b)) = tailHeight")
    }
    checkEqual(PaperGrowth.tailHeight(inkBottom: .nan), 6000, "tailHeight(NaN) = 6,000")
    checkEqual(PaperGrowth.tailHeight(inkBottom: .infinity), 6000, "tailHeight(∞) = 6,000")
    checkEqual(PaperGrowth.tailHeight(inkBottom: -.infinity), 6000, "tailHeight(−∞) = 6,000")
    checkEqual(PaperGrowth.tailHeight(inkBottom: -50), 6000, "tailHeight(−50) = 6,000")
    checkEqual(PaperGrowth.tailHeight(inkBottom: 64.5), 6000, "the screenshot month's memo dot (64.5) stays inside the 6,000")
    // The PDF keeps 1.1's table of §3.1 (5,600 → 6,000: the formula; 5,500 → 5,900 is the last full step).
    let exportTable: [(CGFloat, CGFloat)] = [(0, 700), (300, 700), (301, 1100), (700, 1100), (701, 1500), (1100, 1500),
                                             (5500, 5900), (5600, 6000), (5601, 6000), (5950, 6000), (5990, 6040), (6420, 6470)]
    for (b, h) in exportTable {
        checkEqual(PaperGrowth.exportTailHeight(inkBottom: b), h, "exportTailHeight(\(b)) = \(h)")
    }
    checkEqual(PaperGrowth.exportTailHeight(inkBottom: .nan), 700, "exportTailHeight(NaN) = 700")
    checkEqual(PaperGrowth.exportTailHeight(inkBottom: .infinity), 700, "exportTailHeight(∞) = 700")
    checkEqual(PaperGrowth.exportTailHeight(inkBottom: -.infinity), 700, "exportTailHeight(−∞) = 700")
    checkEqual(PaperGrowth.exportTailHeight(inkBottom: -50), 700, "exportTailHeight(−50) = 700")
    checkEqual(PaperGrowth.exportTailHeight(inkBottom: 64.5), 700, "exportTailHeight: the screenshot month's memo dot (64.5) keeps 700 (0-1)")
    var stepOK = true
    var floorOK = true
    var blankOK = true
    var monotoneOK = true
    var tailFloorOK = true
    var tailMonotoneOK = true
    var previous: CGFloat = 0
    var previousTail: CGFloat = 0
    var b: CGFloat = 0
    while b <= 7000 {
        let h = PaperGrowth.exportTailHeight(inkBottom: b)
        if h < b + 50 || h < 700 { floorOK = false }
        if b <= 5600 && (h - b < 400 || h - b > 800) { blankOK = false }
        if h <= 6000 && h != b + 50 && (h - 700).truncatingRemainder(dividingBy: 400) != 0 && h != 6000 { stepOK = false }
        if h < previous { monotoneOK = false }
        previous = h
        let tail = PaperGrowth.tailHeight(inkBottom: b)
        if tail < b + 50 || tail < 6000 { tailFloorOK = false }
        if tail < previousTail { tailMonotoneOK = false }
        previousTail = tail
        b += 3.7
    }
    check(floorOK, "exportTailHeight ≥ max(700, b + 50) for every b (the 1.0 rule)")
    check(blankOK, "exportTailHeight − b is 400…800 for b ≤ 5,600")
    check(stepOK, "exportTailHeight is 700 + 400k, 6,000 or b + 50")
    check(monotoneOK, "exportTailHeight never shrinks as b grows")
    check(tailFloorOK, "tailHeight ≥ max(6,000, b + 50) for every b (the 1.0 rule)")
    check(tailMonotoneOK, "tailHeight never shrinks as b grows")

    // needsMoreRoom: the last cell's rule (open to 6,000, so only a line below it asks), the rows' + 12 rule.
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6000, inkBottom: 300), false, "needsMoreRoom: memo 6,000, b 300 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6000, inkBottom: 3000), false, "needsMoreRoom: memo 6,000, b 3,000 → no (1.1.1: no relayout while writing)")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6000, inkBottom: 5950), false, "needsMoreRoom: memo 6,000, b 5,950 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6000, inkBottom: 5951), true, "needsMoreRoom: memo 6,000, b 5,951 → yes (b + 50)")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6040, inkBottom: 5951), false, "needsMoreRoom: memo 6,040, b 5,951 → no (shrinks later, not now)")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .extra, cellHeight: 6000, inkBottom: 250), false, "needsMoreRoom: extra 6,000, b 250 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .extra, cellHeight: 6000, inkBottom: 5950), false, "needsMoreRoom: extra 6,000, b 5,950 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .extra, cellHeight: 6000, inkBottom: 5951), true, "needsMoreRoom: extra 6,000, b 5,951 → yes (b + 50)")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 6000, inkBottom: .nan), false, "needsMoreRoom: memo, NaN → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .extra, cellHeight: 6000, inkBottom: .nan), false, "needsMoreRoom: extra, NaN → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 5999.9995, inkBottom: 0), false, "needsMoreRoom: a cell 0.0005 short of 6,000 → no (0.001)")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .memo, cellHeight: 5999.998, inkBottom: 0), true, "needsMoreRoom: a cell 0.002 short of 6,000 → yes")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .day(day(2026, 10, 7)), cellHeight: 175, inkBottom: 163), false, "needsMoreRoom: a row cell, 163 + 12 = 175 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: .day(day(2026, 10, 7)), cellHeight: 175, inkBottom: 163.5), true, "needsMoreRoom: a row cell, 163.5 + 12 > 175 → yes")
    checkEqual(PaperGrowth.needsMoreRoom(cell: CellKey(raw: "10-07"), cellHeight: 60, inkBottom: 48.0005), false, "needsMoreRoom: a year cell within 0.001 → no")
    checkEqual(PaperGrowth.needsMoreRoom(cell: CellKey(raw: "10-07"), cellHeight: 60, inkBottom: 49), true, "needsMoreRoom: a year cell, 49 + 12 > 60 → yes")

    // reachesCap: no more 400 lu of blank below.
    checkEqual(PaperGrowth.reachesCap(inkBottom: 5600), false, "reachesCap(5,600) = false")
    checkEqual(PaperGrowth.reachesCap(inkBottom: 5601), true, "reachesCap(5,601) = true")
    checkEqual(PaperGrowth.reachesCap(inkBottom: 5500), false, "reachesCap(5,500) = false")
    checkEqual(PaperGrowth.reachesCap(inkBottom: 0), false, "reachesCap(0) = false")
    checkEqual(PaperGrowth.reachesCap(inkBottom: 6420), true, "reachesCap(6,420) = true")
    checkEqual(PaperGrowth.reachesCap(inkBottom: .nan), false, "reachesCap(NaN) = false")
    checkEqual(PaperGrowth.reachesCap(inkBottom: .infinity), false, "reachesCap(∞) = false")
    checkEqual(PaperGrowth.reachesCap(inkBottom: -1), false, "reachesCap(−1) = false")
    var capOK = true
    b = 0
    while b <= 7000 {
        if PaperGrowth.reachesCap(inkBottom: b) != (PaperGrowth.tailHeight(inkBottom: b) - b < PaperSpec.growStep) { capOK = false }
        b += 3.7
    }
    check(capOK, "reachesCap ⇔ the blank below b is less than 400")
    // A line written low in the memo (1.1.1) stays visible on a 1.1 device (the steps) and a 1.0 device (b + 50).
    check(PaperGrowth.exportTailHeight(inkBottom: 5000) >= 5000 + PaperSpec.memoInkPad, "a line at 5,000 is inside 1.1's steps")

    // The month memo area.
    let plainMonth = layout([])
    let grownMonth = layout([], ink: [.memo: 6100]) // a 1.0 device's line below the cap
    checkEqual(grownMonth.memo, CGRect(x: 0, y: 1050, width: 1400, height: 6150), "month memo: ink 6,100 → (0, 1050, 1400, 6,150)")
    checkEqual(grownMonth.size, CGSize(width: 1400, height: 7200), "month paper: 1050 + 6,150")
    checkEqual(grownMonth.cells[.memo], grownMonth.memo, "month memo cell")
    checkEqual(ZoomPolicy.overviewSize(grownMonth), CGSize(width: 1400, height: 1050), "month overview: the memo area does not count")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plainMonth, new: grownMonth, topVisibleY: 1100), 0, "month: the memo area's growth does not scroll")
    checkEqual(MonthLayoutEngine.scrollDelta(old: plainMonth, new: grownMonth, topVisibleY: 300), 0, "month: a row stays")
    checkEqual(layout([], ink: [.memo: 64.5]).memo.height, 6000, "month: the screenshot dot stays inside the 6,000 memo area")
    checkEqual(layout([]).memo.height, 6000, "month: an empty memo area is 6,000")
    checkEqual(layout([], ink: [.memo: 6420]).memo.height, 6470, "month: ink from 1.0 below the cap stays visible (b + 50)")

    // The day page's extra (§3.3).
    let dayPage = dayLayout(demo)
    let grownDay = dayLayout(demo, ink: [.extra: 6100]) // a 1.0 device's line below the cap
    checkEqual(dayPage.extra, CGRect(x: 0, y: 2400, width: 1000, height: 6000), "day extra: (0, 2400, 1000, 6,000)")
    checkEqual(grownDay.extra, CGRect(x: 0, y: 2400, width: 1000, height: 6150), "day extra: ink 6,100 → 6,150")
    checkEqual(grownDay.size, CGSize(width: 1000, height: 8550), "day paper: 2400 + 6,150")
    checkEqual(grownDay.cells[.extra], grownDay.extra, "day extra cell")
    checkEqual(Set(grownDay.cells.keys), [CellKey.grid, CellKey.extra], "day cells: grid and extra")
    checkEqual(grownDay.grid, CGRect(x: 0, y: 0, width: 1000, height: 2400), "K-4: the grid keeps (0, 0, 1000, 2400)")
    checkEqual(grownDay.timeline, CGRect(x: 72, y: 0, width: 588, height: 2400), "K-4: the timeline keeps its rect")
    checkEqual(grownDay.memo, CGRect(x: 660, y: 0, width: 340, height: 2400), "K-4: the right memo column keeps its rect")
    checkEqual(dayLayout(demo, ink: [.grid: 9000, .allDayDay: 300]).extra.height, 6000, "day: grid ink does not grow extra")
    checkEqual(dayLayout(demo, ink: [.extra: .nan]).extra.height, 6000, "day: NaN ink → 6,000")
    checkEqual(grownDay.cell(at: CGPoint(x: 500, y: 2399.9)), .grid, "day cell: 2,399.9 → grid")
    checkEqual(grownDay.cell(at: CGPoint(x: 500, y: 2400)), .extra, "day cell: 2,400 → extra")
    checkEqual(grownDay.cell(at: CGPoint(x: 0, y: 8549.9)), .extra, "day cell: the bottom-left → extra")
    checkEqual(grownDay.cell(at: CGPoint(x: 1000, y: 2500)), .extra, "day cell: the right edge → extra")
    checkEqual(grownDay.cell(at: CGPoint(x: 500, y: 8550)), nil, "day cell: below the paper → nil")
    checkEqual(grownDay.cell(at: CGPoint(x: 1000.1, y: 2500)), nil, "day cell: right of the paper → nil")
    checkEqual(grownDay.cell(at: CGPoint(x: -0.1, y: 2500)), nil, "day cell: left of the paper → nil")
    checkEqual(grownDay.cell(at: CGPoint(x: 500, y: CGFloat.nan)), nil, "day cell: NaN → nil")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 500, y: 2400)), .extra, "day ink: centre at 24:00 → extra")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 500, y: 2399.99)), .grid, "day ink: centre just above 24:00 → grid")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: -50, y: 3000)), .extra, "day ink: beside the paper below 24:00 → extra")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 1200, y: 100)), .grid, "day ink: beside the paper above 24:00 → grid")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 500, y: -10)), .grid, "day ink: above the paper → grid")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 500, y: 20000)), .extra, "day ink: far below the paper → extra")
    checkEqual(grownDay.inkCell(forCenter: CGPoint(x: 500, y: CGFloat.nan)), .grid, "day ink: NaN → grid")
    checkEqual(grownDay.growsWithInk(.extra), true, "day: extra grows with ink")
    checkEqual(grownDay.growsWithInk(.grid), false, "day: the grid never grows")
    checkEqual(grownDay.band(atY: 2399.9), PageBand.grid, "day band: 2,399.9 → grid")
    checkEqual(grownDay.band(atY: 2400), PageBand.extra, "day band: 2,400 → extra")
    checkEqual(grownDay.band(atY: 8549), PageBand.extra, "day band: 8,549 → extra")
    checkEqual(grownDay.band(atY: 8550), nil, "day band: below the paper → nil")
    checkEqual(grownDay.bandTop(.grid), 0, "day bandTop grid = 0")
    checkEqual(grownDay.bandTop(.extra), 2400, "day bandTop extra = 2400")
    checkEqual(grownDay.bandTop(.memo), nil, "day bandTop memo = nil")
    checkEqual(PageScroll.scrollDelta(old: dayPage, new: grownDay, topVisibleY: 2500), 0, "day: the extra's growth does not scroll")
    checkEqual(PageScroll.scrollDelta(old: dayPage, new: grownDay, topVisibleY: 500), 0, "day: the grid does not scroll")
    checkEqual(grownDay.hit(at: CGPoint(x: 300, y: 2500)), nil, "day hit: the free memo area hits nothing")
    checkEqual(grownDay.dayAt(point: CGPoint(x: 300, y: 2500)), nil, "day dayAt: still nil")
    checkEqual(grownDay.nowLine, dayPage.nowLine, "day: the now line is unchanged")
    checkEqual(PageNavigation.initialScrollY(grownDay, now: demoNow, calendar: tokyo), 900, "day: the start position is unchanged")
    checkEqual(ZoomPolicy.overviewSize(grownDay), CGSize(width: 1000, height: 2400), "day overview: the 24-hour grid (K-6)")
    checkEqual(ZoomPolicy.overviewSize(dayLayout(demo, ink: [.extra: 5000])), CGSize(width: 1000, height: 2400), "day overview: a long extra does not count")

    // startsBelowDay (0-4) and the unchanged eventRange.
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 2399.9, width: 200, height: 100)), false, "startsBelowDay: minY 2,399.9 → false")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 2400, width: 200, height: 100)), true, "startsBelowDay: minY 2,400 → true")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 2900, width: 0, height: 0)), true, "startsBelowDay: a tap below 24:00 → true")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 2500, width: 100, height: -300)), false, "startsBelowDay: a drag upward from the free memo area → false")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 2600, width: 100, height: -150)), true, "startsBelowDay: an upward drag that stays below 24:00 → true")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: CGFloat.nan, width: 100, height: 100)), false, "startsBelowDay: NaN → false")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: CGFloat.infinity, width: 100, height: 100)), false, "startsBelowDay: ∞ → false")
    checkEqual(dayPage.startsBelowDay(.null), false, "startsBelowDay: CGRect.null → false")
    checkEqual(dayPage.startsBelowDay(CGRect(x: 100, y: 1000, width: 100, height: 2000)), false, "startsBelowDay: a rect across 24:00 → false")
    checkEqual(fmt(dayPage.eventRange(for: CGRect(x: 100, y: 2400, width: 200, height: 100), now: demoNow, calendar: tokyo)), "2026-10-07 23:00–2026-10-08 00:00", "eventRange below 24:00 is still 23:00–24:00 (0-4)")
    checkEqual(fmt(dayPage.eventRange(for: CGRect(x: 100, y: 2399.9, width: 200, height: 100), now: demoNow, calendar: tokyo)), "2026-10-07 23:00–2026-10-08 00:00", "eventRange from 2,399.9 is 23:00–24:00")

    // drop(center:in:) (§3.4).
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 500), in: plainMonth), nil, "drop: inside the paper → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 0, y: 0), in: plainMonth), nil, "drop: the top-left corner → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 1400, y: 7050), in: plainMonth), nil, "drop: the bottom-right corner → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: -1, y: 500), in: plainMonth), .outsidePaper, "drop: left of the paper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 1401, y: 500), in: plainMonth), .outsidePaper, "drop: right of the paper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: -1), in: plainMonth), .outsidePaper, "drop: above the paper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 7051), in: plainMonth), .beyondCap, "drop: below the paper (1.1.1: it ends at the cap)")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 7049), in: plainMonth), nil, "drop: just above the end of the paper → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 1050 + 6000.5), in: plainMonth), .beyondCap, "drop: below the cap (beyondCap first)")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: -1, y: 9000), in: plainMonth), .outsidePaper, "drop: beside the paper below the cap → outsidePaper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: CGFloat.nan, y: 500), in: plainMonth), .outsidePaper, "drop: NaN → outsidePaper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: CGFloat.infinity), in: plainMonth), .outsidePaper, "drop: ∞ → outsidePaper")
    let deepMonth = layout([], ink: [.memo: 6420]) // a 1.0 device's deep memo: the paper is 1050 + 6,470
    checkEqual(deepMonth.size.height, 1050 + 6470, "drop: the deep month's paper")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 1050 + 6100), in: deepMonth), .beyondCap, "drop: inside a longer paper, below the cap → beyondCap")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 1050 + 5999), in: deepMonth), nil, "drop: inside a longer paper, above the cap → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 500, y: 2400 + 6000.5), in: dayPage), .beyondCap, "drop: the day's cap is 24:00 + 6,000")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 500, y: 3000), in: dayPage), nil, "drop: inside the day's extra → keep")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 500, y: 8401), in: dayPage), .beyondCap, "drop: below the day's paper (1.1.1: it ends at the cap)")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 500, y: 8399), in: dayPage), nil, "drop: just above the end of the day's paper → keep")
    let weekPage = weekLayout(demo)
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 9000), in: weekPage), .outsidePaper, "drop: the week has no last cell")
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 1000), in: weekPage), nil, "drop: inside the week")
    let yearPage = yearLayout([])
    checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: 9000), in: yearPage), .outsidePaper, "drop: the year has no last cell")

    // tail(of:) and onlyTailHeightChanged (§3.6).
    checkEqual(PaperGrowth.tail(of: plainMonth)?.key, .memo, "tail: month → memo")
    checkEqual(PaperGrowth.tail(of: plainMonth)?.rect, plainMonth.memo, "tail: month rect")
    checkEqual(PaperGrowth.tail(of: grownDay)?.key, .extra, "tail: day → extra")
    checkEqual(PaperGrowth.tail(of: grownDay)?.rect, grownDay.extra, "tail: day rect")
    check(PaperGrowth.tail(of: weekPage) == nil, "tail: week → nil")
    check(PaperGrowth.tail(of: yearPage) == nil, "tail: year → nil")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: plainMonth, new: grownMonth), true, "onlyTail: the month's memo only → true")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: grownMonth, new: plainMonth), true, "onlyTail: the month's memo shrinks → true")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: plainMonth, new: plainMonth), false, "onlyTail: nothing changed → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: plainMonth, new: layout([], ink: [.day(day(2026, 10, 14)): 300])), false, "onlyTail: a month row grew → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: plainMonth, new: layout([], ink: [.day(day(2026, 10, 14)): 300, .memo: 500])), false, "onlyTail: a row and the memo → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: dayPage, new: grownDay), true, "onlyTail: the day's extra → true")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: dayPage, new: dayLayout(demo, focus: day(2026, 10, 8), ink: [.extra: 800])), false, "onlyTail: another pageId → false")
    var wider = grownDay
    wider.size.width = 1200
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: dayPage, new: wider), false, "onlyTail: another width → false")
    var movedExtra = grownDay
    movedExtra.extra.origin.y = 2500
    movedExtra.cells[.extra] = movedExtra.extra
    movedExtra.size.height = 2500 + movedExtra.extra.height
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: dayPage, new: movedExtra), false, "onlyTail: the last cell moved → false")
    var taller = grownDay
    taller.size.height += 10
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: dayPage, new: taller), false, "onlyTail: the paper does not end with the last cell → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: weekPage, new: weekLayout(demo, ink: [.grid: 3000])), false, "onlyTail: week → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: yearPage, new: yearLayout([], ink: [CellKey(raw: "03-05"): 100])), false, "onlyTail: year → false")
    checkEqual(PaperGrowth.onlyTailHeightChanged(old: plainMonth, new: dayPage), false, "onlyTail: another kind → false")
}

// MARK: - 1.1.1: the opening zoom, the paper at the top, 「今日」 (docs/R1_1_1.md; the same checks run in Tests/LayoutTests)

section("opening zoom and top-aligned paper (1.1.1)")
do {
    // The paper the opening zoom is computed from: the overview of an empty page, and no overview is smaller.
    checkEqual(ZoomPolicy.baseSize(.month), CGSize(width: 1400, height: 1050), "baseSize: month, 6 rows of 175")
    checkEqual(ZoomPolicy.baseSize(.week), CGSize(width: 1400, height: 1920), "baseSize: week, 24 hours")
    checkEqual(ZoomPolicy.baseSize(.day), CGSize(width: 1000, height: 2400), "baseSize: day, 24 hours")
    checkEqual(ZoomPolicy.baseSize(.year), CGSize(width: 1400, height: 1860), "baseSize: year, 31 rows of 60")
    checkEqual(ZoomPolicy.overviewSize(layout([])), ZoomPolicy.baseSize(.month), "baseSize = the overview of an empty month")
    checkEqual(ZoomPolicy.overviewSize(weekLayout([])), ZoomPolicy.baseSize(.week), "baseSize = the overview of an empty week")
    checkEqual(ZoomPolicy.overviewSize(dayLayout([])), ZoomPolicy.baseSize(.day), "baseSize = the overview of an empty day")
    checkEqual(ZoomPolicy.overviewSize(yearLayout([])), ZoomPolicy.baseSize(.year), "baseSize = the overview of an empty year")
    check(ZoomPolicy.overviewSize(layout(demo)).height >= ZoomPolicy.baseSize(.month).height, "the demo month's overview is not smaller than the base")
    check(ZoomPolicy.overviewSize(yearLayout(demo)).height >= ZoomPolicy.baseSize(.year).height, "the demo year's overview is not smaller than the base")

    // An iPhone's year (440 × 651): the size does not change between a year nobody wrote on and a long one.
    let phone = CGSize(width: 440, height: 651)
    let shortYear = ZoomPolicy.bounds(.year, overview: CGSize(width: 1400, height: 1860), viewport: phone)
    let tallYear = ZoomPolicy.bounds(.year, overview: CGSize(width: 1400, height: 2600), viewport: phone)
    checkClose(shortYear.open, 440.0 / 1400, "iPhone year 1,860 lu: open 0.3143", tolerance: 1e-9)
    checkEqual(tallYear.open, shortYear.open, "iPhone year 2,600 lu: open is the same")
    checkClose(shortYear.min, 440.0 / 1400, "iPhone year 1,860 lu: min 0.3143", tolerance: 1e-9)
    checkClose(tallYear.min, 651.0 / 2600, "iPhone year 2,600 lu: min 0.2504 (a pinch shows the whole page)", tolerance: 1e-9)
    checkEqual(ZoomPolicy.zoom(forRatio: 1, bounds: tallYear), ZoomPolicy.zoom(forRatio: 1, bounds: shortYear), "iPhone year: ratio 1 is the same on both")
    checkClose(ZoomPolicy.zoom(forRatio: 2, bounds: tallYear), 2 * 440.0 / 1400, "ratio 2 → 2 × open", tolerance: 1e-9)
    checkClose(ZoomPolicy.zoom(forRatio: .nan, bounds: tallYear), tallYear.open, "ratio NaN → open", tolerance: 1e-12)
    checkClose(ZoomPolicy.zoom(forRatio: 0, bounds: tallYear), tallYear.open, "ratio 0 → open", tolerance: 1e-12)
    checkClose(ZoomPolicy.zoom(forRatio: 0.5, bounds: tallYear), tallYear.min, "ratio 0.5 → clamped to min", tolerance: 1e-12)
    checkEqual(tallYear == ZoomPolicy.Bounds(fit: tallYear.fit, min: tallYear.min, max: tallYear.max), false, "Bounds: open counts in ==")
    checkEqual(ZoomPolicy.Bounds(fit: 0.3, open: 0.4, min: 0.2, max: 1).open, 0.4, "Bounds.open as given")
    checkEqual(ZoomPolicy.Bounds(fit: 0.3, open: 0.4, min: 0.2, max: 1).clamped(.nan), 0.2, "clamped: NaN → min, not open")

    // The four kinds of device the owner has, portrait and landscape (the table in docs/R1_1_1.md):
    // the width, the paper area of the month and the year, what they open at, and the lower limit of a
    // month of 1,518 lu and a year of 2,600 lu.
    let devices: [(name: String, width: CGFloat, month: CGFloat, year: CGFloat, openMonth: CGFloat, openYear: CGFloat, minMonth: CGFloat, minYear: CGFloat)] = [
        ("iPhone 18 Pro Max portrait", 440, 672.67, 651, 0.3143, 0.3143, 0.3143, 0.2504),
        ("iPhone 18 Pro Max landscape", 832, 267.67, 246, 0.2549, 0.1323, 0.1763, 0.0946),
        ("iPad mini portrait", 744, 928.5, 907, 0.5314, 0.4876, 0.5314, 0.3488),
        ("iPad mini landscape", 1133, 539.5, 518, 0.5138, 0.2785, 0.3554, 0.1992),
        ("iPad Air 11 portrait", 820, 975.5, 954, 0.5857, 0.5129, 0.5857, 0.3669),
        ("iPad Air 11 landscape", 1180, 615.5, 594, 0.5862, 0.3194, 0.4055, 0.2285),
        ("iPad Pro 13 portrait", 1032, 1171.5, 1150, 0.7371, 0.6183, 0.7371, 0.4423),
        ("iPad Pro 13 landscape", 1376, 827.5, 806, 0.7881, 0.4333, 0.5451, 0.3100),
    ]
    for d in devices {
        let cases: [(PageKind, CGSize, CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (.month, CGSize(width: d.width, height: d.month), 1050, 1518, d.openMonth, d.minMonth),
            (.year, CGSize(width: d.width, height: d.year), 1860, 2600, d.openYear, d.minYear),
        ]
        for (kind, viewport, base, long, open, minimum) in cases {
            let label = "\(kind), \(d.name)"
            let plain = ZoomPolicy.bounds(kind, overview: CGSize(width: 1400, height: base), viewport: viewport)
            let tall = ZoomPolicy.bounds(kind, overview: CGSize(width: 1400, height: long), viewport: viewport)
            checkClose(plain.open, open, "open \(label)", tolerance: 1e-4)
            checkEqual(tall.open, plain.open, "the same open whatever the page holds: \(label)")
            checkEqual(ZoomPolicy.zoom(forRatio: 1, bounds: tall), ZoomPolicy.zoom(forRatio: 1, bounds: plain), "ratio 1 is the same: \(label)")
            checkEqual(plain.min, plain.open, "the base paper opens at its lower limit: \(label)")
            checkClose(tall.min, minimum, "min of the long page: \(label)", tolerance: 1e-4)
            check(tall.min <= tall.open && tall.open <= tall.fit && tall.fit <= tall.max, "min ≤ open ≤ fit ≤ max: \(label)")
            checkEqual(ZoomPolicy.ratio(forZoom: tall.open * 0.8, bounds: tall), 1, "a pinch below open is not stored: \(label)")
            checkClose(ZoomPolicy.ratio(forZoom: tall.open * 2, bounds: tall), 2, "ratio of 2 × open: \(label)", tolerance: 1e-9)
            check(tall.max / tall.open < ZoomPolicy.maxStoredRatio, "max / open is below maxStoredRatio: \(label)")
        }
    }
    // A week and a day never grow their overview: open = min, as before.
    for kind in [PageKind.week, .day] {
        let b = ZoomPolicy.bounds(kind, overview: ZoomPolicy.baseSize(kind), viewport: CGSize(width: 744, height: 878))
        checkEqual(b.open, b.min, "\(kind): open = min")
    }
    // An overview smaller than the base (no page has one): the lower limit never passes the opening zoom.
    let smallOverview = ZoomPolicy.bounds(.month, overview: CGSize(width: 1400, height: 500), viewport: CGSize(width: 1366, height: 830))
    checkEqual(smallOverview.min, smallOverview.open, "min is at most open")

    // The paper starts at the top: only the left and right margins are left.
    let phoneMonth = ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 1750), zoom: 440.0 / 1400, viewport: CGSize(width: 440, height: 673))
    checkEqual(phoneMonth.height, 0, "iPhone 440 × 673, a 1,750 lu paper: no margin above it (61 pt in 1.1)")
    checkClose(phoneMonth.width, 0, "iPhone 440 × 673: fit-to-width", tolerance: 1e-9)
    let phoneYear = ZoomPolicy.centeringInsets(paper: CGSize(width: 1400, height: 2600), zoom: tallYear.min, viewport: phone)
    checkClose(phoneYear.width, (440 - 1400 * tallYear.min) / 2, "iPhone year at its minimum: 44.7 pt each side", tolerance: 1e-9)
    checkClose(phoneYear.width, 44.7, "iPhone year at its minimum: ≈ 44.7", tolerance: 0.1)
    checkEqual(phoneYear.height, 0, "iPhone year at its minimum: no margin above it")

    // The first frame goes through the same numbers.
    let firstTall = PaperViewport.initial(.year, overview: CGSize(width: 1400, height: 2600), paperSize: CGSize(width: 1400, height: 2600), viewport: phone, ratio: 1)
    checkClose(firstTall.zoom, 440.0 / 1400, "initial(year 2,600, 440 × 651): zoom 0.3143 (0.2504 in 1.1)", tolerance: 1e-9)
    checkClose(firstTall.offsetX, 0, "initial(year 2,600, 440 × 651): offsetX 0 (−44.7 in 1.1)", tolerance: 1e-9)
    checkEqual(firstTall.width, 440, "initial(year 2,600, 440 × 651): width")

    // The empty pages (the memo area and the free memo area are open from the start).
    checkEqual(layout([]).size, CGSize(width: 1400, height: 7050), "an empty month is 1400 × 7,050")
    checkEqual(dayLayout([]).size, CGSize(width: 1000, height: 8400), "an empty day is 1000 × 8,400")
    checkEqual(ZoomPolicy.overviewSize(layout([])).height, 1050, "the memo area is not in the month's overview")
    checkEqual(ZoomPolicy.overviewSize(dayLayout([])).height, 2400, "the free memo area is not in the day's overview")

    // revealOffset (「今日」): iPad mini 744 × 907 at 0.4876, a 2,600 lu year with rows of 2600 / 31.
    let rowHeight: CGFloat = 2600.0 / 31
    let row28 = CGRect(x: 1283, y: rowHeight * 27, width: 117, height: rowHeight)
    let row4 = CGRect(x: 1283, y: rowHeight * 3, width: 117, height: rowHeight)
    let mini = CGSize(width: 744, height: 907)
    func checkPoint(_ actual: CGPoint, _ x: CGFloat, _ y: CGFloat, _ message: String) {
        checkClose(actual.x, x, message + " (x)", tolerance: 0.01)
        checkClose(actual.y, y, message + " (y)", tolerance: 0.01)
    }
    checkEqual(ZoomPolicy.revealMargin, 8, "revealMargin")
    checkPoint(ZoomPolicy.revealOffset(rect: row28, zoom: 0.4876, viewport: mini, current: CGPoint(x: -31, y: 0)), -31, 246.07, "reveal: row 28 from the top")
    checkEqual(ZoomPolicy.revealOffset(rect: row4, zoom: 0.4876, viewport: mini, current: CGPoint(x: -31, y: 0)), CGPoint(x: -31, y: 0), "reveal: row 4 on screen → does not move")
    checkPoint(ZoomPolicy.revealOffset(rect: row4, zoom: 0.4876, viewport: mini, current: CGPoint(x: -31, y: 361)), -31, 114.69, "reveal: row 4 from below")
    checkPoint(ZoomPolicy.revealOffset(rect: CGRect(x: 0, y: 100, width: 10, height: 4000), zoom: 0.5, viewport: mini, current: CGPoint(x: 0, y: 300)), -8, 42, "reveal: a rect longer than the viewport lines up with its start")
    checkPoint(ZoomPolicy.revealOffset(rect: CGRect(x: 1000, y: 100, width: 200, height: 100), zoom: 1, viewport: CGSize(width: 500, height: 500), current: .zero), 708, 0, "reveal: a rect right of the viewport")
    checkPoint(ZoomPolicy.revealOffset(rect: CGRect(x: 100, y: 100, width: 200, height: 100), zoom: 1, viewport: CGSize(width: 500, height: 500), current: CGPoint(x: 600, y: 0)), 92, 0, "reveal: a rect left of the viewport")
    checkPoint(ZoomPolicy.revealOffset(rect: CGRect(x: 100, y: 0, width: 200, height: 100), zoom: 1, viewport: CGSize(width: 500, height: 500), current: .zero), 0, -8, "reveal: a rect at the top of the paper (the caller clamps)")
    let here = CGPoint(x: 5, y: 6)
    for bad in [CGFloat.nan, 0, -1, .infinity, -.infinity] {
        checkEqual(ZoomPolicy.revealOffset(rect: row4, zoom: bad, viewport: mini, current: here), here, "reveal: zoom \(bad) → current")
    }
    for bad in [CGFloat.nan, .infinity, -.infinity] {
        checkEqual(ZoomPolicy.revealOffset(rect: CGRect(x: bad, y: 10, width: 10, height: 10), zoom: 1, viewport: mini, current: here), here, "reveal: rect x \(bad) → current")
        checkEqual(ZoomPolicy.revealOffset(rect: CGRect(x: 10, y: 10, width: 10, height: bad), zoom: 1, viewport: mini, current: here), here, "reveal: rect height \(bad) → current")
    }
    checkEqual(ZoomPolicy.revealOffset(rect: row4, zoom: 1, viewport: CGSize(width: 0, height: 907), current: here), here, "reveal: width 0 → current")
    checkEqual(ZoomPolicy.revealOffset(rect: row4, zoom: 1, viewport: CGSize(width: 744, height: -1), current: here), here, "reveal: a negative height → current")

    // todayRect: today's cell on the month and year pages only.
    let monthPage = layout(demo, now: demoNow)
    checkEqual(PageNavigation.todayRect(monthPage, now: demoNow, calendar: tokyo), monthPage.cells[.day(day(2026, 10, 7))], "todayRect: month, today's cell")
    checkEqual(PageNavigation.todayRect(monthPage, now: date(2026, 11, 8, 9), calendar: tokyo), monthPage.cells[.day(day(2026, 11, 8))], "todayRect: month, a day of the grid outside the month")
    checkEqual(PageNavigation.todayRect(monthPage, now: date(2026, 11, 9, 9), calendar: tokyo), nil, "todayRect: month, today is not on the grid")
    let yearPage2026 = yearLayout(demo)
    checkEqual(PageNavigation.todayRect(yearPage2026, now: demoNow, calendar: tokyo), yearPage2026.cells[.yearDay(month: 10, day: 7)], "todayRect: year, today's cell")
    checkEqual(PageNavigation.todayRect(yearPage2026, now: date(2027, 1, 1, 9), calendar: tokyo), nil, "todayRect: another year → nil")
    checkEqual(PageNavigation.todayRect(weekLayout(demo), now: demoNow, calendar: tokyo), nil, "todayRect: week → nil")
    checkEqual(PageNavigation.todayRect(dayLayout(demo), now: demoNow, calendar: tokyo), nil, "todayRect: day → nil")
}

// MARK: - 1.1: a finger's single tap on a date (M7A_CONTRACT D4, §4.1–§4.3)

section("date taps (1.1)")
do {
    checkEqual(DateTap.minPoints, 44, "DateTap.minPoints")
    // minTarget: 4 kinds × small screen × 「指でも書く」 (zoom 0.5 → 88 lu).
    for small in [false, true] {
        for finger in [false, true] {
            let tag = "small \(small), finger \(finger)"
            checkEqual(DateTap.minTarget(kind: .month, zoom: 0.5, smallScreen: small, allowFinger: finger), finger ? nil : 88, "minTarget month (\(tag))")
            checkEqual(DateTap.minTarget(kind: .year, zoom: 0.5, smallScreen: small, allowFinger: finger), small || !finger ? 88 : nil, "minTarget year (\(tag))")
            checkEqual(DateTap.minTarget(kind: .week, zoom: 0.5, smallScreen: small, allowFinger: finger), nil, "minTarget week (\(tag))")
            checkEqual(DateTap.minTarget(kind: .day, zoom: 0.5, smallScreen: small, allowFinger: finger), nil, "minTarget day (\(tag))")
            for bad: CGFloat in [.nan, 0, -1, .infinity] {
                checkEqual(DateTap.minTarget(kind: .month, zoom: bad, smallScreen: small, allowFinger: false), nil, "minTarget month, zoom \(bad) → nil (\(tag))")
                checkEqual(DateTap.minTarget(kind: .year, zoom: bad, smallScreen: true, allowFinger: finger), nil, "minTarget year, zoom \(bad) → nil (\(tag))")
            }
        }
    }

    // The month's target (§4.2) on 10/14 (row 2, column 2: x 400…600, y 350…525) at the five zooms.
    let month = layout([])
    let d14 = day(2026, 10, 14)
    guard let c14 = month.cells[.day(d14)] else { fatalError("10/14 is on the grid") }
    checkEqual(c14, CGRect(x: 400, y: 350, width: 200, height: 175), "month: 10/14's cell")
    let machines: [(String, CGFloat)] = [("iPhone", 0.2871), ("mini", 0.5314), ("11 inch", 0.5957), ("13 inch", 0.7371), ("iPhone landscape", 0.2190)]
    for (name, zoom) in machines {
        let m = 44 / zoom
        let h = min(175, max(28, m))
        checkEqual(month.hit(at: CGPoint(x: c14.minX + 1, y: c14.minY + h - 0.01), minTarget: m), .date(d14), "month \(name): the target's bottom-left (h \(h))")
        checkEqual(month.hit(at: CGPoint(x: c14.maxX - 0.01, y: c14.minY + h - 0.01), minTarget: m), .date(d14), "month \(name): the target's bottom-right")
        checkEqual(month.hit(at: CGPoint(x: c14.midX, y: c14.minY + 30), minTarget: m), .date(d14), "month \(name): just below the 1.0 date frame")
        if h < 175 {
            checkEqual(month.hit(at: CGPoint(x: c14.midX, y: c14.minY + h + 0.01), minTarget: m), nil, "month \(name): just below the target → nil")
            checkClose(h * zoom, 44, "month \(name): the target is 44 pt high", tolerance: 1e-6)
        } else {
            checkEqual(month.hit(at: CGPoint(x: c14.midX, y: c14.maxY - 0.01), minTarget: m), .date(d14), "month \(name): the whole cell")
        }
        checkEqual(DateTap.target(layout: month, point: CGPoint(x: c14.midX, y: c14.minY + h - 0.01), zoom: zoom, smallScreen: name.hasPrefix("iPhone"), allowFinger: false, currentMonth: 10), .date(d14), "DateTap month \(name), finger off → the 44 pt target")
        checkEqual(DateTap.target(layout: month, point: CGPoint(x: c14.midX, y: c14.minY + 40), zoom: zoom, smallScreen: name.hasPrefix("iPhone"), allowFinger: true, currentMonth: 10), nil, "DateTap month \(name), finger on → only the 1.0 frame")
        checkEqual(DateTap.target(layout: month, point: CGPoint(x: c14.midX, y: c14.minY + 10), zoom: zoom, smallScreen: name.hasPrefix("iPhone"), allowFinger: true, currentMonth: 10), .date(d14), "DateTap month \(name), finger on → the date frame")
    }
    checkEqual(month.hit(at: CGPoint(x: 50, y: 100), minTarget: 153.3), .date(day(2026, 9, 28)), "month: a day outside the month counts")
    checkEqual(month.hit(at: CGPoint(x: 700, y: 1060), minTarget: 153.3), nil, "month: the memo area → nil")
    checkEqual(month.hit(at: CGPoint(x: -5, y: 10), minTarget: 153.3), nil, "month: left of the paper → nil")
    checkEqual(month.hit(at: CGPoint(x: 700, y: -1), minTarget: 153.3), nil, "month: above the paper → nil")
    checkEqual(month.hit(at: CGPoint(x: CGFloat.nan, y: 10), minTarget: 153.3), nil, "month: NaN → nil")
    for bad: CGFloat in [.nan, 0, -10, .infinity] {
        checkEqual(month.hit(at: CGPoint(x: c14.midX, y: c14.minY + 40), minTarget: bad), nil, "month: minTarget \(bad) → hit(at:) only")
        checkEqual(month.hit(at: CGPoint(x: c14.midX, y: c14.minY + 10), minTarget: bad), .date(d14), "month: minTarget \(bad) keeps the date frame")
        checkEqual(DateTap.target(layout: month, point: CGPoint(x: c14.midX, y: c14.minY + 40), zoom: bad, smallScreen: true, allowFinger: false, currentMonth: 10), nil, "DateTap month: zoom \(bad) → hit(at:)")
    }
    // Chips and bars come first inside the target.
    let busy = layout(demo)
    for chip in busy.timedChips {
        let p = CGPoint(x: chip.frame.midX, y: chip.frame.midY)
        checkEqual(busy.hit(at: p, minTarget: 153.3), busy.hit(at: p), "month: a chip inside the target keeps its hit (\(chip.day))")
    }
    for bar in busy.allDayBars {
        let p = CGPoint(x: bar.frame.midX, y: bar.frame.midY)
        checkEqual(busy.hit(at: p, minTarget: 153.3), .allDayBar(bar.eventId), "month: a bar inside the target opens the event (\(bar.title))")
    }

    // The year page: iPad 13 inch, 「指でも書く」 off → 44 pt (M7A-2); on → the 1.0 frames.
    let year = yearLayout([])
    guard let c107 = year.cellFrame(month: 10, day: 7) else { fatalError("10/07 is on the year page") }
    let inCell = CGPoint(x: c107.minX + 70, y: c107.minY + 50)
    checkEqual(DateTap.target(layout: year, point: inCell, zoom: 0.607, smallScreen: false, allowFinger: false, currentMonth: 10), .date(day(2026, 10, 7)), "year iPad, finger off: 44 pt (72.5 lu)")
    checkEqual(DateTap.target(layout: year, point: inCell, zoom: 0.607, smallScreen: false, allowFinger: true, currentMonth: 10), nil, "year iPad, finger on: the 1.0 frames only")
    checkEqual(DateTap.target(layout: year, point: inCell, zoom: 0.2871, smallScreen: true, allowFinger: true, currentMonth: 10), .date(day(2026, 10, 7)), "year iPhone, finger on: 44 pt (1.0.1)")
    checkEqual(DateTap.target(layout: year, point: CGPoint(x: c107.minX + 100, y: c107.minY + 55), zoom: 0.607, smallScreen: false, allowFinger: false, currentMonth: 10), nil, "year iPad, finger off: outside the 72.5 lu target")
    checkEqual(DateTap.target(layout: year, point: CGPoint(x: c107.minX + 10, y: c107.minY + 10), zoom: 0.607, smallScreen: false, allowFinger: true, currentMonth: 10), .date(day(2026, 10, 7)), "year iPad, finger on: the weekday frame")
    for bad: CGFloat in [.nan, 0, -1] {
        checkEqual(DateTap.target(layout: year, point: inCell, zoom: bad, smallScreen: true, allowFinger: false, currentMonth: 10), nil, "year: zoom \(bad) → hit(at:) and the gutter only")
        checkEqual(DateTap.target(layout: year, point: CGPoint(x: c107.minX + 10, y: c107.minY + 10), zoom: bad, smallScreen: true, allowFinger: false, currentMonth: 10), .date(day(2026, 10, 7)), "year: zoom \(bad) keeps the weekday frame")
        checkEqual(DateTap.target(layout: year, point: CGPoint(x: 20, y: 14 * 60 + 2), zoom: bad, smallScreen: true, allowFinger: false, currentMonth: 10), .date(day(2026, 10, 15)), "year: zoom \(bad) keeps the gutter")
    }

    // The gutter (P-13): row 15 is y 840…900 (middle 870).
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 841), numberOnly: false), 15, "gutter: the row's top edge → 15")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 841), numberOnly: true), nil, "gutter: number only, the row's top edge → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 856), numberOnly: true), 15, "gutter: number only, middle − 14 → 15")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 884), numberOnly: true), 15, "gutter: number only, middle + 14 → 15")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 884.01), numberOnly: true), nil, "gutter: number only, below the number → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 855.99), numberOnly: true), nil, "gutter: number only, above the number → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 0, y: 870), numberOnly: false), 15, "gutter: x 0")
    checkEqual(year.gutterDay(at: CGPoint(x: 55.99, y: 870), numberOnly: false), 15, "gutter: x 55.99")
    checkEqual(year.gutterDay(at: CGPoint(x: 56, y: 870), numberOnly: false), nil, "gutter: x 56 is January's cell")
    checkEqual(year.gutterDay(at: CGPoint(x: -0.1, y: 870), numberOnly: false), nil, "gutter: the left margin (x < 0) → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: -1), numberOnly: false), nil, "gutter: above the paper → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 1860), numberOnly: false), nil, "gutter: below the paper → nil")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 0), numberOnly: false), 1, "gutter: the top row is 1")
    checkEqual(year.gutterDay(at: CGPoint(x: 10, y: 1859.9), numberOnly: false), 31, "gutter: the bottom row is 31")
    checkEqual(year.gutterDay(at: CGPoint(x: CGFloat.nan, y: 870), numberOnly: false), nil, "gutter: NaN → nil")
    checkEqual(year.gutterHit(at: CGPoint(x: 10, y: 870), numberOnly: false, month: 10), .date(day(2026, 10, 15)), "gutterHit: this month's 15th")
    checkEqual(year.gutterHit(at: CGPoint(x: 10, y: 870), numberOnly: false, month: 1), .date(day(2026, 1, 15)), "gutterHit: the given month")
    checkEqual(year.gutterHit(at: CGPoint(x: 10, y: 870), numberOnly: false, month: 0), nil, "gutterHit: month 0 → nil")
    checkEqual(year.gutterHit(at: CGPoint(x: 10, y: 870), numberOnly: false, month: 13), nil, "gutterHit: month 13 → nil")
    let row31 = CGPoint(x: 10, y: 30 * 60 + 30)
    checkEqual(year.gutterHit(at: row31, numberOnly: false, month: 11), nil, "gutterHit: 11/31 does not exist → nil (M7A-3)")
    checkEqual(year.gutterHit(at: row31, numberOnly: false, month: 12), .date(day(2026, 12, 31)), "gutterHit: 12/31")
    checkEqual(year.gutterHit(at: CGPoint(x: 10, y: 28 * 60 + 30), numberOnly: false, month: 2), nil, "gutterHit: 2026-02-29 → nil")
    let leap = yearLayout([], year: 2028)
    checkEqual(leap.gutterHit(at: CGPoint(x: 10, y: 28 * 60 + 30), numberOnly: false, month: 2), .date(day(2028, 2, 29)), "gutterHit: 2028-02-29 → .date")
    checkEqual(leap.gutterHit(at: CGPoint(x: 10, y: 29 * 60 + 30), numberOnly: false, month: 2), nil, "gutterHit: 2028-02-30 → nil")
    // DateTap: the whole row on a small screen even with 「指でも書く」 on; the number only on a large screen with it on.
    let rowEdge = CGPoint(x: 20, y: 842)
    checkEqual(DateTap.target(layout: year, point: rowEdge, zoom: 0.2871, smallScreen: true, allowFinger: true, currentMonth: 10), .date(day(2026, 10, 15)), "DateTap gutter: iPhone, finger on → the whole row")
    checkEqual(DateTap.target(layout: year, point: rowEdge, zoom: 0.2871, smallScreen: true, allowFinger: false, currentMonth: 10), .date(day(2026, 10, 15)), "DateTap gutter: iPhone, finger off → the whole row")
    checkEqual(DateTap.target(layout: year, point: rowEdge, zoom: 0.607, smallScreen: false, allowFinger: false, currentMonth: 10), .date(day(2026, 10, 15)), "DateTap gutter: iPad, finger off → the whole row")
    checkEqual(DateTap.target(layout: year, point: rowEdge, zoom: 0.607, smallScreen: false, allowFinger: true, currentMonth: 10), nil, "DateTap gutter: iPad, finger on → the number only")
    checkEqual(DateTap.target(layout: year, point: CGPoint(x: 20, y: 870), zoom: 0.607, smallScreen: false, allowFinger: true, currentMonth: 10), .date(day(2026, 10, 15)), "DateTap gutter: iPad, finger on, on the number")
    checkEqual(DateTap.target(layout: year, point: row31, zoom: 0.2871, smallScreen: true, allowFinger: true, currentMonth: 11), nil, "DateTap gutter: 31 in November → nil")
    checkEqual(DateTap.target(layout: year, point: rowEdge, zoom: 0.2871, smallScreen: true, allowFinger: true, currentMonth: 0), nil, "DateTap gutter: no current month → nil")
    // Chips first on the year page.
    let busyYear = yearLayout(demo)
    for chip in busyYear.chips {
        let p = CGPoint(x: chip.frame.midX, y: chip.frame.midY)
        checkEqual(DateTap.target(layout: busyYear, point: p, zoom: 0.2871, smallScreen: true, allowFinger: true, currentMonth: 10), busyYear.hit(at: p), "DateTap year: a chip keeps its hit (\(chip.title) \(chip.day))")
    }

    // Week and day: unchanged (`hit(at:)` whatever the zoom and the settings).
    let week = weekLayout(demo)
    let dayPage = dayLayout(demo)
    var rng = Rng(seed: 0x0D47_E7A9)
    for _ in 0..<40 {
        let p = CGPoint(x: CGFloat(rng.double()) * 1500 - 50, y: CGFloat(rng.double()) * 3200 - 50)
        let small = rng.int(2) == 0
        let finger = rng.int(2) == 0
        checkEqual(DateTap.target(layout: week, point: p, zoom: 0.3, smallScreen: small, allowFinger: finger, currentMonth: 10), week.hit(at: p), "DateTap week = hit(at:) at \(p)")
        checkEqual(DateTap.target(layout: dayPage, point: p, zoom: 0.3, smallScreen: small, allowFinger: finger, currentMonth: 10), dayPage.hit(at: p), "DateTap day = hit(at:) at \(p)")
    }
    for box in week.timedBoxes {
        checkEqual(DateTap.target(layout: week, point: CGPoint(x: box.frame.midX, y: box.frame.midY), zoom: 0.5, smallScreen: false, allowFinger: false, currentMonth: 10), .timedBox(box.eventId), "DateTap week: a box (\(box.title))")
    }
}

// MARK: - 1.1: the stroke budget (K-9, M7A_CONTRACT D5, §5)

section("stroke budget (1.1)")
do {
    checkEqual(StrokeBudget.noticeAt, 15_000, "noticeAt")
    checkEqual(StrokeBudget.refuseAt, 19_000, "refuseAt")
    checkEqual(StrokeBudget.legacyReadCap, 20_000, "legacyReadCap (1.0)")
    checkEqual(StrokeBudget.readCap, 60_000, "readCap (1.1)")
    checkEqual(InkPage.maxStrokes, 60_000, "InkPage.maxStrokes is 60,000 in 1.1")
    checkEqual(InkPage.maxTombstones, 200_000, "InkPage.maxTombstones is unchanged")
    checkEqual(WebImport.maxStrokesPerPage, 20_000, "WebImport.maxStrokesPerPage keeps 20,000")

    // budgetCount counts the strokes of an unknown tool.
    var counted = InkPage(pageId: "d-2026-10-07")
    for i in 0..<3 { counted.add(stroke("live-\(i)", cell: .grid)) }
    counted.add(stroke("gone", cell: .grid))
    counted.remove(ids: ["gone"], at: 1_790_000_000_000)
    counted.unknownStrokes["tape-1"] = .object(["id": .string("tape-1"), "cell": .string("extra"), "tool": .string("tape"), "pts": .array([])])
    counted.unknownStrokes["tape-2"] = .object(["id": .string("tape-2"), "cell": .string("grid"), "tool": .string("tape"), "pts": .array([])])
    checkEqual(counted.liveStrokeCount, 3, "budget: 3 live strokes")
    checkEqual(counted.budgetCount, 5, "budget: live + unknown tool = 5")
    checkEqual(InkPage(json: counted.jsonValue).budgetCount, 5, "budget: the same after a round trip")
    checkEqual(InkPage(pageId: "y-2026").budgetCount, 0, "budget: an empty page")

    // accepted / crossesNotice.
    checkEqual(StrokeBudget.accepted(incoming: 1, count: 18_999), 1, "accepted: 18,999 + 1")
    checkEqual(StrokeBudget.accepted(incoming: 1, count: 19_000), 0, "accepted: 19,000 + 1 → 0")
    checkEqual(StrokeBudget.accepted(incoming: 1, count: 19_001), 0, "accepted: 19,001 + 1 → 0")
    checkEqual(StrokeBudget.accepted(incoming: 2, count: 18_999), 1, "accepted: 18,999 + 2 → 1")
    checkEqual(StrokeBudget.accepted(incoming: 5, count: 18_995), 5, "accepted: up to 19,000 exactly")
    checkEqual(StrokeBudget.accepted(incoming: 3, count: 0), 3, "accepted: an empty page")
    checkEqual(StrokeBudget.accepted(incoming: 0, count: 25_000), 0, "accepted: nothing incoming")
    checkEqual(StrokeBudget.accepted(incoming: -1, count: 0), 0, "accepted: a negative count is 0")
    checkEqual(StrokeBudget.crossesNotice(from: 14_999, to: 15_000), true, "crossesNotice: 14,999 → 15,000")
    checkEqual(StrokeBudget.crossesNotice(from: 10, to: 20_000), true, "crossesNotice: 10 → 20,000")
    checkEqual(StrokeBudget.crossesNotice(from: 15_000, to: 15_001), false, "crossesNotice: already over")
    checkEqual(StrokeBudget.crossesNotice(from: 14_999, to: 14_999), false, "crossesNotice: still below")
    checkEqual(StrokeBudget.crossesNotice(from: 15_000, to: 15_000), false, "crossesNotice: no change at 15,000")
    checkEqual(StrokeBudget.crossesNotice(from: 16_000, to: 14_000), false, "crossesNotice: going down")

    // largest / pageLabel / countText.
    let entries = [StrokeBudget.Entry(pageId: "m1-2026-10", strokes: 3, tombstones: 1),
                   StrokeBudget.Entry(pageId: "y-2026", strokes: 5, tombstones: 0),
                   StrokeBudget.Entry(pageId: "d-2026-10-07", strokes: 5, tombstones: 2)]
    checkEqual(StrokeBudget.largest(entries), entries[2], "largest: a tie → the smaller pageId")
    checkEqual(StrokeBudget.largest([entries[0]]), entries[0], "largest: one page")
    checkEqual(StrokeBudget.largest([]), nil, "largest: no page → nil")
    checkEqual(StrokeBudget.largest([StrokeBudget.Entry(pageId: "y-2026", strokes: 0, tombstones: 9)]), nil, "largest: every page 0 → nil")
    checkEqual(StrokeBudget.pageLabel("y-2026"), "年のページ（2026年）", "pageLabel: year")
    checkEqual(StrokeBudget.pageLabel("m1-2026-10"), "月のページ（2026年10月）", "pageLabel: month")
    checkEqual(StrokeBudget.pageLabel("w-2026-10-05"), "週のページ（2026年10月5日〜10月11日）", "pageLabel: week")
    checkEqual(StrokeBudget.pageLabel("w-2026-12-28"), "週のページ（2026年12月28日〜2027年1月3日）", "pageLabel: a week across the year end")
    checkEqual(StrokeBudget.pageLabel("d-2026-10-07"), "日のページ（2026年10月7日）", "pageLabel: day")
    checkEqual(StrokeBudget.pageLabel("d-2026-11-03"), "日のページ（2026年11月3日）", "pageLabel: a holiday (no holiday name)")
    checkEqual(StrokeBudget.pageLabel("wb-2026-10-05"), "wb-2026-10-05", "pageLabel: an unreadable id as it is")
    checkEqual(StrokeBudget.pageLabel("d-2026-02-30"), "d-2026-02-30", "pageLabel: an invalid date as it is")
    checkEqual(StrokeBudget.pageLabel(""), "", "pageLabel: empty")
    checkEqual(StrokeBudget.countText(0), "0 本", "countText 0")
    checkEqual(StrokeBudget.countText(3), "3 本", "countText 3")
    checkEqual(StrokeBudget.countText(999), "999 本", "countText 999")
    checkEqual(StrokeBudget.countText(1000), "1,000 本", "countText 1,000")
    checkEqual(StrokeBudget.countText(12_345), "12,345 本", "countText 12,345")
    checkEqual(StrokeBudget.countText(20_500), "20,500 本", "countText 20,500")
    checkEqual(StrokeBudget.countText(1_234_567), "1,234,567 本", "countText 1,234,567")
    checkEqual(StrokeBudget.countText(-1234), "-1,234 本", "countText −1,234")

    // PageNavigation.parse.
    func parsed(_ id: String) -> String {
        guard let p = PageNavigation.parse(pageId: id) else { return "nil" }
        return "\(p.kind.rawValue) \(p.focus)"
    }
    checkEqual(parsed("d-2026-10-07"), "day 2026-10-07", "parse: day")
    checkEqual(parsed("w-2026-10-05"), "week 2026-10-05", "parse: week")
    checkEqual(parsed("m1-2026-10"), "month 2026-10-01", "parse: month → the 1st")
    checkEqual(parsed("y-2026"), "year 2026-01-01", "parse: year → January 1")
    for bad in ["wb-2026-10-05", "d-2026-13-01", "d-2026-02-29", "d-2026-1-7", "d-2026-10-07x", "m1-2026-13", "m1-2026-1", "m1-2026-00",
                "m-2026-10", "y-26", "y-2026x", "y-", "d-", "", "memo", "W-2026-10-05", "d-2026-10-0７"] {
        checkEqual(parsed(bad), "nil", "parse: \"\(bad)\" → nil")
    }
    for kind in PageKind.allCases {
        for d in [day(2026, 10, 7), day(2028, 2, 29), day(2026, 12, 31), day(2027, 1, 1)] {
            let id = PageNavigation.pageId(kind, focus: d)
            let p = PageNavigation.parse(pageId: id)
            checkEqual(p?.kind, kind, "parse(pageId(\(kind), \(d))) kind")
            checkEqual(p.map { PageNavigation.pageId(kind, focus: $0.focus) }, id, "parse(pageId(\(kind), \(d))) round trip")
        }
    }

    // The reader of 1.1 keeps more than 20,000 strokes (§5.1).
    func bigPage(strokes n: Int, unknown u: Int) -> JSONValue {
        var obj: [String: JSONValue] = [:]
        let pts: JSONValue = .array(InkPoint.flat([point(10, 20)]).map { .number($0) })
        for i in 0..<n {
            let id = String(format: "s%05d", i)
            obj[id] = .object(["id": .string(id), "cell": .string("03-05"), "tool": .string("pen"), "color": .string("#1f2937"), "t": .number(1_790_000_000_000), "pts": pts])
        }
        for i in 0..<u {
            let id = String(format: "u%05d", i)
            obj[id] = .object(["id": .string(id), "cell": .string("03-05"), "tool": .string("tape"), "pts": pts])
        }
        return .object(["v": .number(1), "pageId": .string("y-2026"), "strokes": .object(obj), "deleted": .object([:]), "updatedAt": .number(1_790_000_000_000)])
    }
    let p20500 = InkPage(json: bigPage(strokes: 20_300, unknown: 200))
    checkEqual(p20500.strokes.count, 20_300, "reader: 20,300 strokes are all read")
    checkEqual(p20500.unknownStrokes.count, 200, "reader: 200 unknown-tool strokes are all read")
    checkEqual(p20500.budgetCount, 20_500, "reader: budgetCount 20,500")
    let p60001 = InkPage(json: bigPage(strokes: 60_001, unknown: 0))
    checkEqual(p60001.strokes.count, 60_000, "reader: 60,001 strokes → 60,000")
    checkEqual(p60001.strokes["s60000"] == nil, true, "reader: the last key in key order is dropped")
    checkEqual(p60001.strokes["s00000"] != nil && p60001.strokes["s59999"] != nil, true, "reader: the first 60,000 keys are kept")
    let mixed = InkPage(json: bigPage(strokes: 59_995, unknown: 10))
    checkEqual(mixed.budgetCount, 60_000, "reader: strokes + unknown tools are capped together at 60,000")
    checkEqual(mixed.strokes.count, 59_995, "reader: the pen strokes (\"s…\") come first in key order")
    checkEqual(mixed.unknownStrokes.count, 5, "reader: then the unknown tools (\"u…\")")
    checkEqual(mixed.deleted.count, 0, "reader: the cap makes no tombstone")

    // The import check (§5.2).
    func ids(_ prefix: String, _ n: Int) -> Set<String> { Set((0..<n).map { "\(prefix)\($0)" }) }
    let local = ids("a", 19_990)
    var incoming = InkPage(pageId: "y-2026")
    for i in 0..<10 { incoming.add(stroke("n\(i)", cell: CellKey(raw: "03-05"))) }
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: local, incoming: incoming), nil, "import: 19,990 + 10 = 20,000 → nil")
    incoming.add(stroke("n10", cell: CellKey(raw: "03-05")))
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: local, incoming: incoming), 20_001, "import: 19,990 + 11 = 20,001")
    var same = InkPage(pageId: "y-2026")
    for i in 0..<20 { same.add(stroke("a\(i)", cell: CellKey(raw: "03-05"))) }
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: local, incoming: same), nil, "import: the same ids are not counted twice")
    var withTombstone = incoming
    withTombstone.remove(ids: ["a0"], at: 1_790_000_000_000)
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: local, incoming: withTombstone), nil, "import: a tombstone of the import takes away a local stroke")
    var withUnknown = incoming
    withUnknown.unknownStrokes["tape-9"] = .object(["id": .string("tape-9"), "tool": .string("tape")])
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: local, incoming: withUnknown), 20_002, "import: unknown-tool strokes count")
    checkEqual(StrokeBudget.importExceedsLegacyCap(localIds: [], incoming: InkPage(pageId: "y-2026")), nil, "import: nothing → nil")

    // The web import keeps reading at most 20,000 strokes of one page.
    var webStrokes: [String] = []
    webStrokes.reserveCapacity(20_001)
    for i in 0..<20_001 {
        webStrokes.append(String(format: "\"w%05d\": { \"id\": \"w%05d\", \"tool\": \"pen\", \"pts\": [10, 20, 0.5] }", i, i))
    }
    let webText = webExportText(pageId: "y-2026", strokes: "{" + webStrokes.joined(separator: ",") + "}")
    if let doc = try? webDoc(webText) {
        checkEqual(doc.pages.first?.strokes.count, 20_000, "web import: one page still reads 20,000 strokes")
        checkEqual(doc.pages.first?.strokes.last?.id, "w19999", "web import: the first 20,000 ids in key order")
    } else {
        check(false, "web import: the 20,001-stroke export parses")
    }
}

// MARK: - 1.1: compatibility with 1.0 (K-7, M7A_CONTRACT §1.4, §7.1; the same checks run in Tests/Compat10Tests)
//
// The frozen copy of the 1.0 InkModel (Tests/Compat10) is unchanged, K's fixtures are what the new
// code writes, `Compat10Checks.run` passes item by item on the fixtures (K's large ones made again in
// a temporary folder), and the 1.1 side of the contract's table holds for the same files.

section("compat with 1.0 (K-7)")
do {
    let fm = FileManager.default
    let kitTests = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()   // KitChecks/
        .deletingLastPathComponent()   // Sources/
        .deletingLastPathComponent()   // TegakiKit/
        .appendingPathComponent("Tests", isDirectory: true)

    // The frozen copy: every file of FROZEN.sha256 has its digest, and every copy is listed.
    let frozen = kitTests.appendingPathComponent("Compat10", isDirectory: true)
    let digestLines = ((try? String(contentsOf: frozen.appendingPathComponent("FROZEN.sha256"), encoding: .utf8)) ?? "")
        .split(separator: "\n").map { $0.split(separator: " ", omittingEmptySubsequences: true).map(String.init) }
    check(digestLines.count == 11 && digestLines.allSatisfy { $0.count == 2 }, "frozen copy: FROZEN.sha256 lists the 11 copies")
    for line in digestLines where line.count == 2 {
        let data = try? Data(contentsOf: frozen.appendingPathComponent(line[1]))
        checkEqual(data.map(CompatFixtures.sha256Hex), line[0], "frozen copy: \(line[1]) is unchanged (FROZEN.sha256)")
    }
    let copies = ((try? fm.contentsOfDirectory(atPath: frozen.path)) ?? []).filter { $0.hasSuffix(".swift") }.sorted()
    checkEqual(copies, digestLines.map { $0.last ?? "" }.sorted(), "frozen copy: every copy (Checks/ aside) is in FROZEN.sha256")

    // K's fixtures are what the new code writes (byte for byte), digests.json included.
    let committed = CompatFixtures.committedFolder
    for (name, data) in CompatFixtures.make() {
        check((try? Data(contentsOf: committed.appendingPathComponent(name))) == data, "compat11: \(name) is what CompatFixtures.make() writes")
    }
    check((try? Data(contentsOf: committed.appendingPathComponent(CompatFixtures.digests))) == CompatFixtures.digestsData(),
          "compat11: digests.json holds the sha256 of the large fixtures made again")
    checkEqual(CompatFixtures.smallNames, Compat10Checks.smallFixtures, "compat11: the two lists of K's small fixtures agree")
    checkEqual(CompatFixtures.largeNames, Compat10Checks.largeFixtures, "compat11: the two lists of K's large fixtures agree")

    // Compat10Checks, item by item, on the committed fixtures + the large ones made again.
    let folder = fm.temporaryDirectory.appendingPathComponent("KitChecks-compat11-\(UUID().uuidString)", isDirectory: true)
    defer { try? fm.removeItem(at: folder) }
    do {
        try CompatFixtures.prepare(from: committed, into: folder)
        let result = Compat10Checks.run(fixtures: folder) { name, ok in check(ok, "compat10: \(name)") }
        print("   compat10: \(result.passed + result.failed) checks, \(result.failed) failed")
        // A folder with K's small fixtures and digests.json but no large fixture: each missing one fails.
        let small = fm.temporaryDirectory.appendingPathComponent("KitChecks-compat11-small-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: small) }
        try fm.createDirectory(at: small, withIntermediateDirectories: true)
        for name in CompatFixtures.smallNames + [CompatFixtures.digests] {
            try fm.copyItem(at: committed.appendingPathComponent(name), to: small.appendingPathComponent(name))
        }
        var missingNames: [String] = []
        let missing = Compat10Checks.run(fixtures: small) { name, ok in if !ok { missingNames.append(name) } }
        check(CompatFixtures.largeNames.allSatisfy { large in missingNames.contains { $0.hasPrefix(large) } } && missing.failed >= 3,
              "compat10: a folder without the large fixtures fails for each of them (\(missing.failed) failures)")
    } catch {
        check(false, "compat10: preparing the fixture folder (\(error))")
    }

    // The 1.1 side of the table (the new code reading the same files).
    func fixture(_ name: String) -> Data? {
        (try? Data(contentsOf: folder.appendingPathComponent(name)))
    }
    func new(_ name: String) -> InkPage? {
        fixture(name).flatMap { try? InkPageCodec.decode($0) }
    }
    func old(_ name: String) -> InkPageV10? {
        fixture(name).flatMap { try? InkPageCodecV10.decode($0) }
    }
    func center(_ s: InkStroke, in layout: any PageLayout) -> CGPoint? {
        guard let origin = layout.cells[s.cell]?.origin, let b = s.paperBounds(cellOrigin: origin) else { return nil }
        return CGPoint(x: b.midX, y: b.midY)
    }
    /// Every stroke sits in the cell 1.1 gives its centre and would not be dropped by 1.1.
    func writtenBy11(_ page: InkPage, _ layout: any PageLayout) -> Bool {
        page.liveStrokes.allSatisfy { s in
            guard let c = center(s, in: layout) else { return false }
            return layout.inkCell(forCenter: c) == s.cell && PaperGrowth.drop(center: c, in: layout) == nil
        }
    }

    // Every page fixture (the large ones below): 1.1 reads what 1.0 writes, and both write the same bytes.
    let pageNames = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? [])
        .filter { $0.hasSuffix(".json") && $0 != CompatFixtures.digests && $0 != CompatFixtures.export11 && !CompatFixtures.largeNames.contains($0) }
        .sorted()
    for name in pageNames {
        guard let o = old(name), let back = try? InkPageCodecV10.encode(o) else {
            check(false, "1.1 side: \(name) reads on 1.0")
            continue
        }
        let n = try? InkPageCodec.decode(back)
        check(n.flatMap { try? InkPageCodec.encode($0) } == back, "1.1 side: \(name) as 1.0 writes it is read and written back unchanged by 1.1")
    }

    if let day = new(CompatFixtures.dayPage), let day10 = old(CompatFixtures.dayPage) {
        let layout = CompatFixtures.dayLayout(CompatFixtures.dayKey, ink: day.inkBottoms())
        checkEqual(layout.extra.height, 6005, "1.1 side: d-2026-11-02 extra is 6,005 (5,955 + 50)")
        check(writtenBy11(day, layout), "1.1 side: d-2026-11-02 every stroke is in the cell 1.1 gives it and inside the cap")
        checkEqual(day.budgetCount, 15, "1.1 side: d-2026-11-02 budget 14 + the unknown tool")
        if let from10 = new(CompatFixtures.dayFrom10), let from10V10 = old(CompatFixtures.dayFrom10) {
            let a = try? InkPageCodec.encode(InkPage.merge(day, from10))
            let b = try? InkPageCodec.encode(InkPage.merge(from10, day))
            let c = try? InkPageCodecV10.encode(InkPageV10.merge(day10, from10V10))
            check(a != nil && a == b && a == c, "1.1 side: d-2026-11-02 + from10 merge to the same bytes in 1.1 (both orders) and in 1.0")
        }
    }
    if let moved = new(CompatFixtures.dayMoved) {
        let layout = CompatFixtures.dayLayout(CompatFixtures.movedDayKey, ink: moved.inkBottoms())
        let copy = moved.liveStrokes.first { $0.cell == .extra }
        check(copy != nil && layout.cells[.extra] != nil && writtenBy11(moved, layout), "1.1 side: d-2026-11-04 the moved copy is in extra and 1.1 draws it")
    }
    if let month = new(CompatFixtures.monthPage) {
        let layout = CompatFixtures.monthLayout(2026, 11, ink: month.inkBottoms())
        checkEqual(layout.memo.height, 6040, "1.1 side: m1-2026-11 memo is 6,040 (b + 50 wins)")
        check(writtenBy11(month, layout), "1.1 side: m1-2026-11 every stroke is in the cell 1.1 gives it and inside the cap")
    }
    if let from10 = new(CompatFixtures.monthFrom10) {
        let layout = CompatFixtures.monthLayout(2026, 12, ink: from10.inkBottoms())
        checkEqual(layout.memo.height, 6470, "1.1 side: m1-2026-12.from10 memo is 6,470 (the 1.0 line stays visible)")
        checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: layout.memo.minY + 6100), in: layout), .beyondCap,
                   "1.1 side: m1-2026-12.from10 a new stroke centred at 6,100 is beyondCap")
        checkEqual(PaperGrowth.drop(center: CGPoint(x: 700, y: layout.memo.minY + 5900), in: layout), nil,
                   "1.1 side: m1-2026-12.from10 a new stroke centred at 5,900 is kept")
    }
    if let legacy = new(CompatFixtures.weekLegacy), let legacy10 = old(CompatFixtures.weekLegacy) {
        let a = try? InkPageCodec.encode(BandMigration.migrate(legacy))
        let b = try? InkPageCodecV10.encode(BandMigrationV10.migrate(legacy10))
        check(a != nil && a == b, "1.1 side: w-2026-11-02 the new BandMigration moves the band stroke exactly as 1.0 does")
        checkEqual(BandMigration.migrate(legacy).liveStrokes.first?.points.first?.x, 455.7, "1.1 side: w-2026-11-02 x0 455.7 on grid")
    }
    if let p = new(CompatFixtures.n15000) {
        checkEqual(p.budgetCount, 15_000, "1.1 side: y-2026.n15000 budgetCount 15,000")
    }
    if let data = fixture(CompatFixtures.n20500), let p = try? InkPageCodec.decode(data) {
        checkEqual(p.budgetCount, 20_500, "1.1 side: y-2026.n20500 1.1 reads all 20,500 (budgetCount)")
        checkEqual(p.unknownStrokes.count, 200, "1.1 side: y-2026.n20500 with the 200 unknown-tool strokes")
        if let truncated = old(CompatFixtures.n20500), let written = try? InkPageCodecV10.encode(truncated),
           let back = try? InkPageCodec.decode(written) {
            checkEqual(back.budgetCount, 20_000, "1.1 side: y-2026.n20500 what 1.0 writes back has 20,000")
            let restored = InkPage.merge(p, back)
            check(restored.budgetCount == 20_500 && restored.deleted.isEmpty && (try? InkPageCodec.encode(restored)) == data,
                  "1.1 side: y-2026.n20500 merged with the 1.1 page it is 20,500 again, no tombstone, the original bytes")
            check(restored.contentDiffers(from: back), "1.1 side: y-2026.n20500 the restored page differs from 1.0's (so 1.1 sends it again)")
        } else {
            check(false, "1.1 side: y-2026.n20500 1.0 reads and writes it")
        }
    }
    if let data = fixture(CompatFixtures.tomb200500), let p = try? InkPageCodec.decode(data) {
        checkEqual(p.deleted.count, InkPage.maxTombstones, "1.1 side: y-2026.tomb200500 1.1 also keeps 200,000 tombstones")
    }
    if let data = fixture(CompatFixtures.export11), let json = try? JSONValue.parse(data), let json10 = try? JSONValueV10.parse(data),
       let doc = try? AppExport.parse(json: json), let doc10 = try? AppExportV10.parse(json: json10) {
        check(AppExport.encode(doc) == data && AppExportV10.encode(doc10) == data,
              "1.1 side: export-1.1 1.0 and 1.1 write the same export bytes")
        check(doc.pages.count == 3 && zip(doc.pages, doc10.pages).allSatisfy { (try? InkPageCodec.encode($0.0)) == (try? InkPageCodecV10.encode($0.1)) },
              "1.1 side: export-1.1 1.0 and 1.1 read the same pages")
        if case .app(let streamed, let skipped)? = try? InkImport.parse(data) {
            check(streamed == doc && skipped == 0, "1.1 side: export-1.1 the streamed import reads what AppExport.parse reads")
        } else {
            check(false, "1.1 side: export-1.1 the streamed import reads it")
        }
    } else {
        check(false, "1.1 side: export-1.1 parses on 1.0 and 1.1")
    }
    check(!BandMigration.isBandCell(.extra) && !BandMigrationV10.isBandCell(CellKeyV10(raw: CellKey.extra.raw)),
          "1.1 side: K-1 extra is no band cell for 1.1 nor for 1.0")
}

runSpanChecks() // 1.3: the joined pages, section "span (1.3)" (SpanChecks.swift, docs/M7C_CONTRACT.md §10.1)
runSpanInkChecks() // 1.3: their ink, section "span ink (1.3)" (SpanInkChecks.swift, docs/M7C_CONTRACT.md §10.1)
runWeekMemoChecks() // 1.3: the week memo, section "week memo (1.3)" (WeekMemoChecks.swift, docs/M7C_CONTRACT.md §5, §10.1)
runOverviewCapChecks() // 1.3: the iPhone's landscape cap (P-B6 イ), section "overview cap (1.3)" (OverviewCapChecks.swift, docs/M7C_CONTRACT.md §3.6, §10.1)
runDuoChecks() // 1.4: the iPhone Duo's span plans, section "duo (1.4)" (DuoChecks.swift, docs/M7D_CONTRACT.md §4.6, §4.7, §6)
runWindowFingerChecks() // 1.4: WindowClass and FingerDefault, section "window & finger (1.4)" (WindowFingerChecks.swift, docs/M7D_CONTRACT.md §4.3, §4.4, §4.7, §4.8, §6)
runSpanMonthYearChecks() // 1.4.3: the joined months and years, section "span month & year (1.4.3)" (SpanMonthYearChecks.swift, docs/R1_4_3_CONTRACT.md §11.1)
runCompatSpan143Checks() // 1.4.3: the month's and the year's joined-path fixtures, section "compat-span-143 (1.4.3)" (CompatSpan143Checks.swift, docs/R1_4_3_CONTRACT.md §8.3)
runEventDragChecks() // 1.5: moving an event with a finger, section "event drag (1.5)" (EventDragChecks.swift, docs/R1_5_CONTRACT.md §5.4)
runPaperItemChecks() // 1.7: the items (photos, PDFs, labels) and the compat-span-17 fixtures, section "paper items (1.7)" (PaperItemChecks.swift, docs/R1_7_CONTRACT.md §4.2, §5.4)
runCardPageChecks() // 1.8: the page ids wa-, da-, dc-, ec- and their cells, section "card pages (1.8)" (CardPageChecks.swift, docs/R1_8_CONTRACT.md §5.1, §5.4)
runCompatReliefChecks() // 1.8: the compat-relief fixtures, section "compat-relief (1.8)" (CompatRelief18Checks.swift, docs/R1_8_CONTRACT.md §5.4)
runReliefChecks() // 1.8: the relief's colours, levels, hand, sizes, band, gather rules, day table and motion, section "relief (1.8)" (ReliefChecks.swift, docs/R1_8_CONTRACT.md §5.4)

// MARK: - 1.2: the languages (docs/M7B_CONTRACT.md §0, §2.1, 0-1, 0-2, 0-8, §7.1)

section("languages (1.2)")
do {
    // resolve: the names of §0, then case, "_", an extension, the languages without a table, nil, "".
    let names: [(String?, UILanguage)] = [
        ("ja", .ja), ("en", .en), ("en-GB", .en),
        ("zh-Hans", .zhHans), ("zh-CN", .zhHans), ("zh-SG", .zhHans),
        ("zh-Hant", .zhHant), ("zh-TW", .zhHant), ("zh-HK", .zhHant), ("zh-MO", .zhHant), ("yue-Hant", .zhHant),
        ("ko", .ko), ("fr", .fr), ("fr-CA", .fr), ("de", .de), ("de-CH", .de),
        ("es", .es), ("es-419", .es), ("es-MX", .es), ("it", .it),
        ("pt", .ptBR), ("pt-BR", .ptBR), ("pt-PT", .ptBR),
        ("pt_PT", .ptBR), ("ZH-hant-hk", .zhHant), ("JA_jp", .ja),
        ("th", .en), ("ar", .en), (nil, .en), ("", .en),
    ]
    check(names.count == 30, "languages: the 30 names of §7.1")
    for (name, expected) in names {
        checkEqual(UILanguage.resolve(name), expected, "languages: resolve(\(name.map { "\"\($0)\"" } ?? "nil"))")
    }
    checkEqual(UILanguage.allCases.map(\.rawValue), ["ja", "en", "zh-Hans", "zh-Hant", "ko", "fr", "de", "es", "it", "pt-BR"],
               "languages: the ten raw values (the .lproj names) in the order of O-1")
    for language in UILanguage.allCases {
        checkEqual(UILanguage.resolve(language.rawValue), language, "languages: resolve(\"\(language.rawValue)\") is the same case")
    }
    checkEqual([PluralCategory.one.rawValue, PluralCategory.other.rawValue], ["one", "other"], "languages: the plural forms are \"one\" and \"other\" (the key suffixes)")

    // pluralCategory (0-8): which of 0, 1, 2, 5, 21 are one.
    let ones: [UILanguage: [Int]] = [.ja: [], .ko: [], .zhHans: [], .zhHant: [], .en: [1], .de: [1], .es: [1], .it: [1], .fr: [0, 1], .ptBR: [0, 1]]
    for language in UILanguage.allCases {
        for n in [0, 1, 2, 5, 21] {
            let expected: PluralCategory = (ones[language] ?? []).contains(n) ? .one : .other
            checkEqual(language.pluralCategory(n), expected, "languages: pluralCategory(\(n)) of \(language.rawValue)")
        }
    }

    // locale(region:): "<rawValue>_<region>", the language alone without a region, pt_<region> for pt-BR.
    func parts(_ locale: Locale) -> String {
        [locale.language.languageCode?.identifier ?? "-", locale.language.script?.identifier ?? "-",
         locale.region?.identifier ?? "-", locale.variant?.identifier ?? "-"].joined(separator: " ")
    }
    checkEqual(UILanguage.en.locale(region: "JP").identifier, "en_JP", "languages: .en, JP → en_JP")
    checkEqual(parts(UILanguage.zhHant.locale(region: "HK")), "zh Hant HK -", "languages: .zhHant, HK → zh-Hant_HK")
    checkEqual(parts(UILanguage.zhHans.locale(region: "TW")), "zh Hans TW -", "languages: .zhHans, TW keeps Hans")
    checkEqual(parts(UILanguage.zhHant.locale(region: "US")), "zh Hant US -", "languages: .zhHant, US keeps Hant")
    checkEqual(UILanguage.ja.locale(region: nil).identifier, "ja", "languages: .ja without a region → ja")
    checkEqual(UILanguage.ja.locale(region: "").identifier, "ja", "languages: .ja with an empty region → ja")
    checkEqual(parts(UILanguage.ptBR.locale(region: nil)), "pt Latn BR -", "languages: .ptBR without a region → pt-BR")
    checkEqual(parts(UILanguage.ptBR.locale(region: "PT")), "pt Latn PT -", "languages: .ptBR, PT → pt_PT (not the region BR with a variant)")
    checkEqual(parts(UILanguage.ptBR.locale(region: "US")), "pt Latn US -", "languages: .ptBR, US → pt_US")
    checkEqual(UILanguage.de.locale(region: "CH").identifier, "de_CH", "languages: .de, CH → de_CH")

    // isCJK.
    for language in UILanguage.allCases {
        checkEqual(language.isCJK, [.ja, .zhHans, .zhHant, .ko].contains(language), "languages: isCJK of \(language.rawValue)")
    }
}

// MARK: - 1.2: the Kit's strings (docs/M7B_CONTRACT.md §2.3, §2.6, D4, D5, §7.1)
//
// KitStrings is generated by tools/l10n/build.py from tools/l10n/source/kit-*.json and the
// translations. The translations (X) come after the keys are fixed, so until then a key has its ja
// text only; a key with some languages but not all is a mistake (lint L-2 is the gate in CI).

section("kit strings (1.2)")
do {
    let keys = KitStrings.keys
    let others = UILanguage.allCases.filter { $0 != .ja }
    check(!keys.isEmpty && keys == keys.sorted() && Set(keys).count == keys.count, "kit strings: the keys are sorted and unique")

    // K's keys (kit-K.json; the ja-only patterns are not in `keys`).
    let kitK = ["kit.app.name", "kit.layout.more.one", "kit.layout.more.other", "kit.layout.tailPrefix", "kit.layout.timeRange"]
        + (0..<7).map { "kit.weekday.letter.\($0)" }
        + ["kit.plan.monthly", "kit.plan.yearly", "kit.plan.perPeriod.monthly", "kit.plan.perPeriod.yearly", "kit.plan.savings.one", "kit.plan.savings.other",
           "kit.plan.status.subscribedGrace", "kit.plan.status.subscribed", "kit.plan.status.trial", "kit.plan.status.notSubscribed", "kit.plan.status.expired",
           "kit.plan.status.billingRetry", "kit.plan.status.revoked", "kit.plan.status.unknown", "kit.plan.date.graceUntil", "kit.plan.date.renews", "kit.plan.date.expires",
           "kit.plan.date.trialEndsPaid", "kit.plan.date.trialEnds", "kit.plan.note.notSubscribed", "kit.plan.note.expired", "kit.plan.note.billingRetry", "kit.plan.note.revoked",
           "kit.plan.note.unknown", "kit.plan.badge.readOnly", "kit.plan.cancelPath", "kit.plan.paymentPath", "kit.legal.appleEULATitle", "kit.budget.page.year", "kit.budget.page.month",
           "kit.budget.page.week", "kit.budget.page.day", "kit.budget.count.one", "kit.budget.count.other", "kit.export.jsonFileName", "kit.export.kind.month", "kit.export.kind.week",
           "kit.export.kind.day", "kit.export.kind.year"]
    for key in kitK {
        check(keys.contains(key), "kit strings: \(key) is a key of all ten languages")
    }
    let jaOnly = ["kit.date.ja.dayTitle", "kit.date.ja.shortDay", "kit.date.ja.monthTitle", "kit.date.ja.yearTitle",
                  "kit.date.ja.weekTitle", "kit.date.ja.weekTitleCrossYear", "kit.date.ja.weekTitleCompact",
                  "kit.date.ja.weekdayFull", "kit.date.ja.monthName", "kit.date.ja.plainDay"]
    for key in jaOnly {
        check(!keys.contains(key) && KitStrings.value(key, .ja) != nil && others.allSatisfy { KitStrings.value(key, $0) == nil },
              "kit strings: \(key) is ja only (D6)")
    }

    // Every key has a text that is not empty in all ten languages (§7.1).
    for key in keys {
        let have = UILanguage.allCases.filter { !(KitStrings.value(key, $0) ?? "").isEmpty }
        check(have.count == UILanguage.allCases.count,
              "kit strings: \(key) has all ten languages (it has \(have.map(\.rawValue).joined(separator: " ")))")
    }

    // The placeholders (%@, %n$@) are the same in every language of a key.
    func placeholders(_ text: String) -> [String] {
        var found: [String] = []
        let digits: ClosedRange<Unicode.Scalar> = "0"..."9"
        let scalars = Array(text.unicodeScalars)
        var i = 0
        while i < scalars.count {
            if scalars[i] == "%" {
                var j = i + 1
                while j < scalars.count, digits.contains(scalars[j]) { j += 1 }
                if j < scalars.count, j == i + 1, scalars[j] == "@" {
                    found.append("%@")
                    i = j + 1
                    continue
                }
                if j > i + 1, j + 1 < scalars.count, scalars[j] == "$", scalars[j + 1] == "@" {
                    found.append("%" + String(String.UnicodeScalarView(scalars[(i + 1)..<j])) + "$@")
                    i = j + 2
                    continue
                }
            }
            i += 1
        }
        return found.sorted()
    }
    for key in keys {
        let ja = placeholders(KitStrings.value(key, .ja) ?? "")
        let differ = others.filter { language in KitStrings.value(key, language).map { placeholders($0) != ja } ?? false }
        check(differ.isEmpty, "kit strings: \(key) has the placeholders of ja \(ja) in every language (not in \(differ.map(\.rawValue)))")
    }
    // Plural keys come in pairs, and ja, ko, zh have the same text in both.
    for key in keys where key.hasSuffix(".one") || key.hasSuffix(".other") {
        let base = key.hasSuffix(".one") ? String(key.dropLast(4)) : String(key.dropLast(6))
        check(keys.contains(base + ".one") && keys.contains(base + ".other"), "kit strings: \(key) has its pair")
        if key.hasSuffix(".one") {
            for language in [UILanguage.ja, .ko, .zhHans, .zhHant] {
                checkEqual(KitStrings.value(base + ".one", language), KitStrings.value(base + ".other", language),
                           "kit strings: \(base).one and .other are the same in \(language.rawValue)")
            }
        }
    }

    // The fallback: a language without the key gives en, then the key itself.
    for language in UILanguage.allCases {
        let wrong = keys.filter { KitStrings.text($0, language) != (KitStrings.value($0, language) ?? KitStrings.value($0, .en) ?? $0) }
        check(wrong.isEmpty, "kit strings: text in \(language.rawValue) is the language's text, else en, else the key (\(wrong))")
    }
    checkEqual(KitStrings.text("kit.no.such.key", .ja), "kit.no.such.key", "kit strings: a missing key gives the key (ja)")
    checkEqual(KitStrings.text("kit.no.such.key", .de), "kit.no.such.key", "kit strings: a missing key gives the key (de)")

    // format and plural (a template that is no key is its own text, so it shows how format fills).
    checkEqual(KitStrings.format("kit.date.ja.monthTitle", .ja, ["2026", "10"]), "2026年10月", "kit strings: format fills %1$@ %2$@")
    checkEqual(KitStrings.format("%2$@ %1$@", .ja, ["a", "b"]), "b a", "kit strings: format takes %n$@ in any order")
    checkEqual(KitStrings.format("%@ and %@", .en, ["a", "b"]), "a and b", "kit strings: format takes %@ in order")
    checkEqual(KitStrings.format("%@ / %@", .en, ["a"]), "a / %@", "kit strings: a placeholder without its argument stays")
    checkEqual(KitStrings.format("100%", .en, []), "100%", "kit strings: a % that is no placeholder stays")
    checkEqual(KitStrings.plural("kit.layout.more", .ja, count: 1, ["1"]), "+1件", "kit strings: plural ja 1")
    checkEqual(KitStrings.plural("kit.layout.more", .ja, count: 12, ["12"]), "+12件", "kit strings: plural ja 12")
    for language in UILanguage.allCases {
        for n in [0, 1, 2] {
            let form = language.pluralCategory(n).rawValue
            checkEqual(KitStrings.plural("kit.layout.more", language, count: n, [String(n)]),
                       KitStrings.format("kit.layout.more." + form, language, [String(n)]),
                       "kit strings: plural picks kit.layout.more.\(form) for \(n) in \(language.rawValue)")
        }
    }

    // LayoutWords (§0, F-5, §3.1 rule 4): the words of 1.1 in ja, the fixed separators, more by the plural rule.
    let ja = LayoutWords.japanese
    check(ja == LayoutWords.of(.ja), "layout words: japanese is of(.ja)")
    checkEqual([ja.moreOne, ja.moreOther, ja.tailPrefix, ja.timeRange], ["+%@件", "+%@件", "〜", "%1$@〜%2$@"], "layout words: the ja words are 1.1's")
    checkEqual(ja.language, .ja, "layout words: japanese is in ja")
    for language in UILanguage.allCases {
        let words = LayoutWords.of(language)
        let (tail, range): (String, String) = language == .ja ? ("〜", "%1$@〜%2$@") : language == .ko ? ("~", "%1$@~%2$@") : ("\u{2013}", "%1$@\u{2013}%2$@")
        checkEqual(words.tailPrefix, tail, "layout words: tailPrefix of \(language.rawValue) (§3.1 rule 4)")
        checkEqual(words.timeRange, range, "layout words: timeRange of \(language.rawValue) (§3.1 rule 4)")
        checkEqual(words.language, language, "layout words: of(\(language.rawValue)) is in that language")
        checkEqual(words.range("9:00", "10:30"), KitStrings.format("kit.layout.timeRange", language, ["9:00", "10:30"]), "layout words: range of \(language.rawValue)")
        checkEqual(words.tail("11:00"), tail + "11:00", "layout words: tail of \(language.rawValue)")
        for n in [0, 1, 2, 5, 21, 99] {
            checkEqual(words.more(n), KitStrings.plural("kit.layout.more", language, count: n, [String(n)]), "layout words: more(\(n)) of \(language.rawValue)")
        }
    }
    checkEqual([LayoutWords.of(.en).range("9:00", "10:30"), LayoutWords.of(.ko).range("9:00", "10:30"), ja.range("9:00", "10:30")],
               ["9:00\u{2013}10:30", "9:00~10:30", "9:00〜10:30"], "layout words: 9:00–10:30, 9:00~10:30, 9:00〜10:30")
    // LayoutWords fills its templates by the rule of KitStrings.format.
    for template in ["%2$@ %1$@", "%@ and %@", "x%1$@y%1$@", "%@ / %@ / %@", "%3$@", "100%", "%%@", "%10$@", "%0$@", "%1$", "%"] {
        var words = ja
        words.timeRange = template
        checkEqual(words.range("a", "b"), KitStrings.format(template, .ja, ["a", "b"]), "layout words: range fills \"\(template)\" as KitStrings.format does")
    }

    // The words of the Kit's functions in every language come from their keys (§2.6); that ja is 1.1's
    // is J-3. What the translations say is not checked here: X writes them after this code (L-2).
    let until = Date(timeIntervalSince1970: 1_790_000_000)
    let oct7 = DayKey(year: 2026, month: 10, day: 7)
    for language in UILanguage.allCases {
        let code = language.rawValue
        func text(_ key: String) -> String { KitStrings.text(key, language) }
        checkEqual(Plan.allCases.flatMap { [PlanText.name($0, language: language), PlanText.perPeriod($0, language: language)] },
                   ["kit.plan.monthly", "kit.plan.perPeriod.monthly", "kit.plan.yearly", "kit.plan.perPeriod.yearly"].map(text), "kit words: plan names in \(code)")
        for months in [1, 2, 4] {
            checkEqual(PlanText.savingsText(months: months, language: language),
                       KitStrings.plural("kit.plan.savings", language, count: months, [DateText.number(months, language)]), "kit words: savingsText(\(months)) in \(code)")
        }
        checkEqual(PlanText.savingsText(months: 0, language: language), nil, "kit words: no savings in \(code)")
        checkEqual(PlanText.yearlyBadge(language: language), PlanText.savingsText(months: 4, language: language), "kit words: yearlyBadge in \(code)")
        let monthly = PlanText.name(.monthly, language: language)
        checkEqual([PlanText.statusTitle(.subscribed(Subscription(plan: .monthly, until: until, willAutoRenew: true, inGrace: true)), language: language),
                    PlanText.statusTitle(.subscribed(Subscription(plan: .monthly, until: until, willAutoRenew: true, inGrace: false)), language: language),
                    PlanText.statusTitle(.trial(Trial(plan: .monthly, until: until, willAutoRenew: true)), language: language)],
                   ["kit.plan.status.subscribedGrace", "kit.plan.status.subscribed", "kit.plan.status.trial"].map { KitStrings.format($0, language, [monthly]) }, "kit words: statusTitle with a plan in \(code)")
        let reasons: [(ReadOnlyReason, String)] = [(.notSubscribed, "notSubscribed"), (.expired, "expired"), (.billingRetry, "billingRetry"), (.revoked, "revoked"), (.unknown, "unknown")]
        checkEqual(reasons.map { PlanText.statusTitle(.readOnly($0.0), language: language) }, reasons.map { text("kit.plan.status." + $0.1) }, "kit words: statusTitle read only in \(code)")
        checkEqual(reasons.map { PlanText.readOnlyNote($0.0, language: language) },
                   reasons.map { KitStrings.format("kit.plan.note." + $0.1, language, [PlanText.paymentPath(language: language)]) }, "kit words: readOnlyNote in \(code)")
        checkEqual([PlanText.dateLabel(.subscribed(Subscription(plan: .yearly, until: until, willAutoRenew: true, inGrace: true)), language: language),
                    PlanText.dateLabel(.subscribed(Subscription(plan: .yearly, until: until, willAutoRenew: true, inGrace: false)), language: language),
                    PlanText.dateLabel(.subscribed(Subscription(plan: .yearly, until: until, willAutoRenew: false, inGrace: false)), language: language),
                    PlanText.dateLabel(.trial(Trial(plan: .yearly, until: until, willAutoRenew: true)), language: language),
                    PlanText.dateLabel(.trial(Trial(plan: .yearly, until: until, willAutoRenew: false)), language: language)],
                   ["graceUntil", "renews", "expires", "trialEndsPaid", "trialEnds"].map { text("kit.plan.date." + $0) }, "kit words: dateLabel in \(code)")
        checkEqual([PlanText.readOnlyBadgeText(language: language), PlanText.cancelPath(language: language), PlanText.paymentPath(language: language), LegalLinks.appleEULATitle(language)],
                   ["kit.plan.badge.readOnly", "kit.plan.cancelPath", "kit.plan.paymentPath", "kit.legal.appleEULATitle"].map(text), "kit words: the fixed texts in \(code)")
        checkEqual([StrokeBudget.pageLabel("y-2026", language: language), StrokeBudget.pageLabel("m1-2026-10", language: language),
                    StrokeBudget.pageLabel("w-2026-10-05", language: language), StrokeBudget.pageLabel("d-2026-10-07", language: language)],
                   [KitStrings.format("kit.budget.page.year", language, [DateText.yearTitle(2026, language)]),
                    KitStrings.format("kit.budget.page.month", language, [DateText.monthTitle(YearMonth(year: 2026, month: 10), language)]),
                    KitStrings.format("kit.budget.page.week", language, [DateText.weekTitle(first: DayKey(year: 2026, month: 10, day: 5), language, compact: false)]),
                    KitStrings.format("kit.budget.page.day", language, [DateText.plainDay(oct7, language)])], "kit words: pageLabel in \(code)")
        checkEqual(StrokeBudget.pageLabel("wb-2026-10-05", language: language), "wb-2026-10-05", "kit words: an unreadable id stays in \(code)")
        for n in [1, 12_345] {
            checkEqual(StrokeBudget.countText(n, language: language), KitStrings.plural("kit.budget.count", language, count: n, [DateText.number(n, language)]), "kit words: countText(\(n)) in \(code)")
        }
        checkEqual([PageKind.month, .week, .day, .year].map { AppExport.kindLabel($0, language: language) },
                   ["month", "week", "day", "year"].map { text("kit.export.kind." + $0) }, "kit words: kindLabel in \(code)")
        checkEqual(AppExport.jsonFileName(exportedAt: Date(timeIntervalSince1970: 1_791_000_000), calendar: tokyo, language: language),
                   KitStrings.format("kit.export.jsonFileName", language, ["2026-10-03"]), "kit words: jsonFileName in \(code)")
        checkEqual(AppExport.pdfFileName(kind: .week, focus: oct7, holidays: .none, language: language),
                   AppExport.safeFileName(text("kit.app.name") + " " + PageNavigation.title(.week, focus: oct7, language: language) + " " + AppExport.kindLabel(.week, language: language) + ".pdf"),
                   "kit words: pdfFileName in \(code)")
        // The titles in every language are DateText's.
        checkEqual([PageNavigation.title(.day, focus: oct7, holidays: .none, language: language), PageNavigation.title(.week, focus: oct7, language: language),
                    PageNavigation.title(.month, focus: oct7, language: language), PageNavigation.title(.year, focus: oct7, language: language)],
                   [DateText.dayTitle(oct7, language), DateText.weekTitle(first: DayKey(year: 2026, month: 10, day: 5), language, compact: false),
                    DateText.monthTitle(YearMonth(year: 2026, month: 10), language), DateText.yearTitle(2026, language)], "kit words: title in \(code)")
        checkEqual([PageNavigation.compactTitle(.day, focus: oct7, language: language), PageNavigation.compactTitle(.week, focus: oct7, language: language),
                    PageNavigation.compactTitle(.month, focus: oct7, language: language), PageNavigation.compactTitle(.year, focus: oct7, language: language)],
                   [DateText.shortDay(oct7, language), DateText.weekTitle(first: DayKey(year: 2026, month: 10, day: 5), language, compact: true),
                    DateText.monthTitle(YearMonth(year: 2026, month: 10), language, compact: true), DateText.yearTitle(2026, language)], "kit words: compactTitle in \(code)")
        // The URLs (0-38, D11; docs/R1_2_1.md §3): from 1.2.1 the default arguments open the Japanese pages
        // in ja and the English pages (app/en/) in every other language; `published: false` is 1.2's form.
        let en = language == .ja ? ["terms.html", "privacy.html", "support.html"] : ["en/terms.html", "en/privacy.html", "en/support.html"]
        checkEqual([LegalLinks.terms(for: language), LegalLinks.privacy(for: language), LegalLinks.support(for: language)],
                   en.map { URL(string: "https://syfan0-star.github.io/tegaki-calendar/app/" + $0)! }, "legal links: \(code) opens \(language == .ja ? "the Japanese" : "the English") pages from 1.2.1")
        checkEqual([LegalLinks.terms(for: language, published: false), LegalLinks.privacy(for: language, published: false), LegalLinks.support(for: language, published: false)],
                   [LegalLinks.terms, LegalLinks.privacy, LegalLinks.support], "legal links: \(code) opens the Japanese pages with published: false (1.2)")
    }
    checkEqual(LegalLinks.englishPagesPublished, true, "legal links: the English pages are up since 2026-11-06, so 1.2.1 opens them outside ja (0-38)")
    checkEqual(LegalLinks.terms(for: UILanguage.resolve("th"), published: true).absoluteString, "https://syfan0-star.github.io/tegaki-calendar/app/en/terms.html", "legal links: a Thai screen is English")
    // §11: the savings of the EU's prices are computed, not fixed: the euro's 1.99 / 17.99 is 2 months.
    func decimal(_ text: String) -> Decimal { Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))! }
    checkEqual(PlanText.savingsMonths(monthly: decimal("1.99"), yearly: decimal("17.99")), 2, "savings: euro 1.99 / 17.99")
}

// MARK: - 1.2: dates, weekdays, months, numbers (docs/M7B_CONTRACT.md §3, J-3, D6, D7, 0-9, 0-11, 0-33)
//
// J-3: the text of the Kit's functions in ja is 1.1's, character for character: every date from
// 2000-01-01 to 2099-12-31 (36,525 days) on the four kinds of page, and every week, month and year
// they fall in, compared with the copies of 1.1 in Text11.swift. One check per function and ten
// years. The functions that take `language:` from 1.2 on are compared both with the default arguments
// and with `language: .ja`, the week's functions also with `weekStart: .monday`; DateText and
// LayoutWords, which the new functions are made of, are compared on their own.

section("date text (1.2)")
do {
    var mismatch: [String: [Int: String]] = [:]   // function → decade → the first difference
    var seen: [String: Set<Int>] = [:]            // function → decades compared
    var order: [String] = []
    func compare(_ name: String, _ decade: Int, _ new: String, _ old: String, _ what: @autoclosure () -> String) {
        if seen[name] == nil { order.append(name); seen[name] = [] }
        seen[name]!.insert(decade)
        if new != old, mismatch[name]?[decade] == nil {
            mismatch[name, default: [:]][decade] = "\(what()): got \(new), 1.1 \(old)"
        }
    }
    let kinds: [PageKind] = [.day, .week, .month, .year]
    let first = DayKey(year: 2000, month: 1, day: 1).dayNumber
    let last = DayKey(year: 2099, month: 12, day: 31).dayNumber
    checkEqual(last - first + 1, 36_525, "J-3: 36,525 days from 2000 to 2099")
    for number in first...last {
        let d = DayKey(dayNumber: number)
        let decade = (d.year - 2000) / 10
        let holiday = JapaneseHolidays.name(of: d).map { " " + $0 } ?? ""
        let monday = PageNavigation.mondayOnOrBefore(d)
        let month = YearMonth(year: d.year, month: d.month)
        for kind in kinds {
            let title11 = PageNavigation11.title(kind, focus: d)
            let compact11 = PageNavigation11.compactTitle(kind, focus: d)
            compare("PageNavigation.title(.\(kind))", decade, PageNavigation.title(kind, focus: d), title11, "\(d)")
            compare("PageNavigation.compactTitle(.\(kind))", decade, PageNavigation.compactTitle(kind, focus: d), compact11, "\(d)")
            compare("AppExport.pdfFileName(.\(kind))", decade, AppExport.pdfFileName(kind: kind, focus: d), AppExport11.pdfFileName(kind: kind, focus: d), "\(d)")
            let pageId = PageNavigation.pageId(kind, focus: d)
            compare("StrokeBudget.pageLabel(.\(kind))", decade, StrokeBudget.pageLabel(pageId), StrokeBudget11.pageLabel(pageId), pageId)
            compare("PageNavigation.title(.\(kind), holidays: .japan, language: .ja)", decade, PageNavigation.title(kind, focus: d, holidays: .japan, language: .ja), title11, "\(d)")
            compare("PageNavigation.title(.\(kind), holidays: .japan, language: .ja, weekStart: .monday)", decade, PageNavigation.title(kind, focus: d, holidays: .japan, language: .ja, weekStart: .monday), title11, "\(d)")
            compare("PageNavigation.compactTitle(.\(kind), language: .ja)", decade, PageNavigation.compactTitle(kind, focus: d, language: .ja), compact11, "\(d)")
            compare("PageNavigation.compactTitle(.\(kind), language: .ja, weekStart: .monday)", decade, PageNavigation.compactTitle(kind, focus: d, language: .ja, weekStart: .monday), compact11, "\(d)")
            compare("AppExport.pdfFileName(.\(kind), holidays: .japan, language: .ja, weekStart: .monday)", decade, AppExport.pdfFileName(kind: kind, focus: d, holidays: .japan, language: .ja, weekStart: .monday), AppExport11.pdfFileName(kind: kind, focus: d), "\(d)")
            compare("StrokeBudget.pageLabel(.\(kind), language: .ja)", decade, StrokeBudget.pageLabel(pageId, language: .ja), StrokeBudget11.pageLabel(pageId), pageId)
        }
        let day11 = PageNavigation11.title(.day, focus: d)
        compare("DateText.dayTitle(.ja) + holiday", decade, DateText.dayTitle(d, .ja) + holiday, day11, "\(d)")
        compare("DateText.spokenDay(.ja) + holiday", decade, DateText.spokenDay(d, .ja) + holiday, day11, "\(d)")
        compare("DateText.shortDay(.ja)", decade, DateText.shortDay(d, .ja), PageNavigation11.compactTitle(.day, focus: d), "\(d)")
        compare("DateText.weekTitle(.ja)", decade, DateText.weekTitle(first: monday, .ja, compact: false), PageNavigation11.title(.week, focus: d), "\(d)")
        compare("DateText.weekTitle(.ja, compact)", decade, DateText.weekTitle(first: monday, .ja, compact: true), PageNavigation11.compactTitle(.week, focus: d), "\(d)")
        compare("DateText.monthTitle(.ja)", decade, DateText.monthTitle(month, .ja), PageNavigation11.title(.month, focus: d), "\(d)")
        compare("DateText.monthTitle(.ja, compact)", decade, DateText.monthTitle(month, .ja, compact: true), PageNavigation11.compactTitle(.month, focus: d), "\(d)")
        compare("DateText.yearTitle(.ja)", decade, DateText.yearTitle(d.year, .ja), PageNavigation11.title(.year, focus: d), "\(d)")
        compare("YearMonth.title", decade, month.title, month.title11, "\(d)")
        compare("YearMonth.title(language: .ja)", decade, month.title(language: .ja), month.title11, "\(d)")
        let noon = date(d.year, d.month, d.day, 12)
        compare("AppExport.jsonFileName", decade, AppExport.jsonFileName(exportedAt: noon, calendar: tokyo), AppExport11.jsonFileName(exportedAt: noon, calendar: tokyo), "\(d)")
        compare("AppExport.jsonFileName(language: .ja)", decade, AppExport.jsonFileName(exportedAt: noon, calendar: tokyo, language: .ja), AppExport11.jsonFileName(exportedAt: noon, calendar: tokyo), "\(d)")
        compare("DateText.plainDay(.ja) in the day's label", decade, "日のページ（" + DateText.plainDay(d, .ja) + "）", StrokeBudget11.pageLabel(PageNavigation.pageId(.day, focus: d)), "\(d)")
    }
    for name in order {
        let decades = seen[name] ?? []
        for decade in 0..<10 {
            let years = "\(2000 + decade * 10)–\(2009 + decade * 10)"
            if let first = mismatch[name]?[decade] {
                check(false, "J-3: \(name) \(years) is 1.1's text (\(first))")
            } else {
                check(decades.contains(decade), "J-3: \(name) \(years) is 1.1's text")
            }
        }
    }

    // J-3 for the functions without dates: the kinds, the counts, the plan words, the times.
    for kind in kinds {
        checkEqual(AppExport.kindLabel(kind), AppExport11.kindLabel(kind), "J-3: AppExport.kindLabel(.\(kind))")
        checkEqual(AppExport.kindLabel(kind, language: .ja), AppExport11.kindLabel(kind), "J-3: AppExport.kindLabel(.\(kind), language: .ja)")
    }
    var counts = Set([0, 1, 9, 10, 99, 100, 999, 1_000, 9_999, 10_000, 12_345, 15_000, 19_000, 20_000, 20_500, 99_999,
                      100_000, 999_999, 1_000_000, 60_000, 200_000, Int.max, Int.min, -1, -999, -1_000, -12_345])
    for n in stride(from: 0, through: 120_000, by: 7) { counts.insert(n) }
    check(counts.allSatisfy { StrokeBudget.countText($0) == StrokeBudget11.countText($0) }, "J-3: StrokeBudget.countText of \(counts.count) numbers")
    check(counts.allSatisfy { StrokeBudget.countText($0, language: .ja) == StrokeBudget11.countText($0) }, "J-3: StrokeBudget.countText(language: .ja) of \(counts.count) numbers")
    check(counts.allSatisfy { DateText.number($0, .ja) + " 本" == StrokeBudget11.countText($0) }, "J-3: DateText.number(.ja) is countText's number (\(counts.count) numbers)")
    let until = Date(timeIntervalSince1970: 1_790_000_000)
    let reasons: [ReadOnlyReason] = [.notSubscribed, .expired, .billingRetry, .revoked, .unknown]
    var states: [AccessState] = reasons.map { .readOnly($0) }
    for plan in Plan.allCases {
        for renew in [true, false] {
            states.append(.trial(Trial(plan: plan, until: until, willAutoRenew: renew)))
            for grace in [true, false] {
                states.append(.subscribed(Subscription(plan: plan, until: until, willAutoRenew: renew, inGrace: grace)))
            }
        }
    }
    checkEqual(states.count, 17, "J-3: the 17 access states (5 read only, 4 trials, 8 subscriptions)")
    check(states.allSatisfy { PlanText.statusTitle($0) == PlanText11.statusTitle($0) }, "J-3: PlanText.statusTitle of every state")
    check(states.allSatisfy { PlanText.dateLabel($0) == PlanText11.dateLabel($0) }, "J-3: PlanText.dateLabel of every state")
    check(reasons.allSatisfy { PlanText.readOnlyNote($0) == PlanText11.readOnlyNote($0) }, "J-3: PlanText.readOnlyNote of every reason")
    check(Plan.allCases.allSatisfy { PlanText.name($0) == PlanText11.name($0) && PlanText.perPeriod($0) == PlanText11.perPeriod($0) },
          "J-3: PlanText.name and perPeriod of both plans")
    check((-2...14).allSatisfy { PlanText.savingsText(months: $0) == PlanText11.savingsText(months: $0) }, "J-3: PlanText.savingsText of -2…14 months")
    check(states.allSatisfy { PlanText.statusTitle($0, language: .ja) == PlanText11.statusTitle($0) }, "J-3: PlanText.statusTitle(language: .ja) of every state")
    check(states.allSatisfy { PlanText.dateLabel($0, language: .ja) == PlanText11.dateLabel($0) }, "J-3: PlanText.dateLabel(language: .ja) of every state")
    check(reasons.allSatisfy { PlanText.readOnlyNote($0, language: .ja) == PlanText11.readOnlyNote($0) }, "J-3: PlanText.readOnlyNote(language: .ja) of every reason")
    check(Plan.allCases.allSatisfy { PlanText.name($0, language: .ja) == PlanText11.name($0) && PlanText.perPeriod($0, language: .ja) == PlanText11.perPeriod($0) },
          "J-3: PlanText.name and perPeriod (language: .ja) of both plans")
    check((-2...14).allSatisfy { PlanText.savingsText(months: $0, language: .ja) == PlanText11.savingsText(months: $0) }, "J-3: PlanText.savingsText(language: .ja) of -2…14 months")
    checkEqual([PlanText.yearlyBadge(language: .ja), PlanText.readOnlyBadgeText(language: .ja), PlanText.cancelPath(language: .ja), PlanText.paymentPath(language: .ja)],
               [PlanText11.yearlyBadge, PlanText11.readOnlyBadge, PlanText11.cancelPath, PlanText11.paymentPath],
               "J-3: PlanText's constants in ja through the functions")
    checkEqual(LegalLinks.appleEULATitle(.ja), LegalLinks.appleEULATitle, "J-3: LegalLinks.appleEULATitle in ja")
    let prices: [(Decimal, Decimal)] = [(300, 2400), (300, 3600), (300, 3700), (0, 2400), (300, 0), (1.99, 14.99), (100, 1199), (250, 2000)]
    check(prices.allSatisfy { PlanText.savingsMonths(monthly: $0.0, yearly: $0.1) == PlanText11.savingsMonths(monthly: $0.0, yearly: $0.1) },
          "J-3: PlanText.savingsMonths")
    check(prices.allSatisfy { PlanText.perMonth(yearly: $0.1) == PlanText11.perMonth(yearly: $0.1) }, "J-3: PlanText.perMonth")
    checkEqual([PlanText.yearlyBadge, PlanText.readOnlyBadge, PlanText.cancelPath, PlanText.paymentPath],
               [PlanText11.yearlyBadge, PlanText11.readOnlyBadge, PlanText11.cancelPath, PlanText11.paymentPath],
               "J-3: PlanText's constants")
    // Times: every minute of a day, the chips' times and the ranges of the boxes.
    let midnight = date(2026, 10, 7)
    var minutesSame = true, timeSame = true
    for minute in 0..<(24 * 60) {
        let t = midnight.addingTimeInterval(Double(minute) * 60)
        let old = MonthLayoutEngine11.formatTime(t, calendar: tokyo)
        minutesSame = minutesSame && MonthLayoutEngine.formatTime(t, calendar: tokyo) == old && TimedEventEngine.timeText(t, calendar: tokyo) == old
        timeSame = timeSame && DateText.time(hour: minute / 60, minute: minute % 60) == old
    }
    check(minutesSame, "J-3: MonthLayoutEngine.formatTime and TimedEventEngine.timeText of every minute")
    check(timeSame, "J-3: DateText.time(hour:minute:) is formatTime of every minute")
    var rangesSame = true, wordsSame = true
    for start in stride(from: 0, to: 24 * 60, by: 15) {
        for end in stride(from: start, through: start + 36 * 60, by: 85) {
            let s = midnight.addingTimeInterval(Double(start) * 60), e = midnight.addingTimeInterval(Double(end) * 60)
            let old = TimedEventEngine11.timeRangeText(start: s, end: e, calendar: tokyo)
            rangesSame = rangesSame && TimedEventEngine.timeRangeText(start: s, end: e, calendar: tokyo) == old
                && TimedEventEngine.timeRangeText(start: s, end: e, calendar: tokyo, words: .japanese) == old
            wordsSame = wordsSame && LayoutWords.japanese.range(MonthLayoutEngine11.formatTime(s, calendar: tokyo), MonthLayoutEngine11.formatTime(e, calendar: tokyo)) == old
        }
    }
    check(rangesSame, "J-3: TimedEventEngine.timeRangeText")
    check(wordsSame, "J-3: LayoutWords.japanese.range is timeRangeText")
    let dayStart = date(2026, 10, 7), dayEnd = date(2026, 10, 8)
    var chipsSame = true, tailSame = true
    for start in stride(from: -36 * 60, to: 24 * 60, by: 55) {
        for length in [0, 30, 60, 600, 1_440, 2_000, 3_000] {
            let event = LayoutEvent(id: "e", title: "e", allDay: false, start: dayStart.addingTimeInterval(Double(start) * 60),
                                    end: dayStart.addingTimeInterval(Double(start + length) * 60), colorHex: "#039be5", calendarId: "primary")
            let old = MonthLayoutEngine11.timeText(for: event, dayStart: dayStart, dayEnd: dayEnd, calendar: tokyo)
            chipsSame = chipsSame && MonthLayoutEngine.timeText(for: event, dayStart: dayStart, dayEnd: dayEnd, calendar: tokyo) == old
                && MonthLayoutEngine.timeText(for: event, dayStart: dayStart, dayEnd: dayEnd, calendar: tokyo, words: .japanese) == old
            if event.start < dayStart && event.end < dayEnd {
                tailSame = tailSame && LayoutWords.japanese.tail(MonthLayoutEngine11.formatTime(event.end, calendar: tokyo)) == old
            }
        }
    }
    check(chipsSame, "J-3: MonthLayoutEngine.timeText(for:dayStart:dayEnd:calendar:)")
    check(tailSame, "J-3: LayoutWords.japanese.tail is the tail chip's time")
    check((0...300).allSatisfy { LayoutWords.japanese.more($0) == "+\($0)件" }, "J-3: LayoutWords.japanese.more(n) is 1.1's 「+n件」 (0…300)")

    // Spaces of ICU (U+00A0, U+2009 around the dash, U+202F before AM) are compared as a space.
    func spaced(_ text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.map { $0.properties.generalCategory == .spaceSeparator ? " " : $0 }))
    }
    // §3.1 rule 3: the samples of en_US.
    let oct4 = DayKey(year: 2026, month: 10, day: 4), oct7 = DayKey(year: 2026, month: 10, day: 7), sep28 = DayKey(year: 2026, month: 9, day: 28)
    let october2026 = YearMonth(year: 2026, month: 10)
    checkEqual(spaced(DateText.dayTitle(oct4, .en, region: "US")), "Sun, October 4, 2026", "date text: en_US dayTitle")
    checkEqual(spaced(DateText.shortDay(oct7, .en, region: "US")), "Wed, Oct 7", "date text: en_US shortDay")
    checkEqual(spaced(DateText.plainDay(oct7, .en, region: "US")), "October 7, 2026", "date text: en_US plainDay")
    checkEqual(spaced(DateText.monthTitle(october2026, .en, region: "US")), "October 2026", "date text: en_US monthTitle")
    checkEqual(spaced(DateText.monthTitle(october2026, .en, compact: true, region: "US")), "Oct 2026", "date text: en_US monthTitle compact")
    checkEqual(spaced(DateText.weekTitle(first: sep28, .en, compact: false, region: "US")), "Sep 28 \u{2013} Oct 4, 2026", "date text: en_US weekTitle")
    checkEqual(spaced(DateText.weekTitle(first: sep28, .en, compact: true, region: "US")), "9/28 \u{2013} 10/4", "date text: en_US weekTitle compact")
    checkEqual(spaced(DateText.spokenDay(oct4, .en, region: "US")), "Sunday, October 4, 2026", "date text: en_US spokenDay")
    checkEqual(DateText.yearTitle(2026, .en), "2026", "date text: en yearTitle")
    checkEqual(spaced(DateText.monthTitle(YearMonth(year: 2026, month: 9), .es, region: "ES")), "septiembre de 2026", "date text: es monthTitle")
    checkEqual(spaced(DateText.weekTitle(first: sep28, .fr, compact: true, region: "FR")), "28/09 \u{2013} 04/10", "date text: fr_FR weekTitle compact")
    checkEqual(october2026.title(language: .en), DateText.monthTitle(october2026, .en), "date text: YearMonth.title(language:) is monthTitle")
    // de_DE, fr_CH, pt_BR, zh_TW, ko_KR: the month titles, and the parts of the other titles (their
    // punctuation may change with the ICU of the OS).
    let samples: [(UILanguage, String, String)] = [
        (.de, "DE", "Oktober 2026"), (.fr, "CH", "octobre 2026"), (.ptBR, "BR", "outubro de 2026"),
        (.zhHant, "TW", "2026年10月"), (.ko, "KR", "2026년 10월"),
    ]
    for (language, region, monthTitle) in samples {
        let name = "\(language.rawValue)_\(region)"
        checkEqual(spaced(DateText.monthTitle(october2026, language, region: region)), monthTitle, "date text: \(name) monthTitle")
        let full = DateText.monthName(10, .full, language), short = DateText.monthName(10, .short, language)
        let day = DateText.dayTitle(oct4, language, region: region)
        check(day.contains("2026") && day.contains("4") && day.contains(full) && day.contains(DateText.weekdays(.short, language)[0].trimmingCharacters(in: .punctuationCharacters)),
              "date text: \(name) dayTitle \(day) has 2026, 4, \(full) and Sunday")
        let week = DateText.weekTitle(first: sep28, language, compact: false, region: region)
        check(week.contains("2026") && week.contains("28") && week.contains("4") && !week.contains("2027"), "date text: \(name) weekTitle \(week) has 2026, 28 and 4")
        let shortDay = DateText.shortDay(oct7, language, region: region)
        check(shortDay.contains("7") && !shortDay.contains("2026") && (shortDay.contains(short) || shortDay.contains("10")), "date text: \(name) shortDay \(shortDay)")
        check(DateText.spokenDay(oct4, language, region: region).contains(DateText.weekdays(.full, language)[0]), "date text: \(name) spokenDay names Sunday in full")
    }
    // 0-11: the Gregorian calendar whatever the region's or the locale's calendar (en_TH is Buddhist).
    let tokyoZone = TimeZone(identifier: "Asia/Tokyo")!
    let oct25 = date(2026, 10, 25, 12)
    for (language, region) in [(UILanguage.en, "TH"), (.en, "JP@calendar=japanese"), (.de, "TH@calendar=buddhist"), (.zhHant, "TW@calendar=roc"), (.ko, "TH")] {
        let texts = [DateText.dayTitle(oct4, language, region: region), DateText.shortDay(oct7, language, region: region),
                     DateText.monthTitle(october2026, language, region: region), DateText.weekTitle(first: sep28, language, compact: false, region: region),
                     DateText.spokenDay(oct4, language, region: region), DateText.numericDate(oct25, language, region: region, timeZone: tokyoZone),
                     DateText.numericDateTime(oct25, language, region: region, timeZone: tokyoZone)]
        let eras = ["2569", "AD", "BE", "B.E.", "R8", "Reiwa", "令和", "民國", "115"]
        check(texts.enumerated().allSatisfy { $0.offset == 1 || $0.element.contains("2026") } && texts.allSatisfy { text in eras.allSatisfy { !text.contains($0) } },
              "date text: Gregorian in \(language.rawValue) with the region \(region) (\(texts.joined(separator: " / ")))")
        checkEqual(DateText.calendar(language, region: region).identifier, .gregorian, "date text: calendar is Gregorian with the region \(region)")
    }
    checkEqual(DateText.calendar(.de, region: "CH", timeZone: tokyoZone).timeZone, tokyoZone, "date text: calendar has the time zone")
    checkEqual(DateText.calendar(.de, region: "CH").locale?.identifier, "de_CH", "date text: calendar has language.locale(region:)")
    // 0-33: numericDate and numericDateTime (ja is ICU's, as in 1.1). 2026-10-25 12:00 needs no zero.
    checkEqual(DateText.numericDate(oct25, .ja, region: "JP", timeZone: tokyoZone), "2026/10/25", "date text: ja numericDate 2026/10/25")
    checkEqual(DateText.numericDateTime(oct25, .ja, region: "JP", timeZone: tokyoZone), "2026/10/25 12:00",
               "date text: ja numericDateTime 2026/10/25 12:00 (on a Mac set to Japanese, its own 24-hour setting applies)")
    checkEqual(DateText.numericDate(oct25, .en, region: "US", timeZone: tokyoZone), "10/25/2026", "date text: en_US numericDate")
    checkEqual(spaced(DateText.numericDateTime(oct25, .en, region: "US", timeZone: tokyoZone)), "10/25/2026, 12:00 PM", "date text: en_US numericDateTime")
    checkEqual(DateText.numericDate(date(2026, 10, 25, 8), .en, region: "US", timeZone: TimeZone(identifier: "UTC")!), "10/24/2026",
               "date text: numericDate is in the time zone passed (08:00 in Tokyo is the 24th in UTC)")
    let other = date(2026, 1, 5, 9, 7)
    for language in UILanguage.allCases {
        let dateOnly = DateText.numericDate(other, language, region: "US", timeZone: tokyoZone)
        let dateTime = DateText.numericDateTime(other, language, region: "US", timeZone: tokyoZone)
        check(dateOnly.contains("2026") && dateOnly.contains("5") && dateOnly.contains("1") && !dateOnly.contains(":"),
              "date text: numericDate of 2026-01-05 in \(language.rawValue) has the numbers and no time (\(dateOnly))")
        check(dateTime.contains("2026") && dateTime.contains(":") && dateTime.contains("07"), "date text: numericDateTime of 9:07 in \(language.rawValue) has the time (\(dateTime))")
    }

    // O-2, §3.3: Monday first, the weekday signs of each language, the names.
    checkEqual(DateText.mondayFirst, [1, 2, 3, 4, 5, 6, 0], "date text: mondayFirst")
    let letters: [UILanguage: [String]] = [
        .ja: ["日", "月", "火", "水", "木", "金", "土"], .zhHans: ["日", "一", "二", "三", "四", "五", "六"], .zhHant: ["日", "一", "二", "三", "四", "五", "六"],
        .ko: ["일", "월", "화", "수", "목", "금", "토"], .en: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], .de: ["So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"],
        .fr: ["di", "lu", "ma", "me", "je", "ve", "sa"], .es: ["do", "lu", "ma", "mi", "ju", "vi", "s\u{E1}"],
        .it: ["do", "lu", "ma", "me", "gi", "ve", "sa"], .ptBR: ["dom", "seg", "ter", "qua", "qui", "sex", "s\u{E1}b"],
    ]
    for language in UILanguage.allCases {
        checkEqual(DateText.weekdays(.letter, language), letters[language] ?? [], "date text: the weekday signs of \(language.rawValue) (§3.3)")
        let short = DateText.weekdays(.short, language), full = DateText.weekdays(.full, language)
        check(short.count == 7 && full.count == 7 && (short + full).allSatisfy { !$0.isEmpty } && Set(short).count == 7 && Set(full).count == 7,
              "date text: 7 different short and full weekday names in \(language.rawValue)")
    }
    checkEqual(PageNavigation.weekdayLetters, DateText.weekdays(.letter, .ja), "date text: PageNavigation.weekdayLetters is the ja signs")
    checkEqual(DateText.weekdays(.short, .ja), letters[.ja] ?? [], "date text: ja short weekdays are the signs")
    checkEqual(DateText.weekdays(.full, .ja), ["日曜日", "月曜日", "火曜日", "水曜日", "木曜日", "金曜日", "土曜日"], "date text: ja full weekdays (水 + 曜日 of 1.1)")
    checkEqual(DateText.weekdays(.short, .en), ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], "date text: en short weekdays")
    checkEqual(DateText.weekdays(.full, .en), ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"], "date text: en full weekdays")
    checkEqual(DateText.mondayFirst.map { DateText.weekdays(.letter, .ja)[$0] }, ["月", "火", "水", "木", "金", "土", "日"], "date text: a Monday-start row in ja")
    // Months.
    check((1...12).allSatisfy { DateText.monthName($0, .short, .ja) == "\($0)月" && DateText.monthName($0, .full, .ja) == "\($0)月" }, "date text: ja month names are 「n月」")
    checkEqual([DateText.monthName(10, .short, .en), DateText.monthName(10, .full, .en)], ["Oct", "October"], "date text: en month names")
    checkEqual(DateText.monthName(10, .full, .zhHans), "10月", "date text: zh-Hans full month name is 10月, not 十月")
    for language in UILanguage.allCases {
        let names = (1...12).flatMap { [DateText.monthName($0, .short, language), DateText.monthName($0, .full, language)] }
        check(names.allSatisfy { !$0.isEmpty } && Set(names.enumerated().filter { $0.offset % 2 == 1 }.map(\.element)).count == 12,
              "date text: 12 different month names in \(language.rawValue)")
    }
    checkEqual(DateText.monthName(13, .full, .en), "13", "date text: a month outside 1…12 gives its number")
    // Years have no grouping; numbers follow the language and region (ja: 1.1's half-width comma).
    for language in UILanguage.allCases {
        checkEqual(DateText.yearTitle(2026, language), language == .ja ? "2026年" : "2026", "date text: yearTitle of \(language.rawValue)")
        checkEqual(DateText.yearTitle(12_345, language), language == .ja ? "12345年" : "12345", "date text: yearTitle of \(language.rawValue) has no grouping")
    }
    checkEqual(DateText.number(12_345, .ja), "12,345", "date text: number ja 12,345")
    checkEqual(DateText.number(12_345, .ja, region: "DE"), "12,345", "date text: number ja is 12,345 in any region")
    checkEqual(DateText.number(-1_234_567, .ja), "-1,234,567", "date text: number ja -1,234,567")
    checkEqual(DateText.number(12_345, .de, region: "DE"), "12.345", "date text: number de_DE 12.345")
    checkEqual(spaced(DateText.number(12_345, .fr, region: "FR")), "12 345", "date text: number fr_FR 12 345")
    checkEqual(DateText.number(12_345, .en, region: "US"), "12,345", "date text: number en_US 12,345")
    checkEqual(DateText.number(7, .de, region: "DE"), "7", "date text: number de_DE 7")

    // The formatters are shared: the same text from many threads at once.
    final class Results: @unchecked Sendable {
        private let lock = NSLock()
        private var oks: [Bool] = []
        func add(_ ok: Bool) { lock.lock(); oks.append(ok); lock.unlock() }
        var all: [Bool] { lock.lock(); defer { lock.unlock() }; return oks }
    }
    let results = Results()
    let expected = DateText.dayTitle(oct4, .en, region: "US")
    DispatchQueue.concurrentPerform(iterations: 64) { i in
        let day = oct4.adding(days: i % 3 == 0 ? 0 : 7 * (i % 5))
        let text = DateText.dayTitle(day, .en, region: "US")
        results.add(day == oct4 ? text == expected : !text.isEmpty)
    }
    check(results.all.count == 64 && results.all.allSatisfy { $0 }, "date text: the formatters give the same text on 64 threads")
}

// H's "holidays (1.2)" (HolidayChecks.swift; docs/M7B_CONTRACT.md §7.1).
runHolidayChecks()

// MARK: - 1.2: holidays and words never move the paper (docs/M7B_CONTRACT.md §7.1, D9, §5.4, J-6)
//
// G-1 to G-3: the shape of all the pages of 2026 is the same whatever the holidays, the words and the
// locale of the input calendar. G-4: the colour and the name of a day always come from the calendar
// that was passed (the default `.japan` would silently keep Japan's holidays where it is not passed).

/// A calendar made up for the checks (G-1, G-4): every day of 2000–2099 is a holiday called `name`
/// (none when nil), and every weekend day is a working day when `weekendsWork`.
struct MadeUpHolidays: HolidaySource {
    private let table: [Int: [DayKey: [HolidayEntry]]]
    private let working: [Int: Set<DayKey>]

    /// `short` differs from `name` only for the year page's check (G-4); nil is the same name.
    init(name: String?, short: String? = nil, weekendsWork: Bool) {
        var table: [Int: [DayKey: [HolidayEntry]]] = [:]
        var working: [Int: Set<DayKey>] = [:]
        for year in 2000...2099 {
            var days: [DayKey: [HolidayEntry]] = [:]
            var weekend: Set<DayKey> = []
            for month in 1...12 {
                for d in 1...DayKey.daysInMonth(year: year, month: month) {
                    let key = DayKey(year: year, month: month, day: d)
                    if let name { days[key] = [HolidayEntry(full: name, short: short ?? name)] }
                    if weekendsWork, key.weekday == 0 || key.weekday == 6 { weekend.insert(key) }
                }
            }
            table[year] = days
            working[year] = weekend
        }
        self.table = table
        self.working = working
    }

    func entries(forYear year: Int) -> [DayKey: [HolidayEntry]] { table[year] ?? [:] }
    func workdays(forYear year: Int) -> Set<DayKey> { working[year] ?? [] }
    func note(forYear year: Int) -> HolidayYearNote? { nil }
}

/// What a page answers at one point of the table: nothing here depends on holidays or words.
struct GeometryProbe: Equatable {
    var cell: CellKey?
    var ink: CellKey
    var hit: HitTarget?
    var day: DayKey?
    var band: PageBand?
}

func geometryProbes(_ page: any PageLayout) -> [GeometryProbe] {
    var out: [GeometryProbe] = []
    out.reserveCapacity(64)
    for i in 0..<8 {
        for j in 0..<8 {
            let p = CGPoint(x: (CGFloat(i) + 0.37) / 8 * page.size.width, y: (CGFloat(j) + 0.37) / 8 * page.size.height)
            out.append(GeometryProbe(cell: page.cell(at: p), ink: page.inkCell(forCenter: p), hit: page.hit(at: p), day: page.dayAt(point: p), band: page.band(atY: p.y)))
        }
    }
    return out
}

func withoutToneAndName(_ labels: [DateLabel]) -> [DateLabel] {
    labels.map { label in
        var l = label
        l.tone = .normal
        l.holidayName = nil
        l.holidayShortName = nil
        return l
    }
}

/// A page with everything that may follow the holidays taken out (the tones and the names).
func paperShape(_ page: MonthPageLayout) -> MonthPageLayout {
    var p = page
    p.dateLabels = withoutToneAndName(p.dateLabels)
    return p
}

func paperShape(_ page: WeekPageLayout) -> WeekPageLayout {
    var p = page
    p.dateLabels = withoutToneAndName(p.dateLabels)
    p.allDayBand.tones = p.allDayBand.tones.map { _ in .normal }
    return p
}

func paperShape(_ page: DayPageLayout) -> DayPageLayout {
    var p = page
    p.dateLabels = withoutToneAndName(p.dateLabels)
    p.allDayBand.tones = p.allDayBand.tones.map { _ in .normal }
    return p
}

func paperShape(_ page: YearPageLayout) -> YearPageLayout {
    var p = page
    p.dateLabels = withoutToneAndName(p.dateLabels)
    return p
}

/// A page with the words taken out (G-2): the time texts and the text of the 「+n件」 chips.
func withoutWords(_ page: MonthPageLayout) -> MonthPageLayout {
    var p = page
    p.timedChips = p.timedChips.map { chip in
        var c = chip
        c.timeText = ""
        if c.isMore { c.title = "" }
        return c
    }
    return p
}

func withoutWords(_ boxes: [TimedEventBox]) -> [TimedEventBox] {
    boxes.map { box in
        var b = box
        b.timeText = ""
        return b
    }
}

let geometryNow = date(2026, 6, 15, 10)

/// All-day spans across the rows, more timed events than a cell shows, overnight events, handwriting.
let geometryEvents: [LayoutEvent] = {
    var out: [LayoutEvent] = []
    func add(_ title: String, allDay: Bool, _ start: Date, _ end: Date) {
        out.append(LayoutEvent(id: "geo-\(out.count)", title: title, allDay: allDay, start: start, end: end, colorHex: demoColors[out.count % demoColors.count], calendarId: "cal"))
    }
    for m in 1...12 {
        add("span", allDay: true, date(2026, m, 5), date(2026, m, 15))
        add("one", allDay: true, date(2026, m, 14), date(2026, m, 15))
        add("two", allDay: true, date(2026, m, 14), date(2026, m, 16))
        for h in 8..<14 { add("t\(h)", allDay: false, date(2026, m, 9, h), date(2026, m, 9, h, 45)) }
        add("overnight", allDay: false, date(2026, m, 20, 22), date(2026, m, 21, 8))
        add("long", allDay: false, date(2026, m, 23, 9), date(2026, m, 23, 17, 30))
        add("past midnight", allDay: false, date(2026, m, 24, 23), date(2026, m, 26, 1))
    }
    return out
}()

func geometryMonth(_ m: Int, holidays: HolidayCalendar = .japan, words: LayoutWords = .japanese, calendar: Calendar = tokyo, weekStart: WeekStart = .monday) -> MonthPageLayout {
    let ink: [CellKey: CGFloat] = [.day(day(2026, m, 14)): 300, .memo: 800]
    return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: m), events: geometryEvents, inkBottoms: ink, now: geometryNow, calendar: calendar, holidays: holidays, words: words, weekStart: weekStart))
}

func geometryWeek(_ focus: DayKey, holidays: HolidayCalendar = .japan, words: LayoutWords = .japanese, calendar: Calendar = tokyo, weekStart: WeekStart = .monday) -> WeekPageLayout {
    WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: geometryEvents, inkBottoms: [:], now: geometryNow, calendar: calendar, holidays: holidays, words: words, weekStart: weekStart))
}

func geometryDay(_ d: DayKey, holidays: HolidayCalendar = .japan, words: LayoutWords = .japanese, calendar: Calendar = tokyo) -> DayPageLayout {
    DayLayoutEngine.layout(DayLayoutInput(day: d, events: geometryEvents, inkBottoms: [.extra: 500], now: geometryNow, calendar: calendar, holidays: holidays, words: words))
}

func geometryYear(_ year: Int = 2026, holidays: HolidayCalendar = .japan, words: LayoutWords = .japanese, calendar: Calendar = tokyo) -> YearPageLayout {
    YearLayoutEngine.layout(YearLayoutInput(year: year, events: geometryEvents, inkBottoms: [.yearDay(month: 3, day: 5): 200], now: geometryNow, calendar: calendar, holidays: holidays, words: words))
}

/// The 53 weeks of 2026 by their Monday, and the 365 days.
let geometryMondays: [DayKey] = (0..<53).map { day(2025, 12, 29).adding(days: 7 * $0) }
let geometryDays: [DayKey] = (0..<365).map { day(2026, 1, 1).adding(days: $0) }

section("holiday geometry (1.2)")
do {
    guard let california = HolidayRegion(code: "US-CA") else { fatalError("US-CA") }
    let store = HolidayStore(directory: holidayDataDirectory())
    let usCA = store.calendar(for: california, language: .en)
    checkEqual(usCA.id, "US-CA|en", "the calendar of California in English")
    let longName = String(repeating: "L", count: 40)
    let long = HolidayCalendar(id: "long|ja", region: nil, source: MadeUpHolidays(name: longName, weekendsWork: true))
    let others: [(String, HolidayCalendar)] = [("California (en)", usCA), ("none", .none), ("every day a 40-letter holiday, every weekend a working day", long)]

    // G-1: the same paper whatever the holidays.
    let baseMonths = (1...12).map { geometryMonth($0) }
    let baseWeeks = geometryMondays.map { geometryWeek($0) }
    let baseDays = geometryDays.map { geometryDay($0) }
    let baseYear = geometryYear()
    let monthProbes = baseMonths.map { geometryProbes($0) }
    let weekProbes = baseWeeks.map { geometryProbes($0) }
    let dayProbes = baseDays.map { geometryProbes($0) }
    let yearProbes = geometryProbes(baseYear)
    check(baseMonths.contains { !$0.timedChips.filter(\.isMore).isEmpty } && baseWeeks.contains { !$0.allDayBand.bars.isEmpty } && baseDays.contains { !$0.timedBoxes.isEmpty },
          "G-1: the pages have chips of 「+n件」, bars and boxes to compare")
    for (name, holidays) in others {
        for (i, base) in baseMonths.enumerated() {
            let page = geometryMonth(i + 1, holidays: holidays)
            check(paperShape(page) == paperShape(base) && geometryProbes(page) == monthProbes[i], "G-1: the month 2026-\(i + 1) with \(name) has the paper of Japan's")
        }
        for (i, base) in baseWeeks.enumerated() {
            let page = geometryWeek(geometryMondays[i], holidays: holidays)
            check(paperShape(page) == paperShape(base) && geometryProbes(page) == weekProbes[i], "G-1: the week of \(geometryMondays[i]) with \(name) has the paper of Japan's")
        }
        for (i, base) in baseDays.enumerated() {
            let page = geometryDay(geometryDays[i], holidays: holidays)
            check(paperShape(page) == paperShape(base) && geometryProbes(page) == dayProbes[i], "G-1: the day \(geometryDays[i]) with \(name) has the paper of Japan's")
        }
        let page = geometryYear(holidays: holidays)
        check(paperShape(page) == paperShape(baseYear) && geometryProbes(page) == yearProbes, "G-1: the year 2026 with \(name) has the paper of Japan's")
    }

    // G-2: the same paper whatever the words; only the words of the chips and boxes differ.
    let de = LayoutWords.of(.de)
    for (i, base) in baseMonths.enumerated() {
        let page = geometryMonth(i + 1, words: de)
        check(withoutWords(page) == withoutWords(base) && geometryProbes(page) == monthProbes[i], "G-2: the month 2026-\(i + 1) in de has the paper of ja")
    }
    for (i, base) in baseWeeks.enumerated() {
        var page = geometryWeek(geometryMondays[i], words: de)
        var same = base
        page.timedBoxes = withoutWords(page.timedBoxes)
        same.timedBoxes = withoutWords(same.timedBoxes)
        check(page == same && geometryProbes(page) == weekProbes[i], "G-2: the week of \(geometryMondays[i]) in de has the paper of ja")
    }
    for (i, base) in baseDays.enumerated() {
        var page = geometryDay(geometryDays[i], words: de)
        var same = base
        page.timedBoxes = withoutWords(page.timedBoxes)
        same.timedBoxes = withoutWords(same.timedBoxes)
        check(page == same && geometryProbes(page) == dayProbes[i], "G-2: the day \(geometryDays[i]) in de has the paper of ja")
    }
    check(geometryYear(words: de) == baseYear, "G-2: the year 2026 in de has the paper of ja")
    // The words do arrive (the chips' 「+n件」, the tail of an overnight event, the ranges of the boxes).
    let janJa = baseMonths[0], janDe = geometryMonth(1, words: de)
    let more = janDe.timedChips.filter(\.isMore)
    check(!more.isEmpty && more.allSatisfy { $0.title == de.more($0.moreCount) }, "G-2: the chips of 「+n件」 take the words of the input")
    check(janJa.timedChips.filter(\.isMore).allSatisfy { $0.title == "+\($0.moreCount)件" }, "G-2: the chips of 「+n件」 in ja are 1.1's")
    check(janDe.timedChips.contains { $0.timeText.hasPrefix("\u{2013}") } && janJa.timedChips.contains { $0.timeText.hasPrefix("〜") }, "G-2: the tail of an overnight event takes the words of the input")
    let dayDe = geometryDay(day(2026, 1, 23), words: de), dayJa = geometryDay(day(2026, 1, 23))
    checkEqual(dayDe.timedBoxes.map(\.timeText), ["9:00\u{2013}17:30"], "G-2: the range of a box on the day page takes the words of the input")
    checkEqual(dayJa.timedBoxes.map(\.timeText), ["9:00〜17:30"], "G-2: the range of a box in ja is 1.1's")
    check(geometryWeek(day(2026, 1, 23), words: de).timedBoxes.allSatisfy { $0.timeText.contains("\u{2013}") }, "G-2: the range of a box on the week page takes the words of the input")

    // G-3: the locale and the first weekday of the input calendar move nothing.
    func calendar(locale: String? = nil, firstWeekday: Int? = nil) -> Calendar {
        var c = tokyo
        if let locale { c.locale = Locale(identifier: locale) }
        if let firstWeekday { c.firstWeekday = firstWeekday }
        return c
    }
    let variants: [(String, Calendar)] = [("en_US", calendar(locale: "en_US")), ("de_DE", calendar(locale: "de_DE")),
                                          ("firstWeekday 1", calendar(firstWeekday: 1)), ("firstWeekday 2", calendar(firstWeekday: 2)), ("firstWeekday 7", calendar(firstWeekday: 7))]
    for (name, variant) in variants {
        for (i, base) in baseMonths.enumerated() {
            check(geometryMonth(i + 1, calendar: variant) == base, "G-3: the month 2026-\(i + 1) with a calendar of \(name)")
            let first = day(2026, i + 1, 1)
            check(geometryDay(first, calendar: variant) == baseDays[first.dayNumber - geometryDays[0].dayNumber], "G-3: the day \(first) with a calendar of \(name)")
        }
        for (i, base) in baseWeeks.enumerated() {
            check(geometryWeek(geometryMondays[i], calendar: variant) == base, "G-3: the week of \(geometryMondays[i]) with a calendar of \(name)")
        }
        check(geometryYear(calendar: variant) == baseYear, "G-3: the year 2026 with a calendar of \(name)")
    }

    // G-4: the colour and the name of a day come from the calendar passed, everywhere.
    let nov23 = day(2026, 11, 23), nov3 = day(2026, 11, 3)
    func month(_ h: HolidayCalendar) -> MonthPageLayout {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: h))
    }
    func week(_ h: HolidayCalendar) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: nov23, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: h))
    }
    func dayPage(_ h: HolidayCalendar) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: nov23, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: h))
    }
    func year(_ h: HolidayCalendar) -> YearPageLayout {
        YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: h))
    }
    let x = HolidayCalendar(id: "X|ja", region: nil, source: MadeUpHolidays(name: "X", weekendsWork: true))
    let w = HolidayCalendar(id: "W|ja", region: nil, source: MadeUpHolidays(name: nil, weekendsWork: true))
    func everyLabel(_ h: HolidayCalendar, _ name: String, _ test: (DateLabel) -> Bool) {
        check(month(h).dateLabels.count == 42 && month(h).dateLabels.allSatisfy(test), "G-4: \(name): the month's date labels")
        check(week(h).dateLabels.count == 7 && week(h).dateLabels.allSatisfy(test), "G-4: \(name): the week's date labels")
        check(dayPage(h).dateLabels.count == 1 && dayPage(h).dateLabels.allSatisfy(test), "G-4: \(name): the day's date label")
        check(year(h).dateLabels.count == 365 && year(h).dateLabels.allSatisfy(test), "G-4: \(name): the year's date labels")
    }
    func bandTones(_ h: HolidayCalendar) -> [DayTone] { week(h).allDayBand.tones + dayPage(h).allDayBand.tones }

    everyLabel(x, "X") { $0.holidayName == "X" && $0.tone == .sundayOrHoliday }
    check(bandTones(x).count == 8 && bandTones(x).allSatisfy { $0 == .sundayOrHoliday }, "G-4: X: the bands' tones")
    checkEqual(PageNavigation.title(.day, focus: nov23, holidays: x), "2026年11月23日(月) X", "G-4: X: the day title")
    checkEqual(AppExport.pdfFileName(kind: .day, focus: nov23, holidays: x, language: .ja), "てがきカレンダー 2026年11月23日(月) X 日.pdf", "G-4: X: the PDF's file name")
    check(AllDayBandEngine.week(monday: nov23, events: [], now: geometryNow, calendar: tokyo, holidays: x).tones.allSatisfy { $0 == .sundayOrHoliday }, "G-4: X: AllDayBandEngine.week")
    check(AllDayBandEngine.week(firstDay: nov23, weekStart: .sunday, events: [], now: geometryNow, calendar: tokyo, holidays: x).tones.allSatisfy { $0 == .sundayOrHoliday }, "G-4: X: AllDayBandEngine.week(firstDay:)")
    check(AllDayBandEngine.day(nov23, events: [], now: geometryNow, calendar: tokyo, holidays: x).tones == [.sundayOrHoliday], "G-4: X: AllDayBandEngine.day")
    check(AllDayBandLayout.empty(kind: .week, days: week(x).days, holidays: x).tones.allSatisfy { $0 == .sundayOrHoliday }, "G-4: X: AllDayBandLayout.empty")

    func plainTone(_ d: DayKey) -> DayTone { d.weekday == 0 ? .sundayOrHoliday : d.weekday == 6 ? .saturday : .normal }
    everyLabel(.none, "none") { $0.holidayName == nil && $0.tone == plainTone($0.day) }
    checkEqual(week(.none).allDayBand.tones, week(.none).days.map(plainTone), "G-4: none: the week's band")
    checkEqual(dayPage(.none).allDayBand.tones, [.normal], "G-4: none: the day's band (11/23 is a Monday, Japan's 勤労感謝の日)")
    checkEqual(PageNavigation.title(.day, focus: nov23, holidays: .none), "2026年11月23日(月)", "G-4: none: the day title has no name")
    checkEqual(AppExport.pdfFileName(kind: .day, focus: nov23, holidays: .none, language: .ja), "てがきカレンダー 2026年11月23日(月) 日.pdf", "G-4: none: the PDF's file name has no name")

    everyLabel(w, "W") { $0.holidayName == nil && $0.tone == .normal }
    check(bandTones(w).count == 8 && bandTones(w).allSatisfy { $0 == .normal }, "G-4: W: the bands' tones (the working weekend days)")

    // The year's narrow cells take the short name, the other three pages the full one (§5.4 row 6, F-2).
    // X and W have one name each, so they cannot tell the two apart.
    let two = HolidayCalendar(id: "two|ja", region: nil, source: MadeUpHolidays(name: "Full (observed)", short: "Short", weekendsWork: false))
    func twoNames(_ labels: [DateLabel]) -> Set<String?> { Set(labels.map(\.holidayName)) }
    checkEqual(twoNames(year(two).dateLabels), ["Short"], "G-4: two names: the year page takes the short name")
    checkEqual(twoNames(month(two).dateLabels), ["Full (observed)"], "G-4: two names: the month page takes the full name")
    checkEqual(twoNames(week(two).dateLabels), ["Full (observed)"], "G-4: two names: the week page takes the full name")
    checkEqual(twoNames(dayPage(two).dateLabels), ["Full (observed)"], "G-4: two names: the day page takes the full name")
    // F-9: the week's label also has the short name, for a narrow column outside ja; only the week's.
    checkEqual(Set(week(two).dateLabels.map(\.holidayShortName)), ["Short"], "F-9: two names: the week's label has the short name too")
    check([month(two).dateLabels, dayPage(two).dateLabels, year(two).dateLabels].allSatisfy { $0.allSatisfy { $0.holidayShortName == nil } }, "F-9: only the week's labels have a short name")
    // J-4: Japan's full and short names are one, in every week of 2026, so ja's heading cannot depend on it.
    let japanWeeks = stride(from: day(2026, 1, 1).dayNumber, through: day(2026, 12, 31).dayNumber, by: 7).flatMap { first in
        WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(dayNumber: first), events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo)).dateLabels
    }
    check(japanWeeks.contains { $0.holidayName != nil } && japanWeeks.allSatisfy { $0.holidayShortName == $0.holidayName }, "F-9: Japan's weeks of 2026: the short name is the full name")
    let twOct9 = WeekLayoutEngine.layout(WeekLayoutInput(focus: day(2026, 10, 9), events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: store.calendar(for: HolidayRegion(code: "TW"), language: .zhHant))).dateLabels.first { $0.day == day(2026, 10, 9) }
    checkEqual(twOct9?.holidayName, "國慶日（補假）", "F-9: TW's 10/9 in a week column: the full name")
    checkEqual(twOct9?.holidayShortName, "補假", "F-9: TW's 10/9 in a week column: the short name is not the 10th's")

    // With the default, Japan's names are there: what the two above must not leave behind.
    check(month(.japan).dateLabels.contains { $0.day == nov3 && $0.holidayName == "文化の日" && $0.tone == .sundayOrHoliday }, "G-4: Japan: 11/3 on the month")
    check(week(.japan).dateLabels.contains { $0.day == nov23 && $0.holidayName == "勤労感謝の日" && $0.tone == .sundayOrHoliday }, "G-4: Japan: 11/23 on the week")
    checkEqual(week(.japan).allDayBand.tones[0], .sundayOrHoliday, "G-4: Japan: the column of 11/23 in the week's band")
    checkEqual(dayPage(.japan).dateLabels[0].holidayName, "勤労感謝の日", "G-4: Japan: 11/23 on the day")
    checkEqual(PageNavigation.title(.day, focus: nov23), "2026年11月23日(月) 勤労感謝の日", "G-4: Japan: the default day title")

    // The real data: the bands agree with the paper (a US week has Thanksgiving, not 勤労感謝の日) and
    // the working weekend days of China are normal on all four pages.
    let us = store.calendar(for: HolidayRegion(code: "US"), language: .en)
    let usWeek = WeekLayoutEngine.layout(WeekLayoutInput(focus: nov23, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: us))
    checkEqual(usWeek.allDayBand.tones, usWeek.dateLabels.map(\.tone), "G-4: US: the band's tones are the paper's")
    checkEqual(usWeek.dateLabels.map(\.tone), [.normal, .normal, .normal, .sundayOrHoliday, .normal, .saturday, .sundayOrHoliday], "G-4: US: Thanksgiving is red, 11/23 is not")
    let cn = store.calendar(for: HolidayRegion(code: "CN"), language: .zhHans)
    for working in [day(2024, 2, 4), day(2024, 5, 11)] {
        check(cn.isWorkday(working) && cn.name(of: working) == nil, "G-4: China: \(working) is a working day and no holiday")
        let monthPage = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2024, month: working.month), events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: cn))
        let weekPage = WeekLayoutEngine.layout(WeekLayoutInput(focus: working, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: cn))
        let dayOne = DayLayoutEngine.layout(DayLayoutInput(day: working, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: cn))
        let yearPage = YearLayoutEngine.layout(YearLayoutInput(year: 2024, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, holidays: cn))
        let tones = [monthPage.dateLabels, weekPage.dateLabels, dayOne.dateLabels, yearPage.dateLabels].map { labels in labels.first { $0.day == working }?.tone }
        checkEqual(tones, [.normal, .normal, .normal, .normal], "G-4: China: \(working) is normal on the four pages")
        let bands = [weekPage.allDayBand.days.firstIndex(of: working).map { weekPage.allDayBand.tones[$0] }, dayOne.allDayBand.tones.first]
        checkEqual(bands, [.normal, .normal], "G-4: China: \(working) is normal in the two bands")
    }
}

// MARK: - 1.2: the week start (docs/M7B_CONTRACT.md §10.8, K-11, D15, D17)
//
// W-1, W-2: the Monday path is 1.1's. W-3: the invariants of the Sunday path. G-5: nothing inside the
// Kit forgets to pass `weekStart`. W-4: the frozen copy of 1.0 reads what the Sunday path writes.
// W-5: the words, the file names, the web format and the rule of the automatic setting.

section("week start (1.2)")
do {
    // One check per function and ten years, like J-3 (504,367 single comparisons would say no more).
    var mismatch: [String: [Int: String]] = [:]
    var seen: [String: Set<Int>] = [:]
    var order: [String] = []
    func same<T: Equatable>(_ name: String, _ decade: Int, _ new: T, _ old: T, _ what: @autoclosure () -> String) {
        if seen[name] == nil {
            order.append(name)
            seen[name] = []
        }
        seen[name]!.insert(decade)
        if new != old, mismatch[name]?[decade] == nil {
            mismatch[name, default: [:]][decade] = "\(what()): got \(new), expected \(old)"
        }
    }
    func report() {
        for name in order {
            let decades = seen[name] ?? []
            for decade in 0..<10 {
                let years = "\(2000 + decade * 10)–\(2009 + decade * 10)"
                if let first = mismatch[name]?[decade] {
                    check(false, "\(name) \(years) (\(first))")
                } else {
                    check(decades.contains(decade), "\(name) \(years)")
                }
            }
        }
        mismatch = [:]
        seen = [:]
        order = []
    }

    // The type (§10.1).
    checkEqual(WeekStart.allCases, [.monday, .sunday], "WeekStart: the two cases")
    checkEqual(WeekStart.allCases.map(\.rawValue), ["monday", "sunday"], "WeekStart: the stored names")
    checkEqual(WeekStart.monday.firstWeekday, 1, "WeekStart.monday.firstWeekday")
    checkEqual(WeekStart.sunday.firstWeekday, 0, "WeekStart.sunday.firstWeekday")
    checkEqual(WeekStart.monday.order, [1, 2, 3, 4, 5, 6, 0], "WeekStart.monday.order")
    checkEqual(WeekStart.sunday.order, [0, 1, 2, 3, 4, 5, 6], "WeekStart.sunday.order")
    checkEqual(DateText.mondayFirst, WeekStart.monday.order, "DateText.mondayFirst is WeekStart.monday.order")
    checkEqual(WeekStart(weekPageDate: day(2026, 11, 2)), .monday, "WeekStart(weekPageDate:): a Monday")
    checkEqual(WeekStart(weekPageDate: day(2026, 11, 1)), .sunday, "WeekStart(weekPageDate:): a Sunday")
    checkEqual((3...7).map { WeekStart(weekPageDate: day(2026, 11, $0)) }, [nil, nil, nil, nil, nil], "WeekStart(weekPageDate:): any other day is nil")

    // W-1: the Monday path is 1.1's, with the default and with `.monday` (every day of 2000–2099).
    let firstNumber = day(2000, 1, 1).dayNumber, lastNumber = day(2099, 12, 31).dayNumber
    for number in firstNumber...lastNumber {
        let d = DayKey(dayNumber: number)
        let decade = (d.year - 2000) / 10
        let monday = d.adding(days: -((d.weekday + 6) % 7))   // the expression of 1.1
        let id = "w-" + monday.description
        let range = [monday, monday.adding(days: 7)]
        same("W-1: WeekStart.monday.column(of:)", decade, WeekStart.monday.column(of: d), (d.weekday + 6) % 7, "\(d)")
        same("W-1: WeekStart.monday.firstDay(of:)", decade, WeekStart.monday.firstDay(of: d), monday, "\(d)")
        same("W-1: mondayOnOrBefore", decade, MonthLayout.mondayOnOrBefore(d), monday, "\(d)")
        same("W-1: pageId(.week) by default", decade, PageNavigation.pageId(.week, focus: d), id, "\(d)")
        same("W-1: pageId(.week, weekStart: .monday)", decade, PageNavigation.pageId(.week, focus: d, weekStart: .monday), id, "\(d)")
        let byDefault = PageNavigation.dayRange(.week, focus: d), explicit = PageNavigation.dayRange(.week, focus: d, weekStart: .monday)
        same("W-1: dayRange(.week) by default", decade, [byDefault.start, byDefault.end], range, "\(d)")
        same("W-1: dayRange(.week, weekStart: .monday)", decade, [explicit.start, explicit.end], range, "\(d)")
        let title = PageNavigation11.title(.week, focus: d), compact = PageNavigation11.compactTitle(.week, focus: d)
        same("W-1: title(.week) by default", decade, PageNavigation.title(.week, focus: d), title, "\(d)")
        same("W-1: title(.week, weekStart: .monday)", decade, PageNavigation.title(.week, focus: d, weekStart: .monday), title, "\(d)")
        same("W-1: compactTitle(.week) by default", decade, PageNavigation.compactTitle(.week, focus: d), compact, "\(d)")
        same("W-1: compactTitle(.week, weekStart: .monday)", decade, PageNavigation.compactTitle(.week, focus: d, weekStart: .monday), compact, "\(d)")
    }
    for y in 2000...2099 {
        for m in 1...12 {
            let decade = (y - 2000) / 10
            let firstOfMonth = DayKey(year: y, month: m, day: 1)
            let offset = (firstOfMonth.weekday + 6) % 7   // the expressions of 1.1
            let first = firstOfMonth.adding(days: -offset)
            let days = (0..<42).map { first.adding(days: $0) }
            let rows = (offset + DayKey.daysInMonth(year: y, month: m) + 6) / 7
            let monthPageRange = [first, first.adding(days: 42)]
            same("W-1: MonthLayout.firstGridDay by default", decade, MonthLayout.firstGridDay(year: y, month: m), first, "\(y)-\(m)")
            same("W-1: MonthLayout.firstGridDay(weekStart: .monday)", decade, MonthLayout.firstGridDay(year: y, month: m, weekStart: .monday), first, "\(y)-\(m)")
            same("W-1: MonthLayout.rowCount by default", decade, MonthLayout.rowCount(year: y, month: m), rows, "\(y)-\(m)")
            same("W-1: MonthLayout.rowCount(weekStart: .monday)", decade, MonthLayout.rowCount(year: y, month: m, weekStart: .monday), rows, "\(y)-\(m)")
            same("W-1: MonthLayout.grid by default", decade, MonthLayout.grid(year: y, month: m).days, days, "\(y)-\(m)")
            same("W-1: MonthLayout.grid(weekStart: .monday)", decade, MonthLayout.grid(for: YearMonth(year: y, month: m), weekStart: .monday).days, days, "\(y)-\(m)")
            let r1 = PageNavigation.dayRange(.month, focus: firstOfMonth), r2 = PageNavigation.dayRange(.month, focus: firstOfMonth, weekStart: .monday)
            same("W-1: dayRange(.month) by default", decade, [r1.start, r1.end], monthPageRange, "\(y)-\(m)")
            same("W-1: dayRange(.month, weekStart: .monday)", decade, [r2.start, r2.end], monthPageRange, "\(y)-\(m)")
        }
    }
    report()

    // W-2: the Monday layouts are the same, bit for bit, with the default and with `.monday`.
    for m in 1...12 {
        let page = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: m), events: geometryEvents, inkBottoms: [.day(day(2026, m, 14)): 300, .memo: 800], now: geometryNow, calendar: tokyo))
        checkEqual(geometryMonth(m, weekStart: .monday), page, "W-2: the month 2026-\(m)")
    }
    for monday in geometryMondays {
        let page = WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: geometryEvents, inkBottoms: [:], now: geometryNow, calendar: tokyo))
        checkEqual(geometryWeek(monday, weekStart: .monday), page, "W-2: the week of \(monday)")
        let band = AllDayBandEngine.week(monday: monday, events: geometryEvents, now: geometryNow, calendar: tokyo)
        checkEqual(AllDayBandEngine.week(firstDay: monday, weekStart: .monday, events: geometryEvents, now: geometryNow, calendar: tokyo), band, "W-2: the band of the week of \(monday)")
    }

    // W-3: the Sunday month. Every first cell is a Sunday, every day of the month is on the grid, only
    // pale cells differ from the Monday grid (1, or 6 when the 1st is a Sunday), and the paper is the same.
    var sixes = 0, ones = 0
    for y in 2000...2099 {
        for m in 1...12 {
            let decade = (y - 2000) / 10
            let ym = YearMonth(year: y, month: m)
            let grid = MonthLayout.grid(for: ym, weekStart: .sunday)
            let mondayGrid = MonthLayout.grid(for: ym)
            let firstOfMonth = DayKey(year: y, month: m, day: 1)
            same("W-3: the first cell of a Sunday month is a Sunday", decade, grid.days[0].weekday, 0, "\(y)-\(m)")
            same("W-3: 42 days in a row", decade, grid.days, (0..<42).map { grid.days[0].adding(days: $0) }, "\(y)-\(m)")
            same("W-3: firstGridDay", decade, MonthLayout.firstGridDay(year: y, month: m, weekStart: .sunday), grid.days[0], "\(y)-\(m)")
            let inMonth = (1...DayKey.daysInMonth(year: y, month: m)).map { DayKey(year: y, month: m, day: $0) }
            same("W-3: every day of the month is on the grid", decade, inMonth.allSatisfy { grid.days.contains($0) }, true, "\(y)-\(m)")
            same("W-3: every row the month needs is counted", decade, grid.lastVisibleDay >= inMonth[inMonth.count - 1], true, "\(y)-\(m)")
            let onlySunday = Set(grid.days).subtracting(mondayGrid.days)
            let onlyMonday = Set(mondayGrid.days).subtracting(grid.days)
            same("W-3: only pale cells differ", decade, (onlySunday.union(onlyMonday)).allSatisfy { !ym.contains($0) }, true, "\(y)-\(m)")
            let isSix = firstOfMonth.weekday == 0
            same("W-3: 6 differ when the 1st is a Sunday, else 1", decade, [onlySunday.count, onlyMonday.count], isSix ? [6, 6] : [1, 1], "\(y)-\(m)")
            if isSix { sixes += 1 } else { ones += 1 }
            let page = MonthLayoutEngine.layout(MonthLayoutInput(month: ym, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo, weekStart: .sunday))
            let mondayPage = MonthLayoutEngine.layout(MonthLayoutInput(month: ym, events: [], inkBottoms: [:], now: geometryNow, calendar: tokyo))
            same("W-3: layout.month", decade, page.month, ym, "\(y)-\(m)")
            same("W-3: the month's page id does not change", decade, page.pageId, mondayPage.pageId, "\(y)-\(m)")
            same("W-3: 43 cells", decade, page.cells.count, 43, "\(y)-\(m)")
            same("W-3: 6 rows", decade, page.rows.count, 6, "\(y)-\(m)")
            same("W-3: the rows are the grid's", decade, page.rows.flatMap(\.days), grid.days, "\(y)-\(m)")
            same("W-3: without events the size is Monday's", decade, page.size, mondayPage.size, "\(y)-\(m)")
            let r = PageNavigation.dayRange(.month, focus: firstOfMonth, weekStart: .sunday)
            same("W-3: dayRange(.month)", decade, [r.start, r.end], [grid.days[0], grid.days[0].adding(days: 42)], "\(y)-\(m)")
        }
    }
    report()
    checkEqual([sixes, ones], [172, 1_028], "W-3: 172 months with the 1st on a Sunday, 1,028 others (§10.2)")

    // W-3: every Sunday week that has a day of 2000–2099.
    var sunday = day(1999, 12, 26)
    var weeks = 0
    while sunday.year < 2100 {
        let decade = max(0, (sunday.year - 2000) / 10)
        let k = weeks % 7
        let focus = sunday.adding(days: k)
        let days = (0..<7).map { sunday.adding(days: $0) }
        let id = "w-" + sunday.description
        same("W-3: pageId of a Sunday week", decade, PageNavigation.pageId(.week, focus: focus, weekStart: .sunday), id, "\(focus)")
        let r = PageNavigation.dayRange(.week, focus: focus, weekStart: .sunday)
        same("W-3: dayRange(.week)", decade, [r.start, r.end], [sunday, sunday.adding(days: 7)], "\(focus)")
        same("W-3: column(of:)", decade, WeekStart.sunday.column(of: focus), k, "\(focus)")
        same("W-3: firstDay(of:)", decade, WeekStart.sunday.firstDay(of: focus), sunday, "\(focus)")
        let parsed = PageNavigation.parse(pageId: id)
        same("W-3: parse reads the Sunday id", decade, parsed?.focus, sunday, id)
        same("W-3: parse and pageId go round", decade, parsed.map { PageNavigation.pageId($0.kind, focus: $0.focus, weekStart: .sunday) }, id, id)
        same("W-3: move keeps the form", decade, PageNavigation.pageId(.week, focus: PageNavigation.move(.week, focus: focus, by: 1), weekStart: .sunday), "w-" + sunday.adding(days: 7).description, "\(focus)")
        let page = WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: [], inkBottoms: [:], now: focus.startOfDay(in: tokyo).addingTimeInterval(3_600), calendar: tokyo, holidays: .none, weekStart: .sunday))
        same("W-3: layout.pageId", decade, page.pageId, id, "\(focus)")
        same("W-3: layout.days", decade, page.days, days, "\(focus)")
        same("W-3: the tones of the columns: 0 red, 6 blue", decade, page.dateLabels.map(\.tone), [.sundayOrHoliday, .normal, .normal, .normal, .normal, .normal, .saturday], "\(focus)")
        same("W-3: today's column", decade, page.todayColumn, k, "\(focus)")
        same("W-3: the band's today column", decade, page.allDayBand.todayColumn, k, "\(focus)")
        same("W-3: the band's days", decade, page.allDayBand.days, days, "\(focus)")
        same("W-3: the band's tones", decade, page.allDayBand.tones, page.dateLabels.map(\.tone), "\(focus)")
        same("W-3: dayAt", decade, (0..<7).map { page.dayAt(point: CGPoint(x: page.columnFrame($0).midX, y: 100)) }, days.map { Optional($0) }, "\(focus)")
        weeks += 1
        sunday = sunday.adding(days: 7)
    }
    report()
    checkEqual(weeks, 5_219, "W-3: the 5,219 Sunday weeks from the one with 2000-01-01 to 2099-12-27")

    // G-5: with `.sunday`, the whole of each page runs from the Sunday (like G-4: nothing inside the
    // Kit may forget to pass it). 2026-11-01 is a Sunday; the Monday grid starts on 10/26.
    let wednesday = day(2026, 11, 4)
    let nov1 = day(2026, 11, 1)
    let week = (0..<7).map { nov1.adding(days: $0) }
    let weekEvents = [
        LayoutEvent(id: "sun", title: "sun", allDay: false, start: date(2026, 11, 1, 9), end: date(2026, 11, 1, 10), colorHex: "#2563eb", calendarId: "c"),
        LayoutEvent(id: "sat", title: "sat", allDay: false, start: date(2026, 11, 7, 9), end: date(2026, 11, 7, 10), colorHex: "#2563eb", calendarId: "c"),
        LayoutEvent(id: "bar", title: "bar", allDay: true, start: date(2026, 10, 30), end: date(2026, 11, 3), colorHex: "#2563eb", calendarId: "c"),
    ]
    let weekNow = date(2026, 11, 1, 12)
    let sundayWeek = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: weekEvents, inkBottoms: [:], now: weekNow, calendar: tokyo, weekStart: .sunday))
    checkEqual(sundayWeek.pageId, "w-2026-11-01", "G-5: the week's page id")
    checkEqual(sundayWeek.days, week, "G-5: the week's days")
    checkEqual(sundayWeek.dateLabels.map(\.day), week, "G-5: the week's date labels")
    checkEqual(sundayWeek.allDayBand.days, week, "G-5: the week's band")
    checkEqual(sundayWeek.todayColumn, 0, "G-5: the week's today column")
    checkEqual(sundayWeek.allDayBand.todayColumn, 0, "G-5: the band's today column")
    checkEqual(sundayWeek.nowLine?.x0, PaperSpec.weekGutter, "G-5: the now line in column 0")
    checkEqual(sundayWeek.timedBoxes.first { $0.eventId == "sun" }.map { sundayWeek.column(atX: $0.frame.midX) }, 0, "G-5: Sunday's box in column 0")
    checkEqual(sundayWeek.timedBoxes.first { $0.eventId == "sat" }.map { sundayWeek.column(atX: $0.frame.midX) }, 6, "G-5: Saturday's box in column 6")
    checkEqual(sundayWeek.allDayBand.bars.map { [$0.startCol, $0.endCol] }, [[0, 1]], "G-5: the band's bar runs from column 0")
    check(sundayWeek.allDayBand.bars.first?.continuesLeft == true && sundayWeek.allDayBand.bars.first?.continuesRight == false, "G-5: the bar started before the Sunday")
    checkEqual(AllDayBandEngine.week(firstDay: wednesday, weekStart: .sunday, events: weekEvents, now: weekNow, calendar: tokyo), sundayWeek.allDayBand, "G-5: AllDayBandEngine.week(firstDay:weekStart:) normalizes like the page")
    let sundayMonth = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: weekEvents, inkBottoms: [:], now: weekNow, calendar: tokyo, weekStart: .sunday))
    checkEqual(sundayMonth.rows[0].days, week, "G-5: the month's first row")
    checkEqual(sundayMonth.cells[.day(nov1)], CGRect(x: 0, y: 0, width: PaperSpec.monthColumnWidth, height: sundayMonth.rows[0].frame.height), "G-5: 11/1 is the first cell")
    check(sundayMonth.cells[.day(day(2026, 12, 12))] != nil && sundayMonth.cells[.day(day(2026, 10, 26))] == nil, "G-5: the grid ends on 12/12 and does not have 10/26")
    checkEqual(sundayMonth.dateLabels[0].day, nov1, "G-5: the month's date labels")
    check(sundayMonth.dateLabels.first?.tone == .sundayOrHoliday && sundayMonth.dateLabels[6].tone == .saturday, "G-5: the month's colours follow the date, not the column")
    checkEqual(sundayMonth.timedChips.first { $0.eventId == "sun" }.map { Int($0.frame.minX / PaperSpec.monthColumnWidth) }, 0, "G-5: Sunday's chip in column 0")
    checkEqual(PageNavigation.title(.week, focus: wednesday, weekStart: .sunday), "2026年11月1日〜11月7日", "G-5: the week's title")
    checkEqual(PageNavigation.title(.week, focus: nov1, weekStart: .sunday), "2026年11月1日〜11月7日", "G-5: the week's title from its Sunday")
    checkEqual(PageNavigation.title(.week, focus: nov1), "2026年10月26日〜11月1日", "G-5: the same day under Monday")
    checkEqual(PageNavigation.compactTitle(.week, focus: wednesday, weekStart: .sunday), "11/1〜11/7", "G-5: the week's compact title")
    checkEqual(PageNavigation.title(.week, focus: day(2026, 12, 30), weekStart: .sunday), "2026年12月27日〜2027年1月2日", "G-5: a week across the year end")
    checkEqual(AppExport.pdfFileName(kind: .week, focus: wednesday, weekStart: .sunday), "てがきカレンダー 2026年11月1日〜11月7日 週.pdf", "G-5: the PDF's file name")
    checkEqual(AppExport.pdfFileName(kind: .month, focus: wednesday, weekStart: .sunday), AppExport11.pdfFileName(kind: .month, focus: wednesday), "G-5: the month's file name does not change")
    checkEqual(PageNavigation.pageId(.month, focus: wednesday, weekStart: .sunday), PageNavigation.pageId(.month, focus: wednesday), "G-5: the month's id does not change")
    checkEqual(PageNavigation.pageId(.day, focus: wednesday, weekStart: .sunday), "d-2026-11-04", "G-5: the day's id does not change")
    // A cell answers for its date wherever its column is (DateTap, the lasso and the events read the
    // same days), and a tall stroke on a cell the grid does not have does not grow the paper (§10.2).
    let dec12 = day(2026, 12, 12)
    if let cell = sundayMonth.cells[.day(dec12)] {
        let center = CGPoint(x: cell.midX, y: cell.midY)
        checkEqual(sundayMonth.cell(at: center), .day(dec12), "G-5: the cell at a point of 12/12")
        checkEqual(sundayMonth.inkCell(forCenter: center), .day(dec12), "G-5: a stroke there belongs to 12/12")
        checkEqual(sundayMonth.dayAt(point: center), dec12, "G-5: a double tap there is 12/12")
        checkEqual(sundayMonth.eventRange(for: cell.insetBy(dx: 40, dy: 40), now: weekNow, calendar: tokyo)?.start, dec12.startOfDay(in: tokyo), "G-5: an event drawn there is on 12/12")
    } else {
        check(false, "G-5: 12/12 has a cell")
    }
    func paperHeight(_ ink: [CellKey: CGFloat], _ weekStart: WeekStart) -> CGFloat {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: [], inkBottoms: ink, now: weekNow, calendar: tokyo, weekStart: weekStart)).size.height
    }
    checkEqual(paperHeight([.day(day(2026, 10, 26)): 900], .sunday), paperHeight([:], .sunday), "G-5: a tall stroke on 10/26 does not grow the Sunday paper")
    checkEqual(paperHeight([.day(dec12): 900], .monday), paperHeight([:], .monday), "G-5: a tall stroke on 12/12 does not grow the Monday paper")
    check(paperHeight([.day(dec12): 900], .sunday) > paperHeight([:], .sunday), "G-5: on the Sunday paper it does")
    // A band across the weekend is cut at the row's end: Friday to Monday makes two bars under Sunday.
    let friToMon = [LayoutEvent(id: "weekend", title: "weekend", allDay: true, start: date(2026, 11, 6), end: date(2026, 11, 10), colorHex: "#2563eb", calendarId: "c")]
    let sundayBars = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: friToMon, inkBottoms: [:], now: weekNow, calendar: tokyo, weekStart: .sunday)).allDayBars
    checkEqual(sundayBars.map(\.row), [0, 1], "G-5: Friday to Monday is two bars under Sunday")
    checkEqual(sundayBars.map(\.continuesRight), [true, false], "G-5: the first bar goes on to the right")
    checkEqual(sundayBars.map(\.continuesLeft), [false, true], "G-5: the second bar comes from the left")
    let mondayBars = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: friToMon, inkBottoms: [:], now: weekNow, calendar: tokyo)).allDayBars
    func columns(_ bars: [AllDayBar]) -> [Int] { bars.map { Int((($0.frame.width + 2 * PaperSpec.cellInset) / PaperSpec.monthColumnWidth).rounded()) } }
    checkEqual(columns(sundayBars), [2, 2], "G-5: Friday and Saturday, Sunday and Monday under Sunday")
    checkEqual(columns(mondayBars), [3, 1], "G-5: Friday to Sunday, Monday under Monday")

    // W-4: K-11 on the frozen copy of 1.0 (§10.2). The new code writes, the rules of 1.0 read.
    func point10(_ x: CGFloat, _ y: CGFloat, _ n: Int) -> InkPoint {
        InkPoint(x: x + CGFloat(n) * 5, y: y + CGFloat(n), dtMs: 8 * n, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)
    }
    func inkStroke(_ id: String, _ cell: CellKey, x: CGFloat, y: CGFloat = 100, t: Int = 1_780_000_000_000) -> InkStroke {
        InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, dev: "ipad-12", points: (0..<4).map { point10(x, y, $0) })
    }
    var sundayPage = InkPage(pageId: "w-2026-11-01")
    sundayPage.add(inkStroke("s1", .grid, x: 80, y: 300))
    sundayPage.add(inkStroke("s2", .grid, x: 1300, y: 1500))
    sundayPage.add(inkStroke("s3-gone", .grid, x: 500))
    sundayPage.remove(ids: ["s3-gone"], at: 1_780_000_100_000)
    var hiddenPage = InkPage(pageId: "m1-2026-11")
    hiddenPage.add(inkStroke("both", .day(day(2026, 11, 14)), x: 20))
    hiddenPage.add(inkStroke("sunOnly", .day(day(2026, 12, 12)), x: 20))
    hiddenPage.add(inkStroke("monOnly", .day(day(2026, 10, 26)), x: 20))
    hiddenPage.add(inkStroke("memo", .memo, x: 20))
    do {
        let sunday10 = InkPageV10(json: try JSONValueV10.parse(sundayPage.jsonValue.serializedData()))
        checkEqual(sunday10.pageId, "w-2026-11-01", "W-4: 1.0 reads the Sunday page's id")
        checkEqual(sunday10.liveStrokeIds.sorted(), ["s1", "s2"], "W-4: 1.0 reads its live strokes")
        checkEqual(Array(sunday10.deleted.keys), ["s3-gone"], "W-4: 1.0 reads its tombstone")
        checkEqual(sunday10.jsonValue.serialized(), sundayPage.jsonValue.serialized(), "W-4: 1.0 writes the same JSON back")
        check(!BandMigrationV10.needsMigration(sunday10) && BandMigrationV10.migrate(sunday10) == sunday10, "W-4: BandMigration of 1.0 moves nothing on a Sunday page")
        checkEqual(try InkPageCodecV10.decode(InkPageCodec.encode(sundayPage)), sunday10, "W-4: the stored file form reads in 1.0")
        checkEqual(try InkPageCodec.decode(InkPageCodecV10.encode(sunday10)), sundayPage, "W-4: the file 1.0 writes reads in the new code")
        var older10 = InkPageV10.empty(pageId: "w-2026-11-01")
        older10.add(InkStrokeV10(id: "s0", cell: .grid, tool: .pen, color: "#1f2937", t: 1_770_000_000_000, dev: "ipad-10", points: (0..<4).map { n in InkPointV10(x: 300 + CGFloat(n), y: 100, dtMs: 8 * n, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }))
        let merged10 = InkPageV10.merge(older10, sunday10)
        checkEqual(merged10.liveStrokeIds.sorted(), ["s0", "s1", "s2"], "W-4: merge of 1.0: the union")
        check(merged10.deleted["s3-gone"] != nil && merged10.pageId == "w-2026-11-01", "W-4: merge of 1.0: the tombstone stays, the id does not change")
        checkEqual(InkPageV10.merge(sunday10, sunday10), sunday10, "W-4: merge of 1.0 with itself")
        checkEqual(cellsV10(pageId: "w-2026-11-01"), [.grid], "W-4: 1.0's table of the page has the grid")
        checkEqual(LedgerV10.drawnIds(page: sunday10, cells: [.grid]).sorted(), ["s1", "s2"], "W-4: the ledger of 1.0 would draw the strokes if it opened the page")

        // A month page with strokes on cells of each grid only: nothing moves, nothing is lost.
        let month10 = InkPageV10(json: try JSONValueV10.parse(hiddenPage.jsonValue.serializedData()))
        let cells10 = cellsV10(pageId: "m1-2026-11")
        check(!cells10.contains(.day(DayKeyV10(year: 2026, month: 12, day: 12))) && cells10.contains(.day(DayKeyV10(year: 2026, month: 10, day: 26))), "W-4: 1.0's table has 10/26 and not 12/12")
        checkEqual(LedgerV10.drawnIds(page: month10, cells: cells10).sorted(), ["both", "memo", "monOnly"], "W-4: 1.0 does not draw the stroke of a cell it has not")
        checkEqual(month10.liveStrokeIds.sorted(), ["both", "memo", "monOnly", "sunOnly"], "W-4: 1.0 keeps it")
        checkEqual(month10.inkBottoms()[.day(DayKeyV10(year: 2026, month: 12, day: 12))].map { $0 > 0 }, true, "W-4: (the stroke is read with its cell)")
        let merged = InkPageV10.merge(month10, month10)
        check(merged == month10 && merged.strokes["sunOnly"] != nil, "W-4: merge of 1.0 keeps the stroke of the missing cell")
        checkEqual(month10.jsonValue.serialized(), hiddenPage.jsonValue.serialized(), "W-4: 1.0 writes the month page back the same")

        // The export of the new code through 1.0's door.
        let document = AppExport.Document(exportedAt: "2026-11-04T12:00:00+09:00", app: "ios/1.2 (1)", pages: [hiddenPage, sundayPage])
        let bytes = AppExport.encode(document)
        let parsed10 = try AppExportV10.parse(json: JSONValueV10.parse(bytes))
        checkEqual(parsed10.pages.map(\.pageId), ["m1-2026-11", "w-2026-11-01"], "W-4: 1.0 reads both pages of the export")
        checkEqual(parsed10.pages, [month10, sunday10], "W-4: the pages come in whole")
        checkEqual(AppExportV10.encode(AppExportV10.Document(exportedAt: parsed10.exportedAt, app: parsed10.app, pages: parsed10.pages)), bytes, "W-4: 1.0 writes the same bytes back")
        checkEqual(appParseError(.object(["format": .string("tegaki-web-export"), "v": .number(1)])), .notAnExport, "W-4: a web file is not an app export (the new code)")
        var webIsRefused = false
        do {
            _ = try AppExportV10.parse(json: JSONValueV10.parse(Data(##"{"format":"tegaki-web-export","v":1,"pages":[]}"##.utf8)))
        } catch let error as WebImportV10.ParseError {
            webIsRefused = error == .notAnExport
        }
        check(webIsRefused, "W-4: nor in 1.0")
    } catch {
        check(false, "W-4: threw \(error)")
    }

    // W-5: the page's words, the web format, the rule of the automatic setting, the hidden strokes.
    checkEqual(StrokeBudget.pageLabel("w-2026-11-01"), "週のページ（2026年11月1日〜11月7日）", "W-5: pageLabel of a Sunday page runs from its Sunday")
    checkEqual(StrokeBudget.pageLabel("w-2026-11-01", language: .ja), "週のページ（2026年11月1日〜11月7日）", "W-5: pageLabel(language: .ja) of a Sunday page")
    checkEqual(StrokeBudget.pageLabel("w-2026-11-02"), "週のページ（2026年11月2日〜11月8日）", "W-5: pageLabel of a Monday page")
    checkEqual(StrokeBudget.pageLabel("w-2026-11-02", language: .ja), "週のページ（2026年11月2日〜11月8日）", "W-5: pageLabel(language: .ja) of a Monday page")
    checkEqual(StrokeBudget.pageLabel("w-2026-11-04"), StrokeBudget11.pageLabel("w-2026-11-04"), "W-5: pageLabel of a date that is neither reads as Monday, as in 1.1")
    checkEqual(["w-2026-11-01"].map(StrokeBudget.pageLabel), ["週のページ（2026年11月1日〜11月7日）"], "W-5: .map(StrokeBudget.pageLabel) still compiles")
    checkEqual(AppExport.pdfFileName(kind: .week, focus: nov1, holidays: .none, language: .ja, weekStart: .sunday), "てがきカレンダー 2026年11月1日〜11月7日 週.pdf", "W-5: pdfFileName with every argument")
    checkEqual(WebImport.PageId.parse("w-2026-11-01"), nil, "W-5: the web format's Sunday w- stays nil")
    checkEqual(WebImport.PageId.parse("w-2026-11-02"), .week(day(2026, 11, 2)), "W-5: the web format's Monday w-")
    do {
        let web = ##"{"format":"tegaki-web-export","v":1,"pages":[{"pageId":"w-2026-11-01","updatedAt":5,"deleted":{},"strokes":{"x":{"id":"x","tool":"pen","color":"#000000","size":3.5,"t":5,"pts":[1,1,0.5,2,2,0.5]}}}]}"##
        let conversion = try WebImport.convert(WebImport.parse(Data(web.utf8)))
        check(conversion.pages.isEmpty && conversion.skipped.map(\.reason) == [.legacyPageId], "W-5: a web file's Sunday page is refused as legacy")
    } catch {
        check(false, "W-5: the web file threw \(error)")
    }
    let automatic: [(String?, Locale.Weekday, WeekStart)] = [("JP", .sunday, .monday), ("JP", .monday, .monday), ("US", .sunday, .sunday), ("GB", .monday, .monday),
                                                              ("EG", .saturday, .monday), ("MV", .friday, .monday), (nil, .sunday, .monday), (nil, .monday, .monday)]
    for (region, first, expected) in automatic {
        checkEqual(WeekStart.automatic(region: region, firstDayOfWeek: first), expected, "W-5: automatic of \(region ?? "nil") whose week starts on \(first)")
    }
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: hiddenPage, weekStart: .monday), ["sunOnly"], "W-5: hidden under Monday")
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: hiddenPage, weekStart: .sunday), ["monOnly"], "W-5: hidden under Sunday")
    var erased = hiddenPage
    erased.remove(ids: ["monOnly"], at: 1_780_000_200_000)
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: erased, weekStart: .sunday), [], "W-5: an erased stroke is not hidden")
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: sundayPage, weekStart: .monday), [], "W-5: a week page has no hidden stroke")
    var monthOnMonday = InkPage(pageId: "m1-2026-10")
    for (i, d) in MonthLayout.grid(year: 2026, month: 10).days.enumerated() { monthOnMonday.add(inkStroke("m\(i)", .day(d), x: 20)) }
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: monthOnMonday, weekStart: .monday), [], "W-5: nothing is hidden on Monday for Monday's ink (J-4)")
    checkEqual(WeekStartImpact.hiddenStrokeIds(in: monthOnMonday, weekStart: .sunday).count, 1, "W-5: one pale cell is lost in a month that does not start on a Sunday")
    let form = WeekStartImpact.weekPages(["w-2026-11-01", "w-2026-11-02", "w-2026-11-09", "w-2026-11-04", "wb-2026-11-02", "m1-2026-11", "d-2026-11-01", "y-2026", "w-2026-13-01", ""])
    checkEqual([form.monday, form.sunday], [2, 1], "W-5: weekPages counts by the date's weekday")
}

// MARK: - 1.2.1: the rating prompt (docs/R1_2_1.md §2.3, §2.5, §2.7)
//
// When the app may ask StoreKit for the App Store rating prompt: 3 days of the person's own ink, 7 days
// since the first use, once per version, 90 days apart, someone who can edit, and a calm moment (◀ ▶
// from a page written on, 3 s after the last ink, 60 s in front). 34 checks; the same cases are in
// TegakiKit/Tests/AccessTests/ReviewPromptTests.swift.

section("review prompt (1.2.1)")
do {
    let until = date(2027, 1, 1)
    let subscribed = AccessState.subscribed(Subscription(plan: .yearly, until: until, willAutoRenew: true, inGrace: false))
    let trial = AccessState.trial(Trial(plan: .monthly, until: until, willAutoRenew: true))
    let first = day(2026, 11, 10)
    func due(_ record: ReviewRecord, _ offset: Int, _ version: String, _ access: AccessState) -> Bool {
        ReviewPrompt.isDue(record, today: first.adding(days: offset), version: version, access: access)
    }

    // The numbers (§2.3).
    checkEqual([ReviewPrompt.inkDaysNeeded, ReviewPrompt.daysSinceFirstUse, ReviewPrompt.daysBetweenRequests], [3, 7, 90], "review: 3 days of ink, 7 days of use, 90 days apart")
    checkEqual([ReviewPrompt.quietAfterInk, ReviewPrompt.activeAtLeast, ReviewPrompt.pauseOnNewPage], [3, 60, 2], "review: 3 s after the ink, 60 s in front, a pause of 2 s")

    // usedOn: the first day once.
    checkEqual(ReviewPrompt.usedOn(ReviewRecord(), today: first), ReviewRecord(firstUseDay: first), "review: usedOn records the first day")
    checkEqual(ReviewPrompt.usedOn(ReviewRecord(firstUseDay: first), today: first.adding(days: 5)).firstUseDay, first, "review: usedOn keeps an earlier day")

    // inkWritten: one per day.
    let one = ReviewPrompt.inkWritten(ReviewRecord(), today: first)
    checkEqual(one.inkDays, 1, "review: the first day of ink counts")
    checkEqual(one.firstUseDay, first, "review: ink is a use too (firstUseDay)")
    checkEqual(ReviewPrompt.inkWritten(one, today: first), one, "review: the same day counts once")
    let three = [1, 4].reduce(one) { ReviewPrompt.inkWritten($0, today: first.adding(days: $1)) }
    checkEqual(three.inkDays, 3, "review: three different days are three")
    checkEqual(three.lastInkDay, first.adding(days: 4), "review: lastInkDay is the last day counted")

    // isDue.
    check(!due(three, 6, "1.2.1", subscribed), "review: day 6 is too early")
    check(due(three, 7, "1.2.1", subscribed), "review: due on day 7 when subscribed")
    check(due(three, 7, "1.2.1", trial), "review: due in the trial too")
    check(!due(ReviewPrompt.inkWritten(one, today: first.adding(days: 1)), 30, "1.2.1", subscribed), "review: two days of ink are not enough")
    check(!due(ReviewRecord(inkDays: 3, lastInkDay: first.adding(days: 4)), 30, "1.2.1", subscribed), "review: not without a first day")
    check(!due(three, -1, "1.2.1", subscribed), "review: not on a day before the first use (a clock set back)")
    check(!due(three, 7, "", subscribed), "review: not without a version")
    for reason in [ReadOnlyReason.notSubscribed, .expired, .billingRetry, .revoked, .unknown] {
        check(!due(three, 7, "1.2.1", .readOnly(reason)), "review: not while read only (\(reason.rawValue))")
    }

    // requested: the version and the day, the ink from zero.
    let askedOn = first.adding(days: 7)
    let asked = ReviewPrompt.requested(three, today: askedOn, version: "1.2.1")
    check(asked.lastRequestVersion == "1.2.1" && asked.lastRequestDay == askedOn, "review: requested remembers the version and the day")
    checkEqual(asked.inkDays, 0, "review: the ink counts again from zero")
    checkEqual(ReviewPrompt.inkWritten(asked, today: askedOn).inkDays, 0, "review: ink on the day of the request does not count")
    checkEqual(asked.firstUseDay, first, "review: the first day stays")

    // The next version: 90 days and three new days of ink.
    let later = [1, 2, 3].reduce(asked) { ReviewPrompt.inkWritten($0, today: askedOn.adding(days: $1)) }
    check(!due(later, 7 + 200, "1.2.1", subscribed), "review: never twice in one version")
    check(!due(later, 7 + 89, "1.3", subscribed), "review: 89 days after the request is too early")
    check(due(later, 7 + 90, "1.3", subscribed), "review: due 90 days after the request, in a new version")
    check(!due(asked, 7 + 90, "1.3", subscribed), "review: not in a new version without new days of ink")

    // isCalmMoment: the moment of ◀ ▶.
    check(!ReviewPrompt.isCalmMoment(leftPageWithInk: false, secondsSinceInk: 10, secondsActive: 600), "review: not after a page without ink")
    check(!ReviewPrompt.isCalmMoment(leftPageWithInk: true, secondsSinceInk: nil, secondsActive: 600), "review: not without the time of the ink")
    check(!ReviewPrompt.isCalmMoment(leftPageWithInk: true, secondsSinceInk: 2.9, secondsActive: 600), "review: not 2.9 s after the ink")
    check(ReviewPrompt.isCalmMoment(leftPageWithInk: true, secondsSinceInk: 3, secondsActive: 60), "review: calm 3 s after the ink and 60 s in front")
    check(!ReviewPrompt.isCalmMoment(leftPageWithInk: true, secondsSinceInk: 10, secondsActive: 59), "review: not 59 s after the app came to the front")
}

// MARK: - 1.2.2: the age range (docs/R1_2_2.md §3.2, §3.3, §6.1)
//
// Whether the app reads Apple's regulatory flag and asks for the age range (Apple's Declared Age Range),
// and when the screen is calm enough for the system sheet. 478 checks: the constants (3), the OS bands
// (10), the named rows of §3.3 (15), two launches step by step (2), every input of `nextStep` (192) and
// every input of `canAskNow` (256). The same cases are in TegakiKit/Tests/AccessTests/AgeAssuranceTests.swift.

section("age range (1.2.2)")
do {
    func step(_ band: AgeAssurance.Band, _ signal: AgeAssurance.Signal, asked: Bool = false, screenshot: Bool = false,
              testHost: Bool = false, onMac: Bool = false) -> AgeAssurance.Step {
        AgeAssurance.nextStep(band: band, signal: signal, askedThisLaunch: asked, screenshot: screenshot,
                              testHost: testHost, onMac: onMac)
    }

    // The constants (3).
    checkEqual(AgeAssurance.ageGates, [13, 16, 18], "age: the age gates are 13, 16 and 18")
    checkEqual(AgeAssurance.settle, 1, "age: 1 s from a calm moment to the sheet")
    checkEqual(AgeAssurance.quietAfterInk, 3, "age: 3 s without new ink")

    // The OS bands (10).
    for (major, minor) in [(17, 0), (18, 7), (26, 0), (26, 1)] {
        checkEqual(AgeAssurance.band(major: major, minor: minor), .noRegionCheck, "age: \(major).\(minor) has no region check")
    }
    for (major, minor) in [(26, 2), (26, 3)] {
        checkEqual(AgeAssurance.band(major: major, minor: minor), .eligibility, "age: \(major).\(minor) reads isEligibleForAgeFeatures")
    }
    for (major, minor) in [(26, 4), (26, 5), (27, 0), (27, 2)] {
        checkEqual(AgeAssurance.band(major: major, minor: minor), .regulatoryFeatures, "age: \(major).\(minor) reads requiredRegulatoryFeatures")
    }

    // The named rows of §3.3 (15).
    checkEqual(step(.regulatoryFeatures, .required, screenshot: true), .stop(.screenshotMode), "age: row 1, screenshot mode")
    checkEqual(step(.regulatoryFeatures, .required, testHost: true), .stop(.testHost), "age: row 2, the test host")
    checkEqual(step(.regulatoryFeatures, .required, onMac: true), .stop(.mac), "age: row 3, a Mac or Apple Vision Pro")
    checkEqual(step(.regulatoryFeatures, .required, asked: true), .stop(.askedThisLaunch), "age: row 4, once per launch")
    checkEqual(step(.noRegionCheck, .notRead), .stop(.oldSystem), "age: row 5, iOS 17.0–26.1 (not read)")
    checkEqual(step(.noRegionCheck, .required), .stop(.oldSystem), "age: row 5, iOS 17.0–26.1 (whatever the signal)")
    checkEqual(step(.eligibility, .notRead), .readEligibility, "age: row 6, 26.2–26.3 reads eligibility")
    checkEqual(step(.eligibility, .required), .requestAgeRange, "age: row 8, 26.2–26.3 eligible asks")
    checkEqual(step(.eligibility, .notRequired), .stop(.notRequired), "age: row 9, 26.2–26.3 not eligible")
    checkEqual(step(.eligibility, .unreadable), .stop(.unreadable), "age: row 10, 26.2–26.3 unreadable")
    checkEqual(step(.regulatoryFeatures, .notRead), .readRegulatoryFeatures, "age: row 7, 26.4– reads the regulatory features")
    checkEqual(step(.regulatoryFeatures, .required), .requestAgeRange, "age: row 8, 26.4– required asks")
    checkEqual(step(.regulatoryFeatures, .notRequired), .stop(.notRequired), "age: row 9, 26.4– not required (Japan)")
    checkEqual(step(.regulatoryFeatures, .unreadable), .stop(.unreadable), "age: row 10, 26.4– unreadable")
    checkEqual(step(.regulatoryFeatures, .notRead, screenshot: true), .stop(.screenshotMode), "age: screenshot mode stops before any read")

    // Two launches, step by step (2): the signal and `askedThisLaunch` change as the app would change them.
    func walk(band: AgeAssurance.Band, flag: AgeAssurance.Signal) -> [AgeAssurance.Step] {
        var signal = AgeAssurance.Signal.notRead
        var asked = false
        var steps: [AgeAssurance.Step] = []
        while steps.count < 10 {
            let next = step(band, signal, asked: asked)
            steps.append(next)
            switch next {
            case .stop: return steps
            case .readRegulatoryFeatures, .readEligibility: signal = flag
            case .requestAgeRange: asked = true
            }
        }
        return steps
    }
    checkEqual(walk(band: .regulatoryFeatures, flag: .required), [.readRegulatoryFeatures, .requestAgeRange, .stop(.askedThisLaunch)],
               "age: a person with the flag (26.5) reads, asks, stops")
    checkEqual(walk(band: .regulatoryFeatures, flag: .notRequired), [.readRegulatoryFeatures, .stop(.notRequired)],
               "age: a person in Japan (26.5) reads and stops")

    // Every input of nextStep (2⁴ × 3 × 4 = 192): only the four named inputs touch the API (read or ask),
    // and only the two named ones show the sheet.
    let bands: [AgeAssurance.Band] = [.noRegionCheck, .eligibility, .regulatoryFeatures]
    let signals: [AgeAssurance.Signal] = [.notRead, .required, .notRequired, .unreadable]
    for flags in 0..<16 {
        let asked = flags & 1 != 0, screenshot = flags & 2 != 0, testHost = flags & 4 != 0, onMac = flags & 8 != 0
        for band in bands {
            for signal in signals {
                let next = step(band, signal, asked: asked, screenshot: screenshot, testHost: testHost, onMac: onMac)
                let touches: Bool
                let shows: Bool
                switch next {
                case .stop: touches = false; shows = false
                case .readRegulatoryFeatures, .readEligibility: touches = true; shows = false
                case .requestAgeRange: touches = true; shows = true
                }
                let plain = flags == 0 && band != .noRegionCheck
                let wantTouches = plain && (signal == .notRead || signal == .required)
                let wantShows = plain && signal == .required
                check(touches == wantTouches && shows == wantShows,
                      "age: nextStep(\(band), \(signal), asked \(asked), screenshot \(screenshot), testHost \(testHost), onMac \(onMac)) = \(next)")
            }
        }
    }

    // Every input of canAskNow (2⁸ = 256): true only when in front, past the guide, nothing up, no
    // question, no save failure, the paywall decided, no toast and no fresh ink.
    for bits in 0..<256 {
        let v = (0..<8).map { bits & (1 << $0) != 0 }
        let calm = AgeAssurance.canAskNow(active: v[0], onboardingDone: v[1], sheetIsUp: v[2], accountQuestion: v[3],
                                          saveFailed: v[4], firstPaywallPending: v[5], toastShowing: v[6], inkRecently: v[7])
        let theOne = v == [true, true, false, false, false, false, false, false]
        check(calm == theOne, "age: canAskNow\(v) is \(calm)")
    }
}

// MARK: - Summary
//
// CI checks the count as a number: anything below N − 50 means a section went missing (.github/
// workflows/build.yml; docs/M7B_CONTRACT.md §7.1). N of 1.2 is in docs/M7B.md (K2).

print("")
if failures.isEmpty {
    print("KitChecks: all \(passed) checks passed")
    exit(0)
} else {
    print("KitChecks: \(failures.count) of \(passed + failures.count) checks FAILED")
    for f in failures { print("  - \(f)") }
    exit(1)
}
