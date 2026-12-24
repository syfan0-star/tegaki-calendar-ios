import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.13; ReliefShade.swift): the shadow of the relief paper's slabs and the small pictures they are
// drawn with.
//
// - Below a slab the page grows lighter all the way from the side band to the paper: no gap, no hard end, on the month, the year,
//   the week and the day, at one page across, twice that and the largest zoom, for each step.
// - So it is under a date's slab in the week's and the day's heading and under a bar in the all-day band, which are views.
// - The shadow ends where `ReliefShade.place` says, inside the cell on the month and the year.
// - An edge of a slab lies on the same pixel in the page and in a part of it drawn by itself.
// - A slab put together from the small pictures is the slab drawn as paths.
// - An event's shadow is a part of the paper: a zoom only magnifies it. An event that is over has half of it.
// - With 「コントラストを上げる」 a day's slab and a heading's have a dark edge.
// - The pictures kept are few and small, and a full page makes none at its second drawing.
@MainActor
final class ReliefShadeTests: XCTestCase {
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(4 * 3_600) }
    private static let levels: [ReliefLevel] = [.one, .two, .three]

    // MARK: - Helpers

    private func near(_ p: [Int], _ hex: String, _ tolerance: Int = 1) -> Bool {
        let value = Int(hex.dropFirst(), radix: 16) ?? 0
        return zip(p, [value >> 16 & 0xff, value >> 8 & 0xff, value & 0xff]).allSatisfy { abs($0 - $1) <= tolerance }
    }

    private struct Bitmap {
        var bytes: [UInt8]
        var width: Int
        var height: Int

        func pixel(_ x: Int, _ y: Int) -> [Int] {
            guard x >= 0, y >= 0, x < width, y < height else { return [-1, -1, -1] }
            return (0..<3).map { Int(bytes[(y * width + x) * 4 + $0]) }
        }

        /// As the eye weighs it (0 to 255).
        func light(_ x: Int, _ y: Int) -> Double {
            let p = pixel(x, y)
            return 0.299 * Double(p[0]) + 0.587 * Double(p[1]) + 0.114 * Double(p[2])
        }
    }

    private func bitmap(_ size: CGSize, scale: CGFloat, opaque: Bool = true, _ draw: (CGContext) -> Void) throws -> Bitmap {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = opaque
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return Bitmap(bytes: bytes, width: image.width, height: image.height)
    }

    private struct Page {
        var kind: PageKind
        var content: PaperContent
        /// The same page without a slab.
        var bare: PaperContent
        /// The outline of the slab that is looked at (lu), and the relief for each step.
        var slab: CGRect
        var relief: (ReliefLevel) -> ReliefStyle
    }

    private func event(_ day: DayKey, _ from: Double, _ to: Double, allDay: Bool = false) -> LayoutEvent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: "e", title: "", allDay: allDay, start: start.addingTimeInterval(from * 3_600), end: start.addingTimeInterval(to * 3_600),
                           colorHex: "#2563eb", calendarId: "c")
    }

    /// The month, the year, the week and the day with one slab each on a weekday, clear of the words and the lines.
    private func pages() throws -> [Page] {
        let thursday = DayKey(year: 2026, month: 10, day: 15)
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        let events = [event(thursday, 9, 10.7)]
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: thursday, events: events, inkBottoms: [:], now: now))
        let day = DayLayoutEngine.layout(DayLayoutInput(day: thursday, events: events, inkBottoms: [:], now: now))
        func outline(_ cell: CGRect?, _ kind: PageKind) throws -> CGRect {
            let shape = try XCTUnwrap(ReliefSlabPlan.geometry(cell: try XCTUnwrap(cell), level: .three, kind: kind))
            return shape.face.union(shape.band)
        }
        let monthPage = try XCTUnwrap(PaperSpan.paperContent(of: month)), yearPage = try XCTUnwrap(PaperSpan.paperContent(of: year))
        var noWeek = week, noDay = day
        noWeek.timedBoxes = []
        noDay.timedBoxes = []
        return [
            Page(kind: .month, content: monthPage, bare: monthPage, slab: try outline(month.cells[.day(thursday)], .month)) { ReliefStyle(dayLevels: [thursday: $0]) },
            Page(kind: .year, content: yearPage, bare: yearPage, slab: try outline(year.cells[.yearDay(month: 10, day: 15)], .year)) { ReliefStyle(dayLevels: [thursday: $0]) },
            Page(kind: .week, content: .week(WeekPaperContent(layout: week)), bare: .week(WeekPaperContent(layout: noWeek)), slab: try XCTUnwrap(week.timedBoxes.first).frame) { ReliefStyle(eventRelief: ["e": EventRelief(level: $0)]) },
            Page(kind: .day, content: .day(DayPaperContent(layout: day)), bare: .day(DayPaperContent(layout: noDay)), slab: try XCTUnwrap(day.timedBoxes.first).frame) { ReliefStyle(eventRelief: ["e": EventRelief(level: $0)]) },
        ]
    }

    /// One page across, twice that, the largest: on the iPhone (402 pt, 3 px a point) and the iPad (1,032 pt, 2 px a point).
    private func zooms(_ kind: PageKind) -> [(zoom: CGFloat, scale: CGFloat)] {
        [(CGFloat(402), CGFloat(3)), (1_032, 2)].flatMap { width, scale in
            let fit = ZoomPolicy.fitZoom(kind, viewportWidth: width)
            return [fit, 2 * fit, ZoomPolicy.maxZoom(kind, viewportWidth: width)].map { (zoom: $0, scale: scale) }
        }
    }

    /// The paper around `spot` (lu) as its layer shows it, `size` points big; `at`: the pixel of a place of the paper.
    private func shown(_ content: PaperContent, _ relief: ReliefStyle?, zoom: CGFloat, scale: CGFloat, around spot: CGPoint, size: CGSize = CGSize(width: 120, height: 120))
        throws -> (Bitmap, at: (CGPoint) -> CGPoint) {
        let view = PaperView(content: content)
        view.relief = relief
        view.contentScaleFactor = scale
        let whole = content.size
        func even(_ v: CGFloat) -> CGFloat { max(0, (v * scale).rounded() / scale) }
        view.show(visible: CGRect(origin: CGPoint(x: even(spot.x * zoom - size.width / 2), y: even(spot.y * zoom - size.height / 2)), size: size), zoom: zoom,
                  contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
        view.layer.displayIfNeeded()
        let window = view.contentWindow
        let picture = try bitmap(view.bounds.size, scale: scale) { view.layer.render(in: $0) }
        return (picture, { CGPoint(x: ($0.x * zoom - window.minX) * scale, y: ($0.y * zoom - window.minY) * scale) })
    }

    // MARK: - The shadow

    /// Down a column of pixels from the middle of the side band: the band, then the darkest of the shadow right under it, lighter and
    /// lighter, the paper; no step is higher than the one from the band.
    func testTheShadowBeginsAtTheSideBandAndFadesOut() throws {
        var compared = 0, whole = 0
        for page in try pages() {
            for (zoom, scale) in zooms(page.kind) {
                for level in Self.levels {
                    let what = "\(page.kind) \(level) at \(zoom) × \(scale)"
                    // A quarter from the left: clear of the words and of the hour's dashes.
                    let foot = CGPoint(x: page.slab.minX + page.slab.width / 4, y: page.slab.maxY)
                    let (picture, at) = try shown(page.content, page.relief(level), zoom: zoom, scale: scale, around: foot)
                    let (bare, _) = try shown(page.bare, ReliefStyle(), zoom: zoom, scale: scale, around: foot)
                    let x = Int(at(foot).x), end = Int(at(foot).y.rounded())
                    let thickness = page.kind == .week || page.kind == .day ? ReliefPaper.eventGeometry(frame: page.slab, level: level, kind: page.kind).band.height
                        : ReliefLevel.thickness(level, on: page.kind)
                    let band = picture.light(x, end - max(1, Int(thickness * zoom * scale / 2)))
                    let shade = page.kind == .week || page.kind == .day ? ReliefPaper.eventShade(frame: page.slab, level: level, kind: page.kind, zoom: zoom)
                        : ReliefPaper.dayShade(level, kind: page.kind)
                    let reach = Int((shade.reach * zoom * scale).rounded(.up))
                    // What the shadow takes from the paper; without the lines of the page, which lie over it (under a year's slab at one
                    // page across the line is the very next pixel).
                    let rows = (0..<reach + 6).filter { near(bare.pixel(x, end + $0), ReliefPalette.paper) }
                    guard rows.first == 0 else {
                        XCTAssertTrue(page.kind == .year && zoom * scale < 1.1, "\(what): clear of the lines")
                        continue
                    }
                    let column = rows.map { bare.light(x, end + $0) - picture.light(x, end + $0) }
                    XCTAssertGreaterThan(column[0], 5, "\(what): no gap under the band \(column)")
                    XCTAssertLessThan(band, picture.light(x, end), "\(what): the band is darker than its shadow")
                    for (above, below) in zip(column, column.dropFirst()) {
                        XCTAssertGreaterThanOrEqual(above + 0.001, below, "\(what): lighter all the way \(column)")
                    }
                    compared += 1
                    XCTAssertEqual(column.last ?? 1, 0, accuracy: 0.001, "\(what): the paper at the end")
                    // The last pixel that shows is a trace: it fades out. (Two pixels cannot say more than this, one nothing.)
                    let seen = column.filter { $0 > 0.001 }
                    guard seen.count > 1 else { continue }
                    XCTAssertLessThanOrEqual(seen[seen.count - 1], max(2, seen[0] * (seen.count > 2 ? 0.3 : 0.6)), "\(what): no hard end \(column)")
                    whole += 1
                }
            }
        }
        XCTAssertGreaterThanOrEqual(compared, 4 * 6 * 3 - 3, "all but the year's at one page across on the iPhone")
        XCTAssertGreaterThanOrEqual(whole, 55)
    }

    /// The heading's slabs and the band's bars: under the side band lighter and lighter to the paper, nothing above, nothing out of the
    /// cell's 2 points or the gap to the next lane.
    func testTheShadowOfAHeadingAndABarFadesOut() throws {
        func drawn(_ view: some View, scale: CGFloat) throws -> Bitmap {
            let renderer = ImageRenderer(content: view.background(Color(uiColor: ReliefInk.paper)))
            renderer.scale = scale
            renderer.isOpaque = true
            let image = try XCTUnwrap(renderer.cgImage)
            return try bitmap(CGSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale), scale: scale) { ctx in
                UIImage(cgImage: image, scale: scale, orientation: .up).draw(at: .zero)
                _ = ctx
            }
        }
        for scale in [CGFloat(2), 3] {
            for level in Self.levels {
                for small in [false, true] {
                    let what = "a heading \(level), small \(small), × \(scale)"
                    let picture = try drawn(ReliefHeaderSlab(level: level, small: small).frame(width: 110, height: 38).padding(4), scale: scale)
                    // The cell is 4 points inside the picture, the slab 2 inside the cell.
                    let x = Int(59 * scale), slab = Int(40 * scale), end = Int(42 * scale), paper = picture.light(1, 1)
                    let column = (slab..<end + 2).map { paper - picture.light(x, $0) }
                    XCTAssertGreaterThan(column[0], 5, "\(what): no gap \(column)")
                    XCTAssertGreaterThan(paper - picture.light(x, slab - 1), column[0], "\(what): the band is darker")
                    for (above, below) in zip(column, column.dropFirst()) { XCTAssertGreaterThanOrEqual(above + 0.001, below, "\(what): \(column)") }
                    XCTAssertLessThanOrEqual(column[end - slab - 1], 2, "\(what): no hard end \(column)")
                    XCTAssertEqual(column[end - slab], 0, accuracy: 0.001, "\(what): inside the cell")
                    XCTAssertEqual(picture.light(x, Int(6 * scale) - 2), paper, accuracy: 0.001, "\(what): nothing above")
                    for y in 0..<picture.height { XCTAssertEqual(picture.light(Int(4 * scale) - 1, y), paper, accuracy: 0.001, "\(what): inside the cell at its side") }
                }
            }
            let shape = RoundedRectangle(cornerRadius: 4)
            let picture = try drawn(shape.fill(Color.red).background(ReliefSheets(shape: shape, shade: ReliefPaper.bandShade)).frame(width: 90, height: 18).padding(4), scale: scale)
            let x = Int(49 * scale), end = Int(22 * scale), paper = picture.light(1, 1)
            let column = (end..<end + Int(3 * scale)).map { paper - picture.light(x, $0) }
            XCTAssertGreaterThan(column[0], 5, "a bar: \(column)")
            for (above, below) in zip(column, column.dropFirst()) { XCTAssertGreaterThanOrEqual(above + 0.001, below, "a bar: \(column)") }
            XCTAssertEqual(column[Int(AllDayBandMetrics.minGapPoints * scale) - 1], 0, accuracy: 0.001, "a bar: gone before the next lane \(column)")
        }
    }

    /// The fade itself: full at the edge, gone at its reach, never darker further out, and flatter towards the end.
    func testTheFadeHasNoStep() {
        XCTAssertEqual(ReliefShade.fade(-1), 1)
        XCTAssertEqual(ReliefShade.fade(0), 1)
        XCTAssertEqual(ReliefShade.fade(1), 0)
        XCTAssertEqual(ReliefShade.fade(2), 0)
        let steps = (0..<20).map { ReliefShade.fade(CGFloat($0) / 20) - ReliefShade.fade(CGFloat($0 + 1) / 20) }
        for (one, next) in zip(steps, steps.dropFirst()) { XCTAssertGreaterThan(one, next) }
        XCTAssertLessThan(steps[19], 0.01)
    }

    /// A slab with less than a day's room for its shadow (a quarter of an hour on the iPad's week at one page across is about 11 pt
    /// high) has a smaller one, as even as the others: no hard step in what shows around the box.
    func testTheShadowOfAShortBoxIsSoft() throws {
        for (width, height, level) in [(120, 11, .three), (120, 11, .one), (120, 22, .three), (20, 60, .three), (9, 9, .three), (120, 80, .three), (300, 200, .three)]
            as [(CGFloat, CGFloat, ReliefLevel)] {
            let box = CGRect(x: 30, y: 30, width: width, height: height), what = "\(width)×\(height) \(level)"
            let shade = ReliefPaper.eventShade(frame: box, level: level, kind: .week, zoom: 1)
            XCTAssertLessThanOrEqual(shade.reach, height / 2, what)
            let size = CGSize(width: 360, height: 260)
            let drawn = try bitmap(size, scale: 2) { ctx in
                ctx.setFillColor(UIColor.white.cgColor)
                ctx.fill(CGRect(origin: .zero, size: size))
                let pixels = ReliefPixels(ctx)
                pixels.paint { shade.draw(under: box, corner: ReliefPaper.eventCorner, in: pixels, visible: pixels.covering(CGRect(origin: .zero, size: size))) }
            }
            var steepest = 0, darkest = 255
            let covered = CGRect(x: box.minX * 2, y: box.minY * 2, width: box.width * 2 + 1, height: box.height * 2 + 1)
            for y in 1..<drawn.height {
                for x in 1..<drawn.width where !covered.contains(CGPoint(x: x, y: y)) {
                    let here = drawn.pixel(x, y)[0]
                    darkest = min(darkest, here)
                    for (x, y) in [(x - 1, y), (x, y - 1)] where !covered.contains(CGPoint(x: x, y: y)) { steepest = max(steepest, abs(here - drawn.pixel(x, y)[0])) }
                }
            }
            XCTAssertLessThan(darkest, 250, "\(what): there is a shadow")
            XCTAssertLessThanOrEqual(steepest, 8, what)
            // Nothing above the box, and nothing out of its place.
            let place = shade.place(under: box)
            for y in 0..<drawn.height {
                for x in 0..<drawn.width where !place.insetBy(dx: -0.5, dy: -0.5).contains(CGPoint(x: (CGFloat(x) + 0.5) / 2, y: (CGFloat(y) + 0.5) / 2)) {
                    if drawn.pixel(x, y) != [255, 255, 255] { return XCTFail("\(what): \(x), \(y) is out of the shadow's place") }
                }
            }
        }
    }

    // MARK: - Its reach

    /// §3.12: a day's shadow stays inside its cell's margin, a bar's inside the gap to the next one, the heading's inside its margin,
    /// the band's inside the gap of its lanes, an event's within half its box. The step shows a little in it.
    func testTheShadowsStayInTheirPlaces() {
        for kind in [PageKind.month, .year] {
            var before: CGFloat = 0
            for level in Self.levels {
                let shade = ReliefPaper.dayShade(level, kind: kind), cell = CGRect(x: 0, y: 0, width: 150, height: 90)
                guard let (face, band) = ReliefSlabPlan.geometry(cell: cell, level: level, kind: kind) else { return XCTFail("no slab") }
                XCTAssertTrue(cell.contains(shade.place(under: face.union(band)).insetBy(dx: 0.001, dy: 0.001)), "\(kind) \(level): inside the cell")
                XCTAssertGreaterThan(shade.reach, before, "more for each step")
                before = shade.reach
            }
        }
        XCTAssertLessThanOrEqual(ReliefPaper.barShade(frame: CGRect(x: 0, y: 0, width: 100, height: 30), kind: .month).reach, 3)
        XCTAssertLessThanOrEqual(ReliefPaper.barShade(frame: CGRect(x: 0, y: 0, width: 100, height: 30), kind: .year).reach, 2)
        XCTAssertLessThanOrEqual(ReliefPaper.bandShade.reach, AllDayBandMetrics.minGapPoints)
        XCTAssertLessThanOrEqual(ReliefPaper.headingShade(.three).reach, 2)
        for kind in [PageKind.week, .day] {
            for zoom in [0.335, 1, 2.68, 4.13] as [CGFloat] {
                for height in [9, 22, 60, 400] as [CGFloat] {
                    for level in Self.levels {
                        let shade = ReliefPaper.eventShade(frame: CGRect(x: 0, y: 0, width: 80, height: height), level: level, kind: kind, zoom: zoom)
                        XCTAssertLessThanOrEqual(shade.reach, height / 2)
                        XCTAssertGreaterThan(shade.reach, 0)
                    }
                }
            }
        }
    }

    /// An event's shadow is one and a half times its side band at every zoom, so nothing jumps when a pinch ends (the paper is drawn
    /// again then); a band too thin to be seen has 1.5, 2 or 2.5 points. The step shows in its length and its strength.
    func testAnEventsShadowIsAPartOfThePaper() {
        let box = CGRect(x: 0, y: 0, width: 80, height: 200)
        for kind in [PageKind.week, .day] {
            var before = ReliefShade(reach: 0, strength: 0)
            for (level, least) in zip(Self.levels, [1.5, 2, 2.5] as [CGFloat]) {
                let band = ReliefPaper.eventGeometry(frame: box, level: level, kind: kind).band.height
                for (zoom, _) in zooms(kind) + [(zoom: 0.05, scale: 2)] {
                    let shade = ReliefPaper.eventShade(frame: box, level: level, kind: kind, zoom: zoom)
                    XCTAssertEqual(shade.reach, max(band * 1.5, least / zoom), accuracy: 0.001, "\(kind) \(level) at \(zoom)")
                }
                let largest = zooms(kind).map(\.zoom).max() ?? 1, shade = ReliefPaper.eventShade(frame: box, level: level, kind: kind, zoom: largest)
                XCTAssertEqual(shade.reach, ReliefPaper.eventShade(frame: box, level: level, kind: kind, zoom: largest / 2).reach, "\(kind) \(level): the same on the paper")
                XCTAssertGreaterThan(shade.reach, before.reach)
                XCTAssertGreaterThan(shade.strength, before.strength)
                before = shade
            }
        }
    }

    /// An event that is over lies lower than the ones to come: a shadow as long and half as dark. One in progress has the whole.
    func testAnEventThatIsOverHasHalfTheShadow() throws {
        for page in try pages() where page.kind == .week || page.kind == .day {
            for (zoom, scale) in zooms(page.kind) {
                for level in Self.levels {
                    let what = "\(page.kind) \(level) at \(zoom) × \(scale)", foot = CGPoint(x: page.slab.minX + page.slab.width / 4, y: page.slab.maxY)
                    func column(_ past: Bool, _ current: Bool) throws -> [Double] {
                        let relief = ReliefStyle(eventRelief: ["e": EventRelief(level: level, past: past, current: current)])
                        let (picture, at) = try shown(page.content, relief, zoom: zoom, scale: scale, around: foot)
                        let (bare, _) = try shown(page.bare, ReliefStyle(), zoom: zoom, scale: scale, around: foot)
                        let x = Int(at(foot).x), end = Int(at(foot).y.rounded())
                        return (0..<3).map { bare.light(x, end + $0) - picture.light(x, end + $0) }
                    }
                    let coming = try column(false, false), over = try column(true, false)
                    XCTAssertGreaterThan(over[0], 2, "\(what): there is one")
                    XCTAssertEqual(over[0], coming[0] / 2, accuracy: 1.6, "\(what): \(over), \(coming)")
                    XCTAssertLessThan(over[0], coming[0] * 0.7, "\(what): \(over), \(coming)")
                    XCTAssertEqual(try column(true, true), coming, "\(what): in progress")
                    let shade = ReliefPaper.eventShade(frame: page.slab, level: level, kind: page.kind, zoom: zoom), past = ReliefPaper.eventShade(frame: page.slab, level: level, kind: page.kind, zoom: zoom, past: true)
                    XCTAssertEqual(past.reach, shade.reach, "as long")
                    XCTAssertEqual(past.strength, shade.strength / 2, accuracy: 0.0001)
                }
            }
        }
    }

    // MARK: - Its edge

    /// 「コントラストを上げる」: a dark line a point wide goes round the face of a day's slab, on the year at one page across too, and round
    /// a date's in the heading; without it the edge is the faint one.
    func testWithIncreasedContrastADaysSlabHasADarkEdge() throws {
        XCTAssertEqual(ReliefInk.darkEdge, ReliefInk.ink2)
        XCTAssertGreaterThan(ReliefPalette.contrastRatio(ReliefPalette.ink2, ReliefPalette.slabFace), 4.5)
        for page in try pages() where page.kind == .month || page.kind == .year {
            for (zoom, scale) in zooms(page.kind) {
                let what = "\(page.kind) at \(zoom) × \(scale)", side = CGPoint(x: page.slab.minX, y: page.slab.minY + page.slab.height * 0.4)
                func edge(_ increasedContrast: Bool) throws -> [[Int]] {
                    var relief = page.relief(.two)
                    relief.increasedContrast = increasedContrast
                    let (picture, at) = try shown(page.content, relief, zoom: zoom, scale: scale, around: side)
                    let x = Int((at(side).x + 0.5).rounded(.down)), y = Int(at(side).y)
                    return [picture.pixel(x, y), picture.pixel(x + Int(scale) + 1, y)]
                }
                let dark = try edge(true), light = try edge(false)
                XCTAssertTrue(near(dark[0], ReliefPalette.ink2, 3), "\(what): \(dark)")
                XCTAssertTrue(near(dark[1], ReliefPalette.slabFace, 3), "\(what): the face beside it \(dark)")
                XCTAssertGreaterThan(light[0].min() ?? 0, 210, "\(what): faint \(light)")
            }
        }
        func heading(_ relief: ReliefStyle) throws -> Bitmap {
            let day = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: now))
            let renderer = ImageRenderer(content: StickyHeaderView(paper: .day(DayPaperContent(layout: day)), now: now, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 700),
                                                                   onDayTap: { _ in }, onMonthTap: { _ in }, relief: relief).frame(width: 700))
            renderer.scale = 2
            renderer.isOpaque = true
            let image = try XCTUnwrap(renderer.cgImage)
            return try bitmap(CGSize(width: image.width / 2, height: image.height / 2), scale: 2) { _ in UIImage(cgImage: image, scale: 2, orientation: .up).draw(at: .zero) }
        }
        /// The rows of pixels with a long run of the dark line's colour.
        func lines(_ picture: Bitmap) -> Int {
            (0..<picture.height).filter { y in
                var run = 0, most = 0
                for x in 0..<picture.width { run = near(picture.pixel(x, y), ReliefPalette.ink2, 12) ? run + 1 : 0; most = max(most, run) }
                return most > 200
            }.count
        }
        for (level, increasedContrast) in [(ReliefLevel.two, true), (.two, false), (.flat, true)] {
            // Above and below the date, two pixels wide.
            XCTAssertEqual(lines(try heading(ReliefStyle(increasedContrast: increasedContrast, dayLevels: [wednesday: level]))), level == .two && increasedContrast ? 4 : 0, "\(level) \(increasedContrast)")
        }
    }

    /// A part of the page that touches a slab only at the half of its edge that lies outside holds that half: a mended place shows no
    /// gap in the line.
    func testAPartAtTheSideOfASlabHoldsItsEdge() throws {
        let day = DayKey(year: 2026, month: 10, day: 15), size = CGSize(width: 200, height: 120), frame = CGRect(x: 40, y: 30, width: 100, height: 60)
        var box = DayLayoutEngine.layout(DayLayoutInput(day: day, events: [event(day, 9, 10.7)], inkBottoms: [:], now: now))
        box.timedBoxes = box.timedBoxes.map { var box = $0; box.frame = frame; return box }
        box.nowLine = nil
        for (increasedContrast, reduceTransparency) in [(false, false), (true, false), (true, true)] {
            let relief = ReliefStyle(increasedContrast: increasedContrast, reduceTransparency: reduceTransparency, eventRelief: ["e": EventRelief(level: .two)])
            func drawn(_ dirty: CGRect) throws -> Bitmap {
                try bitmap(size, scale: 2) { ctx in
                    ctx.setFillColor(ReliefInk.paper.cgColor)
                    ctx.fill(CGRect(origin: .zero, size: size))
                    ctx.clip(to: dirty)
                    ReliefPaper.drawTimedEvents(box, kind: .day, relief: relief, in: ctx, dirty: dirty, zoom: 1, under: [])
                }
            }
            let whole = try drawn(CGRect(origin: .zero, size: size))
            for part in [CGRect(x: 30, y: 0, width: 10, height: 120), CGRect(x: 140, y: 0, width: 10, height: 120), CGRect(x: 0, y: 20, width: 200, height: 10)] {
                let picture = try drawn(part)
                var seen = 0
                for y in Int(part.minY * 2)..<Int(part.maxY * 2) {
                    for x in Int(part.minX * 2)..<Int(part.maxX * 2) {
                        if zip(picture.pixel(x, y), whole.pixel(x, y)).contains(where: { abs($0 - $1) > 1 }) { return XCTFail("\(part), contrast \(increasedContrast): \(x), \(y) \(picture.pixel(x, y)), \(whole.pixel(x, y))") }
                        if !near(whole.pixel(x, y), ReliefPalette.paper) { seen += 1 }
                    }
                }
                XCTAssertGreaterThan(seen, 40, "\(part): the edge is there")
            }
        }
    }

    /// What a slab with its shadow changes on the page is inside its cell, to the pixel the slab's edge is laid on; and without the
    /// shadow (「透明度を下げる」) an event, a bar and a chip change nothing outside themselves and their edge.
    func testNothingIsDrawnOutsideThePlace() throws {
        for page in try pages() where page.kind == .month || page.kind == .year {
            for (zoom, scale) in zooms(page.kind) {
                let foot = CGPoint(x: page.slab.minX, y: page.slab.maxY), cell = page.slab.insetBy(dx: -ReliefPaper.dayMargin(page.kind), dy: -ReliefPaper.dayMargin(page.kind))
                let (picture, at) = try shown(page.content, page.relief(.three), zoom: zoom, scale: scale, around: foot)
                let (bare, _) = try shown(page.bare, ReliefStyle(), zoom: zoom, scale: scale, around: foot)
                try expectChanges(picture, bare, inside: CGRect(origin: at(cell.origin), size: CGSize(width: cell.width * zoom * scale, height: cell.height * zoom * scale))
                    .insetBy(dx: -1, dy: -1), "\(page.kind) at \(zoom) × \(scale)")
            }
        }
        let day = DayKey(year: 2026, month: 10, day: 15), size = CGSize(width: 400, height: 200), frame = CGRect(x: 40.3, y: 30.2, width: 260.4, height: 60.5)
        var box = DayLayoutEngine.layout(DayLayoutInput(day: day, events: [event(day, 9, 10.7)], inkBottoms: [:], now: now))
        box.timedBoxes = box.timedBoxes.map { var box = $0; box.frame = frame; return box }
        box.nowLine = nil
        var seen = 0
        for reduceTransparency in [true, false] {
            for increasedContrast in [false, true] {
                var relief = ReliefStyle(eventRelief: ["e": EventRelief(level: .three)])
                relief.reduceTransparency = reduceTransparency
                relief.increasedContrast = increasedContrast
                for zoom in [0.4, 1, 1.9] as [CGFloat] {
                    let edge = ReliefPaper.edgeReach(relief, zoom: zoom), all = CGRect(origin: .zero, size: size)
                    for kind in [PageKind.month, .year, .day] {
                        let drawn = try bitmap(size, scale: 2, opaque: false) { ctx in
                            ctx.scaleBy(x: zoom, y: zoom)
                            guard kind != .day else { return ReliefPaper.drawTimedEvents(box, kind: .day, relief: relief, in: ctx, dirty: all, zoom: zoom, under: []) }
                            let pixels = ReliefPixels(ctx)
                            ReliefPaper.drawBarSlab(pixels, frame: frame, kind: kind, tint: ReliefInk.tint(hex: "#2563eb", past: false, increasedContrast: increasedContrast), square: [],
                                                    corner: 4, stripe: 3, relief: relief, zoom: zoom, visible: pixels.covering(all))
                        }
                        let what = "\(kind) at \(zoom), reduced \(reduceTransparency), contrast \(increasedContrast)"
                        let place = reduceTransparency ? frame.insetBy(dx: -edge, dy: -edge)
                            : kind == .day ? try XCTUnwrap(ReliefPaper.shadow(of: try XCTUnwrap(box.timedBoxes.first), kind: .day, relief: relief, zoom: zoom)).union(frame.insetBy(dx: -edge, dy: -edge))
                            : ReliefPaper.barPlace(frame, kind: kind, relief: relief, zoom: zoom)
                        let pixels = CGRect(x: place.minX * zoom * 2, y: place.minY * zoom * 2, width: place.width * zoom * 2, height: place.height * zoom * 2)
                        let clear = Bitmap(bytes: [UInt8](repeating: 0, count: drawn.bytes.count), width: drawn.width, height: drawn.height)
                        try expectChanges(drawn, clear, inside: pixels.insetBy(dx: -1, dy: -1), what)
                        // And there is a shadow under its edge, or none.
                        let x = Int(frame.midX * zoom * 2), under = Int(((frame.maxY + edge) * zoom * 2 + 0.5).rounded(.up))
                        let last = kind == .day ? ReliefPaper.eventShade(frame: frame, level: .three, kind: .day, zoom: zoom).reach : ReliefPaper.barShade(frame: frame, kind: kind).reach
                        guard CGFloat(under) + 1.5 < (frame.maxY + last) * zoom * 2 || reduceTransparency else { continue }
                        XCTAssertEqual(drawn.bytes[(under * drawn.width + x) * 4 + 3] > 0, !reduceTransparency, what)
                        seen += reduceTransparency ? 0 : 1
                    }
                }
            }
        }
        XCTAssertGreaterThanOrEqual(seen, 10, "the shadow was looked for")
    }

    /// The pixels that differ are inside `place` (px) and there are some.
    private func expectChanges(_ one: Bitmap, _ two: Bitmap, inside place: CGRect, _ what: String) throws {
        XCTAssertEqual([one.width, one.height], [two.width, two.height])
        var inside = 0
        for y in 0..<one.height {
            for x in 0..<one.width where one.pixel(x, y) != two.pixel(x, y) {
                guard place.contains(CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(y) + 0.5)) else { return XCTFail("\(what): \(x), \(y) is outside \(place)") }
                inside += 1
            }
        }
        XCTAssertGreaterThan(inside, 0, what)
    }

    /// Every pixel is the same, but for two steps in four of them at most: the curve of a corner is worked out again further along.
    private func expectSame(_ one: Bitmap, _ two: Bitmap, _ what: String) throws {
        guard one.bytes != two.bytes else { return }
        let places = (0..<one.width * one.height).filter { one.pixel($0 % one.width, $0 / one.width) != two.pixel($0 % one.width, $0 / one.width) }
        let first = try XCTUnwrap(places.first)
        let most = places.flatMap { at in zip(one.pixel(at % one.width, at / one.width), two.pixel(at % one.width, at / one.width)).map { abs($0 - $1) } }.max() ?? 0
        guard places.count > 4 || most > 2 else { return }
        XCTFail("\(what): \(places.count) pixels, the first at \(first % one.width), \(first / one.width): \(one.pixel(first % one.width, first / one.width)), \(two.pixel(first % one.width, first / one.width))")
    }

    /// The page, a small picture of some of its events and a mended place lie a whole number of pixels apart: an edge goes to the
    /// same pixel in each, the ones in the middle of a pixel too (where the numbers' last digits would decide), and an edge in the
    /// middle goes inwards on either side.
    func testAnEdgeGoesToTheSamePixelInAPartOfThePage() throws {
        var middles = 0
        for (zoom, scale) in zooms(.month) + zooms(.day) {
            let format = UIGraphicsImageRendererFormat()
            format.scale = scale
            _ = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format).image { context in
                let ctx = context.cgContext
                @MainActor func edges(_ rect: CGRect, away: CGFloat) -> [CGFloat] {
                    ctx.saveGState()
                    defer { ctx.restoreGState() }
                    ctx.translateBy(x: -away / scale, y: -away / scale)
                    ctx.scaleBy(x: zoom, y: zoom)
                    let place = ReliefPixels(ctx).pixels(rect)
                    // The device counts its rows from the picture's foot, 4 points further down.
                    return [place.minX + away, place.minY + away + 4 * scale, place.maxX + away, place.maxY + away + 4 * scale]
                }
                for i in 0..<400 {
                    // From the middle of one pixel to the middle of another, and to a third of one.
                    let from = (CGFloat(i * 7) + 0.5) / (zoom * scale), to = (CGFloat(i * 7 + 40) + (i % 2 == 0 ? 0.5 : 0.3)) / (zoom * scale)
                    let rect = CGRect(x: from, y: from, width: to - from, height: to - from), one = edges(rect, away: 0)
                    let first = CGFloat(i * 7 + 1), last = CGFloat(i * 7 + 40)
                    if one != [first, first, last, last] { return XCTFail("edge \(i) at \(zoom) × \(scale): \(one)") }
                    for away in [1, 137, 2_411, 5_243] as [CGFloat] where edges(rect, away: away) != one {
                        return XCTFail("edge \(i) at \(zoom) × \(scale), \(away) pixels away: \(edges(rect, away: away)), \(one)")
                    }
                    middles += 1
                }
            }
        }
        XCTAssertEqual(middles, 12 * 400)
    }

    /// What is drawn around a day's slab, today's ring on the year, starts from the slab as it is drawn, on whole pixels: the cell for it
    /// is moved by half a pixel at most, and not at all where the day is flat.
    func testTheCellOfTodaysRingLiesOnTheSlabsPixels() throws {
        var moved = 0
        for (zoom, scale) in zooms(.year) + [(1.37, 2), (0.71, 3)] {
            for i in 0..<12 {
                let cell = CGRect(x: 40.2 + CGFloat(i) * 83.7, y: 13.1 + CGFloat(i) * 31.4, width: 83.7, height: 31.4), pixel = 1 / (zoom * scale)
                _ = try bitmap(CGSize(width: 4, height: 4), scale: scale) { ctx in
                    ctx.scaleBy(x: zoom, y: zoom)
                    let pixels = ReliefPixels(ctx)
                    XCTAssertEqual(ReliefSlabPlan.laid(cell, level: .flat, kind: .year, on: pixels), cell)
                    for level in Self.levels {
                        let laid = ReliefSlabPlan.laid(cell, level: level, kind: .year, on: pixels), what = "\(level) \(i) at \(zoom) × \(scale)"
                        guard let (face, band) = ReliefSlabPlan.geometry(cell: laid, level: level, kind: .year),
                              let drawn = ReliefSlabPlan.make([.init(cell: cell, level: level)], kind: .year, zoom: zoom, scale: scale).looks(in: pixels).first?.place else { return XCTFail(what) }
                        let slab = face.union(band), place = pixels.units(drawn)
                        for (one, two) in [(slab.minX, place.minX), (slab.minY, place.minY), (slab.maxX, place.maxX), (slab.maxY, place.maxY)] {
                            XCTAssertEqual(one, two, accuracy: 0.0001, what)
                        }
                        for (one, two) in [(laid.minX, cell.minX), (laid.minY, cell.minY), (laid.maxX, cell.maxX), (laid.maxY, cell.maxY)] {
                            XCTAssertEqual(one, two, accuracy: pixel * 0.51, what)
                            if abs(one - two) > pixel * 0.2 { moved += 1 }
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(moved, 100)
    }

    /// The page's lines, filled as rectangles, lie where the flat page strokes them: the same pixels, as wide, as light.
    func testTheRulesAreTheFlatPagesLines() throws {
        let size = CGSize(width: 90, height: 70), color = UIColor(red: 0.2, green: 0.3, blue: 0.1, alpha: 1)
        for (zoom, scale) in zooms(.month) + zooms(.year) {
            let spots = (1...6).map { CGFloat($0) * 10.37 / zoom }, far = CGPoint(x: size.width / zoom, y: size.height / zoom)
            func drawn(_ draw: (CGContext) -> Void) throws -> Bitmap {
                try bitmap(size, scale: scale) { ctx in
                    ctx.setFillColor(UIColor.white.cgColor)
                    ctx.fill(CGRect(origin: .zero, size: size))
                    ctx.scaleBy(x: zoom, y: zoom)
                    draw(ctx)
                }
            }
            let stroked = try drawn { ctx in
                ctx.setStrokeColor(color.cgColor)
                ctx.setLineWidth(PaperText.hairline(zoom))
                for y in spots { PaperText.addHorizontal(ctx, y: y, from: 0, to: far.x, zoom: zoom, scale: scale) }
                ctx.strokePath()
                for x in spots { PaperText.addVertical(ctx, x: x, from: 0, to: far.y, zoom: zoom, scale: scale) }
                ctx.strokePath()
            }
            let filled = try drawn { ctx in
                var rules = ReliefRules(zoom: zoom, scale: scale)
                for y in spots { rules.addHorizontal(y: y, from: 0, to: far.x) }
                rules.fill(ctx, color)
                for x in spots { rules.addVertical(x: x, from: 0, to: far.y) }
                rules.fill(ctx, color)
                XCTAssertTrue(rules.rects.isEmpty, "each line once")
            }
            XCTAssertEqual([stroked.width, stroked.height], [filled.width, filled.height])
            let most = zip(stroked.bytes, filled.bytes).map { abs(Int($0) - Int($1)) }.max() ?? 255
            XCTAssertLessThanOrEqual(most, 2, "at \(zoom) × \(scale)")
            XCTAssertTrue(stroked.bytes.contains { $0 < 128 }, "there are lines")
        }
    }

    // MARK: - The pictures

    /// A slab put together from corners, strips and plain fills is the slab drawn in one piece: a day's slab, a bar,
    /// a chip and an event's shadow, from the smallest to one wider and taller than a strip; and a part of it is that part.
    func testASlabFromPiecesIsTheSlabInOnePiece() throws {
        let blue = ReliefInk.tint(hex: "#2563eb", past: false, increasedContrast: false), edge = ReliefPicture.packed(blue.edge)
        let day = ReliefPicture.Look.Slab(thickness: 6.4, face: ReliefPicture.packed(ReliefInk.slabFace), side: ReliefPicture.packed(ReliefInk.slabSide),
                                          edge: ReliefPicture.packed(ReliefInk.edge), edgeWidth: 1.5, light: 1.5)
        let bar = ReliefPicture.Look.Slab(thickness: 2.3, face: ReliefPicture.packed(blue.face), side: edge, edge: edge, edgeWidth: 1, stripe: ReliefPicture.packed(blue.event), stripeWidth: 5)
        var chip = bar
        chip.square = UIRectCorner([.topLeft, .bottomLeft]).rawValue
        var inPieces = 0
        for slab in [day, bar, chip, nil] as [ReliefPicture.Look.Slab?] {
            for (width, height) in [(9, 7), (30, 40), (90, 60), (301, 97), (401, 30), (401, 300), (777, 40), (1_100, 700), (120, 900)] as [(CGFloat, CGFloat)] {
                let size = CGSize(width: width, height: height), what = "\(width)×\(height), \(slab.map { $0.square == nil ? "a day" : "a chip" } ?? "a shadow")"
                let corner = min(8.6, width / 2, height / 2)
                let look = ReliefPicture.look(corner: corner, shade: ReliefShade(reach: min(7.3, height / 2), strength: 0.14), slab: slab, size: size)
                var whole = look
                whole.width = Int(width)
                whole.height = Int(height)
                if look != whole { inPieces += 1 }
                let all = CGRect(x: 0, y: 0, width: width + 40, height: height + 40), place = CGRect(x: 20, y: 20, width: width, height: height)
                func drawn(_ look: ReliefPicture.Look, _ visible: CGRect) throws -> Bitmap {
                    try bitmap(all.size, scale: 1) { ctx in
                        ctx.setFillColor(ReliefInk.paper.cgColor)
                        ctx.fill(all)
                        ctx.clip(to: visible)
                        let pixels = ReliefPixels(ctx)
                        pixels.paint { ReliefPicture(look).draw(place, in: pixels, visible: visible) }
                    }
                }
                let one = try drawn(whole, all)
                try expectSame(try drawn(look, all), one, what)
                let part = CGRect(x: 20 + (width * 0.3).rounded(), y: 20 + (height * 0.4).rounded(), width: (width / 2).rounded(), height: (height / 2).rounded() + 15)
                try expectSame(try drawn(look, part), try drawn(whole, part), "\(what): a part")
                XCTAssertFalse(one.bytes == (try drawn(look, CGRect(x: 0, y: 0, width: 1, height: 1)).bytes), what)
            }
        }
        XCTAssertGreaterThanOrEqual(inPieces, 16)
    }

    /// However far one zooms and whatever one opens, the pictures kept are `ReliefPictures.limit` bytes at most, and so are the
    /// colours' numbers; a page drawn again makes none.
    func testThePicturesAreBounded() throws {
        ReliefPictures.removeAll()
        defer { ReliefPictures.removeAll() }
        XCTAssertLessThanOrEqual(ReliefPictures.limit, 4 * 1_024 * 1_024)
        var most = 0, largest = 0, sum = 0
        let face = ReliefPicture.Look.Slab(thickness: 6, face: 0xffff_ffff, side: 0xffe6_e2d9, edge: 0, edgeWidth: 0)
        for i in 0..<400 {
            let look = ReliefPicture.look(corner: 20 + CGFloat(i % 40), shade: ReliefShade(reach: 10 + CGFloat(i) / 100, strength: 0.1), slab: i % 2 == 0 ? face : nil, size: CGSize(width: 900 + i, height: 500))
            let made = ReliefPictures.picture(look)
            XCTAssertTrue(ReliefPictures.picture(look) === made, "kept")
            most = max(most, ReliefPictures.bytes)
            largest = max(largest, made.bytes)
            sum += made.bytes
        }
        XCTAssertGreaterThan(sum, 2 * ReliefPictures.limit, "far more were asked for")
        XCTAssertLessThanOrEqual(most, ReliefPictures.limit)
        XCTAssertGreaterThan(ReliefPictures.count, 1)
        XCTAssertLessThan(largest, ReliefPictures.limit / 4, "none is near the whole of it")

        // The pages, at every zoom: all of them fit, and the second drawing makes no picture.
        ReliefPictures.removeAll()
        for page in try pages() {
            for (zoom, scale) in zooms(page.kind) {
                let foot = CGPoint(x: page.slab.minX, y: page.slab.maxY)
                _ = try shown(page.content, page.relief(.two), zoom: zoom, scale: scale, around: foot)
                let count = ReliefPictures.count, bytes = ReliefPictures.bytes
                XCTAssertGreaterThan(count, 0)
                _ = try shown(page.content, page.relief(.two), zoom: zoom, scale: scale, around: foot)
                XCTAssertEqual(ReliefPictures.count, count)
                XCTAssertEqual(ReliefPictures.bytes, bytes)
            }
        }

        // The colours' numbers.
        for i in 0..<(3 * ReliefTints.limit) { _ = ReliefTints.tint(hex: String(format: "#%06x", i * 9_973 % 0xffffff), past: i % 2 == 0, increasedContrast: false) }
        XCTAssertLessThanOrEqual(ReliefTints.count, ReliefTints.limit)
        for past in [false, true] {
            for increasedContrast in [false, true] {
                for _ in 0..<2 {
                    let kept = ReliefTints.tint(hex: "#c2185b", past: past, increasedContrast: increasedContrast), made = ReliefInk.tint(hex: "#c2185b", past: past, increasedContrast: increasedContrast)
                    XCTAssertEqual([kept.face, kept.text, kept.edge, kept.event], [made.face, made.text, made.edge, made.event])
                }
            }
        }
    }

    /// The fullest pages there are, eight colours and an all-day event or more on every day, over a whole screen of the iPhone and the
    /// iPad at every zoom: the pictures of one page all fit, so its second drawing makes none (made again at every draw they cost more
    /// than the page).
    func testAFullPageInEightColoursMakesItsPicturesOnce() throws {
        let colors = ["#3b82f6", "#ef4444", "#33b679", "#f6bf26", "#8e24aa", "#039be5", "#0b8043", "#d50000"]
        var dice: UInt64 = 7
        func roll(_ n: Int) -> Int {
            dice = dice &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((dice >> 33) % UInt64(n))
        }
        func bars(_ first: DayKey, _ days: Int, each: Int) -> [LayoutEvent] {
            (0..<days * each).map { i in
                let start = first.adding(days: i / each).startOfDay(in: DayKey.deviceCalendar)
                return LayoutEvent(id: "b\(i)", title: "", allDay: true, start: start, end: start.addingTimeInterval(Double(1 + roll(3)) * 86_400), colorHex: colors[roll(8)], calendarId: "c")
            }
        }
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: bars(DayKey(year: 2026, month: 9, day: 28), 35, each: 2), inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: bars(DayKey(year: 2026, month: 1, day: 1), 365, each: 1), inkBottoms: [:], now: now))
        var relief = ReliefStyle()
        for d in 0..<365 { relief.dayLevels[DayKey(year: 2026, month: 1, day: 1).adding(days: d)] = Self.levels[roll(3)] }
        defer { ReliefPictures.removeAll() }
        for (kind, content) in [(PageKind.month, try XCTUnwrap(PaperSpan.paperContent(of: month))), (.year, try XCTUnwrap(PaperSpan.paperContent(of: year)))] {
            for (index, (zoom, scale)) in zooms(kind).enumerated() {
                let screen = index < 3 ? CGSize(width: 402, height: 700) : CGSize(width: 1_032, height: 1_200), spot = CGPoint(x: content.size.width / 2, y: screen.height / 2 / zoom)
                ReliefPictures.removeAll()
                _ = try shown(content, relief, zoom: zoom, scale: scale, around: spot, size: screen)
                let made = ReliefPictures.made, what = "\(kind) at \(zoom) × \(scale): \(ReliefPictures.count) pictures, \(ReliefPictures.bytes) bytes"
                XCTAssertGreaterThan(ReliefPictures.count, 15, what)
                XCTAssertLessThanOrEqual(ReliefPictures.bytes, ReliefPictures.limit, what)
                _ = try shown(content, relief, zoom: zoom, scale: scale, around: spot, size: screen)
                XCTAssertEqual(ReliefPictures.made, made, "\(what): made again")
            }
        }
    }
}
