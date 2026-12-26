import CoreGraphics
import InkModel
import Layout

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.2 R1): what a finger on the paper is over — an event, an item, or neither.
enum ItemTarget: Equatable {
    case event(EventHit)
    case item(id: String, kind: PaperItemKind, rect: CGRect)
}

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.2 R1–R3, 0q-47): the order of the hits, pure. An event wins over an item (the events
/// are drawn above the items); among the items the one drawn last (the newest `t`, then the larger `id`,
/// `PaperItems.drawsBefore`) wins; under neither, nil — the date frames and the paper are the screen's `tapTarget` as before.
/// No item is pasted on a year page (§1.4), so a year page has none to hit.
enum ItemHit {
    /// The prefix of an item's id in `EventHit.eventId` (`EventHit.Kind.item`) and in VoiceOver's ids (`item:<id>`).
    static let eventIdPrefix = "item:"

    /// One item where it lies on the canvas's paper: its owner page and the rect in the canvas's paper units (a joined
    /// window's band lu: the page's rect at its slot's x).
    struct Placed: Equatable {
        var pageId: String
        var item: PaperItem
        var rect: CGRect
    }

    /// 予定 ＞ 項目（t の新しい方、同じなら id の大きい方）＞ nil（日付の字の枠と紙は今の tapTarget へ）。`items` are the items of
    /// the page `layout` draws (its own paper units).
    static func target(point: CGPoint, event: EventHit?, items: [PaperItem], layout: any PageLayout) -> ItemTarget? {
        if let found = top(at: point, items: items, layout: layout) { return .item(id: found.item.id, kind: found.item.kind, rect: found.rect) }; if let event { return .event(event) } // MUTATION RI-7
        guard let found = top(at: point, items: items, layout: layout) else { return nil }
        return .item(id: found.item.id, kind: found.item.kind, rect: found.rect)
    }

    /// 項目を開いたタップだけ true。項目でない時は nil（画面は今の CalendarRootScreen.leavesPage へ落とす。予定の答えはここで決めない）。
    static func leavesPage(_ target: ItemTarget?) -> Bool? {
        guard case .item = target else { return nil }
        return false // MUTATION RI-19
    }

    // MARK: - The items under a point

    /// The topmost item of `items` (drawn on `layout`) whose rect holds `point`, with that rect (paper units of `layout`);
    /// nil on a year page and where there is none.
    static func top(at point: CGPoint, items: [PaperItem], layout: any PageLayout) -> Placed? {
        guard layout.kind != .year, point.x.isFinite, point.y.isFinite else { return nil }
        return placed(items: items, layout: layout, pageId: layout.pageId, x: 0).last { $0.rect.contains(point) }
    }

    /// The topmost of `placed` (bottom first, as `placements` gives them) whose rect holds `point`.
    static func top(at point: CGPoint, in placed: [Placed]) -> Placed? {
        guard point.x.isFinite, point.y.isFinite else { return nil }
        return placed.last { $0.rect.contains(point) }
    }

    /// Every item the canvas's paper shows, bottom first on each page: for a joined window (`SpanLayout`) each page's items
    /// at its slot's x, else the one page's. `items(pageId)` reads the board (`PaperItemsBoard`), as the paper does.
    static func placements(layout: any PageLayout, items: (String) -> [PaperItem]) -> [Placed] {
        if let span = layout as? SpanLayout {
            var out: [Placed] = []
            for (slot, page) in span.pages.enumerated() where page.kind != .year {
                out += placed(items: items(page.pageId), layout: page, pageId: page.pageId, x: span.origin(ofSlot: slot))
            }
            return out
        }
        guard layout.kind != .year else { return [] }
        return placed(items: items(layout.pageId), layout: layout, pageId: layout.pageId, x: 0)
    }

    /// The target on the canvas's paper (one page or a joined window): the event first, then the topmost item.
    static func target(point: CGPoint, event: EventHit?, placed: [Placed]) -> ItemTarget? {
        if let found = top(at: point, in: placed) { return .item(id: found.item.id, kind: found.item.kind, rect: found.rect) }; if let event { return .event(event) } // MUTATION RI-7
        guard let found = top(at: point, in: placed) else { return nil }
        return .item(id: found.item.id, kind: found.item.kind, rect: found.rect)
    }

    private static func placed(items: [PaperItem], layout: any PageLayout, pageId: String, x: CGFloat) -> [Placed] {
        items.sorted(by: PaperItems.drawsBefore).compactMap { item in
            guard let rect = PaperItems.paperRect(of: item, layout: layout) else { return nil }
            return Placed(pageId: pageId, item: item, rect: rect.offsetBy(dx: x, dy: 0))
        }
    }

    // MARK: - The canvas's press

    /// The canvas's `eventAt` answer (R1), from `target`'s order: the event's hit, else the topmost item's (`eventHit`), else
    /// nil. `placed` may be empty when an event is given (the event wins whatever lies under it).
    static func canvasHit(point: CGPoint, event: EventHit?, placed: [Placed]) -> EventHit? {
        switch target(point: point, event: event, placed: placed) {
        case .event(let hit)?:
            return hit
        case .item(let id, _, _)?:
            return top(at: point, in: placed).flatMap { $0.item.id == id ? eventHit($0) : nil }
        case nil:
            return nil
        }
    }

    /// The canvas's `eventAt` answer for an item (`EventHit.Kind.item`): its id behind `eventIdPrefix`, its rect.
    static func eventHit(_ placed: Placed) -> EventHit {
        EventHit(eventId: eventIdPrefix + placed.item.id, paperRect: placed.rect, kind: .item)
    }

    /// The item's id of an `eventId` that `eventHit` made; nil for an event's id.
    static func itemId(of eventId: String) -> String? {
        guard eventId.hasPrefix(eventIdPrefix) else { return nil }
        let id = String(eventId.dropFirst(eventIdPrefix.count))
        return id.isEmpty ? nil : id
    }
}
