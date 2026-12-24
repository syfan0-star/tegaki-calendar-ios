import InkModel
import Layout
import SwiftUI
import UIKit

/// 1.8 (docs/R1_8_CONTRACT.md §3.8, 0r-16; role D): the photos, documents and text labels of a card, shown the 1.7 way.
///
/// `CardItems` is the pure part (the tests read it): which items a card collects, in which order, and whether a source
/// chip is shown. The day card takes the items whose `day` is the day from the month, week and day pages (the year page
/// has no items); the event card takes those of the week and day pages that lie on the event's box (at least 30% of the
/// item's area on the box, or the item's centre inside the box widened by 8 lu). Events and items are never linked by id
/// (0p-9). `CardItemsSection` is the view; it never moves or deletes an item (the long-press menu 「紙の上で見る」 closes
/// the card and goes to the item on the paper).
struct CardItem: Equatable, Identifiable {
    var item: PaperItem
    var pageId: String
    /// The source chip, set only when the card's items come from more than one page.
    var source: CardSource?

    var id: String { pageId + "|" + item.id }
}

/// Where a card's handwriting or item came from (the source chips, §3.6).
enum CardSource: Int, Equatable, CaseIterable {
    case year, month, week, day, band, margin

    /// The chip of a page id (nil for a page id of no known form).
    init?(pageId: String) {
        guard let place = InkGather.place(of: pageId) else { return nil }
        switch place {
        case .year: self = .year
        case .month: self = .month
        case .weekColumn: self = .week
        case .day: self = .day
        case .bandWeek, .bandDay: self = .band
        case .dayCard, .eventCard: self = .margin
        }
    }

    var title: String {
        switch self {
        case .year: return L.text("card.source.year")
        case .month: return L.text("card.source.month")
        case .week: return L.text("card.source.week")
        case .day: return L.text("card.source.day")
        case .band: return L.text("card.source.band")
        case .margin: return L.text("card.source.margin")
        }
    }
}

enum CardItems {
    /// An item is on the box when at least this share of its area lies on the box (§3.8).
    static let overlapShare: CGFloat = 0.3
    /// …or when its centre is inside the box widened by this much on every side (lu).
    static let widen: CGFloat = 8

    /// Is the item whose paper rect is `itemRect` on the event box `box` (§3.8)? The edges belong to it.
    static func isNear(itemRect: CGRect, box: CGRect) -> Bool {
        guard itemRect.width > 0, itemRect.height > 0, box.width >= 0, box.height >= 0 else { return false }
        let overlap = itemRect.intersection(box)
        if !overlap.isNull, overlap.width * overlap.height >= overlapShare * itemRect.width * itemRect.height { return true }
        let wide = box.insetBy(dx: -widen, dy: -widen)
        let centre = CGPoint(x: itemRect.midX, y: itemRect.midY)
        return centre.x >= wide.minX && centre.x <= wide.maxX && centre.y >= wide.minY && centre.y <= wide.maxY
    }

    /// The day card's items: those of `pages` whose `day` is `day`, from the month, week and day pages of the current week
    /// form (the year page has none; the bands and the margins hold no items), in the order of the paper.
    static func forDay(_ day: DayKey, pages: [InkPage], weekStart: WeekStart) -> [CardItem] {
        let ymd = day.description
        var out: [CardItem] = []
        for page in pages where InkGather.isCurrentForm(pageId: page.pageId, weekStart: weekStart) {
            guard let place = InkGather.place(of: page.pageId), [.month, .weekColumn, .day].contains(place) else { continue }
            for item in PaperItems.items(in: page) where item.day == ymd {
                out.append(CardItem(item: item, pageId: page.pageId, source: nil))
            }
        }
        return ordered(out)
    }

    /// The event card's items: on each of `pages` (the week page of the current form and the day page, with their layouts),
    /// the items on the event's box there (`isNear`), in the order of the paper.
    static func forEvent(_ eventId: String, pages: [(page: InkPage, layout: ReliefNearPage)]) -> [CardItem] {
        var out: [CardItem] = []
        for (page, near) in pages {
            let layout = near.layout
            let boxes = Self.boxes(of: near).filter { $0.eventId == eventId }
            guard !boxes.isEmpty else { continue }
            for item in PaperItems.items(in: page) {
                guard let rect = PaperItems.paperRect(of: item, layout: layout),
                      boxes.contains(where: { isNear(itemRect: rect, box: $0.frame) }) else { continue }
                out.append(CardItem(item: item, pageId: page.pageId, source: nil))
            }
        }
        return ordered(out)
    }

    private static func boxes(of page: ReliefNearPage) -> [TimedEventBox] {
        switch page {
        case .week(let layout): return layout.timedBoxes
        case .day(let layout): return layout.timedBoxes
        }
    }

