import InkModel
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §3.13, §3.14, §5.4 ItemAccessibilityTests, §5.7 RI-18; 0q-29, 0q-30): VoiceOver's elements of
// the pasted items, through the canvas's one channel for the paper's elements. The frozen canvas makes elements only from
// `eventSpoken` and makes them again only when that list or the zoom changes (InkCanvasView.syncEventElements), and
// `EventSpokenAction` gets no case. So:
//
// - The screen puts the items into `eventSpoken` after the events (`merged(events:items:)`, or the events' list followed
//   by `spoken(_:readOnly:)` where the canvas's wiring appends them): one `EventSpokenItem` per item, whose id is
//   `item:<id>` (`spokenId`), whose rectangle is the item's on the paper, whose label is the
//   item's name, and whose actions carry what the canvas must notice: `[.open, .delete]` for an item that can change,
//   `[.open]` read only. A change of an item (a move, a new size, the words, the page shown — each a new id —, the body
//   arriving, read only beginning) changes that list, so the canvas makes its elements again.
// - The screen's `makeEventElements` hands the list (the whole, or only the `item:` entries) to `elements(...)`, which makes
//   an event's element as before (`EventAccessibility.elements`, `performEvent`) and an item's with its own name, value and
//   actions (`ItemSpokenElement`, `performItem`).
// - The names (§3.13): 「写真」, 「PDF、（名前）、3 ページ」, 「文字の札、（文の頭 100 字）」, and 「、まだ届いていません」
//   after them while the body (a photo's, a PDF's page picture) has not arrived. A PDF's value is the page it shows,
//   「2 ページ目を表示」 (UI test 6 reads it).
// - The order: after the events, by the place on the paper — top to bottom, left to right, the same top by `t` — within the
//   page's own order (`pageOrder`, the span's pages from the left).
// - The activation opens the item (a photo and a PDF: the big view; a label: its sheet). The actions: 「上へ動かす」
//   「下へ動かす」「左へ動かす」「右へ動かす」 (20 lu a time), 「大きくする」「小さくする」 (× 1.2, ÷ 1.2) and 「削除」
//   (through the confirmation, 1.5's E-1); read only, the activation only (§3.14).

/// One of an item's VoiceOver actions (§3.13), in the element's order.
enum ItemSpokenAction: String, CaseIterable, Sendable {
    case open, up, down, left, right, bigger, smaller, delete

    /// A move's step on the paper (lu): 20 lu a time; nil for the others.
    static let moveStep: Double = 20
    /// A size's step: × 1.2 bigger, ÷ 1.2 smaller (the screen keeps the ratio, a label's width only, 44 pt at least).
    static let scaleStep: Double = 1.2

    /// The move of `up` … `right` on the paper (lu); nil for the others.
    var offset: CGVector? {
        switch self {
        case .up: return CGVector(dx: 0, dy: -Self.moveStep)
        case .down: return CGVector(dx: 0, dy: Self.moveStep)
        case .left: return CGVector(dx: -Self.moveStep, dy: 0)
        case .right: return CGVector(dx: Self.moveStep, dy: 0)
        case .open, .bigger, .smaller, .delete: return nil
        }
    }

    /// The factor of `bigger` and `smaller`; nil for the others.
    var scale: Double? {
        switch self {
        case .bigger: return Self.scaleStep
        case .smaller: return 1 / Self.scaleStep
        case .open, .up, .down, .left, .right, .delete: return nil
        }
    }

    /// The operation the subscription gates (§3.14): a move and a new size are `.moveSelection`, 「削除」 is
    /// `.deleteSelection`; opening is not gated (nil).
    var gatedAction: GatedAction? {
        switch self {
        case .open: return nil
        case .up, .down, .left, .right, .bigger, .smaller: return .moveSelection
        case .delete: return .deleteSelection
        }
    }

