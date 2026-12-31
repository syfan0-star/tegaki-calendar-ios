import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.9: screenshot mode's `--screenshot-store-whole-year`, off unless given and read only with `--screenshot-store-ink`. The demo has
// four all-day events on the 16th; a row of the year holds two in its 60 lu, so that row was 96 and the App Store's photo of the
// year ended in the numbers of the 31st (1.8's, the 13-inch iPad). With the flag two of the four are not there: every row is 60,
// the year is the 1,860 lu the opening zoom is made for (`ZoomPolicy.baseSize`), and the 31st is whole. store-shots.yml passes it
// on all its photos and only the year's takes it (`Config.wholeYear`): on the month the two lanes that go moved the 13th's 10:00 event
// under the store's handwriting. Without it every Config and every event is as before.

@MainActor
final class ScreenshotModeWholeYearTests: XCTestCase {
    private let october = YearMonth(year: 2026, month: 10)
    private let base = ["--screenshot-mode", "--screenshot-month", "2026-10"]

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private func events(_ language: UILanguage = .ja, storeInk: Bool = true, wholeYear: Bool) -> [LayoutEvent] {
        ScreenshotMode.demoEvents(for: october, empty: false, language: language, storeInk: storeInk, monthTall: false, startHour: nil, wholeYear: wholeYear)
    }