    /// The order of the paper: by page (month, week, day; then page id), then top to bottom and left to right on it. A
    /// source chip on each item when they come from more than one page.
    static func ordered(_ items: [CardItem]) -> [CardItem] {
        func rank(_ pageId: String) -> Int { InkGather.place(of: pageId)?.rawValue ?? Int.max }
        var out = items.sorted { a, b in
            if a.pageId != b.pageId {
                let ra = rank(a.pageId), rb = rank(b.pageId)
                return ra != rb ? ra < rb : a.pageId < b.pageId
            }
            if a.item.rect.minY != b.item.rect.minY { return a.item.rect.minY < b.item.rect.minY }
            if a.item.rect.minX != b.item.rect.minX { return a.item.rect.minX < b.item.rect.minX }
            return a.item.id < b.item.id
        }
        if Set(out.map(\.pageId)).count > 1 {
            for i in out.indices { out[i].source = CardSource(pageId: out[i].pageId) }
        }
        return out
    }

    /// The photos, the documents and the labels, each in the given order.
    static func split(_ items: [CardItem]) -> (photos: [CardItem], documents: [CardItem], labels: [CardItem]) {
        (items.filter { $0.item.kind == .photo }, items.filter { $0.item.kind == .pdf }, items.filter { $0.item.kind == .text })
    }

    /// The tilt of the n-th label tile (±0.8°, by turns).
    static func tilt(_ index: Int) -> Double {
        index.isMultiple(of: 2) ? -0.8 : 0.8
    }

    /// Whether an item's picture has not arrived on this device (the frame and 「まだ届いていません」; a press fetches it).
    @MainActor
    static func notArrived(_ item: CardItem, source: (any PaperItemImageSource)?) -> Bool {
        guard let sha = item.item.img, let source else { return false }
        return source.status(sha: sha) == .notArrived
    }

    /// Whether `note` (`PaperItemImages.didArrive`) is about the picture `sha`; one without a sha is about any.
    static func arrived(_ note: Notification, sha: String?) -> Bool {
        guard let sha else { return false }
        guard let came = note.userInfo?[PaperItemImages.shaKey] as? String else { return true }
        return came == sha
    }

    /// Photo columns: 2 on iPhone, 3 on iPad.
    static func columns(regular: Bool) -> Int {
        regular ? 3 : 2
    }
}

// MARK: - The view

/// What the items section asks its host to do.
struct CardItemActions {
    /// Open the item in the big view (Quick Look: a photo, every page of a PDF).
    var open: (CardItem) -> Void = { _ in }
    /// Fetch an item that has not arrived (1.7's `MediaSync`).
    var fetch: (CardItem) -> Void = { _ in }
    /// Open the 1.7 label sheet (through the page's session when it is open, else the save path).
    var editLabel: (CardItem) -> Void = { _ in }
    /// Close the card and go to the item on the paper (it shines once).
    var showOnPaper: (CardItem) -> Void = { _ in }
}

/// The photos (a grid), the documents (rows) and the labels (sticky tiles), each 10 pt under its title; nothing when empty.
struct CardItemsSection: View {
    var items: [CardItem]
    var imageSource: (any PaperItemImageSource)?
    var actions: CardItemActions

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        let parts = CardItems.split(items)
        VStack(alignment: .leading, spacing: 20) {
            if !parts.photos.isEmpty {
                section(L.text("card.section.photos")) {
                    let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: CardItems.columns(regular: sizeClass == .regular))
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(parts.photos) { item in
                            CardPhotoTile(item: item, imageSource: imageSource, actions: actions)
                        }
                    }
                }
            }
            if !parts.documents.isEmpty {
                section(L.text("card.section.documents")) {
                    VStack(spacing: 8) {
                        ForEach(parts.documents) { item in
                            CardDocumentRow(item: item, imageSource: imageSource, actions: actions)
                        }
                    }
                }
            }
            if !parts.labels.isEmpty {
                section(L.text("card.section.labels")) {
                    let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                        ForEach(Array(parts.labels.enumerated()), id: \.element.id) { index, item in
                            CardLabelTile(item: item, tilt: CardItems.tilt(index), actions: actions)
                        }
                    }
                }
            }
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            CardSectionTitle(text: title)
            content()
        }
    }
}

/// A section's title inside a card.
struct CardSectionTitle: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(.primary)
            .accessibilityAddTraits(.isHeader)
            .cardHeading("section-" + text, title: text)
    }
}

/// A small source chip (「月のページ」…).
struct CardSourceChip: View {
    var source: CardSource

    var body: some View {
        Text(source.title)
            .font(.caption2.weight(.medium))
            .foregroundStyle(CardLook.ink2)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .cardChip(Capsule())
    }
}

/// The long-press menu of an item: 「紙の上で見る」 only (no move, no delete inside the card).
private struct CardItemMenu: ViewModifier {
    var item: CardItem
    var actions: CardItemActions

