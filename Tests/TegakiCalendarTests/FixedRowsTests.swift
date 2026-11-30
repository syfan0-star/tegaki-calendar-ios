import Layout
import XCTest
@testable import TegakiCalendar

// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §3.2, §5.4 row S, §5.7 MF1–MF5; 0h-2, 0h-3, 0h-6): handwriting alone no longer makes a
// row of a month or a year taller. `FixedRows.inkBottoms` is the one place that decides the handwriting depths a page hands its
// layout engine — the month its memo's alone, the year none, the week and the day every depth — and the one-page path's
// `CalendarRootScreen.makePaper` reads it for the month (MF4) and the year (MF5). The engines keep 1.4.3's rule (`inkBottom +
// 12`, an older version's look, asserted here too so that the deep lines below are deep enough to have grown a row): only the
// app's depths change. The memo still grows past 5,950 lu (question 4's default) and a row still grows for its events
// (question 2's): five all-day events on one day make a month's row 28 + 5 × 25 + 40 = 193 lu and a year's date row
// 16 + 5 × 18 + 8 = 114 lu (§9 row 10's numbers), three on one date a year's row 16 + 3 × 18 + 8 = 78 lu (the contract's
// §5.4 number; three would leave a month's row at 143 < 175). The week and the day keep their answers (the frozen
// WeekMemoSpanTests'). Both week starts; a month's row is read from its grid (the 11th is the 3rd row on a Monday week, the
// 2nd on a Sunday week).

@MainActor
final class FixedRowsTests: XCTestCase {
    private let november = YearMonth(year: 2026, month: 11)
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    /// November's 11th: the 3rd row on a Monday week (11/9–11/15; the 1st row is 10/26–11/1), the 2nd on a Sunday week
    /// (11/8–11/14; the 1st row is 11/1–11/7). A test reads its row from the grid (`row(of:in:)`), never by a fixed index.
    private let nov11 = DayKey(year: 2026, month: 11, day: 11)
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    // MARK: Helpers

    private func paper(_ kind: PageKind, focus: DayKey, events: [LayoutEvent] = [], inkBottoms: [CellKey: CGFloat],
                       weekStart: WeekStart = .monday) -> PaperContent {
        CalendarRootScreen.makePaper(kind: kind, focus: focus, events: events, inkBottoms: inkBottoms, now: now, holidays: .japan,
                                     weekStart: weekStart)
    }

    private func month(_ paper: PaperContent, file: StaticString = #filePath, line: UInt = #line) throws -> MonthPageLayout {
        guard case .month(let content) = paper else { return try XCTUnwrap(nil, "a month's paper", file: file, line: line) }
        return content.layout
    }

    private func year(_ paper: PaperContent, file: StaticString = #filePath, line: UInt = #line) throws -> YearPageLayout {
        guard case .year(let content) = paper else { return try XCTUnwrap(nil, "a year's paper", file: file, line: line) }
        return content.layout
    }

    /// `count` all-day events on `day` (one lane each), in the device's calendar (the one `makePaper`'s inputs use).
    private func allDay(_ day: DayKey, _ count: Int) -> [LayoutEvent] {
        let calendar = DayKey.deviceCalendar
        return (1...count).map { n in
            LayoutEvent(id: "all-day-\(day)-\(n)", title: "all day \(n)", allDay: true, start: day.startOfDay(in: calendar),
                        end: day.adding(days: 1).startOfDay(in: calendar), colorHex: "#33b679", calendarId: "test")
        }
    }

    /// The index of the row of `layout` that holds `day` (the grid's rows depend on the week start).
    private func row(of day: DayKey, in layout: MonthPageLayout, file: StaticString = #filePath, line: UInt = #line) throws -> Int {
        try XCTUnwrap(layout.rows.firstIndex { $0.days.contains(day) }, "a row holds \(day)", file: file, line: line)
    }

    /// A depth of `bottom` lu in every day cell of November's grid on `weekStart`.
    private func everyDay(_ bottom: CGFloat, weekStart: WeekStart) -> [CellKey: CGFloat] {
        var out: [CellKey: CGFloat] = [:]
        for day in MonthLayout.grid(for: november, weekStart: weekStart).days {
            out[.day(day)] = bottom
        }
        return out
    }

