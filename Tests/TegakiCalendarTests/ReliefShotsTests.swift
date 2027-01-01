import CoreGraphics
import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.14, §5.2 row 11, §5.4 `ReliefShotsTests`, §5.5, §6.5, 0r-23, 0r-38; RF-24, RF-25; role S): the
// relief's arguments of the screenshot procedure: without `--screenshot-relief` the relief is off (1.7's picture), the card and
// the all-day row's sample are read as written and off without theirs, no tip of TipKit shows, the samples are the same at every
// run and put nothing on 2026-03-16, and nothing is read from or written to the device.

@MainActor
final class ReliefShotsTests: XCTestCase {
    private typealias S = ScreenshotMode

    private func parse(_ arguments: String...) -> S.Config? {
        S.parse(["app", "--screenshot-mode", "--screenshot-month", "2026-10"] + arguments)
    }

    // MARK: - The arguments

    /// RF-24: without the argument the relief is off, and so is the writable all-day row: 1.7's picture. A person is not in the
    /// screenshot procedure: the row is there whatever the switch is.
    func testWithoutTheArgumentTheReliefIsOff() throws {
        let plain = try XCTUnwrap(parse())
        XCTAssertNil(plain.relief)
        XCTAssertFalse(ReliefChoice.atLaunch(shot: plain))
        XCTAssertFalse(S.showsBandInk(plain))
        for arguments in [["--screenshot-relief", "off"], ["--screenshot-relief"], ["--screenshot-relief", "yes"], ["--screenshot-relief", "--screenshot-probe"],
                          ["--screenshot-card", "day:2026-10-07"], ["--screenshot-band-ink"]] {
            let config = try XCTUnwrap(S.parse(["app", "--screenshot-mode"] + arguments))
            XCTAssertFalse(ReliefChoice.atLaunch(shot: config), "\(arguments)")
            XCTAssertFalse(S.showsBandInk(config), "\(arguments)")
        }
        let on = try XCTUnwrap(parse("--screenshot-relief", "on"))
        XCTAssertEqual(on.relief, .on)
        XCTAssertTrue(ReliefChoice.atLaunch(shot: on))
        XCTAssertTrue(S.showsBandInk(on))
        XCTAssertTrue(S.showsBandInk(nil), "normal use")
        XCTAssertNil(S.parse(["app", "--screenshot-relief", "on"]), "not the screenshot procedure")
    }

    /// The stored value is not read in the screenshot procedure, either way.
    func testTheStoredValueIsNotReadInTheScreenshotProcedure() throws {
        let name = "ReliefShotsTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(true, forKey: ReliefChoice.key)
        XCTAssertFalse(ReliefChoice.atLaunch(shot: try XCTUnwrap(parse()), defaults))
        defaults.set(false, forKey: ReliefChoice.key)
        XCTAssertTrue(ReliefChoice.atLaunch(shot: try XCTUnwrap(parse("--screenshot-relief", "on")), defaults))
    }

    func testTheCardIsADayOrAnEventWithOrWithoutItsEnd() throws {
        func card(_ value: String) -> S.CardShot? { parse("--screenshot-card", value)?.card }
        XCTAssertEqual(card("day:2026-10-07"), S.CardShot(.day(DayKey(year: 2026, month: 10, day: 7))))
        XCTAssertEqual(card("day:2026-10-07:scroll"), S.CardShot(.day(DayKey(year: 2026, month: 10, day: 7)), scrolled: true))
        XCTAssertEqual(card("event:demo-24"), S.CardShot(.event("demo-24")))
        XCTAssertEqual(card("event:demo-24:scroll"), S.CardShot(.event("demo-24"), scrolled: true))
        for wrong in ["day", "day:", "day:2026-02-30", "day:2026-2-3", "event:", "2026-10-07", "week:2026-10-07", "day:2026-10-07:end", "day:2026-10-07:scroll:x", "", "--screenshot-probe"] {
            XCTAssertNil(card(wrong), wrong)
        }
        XCTAssertNil(parse()?.card)
        XCTAssertNil(parse("--screenshot-card")?.card)
        XCTAssertEqual(card("day:2026-10-07")?.cardSubject, .day(DayKey(year: 2026, month: 10, day: 7), pressed: nil))
        XCTAssertEqual(card("event:demo-24")?.cardSubject, .event("demo-24"))
    }

