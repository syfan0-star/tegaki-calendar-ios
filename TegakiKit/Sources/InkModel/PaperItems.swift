import Foundation
import CoreGraphics

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.3, §3.5; 0q-8, 0q-22, 0q-46, 0q-52; §1.6 6: one of each): the items of pages,
/// gathered. Pure functions; the paper, the page's PDF, the big view, VoiceOver and the settings use these, and 1.8's
/// cards and slabs read the same ones. Every function reads the stored items and never rewrites them: an item that
/// reaches past its page (1.3's frozen fixtures have one) is drawn moved inside the page (`paperRect`), its JSON stays.
public enum PaperItems {
    /// At most 30 items on one page (0q-22; MP-2 may lower it). With the strokes they count toward the stroke budget
    /// (K-9: `InkPage.budgetCount` counts every entry of an unknown tool).
    public static let maxPerPage = 30

    // MARK: - Gathering

    /// The live items of the page that read as items (`PaperItem(id:json:)`; a malformed entry is left out, and stays in
    /// the page), bottom first: by `t`, then by `id`.
    public static func items(in page: InkPage) -> [PaperItem] {
        page.unknownStrokes.compactMap { id, json in
            page.deleted[id] == nil ? PaperItem(id: id, json: json) : nil
        }.sorted(by: drawsBefore)
    }

    /// The items of `pages` whose `day` is `day` (`YYYY-MM-DD`), bottom first (`t`, then `id`; then the page's id). An item
    /// without `day` (the month's memo, the week's memo, items written before 1.7) is on no day.
    public static func items(on day: String, pages: [InkPage]) -> [PaperItem] {
        var out: [(item: PaperItem, pageId: String)] = []
        for page in pages {
            for item in items(in: page) where item.day == day {
                out.append((item, page.pageId))
            }
        }
        return out.sorted { a, b in
            if a.item.t != b.item.t || a.item.id != b.item.id { return drawsBefore(a.item, b.item) }
            return a.pageId < b.pageId
        }.map(\.item)
    }

    /// The items of the page whose drawn rect (`paperRect(of:layout:)`, paper coordinates of `layout`) intersects `rect`,
    /// bottom first. An item whose cell is not on `layout` is not drawn and is left out.
    public static func items(in page: InkPage, layout: any PageLayout, intersecting rect: CGRect) -> [PaperItem] {
        guard rect.origin.x.isFinite, rect.origin.y.isFinite, rect.size.width.isFinite, rect.size.height.isFinite else { return [] }
        return items(in: page).filter { item in
            paperRect(of: item, layout: layout).map { $0.intersects(rect) } ?? false
        }
    }

    /// How many live items the page holds (what `maxPerPage` counts).
    public static func count(in page: InkPage) -> Int {
        items(in: page).count
    }

    /// How many more items the page takes: `max(0, maxPerPage − count(in:))`.
    public static func room(in page: InkPage) -> Int {
        max(0, maxPerPage - count(in: page))
    }

    /// The draw order (bottom first): `t`, then `id`.
    public static func drawsBefore(_ a: PaperItem, _ b: PaperItem) -> Bool {
        if a.t != b.t { return a.t < b.t }
        return a.id < b.id
    }

    // MARK: - The paper of the owner's page

    /// The item's rect (cell-relative lu, as stored) moved inside its page's paper (§1.6 8: an item stays on the paper
    /// of the page that owns it): when its paper rect reaches past an edge it is moved back inside, and when it is larger
    /// than the paper it is first made smaller to fit, keeping its ratio. Used when an item is placed, moved or resized,
    /// and when one is drawn (the stored JSON is never rewritten for drawing). A rect already inside comes back as it is.
    /// Unchanged when `cell` is not on `layout`, when the rect is not finite or has no area, or when the paper has none.
    public static func clamped(_ rect: CGRect, cell: String, layout: any PageLayout) -> CGRect {
        guard let cellRect = layout.cells[CellKey(raw: cell)] else { return rect }
        return fit(rect, origin: cellRect.origin, paper: CGRect(origin: .zero, size: layout.size))
    }

    /// `rect` (relative to `origin`, a point of the paper) moved inside `paper`, made smaller first (keeping its ratio)
    /// when it is larger; an axis that needs no move keeps its value exactly. Unchanged when the rect is not finite or
    /// has no area, or the paper has none.
    static func fit(_ rect: CGRect, origin: CGPoint, paper: CGRect) -> CGRect {
        guard rect.origin.x.isFinite, rect.origin.y.isFinite, rect.size.width.isFinite, rect.size.height.isFinite,
              rect.size.width > 0, rect.size.height > 0, paper.width > 0, paper.height > 0 else { return rect }
        var out = rect
        let scale = min(1, paper.width / rect.size.width, paper.height / rect.size.height)
        if scale < 1 {
            out.size = CGSize(width: rect.size.width * scale, height: rect.size.height * scale)
        }
        let x = origin.x + out.minX
        if x < paper.minX {
            out.origin.x = paper.minX - origin.x
        } else if x + out.width > paper.maxX {
            out.origin.x = paper.maxX - out.width - origin.x
        }
        let y = origin.y + out.minY
        if y < paper.minY {
            out.origin.y = paper.minY - origin.y
        } else if y + out.height > paper.maxY {
            out.origin.y = paper.maxY - out.height - origin.y
        }
        return out
    }

