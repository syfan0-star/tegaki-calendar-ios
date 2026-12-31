import DayKit
import Holidays
import Layout
import PDFKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// The week's day row in narrow columns (the unfolded phone's week has 35.7 pt ones): today's weekday is as whole and as large as the other
/// six, whatever the width, and the first of a month reads in the language's own order.
@MainActor
final class NarrowHeadingTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 10, day: 7)
    private let languages = UILanguage.allCases

    private func noon(_ day: DayKey) -> Date { day.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(12 * 3600) }

    private func layout(_ day: DayKey, now: DayKey? = nil) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [], inkBottoms: [:], now: noon(now ?? day)))
    }

    private func week(_ day: DayKey, now: DayKey? = nil) -> PaperContent { .week(WeekPaperContent(layout: layout(day, now: now))) }

    /// The heading of the week of `day`, which is today unless `now` is another day.
    private func heading(_ day: DayKey, now: DayKey? = nil, points: CGFloat, relief: Bool, joined: Bool = false, _ language: UILanguage,
                         region: String? = Locale.current.region?.identifier) throws -> (view: StickyHeaderView, width: CGFloat) {
        let today = now ?? day
        let zoom = points / PaperSpec.weekColumnWidth, width = (PaperSpec.weekWidth * zoom).rounded(.up)
        var span: PaperSpan?
        if joined {
            let pages = [week(day, now: today), week(day.adding(days: 7), now: today)]
            var lanes = AllDayBandLanes()
            let bands = lanes.bands(.week, days: pages.flatMap { PaperSpan.days(of: $0) }, events: [], now: noon(today), holidays: .japan)
            span = try XCTUnwrap(PaperSpan(pages: pages, bands: bands, focus: 0))
        }
        return (StickyHeaderView(paper: week(day, now: today), now: noon(today), viewport: PaperViewport(offsetX: 0, zoom: zoom, width: width), span: span, language: language, region: region,
                                 onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief ? ReliefStyle(dayLevels: [day: .two]) : nil), width)
    }

    private struct Picture: Equatable {
        let width: Int
        let height: Int
        let bytes: [UInt8]

        /// Today's blue (its weekday and its circle), light or dark.
        func isBlue(_ x: Int, _ y: Int) -> Bool {
            let i = (y * width + x) * 4
            return Int(bytes[i + 2]) - Int(bytes[i]) > 75
        }

        /// The box of what is blue in `xs` × `ys` (px).
        func blue(_ xs: Range<Int>, _ ys: Range<Int>) -> CGRect? {
            var box: CGRect?
            for y in ys.clamped(to: 0..<height) {
                for x in xs.clamped(to: 0..<width) where isBlue(x, y) {
                    let pixel = CGRect(x: x, y: y, width: 1, height: 1)
                    box = box?.union(pixel) ?? pixel
                }
            }
            return box
        }

        /// Today's circle in `xs`: what is blue in one piece from its lowest pixel on (its weekday stands apart), its edges by row.
        func circle(_ xs: Range<Int>) -> [Int: ClosedRange<Int>] {
            var left: [Int: Int] = [:], right: [Int: Int] = [:], seen = Set<Int>(), next: [(x: Int, y: Int)] = []
            if let low = (0..<height - 4).last(where: { y in xs.contains { isBlue($0, y) } }), let x = xs.first(where: { isBlue($0, low) }) { next.append((x, low)) }
            while let (x, y) = next.popLast() {
                guard xs.contains(x), y >= 0, y < height, isBlue(x, y), seen.insert(y * width + x).inserted else { continue }
                left[y] = min(left[y] ?? x, x)
                right[y] = max(right[y] ?? x, x)
                next += [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
            }
            return left.reduce(into: [:]) { $0[$1.key] = $1.value...(right[$1.key] ?? $1.value) }
        }

        /// A date in the heading's dark ink on the paper: neither the lines nor the tints.
        func isDark(_ x: Int, _ y: Int) -> Bool {
            let i = (y * width + x) * 4
            return Int(bytes[i]) + Int(bytes[i + 1]) + Int(bytes[i + 2]) < 420
        }

        /// The shape of the ink in `xs` × `ys`, 48 × 12 fields over its own box, whatever its size; nil without ink.
        func shape(_ xs: Range<Int>, _ ys: Range<Int>, _ isInk: (Int, Int) -> Bool) -> [Double]? {
            let ink = ys.clamped(to: 0..<height).flatMap { y in xs.clamped(to: 0..<width).filter { isInk($0, y) }.map { (x: $0, y: y) } }
            guard let left = ink.map(\.x).min(), let right = ink.map(\.x).max(), let top = ink.map(\.y).min(), let bottom = ink.map(\.y).max() else { return nil }
            var fields = [Double](repeating: 0, count: 48 * 12)
            let across = Double(right - left + 1) / 48, down = Double(bottom - top + 1) / 12
            for (x, y) in ink {
                // Each pixel over the fields it covers.
                let x0 = Double(x - left) / across, x1 = Double(x - left + 1) / across, y0 = Double(y - top) / down, y1 = Double(y - top + 1) / down
                for row in Int(y0)...min(11, Int(y1)) {
                    for column in Int(x0)...min(47, Int(x1)) {
                        let wide = min(x1, Double(column + 1)) - max(x0, Double(column)), tall = min(y1, Double(row + 1)) - max(y0, Double(row))
                        fields[row * 48 + column] += max(0, wide) * max(0, tall)
                    }
                }
            }
            return fields
        }
    }

    private static let scale: CGFloat = 3

    private func picture<V: View>(_ view: V, width: CGFloat? = nil, dark: Bool = false) throws -> Picture {
        let renderer = ImageRenderer(content: view.frame(width: width).environment(\.colorScheme, dark ? .dark : .light))
        renderer.scale = Self.scale
        let image = try XCTUnwrap(renderer.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return Picture(width: image.width, height: image.height, bytes: bytes)
    }

    // MARK: - Today's weekday

    /// The ink of today's weekday, left of its circle or over it, is the word's own at the size the week is written in: as large as the others'
    /// (one page with the relief off: from 34 pt; its narrower columns are 1.2.3's).
    func testTodaysWeekdayIsWholeAtEveryWidth() throws {
        for relief in [true, false] {
            for (dark, joined) in [(false, false), (true, false), (false, true)] where relief || !joined {
                for language in dark || joined ? [.ja, .en] : languages where !PaperWords.weekColumnStacksWeekday(language) {
                    for points in [34.2, 35.7, 38, 40.5, 41.5, 44, 46, 47.5, 49.5, 51.1, 54.8, 58, 62, 74, 90] as [CGFloat] {
                        let what = "\(language.rawValue), \(points) pt, relief \(relief), dark \(dark), joined \(joined)"
                        let (view, width) = try heading(today, points: points, relief: relief, joined: joined, language)
                        let drawn = try picture(view, width: width, dark: dark)
                        // Where the week says today's circle is and how large its weekday, one page or joined.
                        let small = relief && points < ReliefHeading.smallSlab
                        var place = StickyHeaderView.wholeWeek(columnPoints: points, relief: relief, language)
                        if joined, points < StickyHeaderView.joinedWeekFullPoints { place = (true, StickyHeaderView.weekdayPlace(columnPoints: points, language), 2) }
                        let size: CGFloat, circle: CGFloat
                        switch place.place {
                        case .beside(let sign, let around)?: (size, circle) = (sign, around)
                        case .over?: (size, circle) = (StickyHeaderView.tightWeekdayPoints, StickyHeaderView.tightCircle(language))
                        case nil: (size, circle) = small ? (StickyHeaderView.tightWeekdayPoints, StickyHeaderView.tightCircle(language)) : (12, 30)
                        }
                        let zoom = points / PaperSpec.weekColumnWidth, left = (PaperSpec.weekGutter * zoom + 2 * points) * Self.scale
                        let column = Int(left.rounded(.up)) + 2..<Int((left + points * Self.scale).rounded(.down)) - 1
                        let all = try XCTUnwrap(drawn.blue(column, 0..<drawn.height - 4), what)
                        let word = place.place == .over
                            ? drawn.blue(column, 0..<Int((all.maxY - circle * Self.scale).rounded(.down)))
                            : drawn.blue(column.lowerBound..<Int((all.maxX - circle * Self.scale).rounded(.down)), 0..<drawn.height - 4)
                        let sign = DateText.weekdays(.letter, language)[today.weekday]
                        let own = try picture(Text(sign).font(.system(size: size, weight: .bold)).foregroundStyle(Color(red: 0, green: 0, blue: 1)).fixedSize().padding(6))
                        let whole = try XCTUnwrap(own.blue(0..<own.width, 0..<own.height))
                        let ink = try XCTUnwrap(word, "\(what): the weekday is there")
                        // A twentieth and a pixel: the wide sizes may lack a point (`wholeWeek`).
                        XCTAssertGreaterThanOrEqual(ink.width, whole.width * 0.95 - 2, "\(what): \(ink) of \(whole)")
                        XCTAssertGreaterThanOrEqual(ink.height, whole.height * 0.95 - 2, "\(what): \(ink) of \(whole)")
                    }
                }
            }
        }
    }

    /// Every weekday has room at the size the week says, at every width: beside today's circle, or over it.
    func testTheWeekSaysSizesThatFit() {
        for language in languages where !PaperWords.weekColumnStacksWeekday(language) {
            let signs = DateText.weekdays(.letter, language)
            func widest(_ size: CGFloat) -> CGFloat { signs.map { PaperText.width(of: $0, font: .systemFont(ofSize: size, weight: .bold)) }.max() ?? 0 }
            for relief in [true, false] {
                for points in stride(from: 34, to: 75, by: 0.5) as StrideTo<CGFloat> {
                    let what = "\(language.rawValue), \(points) pt, relief \(relief)", week = StickyHeaderView.wholeWeek(columnPoints: points, relief: relief, language)
                    switch week.place {
                    case .over?: XCTAssertLessThanOrEqual(widest(11), points - 4, what)
                    case .beside(let sign, let circle)?: XCTAssertLessThanOrEqual(widest(sign) + 2 + circle, points - 3, what)
                    case nil:
                        let used = week.tight ? widest(11) + StickyHeaderView.tightCircle(language) : widest(12) + 30
                        XCTAssertLessThanOrEqual(used + week.todayGap, points - 3, what)
                    }
                }
                // Wide columns, and an iPhone's week with the relief off, are as they were.
                XCTAssertNil(StickyHeaderView.wholeWeek(columnPoints: 75, relief: relief, language).place)
                XCTAssertFalse(StickyHeaderView.wholeWeek(columnPoints: 75, relief: relief, language).tight)
                XCTAssertNil(StickyHeaderView.wholeWeek(columnPoints: 54.9, relief: relief, language).place)
                XCTAssertEqual(StickyHeaderView.wholeWeek(columnPoints: 54.9, relief: relief, language).tight, relief)
            }
        }
    }

    /// The row is as tall in every arrangement (the paper's zoom follows its height), a holiday's name in the week or not, and its letters keep
    /// their size with the largest text of the system.
    func testTheRowKeepsItsHeightAndItsLetters() throws {
        for (day, name) in [(today, "no holiday"), (DayKey(year: 2026, month: 10, day: 12), "a holiday")] {
            for language in [UILanguage.ja, .en, .ptBR] {
                for relief in [true, false] {
                    let heights = try stride(from: 34.5, through: 80, by: 1.5).map { points -> CGFloat in
                        let (view, width) = try heading(day, points: points, relief: relief, language)
                        return UIHostingController(rootView: view.frame(width: width)).sizeThatFits(in: CGSize(width: width, height: 1000)).height
                    }
                    XCTAssertEqual(Set(heights).count, 1, "\(name), \(language.rawValue), relief \(relief): \(heights)")
                }
            }
        }
        for points in [35.7, 54.8] as [CGFloat] {
            let (view, width) = try heading(today, points: points, relief: true, .en)
            XCTAssertTrue(try picture(view, width: width) == picture(view.environment(\.dynamicTypeSize, .accessibility5), width: width), "\(points) pt")
        }
    }

    // MARK: - The first of a month

    func testTheFirstOfAMonthReadsInTheLanguagesOrder() {
        let first = DayKey(year: 2026, month: 10, day: 1)
        let expected: [(UILanguage, String, String)] = [
            (.ja, "JP", "10/1"), (.zhHans, "CN", "10/1"), (.zhHant, "TW", "10/1"), (.ko, "KR", "10/1"), (.ja, "GB", "10/1"), (.en, "US", "10/1"),
            (.en, "GB", "1/10"), (.en, "AU", "1/10"), (.fr, "FR", "1/10"), (.es, "ES", "1/10"), (.es, "MX", "1/10"), (.it, "IT", "1/10"), (.ptBR, "BR", "1/10"),
            (.de, "DE", "1.10."), (.de, "AT", "1.10."), (.de, "CH", "1.10."),
        ]
        for (language, region, text) in expected {
            XCTAssertEqual(DateText.dayAndMonth(first, language, region: region), text, "\(language.rawValue)_\(region)")
        }
        // The week title's own order, which stands above it.
        for (language, region, _) in expected where !language.isCJK {
            let title = DateText.weekTitle(first: DayKey(year: 2026, month: 9, day: 28), language, compact: true, region: region)
            let dayFirst = DateText.dayAndMonth(first, language, region: region).hasPrefix("1") && !DateText.dayAndMonth(first, language, region: region).hasPrefix("10")
            XCTAssertEqual(title.hasPrefix("28"), dayFirst, "\(language.rawValue)_\(region): \(title)")
        }
    }

    private let october = DayKey(year: 2026, month: 10, day: 1)
    /// How the first of October reads by language and region.
    private let orders: [(language: UILanguage, region: String, date: String)] = [
        (.ja, "JP", "10/1"), (.en, "US", "10/1"), (.en, "GB", "1/10"), (.fr, "FR", "1/10"), (.ptBR, "BR", "1/10"), (.de, "DE", "1.10."), (.it, "DE", "1.10."),
    ]

    /// How far the date of the first of October in the heading is from `date`'s own letters (0: the same, 1: nothing in common): white in today's
    /// circle, else dark in the last line of its column.
    private func farness(_ drawn: Picture, points: CGFloat, today: Bool, from date: String) throws -> Double {
        let zoom = points / PaperSpec.weekColumnWidth, left = (PaperSpec.weekGutter * zoom + CGFloat((october.weekday + 6) % 7) * points) * Self.scale
        let column = Int(left.rounded(.up)) + 3..<Int((left + points * Self.scale).rounded(.down)) - 1
        let found: [Double]?
        if today {
            let circle = drawn.circle(column)
            found = drawn.shape(column, 0..<drawn.height) { x, y in circle[y]?.contains(x) == true && !drawn.isBlue(x, y) }
        } else {
            func hasInk(_ y: Int) -> Bool { column.contains { drawn.isDark($0, y) } }
            let bottom = try XCTUnwrap((0..<drawn.height - 4).last(where: hasInk)), top = (0..<bottom).last { !hasInk($0) } ?? 0
            found = drawn.shape(column, top..<bottom + 1, drawn.isDark)
        }
        let own = try picture(Text(date).font(.system(size: 14, weight: .semibold).monospacedDigit()).foregroundStyle(Color.black).fixedSize().padding(6).background(Color.white))
        let a = try XCTUnwrap(found, "no date"), b = try XCTUnwrap(own.shape(0..<own.width, 0..<own.height, own.isDark))
        return zip(a, b).reduce(0) { $0 + abs($1.0 - $1.1) } / (a.reduce(0, +) + b.reduce(0, +))
    }

    /// The first of a month has its whole date at every width, smaller where it must be and never 「1…」, with the relief on and off, on one page and
    /// joined. (Narrower than here with the relief on: 「1」 alone, `.small`; joined with it off: some days only. One page narrower than 30 pt with it off
    /// is 1.2.3's: `PaperSpanTests.testAWindowOfOnePageKeepsThePageHeading`.)
    func testTheFirstOfAMonthIsWholeAtEveryWidth() throws {
        for (language, region, date) in orders {
            for (relief, joined, today) in [(true, false, true), (false, false, true), (false, false, false), (false, true, true), (false, true, false)] {
                for points in [30, 32, 34, 34.2, 35.7, 38, 41, 43] as [CGFloat] where points >= 34 || !relief && !joined {
                    let (view, width) = try heading(october, now: today ? october : DayKey(year: 2026, month: 12, day: 7), points: points, relief: relief, joined: joined, language, region: region)
                    let far = try farness(try picture(view, width: width), points: points, today: today, from: date)
                    XCTAssertLessThan(far, 0.3, "\(language.rawValue)_\(region), \(points) pt, relief \(relief), joined \(joined), today \(today)")
                }
            }
        }
    }

    /// The space at the date's sides and its letters' size fit the room for every month of every language and region: in columns from 34 pt on (the tight
    /// sizes), from 30 with the wide ones, less the cell's 4 pt.
    func testTheDateFitsItsRoom() {
        for (language, region, _) in orders {
            for month in 1...12 {
                let date = DateText.dayAndMonth(DayKey(year: 2026, month: month, day: 1), language, region: region)
                for (size, pad, box) in [(18, 6, 30), (17, 2, 24), (17, 3, 19), (17, 0, 0)] as [(CGFloat, CGFloat, CGFloat)] {
                    var last: CGFloat = 0
                    for room in stride(from: size == 17 ? 30 : 26, through: 80, by: 0.5) as StrideThrough<CGFloat> {
                        let what = "\(date) at \(size) in \(room) pt, pad \(pad)", fit = StickyHeaderView.dateFit(date, size: size, pad: pad, box: box, room: room)
                        let wide = PaperText.width(of: date, font: .monospacedDigitSystemFont(ofSize: size * fit.scale, weight: .semibold))
                        XCTAssertLessThanOrEqual(wide + 2 * fit.pad, max(box, room), what)
                        XCTAssertGreaterThanOrEqual(fit.pad, min(pad, 2), what)
                        XCTAssertLessThanOrEqual(fit.pad, max(pad, (box - room) / 2), what)
                        XCTAssertGreaterThanOrEqual(fit.scale, last, "0.6 is enough in every wider one: \(what)")
                        last = fit.scale
                    }
                    XCTAssertEqual(last, 0.6)
                    // 1.2.3's narrow page.
                    let narrow = StickyHeaderView.dateFit(date, size: size, pad: pad, box: box, room: 12)
                    XCTAssertTrue(narrow == (pad, 0.6), "\(date) at \(size)")
                }
            }
        }
    }

    /// The heading writes the first of a month in the language's order (the tests run in Japanese, where the month comes first).
    func testTheHeadingHasTheLanguagesOrder() throws {
        for (language, region, date) in orders where date != "10/1" {
            for (relief, joined) in [(true, false), (false, false), (true, true), (false, true)] {
                for points in [35.7, 54.9, 95] as [CGFloat] {
                    let (view, width) = try heading(october, points: points, relief: relief, joined: joined, language, region: region), drawn = try picture(view, width: width)
                    let own = try farness(drawn, points: points, today: true, from: date), other = try farness(drawn, points: points, today: true, from: "10/1")
                    XCTAssertLessThan(own, other / 1.5, "\(language.rawValue)_\(region), \(points) pt, relief \(relief), joined \(joined)")
                }
            }
        }
    }

    /// And so does the PDF's day row.
    func testThePDFHasTheLanguagesOrder() throws {
        let page = CGRect(x: 0, y: 0, width: PaperSpec.weekWidth, height: 60)
        for (language, region, date) in orders {
            let data = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
                context.beginPage()
                PDFPageRenderer.drawWeekDateRow(context.cgContext, layout: layout(october), top: 0, width: page.width, language: language, region: region)
            }
            let words = try XCTUnwrap(PDFDocument(data: data)?.string).split(whereSeparator: \.isWhitespace).map(String.init)
            XCTAssertTrue(words.contains(date), "\(language.rawValue)_\(region): \(words)")
            XCTAssertTrue(words.contains("30") && words.contains("2"), "\(words)")
        }
    }

    /// An iPhone's week (54.9 pt columns) has the weekday of the first of a month too, its date a little smaller.
    func testTheFirstOfAMonthKeepsItsWeekday() throws {
        for today in [true, false] {
            let label = DateLabel(day: DayKey(year: 2026, month: 10, day: 1), frame: .zero, isToday: today, inMonth: true, tone: .normal, holidayName: nil)
            for language in languages where !PaperWords.weekColumnStacksWeekday(language) {
                func keeps(_ points: CGFloat) -> Bool {
                    StickyHeaderView.firstKeepsWeekday(label, sign: 11, gap: today ? 2 : 3, number: 17, pad: today ? 4 : 0, room: points - 4, language)
                }
                XCTAssertTrue(keeps(54.9), "\(language.rawValue), today \(today)")
                XCTAssertFalse(keeps(40), "\(language.rawValue), today \(today)")
            }
        }
    }
}
