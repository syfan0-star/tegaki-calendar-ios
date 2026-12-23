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

    private func picture<V: View>(_ view: V, width: CGFloat, dark: Bool) throws -> Picture {
        let renderer = ImageRenderer(content: view.frame(width: width).environment(\.colorScheme, dark ? .dark : .light))
        renderer.scale = 1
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