    /// The 11 sheets stay (F-4), and the arguments of 1.7 give the same Config as before (the three fields off).
    func testTheSheetsAndTheEarlierArgumentsStay() throws {
        XCTAssertEqual(S.Sheet.allCases.map(\.rawValue), ["create", "edit", "lasso", "settings", "sync", "import", "paywall", "export", "info", "holidays", "week-start"])
        let config = try XCTUnwrap(parse("--screenshot-page", "week", "--screenshot-span", "on", "--screenshot-probe"))
        XCTAssertNil(config.relief)
        XCTAssertNil(config.card)
        XCTAssertFalse(config.bandInk)
        var same = try XCTUnwrap(parse("--screenshot-page", "week", "--screenshot-span", "on", "--screenshot-probe", "--screenshot-relief", "on",
                                       "--screenshot-card", "day:2026-10-07", "--screenshot-band-ink"))
        XCTAssertNotEqual(same, config)
        XCTAssertFalse(same.bandRestore)
        XCTAssertEqual(parse("--screenshot-relief", "on", "--screenshot-band-restore")?.bandRestore, true)
        (same.relief, same.card, same.bandInk) = (nil, nil, false)
        XCTAssertEqual(same, config, "they change nothing else")
    }

    // MARK: - No tip (RF-25)

