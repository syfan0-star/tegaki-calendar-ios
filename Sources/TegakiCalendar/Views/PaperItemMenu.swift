import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.1 row 14, §1.6 10): one entry of an item's long-press menu.
enum PaperItemMenuAction: Equatable, Hashable, Sendable {
    /// 「開く」: the big view of a photo or a PDF, the sheet of a label (never stopped by read only, §3.14).
    case open
    /// 「表示するページ」: a PDF's page chooser (`.moveSelection` while read only).
    case pages
    /// 「削除」: no question first (「取り消す」 or ↶ brings it back; `.deleteSelection` while read only).
    case delete
    /// The door a later version adds through (1.8's 「この日の中身」): an id of its own and its title (already in the person's
    /// language: the caller's `L.text` with a literal key, so the strings lint sees the key). 1.7 makes none.
    case extra(id: String, title: String)

    /// The title in the person's language (§7.1 `item.menu.*`; literal keys for the strings lint, L-8).
    var title: String {
        switch self {
        case .open: return L.text("item.menu.open")
        case .pages: return L.text("item.menu.pages")
        case .delete: return L.text("item.menu.delete")
        case .extra(_, let title): return title
        }
    }

    /// The gate read only puts on it (§3.14: the frozen `GatedAction`'s cases, no new one); nil: never stopped.
    var gate: GatedAction? {
        switch self {
        case .open, .extra: return nil
        case .pages: return .moveSelection
        case .delete: return .deleteSelection
        }
    }

    /// Drawn in red (「削除」).
    var isDestructive: Bool { self == .delete }

    /// The accessibility identifier (§7.1: not translated).
    var identifier: String {
        switch self {
        case .open: return "item.menu.open"
        case .pages: return "item.menu.pages"
        case .delete: return "item.menu.delete"
        case .extra(let id, _): return "item.menu." + id
        }
    }
}

/// 1.7 (docs/R1_7_CONTRACT.md §2.1): the items' long-press menu. 1.8 adds 「この日の中身」 through `extras` (1.7 passes none);
/// the tests read the entries with `contains`, never their count.
enum PaperItemMenu {
    /// 開く・表示するページ（pdf）・削除 ＋ extras.
    static func actions(kind: PaperItemKind, extras: [PaperItemMenuAction] = []) -> [PaperItemMenuAction] {
        var out: [PaperItemMenuAction] = [.open]
        if kind == .pdf { out.append(.pages) }
        out.append(.delete)
        return out + extras
    }
}
