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
/// picture), cropped to its lines, a tall empty stretch between them folded (`CardPictureLayout`); it is read only (the lines are
/// changed on their own page).
struct CardInkGroup: Equatable, Identifiable, Sendable {
    let pageId: String
    let source: CardSource?
    /// The group's live lines.
    let strokes: [InkStroke]
    /// What the lines cover where they are drawn (`cells`), from the top, cut where a tall stretch of the page is empty
    /// (`CardPictureLayout.strips`); none when no line has a point. The picture's room in the card.
    let strips: [CGRect]

    init(pageId: String, source: CardSource?, strokes: [InkStroke]) {
        self.pageId = pageId
        self.source = source
        self.strokes = strokes
        let cells = Self.cells(of: strokes, on: pageId)
        strips = CardPictureLayout.strips(strokes.compactMap { s in cells[s.cell].flatMap { s.paperBounds(cellOrigin: $0.origin) } })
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

    /// The group's lines as `CardPictureLayout` places them in a card `width` pt wide, drawn by the frozen `InkSnapshot` at the
    /// window's `scale` on a clear ground (the card puts its paper under it), a fine dashed line where the page is folded. nil when
    /// nothing can be drawn. PencilKit draws it off the main actor too.
    static func picture(_ group: CardInkGroup, width: CGFloat, large: Bool, scale: CGFloat) -> (image: UIImage, size: CGSize)? {
        guard let layout = CardPictureLayout.make(group.strips, width: width, large: large) else { return nil }
        let cells = group.cells
        func strip(_ rect: CGRect) -> UIImage? {
            let lines = group.strokes.filter { s in
                cells[s.cell].flatMap { s.paperBounds(cellOrigin: $0.origin) }.map(rect.intersects) ?? false
            }
            return InkSnapshot.image(strokes: lines, cells: cells, bounds: rect, zoom: layout.zoom, scale: scale)
        }
        if layout.strips.count == 1 { return strip(layout.strips[0]).map { ($0, layout.size) } }
        let pictures = layout.strips.map(strip)
        guard pictures.contains(where: { $0 != nil }) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale.isFinite && scale > 0 ? scale : 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: layout.size, format: format).image { context in
            var y: CGFloat = 0
            for (rect, picture) in zip(layout.strips, pictures) {
                let height = rect.height * layout.zoom
                picture?.draw(in: CGRect(x: 0, y: y, width: rect.width * layout.zoom, height: height))
                y += height
                guard rect != layout.strips.last else { break }
                let ctx = context.cgContext
                ctx.setStrokeColor(ReliefInk.lineStrong.cgColor)
                ctx.setLineWidth(1 / format.scale)
                ctx.setLineDash(phase: 0, lengths: [3, 3])
                ctx.move(to: CGPoint(x: 0, y: y))
                ctx.addLine(to: CGPoint(x: layout.size.width, y: y))
                ctx.strokePath()
            }
        }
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
    /// cannot be read, or that names another page inside, is left out; no file is moved or written). `stop`: the card is closed, the rest is not read.
    nonisolated static func read(ids: [String], open: [InkPage], source: any MediaPageSource, stop: CardReadStop? = nil) async -> [InkPage] {
        let openById = Dictionary(open.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
        let others = ids.filter { openById[$0] == nil }
        let read: [InkPage] = await Task.detached(priority: .userInitiated) {
            others.compactMap { id in
                guard stop?.isStopped != true, let page = source.pageJSON(id).flatMap({ try? InkPageCodec.decode($0) }), page.pageId == id else { return nil }
                return page
            }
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
            CardPictureRoom(strips: group.strips, large: large) {
                ZStack(alignment: .topLeading) {
                    CardLook.face
                    if let drawn {
                        Image(uiImage: drawn.image).resizable().frame(width: drawn.size.width, height: drawn.size.height)
                            .transition(.opacity)
                    }
                }
                .animation(.easeOut(duration: Self.fade), value: drawn == nil)
                .clipShape(RoundedRectangle(cornerRadius: CardLook.smallCorner, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: CardLook.smallCorner, style: .continuous).strokeBorder(CardLook.line, lineWidth: CardLook.edge))
            }
            .cardWidth($width)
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
            let group = group, scale = displayScale, width = width, large = large
            let picture = await Task.detached(priority: .userInitiated) {
                CardInk.picture(group, width: width, large: large, scale: scale)
            }.value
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

/// Where a group's lines stand on the card (pure): the strips of the page that are shown, one under the other at one zoom. The crop is
/// the frozen snapshot's (`LassoGeometry.snapshotLayout`: the lines' bounds and 12 lu around them), but a few words written on a week
/// are never blown up to the card's width, and lines at 0:00 and at 10:00 are not shown with ten empty hours between them.
struct CardPictureLayout: Equatable {
    /// The shown parts of the page (lu), from the top, all of one width.
    var strips: [CGRect]
    /// Points per lu.
    var zoom: CGFloat
    /// The whole picture (pt).
    var size: CGSize

    /// The largest zoom【仮】: about what one writes at; 「このページ」 (a small cell, too small to read on its page) a little more.
    static func maxZoom(large: Bool) -> CGFloat { large ? 3 : 2 }
    /// An empty stretch of the page taller than this (lu) is folded【仮】: a little more than one hour of a week.
    static let foldAbove: CGFloat = 96

    /// The largest picture in a card `width` pt wide: a square for 「このページ」 and for a folded page, else 3:5.
    static func largest(width: CGFloat, square: Bool) -> CGSize {
        CGSize(width: width, height: square ? width : width * 0.6)
    }

    /// `lines` (the bounds of each) from the top, cut at every empty stretch taller than `foldAbove`; each part as wide as all of them,
    /// so what stood under what on the page still does.
    static func strips(_ lines: [CGRect]) -> [CGRect] {
        guard let all = LassoGeometry.union(lines) else { return [] }
        var parts: [(top: CGFloat, bottom: CGFloat)] = []
        for line in lines.sorted(by: { $0.minY < $1.minY }) {
            if let last = parts.last, line.minY - last.bottom <= foldAbove {
                parts[parts.count - 1].bottom = max(last.bottom, line.maxY)
            } else {
                parts.append((line.minY, line.maxY))
            }
        }
        return parts.map { CGRect(x: all.minX, y: $0.top, width: all.width, height: $0.bottom - $0.top) }
    }

    /// nil when nothing can be shown.
    static func make(_ strips: [CGRect], width: CGFloat, large: Bool) -> CardPictureLayout? {
        guard width.isFinite, width > 0, let first = strips.first else { return nil }
        let most = largest(width: width, square: large || strips.count > 1), cap = maxZoom(large: large)
        if strips.count == 1 {
            return LassoGeometry.snapshotLayout(bbox: first, maxSize: most, maxZoom: cap)
                .map { CardPictureLayout(strips: [$0.rect], zoom: $0.zoom, size: $0.size) }
        }
        let pad = LassoGeometry.snapshotPadding
        let shown = strips.map { $0.insetBy(dx: -pad, dy: -pad) }
        let tall = shown.reduce(0) { $0 + $1.height }
        let zoom = min(most.width / shown[0].width, most.height / tall, cap)
        guard zoom.isFinite, zoom > 0 else { return nil }
        return CardPictureLayout(strips: shown, zoom: zoom,
                                 size: CGSize(width: max(1, (shown[0].width * zoom).rounded()), height: max(1, (tall * zoom).rounded())))
    }
}

/// The room of a group's picture, known from its lines before it is drawn: as wide as the card, as tall as the picture, which stands at
/// the left in its own size (`CardPictureLayout`).
struct CardPictureRoom: Layout {
    /// What the lines cover (`CardInkGroup.strips`).
    var strips: [CGRect]
    var large: Bool

    static func picture(of strips: [CGRect], width: CGFloat, large: Bool) -> CGSize {
        CardPictureLayout.make(strips, width: width, large: large)?.size ?? .zero
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : 480 } ?? 480
        return CGSize(width: width, height: Self.picture(of: strips, width: width, large: large).height)
    }

    func placeSubviews(in rect: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let size = Self.picture(of: strips, width: rect.width, large: large)
        for view in subviews { view.place(at: rect.origin, anchor: .topLeading, proposal: ProposedViewSize(size)) }
    }
}
