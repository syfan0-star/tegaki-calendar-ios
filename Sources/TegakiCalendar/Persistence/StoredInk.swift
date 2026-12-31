import InkModel
import SwiftUI

/// 1.9: whether this device holds a line of handwriting, for 「書いた手書きは残っています」. The page files are asked, not the
/// day index: that one lists days, and a line in a month's memo, in a week's free notes or on a year page has none.
enum StoredInk {
    /// Off the main actor; false when the calling task was cancelled (the next search answers then).
    static func isAnywhere(in store: InkPageStore) async -> Bool {
        let task = Task.detached(priority: .utility) { search(store) { Task.isCancelled } }
        return await withTaskCancellationHandler { await task.value } onCancel: { task.cancel() }
    }

    /// The pages one after the other, up to the first live line. `peek` only reads: no page file is moved or written.
    static func search(_ store: InkPageStore, isCancelled: () -> Bool = { false }) -> Bool {
        for pageId in store.allPageIds() {
            if isCancelled() { return false }
            if store.peek(pageId)?.strokeIds.isEmpty == false { return true }
        }
        return false
    }
}

/// Keeps `found` up to date while the app is read only (nobody else is told): searched when it turns so, after the changes of
/// the stored pages that `ReliefDayIndex` announces (one from iCloud, 「全て消す」), and when the purchase sheet opens or
/// closes: a line that came into a memo changes no day.
struct StoredInkWatch: ViewModifier {
    let store: InkPageStore
    let isOn: Bool
    let sheetIsUp: Bool
    @Binding var found: Bool
    @State private var changes = 0

    private struct Search: Equatable {
        var isOn: Bool
        var sheetIsUp: Bool
        var changes: Int
    }

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: ReliefDayIndex.didChange)) { _ in if isOn { changes += 1 } }
            .task(id: Search(isOn: isOn, sheetIsUp: sheetIsUp, changes: changes)) {
                guard isOn else { return }
                let answer = await StoredInk.isAnywhere(in: store)
                if !Task.isCancelled { found = answer }
            }
    }
}