    /// The custom action's name; nil for `open`, which is the activation.
    var name: String? {
        switch self {
        case .open: return nil
        case .up: return L.text("spoken.item.up")
        case .down: return L.text("spoken.item.down")
        case .left: return L.text("spoken.item.left")
        case .right: return L.text("spoken.item.right")
        case .bigger: return L.text("spoken.item.bigger")
        case .smaller: return L.text("spoken.item.smaller")
        case .delete: return L.text("spoken.item.delete")
        }
    }
}

/// An item as the screen hands it to VoiceOver.
struct ItemSpokenEntry: Equatable, Sendable {
    var item: PaperItem
    /// The item's rectangle on the paper (lu, the canvas's paper: `PaperItems.paperRect` on its page, moved by the page's
    /// place in the span).
    var paperRect: CGRect
    /// The body this device needs to draw it is here (a photo's or a PDF's page picture; a label always is).
    var arrived: Bool
    /// The item's page in the span's order from the left (0 when the paper is one page).
    var pageOrder: Int = 0
}

/// VoiceOver's names, items and elements of the pasted items (§3.13; the decisions are at the top of this file).
enum ItemAccessibility {
    /// The prefix of an item's id in `eventSpoken` (an event's id never begins with it).
    static let spokenPrefix = "item:"
    /// The words of a label's name: its first 100 characters.
    static let labelWords = 100
    /// The UI tests' handle of an item's element (§7.1: `item.<id>`).
    static func identifier(_ itemId: String) -> String { "item.\(itemId)" }

    /// `item:<id>`.
    static func spokenId(_ itemId: String) -> String {
        spokenPrefix + itemId
    }

    /// The item's id of a spoken id; nil for an event's.
    static func itemId(spokenId: String) -> String? {
        spokenId.hasPrefix(spokenPrefix) ? String(spokenId.dropFirst(spokenPrefix.count)) : nil
    }

    // MARK: Names

    /// The item's name (§3.13): 「写真」, 「PDF、（名前）、3 ページ」, 「文字の札、（文の頭 100 字）」; with 「、まだ届いていません」
    /// after it while its body has not arrived (a label always has).
    static func label(_ item: PaperItem, arrived: Bool) -> String {
        let name: String
        switch item.kind {
        case .photo:
            name = L.text("spoken.item.photo")
        case .pdf:
            let pages = max(1, item.pages ?? 1)
            let title = (item.name?.isEmpty == false ? item.name : nil) ?? "PDF"
            name = L.plural("spoken.item.pdf", count: pages, title, L.count(pages))
        case .text:
            name = L.format("spoken.item.label", labelHead(item.text ?? ""))
        }
        guard !arrived, item.kind != .text else { return name }
        return name + L.text("spoken.item.notArrived")
    }

