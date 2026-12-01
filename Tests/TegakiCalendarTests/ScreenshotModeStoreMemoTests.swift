import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// r15 (the owner's request of 2026-12-02: the App Store's week and day photos show the free memo below 24:00, so that nobody
// takes the pages for little room to write): screenshot mode's `--screenshot-store-memo`, off unless given and read only with
// `--screenshot-store-ink`. With both, the store's week and day pages add handwriting in the free memo below 24:00 (cell
// `extra`), and the day a little in its memo column at 9:00–13:00, after the store's own strokes, so that no id, `t` or
// wobble of 1.4.x's moves; store-shots.yml passes it on the week's and the day's photos alone, with `--screenshot-offset`
// 0,600 and 0,750 (7:30 at the top, the free memo above the toolbar; that file's head has the arithmetic). Without it every
// Config and every page is 1.4.4's, so no photo of J-4, blank-paper, memo-paper, span-shots, l10n-shots or the store's
// 00-span, month and year moves.

@MainActor
final class ScreenshotModeStoreMemoTests: XCTestCase {
    private let october = YearMonth(year: 2026, month: 10)
    /// Screenshot mode's day with `--screenshot-month 2026-10` (a Wednesday).
    private let focus = DayKey(year: 2026, month: 10, day: 7)
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10"]
    /// store-shots.yml's `--screenshot-offset` y of the week's and the day's photos (lu): 7:30 (7.5 × 80, 7.5 × 100). On every
    /// device of that file the photo then shows at least this many lu of the free memo (the 6.9-inch week more).
    private let weekTop: CGFloat = 600
    private let dayTop: CGFloat = 750
    private let colors: Set<String> = ["#1f2937", "#2563eb", "#dc2626", "#16a34a", "#fde047"]

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    /// The store's page of `kind` on the photos' day, every other sample off, `memo` as given.
    private func store(_ kind: PageKind, _ weekStart: WeekStart = .monday, memo: Bool) -> InkPage {
        ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: false, tallYear: false, weekStart: weekStart,
                                storeInk: true, weekMemo: false, overflow: false, storeMemo: memo)
    }

    /// The strokes `memo` adds to the store's page (those the page without it does not have), in the order written.
    private func added(_ kind: PageKind, _ weekStart: WeekStart) -> [InkStroke] {
        let before = Set(store(kind, weekStart, memo: false).liveStrokeIds)
        return store(kind, weekStart, memo: true).liveStrokes.filter { !before.contains($0.id) }.sorted { $0.t < $1.t }
    }

    /// The store's events (the 7th's call at 12:30), as the photos have them.
    private var events: [LayoutEvent] {
        ScreenshotMode.demoEvents(for: october, empty: false, language: .ja, storeInk: true, monthTall: false)
    }

    private var now: Date { ScreenshotMode.todayInstant(for: october) }

    private func weekLayout(_ page: InkPage, _ weekStart: WeekStart, file: StaticString = #filePath, line: UInt = #line) throws -> WeekPageLayout {
        guard case .week(let content) = CalendarRootScreen.makePaper(kind: .week, focus: focus, events: events, inkBottoms: page.inkBottoms(),
                                                                       now: now, holidays: .japan, weekStart: weekStart) else {
            return try XCTUnwrap(nil, "a week's paper", file: file, line: line)
        }
        return content.layout
    }

    private func dayLayout(_ page: InkPage, file: StaticString = #filePath, line: UInt = #line) throws -> DayPageLayout {
        guard case .day(let content) = CalendarRootScreen.makePaper(kind: .day, focus: focus, events: events, inkBottoms: page.inkBottoms(),
                                                                      now: now, holidays: .japan, weekStart: .monday) else {
            return try XCTUnwrap(nil, "a day's paper", file: file, line: line)
        }
        return content.layout
    }

    // MARK: The argument

    /// A flag that turns `storeMemo` on and changes nothing else; never without `--screenshot-mode`; off in the Config of
    /// 1.2.3's tests. store-shots.yml's launch of the day reads as the photo needs it: the offset, the opening zoom, one page.
    func testTheArgumentIsRead() throws {
        let old: [[String]] = [
            [],
            ["--screenshot-page", "week", "--screenshot-store-ink"],
            ["--screenshot-page", "day", "--screenshot-week-start", "sunday", "--screenshot-holidays", "US-CA", "--screenshot-store-ink"],
            ["--screenshot-page", "week", "--screenshot-span", "on", "--screenshot-offset-x", "-0.5", "--screenshot-store-ink"],
            ["--screenshot-page", "month", "--screenshot-span", "on", "--screenshot-store-ink", "--screenshot-pencil-phone"],
            ["--screenshot-page", "day", "--screenshot-grown", "--screenshot-offset", "0,2300"],
            ["--screenshot-page", "week", "--screenshot-week-memo", "--screenshot-offset", "0,1500"],
        ]
        for extra in old {
            let name = extra.joined(separator: " ")
            let plain = try XCTUnwrap(ScreenshotMode.parse(base + extra), name)
            XCTAssertFalse(plain.storeMemo, name)
            var given = try XCTUnwrap(ScreenshotMode.parse(base + extra + ["--screenshot-store-memo"]), name)
            XCTAssertTrue(given.storeMemo, name)
            given.storeMemo = false
            XCTAssertEqual(given, plain, "\(name): nothing else changes")
        }
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-store-memo"]), "never without --screenshot-mode")
        XCTAssertFalse(ScreenshotMode.Config(page: .week, month: october, today: Date(), focus: focus, sheet: nil).storeMemo)

        let day = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-page", "day", "--screenshot-holidays", "auto", "--screenshot-week-start", "auto",
                                                              "--screenshot-store-ink", "--screenshot-store-memo", "--screenshot-offset", "0,\(Int(dayTop))"]))
        XCTAssertEqual(day.page, .day)
        XCTAssertTrue(day.storeInk && day.storeMemo)
        XCTAssertEqual(day.offset, CGPoint(x: 0, y: dayTop))
        XCTAssertEqual(day.zoomRatio, 1, "the opening zoom, as in 1.4.x's photos")
        XCTAssertFalse(day.zoomFit)
        XCTAssertFalse(day.joinsPages, "the one-page path, as before")
    }

    // MARK: Without it

    /// Without the argument (no screenshot mode in the tests) every store page is 1.4.4's; with it the month and the year do
    /// not change; without `--screenshot-store-ink` it changes no page; `empty` and `tallYear` still win.
    func testWithoutItNothingChanges() {
        XCTAssertNil(ScreenshotMode.current, "the unit tests run outside screenshot mode")
        for weekStart in WeekStart.allCases {
            for kind in PageKind.allCases {
                let name = "\(kind) \(weekStart)"
                let off = store(kind, weekStart, memo: false)
                XCTAssertEqual(ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: false, tallYear: false, weekStart: weekStart, storeInk: true),
                               off, "\(name): the default is off")
                XCTAssertEqual(ScreenshotMode.storeInkPage(kind: kind, focus: focus, weekStart: weekStart), off, name)
                XCTAssertFalse(off.liveStrokeIds.contains { $0.contains("-free-") }, name)
                for memo in [false, true] {
                    XCTAssertEqual(ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: false, tallYear: false, weekStart: weekStart,
                                                           storeInk: false, storeMemo: memo),
                                   ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: false, tallYear: false, weekStart: weekStart,
                                                           storeInk: false, storeMemo: false), "\(name): nothing without the store's ink")
                    XCTAssertEqual(ScreenshotMode.demoPage(kind: kind, focus: focus, grown: false, empty: true, tallYear: false, weekStart: weekStart,
                                                           storeInk: true, storeMemo: memo),
                                   InkPage.empty(pageId: PageNavigation.pageId(kind, focus: focus, weekStart: weekStart)), "\(name): empty wins")
                }
            }
            XCTAssertEqual(store(.month, weekStart, memo: true), store(.month, weekStart, memo: false), "\(weekStart): the month does not change")
            XCTAssertEqual(store(.year, weekStart, memo: true), store(.year, weekStart, memo: false), "\(weekStart): the year does not change")
        }
        XCTAssertEqual(ScreenshotMode.demoPage(kind: .year, focus: focus, grown: false, empty: false, tallYear: true, weekStart: .monday, storeInk: true, storeMemo: true),
                       ScreenshotMode.demoPage(kind: .year, focus: focus, grown: false, empty: false, tallYear: true, weekStart: .monday, storeInk: false), "tallYear wins")
    }

    /// With it, every stroke of 1.4.x's store page is there, the same to the byte (id, `t`, points), and the new ones come
    /// after all of them: the page without the new ones encodes as the page without the argument.
    func testThe14xStrokesDoNotMove() throws {
        for weekStart in WeekStart.allCases {
            for kind in [PageKind.week, .day] {
                let name = "\(kind) \(weekStart)"
                let off = store(kind, weekStart, memo: false)
                let on = store(kind, weekStart, memo: true)
                XCTAssertEqual(on.pageId, off.pageId, name)
                XCTAssertEqual(on, store(kind, weekStart, memo: true), "\(name): the same every time")
                let byId = Dictionary(uniqueKeysWithValues: on.liveStrokes.map { ($0.id, $0) })
                for stroke in off.liveStrokes {
                    XCTAssertEqual(byId[stroke.id], stroke, "\(name): \(stroke.id)")
                }
                let new = added(kind, weekStart)
                XCTAssertEqual(on.liveStrokes.count, off.liveStrokes.count + new.count, name)
                let lastOld = off.liveStrokes.map(\.t).max() ?? 0
                XCTAssertTrue(new.allSatisfy { $0.t > lastOld }, "\(name): written after the store's own")
                let newIds = Set(new.map(\.id))
                var rebuilt = InkPage.empty(pageId: on.pageId)
                for stroke in on.liveStrokes.sorted(by: { $0.t < $1.t }) where !newIds.contains(stroke.id) {
                    rebuilt.add(stroke)
                }
                XCTAssertEqual(try InkPageCodec.encode(rebuilt), try InkPageCodec.encode(off), name)
            }
        }
    }

    // MARK: The handwriting of the photos

    /// The free memo's handwriting: in `extra`, inside its ruled width, clear of the label 「自由メモ」 (x 20–220 from y 6, kept
    /// clear to 230 × 40); from the top into the lower half of the memo the photo shows (a stroke from top / 2 − 100 down:
    /// the week's second list, the day's time span and tent), so the band reads as paper written on, not as notes and then
    /// the end of the page; and at least 180 lu (week) / 220 lu (day) empty above the photo's bottom (room to write); a list
    /// of three lines at the top, two of them checked (the week also a second list of two lines still to do); no drawing of
    /// the week's grid again; the toolbar's colours and widths; the memo stays 6,000 lu high and the paper as large as
    /// without it.
    func testTheFreeMemoHandwriting() throws {
        let label = CGRect(x: PaperSpec.dayRuleInset, y: 0, width: 210, height: 40)
        for weekStart in WeekStart.allCases {
            for (kind, prefix, width, top, empty, boxes) in [(PageKind.week, "store-week", PaperSpec.weekWidth, weekTop, CGFloat(180), 5),
                                                             (.day, "store-day", PaperSpec.dayWidth, dayTop, CGFloat(220), 3)] {
                let name = "\(kind) \(weekStart)"
                let free = added(kind, weekStart).filter { $0.cell == .extra }
                XCTAssertGreaterThanOrEqual(free.count, 15, name)
                XCTAssertEqual(free.filter { $0.id.hasPrefix(prefix + "-free-box-") }.count, boxes, name)
                XCTAssertEqual(free.filter { $0.id.hasPrefix(prefix + "-free-check-") }.count, 2, "\(name): the other lines still to do")
                XCTAssertTrue(free.contains { ($0.paperBounds(cellOrigin: .zero)?.minY ?? -1) >= top / 2 - 100 },
                              "\(name): notes in the lower half of the band too")
                if kind == .week {
                    XCTAssertFalse(free.contains { $0.id.contains("-free-tent-") || $0.id.contains("-free-tree-") },
                                   "\(name): the grid's tent and tree are not drawn again in the same photo")
                }
                for stroke in free {
                    XCTAssertTrue(stroke.id.hasPrefix(prefix + "-free-"), stroke.id)
                    XCTAssertTrue(colors.contains(stroke.color), "\(stroke.id) \(stroke.color)")
                    XCTAssertEqual(stroke.tool, .pen, stroke.id)
                    XCTAssertLessThanOrEqual(stroke.points.map(\.sizeW).max() ?? 0, InkPresets.penWidths[1], stroke.id)
                    let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero), stroke.id)
                    XCTAssertGreaterThanOrEqual(bounds.minX, PaperSpec.dayRuleInset, "\(stroke.id): inside the ruled lines")
                    XCTAssertLessThanOrEqual(bounds.maxX, width - PaperSpec.dayRuleInset, "\(stroke.id): inside the ruled lines")
                    XCTAssertGreaterThanOrEqual(bounds.minY, 0, "\(stroke.id): below 24:00")
                    XCTAssertFalse(bounds.intersects(label), "\(stroke.id): clear of the label")
                    XCTAssertLessThanOrEqual(bounds.maxY, top - empty, "\(stroke.id): \(Int(empty)) lu above the photo's bottom stay empty")
                }
            }
            let weekOff = store(.week, weekStart, memo: false)
            let weekOn = store(.week, weekStart, memo: true)
            XCTAssertTrue(added(.week, weekStart).allSatisfy { $0.cell == .extra }, "\(weekStart): the week writes in its free memo alone")
            let week = try weekLayout(weekOn, weekStart)
            XCTAssertEqual(week.extra.minY, PaperSpec.weekGridHeight, "\(weekStart)")
            XCTAssertEqual(week.extra.height, PaperSpec.growMax, "\(weekStart): the memo does not grow")
            XCTAssertEqual(week.size, try weekLayout(weekOff, weekStart).size, "\(weekStart)")
        }
        let day = try dayLayout(store(.day, memo: true))
        XCTAssertEqual(day.extra.minY, PaperSpec.dayGridHeight)
        XCTAssertEqual(day.extra.height, PaperSpec.growMax, "the free memo does not grow")
        XCTAssertEqual(day.size, try dayLayout(store(.day, memo: false)).size)
    }

    /// The day's memo column at 9:00–13:00: its notes of 1.4.x (y 54–640) are above the photo's 7:30, so a few strokes
    /// lower down keep the column written on; inside the column, an hour or more below the photo's top, nothing on a box.
    func testTheDaysColumnLowerDown() throws {
        let column = added(.day, .monday).filter { $0.cell == .grid }
        XCTAssertGreaterThanOrEqual(column.count, 10)
        let layout = try dayLayout(store(.day, memo: true))
        for stroke in column {
            XCTAssertTrue(stroke.id.hasPrefix("store-day-memo-"), stroke.id)
            XCTAssertTrue(colors.contains(stroke.color), "\(stroke.id) \(stroke.color)")
            let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero), stroke.id)
            XCTAssertGreaterThanOrEqual(bounds.minX, PaperSpec.dayTimelineRight, "\(stroke.id): in the memo column")
            XCTAssertLessThanOrEqual(bounds.maxX, PaperSpec.dayWidth - PaperSpec.dayRuleInset, stroke.id)
            XCTAssertGreaterThanOrEqual(bounds.minY, 9 * PaperSpec.dayHourHeight - 10, "\(stroke.id): from 9:00")
            XCTAssertGreaterThanOrEqual(bounds.minY, dayTop + PaperSpec.dayHourHeight, "\(stroke.id): well inside the photo")
            XCTAssertLessThanOrEqual(bounds.maxY, 13 * PaperSpec.dayHourHeight, "\(stroke.id): to 13:00")
            for box in layout.timedBoxes {
                XCTAssertFalse(bounds.intersects(box.frame), "\(stroke.id) on the box \(box.title)")
            }
        }
        XCTAssertEqual(added(.day, .sunday), added(.day, .monday), "the day has no week start")
    }

    /// What the photos keep after the scroll to 7:30: every stroke of the store's timeline (the week's grid, the day's
    /// timeline) and every timed event of the week and of the 7th are below the top, the now line (10:00) too.
    func testThePhotosKeepTheirHoursFromHalfPastSeven() throws {
        for weekStart in WeekStart.allCases {
            let page = store(.week, weekStart, memo: true)
            for stroke in page.liveStrokes where stroke.cell == .grid {
                let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero), stroke.id)
                XCTAssertGreaterThanOrEqual(bounds.minY, weekTop, "\(weekStart) \(stroke.id)")
            }
            let week = try weekLayout(page, weekStart)
            XCTAssertFalse(week.timedBoxes.isEmpty)
            for box in week.timedBoxes {
                XCTAssertGreaterThanOrEqual(box.frame.minY, weekTop, "\(weekStart) \(box.title)")
                XCTAssertLessThanOrEqual(box.frame.maxY, PaperSpec.weekGridHeight, "\(weekStart) \(box.title)")
            }
            XCTAssertGreaterThan(try XCTUnwrap(week.nowLine).y, weekTop, "\(weekStart)")
        }
        let page = store(.day, memo: true)
        for stroke in page.liveStrokes where stroke.cell == .grid {
            let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero), stroke.id)
            if bounds.minX < PaperSpec.dayTimelineRight {
                XCTAssertGreaterThanOrEqual(bounds.minY, dayTop, "\(stroke.id): the timeline's ink in the photo")
            }
        }
        let day = try dayLayout(page)
        XCTAssertFalse(day.timedBoxes.isEmpty)
        for box in day.timedBoxes {
            XCTAssertGreaterThanOrEqual(box.frame.minY, dayTop, box.title)
        }
        XCTAssertGreaterThan(try XCTUnwrap(day.nowLine).y, dayTop)
    }

    /// store-shots.yml's head: the opening zoom fits the 24 hours (`ZoomPolicy.bounds(…).open` = min(w / W, h / G)), so a photo
    /// opened at the offset y shows y … y + h / open, at least y lu of the free memo on any screen (more when the width binds);
    /// the paper areas that file lists (measured: docs/M4C.md, docs/R1_1_1.md, docs/M7D.md; examples, not limits) give the
    /// zooms it writes and a band of about a third of the paper area.
    func testTheBandOnTheListedScreens() {
        let screens: [(String, PageKind, CGSize, CGFloat, CGFloat)] = [
            ("13-inch week", .week, CGSize(width: 1032, height: 1121), weekTop, 0.5839),
            ("13-inch day", .day, CGSize(width: 1032, height: 1117), dayTop, 0.4654),
            ("6.9-inch week", .week, CGSize(width: 440, height: 622), weekTop, 0.3143),
            ("6.9-inch day", .day, CGSize(width: 440, height: 618), dayTop, 0.2575),
            ("Duo week", .week, CGSize(width: 382, height: 343), weekTop, 0.1786),
            ("Duo day", .day, CGSize(width: 382, height: 402), dayTop, 0.1675),
        ]
        for (name, kind, area, top, zoom) in screens {
            let base = ZoomPolicy.baseSize(kind)
            let open = ZoomPolicy.bounds(kind, overview: base, viewport: area).open
            XCTAssertEqual(open, zoom, accuracy: 0.00006, name)
            let shown = area.height / open
            let memo = top + shown - base.height
            XCTAssertGreaterThanOrEqual(memo, top - 0.001, "\(name): at least the offset's lu of the memo")
            XCTAssertGreaterThanOrEqual(memo / shown, 0.31, "\(name): about a third of the paper area")
        }
    }

    /// store-shots.yml passes the argument, with these offsets, on the week's and the day's launches of both its jobs and
    /// nowhere else (not on 00-span, a week launch too); build.yml, ja-baseline.yml and duo.yml never pass it.
    func testOnlyTheStoresWeekAndDayPassIt() throws {
        func code(_ path: String) throws -> [String] {
            try String(contentsOf: Self.repository.appendingPathComponent(path), encoding: .utf8)
                .split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.hasPrefix("#") }
        }
        let store = try code(".github/workflows/store-shots.yml")
        let week = "--screenshot-store-memo --screenshot-offset 0,\(Int(weekTop))"
        let day = "--screenshot-store-memo --screenshot-offset 0,\(Int(dayTop))"
        XCTAssertEqual(store.filter { $0.contains("--screenshot-store-memo") }, [
            "week) shoot week week \(week) ;;",
            "day) shoot day day \(day) ;;",
            "01-week) take \"$FILE\" week \(week) ;;",
            "03-day) take \"$FILE\" day \(day) ;;",
        ])
        for path in [".github/workflows/build.yml", ".github/workflows/ja-baseline.yml", ".github/workflows/duo.yml"] {
            XCTAssertFalse(try code(path).contains { $0.contains("--screenshot-store-memo") }, path)
        }
    }
}
