import Layout
import XCTest
@testable import TegakiCalendar

// 1.9 「表示開始時刻」: the numbers (`StartHourOpening`) — where an hour is on a page, the rect that takes the paper there through 1.1.1's
// `ZoomPolicy.revealOffset`, 「今日」's lines, and where a changed choice goes.

/// The six paper areas the opening is checked on, with the device whose window of pages they hold.
struct StartHourArea {
    var name: String
    var deviceClass: SpanDeviceClass
    var orientation: SpanOrientation
    var size: CGSize

    var device: ScreenPaths.Device { ScreenPaths.Device(deviceClass: deviceClass, orientation: orientation) }

    static let phoneOnItsSide = StartHourArea(name: "iPhone landscape", deviceClass: .iPhone, orientation: .landscape, size: CGSize(width: 874, height: 205))
    static let six = [
        StartHourArea(name: "13 portrait", deviceClass: .iPad13, orientation: .portrait, size: CGSize(width: 1_032, height: 1_121)),
        StartHourArea(name: "13 landscape", deviceClass: .iPad13, orientation: .landscape, size: CGSize(width: 1_376, height: 777)),
        StartHourArea(name: "11 portrait", deviceClass: .iPad11, orientation: .portrait, size: CGSize(width: 834, height: 955)),
        StartHourArea(name: "11 landscape", deviceClass: .iPad11, orientation: .landscape, size: CGSize(width: 1_210, height: 600)),
        StartHourArea(name: "iPhone portrait", deviceClass: .iPhone, orientation: .portrait, size: CGSize(width: 402, height: 540)),
        phoneOnItsSide,
    ]
}