    private func year(_ events: [LayoutEvent], ink: InkPage? = nil) -> YearPageLayout {
        YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events, inkBottoms: ink?.inkBottoms() ?? [:], now: ScreenshotMode.todayInstant(for: october)))
    }

    /// A flag that turns `storeWholeYear` on and changes nothing else; never without `--screenshot-mode`.
    func testTheArgumentIsRead() throws {
        for more in [[], ["--screenshot-store-ink"], ["--screenshot-page", "year", "--screenshot-span", "on", "--screenshot-store-ink"]] {
            let plain = try XCTUnwrap(ScreenshotMode.parse(base + more))
            XCTAssertFalse(plain.storeWholeYear, "off unless given")
            var with = try XCTUnwrap(ScreenshotMode.parse(base + more + ["--screenshot-store-whole-year"]))
            XCTAssertTrue(with.storeWholeYear)
            with.storeWholeYear = false
            XCTAssertEqual(with, plain, "nothing else changes")
        }
        XCTAssertNil(ScreenshotMode.parse(["--screenshot-store-whole-year"]))
    }

    /// Only the year's photo takes it: every launch of the store's passes it, and the other pages keep the events the store's handwriting
    /// was drawn beside. The demo reads no other value of the Config for it.
    func testOnlyTheYearTakesIt() throws {
        for page in [PageKind.month, .week, .day, .year] {
            let arguments = base + ["--screenshot-page", page.rawValue, "--screenshot-span", "on", "--screenshot-store-ink"]
            XCTAssertFalse(try XCTUnwrap(ScreenshotMode.parse(arguments)).wholeYear, "\(page): off unless given")
            XCTAssertEqual(try XCTUnwrap(ScreenshotMode.parse(arguments + ["--screenshot-store-whole-year"])).wholeYear, page == .year, "\(page)")
        }
        let code = try String(contentsOf: Self.repository.appendingPathComponent("Sources/TegakiCalendar/Support/ScreenshotMode.swift"), encoding: .utf8)
        XCTAssertTrue(code.contains("wholeYear: Bool = ScreenshotMode.current?.wholeYear ?? false) -> [LayoutEvent] {"))
        XCTAssertFalse(code.contains("current?.storeWholeYear"))
    }

    /// With the store's ink, two of the 16th's events are not there and every other event is the same, its id too; without it nothing changes.
    func testTwoEventsAreLeftOut() {
        let sixteenth = DayKey(year: 2026, month: 10, day: 16).startOfDay()
        for language in UILanguage.allCases {
            let before = events(language, wholeYear: false), after = events(language, wholeYear: true)
            XCTAssertEqual(before, ScreenshotMode.demoEvents(for: october, empty: false, language: language, storeInk: true, monthTall: false), "\(language)")
            XCTAssertEqual(after, before.filter { !["demo-4", "demo-6"].contains($0.id) }, "\(language)")
            XCTAssertEqual(before.count - after.count, 2, "\(language)")
            XCTAssertEqual(before.filter { !after.contains($0) }.map(\.start), [sixteenth, sixteenth], "\(language): both on the 16th")
            XCTAssertEqual(events(language, storeInk: false, wholeYear: true), events(language, storeInk: false, wholeYear: false), "\(language): only with the store's ink")
        }
    }

    /// The year of the photo: every row 60 lu and the page as tall as the opening zoom takes it to be, with the store's ink too; the four
    /// events made it 36 lu taller. No stroke of the store's year lies on an event.
    func testTheYearEndsWithAWholeRow() throws {
        let ink = ScreenshotMode.storeInkPage(kind: .year, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday, memo: false)
        let paper = ZoomPolicy.baseSize(.year)
        XCTAssertEqual(year(events(wholeYear: false), ink: ink).size.height, paper.height + 36, "1.8's photo")
        for language in UILanguage.allCases {
            let layout = year(events(language, wholeYear: true), ink: ink)
            XCTAssertEqual(Set(layout.rows.map(\.frame.height)), [PaperSpec.yearRowBase], "\(language)")
            XCTAssertEqual(layout.size, paper, "\(language)")
            for stroke in ink.liveStrokes {
                let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: try XCTUnwrap(layout.cells[stroke.cell]).origin))
                XCTAssertFalse(layout.chips.contains { bounds.intersects($0.frame) }, "\(language) \(stroke.id)")
            }
        }
    }

    /// The month of the photo, with the events the store's launch gives it: no stroke of the store's month lies on an event of any length
    /// or leaves its day (the 14th's arrow goes on into the 15th). The two events less moved the 13th's 10:00 up under its wave.
    func testNoStrokeOfTheMonthLiesOnAnEvent() throws {
        let config = try XCTUnwrap(ScreenshotMode.parse(base + ["--screenshot-page", "month", "--screenshot-store-ink", "--screenshot-store-whole-year"]))
        for weekStart in WeekStart.allCases {
            let page = ScreenshotMode.storeInkPage(kind: .month, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: weekStart, memo: false)
            for language in UILanguage.allCases {
                let events = events(language, storeInk: config.storeInk, wholeYear: config.wholeYear)
                let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: october, events: events, inkBottoms: page.inkBottoms(), now: ScreenshotMode.todayInstant(for: october), weekStart: weekStart))
                XCTAssertFalse(layout.timedChips.isEmpty || layout.allDayBars.isEmpty)
                for stroke in page.liveStrokes where !stroke.id.hasPrefix("store-month-circle") {
                    let cell = try XCTUnwrap(layout.cells[stroke.cell])
                    let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: cell.origin))
                    let under = layout.allDayBars.map(\.frame) + layout.timedChips.map(\.frame)
                    XCTAssertFalse(under.contains { bounds.intersects($0) }, "\(weekStart) \(language) \(stroke.id)")
                    XCTAssertTrue(stroke.id.hasPrefix("store-month-arrow") || cell.contains(bounds), "\(weekStart) \(language) \(stroke.id) leaves its day")
                }
            }
        }
    }

    /// store-shots.yml passes it on every launch with the store's ink, and no other workflow or script of the photos knows it.
    func testOnlyTheStoresPhotosPassIt() throws {
        func code(_ path: String) throws -> [String] {
            try String(contentsOf: Self.repository.appendingPathComponent(path), encoding: .utf8)
                .split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.hasPrefix("#") }
        }
        let ink = try code(".github/workflows/store-shots.yml").filter { $0.contains("--screenshot-store-ink") }
        XCTAssertEqual(ink.count, 3, "shoot, take and the Duo's first launch")
        XCTAssertTrue(ink.allSatisfy { $0.contains("--screenshot-store-ink --screenshot-store-whole-year ") }, "\(ink)")
        for path in [".github/workflows/build.yml", ".github/workflows/ja-baseline.yml", ".github/workflows/duo.yml"] {
            XCTAssertFalse(try code(path).contains { $0.contains("--screenshot-store-whole-year") }, path)
        }
    }
}
