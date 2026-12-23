import InkModel
import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.6 2, §3.7 「そばに書いたこと」, §3.9, 0r-25; role D): the handwriting a card gathers.
///
/// `CardInk` is the pure part: the day card's groups from `InkGather.dayCard` (「このページ」 when opened from a year or
/// month cell, 「ほかのページに書いたこと」, the margin `dc-` and the events' margins `ec-`), the event card's lines near its
/// box (`InkGather.nearStrokes`, form C). The margins of events no longer on the day (「結び先の無い手書き」) are told by
/// `CardMarginOrphans`. The pages
/// are read only when the card opens (`CardPageReader`, `CardInkPages`): the open pages from their sessions (their unsaved lines
/// included), the others from their files. `CardInkSection` draws each group with the frozen `InkSnapshot` (PencilKit's own
/// picture), cropped to its lines and fitted to the card's width; it is read only (the lines are changed on their own page).
struct CardInkGroup: Equatable, Identifiable, Sendable {
    let pageId: String
    let source: CardSource?
    /// The group's live lines.
    let strokes: [InkStroke]
    /// What the lines cover where they are drawn (`cells`); nil when no line has a point. The picture's room in the card.
    let bounds: CGRect?

    init(pageId: String, source: CardSource?, strokes: [InkStroke]) {
        self.pageId = pageId
        self.source = source
        self.strokes = strokes
        let cells = Self.cells(of: strokes, on: pageId)
        bounds = LassoGeometry.union(strokes.compactMap { s in cells[s.cell].flatMap { s.paperBounds(cellOrigin: $0.origin) } })
    }

    var id: String { pageId }

    /// The page the lines are on can be shown (「元のページで見る」): not the margins', which are written in the cards only.
    var hasPage: Bool {
        guard let source = source ?? CardSource(pageId: pageId) else { return false }
        return source != .margin
    }

    /// Where each of the group's cells is drawn: every cell at the origin (a group holds the lines of one cell), but the
    /// day page's `extra` below its grid (24 hours).
    var cells: [CellKey: CGRect] { Self.cells(of: strokes, on: pageId) }

    private static func cells(of strokes: [InkStroke], on pageId: String) -> [CellKey: CGRect] {
        var out: [CellKey: CGRect] = [:]
        let huge = CGSize(width: 1_000_000, height: 1_000_000)
        for stroke in strokes where out[stroke.cell] == nil {
            let isDayExtra = stroke.cell == .extra && InkGather.place(of: pageId) == .day
            out[stroke.cell] = CGRect(origin: CGPoint(x: 0, y: isDayExtra ? 24 * PaperSpec.dayHourHeight : 0), size: huge)
        }
        return out
    }
}

