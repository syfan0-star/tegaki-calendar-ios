import Combine
import Foundation
import InkModel
import Layout
import PencilKit

// 1.8 (docs/R1_8_CONTRACT.md §3.10 「保存」「↶ ↷ は 1 本の並び」, §4 K-3 K-9, §1.5 9 (約束 9), 0r-26, 0r-54; role M): a card's
// margin while its card is open — its page and saving (`CardMarginSession`: one more `OnePageSession`, so the save, the guard,
// the timer, the updates and deletions from iCloud and 「全て消す」 are the one-page path's, unchanged), its ledger (the frozen
// `InkLedger` as it is, `CardMarginModel`), and the seam through which the screen's one order of ↶ ↷ (role F's
// `SurfaceUndoOrder`) reaches it (`MarginUndoSurface`). No UIKit view here: the canvas (`CardMarginCanvas.swift`) drives the model,
// and `CardInkPageTests` drives it alone.

// MARK: - The seam of ↶ ↷

/// A card's margin as the screen's one order of ↶ ↷ sees it (§3.10, RF-28). The order (role F's `SurfaceUndoOrder` and
/// `SurfaceUndoBook`, whose surfaces are `UndoSurface.margin(pageId)` with `SurfaceUndoHandlers`) keeps the surfaces in the
/// order they were written and, at ↶, asks the newest one to undo its own newest step. The smallest form role M needs: at the
/// integration the screen registers `.margin(undoSurfaceId)` with handlers calling `canUndo`, `canRedo`, `undoStep()` and
/// `redoStep()`, and turns `onUndoNote` into `wrote(on:)` (`.stepped`) and `unregister(_:)` (`.closed`).
@MainActor
protocol MarginUndoSurface: AnyObject {
    /// The surface's name in the order, one per surface on the screen (a card's margin: its page id).
    var undoSurfaceId: String { get }
    var canUndo: Bool { get }
    var canRedo: Bool { get }
    /// ↶ on this surface: its newest step is undone. False when it had none (or the surface is closed).
    @discardableResult func undoStep() -> Bool
    /// ↷ on this surface: its newest undone step is done again. False when it had none (or the surface is closed).
    @discardableResult func redoStep() -> Bool
}

/// What a surface tells the order (`CardMarginModel.onUndoNote`).
enum MarginUndoNote: Equatable {
    /// The surface took one new step that ↶ undoes (a line, an erasure): the order puts the surface on top (and empties ↷).
    case stepped(String)
    /// The surface is gone (the card closed): the order drops its entries (a closed card's lines are never undone unseen).
    case closed(String)
}

// MARK: - The session

/// The page of an open card's margin (§3.10 「保存」): one more `OnePageSession` for its `dc-` / `ec-` page while the card is open
/// — the screen's own page and window are not touched. The page is read from the store when the card opens and fetched once
/// from iCloud (`SyncEngine.pageOpened`, its 30 s rule); every write goes through the session's guard (`PageSlot.persist`:
/// `SpanGuard` passes `dc-` and `ec-` since G8) and the engine's `save`, 1.5 s after the last change, and at `close()`.
/// The screen routes to it what it routes to its own page: `SyncEngine.onRemoteUpdate` / `onRemoteDelete` of this page id, its
/// saves at the boundaries (the background, a reopening, the export) and 「全て消す」 / the account's switch
/// (`closeWithoutSaving()`, which closes the card too; §3.5 「止める時」).
@MainActor
final class CardMarginSession {
    let target: CardMarginTarget
    /// The one-page session of the margin's page (its `slot`, `epoch`, timer and guard), observed by the margin's view.
    let one: OnePageSession
    /// Closed (`close()`, `closeWithoutSaving()`): nothing is written any more.
    private(set) var isClosed = false

    init(target: CardMarginTarget, sync: SyncEngine,
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
         clock: @escaping () -> Date = Date.init) {
        self.target = target
        one = OnePageSession(sync: sync, page: InkPage.empty(pageId: target.pageId), sleep: sleep, clock: clock)
        one.open(sync.load(target.pageId))
        sync.pageOpened(target.pageId)
    }

