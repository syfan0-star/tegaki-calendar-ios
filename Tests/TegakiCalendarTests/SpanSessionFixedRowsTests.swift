@_spi(SpanLedger) import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.4.4 (docs/R1_4_4_CONTRACT.md §3.2 2, §3.3, §3.4, §5.4 row S, §5.7 MS1, MS2, MF3, MF5; 0h-2, 0h-3, 0h-12): the joined path's
// half of `FixedRows`. A window of months or years lays its pages out from `SpanSession.monthInput` / `yearInput`, which hand
// the engines the month's memo depth alone and no depth for a year, so handwriting in the grid moves no row, no separator line
// and no floor of any page of the window — the owner's 「土」 written fast across the line between 10/8 and 10/15 (the
// contract's M1, §3.1 5) keeps its shape — while the canvas's relayout still composes the window again (a new
// `windowVersion`, §3.3). The memo grows past 5,950 lu and lines the window up as before (ア, MF3), events line it up as
// before, and the one-page path (`CalendarRootScreen.makePaper`) gives each page the rows the window gives it (MF4, MF5).
// One relayout's time is logged as `fixed rows weight:` (a reference only: no assertion reads a time; the weight is read from
// SpanWeightLogTests' `span weight:` relayout lines, §3.3).
//
// Over a live `SyncEngine` (`SessionTestBed`); the canvas is `JoinedLedgerStandIn`. The months: Monday weeks around 10/16/2026
// on the 11-inch iPad in portrait (R = 2): 2026-08 … 2026-12; October's 8th is in its 2nd row (10/5–10/11), the 15th right
// under it. The years: 2024 … 2028 around 2026.