    /// A depth of `bottom` lu in every cell of a year (12 × 31, the dates that do not exist included).
    private func everyDate(_ bottom: CGFloat) -> [CellKey: CGFloat] {
        var out: [CellKey: CGFloat] = [:]
        for m in 1...12 {
            for d in 1...31 {
                out[.yearDay(month: m, day: d)] = bottom
            }
        }
        return out
    }

    // MARK: The one place (MF1, MF2, MF3)

    /// §2.1: the month keeps its memo's depth alone (the key and the value), the year none, the week and the day every depth
    /// as given (their free memo below 24:00 grows as before).
    func testTheDepthsEachKindHandsItsEngine() {
        let bottoms: [CellKey: CGFloat] = [
            .day(nov11): 400, .day(DayKey(year: 2026, month: 11, day: 30)): 250, .memo: 6_950, .grid: 1_000, .extra: 300,
            .yearDay(month: 3, day: 16): 300, .allDay(nov11): 20,
        ]
        XCTAssertEqual(FixedRows.inkBottoms(.month, bottoms), [.memo: 6_950], "the month: the memo's alone")
        XCTAssertEqual(FixedRows.inkBottoms(.month, [.day(nov11): 400, .day(nov16): 1_300]), [:], "no memo, nothing")
        XCTAssertEqual(FixedRows.inkBottoms(.month, [.memo: 0]), [.memo: 0])
        XCTAssertEqual(FixedRows.inkBottoms(.year, bottoms), [:], "the year: none")
        XCTAssertEqual(FixedRows.inkBottoms(.year, [.yearDay(month: 12, day: 31): 388]), [:])
        XCTAssertEqual(FixedRows.inkBottoms(.week, bottoms), bottoms, "the week: as given")
        XCTAssertEqual(FixedRows.inkBottoms(.day, bottoms), bottoms, "the day: as given")
        for kind in PageKind.allCases {
            XCTAssertEqual(FixedRows.inkBottoms(kind, [:]), [:], "\(kind)")
        }
    }

    // MARK: The one-page path (MF4, MF5)

    /// §3.2 1, 0h-3: on the one-page path a month whose every day holds handwriting 400 lu deep is the paper of a month with
    /// none (`==`: its rows, cells, separator line `memo.minY` and size), on both week starts — six rows of 175, the memo at
    /// 1,050, 6,000 high. The engine with every depth (an older version's look) makes each row 412 lu.
    func testTheMonthsRowsDoNotGrowWithHandwriting() throws {
        for weekStart in WeekStart.allCases {
            let deep = everyDay(400, weekStart: weekStart)
            let plain = paper(.month, focus: nov16, inkBottoms: [:], weekStart: weekStart)
            let written = paper(.month, focus: nov16, inkBottoms: deep, weekStart: weekStart)
            XCTAssertEqual(written, plain, "\(weekStart): handwriting changes nothing on the month's paper")
            let layout = try month(written)
            XCTAssertEqual(layout.rows.map(\.frame.height), Array(repeating: 175, count: 6), "\(weekStart)")
            XCTAssertEqual(layout.memo.minY, 1_050, "\(weekStart): the separator line")
            XCTAssertEqual(layout.memo.height, 6_000, "\(weekStart)")
            XCTAssertEqual(layout.size, CGSize(width: 1_400, height: 7_050), "\(weekStart)")
            XCTAssertEqual(layout.cells[.day(nov11)]?.height, 175, "\(weekStart)")
            XCTAssertEqual(layout.cells, try month(plain).cells, "\(weekStart)")

            let older = MonthLayoutEngine.layout(MonthLayoutInput(month: november, events: [], inkBottoms: deep, now: now, weekStart: weekStart))
            XCTAssertEqual(older.rows.map(\.frame.height), Array(repeating: 412, count: 6), "\(weekStart): an older version's look")
            XCTAssertEqual(older.memo.minY, 6 * 412, "\(weekStart)")
        }
    }