    var pageId: String { target.pageId }
    /// The page as the session holds it (the ledger's, with what came from iCloud merged in).
    var page: InkPage { one.page }
    var isDirty: Bool { one.isDirty }
    /// A save failed (the screen's 「手書きを保存できませんでした」).
    var onSaveFailed: ((String) -> Void)? {
        get { one.onSaveFailed }
        set { one.onSaveFailed = newValue }
    }

    /// The margin's canvas identity (the page id and the session's `epoch`).
    var canvasIdentity: String { one.canvasIdentity(base: target.pageId) }

    /// The margin wrote its page: dirty, saved by the timer. False when closed or not this page.
    @discardableResult
    func write(_ page: InkPage) -> Bool {
        guard !isClosed else { return false }
        return one.canvasWrote(page, madeFor: canvasIdentity, base: target.pageId)
    }

    /// `SyncEngine.onRemoteUpdate` for this page (merged as the screen's page is). True when the page changed.
    @discardableResult
    func applyRemote(_ updated: InkPage) -> Bool {
        guard !isClosed else { return false }
        return one.applyRemote(updated)
    }

    /// `SyncEngine.onRemoteDelete` for this page (another device's 「全て消す」): the page empties, `epoch` moves on.
    @discardableResult
    func remoteDeleted(_ pageId: String) -> Bool {
        guard !isClosed else { return false }
        return one.remoteDeleted(pageId)
    }

    /// K-3: an item edit of this page while its card is open goes through its session (1.7's entry).
    @discardableResult
    func applyLocalItemEdit(pageId: String, _ edit: (InkPage) -> InkPage) -> InkPage? {
        guard !isClosed else { return nil }
        return one.applyLocalItemEdit(pageId: pageId, edit)
    }

    /// Writes now what changed (a boundary of the screen: the background, a reopening, the export, an import).
    func saveNow() {
        guard !isClosed else { return }
        one.saveNow()
    }

    /// The card closes: what changed is written, then nothing more.
    func close() {
        guard !isClosed else { return }
        one.saveNow()
        isClosed = true
    }

    /// 「全て消す」 or the account's switch (G4's type, §3.5 「止める時」): the card closes and its margin's session is thrown
    /// away unsaved (`OnePageSession.eraseAll`: the timer stops, the page empties, `epoch` moves on).
    func closeWithoutSaving() {
        guard !isClosed else { return }
        one.eraseAll()
        isClosed = true
    }
}

// MARK: - The model

/// An open margin's ledger (the frozen `InkLedger`, as the paper's canvas uses it on the one-page path) and what the canvas
/// asks of it: the drawing to show, the canvas's change taken in (lines centred outside the margin and lines over the page's
/// budget dropped first, K-9), the page written back with `updatedAt` raised (約束 9), the height, ↶ ↷ through `MarginUndoSurface`, and
/// an update of the page from outside shown again. A step taken while a pen is on the margin waits until it lifts (the
/// ledger and the canvas then agree on every line, as on the paper).
@MainActor
final class CardMarginModel: ObservableObject, MarginUndoSurface {
    let session: CardMarginSession
    private(set) var ledger: InkLedger
    private(set) var layout: CardMarginLayout
    /// The lowest point of the margin's lines (lu below its top; nil without any): the height follows it.
    @Published private(set) var inkBottom: CGFloat?
    /// The order of ↶ ↷ listens here (role F).
    var onUndoNote: ((MarginUndoNote) -> Void)?
    /// New lines were refused at the page's budget (`StrokeBudget.refuseAt`; the count before them). The host shows the
    /// paper's notice.
    var onBudgetFull: ((Int) -> Void)?
    /// The Pencil touched the margin while it is read only (§3.5: 「書く」 gives the notice; the host shows the paper's, once in
    /// 2 s). A finger never reports.
    var onBlockedInput: (() -> Void)?
    /// The canvas shows this drawing (the coordinator sets it; nil without a canvas).
    var showDrawing: ((PKDrawing) -> Void)?
    /// The ledger took a change of the canvas: the new lines' ids (none: an erasure).
    var onTaken: (([String]) -> Void)?
    /// The margin's `PKCanvasView` was made (true) or let go (false): the card's frame (role F's `CardScrollView.margin`) needs it
    /// for 「指でも書く」 and start4 (§3.5). Told by the coordinator.
    var onCanvas: ((PKCanvasView, Bool) -> Void)?
    /// "Now" in ms since 1970 for `updatedAt` (the tests pin it).
    let nowMs: () -> Int

