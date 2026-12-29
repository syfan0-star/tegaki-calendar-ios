import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.12 「ほかのページの日の表」, 0r-18, 0r-49, 0r-57; L288 2; role K, the pure part): the table
/// of the days each page holds, saved in `Caches` by the app's `ReliefDayIndex` and read at launch, so the month and the
/// year can count the other pages' handwriting and items of a day without opening a file. Rebuildable: never synced, no
/// saved name of its own beyond the cache file, no file dates or sizes.
///
/// The table is keyed by page id. Each page that was read has an entry (also an empty one, so a page without a day of
/// its own is not read again at the next launch): the days it holds a line of (`InkGather.inkDays`, the one rule of the
/// cards, the slabs and `DayContents`) and the number of its items of each day (`PaperItem.day`). A page's entry depends
/// on the page alone (its id says its form), so the table stays right when the week start changes; the reading
/// (`day(_:weekStart:)`) leaves out the week pages and week bands of the other form (K-11).
///
/// - Saved, then per page (L288 2): `launchPlan(saved:pageIds:)` gives the pages to read at launch (new ids) and the ones
///   to drop (gone); a page saved, arrived or removed while the app runs is put in with `update(_:)` / `remove(pageId:)`.
/// - Rebuilt only when there is no table or it is of another form (`formatVersion`).
public struct ReliefDayTable: Equatable, Sendable {
    /// The form of the saved table. A table of another form is not read (it is built again from every page).
    public static let formatVersion = 1

    /// One page's days.
    public struct Entry: Equatable, Sendable {
        /// The days (`YYYY-MM-DD`) the page holds a live line of, sorted.
        public var ink: [String]
        /// The number of the page's live items of each day (`YYYY-MM-DD` → count); days without items are left out.
        public var items: [String: Int]

        /// The entry of these days, kept in its one form: the ink days sorted and each once, only the days with at least one
        /// item (so a saved table read back, or an entry put in with `set`, gives the same bytes and never counts a page
        /// twice for one day).
        public init(ink: [String] = [], items: [String: Int] = [:]) {
            self.ink = Array(Set(ink)).sorted()
            self.items = items.filter { $0.value > 0 }
        }

        /// The entry of `page`: its days of ink by `InkGather`, its items by `day`.
        public init(page: InkPage) {
            let strokes = page.liveStrokes.map {
                InkGather.Stroke(id: $0.id, cell: $0.cell, bounds: $0.paperBounds(cellOrigin: .zero))
            }
            self.init(pageId: page.pageId, strokes: strokes, items: PaperItems.items(in: page))
        }

        /// The entry of the page `pageId` from its live lines (in any order) and items, already read.
        public init(pageId: String, strokes: [InkGather.Stroke], items list: [PaperItem]) {
            ink = InkGather.inkDays(pageId: pageId, strokes: strokes).map(\.description).sorted()
            var counts: [String: Int] = [:]
            for item in list {
                guard let day = item.day, let key = DayKey(ymd: day), key.description == day else { continue }
                counts[day, default: 0] += 1
            }
            items = counts
        }

        public var isEmpty: Bool { ink.isEmpty && items.isEmpty }
    }

    /// What the table says of one day.
    public struct Day: Equatable, Sendable {
        /// The pages that hold a line of the day, sorted (what the day's score counts as places).
        public var inkPageIds: [String]
        /// The items of the day on all the read pages.
        public var items: Int

        public init(inkPageIds: [String] = [], items: Int = 0) {
            self.inkPageIds = inkPageIds
            self.items = items
        }
    }

    /// Page id → its entry.
    public private(set) var pages: [String: Entry]

    public init(pages: [String: Entry] = [:]) {
        self.pages = pages
    }

    /// The table of `pages` read in full (no saved table, or one of another form).
    public init(reading pages: [InkPage]) {
        self.pages = [:]
        for page in pages { update(page) }
    }

    // MARK: - Per page

    /// Puts in (or replaces) the entry of `page`: after it was saved, arrived or was read at launch.
    public mutating func update(_ page: InkPage) {
        pages[page.pageId] = Entry(page: page)
    }

