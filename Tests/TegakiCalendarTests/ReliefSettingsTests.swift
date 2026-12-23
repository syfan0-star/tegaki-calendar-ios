import Combine
import CoreGraphics
import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.14, §3.15, §5.4 `ReliefSettingsTests`, 0r-22; role S): 「立体のマス」. Its key and its default
// (on); off, the screen's one value is nil and the paper, the band and the heading are byte for byte 1.7's; off, a tap still opens
// the card (nothing of the tap or the card reads the setting) and only the building ahead stops; on, the value holds the levels of
// §3.12, is counted again only when something changed, and follows the system's display settings.

@MainActor
final class ReliefSettingsTests: XCTestCase {
    private typealias T = ReliefDayIndexTests
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { at(wednesday, 11) }

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
    }

    private func timed(_ id: String, _ day: DayKey, _ from: Int, _ to: Int) -> LayoutEvent {
        LayoutEvent(id: id, title: id, allDay: false, start: at(day, from), end: at(day, to), colorHex: "#2563eb", calendarId: "c")
    }

    private func allDay(_ id: String, _ first: DayKey, days: Int) -> LayoutEvent {
        LayoutEvent(id: id, title: id, allDay: true, start: at(first, 0), end: at(first.adding(days: days), 0), colorHex: "#e67c73", calendarId: "c")
    }

    private func scratch() throws -> UserDefaults {
        let name = "ReliefSettingsTests-\(UUID().uuidString)"
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    /// Puts `current` back after a test that changes it.
    private func keepingTheSetting() {
        let before = ReliefChoice.current
        addTeardownBlock { @MainActor in ReliefChoice.set(before) }
    }

    // MARK: - The key and the default

    func testTheSettingIsOnUntilItIsTurnedOff() throws {
        XCTAssertEqual(ReliefChoice.key, "relief.enabled")
        let defaults = try scratch()
        XCTAssertTrue(ReliefChoice.stored(defaults), "nothing kept: on (§3.14)")
        XCTAssertTrue(ReliefChoice.atLaunch(shot: nil, defaults))
        defaults.set(false, forKey: "relief.enabled")
        XCTAssertFalse(ReliefChoice.stored(defaults))
        XCTAssertFalse(ReliefChoice.atLaunch(shot: nil, defaults))
        defaults.set(true, forKey: "relief.enabled")
        XCTAssertTrue(ReliefChoice.atLaunch(shot: nil, defaults))
    }

    func testTheSwitchIsStoredFirstAndToldOnceAndNeverStoredInScreenshotMode() throws {
        keepingTheSetting()
        let defaults = try scratch()
        ReliefChoice.set(true)
        var told: [Bool] = []
        let watch = NotificationCenter.default.publisher(for: ReliefChoice.didChange).sink { _ in
            told.append(ReliefChoice.current == ReliefChoice.stored(defaults))
        }
        defer { watch.cancel() }
        ReliefSettingsSection.changed(to: false, screenshot: false, defaults)
        XCTAssertEqual(defaults.object(forKey: "relief.enabled") as? Bool, false)
        XCTAssertFalse(ReliefChoice.current)
        XCTAssertEqual(told, [true], "told once, after it was stored")
        ReliefSettingsSection.changed(to: false, screenshot: false, defaults)
        XCTAssertEqual(told.count, 1, "the same value tells nobody")
        ReliefSettingsSection.changed(to: true, screenshot: true, defaults)
        XCTAssertTrue(ReliefChoice.current, "a photo sees the change")
        XCTAssertEqual(defaults.object(forKey: "relief.enabled") as? Bool, false, "and nothing is stored")
    }

    // MARK: - Off: 1.7's look, byte for byte

    /// The four kinds with events (timed, all day, one in progress) and handwriting, and a joined window of weeks: the content the
    /// paper draws and the input the screen would give.
    private func shown() throws -> [(name: String, content: PaperContent, span: PaperSpan?, input: ReliefPaperInput)] {
        let events = [timed("a", wednesday, 10, 12), timed("b", wednesday.adding(days: 1), 9, 10), allDay("c", wednesday.adding(days: -1), days: 3)]
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: now))
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        let next = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday.adding(days: 7), events: events, inkBottoms: [:], now: now))
        let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events, inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: events.filter(\.allDay), inkBottoms: [:], now: now))
        let weeks = try [week, next].map { try XCTUnwrap(PaperSpan.paperContent(of: $0)) }
        var lanes = AllDayBandLanes()
        let bands = lanes.bands(.week, days: weeks.flatMap { PaperSpan.days(of: $0) }, events: events, now: now, holidays: .japan)
        let joined = try XCTUnwrap(PaperSpan(pages: weeks, bands: bands, focus: 0))
        func input(_ kind: PageKind, _ layouts: [any PageLayout]) -> ReliefPaperInput {
            ReliefPaperInput(kind: kind, layouts: layouts, ink: layouts.map { T.page($0.pageId, []) },
                             events: Dictionary(uniqueKeysWithValues: layouts.map { ($0.pageId, events) }), table: nil, weekStart: .monday)
        }
        return [("month", try XCTUnwrap(PaperSpan.paperContent(of: month)), nil, input(.month, [month])),
                ("week", .week(WeekPaperContent(layout: week)), nil, input(.week, [week])),
                ("day", .day(DayPaperContent(layout: day)), nil, input(.day, [day])),
                ("year", try XCTUnwrap(PaperSpan.paperContent(of: year)), nil, input(.year, [year])),
                ("joined weeks", weeks[0], joined, input(.week, [week, next]))]
    }

    private var band: AllDayBandLayout {
        let days = (5...11).map { DayKey(year: 2026, month: 10, day: $0) }
        let bars = [AllDayBandBar(eventId: "e", title: "Trip", colorHex: "#2563eb", lane: 0, startCol: 0, endCol: 1, continuesLeft: false,
                                  continuesRight: false, minX: 64, maxX: 400),
                    AllDayBandBar(eventId: "f", title: "Away", colorHex: "#e67c73", lane: 1, startCol: 2, endCol: 6, continuesLeft: false,
                                  continuesRight: true, minX: 444, maxX: 1_400)]
        return AllDayBandLayout(kind: .week, days: days, tones: [.normal, .normal, .normal, .normal, .normal, .saturday, .sundayOrHoliday],
                                paperWidth: 1_400, gutter: 64, columnMinX: (0..<7).map { 64 + CGFloat($0) * 190 }, columnWidth: 190,
                                laneCount: 2, bars: bars, todayColumn: 2)
    }

    private func offBook() -> ReliefPaperBook {
        ReliefPaperBook(isOn: { false }, display: { ReliefDisplaySettings(increasedContrast: true, reduceTransparency: true) },
                        center: NotificationCenter())
    }

    private func onBook(_ display: ReliefDisplaySettings = ReliefDisplaySettings()) -> ReliefPaperBook {
        ReliefPaperBook(isOn: { true }, display: { display }, center: NotificationCenter())
    }

    /// Off, the value is nil whatever the page holds and whatever the system says, and nothing is read or counted for it.
    func testOffTheValueIsNilBeforeAnythingIsRead() throws {
        let book = offBook()
        for page in try shown() {
            XCTAssertNil(book.style(now: now) { XCTFail("the switch is off: nothing is read"); return page.input }, page.name)
        }
        XCTAssertEqual(book.counted, 0)
    }

    /// Off: the paper of every kind and of the joined window, given the screen's value the way the canvas gives it
    /// (`withRelief`'s `paperRelief`), is byte for byte the default's (1.7's: `ReliefDefaultPixelsTests`, the frozen paper tests);
    /// on, it is another picture.
    func testOffThePaperIsByteForByteTodays() throws {
        for page in try shown() {
            for zoom: CGFloat in [0.5, 1] {
                let what = "\(page.name) at \(zoom)"
                let plain = paper(page.content, span: page.span, zoom: zoom)
                let off = paper(page.content, span: page.span, zoom: zoom)
                let asked = off.displayRequestCount
                off.relief = canvas(offBook().style(now: now) { page.input }).paperRelief
                XCTAssertEqual(off.displayRequestCount, asked, "\(what): off asks for no other drawing")
                let on = paper(page.content, span: page.span, zoom: zoom)
                on.relief = canvas(onBook().style(now: now) { page.input }).paperRelief
                let picture = try render(plain)
                XCTAssertFalse(picture.isEmpty)
                XCTAssertEqual(differences(picture, try render(off)), 0, "\(what): off")
                XCTAssertGreaterThan(differences(picture, try render(on)), 0, "\(what): on is drawn")
            }
        }
    }

    /// Off: the band given the screen's value (`inRelief`) is byte for byte the default's; on (in the app's window), another picture.
    func testOffTheBandIsByteForByteTodays() throws {
        let input = try XCTUnwrap(try shown().first { $0.name == "week" }).input
        for (zoom, width) in [(CGFloat(0.5), CGFloat(700)), (1, 1_000)] {
            let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: width)
            let size = CGSize(width: width, height: 90)
            let view = AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in })
            let plain = try renderBand(view, size: size)
            XCTAssertNil(view.inRelief(offBook().style(now: now) { input }).relief)
            XCTAssertEqual(differences(plain, try renderBand(view.inRelief(offBook().style(now: now) { input }), size: size)), 0, "off at \(zoom)")
            guard hasScene else { continue }
            XCTAssertGreaterThan(differences(plain, try renderBand(view.inRelief(onBook().style(now: now) { input }), size: size)), 0, "on at \(zoom)")
        }
    }

    /// Off: the heading of every kind given the screen's value (`inRelief`) is byte for byte the default's; on, another picture (the
    /// month's weekday row keeps the system's grey).
    func testOffTheHeadingIsByteForByteTodays() throws {
        for page in try shown() {
            for width: CGFloat in [700, 1_000] {
                let what = "\(page.name) at \(width)"
                let viewport = PaperViewport(offsetX: 0, zoom: width / page.content.size.width, width: width)
                let view = StickyHeaderView(paper: page.content, now: now, viewport: viewport, span: page.span, onDayTap: { _ in }, onMonthTap: { _ in })
                // `ImageRenderer`'s first pictures can be a few pixels apart (`ReliefDefaultPixelsTests`).
                for _ in 0..<3 { _ = try render(view, width: width) }
                let plain = try render(view, width: width)
                XCTAssertEqual(differences(plain, try render(view.inRelief(offBook().style(now: now) { page.input }), width: width)), 0, "\(what): off")
                guard page.name != "month" else { continue }
                XCTAssertGreaterThan(differences(plain, try render(view.inRelief(onBook().style(now: now) { page.input }), width: width)), 0, "\(what): on")
            }
        }
    }

    /// The canvas's desk too: off, #ecebe6 in dark mode as before (`InkCanvasContainerView.deskColor`).
    func testOffTheDeskIsTodays() throws {
        let input = try XCTUnwrap(try shown().first).input
        XCTAssertEqual(ReliefLift.deskColor(offBook().style(now: now) { input }), InkCanvasContainerView.deskColor)
        XCTAssertNotEqual(ReliefLift.deskColor(onBook().style(now: now) { input }), InkCanvasContainerView.deskColor)
    }

    // MARK: - The screen gives the value, once, to all three

    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func code(_ relative: String) throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func count(_ needle: String, in code: String) -> Int {
        code.components(separatedBy: needle).count - 1
    }

    /// The paper (both canvases), the band and the heading take `reliefStyle(joined:)` and nothing else; the screen makes no
    /// `ReliefStyle` of its own and sets no `relief` elsewhere, so the switch reaches all three or none.
    func testTheScreenGivesTheOneValueToThePaperTheBandAndTheHeading() throws {
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("paperRelief: reliefStyle(joined: joined),", in: screen), 1)
        XCTAssertEqual(Self.count("paperRelief", in: screen), 1)
        XCTAssertEqual(Self.count(".inRelief(reliefStyle(joined: paths.path != .onePage))", in: screen), 2, "the heading and the band")
        XCTAssertEqual(Self.count(".inRelief(", in: screen), 2)
        XCTAssertEqual(Self.count("StateObject private var reliefPaper = ReliefPaperBook()", in: screen), 1, "the setting and the system's settings")
        XCTAssertEqual(Self.count("private func reliefStyle(joined: Bool) -> ReliefStyle? { reliefPaper.style(now: now) {", in: screen), 1)
        XCTAssertEqual(Self.count("ReliefStyle(", in: screen), 0)
        XCTAssertEqual(Self.count("relief: ", in: screen), 0)
    }

    /// Nothing that draws, that answers a tap or that shows a card reads the setting: the screen reads it for the building ahead
    /// only, the value's maker for the relief, the settings for the switch.
    func testOnlyTheValuesMakerTheSettingsAndTheBuildingAheadReadTheSetting() throws {
        let root = Self.repository.appendingPathComponent("Sources/TegakiCalendar")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)).compactMap { $0 as? URL }
            .filter { $0.pathExtension == "swift" }
        var readers: [String: Int] = [:]
        for file in files {
            let code = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: file, encoding: .utf8)))
            let count = Self.count("ReliefChoice.", in: code)
            if count > 0 { readers[file.lastPathComponent] = count }
        }
        XCTAssertEqual(Set(readers.keys), ["CalendarRootScreen.swift", "ReliefStyleGlue.swift", "ReliefSettingsSection.swift"])
        XCTAssertEqual(readers["CalendarRootScreen.swift"], 1)
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("guard ReliefChoice.buildsFacesAhead, !reliefToolTakesFingers else { return } let began =", in: screen), 1, "the only one: a tap candidate")
    }

    // MARK: - Off: the cards open

    /// The setting off: nothing is built ahead, and a tap's card opens all the same, its face made then.
    func testOffACardOpensAndNothingIsBuiltAhead() {
        keepingTheSetting()
        ReliefChoice.set(true)
        XCTAssertTrue(ReliefChoice.buildsFacesAhead)
        ReliefChoice.set(false)
        XCTAssertFalse(ReliefChoice.buildsFacesAhead)
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [timed("a", wednesday, 10, 12)], inkBottoms: [:], now: now))
        let box = layout.timedBoxes[0]
        let point = CGPoint(x: box.frame.midX, y: box.frame.midY)
        let hit = EventDragController.eventHit(target: CalendarRootScreen.tapTarget(layout: layout, point: point, zoom: 1, smallScreen: false,
                                                                                   allowFinger: false, currentMonth: 10), layout: layout, point: point)
        XCTAssertEqual(ReliefTap.target(layout: layout, point: point, zoom: 1, smallScreen: false, allowFinger: false, currentMonth: 10,
                                        event: hit, placed: [], days: .none, selecting: false, recency: .calm), .event("a"))
        let card = FlipCardController()
        XCTAssertTrue(card.open(ReliefCardOpening(subject: .event("a"), source: .box, from: nil)))
        XCTAssertTrue(card.isShown)
        XCTAssertEqual(card.facesMade, 1)
    }

    // MARK: - On: the levels

    func testTheMonthsLevelsAreTheDaysScoresAndADayWithoutContentsIsFlat() {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now))
        let events = [timed("a", wednesday, 10, 12), timed("b", wednesday, 13, 14), allDay("trip", T.day(2026, 10, 20), days: 2)]
        let page = T.page(layout.pageId, [T.stroke(1, cell: .day(wednesday)), T.stroke(2, cell: .day(T.day(2026, 10, 14)))])
        let week = T.page("w-2026-10-05", [T.stroke(3, cell: .grid, x: 64 + 2.5 * PaperSpec.weekColumnWidth, y: 900)])
        var table = ReliefDayTable()
        table.update(week)
        let input = ReliefPaperInput(kind: .month, layouts: [layout], ink: [page], events: ["": events], table: table, weekStart: .monday)
        let style = ReliefStyleMaker.levels(input)
        XCTAssertEqual(style.dayLevels[wednesday], .three, "2 events (1) + the month's line (1) + the week's line (1) = 3")
        XCTAssertEqual(style.dayLevels[T.day(2026, 10, 14)], .two, "a line: 1")
        XCTAssertEqual(style.dayLevels[T.day(2026, 10, 20)], .one, "an all-day event: 0.5")
        XCTAssertEqual(style.dayLevels[T.day(2026, 10, 21)], .one, "its second day")
        XCTAssertEqual(Set(style.dayLevels.keys), [wednesday, T.day(2026, 10, 14), T.day(2026, 10, 20), T.day(2026, 10, 21)])
        XCTAssertTrue(style.eventRelief.isEmpty)
        XCTAssertTrue(style.yearSummaries.isEmpty)
        var before = input
        before.table = nil
        XCTAssertEqual(ReliefStyleMaker.levels(before).dayLevels[wednesday], .two, "before the index is built the week's line is not counted (RF-45)")
    }

    /// The year: its all-day events are counted with the timed ones of the notes (each once), which give the grains.
    func testTheYearCountsItsTimedEvents() {
        let layout = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        var notes = ReliefEventNotes()
        for (n, color) in ["#111111", "#222222", "#333333", "#444444"].enumerated() {
            notes.addTimed(id: "t\(n)", start: at(wednesday, 9 + n), end: at(wednesday, 10 + n), colorHex: color, ownScore: 0)
        }
        let trip = allDay("trip", T.day(2025, 12, 30), days: 4), late = allDay("late", T.day(2026, 12, 31), days: 3)
        let page = T.page(layout.pageId, [T.stroke(1, cell: .yearDay(month: 3, day: 5))])
        var table = ReliefDayTable()
        table.update(T.page("d-2026-05-09", [T.stroke(2, cell: .grid)]))
        let input = ReliefPaperInput(kind: .year, layouts: [layout], ink: [page], events: ["": [trip, late]], table: table, weekStart: .monday, notes: notes)
        let style = ReliefStyleMaker.levels(input)
        XCTAssertEqual(style.yearSummaries, [wednesday: YearDaySummary(count: 4, colors: ["#111111", "#222222", "#333333"])])
        XCTAssertEqual(style.dayLevels[wednesday], .two, "4 timed events: 2")
        var both = input
        both.events = ["": [trip, late] + (0..<4).map { timed("t\($0)", wednesday, 9 + $0, 10 + $0) }]
        XCTAssertEqual(ReliefStyleMaker.levels(both), style, "the screenshot procedure's year holds the timed events too: counted once")
        XCTAssertEqual(Set(style.dayLevels.keys), [T.day(2026, 1, 1), T.day(2026, 1, 2), T.day(2026, 3, 5), T.day(2026, 5, 9), wednesday, T.day(2026, 12, 31)])
        XCTAssertEqual(input.days.count, 365)
    }

    /// A day's card opened on the year page reads that day's events, the timed ones too (the page's own are the all-day ones), and
    /// 「編集」 on one of them finds it until the page is read again; the screen gives the card that reading on the year page only.
    func testADaysCardOnTheYearPageReadsItsTimedEvents() throws {
        let model = EventStoreModel(defaults: try scratch(), screenshot: true, demoBook: DemoEventBook(events: [timed("t", wednesday, 9, 10), allDay("a", wednesday, days: 1), timed("u", wednesday.adding(days: 1), 9, 10)]))
        model.load(kind: .month, focus: T.day(2026, 1, 7), weekStart: .monday)
        XCTAssertEqual(Set(model.eventsForCard(on: wednesday).map(\.id)), ["t", "a"])
        XCTAssertEqual(Set(model.eventsForCard(on: wednesday).map(\.id)), ["t", "a"])
        XCTAssertEqual(model.cardReadings, 1, "the calendar is asked once for the day")
        XCTAssertEqual(Set(model.eventsForCard(from: wednesday.adding(days: -2), to: wednesday.adding(days: 5)).map(\.id)), ["t", "a", "u"])
        XCTAssertEqual(model.eventsForCard(on: wednesday.adding(days: 1)).map(\.id), ["u"])
        XCTAssertEqual(model.cardReadings, 2, "a day of the week that was read is taken from it")
        XCTAssertEqual(model.layoutEvent(id: "u", among: [])?.id, "u", "「編集」 finds it")
        model.reload()
        _ = model.eventsForCard(on: wednesday)
        XCTAssertEqual(model.cardReadings, 3, "the page was read again: so are the cards' days")
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("if let day = reliefYearDay(of: subject) { return model.eventsForCard(on: day) }", in: screen), 1)
        XCTAssertEqual(Self.count("private func reliefYearDay(of subject: ReliefCardSubject?) -> DayKey? { guard kind == .year else { return nil }", in: screen), 1)
        XCTAssertEqual(Self.count("guard let detail = model.detail(forEventId: eventId, among: paths.windowEvents) else { return }", in: screen), 1, "the edit's lookup is 1.7's")
        let store = try Self.code("Sources/TegakiCalendar/Calendar/EventStoreModel.swift")
        XCTAssertEqual(Self.count("layoutEvent(id: id) ?? others.first { $0.id == id } ?? cardEvents.values.lazy.compactMap { $0.first { $0.id == id } }.first", in: store), 1)
        XCTAssertEqual(Self.count("func reload() { cardEvents = [:]", in: store), 1, "nothing of an earlier reading is found")
        // What a card reads beside the page leaves the paper's levels as they are.
        XCTAssertEqual(Self.count("let read = events(from: start, to: end, allDayOnly: false, noting: false)", in: store), 1)
        XCTAssertEqual(Self.count("keepingEarlier: true, noting: noting)", in: store), 1)
        XCTAssertEqual(Self.count("if noting { reliefNotes.merge(notes) }", in: try Self.code("Sources/TegakiCalendar/Calendar/EventKitService.swift")), 1)
        XCTAssertEqual(Self.count("DayAccessibility.contents(of: days, events: ReliefPaperInput.countedEvents(events, kind: kind)", in: screen), 1, "spoken once each")
    }

    /// The days' scores, whichever way they are counted, are `DayContents`' counts of each day, one by one: events over midnight, of no length, of
    /// several days, before and after the days asked; lines and items of every kind of page, of both week forms.
    func testTheDaysScoresAreTheContentsOfEachDay() {
        var seed: UInt64 = 18
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        let first = T.day(2027, 2, 20), days = (0..<28).map { first.adding(days: $0) }
        var events: [LayoutEvent] = []
        for n in 0..<120 {
            let day = first.adding(days: random(40) - 6)
            if n % 3 == 0 {
                events.append(allDay("a\(n)", day, days: 1 + random(5)))
            } else {
                let start = at(day, random(24), random(2) * 30)
                events.append(LayoutEvent(id: "t\(n)", title: "t", allDay: false, start: start, end: start.addingTimeInterval(Double([0, 1_800, 7_200, 50_400, 100_800][random(5)])),
                                          colorHex: "#2563eb", calendarId: "c"))
            }
        }
        var pages = T.pages
        var more = T.page("w-2027-03-08", (0..<20).map { T.stroke(100 + $0, cell: random(4) == 0 ? .extra : .grid, x: CGFloat(random(1_400)), y: 200) })
        for n in 0..<8 { T.paste(&more, 20 + n, day: n == 7 ? nil : first.adding(days: random(28)).description, kind: [.photo, .pdf, .text][n % 3]) }
        pages += [more, T.page("d-2027-02-22", [T.stroke(130, cell: .grid)]), T.page("da-2027-02-23", [T.stroke(131, cell: CardPageKey.bandDayCell)]),
                  T.page("m1-2027-02", (0..<12).map { T.stroke(140 + $0, cell: .day(first.adding(days: random(12)))) }),
                  T.page("ec-" + String(repeating: "b", count: 32), [T.stroke(160, cell: CardPageKey.eventNoteCell(T.day(2027, 3, 4)))])]
        for weekStart in [WeekStart.monday, .sunday] {
            for split in [0, 4, pages.count] {
                let open = Array(pages.prefix(split)), table = ReliefDayTable(reading: Array(pages.dropFirst(split)))
                let scores = ReliefDayScores.dayScores(days: days, events: events, openPages: open, table: table, weekStart: weekStart)
                XCTAssertEqual(scores.count, days.count)
                for day in days {
                    let contents = DayContents.make(day: day.description, events: events, pages: open.filter { InkGather.isCurrentForm(pageId: $0.pageId, weekStart: weekStart) })
                    let other = table.day(day, weekStart: weekStart)
                    XCTAssertEqual(scores[day], DayScore(events: contents.timedEvents + contents.allDayEvents, inkPlaces: contents.inkPageIds.count + other.inkPageIds.count,
                                                         items: contents.photos + contents.pdfs + contents.labels + other.items), "\(day) \(weekStart) \(split) open")
                }
            }
        }
    }

    /// The levels counted again after a change are those of a first count, whatever changed (a line, an erased line, an item, a page of
    /// the window that opens or closes, the events, the other pages' table, the week start), on every kind of page; only the pages
    /// that changed are read again.
    func testTheLevelsCountedAgainAreThoseOfAFirstCount() {
        var seed: UInt64 = 183
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        let first = T.day(2027, 3, 1)
        for kind in [PageKind.month, .week, .day, .year] {
            var events = (0..<30).map { timed("t\($0)", first.adding(days: random(28)), 8 + random(9), 18) } + [allDay("trip", first.adding(days: 3), days: 4)]
            var weekStart = WeekStart.monday
            var table: ReliefDayTable? = nil
            var notes = ReliefEventNotes()
            func layouts() -> [any PageLayout] {
                switch kind {
                case .month: return (2...4).map { MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2027, month: $0), events: events, inkBottoms: [:], now: now)) }
                case .week: return (0..<3).map { WeekLayoutEngine.layout(WeekLayoutInput(focus: first.adding(days: 7 * $0), events: events, inkBottoms: [:], now: now, weekStart: weekStart)) }
                case .day: return (0..<3).map { DayLayoutEngine.layout(DayLayoutInput(day: first.adding(days: $0), events: events, inkBottoms: [:], now: now)) }
                case .year: return [YearLayoutEngine.layout(YearLayoutInput(year: 2027, events: events, inkBottoms: [:], now: now))]
                }
            }
            var ink = layouts().map { T.page($0.pageId, []) }
            var reads = ReliefReads()
            for turn in 0..<120 {
                let before = ink, n = random(ink.count)
                switch random(9) {
                case 0...3:
                    let day = first.adding(days: random(28))
                    let cell: CellKey = kind == .month ? .day(day) : kind == .year ? .yearDay(month: day.month, day: day.day) : random(5) == 0 ? .extra : .grid
                    ink[n].add(T.stroke(1_000 + turn, cell: cell, x: CGFloat(random(1_400)), y: CGFloat(random(1_800))))
                case 4:
                    if let id = ink[n].strokes.keys.sorted().first(where: { ink[n].isLive($0) }) { ink[n].remove(ids: [id], at: 1_800_000_100_000) }
                case 5: T.paste(&ink[n], 5_000 + turn, day: first.adding(days: random(28)).description, kind: [.photo, .pdf, .text][random(3)])
                case 6:
                    events[random(30)] = timed("t\(random(30))x\(turn)", first.adding(days: random(28)), 7, 9)
                    notes.addTimed(id: "n\(turn)", start: at(first.adding(days: random(300)), 9), end: at(first.adding(days: random(300)), 10), colorHex: "#111111", ownScore: 0)
                case 7:
                    var next = table ?? ReliefDayTable()
                    let day = first.adding(days: random(28))
                    next.update(T.page("d-" + day.description, random(3) == 0 ? [] : [T.stroke(9_000 + turn, cell: .grid)]))
                    table = next
                default:
                    if kind == .week { weekStart = weekStart == .monday ? .sunday : .monday }
                    if ink.count > 1, random(2) == 0 { ink.removeLast() }
                }
                let input = ReliefPaperInput(kind: kind, layouts: layouts(), ink: ink, events: ["": events], table: table, weekStart: weekStart, notes: notes)
                let read = reads.pagesRead
                XCTAssertEqual(ReliefStyleMaker.levels(input, &reads), ReliefStyleMaker.levels(input), "\(kind) \(turn)")
                let changed = ink.filter { page in !before.contains(page) }.count
                XCTAssertEqual(reads.pagesRead - read, turn == 0 ? ink.count : changed, "\(kind) \(turn): only the page that changed is read")
                guard kind == .month || kind == .year else { continue }
                // What the paper shows as a slab is what a finger finds.
                let drawn = ReliefDayMap(drawn: ReliefStyleMaker.levels(input))
                let yearTimed = kind == .year ? notes.yearTimed() : [:]
                let asked = ReliefDayMap.every(events: input.distinctEvents, pages: ink, table: table, weekStart: weekStart)
                for day in input.days { XCTAssertEqual(drawn.hasContents(day), asked.hasContents(day) || yearTimed[day] != nil, "\(kind) \(turn) \(day)") }
            }
        }
    }

    /// The switch off lets go of what was read; the days a finger asks about are the drawn slabs' while it is on.
    func testOffKeepsNothingOfWhatWasRead() throws {
        var on = true
        let book = ReliefPaperBook(isOn: { on }, display: { ReliefDisplaySettings() }, center: NotificationCenter())
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now))
        let page = T.page(layout.pageId, [T.stroke(1, cell: .day(wednesday))])
        let input = ReliefPaperInput(kind: .month, layouts: [layout], ink: [page], events: ["": []], table: nil, weekStart: .monday)
        XCTAssertNotNil(book.style(now: now) { input })
        XCTAssertEqual(book.reads.pages.keys.sorted(), [layout.pageId])
        on = false
        XCTAssertNil(book.style(now: now) { input })
        XCTAssertTrue(book.reads.pages.isEmpty)
        let screen = try Self.code("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")
        XCTAssertEqual(Self.count("if let drawn = reliefStyle(joined: joined) { return ReliefDayMap(drawn: drawn) }", in: screen), 1)
    }

    /// The week: an event's slab takes its own facts, the items and the lines near one of its boxes, and its card's margin; over
    /// midnight it has two boxes and the higher one counts. An event of two pages of the window is one event of its day.
    func testTheWeeksEventsTakeTheHigherOfTheirBoxesAndTheWindowCountsAnEventOnce() {
        let sunday = T.day(2026, 10, 11)
        let night = LayoutEvent(id: "night", title: "n", allDay: false, start: at(sunday, 22), end: at(sunday.adding(days: 1), 2),
                                colorHex: "#2563eb", calendarId: "c")
        let plain = timed("plain", wednesday, 10, 12), memo = timed("memo", wednesday, 14, 15), margin = timed("margin", wednesday, 16, 17)
        let events = [night, plain, memo, margin]
        let left = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: events, inkBottoms: [:], now: now))
        let right = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday.adding(days: 7), events: events, inkBottoms: [:], now: now))
        XCTAssertEqual([left, right].map { $0.timedBoxes.filter { $0.eventId == "night" }.count }, [1, 1], "a box on each page")
        let box = right.timedBoxes.first { $0.eventId == "night" }!
        let ink = [T.page(left.pageId, []), T.page(right.pageId, [T.stroke(1, cell: .grid, x: box.frame.midX, y: box.frame.midY)])]
        let card = "ec-" + String(repeating: "a", count: 32)
        var table = ReliefDayTable()
        table.update(T.page(card, [T.stroke(2, cell: CardPageKey.eventNoteCell(wednesday))]))
        func style(_ layouts: [any PageLayout], _ ink: [InkPage], table: ReliefDayTable? = nil) -> ReliefStyle {
            ReliefStyleMaker.levels(ReliefPaperInput(kind: .week, layouts: layouts, ink: ink, events: ["a": events, "b": events], table: table, weekStart: .monday, own: { ids in
                XCTAssertEqual(ids, ["margin", "memo", "night", "plain"])
                return ["memo": ReliefOwnFacts(score: EventScore(memoLength: 400, hasCoordinates: true), cardPageId: nil),
                        "margin": ReliefOwnFacts(score: EventScore(), cardPageId: card)]
            }))
        }
        let joined = style([left, right], ink)
        XCTAssertEqual(joined.eventRelief["night"]?.level, .two, "the line is near its second box only")
        XCTAssertEqual(style([right, left], ink.reversed()).eventRelief["night"]?.level, .two, "in the other order too")
        XCTAssertEqual(joined.eventRelief["plain"]?.level, .one, "at least one level")
        XCTAssertEqual(joined.eventRelief["memo"]?.level, .three, "a memo (1), a long one (1), a place (1)")
        XCTAssertEqual(joined.eventRelief["margin"]?.level, .one)
        XCTAssertEqual(joined.dayLevels[sunday], .one, "one event, 0.5 (twice in the window)")
        XCTAssertEqual(joined.dayLevels[wednesday], .two, "3 events, 1.5")
        XCTAssertEqual(style([left, right], ink, table: table).eventRelief["margin"]?.level, .two, "its card's margin holds a line")
    }

    // MARK: - The time and the system's settings

    /// The time is on the week and the day only, and only while today is on the paper: no other page is drawn again every minute.
    func testTheTimeIsOnTheWeekAndTheDayOfTodayOnly() throws {
        for page in try shown() {
            let style = try XCTUnwrap(onBook().style(now: now) { page.input })
            XCTAssertEqual(style.now, page.input.kind == .week || page.input.kind == .day ? now : nil, page.name)
            XCTAssertNil(onBook().style(now: now.addingTimeInterval(40 * 86_400)) { page.input }?.now, "\(page.name) without today")
        }
    }

    func testTheLevelsAreCountedAgainOnlyWhenSomethingChanged() throws {
        let book = onBook()
        let page = try XCTUnwrap(try shown().first { $0.name == "week" })
        var input = page.input
        let first = book.style(now: now) { input }
        XCTAssertEqual(book.counted, 1)
        for minute in 1...5 {
            let style = book.style(now: now.addingTimeInterval(TimeInterval(minute * 60))) { input }
            XCTAssertEqual(style?.dayLevels, first?.dayLevels)
            XCTAssertEqual(style?.now, now.addingTimeInterval(TimeInterval(minute * 60)))
        }
        XCTAssertEqual(book.counted, 1, "the minute's turn counts nothing")
        input.ink = [T.page(input.layouts[0].pageId, [T.stroke(1, cell: .grid, x: 100, y: 900)])]
        XCTAssertNotEqual(book.style(now: now) { input }?.dayLevels, first?.dayLevels)
        XCTAssertEqual(book.counted, 2, "a line does")
        input.table = ReliefDayTable()
        _ = book.style(now: now) { input }
        XCTAssertEqual(book.counted, 3, "the index too")
        input.weekStart = .sunday
        _ = book.style(now: now) { input }
        XCTAssertEqual(book.counted, 4)
    }

    /// The display settings reach the value, and the screen is told when they, the switch or the day index change; off, only the
    /// switch tells it.
    func testTheValueFollowsTheSystemsDisplaySettings() async throws {
        let input = try XCTUnwrap(try shown().first).input
        let center = NotificationCenter()
        var display = ReliefDisplaySettings(), on = true
        let book = ReliefPaperBook(isOn: { on }, display: { display }, center: center)
        var told = 0
        let watch = book.objectWillChange.sink { told += 1 }
        defer { watch.cancel() }
        func settle() async { for _ in 0..<12 { await Task.yield() } }
        XCTAssertEqual(book.style(now: now) { input }?.increasedContrast, false)
        display.increasedContrast = true
        center.post(name: UIAccessibility.darkerSystemColorsStatusDidChangeNotification, object: nil)
        await settle()
        XCTAssertEqual(told, 1)
        XCTAssertEqual(book.style(now: now) { input }?.increasedContrast, true)
        display.reduceTransparency = true
        center.post(name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil)
        await settle()
        XCTAssertEqual(told, 2)
        XCTAssertEqual(book.style(now: now) { input }?.reduceTransparency, true)
        center.post(name: ReliefDayIndex.didChange, object: nil)
        center.post(name: ReliefDayIndex.didChange, object: nil)
        await settle()
        XCTAssertEqual(told, 3, "twice in one turn: once")
        book.pageWritten()
        await settle()
        XCTAssertEqual(told, 4)
        XCTAssertEqual(book.counted, 1, "the display settings count nothing")

        on = false
        center.post(name: ReliefDayIndex.didChange, object: nil)
        center.post(name: UIAccessibility.darkerSystemColorsStatusDidChangeNotification, object: nil)
        book.pageWritten()
        await settle()
        XCTAssertEqual(told, 4, "off: the screen is not drawn again for the relief")
        center.post(name: ReliefChoice.didChange, object: nil)
        await settle()
        XCTAssertEqual(told, 5, "the switch itself is told")
        XCTAssertNil(book.style(now: now) { input })
    }

    // MARK: - The settings' rows

    func testTheRowsAreTheLastOfTheInputSectionsAboveThePages() throws {
        let screen = try Self.code("Sources/TegakiCalendar/Views/SettingsScreen.swift")
        XCTAssertEqual(Self.count("ReliefSettingsSection(onBandRestore: onBandRestore) } private var pageSection: some View {", in: screen), 1)
        XCTAssertEqual(Self.count("ReliefSettingsSection(", in: screen), 1)
        XCTAssertEqual(ReliefSettingsSection.identifier, "settings.relief")
        // §3.11: the row is there only where the page behind the settings has such handwriting (`CalendarRootScreen.bandRestoreAsk`).
        let section = try Self.code("Sources/TegakiCalendar/Views/ReliefSettingsSection.swift")
        XCTAssertEqual(Self.count("if let onBandRestore { Section { Button(Self.bandRestoreTitle, action: onBandRestore)", in: section), 1)
        XCTAssertEqual(Self.count("Self.bandRestoreTitle", in: section), 1)
        XCTAssertNil(ReliefSettingsSection().onBandRestore)
    }

    func testTheWordsSayWhatTheContractAsks() throws {
        try XCTSkipUnless(ReliefShotsTests.hasWords, "a runner without the app's words")
        for (key, needles) in [("relief.header", ["表示"]), ("relief.title", ["立体のマス"]), ("relief.footer", ["オフにすると", "端末ごと"]),
                               ("relief.bandRestore.title", ["以前の終日欄の手書きを戻す"]),
                               ("relief.bandRestore.text", ["もう 1 台も 1.8 にしてから押してください"])] {
            let words = L.text(key, in: .ja)
            for needle in needles { XCTAssertTrue(words.contains(needle), "\(key): \(words)") }
            XCTAssertFalse(L.text(key, in: .en).isEmpty)
        }
    }

    // MARK: - Pictures

    private func canvas(_ style: ReliefStyle?) -> InkCanvasView {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: now))
        let view = InkCanvasView(layout: layout, paper: .week(WeekPaperContent(layout: layout)), tool: .ink(InkPresets.defaultPen), allowFinger: false,
                                 page: .constant(InkPage.empty(pageId: layout.pageId)), initialScrollY: 0, onTap: { _, _ in },
                                 onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0)
        return view.withRelief(ReliefCanvasWiring(paperRelief: style, slabAt: { _, _ in nil }, liftMode: .off, onLift: { _ in },
                                                  target: { _, _ in .paper }, open: { _ in false }))
    }

    private func paper(_ content: PaperContent, span: PaperSpan?, zoom: CGFloat) -> PaperView {
        let view = PaperView(content: content)
        view.span = span
        view.contentScaleFactor = 1
        let size = span?.size ?? content.size
        view.show(visible: CGRect(x: 0, y: 600 * zoom, width: 900, height: 700), zoom: zoom,
                  contentSize: CGSize(width: size.width * zoom, height: size.height * zoom))
        return view
    }

    private var hasScene: Bool {
        UIApplication.shared.connectedScenes.contains { $0 is UIWindowScene }
    }

    private func bytes(_ cg: CGImage) -> [UInt8] {
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        }
        return bytes
    }

    /// The pixels that differ (another size: all of them), so a failure does not print the bytes.
    private func differences(_ a: [UInt8], _ b: [UInt8]) -> Int {
        guard a.count == b.count else { return max(a.count, b.count) / 4 }
        return stride(from: 0, to: a.count, by: 4).reduce(into: 0) { count, i in
            if a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2] || a[i + 3] != b[i + 3] { count += 1 }
        }
    }

    private var format: UIGraphicsImageRendererFormat {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        return format
    }

    private func render(_ view: PaperView) throws -> [UInt8] {
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in view.draw(view.bounds) }
        return bytes(try XCTUnwrap(image.cgImage))
    }

    private func render<V: View>(_ view: V, width: CGFloat) throws -> [UInt8] {
        let renderer = ImageRenderer(content: view.frame(width: width))
        renderer.scale = 1
        return bytes(try XCTUnwrap(renderer.cgImage, "ImageRenderer gave no picture"))
    }

    /// In a window of the app's scene (the band holds a `ScrollView`; its automatic edge effect hidden, as
    /// `ReliefDefaultPixelsTests`); `ImageRenderer` where there is no scene (the Catalyst runner).
    private func renderBand<V: View>(_ view: V, size: CGSize) throws -> [UInt8] {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            return try render(view.frame(height: size.height), width: size.width)
        }
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        let host = UIHostingController(rootView: view.frame(width: size.width, height: size.height, alignment: .topLeading).ignoresSafeArea())
        host.safeAreaRegions = []
        host.view.backgroundColor = .white
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        host.view.frame = window.bounds
        for _ in 0..<2 {
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            hideScrollEdgeEffects(host.view)
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        }
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
        return bytes(try XCTUnwrap(image.cgImage))
    }

    private func hideScrollEdgeEffects(_ root: UIView) {
        guard #available(iOS 26.0, *) else { return }
        var views: [UIView] = [root]
        while let view = views.popLast() {
            views.append(contentsOf: view.subviews)
            guard let scroll = view as? UIScrollView else { continue }
            for effect in [scroll.topEdgeEffect, scroll.leftEdgeEffect, scroll.bottomEdgeEffect, scroll.rightEdgeEffect]
            where effect.style === UIScrollEdgeEffect.Style.automatic {
                effect.isHidden = true
            }
        }
        root.layoutIfNeeded()
    }
}
