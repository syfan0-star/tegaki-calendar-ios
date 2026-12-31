import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// The now line's red dot on the relief paper stands clear of the hours in the time column, on a page made small too.
@MainActor
final class NowDotTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 5)

    private func line(_ kind: PageKind, x: CGFloat? = nil) -> NowLine {
        let left = x ?? (kind == .day ? PaperSpec.dayGutter : PaperSpec.weekGutter)
        return NowLine(y: 1_000, x0: left, x1: left + 190, minute: 600)
    }

    func testTheDotStandsClearOfTheHours() {
        for kind in [PageKind.day, .week] {
            let line = line(kind), least: CGFloat = kind == .day ? 6 : 5
            for zoom in stride(from: 0.1, through: 2, by: 0.01) as StrideThrough<CGFloat> {
                let dot = ReliefPaper.nowDot(line, kind: kind, zoom: zoom), what = "\(kind) at \(zoom): \(dot)"
                XCTAssertGreaterThanOrEqual(dot.minX, line.x0 - 8, "\(what): the hours end 8 lu before the edge")
                XCTAssertEqual(dot.midY, line.y, accuracy: 0.001, what)
                XCTAssertEqual(dot.width, dot.height, accuracy: 0.001, what)
                XCTAssertGreaterThanOrEqual(dot.width * zoom, 6 - 0.001, "\(what): it can be seen")
                XCTAssertLessThanOrEqual(dot.width, max(2 * least, 8 / zoom) + 0.001, "\(what): no larger than it was")
                // An event's words begin 20 lu from the edge; the unfolded phone's two days are at 0.234.
                if zoom >= 0.234 { XCTAssertLessThanOrEqual(dot.maxX, line.x0 + 20.2, what) }
                // Where it was clear it is where it was.
                if zoom >= 0.57 { XCTAssertEqual(dot, CGRect(x: line.x0 - least, y: line.y - least, width: 2 * least, height: 2 * least).insetBy(dx: min(0, least - 4 / zoom), dy: min(0, least - 4 / zoom)), what) }
                let place = ReliefPaper.nowLinePlace(line, kind: kind, zoom: zoom)
                XCTAssertTrue(place.insetBy(dx: -0.001, dy: -0.001).contains(dot), what)
                XCTAssertEqual(place.maxX, max(line.x1, dot.maxX), accuracy: 0.001, what)
            }
        }
        // Another day's column of the week has no hours beside it: the dot is around its edge, as ever.
        let far = line(.week, x: PaperSpec.weekGutter + PaperSpec.weekColumnWidth)
        for zoom in [0.15, 0.2871, 1] as [CGFloat] {
            let radius = max(5, 4 / zoom)
            XCTAssertEqual(ReliefPaper.nowDot(far, kind: .week, zoom: zoom), CGRect(x: far.x0 - radius, y: far.y - radius, width: 2 * radius, height: 2 * radius))
        }
    }

    /// At three minutes to ten the dot is beside 「10:00」: no red in the time column where the hours are written, on a phone's day and week.
    func testNoRedOverTheHours() throws {
        let start = day.startOfDay(in: DayKey.deviceCalendar), now = start.addingTimeInterval(597 * 60)
        let pages: [PaperContent] = [
            .day(DayPaperContent(layout: DayLayoutEngine.layout(DayLayoutInput(day: day, events: [], inkBottoms: [:], now: now)))),
            .week(WeekPaperContent(layout: WeekLayoutEngine.layout(WeekLayoutInput(focus: day, events: [], inkBottoms: [:], now: now)))),
        ]
        for page in pages {
            let gutter = page.kind == .day ? PaperSpec.dayGutter : PaperSpec.weekGutter
            for zoom in [0.234, 0.2871, 0.402, 0.5] as [CGFloat] {
                let view = PaperView(content: page, zoomScale: zoom)
                view.relief = ReliefStyle()
                let format = UIGraphicsImageRendererFormat()
                format.scale = 3
                format.opaque = true
                format.preferredRange = .standard
                let image = UIGraphicsImageRenderer(size: CGSize(width: 200 * zoom, height: page.size.height * zoom), format: format).image { context in
                    let ctx = context.cgContext
                    ctx.scaleBy(x: zoom, y: zoom)
                    let dirty = CGRect(x: 0, y: 0, width: 200, height: page.size.height)
                    switch page {
                    case .day(let content): DayPaper.draw(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
                    case .week(let content): WeekPaper.draw(content, in: ctx, dirty: dirty, zoom: zoom, view: view)
                    case .month, .year: break
                    }
                }
                let cg = try XCTUnwrap(image.cgImage)
                var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
                let ctx = CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
                ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
                func red(_ xs: Range<Int>) -> Int {
                    (0..<cg.height).reduce(0) { sum, y in sum + xs.filter { x in bytes[(y * cg.width + x) * 4] > 190 && bytes[(y * cg.width + x) * 4 + 1] < 140 }.count }
                }
                XCTAssertEqual(red(0..<Int((gutter - 8) * zoom * 3)), 0, "\(page.kind) at \(zoom)")
                XCTAssertGreaterThan(red(Int((gutter - 8) * zoom * 3)..<cg.width), 40, "\(page.kind) at \(zoom): the line and its dot")
            }
        }
    }
}
