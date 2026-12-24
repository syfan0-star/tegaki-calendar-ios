import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.8 on 1.7 (docs/R1_8_CONTRACT.md §3.12, §18.7 3; docs/R1_7_CONTRACT.md §3.10, 0q-60): 1.7 draws the events that lie on items in small
/// kept pictures (`PaperEventsOnItems.swift`); on the relief paper these are slabs.
///
/// - The page looks as if it were drawn in one go: the slabs whole, their shadows on the paper and the items, never on a slab.
/// - A picture's place holds the slab, its side and its shadow.
/// - The picture is made again when what the relief makes of its events changes, and only then.
/// - An item that moves leaves no trace on the relief paper (`PaperMendLayer`).
@MainActor
final class ReliefEventsOnItemsTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 10, day: 5), wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3_600) }
    private nonisolated static let dark = String(repeating: "da", count: 32), light = String(repeating: "ab", count: 32)

    // MARK: - Fixtures (as `PaperEventsOnItemsTests`)

    private final class Pictures: PaperItemImageSource {
        var images: [String: CGImage] = [:]
        func image(sha: String, pixels: CGFloat) -> CGImage? { images[sha] }
        func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? { images[sha] }
    }

    private func pictures() throws -> Pictures {
        let made = Pictures()
        for (sha, grey) in [(Self.dark, 0.1), (Self.light, 0.95)] {
            let ctx = try XCTUnwrap(CGContext(data: nil, width: 40, height: 30, bitsPerComponent: 8, bytesPerRow: 0,
                                              space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
            ctx.setFillColor(red: grey, green: grey, blue: grey, alpha: 1)
            ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
            made.images[sha] = ctx.makeImage()
        }
        return made
    }

    private func event(_ id: String, _ day: DayKey, _ from: Double, _ to: Double, allDay: Bool = false) -> LayoutEvent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: "MMMM", allDay: allDay, start: start.addingTimeInterval(from * 3_600), end: start.addingTimeInterval(to * 3_600),
                           colorHex: "#3b82f6", calendarId: "c")
    }

    private func month(_ events: [LayoutEvent], _ number: Int = 10) -> (layout: MonthPageLayout, content: PaperContent) {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: number), events: events, inkBottoms: [:], now: now))
        return (layout, .month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars, chips: layout.timedChips, holidayNames: [:])))
    }

    private func week(_ events: [LayoutEvent]) -> (layout: WeekPageLayout, content: PaperContent) {
        let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: events, inkBottoms: [:], now: now, weekStart: .monday, extraFloor: 0, freeMemo: true))
        return (layout, .week(WeekPaperContent(layout: layout)))
    }

    private func day(_ events: [LayoutEvent]) -> (layout: DayPageLayout, content: PaperContent) {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events.filter { !$0.allDay }, inkBottoms: [:], now: now))
        return (layout, .day(DayPaperContent(layout: layout)))
    }

    private func item(_ n: Int, at rect: CGRect, on layout: any PageLayout, sha: String? = light) throws -> PaperItem {
        let place = try XCTUnwrap(PaperItems.place(paperRect: rect, layout: layout))
        return PaperItem(id: ItemHitTests.id(n), kind: sha == nil ? .text : .photo, cell: place.cell, rect: place.rect, t: Int64(n), dev: "tests", day: place.day,
                         img: sha, text: sha == nil ? "a label" : nil)
    }

    private func paper(_ content: PaperContent, _ board: PaperItemsBoard, _ source: Pictures, relief: ReliefStyle?, span: PaperSpan? = nil, zoom: CGFloat = 1,
                       at origin: CGPoint = .zero) -> PaperView {
        let view = PaperView(content: content)
        view.contentScaleFactor = 2
        view.relief = relief
        if let span { view.span = span }
        view.itemsBoard = board
        view.itemImageSource = source
        look(view, zoom: zoom, at: origin)
        return view
    }

    private func look(_ view: PaperView, zoom: CGFloat, at origin: CGPoint) {
        let whole = view.span?.size ?? view.content.size
        view.show(visible: CGRect(origin: origin, size: CGSize(width: 500, height: 500)), zoom: zoom,
                  contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
    }

    /// The relief of `ids`: every level in turn, one event of them over and one in progress, and the slabs of the days.
    private func style(_ ids: [String], increasedContrast: Bool = false, reduceTransparency: Bool = false) -> ReliefStyle {
        var style = ReliefStyle(increasedContrast: increasedContrast, reduceTransparency: reduceTransparency, now: now)
        for (i, id) in ids.enumerated() { style.eventRelief[id] = EventRelief(level: [.one, .two, .three][i % 3]) }
        for d in 1...28 { style.dayLevels[DayKey(year: 2026, month: 10, day: d)] = [.flat, .one, .two, .three][d % 4] }
        return style
    }

    /// The layers drawn as the screen's commit does (the layout, then every layer that asked).
    private func display(_ view: PaperView) {
        view.layoutIfNeeded()
        func each(_ layer: CALayer) {
            layer.displayIfNeeded()
            layer.sublayers?.forEach(each)
        }
        each(view.layer)
        for _ in 0..<1_000 where view.itemStage?.pieces.values.contains(where: \.isWaiting) == true { RunLoop.main.run(until: Date().addingTimeInterval(0.002)) }
    }

    private func pixels(_ size: CGSize, opaque: Bool = true, _ draw: (CGContext) -> Void) throws -> [UInt8] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = opaque
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return bytes
    }

    private func shown(_ view: PaperView) throws -> [UInt8] {
        display(view)
        return try pixels(view.bounds.size) { view.layer.render(in: $0) }
    }

    /// The same page drawn in one go: the paper without any event, the item layers, then every event with the ground under it.
    private func inOneGo(_ view: PaperView) throws -> [UInt8] {
        func quiet(_ page: PaperContent) -> PaperContent {
            switch page {
            case .month(var month):
                month.bars = []
                month.chips = []
                return .month(month)
            case .week(var week):
                week.layout.timedBoxes = []
                week.layout.nowLine = nil
                return .week(week)
            case .day(var day):
                day.layout.timedBoxes = []
                day.layout.nowLine = nil
                return .day(day)
            case .year:
                return page
            }
        }
        let zoom = view.zoomScale, window = view.contentWindow
        let ground = PaperView(content: quiet(view.content))
        ground.itemsBoard = PaperItemsBoard()
        ground.contentScaleFactor = 2
        ground.relief = view.relief
        if let span = view.span { ground.span = PaperSpan(pages: span.pages.map(quiet), bands: [], focus: span.focus) }
        let whole = view.span?.size ?? view.content.size
        ground.show(visible: window.insetBy(dx: window.width / 4, dy: window.height / 4), zoom: zoom, contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
        XCTAssertLessThan(max(abs(ground.contentWindow.minX - window.minX), abs(ground.contentWindow.minY - window.minY)), 0.01, "the same window")
        XCTAssertLessThan(max(abs(ground.contentWindow.width - window.width), abs(ground.contentWindow.height - window.height)), 0.01, "the same window")

        var pages: [(page: PaperContent, x: CGFloat)] = [(view.content, 0)]
        if let span = view.span { pages = span.pages.enumerated().map { ($0.element, span.origin(ofSlot: $0.offset)) } }
        let width = view.span?.pageWidth ?? view.content.size.width
        let dirty = CGRect(x: window.minX / zoom, y: window.minY / zoom, width: window.width / zoom, height: window.height / zoom)
        let events = Drawn()
        events.contentsScale = 2
        events.frame = view.bounds
        events.body = { ctx in
            UIGraphicsPushContext(ctx)
            defer { UIGraphicsPopContext() }
            ctx.translateBy(x: -window.minX, y: -window.minY)
            ctx.scaleBy(x: zoom, y: zoom)
            for (slot, entry) in pages.enumerated() {
                let (page, x) = entry
                let under = view.itemPlacements.filter { $0.slot == slot }.map(\.pageRect), local = dirty.offsetBy(dx: -x, dy: 0)
                ctx.saveGState()
                if pages.count > 1 { ctx.clip(to: CGRect(x: x, y: 0, width: width, height: page.size.height)) }
                ctx.translateBy(x: x, y: 0)
                Self.draw(page, in: ctx, dirty: local, view: view, under: under)
                ctx.restoreGState()
            }
        }
        display(ground)
        events.setNeedsDisplay()
        events.displayIfNeeded()
        return try pixels(view.bounds.size) { ctx in
            ground.layer.render(in: ctx)
            view.itemStage?.itemsLayer.render(in: ctx)
            events.render(in: ctx)
        }
    }

    private static func draw(_ page: PaperContent, in ctx: CGContext, dirty: CGRect, view: PaperView, under: [CGRect], onClear: Bool = false) {
        switch page {
        case .month(let month): MonthPaper.drawEvents(month, in: ctx, dirty: dirty, zoom: view.zoomScale, view: view, under: under, onClear: onClear)
        case .week(let week): WeekPaper.drawEvents(week, in: ctx, dirty: dirty, zoom: view.zoomScale, view: view, under: under, onClear: onClear)
        case .day(let day): DayPaper.drawEvents(day, in: ctx, dirty: dirty, zoom: view.zoomScale, view: view, under: under, onClear: onClear)
        case .year: break
        }
    }

    /// A layer of the window's size that draws every event, as the pixels of the paper lie (CoreAnimation rounds both alike).
    private final class Drawn: CALayer {
        var body: ((CGContext) -> Void)?
        override func draw(in ctx: CGContext) { body?(ctx) }
    }

    /// How many of the pixels of `a` and `b` are further apart than `level`.
    private func apart(_ a: [UInt8], _ b: [UInt8], by level: Int) -> Int {
        guard a.count == b.count else { return .max }
        var count = 0
        a.withUnsafeBufferPointer { a in
            b.withUnsafeBufferPointer { b in
                var i = 0
                while i < a.count {
                    if a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2],
                       max(abs(Int(a[i]) - Int(b[i])), abs(Int(a[i + 1]) - Int(b[i + 1])), abs(Int(a[i + 2]) - Int(b[i + 2]))) > level { count += 1 }
                    i += 4
                }
            }
        }
        return count
    }

    /// Events one after another without a gap, side by side, over one another, short, over and in progress, on two days; the
    /// all-day ones and the chips of the month.
    private var busy: [LayoutEvent] {
        var events = [event("line", monday, 9, 11), event("next", monday, 11, 12), event("last", monday, 12, 12.5), event("a", wednesday, 8, 9), event("b", wednesday, 9, 11),
                      event("c", wednesday, 10, 12.5), event("d", wednesday, 13, 13.25), event("e", wednesday, 14, 20)]
        events += [3, 14, 15, 21, 30].flatMap { d in
            let day = DayKey(year: 2026, month: 10, day: d)
            return [event("m\(d)", day, 9, 10), event("n\(d)", day, 0, 24, allDay: true)]
        }
        return events
    }

    private struct Page {
        var name: String
        var content: PaperContent
        var span: PaperSpan?
        var layouts: [any PageLayout]
        var frames: [[CGRect]]
    }

    private func pages(_ events: [LayoutEvent]) -> [Page] {
        let next = (1...5).map { event("o\($0)", DayKey(year: 2026, month: 11, day: $0 * 4), 9, 10) }
        let october = month(events), november = month(next, 11), oneWeek = week(events), oneDay = day(events)
        func frames(_ layout: MonthPageLayout) -> [CGRect] { layout.allDayBars.map(\.frame) + layout.timedChips.map(\.frame) }
        return [
            Page(name: "month", content: october.content, span: nil, layouts: [october.layout], frames: [frames(october.layout)]),
            Page(name: "months", content: october.content, span: PaperSpan(pages: [october.content, november.content], bands: [], focus: 0),
                 layouts: [october.layout, november.layout], frames: [frames(october.layout), frames(november.layout)]),
            Page(name: "week", content: oneWeek.content, span: nil, layouts: [oneWeek.layout], frames: [oneWeek.layout.timedBoxes.map(\.frame)]),
            Page(name: "day", content: oneDay.content, span: nil, layouts: [oneDay.layout], frames: [oneDay.layout.timedBoxes.map(\.frame)]),
        ]
    }

    private static let places: [(zoom: CGFloat, off: CGPoint)] = [(1, .zero), (0.61, CGPoint(x: 0.3, y: 0.7)), (2.37, CGPoint(x: 0.21, y: 0.4))]

    // MARK: - As drawn in one go

    /// The months, the week and the day with photos and labels on two of three events, the relief off, on, with more contrast and
    /// with less transparency, at several zooms and places between two pixels, in light and in dark: the same page as drawn in one go.
    func testThePageLooksAsIfDrawnInOneGo() throws {
        let events = busy, ids = events.map(\.id)
        let styles: [(String, ReliefStyle?)] = [("flat", nil), ("relief", style(ids)), ("contrast", style(ids, increasedContrast: true)),
                                                ("transparency", style(ids, reduceTransparency: true))]
        for page in pages(events) {
            for skip in 0..<2 {
                let board = PaperItemsBoard()
                var n = 0
                for (layout, places) in zip(page.layouts, page.frames) {
                    var items: [PaperItem] = []
                    // On two of three events (`skip` 0) or on every second one: an event on an item beside one on the paper.
                    for (i, f) in places.enumerated() where skip == 0 ? i % 3 != 2 : i % 2 == 0 {
                        n += 1
                        let rect = skip == 0 ? CGRect(x: f.minX - 13, y: f.minY - 9, width: 120, height: 70) : CGRect(x: f.midX - 6, y: f.midY - 3, width: 12, height: 6)
                        items.append(try item(n, at: rect, on: layout, sha: [Self.dark, Self.light, nil][n % 3]))
                    }
                    board.set(pageId: layout.pageId, items: items)
                }
                let middle = page.frames[0][page.frames[0].count / 2]
                for (name, relief) in styles {
                    let view = paper(page.content, board, try pictures(), relief: relief, span: page.span)
                    view.overrideUserInterfaceStyle = skip == 0 ? .light : .dark
                    for (zoom, off) in Self.places {
                        look(view, zoom: zoom, at: CGPoint(x: max(0, middle.midX * zoom - 250) + off.x, y: max(0, middle.midY * zoom - 250) + off.y))
                        let a = try shown(view), b = try inOneGo(view), what = "\(page.name) \(name) \(skip) \(zoom)"
                        XCTAssertFalse(view.eventsSplit().groups.isEmpty, what)
                        XCTAssertEqual(apart(a, b, by: 24), 0, what)
                        // Between two pixels the items' own edges are rounded otherwise, on the flat paper too.
                        XCTAssertLessThan(apart(a, b, by: 4), a.count / 4 / 5_000, what)
                    }
                }
            }
        }
    }

    /// The shadow of an event on an item falls on the paper below it, not on the event that begins where it ends, whose own slab
    /// the paper draws; the other way round the paper's shadow lies under the picture's slab.
    func testNoShadowLiesOnASlabBesideAnItem() throws {
        let events = [event("over", monday, 9, 10), event("under", monday, 10, 11)]
        let (layout, content) = week(events), boxes = layout.timedBoxes
        XCTAssertEqual(boxes.map(\.eventId), ["over", "under"])
        let relief = ReliefStyle(eventRelief: ["over": EventRelief(level: .three), "under": EventRelief(level: .three)])
        for (id, other) in [(0, 1), (1, 0)] {
            let board = PaperItemsBoard()
            board.set(pageId: layout.pageId, items: [try item(1, at: CGRect(x: boxes[id].frame.midX - 5, y: boxes[id].frame.midY - 5, width: 10, height: 10), on: layout)])
            let view = paper(content, board, try pictures(), relief: relief, at: CGPoint(x: 0, y: max(0, boxes[0].frame.minY - 200)))
            let a = try shown(view)
            let groups = view.eventsSplit().groups
            XCTAssertEqual(groups.map { $0.look.boxes.map(\.eventId) }, [[boxes[id].eventId]], "only the event on the item leaves the paper")
            XCTAssertEqual(groups.first?.beside, id == 0 ? [boxes[other].frame] : [], "the slab the shadow reaches")
            XCTAssertEqual(apart(a, try inOneGo(view), by: 3), 0)
            // The event below goes: the picture is made again, with the whole shadow.
            guard id == 0 else { continue }
            view.content = week([events[0]]).content
            XCTAssertEqual(view.eventsSplit().groups.first?.beside, [])
            XCTAssertEqual(apart(try shown(view), try inOneGo(view), by: 1), 0, "the slab below is gone")
        }
    }

    // MARK: - The place of a picture

    /// Nothing a slab draws (its side, its edge, its shadow) lies outside the place of its picture.
    func testThePlaceHoldsTheSideAndTheShadow() throws {
        let events = [event("e", monday, 9, 11), event("short", monday, 13, 13.25), event("n", monday, 0, 48, allDay: true)]
        for relief in [style(["short", "n", "e"]), style(["short", "n", "e"], increasedContrast: true), style(["short", "n", "e"], increasedContrast: true, reduceTransparency: true)] {
            for (content, layout, frames) in [(week(events).content, week(events).layout as any PageLayout, week(events).layout.timedBoxes.map(\.frame)),
                                              (month(events).content, month(events).layout as any PageLayout, month(events).layout.allDayBars.map(\.frame))] {
                for zoom in [0.4, 0.55, 0.7, 1, 3] as [CGFloat] {
                    let board = PaperItemsBoard()
                    board.set(pageId: layout.pageId, items: try frames.enumerated().map { try item($0.offset + 1, at: CGRect(x: $0.element.midX - 2, y: $0.element.midY - 2, width: 4, height: 4), on: layout) })
                    let view = paper(content, board, try pictures(), relief: relief, zoom: zoom)
                    let groups = view.eventsSplit().groups
                    XCTAssertEqual(groups.count, frames.count)
                    for (group, frame) in zip(groups, frames) {
                        XCTAssertTrue(group.rect.contains(frame), "the slab with its side")
                        let edge = (relief.increasedContrast ? ReliefPalette.increasedEdgeWidth : 0.5) / 2 / zoom
                        XCTAssertGreaterThanOrEqual(frame.minX - group.rect.minX, edge + 0.5 / zoom - 0.001, "half its edge, and what laying it on whole pixels adds")
                        let level = group.look.boxes.first.flatMap { relief.eventRelief[$0.eventId]?.level } ?? .one
                        let shade = content.kind == .week ? ReliefPaper.eventShade(frame: frame, level: level, kind: .week, zoom: zoom) : ReliefPaper.barShade(frame: frame, kind: .month)
                        if !relief.reduceTransparency {
                            XCTAssertGreaterThanOrEqual(group.rect.maxY - frame.maxY, shade.reach, "the shadow below it")
                            XCTAssertGreaterThanOrEqual(frame.minX - group.rect.minX, shade.side, "and beside it")
                        }
                        // The events of the group alone on clear ground, with 20 pt around their place.
                        let around = group.rect.insetBy(dx: -20 / zoom, dy: -20 / zoom), size = CGSize(width: around.width * zoom, height: around.height * zoom)
                        let place = group.rect.offsetBy(dx: -around.minX, dy: -around.minY).applying(CGAffineTransform(scaleX: zoom, y: zoom))
                        let drawn = try pixels(size, opaque: false) { ctx in
                            ctx.scaleBy(x: zoom, y: zoom)
                            ctx.translateBy(x: -around.minX, y: -around.minY)
                            Self.draw(group.page, in: ctx, dirty: around, view: view, under: [], onClear: true)
                        }
                        let width = Int((size.width * 2).rounded(.up)), height = drawn.count / 4 / width
                        var outside = 0, inside = 0
                        for y in 0..<height {
                            for x in 0..<width where drawn[(y * width + x) * 4 + 3] > 0 {
                                let pixel = CGRect(x: CGFloat(x) / 2, y: CGFloat(y) / 2, width: 0.5, height: 0.5)
                                if pixel.intersects(place) { inside += 1 } else { outside += 1 }
                            }
                        }
                        XCTAssertEqual(outside, 0, "\(content.kind) \(zoom)")
                        XCTAssertGreaterThan(inside, 0)
                    }
                }
            }
        }
    }

    /// A part of the paper drawn alone (a mend) holds the shadow that falls into it from an event above it.
    func testAPartHoldsTheShadowOfAnEventAboveIt() throws {
        let events = [event("e", monday, 9, 11)], (layout, content) = week(events), frame = try XCTUnwrap(layout.timedBoxes.first).frame
        let relief = ReliefStyle(eventRelief: ["e": EventRelief(level: .three)])
        let view = paper(content, PaperItemsBoard(), try pictures(), relief: relief)
        let below = CGRect(x: frame.minX, y: frame.maxY, width: frame.width, height: 12), all = CGRect(x: 0, y: frame.minY - 20, width: 1_000, height: frame.height + 60)
        func drawn(_ dirty: CGRect) throws -> [UInt8] {
            try pixels(below.size, opaque: false) { ctx in
                ctx.translateBy(x: -below.minX, y: -below.minY)
                Self.draw(content, in: ctx, dirty: dirty, view: view, under: [], onClear: true)
            }
        }
        let part = try drawn(below)
        XCTAssertTrue(part.contains { $0 > 0 }, "the shadow")
        XCTAssertEqual(apart(part, try drawn(all), by: 0), 0)
    }

    // MARK: - What is kept

    /// A picture is made again when the level of its event, the switch, the contrast or the shadows change, or when its event is over;
    /// it stays through another minute, the days' slabs and another event's level.
    func testThePictureFollowsTheRelief() throws {
        let events = [event("a", wednesday, 9, 11), event("b", wednesday, 14, 15)]
        let (layout, content) = week(events), frame = try XCTUnwrap(layout.timedBoxes.first).frame
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: [try item(1, at: CGRect(x: frame.midX - 20, y: frame.minY + 5, width: 40, height: 10), on: layout)])
        let relief = ReliefStyle(now: now, eventRelief: ["a": EventRelief(level: .one), "b": EventRelief(level: .one)])
        let view = paper(content, board, try pictures(), relief: relief, at: CGPoint(x: max(0, frame.midX - 250), y: max(0, frame.midY - 250)))
        display(view)
        let piece = try XCTUnwrap(view.itemStage?.pieces.values.first { $0.group.look.boxes.map(\.eventId) == ["a"] })
        XCTAssertEqual(piece.group.look.relief?.slabs, [ReliefPaper.EventsLook.Slab(level: .one, past: false, current: true)])
        func made(_ change: (inout ReliefStyle) -> Void) throws -> Int {
            var next = view.relief ?? relief
            change(&next)
            let before = piece.version
            view.relief = next
            let a = try shown(view)
            XCTAssertTrue(view.itemStage?.pieces.values.contains { $0 === piece } == true, "the same event")
            XCTAssertEqual(apart(a, try inOneGo(view), by: 24), 0)
            return piece.version - before
        }
        XCTAssertEqual(try made { $0.eventRelief["a"] = EventRelief(level: .three) }, 1, "a higher slab")
        XCTAssertEqual(try made { $0.now = $0.now?.addingTimeInterval(60) }, 0, "another minute")
        XCTAssertEqual(try made { $0.dayLevels = [self.monday: .two] }, 0, "the days' slabs")
        XCTAssertEqual(try made { $0.eventRelief["b"] = EventRelief(level: .two) }, 0, "another event")
        XCTAssertEqual(try made { $0.now = $0.now?.addingTimeInterval(3_600) }, 1, "no longer in progress")
        XCTAssertEqual(try made { $0.eventRelief["a"]?.past = true }, 1, "over")
        XCTAssertEqual(try made { $0.increasedContrast = true }, 1, "more contrast")
        XCTAssertEqual(try made { $0.reduceTransparency = true }, 1, "no shadows")

        for (switched, name) in [(nil, "the switch off"), (relief, "and on")] as [(ReliefStyle?, String)] {
            view.relief = switched
            XCTAssertEqual(apart(try shown(view), try inOneGo(view), by: 24), 0, name)
            let now = try XCTUnwrap(view.itemStage?.pieces.values.first { $0.group.look.boxes.map(\.eventId) == ["a"] })
            XCTAssertEqual(now.group.look.relief?.slabs.map(\.level), switched.map { _ in [.one] }, name)
        }
    }

    /// Items moved over the slabs of the month, the week and the day: the page looks as one made anew, and the paper itself is
    /// not drawn again.
    func testAMovedItemLeavesNoTrace() throws {
        let events = busy, relief = style(events.map(\.id)), source = try pictures()
        for page in pages(events) where page.span == nil {
            let layout = page.layouts[0], frames = Array(page.frames[0].prefix(8))
            for (zoom, off) in Self.places {
                let board = PaperItemsBoard(), still = try item(99, at: CGRect(x: 4, y: 4, width: 10, height: 10), on: layout)
                let origin = CGPoint(x: max(0, frames[0].midX * zoom - 250) + off.x, y: max(0, frames[0].midY * zoom - 250) + off.y)
                board.set(pageId: layout.pageId, items: [still])
                let view = paper(page.content, board, source, relief: relief, zoom: zoom, at: origin)
                _ = try shown(view)
                let count = view.displayRequestCount
                var mends = 0
                for frame in frames + frames.reversed() {
                    board.set(pageId: layout.pageId, items: [still, try item(1, at: CGRect(x: frame.midX - 5, y: frame.midY - 3, width: 10, height: 6), on: layout)])
                    let moved = try shown(view), afresh = try shown(paper(page.content, board, source, relief: relief, zoom: zoom, at: origin))
                    let whole = PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor).isWhole
                    XCTAssertEqual(apart(moved, afresh, by: whole ? 1 : 24), 0, "\(page.name) \(zoom)")
                    mends += view.itemStage?.mends.count ?? 0
                }
                XCTAssertGreaterThan(mends, 0, "\(page.name) \(zoom)")
                XCTAssertEqual(view.displayRequestCount, count, "\(page.name): the paper is not drawn again")
            }
        }
    }

    /// A mend that ends where a timed event begins has the event's edge line, half of which lies in its last row (a bar is one picture, §3.12):
    /// the same pixels as in a larger place.
    func testAMendHasTheEdgeOfAnEventRightBesideIt() throws {
        let events = busy, seven = week(events), relief = style(events.map(\.id)), source = try pictures()
        func rows(_ place: CGRect, of view: PaperView, _ grid: PaperPixelGrid) throws -> [[UInt8]] {
            let mend = PaperMendLayer()
            mend.show(place, of: grid, in: view, without: [])
            mend.displayIfNeeded()
            let image = try XCTUnwrap(mend.contents) as! CGImage, width = image.width, height = image.height
            XCTAssertEqual(CGSize(width: width, height: height), place.size)
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            let ctx = try XCTUnwrap(CGContext(data: &bytes, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return (0..<height).map { Array(bytes[($0 * width * 4)..<(($0 + 1) * width * 4)]) }
        }
        var edges = 0
        for step in 0..<40 {
            let zoom = 0.34 + CGFloat(step) * 0.0127
            let view = paper(seven.content, PaperItemsBoard(), source, relief: relief, zoom: zoom)
            let grid = PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor)
            for box in seven.layout.timedBoxes {
                // The slab lies on whole pixels: its first row is the nearest.
                let frame = view.placeInView(box.frame), top = frame.minY * grid.scale + grid.shift, row = top.rounded()
                guard frame.width * grid.scale > 40, row > 60, frame.maxX < view.bounds.width - 20, frame.maxY < view.bounds.height - 20 else { continue }
                let place = CGRect(x: (frame.minX * grid.scale).rounded(.up) + 12, y: row - 30, width: (frame.width * grid.scale).rounded(.down) - 24, height: 30)
                let own = try rows(place, of: view, grid), larger = try rows(place.insetBy(dx: -20, dy: -20), of: view, grid)
                for i in 0..<30 {
                    // One or two steps of 255 are the shadow's and the colours' rounding; a missing line is far more.
                    let apart = zip(own[i], larger[i + 20][80..<(80 + own[i].count)]).map { abs(Int($0) - Int($1)) }.max() ?? 255
                    XCTAssertLessThanOrEqual(apart, 2, "row \(i) of 30, an event at \(top - row), zoom \(zoom)")
                }
                if own[29] != own[28] { edges += 1 }
            }
        }
        XCTAssertGreaterThan(edges, 0, "an event's edge in a mend's last row")
    }

    /// With Reduce Transparency no event has a shadow (§3.13).
    func testReduceTransparencyDrawsNoShadow() throws {
        let box = try XCTUnwrap(week([event("e", monday, 9, 11)]).layout.timedBoxes.first)
        var relief = ReliefStyle()
        relief.eventRelief = ["e": EventRelief(level: .three)]
        XCTAssertNotNil(ReliefPaper.shadow(of: box, kind: .week, relief: relief, zoom: 1))
        relief.reduceTransparency = true
        XCTAssertNil(ReliefPaper.shadow(of: box, kind: .week, relief: relief, zoom: 1))
    }

    /// On clear ground the colour under an event is put down as it is, not mixed (`onClear`): the same pixels.
    func testTheGroundOnClearIsTheSame() throws {
        let events = busy, relief = style(events.map(\.id))
        for page in pages(events) where page.span == nil {
            let view = paper(page.content, PaperItemsBoard(), try pictures(), relief: relief)
            let under = page.frames[0].map { CGRect(x: $0.minX - 5, y: $0.minY - 5, width: $0.width / 2, height: $0.height / 2 + 5) }
            func drawn(_ onClear: Bool) throws -> [UInt8] {
                try pixels(CGSize(width: 700, height: 900), opaque: false) { ctx in
                    Self.draw(page.content, in: ctx, dirty: CGRect(x: 0, y: 0, width: 700, height: 900), view: view, under: under, onClear: onClear)
                }
            }
            XCTAssertEqual(apart(try drawn(true), try drawn(false), by: 1), 0, page.name)
        }
    }
}
