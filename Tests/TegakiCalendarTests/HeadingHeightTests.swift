import Holidays
import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (0r-119): the paper's zoom follows the height the heading leaves it (`ZoomPolicy.fitAll`), and the heading's form follows the zoom.
/// A form that is lower at a smaller zoom gives the paper the height back that brings the taller form again, for ever: up to 1.7 an
/// iPhone's joined days hung there (62 to 89 pt from 100 pt of column on, 52 below it). So the heading has one height at every zoom, in every
/// language, joined and with the relief; the plain heading of one page, 1.2.3's, only gets lower as the zoom grows, which settles (below
/// 0.11, narrower than any screen's week, pt-BR's weekday shrinks to nothing and its line with it).
@MainActor
final class HeadingHeightTests: XCTestCase {
    private var now: Date { DayKey(year: 2026, month: 11, day: 11).startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600) }

    private func day(_ day: DayKey) -> PaperContent {
        .day(DayPaperContent(layout: DayLayoutEngine.layout(DayLayoutInput(day: day, events: [], inkBottoms: [:], now: now))))
    }

    private func week(_ first: DayKey) -> PaperContent {
        .week(WeekPaperContent(layout: WeekLayoutEngine.layout(WeekLayoutInput(focus: first, events: [], inkBottoms: [:], now: now))))
    }

    private func month(_ month: Int) -> PaperContent {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: month), events: [], inkBottoms: [:], now: now))
        return .month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: [], chips: [], holidayNames: [:]))
    }

    private func year(_ year: Int) -> PaperContent {
        let layout = YearLayoutEngine.layout(YearLayoutInput(year: year, events: [], inkBottoms: [:], now: now))
        return .year(YearPaperContent(layout: layout, monthNames: (1...12).map { "\($0)月" }))
    }

    private func span(_ pages: [PaperContent]) throws -> PaperSpan {
        var lanes = AllDayBandLanes()
        let bands = lanes.bands(pages[0].kind, days: pages.flatMap { PaperSpan.days(of: $0) }, events: [], now: now, holidays: .japan)
        return try XCTUnwrap(PaperSpan(pages: pages, bands: bands, focus: 0))
    }

    func testTheHeadingIsAsTallAtEveryZoom() throws {
        let sets: [(String, [PaperContent])] = [
            ("days of two digits", [day(DayKey(year: 2026, month: 12, day: 28)), day(DayKey(year: 2026, month: 12, day: 30))]),
            ("a holiday", [day(DayKey(year: 2026, month: 11, day: 2)), day(DayKey(year: 2026, month: 11, day: 3))]),
            ("a long holiday", [day(DayKey(year: 2026, month: 2, day: 11)), day(DayKey(year: 2026, month: 2, day: 12))]),
            ("weeks", [week(DayKey(year: 2026, month: 11, day: 9)), week(DayKey(year: 2026, month: 11, day: 16))]),
            ("weeks with a holiday", [week(DayKey(year: 2026, month: 11, day: 16)), week(DayKey(year: 2026, month: 11, day: 23))]),
            ("months", [month(10), month(11)]), ("years", [year(2026), year(2027)]),
        ]
        // Where a form changes (`joinedDayFullPoints`, `joinedDayWeekdayPoints`; the week's 50 and 34 pt, the relief's 60), just under and on it.
        let day = PaperSpec.dayTimelineRight - PaperSpec.dayGutter, column = PaperSpec.weekColumnWidth
        let edges: [CGFloat] = [StickyHeaderView.joinedDayFullPoints / day, StickyHeaderView.joinedDayWeekdayPoints / day, StickyHeaderView.joinedWeekFullPoints / column,
                     StickyHeaderView.joinedWeekNumberPoints / column, ReliefHeading.smallSlab / column].flatMap { [$0 * 0.998, $0 * 1.002] }
        let steps: [CGFloat] = (0..<18).map { 0.05 * pow(1.2, CGFloat($0)) }
        let sweep = (edges + steps).sorted()
        // The joined weeks' weekday goes from over the number to beside it, a size at a time, between 40 and 49 pt with the relief.
        let weekdays: [CGFloat] = stride(from: 39.5, through: 49.5, by: 0.5).map { $0 / column }
        var measured = 0
        for (name, pages) in sets {
            for joined in [try span(pages), nil] {
                for relief in [nil, ReliefStyle()] as [ReliefStyle?] {
                    for language in UILanguage.allCases {
                        let zooms = (language == .ja || language == .ptBR ? sweep : edges).sorted() + (relief != nil && joined?.kind == .week ? weekdays : [])
                        let heights = zooms.map { zoom -> CGFloat in
                            let width = (pages[0].size.width * CGFloat(joined?.pages.count ?? 1) * zoom).rounded(.up)
                            let heading = StickyHeaderView(paper: pages[0], now: now, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), span: joined,
                                                           language: language, onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief)
                            measured += 1
                            return UIHostingController(rootView: heading.frame(width: width)).sizeThatFits(in: CGSize(width: width, height: 2000)).height
                        }
                        let what = "\(name), \(joined == nil ? "one page" : "joined"), \(relief == nil ? "plain" : "relief"), \(language.rawValue): \(heights)"
                        if joined == nil, relief == nil {
                            let shown = zip(zooms, heights).filter { $0.0 >= 0.11 }.map(\.1)
                            XCTAssertEqual(shown, shown.sorted(by: >), what)
                        } else {
                            XCTAssertEqual(Set(heights).count, 1, what)
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(measured, 3000)
    }
}
