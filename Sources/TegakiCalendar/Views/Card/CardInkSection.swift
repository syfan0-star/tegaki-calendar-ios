import InkModel
import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.6 2, §3.7 「そばに書いたこと」, §3.9, 0r-25; role D): the handwriting a card gathers.
///
/// `CardInk` is the pure part: the day card's groups from `InkGather.dayCard` (「このページ」 when opened from a year or
/// month cell, 「ほかのページに書いたこと」, the margin `dc-` and the events' margins `ec-`), the event card's lines near its
/// box (`InkGather.nearStrokes`, form C), and the margins of events no longer on the day (「結び先の無い手書き」). The pages
/// are read only when the card opens (`CardInkPages`): the open pages from their sessions (their unsaved lines included),
/// the others from their files. `CardInkSection` draws each group with the frozen `InkSnapshot` (PencilKit's own picture),
/// cropped to its lines and fitted to the card's width; it is read only (the lines are changed on their own page).
struct CardInkGroup: Equatable, Identifiable {
    var pageId: String
    var source: CardSource?
    /// The group's live lines.
    var strokes: [InkStroke]

    var id: String { pageId }

    /// The page the lines are on can be shown (「元のページで見る」): not the margins', which are written in the cards only.
    var hasPage: Bool {
        guard let source = source ?? CardSource(pageId: pageId) else { return false }
        return source != .margin
    }

    /// Where each of the group's cells is drawn: every cell at the origin (a group holds the lines of one cell), but the
    /// day page's `extra` below its grid (24 hours).
    var cells: [CellKey: CGRect] {
        var out: [CellKey: CGRect] = [:]
        let huge = CGSize(width: 1_000_000, height: 1_000_000)
        for stroke in strokes where out[stroke.cell] == nil {
            let isDayExtra = stroke.cell == .extra && InkGather.place(of: pageId) == .day
            out[stroke.cell] = CGRect(origin: CGPoint(x: 0, y: isDayExtra ? 24 * PaperSpec.dayHourHeight : 0), size: huge)
        }
        return out
    }
}

struct CardInk: Equatable {
    var thisPage: CardInkGroup?
    var otherPages: [CardInkGroup] = []
    var margin: CardInkGroup?
    var eventMargins: [CardInkGroup] = []