    /// The session's page the ledger holds (an update from outside differs from it).
    private var held: InkCanvasView.PageSignature
    /// A pen (or a writing finger) is on the margin: steps wait for it to lift.
    private(set) var penDown = false
    private var waiting: [Waiting] = []

    private enum Waiting {
        case undo, redo, refresh
    }

    var target: CardMarginTarget { session.target }

    init(session: CardMarginSession, deviceId: String? = nil, nowMs: @escaping () -> Int = { InkLedger.wallClockMs() }) {
        self.session = session
        self.nowMs = nowMs
        let page = session.page
        let layout = CardMarginLayout(target: session.target, page: page)
        self.layout = layout
        ledger = InkLedger(page: page, layout: layout, deviceId: deviceId)
        ledger.nowMs = nowMs
        held = InkCanvasView.PageSignature(page)
        inkBottom = CardMarginMetrics.inkBottom(of: page, layout: layout)
    }

    // MARK: The height

    /// The margin's height (pt) at `scale` points per lu (`CardPageKey.marginScale`), its base by the card's form.
    func height(scale: CGFloat, compact: Bool) -> CGFloat {
        let base = CardMarginMetrics.base(target.kind, compact: compact)
        let s = scale.isFinite && scale > 0 ? scale : 1
        return CardMarginMetrics.height(base: base, inkBottom: inkBottom.map { $0 * s })
    }

    /// The tallest the margin grows (lu) at `scale`: a new line centred lower is dropped.
    func maxHeightLu(scale: CGFloat, compact: Bool) -> CGFloat {
        let s = scale.isFinite && scale > 0 ? scale : 1
        return CardMarginMetrics.maxHeight(base: CardMarginMetrics.base(target.kind, compact: compact)) / s
    }

    // MARK: The canvas

    /// The drawing of the ledger's page (the canvas shows it, then `bind`s it).
    func drawing() -> PKDrawing {
        ledger.drawing()
    }

    /// The canvas holds `drawing` now (after it showed `drawing()` or a step's drawing).
    func bind(_ drawing: PKDrawing) {
        ledger.bind(to: drawing)
    }

    /// The new lines of `drawing` (those the ledger did not build) that the margin drops: centred outside the margin (wider
    /// than 1,000 lu or below `maxHeightLu`), or over the page's budget (the newest go, K-9). The drawing to put on the canvas
    /// without them, nil when every line stays.
    func screened(_ drawing: PKDrawing, maxHeightLu: CGFloat) -> PKDrawing? {
        let strokes = drawing.strokes
        var keep = [Bool](repeating: true, count: strokes.count)
        var fresh: [Int] = []
        for (index, (stroke, id)) in zip(strokes, ledger.ids(of: strokes)).enumerated() where id == nil {
            let box = StrokeGeometry.paperBounds(of: stroke)
            if CardMarginMetrics.keeps(center: CGPoint(x: box.midX, y: box.midY), maxHeightLu: maxHeightLu) {
                fresh.append(index)
            } else {
                keep[index] = false
            }
        }
        if !fresh.isEmpty {
            let before = ledger.page.budgetCount
            let accepted = StrokeBudget.accepted(incoming: fresh.count, count: before)
            if accepted < fresh.count {
                for index in fresh.suffix(fresh.count - accepted) { keep[index] = false }
                onBudgetFull?(before)
            }
        }
        guard keep.contains(false) else { return nil }
        return PKDrawing(strokes: strokes.enumerated().filter { keep[$0.offset] }.map(\.element))
    }