    /// The first 100 characters of a label's words, a line break read as a space, without spaces at both ends.
    static func labelHead(_ text: String) -> String {
        let flat = text.components(separatedBy: .newlines).joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)
        return flat.count > labelWords ? String(flat.prefix(labelWords)) : flat
    }

    /// A PDF's value: the page it shows, 「2 ページ目を表示」; nil for a photo and a label.
    static func value(_ item: PaperItem) -> String? {
        guard item.kind == .pdf else { return nil }
        return L.format("spoken.item.pdfPage", L.count(max(1, item.page ?? 1)))
    }

    /// The actions of an item: all seven and the activation; read only (§3.14) the activation alone.
    static func actions(readOnly: Bool) -> [ItemSpokenAction] {
        readOnly ? [.open] : ItemSpokenAction.allCases
    }

    // MARK: Into the canvas's list

    /// The items in VoiceOver's order: by page, then top to bottom, left to right, the same top by `t` (then by id, so the
    /// order never depends on the input's).
    static func ordered(_ entries: [ItemSpokenEntry]) -> [ItemSpokenEntry] {
        entries.sorted { a, b in
            if a.pageOrder != b.pageOrder { return a.pageOrder < b.pageOrder }
            if a.paperRect.minY != b.paperRect.minY { return a.paperRect.minY < b.paperRect.minY }
            if a.paperRect.minX != b.paperRect.minX { return a.paperRect.minX < b.paperRect.minX }
            if a.item.t != b.item.t { return a.item.t < b.item.t }
            return a.item.id < b.item.id
        }
    }

    /// The items as the canvas's `EventSpokenItem`s, in their order: `item:<id>`, the rectangle, the name, and
    /// `[.open, .delete]` (can change) or `[.open]` (read only) as the canvas's signal of what VoiceOver may do.
    static func spoken(_ entries: [ItemSpokenEntry], readOnly: Bool) -> [EventSpokenItem] {
        ordered(entries).map { entry in
            EventSpokenItem(eventId: spokenId(entry.item.id), paperRect: entry.paperRect,
                            label: label(entry.item, arrived: entry.arrived),
                            actions: readOnly ? [.open] : [.open, .delete])
        }
    }

    /// The canvas's whole list: the events' first (their own order), then the items' (RI-18: the screen passes this).
    static func merged(events: [EventSpokenItem], items: [ItemSpokenEntry], readOnly: Bool) -> [EventSpokenItem] {
        events + spoken(items, readOnly: readOnly)
    }

    /// The PDFs' values by spoken id (`elements` reads them: a value is not in `EventSpokenItem`).
    static func values(_ entries: [ItemSpokenEntry]) -> [String: String] {
        var out: [String: String] = [:]
        for entry in entries {
            if let value = value(entry.item) { out[spokenId(entry.item.id)] = value }
        }
        return out
    }

    // MARK: Elements

    /// The elements of the canvas's list: an event's as before (`EventAccessibility.elements`, `performEvent`), an item's
    /// (`item:<id>`) an `ItemSpokenElement` whose actions call `performItem(itemId, action)` once. In the list's order.
    @MainActor
    static func elements(_ spoken: [EventSpokenItem], zoom: CGFloat, container: UIView, values: [String: String] = [:],
                         openName: String? = nil, performEvent: @escaping (String, EventSpokenAction) -> Bool,
                         performItem: @escaping (String, ItemSpokenAction) -> Bool) -> [UIAccessibilityElement] {
        spoken.map { entry in
            if let itemId = itemId(spokenId: entry.eventId) {
                return ItemSpokenElement(item: entry, itemId: itemId, zoom: zoom, container: container,
                                         value: values[entry.eventId], perform: performItem)
            }
            return EventAccessibility.elements([entry], zoom: zoom, container: container, openName: openName,
                                               perform: performEvent)[0]
        }
    }
}

/// One item's VoiceOver element on the canvas: its name and value, its frame (the paper rectangle × the zoom, so it follows
/// the scroll), the activation (open) and, unless read only, the seven custom actions.
final class ItemSpokenElement: UIAccessibilityElement {
    let itemId: String
    let actions: [ItemSpokenAction]
    private let perform: (String, ItemSpokenAction) -> Bool

    init(item: EventSpokenItem, itemId: String, zoom: CGFloat, container: UIView, value: String?,
         perform: @escaping (String, ItemSpokenAction) -> Bool) {
        self.itemId = itemId
        actions = ItemAccessibility.actions(readOnly: !item.actions.contains(.delete))
        self.perform = perform
        super.init(accessibilityContainer: container)
        isAccessibilityElement = true
        accessibilityLabel = item.label
        accessibilityValue = value
        accessibilityIdentifier = ItemAccessibility.identifier(itemId)
        accessibilityFrameInContainerSpace = EventAccessibility.frame(of: item.paperRect, zoom: zoom)
        accessibilityTraits = .button
        let id = itemId
        accessibilityCustomActions = actions.compactMap { action in
            guard let name = action.name else { return nil }
            return UIAccessibilityCustomAction(name: name) { _ in perform(id, action) }
        }
    }

    /// VoiceOver's double tap opens the item; it answers true either way, so VoiceOver never taps the paper in its place.
    override func accessibilityActivate() -> Bool {
        _ = perform(itemId, .open)
        return true
    }
}
