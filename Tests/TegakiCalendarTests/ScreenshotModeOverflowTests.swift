import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §5.4 row S, §6.5, 0h-17): screenshot mode's `--screenshot-overflow`, off unless given —
// the focus month's demo page adds the owner's 「土」 written across the line between the 8th and the 15th (the contract's M1)
// and a line from the last week's row into the memo, the focus year's a word in the 7th whose lower part crosses into the 8th
// (the contract's Y2), for the photos of 1.4.4's look (`FixedRowsShotsUITests`) and of 1.4.3's (`r144-alt`). Without it every
// Config, demo page and window page is 1.4.3's (the frozen ScreenshotModeTests' and ScreenshotModeMonthYearTests' answers), so
// no photo of J-4, blank-paper, span-shots-my, l10n-shots or the store moves. With it, on 1.4.4's paper (`makePaper`, through
// `FixedRows`) no row grows and every stroke is filed where its centre is; the engines given every depth (an older version's
// look) grow the 8th's row to 213.75 lu, the last row to 223.75, the year's 7th to 85.75.

@MainActor
final class ScreenshotModeOverflowTests: XCTestCase {
    private let october = YearMonth(year: 2026, month: 10)
    /// Screenshot mode's day with `--screenshot-month 2026-10` (a Wednesday).
    private let focus = DayKey(year: 2026, month: 10, day: 7)
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10"]
    private let overflowPrefix = "demo-stroke-overflow"