    /// The canvas changed (after `screened`): the ledger takes the change; the page goes to the session with `updatedAt`
    /// raised, and the order of ↶ ↷ hears of the step. True when the ledger changed.
    @discardableResult
    func take(_ drawing: PKDrawing) -> Bool {
        guard !session.isClosed else { return false }
        let change = ledger.applyCanvasChange(drawing)
        onTaken?(change.added.map(\.id))
        guard !change.isEmpty else { return false }
        publish()
        onUndoNote?(.stepped(undoSurfaceId))
        return true
    }

    /// A pen or a writing finger touched the margin (PencilKit's Begin).
    func penTouched() {
        penDown = true
    }

    /// It lifted (PencilKit's End): the steps that waited for it are taken now, in order.
    func penLifted() {
        penDown = false
        let steps = waiting
        waiting = []
        for step in steps {
            switch step {
            case .undo: _ = undoStep()
            case .redo: _ = redoStep()
            case .refresh: refreshFromSession()
            }
        }
    }

    /// The session's page changed from outside (an update or a deletion from iCloud, an item edit): the ledger takes it with
    /// its history kept, the layout takes the cells it brought, and the canvas shows it. Waits while a pen is down.
    func refreshFromSession() {
        guard !session.isClosed else { return }
        let page = session.page
        let signature = InkCanvasView.PageSignature(page)
        guard signature != held else { return }
        if penDown {
            if !waiting.contains(where: { if case .refresh = $0 { return true } else { return false } }) { waiting.append(.refresh) }
            return
        }
        held = signature
        let newLayout = CardMarginLayout(target: target, page: page)
        ledger.reload(page: page, keepHistory: true)
        let drawing: PKDrawing
        if newLayout != layout {
            layout = newLayout
            drawing = ledger.relayout(newLayout)
        } else {
            drawing = ledger.drawing()
        }
        inkBottom = CardMarginMetrics.inkBottom(of: page, layout: layout)
        showDrawing?(drawing)
    }

    /// The page goes to the session with `updatedAt` raised past what was written before (約束 9: `max(updatedAt + 1, now)`), and
    /// the ledger holds the same page.
    private func publish() {
        var page = ledger.page
        let base = max(page.updatedAt, session.page.updatedAt)
        let now = min(max(nowMs(), 0), 999_999_999_999_999)
        page.updatedAt = max(base < Int.max ? base + 1 : base, now)
        ledger.reload(page: page, keepHistory: true)
        held = InkCanvasView.PageSignature(page)
        session.write(page)
        inkBottom = CardMarginMetrics.inkBottom(of: page, layout: layout)
    }

    // MARK: ↶ ↷ (`MarginUndoSurface`)

    var undoSurfaceId: String { target.pageId }
    var canUndo: Bool { !session.isClosed && ledger.canUndo }
    var canRedo: Bool { !session.isClosed && ledger.canRedo }

    @discardableResult
    func undoStep() -> Bool {
        guard canUndo else { return false }
        if penDown {
            waiting.append(.undo)
            return true
        }
        guard let drawing = ledger.undo() else { return false }
        showDrawing?(drawing)
        publish()
        return true
    }

    @discardableResult
    func redoStep() -> Bool {
        guard canRedo else { return false }
        if penDown {
            waiting.append(.redo)
            return true
        }
        guard let drawing = ledger.redo() else { return false }
        showDrawing?(drawing)
        publish()
        return true
    }

    // MARK: Closing

    /// The card closes: the page is written, the order drops the margin, the canvas is let go.
    func close() {
        guard !session.isClosed else { return }
        session.close()
        finish()
    }

    /// 「全て消す」 or the account's switch: the margin is thrown away unsaved, the order drops it.
    func closeWithoutSaving() {
        guard !session.isClosed else { return }
        session.closeWithoutSaving()
        finish()
    }

    private func finish() {
        waiting = []
        showDrawing = nil
        onUndoNote?(.closed(undoSurfaceId))
    }
}
