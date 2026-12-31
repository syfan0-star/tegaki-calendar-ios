import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.13; int3): the heading and the all-day band with the relief on. The paper stays light in dark mode and
// the desk around it is dark, so their ground is the paper's only over the paper; the month's weekday row and its colours can be read
// in both looks. With the relief off the heading is today's (`ReliefDefaultPixelsTests`).

@MainActor
final class ReliefHeadingTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600) }

    // MARK: - Helpers

    private struct Picture {
        var width: Int
        var bytes: [UInt8]

        /// The pixel as 「#rrggbb」.
        func hex(_ x: Int, _ y: Int) -> String {
            let i = (y * width + x) * 4
            return String(format: "#%02x%02x%02x", bytes[i], bytes[i + 1], bytes[i + 2])
        }
    }

    private func picture<V: View>(_ view: V, width: CGFloat, dark: Bool, scale: CGFloat = 1) throws -> Picture {
        let renderer = ImageRenderer(content: view.frame(width: width).environment(\.colorScheme, dark ? .dark : .light))
        renderer.scale = scale
        let cg = try XCTUnwrap(renderer.cgImage, "ImageRenderer gave no picture")
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        let ctx = CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return Picture(width: cg.width, bytes: bytes)
    }

    private func week() -> PaperContent {
        .week(WeekPaperContent(layout: WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: now))))
    }

    private func month() throws -> PaperContent {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now))
        return try XCTUnwrap(PaperSpan.paperContent(of: layout))
    }

    private func span(_ pages: [PaperContent]) throws -> PaperSpan {
        var lanes = AllDayBandLanes()
        let bands = lanes.bands(pages[0].kind, days: pages.flatMap { PaperSpan.days(of: $0) }, events: [], now: now, holidays: .japan)
        return try XCTUnwrap(PaperSpan(pages: pages, bands: bands, focus: 0))
    }

    private func hex(_ color: UIColor, dark: Bool) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        color.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light)).getRed(&r, green: &g, blue: &b, alpha: nil)
        return String(format: "#%02x%02x%02x", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
    }

    // MARK: - The part of a strip that lies over the paper

    func testTheStripIsThePapersOnlyOverThePaper() throws {
        // The paper is narrower than the window and stands in its middle.
        let small = PaperViewport(offsetX: -150, zoom: 0.5, width: 1_000)
        let safe = EdgeInsets(top: 0, leading: 59, bottom: 0, trailing: 59)
        let middle = try XCTUnwrap(ReliefHeading.paperPart(paperWidth: 1_400, viewport: small, safe: safe))
        XCTAssertEqual(middle.x, 150)
        XCTAssertEqual(middle.width, 700)
        // It fills the window: beside the safe area too.
        let wide = PaperViewport(offsetX: 40, zoom: 1, width: 1_000)
        let whole = try XCTUnwrap(ReliefHeading.paperPart(paperWidth: 1_400, viewport: wide, safe: safe))
        XCTAssertEqual(whole.x, -59)
        XCTAssertEqual(whole.width, 1_118)
        // Its right edge is on the screen (the end of the joined pages).
        let end = PaperViewport(offsetX: 600, zoom: 1, width: 1_000)
        let last = try XCTUnwrap(ReliefHeading.paperPart(paperWidth: 1_400, viewport: end))
        XCTAssertEqual(last.x, 0)
        XCTAssertEqual(last.width, 800)
        XCTAssertNil(ReliefHeading.paperPart(paperWidth: 1_400, viewport: PaperViewport(offsetX: 1_500, zoom: 1, width: 1_000)))
    }

    // MARK: - The clock at the side (1.9)

    /// The closed iPhone Duo's margins as CI measured them (`duo measure: safe=`), upright and turned; an iPhone upright and in landscape,
    /// an iPad; and the rest of a sum SwiftUI leaves where there is no margin.
    func testOnlyTheDuosClockStandsAtTheSide() throws {
        let duo = [EdgeInsets(top: 0, leading: 0, bottom: 34, trailing: 84), EdgeInsets(top: 0, leading: 84, bottom: 34, trailing: 0),
                   EdgeInsets(top: 0, leading: 84, bottom: 0, trailing: 5.7e-14), EdgeInsets(top: 0, leading: 2.8e-14, bottom: 0, trailing: 84)]
        let others = [EdgeInsets(top: 62, leading: 0, bottom: 34, trailing: 0), EdgeInsets(top: 0, leading: 62, bottom: 20, trailing: 62),
                      EdgeInsets(top: 24, leading: 0, bottom: 20, trailing: 0), EdgeInsets(top: 0, leading: 2.8e-14, bottom: 0, trailing: 0), EdgeInsets()]
        for safe in duo { XCTAssertTrue(ReliefHeading.clockAtTheSide(safe), "\(safe)") }
        for safe in others { XCTAssertFalse(ReliefHeading.clockAtTheSide(safe), "\(safe)") }
        // The paper's colour reaches both edges of the content and ends there.
        for safe in duo {
            let part = try XCTUnwrap(ReliefHeading.paperPart(paperWidth: 1_400, viewport: PaperViewport(offsetX: 40, zoom: 1, width: 382), safe: safe))
            XCTAssertEqual(part.x, 0)
            XCTAssertEqual(part.width, 382)
        }
    }

    /// The headings on a screen with one margin of 84 pt: their ground ends with the paper, and the margin keeps the screen's own colour
    /// (the system's box behind the clock is seen on any other). With the same margin at both sides they fill it, as they always did.
    func testTheHeadingsLeaveTheClocksColumnAlone() throws {
        let wide = PaperViewport(offsetX: 0, zoom: 1, width: 382)
        let headings: [(name: String, paper: PaperContent, span: PaperSpan?)] = [
            ("month", try month(), nil), ("week", week(), nil),
            ("months", try month(), try span([try month(), try month()])), ("weeks", week(), try span([week(), week()]))]
        for heading in headings {
            for relief in [nil, ReliefStyle()] {
                let view = StickyHeaderView(paper: heading.paper, now: now, viewport: wide, span: heading.span, onDayTap: { _ in }, onMonthTap: { _ in },
                                            relief: relief)
                let name = "\(heading.name), relief \(relief != nil)"
                let right = try onScreen(view, left: 0, right: 84), left = try onScreen(view, left: 84, right: 0)
                for x in [383, 420, 465] { XCTAssertEqual(right.hex(x, 103), Self.screen, "\(name): the column at the right, \(x)") }
                for x in [0, 40, 83] { XCTAssertEqual(left.hex(x, 103), Self.screen, "\(name): the column at the left, \(x)") }
                XCTAssertNotEqual(right.hex(381, 103), Self.screen, "\(name): over the paper")
                XCTAssertNotEqual(left.hex(85, 103), Self.screen, "\(name): over the paper")
                let both = try onScreen(view, left: 42, right: 42)
                for x in [0, 41, 425, 465] { XCTAssertNotEqual(both.hex(x, 103), Self.screen, "\(name): the same margin at both sides, \(x)") }
            }
        }
    }

    /// The notice under the header, by the same rule.
    func testTheNoticeLeavesTheClocksColumnAlone() throws {
        let notice = NoticeRow(text: "notice", buttonTitle: "button", action: {})
        let right = try onScreen(notice, left: 0, right: 84), left = try onScreen(notice, left: 84, right: 0), both = try onScreen(notice, left: 42, right: 42)
        for x in [383, 420, 465] { XCTAssertEqual(right.hex(x, 103), Self.screen, "the column at the right, \(x)") }
        for x in [0, 40, 83] { XCTAssertEqual(left.hex(x, 103), Self.screen, "the column at the left, \(x)") }
        for (picture, x) in [(right, 1), (right, 381), (left, 85), (left, 465), (both, 0), (both, 41), (both, 425), (both, 465)] {
            XCTAssertNotEqual(picture.hex(x, 103), Self.screen, "the notice's ground, \(x)")
        }
    }

    /// The colour of the screen in `onScreen`: none of the headings'.
    private static let screen = "#00ff00"

    /// `view`, 382 pt wide, 100 pt under the top of a window of the closed Duo's width (466 pt) with these margins of the safe area.
    private func onScreen<V: View>(_ view: V, left: CGFloat, right: CGFloat) throws -> Picture {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let size = CGSize(width: 382 + left + right, height: 260), window = UIWindow(windowScene: scene)
        XCTAssertEqual(size.width, 466)
        window.frame = CGRect(origin: .zero, size: size)
        let host = UIHostingController(rootView: GeometryReader { _ in view.frame(maxWidth: .infinity) }.padding(.top, 100).ignoresSafeArea(edges: .vertical))
        host.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: left, bottom: 0, right: right)
        host.view.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        host.view.layoutIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
        let cg = try XCTUnwrap(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)?
            .draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return Picture(width: cg.width, bytes: bytes)
    }

    /// Dark mode, a week narrower than the window: the desk beside the heading and the band, the paper over the paper; in light mode
    /// the light desk; with the relief off the paper's colour from edge to edge, as before.
    func testTheDeskIsBesideTheHeadingAndTheBand() throws {
        let viewport = PaperViewport(offsetX: -100, zoom: 0.5, width: 900)
        for dark in [true, false] {
            let desk = dark ? ReliefPalette.deskDark : ReliefPalette.deskLight
            let heading = try picture(StickyHeaderView(paper: week(), now: now, viewport: viewport, onDayTap: { _ in }, onMonthTap: { _ in },
                                                       relief: ReliefStyle()), width: 900, dark: dark)
            for x in [10, 90, 810, 890] { XCTAssertEqual(heading.hex(x, 20), desk, "the heading at \(x), dark \(dark)") }
            XCTAssertEqual(heading.hex(105, 20), ReliefPalette.paper, "over the time column")
            XCTAssertEqual(heading.hex(105, 47), ReliefPalette.line, "the line under the heading")
            XCTAssertEqual(heading.hex(20, 47), desk, "no line beside the paper")
        }
        let off = try picture(StickyHeaderView(paper: week(), now: now, viewport: viewport, onDayTap: { _ in }, onMonthTap: { _ in }),
                              width: 900, dark: true)
        XCTAssertEqual(off.hex(10, 20), "#fffdf8")
        XCTAssertEqual(off.hex(890, 20), "#fffdf8")
    }

    /// An iPhone's week, seven columns of about 50 pt: today's weekday and its circle stand in the middle of their small slab, clear of
    /// both edges, in Japanese and in a language of two letters; with the relief off the heading is as wide as it was.
    func testTheWeeksWordsStandClearOfASmallSlabsEdges() throws {
        for language in [UILanguage.ja, .en] {
            for zoom in [0.24, 0.28] as [CGFloat] {
                let width: CGFloat = 402, column = PaperSpec.weekColumnWidth * zoom
                let viewport = PaperViewport(offsetX: 0, zoom: zoom, width: width)
                let level = ReliefStyle(dayLevels: [wednesday: .two])
                let heading = try picture(StickyHeaderView(paper: week(), now: now, viewport: viewport, language: language, onDayTap: { _ in },
                                                           onMonthTap: { _ in }, relief: level), width: width, dark: false)
                let left = Int((PaperSpec.weekGutter * zoom + 2 * column).rounded()), right = Int((PaperSpec.weekGutter * zoom + 3 * column).rounded())
                // Blue is only the weekday's word, today's circle and its number's edge.
                let blue = (left..<right).filter { x in
                    (6..<42).contains { y in
                        let i = (y * heading.width + x) * 4
                        return Int(heading.bytes[i]) < 150 && heading.bytes[i + 2] > 180
                    }
                }
                let first = try XCTUnwrap(blue.first) - left, last = right - 1 - (try XCTUnwrap(blue.last))
                // The overview is .28; .24 is the smallest one, with the row of the older handwriting under the band.
                let clear = zoom > 0.25 || language == .ja ? 4 : 2
                XCTAssertGreaterThanOrEqual(first, clear, "\(language) at \(zoom): the weekday")
                XCTAssertGreaterThanOrEqual(last, clear, "\(language) at \(zoom): the circle")
                XCTAssertEqual(CGFloat(first), CGFloat(last), accuracy: 4, "\(language) at \(zoom): in the middle")
            }
        }
    }

    /// One week's page on an iPhone in landscape, columns of 13 pt: a number on every third day from today, none on another or on today's
    /// circle, no slab narrower than a number, and the row as tall as with the relief off (which is as it was).
    func testOneNarrowWeekKeepsItsNumbersApart() throws {
        let monday = wednesday.adding(days: -2), zoom: CGFloat = 0.07, width: CGFloat = 300
        XCTAssertEqual(StickyHeaderView.weekCellForm(joined: true, columnPoints: PaperSpec.weekColumnWidth * zoom), .sparse(every: 3))
        let page = PaperContent.week(WeekPaperContent(layout: WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: [], inkBottoms: [:], now: monday.startOfDay().addingTimeInterval(3600 * 11)))))
        func heading(_ relief: ReliefStyle?) throws -> Picture {
            try picture(StickyHeaderView(paper: page, now: monday.startOfDay().addingTimeInterval(3600 * 11), viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width),
                                         onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief), width: width, dark: false)
        }
        /// The columns of pixels with a letter's or the circle's colour, as runs.
        func runs(_ picture: Picture) -> [ClosedRange<Int>] {
            var runs: [ClosedRange<Int>] = []
            for x in 0..<picture.width where (6..<42).contains(where: { y in
                let i = (y * picture.width + x) * 4
                return min(picture.bytes[i], picture.bytes[i + 1], picture.bytes[i + 2]) < 130
            }) {
                if let last = runs.last, x - last.upperBound < 8 { runs[runs.count - 1] = last.lowerBound...x } else { runs.append(x...x) }
            }
            return runs
        }
        let on = try heading(ReliefStyle(dayLevels: [monday: .two, wednesday: .three])), off = try heading(nil)
        let seen = runs(on), column = PaperSpec.weekColumnWidth * zoom
        XCTAssertEqual(seen.count, 3, "\(seen)")
        for (run, day) in zip(seen, [0, 3, 6]) {
            XCTAssertEqual(CGFloat(run.lowerBound + run.upperBound + 1) / 2, PaperSpec.weekGutter * zoom + (CGFloat(day) + 0.5) * column, accuracy: 2, "in the middle of its column: \(run)")
            XCTAssertLessThan(run.count, 32)
        }
        XCTAssertEqual(on.bytes.count, off.bytes.count, "as tall")
        XCTAssertLessThan(runs(off).count, 3, "they lie on one another there")
        // No slab: beside today's circle and on Wednesday the paper's own colours.
        XCTAssertEqual(on.bytes, try heading(ReliefStyle()).bytes)
    }

    /// Columns between those and 34 pt (an iPhone in landscape, slightly enlarged or joined): all seven dates are written, at one size, none
    /// touching the next column, each in the middle of its own; a slab never stands without its number, and holds it. The row is as tall as
    /// with the relief off, which is as it was.
    func testEveryDateOfANarrowWeekIsWritten() throws {
        XCTAssertNil(StickyHeaderView.smallNumberPoints(columnPoints: 13.4), "the opening zoom: two digits of 10 pt would touch")
        XCTAssertNil(StickyHeaderView.smallNumberPoints(columnPoints: .nan))
        var last: CGFloat = 0
        for points in stride(from: CGFloat(16), to: StickyHeaderView.joinedWeekNumberPoints, by: 0.5) {
            let size = try XCTUnwrap(StickyHeaderView.smallNumberPoints(columnPoints: points), "\(points)")
            XCTAssertTrue((max(last, 10)...17).contains(size), "\(size) at \(points), after \(last)")
            XCTAssertLessThanOrEqual(StickyHeaderView.twoDigits(size) + 2, points, "clear of the next")
            if points >= ReliefHeading.leastSlab { XCTAssertLessThanOrEqual(StickyHeaderView.twoDigits(size) + 2 * ReliefHeaderSlab.margin + 1, points, "in its slab") }
            last = size
        }
        XCTAssertEqual(last, 17)
        // The first of a month among them: 28 September – 4 October, today Wednesday the 30th.
        let today = DayKey(year: 2026, month: 9, day: 30), time = today.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600)
        let weeks = [today, today.adding(days: 7)].map { WeekLayoutEngine.layout(WeekLayoutInput(focus: $0, events: [], inkBottoms: [:], now: time)) }
        let days = weeks.flatMap(\.dateLabels).map(\.day), all = Dictionary(uniqueKeysWithValues: days.map { ($0, ReliefLevel.two) })
        for points in [16, 19.5, 20.4, 24, 28, 33] as [CGFloat] {
            let zoom = points / PaperSpec.weekColumnWidth
            for pages in [1, 2] {
                let width = (CGFloat(pages) * PaperSpec.weekWidth * zoom).rounded(.up), what = "\(points) pt, \(pages) page(s)"
                func heading(_ relief: ReliefStyle?) throws -> Picture {
                    let span = pages == 1 ? nil : try span(weeks.map { .week(WeekPaperContent(layout: $0)) })
                    return try picture(StickyHeaderView(paper: .week(WeekPaperContent(layout: weeks[0])), now: time, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width),
                                                        span: span, onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief), width: width, dark: false)
                }
                let on = try heading(ReliefStyle(dayLevels: all)), off = try heading(nil)
                XCTAssertEqual(on.bytes.count, off.bytes.count, "\(what): as tall")
                /// How many pixels between `from` and `to` (pt) have a digit's or the circle's colour.
                func marked(_ from: CGFloat, _ to: CGFloat) -> Int {
                    (Int(from.rounded())...max(Int(from.rounded()), Int(to.rounded()) - 1)).reduce(0) { sum, x in
                        sum + (6..<42).filter { y in
                            let i = (y * on.width + x) * 4
                            return min(on.bytes[i], on.bytes[i + 1], on.bytes[i + 2]) < 130
                        }.count
                    }
                }
                for page in 0..<pages {
                    let left = (CGFloat(page) * PaperSpec.weekWidth + PaperSpec.weekGutter) * zoom
                    for column in 0..<7 {
                        let from = left + CGFloat(column) * points, day = days[page * 7 + column]
                        XCTAssertGreaterThan(marked(from + 3, from + points - 3), 8, "\(what): \(day.day) is written")
                        XCTAssertEqual(marked(from + points - 0.5, from + points + 0.5), 0, "\(what): \(day.day) does not touch the next one")
                    }
                }
            }
        }
    }

    /// All seven stand on one line, a holiday's too (its name is not written there), and the row is as tall as where it is; today's circle is
    /// never wider than tall.
    func testANarrowWeeksNumbersStandOnOneLine() throws {
        // Monday 12 October 2026 is a holiday; Wednesday the 14th is today.
        let today = wednesday.adding(days: 7), time = today.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600)
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: today, events: [], inkBottoms: [:], now: time))
        XCTAssertFalse((layout.dateLabels.first?.holidayName ?? "").isEmpty)
        for language in UILanguage.allCases {
            func heading(_ points: CGFloat) throws -> Picture {
                let zoom = points / PaperSpec.weekColumnWidth, width = (PaperSpec.weekWidth * zoom).rounded(.up)
                return try picture(StickyHeaderView(paper: .week(WeekPaperContent(layout: layout)), now: time, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width),
                                                    language: language, onDayTap: { _ in }, onMonthTap: { _ in }, relief: ReliefStyle()), width: width, dark: false)
            }
            let wide = try heading(40), height = wide.bytes.count / wide.width / 4
            for points in [16, 20.4, 24, 28, 31, 33] as [CGFloat] {
                let zoom = points / PaperSpec.weekColumnWidth, what = "\(language), \(points) pt"
                let on = try heading(points)
                XCTAssertEqual(on.bytes.count / on.width / 4, height, "\(what): as tall as at 40 pt")
                /// The rows (or the columns) of pixels with a digit's or the circle's colour, in one day's column.
                func marks(_ column: Int, rows: Bool) -> [Int] {
                    let left = Int(((PaperSpec.weekGutter + CGFloat(column) * PaperSpec.weekColumnWidth) * zoom).rounded(.up)), xs = left..<(left + Int(points)), ys = 3..<(height - 2)
                    func dark(_ x: Int, _ y: Int) -> Bool { (0..<3).contains { on.bytes[(y * on.width + x) * 4 + $0] < 130 } }
                    return rows ? ys.filter { y in xs.contains { dark($0, y) } } : xs.filter { x in ys.contains { dark(x, $0) } }
                }
                let line = marks(3, rows: true)
                for column in [0, 1, 4, 5, 6] {
                    let rows = marks(column, rows: true)
                    XCTAssertEqual(CGFloat(rows.first ?? 0), CGFloat(line.first ?? 0), accuracy: 2, "\(what): column \(column), \(rows) and \(line)")
                    XCTAssertEqual(CGFloat(rows.last ?? 0), CGFloat(line.last ?? 0), accuracy: 2, "\(what): column \(column)")
                }
                XCTAssertLessThanOrEqual(marks(2, rows: false).count, marks(2, rows: true).count, "\(what): today's circle")
            }
        }
    }

    /// Joined weeks in columns of 34 to 50 pt (an iPhone's opening zoom: the all-day row is always there and takes height): every number has its
    /// weekday, in all seven columns the same way — beside it where the widest sign and today's circle stand in the slab side by side, else over
    /// it, never cut. A holiday's number is on the line of the others and the row as tall as where the names are written. With the relief off the
    /// number stands alone, as before.
    func testAJoinedNarrowWeekHasItsWeekdays() throws {
        // Monday 12 October 2026 is a holiday; Wednesday the 14th is today. 28 September – 4 October has the first of a month.
        let today = wednesday.adding(days: 7), time = today.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600)
        let layouts = [today, today.adding(days: 7), today.adding(days: -14)].map { WeekLayoutEngine.layout(WeekLayoutInput(focus: $0, events: [], inkBottoms: [:], now: time)) }
        XCTAssertFalse((layouts[0].dateLabels.first?.holidayName ?? "").isEmpty)
        XCTAssertEqual(layouts[2].dateLabels[3].day.day, 1)
        func heading(_ language: UILanguage, _ week: Int, _ points: CGFloat, relief: ReliefStyle? = ReliefStyle()) throws -> StickyHeaderView {
            let pages = [layouts[week], layouts[1]].map { PaperContent.week(WeekPaperContent(layout: $0)) }, zoom = points / PaperSpec.weekColumnWidth
            return StickyHeaderView(paper: pages[0], now: time, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: (PaperSpec.weekWidth * zoom).rounded(.up)),
                                    span: try span(pages), language: language, onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief)
        }
        func drawn(_ language: UILanguage, _ week: Int, _ points: CGFloat) throws -> Picture {
            try picture(try heading(language, week, points), width: (PaperSpec.weekWidth * points / PaperSpec.weekColumnWidth).rounded(.up), dark: false, scale: 2)
        }
        for language in UILanguage.allCases {
            let signs = DateText.weekdays(.letter, language), stacks = PaperWords.weekColumnStacksWeekday(language)
            let wide = try [0, 2].map { week in try drawn(language, week, 54) }.map { $0.bytes.count / $0.width / 4 }
            var besides: [CGFloat] = []
            for points in [34.08, 36.7, 40, 41, 42.6, 43.5, 46.2, 47.7, 49.9] as [CGFloat] {
                let what = "\(language), \(points) pt", form = try heading(language, 0, points).weekForm(joined: true, points)
                guard case .weekdayAndNumber(let place) = form else { XCTFail("\(what): \(form)"); continue }
                XCTAssertEqual(try heading(language, 0, points, relief: nil).weekForm(joined: true, points), .number, "\(what): the relief off")
                XCTAssertEqual(try heading(language, 0, points).weekForm(joined: false, points), .full, "\(what): one page")
                var size: CGFloat = 11, circle = StickyHeaderView.tightCircle(language)
                if case .beside(let sign, let small) = place { (size, circle) = (sign, small); besides.append(sign + circle) }
                for week in [0, 2] {
                    let on = try drawn(language, week, points), height = on.bytes.count / on.width / 4
                    XCTAssertEqual(height, wide[week / 2], "\(what): as tall as where the names are written")
                    /// The rows of pixels with a letter's or the circle's colour between `from` and `to` (pt of the row).
                    func rows(_ from: CGFloat, _ to: CGFloat) -> [Int] {
                        let xs = Int((from * 2).rounded())..<max(Int((from * 2).rounded()), min(on.width, Int((to * 2).rounded())))
                        return (4..<(height - 4)).filter { y in xs.contains { x in (0..<3).contains { on.bytes[(y * on.width + x) * 4 + $0] < 140 } } }
                    }
                    var lines: [Int: ClosedRange<Int>] = [:]
                    for column in 0..<7 {
                        let label = layouts[week].dateLabels[column], day = label.day, where_ = "\(what), \(day.month)/\(day.day)"
                        let left = (PaperSpec.weekGutter + CGFloat(column) * PaperSpec.weekColumnWidth) * points / PaperSpec.weekColumnWidth, middle = left + points / 2
                        let sign = PaperText.naturalWidth(of: signs[day.weekday], font: .systemFont(ofSize: size, weight: label.isToday ? .bold : .medium))
                        let number = label.isToday ? circle : PaperText.naturalWidth(of: "\(day.day)", font: .monospacedDigitSystemFont(ofSize: 17, weight: .semibold))
                        // Nothing outside the slab.
                        XCTAssertEqual(rows(left + 1, left + ReliefHeaderSlab.margin), [], "\(where_): the left edge")
                        XCTAssertEqual(rows(left + points - ReliefHeaderSlab.margin, left + points), [], "\(where_): the right edge")
                        if place == .over {
                            // Two lines, the sign's in the middle and as wide as it is.
                            let split = label.isToday ? 34 : 44, all = rows(middle - sign / 2, middle + sign / 2)
                            XCTAssertGreaterThan(all.filter { $0 < split }.count, 1, "\(where_): the weekday over it")
                            XCTAssertEqual(rows(left + 1, middle - sign / 2 - 1).filter { $0 < split }, [], "\(where_): no wider")
                            lines[column] = all.filter { $0 >= split }.first.flatMap { first in all.last.map { first...max(first, $0) } }
                        } else if day.day == 1 {
                            XCTAssertGreaterThan(rows(middle - 16, middle - 10).count, 8, "\(where_): the month too")
                        } else {
                            let gap: CGFloat = label.isToday ? 2 : 3, start = middle - (sign + gap + number) / 2
                            XCTAssertGreaterThan(rows(start, start + sign).count, 1, "\(where_): the weekday beside it")
                            if !label.isToday { XCTAssertEqual(rows(start + sign + 1, start + sign + gap - 0.5), [], "\(where_): apart from the number") }
                            XCTAssertEqual(rows(left + 1, start - 1), [], "\(where_): in the middle")
                            let digits = rows(start + sign + gap, start + sign + gap + number)
                            lines[column] = digits.first.flatMap { first in digits.last.map { first...$0 } }
                            if label.isToday {
                                // The circle itself, with its two digits: as wide as `weekdayPlace` counts it, half a point clear of the slab's edge.
                                let from = Int(((start + sign + gap / 2) * 2).rounded()), to = min(on.width, Int(((left + points) * 2).rounded()))
                                let across = (from..<to).filter { x in (4..<(height - 4)).contains { y in (0..<3).contains { on.bytes[(y * on.width + x) * 4 + $0] < 140 } } }
                                XCTAssertEqual(CGFloat(across.count) / 2, circle, accuracy: 0.75, "\(where_): the circle's width")
                                XCTAssertLessThanOrEqual(CGFloat((across.last ?? 0) + 1) / 2, left + points - ReliefHeaderSlab.margin - 0.25, "\(where_): clear of the slab's edge")
                            }
                        }
                    }
                    // The numbers' line (「10/1」 is lower and higher by its slash).
                    let numbers = lines.filter { !layouts[week].dateLabels[$0.key].isToday && layouts[week].dateLabels[$0.key].day.day != 1 }
                    let line = try XCTUnwrap(numbers[1], what)
                    for (column, rows) in numbers {
                        XCTAssertEqual(CGFloat(rows.lowerBound), CGFloat(line.lowerBound), accuracy: 1, "\(what): column \(column) of week \(week)")
                        XCTAssertEqual(CGFloat(rows.upperBound), CGFloat(line.upperBound), accuracy: 1, "\(what): column \(column) of week \(week)")
                    }
                }
            }
            // Beside from 41 pt on with a sign of one letter (40 in Korean), from 47 with one of two.
            XCTAssertEqual(besides.count, stacks ? 0 : signs.contains { $0.count > 1 } ? 2 : language == .ko ? 7 : 6, "\(language): \(besides)")
            XCTAssertEqual(besides, besides.sorted(), "\(language)")
        }
    }

    /// At the opening zoom there, today's circle is wider than its column: the lines of the paper lie under it, in the week and in the day
    /// (one page and joined), and so they do under every number.
    func testNoLineRunsOverTodaysCircle() throws {
        let time = now
        let days = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: time))
        let next = DayLayoutEngine.layout(DayLayoutInput(day: wednesday.adding(days: 1), events: [], inkBottoms: [:], now: time))
        let joined = try span([days, next].map { .day(DayPaperContent(layout: $0)) })
        let start = PaperSpec.weekGutter + 2 * PaperSpec.weekColumnWidth, blue = hex(ReliefInk.accent, dark: false)
        // An iPhone's opening zooms; where the lines at both sides of today's column are (lu), and the middle of its circle (pt).
        let cases: [(name: String, paper: PaperContent, span: PaperSpan?, zoom: CGFloat, lines: [CGFloat], middle: Int)] = [
            ("week", week(), nil, 0.07, [start, start + PaperSpec.weekColumnWidth], 24),
            ("day", .day(DayPaperContent(layout: days)), nil, 0.054, [PaperSpec.dayGutter, PaperSpec.dayTimelineRight], 26),
            ("days", .day(DayPaperContent(layout: days)), joined, 0.054, [PaperSpec.dayGutter, PaperSpec.dayTimelineRight], 26),
        ]
        for (name, paper, span, zoom, lines, middle) in cases {
            let heading = try picture(StickyHeaderView(paper: paper, now: time, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: 300), span: span,
                                                       onDayTap: { _ in }, onMonthTap: { _ in }, relief: ReliefStyle()), width: 300, dark: false)
            for line in lines {
                // The circle's own blue beside the digit, in both pixels the line may lie in.
                let x = Int((line * zoom).rounded(.down))
                for y in [middle - 3, middle + 3] {
                    for x in [x, x + 1] { XCTAssertEqual(heading.hex(x, y), blue, "\(name): the line at \(x), \(y)") }
                }
            }
        }
    }

    /// A day's page there: the date in the joined days' form when its column does not hold the whole.
    func testOneNarrowDaysDateFitsItsColumn() throws {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: now)), timeline = PaperSpec.dayTimelineRight - PaperSpec.dayGutter
        for zoom in [0.07, 0.16, 0.5] as [CGFloat] {
            let width = max(300, PaperSpec.dayWidth * zoom)
            func heading(_ relief: ReliefStyle?) throws -> Picture {
                try picture(StickyHeaderView(paper: .day(DayPaperContent(layout: layout)), now: now, viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width),
                                             onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief), width: width, dark: false)
            }
            let on = try heading(ReliefStyle()), form = StickyHeaderView.dayBlockForm(joined: true, columnPoints: timeline * zoom)
            let left = Int((PaperSpec.dayGutter * zoom).rounded(.down)), right = Int((PaperSpec.dayTimelineRight * zoom).rounded(.up))
            for x in 0..<on.width where !(left - 2...right + 2).contains(x) {
                for y in 6..<42 where Int(on.bytes[(y * on.width + x) * 4]) < 130 { return XCTFail("\(form) at \(zoom): \(x), \(y) is outside the column") }
            }
            // The whole date in the narrow column went down three lines and pushed the paper down with it.
            XCTAssertEqual(CGFloat(on.bytes.count / on.width / 4), 52.5, accuracy: 1, "\(form) at \(zoom): one height")
            if form == .full { XCTAssertEqual(on.bytes.count, try heading(nil).bytes.count) }
        }
    }

    // MARK: - The month's weekday row

    /// The words of the row on its ground in both looks: 4.5 : 1 or more.
    func testTheWeekdayRowsColoursCanBeRead() throws {
        for dark in [false, true] {
            let ground = hex(ReliefHeading.rowGround, dark: dark)
            for (name, color) in [("weekday", ReliefHeading.weekday), ("saturday", ReliefHeading.saturday), ("sunday", ReliefHeading.sunday),
                                  ("label", ReliefHeading.label)] {
                XCTAssertGreaterThanOrEqual(ReliefPalette.contrastRatio(hex(color, dark: dark), ground), 4.5, "\(name), dark \(dark)")
            }
            let viewport = PaperViewport(offsetX: 0, zoom: 0.5, width: 700)
            let row = try picture(StickyHeaderView(paper: try month(), now: now, viewport: viewport, onDayTap: { _ in }, onMonthTap: { _ in },
                                                   relief: ReliefStyle()), width: 700, dark: dark)
            XCTAssertEqual(row.hex(4, 3), ground, "dark \(dark)")
        }
    }

    // MARK: - The day page

    /// Today's day page in relief is the warm paper; its heading has the tint (int3's design review).
    func testTodaysPageKeepsTheWarmPaper() throws {
        let drawn = try dayPage(wednesday, now: now)
        let between = Int(PaperSpec.dayHourHeight * 1.25)
        XCTAssertEqual(drawn.hex(200, between), ReliefPalette.paper, "the time line's column")
        XCTAssertEqual(drawn.hex(20, between), ReliefPalette.paper, "the time column beside it")
    }

    /// A Sunday's thin colour is on its page whether it is today or not (§3.12: the heading and the now line say which day is today).
    func testAWeekendKeepsItsThinColourToday() throws {
        let sunday = wednesday.adding(days: 4)
        XCTAssertEqual(sunday.weekday, 0)
        let between = Int(PaperSpec.dayHourHeight * 1.25)
        let noon = sunday.startOfDay().addingTimeInterval(12 * 3600)
        let today = try dayPage(sunday, now: noon), other = try dayPage(sunday, now: now, today: false)
        XCTAssertNotEqual(other.hex(200, between), ReliefPalette.paper)
        XCTAssertEqual(today.hex(200, between), other.hex(200, between))
        XCTAssertEqual(today.hex(20, between), ReliefPalette.paper, "not the time column")
    }

    private func dayPage(_ day: DayKey, now: Date, today: Bool = true) throws -> Picture {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: day, events: [], inkBottoms: [:], now: now))
        XCTAssertEqual(layout.isToday, today)
        let view = PaperView(content: .day(DayPaperContent(layout: layout)))
        view.relief = ReliefStyle()
        view.frame = CGRect(origin: .zero, size: layout.size)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 200), format: format).image { _ in
            view.draw(CGRect(x: 0, y: 0, width: 400, height: 200))
        }
        let cg = try XCTUnwrap(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        let ctx = CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return Picture(width: cg.width, bytes: bytes)
    }
}