    func body(content: Content) -> some View {
        content.contextMenu {
            Button {
                actions.showOnPaper(item)
            } label: {
                Label(L.text("card.showOnPaper"), systemImage: "doc.text.magnifyingglass")
            }
        }
    }
}

/// The picture of an item's `img`, loaded behind (the thumbnail; never the body over the network here).
private struct CardItemPicture: View {
    var sha: String?
    var imageSource: (any PaperItemImageSource)?
    var pixels: CGFloat
    /// Moves on when this picture arrived (it was fetched, or iCloud brought it): it is read again.
    var arrival: Int

    @State private var image: CGImage?

    var body: some View {
        ZStack {
            Rectangle().fill(Color(PaperItemStyle.frame))
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            }
        }
        .clipped()
        .task(id: LoadKey(sha: sha, arrival: arrival)) {
            guard let sha, let imageSource else { return }
            image = imageSource.image(sha: sha, pixels: pixels)
            if image == nil { image = await imageSource.loadImage(sha: sha, pixels: pixels, fetchBody: false) }
        }
    }

    private struct LoadKey: Equatable {
        var sha: String?
        var arrival: Int
    }
}

/// A tile hears that its picture came to this device (`PaperItemImages.didArrive`, §3.8): 「まだ届いていません」 goes and the picture is
/// read again while the card shows.
private struct CardItemArrival: ViewModifier {
    var sha: String?
    @Binding var arrival: Int

    func body(content: Content) -> some View {
        content.onReceive(NotificationCenter.default.publisher(for: PaperItemImages.didArrive)) { note in
            if CardItems.arrived(note, sha: sha) { arrival += 1 }
        }
    }
}

private struct CardPhotoTile: View {
    var item: CardItem
    var imageSource: (any PaperItemImageSource)?
    var actions: CardItemActions
    @State private var arrival = 0

    var body: some View {
        let missing = CardItems.notArrived(item, source: imageSource)
        Button {
            missing ? actions.fetch(item) : actions.open(item)
        } label: {
            // The square is the tile's; the picture fills it and is cut (its own shape never moves the tile).
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay { CardItemPicture(sha: item.item.img, imageSource: imageSource, pixels: 600, arrival: arrival) }
                .overlay(alignment: .bottomLeading) {
                    if missing {
                        Text(L.text("item.notArrived"))
                            .font(.caption2)
                            .foregroundStyle(CardLook.ink2)
                            .padding(6)
                    } else if let source = item.source {
                        CardSourceChip(source: source).padding(6)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L.text("spoken.item.photo"))
        .modifier(CardItemMenu(item: item, actions: actions))
        .modifier(CardItemArrival(sha: item.item.img, arrival: $arrival))
    }
}

private struct CardDocumentRow: View {
    var item: CardItem
    var imageSource: (any PaperItemImageSource)?
    var actions: CardItemActions
    @State private var arrival = 0

    var body: some View {
        let missing = CardItems.notArrived(item, source: imageSource)
        CardPair(spacing: 12) {
            CardItemPicture(sha: item.item.img, imageSource: imageSource, pixels: 200, arrival: arrival)
                .frame(width: 44, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(item.item.name ?? "")
                    .font(.body)
                    .lineLimit(2)
                if missing {
                    Text(L.text("item.notArrived")).font(.caption).foregroundStyle(CardLook.ink2)
                } else if let pages = item.item.pages {
                    Text(L.format("pdf.pages.page", L.count(pages))).font(.caption).foregroundStyle(CardLook.ink2)
                }
                if let source = item.source { CardSourceChip(source: source) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(L.text("item.menu.open")) {
                missing ? actions.fetch(item) : actions.open(item)
            }
            .cardButton()
        }
        .contentShape(Rectangle())
        .onTapGesture { missing ? actions.fetch(item) : actions.open(item) }
        .modifier(CardItemMenu(item: item, actions: actions))
        .modifier(CardItemArrival(sha: item.item.img, arrival: $arrival))
    }
}

private struct CardLabelTile: View {
    var item: CardItem
    var tilt: Double
    var actions: CardItemActions

    var body: some View {
        Button {
            actions.editLabel(item)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.item.text ?? "")
                    .font(.body)
                    .foregroundStyle(Color(PaperItemStyle.labelText))
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let source = item.source { CardSourceChip(source: source) }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Color(PaperItemStyle.face(item.item.labelColor)))
                    .shadow(color: Color(PaperItemStyle.shadowColor).opacity(0.25), radius: 2, y: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .stroke(Color(PaperItemStyle.edge(item.item.labelColor)), lineWidth: 1)
            )
            .rotationEffect(.degrees(tilt))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(L.format("spoken.item.label", item.item.text ?? ""))
        .modifier(CardItemMenu(item: item, actions: actions))
    }
}
