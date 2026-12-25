import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (docs/R1_7_CONTRACT.md §3.3, §3.10, §3.19, §5.4; 0q-52, 0q-53, 0q-59, 0q-61, 0q-64, 0q-69, 0q-70, 0q-71): the items
/// (photos, PDFs, text labels) on the paper and in the page's PDF.
///
/// - A paper without items makes no layer and draws as before (RI-15); the item layers are below the events layer and an
///   event's box shows over a photo (RI-21); the paper's colour is laid under the events where they meet an item, so the
///   events' words stay readable on a black and on a white photo (RI-39); `draw` never asks for a picture (RI-16).
/// - The page's PDF shows the items, opens the memo for an item alone (RI-30) and keeps a page of five full-width photos
///   within 5 MB by making the photos smaller to their frame × 2 px/pt (RI-40).
/// - The board: another board can be handed; a change of another page asks nothing of the paper (0q-53).
/// - The memory of decoded pictures (64 MB, memory warning) and the budget of 0q-61; the colours' contrast (0q-69, 0q-71).
@MainActor
final class PaperItemsDrawTests: XCTestCase {
    /// 2026-10-07, a Wednesday, 10:00 (the day page is today; Monday's event is past, Thursday's is not).
    private let today = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { today.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600) }
    private let monday = DayKey(year: 2026, month: 10, day: 5)
    /// A light event colour (its words are dark, `PaperPalette.readableText`): a past box over a black photo needs the
    /// underlay to keep 4.5:1.
    private let eventColor = "#f6bf26"

    private func sha(_ c: Character) -> String { String(repeating: c, count: 64) }

    // MARK: - Fixtures

    private func event(_ id: String, day: DayKey, from: Double, to: Double, title: String = "A") -> LayoutEvent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: title, allDay: false, start: start.addingTimeInterval(from * 3600),
                           end: start.addingTimeInterval(to * 3600), colorHex: eventColor, calendarId: "c")
    }

    private func monthContent(events: [LayoutEvent] = [], inkBottoms: [CellKey: CGFloat] = [:]) -> MonthPaperContent {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: events,
                                                               inkBottoms: inkBottoms, now: now))
        return MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars, chips: layout.timedChips, holidayNames: [:])
    }

    private func weekLayout(events: [LayoutEvent] = [], inkBottoms: [CellKey: CGFloat] = [:], first: DayKey? = nil) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: first ?? monday, events: events, inkBottoms: inkBottoms, now: now,
                                                weekStart: .monday, extraFloor: 0, freeMemo: true))
    }

    private func dayLayout(events: [LayoutEvent] = [], inkBottoms: [CellKey: CGFloat] = [:]) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: today, events: events, inkBottoms: inkBottoms, now: now))
    }

    /// An item of `kind` placed at `paperRect` of `layout` (`PaperItems.place`: its cell, its cell-relative rect, its day).
    private func item(_ kind: PaperItemKind, at paperRect: CGRect, on layout: any PageLayout, t: Int64 = 1, sha: String? = nil,
                      text: String? = nil, color: String? = nil, pages: Int? = nil) throws -> PaperItem {
        let placement = try XCTUnwrap(PaperItems.place(paperRect: paperRect, layout: layout))
        return PaperItem(id: UUID().uuidString.lowercased(), kind: kind, cell: placement.cell, rect: placement.rect, t: t,
                         day: placement.day, img: sha, pages: pages, text: text, color: color)
    }

    private func page(_ pageId: String, items: [PaperItem]) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        for (index, item) in items.enumerated() {
            page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: 1_000 + Int64(index))
        }
        return page
    }

    /// A picture of one colour (drawn here, nothing decoded).
    private func solid(_ color: UIColor, width: Int = 64, height: Int = 48) -> CGImage {
        let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        ctx.setFillColor(color.cgColor)
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        return ctx.makeImage()!
    }

    /// A big picture that JPEG compresses about as badly as a photo (a tile of noise over a gradient): 6000 × 4500 written
    /// whole at quality 0.45 is near 2 MB, so five of them unshrunk are over 5 MB.
    private func noisyPhoto(width: Int = 6000, height: Int = 4500) -> CGImage {
        let size = 256
        var state: UInt64 = 7
        var bytes = [UInt8](repeating: 255, count: size * size * 4)
        for y in 0..<size {
            for x in 0..<size {
                state = state &* 6364136223846793005 &+ 1442695040888963407
                let n = Int((state >> 33) % 49) - 24
                let base = 128 + (x - size / 2) / 8 + (y - size / 2) / 16
                let i = (y * size + x) * 4
                bytes[i] = UInt8(clamping: base + n)
                bytes[i + 1] = UInt8(clamping: base + n / 2 + 10)
                bytes[i + 2] = UInt8(clamping: base - n / 2 - 10)
            }
        }
        let tile: CGImage = bytes.withUnsafeMutableBytes { buffer in
            let ctx = CGContext(data: buffer.baseAddress, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
            return ctx.makeImage()!
        }
        let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        ctx.draw(tile, in: CGRect(x: 0, y: 0, width: size, height: size), byTiling: true)
        let colors = [UIColor(red: 0.9, green: 0.4, blue: 0.2, alpha: 0.35).cgColor, UIColor(red: 0.1, green: 0.5, blue: 0.9, alpha: 0.35).cgColor] as CFArray
        let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
        ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: width, y: height), options: [])
        return ctx.makeImage()!
    }

    /// A paper view of `content` showing the whole page at zoom 1, reading `board`, its pictures from `source`.
    private func paperView(_ content: PaperContent, board: PaperItemsBoard, source: FakeImageSource? = nil) -> PaperView {
        let view = PaperView(content: content)
        view.itemsBoard = board
        view.itemImageSource = source
        view.contentScaleFactor = 1
        view.show(visible: CGRect(origin: .zero, size: content.size), zoom: 1, contentSize: content.size)
        return view
    }

    // MARK: - Bitmaps

    private struct Bitmap {
        var bytes: [UInt8]
        var width: Int
        var height: Int
        var pixelsPerLu: CGFloat = 1
        var offsetY: CGFloat = 0

        func pixel(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int, a: Int) {
            let i = (y * width + x) * 4
            guard x >= 0, y >= 0, x < width, y < height else { return (-1, -1, -1, -1) }
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]), Int(bytes[i + 3]))
        }

        /// The pixel at paper (x, y) lu.
        func at(_ x: CGFloat, _ y: CGFloat) -> (r: Int, g: Int, b: Int, a: Int) {
            pixel(Int((x * pixelsPerLu).rounded(.down)), Int(((y + offsetY) * pixelsPerLu).rounded(.down)))
        }

        func color(_ x: CGFloat, _ y: CGFloat) -> UIColor {
            let p = at(x, y)
            return UIColor(red: CGFloat(p.r) / 255, green: CGFloat(p.g) / 255, blue: CGFloat(p.b) / 255, alpha: 1)
        }
    }

    private func bitmap(_ cg: CGImage) -> Bitmap {
        let width = cg.width, height = cg.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return Bitmap(bytes: bytes, width: width, height: height)
    }

    private func displayAll(_ layer: CALayer) {
        layer.displayIfNeeded()
        layer.sublayers?.forEach(displayAll)
    }

    /// The view as the screen composes it: its own picture (`draw`), then its child layers in their order in the view's layer
    /// (`render(in:)` of each, after they drew themselves), so the order of the layers decides what is on top.
    private func composite(_ view: PaperView) throws -> Bitmap {
        view.setNeedsLayout()
        view.layoutIfNeeded()
        for layer in view.layer.sublayers ?? [] {
            displayAll(layer)
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { context in
            view.draw(view.bounds)
            for layer in view.layer.sublayers ?? [] {
                context.cgContext.saveGState()
                context.cgContext.translateBy(x: layer.frame.minX, y: layer.frame.minY)
                layer.render(in: context.cgContext)
                context.cgContext.restoreGState()
            }
        }
        return bitmap(try XCTUnwrap(image.cgImage))
    }

    /// The first page of a PDF at 1 px per point, row 0 at the top; `offsetY` the heading, so `at` reads paper coordinates.
    private func render(pdf data: Data, heading: CGFloat) throws -> Bitmap {
        let provider = try XCTUnwrap(CGDataProvider(data: data as CFData))
        let document = try XCTUnwrap(CGPDFDocument(provider))
        let page = try XCTUnwrap(document.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        let width = Int(box.width.rounded(.up)), height = Int(box.height.rounded(.up))
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            ctx.translateBy(x: -box.minX, y: -box.minY)
            ctx.drawPDFPage(page)
        }
        return Bitmap(bytes: bytes, width: width, height: height, pixelsPerLu: 1, offsetY: heading)
    }

    private func isClose(_ p: (r: Int, g: Int, b: Int, a: Int), _ q: (Int, Int, Int), _ tolerance: Int = 12) -> Bool {
        abs(p.r - q.0) <= tolerance && abs(p.g - q.1) <= tolerance && abs(p.b - q.2) <= tolerance
    }

    private func log(_ line: String) {
        print("paper items: \(line)")
        NSLog("paper items: %@", line)
    }

    // MARK: - RI-15: no item, no layer, the same paper

    /// A paper whose board holds nothing for its page makes no layer and draws through its renderers' `draw` as before; the
    /// events part with no item lays nothing (outside the events' own shapes the canvas stays empty).
    func testPaperWithoutItemsMakesNoLayerAndLaysNothing() throws {
        let board = PaperItemsBoard()
        let events = [event("e1", day: DayKey(year: 2026, month: 10, day: 14), from: 9, to: 10)]
        let month = monthContent(events: events)
        let view = paperView(.month(month), board: board)
        let before = view.displayRequestCount
        view.layoutIfNeeded()
        XCTAssertNil(view.itemStage)
        XCTAssertTrue(view.layer.sublayers?.isEmpty ?? true)
        XCTAssertTrue(view.itemPlacements.isEmpty)
        XCTAssertEqual(view.displayRequestCount, before)

        // Another page's items on the same board change nothing here.
        let other = try item(.photo, at: CGRect(x: 100, y: 100, width: 200, height: 150), on: month.layout, sha: sha("a"))
        board.set(pageId: "month-2099-01", items: [other])
        view.layoutIfNeeded()
        XCTAssertNil(view.itemStage)
        XCTAssertEqual(view.displayRequestCount, before)

        // The events part on a clear canvas, with no item: the chip's frame keeps its empty pixels (no underlay).
        let chip = try XCTUnwrap(month.chips.first { $0.eventId == "e1" })
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        format.preferredRange = .standard
        for under in [[CGRect](), [CGRect(x: 0, y: 0, width: 10, height: 10)]] {
            let image = UIGraphicsImageRenderer(size: month.layout.size, format: format).image { context in
                MonthPaper.drawEvents(month, in: context.cgContext, dirty: CGRect(origin: .zero, size: month.layout.size), zoom: 1,
                                      view: view, under: under)
            }
            let bits = bitmap(try XCTUnwrap(image.cgImage))
            XCTAssertEqual(bits.at(chip.frame.maxX - 4, chip.frame.midY).a, 0, "nothing laid under a chip that meets no item")
        }
    }

    /// `draw` of each kind is its paper part then its events part, so the view's own picture without items is the
    /// renderer's whole page.
    func testDrawIsPaperThenEvents() throws {
        let week = weekLayout(events: [event("w1", day: monday, from: 9, to: 11)])
        let content = WeekPaperContent(layout: week)
        let view = paperView(.week(content), board: PaperItemsBoard())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let rect = CGRect(origin: .zero, size: week.size)
        let whole = UIGraphicsImageRenderer(size: week.size, format: format).image { context in
            context.cgContext.setFillColor(PaperPalette.paper.cgColor)
            context.cgContext.fill(rect)
            WeekPaper.draw(content, in: context.cgContext, dirty: rect, zoom: 1, view: view)
        }
        let parts = UIGraphicsImageRenderer(size: week.size, format: format).image { context in
            context.cgContext.setFillColor(PaperPalette.paper.cgColor)
            context.cgContext.fill(rect)
            WeekPaper.drawPaper(content, in: context.cgContext, dirty: rect, zoom: 1, view: view)
            WeekPaper.drawEvents(content, in: context.cgContext, dirty: rect, zoom: 1, view: view)
        }
        XCTAssertEqual(bitmap(try XCTUnwrap(whole.cgImage)).bytes, bitmap(try XCTUnwrap(parts.cgImage)).bytes)
    }

    // MARK: - RI-21: the items under the events

    /// With an item the view holds two child layers, the items' below the events', and a box over a photo shows over it.
    func testItemsLayerIsBelowTheEventsLayer() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.images[sha("b")] = solid(.black)
        let thursday = DayKey(year: 2026, month: 10, day: 8)
        let week = weekLayout(events: [event("w2", day: thursday, from: 9, to: 11)])
        let box = try XCTUnwrap(week.timedBoxes.first { $0.eventId == "w2" })
        let photo = try item(.photo, at: box.frame.insetBy(dx: -40, dy: -40), on: week, sha: sha("b"))
        board.set(pageId: week.pageId, items: [photo])
        let view = paperView(.week(WeekPaperContent(layout: week)), board: board, source: source)
        let stage = try XCTUnwrap(view.itemStage)
        let sublayers = try XCTUnwrap(view.layer.sublayers)
        let itemsIndex = try XCTUnwrap(sublayers.firstIndex { $0 === stage.itemsLayer })
        let eventsIndex = try XCTUnwrap(sublayers.firstIndex { $0 === stage.eventsLayer })
        XCTAssertLessThan(itemsIndex, eventsIndex, "the items' layer is below the events' layer")

        let bits = try composite(view)
        XCTAssertEqual(stage.itemLayers.count, 1)
        XCTAssertNotNil(stage.itemLayers.first?.shownImage)
        // Beside the box near its top (the now line, at 10:00 in the box's middle, is above the photo too).
        let photoOnly = bits.at(box.frame.minX - 20, box.frame.minY + 10)
        XCTAssertTrue(isClose(photoOnly, (0, 0, 0), 20), "the photo shows beside the box: \(photoOnly)")
        if let line = week.nowLine, line.x0 < box.frame.minX - 22, line.x1 > box.frame.minX - 18 {
            let onLine = bits.at(box.frame.minX - 20, line.y)
            XCTAssertGreaterThan(onLine.r, 150, "the now line shows over the photo: \(onLine)")
        }
        let onBox = bits.at(box.frame.maxX - 10, box.frame.maxY - 10)
        XCTAssertGreaterThan(onBox.r, 150, "the box shows over the photo: \(onBox)")
        XCTAssertGreaterThan(onBox.g, 120, "the box shows over the photo: \(onBox)")
    }

    // MARK: - RI-39: the underlay keeps the events readable

    /// On a black and on a white photo, the month's chip words and the week's and the day's box words (a past box too) keep
    /// 4.5:1 against what is under them.
    func testEventWordsStayReadableOverPhotos() throws {
        let readable = PaperPalette.readableText(on: eventColor)
        for (name, color) in [("black", UIColor.black), ("white", UIColor.white)] {
            let source = FakeImageSource()
            source.images[sha("c")] = solid(color)

            // The month: a chip's words are drawn on the paper (ink1).
            let chipDay = DayKey(year: 2026, month: 10, day: 14)
            let month = monthContent(events: [event("m1", day: chipDay, from: 9, to: 10)])
            let chip = try XCTUnwrap(month.chips.first { $0.eventId == "m1" })
            let monthBoard = PaperItemsBoard()
            let cell = try XCTUnwrap(month.layout.cells[.day(chipDay)])
            monthBoard.set(pageId: month.layout.pageId, items: [try item(.photo, at: cell.insetBy(dx: -20, dy: -20), on: month.layout, sha: sha("c"))])
            let monthBits = try composite(paperView(.month(month), board: monthBoard, source: source))
            // The ground of the chip's words: in the gap between the dot and the time (inside the text's box, no glyph).
            let type = PaperText.fontSize(PaperText.monthChip, zoom: 1, readable: ZoomPolicy.readableZoom(.month))
            let chipGround = monthBits.color(chip.frame.minX + type * (0.35 + 0.55 + 0.15), chip.frame.midY)
            let chipContrast = PaperItemStyle.contrast(chipGround, PaperPalette.ink1)
            log("month chip on \(name): \(String(format: "%.2f", chipContrast))")
            XCTAssertGreaterThanOrEqual(chipContrast, 4.5, "month chip on a \(name) photo")
            // 0q-70: the underlay is the words' box, not the chip's whole frame: the photo shows right of a short title.
            let box = try XCTUnwrap(MonthPaper.chipTextBox(chip, zoom: 1))
            XCTAssertLessThan(box.maxX, chip.frame.maxX - 6, "a short title's box ends well inside its frame")
            let beside = monthBits.at(chip.frame.maxX - 3, chip.frame.midY)
            let photo = name == "black" ? (0, 0, 0) : (255, 255, 255)
            XCTAssertTrue(isClose(beside, photo, 20), "the \(name) photo shows beside the chip's words: \(beside)")

            // The week and the day: a past box (drawn at 0.75 × 0.85) and a box to come.
            let thursday = DayKey(year: 2026, month: 10, day: 8)
            let week = weekLayout(events: [event("past", day: monday, from: 9, to: 11), event("next", day: thursday, from: 9, to: 11)])
            let day = dayLayout(events: [event("past", day: today, from: 6, to: 8), event("next", day: today, from: 13, to: 15)])
            for (kind, layout, content) in [("week", week as any PageLayout, PaperContent.week(WeekPaperContent(layout: week))),
                                            ("day", day as any PageLayout, PaperContent.day(DayPaperContent(layout: day)))] {
                let boxes = kind == "week" ? week.timedBoxes : day.timedBoxes
                let board = PaperItemsBoard()
                let photos = try boxes.enumerated().map { index, box in
                    try item(.photo, at: box.frame.insetBy(dx: -30, dy: -30), on: layout, t: Int64(index + 1), sha: sha("c"))
                }
                board.set(pageId: layout.pageId, items: photos)
                let bits = try composite(paperView(content, board: board, source: source))
                for box in boxes {
                    let ground = bits.color(box.frame.maxX - 10, box.frame.maxY - 10)
                    let alpha: CGFloat = box.isPast ? 0.75 : 1
                    var gr: CGFloat = 0, gg: CGFloat = 0, gb: CGFloat = 0, ga: CGFloat = 0
                    var tr: CGFloat = 0, tg: CGFloat = 0, tb: CGFloat = 0, ta: CGFloat = 0
                    ground.getRed(&gr, green: &gg, blue: &gb, alpha: &ga)
                    readable.getRed(&tr, green: &tg, blue: &tb, alpha: &ta)
                    let words = UIColor(red: tr * alpha + gr * (1 - alpha), green: tg * alpha + gg * (1 - alpha),
                                        blue: tb * alpha + gb * (1 - alpha), alpha: 1)
                    let contrast = PaperItemStyle.contrast(ground, words)
                    log("\(kind) \(box.isPast ? "past" : "next") box on \(name): \(String(format: "%.2f", contrast))")
                    XCTAssertGreaterThanOrEqual(contrast, 4.5, "\(kind) \(box.isPast ? "past" : "next") box on a \(name) photo")
                }
                XCTAssertTrue(boxes.contains { $0.isPast }, "a past box is measured on the \(kind)")
            }
        }
    }

    // MARK: - RI-16: no picture asked in draw

    /// The view's `draw` and the events layer's drawing ask for no picture; the layout of the layers does (once per item over
    /// the window), at the budget's size.
    func testDrawAsksForNoPicture() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.images[sha("d")] = solid(.red)
        let month = monthContent()
        let photo = try item(.photo, at: CGRect(x: 220, y: 300, width: 300, height: 200), on: month.layout, t: 1, sha: sha("d"))
        let pdf = try item(.pdf, at: CGRect(x: 620, y: 300, width: 300, height: 400), on: month.layout, t: 2, sha: sha("e"), pages: 12)
        let label = try item(.text, at: CGRect(x: 920, y: 300, width: 192, height: 60), on: month.layout, t: 3, text: "AB", color: "sky")
        board.set(pageId: month.layout.pageId, items: [photo, pdf, label])
        let view = paperView(.month(month), board: board, source: source)
        view.layoutIfNeeded()
        let stage = try XCTUnwrap(view.itemStage)
        XCTAssertEqual(source.calls, 2, "the photo and the PDF are asked for at layout")
        XCTAssertEqual(stage.itemLayers.count, 3)

        let asked = PaperItemImages.requestCount
        let calls = source.calls
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        _ = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { context in
            view.draw(view.bounds)
            stage.eventsLayer.draw(in: context.cgContext)
            for layer in stage.itemLayers {
                layer.draw(in: context.cgContext)
                layer.badge?.draw(in: context.cgContext)
            }
        }
        XCTAssertEqual(PaperItemImages.requestCount, asked, "draw asks for no picture")
        XCTAssertEqual(source.calls, calls, "draw asks the source for nothing")

        // The budget: one picture of the window gets at most what it covers on the screen.
        XCTAssertEqual(source.asked.max() ?? 0, 400, accuracy: 0.5)
    }

    // MARK: - The frame of a picture that has not arrived

    /// Without the picture the layer draws its frame; when it arrives (`didArrive`) the layer takes it without a redraw of
    /// the paper.
    func testFrameUntilThePictureArrives() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.status = .notArrived
        let day = dayLayout()
        let photo = try item(.photo, at: CGRect(x: 200, y: 400, width: 300, height: 200), on: day, sha: sha("f"))
        board.set(pageId: day.pageId, items: [photo])
        let view = paperView(.day(DayPaperContent(layout: day)), board: board, source: source)
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        XCTAssertTrue(layer.showsPlaceholder)
        XCTAssertNil(layer.shownImage)
        let bits = try composite(view)
        // The corner of the frame is the paper's colour; the mark and the words are in the grey (#5f5a52) inside.
        XCTAssertTrue(isClose(bits.at(210, 410), (0xff, 0xfd, 0xf8), 6))
        var grey = 0
        for y in 405..<595 {
            for x in 205..<495 where isClose(bits.at(CGFloat(x), CGFloat(y)), (0x5f, 0x5a, 0x52), 10) {
                grey += 1
            }
        }
        XCTAssertGreaterThan(grey, 20, "the mark and the words are drawn in the grey")
        XCTAssertEqual(layer.placeholderStatus, .notArrived)

        let count = view.displayRequestCount
        let image = solid(.green)
        source.images[sha("f")] = image
        NotificationCenter.default.post(name: PaperItemImages.didArrive, object: nil, userInfo: [PaperItemImages.shaKey: sha("f")])
        view.layoutIfNeeded()
        XCTAssertFalse(layer.showsPlaceholder)
        XCTAssertTrue(layer.shownImage === image)
        XCTAssertEqual(view.displayRequestCount, count, "a picture's arrival does not redraw the paper")
    }

    /// The words in the frame follow the source (`statusDidChange`) without a redraw of the paper and without a scroll.
    func testTheFramesWordsFollowTheStatus() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.status = .notArrived
        let day = dayLayout()
        let photo = try item(.photo, at: CGRect(x: 200, y: 400, width: 300, height: 200), on: day, sha: sha("f"))
        board.set(pageId: day.pageId, items: [photo])
        let view = paperView(.day(DayPaperContent(layout: day)), board: board, source: source)
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        XCTAssertEqual(layer.placeholderStatus, .notArrived)
        let count = view.displayRequestCount
        source.status = .missingInCloud
        NotificationCenter.default.post(name: PaperItemImages.statusDidChange, object: nil, userInfo: [PaperItemImages.shaKey: sha("e")])
        view.layoutIfNeeded()
        XCTAssertEqual(layer.placeholderStatus, .notArrived, "another picture's")
        NotificationCenter.default.post(name: PaperItemImages.statusDidChange, object: nil, userInfo: [PaperItemImages.shaKey: sha("f")])
        view.layoutIfNeeded()
        XCTAssertEqual(layer.placeholderStatus, .missingInCloud)
        XCTAssertTrue(layer.needsDisplay(), "the frame alone is drawn again")
        XCTAssertEqual(view.displayRequestCount, count)
    }

    /// The whole way (the page first, the photo later): the paper says 「まだ届いていません」, then 「元の写真が iCloud に
    /// ありません」 when the first tries are used up, and shows the picture when 「今すぐ同期」 finds it. Nobody touches the paper.
    func testThePaperFollowsAPhotoThatComesLater() async throws {
        let data = try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 384), type: "public.jpeg"))
        let photoSha = PhotoImport.sha256(data)
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let board = PaperItemsBoard()
        let day = dayLayout()
        board.set(pageId: day.pageId, items: [try item(.photo, at: CGRect(x: 200, y: 400, width: 300, height: 225), on: day, sha: photoSha)])
        let view = paperView(.day(DayPaperContent(layout: day)), board: board)
        view.itemImageSource = rig.store
        view.setNeedsLayout()
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        await sync.scan(pages: [MediaFixtures.page("d1-2026-12-01", photos: [photoSha])])
        await rig.settle()
        await rig.pass(719)
        view.layoutIfNeeded()
        XCTAssertEqual(layer.placeholderStatus, .notArrived, "asked five times in 11 minutes 59 seconds")
        await rig.pass(1)
        view.layoutIfNeeded()
        XCTAssertEqual(layer.placeholderStatus, .missingInCloud)
        await rig.pass(60)
        rig.cloud.simulateRemoteSave(name: rig.name(photoSha), body: data, thumb: data, w: 512, h: 384, created: nil)
        await sync.syncNow(.tap)
        for _ in 0..<500 where layer.showsPlaceholder {
            try await Task.sleep(nanoseconds: 10_000_000)
            view.layoutIfNeeded()
        }
        XCTAssertNil(layer.placeholderStatus, "the picture, without a touch")
        XCTAssertFalse(rig.store.hasBody(photoSha), "the thumbnail alone")
    }

    // MARK: - Words on an overview

    /// The PDF's badge on the screen: as on the paper while it is big enough; its words never under 9 pt, never over half of the
    /// item; a page sign without words where they do not fit, nothing on a tiny item; always inside the item.
    func testThePDFsBadgeStaysReadableAtEveryZoom() throws {
        let day = dayLayout()
        var words = 0, signs = 0, none = 0
        for pages in [3, 12, 240] {
            for side: CGFloat in [44, 100, 150, 300, 700] {
                let pdf = try item(.pdf, at: CGRect(x: 40, y: 300, width: side, height: side * 1.2), on: day, sha: sha("e"), pages: pages)
                for zoom: CGFloat in [0.15, 0.3, 0.45, 0.6, 0.82, 1, 1.5, 2.5, 4] {
                    let size = CGSize(width: side * zoom, height: side * 1.2 * zoom)
                    let place = "\(pages) pages, \(side) lu, zoom \(zoom)"
                    guard let badge = PaperItemDrawing.screenBadge(pdf, size: size, zoom: zoom) else {
                        none += 1
                        XCTAssertLessThan(size.width, 44, place)
                        continue
                    }
                    XCTAssertTrue(CGRect(origin: .zero, size: size).contains(badge.rect), place)
                    XCTAssertLessThanOrEqual(badge.rect.width, size.width * 0.5 + 0.001, place)
                    guard let scale = badge.scale else {
                        signs += 1
                        continue
                    }
                    words += 1
                    XCTAssertGreaterThanOrEqual(PaperItemDrawing.badgeFont.pointSize * scale, 9 - 0.001, place)
                    if zoom >= 0.82, let paper = PaperItemDrawing.badgeRect(pdf, in: CGRect(x: 0, y: 0, width: side, height: side * 1.2)),
                       paper.width <= side * 0.5 {
                        XCTAssertEqual(scale, zoom, accuracy: 0.0001, place)
                        XCTAssertEqual(badge.rect.minX, paper.minX * zoom, accuracy: 0.01, place)
                        XCTAssertEqual(badge.rect.minY, paper.minY * zoom, accuracy: 0.01, place)
                    }
                }
            }
        }
        XCTAssertGreaterThan(words, 30)
        XCTAssertGreaterThan(signs, 10)
        XCTAssertGreaterThan(none, 5)
    }

    /// A portrait page of A4 just pasted on an iPhone (40 % of the paper seen, 113.7 pt wide on a 402 pt screen, by its own rule)
    /// says its page count, up to three digits, in every language's words; half that size only the page sign; and a low PDF (a
    /// banner) without room for the words' height keeps to its own height.
    func testAFreshlyPastedPDFSaysItsPages() throws {
        let day = dayLayout()
        for pages in [1, 9, 12, 88, 240, 888] {
            let pdf = try item(.pdf, at: CGRect(x: 40, y: 300, width: 270, height: 382), on: day, sha: sha("e"), pages: pages)
            let shown = try XCTUnwrap(PaperItemDrawing.screenBadge(pdf, size: CGSize(width: 113.7, height: 160.8), zoom: 113.7 / 270))
            XCTAssertNotNil(shown.scale, "\(pages) pages")
            let small = try XCTUnwrap(PaperItemDrawing.screenBadge(pdf, size: CGSize(width: 57, height: 80), zoom: 57 / 270))
            XCTAssertNil(small.scale, "\(pages) pages, half as big")
            let line = PaperItemDrawing.badgeFont.lineHeight + 4
            for height: CGFloat in [12, 18, 24, 40] {
                guard let low = PaperItemDrawing.screenBadge(pdf, size: CGSize(width: 300, height: height), zoom: 0.4) else {
                    XCTAssertLessThan(height, 24, "\(pages) pages, \(height) pt high")
                    continue
                }
                XCTAssertLessThanOrEqual(low.rect.maxY, height, "\(pages) pages, \(height) pt high")
                XCTAssertGreaterThanOrEqual(low.rect.height, low.scale == nil ? 16 : line * 9 / 11 - 0.01)
            }
        }
    }

    /// The layer of a frame draws its words for the zoom it is shown at (not the paper's, which nobody could read there).
    func testTheFramesLayerDrawsForItsZoom() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.status = .notArrived
        let month = monthContent()
        let zoom: CGFloat = 0.3
        let rect = CGRect(x: 220, y: 300, width: 500, height: 375)
        board.set(pageId: month.layout.pageId, items: [try item(.photo, at: rect, on: month.layout, t: 1, sha: sha("e"))])
        let view = paperView(.month(month), board: board, source: source)
        let size = CGSize(width: month.layout.size.width * zoom, height: month.layout.size.height * zoom)
        view.show(visible: CGRect(origin: .zero, size: size), zoom: zoom, contentSize: size)
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        func bits(_ draw: @escaping (CGContext) -> Void) throws -> Data {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            let image = UIGraphicsImageRenderer(size: CGSize(width: 150, height: 113), format: format).image { draw($0.cgContext) }
            return try XCTUnwrap(image.cgImage?.dataProvider?.data as Data?)
        }
        let shown = try bits { layer.draw(in: $0) }
        func frame(_ drawn: CGFloat) throws -> Data {
            try bits { ctx in
                UIGraphicsPushContext(ctx)
                defer { UIGraphicsPopContext() }
                ctx.scaleBy(x: zoom, y: zoom)
                PaperItemDrawing.drawPlaceholder(.photo, status: .notArrived, in: CGRect(origin: .zero, size: rect.size), ctx: ctx, zoom: drawn)
            }
        }
        XCTAssertNotEqual(try frame(zoom), try frame(1), "the words are bigger on the paper")
        XCTAssertEqual(shown, try frame(zoom))
    }

    /// The layer of a PDF on a small zoom carries that badge, drawn at its size on the screen.
    func testTheBadgesLayerOnAnOverview() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        source.images[sha("e")] = solid(.red)
        let month = monthContent()
        let pdf = try item(.pdf, at: CGRect(x: 220, y: 300, width: 480, height: 560), on: month.layout, t: 1, sha: sha("e"), pages: 3)
        board.set(pageId: month.layout.pageId, items: [pdf])
        let view = paperView(.month(month), board: board, source: source)
        for zoom: CGFloat in [1, 0.3] {
            let size = CGSize(width: month.layout.size.width * zoom, height: month.layout.size.height * zoom)
            view.show(visible: CGRect(origin: .zero, size: size), zoom: zoom, contentSize: size)
            view.layoutIfNeeded()
            let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
            let badge = try XCTUnwrap(layer.badge as? PaperItemBadgeLayer, "zoom \(zoom)")
            let line = PaperItemDrawing.badgeFont.lineHeight + 4
            XCTAssertEqual(badge.frame.height, line * max(zoom, 9 / 11), accuracy: 0.01, "zoom \(zoom)")
            XCTAssertEqual(try XCTUnwrap(badge.scale), max(zoom, 9 / 11), accuracy: 0.0001)
        }
    }

    /// The words of a frame: as on the paper while they are big enough; never under 9 pt on the screen; where they do not fit, a
    /// cloud. The page's PDF knows neither.
    func testTheFramesWordsStayReadableAtEveryZoom() {
        for status in [PaperItemImageStatus.notArrived, .missingInCloud] {
            var words = 0, clouds = 0
            for width: CGFloat in [44, 100, 200, 400, 700] {
                let rect = CGRect(x: 0, y: 0, width: width, height: width * 0.75)
                let paper = PaperItemDrawing.placeholder(.photo, status: status, in: rect)
                XCTAssertEqual(paper.symbol, "photo", "the PDF's frame keeps its mark")
                XCTAssertEqual(paper.unit, 1)
                for zoom: CGFloat in [0.15, 0.3, 0.45, 0.6, 0.75, 1, 2, 4] {
                    let place = "\(status) \(width) lu, zoom \(zoom)"
                    let shown = PaperItemDrawing.placeholder(.photo, status: status, in: rect, zoom: zoom)
                    let pt = PaperItemDrawing.Placeholder.font.pointSize * shown.unit * zoom
                    XCTAssertGreaterThanOrEqual(pt, 9 - 0.001, place)
                    if shown.words != nil {
                        words += 1
                        XCTAssertEqual(shown.symbol, "photo", place)
                        XCTAssertGreaterThanOrEqual(shown.line.minX * shown.unit, rect.minX, place)
                        XCTAssertLessThanOrEqual(shown.line.maxY * shown.unit, rect.maxY, place)
                        if zoom >= 0.75, paper.words != nil { XCTAssertEqual(shown, paper, place) }
                    } else {
                        clouds += 1
                        XCTAssertEqual(shown.symbol, PaperItemDrawing.placeholderSign(status), place)
                        XCTAssertNotNil(UIImage(systemName: shown.symbol), place)
                        XCTAssertLessThanOrEqual(shown.mark.height * shown.unit, rect.height, place)
                    }
                }
            }
            XCTAssertGreaterThan(words, 5, "\(status)")
            XCTAssertGreaterThan(clouds, 5, "\(status)")
        }
        // A narrow frame has no words on the paper; zoomed in there is room for them on the screen.
        let narrow = CGRect(x: 0, y: 0, width: 92, height: 130)
        XCTAssertNil(PaperItemDrawing.placeholder(.photo, status: .notArrived, in: narrow).words)
        XCTAssertNil(PaperItemDrawing.placeholder(.photo, status: .notArrived, in: narrow, zoom: 0.8).words)
        XCTAssertNotNil(PaperItemDrawing.placeholder(.photo, status: .notArrived, in: narrow, zoom: 3).words)
        XCTAssertNil(PaperItemDrawing.placeholderSign(.loading), "a picture on its way from this device says nothing")
        XCTAssertEqual(PaperItemDrawing.placeholder(.pdf, status: .loading, in: CGRect(x: 0, y: 0, width: 60, height: 60), zoom: 0.3).symbol, "doc")
    }

    /// The page's PDF draws a PDF item's badge in the paper's units, whatever the screen shows: here the screen has no room for
    /// the words, the paper has.
    func testThePagePDFKeepsThePapersBadge() throws {
        let month = monthContent()
        let rect = CGRect(x: 220, y: 300, width: 82, height: 115)
        let pdf = try item(.pdf, at: rect, on: month.layout, t: 1, sha: sha("1"), pages: 3)
        XCTAssertNil(try XCTUnwrap(PaperItemDrawing.screenBadge(pdf, size: rect.size, zoom: 1)).scale)
        let badge = try XCTUnwrap(PaperItemDrawing.badgeRect(pdf, in: rect))
        XCTAssertEqual(badge.height, PaperItemDrawing.badgeFont.lineHeight + 4, accuracy: 0.01)
        let ink = page(month.layout.pageId, items: [pdf])
        let items = PDFPageItems(page: ink, layout: month.layout, images: [sha("1"): solid(.red)])
        let bits = try render(pdf: PDFPageRenderer.render(.month(month), page: ink, title: "T", items: items),
                              heading: PDFPageRenderer.headingHeight(.month(month)))
        for x in [badge.minX + 2, badge.maxX - 2] {
            XCTAssertTrue(isClose(bits.at(x, badge.minY + 2), (255, 255, 255), 12), "white at \(x): \(bits.at(x, badge.minY + 2))")
        }
        XCTAssertTrue(isClose(bits.at(badge.minX - 4, badge.midY), (255, 0, 0), 30), "the page beside it")
    }

    // MARK: - Contrast of the colours (0q-69, 0q-71)

    func testLabelBadgeAndGreyContrast() {
        for color in LabelColor.allCases {
            let contrast = PaperItemStyle.contrast(PaperItemStyle.labelText, PaperItemStyle.face(color))
            log("label \(color.rawValue): \(String(format: "%.2f", contrast))")
            XCTAssertGreaterThanOrEqual(contrast, 7, "label words on \(color.rawValue)")
        }
        XCTAssertGreaterThanOrEqual(PaperItemStyle.contrast(PaperItemStyle.grey, PaperItemStyle.badge), 4.5, "the PDF's badge")
        XCTAssertGreaterThanOrEqual(PaperItemStyle.contrast(PaperItemStyle.grey, PaperPalette.paper), 4.5, "the grey on the paper")
        XCTAssertEqual(PaperItemStyle.faceHex(.yellow), "#f6ecc9")
        XCTAssertEqual(PaperItemStyle.edgeHex(.stone), "#c8c1b4")
    }

    // MARK: - The page's PDF

    /// The page's PDF shows a photo, a label and a PDF's badge where they lie; without items it is the page as before.
    func testPagePDFShowsItems() throws {
        let month = monthContent()
        let photo = try item(.photo, at: CGRect(x: 220, y: 300, width: 300, height: 200), on: month.layout, t: 1, sha: sha("1"))
        let label = try item(.text, at: CGRect(x: 820, y: 300, width: 192, height: 80), on: month.layout, t: 2, text: "AB", color: "rose")
        let ink = page(month.layout.pageId, items: [photo, label])
        let items = PDFPageItems(page: ink, layout: month.layout, images: [sha("1"): solid(.red)])
        XCTAssertEqual(items.items.count, 2)
        let data = PDFPageRenderer.render(.month(month), page: ink, title: "T", items: items)
        XCTAssertFalse(data.isEmpty)
        let heading = PDFPageRenderer.headingHeight(.month(month))
        let bits = try render(pdf: data, heading: heading)
        XCTAssertTrue(isClose(bits.at(370, 400), (255, 0, 0), 30), "the photo: \(bits.at(370, 400))")
        XCTAssertTrue(isClose(bits.at(830, 370), (0xf4, 0xdc, 0xd8), 10), "the label's face: \(bits.at(830, 370))")

        // No item (nil, or an empty list): the same pixels.
        let plain = try render(pdf: PDFPageRenderer.render(.month(month), page: ink, title: "T"), heading: heading)
        let empty = try render(pdf: PDFPageRenderer.render(.month(month), page: ink, title: "T", items: PDFPageItems(items: [])), heading: heading)
        XCTAssertEqual(plain.bytes, empty.bytes)
        XCTAssertTrue(isClose(plain.at(370, 400), (0xff, 0xfd, 0xf8), 12))
    }

    // MARK: - RI-30: an item alone opens the memo in the PDF

    /// A photo alone in the month's memo, the week's and the day's free memo: the PDF holds the memo and the photo; without
    /// `itemBottoms` the rectangle is the old one (no handwriting: no memo).
    func testPhotoAloneInTheMemoIsInThePDF() throws {
        let red = solid(.red)
        // The month.
        let month = monthContent()
        let memo = month.layout.memo
        let monthPhoto = try item(.photo, at: CGRect(x: 100, y: memo.minY + 40, width: 300, height: 200), on: month.layout, sha: sha("2"))
        XCTAssertEqual(monthPhoto.cell, CellKey.memo.raw)
        let monthPage = page(month.layout.pageId, items: [monthPhoto])
        let overview = PDFPageRenderer.paperRect(.month(month), page: monthPage)
        XCTAssertEqual(overview.height, memo.minY, accuracy: 0.01, "no handwriting, no itemBottoms: the overview")
        let bottoms = try XCTUnwrap(PaperItemsGrowth.pdfBottoms(of: monthPage, layout: month.layout))
        let withMemo = PDFPageRenderer.paperRect(.month(month), page: monthPage, itemBottoms: bottoms)
        XCTAssertGreaterThan(withMemo.height, memo.minY + 240, "the memo is in, below the photo")
        let monthData = PDFPageRenderer.render(.month(month), page: monthPage, title: "T", itemBottoms: bottoms,
                                               items: PDFPageItems(page: monthPage, layout: month.layout, images: [sha("2"): red]))
        let monthBits = try render(pdf: monthData, heading: PDFPageRenderer.headingHeight(.month(month)))
        XCTAssertEqual(CGFloat(monthBits.height), PDFPageRenderer.headingHeight(.month(month)) + withMemo.height, accuracy: 1)
        XCTAssertTrue(isClose(monthBits.at(250, memo.minY + 140), (255, 0, 0), 30), "the month's memo photo")

        // The week and the day: a photo alone in the free memo below 24:00.
        let weekEmpty = weekLayout()
        let weekPhoto = try item(.photo, at: CGRect(x: 100, y: weekEmpty.extra.minY + 40, width: 300, height: 200), on: weekEmpty, sha: sha("3"))
        XCTAssertEqual(weekPhoto.cell, CellKey.extra.raw)
        let dayEmpty = dayLayout()
        let dayPhoto = try item(.photo, at: CGRect(x: 100, y: dayEmpty.extra.minY + 40, width: 300, height: 200), on: dayEmpty, sha: sha("3"))
        XCTAssertEqual(dayPhoto.cell, CellKey.extra.raw)
        for (kind, photo, pageId) in [(PageKind.week, weekPhoto, weekEmpty.pageId), (.day, dayPhoto, dayEmpty.pageId)] {
            let inkPage = page(pageId, items: [photo])
            let screen = PaperItemsGrowth.screenBottoms(of: inkPage, kind: kind)
            XCTAssertEqual(screen[.extra] ?? 0, photo.rect.maxY, accuracy: 0.11, "the screen's free memo grows with the item")
            let content: PaperContent = kind == .week ? .week(WeekPaperContent(layout: weekLayout(inkBottoms: screen)))
                : .day(DayPaperContent(layout: dayLayout(inkBottoms: screen)))
            let layout = content.layout
            let gridBottom = ZoomPolicy.overviewSize(layout).height
            XCTAssertEqual(PDFPageRenderer.paperRect(content, page: inkPage).height, gridBottom, accuracy: 0.01, "\(kind): without itemBottoms, the 24 hours")
            let items = PDFPageItems(page: inkPage, layout: layout, images: [sha("3"): red])
            XCTAssertNotNil(items.bottoms?[.extra])
            let rect = PDFPageRenderer.paperRect(content, page: inkPage, itemBottoms: items.bottoms)
            XCTAssertGreaterThan(rect.height, gridBottom + 240, "\(kind): the free memo is in")
            let data = PDFPageRenderer.render(content, page: inkPage, title: "T", items: items)
            let bits = try render(pdf: data, heading: PDFPageRenderer.headingHeight(content))
            let center = try XCTUnwrap(PaperItems.paperRect(of: photo, layout: layout))
            XCTAssertTrue(isClose(bits.at(center.midX, center.midY), (255, 0, 0), 30), "\(kind): the memo's photo \(bits.at(center.midX, center.midY))")
        }
    }

    // MARK: - RI-40: five full-width photos within 5 MB

    /// A month page of five photos as wide as the page (each 6000 × 4500 px, partly over one another): every photo is made
    /// smaller to its frame × 2 px/pt and the page's PDF stays within 5 MB. The frames differ in height, so the five JPEGs
    /// differ (CoreGraphics keeps one copy of the same picture drawn twice in a PDF); written whole, they weigh near 8 MB at
    /// 0.45.
    func testFiveFullWidthPhotosStayWithinFiveMegabytes() throws {
        let month = monthContent()
        let tallest: CGFloat = 1050
        let step = max(40, (month.layout.memo.minY - tallest) / 4)
        let photo = noisyPhoto()
        var images: [String: CGImage] = [:]
        var items: [PaperItem] = []
        for index in 0..<5 {
            let key = sha(Character(String(index + 4)))
            images[key] = photo
            let rect = CGRect(x: 0, y: CGFloat(index) * step, width: 1400, height: tallest - 40 * CGFloat(index))
            items.append(try item(.photo, at: rect, on: month.layout, t: Int64(index + 1), sha: key))
        }
        let inkPage = page(month.layout.pageId, items: items)
        let pageItems = PDFPageItems(page: inkPage, layout: month.layout, images: images)
        let view = PaperView(content: .month(month))
        view.itemsOverride = [month.layout.pageId: pageItems.items]
        let placements = view.itemPlacements
        XCTAssertEqual(PaperItemsCPU.shown(placements).count, 5, "no photo is wholly under another")
        let pictures = PaperItemsCPU.pdfPictures(placements, images: images)
        for picture in pictures.pictures.values {
            XCTAssertLessThanOrEqual(CGFloat(picture.width), (1400 - 2 * PaperItemStyle.border) * PaperItemsCPU.pdfPixelsPerPoint + 1)
        }
        let start = Date()
        let data = PDFPageRenderer.render(.month(month), page: inkPage, title: "T", items: pageItems)
        log("five full-width photos: JPEG \(pictures.bytes) bytes, PDF \(data.count) bytes, \(String(format: "%.2f", Date().timeIntervalSince(start))) s")
        XCTAssertFalse(data.isEmpty)
        XCTAssertLessThanOrEqual(data.count, 5_000_000)
    }

    // MARK: - The board (0q-53)

    /// Another board is drawn when handed; the shared board is not read then.
    func testAnotherBoardIsDrawn() throws {
        let week = weekLayout()
        let photo = try item(.photo, at: CGRect(x: 200, y: 300, width: 300, height: 200), on: week, sha: sha("9"))
        let full = PaperItemsBoard()
        full.set(pageId: week.pageId, items: [photo])
        let view = paperView(.week(WeekPaperContent(layout: week)), board: PaperItemsBoard())
        XCTAssertNil(view.itemStage)
        let count = view.displayRequestCount
        view.itemsBoard = full
        XCTAssertNotNil(view.itemStage)
        XCTAssertEqual(view.itemPlacements.map(\.item.id), [photo.id])
        XCTAssertEqual(view.displayRequestCount, count + 1, "the paper is drawn again without its events once")
        // The PDF's own items win over the board.
        view.itemsOverride = [week.pageId: []]
        XCTAssertNil(view.itemStage)
    }

    /// A change on the board redraws only the papers of its pages: another page's change asks nothing; this page's items
    /// changing among themselves move the layers only (no redraw of the paper).
    func testBoardChangeOnlyForOwnPages() throws {
        let board = PaperItemsBoard()
        let day = dayLayout()
        let view = paperView(.day(DayPaperContent(layout: day)), board: board)
        let start = view.displayRequestCount
        let a = try item(.text, at: CGRect(x: 100, y: 300, width: 192, height: 60), on: day, t: 1, text: "A")
        let b = try item(.text, at: CGRect(x: 400, y: 300, width: 192, height: 60), on: day, t: 2, text: "B")
        board.set(pageId: "day-2099-01-01", items: [a])
        XCTAssertNil(view.itemStage)
        XCTAssertEqual(view.displayRequestCount, start, "another page's change asks nothing")
        board.set(pageId: day.pageId, items: [a])
        XCTAssertNotNil(view.itemStage)
        XCTAssertEqual(view.displayRequestCount, start + 1)
        board.set(pageId: day.pageId, items: [b, a])
        XCTAssertEqual(view.itemPlacements.map(\.item.id), [a.id, b.id], "bottom first: t, then id")
        XCTAssertEqual(view.displayRequestCount, start + 1, "the layers move, the paper is not redrawn")
        board.removeAll()
        XCTAssertNil(view.itemStage)
        XCTAssertTrue(view.layer.sublayers?.isEmpty ?? true)
        XCTAssertEqual(view.displayRequestCount, start + 2, "the paper is drawn whole again")
    }

    /// The joined window draws the items of its second page at that page's slot (read from the board by its page id).
    func testJoinedWindowDrawsTheSecondPagesItems() throws {
        let first = weekLayout()
        let second = weekLayout(first: DayKey(year: 2026, month: 10, day: 12))
        let span = try XCTUnwrap(PaperSpan(pages: [.week(WeekPaperContent(layout: first)), .week(WeekPaperContent(layout: second))],
                                           bands: [first.allDayBand, second.allDayBand], focus: 0))
        let photo = try item(.photo, at: CGRect(x: 200, y: 300, width: 300, height: 200), on: second, sha: sha("7"))
        let board = PaperItemsBoard()
        board.set(pageId: second.pageId, items: [photo])
        let view = PaperView(content: .week(WeekPaperContent(layout: first)))
        view.itemsBoard = board
        view.span = span
        let placement = try XCTUnwrap(view.itemPlacements.first)
        XCTAssertEqual(placement.slot, 1)
        XCTAssertEqual(placement.rect.minX, placement.pageRect.minX + span.origin(ofSlot: 1), accuracy: 0.01)
        XCTAssertNotNil(view.itemStage)
    }

    // MARK: - The memory of pictures and the budget (0q-61)

    func testCacheKeepsWithinItsLimitAndEmptiesOnMemoryWarning() {
        // Its own notification centre: the app's other observers of the system's memory warning are not woken.
        let center = NotificationCenter()
        let cache = PaperImageCache(limit: 4 * 1024 * 1024, center: center)
        let big = solid(.blue, width: 1024, height: 384)      // 1.5 MB
        let huge = solid(.blue, width: 1024, height: 1100)    // over the limit
        cache.insert(big, sha: sha("a"))
        cache.insert(solid(.red, width: 1024, height: 384), sha: sha("b"))
        XCTAssertNotNil(cache.image(sha: sha("a"), pixels: 1024))
        cache.insert(solid(.green, width: 1024, height: 384), sha: sha("c"))
        XCTAssertLessThanOrEqual(cache.totalCost, cache.limit)
        XCTAssertNil(cache.anyImage(sha: sha("b")), "the least recently used goes first")
        XCTAssertNotNil(cache.anyImage(sha: sha("a")))
        XCTAssertNil(cache.image(sha: sha("a"), pixels: 2048), "too small for the size asked")
        cache.insert(huge, sha: sha("d"))
        XCTAssertNil(cache.anyImage(sha: sha("d")), "a picture over the limit is not held")
        center.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        XCTAssertEqual(cache.count, 0)
        XCTAssertEqual(cache.totalCost, 0)

        // The seam the warning goes through, called directly.
        cache.insert(big, sha: sha("a"))
        XCTAssertEqual(cache.count, 1)
        cache.handleMemoryWarning()
        XCTAssertEqual(cache.count, 0)
    }

    /// A picture held whole (its original is smaller than the size asked) serves any bigger ask, so a small original is not
    /// decoded again and again; one not held whole is asked again.
    func testCacheServesAWholePictureAtAnySize() {
        let cache = PaperImageCache(followsMemoryWarnings: false)
        cache.insert(solid(.red, width: 300, height: 200), sha: sha("a"), whole: true)
        cache.insert(solid(.red, width: 300, height: 200), sha: sha("b"))
        XCTAssertNotNil(cache.image(sha: sha("a"), pixels: 2048))
        XCTAssertNil(cache.image(sha: sha("b"), pixels: 2048))
        XCTAssertNotNil(cache.image(sha: sha("b"), pixels: 300))
        XCTAssertEqual(PaperImageBudget.cost(of: solid(.red, width: 300, height: 200)), 300 * 200 * 4, "4 bytes a pixel")
    }

    func testBudgetDecidesTheDecodedSize() {
        XCTAssertEqual(PaperImageBudget.pixels(screenPixels: CGSize(width: 1000, height: 500), visibleItems: 1), 1000, accuracy: 0.01)
        XCTAssertEqual(PaperImageBudget.pixels(screenPixels: CGSize(width: 100.2, height: 50), visibleItems: 1), 101, accuracy: 0.01,
                       "a whole number of px (the screen's side rounded up)")
        // Whatever the count over the window (a joined window holds up to 3 × 30), the sum of the decodes, each a square of
        // its long side at most, stays within the 64 MB memory.
        for count in [1, 2, 30, 64, 65, 90, 1_000] {
            let side = PaperImageBudget.pixels(screenPixels: CGSize(width: 4000, height: 3000), visibleItems: count)
            XCTAssertEqual(side, side.rounded(), "a whole number of px")
            XCTAssertLessThanOrEqual(side * side * 4 * CGFloat(count), CGFloat(PaperImageBudget.bytes), "\(count) pictures stay within 64 MB")
        }
        let thirty = PaperImageBudget.pixels(screenPixels: CGSize(width: 4000, height: 2000), visibleItems: 30)
        XCTAssertEqual(thirty, 747, accuracy: 0.01, "the share of 30: the square root of 64 MB ÷ 4 ÷ 30, rounded down")
        XCTAssertFalse(PaperImageBudget.decodesFromThumbnail(pixels: thirty))
        // Below the thumbnail: the thumbnail, made smaller to the share (not the whole 512 px, which would pass 64 MB).
        let ninety = PaperImageBudget.pixels(screenPixels: CGSize(width: 4000, height: 3000), visibleItems: 90)
        XCTAssertEqual(ninety, 431, accuracy: 0.01)
        XCTAssertTrue(PaperImageBudget.decodesFromThumbnail(pixels: ninety))
        XCTAssertEqual(PaperImageBudget.pixels(screenPixels: CGSize(width: 200, height: 100), visibleItems: 90), 200, accuracy: 0.01)
    }

    // MARK: - Labels, hidden items, the growth

    func testLabelHeightFollowsItsLines() {
        let one = PaperLabelText.height(text: "A", size: .medium)
        let line = PaperLabelText.font(.medium).lineHeight
        XCTAssertEqual(one, ceil(line) + 2 * PaperItemStyle.labelPadding + PaperItemStyle.labelEdge, accuracy: 0.01)
        XCTAssertGreaterThan(PaperLabelText.height(text: "A\nB\nC", size: .medium), one + line)
        XCTAssertGreaterThan(PaperLabelText.height(text: "A", size: .large), one)
        XCTAssertLessThan(PaperLabelText.height(text: "A", size: .small), one)
    }

    func testItemWhollyUnderALaterOneIsNotDrawnInThePDF() throws {
        let month = monthContent()
        let under = try item(.photo, at: CGRect(x: 300, y: 300, width: 100, height: 100), on: month.layout, t: 1, sha: sha("a"))
        let over = try item(.photo, at: CGRect(x: 250, y: 250, width: 200, height: 200), on: month.layout, t: 2, sha: sha("b"))
        let side = try item(.photo, at: CGRect(x: 420, y: 420, width: 200, height: 200), on: month.layout, t: 3, sha: sha("c"))
        let view = PaperView(content: .month(month))
        view.itemsOverride = [month.layout.pageId: [side, under, over]]
        XCTAssertEqual(PaperItemsCPU.shown(view.itemPlacements).map(\.item.id), [over.id, side.id])
    }

    func testScreenGrowthIsTheWeekAndTheDaysFreeMemoOnly() throws {
        let month = monthContent()
        let memoPhoto = try item(.photo, at: CGRect(x: 100, y: month.layout.memo.minY + 40, width: 300, height: 200), on: month.layout, sha: sha("a"))
        let monthPage = page(month.layout.pageId, items: [memoPhoto])
        XCTAssertNil(PaperItemsGrowth.screenBottoms(of: monthPage, kind: .month)[.memo], "the month's memo does not grow on the screen")
        XCTAssertEqual(PaperItemsGrowth.pdfBottoms(of: monthPage, layout: month.layout)?[.memo] ?? 0, memoPhoto.rect.maxY, accuracy: 0.11)
        let week = weekLayout()
        let weekPhoto = try item(.photo, at: CGRect(x: 100, y: week.extra.minY + 500, width: 300, height: 300), on: week, sha: sha("b"))
        let weekPage = page(week.pageId, items: [weekPhoto])
        XCTAssertEqual(PaperItemsGrowth.screenBottoms(of: weekPage, kind: .week)[.extra] ?? 0, weekPhoto.rect.maxY, accuracy: 0.11)
    }

    // MARK: - A label's and a frame's backing store stays within the window (the review's must)

    /// A full-width label at the highest zoom of an iPad's month: its layer is only the part over the view's window, so its
    /// backing store (bounds × contentsScale) is no bigger than the window's; the shadow still follows the whole label.
    func testLabelLayerIsCutToTheWindow() throws {
        let month = monthContent()
        let width = month.layout.size.width
        let label = try item(.text, at: CGRect(x: 0, y: 200, width: width, height: 1200), on: month.layout,
                             text: String(repeating: "あいうえお ", count: 40), color: "sky")
        let board = PaperItemsBoard()
        board.set(pageId: month.layout.pageId, items: [label])
        let view = PaperView(content: .month(month))
        view.itemsBoard = board
        view.contentScaleFactor = 2
        let screen = CGSize(width: 1032, height: 1376)
        let zoom = ZoomPolicy.maxZoom(.month, viewportWidth: screen.width)
        let size = CGSize(width: width * zoom, height: month.layout.size.height * zoom)
        view.show(visible: CGRect(x: 0, y: 200 * zoom, width: screen.width, height: screen.height), zoom: zoom, contentSize: size)
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        XCTAssertFalse(layer.isHidden)
        let window = CGRect(origin: .zero, size: view.bounds.size)
        XCTAssertTrue(window.insetBy(dx: -0.5, dy: -0.5).contains(layer.frame), "the layer \(layer.frame) lies in the window \(window)")
        let backing = layer.bounds.width * layer.contentsScale * layer.bounds.height * layer.contentsScale
        let windowPixels = window.width * view.contentScaleFactor * window.height * view.contentScaleFactor
        log("label at \(String(format: "%.2f", zoom))x: item \(layer.itemSize), layer \(layer.bounds.size), window \(window.size)")
        XCTAssertLessThanOrEqual(backing, windowPixels + 1, "the backing store is no bigger than the window's")
        XCTAssertGreaterThan(layer.itemSize.width * layer.itemSize.height, 1.5 * layer.bounds.width * layer.bounds.height,
                             "the label is much bigger than its layer here")
        let path = try XCTUnwrap(layer.shadowPath)
        XCTAssertEqual(path.boundingBox.width, layer.itemSize.width, accuracy: 1, "the shadow is the whole label's")
        XCTAssertEqual(path.boundingBox.minX, layer.drawOffset.x, accuracy: 0.5)
    }

    /// A label the window cuts draws from its own top left: its face, its darker bottom edge and its right edge land where the
    /// whole label puts them.
    func testCutLabelDrawsFromItsOwnCorner() throws {
        let month = monthContent()
        let label = try item(.text, at: CGRect(x: 300, y: 400, width: 400, height: 300), on: month.layout, text: "AB", color: "sage")
        let board = PaperItemsBoard()
        board.set(pageId: month.layout.pageId, items: [label])
        let view = PaperView(content: .month(month))
        view.itemsBoard = board
        view.contentScaleFactor = 1
        view.show(visible: CGRect(x: 600, y: 600, width: 400, height: 300), zoom: 1, contentSize: PaperContent.month(month).size)
        XCTAssertEqual(view.contentWindow, CGRect(x: 400, y: 450, width: 800, height: 600))
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        XCTAssertEqual(layer.frame, CGRect(x: 0, y: 0, width: 300, height: 250), "the label's part over the window")
        XCTAssertEqual(layer.drawOffset, CGPoint(x: -100, y: -50))
        let bits = try composite(view)
        XCTAssertTrue(isClose(bits.pixel(150, 120), (0xe0, 0xe9, 0xd4), 6), "the face: \(bits.pixel(150, 120))")
        XCTAssertTrue(isClose(bits.pixel(150, 249), (0xb9, 0xc9, 0xa6), 10), "the bottom edge: \(bits.pixel(150, 249))")
        XCTAssertTrue(isClose(bits.pixel(296, 120), (0xe0, 0xe9, 0xd4), 6), "the face at the right edge: \(bits.pixel(296, 120))")
        XCTAssertFalse(isClose(bits.pixel(310, 120), (0xe0, 0xe9, 0xd4), 6), "the paper right of the label: \(bits.pixel(310, 120))")
    }

    // MARK: - The page's JPEG quality ladder (§3.10, 0q-64)

    /// Over the page's budget the photos are written again at 0.6, then at 0.45 (whatever that gives); within it, 0.8.
    func testQualityLadderKeepsThePageWithinItsBudget() throws {
        let month = monthContent()
        let photo = noisyPhoto(width: 1600, height: 1200)
        var items: [PaperItem] = []
        var images: [String: CGImage] = [:]
        for index in 0..<2 {
            let key = sha(Character(String(index + 1)))
            images[key] = photo
            let rect = CGRect(x: 100 + 600 * CGFloat(index), y: 200, width: 500, height: 400 - 20 * CGFloat(index))
            items.append(try item(.photo, at: rect, on: month.layout, t: Int64(index + 1), sha: key))
        }
        let placements = PaperItemsCPU.placements(of: items, layout: month.layout)
        XCTAssertEqual(placements.count, 2)
        XCTAssertEqual(PaperItemsCPU.pageBudget, 4_500_000)
        let roomy = PaperItemsCPU.pdfPictures(placements, images: images, budget: .max)
        XCTAssertEqual(roomy.quality, 0.8, accuracy: 0.001)
        let tight = PaperItemsCPU.pdfPictures(placements, images: images, budget: roomy.bytes - 1)
        XCTAssertEqual(tight.quality, 0.6, accuracy: 0.001, "over the budget at 0.8: 0.6")
        XCTAssertLessThanOrEqual(tight.bytes, roomy.bytes - 1)
        let none = PaperItemsCPU.pdfPictures(placements, images: images, budget: 1)
        XCTAssertEqual(none.quality, 0.45, accuracy: 0.001, "still over at 0.6: 0.45, the last")
        XCTAssertLessThan(none.bytes, tight.bytes)
        XCTAssertEqual(none.pictures.count, 2, "the last quality is kept whatever it weighs")
        log("quality ladder: 0.8 \(roomy.bytes) B, 0.6 \(tight.bytes) B, 0.45 \(none.bytes) B")
    }

    /// `PDFPageItems.load` makes the page's JPEGs (off the main thread) and the PDF draws them as they are.
    func testLoadMakesThePagesJPEGsBeforeTheRender() async throws {
        let month = monthContent()
        let photo = try item(.photo, at: CGRect(x: 220, y: 300, width: 300, height: 200), on: month.layout, t: 1, sha: sha("1"))
        let ink = page(month.layout.pageId, items: [photo])
        let source = FakeImageSource()
        source.images[sha("1")] = solid(.red, width: 1200, height: 800)
        let items = await PDFPageItems.load(page: ink, layout: month.layout, source: source)
        let pictures = try XCTUnwrap(items.pictures)
        let jpeg = try XCTUnwrap(pictures[month.layout.pageId + "#" + photo.id])
        XCTAssertLessThanOrEqual(CGFloat(jpeg.width), (300 - 2 * PaperItemStyle.border) * PaperItemsCPU.pdfPixelsPerPoint + 1)
        let data = PDFPageRenderer.render(.month(month), page: ink, title: "T", items: items)
        let bits = try render(pdf: data, heading: PDFPageRenderer.headingHeight(.month(month)))
        XCTAssertTrue(isClose(bits.at(370, 400), (255, 0, 0), 30), "the photo: \(bits.at(370, 400))")
    }

    /// The CPU shadow's 9-part picture is made once per scale and kept: a second page with photos makes none.
    func testPDFKeepsItsShadowPicture() throws {
        let month = monthContent()
        let a = try item(.photo, at: CGRect(x: 100, y: 100, width: 300, height: 200), on: month.layout, t: 1, sha: sha("a"))
        let b = try item(.photo, at: CGRect(x: 500, y: 100, width: 300, height: 200), on: month.layout, t: 2, sha: sha("b"))
        let label = try item(.text, at: CGRect(x: 900, y: 100, width: 192, height: 60), on: month.layout, t: 3, text: "A")
        let ink = page(month.layout.pageId, items: [a, b, label])
        let items = PDFPageItems(page: ink, layout: month.layout, images: [sha("a"): solid(.red), sha("b"): solid(.blue)])
        XCTAssertFalse(PDFPageRenderer.render(.month(month), page: ink, title: "T", items: items).isEmpty)
        let made = PaperItemShadow.made
        XCTAssertGreaterThanOrEqual(made, 1)
        XCTAssertFalse(PDFPageRenderer.render(.month(month), page: ink, title: "T", items: items).isEmpty)
        XCTAssertEqual(PaperItemShadow.made, made, "the shadow picture is kept per scale")
    }

    // MARK: - The budget over a full joined window (0q-61)

    /// 90 pictures over the window (a joined window's 3 × 30), each large on the screen: every one is decoded once at the
    /// budget's size, they all fit the 64 MB memory together, and later layouts ask for nothing more (no decode loop).
    func testNinetyPicturesOverTheWindowAreDecodedOnce() throws {
        let month = monthContent()
        let source = DecodingSource()
        var items: [PaperItem] = []
        for index in 0..<90 {
            let rect = CGRect(x: CGFloat(index % 10) * 140 + 5, y: CGFloat(index / 10) * 150 + 5, width: 130, height: 140)
            items.append(try item(.photo, at: rect, on: month.layout, t: Int64(index + 1), sha: String(format: "%064x", index + 1)))
        }
        let board = PaperItemsBoard()
        board.set(pageId: month.layout.pageId, items: items)
        let view = PaperView(content: .month(month))
        view.itemsBoard = board
        view.itemImageSource = source
        view.contentScaleFactor = 3
        let zoom: CGFloat = 2
        let size = CGSize(width: month.layout.size.width * zoom, height: month.layout.size.height * zoom)
        view.show(visible: CGRect(origin: .zero, size: size), zoom: zoom, contentSize: size)
        view.layoutIfNeeded()
        XCTAssertEqual(view.itemPlacements.count, 90)
        XCTAssertEqual(source.decodes, 90)
        XCTAssertEqual(source.asked.max() ?? 0, 431, accuracy: 0.5, "the share of 90, under the 512 px thumbnail")
        for _ in 0..<4 {
            source.finish { side in self.solid(.gray, width: side, height: side) }
            view.layoutIfNeeded()
        }
        XCTAssertEqual(source.decodes, 90, "no picture is decoded again")
        XCTAssertEqual(source.cache.count, 90, "all 90 fit the memory")
        XCTAssertLessThanOrEqual(source.cache.totalCost, PaperImageBudget.bytes)
        let stage = try XCTUnwrap(view.itemStage)
        XCTAssertTrue(stage.itemLayers.allSatisfy { $0.shownImage != nil }, "every photo shows its picture")
    }

    // MARK: - The events layer without events (the review's should)

    /// A page with items but no event and no now line over the window: nothing is made above the items; with an event under an
    /// item one picture is.
    func testEventsLayerMakesNoPictureWithoutEvents() throws {
        let source = FakeImageSource()
        source.images[sha("a")] = solid(.red)
        let empty = monthContent()
        let photo = try item(.photo, at: CGRect(x: 220, y: 300, width: 300, height: 200), on: empty.layout, sha: sha("a"))
        let board = PaperItemsBoard()
        board.set(pageId: empty.layout.pageId, items: [photo])
        let quiet = paperView(.month(empty), board: board, source: source)
        _ = try composite(quiet)
        let quietStage = try XCTUnwrap(quiet.itemStage)
        XCTAssertTrue(quietStage.pieces.isEmpty)
        XCTAssertFalse(quietStage.eventsLayer.drawsEvents, "no event, no now line: no picture")

        let busy = monthContent(events: [event("m1", day: DayKey(year: 2026, month: 10, day: 14), from: 9, to: 10)])
        let busyView = paperView(.month(busy), board: board, source: source)
        _ = try composite(busyView)
        XCTAssertEqual(try XCTUnwrap(busyView.itemStage).pieces.count, 1)
        XCTAssertTrue(try XCTUnwrap(busyView.itemStage).eventsLayer.drawsEvents)
    }

    // MARK: - The month chip's text box (0q-70)

    /// Nothing of a timed chip (a short title, a long one, 「+n件」) is drawn outside `MonthPaper.chipTextBox`, and a short
    /// title's box stops well before its frame's end.
    func testChipTextBoxHoldsWhatTheChipDraws() throws {
        let short = DayKey(year: 2026, month: 10, day: 14)
        let long = DayKey(year: 2026, month: 10, day: 15)
        let busy = DayKey(year: 2026, month: 10, day: 16)
        var events = [event("s", day: short, from: 9, to: 10),
                      event("l", day: long, from: 9, to: 10, title: "A long title that runs past the end of its cell")]
        for index in 0..<8 {
            events.append(event("b\(index)", day: busy, from: 8 + Double(index), to: 9 + Double(index), title: "B\(index)"))
        }
        let month = monthContent(events: events)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        format.preferredRange = .standard
        let view = PaperView(content: .month(month))
        let image = UIGraphicsImageRenderer(size: month.layout.size, format: format).image { context in
            MonthPaper.drawEvents(month, in: context.cgContext, dirty: CGRect(origin: .zero, size: month.layout.size), zoom: 1, view: view)
        }
        var bits = bitmap(try XCTUnwrap(image.cgImage))
        bits.pixelsPerLu = 2
        let chips = month.chips.filter { [short, long, busy].contains($0.day) }
        XCTAssertTrue(chips.contains { $0.moreCount > 0 }, "a 「+n件」 chip is checked")
        for chip in chips {
            let box = try XCTUnwrap(MonthPaper.chipTextBox(chip, zoom: 1))
            let allowed = box.insetBy(dx: -0.5, dy: -0.5)
            var outside = 0
            var inked = 0
            for py in Int(chip.frame.minY * 2)..<Int(chip.frame.maxY * 2) {
                for px in Int(chip.frame.minX * 2)..<Int(chip.frame.maxX * 2) where bits.pixel(px, py).a > 0 {
                    inked += 1
                    if !allowed.contains(CGPoint(x: (CGFloat(px) + 0.5) / 2, y: (CGFloat(py) + 0.5) / 2)) { outside += 1 }
                }
            }
            XCTAssertGreaterThan(inked, 0, "the chip \(chip.title) draws")
            XCTAssertEqual(outside, 0, "nothing of the chip \(chip.title) is drawn outside its box \(box) (frame \(chip.frame))")
        }
        let shortChip = try XCTUnwrap(month.chips.first { $0.eventId == "s" })
        let longChip = try XCTUnwrap(month.chips.first { $0.eventId == "l" })
        XCTAssertLessThan(try XCTUnwrap(MonthPaper.chipTextBox(shortChip, zoom: 1)).maxX, shortChip.frame.maxX - 20)
        XCTAssertGreaterThan(try XCTUnwrap(MonthPaper.chipTextBox(longChip, zoom: 1)).maxX, longChip.frame.maxX - 8)
    }

    // MARK: - The pictures' arrival and the default status (the review's should and nit)

    /// `didArrive` posted from another thread reaches the paper on the main thread.
    func testArrivalPostedOffTheMainThreadIsTakenOnIt() throws {
        let board = PaperItemsBoard()
        let source = FakeImageSource()
        let day = dayLayout()
        let photo = try item(.photo, at: CGRect(x: 200, y: 400, width: 300, height: 200), on: day, sha: sha("f"))
        board.set(pageId: day.pageId, items: [photo])
        let view = paperView(.day(DayPaperContent(layout: day)), board: board, source: source)
        view.layoutIfNeeded()
        let layer = try XCTUnwrap(view.itemStage?.itemLayers.first)
        XCTAssertTrue(layer.showsPlaceholder)
        let image = solid(.green)
        source.images[sha("f")] = image
        let shaValue = sha("f")
        let posted = expectation(description: "posted off the main thread")
        DispatchQueue.global().async {
            NotificationCenter.default.post(name: PaperItemImages.didArrive, object: nil, userInfo: [PaperItemImages.shaKey: shaValue])
            posted.fulfill()
        }
        wait(for: [posted], timeout: 5)
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))
        view.layoutIfNeeded()
        XCTAssertTrue(layer.shownImage === image)
    }

    /// D2's X2: the words under the mark of a picture that is not here. A PDF's frame names the PDF, a photo's the photo.
    func testPlaceholderWordsNameThePDF() {
        XCTAssertEqual(PaperItemDrawing.placeholderWords(.pdf, status: .missingInCloud), "元の PDF が iCloud にありません")
        XCTAssertEqual(PaperItemDrawing.placeholderWords(.photo, status: .missingInCloud), "元の写真が iCloud にありません")
        XCTAssertEqual(PaperItemDrawing.placeholderWords(.pdf, status: .notArrived), "まだ届いていません")
        XCTAssertEqual(PaperItemDrawing.placeholderWords(.photo, status: .notArrived), "まだ届いていません")
        XCTAssertNil(PaperItemDrawing.placeholderWords(.pdf, status: .loading))
        XCTAssertNil(PaperItemDrawing.placeholderWords(.photo, status: .loading))
    }

    /// A source that does not say what its pictures are doing shows the quiet frame (no words) while one is decoded.
    func testDefaultStatusIsLoading() throws {
        let board = PaperItemsBoard()
        let source = BareSource()
        let day = dayLayout()
        board.set(pageId: day.pageId, items: [try item(.photo, at: CGRect(x: 200, y: 400, width: 300, height: 200), on: day, sha: sha("f"))])
        let view = PaperView(content: .day(DayPaperContent(layout: day)))
        view.itemsBoard = board
        view.itemImageSource = source
        view.contentScaleFactor = 1
        view.show(visible: CGRect(origin: .zero, size: PaperContent.day(DayPaperContent(layout: day)).size), zoom: 1,
                  contentSize: PaperContent.day(DayPaperContent(layout: day)).size)
        view.layoutIfNeeded()
        XCTAssertEqual(try XCTUnwrap(view.itemStage?.itemLayers.first).placeholderStatus, .loading)
    }
}

