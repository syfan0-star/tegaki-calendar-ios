import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.13, §5.4 `ReliefPaperTests`; role P): the relief paper. With `PaperView.relief` set the
// month's day slabs are drawn (the face, the side band below it, in the colours of `ReliefPalette`), as thick as the month's
// table says (3 / 4.5 / 6 lu, RF-51), in the thin form (the side is a band under the face only, no edge below one pixel per lu,
// RF-48); the year is a handful of small pictures; the now line lies above the event slabs
// (RF-29); the second page of a joined window has its day slab from the relief's day keys (RF-30). The heading reports its
// dates' frames, and the band's bars and the heading's dates stand in relief.

@MainActor
final class ReliefPaperTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    /// 2026-10-07 11:00 in the device's time zone.
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(11 * 3600) }

    // MARK: - Helpers

    private struct Bitmap {
        var bytes: [UInt8]
        var width: Int
        var height: Int

        func pixel(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
            let i = (y * width + x) * 4
            guard x >= 0, y >= 0, x < width, y < height, i + 2 < bytes.count else { return (-1, -1, -1) }
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        }
    }

    private func bitmap(_ cg: CGImage) -> Bitmap {
        let width = cg.width
        let height = cg.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return Bitmap(bytes: bytes, width: width, height: height)
    }

    /// A paper view of `content` (or of `span`) at `zoom`, 1 px per point, its window around `visible` (content points).
    private func paper(_ content: PaperContent, span: PaperSpan? = nil, relief: ReliefStyle?, zoom: CGFloat = 1,
                       visible: CGRect) -> PaperView {
        let view = PaperView(content: content)
        view.span = span
        view.relief = relief
        view.contentScaleFactor = 1
        let size = span?.size ?? content.size
        view.show(visible: visible, zoom: zoom, contentSize: CGSize(width: size.width * zoom, height: size.height * zoom))
        return view
    }

    private func render(_ view: PaperView) throws -> Bitmap {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
            view.draw(view.bounds)
        }
        return bitmap(try XCTUnwrap(image.cgImage))
    }

    /// The pixel of the drawn window at the paper point `point` (lu).
    private func pixel(_ bitmap: Bitmap, _ view: PaperView, at point: CGPoint) -> (r: Int, g: Int, b: Int) {
        let zoom = view.zoomScale
        return bitmap.pixel(Int((point.x * zoom - view.contentWindow.minX).rounded(.down)),
                            Int((point.y * zoom - view.contentWindow.minY).rounded(.down)))
    }

    private func rgb(_ hex: String) -> (r: Int, g: Int, b: Int) {
        let value = Int(hex.dropFirst(), radix: 16) ?? 0
        return ((value >> 16) & 0xff, (value >> 8) & 0xff, value & 0xff)
    }

    private func near(_ p: (r: Int, g: Int, b: Int), _ hex: String, _ tolerance: Int = 2) -> Bool {
        let q = rgb(hex)
        return abs(p.r - q.r) <= tolerance && abs(p.g - q.g) <= tolerance && abs(p.b - q.b) <= tolerance
    }

    private func month(_ number: Int) -> MonthPageLayout {
        MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: number), events: [], inkBottoms: [:], now: now))
    }

    private func timed(_ id: String, day: DayKey, from start: Int, to end: Int, color: String = "#2563eb") -> LayoutEvent {
        let midnight = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: id, allDay: false, start: midnight.addingTimeInterval(TimeInterval(start * 60)),
                           end: midnight.addingTimeInterval(TimeInterval(end * 60)), colorHex: color, calendarId: "c")
    }

    /// A spot in the lower half of a day slab's face, clear of the date label at the top of the cell.
    private func faceSpot(_ face: CGRect) -> CGPoint {
        CGPoint(x: face.midX, y: face.minY + face.height * 0.75)
    }

    // MARK: - The month's day slabs

    /// A day with a level stands on a slab: the face (#fffefc) in the lower part of the cell and the side band (#e6e2d9) under
    /// it; a day without one is the relief paper (#f9f8f5) at the same spot.
    func testTheMonthDrawsTheDaySlabsInTheReliefColours() throws {
        let layout = month(10)
        let slabDay = DayKey(year: 2026, month: 10, day: 14)
        let plainDay = DayKey(year: 2026, month: 10, day: 15)
        let cell = try XCTUnwrap(layout.cells[.day(slabDay)])
        let plainCell = try XCTUnwrap(layout.cells[.day(plainDay)])
        let shape = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: .three, kind: .month))
        let view = paper(try XCTUnwrap(PaperSpan.paperContent(of: layout)), relief: ReliefStyle(dayLevels: [slabDay: .three]),
                         visible: cell.union(plainCell).insetBy(dx: -40, dy: -40))
        let picture = try render(view)
        let face = pixel(picture, view, at: faceSpot(shape.face))
        XCTAssertTrue(near(face, ReliefPalette.slabFace), "the face: \(face)")
        let band = pixel(picture, view, at: CGPoint(x: shape.band.midX, y: shape.band.midY))
        XCTAssertTrue(near(band, "#e6e2d9"), "the side band: \(band)")
        let plainSpot = CGPoint(x: plainCell.minX + (shape.face.midX - cell.minX), y: plainCell.minY + (faceSpot(shape.face).y - cell.minY))
        let plain = pixel(picture, view, at: plainSpot)
        XCTAssertTrue(near(plain, ReliefPalette.paper), "a day without a level is the relief paper: \(plain)")

        // Flat (nil): today's paper (#fffdf8) at the slab's spot.
        let flat = paper(try XCTUnwrap(PaperSpan.paperContent(of: layout)), relief: nil, visible: cell.union(plainCell).insetBy(dx: -40, dy: -40))
        let flatPicture = try render(flat)
        XCTAssertTrue(near(pixel(flatPicture, flat, at: faceSpot(shape.face)), "#fffdf8"))
    }

    /// RF-51: the month's thickness is 3 / 4.5 / 6 lu by level (not the week's table), the band right under the face, and the
    /// slab inside its cell. Drawn, the side band of level one is where level three still has its face.
    func testTheMonthThicknessIsThreeFourAndAHalfAndSix() throws {
        let layout = month(10)
        let day = DayKey(year: 2026, month: 10, day: 14)
        let cell = try XCTUnwrap(layout.cells[.day(day)])
        let margin = ReliefPaper.dayMargin(.month)
        for (level, thickness) in [(ReliefLevel.one, CGFloat(3)), (.two, 4.5), (.three, 6)] {
            XCTAssertEqual(ReliefLevel.thickness(level, on: .month), thickness)
            let shape = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: level, kind: .month))
            XCTAssertEqual(shape.band.height, thickness, accuracy: 0.0001, "\(level)")
            XCTAssertEqual(shape.band.minY, shape.face.maxY, accuracy: 0.0001)
            XCTAssertEqual(shape.band.maxY, cell.maxY - margin, accuracy: 0.0001, "inside the cell")
            XCTAssertEqual(shape.face.minX, cell.minX + margin, accuracy: 0.0001)
        }
        XCTAssertNil(ReliefSlabPlan.geometry(cell: cell, level: .flat, kind: .month), "flat: no slab")

        // 4.5 lu over the cell's margin: level one's face (its band is the lowest 3 lu), level three's band (the lowest 6 lu). At two
        // pixels a unit: the slab lies on whole pixels, up to half a pixel away.
        let one = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: .one, kind: .month))
        let spot = CGPoint(x: one.band.midX, y: cell.maxY - margin - 4.5)
        for (level, hex) in [(ReliefLevel.one, ReliefPalette.slabFace), (.three, "#e6e2d9")] {
            let view = paper(try XCTUnwrap(PaperSpan.paperContent(of: layout)), relief: ReliefStyle(dayLevels: [day: level]), zoom: 2,
                             visible: cell.insetBy(dx: -40, dy: -40).applying(CGAffineTransform(scaleX: 2, y: 2)))
            let p = pixel(try render(view), view, at: spot)
            XCTAssertTrue(near(p, hex), "\(level) at 4.5 lu over the cell's margin: \(p)")
        }
    }

    /// RF-48: the thin form. The side shows as a band under the face, as tall as the thickness (never a plate that looks out at
    /// the sides); the edge is drawn at one pixel per lu and more, and left out below.
    func testTheSlabIsThinAndHasNoEdgeBelowOnePixelPerLu() throws {
        let layout = month(10)
        let cells = try [14, 15].map { try XCTUnwrap(layout.cells[.day(DayKey(year: 2026, month: 10, day: $0))]) }
        let slabs = [ReliefSlabPlan.Slab(cell: cells[0], level: .one), ReliefSlabPlan.Slab(cell: cells[1], level: .three)]
        XCTAssertTrue(ReliefSlabPlan.make(slabs, kind: .month, zoom: 0.5, scale: 2).hasEdge)
        XCTAssertFalse(ReliefSlabPlan.make(slabs, kind: .month, zoom: 0.4, scale: 2).hasEdge, "0.8 px per lu: no edge")

        let plan = ReliefSlabPlan.make(slabs, kind: .month, zoom: 1, scale: 2)
        XCTAssertEqual(plan.shapes.map(\.thickness), [ReliefLevel.thickness(.one, on: .month), ReliefLevel.thickness(.three, on: .month)])
        for (shape, slab) in zip(plan.shapes, slabs) {
            let (face, band) = try XCTUnwrap(ReliefSlabPlan.geometry(cell: slab.cell, level: slab.level, kind: .month))
            XCTAssertEqual(shape.outline, face.union(band), "no wider than the face")
            XCTAssertEqual([shape.outline.minX, shape.outline.maxX], [slab.cell.minX + 4, slab.cell.maxX - 4], "as wide as its cell less the paper around it")
        }

        // Drawn: at the slab's left side, as high as the face's straight part, the pixel outside it is the paper with a breath of
        // shadow, not the side's colour; under the face the side's colour is as tall as the thickness.
        let day = DayKey(year: 2026, month: 10, day: 15)
        let shape = plan.shapes[1]
        let view = paper(try XCTUnwrap(PaperSpan.paperContent(of: layout)), relief: ReliefStyle(dayLevels: [day: .three]), visible: cells[1].insetBy(dx: -40, dy: -40))
        let picture = try render(view)
        let beside = pixel(picture, view, at: CGPoint(x: shape.outline.minX - 1.5, y: shape.outline.midY))
        XCTAssertTrue(near(beside, ReliefPalette.paper, 12), "beside the face: \(beside)")
        let rows = (0..<20).filter { near(pixel(picture, view, at: CGPoint(x: shape.outline.midX, y: shape.outline.maxY - 0.5 - CGFloat($0))), ReliefPalette.slabSide) }
        XCTAssertEqual(CGFloat(rows.count), shape.thickness, accuracy: 1, "the band is as tall as the slab is thick: \(rows)")
    }

    // MARK: - The year: a handful of pictures

    /// The year's slabs need a picture for each level and each size of a cell in pixels, however many days there are, and the grains
    /// one a colour (a colour written two ways or a broken one counts once).
    func testTheYearNeedsFewPictures() throws {
        let layout = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        var levels: [DayKey: ReliefLevel] = [:]
        var summaries: [DayKey: YearDaySummary] = [:]
        let first = DayKey(year: 2026, month: 1, day: 1)
        for offset in 0..<300 {
            let day = first.adding(days: offset)
            levels[day] = [ReliefLevel.one, .two, .three][offset % 3]
            if offset % 2 == 0 {
                let colors: [String] = offset % 4 == 0 ? ["#039be5", "#E67C73"] : ["#039BE5", "not a colour"]
                summaries[day] = YearDaySummary(count: 2, colors: colors)
            }
        }
        let relief = ReliefStyle(dayLevels: levels, yearSummaries: summaries)
        let page = CGRect(origin: .zero, size: layout.size)
        let plan = ReliefPaper.yearPlan(layout, relief: relief, dirty: page, zoom: 0.5, scale: 2)
        XCTAssertEqual(plan.shapes.count, 300)
        XCTAssertEqual(plan.grains.count, 300)
        XCTAssertEqual(Set(plan.grains.map(\.color)), [0xff03_9be5, 0xffe6_7c73])
        XCTAssertEqual(ReliefPaper.yearSlabs(layout, relief: relief, dirty: page).count, 300)
        XCTAssertEqual(ReliefPaper.yearGrains(layout, relief: relief, dirty: page).count, 300, "150 days, two grains each")
        // Zooms at which a cell is no whole number of pixels: two widths and two heights a level at most.
        for zoom in [0.335, 0.5, 0.7731, 1.339] as [CGFloat] {
            let plan = ReliefPaper.yearPlan(layout, relief: relief, dirty: page, zoom: zoom, scale: 2)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 2
            var looks = Set<ReliefPicture.Look>(), grains = Set<ReliefPicture.Look>()
            _ = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20), format: format).image { context in
                context.cgContext.scaleBy(x: zoom, y: zoom)
                let pixels = ReliefPixels(context.cgContext)
                looks = Set(plan.looks(in: pixels).map(\.look))
                grains = Set(plan.grainLooks(in: pixels).map(\.look))
            }
            XCTAssertLessThanOrEqual(looks.count, 3 * 2 * 2, "at \(zoom)")
            XCTAssertGreaterThanOrEqual(looks.count, 3)
            XCTAssertEqual(grains.count, 2)
        }
        // At 0.3 × 2 (0.6 px per lu) no edge.
        XCTAssertFalse(ReliefPaper.yearPlan(layout, relief: relief, dirty: page, zoom: 0.3, scale: 2).hasEdge)
    }

    /// Every year of the window is drawn with one style that has the days of them all: a year's page shows the grains and the slabs of
    /// its own days, not those of the same date in another year (0r-136).
    func testAYearShowsTheGrainsOfItsOwnDaysOnly() throws {
        let years = [2026, 2027, 2028]
        let layouts = years.map { YearLayoutEngine.layout(YearLayoutInput(year: $0, events: [], inkBottoms: [:], now: now)) }
        let days = [DayKey(year: 2026, month: 2, day: 1), DayKey(year: 2026, month: 6, day: 15), DayKey(year: 2027, month: 2, day: 1), DayKey(year: 2028, month: 2, day: 29)]
        let colors = [["#111111"], ["#222222"], ["#333333", "#444444"], ["#555555"]]
        let relief = ReliefStyle(dayLevels: Dictionary(uniqueKeysWithValues: days.map { ($0, ReliefLevel.one) }),
                                 yearSummaries: Dictionary(uniqueKeysWithValues: zip(days, colors).map { ($0, YearDaySummary(count: $1.count, colors: $1)) }))
        let expected = [["#111111", "#222222"], ["#333333", "#444444"], ["#555555"]]
        for (layout, own) in zip(layouts, expected) {
            let page = CGRect(origin: .zero, size: layout.size)
            let grains = ReliefPaper.yearGrains(layout, relief: relief, dirty: page)
            XCTAssertEqual(grains.map(\.color), own, "\(layout.year)")
            let cells = days.filter { $0.year == layout.year }.compactMap { layout.cells[.yearDay(month: $0.month, day: $0.day)] }
            XCTAssertEqual(ReliefPaper.yearSlabs(layout, relief: relief, dirty: page).map(\.cell), cells, "\(layout.year)")
            XCTAssertTrue(grains.allSatisfy { grain in cells.contains { $0.contains(grain.rect) } }, "\(layout.year)")
        }
    }

    // MARK: - The layers

    /// RF-29: the now line is drawn above the event slab — its red is on the slab where it crosses it, and the slab's face is
    /// right below. Drawn by the paper (no items: the paper draws the events part too) and by the events layer's path alike.
    func testTheNowLineIsAboveTheEventSlab() throws {
        let event = timed("meeting", day: wednesday, from: 10 * 60, to: 12 * 60)
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [event], inkBottoms: [:], now: now))
        let box = try XCTUnwrap(layout.timedBoxes.first)
        let line = try XCTUnwrap(layout.nowLine)
        XCTAssertGreaterThan(line.y, box.frame.minY + 10)
        XCTAssertLessThan(line.y, box.frame.maxY - 20)
        let relief = ReliefStyle(now: now, eventRelief: [box.eventId: EventRelief(level: .three)])
        let view = paper(.day(DayPaperContent(layout: layout)), relief: relief, visible: box.frame.insetBy(dx: -60, dy: -60))
        let picture = try render(view)
        let x = box.frame.midX
        let onLine = pixel(picture, view, at: CGPoint(x: x, y: line.y))
        XCTAssertTrue(onLine.r > 180 && onLine.g < 120 && onLine.b < 110, "the now line over the slab: \(onLine)")
        let below = pixel(picture, view, at: CGPoint(x: x, y: line.y + 8))
        XCTAssertFalse(below.r > 180 && below.g < 120 && below.b < 110, "the slab right below: \(below)")
        XCTAssertTrue(below.b > below.r, "the face is the event's blue tint: \(below)")

        // The events part alone, as the events layer draws it over the items.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        let rect = box.frame.insetBy(dx: -20, dy: -20)
        let image = UIGraphicsImageRenderer(size: rect.size, format: format).image { context in
            let ctx = context.cgContext
            ctx.translateBy(x: -rect.minX, y: -rect.minY)
            ctx.setFillColor(UIColor.white.cgColor)
            ctx.fill(rect)
            DayPaper.drawEvents(DayPaperContent(layout: layout), in: ctx, dirty: rect, zoom: 1, view: view)
        }
        let layer = bitmap(try XCTUnwrap(image.cgImage))
        let p = layer.pixel(Int(x - rect.minX), Int(line.y - rect.minY))
        XCTAssertTrue(p.r > 180 && p.g < 120 && p.b < 110, "the events part: the now line last: \(p)")
    }

    // MARK: - The joined window

    /// RF-30: the joined window's pages are made from the layouts alone, so the relief reaches them by the day keys of
    /// `ReliefStyle`: the second month of the window has its day slab.
    func testTheSecondPageOfAJoinedWindowHasItsDaySlab() throws {
        let october = month(10)
        let november = month(11)
        let pages = try [october, november].map { try XCTUnwrap(PaperSpan.paperContent(of: $0)) }
        let span = try XCTUnwrap(PaperSpan(pages: pages, bands: [], focus: 0))
        XCTAssertTrue(span.isJoined)
        let day = DayKey(year: 2026, month: 11, day: 18)
        XCTAssertNil(october.cells[.day(day)], "the day is on the second page only")
        let cell = try XCTUnwrap(november.cells[.day(day)])
        let shape = try XCTUnwrap(ReliefSlabPlan.geometry(cell: cell, level: .two, kind: .month))
        let origin = span.origin(ofSlot: 1)
        let spot = faceSpot(shape.face).applying(CGAffineTransform(translationX: origin, y: 0))
        let visible = cell.offsetBy(dx: origin, dy: 0).insetBy(dx: -40, dy: -40)

        let raised = paper(pages[0], span: span, relief: ReliefStyle(dayLevels: [day: .two]), visible: visible)
        let face = pixel(try render(raised), raised, at: spot)
        XCTAssertTrue(near(face, ReliefPalette.slabFace), "the second page's slab: \(face)")
        let level = pixel(try render(raised), raised,
                          at: CGPoint(x: origin + shape.band.midX, y: shape.band.midY))
        XCTAssertTrue(near(level, "#e6e2d9"), "its side band: \(level)")

        let none = paper(pages[0], span: span, relief: ReliefStyle(), visible: visible)
        XCTAssertTrue(near(pixel(try render(none), none, at: spot), ReliefPalette.paper), "no level, no slab")
    }

    // MARK: - The seam's types

    /// An event's relief is at least one level; the year's summary keeps three colours; an event's state reads its entry first,
    /// then the box and `relief.now`.
    func testTheEventReliefAndTheYearSummaryAndTheEventState() throws {
        XCTAssertEqual(EventRelief(level: .flat).level, .one)
        XCTAssertEqual(EventRelief(score: EventScore()).level, .one)
        XCTAssertEqual(EventRelief(score: EventScore(memoLength: 400, hasCoordinates: true, hasURL: true)).level,
                       EventScore(memoLength: 400, hasCoordinates: true, hasURL: true).level)
        let summary = YearDaySummary(count: -2, colors: ["#111111", "#222222", "#333333", "#444444"])
        XCTAssertEqual(summary.count, 0)
        XCTAssertEqual(summary.colors, ["#111111", "#222222", "#333333"])
        XCTAssertEqual(ReliefStyle(), ReliefStyle(increasedContrast: false, reduceTransparency: false, now: nil, dayLevels: [:]))

        let event = timed("e", day: wednesday, from: 10 * 60, to: 12 * 60)
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [event], inkBottoms: [:], now: now))
        let box = try XCTUnwrap(layout.timedBoxes.first)
        XCTAssertEqual(ReliefPaper.state(of: box, relief: ReliefStyle(now: now)).current, true, "11:00 is in 10:00–12:00")
        XCTAssertEqual(ReliefPaper.state(of: box, relief: ReliefStyle(now: now)).past, false)
        XCTAssertEqual(ReliefPaper.state(of: box, relief: ReliefStyle(now: now.addingTimeInterval(2 * 3600))).current, false, "13:00")
        XCTAssertEqual(ReliefPaper.state(of: box, relief: ReliefStyle()).current, false, "no now: never in progress")
        XCTAssertEqual(ReliefPaper.state(of: box, relief: ReliefStyle()).past, box.isPast)
        let told = ReliefStyle(now: now, eventRelief: ["e": EventRelief(level: .two, past: true, current: false)])
        XCTAssertEqual(ReliefPaper.state(of: box, relief: told).current, false, "the entry first")
        XCTAssertEqual(ReliefPaper.state(of: box, relief: told).past, true)
    }

    // MARK: - The band and the heading

    /// Hides the scroll edge effects UIKit gives a scroll view since iOS 26 (style `automatic`): in this test window the band's
    /// `ScrollView` carries one over its top ~24 pt, which `drawHierarchy` draws over the bars (`PaperSpanTests.renderOnScreen`).
    private func hideAutomaticScrollEdgeEffects(_ root: UIView) {
        guard #available(iOS 26.0, *) else { return }
        UIView.performWithoutAnimation {
            var views: [UIView] = [root]
            while let view = views.popLast() {
                views.append(contentsOf: view.subviews)
                guard let scroll = view as? UIScrollView else { continue }
                for effect in [scroll.topEdgeEffect, scroll.leftEdgeEffect, scroll.bottomEdgeEffect, scroll.rightEdgeEffect]
                where effect.style === UIScrollEdgeEffect.Style.automatic {
                    effect.isHidden = true
                }
                scroll.setNeedsLayout()
            }
            root.layoutIfNeeded()
        }
    }

    /// The window of the test host's scene (the unit tests run inside the app); nil outside it (the Catalyst runner).
    private func hosted<V: View>(_ view: V, size: CGSize) throws -> (UIWindow, UIHostingController<AnyView>) {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            throw XCTSkip("no window scene: run in the app's test host")
        }
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        let host = UIHostingController(rootView: AnyView(view.frame(width: size.width, height: size.height, alignment: .topLeading)
                .ignoresSafeArea()))
        host.safeAreaRegions = []
        host.view.backgroundColor = .white
        window.rootViewController = host
        window.isHidden = false
        host.view.frame = window.bounds
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        hideAutomaticScrollEdgeEffects(host.view)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
        host.view.layoutIfNeeded()
        hideAutomaticScrollEdgeEffects(host.view)
        return (window, host)
    }

    private func snapshot(_ host: UIViewController, size: CGSize, scale: CGFloat = 1) throws -> Bitmap {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
        return bitmap(try XCTUnwrap(image.cgImage))
    }

    /// §3.3: the heading of a week hands the screen its seven dates' frames (window coordinates), side by side; with
    /// `onDateFrames` nil nothing is measured. The day's heading hands its one date.
    func testTheHeadingReportsItsDatesFrames() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: now))
        var frames: [DayKey: CGRect] = [:]
        let size = CGSize(width: 1000, height: 80)
        let viewport = PaperViewport(offsetX: 0, zoom: 1000 / PaperSpec.weekWidth, width: 1000)
        let header = StickyHeaderView(paper: .week(WeekPaperContent(layout: week)), now: now, viewport: viewport,
                                      onDayTap: { _ in }, onMonthTap: { _ in }, onDateFrames: { frames = $0 })
        let (window, _) = try hosted(header, size: size)
        defer { window.isHidden = true; window.rootViewController = nil }
        let days = week.dateLabels.map(\.day)
        XCTAssertEqual(Set(frames.keys), Set(days), "the seven dates")
        let sorted = days.compactMap { frames[$0] }
        XCTAssertEqual(sorted.count, 7)
        for (a, b) in zip(sorted, sorted.dropFirst()) {
            XCTAssertLessThan(a.minX, b.minX, "left to right")
            XCTAssertGreaterThan(a.width, 20)
            XCTAssertGreaterThan(a.height, 20)
        }

        let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: now))
        var dayFrames: [DayKey: CGRect] = [:]
        let dayHeader = StickyHeaderView(paper: .day(DayPaperContent(layout: day)), now: now,
                                         viewport: PaperViewport(offsetX: 0, zoom: 1000 / PaperSpec.dayWidth, width: 1000),
                                         onDayTap: { _ in }, onMonthTap: { _ in }, onDateFrames: { dayFrames = $0 })
        let (dayWindow, _) = try hosted(dayHeader, size: size)
        defer { dayWindow.isHidden = true; dayWindow.rootViewController = nil }
        XCTAssertEqual(Array(dayFrames.keys), [wednesday])
    }

    /// The heading in relief: a week's date whose day has a level stands on a slab (its column changes), the others are the
    /// relief paper's; the same heading without the level is the same picture in the other columns.
    func testTheHeadingRaisesTheDatesWithALevel() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: wednesday, events: [], inkBottoms: [:], now: now))
        let viewport = PaperViewport(offsetX: 0, zoom: 1000 / PaperSpec.weekWidth, width: 1000)
        let thursday = wednesday.adding(days: 1)
        func picture(_ relief: ReliefStyle) throws -> Bitmap {
            let renderer = ImageRenderer(content: StickyHeaderView(paper: .week(WeekPaperContent(layout: week)), now: now, viewport: viewport,
                                                                   onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief)
                .frame(width: 1000))
            renderer.scale = 1
            return bitmap(try XCTUnwrap(renderer.cgImage))
        }
        let raised = try picture(ReliefStyle(dayLevels: [thursday: .three]))
        let flat = try picture(ReliefStyle())
        XCTAssertEqual(raised.width, flat.width)
        XCTAssertEqual(raised.height, flat.height)
        let column = try XCTUnwrap(week.dateLabels.firstIndex { $0.day == thursday })
        let zoom = viewport.zoom
        let x0 = Int((PaperSpec.weekGutter + CGFloat(column) * PaperSpec.weekColumnWidth) * zoom)
        let x1 = Int((PaperSpec.weekGutter + CGFloat(column + 1) * PaperSpec.weekColumnWidth) * zoom)
        var inside = 0
        var outside = 0
        for y in 0..<raised.height {
            for x in 0..<raised.width where raised.pixel(x, y) != flat.pixel(x, y) {
                if x >= x0 - 4, x < x1 + 4 { inside += 1 } else { outside += 1 }
            }
        }
        XCTAssertGreaterThan(inside, 50, "Thursday's date stands on a slab")
        XCTAssertEqual(outside, 0, "the other columns are the same")
        // The relief paper's colour at the heading's left (the time column).
        XCTAssertTrue(near(flat.pixel(4, flat.height / 2), ReliefPalette.paper), "\(flat.pixel(4, flat.height / 2))")
    }

    /// The band in relief: each bar is a thin slab in the event's tint (the face light, not today's full blue) and the band's
    /// paper is the relief paper; `.columns` draws no bar, `.bars` no paper.
    func testTheBandDrawsItsBarsAsThinSlabs() throws {
        let days = (5...11).map { DayKey(year: 2026, month: 10, day: $0) }
        let bar = AllDayBandBar(eventId: "e", title: "Trip", colorHex: "#2563eb", lane: 0, startCol: 0, endCol: 1, continuesLeft: false,
                                continuesRight: false, minX: 64, maxX: 400)
        let band = AllDayBandLayout(kind: .week, days: days, tones: Array(repeating: .normal, count: 7), paperWidth: 1_400,
                                    gutter: 64, columnMinX: (0..<7).map { 64 + CGFloat($0) * 190 }, columnWidth: 190, laneCount: 1,
                                    bars: [bar], todayColumn: nil)
        let viewport = PaperViewport(offsetX: 0, zoom: 0.5, width: 700)
        let size = CGSize(width: 700, height: 60)
        func picture(_ relief: ReliefStyle?, _ layer: BandLayer = .all) throws -> Bitmap {
            let (window, host) = try hosted(AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in },
                                                           onColumnTap: { _ in }, relief: relief, layer: layer), size: size)
            defer { window.isHidden = true; window.rootViewController = nil }
            return try snapshot(host, size: size)
        }
        func blue(_ bitmap: Bitmap) -> Int {
            var count = 0
            for y in 0..<bitmap.height {
                for x in 0..<bitmap.width {
                    let p = bitmap.pixel(x, y)
                    if abs(p.r - 0x25) <= 12, abs(p.g - 0x63) <= 12, abs(p.b - 0xeb) <= 12 { count += 1 }
                }
            }
            return count
        }
        let flat = try picture(nil)
        let raised = try picture(ReliefStyle())
        XCTAssertGreaterThan(blue(flat), 200, "today's bar is the event's blue")
        XCTAssertLessThan(blue(raised), blue(flat) / 3, "the slab's face is the tint; the blue is the stripe only")
        let tint = ReliefInk.tint(hex: "#2563eb", past: false, increasedContrast: false)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        tint.face.getRed(&r, green: &g, blue: &b, alpha: &a)
        let faceHex = String(format: "#%02x%02x%02x", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
        let metrics = AllDayBandMetrics.metrics(kind: .week, laneCount: 1, zoom: 0.5, pageHeight: 400)
        let mid = raised.pixel(Int((64 + 300) * 0.5), Int(metrics.laneTop(0) + metrics.lane / 2 - 2))
        XCTAssertTrue(near(mid, faceHex, 4) || mid.r > 200, "the face's tint in the bar: \(mid) (\(faceHex))")
        XCTAssertTrue(near(raised.pixel(690, 2), ReliefPalette.paper), "the relief paper: \(raised.pixel(690, 2))")
        XCTAssertEqual(blue(try picture(nil, .columns)), 0, "no bar on the columns' layer")
    }

    /// A bar that goes on into the next week: its shadow runs on to the week's edge under it and is cut there, on either side, so
    /// nothing of it lies on the desk beside the paper.
    func testTheShadowOfABarThatGoesOnEndsAtTheWeeksEdge() throws {
        let days = (5...11).map { DayKey(year: 2026, month: 10, day: $0) }, size = CGSize(width: 700, height: 60), scale = try XCTUnwrap(UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }.first?.screen.scale)
        // Half a page further left, so 30 points of the desk show at the right.
        let viewport = PaperViewport(offsetX: 30, zoom: 0.5, width: 700)
        func picture(_ left: Bool, _ right: Bool, shadow: Bool) throws -> Bitmap {
            let bar = AllDayBandBar(eventId: "e", title: "", colorHex: "#2563eb", lane: 0, startCol: 0, endCol: 6, continuesLeft: left, continuesRight: right,
                                    minX: left ? 64 : 67, maxX: right ? 1_400 : 1_397)
            let band = AllDayBandLayout(kind: .week, days: days, tones: Array(repeating: .normal, count: 7), paperWidth: 1_400, gutter: 64,
                                        columnMinX: (0..<7).map { 64 + CGFloat($0) * 190 }, columnWidth: 190, laneCount: 1, bars: [bar], todayColumn: nil)
            let (window, host) = try hosted(AllDayBandView(band: band, viewport: viewport, pageHeight: 400, onBarTap: { _ in }, onColumnTap: { _ in },
                                                           relief: ReliefStyle(reduceTransparency: !shadow)), size: size)
            defer { window.isHidden = true; window.rootViewController = nil }
            return try snapshot(host, size: size, scale: scale)
        }
        let metrics = AllDayBandMetrics.metrics(kind: .week, laneCount: 1, zoom: 0.5, pageHeight: 400), below = Int(((metrics.laneTop(0) + metrics.lane + 0.5) * scale).rounded(.up))
        for (left, right) in [(true, true), (false, false), (true, false), (false, true)] {
            let with = try picture(left, right, shadow: true), without = try picture(left, right, shadow: false), what = "\(left) \(right) × \(scale)"
            /// How much darker the shadow makes the column of pixels `x` in all, and in the row right under the bar.
            func dark(_ x: Int) -> Int { (0..<with.height).reduce(0) { $0 + without.pixel(x, $1).g - with.pixel(x, $1).g } }
            func foot(_ x: Int) -> Int { without.pixel(x, below).g - with.pixel(x, below).g }
            // The week goes from 2 to 670 points; the bar covers half a point more.
            let first = Int(2 * scale), last = Int(670 * scale) - 1, cover = Int((0.5 * scale).rounded(.up)), middle = foot(Int(300 * scale))
            XCTAssertGreaterThan(middle, 5, "\(what): there is a shadow")
            for (goesOn, inside, outside) in [(left, first, (0..<first - cover).map { $0 }), (right, last, (last + 1 + cover..<last + Int(6 * scale)).map { $0 })] {
                XCTAssertEqual(outside.map(dark).max(), goesOn ? 0 : outside.map(dark).max(), "\(what): nothing beside the week")
                if goesOn { XCTAssertEqual(foot(inside), middle, accuracy: 1, "\(what): as dark up to the edge") } else { XCTAssertLessThan(foot(inside), middle, "\(what): rounded off") }
            }
        }
    }
}
