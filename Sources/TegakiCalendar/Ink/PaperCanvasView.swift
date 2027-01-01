import PencilKit
import UIKit

/// 1.9: the canvas all handwriting of the app is on: the paper's, the all-day band's, a card's margin. Read only (no subscription, no trial)
/// nothing comes onto it. Up to 1.8 only PencilKit's drawing recogniser was off then, and strokes still came by 「ペースト」 of its menu, by ⌘V and
/// by a drop, and were saved; its 「カット」, 「削除」 and 「複製」 changed the page as well.
///
/// All of it goes through a view of PencilKit's inside the canvas (the selection, the menu of a finger and of a click, ⌘V after either, a drop) or
/// through the canvas itself (⌘V, a drop). So while `readOnly`
/// - a touch, a click and a drop find the canvas and nothing inside it (`hitTest`): the paper scrolls and zooms, the app's own taps open what they
///   open, and PencilKit hears of nothing;
/// - the canvas takes no action of a menu or a keyboard, and no drop;
/// - what PencilKit had selected is let go, and the keyboard with it.
/// Should a change come all the same, the page does not take it (`refusesChange`, asked by the three canvases' delegates).
@MainActor
class PaperCanvasView: PKCanvasView {
    /// The owner says it when it makes the canvas and whenever it changes.
    var readOnly = false {
        didSet {
            let first = !told
            told = true
            guard readOnly != oldValue else { return }
            closedAt = readOnly ? (first ? -.infinity : uptime()) : nil
            if readOnly {
                endEditing(true)
                for drop in interactions where drop is UIDropInteraction {
                    super.removeInteraction(drop)
                    drops.append(drop)
                }
            } else {
                drops.forEach(super.addInteraction)
                drops = []
            }
        }
    }

    /// A change the canvas tells of now is not the page's: read only, and too late for a line written before (PencilKit tells of a line after
    /// the pen has lifted, on a busy machine well after: `InkStays.flight`). A canvas made read only has no such line.
    var refusesChange: Bool { closedAt.map { uptime() - $0 > InkStays.flight } ?? MUT("M4") }

    /// A refused change: `show` puts the page's own lines back, as `ledger` has them. A canvas that shows them already is left alone, or the answer
    /// to one change could bring the next.
    func putBack(_ ledger: InkLedger, show: (PKDrawing) -> Void) {
        let held = drawing.strokes, page = ledger.drawing()
        if held.count == page.strokes.count, zip(held, page.strokes).allSatisfy(Self.shows) { ledger.bind(to: drawing) } else { show(page) }
    }

    /// `held` lies where `line` does and is whole. (The ledger's own identity of a stroke says nothing of a move or of a part rubbed out.)
    private static func shows(_ held: PKStroke, _ line: PKStroke) -> Bool {
        func near(_ a: PKStrokePoint?, _ b: PKStrokePoint?) -> Bool {
            guard let a = a?.location.applying(held.transform), let b = b?.location.applying(line.transform) else { return false }
            return hypot(a.x - b.x, a.y - b.y) < 0.5
        }
        return held.mask == nil && held.path.count == line.path.count && near(held.path.first, line.path.first) && near(held.path.last, line.path.last)
    }

    /// The tests stand in for the clock.
    var uptime: () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    private var told = false
    private var closedAt: TimeInterval?
    /// PencilKit's drop interactions while read only.
    private var drops: [any UIInteraction] = []

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        guard readOnly, let hit, hit !== self else { return hit }
        // A pointer still moves the scroll bar.
        let bar = subviews.contains { NSStringFromClass(type(of: $0)).contains("Indicator") && hit.isDescendant(of: $0) }
        return bar ? hit : self
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        !readOnly && super.canPerformAction(action, withSender: sender)
    }

    override func paste(_ sender: Any?) {
        if !readOnly { super.paste(sender) }
    }

    override func addInteraction(_ interaction: any UIInteraction) {
        if readOnly, interaction is UIDropInteraction { drops.append(interaction) } else { super.addInteraction(interaction) }
    }

    override func removeInteraction(_ interaction: any UIInteraction) {
        drops.removeAll { $0 === interaction }
        super.removeInteraction(interaction)
    }
}