    /// The demo page of `kind` on the photos' day with every other sample off and `overflow` as given.
    private func demo(_ kind: PageKind, weekStart: WeekStart = .monday, overflow: Bool, empty: Bool = false, tallYear: Bool = false,
                      storeInk: Bool = false) -> InkPage {
        ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: empty, tallYear: tallYear, weekStart: weekStart,
                                storeInk: storeInk, weekMemo: false, overflow: overflow)
    }

    /// The demo page with the strokes of the overflow sample taken out.
    private func withoutTheSample(_ page: InkPage) -> InkPage {
        var out = InkPage.empty(pageId: page.pageId)
        for stroke in page.liveStrokes.sorted(by: { $0.t < $1.t }) where !stroke.id.hasPrefix(overflowPrefix) {
            out.add(stroke)
        }
        return out
    }

    /// The demo month's events as the photos have them (Japanese titles, no other sample).
    private var events: [LayoutEvent] {
        ScreenshotMode.demoEvents(for: october, empty: false, language: .ja, storeInk: false, monthTall: false)
    }

    private var now: Date { ScreenshotMode.todayInstant(for: october) }

    /// 1.4.4's paper of `page` (the one-page path, `FixedRows`).
    private func paper(_ kind: PageKind, _ page: InkPage, weekStart: WeekStart = .monday) -> PaperContent {
        CalendarRootScreen.makePaper(kind: kind, focus: focus, events: kind == .year ? events.filter(\.allDay) : events,
                                     inkBottoms: page.inkBottoms(), now: now, holidays: .japan, weekStart: weekStart)
    }

    private func monthLayout(_ paper: PaperContent, file: StaticString = #filePath, line: UInt = #line) throws -> MonthPageLayout {
        guard case .month(let content) = paper else { return try XCTUnwrap(nil, "a month's paper", file: file, line: line) }
        return content.layout
    }

    private func yearLayout(_ paper: PaperContent, file: StaticString = #filePath, line: UInt = #line) throws -> YearPageLayout {
        guard case .year(let content) = paper else { return try XCTUnwrap(nil, "a year's paper", file: file, line: line) }
        return content.layout
    }

    /// The centre of `stroke`'s bounds on `layout`'s paper (the point the ledger files a stroke by).
    private func centre(_ stroke: InkStroke, in layout: any PageLayout, file: StaticString = #filePath, line: UInt = #line) throws -> CGPoint {
        let origin = try XCTUnwrap(layout.cells[stroke.cell], "\(stroke.id)'s cell", file: file, line: line).origin
        let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: origin), stroke.id, file: file, line: line)
        return CGPoint(x: bounds.midX, y: bounds.midY)
    }

    // MARK: The argument

    /// §2.1: `--screenshot-overflow` is a flag that turns `overflow` on and changes nothing else; it is not read without
    /// `--screenshot-mode`.
    func testTheArgumentIsRead() throws {
        let plain = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-page", "month"]))
        XCTAssertFalse(plain.overflow)
        var given = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-page", "month", "--screenshot-overflow"]))
        XCTAssertTrue(given.overflow)
        given.overflow = false
        XCTAssertEqual(given, plain, "nothing else changes")
        XCTAssertTrue(try XCTUnwrap(ScreenshotMode.parse(["--screenshot-overflow"] + base)).overflow, "anywhere in the arguments")
        XCTAssertTrue(try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-overflow", "--screenshot-span", "on"])).overflow)
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-overflow"]), "never without --screenshot-mode")
    }

    /// §2.1: the Config of every argument list of 1.4.3 has `overflow` off and is the same with it given and taken out again,
    /// so a photo taken with the old arguments does not move; 1.2.3's `Config(page:month:today:focus:sheet:)` has it off.
    func testTheOldArgumentsGiveTheSameConfig() throws {
        let old: [[String]] = [
            [],
            ["--screenshot-page", "month"],
            ["--screenshot-page", "month", "--screenshot-span", "on"],
            ["--screenshot-page", "month", "--screenshot-span", "on", "--screenshot-span-crossing", "all", "--screenshot-month-tall"],
            ["--screenshot-page", "month", "--screenshot-span", "on", "--screenshot-single-page"],
            ["--screenshot-page", "month", "--screenshot-zoom", "fit", "--screenshot-probe"],
            ["--screenshot-page", "month", "--screenshot-grown", "--screenshot-memo-paper", "dots"],
            ["--screenshot-page", "week", "--screenshot-span", "on", "--screenshot-span-guide", "two", "--screenshot-week-memo"],
            ["--screenshot-page", "day", "--screenshot-span", "on", "--screenshot-span-shift", "1"],
            ["--screenshot-page", "year", "--screenshot-tall-year", "--screenshot-empty"],
            ["--screenshot-page", "year", "--screenshot-span", "on", "--screenshot-span-crossing", "all", "--screenshot-landscape"],
            ["--screenshot-sheet", "settings", "--screenshot-settings-section", "page"],
            ["--screenshot-week-start", "sunday", "--screenshot-holidays", "US-CA", "--screenshot-store-ink"],
            ["--screenshot-hand", "left", "--screenshot-palette", "left", "--screenshot-color-panel", "1"],
        ]
        for extra in old {
            let name = extra.joined(separator: " ")
            let config = try XCTUnwrap(ScreenshotMode.parse(base + extra), name)
            XCTAssertFalse(config.overflow, name)
            var given = try XCTUnwrap(ScreenshotMode.parse(base + extra + ["--screenshot-overflow"]), name)
            XCTAssertTrue(given.overflow, name)
            given.overflow = false
            XCTAssertEqual(given, config, "\(name): the same Config")
        }
        XCTAssertFalse(ScreenshotMode.Config(page: .month, month: october, today: Date(), focus: focus, sheet: nil).overflow)
    }

    // MARK: Without it

    /// §2.1, §6.4: without the argument (the defaults: no screenshot mode in the tests) every kind's demo page and every page
    /// of a window is 1.4.3's — the same value as with `overflow: false`, no "demo-stroke-overflow" id — on both week starts.
    func testWithoutItTheDemoPagesAreTheFrozenOnes() {
        XCTAssertNil(ScreenshotMode.current, "the unit tests run outside screenshot mode")
        for weekStart in WeekStart.allCases {
            for kind in PageKind.allCases {
                let page = ScreenshotMode.demoPage(kind: kind, focus: focus, weekStart: weekStart)
                XCTAssertEqual(page, demo(kind, weekStart: weekStart, overflow: false), "\(kind) \(weekStart): the default is off")
                XCTAssertFalse(page.liveStrokeIds.contains { $0.hasPrefix(overflowPrefix) }, "\(kind) \(weekStart)")
                let plan = SpanPlan(kind: kind, weekStart: weekStart, deviceClass: .iPad11, orientation: .portrait)
                let centre = plan.index(containing: focus)
                for offset in -2...2 {
                    let id = plan.pageId(at: centre + offset)
                    let window = ScreenshotMode.spanDemoPage(pageId: id, kind: kind, focus: focus, weekStart: weekStart, crossing: true)
                    XCTAssertEqual(window, ScreenshotMode.spanDemoPage(pageId: id, kind: kind, focus: focus, weekStart: weekStart, crossing: true,
                                                                       overflow: false), "\(id): the default is off")
                    XCTAssertFalse(window.liveStrokeIds.contains { $0.hasPrefix(overflowPrefix) }, id)
                }
            }
        }
        // The demo's own ink (the frozen ScreenshotModeTests' ids).
        XCTAssertEqual(Set(demo(.month, overflow: false).liveStrokeIds), ["demo-stroke-wave", "demo-stroke-marker", "demo-stroke-dot"])
        XCTAssertEqual(Set(demo(.year, overflow: false).liveStrokeIds), ["demo-stroke-year-circle", "demo-stroke-year-line"])
    }

    /// §2.1: with it the week and the day do not change, and `empty`, `tallYear` and `storeInk` win over it (their pages are
    /// what they were).
    func testItIsTheMonthsAndTheYearsAlone() {
        for weekStart in WeekStart.allCases {
            XCTAssertEqual(demo(.week, weekStart: weekStart, overflow: true), demo(.week, weekStart: weekStart, overflow: false), "\(weekStart)")
        }
        XCTAssertEqual(demo(.day, overflow: true), demo(.day, overflow: false))
        for kind in PageKind.allCases {
            XCTAssertEqual(demo(kind, overflow: true, empty: true), demo(kind, overflow: false, empty: true), "\(kind): empty wins")
            XCTAssertEqual(demo(kind, overflow: true, storeInk: true), demo(kind, overflow: false, storeInk: true), "\(kind): the store's ink wins")
        }
        XCTAssertEqual(demo(.year, overflow: true, tallYear: true), demo(.year, overflow: false, tallYear: true), "the tall year wins")
    }

    // MARK: The month's sample

    /// §2.1, §3.1 5 (M1), §3.5: the month's sample is the demo with four strokes after it (no id moves): 「土」's top bar and
    /// vertical in the 8th's cell, its bottom bar in the 15th's, and the line into the memo in the 4th day of the last week's
    /// row (11/5 on a Monday week, 11/4 on a Sunday week). On 1.4.4's paper each stroke's centre is in its own cell (the ledger
    /// would file it there), no row grows (the paper of the plain demo, `==`), the bottom bar is drawn above the vertical's
    /// end (「土」 keeps its shape) and the line runs past the last row into the memo. The engine given every depth (an older
    /// version's look) makes the 8th's row 213.75 lu — the bottom bar then 31.75 lu below the vertical's end — and the last
    /// row 223.75. Only the focus month of a window has it.
    func testTheMonthsSample() throws {
        let ids = ScreenshotMode.overflowMonthStrokeIds
        XCTAssertEqual(ScreenshotMode.overflowMonthDays.upper, 8)
        XCTAssertEqual(ScreenshotMode.overflowMonthDays.lower, 15)
        let eighth = CellKey.day(DayKey(year: 2026, month: 10, day: 8))
        let fifteenth = CellKey.day(DayKey(year: 2026, month: 10, day: 15))
        for (weekStart, memoDay) in [(WeekStart.monday, DayKey(year: 2026, month: 11, day: 5)), (.sunday, DayKey(year: 2026, month: 11, day: 4))] {
            let plain = demo(.month, weekStart: weekStart, overflow: false)
            let page = demo(.month, weekStart: weekStart, overflow: true)
            XCTAssertEqual(page.pageId, plain.pageId)
            XCTAssertEqual(withoutTheSample(page), plain, "\(weekStart): the demo's own strokes stay")
            XCTAssertEqual(page.liveStrokes.sorted { $0.t < $1.t }.map(\.id).suffix(4), [ids.topBar, ids.vertical, ids.bottomBar, ids.memo],
                           "\(weekStart): written in this order, after the demo's own")
            let top = try XCTUnwrap(page.strokes[ids.topBar])
            let vertical = try XCTUnwrap(page.strokes[ids.vertical])
            let bar = try XCTUnwrap(page.strokes[ids.bottomBar])
            let memoLine = try XCTUnwrap(page.strokes[ids.memo])
            XCTAssertEqual([top.cell, vertical.cell, bar.cell, memoLine.cell], [eighth, eighth, fifteenth, .day(memoDay)], "\(weekStart)")
            XCTAssertEqual(vertical.bottom, 201.75, accuracy: 0.001)
            XCTAssertEqual(memoLine.bottom, 211.75, accuracy: 0.001)

            let fixed = try monthLayout(paper(.month, page, weekStart: weekStart))
            XCTAssertEqual(fixed, try monthLayout(paper(.month, plain, weekStart: weekStart)), "\(weekStart): no row grows on 1.4.4's paper")
            let lastRow = try XCTUnwrap(fixed.rows.last)
            XCTAssertEqual(lastRow.days[ScreenshotMode.overflowMemoColumn], memoDay, "\(weekStart)")
            for stroke in [top, vertical, bar, memoLine] {
                XCTAssertEqual(fixed.inkCell(forCenter: try centre(stroke, in: fixed)), stroke.cell, "\(weekStart): \(stroke.id) is filed by its centre")
            }
            let cell8 = try XCTUnwrap(fixed.cells[eighth])
            let cell15 = try XCTUnwrap(fixed.cells[fifteenth])
            XCTAssertEqual(cell8.height, 175, "\(weekStart): the 8th's row")
            XCTAssertEqual(cell15.minY, cell8.maxY, "\(weekStart): the 15th right under the 8th")
            XCTAssertEqual(cell8.minX, cell15.minX, "\(weekStart)")
            let verticalEnd = cell8.minY + 200
            let barNow = cell15.minY + 18
            XCTAssertLessThan(barNow, verticalEnd, "\(weekStart): 「土」 keeps its shape")
            XCTAssertEqual(lastRow.frame.height, 175, "\(weekStart)")
            XCTAssertEqual(fixed.memo.minY, lastRow.frame.maxY)
            XCTAssertGreaterThan(lastRow.frame.minY + memoLine.bottom, fixed.memo.minY + 30, "\(weekStart): the line runs into the memo")

            let older = MonthLayoutEngine.layout(MonthLayoutInput(month: october, events: events, inkBottoms: page.inkBottoms(), now: now,
                                                                  weekStart: weekStart))
            XCTAssertEqual(older.rows[1].frame.height, 213.75, accuracy: 0.001, "\(weekStart): an older version's look")
            XCTAssertEqual(older.rows[5].frame.height, 223.75, accuracy: 0.001, "\(weekStart)")
            let barOlder = try XCTUnwrap(older.cells[fifteenth]).minY + 18
            XCTAssertEqual(barOlder - (try XCTUnwrap(older.cells[eighth]).minY + 200), 31.75, accuracy: 0.001, "\(weekStart): the bar split off")

            // Only the focus month of a window has the sample; the focus page is the one-page demo, byte for byte.
            let plan = SpanPlan(kind: .month, weekStart: weekStart, deviceClass: .iPad11, orientation: .portrait)
            let middle = plan.index(containing: focus)
            for offset in -2...2 {
                let id = plan.pageId(at: middle + offset)
                let window = ScreenshotMode.spanDemoPage(pageId: id, kind: .month, focus: focus, weekStart: weekStart, crossing: true,
                                                         overflow: true)
                if offset == 0 {
                    XCTAssertEqual(window, page, "\(id): the one-page demo with the sample")
                } else {
                    XCTAssertEqual(window, ScreenshotMode.spanDemoPage(pageId: id, kind: .month, focus: focus, weekStart: weekStart,
                                                                       crossing: true, overflow: false), "\(id): no sample")
                }
            }
        }
    }

    // MARK: The year's sample

    /// §2.1, §3.1 5 (Y2): the year's sample is the demo with three strokes after it: the word's upper part and long stroke in
    /// 10/07 (the photos' day, clear of the demo's circle there), its lower part in 10/08. On 1.4.4's paper each centre is in
    /// its own cell and no row grows; the engine given every depth makes the 7th's row 85.75 lu on every month. Only the focus
    /// year of a window has it.
    func testTheYearsSample() throws {
        let ids = ScreenshotMode.overflowYearStrokeIds
        let seventh = CellKey.yearDay(month: 10, day: 7)
        let eighth = CellKey.yearDay(month: 10, day: 8)
        let plain = demo(.year, overflow: false)
        let page = demo(.year, overflow: true)
        XCTAssertEqual(withoutTheSample(page), plain, "the demo's own strokes stay")
        XCTAssertEqual(page.liveStrokes.sorted { $0.t < $1.t }.map(\.id).suffix(3), [ids.upper, ids.long, ids.lower])
        let upper = try XCTUnwrap(page.strokes[ids.upper])
        let long = try XCTUnwrap(page.strokes[ids.long])
        let lower = try XCTUnwrap(page.strokes[ids.lower])
        XCTAssertEqual([upper.cell, long.cell, lower.cell], [seventh, seventh, eighth])
        XCTAssertEqual(long.bottom, 73.75, accuracy: 0.001)
        let circle = try XCTUnwrap(page.strokes["demo-stroke-year-circle"])
        XCTAssertEqual(circle.cell, seventh)
        XCTAssertLessThan(circle.bottom, upper.points.map(\.y).min() ?? 0, "clear of the demo's circle")

        let fixed = try yearLayout(paper(.year, page))
        XCTAssertEqual(fixed, try yearLayout(paper(.year, plain)), "no row grows on 1.4.4's paper")
        XCTAssertEqual(fixed.rows[6].frame.height, 60)
        for stroke in [upper, long, lower] {
            XCTAssertEqual(fixed.inkCell(forCenter: try centre(stroke, in: fixed)), stroke.cell, "\(stroke.id) is filed by its centre")
        }
        let older = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events.filter(\.allDay), inkBottoms: page.inkBottoms(),
                                                            now: now))
        for month in 1...12 {
            XCTAssertEqual(older.cells[.yearDay(month: month, day: 7)]?.height ?? 0, 85.75, accuracy: 0.001, "\(month): an older version's look")
        }

        let plan = SpanPlan(kind: .year, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let middle = plan.index(containing: focus)
        for offset in -2...2 {
            let id = plan.pageId(at: middle + offset)
            let window = ScreenshotMode.spanDemoPage(pageId: id, kind: .year, focus: focus, crossing: true, overflow: true)
            if offset == 0 {
                XCTAssertEqual(window, page, "\(id): the one-page demo with the sample")
            } else {
                XCTAssertFalse(window.liveStrokeIds.contains { $0.hasPrefix(overflowPrefix) }, "\(id): no sample")
            }
        }
    }
}
