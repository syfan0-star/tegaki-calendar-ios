import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// The words in the month's cells keep the feet of g, j, p, q, y and ç on a page made small, where a line of them is higher than its place.
@MainActor
final class MonthLettersTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 10, day: 14)
    private let title = "gjpqyç"

    private func month(allDay: Bool, count: Int = 1) throws -> MonthPaperContent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        let events = (0..<count).map { i in
            LayoutEvent(id: "e\(i)", title: title, allDay: allDay, start: allDay ? start : start.addingTimeInterval(Double(9 + i) * 3600),
                        end: allDay ? day.adding(days: 1).startOfDay(in: DayKey.deviceCalendar) : start.addingTimeInterval(Double(10 + i) * 3600),
                        colorHex: "#3b82f6", calendarId: "c")
        }
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: start.addingTimeInterval(-9 * 86_400)))
        let content = try XCTUnwrap(PaperSpan.paperContent(of: layout))
        guard case .month(let month) = content else { throw XCTSkip("not a month") }
        return month
    }

    private struct Picture: Equatable {
        let width: Int
        let height: Int
        let bytes: [UInt8]

        /// The lowest and the highest row (px) with ink of a letter in `xs`.
        func rows(_ xs: Range<Int>) -> ClosedRange<Int>? {
            let rows = (0..<height).filter { y in xs.clamped(to: 0..<width).contains { x in (0..<3).allSatisfy { bytes[(y * width + x) * 4 + $0] < 150 } } }
            return rows.isEmpty ? nil : rows[0]...rows[rows.count - 1]
        }
    }

    private static let scale: CGFloat = 8

    /// `area` (lu) at `zoom`, drawn in the parts of it above and below `cut`.
    private func picture(_ area: CGRect, zoom: CGFloat, cut: CGFloat? = nil, _ draw: (CGContext, CGRect) -> Void) throws -> Picture {
        let format = UIGraphicsImageRendererFormat()
        format.scale = Self.scale
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: CGSize(width: area.width * zoom, height: area.height * zoom), format: format).image { context in
            let ctx = context.cgContext
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4000, height: 4000))
            ctx.scaleBy(x: zoom, y: zoom)
            ctx.translateBy(x: -area.minX, y: -area.minY)
            let parts = cut.map { [CGRect(x: area.minX, y: area.minY, width: area.width, height: $0 - area.minY),
                                   CGRect(x: area.minX, y: $0, width: area.width, height: area.maxY - $0)] } ?? [area]
            for part in parts {
                ctx.saveGState()
                ctx.clip(to: part)
                draw(ctx, part)
                ctx.restoreGState()
            }
        }
        let cg = try XCTUnwrap(image.cgImage)
        var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
        let ctx = CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        ctx?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return Picture(width: cg.width, height: cg.height, bytes: bytes)
    }

    /// Zooms of a phone (one page and two), of the unfolded one, and of the largest tablet.
    private let zooms: [CGFloat] = [0.2, 0.24, 0.2871, 0.3329, 0.5, 0.7371, 1]

    /// The words of a chip reach as low and as high as the same line drawn with nothing to cut it; a bar's are as high as that and end on its face.
    func testNoLetterLosesItsFoot() throws {
        for allDay in [false, true] {
            let content = try month(allDay: allDay)
            let frame = try XCTUnwrap(allDay ? content.bars.first?.frame : content.chips.first?.frame)
            let area = frame.insetBy(dx: -2, dy: -12)
            for zoom in zooms {
                let size = PaperText.fontSize(PaperText.monthChip, zoom: zoom, readable: ZoomPolicy.readableZoom(.month))
                let font = UIFont.systemFont(ofSize: size, weight: allDay ? .semibold : .medium)
                for relief in allDay ? [ReliefStyle()] : [nil, ReliefStyle()] as [ReliefStyle?] {
                    let what = "\(allDay ? "bar" : "chip") at \(zoom), \(relief == nil ? "plain" : "relief")"
                    let view = PaperView(content: .month(content), zoomScale: zoom)
                    view.relief = relief
                    let drawn = try picture(area, zoom: zoom) { ctx, dirty in MonthPaper.drawEvents(content, in: ctx, dirty: dirty, zoom: zoom, view: view) }
                    // The same line around the same middle: a bar's words stand in its face, over the side band.
                    let middle = allDay ? frame.midY - ReliefPaper.barThickness / 2 : frame.midY
                    let free = try picture(area, zoom: zoom) { _, _ in
                        PaperText.drawLine(self.title, in: CGRect(x: frame.minX + 60, y: middle - 30, width: 130, height: 60), font: font, color: .black)
                    }
                    let own = try XCTUnwrap(free.rows(0..<free.width), what)
                    // Of the chip only its title, right of the dot and the time.
                    let from = allDay ? 2 + ReliefPaper.eventStripe + size * 0.4 : 2 + size * (0.35 + 0.55 + 0.6) + PaperText.width(of: "9:00", font: .monospacedDigitSystemFont(ofSize: size, weight: .regular))
                    let left = Int((from * zoom * Self.scale).rounded(.down)), right = left + Int(PaperText.width(of: title, font: font) * zoom * Self.scale)
                    let words = try XCTUnwrap(drawn.rows(left..<right), what)
                    XCTAssertEqual(words.count, own.count, accuracy: 2, "\(what): as high as the letters are")
                    if allDay {
                        let face = (frame.maxY - ReliefPaper.barThickness - area.minY) * zoom * Self.scale
                        XCTAssertLessThanOrEqual(CGFloat(words.upperBound), face + 1, "\(what): its feet are on the face")
                        XCTAssertLessThan(CGFloat(own.upperBound - words.upperBound), 2.6 * zoom * Self.scale, "\(what): a hair higher at most")
                    } else {
                        XCTAssertEqual(words.upperBound, own.upperBound, accuracy: 1, "\(what): its feet")
                    }
                }
            }
        }
    }

    /// The feet are there too when only a part of the paper is drawn, the part under the chip; the chips keep their places and their number.
    func testAPartOfThePaperHasTheFeetOfTheChipOverIt() throws {
        let content = try month(allDay: false, count: 3), one = try XCTUnwrap(content.chips.first?.frame)
        XCTAssertEqual(content.chips.map { $0.frame.minY - one.minY }, [0, 20, 40], "a chip is 20 lu high, as ever")
        XCTAssertEqual(content.chips.map(\.frame.height), [20, 20, 20])
        let area = CGRect(x: one.minX - 2, y: one.minY - 12, width: one.width + 4, height: 84)
        for relief in [nil, ReliefStyle()] as [ReliefStyle?] {
            // Whole pixels at the cut.
            let zoom: CGFloat = 0.25
            let view = PaperView(content: .month(content), zoomScale: zoom)
            view.relief = relief
            func draw(_ ctx: CGContext, _ dirty: CGRect) { MonthPaper.drawEvents(content, in: ctx, dirty: dirty, zoom: zoom, view: view) }
            let whole = try picture(area, zoom: zoom, draw)
            for chip in content.chips { XCTAssertTrue(try picture(area, zoom: zoom, cut: chip.frame.maxY, draw) == whole, "cut at \(chip.frame.maxY), \(relief == nil ? "plain" : "relief")") }
        }
    }

    /// A chip is drawn in its frame from the readable zoom on; its ground over a picture and its place above the items are as high as it.
    func testAChipsPlaceIsItsFrameWhereItsLineFits() throws {
        let chip = try XCTUnwrap(try month(allDay: false).chips.first)
        for zoom in [1, 2, 0.8] as [CGFloat] { XCTAssertEqual(MonthPaper.chipPlace(chip.frame, zoom: zoom), chip.frame, "\(zoom)") }
        let place = MonthPaper.chipPlace(chip.frame, zoom: 0.2871)
        XCTAssertGreaterThan(place.height, chip.frame.height)
        XCTAssertLessThan(place.height, chip.frame.height + 5)
        XCTAssertEqual(place.midY, chip.frame.midY, accuracy: 0.001)
        XCTAssertEqual(place.minX, chip.frame.minX)
        XCTAssertEqual(place.width, chip.frame.width)
        let box = try XCTUnwrap(MonthPaper.chipTextBox(chip, zoom: 0.2871))
        XCTAssertEqual(box.minY, place.minY, accuracy: 0.001)
        XCTAssertEqual(box.maxY, place.maxY, accuracy: 0.001)
    }
}