    /// The day card's handwriting of `day` from `pages` (the open ones as their sessions hold them, the others as read),
    /// under `weekStart` (K-11).
    static func dayCard(_ day: DayKey, pages: [InkPage], opener: InkGather.Opener, weekStart: WeekStart) -> CardInk {
        let byId = Dictionary(pages.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
        let gathered = InkGather.dayCard(day, pages: pages.map(gatherPage), opener: opener, weekStart: weekStart)
        func group(_ g: InkGather.Group?) -> CardInkGroup? {
            guard let g, let page = byId[g.pageId] else { return nil }
            let ids = Set(g.strokeIds)
            return CardInkGroup(pageId: g.pageId, source: CardSource(pageId: g.pageId),
                                strokes: page.liveStrokes.filter { ids.contains($0.id) })
        }
        return CardInk(thisPage: group(gathered.thisPage), otherPages: gathered.otherPages.compactMap(group),
                       margin: group(gathered.margin), eventMargins: gathered.eventMargins.compactMap(group))
    }

    /// The event card's 「そばに書いたこと」 on one page: the lines near the event's boxes there (form C); nil when none.
    static func nearEvent(_ eventId: String, page: InkPage, near: ReliefNearPage) -> CardInkGroup? {
        let strokes = ReliefDayScores.strokes(of: page)
        let boxes: [TimedEventBox]
        switch near {
        case .week(let layout): boxes = layout.timedBoxes
        case .day(let layout): boxes = layout.timedBoxes
        }
        var ids = Set<String>()
        for box in boxes where box.eventId == eventId {
            ids.formUnion(near.nearStrokes(box: box, strokes: strokes))
        }
        guard !ids.isEmpty else { return nil }
        return CardInkGroup(pageId: page.pageId, source: CardSource(pageId: page.pageId),
                            strokes: page.liveStrokes.filter { ids.contains($0.id) })
    }

    /// The events' margins of the day whose event is not on the day any more (「結び先の無い手書き」, §3.6 4, §3.10):
    /// `eventMargins` without the margins of the day's events (`cardPageIds`).
    func unlinked(cardPageIds: Set<String>) -> [CardInkGroup] {
        eventMargins.filter { !cardPageIds.contains($0.pageId) }
    }

    /// The events' margins of the day that belong to one of its events, by page id.
    func linked(cardPageIds: Set<String>) -> [String: CardInkGroup] {
        Dictionary(eventMargins.filter { cardPageIds.contains($0.pageId) }.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
    }

    /// A page as `InkGather` reads it.
    /// The group's lines cropped to their bounds + 12 lu and fitted into `maxSize` (the crop of the frozen snapshot,
    /// `LassoGeometry.snapshotLayout`), drawn by the frozen `InkSnapshot` at the window's `scale` on a clear ground (the
    /// card puts white paper under it). nil when nothing can be drawn.
    @MainActor
    static func picture(_ group: CardInkGroup, maxSize: CGSize, scale: CGFloat) -> (image: UIImage, size: CGSize)? {
        let boxes = group.strokes.compactMap { s in group.cells[s.cell].flatMap { s.paperBounds(cellOrigin: $0.origin) } }
        guard let bbox = LassoGeometry.union(boxes), let layout = LassoGeometry.snapshotLayout(bbox: bbox, maxSize: maxSize),
              let image = InkSnapshot.image(strokes: group.strokes, cells: group.cells, bounds: layout.rect, zoom: layout.zoom, scale: scale)
        else { return nil }
        return (image, layout.size)
    }

    static func gatherPage(_ page: InkPage) -> InkGather.Page {
        InkGather.Page(pageId: page.pageId, strokes: ReliefDayScores.strokes(of: page))
    }
}

/// Which pages a card reads, and the reading (off the main actor).
enum CardInkPages {
    /// The pages that may hold a line or an item of `day` under `weekStart`: the year, the month and its two neighbours
    /// (their faded days), the week of the current form, the day, the week band and the day band, the day card's margin,
    /// and the pages the index's table names for the day (the events' margins `ec-`, whose ids cannot be made from the day).
    static func ids(forDay day: DayKey, weekStart: WeekStart, table: ReliefDayTable?) -> [String] {
        let month = YearMonth(year: day.year, month: day.month)
        var ids: Set<String> = [
            PageNavigation.pageId(.year, focus: day),
            month.inkPageId, month.previous.inkPageId, month.next.inkPageId,
            PageNavigation.pageId(.week, focus: day, weekStart: weekStart),
            PageNavigation.pageId(.day, focus: day),
            CardPageKey.bandWeek(containing: day, weekStart: weekStart),
            CardPageKey.bandDay(day),
            CardPageKey.dayCard(day),
        ]
        if let table {
            ids.formUnion(table.day(day, weekStart: weekStart).inkPageIds)
            for (id, entry) in table.pages where entry.items[day.description] != nil { ids.insert(id) }
        }
        return ids.sorted()
    }

    /// The pages `ids`: the open ones from `open` (their current lines), the others read from `source` (a page that
    /// cannot be read is left out; no file is moved or written).
    nonisolated static func read(ids: [String], open: [InkPage], source: any MediaPageSource) async -> [InkPage] {
        let openById = Dictionary(open.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
        let others = ids.filter { openById[$0] == nil }
        let read: [InkPage] = await Task.detached(priority: .userInitiated) {
            others.compactMap { id in source.pageJSON(id).flatMap { try? InkPageCodec.decode($0) } }
        }.value
        return ids.compactMap { openById[$0] } + read
    }
}

// MARK: - The view

/// The handwriting of a card: a title (none for 「このページ」 shown large at the top), then each group's picture with its
/// source chip; a group's menu has 「元のページで見る」 (the card closes and that page opens).
struct CardInkSection: View {
    var title: String?
    var groups: [CardInkGroup]
    /// 「このページ」: one large picture, no chip.
    var large = false
    var onShowSource: (String) -> Void

    var body: some View {
        if !groups.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if let title { CardSectionTitle(text: title) }
                ForEach(groups) { group in
                    CardInkPicture(group: group, large: large, onShowSource: onShowSource)
                }
            }
        }
    }
}

private struct CardInkPicture: View {
    var group: CardInkGroup
    var large: Bool
    var onShowSource: (String) -> Void

    @Environment(\.displayScale) private var displayScale
    @State private var image: UIImage?
    @State private var width: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Color.clear.frame(height: 44)
                }
            }
            .background(GeometryReader { proxy in
                Color.clear.onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            })
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            if !large, let source = group.source {
                if group.hasPage {
                    // The chip goes to its page (§3.6 2), as the long press's 「元のページで見る」.
                    Button {
                        onShowSource(group.pageId)
                    } label: {
                        CardSourceChip(source: source)
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } else {
                    CardSourceChip(source: source)
                }
            }
        }
        .contentShape(Rectangle())
        .modifier(CardSourceMenu(group: group, onShowSource: onShowSource))
        .task(id: TaskKey(group: group, width: width)) {
            guard width > 0 else { return }
            image = CardInk.picture(group, maxSize: CGSize(width: width, height: large ? width : width * 0.6), scale: displayScale)?.image
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(group.source?.title ?? "")
        .accessibilityActions {
            if group.hasPage { Button(L.text("card.showSource")) { onShowSource(group.pageId) } }
        }
    }

    private struct CardSourceMenu: ViewModifier {
        var group: CardInkGroup
        var onShowSource: (String) -> Void

        func body(content: Content) -> some View {
            if group.hasPage {
                content.contextMenu {
                    Button {
                        onShowSource(group.pageId)
                    } label: {
                        Label(L.text("card.showSource"), systemImage: "arrow.up.forward.square")
                    }
                }
            } else {
                content
            }
        }
    }

    private struct TaskKey: Equatable {
        var group: CardInkGroup
        var width: CGFloat
    }
}