/// A source of pictures for the tests: what it holds by sha, the calls counted.
@MainActor
private final class FakeImageSource: PaperItemImageSource {
    var images: [String: CGImage] = [:]
    var status: PaperItemImageStatus = .loading
    private(set) var calls = 0
    private(set) var asked: [CGFloat] = []

    func image(sha: String, pixels: CGFloat) -> CGImage? {
        calls += 1
        asked.append(pixels)
        return images[sha]
    }

    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? {
        images[sha]
    }

    func status(sha: String) -> PaperItemImageStatus {
        status
    }
}

/// A source that says nothing of its pictures' status (the protocol's default) and never has one.
@MainActor
private final class BareSource: PaperItemImageSource {
    func image(sha: String, pixels: CGFloat) -> CGImage? { nil }
    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? { nil }
}

/// A source like the media store's: a real `PaperImageCache`, a miss starts one decode per sha (counted) that `finish`
/// completes — the picture baked at the size asked, held, then `didArrive` on the main thread.
@MainActor
private final class DecodingSource: PaperItemImageSource {
    let cache = PaperImageCache(followsMemoryWarnings: false)
    private(set) var decodes = 0
    private(set) var asked: [CGFloat] = []
    private var pending: [(sha: String, side: Int)] = []

    func image(sha: String, pixels: CGFloat) -> CGImage? {
        asked.append(pixels)
        if let image = cache.image(sha: sha, pixels: pixels) { return image }
        if !pending.contains(where: { $0.sha == sha }) {
            pending.append((sha, Int(pixels)))
            decodes += 1
        }
        return nil
    }

    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? { nil }

    func finish(_ bake: (Int) -> CGImage) {
        let done = pending
        pending = []
        for (sha, side) in done {
            cache.insert(bake(side), sha: sha)
        }
        for (sha, _) in done {
            NotificationCenter.default.post(name: PaperItemImages.didArrive, object: nil, userInfo: [PaperItemImages.shaKey: sha])
        }
    }
}