    /// Puts in (or replaces) an entry already made.
    public mutating func set(_ entry: Entry, pageId: String) {
        pages[pageId] = entry
    }

    /// Takes out a page that is gone (removed here or on the other device).
    public mutating func remove(pageId: String) {
        pages[pageId] = nil
    }

    /// Has the page been read?
    public func contains(pageId: String) -> Bool {
        pages[pageId] != nil
    }

    // MARK: - Reading

    /// What the table says of `day` under `weekStart` (the pages of the other week form left out), with the pages of
    /// `excluding` left out too (the open page: its lines are counted from the session, also before they are saved).
    public func day(_ day: DayKey, weekStart: WeekStart, excluding: Set<String> = []) -> Day {
        let key = day.description
        var ids: [String] = []
        var items = 0
        for (pageId, entry) in pages where !excluding.contains(pageId) {
            guard InkGather.isCurrentForm(pageId: pageId, weekStart: weekStart) else { continue }
            if entry.ink.contains(key), !MUT("RF-31") { ids.append(pageId) }
            items += entry.items[key] ?? 0
        }
        return Day(inkPageIds: ids.sorted(), items: items)
    }

    /// Every day the table holds something of, under `weekStart` (the month's and the year's paper read this once).
    public func days(weekStart: WeekStart, excluding: Set<String> = []) -> [DayKey: Day] {
        var out: [DayKey: Day] = [:]
        for (pageId, entry) in pages where !excluding.contains(pageId) {
            guard InkGather.isCurrentForm(pageId: pageId, weekStart: weekStart) else { continue }
            for d in entry.ink {
                guard let key = DayKey(ymd: d) else { continue }
                out[key, default: Day()].inkPageIds.append(pageId)
            }
            for (d, n) in entry.items {
                guard let key = DayKey(ymd: d) else { continue }
                out[key, default: Day()].items += n
            }
        }
        for key in out.keys { out[key]?.inkPageIds.sort() }
        return out
    }

    // MARK: - Saving

    /// The saved form: `{"v":1,"pages":{"<page id>":{"ink":[…],"items":{…}}}}`, keys sorted (the same table gives the same
    /// bytes).
    public func encoded() -> Data {
        let file = File(v: Self.formatVersion, pages: pages.mapValues { File.Page(ink: $0.ink, items: $0.items) })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode(file)) ?? Data()
    }

    /// The table read from its saved form; nil when the bytes are broken or of another form (the table is then built
    /// again).
    public static func decoded(_ data: Data) -> ReliefDayTable? {
        guard let file = try? JSONDecoder().decode(File.self, from: data), file.v == formatVersion else { return nil }
        return ReliefDayTable(pages: file.pages.mapValues { Entry(ink: $0.ink, items: $0.items) })
    }

    private struct File: Codable {
        struct Page: Codable {
            var ink: [String]
            var items: [String: Int]
        }

        var v: Int
        var pages: [String: Page]
    }

    // MARK: - Launch

    /// What to do at launch.
    public enum LaunchPlan: Equatable, Sendable {
        /// No table, or one of another form: read every page (in the background) and build it. Until it is built the
        /// other pages' handwriting is not counted.
        case rebuild(read: [String])
        /// The saved table, with the pages to read (ids it does not hold) and the pages to drop (ids that are gone).
        case refresh(ReliefDayTable, read: [String], dropped: [String])
    }

    /// The plan for the saved bytes `saved` (nil: no file) and the page ids on the device `pageIds`. Only the pages in
    /// `read` are opened (L288 2: the saved table is not built again at every launch).
    public static func launchPlan(saved: Data?, pageIds: [String]) -> LaunchPlan {
        let ids = Array(Set(pageIds)).sorted()
        guard !MUT("RF-45"), let data = saved, var table = decoded(data) else { return .rebuild(read: ids) }
        let present = Set(ids)
        let dropped = table.pages.keys.filter { !present.contains($0) }.sorted()
        for id in dropped { table.remove(pageId: id) }
        let read = ids.filter { !table.contains(pageId: $0) }
        return .refresh(table, read: read, dropped: dropped)
    }
}
