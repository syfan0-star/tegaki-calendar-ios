import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §3.12, §3.13): the relief paper as it is drawn.
///
/// - An event's words can be read: 4.5 : 1 against the slab's face, 7 : 1 with 「コントラストを上げる」, the title and the time, over, in
///   progress and to come, in every colour of a calendar.
/// - Today's ring on the year follows the slab today stands on.
@MainActor
final class ReliefDrawnTests: XCTestCase {
    private typealias P = ReliefPalette
    private typealias Pixel = (r: Int, g: Int, b: Int)

    /// `ReliefPaletteTests`' colours: iOS Calendar's, grey, two yellows, near white, near black, and one that is no colour.
    private static let colours = ["#ff2968", "#ff9500", "#ffcc00", "#63da38", "#1badf8", "#cc73e1", "#a2845e", "#8e8e93", "#ffff00", "#fefefe", "#050505", "zz"]
    private let monday = DayKey(year: 2026, month: 10, day: 5)

    private enum State: CaseIterable { case past, current, coming }

    /// The page with one event as the paper draws it, 2 pixels a unit: `words` are full blocks, so a pixel of them has their whole colour.
    private func drawn(_ colour: String, _ state: State, strong: Bool, day: Bool, title: String, time: String, minutes: Int) throws -> (frame: CGRect, pixel: (CGPoint) -> Pixel) {
        let start = monday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(9 * 3_600)
        let event = LayoutEvent(id: "e", title: "e", allDay: false, start: start, end: start.addingTimeInterval(TimeInterval(minutes * 60)), colorHex: colour, calendarId: "c")
        let layout: any PageLayout
        if day {
            var page = DayLayoutEngine.layout(DayLayoutInput(day: monday, events: [event], inkBottoms: [:], now: start))
            page.timedBoxes[0].title = title
            page.timedBoxes[0].timeText = time
            page.timedBoxes[0].startText = time
            layout = page
        } else {
            var page = WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: [event], inkBottoms: [:], now: start, weekStart: .monday, extraFloor: 0, freeMemo: true))
            page.timedBoxes[0].title = title
            page.timedBoxes[0].timeText = time
            page.timedBoxes[0].startText = time
            layout = page
        }
        let frame = try XCTUnwrap(layout.timedBoxes.first).frame
        let relief = ReliefStyle(increasedContrast: strong, eventRelief: ["e": EventRelief(level: .two, past: state == .past, current: state == .current)])
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = true
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: frame.size, format: format).image { context in
            let ctx = context.cgContext
            ctx.translateBy(x: -frame.minX, y: -frame.minY)
            ReliefPaper.fillPaper(ctx, dirty: frame)
            ReliefPaper.drawTimedEvents(layout, kind: day ? .day : .week, relief: relief, in: ctx, dirty: frame, zoom: 1, under: [])
        }.cgImage)
        let width = image.width, height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return (frame, { point in
            let x = min(width - 1, max(0, Int(point.x * 2))), y = min(height - 1, max(0, Int(point.y * 2))), i = (y * width + x) * 4
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        })
    }

    private func hex(_ p: Pixel) -> String { String(format: "#%02x%02x%02x", p.r, p.g, p.b) }

    /// The words' colour and the face's: the darkest pixel right of the stripe and its ring, and one at the far right of the face.
    private func colours(_ page: (frame: CGRect, pixel: (CGPoint) -> Pixel)) -> (words: String, face: String) {
        let size = page.frame.size, face = page.pixel(CGPoint(x: size.width - 8, y: size.height * 0.4))
        var words = face
        for x in stride(from: CGFloat(12), to: size.width - 8, by: 1) {
            for y in stride(from: CGFloat(4), to: size.height * 0.6, by: 1) {
                let pixel = page.pixel(CGPoint(x: x, y: y))
                if pixel.r + pixel.g + pixel.b < words.r + words.g + words.b { words = pixel }
            }
        }
        return (hex(words), hex(face))
    }

    func testTheWordsReachTheContrastAsDrawn() throws {
        let block = "\u{2588}\u{2588}"
        for day in [false, true] {
            for colour in Self.colours {
                for state in State.allCases {
                    for strong in [false, true] {
                        // The title alone (an event under 30 minutes and a long one), the time alone (on its line, and before the title on one line).
                        for (title, time, minutes) in [(block, "", 15), (block, "", 180), ("", block, 180), ("", block, 35)] {
                            let page = try drawn(colour, state, strong: strong, day: day, title: title, time: time, minutes: minutes)
                            let (words, face) = colours(page), what = "\(colour) \(state) strong \(strong) day \(day) \(title.isEmpty ? "time" : "title") \(minutes) min: \(words) on \(face)"
                            XCTAssertEqual(face, EventTint.of(hex: colour, past: state == .past, increasedContrast: strong).face, what)
                            XCTAssertGreaterThanOrEqual(P.contrastRatio(words, face), strong ? 7 : 4.5, what)
                        }
                    }
                }
            }
        }
    }

    /// A past event is still told from a coming one: its face is lighter, and its words are paler where the colour lets them be.
    func testAPastEventIsStillPaler() throws {
        for colour in Self.colours {
            let coming = ReliefInk.tint(hex: colour, past: false, increasedContrast: false), past = ReliefInk.tint(hex: colour, past: true, increasedContrast: false)
            XCTAssertEqual(coming.title.cgColor.alpha, 1)
            XCTAssertLessThan(past.time.cgColor.alpha, 1.001)
            XCTAssertLessThanOrEqual(past.time.cgColor.alpha, past.title.cgColor.alpha)
            XCTAssertGreaterThanOrEqual(past.title.cgColor.alpha, 0.74 - 0.001)
            let faces = [false, true].map { EventTint.of(hex: colour, past: $0, increasedContrast: false).face }
            if colour != "#fefefe" { XCTAssertNotEqual(faces[0], faces[1], colour) }
        }
        XCTAssertEqual(ReliefInk.tint(hex: "#5856d6", past: true, increasedContrast: false).title.cgColor.alpha, 0.74, accuracy: 0.005, "a colour with dark words keeps the wish")
    }

    // MARK: Today's ring on the year

    /// Pixels a point, and zooms: the year as it opens on an iPhone (portrait, landscape) and an iPad (landscape, portrait), twice as near, the
    /// largest, and some at which no edge lies on a pixel's.
    private static let screens: [(scale: CGFloat, zooms: [CGFloat])] = [(3, [0.134, 0.287, 0.574, 1.13, 2.68]), (2, [0.34, 0.49, 0.68, 1.36, 1.71, 2.95])]

    private func year(today: DayKey, events: [LayoutEvent]) throws -> YearPageLayout {
        YearLayoutEngine.layout(YearLayoutInput(year: today.year, events: events, inkBottoms: [:], now: today.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(9 * 3_600)))
    }

    private func allDay(_ id: String, _ first: DayKey, days: Int) -> LayoutEvent {
        let start = first.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: "\u{2588}\u{2588}\u{2588}\u{2588}", allDay: true, start: start, end: first.adding(days: days).startOfDay(in: DayKey.deviceCalendar), colorHex: "#ef4444", calendarId: "c")
    }

    private struct Shot {
        var bytes: [UInt8]
        var width: Int
        var height: Int
        /// The part of the page it shows (pt).
        var window = CGRect.zero
        subscript(x: Int, y: Int) -> Pixel {
            let i = (y * width + x) * 4
            return (Int(bytes[i]), Int(bytes[i + 1]), Int(bytes[i + 2]))
        }
        /// How blue a pixel is.
        func blue(_ x: Int, _ y: Int) -> Int { self[x, y].b - self[x, y].r }
    }

    private func shot(_ image: CGImage) throws -> Shot {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return Shot(bytes: bytes, width: image.width, height: image.height)
    }

    /// `shown` (pt) of a page as the paper draws it, or, with `draw`, what `draw` draws there on white (in paper units).
    private func page(_ layout: any PageLayout, _ relief: ReliefStyle, zoom: CGFloat, scale: CGFloat, shown: CGRect, draw: ((CGContext, CGRect) -> Void)? = nil) throws -> Shot {
        let view = PaperView(content: try XCTUnwrap(PaperSpan.paperContent(of: layout)))
        view.relief = relief
        view.contentScaleFactor = scale
        view.show(visible: shown, zoom: zoom, contentSize: CGSize(width: layout.size.width * zoom, height: layout.size.height * zoom))
        let window = view.contentWindow, format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        format.preferredRange = .standard
        var shot = try shot(try XCTUnwrap(UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { context in
            guard let draw else { return view.draw(view.bounds) }
            UIColor.white.setFill()
            context.fill(view.bounds)
            context.cgContext.translateBy(x: -window.minX, y: -window.minY)
            context.cgContext.scaleBy(x: zoom, y: zoom)
            draw(context.cgContext, window)
        }.cgImage))
        shot.window = window
        return shot
    }

    /// The place of `cell` with the days around it, in whole points, an even number each way (the paper draws half as much more on each side).
    private func around(_ cell: CGRect, zoom: CGFloat) -> CGRect {
        CGRect(x: ((cell.minX - 20) * zoom).rounded(), y: ((cell.minY - 20) * zoom).rounded(),
               width: ((cell.width + 40) * zoom / 2).rounded() * 2, height: ((cell.height + 40) * zoom / 2).rounded() * 2)
    }

    /// Today's ring hides nothing: no pixel of it is one of the day's number, its weekday or its chips, nor one of a next day's slab, at every
    /// zoom, for each thickness of today's slab, in the middle of the page and at its ends, and it is there on all four sides.
    func testTodaysRingHidesNoWordNoChipAndNoSlab() throws {
        var drawn = 0
        for today in [DayKey(year: 2026, month: 10, day: 7), DayKey(year: 2026, month: 1, day: 1), DayKey(year: 2026, month: 12, day: 31)] {
            let events = [allDay("a", today, days: 1), allDay("b", today.adding(days: -1), days: 3), allDay("c", today, days: 1)]
            for (scale, zooms) in Self.screens {
                for zoom in zooms {
                    for (level, count, contrast) in [(ReliefLevel.one, 1, false), (.two, 2, false), (.three, 3, false), (.three, 2, true), (.flat, 0, false)] {
                        let what = "\(today) \(level) with \(count) chips, contrast \(contrast), at \(zoom) × \(scale)"
                        // The links from day to day go over the ring as over everything: left out here.
                        var full = try year(today: today, events: Array(events.prefix(count)))
                        for i in full.chips.indices { full.chips[i].linkToY = nil }
                        XCTAssertEqual(full.chips.filter { $0.day == today }.count, count, what)
                        let cell = try XCTUnwrap(full.cells[.yearDay(month: today.month, day: today.day)]), shown = around(cell, zoom: zoom)
                        var relief = ReliefStyle(increasedContrast: contrast)
                        relief.dayLevels = [today: level]
                        // The same page without the day's words, and with its chips in another colour: the ring is the same in all three.
                        var wordless = full, recoloured = full
                        wordless.dateLabels[try XCTUnwrap(full.dateLabels.firstIndex { $0.isToday })].frame.origin.x -= 100_000
                        for i in recoloured.chips.indices { recoloured.chips[i].colorHex = "#33b679" }
                        var ring: ReliefPaper.TodayRing?, slabs: [CGRect] = [], origin = CGPoint.zero
                        let line = try self.page(full, relief, zoom: zoom, scale: scale, shown: shown) { ctx, window in
                            let pixels = ReliefPixels(ctx), one = ReliefPaper.todayRing(cell: cell, level: level, chips: full.chips.filter { $0.day == today },
                                                                                       page: full.size, relief: relief, zoom: zoom, on: pixels)
                            one.draw(in: pixels)
                            ring = one
                            origin = pixels.pixels(CGRect(x: window.minX / zoom, y: window.minY / zoom, width: window.width / zoom, height: window.height / zoom)).origin
                            let next = full.cells.values.filter { $0 != cell && $0.insetBy(dx: -1, dy: -1).intersects(cell) }.map { ReliefSlabPlan.Slab(cell: $0, level: .three) }
                            slabs = ReliefSlabPlan.make(next, kind: .year, zoom: zoom, scale: scale).looks(in: pixels).map(\.place)
                        }
                        let page = try self.page(full, relief, zoom: zoom, scale: scale, shown: shown)
                        let bare = try self.page(wordless, relief, zoom: zoom, scale: scale, shown: shown), green = try self.page(recoloured, relief, zoom: zoom, scale: scale, shown: shown)
                        let one = try XCTUnwrap(ring), box = one.inner.insetBy(dx: -one.width, dy: -one.width).offsetBy(dx: -origin.x, dy: -origin.y)
                        XCTAssertGreaterThanOrEqual(slabs.count, 2, what)
                        var words = 0, chips = 0, blue = 0, accent = line[0, 0]
                        for y in 0..<line.height { for x in 0..<line.width where line.blue(x, y) > accent.b - accent.r { accent = line[x, y] } }
                        for y in 0..<page.height {
                            for x in 0..<page.width {
                                let isWord = page[x, y] != bare[x, y], isChip = page[x, y] != green[x, y], isRing = line.blue(x, y) > 3
                                words += isWord ? 1 : 0
                                chips += isChip ? 1 : 0
                                blue += isRing ? 1 : 0
                                guard isRing else { continue }
                                // The ring the page itself drew is this one.
                                if line[x, y] == accent, abs(page[x, y].r - accent.r) > 8 { return XCTFail("\(what): the page's own ring is not at \(x), \(y): \(page[x, y])") }
                                if isWord || isChip { return XCTFail("\(what): the ring (\(one)) lies on a \(isWord ? "word" : "chip") at \(x), \(y): \(page[x, y]), other \(isWord ? bare[x, y] : green[x, y])") }
                                let spot = CGPoint(x: CGFloat(x) + 0.5 + origin.x, y: CGFloat(y) + 0.5 + origin.y)
                                if slabs.contains(where: { $0.contains(spot) }) { return XCTFail("\(what): the ring lies on another day's slab at \(x), \(y)") }
                            }
                        }
                        XCTAssertGreaterThan(words, 8, what)
                        XCTAssertEqual(chips > 8, count > 0, what)
                        XCTAssertGreaterThan(blue, 60, what)
                        // On the page on all four sides, one line.
                        let sheet = CGRect(origin: .zero, size: CGSize(width: full.size.width * zoom * scale, height: full.size.height * zoom * scale))
                        XCTAssertTrue(sheet.insetBy(dx: -0.6, dy: -0.6).contains(box.offsetBy(dx: line.window.minX * scale, dy: line.window.minY * scale)), "\(what): \(box) on the page")
                        XCTAssertTrue(one.width >= 1 && one.width <= 1.5 * scale, what)
                        // The page's first pixel is the heading's rule's (the line of 1 January was cut there).
                        XCTAssertGreaterThanOrEqual(box.minY + line.window.minY * scale, 1, what)
                        drawn += 1
                    }
                }
            }
        }
        XCTAssertEqual(drawn, 3 * 11 * 5)
    }

    /// The ring is one line on whole pixels, as blue in each and as wide on each side (between the day's side band and what is above it, at the
    /// bottom too), along the slab as it is drawn: at zooms where the cell's edges are not on pixels'. Its corners are round.
    func testTodaysRingLiesOnTheSlabsPixels() throws {
        let today = DayKey(year: 2026, month: 10, day: 7), layout = try year(today: today, events: []), place = try XCTUnwrap(layout.cells[.yearDay(month: 10, day: 7)])
        for (scale, zooms) in Self.screens {
            for zoom in zooms where zoom > 0.2 {
                for level in [ReliefLevel.flat, .one, .two, .three] {
                    let relief = ReliefStyle(dayLevels: [today: level]), what = "\(level) at \(zoom) × \(scale)", shown = around(place, zoom: zoom)
                    var ring: ReliefPaper.TodayRing?, slab = CGRect.zero
                    let line = try page(layout, relief, zoom: zoom, scale: scale, shown: shown) { ctx, _ in
                        let pixels = ReliefPixels(ctx), one = ReliefPaper.todayRing(cell: place, level: level, chips: [], page: layout.size, relief: relief, zoom: zoom, on: pixels)
                        one.draw(in: pixels)
                        ring = one
                        slab = ReliefSlabPlan.make([.init(cell: place, level: level)], kind: .year, zoom: zoom, scale: scale).looks(in: pixels).first?.place ?? pixels.pixels(place.insetBy(dx: 2, dy: 2))
                    }
                    let one = try XCTUnwrap(ring), page = try self.page(layout, relief, zoom: zoom, scale: scale, shown: shown)
                    // Around the slab, at the bottom on its face.
                    XCTAssertEqual(one.inner.minX, slab.minX, what)
                    XCTAssertEqual(one.inner.minY, slab.minY, what)
                    XCTAssertEqual(one.inner.maxX, slab.maxX, what)
                    let thickness = level == .flat ? 0 : ReliefLevel.thickness(level, on: .year) * zoom * scale
                    XCTAssertEqual(one.inner.maxY + one.width, slab.maxY - thickness.rounded(.down), accuracy: 0.001, what)
                    // As wide as it may be: 1.5 pt, or the gap between two slabs.
                    XCTAssertEqual(one.width, max(1, min((1.5 * scale).rounded(.down), (4 * zoom * scale).rounded(.down))), what)
                    let x = line.width / 2, y = line.height / 2
                    let across = (0..<page.width).filter { line[$0, y] != (255, 255, 255) }, down = (0..<page.height).filter { line[x, $0] != (255, 255, 255) }
                    XCTAssertEqual(across.count, Int(one.width) * 2, what)
                    XCTAssertEqual(down.count, Int(one.width) * 2, what)
                    for x in across { XCTAssertTrue(line[x, y] == line[across[0], y] && page[x, y] == line[x, y], "\(what): \(x) across") }
                    for y in down { XCTAssertTrue(line[x, y] == line[x, down[0]] && page[x, y] == line[x, y], "\(what): \(y) down") }
                    XCTAssertGreaterThan(line.blue(across[0], y), 100, what)
                    if one.corners.bottomLeft > 3 { XCTAssertTrue(line[across[0], down[0]] == (255, 255, 255), "\(what): the corner is round") }
                }
            }
        }
    }

    /// The same page scrolled by a whole number of pixels: the ring and all around it are the same pixels.
    func testTodaysRingIsTheSameWhereverThePageIsCut() throws {
        let today = DayKey(year: 2026, month: 10, day: 7), layout = try year(today: today, events: [allDay("a", today, days: 1)]), place = try XCTUnwrap(layout.cells[.yearDay(month: 10, day: 7)])
        for (scale, zooms) in Self.screens {
            for zoom in zooms {
                let relief = ReliefStyle(dayLevels: [today: .two]), shown = around(place, zoom: zoom), one = try page(layout, relief, zoom: zoom, scale: scale, shown: shown)
                // The second begins further left and higher: all of the first is on it. The third ends in the middle of today.
                for shift in [CGRect(x: -13, y: -7, width: 14, height: 8), CGRect(x: 1, y: 3, width: (-place.width * zoom / 4).rounded() * 2, height: (-place.height * zoom / 4).rounded() * 2)] {
                    let two = try page(layout, relief, zoom: zoom, scale: scale, shown: CGRect(x: shown.minX + shift.minX, y: shown.minY + shift.minY, width: shown.width + shift.width, height: shown.height + shift.height))
                    let dx = Int(((one.window.minX - two.window.minX) * scale).rounded()), dy = Int(((one.window.minY - two.window.minY) * scale).rounded())
                    var both = 0, other: [String] = []
                    for y in max(0, -dy)..<min(one.height, two.height - dy) {
                        for x in max(0, -dx)..<min(one.width, two.width - dx) {
                            both += 1
                            // One step of 255 on a curve is the arithmetic of a place further away.
                            let a = one[x, y], b = two[x + dx, y + dy]
                            if max(abs(a.r - b.r), abs(a.g - b.g), abs(a.b - b.b)) > 1 { other.append("\(x), \(y): \(a), \(b)") }
                        }
                    }
                    XCTAssertGreaterThan(both, 300, "\(zoom) × \(scale)")
                    XCTAssertEqual(other.prefix(5), [], "\(zoom) × \(scale), \(shift): \(other.count) of \(one.width) by \(one.height)")
                }
            }
        }
    }

    /// The dark line of 「コントラストを上げる」 has the colour of a bar's letters and touches none of them: where they stand (read off the page
    /// with the pale line, on which they show) there is only the face. The line is there all the same, and between two bars one above the
    /// other there is still paper.
    func testTheDarkLineTouchesNoLetterOfABar() throws {
        let day = DayKey(year: 2026, month: 10, day: 14)
        for kind in [PageKind.month, .year] {
            for (scale, zooms) in kind == .year ? Self.screens : [(3, [0.279, 0.558, 0.66, 1, 2.6]), (2, [0.48, 0.66, 0.96, 1.6, 2.8])] {
                for zoom in zooms where zoom > 0.2 {
                    for title in ["資料提出締切", "出張（大阪）", "會議龍體", "한글 회의", "gjpqy Ägypten"] {
                        func layout(_ title: String) throws -> any PageLayout {
                            var event = allDay("a", day, days: 1), next = allDay("b", day, days: 1)
                            event.title = title
                            next.title = " "
                            guard kind == .month else { return try year(today: day.adding(days: 40), events: [event, next]) }
                            return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [event, next], inkBottoms: [:], now: day.adding(days: 40).startOfDay(in: DayKey.deviceCalendar)))
                        }
                        let what = "\(title), \(kind) at \(zoom) × \(scale)", full = try layout(title), empty = try layout(" ")
                        let frames = (full as? YearPageLayout)?.chips.map(\.frame) ?? full.allDayBars.map(\.frame)
                        XCTAssertEqual(frames.count, 2, what)
                        let bar = try XCTUnwrap(frames.min { $0.minY < $1.minY }), shown = around(bar, zoom: zoom)
                        let pale = try page(full, ReliefStyle(), zoom: zoom, scale: scale, shown: shown), blank = try page(empty, ReliefStyle(), zoom: zoom, scale: scale, shown: shown)
                        let dark = try page(empty, ReliefStyle(increasedContrast: true), zoom: zoom, scale: scale, shown: shown)
                        let tint = ReliefInk.tint(hex: "#ef4444", past: false, increasedContrast: true)
                        func parts(_ color: UIColor) -> Pixel {
                            let packed = ReliefPicture.packed(color)
                            return (Int(packed >> 16 & 255), Int(packed >> 8 & 255), Int(packed & 255))
                        }
                        func apart(_ a: Pixel, _ b: Pixel) -> Int { max(abs(a.r - b.r), abs(a.g - b.g), abs(a.b - b.b)) }
                        let face = parts(tint.face), edge = parts(tint.edge), paper = parts(ReliefInk.slabFace)
                        var ink = 0, lost: [String] = [], rows = Set<Int>()
                        for y in 0..<pale.height {
                            for x in 0..<pale.width where apart(pale[x, y], blank[x, y]) > 24 {
                                ink += 1
                                guard apart(dark[x, y], face) > 3 else { continue }
                                lost.append("\(x), \(y)")
                                rows.insert(y)
                            }
                        }
                        XCTAssertGreaterThan(ink, 40, what)
                        // Letters as high as the bar itself end at its edge, in the middle of a row of pixels.
                        if title.first == "g", rows.count < 2 { lost = [] }
                        XCTAssertEqual(lost.prefix(3), [], "\(what): \(lost.count) of \(ink)")
                        // Down through the middle of the two bars: the line, the first face, the band, paper, the line, the second face.
                        let x = Int((bar.midX * zoom - dark.window.minX) * scale), top = Int((bar.minY * zoom - dark.window.minY) * scale)
                        var runs: [Character] = []
                        for y in max(0, top - 8)..<min(dark.height, top + Int((bar.height * 2 + 3) * zoom * scale) + 1) {
                            // A row that is partly one and partly the other is neither.
                            let part: Character? = apart(dark[x, y], edge) < 60 ? "e" : apart(dark[x, y], face) <= 3 ? "f" : apart(dark[x, y], paper) < 40 ? "." : nil
                            if let part, runs.last != part { runs.append(part) }
                        }
                        XCTAssertTrue(String(runs).contains(kind == .month ? ".efe.efe" : "efe"), "\(what): \(String(runs))")
                    }
                }
            }
        }
    }

    /// The words of a bar (the all-day band's, the month's, the year's chips) have the tint's own colour, which reaches the contrast on the face.
    func testABarsWords() {
        for colour in Self.colours {
            for strong in [false, true] {
                let tint = ReliefInk.tint(hex: colour, past: false, increasedContrast: strong)
                func hex(_ color: UIColor) -> String {
                    var (r, g, b, a) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
                    color.getRed(&r, green: &g, blue: &b, alpha: &a)
                    XCTAssertEqual(a, 1)
                    return self.hex((Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded())))
                }
                XCTAssertGreaterThanOrEqual(P.contrastRatio(hex(tint.text), hex(tint.face)), strong ? 7 : 4.5, colour)
            }
        }
    }
}
