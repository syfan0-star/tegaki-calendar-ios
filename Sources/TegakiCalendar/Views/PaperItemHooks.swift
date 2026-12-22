import SwiftUI
import UIKit

// 1.7 (docs/R1_7_CONTRACT.md §2, §2.1): the seams between the screen and the items' controller (role G's core) and the
// items' views (role G's views: `PasteMenuButton`, `ItemHandlesView`, `LabelSheet`, `PDFPageChooser`, `ItemPreview`,
// `ItemAccessibility`). The screen wires each hook here once; the views half fills the hook's body (this file's hooks draw and
// present nothing until then) and reads the controller's published state and entry points.

/// Mirrors the item controller's state into the screen's (as `EventDragWatch`), so the canvas's selection box and ↶ follow it.
struct PaperItemWatch: View {
    @ObservedObject var controller: PaperItemDragController
    var onChange: (PaperItemDragController.Mirror) -> Void

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear { onChange(controller.mirror) }
            .onChange(of: controller.mirror) { onChange(controller.mirror) }
    }
}

// MARK: - 「貼る」 (§3.1 rows 2–6)

/// What 「貼る」 (`PasteMenuButton`, in the toolbar) does, from the environment (`\.itemPaste`, set by the screen).
@MainActor
struct PaperItemPasteActions {
    /// The tap on 「貼る」 before its menu: true when read only (the purchase is asked for, `.draw`) or on a year page (the toast
    /// is shown, §3.1 row 5) — then no menu.
    var refusesPaste: () -> Bool
    /// 「写真」: the picker's files (`PhotosPicker`'s `FileRepresentation`, copied by the view into a folder of its own;
    /// taken with `copy: false` and removed after), at most `PhotoImport.maxPerPick`.
    var photos: ([URL]) -> Void
    /// 「ファイル」: the one file of `fileImporter` (`[.pdf, .image]`, security scoped; copied here).
    var file: (URL) -> Void
    /// 「文字の札」: opens the label sheet for a new label (`PaperItemDragController.presentation` = `.label(_, item: nil)`).
    var newLabel: () -> Void
}

private struct PaperItemPasteKey: EnvironmentKey {
    static let defaultValue: PaperItemPasteActions? = nil
}

extension EnvironmentValues {
    /// 1.7: the screen's 「貼る」 (nil outside the screen: the button is not shown).
    var itemPaste: PaperItemPasteActions? {
        get { self[PaperItemPasteKey.self] }
        set { self[PaperItemPasteKey.self] = newValue }
    }
}

// MARK: - Over the canvas

/// The items' layer over the canvas (the canvas's frame, top left): the four handles (`ItemHandlesView`), the ring of the
/// selection, the raised copy while `controller.lifted`, and the long-press menu (`controller.menu`). Reads
/// `controller.selection`, `controller.menu`, `controller.geometry` (paper → screen); calls `controller.resize(_:phase:screen:)`,
/// `controller.pencilTouchedHandle()`, `controller.choose(_:)`, `controller.dismissMenu()`. The views half fills it.
struct PaperItemOverlayHook: View {
    @ObservedObject var controller: PaperItemDragController

    var body: some View {
        Color.clear
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// The sheets of the items (`controller.presentation`): `.preview` → `ItemPreview`, `.label` → `LabelSheet` (its 「貼る」 →
/// `controller.pasteLabel(_:)`, its 「完了」 → `controller.editLabel(pageId:item:draft:)`), `.pages` → `PDFPageChooser`
/// (`controller.choosePage(_:pageId:item:)`); closing → `controller.dismissPresentation()`. The views half fills it.
struct PaperItemSheetsHook: ViewModifier {
    @ObservedObject var controller: PaperItemDragController

    func body(content: Content) -> some View {
        content
    }
}

// MARK: - VoiceOver (§3.13)

/// The items' VoiceOver: their entries of the canvas's `eventSpoken` (ids `ItemHit.eventIdPrefix` + the item's id, RI-18)
/// and their elements (`makeEventElements` gives those ids here). The views half (`ItemAccessibility`) fills both.
@MainActor
enum PaperItemAccessibilityHook {
    /// The spoken entries of the items on the canvas's paper (`placed`, bottom first). Read only: 「開く」 alone.
    static func spokenItems(_ placed: [ItemHit.Placed], readOnly: Bool) -> [EventSpokenItem] {
        []
    }

    /// The elements of the items' entries (`items`: the canvas's `eventSpoken` entries whose id is an item's), every action
    /// through `controller`.
    static func elements(_ items: [EventSpokenItem], zoom: CGFloat, container: UIView,
                         controller: PaperItemDragController) -> [UIAccessibilityElement] {
        []
    }
}
