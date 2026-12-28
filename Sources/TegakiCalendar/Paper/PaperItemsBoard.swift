import Foundation
import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.5, §3.10, 0q-53; §1.6 6 and 10): the items (photos, PDFs, text labels) of the pages
/// the screen has open, by page id — what the paper draws (`PaperView` reads it by each page's `layout.pageId` when it
/// draws). The paper's decoration travels here and not in the paper's content types: the joined window's pages are made from
/// the layouts alone by the frozen canvas (`PaperSpan.window(for:focus:)`), so an item in the content would not reach them.
///
/// Nothing here is stored, synced or exported: the screen puts a page's items here whenever its session read a page, changed
/// its items or received it (`set(page:)`), and the board can be made again from the pages at any time. Every change posts
/// `didChange` with the page ids it touched, so a paper redraws only for its own pages. 1.8's slabs and cards read the same
/// board.
@MainActor
final class PaperItemsBoard {
    /// The board of the screen (the paper's default, `PaperView.itemsBoard`).
    static let shared = PaperItemsBoard()

    /// Posted (object: the board) after a change of at least one page; `userInfo[pageIdsKey]` is the `Set<String>` of the
    /// page ids whose items changed.
    static let didChange = Notification.Name("PaperItemsBoard.didChange")
    /// The key of `didChange`'s page ids.
    static let pageIdsKey = "pageIds"

    private var byPage: [String: [PaperItem]] = [:]

    /// A board of its own (the tests and the page's PDF; the screen uses `shared`).
    init() {}

    /// The items of the page `pageId`, bottom first (`PaperItems.drawsBefore`); empty when the board has none.
    func items(pageId: String) -> [PaperItem] {
        byPage[pageId] ?? []
    }

    /// The page ids that hold at least one item.
    var pageIds: Set<String> {
        Set(byPage.keys)
    }

    /// Puts `items` as the page's items (kept bottom first). Nothing is posted when they are the ones the board holds already
    /// (the same items in any order); an empty list takes the page off the board.
    func set(pageId: String, items: [PaperItem]) {
        let sorted = items.sorted(by: PaperItems.drawsBefore)
        guard (byPage[pageId] ?? []) != sorted else { return }
        byPage[pageId] = sorted.isEmpty ? nil : sorted
        NotificationCenter.default.post(name: Self.didChange, object: self, userInfo: [Self.pageIdsKey: Set([pageId])])
    }

    /// `set(pageId:items:)` with the live items of `page` (`PaperItems.items(in:)`: a malformed entry is left out).
    func set(page: InkPage) {
        set(pageId: page.pageId, items: PaperItems.items(in: page))
    }

    /// Empties the board (全て消す, the change of account): one `didChange` with every page id it held; nothing when empty.
    func removeAll() {
        let ids = pageIds
        guard !ids.isEmpty else { return }
        byPage = [:]
        NotificationCenter.default.post(name: Self.didChange, object: self, userInfo: [Self.pageIdsKey: ids])
    }
}
