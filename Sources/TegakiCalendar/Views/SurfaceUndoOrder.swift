import Foundation

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.10, 0r-54, RF-28; role F): ↶ ↷ as one line. The paper's, the all-day band's and
// a card margin's PencilKit undo, and 1.7's one slot of the items, are put in the order they were written or done; ↶ takes the
// newest of that line back with that surface's own undo (D78 §2.7's "from the surface written last", kept in order when ↶ is
// pressed again and again across surfaces). Closing a card takes its margin's entries off the line (a closed card's strokes are
// never taken back where nobody sees them). The surfaces' own undo stays theirs; this only says which one goes next.

/// A surface with its own undo.
enum UndoSurface: Hashable {
    /// The paper (the canvas's PencilKit undo).
    case paper
    /// The all-day band's own canvas.
    case band
    /// A card's margin (its page id; role M's canvas).
    case margin(String)
    /// 1.7's items (their one slot).
    case items

    var isMargin: Bool {
        if case .margin = self { return true }
        return false
    }
}

/// The line, pure (a table tests it).
struct SurfaceUndoOrder: Equatable {
    /// Done, oldest first.
    private(set) var done: [UndoSurface] = []
    /// Taken back, the most recent last (↷ takes it again).
    private(set) var undone: [UndoSurface] = []

    /// A stroke, an erase or an item's change on `surface`: the newest of the line; what was taken back cannot come again.
    mutating func wrote(on surface: UndoSurface) {
        done.append(surface)
        undone.removeAll()
    }

    /// Lines moved from one surface to another outside every history: what was taken back cannot come again.
    mutating func redoEnds() { undone.removeAll() }

    /// ↶: the surface to undo (the newest whose undo can go now), moved to the taken-back side. The entries above it of surfaces
    /// that cannot go now keep their places (a margin under a pen waits for its lift, §3.10; the next ↶ asks them again). nil:
    /// nothing to undo.
    mutating func undo(canUndo: (UndoSurface) -> Bool) -> UndoSurface? {
        guard let index = (MUT("RF-28") ? done.lastIndex { $0 == .paper && canUndo($0) } : nil) ?? done.lastIndex(where: canUndo) else { return nil }
        let surface = done.remove(at: index)
        undone.append(surface)
        return surface
    }

    /// ↷: the surface to redo (the most recently taken back that can go now), moved back to the done side; the others keep
    /// their places.
    mutating func redo(canRedo: (UndoSurface) -> Bool) -> UndoSurface? {
        guard let index = undone.lastIndex(where: canRedo) else { return nil }
        let surface = undone.remove(at: index)
        done.append(surface)
        return surface
    }

    /// The next ↶'s surface without taking it (the button's state).
    func nextUndo(canUndo: (UndoSurface) -> Bool) -> UndoSurface? {
        done.last(where: canUndo)
    }

    func nextRedo(canRedo: (UndoSurface) -> Bool) -> UndoSurface? {
        undone.last(where: canRedo)
    }

    /// A card closed: its margins' entries (all, or the one page) leave the line.
    mutating func cardClosed(margin pageId: String? = nil) {
        let leaves: (UndoSurface) -> Bool = { surface in
            guard case .margin(let id) = surface else { return false }
            return pageId.map { $0 == id } ?? true
        }
        done.removeAll(where: leaves)
        undone.removeAll(where: leaves)
    }

    /// `surface`'s history is gone (its canvas is made anew, its page is another): its entries leave the line.
    mutating func forget(_ surface: UndoSurface) {
        done.removeAll { $0 == surface }
        undone.removeAll { $0 == surface }
    }

    /// Everything off (another page, the account changed, 全て消す).
    mutating func clear() {
        done.removeAll()
        undone.removeAll()
    }
}

/// A surface's undo as the line uses it (the paper's and the band's canvases, role M's margin, 1.7's slot register theirs).
struct SurfaceUndoHandlers {
    var canUndo: () -> Bool
    var canRedo: () -> Bool
    var undo: () -> Void
    var redo: () -> Void
}

/// The screen's line with the surfaces' handlers (the ↶ ↷ buttons call `undo()` and `redo()`).
@MainActor
final class SurfaceUndoBook {
    private(set) var order = SurfaceUndoOrder()
    /// The row changed: a surface was written on (which), or an entry moved or left (nil). The bar's buttons follow it (`ScreenUndoLine`).
    var onChange: ((UndoSurface?) -> Void)?
    private var handlers: [UndoSurface: SurfaceUndoHandlers] = [:]

    init() {}

    /// The surface's undo (again: replaced).
    func register(_ surface: UndoSurface, _ handlers: SurfaceUndoHandlers) {
        self.handlers[surface] = handlers
    }

    /// The surface left (a card closed: its margin's entries go too).
    func unregister(_ surface: UndoSurface) {
        handlers[surface] = nil
        if case .margin(let id) = surface { order.cardClosed(margin: id) }
        onChange?(nil)
    }

    func wrote(on surface: UndoSurface) {
        order.wrote(on: surface)
        onChange?(surface)
    }

    func redoEnds() {
        order.redoEnds()
        onChange?(nil)
    }

    /// The surface has nothing to undo or redo any more; it stays registered.
    func forget(_ surface: UndoSurface) {
        order.forget(surface)
        onChange?(nil)
    }

    func cardClosed() {
        for surface in handlers.keys where surface.isMargin { handlers[surface] = nil }
        order.cardClosed()
        onChange?(nil)
    }

    var canUndo: Bool {
        order.nextUndo { self.handlers[$0]?.canUndo() ?? false } != nil
    }

    var canRedo: Bool {
        order.nextRedo { self.handlers[$0]?.canRedo() ?? false } != nil
    }

    /// ↶ on the newest surface of the line (false: nothing).
    @discardableResult
    func undo() -> Bool {
        guard let surface = order.undo(canUndo: { self.handlers[$0]?.canUndo() ?? false }) else { return false }
        handlers[surface]?.undo()
        onChange?(nil)
        return true
    }

    /// ↷ on the most recently taken back.
    @discardableResult
    func redo() -> Bool {
        guard let surface = order.redo(canRedo: { self.handlers[$0]?.canRedo() ?? false }) else { return false }
        handlers[surface]?.redo()
        onChange?(nil)
        return true
    }
}