@MainActor
final class SpanSessionFixedRowsTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!

    private let aug = "m1-2026-08"
    private let sep = "m1-2026-09"
    private let oct = "m1-2026-10"
    private let nov = "m1-2026-11"
    private let dec = "m1-2026-12"
    private let oct16 = DayKey(year: 2026, month: 10, day: 16)
    private let oct8 = DayKey(year: 2026, month: 10, day: 8)
    private let oct15 = DayKey(year: 2026, month: 10, day: 15)
    private let y2026 = "y-2026"
    private let plainRow: CGFloat = 175
    private let plainGrid: CGFloat = 1_050

    override func setUp() async throws {
        bed = try SessionTestBed("SpanSessionFixedRowsTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
    }

    override func tearDown() async throws {
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        SpanSession.onFault = savedOnFault
        bed?.tearDown()
        bed = nil
    }

    // MARK: Helpers

    /// A window of `kind` around `focus` whose pages are read; `events` are what its pages read (`eventSource`).
    private func open(_ kind: PageKind, focus: DayKey, number: Int = 1, events: [LayoutEvent] = []) async -> SpanSession {
        let calendar = SessionTestBed.tokyo
        let source: ((DayKey, DayKey) -> [LayoutEvent])? = events.isEmpty ? nil : { from, to in
            events.filter { $0.overlaps(from.startOfDay(in: calendar), to.startOfDay(in: calendar)) }
        }
        let session = bed.session(kind, focus: focus, number: number, eventSource: source)
        await session.prefetch()
        return session
    }

    /// `count` all-day events on `day` (one lane each), in the session's calendar.
    private func allDay(_ day: DayKey, _ count: Int) -> [LayoutEvent] {
        (1...count).map { n in
            LayoutEvent(id: "all-day-\(day)-\(n)", title: "all day \(n)", allDay: true, start: day.startOfDay(in: SessionTestBed.tokyo),
                        end: day.adding(days: 1).startOfDay(in: SessionTestBed.tokyo), colorHex: "#33b679", calendarId: "test")
        }
    }

    private func month(_ pageId: String, of session: SpanSession, file: StaticString = #filePath, line: UInt = #line) throws -> MonthPageLayout {
        let slot = try XCTUnwrap(session.layout.slot(ofPage: pageId), pageId, file: file, line: line)
        return try XCTUnwrap(session.layout.pages[slot] as? MonthPageLayout, pageId, file: file, line: line)
    }

    private func year(_ pageId: String, of session: SpanSession, file: StaticString = #filePath, line: UInt = #line) throws -> YearPageLayout {
        let slot = try XCTUnwrap(session.layout.slot(ofPage: pageId), pageId, file: file, line: line)
        return try XCTUnwrap(session.layout.pages[slot] as? YearPageLayout, pageId, file: file, line: line)
    }

    /// The window cell (band lu) of `cell` on `pageId`.
    private func cell(_ cell: CellKey, of pageId: String, _ session: SpanSession, file: StaticString = #filePath,
                      line: UInt = #line) throws -> CGRect {
        try XCTUnwrap(session.layout.cells[SpanName.prefixed(cell, page: pageId)], "\(pageId) \(cell)", file: file, line: line)
    }

    /// Three points of a stroke from `a` to `b` (relative to `origin`'s top left; band lu).
    private func points(_ origin: CGRect, _ a: CGPoint, _ b: CGPoint) -> [CGPoint] {
        [CGPoint(x: origin.minX + a.x, y: origin.minY + a.y),
         CGPoint(x: origin.minX + (a.x + b.x) / 2, y: origin.minY + (a.y + b.y) / 2),
         CGPoint(x: origin.minX + b.x, y: origin.minY + b.y)]
    }

    /// The owner's 「土」 (the contract's M1) written fast on `pageId`'s 8th — every stroke filed with the layout of the moment
    /// (no relayout in between: the pen lifted for less than 0.3 s) — relative to the 8th's cell: the top bar (45…95, 155),
    /// the vertical (70, 140…200, its bottom 201.75: past the 175 lu row by 26.75) and the bottom bar (30…110, 193), whose
    /// centre is below the 8th's bottom, so it is the 15th's (at y 18 of that cell).
    @discardableResult
    private func writeTsuchi(_ ledger: JoinedLedgerStandIn, on pageId: String, upper: DayKey, file: StaticString = #filePath,
                             line: UInt = #line) throws -> [InkStroke] {
        let rect = try cell(.day(upper), of: pageId, ledger.session, file: file, line: line)
        let lines: [(CGPoint, CGPoint)] = [
            (CGPoint(x: 45, y: 155), CGPoint(x: 95, y: 155)),
            (CGPoint(x: 70, y: 140), CGPoint(x: 70, y: 200)),
            (CGPoint(x: 30, y: 193), CGPoint(x: 110, y: 193)),
        ]
        return try lines.map { a, b in
            try XCTUnwrap(ledger.draw(points(rect, a, b)), "a stroke of 「土」", file: file, line: line)
        }
    }

    /// Y2 of the contract (§3.1 5): a word in `pageId`'s 10/07 whose lower part crosses into 10/08, relative to 10/07's cell:
    /// the upper part (11…86, 35…55), the long stroke (46…48, 38…72, its bottom 73.75: past the 60 lu row) and the lower part
    /// (16…81, 61…70), centred below the 7th's bottom, so the 8th's.
    @discardableResult
    private func writeY2(_ ledger: JoinedLedgerStandIn, on pageId: String, file: StaticString = #filePath, line: UInt = #line) throws -> [InkStroke] {
        let rect = try cell(.yearDay(month: 10, day: 7), of: pageId, ledger.session, file: file, line: line)
        let lines: [(CGPoint, CGPoint)] = [
            (CGPoint(x: 11, y: 35), CGPoint(x: 86, y: 55)),
            (CGPoint(x: 46, y: 38), CGPoint(x: 48, y: 72)),
            (CGPoint(x: 16, y: 61), CGPoint(x: 81, y: 70)),
        ]
        return try lines.map { a, b in
            try XCTUnwrap(ledger.draw(points(rect, a, b)), "a stroke of the word", file: file, line: line)
        }
    }

    /// The cell each stroke was filed in, as the real page keeps it (no window name).
    private func savedCells(_ strokes: [InkStroke], on pageId: String, _ session: SpanSession, file: StaticString = #filePath,
                            line: UInt = #line) throws -> [CellKey] {
        let page = try XCTUnwrap(session.page(pageId), pageId, file: file, line: line)
        return try strokes.map { stroke in
            let local = try XCTUnwrap(SpanName.split(stroke.id)?.local, stroke.id, file: file, line: line)
            return try XCTUnwrap(page.strokes[local], local, file: file, line: line).cell
        }
    }

    /// The one-page path's paper of each page of the window (`makePaper` with the page's own handwriting) has the rows, the
    /// cells and the size the window gives that page (the window lined up from plain pages: its floors are each page's own).
    private func assertOnePageIsTheWindow(_ session: SpanSession, _ what: String, file: StaticString = #filePath, line: UInt = #line) throws {
        for id in session.pageIds {
            let index = try XCTUnwrap(session.plan.index(of: id), id, file: file, line: line)
            let page = try XCTUnwrap(session.page(id), id, file: file, line: line)
            let paper = CalendarRootScreen.makePaper(kind: session.kind, focus: session.plan.firstDay(at: index), events: [],
                                                     inkBottoms: page.inkBottoms(), now: bed.now, holidays: .japan, weekStart: .monday)
            switch paper {
            case .month(let content):
                let joined = try month(id, of: session, file: file, line: line)
                XCTAssertEqual(content.layout.rows.map(\.frame), joined.rows.map(\.frame), "\(what): \(id)'s rows", file: file, line: line)
                XCTAssertEqual(content.layout.memo, joined.memo, "\(what): \(id)'s memo", file: file, line: line)
                XCTAssertEqual(content.layout.cells, joined.cells, "\(what): \(id)'s cells", file: file, line: line)
                XCTAssertEqual(content.layout.size, joined.size, "\(what): \(id)", file: file, line: line)
            case .year(let content):
                let joined = try year(id, of: session, file: file, line: line)
                XCTAssertEqual(content.layout.rows.map(\.frame), joined.rows.map(\.frame), "\(what): \(id)'s rows", file: file, line: line)
                XCTAssertEqual(content.layout.cells, joined.cells, "\(what): \(id)'s cells", file: file, line: line)
                XCTAssertEqual(content.layout.size, joined.size, "\(what): \(id)", file: file, line: line)
            case .week, .day:
                XCTFail("\(what): a month or a year", file: file, line: line)
            }
        }
    }

    private static func ms(_ duration: Duration) -> Double {
        let parts = duration.components
        return Double(parts.seconds) * 1_000 + Double(parts.attoseconds) / 1_000_000_000_000_000
    }

    /// The window's live strokes, all pages together.
    private func strokeCount(_ session: SpanSession) -> Int {
        session.pageIds.reduce(0) { $0 + (session.page($1)?.liveStrokeIds.count ?? 0) }
    }

    // MARK: The months (MS1, MF4)

    /// §3.2 2, §3.4, A1 and A5 of the contract: 「土」 written fast across the line between October's 8th and 15th — the top bar
    /// and the vertical filed in the 8th, the bottom bar in the 15th — and the canvas's relayout: the window is composed
    /// again (a new `windowVersion`) with every cell where it was (no row of any month grows, no separator line moves, the
    /// floors stay), so each stroke is drawn where it was written and 「土」 keeps its shape. In 1.4.3 the vertical made the
    /// 8th's row 213.75 lu (and, ア, every other month's 6th row), the bottom bar 38.75 lu lower. The one-page path gives
    /// each month the window's rows.
    func testTsuchiAcrossTwoCellsMovesNothingOnAWindowOfMonths() async throws {
        let session = await open(.month, focus: oct16)
        XCTAssertEqual(session.pageIds, [aug, sep, oct, nov, dec])
        let cells = session.layout.cells
        let floors = session.floors
        let version = session.windowVersion
        XCTAssertEqual(try month(oct, of: session).memo.minY, plainGrid)
        XCTAssertTrue(try month(oct, of: session).rows[1].days.contains(oct8), "October's 2nd row holds the 8th")

        let ledger = JoinedLedgerStandIn(session)
        let tsuchi = try writeTsuchi(ledger, on: oct, upper: oct8)
        XCTAssertEqual(tsuchi.map(\.cell), [.day(oct8), .day(oct8), .day(oct15)].map { SpanName.prefixed($0, page: oct) },
                       "the top bar and the vertical are the 8th's, the bottom bar the 15th's")
        XCTAssertEqual(tsuchi[1].bottom, 201.75, accuracy: 0.001)
        XCTAssertEqual(MonthLayoutEngine.rowHeight(laneCount: 0, maxChips: 0, inkBottom: tsuchi[1].bottom), 213.75, accuracy: 0.001,
                       "the vertical would have made the 8th's row 213.75 lu (an older version's look)")
        let written = try cell(.day(oct15), of: oct, session).minY + 18
        ledger.put()
        let clock = ContinuousClock()
        let took = clock.measure { session.relayoutPages() }
        print("fixed rows weight: kind=month pages=\(session.pageIds.count) strokes=\(strokeCount(session)) relayout=\(String(format: "%.1f", Self.ms(took)))")

        XCTAssertEqual(session.windowVersion, version + 1, "the window composed again")
        XCTAssertEqual(session.layout.cells, cells, "no cell of any month moved")
        XCTAssertEqual(session.floors, floors, "the floors stay")
        XCTAssertEqual(try savedCells(tsuchi, on: oct, session), [.day(oct8), .day(oct8), .day(oct15)])
        for id in session.pageIds {
            XCTAssertEqual(try month(id, of: session).rows.map(\.frame.height), Array(repeating: plainRow, count: 6), id)
            XCTAssertEqual(try month(id, of: session).memo.minY, plainGrid, id)
        }
        let bar = try XCTUnwrap(session.page(oct)?.strokes[try XCTUnwrap(SpanName.split(tsuchi[2].id)?.local)])
        XCTAssertEqual(try cell(.day(oct15), of: oct, session).minY + (bar.points.map(\.y).min() ?? -1), written, accuracy: 0.001,
                       "the bottom bar is drawn where it was written")
        try assertOnePageIsTheWindow(session, "after 「土」")
    }

    /// §3.2 (0h-6, MF3), §3.3: a line in October's memo past 5,950 lu makes its memo 7,000.05 lu (its bottom 6,950.05 + 50,
    /// `PaperGrowth.tailHeight`) and, ア and イ, every month's memo with it (ウ: October's alone); the grid's rows stay. Erased,
    /// the memo comes back to 6,000 (`.inkShrank`).
    func testTheMemoStillGrowsAndLinesTheWindowUp() async throws {
        let session = await open(.month, focus: oct16)
        let ledger = JoinedLedgerStandIn(session)
        let memo = try cell(.memo, of: oct, session)
        let deep = try XCTUnwrap(ledger.draw([CGPoint(x: memo.minX + 300, y: memo.minY + 5_000),
                                              CGPoint(x: memo.minX + 310, y: memo.minY + 5_974.125),
                                              CGPoint(x: memo.minX + 320, y: memo.minY + 6_948.25)]))
        XCTAssertEqual(deep.cell, SpanName.prefixed(.memo, page: oct))
        ledger.put()
        session.relayoutPages()
        let height = MonthLayoutEngine.memoHeight(inkBottom: try XCTUnwrap(session.page(oct)?.inkBottoms()[.memo]))
        XCTAssertEqual(height, 7_000.05, accuracy: 0.001)
        for id in session.pageIds {
            let page = try month(id, of: session)
            let expected: CGFloat = SpanSession.monthForm == .none && id != oct ? 6_000 : height
            XCTAssertEqual(page.memo.height, expected, accuracy: 0.001, "\(id)'s memo")
            XCTAssertEqual(page.memo.minY, plainGrid, accuracy: 0.001, "\(id)'s separator line stays")
        }
        if SpanSession.monthForm != .none {
            XCTAssertEqual(session.floors.monthMemo, height, accuracy: 0.001)
        }
        XCTAssertEqual(ledger.erase([deep.id]), [deep.id])
        ledger.put()
        session.relayoutPages()
        for id in session.pageIds {
            XCTAssertEqual(try month(id, of: session).memo.height, 6_000, accuracy: 0.001, "\(id): erased (.inkShrank)")
        }
    }

    /// §3.2 (question 2's default): events still line the window up — five all-day events on October's 21st (its 4th row,
    /// 10/19–10/25) make that row 193 lu; ア: every other month's 6th row reaches the separator line at 1,068; イ: their 4th
    /// row; ウ: October alone. Then 「土」 on the 8th and the relayout move nothing: the events' alignment stays as it was.
    func testEventsStillLineTheMonthsUpAndTsuchiMovesNothing() async throws {
        let oct21 = DayKey(year: 2026, month: 10, day: 21)
        let session = await open(.month, focus: oct16, events: allDay(oct21, 5))
        let row = MonthLayoutEngine.rowHeight(laneCount: 5, maxChips: 0, inkBottom: 0)
        XCTAssertEqual(row, 193)
        let october = try month(oct, of: session)
        XCTAssertEqual(october.rows[3].frame.height, row, accuracy: 0.001, "October's 4th row")
        XCTAssertEqual(october.rows[3].laneCount, 5)
        let grid = 5 * plainRow + row
        for id in session.pageIds where id != oct {
            let heights = try month(id, of: session).rows.map(\.frame.height)
            switch SpanSession.monthForm {
            case .memo:
                XCTAssertEqual(Array(heights.prefix(5)), Array(repeating: plainRow, count: 5), "\(id): rows 1–5 stay")
                XCTAssertEqual(heights[5], row, accuracy: 0.001, "\(id): the 6th row reaches the separator line")
                XCTAssertEqual(try month(id, of: session).memo.minY, grid, accuracy: 0.001, id)
            case .rows:
                XCTAssertEqual(heights[3], row, accuracy: 0.001, "\(id): the 4th row lines up")
            case .none:
                XCTAssertEqual(heights, Array(repeating: plainRow, count: 6), "\(id): ウ")
            }
        }
        let cells = session.layout.cells
        let floors = session.floors
        let version = session.windowVersion
        let ledger = JoinedLedgerStandIn(session)
        let tsuchi = try writeTsuchi(ledger, on: oct, upper: oct8)
        ledger.put()
        session.relayoutPages()
        XCTAssertEqual(session.windowVersion, version + 1)
        XCTAssertEqual(session.layout.cells, cells, "「土」 moves nothing; the events' rows stay")
        XCTAssertEqual(session.floors, floors)
        XCTAssertEqual(try savedCells(tsuchi, on: oct, session), [.day(oct8), .day(oct8), .day(oct15)])
        XCTAssertEqual(try month(oct, of: session).rows[3].frame.height, row, accuracy: 0.001)
    }

    // MARK: The years (MS2, MF5)

    /// §3.2 2, §3.4, A3 and the contract's Y2: a word in 2026's 10/07 whose lower part crosses into 10/08 — the upper part and
    /// the long stroke filed in the 7th, the lower part in the 8th — and the relayout: the window of years is composed again
    /// with every cell where it was (no row of any year grows, the 31 floors stay 60). In 1.4.3 the long stroke made the 7th's
    /// row 85.75 lu on every year of the window. The one-page path gives each year the window's rows.
    func testAWordAcrossTwoRowsMovesNothingOnAWindowOfYears() async throws {
        let session = await open(.year, focus: DayKey(year: 2026, month: 6, day: 1))
        XCTAssertEqual(session.pageIds, ["y-2024", "y-2025", y2026, "y-2027", "y-2028"])
        let cells = session.layout.cells
        let floors = session.floors
        let version = session.windowVersion
        XCTAssertEqual(floors.yearRows, Array(repeating: 60, count: 31))

        let ledger = JoinedLedgerStandIn(session)
        let word = try writeY2(ledger, on: y2026)
        let seventh = CellKey.yearDay(month: 10, day: 7)
        let eighth = CellKey.yearDay(month: 10, day: 8)
        XCTAssertEqual(word.map(\.cell), [seventh, seventh, eighth].map { SpanName.prefixed($0, page: y2026) })
        XCTAssertEqual(word[1].bottom, 73.75, accuracy: 0.001)
        XCTAssertEqual(YearLayoutEngine.rowHeight(laneCount: 0, inkBottom: word[1].bottom), 85.75, accuracy: 0.001,
                       "the long stroke would have made the 7th's row 85.75 lu (an older version's look)")
        ledger.put()
        let clock = ContinuousClock()
        let took = clock.measure { session.relayoutPages() }
        print("fixed rows weight: kind=year pages=\(session.pageIds.count) strokes=\(strokeCount(session)) relayout=\(String(format: "%.1f", Self.ms(took)))")

        XCTAssertEqual(session.windowVersion, version + 1, "the window composed again")
        XCTAssertEqual(session.layout.cells, cells, "no cell of any year moved")
        XCTAssertEqual(session.floors, floors, "the 31 floors stay")
        XCTAssertEqual(try savedCells(word, on: y2026, session), [seventh, seventh, eighth])
        for id in session.pageIds {
            XCTAssertEqual(try year(id, of: session).rows.map(\.frame.height), Array(repeating: 60, count: 31), id)
        }
        try assertOnePageIsTheWindow(session, "after the word")
    }

    /// §3.2 (question 2's default): a year's all-day events still line the window up — three on 2026's 3/16 make the 16th's
    /// row 16 + 3 × 18 + 8 = 78 lu on every year — and the word across 10/07 and 10/08 then moves nothing.
    func testEventsStillLineTheYearsUpAndAWordMovesNothing() async throws {
        let session = await open(.year, focus: DayKey(year: 2026, month: 6, day: 1), events: allDay(DayKey(year: 2026, month: 3, day: 16), 3))
        let row = YearLayoutEngine.rowHeight(laneCount: 3, inkBottom: 0)
        XCTAssertEqual(row, 78)
        for id in session.pageIds {
            let heights = try year(id, of: session).rows.map(\.frame.height)
            XCTAssertEqual(heights, (0..<31).map { $0 == 15 ? row : 60 }, "\(id): the 16th's row on every year")
        }
        let cells = session.layout.cells
        let floors = session.floors
        let ledger = JoinedLedgerStandIn(session)
        try writeY2(ledger, on: y2026)
        ledger.put()
        session.relayoutPages()
        XCTAssertEqual(session.layout.cells, cells, "the word moves nothing; the events' row stays")
        XCTAssertEqual(session.floors, floors)
        XCTAssertEqual(session.floors.yearRows[15], row, accuracy: 0.001)
    }
}