    /// The entrance of the screenshot procedure hides TipKit's tips (the photos and the UI tests), a normal launch does not; the
    /// launch's own call hides them by TipKit's own function (read from the source: calling it here would hide the test host's).
    func testNoTipShowsInTheScreenshotProcedure() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "ReliefShotsTests-tips"))
        defer { defaults.removePersistentDomain(forName: "ReliefShotsTests-tips") }
        var hidden = 0
        XCTAssertNil(S.launchConfig(["app"], defaults: defaults, hideTips: { hidden += 1 }))
        XCTAssertEqual(hidden, 0, "a normal launch keeps the tips")
        XCTAssertNotNil(S.launchConfig(["app", "--screenshot-mode"], defaults: defaults, hideTips: { hidden += 1 }))
        XCTAssertEqual(hidden, 1)
        XCTAssertNotNil(S.launchConfig(["app", "--screenshot-mode", "--screenshot-probe", "--screenshot-relief", "on"], defaults: defaults, hideTips: { hidden += 1 }))
        XCTAssertEqual(hidden, 2)
        let code = try Self.code("Sources/TegakiCalendar/Support/ScreenshotMode.swift")
        XCTAssertTrue(code.contains("hideTips: () -> Void = { Tips.hideAllTipsForTesting() }) -> Config? { let config = parse(arguments) if config != nil { hideTips() }"))
        XCTAssertTrue(code.contains("static let current: Config? = launchConfig(ProcessInfo.processInfo.arguments, defaults: .standard)"))
    }

    // MARK: - The samples

    /// The pages the cards and the index read: the demo's four around the photos' day, the all-day row's with its argument; none
    /// without the relief and the card. They are the same at every call.
    func testTheSamplePagesAreTheDemosPages() throws {
        XCTAssertEqual(S.reliefPages(try XCTUnwrap(parse()), items: nil), [])
        XCTAssertEqual(S.reliefPages(try XCTUnwrap(parse("--screenshot-relief", "off", "--screenshot-band-ink")), items: nil), [])
        let on = try XCTUnwrap(parse("--screenshot-relief", "on"))
        XCTAssertEqual(Set(S.reliefPages(on, items: nil).map(\.pageId)), ["m1-2026-10", "w-2026-10-05", "d-2026-10-07", "y-2026"])
        XCTAssertEqual(S.reliefPages(on, items: nil), S.reliefPages(on, items: nil))
        let card = try XCTUnwrap(parse("--screenshot-card", "day:2026-10-07", "--screenshot-band-ink"))
        XCTAssertEqual(Set(S.reliefPages(card, items: nil).map(\.pageId)), ["m1-2026-10", "w-2026-10-05", "d-2026-10-07", "y-2026", "wa-2026-10-05", "da-2026-10-07"])
        let empty = try XCTUnwrap(parse("--screenshot-relief", "on", "--screenshot-empty"))
        XCTAssertTrue(S.reliefPages(empty, items: nil).allSatisfy { $0.liveStrokes.isEmpty })
    }

    /// §6.5: the card of the photos' day opened from the year gathers other pages' handwriting: the table holds the day on more
    /// than two of them.
    func testTheYearsCardGathersOtherPages() throws {
        let config = try XCTUnwrap(parse("--screenshot-page", "year", "--screenshot-relief", "on", "--screenshot-card", "day:2026-10-07"))
        var table = ReliefDayTable()
        for page in S.reliefPages(config, items: nil) { table.update(page) }
        let others = table.day(config.focus, weekStart: .monday, excluding: ["y-2026"])
        XCTAssertEqual(others.inkPageIds.sorted(), ["d-2026-10-07", "w-2026-10-05"])
    }

    /// §5.2 row 11: nothing of the samples is on 2026-03-16, whatever month the photos are of (the demo month's own 16th, whose
    /// events are 1.7's, aside: here no month's index and no all-day row's sample holds that day).
    func testTheSamplesPutNothingOnTheSixteenthOfMarch() throws {
        let day = DayKey(year: 2026, month: 3, day: 16)
        for month in 1...12 {
            for start in ["monday", "sunday"] {
                let config = try XCTUnwrap(S.parse(["app", "--screenshot-mode", "--screenshot-month", String(format: "2026-%02d", month), "--screenshot-week-start", start,
                                                    "--screenshot-relief", "on", "--screenshot-band-ink"]))
                var table = ReliefDayTable()
                for page in S.reliefPages(config, items: nil) { table.update(page) }
                XCTAssertNil(table.days(weekStart: config.weekStart)[day], "2026-\(month) \(start)")
            }
        }
    }

    /// The all-day row's sample: `wa-` and `da-` pages in the Kit's form, the week's in a column without an all-day event of the
    /// demo (so over no bar), the day's below the one bar of the photos' day at every zoom an iPad's page opens at, on an iPhone's
    /// over that bar (§3.11), beside its title in every language.
    func testTheAllDayRowsSampleIsWhereItCanBeSeen() throws {
        for month in 1...12 {
            let ym = YearMonth(year: 2026, month: month), focus = DayKey(year: 2026, month: month, day: 7)
            let events = S.demoEvents(for: ym, empty: false, language: .ja, storeInk: false, monthTall: false)
            for start in [WeekStart.monday, .sunday] {
                let week = try XCTUnwrap(S.bandInkPage(kind: .week, focus: focus, weekStart: start))
                XCTAssertEqual(week.pageId, CardPageKey.bandWeek(firstDay: start.firstDay(of: focus)))
                XCTAssertFalse(week.liveStrokes.isEmpty)
                for stroke in week.liveStrokes {
                    let day = try XCTUnwrap(CardPageKey.bandCellDay(stroke.cell), stroke.cell.raw)
                    XCTAssertEqual(start.firstDay(of: day), start.firstDay(of: focus))
                    XCTAssertFalse(events.contains { $0.allDay && $0.overlaps(day.startOfDay(), day.adding(days: 1).startOfDay()) }, "\(day) has a bar")
                    let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero))
                    XCTAssertGreaterThanOrEqual(bounds.minX, 0)
                    XCTAssertLessThanOrEqual(bounds.maxX, PaperSpec.weekColumnWidth)
                    XCTAssertGreaterThanOrEqual(bounds.minY, 0)
                    for (zoom, lanes) in [(CGFloat(0.55), 0), (0.55, 2), (0.8, 0), (0.8, 2), (1.2, 0), (1.2, 2)] {
                        let metrics = BandInkLayout.metrics(kind: .week, laneCount: lanes, zoom: zoom, pageHeight: 700, inkBottomLu: bounds.maxY)
                        XCTAssertLessThan(bounds.maxY * zoom, metrics.contentHeight, "at \(zoom), \(lanes) lanes")
                    }
                }
            }
            let day = try XCTUnwrap(S.bandInkPage(kind: .day, focus: focus, weekStart: .monday))
            XCTAssertEqual(day.pageId, CardPageKey.bandDay(focus))
            for stroke in day.liveStrokes {
                XCTAssertEqual(stroke.cell, CardPageKey.bandDayCell)
                let bounds = try XCTUnwrap(stroke.paperBounds(cellOrigin: .zero))
                for zoom: CGFloat in [0.55, 0.8, 1.2] {
                    let metrics = BandInkLayout.metrics(kind: .day, laneCount: 1, zoom: zoom, pageHeight: 700, inkBottomLu: bounds.maxY)
                    XCTAssertGreaterThan(bounds.minY * zoom, metrics.writableTop, "at \(zoom)")
                    XCTAssertLessThan(bounds.maxY * zoom, metrics.contentHeight, "at \(zoom)")
                }
                XCTAssertLessThan(bounds.maxX, PaperSpec.dayTimelineRight - PaperSpec.dayGutter)
                let small = BandInkLayout.metrics(kind: .day, laneCount: 1, zoom: 0.2, pageHeight: 490, inkBottomLu: bounds.maxY)
                for language in UILanguage.allCases {
                    let title = PaperText.naturalWidth(of: L.text("demo.event.deadline", in: language),
                                                       font: .systemFont(ofSize: small.bars.text, weight: .semibold))
                    XCTAssertGreaterThan(bounds.minX * 0.2, AllDayBandView.textPad + ReliefPaper.eventStripe + title, "\(language)")
                }
            }
        }
        XCTAssertNil(S.bandInkPage(kind: .month, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday))
        XCTAssertNil(S.bandInkPage(kind: .year, focus: DayKey(year: 2026, month: 10, day: 7), weekStart: .monday))
    }

    /// The event whose card has a long memo and a place: the 7th's meeting at 10:00, in every month and with every set; its memo has
    /// the headings of a table of contents and times, and the place has coordinates (the drawn sample map).
    func testTheCardsEventIsTheMeetingOfThePhotosDay() throws {
        for month in 1...12 {
            for store in [false, true] {
                let day = DayKey(year: 2026, month: month, day: 7)
                let events = S.demoEvents(for: YearMonth(year: 2026, month: month), empty: false, language: .en, storeInk: store, monthTall: false)
                let event = try XCTUnwrap(events.first { $0.id == S.cardDemoEventId })
                XCTAssertFalse(event.allDay)
                XCTAssertEqual(event.title, L.text("demo.event.meeting", in: .en))
                XCTAssertEqual(event.start, day.startOfDay().addingTimeInterval(10 * 3600))
                let now = S.todayInstant(for: YearMonth(year: 2026, month: month))
                XCTAssertTrue(event.start <= now && now < event.end, "the photo's card says it is on now")
            }
        }
        let on = try XCTUnwrap(parse("--screenshot-relief", "on"))
        var kinds: [CardMemo.Block.Kind]?
        for language in UILanguage.allCases { // the Japanese first
            let extra = S.cardExtra(eventId: S.cardDemoEventId, config: on, language: language)
            XCTAssertFalse(try XCTUnwrap(extra.location).isEmpty)
            XCTAssertNotNil(extra.coordinate)
            guard Self.hasWords else { continue }
            let memo = CardMemo(text: try XCTUnwrap(extra.notes), locale: language.locale())
            XCTAssertGreaterThanOrEqual(memo.headings.count, CardMemo.contentsFrom, "the table of contents shows")
            XCTAssertGreaterThanOrEqual(memo.blocks.filter { !$0.times.isEmpty }.count, 3)
            XCTAssertEqual(memo.blocks.map(\.kind), kinds ?? memo.blocks.map(\.kind), "\(language.rawValue): the lines of the Japanese")
            kinds = kinds ?? memo.blocks.map(\.kind)
        }
        XCTAssertEqual(S.cardExtra(eventId: "demo-3", config: on), EventCardFacts.DemoExtra(), "no other event")
        XCTAssertEqual(S.cardExtra(eventId: S.cardDemoEventId, config: parse()), EventCardFacts.DemoExtra(), "not without the arguments")
        XCTAssertEqual(S.cardExtra(eventId: S.cardDemoEventId, config: nil), EventCardFacts.DemoExtra(), "never in normal use")
        XCTAssertNotEqual(S.cardExtra(eventId: S.cardDemoEventId, config: parse("--screenshot-card", "event:demo-24")), EventCardFacts.DemoExtra())
    }

    /// The screenshot procedure's index reads the samples only and keeps its file in the temporary folder; it is what the screen's
    /// index is there, and the cards read the same pages.
    func testTheScreenshotProceduresIndexReadsTheSamplesOnly() async throws {
        let config = try XCTUnwrap(parse("--screenshot-relief", "on"))
        let index = ReliefDayIndex.shot(config)
        await index.start()
        XCTAssertEqual(Set(index.source.pageIds()), ["m1-2026-10", "w-2026-10-05", "d-2026-10-07", "y-2026"])
        XCTAssertEqual(index.table.pages.keys.sorted(), ["d-2026-10-07", "m1-2026-10", "w-2026-10-05", "y-2026"])
        let plain = ReliefDayIndex.shot(try XCTUnwrap(parse()))
        await plain.start()
        XCTAssertTrue(plain.isBuilt)
        XCTAssertEqual(plain.source.pageIds(), [], "without the arguments no page of the device is counted either")
        let code = try Self.code("Sources/TegakiCalendar/Views/ReliefDayIndex.swift")
        XCTAssertTrue(code.contains("static let shared = ScreenshotMode.current.map(ReliefDayIndex.shot) ?? ReliefDayIndex()"))
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertTrue(screen.contains("source: index.source, table: index.isBuilt ? index.table : nil,"))
    }

    // MARK: - The screen

    /// `--screenshot-card` opens its card once the host is on the window, in its open form (reduced motion: the card does not turn
    /// over), and only in the screenshot procedure.
    func testTheScreenOpensTheCardOfTheArgument() throws {
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(screen.components(separatedBy: "if let shot = ScreenshotMode.current?.card { showReliefShot(shot) }").count - 1, 1)
        XCTAssertTrue(screen.contains("flipCard.reduceMotion = { true } flipCard.open(ReliefCardOpening(subject: shot.cardSubject,"))
        // The card's clock is the photo's, as the paper's is: never the day the photo is taken.
        XCTAssertTrue(screen.contains("now: ScreenshotMode.current?.today ?? Date(), sampleMap: ScreenshotMode.isActive,"))
    }

    /// The app's words are there (not in the Catalyst runner, which has no bundle).
    static var hasWords: Bool { L.text("relief.title", in: .ja) != "relief.title" }

    private static func code(_ relative: String) throws -> String {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