struct CardInk: Equatable, Sendable {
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
        let boxes = near.timedBoxes.filter { $0.eventId == eventId }
        guard !boxes.isEmpty else { return nil }
        let strokes = ReliefDayScores.strokes(of: page)
        var ids = Set<String>()
        for box in boxes {
            ids.formUnion(near.nearStrokes(box: box, strokes: strokes))
        }
        guard !ids.isEmpty else { return nil }
        return CardInkGroup(pageId: page.pageId, source: CardSource(pageId: page.pageId),
                            strokes: page.liveStrokes.filter { ids.contains($0.id) })
    }

    /// The group's lines cropped to their bounds + 12 lu and fitted into `maxSize` (the crop of the frozen snapshot,
    /// `LassoGeometry.snapshotLayout`), drawn by the frozen `InkSnapshot` at the window's `scale` on a clear ground (the
    /// card puts white paper under it). nil when nothing can be drawn. PencilKit draws it off the main actor too.
    static func picture(_ group: CardInkGroup, maxSize: CGSize, scale: CGFloat) -> (image: UIImage, size: CGSize)? {
        guard let bbox = group.bounds, let layout = LassoGeometry.snapshotLayout(bbox: bbox, maxSize: maxSize),
              let image = InkSnapshot.image(strokes: group.strokes, cells: group.cells, bounds: layout.rect, zoom: layout.zoom, scale: scale)
        else { return nil }
        return (image, layout.size)
    }

    /// A page as `InkGather` reads it.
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
            // Never a week page of the other week start (K-11): its items are not this week's paper's.
            for (id, entry) in table.pages where entry.items[day.description] != nil && InkGather.isCurrentForm(pageId: id, weekStart: weekStart) {
                ids.insert(id)
            }
        }
        return ids.sorted()
    }

    /// The pages `ids`: the open ones from `open` (their current lines), the others read from `source` (a page that
    /// cannot be read is left out; no file is moved or written). `stop`: the card is closed, the rest is not read.
    nonisolated static func read(ids: [String], open: [InkPage], source: any MediaPageSource, stop: CardReadStop? = nil) async -> [InkPage] {
        let openById = Dictionary(open.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
        let others = ids.filter { openById[$0] == nil }
        let read: [InkPage] = await Task.detached(priority: .userInitiated) {
            others.compactMap { id in stop?.isStopped == true ? nil : source.pageJSON(id).flatMap { try? InkPageCodec.decode($0) } }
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
    /// The picture and its size (pt).
    @State private var drawn: (image: UIImage, size: CGSize)?
    @State private var width: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // The picture's room is there from the start and the picture fades in: nothing below it moves when it comes.
            CardPictureRoom(bounds: group.bounds, large: large) {
                ZStack(alignment: .topLeading) {
                    Color.clear
                    if let drawn {
                        Image(uiImage: drawn.image).resizable().frame(width: drawn.size.width, height: drawn.size.height)
                            .transition(.opacity)
                    }
                }
                .animation(.easeOut(duration: Self.fade), value: drawn == nil)
            }
            .cardWidth($width)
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
        .cardMark(CardMark.ink(group.pageId))
        .contentShape(Rectangle())
        .modifier(CardSourceMenu(group: group, onShowSource: onShowSource))
        .task(id: TaskKey(group: group, width: width)) {
            guard width > 0 else { return }
            let group = group, scale = displayScale
            let size = CardPictureRoom.largest(width: width, large: large)
            let picture = await Task.detached(priority: .userInitiated) { CardInk.picture(group, maxSize: size, scale: scale) }.value
            if !Task.isCancelled { drawn = picture }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(group.source?.title ?? "")
        .accessibilityActions {
            if group.hasPage { Button(L.text("card.showSource")) { onShowSource(group.pageId) } }
        }
    }

    /// The picture's fade (s)【仮】; no motion, so reduced motion keeps it.
    private static let fade = 0.18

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

/// A width measured on the screen and kept for what is laid out with it (the margin, a group's picture).
enum CardWidth {
    /// In whole points, never wider than the place. The measured width carries the rounding of its place (342.0000000000019), another
    /// one at every layout; kept as it is, each layout would ask for the next and the card would never come to rest.
    static func whole(_ measured: CGFloat) -> CGFloat {
        guard measured.isFinite, measured > 0 else { return 0 }
        return (measured + 0.25).rounded(.down)
    }
}

extension View {
    /// Keeps this view's width in `width` (`CardWidth.whole`).
    func cardWidth(_ width: Binding<CGFloat>) -> some View {
        background(GeometryReader { proxy in
            let measured = CardWidth.whole(proxy.size.width)
            Color.clear.onAppear { width.wrappedValue = measured }
                .onChange(of: measured) { _, new in width.wrappedValue = new }
        })
    }
}

/// The room of a group's picture, known from its lines before it is drawn (the crop of the frozen snapshot,
/// `LassoGeometry.snapshotLayout`): as wide as the card, as tall as the picture, which stands at the left in its own size.
struct CardPictureRoom: Layout {
    /// What the lines cover (`CardInkGroup.bounds`).
    var bounds: CGRect?
    var large: Bool

    /// The largest picture in a card `width` pt wide: a square for 「このページ」, else 3:5.
    static func largest(width: CGFloat, large: Bool) -> CGSize {
        CGSize(width: width, height: large ? width : width * 0.6)
    }

    static func picture(of bounds: CGRect?, width: CGFloat, large: Bool) -> CGSize {
        guard let bounds, width.isFinite, width > 0,
              let size = LassoGeometry.snapshotLayout(bbox: bounds, maxSize: largest(width: width, large: large))?.size else {
            return CGSize(width: 0, height: 0)
        }
        return size
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : 480 } ?? 480
        return CGSize(width: width, height: Self.picture(of: bounds, width: width, large: large).height)
    }

    func placeSubviews(in rect: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let size = Self.picture(of: bounds, width: rect.width, large: large)
        for view in subviews { view.place(at: rect.origin, anchor: .topLeading, proposal: ProposedViewSize(size)) }
    }
}
