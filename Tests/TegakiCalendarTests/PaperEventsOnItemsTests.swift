import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (docs/R1_7_CONTRACT.md §3.10, 0q-59, 0q-60, 0q-70): the events of a paper that shows items (`PaperEventsOnItems.swift`).
///
/// - Only the events an item touches lie above the items; the others stay in the paper, and nothing is made for them.
/// - The page looks as if it were drawn in one go: the paper, the items, then every event with its ground.
/// - The picture of an event on an item is made once, for the paper and for the canvas over a dark photo, and kept until what
///   it shows or its scale changes; an item that moves draws nothing of the paper but the places of the events it came to or
///   left.
/// - The pictures off the screen are made in the turns after, or with the frame in which they come onto it.
@MainActor
final class PaperEventsOnItemsTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 10, day: 5), wednesday = DayKey(year: 2026, month: 10, day: 7)
    private var now: Date { wednesday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3_600) }
    private nonisolated static let dark = String(repeating: "da", count: 32), light = String(repeating: "ab", count: 32)

    // MARK: - Fixtures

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

    private func event(_ id: String, _ day: DayKey, _ from: Double, _ to: Double, title: String = "MMMM", allDay: Bool = false) -> LayoutEvent {
        let start = day.startOfDay(in: DayKey.deviceCalendar)
        return LayoutEvent(id: id, title: title, allDay: allDay, start: start.addingTimeInterval(from * 3_600), end: start.addingTimeInterval(to * 3_600),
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

    private func item(_ n: Int, at rect: CGRect, on layout: any PageLayout, sha: String? = light) throws -> PaperItem {
        let place = try XCTUnwrap(PaperItems.place(paperRect: rect, layout: layout))
        return PaperItem(id: ItemHitTests.id(n), kind: sha == nil ? .text : .photo, cell: place.cell, rect: place.rect, t: Int64(n), dev: "tests", day: place.day,
                         img: sha, text: sha == nil ? "a label" : nil)
    }

    private func paper(_ content: PaperContent, _ board: PaperItemsBoard, _ source: Pictures, zoom: CGFloat = 1, at origin: CGPoint = .zero,
                       size: CGSize = CGSize(width: 500, height: 500)) -> PaperView {
        let view = PaperView(content: content)
        view.contentScaleFactor = 2
        view.itemsBoard = board
        view.itemImageSource = source
        look(view, zoom: zoom, at: origin, size: size)
        return view
    }

    private func look(_ view: PaperView, zoom: CGFloat, at origin: CGPoint, size: CGSize = CGSize(width: 500, height: 500)) {
        let whole = view.span?.size ?? view.content.size
        view.show(visible: CGRect(origin: origin, size: size), zoom: zoom, contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
    }

    /// The layers drawn as the screen's commit does (the layout, then every layer that asked).
    private func display(_ view: PaperView) {
        view.layoutIfNeeded()
        func each(_ layer: CALayer) {
            layer.displayIfNeeded()
            layer.sublayers?.forEach(each)
        }
        each(view.layer)
    }

    private func pixels(_ size: CGSize, _ draw: (CGContext) -> Void) throws -> [UInt8] {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = true
        format.preferredRange = .standard
        let image = try XCTUnwrap(UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }.cgImage)
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                          space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return bytes
    }

    /// Lets the turns pass in which the events off the screen are drawn.
    private func rest(_ view: PaperView) {
        for _ in 0..<1_000 where view.itemStage?.pieces.values.contains(where: \.isWaiting) == true { RunLoop.main.run(until: Date().addingTimeInterval(0.002)) }
        XCTAssertFalse(view.itemStage?.pieces.values.contains(where: \.isWaiting) ?? false, "drawn in the end")
    }

    /// What the view's layers hold after `display` and the turns after it.
    private func shown(_ view: PaperView) throws -> [UInt8] {
        display(view)
        rest(view)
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
        if let span = view.span { ground.span = PaperSpan(pages: span.pages.map(quiet), bands: [], focus: span.focus) }
        let whole = view.span?.size ?? view.content.size
        ground.show(visible: window.insetBy(dx: window.width / 4, dy: window.height / 4), zoom: zoom, contentSize: CGSize(width: whole.width * zoom, height: whole.height * zoom))
        let shift = CGPoint(x: ground.contentWindow.minX - window.minX, y: ground.contentWindow.minY - window.minY)
        XCTAssertLessThan(max(abs(shift.x), abs(shift.y)), 0.01, "the same window")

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
                switch page {
                case .month(let month): MonthPaper.drawEvents(month, in: ctx, dirty: local, zoom: zoom, view: view, under: under)
                case .week(let week): WeekPaper.drawEvents(week, in: ctx, dirty: local, zoom: zoom, view: view, under: under)
                case .day(let day): DayPaper.drawEvents(day, in: ctx, dirty: local, zoom: zoom, view: view, under: under)
                case .year: break
                }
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

    private func names(_ view: PaperView) -> [String] {
        view.eventsSplit().groups.map { group in
            (group.look.bars.map(\.eventId) + group.look.chips.compactMap(\.eventId) + group.look.boxes.map(\.eventId)).sorted().joined(separator: "+")
                + (group.look.nowLine == nil ? "" : "now")
        }
    }

    // MARK: - Which events lie above the items

    /// A chip under a photo lies above it, one under its shadow too, one further away stays with the paper: no layer is made for it.
    func testOnlyTheEventsAnItemTouchesLeaveThePaper() throws {
        let (layout, content) = month([event("on", DayKey(year: 2026, month: 10, day: 13), 9, 10), event("shade", DayKey(year: 2026, month: 10, day: 20), 9, 10),
                                       event("far", DayKey(year: 2026, month: 10, day: 27), 9, 10), event("day", DayKey(year: 2026, month: 10, day: 28), 0, 24, allDay: true)])
        func chip(_ id: String) throws -> CGRect { try XCTUnwrap(layout.timedChips.first { $0.eventId == id }).frame }
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: [
            try item(1, at: try chip("on").insetBy(dx: -10, dy: -10), on: layout),
            try item(2, at: CGRect(x: try chip("shade").minX, y: try chip("shade").maxY + 6, width: 150, height: 40), on: layout),
            try item(3, at: CGRect(x: try chip("far").minX, y: try chip("far").maxY + PaperEventsSplit.shadowReach + 1, width: 150, height: 40), on: layout),
        ])
        let view = paper(content, board, try pictures(), size: content.size)
        display(view)
        XCTAssertEqual(names(view), ["on", "shade"])
        guard case .month(let kept) = view.eventsSplit().paper[0] else { return XCTFail("a month") }
        XCTAssertEqual(kept.chips.map(\.eventId), ["far"])
        XCTAssertEqual(kept.bars.map(\.eventId), ["day"])
        let stage = try XCTUnwrap(view.itemStage)
        XCTAssertEqual(stage.eventsLayer.sublayers?.count, 2)
        XCTAssertNil(stage.eventsLayer.contents, "no picture as big as the window")
        XCTAssertLessThan(stage.eventsLayer.sublayers?.map { $0.bounds.width * $0.bounds.height }.reduce(0, +) ?? .infinity, 2 * 201 * 30)

        // Items that touch no event: nothing above them at all.
        board.set(pageId: layout.pageId, items: [try item(3, at: CGRect(x: 20, y: layout.memo.minY + 40, width: 200, height: 100), on: layout)])
        display(view)
        XCTAssertEqual(names(view), [])
        XCTAssertFalse(stage.eventsLayer.drawsEvents)
        XCTAssertEqual(view.eventsSplit().paper, [content])
    }

    /// What is drawn over an event above the items is above them too, in one picture with it; what lies under it stays; the now
    /// line is always the last.
    func testAnEventDrawnOverOneOnAnItemIsAboveTheItemsToo() throws {
        let (layout, content) = week([event("under", wednesday, 8, 9.9), event("on", wednesday, 9, 11), event("over", wednesday, 10.5, 12), event("other", monday, 9, 11)])
        let boxes = Dictionary(uniqueKeysWithValues: layout.timedBoxes.map { ($0.eventId, $0.frame) })
        let on = try XCTUnwrap(boxes["on"]), over = try XCTUnwrap(boxes["over"]), under = try XCTUnwrap(boxes["under"])
        let order = layout.timedBoxes.map(\.eventId)
        XCTAssertLessThan(try XCTUnwrap(order.firstIndex(of: "on")), try XCTUnwrap(order.firstIndex(of: "over")))
        let board = PaperItemsBoard()
        // On the free part of the box "on" (between the end of "under" and the start of "over").
        let rect = CGRect(x: on.maxX - 14, y: under.maxY + 12, width: 60, height: over.minY - under.maxY - 24)
        board.set(pageId: layout.pageId, items: [try item(1, at: rect, on: layout)])
        let view = paper(content, board, try pictures(), size: content.size)
        display(view)
        let groups = view.eventsSplit().groups
        let lifted = groups.flatMap { $0.look.boxes.map(\.eventId) }
        XCTAssertTrue(lifted.contains("on"))
        XCTAssertEqual(lifted.contains("over"), over.insetBy(dx: -1, dy: -1).intersects(on), "\(on) \(over)")
        XCTAssertFalse(lifted.contains("other"))
        XCTAssertNotNil(groups.last?.look.nowLine, "the now line crosses the box: above it")
        XCTAssertEqual(groups.filter { $0.look.nowLine != nil }.count, 1)
        let layers = try XCTUnwrap(view.itemStage?.eventsLayer.sublayers)
        XCTAssertTrue(layers.last === view.itemStage?.pieces[try XCTUnwrap(groups.last?.id)]?.layer)
        guard case .week(let kept) = view.eventsSplit().paper[0] else { return XCTFail("a week") }
        XCTAssertNil(kept.layout.nowLine)
        XCTAssertTrue(kept.layout.timedBoxes.contains { $0.eventId == "other" })
        XCTAssertEqual(kept.layout.timedBoxes.count + lifted.count, layout.timedBoxes.count, "every event once")
    }

    // MARK: - The picture

    /// The months (one, two joined), the week and the day, at several zooms and places between two pixels: as drawn in one go.
    func testThePageLooksAsIfDrawnInOneGo() throws {
        var events: [LayoutEvent] = [event("line", monday, 9, 11), event("a", wednesday, 9, 11), event("b", wednesday, 10, 12.5), event("c", wednesday, 13, 13.25), event("d", wednesday, 14, 20)]
        events += [3, 14, 15, 21, 30].flatMap { d in
            let day = DayKey(year: 2026, month: 10, day: d)
            return [event("m\(d)", day, 9, 10), event("n\(d)", day, 0, 24, allDay: true)]
        }
        let next = (1...5).map { event("o\($0)", DayKey(year: 2026, month: 11, day: $0 * 4), 9, 10) }
        let october = month(events), november = month(next, 11), oneWeek = week(events)
        let oneDay = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events.filter { !$0.allDay }, inkBottoms: [:], now: now))
        func frames(_ layout: MonthPageLayout) -> [CGRect] { layout.allDayBars.map(\.frame) + layout.timedChips.map(\.frame) }
        let pages: [(String, PaperContent, PaperSpan?, [any PageLayout], [[CGRect]])] = [
            ("month", october.content, nil, [october.layout], [frames(october.layout)]),
            ("months", october.content, PaperSpan(pages: [october.content, november.content], bands: [], focus: 0), [october.layout, november.layout], [frames(october.layout), frames(november.layout)]),
            ("week", oneWeek.content, nil, [oneWeek.layout], [oneWeek.layout.timedBoxes.map(\.frame)]),
            ("day", .day(DayPaperContent(layout: oneDay)), nil, [oneDay], [oneDay.timedBoxes.map(\.frame)]),
        ]
        for (name, content, span, layouts, rects) in pages {
            let board = PaperItemsBoard()
            var n = 0
            for (layout, places) in zip(layouts, rects) {
                var items: [PaperItem] = []
                for (i, f) in places.enumerated() where i % 3 != 2 {
                    n += 1
                    items.append(try item(n, at: CGRect(x: f.minX - 13, y: f.minY - 9, width: 120, height: 70), on: layout, sha: [Self.dark, Self.light, nil][n % 3]))
                }
                board.set(pageId: layout.pageId, items: items)
            }
            let view = paper(content, board, try pictures())
            if let span { view.span = span }
            let middle = rects[0][rects[0].count / 2]
            for (zoom, off) in [(1, CGPoint.zero), (0.61, CGPoint(x: 0.3, y: 0.7)), (2.37, CGPoint(x: 0.21, y: 0.4))] as [(CGFloat, CGPoint)] {
                look(view, zoom: zoom, at: CGPoint(x: max(0, middle.midX * zoom - 250) + off.x, y: max(0, middle.midY * zoom - 250) + off.y))
                display(view)
                XCTAssertFalse(view.eventsSplit().groups.isEmpty)
                let a = try shown(view), b = try inOneGo(view)
                XCTAssertEqual(apart(a, b, by: 24), 0, "\(name) \(zoom)")
                XCTAssertLessThan(apart(a, b, by: 4), a.count / 4 / 10_000, "\(name) \(zoom)")
            }
        }
    }

    // MARK: - What is kept

    /// The picture of an event stays while nothing of it changes: a redraw of the paper, a scroll by whole pixels, a change of
    /// another event. Its own change, its item's place and another zoom make a new one.
    func testThePictureOfAnEventIsKeptUntilItChanges() throws {
        let day = DayKey(year: 2026, month: 10, day: 13), other = DayKey(year: 2026, month: 10, day: 28)
        let (layout, content) = month([event("on", day, 9, 10), event("other", other, 9, 10)])
        let chip = try XCTUnwrap(layout.timedChips.first { $0.eventId == "on" }).frame
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: [try item(1, at: CGRect(x: chip.minX + 50, y: chip.minY - 20, width: 200, height: 80), on: layout)])
        let view = paper(content, board, try pictures(), size: CGSize(width: 400, height: 300))
        display(view)
        rest(view)
        let piece = try XCTUnwrap(view.itemStage?.pieces.values.first)
        XCTAssertEqual(view.itemStage?.pieces.count, 1)
        func made(_ what: () throws -> Void) rethrows -> Int {
            let before = piece.version
            try what()
            view.layoutIfNeeded()
            XCTAssertEqual(piece.layer.needsDisplay() || piece.isWaiting, piece.version != before, "drawn again only when it is another picture")
            display(view)
            rest(view)
            XCTAssertTrue(view.itemStage?.pieces.values.first === piece)
            return piece.version - before
        }
        XCTAssertEqual(made { view.setNeedsDisplay() }, 0, "the paper drawn again")
        let window = view.contentWindow
        XCTAssertEqual(made { look(view, zoom: 1, at: CGPoint(x: 260, y: 310), size: CGSize(width: 400, height: 300)) }, 0, "another window")
        XCTAssertNotEqual(view.contentWindow, window)
        XCTAssertEqual(made { view.content = month([event("on", day, 9, 10), event("other", other, 9, 10, title: "WWWW")]).content }, 0, "another event")
        XCTAssertEqual(made { view.content = month([event("on", day, 9, 10, title: "WWWW"), event("other", other, 9, 10)]).content }, 1, "its words")
        XCTAssertEqual(try made { board.set(pageId: layout.pageId, items: [try item(1, at: CGRect(x: chip.minX + 80, y: chip.minY - 20, width: 200, height: 80), on: layout)]) },
                       1, "its item: more of its ground")
        XCTAssertEqual(made { look(view, zoom: 1.5, at: CGPoint(x: 260, y: 310), size: CGSize(width: 400, height: 300)) }, 1, "the zoom")
    }

    /// An item that moves asks for no picture of the paper: the places of the events it came to or left are drawn over it, and
    /// the paper then shows the event it left again, and no longer the one it came to. They go when the item is back where it
    /// was when the paper was drawn, and with the next picture of the paper.
    func testAMovedItemRedrawsOnlyTheEventsItCameToOrLeft() throws {
        let (layout, content) = month([event("a", DayKey(year: 2026, month: 10, day: 13), 9, 10), event("b", DayKey(year: 2026, month: 10, day: 21), 9, 10)])
        func over(_ id: String) throws -> PaperItem {
            try item(1, at: try XCTUnwrap(layout.timedChips.first { $0.eventId == id }).frame.insetBy(dx: 20, dy: -30), on: layout)
        }
        let source = try pictures(), board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: [try over("a")])
        let view = paper(content, board, source, size: content.size)
        _ = try shown(view)
        let count = view.displayRequestCount, stage = try XCTUnwrap(view.itemStage)
        let chips = layout.timedChips.map(\.frame)
        XCTAssertEqual(stage.mends.count, 0)
        for (id, mends) in [("b", 2), ("a", 0), ("b", 2)] {
            board.set(pageId: layout.pageId, items: [try over(id)])
            XCTAssertFalse(view.layer.needsDisplay(), "no part of the paper is asked for: UIKit would draw all of it")
            let moved = try shown(view)
            XCTAssertEqual(names(view), [id])
            XCTAssertEqual(stage.mends.count, mends, "one for the event it left, one for the event it came to")
            XCTAssertTrue(stage.mends.allSatisfy { mend in mend.contents != nil && chips.contains { $0.insetBy(dx: -2, dy: -2).contains(mend.frame) } })
            let afresh = try shown(paper(content, board, source, size: content.size))
            XCTAssertEqual(apart(moved, afresh, by: 3), 0, "over \(id)")
        }
        XCTAssertEqual(view.displayRequestCount, count, "the paper is not drawn again")
        XCTAssertTrue(view.layer.sublayers?.first === stage.mendsLayer, "under the items")
        // Laid out again, nothing new: they stay as they are.
        let mends = stage.mends
        view.setNeedsLayout()
        view.layoutIfNeeded()
        XCTAssertTrue(zip(stage.mends, mends).allSatisfy { $0 === $1 && !$0.needsDisplay() })
        // The paper drawn again for another reason (here the pattern of its memo) has them.
        view.memoPaper = view.memoPaper == .dots ? .ruled : .dots
        let drawn = try shown(view)
        XCTAssertEqual(stage.mends.count, 0)
        let other = paper(content, board, source, size: content.size)
        other.memoPaper = view.memoPaper
        XCTAssertEqual(apart(drawn, try shown(other), by: 0), 0)
        other.memoPaper = view.memoPaper == .dots ? .ruled : .dots
        view.memoPaper = other.memoPaper
        _ = try shown(view)
        // The last item gone: the page is the paper alone.
        board.set(pageId: layout.pageId, items: [])
        let bare = try shown(view)
        XCTAssertNil(view.itemStage)
        XCTAssertEqual(apart(bare, try shown(paper(content, PaperItemsBoard(), source, size: content.size)), by: 0), 0)
    }

    /// Items moved over every kind of page, at zooms and places between two pixels: the page looks as one made anew. Events that
    /// overlap have one place together.
    func testAMovedItemLeavesNoTrace() throws {
        let events = [event("a", monday, 9, 12), event("b", monday, 10, 13), event("c", wednesday, 9, 11), event("d", wednesday, 10.5, 12)]
        let october = month(events), november = month([event("n", DayKey(year: 2026, month: 11, day: 3), 9, 10), event("o", DayKey(year: 2026, month: 11, day: 4), 9, 10)], 11)
        let oneWeek = week(events)
        let oneDay = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: events, inkBottoms: [:], now: now))
        let pages: [(String, PaperContent, PaperSpan?, any PageLayout, CGFloat, [CGRect])] = [
            ("month", october.content, nil, october.layout, 0, october.layout.timedChips.map(\.frame)),
            ("months", october.content, PaperSpan(pages: [october.content, november.content], bands: [], focus: 0), november.layout, PaperSpec.monthWidth, november.layout.timedChips.map(\.frame)),
            ("week", oneWeek.content, nil, oneWeek.layout, 0, oneWeek.layout.timedBoxes.map(\.frame)),
            ("day", .day(DayPaperContent(layout: oneDay)), nil, oneDay, 0, oneDay.timedBoxes.map(\.frame)),
        ]
        let source = try pictures()
        for (name, content, span, layout, x, frames) in pages {
            var exact = 0
            for (zoom, off) in [(1, CGPoint.zero), (0.61, CGPoint(x: 0.3, y: 0.7)), (2.37, CGPoint(x: 0.21, y: 0.4))] as [(CGFloat, CGPoint)] {
                let board = PaperItemsBoard(), still = try item(9, at: CGRect(x: 4, y: 4, width: 10, height: 10), on: layout)
                board.set(pageId: layout.pageId, items: [still])
                func open() throws -> PaperView {
                    let view = paper(content, board, source)
                    if let span { view.span = span }
                    let first = try XCTUnwrap(frames.first)
                    look(view, zoom: zoom, at: CGPoint(x: max(0, (x + first.midX) * zoom - 250) + off.x, y: max(0, first.midY * zoom - 250) + off.y))
                    return view
                }
                let view = try open()
                _ = try shown(view)
                let count = view.displayRequestCount
                var drawn = 0
                for frame in frames + frames.reversed() {
                    board.set(pageId: layout.pageId, items: [still, try item(1, at: CGRect(x: frame.midX - 5, y: frame.midY - 5, width: 10, height: 10), on: layout)])
                    let moved = try shown(view), afresh = try shown(try open())
                    // A window that is no whole number of pixels is stretched: at the edge of a place its pixels mix a little otherwise.
                    let whole = PaperPixelGrid(size: view.bounds.size, scale: view.contentScaleFactor).isWhole
                    XCTAssertEqual(apart(moved, afresh, by: whole ? 1 : 24), 0, "\(name) \(zoom)")
                    exact += whole ? 1 : 0
                    let mends = try XCTUnwrap(view.itemStage).mends
                    for (i, mend) in mends.enumerated() { XCTAssertFalse(mends[..<i].contains { $0.place.intersects(mend.place) }, "\(name): apart") }
                    drawn += mends.count
                }
                XCTAssertGreaterThan(drawn, 0, "\(name) \(zoom)")
                board.set(pageId: layout.pageId, items: [still])
                _ = try shown(view)
                XCTAssertEqual(view.itemStage?.mends.count, 0, "\(name): as when the paper was drawn")
                XCTAssertEqual(view.displayRequestCount, count, "\(name): the paper is not drawn again")
            }
            XCTAssertGreaterThan(exact, 0, "\(name): compared pixel by pixel at one zoom at least")
        }
    }

    /// Places that meet are drawn as one, so an event may lie in such a place that an item comes to later: the place is then
    /// drawn again though it stays the same.
    func testAPlaceIsDrawnAgainForAnotherEventInIt() throws {
        let tuesday = DayKey(year: 2026, month: 10, day: 6)
        let (layout, content) = month([event("bar", monday, 0, 72, allDay: true), event("m", monday, 9, 10), event("t", tuesday, 9, 10)])
        let bar = try XCTUnwrap(layout.allDayBars.first).frame, chips = layout.timedChips.map(\.frame)
        XCTAssertEqual(chips.count, 2)
        let board = PaperItemsBoard(), source = try pictures(), zoom: CGFloat = 0.25, size = CGSize(width: 300, height: 300)
        func dot(_ n: Int, _ x: CGFloat, _ y: CGFloat) throws -> PaperItem { try item(n, at: CGRect(x: x - 5, y: y - 5, width: 10, height: 10), on: layout) }
        let still = try item(9, at: CGRect(x: 4, y: 4, width: 10, height: 10), on: layout)
        // On the bar's last day and Monday's chip; then on Tuesday's chip as well, which lies between them.
        let two = [still, try dot(1, bar.maxX - 20, bar.midY), try dot(2, chips[0].midX, chips[0].midY)]
        let three = two + [try dot(3, chips[1].midX, chips[1].midY)]
        board.set(pageId: layout.pageId, items: [still])
        let view = paper(content, board, source, zoom: zoom, size: size)
        _ = try shown(view)
        let stage = try XCTUnwrap(view.itemStage)
        var places: [CGRect] = []
        for (items, over) in [(two, ["bar", "m"]), (three, ["bar", "m", "t"]), (two, ["bar", "m"])] {
            board.set(pageId: layout.pageId, items: items)
            let moved = try shown(view)
            XCTAssertEqual(Set(names(view)), Set(over))
            XCTAssertEqual(stage.mends.count, 1)
            places += stage.mends.map(\.place)
            XCTAssertEqual(apart(moved, try shown(paper(content, board, source, zoom: zoom, size: size)), by: 1), 0, "\(over)")
        }
        XCTAssertTrue(places.allSatisfy { $0 == places[0] }, "one place all along")
    }

    /// The window is bigger than the screen: with the frame only the events on the screen are drawn, the others in the turns
    /// after, or with the frame in which they come onto the screen. In the end every one is there.
    func testTheEventsOffTheScreenAreDrawnInTheTurnsAfter() throws {
        let events = (1...31).map { event("e\($0)", DayKey(year: 2026, month: 10, day: $0), 9, 10) }
        let (layout, content) = month(events)
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: try layout.timedChips.enumerated().map { try item($0.offset + 1, at: $0.element.frame.insetBy(dx: 10, dy: -5), on: layout, sha: Self.dark) })
        let view = PaperView(content: content)
        view.contentScaleFactor = 2
        view.itemsBoard = board
        view.itemImageSource = try pictures()
        let container = InkCanvasContainerView(paperView: view)
        container.frame = CGRect(x: 0, y: 0, width: 300, height: 260)
        let size = CGSize(width: 300, height: 260), start = CGPoint(x: 500, y: 300)
        func all(_ layer: CALayer) -> [PaperEventsLayer] { (layer.sublayers ?? []).flatMap { ($0 as? PaperEventsLayer).map { [$0] } ?? all($0) } }
        func frame() throws -> (on: [PaperEventsPiece], off: [PaperEventsPiece]) {
            display(view)
            let stage = try XCTUnwrap(view.itemStage), screen = CGRect(origin: CGPoint(x: -view.frame.minX, y: -view.frame.minY), size: size)
            stage.inCanvas.cuts.flatMap { all($0) }.forEach { $0.displayIfNeeded() }
            let pieces = Array(stage.pieces.values)
            return (pieces.filter { $0.frame.intersects(screen) }, pieces.filter { !$0.frame.intersects(screen) })
        }
        look(view, zoom: 1, at: start, size: size)
        var (on, off) = try frame()
        XCTAssertGreaterThan(on.count, 0)
        XCTAssertGreaterThan(off.count, 4)
        XCTAssertTrue(on.allSatisfy { !$0.isWaiting && $0.layer.contents != nil }, "on the screen: with the frame")
        XCTAssertTrue(off.allSatisfy { $0.isWaiting && $0.layer.contents == nil }, "off it: later")
        // Scrolled inside the window before the next turn: what came onto the screen is drawn with that frame.
        let window = view.contentWindow
        look(view, zoom: 1, at: CGPoint(x: start.x + 120, y: start.y + 100), size: size)
        XCTAssertEqual(view.contentWindow, window)
        let came = try frame()
        XCTAssertTrue(came.on.contains { piece in off.contains { $0 === piece } }, "some came")
        XCTAssertTrue(came.on.allSatisfy { !$0.isWaiting && $0.layer.contents != nil })
        XCTAssertTrue(came.off.contains { $0.isWaiting })
        // Stretched by a pinch: more of the window is on the screen.
        let whole = view.content.size
        view.show(visible: CGRect(x: 200, y: 100, width: 300, height: 260), zoom: 0.6, contentSize: CGSize(width: whole.width * 0.6, height: whole.height * 0.6), live: true)
        XCTAssertTrue(came.off.allSatisfy { !$0.isWaiting }, "the whole window")
        look(view, zoom: 1, at: start, size: size)
        // Another zoom, then left alone: everything in the end.
        look(view, zoom: 1.25, at: CGPoint(x: 600, y: 400), size: size)
        (on, off) = try frame()
        XCTAssertTrue(off.contains { $0.isWaiting })
        rest(view)
        XCTAssertTrue((on + off).allSatisfy { $0.layer.contents != nil })
        let stage = try XCTUnwrap(view.itemStage)
        XCTAssertTrue(stage.inCanvas.cuts.flatMap { all($0) }.allSatisfy { $0.contents != nil }, "over the dark pictures too")
    }

    // MARK: - Over a dark picture, and big ones

    /// Over a dark photo the canvas shows the paper's own picture of the event; over a light one nothing more is made; an item
    /// that touches no event has none.
    func testTheCanvasShowsThePapersPictureOfTheEvent() throws {
        let (layout, content) = month([event("on", DayKey(year: 2026, month: 10, day: 13), 9, 10)])
        let chip = try XCTUnwrap(layout.timedChips.first).frame
        let board = PaperItemsBoard()
        let view = paper(content, board, try pictures())
        let container = InkCanvasContainerView(paperView: view)
        container.frame = CGRect(x: 0, y: 0, width: 1_000, height: 1_000)
        func cuts(_ rect: CGRect, _ sha: String) throws -> [PaperEventsLayer] {
            board.set(pageId: layout.pageId, items: [try item(1, at: rect, on: layout, sha: sha)])
            display(view)
            let stage = try XCTUnwrap(view.itemStage)
            stage.inCanvas.cuts.flatMap { $0.sublayers ?? [] }.forEach { $0.displayIfNeeded() }
            return stage.inCanvas.cuts.flatMap { $0.sublayers ?? [] }.compactMap { $0 as? PaperEventsLayer }
        }
        let over = try cuts(chip.insetBy(dx: -10, dy: -10), Self.dark)
        XCTAssertEqual(over.count, 1)
        let piece = try XCTUnwrap(view.itemStage?.pieces.values.first)
        XCTAssertTrue(piece.isShared)
        let picture = try XCTUnwrap(piece.layer.contents) as AnyObject
        XCTAssertTrue((over.first?.contents as AnyObject?) === picture, "one picture for both")
        XCTAssertEqual(view.itemStage?.inCanvas.cuts.count, 1)
        XCTAssertEqual(try cuts(chip.insetBy(dx: -10, dy: -10), Self.light).count, 0)
        XCTAssertFalse(piece.isShared)
        XCTAssertNotNil(piece.layer.contents)
        XCTAssertEqual(try cuts(CGRect(x: chip.minX, y: chip.maxY + 60, width: 150, height: 60), Self.dark).count, 0)
        XCTAssertEqual(view.itemStage?.inCanvas.cuts.count, 1)
        XCTAssertEqual(view.itemStage?.pieces.count, 0)
    }

    /// An event on a dark photo is given another calendar in its sheet, nothing else (`DemoEventBook.update`, as the event store
    /// writes it): its picture is made once more, in the new calendar's colour, for the paper and for the canvas, the picture of
    /// the event on the other photo stays, and the page looks as one made anew. Given a calendar that is not shown, it leaves the
    /// photo.
    /// Fails if an event's look were told by its words and times alone.
    func testAnEventGivenAnotherCalendarHasItsColourOnAPhoto() throws {
        var book = DemoEventBook(events: [event("on", DayKey(year: 2026, month: 10, day: 13), 9, 10), event("beside", DayKey(year: 2026, month: 10, day: 15), 9, 10)])
        let (layout, content) = month(book.events)
        func chip(_ id: String) throws -> CGRect { try XCTUnwrap(layout.timedChips.first { $0.eventId == id }).frame }
        let board = PaperItemsBoard(), source = try pictures(), place = CGPoint(x: 100, y: 250), size = CGSize(width: 800, height: 300)
        board.set(pageId: layout.pageId, items: [try item(1, at: try chip("on").insetBy(dx: -10, dy: -10), on: layout, sha: Self.dark),
                                                 try item(2, at: try chip("beside").insetBy(dx: -10, dy: -10), on: layout, sha: Self.light)])
        let view = paper(content, board, source, at: place, size: size)
        func piece(_ id: String) throws -> PaperEventsPiece {
            let group = try XCTUnwrap(view.eventsSplit().groups.first { $0.look.chips.contains { $0.eventId == id } })
            return try XCTUnwrap(view.itemStage?.pieces[group.id])
        }
        func give(_ calendar: String) throws {
            let old = try XCTUnwrap(book.events.first { $0.id == "on" })
            var draft = EventDraft(title: old.title, allDay: false, start: old.start, end: old.end, calendarId: calendar)
            draft.calendarMove = .only
            try book.update(eventId: "on", with: draft)
            XCTAssertNotEqual(book.events.first { $0.id == "on" }?.colorHex, old.colorHex)
            view.content = month(book.events).content
        }
        let before = try shown(view), on = try piece("on"), beside = try piece("beside"), versions = (on.version, beside.version)
        try give("demo-events")
        let after = try shown(view)
        XCTAssertTrue(try piece("on") === on)
        XCTAssertEqual(on.version, versions.0 + 1, "made once more")
        XCTAssertTrue(try piece("beside") === beside)
        XCTAssertEqual(beside.version, versions.1, "the other stays")
        XCTAssertGreaterThan(apart(before, after, by: 24), 50, "another colour")
        XCTAssertEqual(apart(after, try shown(paper(view.content, board, source, at: place, size: size)), by: 1), 0, "as a page made anew")

        // On the screen the dark photo lies in the canvas, the event's picture over it.
        let container = InkCanvasContainerView(paperView: view)
        container.frame = CGRect(x: 0, y: 0, width: 1_000, height: 1_000)
        func inCanvas() throws -> AnyObject? {
            _ = try shown(view)
            let cuts = try XCTUnwrap(view.itemStage).inCanvas.cuts.flatMap { $0.sublayers ?? [] }.compactMap { $0 as? PaperEventsLayer }
            cuts.forEach { $0.displayIfNeeded() }
            XCTAssertEqual(cuts.count, 1)
            XCTAssertTrue(on.isShared)
            XCTAssertTrue((cuts.first?.contents as AnyObject?) === (on.layer.contents as AnyObject?), "the paper's picture")
            return cuts.first?.contents as AnyObject?
        }
        view.setNeedsLayout()
        let yellow = try XCTUnwrap(try inCanvas())
        try give("demo-family")
        XCTAssertFalse(try XCTUnwrap(try inCanvas()) === yellow, "the new one")

        view.content = month(book.events.filter { $0.calendarId == "c" }).content
        display(view)
        rest(view)
        XCTAssertEqual(names(view), ["beside"])
        XCTAssertEqual(view.itemStage?.pieces.count, 1)
    }

    /// At a high zoom a long event's picture is no bigger than the window.
    func testABigEventIsCutToTheWindow() throws {
        let layout = DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [event("long", wednesday, 1, 23)], inkBottoms: [:], now: now))
        let box = try XCTUnwrap(layout.timedBoxes.first).frame
        let board = PaperItemsBoard()
        board.set(pageId: layout.pageId, items: [try item(1, at: CGRect(x: box.midX, y: box.midY, width: 200, height: 150), on: layout)])
        let view = paper(.day(DayPaperContent(layout: layout)), board, try pictures(), zoom: 4, at: CGPoint(x: box.midX * 4 - 300, y: box.midY * 4 - 300),
                         size: CGSize(width: 600, height: 600))
        display(view)
        let long = try XCTUnwrap(view.itemStage?.pieces.values.first { !$0.group.look.boxes.isEmpty })
        XCTAssertGreaterThan(box.height * 4, view.bounds.height)
        XCTAssertFalse(long.isWhole)
        XCTAssertTrue(view.bounds.insetBy(dx: -1, dy: -1).contains(long.frame), "\(long.frame) in \(view.bounds)")
        XCTAssertNotNil(long.layer.contents)
        XCTAssertEqual(apart(try shown(view), try inOneGo(view), by: 24), 0)
    }
}
