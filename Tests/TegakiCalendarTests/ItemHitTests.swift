import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.2 R1–R3, §5.4 ItemHitTests; RI-7, RI-19): the order of the hits as a table — an event wins
// over an item, among overlapping items the one drawn last (the newer `t`, then the larger `id`), else nil — and the pure
// answer of `ItemHit.leavesPage` (an item: true; anything else: nil, the screen's own answer). Where an event's tap goes and
// what its point answers are not pinned here (1.8 changes them; the frozen CalendarRootScreenTests keep what they keep).

@MainActor
final class ItemHitTests: XCTestCase {
    private static let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private static let now = Date(timeIntervalSince1970: 1_790_000_000)
    private let sha = String(repeating: "cd", count: 32)

    static func id(_ n: Int) -> String {
        String(format: "0a0b0c0d-0e0f-4000-8000-%012x", n)
    }

    static func dayLayout(_ day: Int) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: DayKey(year: 2028, month: 2, day: day), events: [], inkBottoms: [:], now: now,
                                              calendar: tokyo))
    }

    static func yearLayout() -> YearPageLayout {
        YearLayoutEngine.layout(YearLayoutInput(year: 2028, events: [], inkBottoms: [:], now: now, calendar: tokyo))
    }

    private func item(_ n: Int, kind: PaperItemKind = .photo, rect: CGRect, t: Int64) -> PaperItem {
        PaperItem(id: Self.id(n), kind: kind, cell: "grid", rect: rect, t: t, dev: "tests", day: "2028-02-14",
                  img: kind == .text ? nil : sha, text: kind == .text ? "label" : nil)
    }

    private func event(_ id: String) -> EventHit {
        EventHit(eventId: id, paperRect: CGRect(x: 0, y: 0, width: 10, height: 10), kind: .timedBox)
    }

    /// The point `local` of the grid cell of `layout` in the page's paper units.
    private func paper(_ layout: any PageLayout, _ local: CGPoint) throws -> CGPoint {
        let grid = try XCTUnwrap(layout.cells[.grid])
        return CGPoint(x: grid.minX + local.x, y: grid.minY + local.y)
    }

    // MARK: - The order (RI-7)

    func testAnEventWinsOverAnItemThenTheItemThenNothing() throws {
        let layout = Self.dayLayout(14)
        let photo = item(1, rect: CGRect(x: 100, y: 100, width: 200, height: 150), t: 10)
        let inside = try paper(layout, CGPoint(x: 150, y: 150))
        let outside = try paper(layout, CGPoint(x: 600, y: 900))
        let rows: [(String, EventHit?, CGPoint, ItemTarget?)] = [
            ("an event over the item", event("dentist"), inside, .event(event("dentist"))),
            ("the item alone", nil, inside, .item(id: photo.id, kind: .photo,
                                                rect: try XCTUnwrap(PaperItems.paperRect(of: photo, layout: layout)))),
            ("an event, no item", event("dentist"), outside, .event(event("dentist"))),
            ("neither", nil, outside, nil),
        ]
        for (what, hit, point, expected) in rows {
            XCTAssertEqual(ItemHit.target(point: point, event: hit, items: [photo], layout: layout), expected, what)
            let placed = ItemHit.placements(layout: layout, items: { $0 == layout.pageId ? [photo] : [] })
            XCTAssertEqual(ItemHit.target(point: point, event: hit, placed: placed), expected, "\(what) (placed)")
        }
    }

    func testOverlappingItemsTheLastDrawnWins() throws {
        let layout = Self.dayLayout(14)
        let rect = CGRect(x: 100, y: 100, width: 200, height: 150)
        let point = try paper(layout, CGPoint(x: 150, y: 150))
        let rows: [(String, [PaperItem], String)] = [
            ("the newer t", [item(1, rect: rect, t: 50), item(2, rect: rect, t: 10)], Self.id(1)),
            ("the same t: the larger id", [item(3, rect: rect, t: 10), item(2, kind: .text, rect: rect, t: 10)], Self.id(3)),
            ("only one holds the point", [item(4, rect: rect, t: 10), item(5, rect: rect.offsetBy(dx: 400, dy: 0), t: 99)], Self.id(4)),
        ]
        for (what, items, expected) in rows {
            guard case .item(let id, _, _)? = ItemHit.target(point: point, event: nil, items: items, layout: layout) else {
                XCTFail("\(what): no item")
                continue
            }
            XCTAssertEqual(id, expected, what)
        }
    }

    func testAYearPageHasNoItemToHit() throws {
        let year = Self.yearLayout()
        let photo = item(1, rect: CGRect(x: 0, y: 0, width: 4000, height: 4000), t: 10)
        XCTAssertNil(ItemHit.target(point: CGPoint(x: 50, y: 50), event: nil, items: [photo], layout: year))
        XCTAssertEqual(ItemHit.placements(layout: year, items: { _ in [photo] }), [])
    }

    func testAJoinedWindowPlacesEachPageAtItsSlot() throws {
        let plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let days = [13, 14, 15].map(Self.dayLayout)
        let span = SpanLayout(pages: days, plan: plan, firstIndex: try XCTUnwrap(plan.index(of: days[0].pageId)))
        let rect = CGRect(x: 100, y: 100, width: 200, height: 150)
        let second = item(2, rect: rect, t: 10)
        let placed = ItemHit.placements(layout: span, items: { $0 == days[1].pageId ? [second] : [] })
        XCTAssertEqual(placed.count, 1)
        XCTAssertEqual(placed.first?.pageId, days[1].pageId)
        let own = try XCTUnwrap(PaperItems.paperRect(of: second, layout: days[1]))
        XCTAssertEqual(placed.first?.rect, own.offsetBy(dx: span.origin(ofSlot: 1), dy: 0), "the page's rect at its slot's x")
        let point = CGPoint(x: own.midX + span.origin(ofSlot: 1), y: own.midY)
        XCTAssertEqual(ItemHit.top(at: point, in: placed)?.item.id, second.id)
        XCTAssertNil(ItemHit.top(at: CGPoint(x: own.midX, y: own.midY), in: placed), "the first page has no item there")
    }

    func testTheItemAsAPressOfTheCanvas() throws {
        let layout = Self.dayLayout(14)
        let photo = item(7, rect: CGRect(x: 100, y: 100, width: 200, height: 150), t: 10)
        let placed = try XCTUnwrap(ItemHit.placements(layout: layout, items: { _ in [photo] }).first)
        let hit = ItemHit.eventHit(placed)
        XCTAssertEqual(hit.kind, .item)
        XCTAssertEqual(hit.eventId, "item:" + photo.id)
        XCTAssertEqual(hit.paperRect, placed.rect)
        XCTAssertEqual(ItemHit.itemId(of: hit.eventId), photo.id)
        XCTAssertNil(ItemHit.itemId(of: "dentist"), "an event's id is no item's")
        XCTAssertNil(ItemHit.itemId(of: "item:"), "an empty id")
    }

    /// The canvas's `eventAt` answer keeps `target`'s order (R1): an event over an item is the event's hit; the item alone is
    /// the topmost item's press; neither is nil.
    func testTheCanvasHitKeepsTheTargetsOrder() throws {
        let layout = Self.dayLayout(14)
        let lower = item(1, rect: CGRect(x: 100, y: 100, width: 200, height: 150), t: 10)
        let upper = item(2, rect: CGRect(x: 150, y: 120, width: 200, height: 150), t: 20)
        let placed = ItemHit.placements(layout: layout, items: { $0 == layout.pageId ? [lower, upper] : [] })
        let both = try paper(layout, CGPoint(x: 200, y: 150))
        let outside = try paper(layout, CGPoint(x: 600, y: 900))
        XCTAssertEqual(ItemHit.canvasHit(point: both, event: event("dentist"), placed: placed), event("dentist"), "the event wins")
        XCTAssertEqual(ItemHit.canvasHit(point: both, event: event("dentist"), placed: []), event("dentist"))
        let top = try XCTUnwrap(placed.last { $0.item.id == upper.id })
        XCTAssertEqual(ItemHit.canvasHit(point: both, event: nil, placed: placed), ItemHit.eventHit(top), "the item drawn last")
        XCTAssertNil(ItemHit.canvasHit(point: outside, event: nil, placed: placed))
    }

    /// Overlapping items on the canvas's paper (`placements`, then `top(at:in:)`, as the controller asks): the one drawn last
    /// wins, also when the older one was put down later in the list.
    func testOverlappingPlacementsTheLastDrawnIsOnTop() throws {
        let layout = Self.dayLayout(14)
        let rect = CGRect(x: 100, y: 100, width: 200, height: 150)
        let point = try paper(layout, CGPoint(x: 150, y: 150))
        let rows: [(String, [PaperItem], String)] = [
            ("the newer t, listed first", [item(1, rect: rect, t: 50), item(2, rect: rect, t: 10)], Self.id(1)),
            ("the same t: the larger id", [item(3, rect: rect, t: 10), item(2, kind: .text, rect: rect, t: 10)], Self.id(3)),
            ("a label over a PDF", [item(4, kind: .text, rect: rect, t: 30), item(5, kind: .pdf, rect: rect, t: 20)], Self.id(4)),
        ]
        for (what, items, expected) in rows {
            let placed = ItemHit.placements(layout: layout, items: { $0 == layout.pageId ? items : [] })
            XCTAssertEqual(placed.count, items.count, what)
            XCTAssertEqual(ItemHit.top(at: point, in: placed)?.item.id, expected, what)
            XCTAssertEqual(placed.last?.item.id, expected, "\(what): drawn last")
        }
    }

    // MARK: - leavesPage (RI-19)

    func testLeavesPageIsTrueForAnItemAndNilOtherwise() {
        let rows: [(String, ItemTarget?, Bool?)] = [
            ("an item", .item(id: Self.id(1), kind: .photo, rect: .zero), true),
            ("a label", .item(id: Self.id(2), kind: .text, rect: .zero), true),
            ("a PDF", .item(id: Self.id(3), kind: .pdf, rect: .zero), true),
            ("an event: the screen's answer", .event(event("dentist")), nil),
            ("nothing: the screen's answer", nil, nil),
        ]
        for (what, target, expected) in rows {
            XCTAssertEqual(ItemHit.leavesPage(target), expected, what)
        }
    }
}