@MainActor
final class StartHourOpeningTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 11, day: 18)
    private let calendar = SessionTestBed.tokyo

    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        wednesday.startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3_600 + minute * 60))
    }

    private func week(_ focus: DayKey? = nil) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: focus ?? wednesday, events: [], inkBottoms: [:], now: at(10), calendar: calendar, freeMemo: true))
    }

    private func day(_ day: DayKey? = nil) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: day ?? wednesday, events: [], inkBottoms: [:], now: at(10), calendar: calendar))
    }

    private func monthAndYear() -> [any PageLayout] {
        [MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: [], inkBottoms: [:], now: at(10), calendar: calendar)),
         YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: at(10), calendar: calendar))]
    }

    func testAnHourIsItsLineOnTheWeekAndTheDayOnly() {
        for hour in 0...12 {
            XCTAssertEqual(StartHourOpening.y(hour, in: week()), CGFloat(hour) * 80)
            XCTAssertEqual(StartHourOpening.y(hour, in: day()), CGFloat(hour) * 100)
            for page in monthAndYear() { XCTAssertNil(StartHourOpening.y(hour, in: page), "\(page.kind)") }
        }
    }

    /// The paper is long enough: with the latest choice at the top there is paper down to the bottom of every screen at every zoom.
    func testThePaperReachesTheBottomOfTheScreenFromTheLatestHour() throws {
        for page in [week(), day()] as [any PageLayout] {
            let latest = try XCTUnwrap(StartHourOpening.y(12, in: page))
            for area in StartHourArea.six {
                let bounds = ZoomPolicy.bounds(page.kind, overview: ZoomPolicy.overviewSize(page), viewport: area.size)
                for zoom in [bounds.min, bounds.open, bounds.fit, bounds.max] {
                    XCTAssertGreaterThanOrEqual((page.size.height - latest) * zoom, area.size.height, "\(page.kind), \(area.name), zoom \(zoom)")
                }
            }
        }
    }

    /// The rect through 1.1.1's own reveal: the hour exactly at the top edge, the x where it was; also from far below.
    func testTheRectTakesThePaperToTheHourAndLeavesX() throws {
        for page in [week(), day()] as [any PageLayout] {
            for area in StartHourArea.six {
                let bounds = ZoomPolicy.bounds(page.kind, overview: ZoomPolicy.overviewSize(page), viewport: area.size)
                for zoom in [bounds.open, bounds.clamped(bounds.fit)] {
                    for hour in [0, 1, 6, 12] {
                        let y = try XCTUnwrap(StartHourOpening.y(hour, in: page))
                        let x = (page.size.width * zoom - area.size.width) / 2
                        let rect = StartHourOpening.rect(y: y, midX: page.size.width / 2, zoom: zoom)
                        XCTAssertEqual(rect.width, 0)
                        for from: CGFloat in [0, 3_000] {
                            let offset = ZoomPolicy.revealOffset(rect: rect, zoom: zoom, viewport: area.size, current: CGPoint(x: x, y: from))
                            XCTAssertEqual(offset.y, y * zoom, accuracy: 1e-6, "\(page.kind), \(area.name), \(hour):00 from \(from)")
                            XCTAssertEqual(offset.x, x, "\(page.kind), \(area.name): x stays")
                        }
                    }
                }
            }
        }
    }

    /// The screen's zoom is an estimate (the all-day row may take more height than it knew): 10 % off either way the page opens at most
    /// 8 pt early and under 1 pt late, so the hour's line is never cut off visibly.
    func testAnEstimateTenPercentOffIsNeverVisiblyLate() {
        let y: CGFloat = 480
        for area in StartHourArea.six {
            for real: CGFloat in [0.15, 0.5, 1, 2] {
                for off: CGFloat in [0.9, 0.95, 1, 1.05, 1.1] {
                    let rect = StartHourOpening.rect(y: y, midX: 100, zoom: real * off)
                    let late = ZoomPolicy.revealOffset(rect: rect, zoom: real, viewport: area.size, current: .zero).y - y * real
                    XCTAssertLessThan(late, 1, "\(area.name), zoom \(real), estimate × \(off)")
                    XCTAssertGreaterThan(late, -8, "\(area.name), zoom \(real), estimate × \(off)")
                }
            }
        }
        for zoom in [0, -1, CGFloat.nan, .infinity] {
            XCTAssertEqual(StartHourOpening.rect(y: y, midX: 100, zoom: zoom), CGRect(x: 100, y: y, width: 0, height: 10_000), "no zoom: no margin")
        }
    }

    /// 「今日」's lines: the hour from that hour on, before it an hour before now and never above 0:00; the first never below the now line.
    func testTodaysLines() throws {
        let rows: [(hour: Int, now: Date, top: CGFloat)] = [
            (6, at(15), 6), (6, at(6), 6), (6, at(5, 59), 4 + 59 / 60), (6, at(3), 2), (6, at(0, 30), 0), (0, at(0), 0), (0, at(23, 59), 0),
            (12, at(12), 12), (12, at(11, 30), 10.5), (12, at(23), 12),
        ]
        for (hour, now, top) in rows {
            for (page, unit) in [(week() as any PageLayout, CGFloat(80)), (day(), 100)] {
                let lines = try XCTUnwrap(StartHourOpening.todayLines(hour, in: page, now: now, calendar: calendar), "\(hour) at \(now)")
                XCTAssertEqual(lines.top, top * unit, accuracy: 1e-6, "\(page.kind), \(hour):00 at \(now)")
                XCTAssertEqual(lines.nowLine, CGFloat(TimedEventEngine.minutesOfDay(now, calendar: calendar)) / 60 * unit, accuracy: 1e-6)
            }
        }
        for hour in 0...12 {
            for minute in stride(from: 0, to: 24 * 60, by: 7) {
                let lines = try XCTUnwrap(StartHourOpening.todayLines(hour, in: day(), now: at(0, minute), calendar: calendar))
                XCTAssertLessThanOrEqual(lines.top, lines.nowLine, "\(hour):00 at minute \(minute)")
            }
        }
        XCTAssertNil(StartHourOpening.todayLines(6, in: week(wednesday.adding(days: 7)), now: at(15), calendar: calendar), "another week")
        XCTAssertNil(StartHourOpening.todayLines(6, in: day(wednesday.adding(days: 1)), now: at(15), calendar: calendar), "another day")
        for page in monthAndYear() { XCTAssertNil(StartHourOpening.todayLines(6, in: page, now: at(15), calendar: calendar)) }
    }

    /// 「今日」 on the one page that shows today, through 1.1.1's reveal. At the opening zoom: from the memo to the hour (or an hour before
    /// now), from above it nothing moves while the now line is in sight; x never. Zoomed in: today's column from an hour before now.
    func testTodayOnTheOnePage() throws {
        let area = CGSize(width: 834, height: 955)
        for page in [week(), day()] as [any PageLayout] {
            let unit: CGFloat = page.kind == .week ? 80 : 100
            let bounds = ZoomPolicy.bounds(page.kind, overview: ZoomPolicy.overviewSize(page), viewport: area)
            let zoom = bounds.open
            let x = (page.size.width * zoom - area.width) / 2
            func opened(_ now: Date, from y: CGFloat) throws -> CGPoint {
                let rect = try XCTUnwrap(StartHourOpening.todayRect(6, in: page, now: now, calendar: calendar, zoom: zoom, atOpening: true))
                return ZoomPolicy.revealOffset(rect: rect, zoom: zoom, viewport: area, current: CGPoint(x: x, y: y * zoom))
            }
            for (now, from, to) in [(at(15), CGFloat(30), CGFloat(6)), (at(15), 0, 0), (at(15), 6, 6), (at(3), 30, 2), (at(3), 6, 2), (at(3), 0, 0)] {
                let offset = try opened(now, from: from * unit)
                XCTAssertEqual(offset.y, to * unit * zoom, accuracy: 1e-6, "\(page.kind) at \(now) from \(from):00")
                XCTAssertEqual(offset.x, x, "\(page.kind): x stays")
            }
            let near = try XCTUnwrap(StartHourOpening.todayRect(6, in: page, now: at(15), calendar: calendar, zoom: 1.5, atOpening: false))
            XCTAssertEqual(near.minY, 14 * unit + 8 / 1.5, accuracy: 1e-6, "an hour before now, as the joined pages")
            let column = (page as? WeekPageLayout)?.columnFrame(2) ?? CGRect(origin: .zero, size: page.size)
            XCTAssertEqual(near.minX, column.minX)
            XCTAssertEqual(near.width, column.width)
        }
        XCTAssertNil(StartHourOpening.todayRect(6, in: week(wednesday.adding(days: 7)), now: at(15), calendar: calendar, zoom: 0.5, atOpening: true))
        for page in monthAndYear() {
            XCTAssertNil(StartHourOpening.todayRect(6, in: page, now: at(15), calendar: calendar, zoom: 0.5, atOpening: true))
        }
    }

    /// A changed choice: the hour at every zoom; back to 「自動」 where 1.8 opens such a page.
    func testWhereAChangedChoiceGoes() {
        let next = wednesday.adding(days: 7)
        func y(_ hour: Int?, _ page: any PageLayout, opening: Bool, capped: Bool = false) -> CGFloat? {
            StartHourOpening.changedY(hour, in: page, now: at(15), calendar: calendar, atOpening: opening, capped: capped)
        }
        for opening in [true, false] {
            XCTAssertEqual(y(6, week(), opening: opening), 480)
            XCTAssertEqual(y(0, day(), opening: opening, capped: true), 0)
            for page in monthAndYear() {
                XCTAssertNil(y(6, page, opening: opening))
                XCTAssertNil(y(nil, page, opening: opening))
            }
        }
        XCTAssertEqual(y(nil, week(), opening: true), 0)
        XCTAssertEqual(y(nil, day(next), opening: true), 0)
        XCTAssertEqual(y(nil, week(), opening: false), 14 * 80, "zoomed in on today's page: an hour before now")
        XCTAssertEqual(y(nil, day(next), opening: false), 7 * 100, "zoomed in on another page: 7:00")
        XCTAssertEqual(y(nil, week(), opening: true, capped: true), 14 * 80, "the iPhone on its side, today's page")
        XCTAssertEqual(y(nil, week(next), opening: true, capped: true), 0, "the iPhone on its side, another page")
    }
}