    /// Where the item is drawn on `layout`, in its paper coordinates: the cell's origin plus `clamped(item.rect, …)`.
    /// nil when the item's cell is not on the layout (another week start's month cell, a week without its memo).
    public static func paperRect(of item: PaperItem, layout: any PageLayout) -> CGRect? {
        guard let cellRect = layout.cells[CellKey(raw: item.cell)] else { return nil }
        return clamped(item.rect, cell: item.cell, layout: layout).offsetBy(dx: cellRect.minX, dy: cellRect.minY)
    }

    /// Where an item placed at `paperRect` (paper coordinates of `layout`, a single page's layout) is stored: the rect
    /// moved inside the paper (`clamped`), the cell under its centre (`inkCell(forCenter:)`, the strokes' rule), the rect
    /// relative to that cell's top-left corner (K-4) and its `day` (`day(pageId:cell:rect:)`). nil on the year page (no
    /// item is pasted there, §1.4), for a rect that is not finite or has no area, and when the paper has no area.
    public static func place(paperRect: CGRect, layout: any PageLayout) -> Placement? {
        guard layout.kind != .year,
              paperRect.origin.x.isFinite, paperRect.origin.y.isFinite, paperRect.size.width.isFinite, paperRect.size.height.isFinite,
              paperRect.size.width > 0, paperRect.size.height > 0,
              layout.size.width > 0, layout.size.height > 0 else { return nil }
        // Moved inside the paper, then filed under the cell of its centre.
        let inside = fit(paperRect, origin: .zero, paper: CGRect(origin: .zero, size: layout.size))
        let cell = layout.inkCell(forCenter: CGPoint(x: inside.midX, y: inside.midY))
        let cellOrigin = layout.cells[cell]?.origin ?? .zero
        let rect = inside.offsetBy(dx: -cellOrigin.x, dy: -cellOrigin.y)
        return Placement(cell: cell.raw, rect: rect, day: day(pageId: layout.pageId, cell: cell.raw, rect: rect))
    }

    /// What `place(paperRect:layout:)` gives: the keys `cell`, `rect` and `day` of the new item.
    public struct Placement: Equatable, Sendable {
        public var cell: String
        public var rect: CGRect
        public var day: String?

        public init(cell: String, rect: CGRect, day: String?) {
            self.cell = cell
            self.rect = rect
            self.day = day
        }
    }

    // MARK: - The day of an item

    /// The `day` of an item of `cell` and `rect` (cell-relative) on the page `pageId` (§3.3, §1.6 1): the month's day cell
    /// (`YYYY-MM-DD`, a day outside the month included); the week's column under the rect's centre (the time gutter and
    /// the outside go to the nearest column, as an event drawn there does), from the page's first day (a Monday or a
    /// Sunday, K-11); the day page's day for `grid` and `extra`. nil for the month's `memo`, the week's `extra`, the year
    /// page and any other page or cell.
    public static func day(pageId: String, cell: String, rect: CGRect) -> String? {
        guard let parsed = PageNavigation.parse(pageId: pageId) else { return nil }
        switch parsed.kind {
        case .day:
            return cell == CellKey.grid.raw || cell == CellKey.extra.raw ? parsed.focus.description : nil
        case .week:
            guard cell == CellKey.grid.raw, rect.midX.isFinite else { return nil }
            return parsed.focus.adding(days: weekColumn(atX: rect.midX)).description
        case .month:
            guard let d = DayKey(ymd: cell), d.description == cell else { return nil }
            return cell
        case .year:
            return nil
        }
    }

    /// The week's column (0…6) under paper x, the nearest one in the time gutter and outside the paper
    /// (`WeekPageLayout.nearestColumn(atX:)`; the grid is the same on every week: its top-left corner is the paper's).
    static func weekColumn(atX x: CGFloat) -> Int {
        let raw = floor((x - PaperSpec.weekGutter) / PaperSpec.weekColumnWidth + 1e-9)
        guard raw.isFinite else { return 0 }
        return Int(min(max(raw, 0), CGFloat(PaperSpec.weekColumns - 1)))
    }

    // MARK: - The growing memo

    /// The bottom (cell-relative lu, at least 0) of the items in the page's growing memo, nil when it holds none
    /// (§3.3, 0q-46, 0q-52): the day's and the week's `extra`, and the month's `memo` (the month's for the page's PDF
    /// only: on the screen the month and the year do not grow, 1.4.4). The stored rects are read (not moved inside the
    /// paper: the paper's length is what this decides). The caller takes the larger of this and the handwriting's bottom
    /// (`InkPage.inkBottoms()`, strokes only, frozen) for that cell. nil on the year page and when the layout has no such
    /// cell (a week without its memo).
    public static func bottom(of page: InkPage, layout: any PageLayout) -> CGFloat? {
        let tail: CellKey
        switch layout.kind {
        case .month: tail = .memo
        case .week, .day: tail = .extra
        case .year: return nil
        }
        guard layout.cells[tail] != nil else { return nil }
        let bottoms = items(in: page).filter { $0.cell == tail.raw }.map(\.rect.maxY)
        return bottoms.max().map { max(0, $0) }
    }
}
