import Combine
import Foundation

// 1.8 (docs/R1_8_CONTRACT.md §3.10 「↶ ↷ は 1 本の並び」, §18.3 S8, 0r-54, RF-28; role B): the owner of the screen's one line of ↶ ↷. The
// paper, the all-day band and the open cards' margins are its surfaces (`SurfaceUndoBook`); 1.5's and 1.7's last writes of an event
// and an item keep their own place before it (`CalendarRootScreen.undo`: they go first only while no ink came after them).
//
// The paper tells of a change, not of what made it, so the change its own ↶ or ↷ brings is known by having been asked for. With no
// other surface written on, the line is the paper alone and ↶ ↷ are 1.7's: the paper is asked whatever the line holds.
// (`takesUndo()` and `takesRedo()` are asked first by the screen's `undo()` and `redo()`, whose own lines for the paper stay.)

@MainActor
final class ScreenUndoLine: ObservableObject {
    /// What the buttons add to the paper's own (`CalendarRootScreen.canUndo`, `canRedo`).
    struct Buttons: Equatable {
        /// The band or a margin can be undone.
        var undo = false
        var redo = false
        /// The paper's ↷ is out of the line: something was written elsewhere after its ↶.
        var paperRedoIsGone = false
    }

    @Published private(set) var buttons = Buttons()

    let book = SurfaceUndoBook()
    /// The person's own ink on a margin (the screen's notes of it, as for the paper's; the band's session tells its own).
    var onOwnInk: () -> Void = {}

    /// The margin registered under each page (a card opened again on the page replaces it).
    private var margins: [String: ObjectIdentifier] = [:]
    private(set) var paperCanUndo = false
    private(set) var paperCanRedo = false
    private var paperRedoIsGone = false
    /// ↶ ↷ asked of the paper whose change has not been told yet.
    private var asked = 0
    /// The line's turn just now was the paper's.
    private var paperTurn = false
    private var askedAt: TimeInterval = 0
    private let uptime: () -> TimeInterval
    /// How long the paper may take to answer: a pen held on it (its ↶ waits for the lift) is a new line first anyway.
    static let answerWindow: TimeInterval = 2

    init(uptime: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) {
        self.uptime = uptime
        book.register(.paper, SurfaceUndoHandlers(canUndo: { [weak self] in self?.paperCanUndo ?? false }, canRedo: { [weak self] in self?.paperCanRedo ?? false },
                                                  undo: { [weak self] in self?.askPaper() }, redo: { [weak self] in self?.askPaper() }))
    }

    // MARK: The paper

    /// `onHistoryChanged` of the paper's canvas. A canvas made anew has no history: its entries go.
    func paperHistory(canUndo: Bool, canRedo: Bool) {
        paperCanUndo = canUndo
        paperCanRedo = canRedo
        if !canUndo, !canRedo {
            book.forget(.paper)
            paperRedoIsGone = false
            asked = 0
        }
        refreshSoon()
    }

    /// The person's own ink on the paper (written, erased, moved, or ↶ ↷'s).
    func paperInk() {
        if asked > 0, uptime() - askedAt < Self.answerWindow {
            asked -= 1
        } else {
            asked = 0
            paperRedoIsGone = false
            book.wrote(on: .paper)
        }
        refreshSoon()
    }

    private func askPaper() {
        paperTurn = true
        asked += 1
        askedAt = uptime()
    }

    // MARK: The band and the margins

    func attach(_ band: BandInkModel) {
        book.register(.band, SurfaceUndoHandlers(canUndo: { [weak band] in band?.canUndo ?? false }, canRedo: { [weak band] in band?.canRedo ?? false },
                                                 undo: { [weak band] in band?.undoStep() }, redo: { [weak band] in band?.redoStep() }))
        band.onStepped = { [weak self] in self?.wrote(on: .band) }
        band.onHistory = { [weak self, weak band] in
            guard let self, let band else { return }
            if !band.canUndo, !band.canRedo { self.book.forget(.band) }
            self.refreshSoon()
        }
    }

    /// A card's margin opened (`ReliefCardLive.onMargin`): it goes when it tells of its close.
    func attach(_ margin: CardMarginModel) {
        let surface = UndoSurface.margin(margin.undoSurfaceId)
        let mark = ObjectIdentifier(margin)
        margins[margin.undoSurfaceId] = mark
        book.unregister(surface) // the steps of a card closed before are nobody's
        book.register(surface, SurfaceUndoHandlers(canUndo: { [weak margin] in margin?.canUndo ?? false }, canRedo: { [weak margin] in margin?.canRedo ?? false },
                                                   undo: { [weak margin] in margin?.undoStep() }, redo: { [weak margin] in margin?.redoStep() }))
        margin.onUndoNote = { [weak self] note in
            guard let self else { return }
            switch note {
            case .stepped(let id):
                self.wrote(on: .margin(id))
                self.onOwnInk()
            case .closed(let id):
                guard self.margins[id] == mark else { return }
                self.margins[id] = nil
                self.book.unregister(.margin(id))
                self.refreshSoon()
            }
        }
        refreshSoon()
    }

    private func wrote(on surface: UndoSurface) {
        asked = 0
        paperRedoIsGone = paperCanRedo
        book.wrote(on: surface)
        refreshSoon()
    }

    // MARK: ↶ ↷

    /// ↶: true when the band or a margin, written on last, took it. False: it is the paper's turn (the line's, or nothing else is in
    /// it), and the caller asks the paper as in 1.7.
    func takesUndo() -> Bool {
        paperTurn = false
        refreshSoon()
        if book.undo() { return !paperTurn }
        if paperCanUndo { askPaper() }
        return false
    }

    /// ↷ likewise; true also when nothing may come again (the paper's ↷ is older than something written elsewhere).
    func takesRedo() -> Bool {
        paperTurn = false
        refreshSoon()
        if book.redo() { return !paperTurn }
        if paperRedoIsGone { return true }
        if paperCanRedo { askPaper() }
        return false
    }

    // MARK: The buttons

    private var now: Buttons {
        let order = book.order
        let others: (UndoSurface) -> Bool = { $0 != .paper }
        return Buttons(undo: order.done.contains(where: others) && book.canUndo, redo: order.undone.contains(where: others) && book.canRedo,
                       paperRedoIsGone: paperRedoIsGone)
    }

    func refresh() {
        let next = now
        if next != buttons { buttons = next }
    }

    private var refreshing = false

    /// On the next turn: the canvases tell of a change while SwiftUI draws too.
    private func refreshSoon() {
        guard !refreshing else { return }
        refreshing = true
        Task { @MainActor [weak self] in
            self?.refreshing = false
            self?.refresh()
        }
    }
}

extension ToolbarView {
    /// ↶ ↷ also for the band and the open margins (nothing written on them: this bar as it is).
    func undoing(line: ScreenUndoLine.Buttons, readOnly: Bool) -> ToolbarView {
        var bar = self
        guard !readOnly else { return bar }
        if line.undo { bar.canUndo = true }
        if line.redo { bar.canRedo = true } else if line.paperRedoIsGone { bar.canRedo = false }
        return bar
    }
}

extension ToolbarDock {
    func undoing(line: ScreenUndoLine.Buttons, readOnly: Bool) -> ToolbarDock {
        var dock = self
        if line.undo, !readOnly { dock.canUndo = true }
        return dock
    }
}
