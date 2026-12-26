import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (docs/R1_7_CONTRACT.md §3.10, §3.19 MP-2', 0q-60): the first drawing of a month page with items on its events. The words
/// of the chips on items are measured (for the ground under them) on another thread while the paper is drawn; the numbers, and
/// so the picture, are those of a measurement on the main thread.
@MainActor
final class PaperItemsOpeningTests: XCTestCase {
    private var today: Date { DayKey(year: 2026, month: 10, day: 7).startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(36_000) }
    private var size: CGFloat { PaperText.fontSize(PaperText.monthChip, zoom: 1, readable: ZoomPolicy.readableZoom(.month)) }
    private var titleFont: UIFont { UIFont.systemFont(ofSize: size, weight: .medium) }

    /// A month with one timed event a day (day 1…28), the title of day n `titles[n - 1]`.
    private func month(_ titles: [String]) -> (layout: MonthPageLayout, content: PaperContent) {
        let events = titles.enumerated().map { index, title in
            let start = DayKey(year: 2026, month: 10, day: index + 1).startOfDay(in: DayKey.deviceCalendar)
            return LayoutEvent(id: "e\(index + 1)", title: title, allDay: false, start: start.addingTimeInterval(9 * 3_600), end: start.addingTimeInterval(10 * 3_600),
                               colorHex: "#3b82f6", calendarId: "c")
        }
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events, inkBottoms: [:], now: today))
        return (layout, .month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars, chips: layout.timedChips, holidayNames: [:])))
    }

    /// The page with a label over the chips of `days`, laid out over the whole paper and not drawn yet.
    private func paper(_ content: PaperContent, _ layout: MonthPageLayout, labelsOn days: [Int]) throws -> PaperView {
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: try days.map { day in
            let chip = try XCTUnwrap(layout.timedChips.first { $0.eventId == "e\(day)" }).frame
            let place = try XCTUnwrap(PaperItems.place(paperRect: chip.insetBy(dx: 12, dy: -6), layout: layout))
            return PaperItem(id: ItemHitTests.id(day), kind: .text, cell: place.cell, rect: place.rect, t: Int64(day), day: place.day, text: "a label")
        })
        let view = PaperView(content: content)
        view.contentScaleFactor = 2
        view.itemsBoard = board
        view.show(visible: CGRect(origin: .zero, size: content.size), zoom: 1, contentSize: content.size)
        return view
    }

    private func pixels(_ view: PaperView) throws -> [UInt8] {
        view.layoutIfNeeded()
        func each(_ layer: CALayer) {
            layer.displayIfNeeded()
            layer.sublayers?.forEach(each)
        }
        each(view.layer)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { view.layer.render(in: $0.cgContext) }.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return bytes
    }

    /// The layout alone (nothing drawn yet) has the words on items measured, and only those: this thread waits and does nothing.
    func testTheWordsOnItemsAreMeasuredWhileThePaperIsDrawn() throws {
        let titles = (1...28).map { "\($0) \(UUID().uuidString.prefix(6))" }
        let (layout, content) = month(titles)
        let under = [2, 7, 13, 20, 28]
        let view = try paper(content, layout, labelsOn: under)
        view.layoutIfNeeded()
        XCTAssertEqual(view.itemStage?.pieces.count, under.count)
        let deadline = Date().addingTimeInterval(20)
        let font = titleFont
        while !under.allSatisfy({ PaperText.keepsWidth(of: titles[$0 - 1], font: font) }), Date() < deadline { Thread.sleep(forTimeInterval: 0.005) }
        for day in 1...28 {
            XCTAssertEqual(PaperText.keepsWidth(of: titles[day - 1], font: font), under.contains(day), "the words of day \(day)")
        }
    }

    /// The page drawn at once, whatever is measured by then, and the page drawn when every width was there are the same picture.
    func testThePictureDoesNotDependOnWhenTheWordsWereMeasured() throws {
        let titles = (1...28).map { ["\($0) 会議", "Übergabe \($0)", "📷 \($0) photo", "A long title that does not fit \($0)"][$0 % 4] + " \(UUID().uuidString.prefix(4))" }
        let (layout, content) = month(titles)
        let days = Array(1...28)
        let atOnce = try pixels(try paper(content, layout, labelsOn: days))
        let font = titleFont
        XCTAssertTrue(titles.allSatisfy { PaperText.keepsWidth(of: $0, font: font) })
        let after = try pixels(try paper(content, layout, labelsOn: days))
        XCTAssertEqual(atOnce.count, after.count)
        XCTAssertTrue(atOnce == after, "the same pixels")
    }

    /// Widths measured on other threads while this one draws words are the numbers this one measures.
    func testWidthsMeasuredOnOtherThreadsAreTheSame() throws {
        let words = ["予定 meeting", "Übergabe", "회의", "周五会议", "à midi", "👩‍👩‍👧 дом", "10:30", "", "ﬁn • …"]
        let fonts = [titleFont, UIFont.monospacedDigitSystemFont(ofSize: size, weight: .regular), UIFont.systemFont(ofSize: size, weight: .semibold)]
        let all = (0..<600).map { n in (text: words[n % words.count] + (n % words.count == 7 ? "" : " \(n) \(UUID().uuidString.prefix(3))"), font: fonts[n % 3]) }
        let group = DispatchGroup()
        for part in 0..<3 {
            DispatchQueue.global(qos: .userInteractive).async(group: group) {
                for n in stride(from: part, to: all.count, by: 2) { _ = PaperText.keptWidth(of: all[n].text, font: all[n].font) }
            }
        }
        _ = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 100)).image { _ in
            for (n, word) in all.enumerated() {
                PaperText.drawLine(word.text, in: CGRect(x: 0, y: CGFloat(n % 90), width: 200, height: 20), font: word.font, color: .black)
            }
        }
        XCTAssertEqual(group.wait(timeout: .now() + 30), .success)
        for word in all {
            XCTAssertTrue(word.text.isEmpty || PaperText.keepsWidth(of: word.text, font: word.font))
            XCTAssertEqual(PaperText.keptWidth(of: word.text, font: word.font), PaperText.width(of: word.text, font: word.font), word.text)
        }
    }
}