    /// §3.2 1, 0h-3: likewise a year whose every cell holds handwriting 300 lu deep is the paper of a year with none — 31 rows
    /// of 60, 1,860 lu, the paper's end the 31st's row's bottom (§3.5). The engine with every depth makes each row 312 lu.
    func testTheYearsRowsDoNotGrowWithHandwriting() throws {
        let deep = everyDate(300)
        let plain = paper(.year, focus: nov16, inkBottoms: [:])
        let written = paper(.year, focus: nov16, inkBottoms: deep)
        XCTAssertEqual(written, plain, "handwriting changes nothing on the year's paper")
        let layout = try year(written)
        XCTAssertEqual(layout.rows.map(\.frame.height), Array(repeating: 60, count: 31))
        XCTAssertEqual(layout.size, CGSize(width: 1_400, height: 1_860))
        XCTAssertEqual(layout.cells[.yearDay(month: 3, day: 16)], CGRect(x: 56 + 2 * 112, y: 15 * 60, width: 112, height: 60))
        XCTAssertEqual(layout.cells, try year(plain).cells)
        // A year page on either week start (a year has no week start).
        XCTAssertEqual(paper(.year, focus: nov16, inkBottoms: deep, weekStart: .sunday), plain)

        let older = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: deep, now: now))
        XCTAssertEqual(older.rows.map(\.frame.height), Array(repeating: 312, count: 31), "an older version's look")
    }

    /// §3.2, 0h-6 (question 4's default): the month's memo grows as before — a memo line ending at 6,950 lu (a line at
    /// 6,948.25 with the 中 nib's half) makes it 7,000 lu (`PaperGrowth.tailHeight`), with or without deep handwriting in
    /// the grid; the grid's rows stay.
    func testTheMonthsMemoStillGrows() throws {
        for weekStart in WeekStart.allCases {
            let memoOnly = try month(paper(.month, focus: nov16, inkBottoms: [.memo: 6_950], weekStart: weekStart))
            XCTAssertEqual(memoOnly.memo.height, 7_000, "\(weekStart): the memo grows past 5,950 lu")
            XCTAssertEqual(memoOnly.memo.minY, 1_050, "\(weekStart)")
            XCTAssertEqual(memoOnly.size.height, 1_050 + 7_000, "\(weekStart)")
            var both = everyDay(400, weekStart: weekStart)
            both[.memo] = 6_950
            let withGrid = try month(paper(.month, focus: nov16, inkBottoms: both, weekStart: weekStart))
            XCTAssertEqual(withGrid, memoOnly, "\(weekStart): the grid's handwriting adds nothing")
            XCTAssertEqual(try month(paper(.month, focus: nov16, inkBottoms: [.memo: 900], weekStart: weekStart)).memo.height, 6_000,
                           "\(weekStart): under 5,950 lu the memo stays open to 6,000")
        }
    }

    /// §3.2, 0h-4 (question 2's default), §9 row 10: rows still grow for their events. Five all-day events on 11/11 make its
    /// row 193 lu (the rows below move down by 18) — the 3rd row on a Monday week, the 2nd on a Sunday week, read from the
    /// grid — and handwriting 400 lu deep in the same cell leaves it at 193; three all-day events on a year's 3/16 make the
    /// 16th's row 78 lu on every month (the contract's §5.4 number), handwriting 300 lu deep there leaves it at 78; and §9
    /// row 10's five on the year page make the date's row 16 + 5 × 18 + 8 = 114 lu.
    func testRowsStillGrowForTheirEvents() throws {
        let monthRow = MonthLayoutEngine.rowHeight(laneCount: 5, maxChips: 0, inkBottom: 0)
        XCTAssertEqual(monthRow, 28 + 5 * 25 + 40)
        XCTAssertEqual(monthRow, 193)
        XCTAssertEqual(MonthLayoutEngine.rowHeight(laneCount: 3, maxChips: 0, inkBottom: 0), 175, "three would not grow a month's row")
        for weekStart in WeekStart.allCases {
            let events = allDay(nov11, 5)
            let busy = try month(paper(.month, focus: nov16, events: events, inkBottoms: [:], weekStart: weekStart))
            let r = try row(of: nov11, in: busy)
            XCTAssertEqual(r, weekStart == .monday ? 2 : 1,
                           "\(weekStart): the 11th's row (11/9–11/15 on a Monday week, 11/8–11/14 on a Sunday week)")
            XCTAssertEqual(busy.rows[r].frame.height, monthRow, "\(weekStart): the 11th's row")
            XCTAssertEqual(busy.rows[r].laneCount, 5, "\(weekStart)")
            XCTAssertEqual(busy.rows.indices.filter { $0 != r }.map { busy.rows[$0].frame.height }, Array(repeating: 175, count: 5),
                           "\(weekStart): the other rows")
            XCTAssertEqual(busy.memo.minY, 1_050 + 18, "\(weekStart): the separator line moves with the row")
            let written = try month(paper(.month, focus: nov16, events: events, inkBottoms: [.day(nov11): 400], weekStart: weekStart))
            XCTAssertEqual(written, busy, "\(weekStart): the handwriting in the busy cell adds nothing")
        }

        let march16 = DayKey(year: 2026, month: 3, day: 16)
        let yearRow = YearLayoutEngine.rowHeight(laneCount: 3, inkBottom: 0)
        XCTAssertEqual(yearRow, 16 + 3 * 18 + 8)
        XCTAssertEqual(yearRow, 78)
        let events = allDay(march16, 3)
        let busy = try year(paper(.year, focus: nov16, events: events, inkBottoms: [:]))
        XCTAssertEqual(busy.rows[15].frame.height, yearRow, "the 16th's row")
        XCTAssertEqual(busy.cells[.yearDay(month: 9, day: 16)]?.height, yearRow, "every month of the row")
        XCTAssertEqual(busy.size.height, 30 * 60 + yearRow)
        let written = try year(paper(.year, focus: nov16, events: events, inkBottoms: [.yearDay(month: 3, day: 16): 300]))
        XCTAssertEqual(written, busy, "the handwriting in the busy cell adds nothing")

        // §9 row 10 on the year page: the same five all-day events as the month's make the date's row 114 lu.
        let rowTen = YearLayoutEngine.rowHeight(laneCount: 5, inkBottom: 0)
        XCTAssertEqual(rowTen, 16 + 5 * 18 + 8)
        XCTAssertEqual(rowTen, 114)
        let fiveEvents = allDay(march16, 5)
        let busier = try year(paper(.year, focus: nov16, events: fiveEvents, inkBottoms: [:]))
        XCTAssertEqual(busier.rows[15].frame.height, rowTen, "§9 row 10: the 16th's row with five all-day events")
        XCTAssertEqual(busier.size.height, 30 * 60 + rowTen)
        let writtenBusier = try year(paper(.year, focus: nov16, events: fiveEvents, inkBottoms: [.yearDay(month: 3, day: 16): 300]))
        XCTAssertEqual(writtenBusier, busier, "five: the handwriting in the busy cell adds nothing")
    }

    /// §2.1, §5.1: the week and the day keep their answers (the frozen WeekMemoSpanTests'): their memo below 24:00 is 6,000 lu
    /// and grows past 5,950 lu with handwriting, on both week starts.
    func testTheWeekAndTheDayKeepTheirAnswers() throws {
        for weekStart in WeekStart.allCases {
            guard case .week(let plain) = paper(.week, focus: nov16, inkBottoms: [:], weekStart: weekStart),
                  case .week(let grown) = paper(.week, focus: nov16, inkBottoms: [.extra: 6_950], weekStart: weekStart) else {
                return XCTFail("\(weekStart): a week's paper")
            }
            XCTAssertEqual(plain.layout.cells[.extra]?.height, 6_000, "\(weekStart)")
            XCTAssertEqual(grown.layout.cells[.extra]?.height, 7_000, "\(weekStart): the week memo grows with handwriting")
            XCTAssertEqual(grown.layout.size.height, plain.layout.size.height + 1_000, "\(weekStart)")
        }
        guard case .day(let plain) = paper(.day, focus: nov16, inkBottoms: [:]),
              case .day(let grown) = paper(.day, focus: nov16, inkBottoms: [.extra: 6_950]) else {
            return XCTFail("a day's paper")
        }
        XCTAssertEqual(plain.layout.cells[.extra]?.height, 6_000)
        XCTAssertEqual(grown.layout.cells[.extra]?.height, 7_000, "the day's free memo grows with handwriting")
    }
}
