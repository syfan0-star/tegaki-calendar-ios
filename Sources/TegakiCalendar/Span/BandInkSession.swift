import Combine
import CoreGraphics
import Foundation
import InkModel
import Layout
import PencilKit
import QuartzCore

// 1.8 (docs/R1_8_CONTRACT.md §3.11, §4 K-2〜K-11, 0r-28〜0r-32; B_DESIGN.md §2.4 5 and 7; M7_PLAN 1-A; role B): the handwriting of the
// weeks' and the days' all-day band. Its pages (`wa-<first day>`, `da-YYYY-MM-DD`) are the second set of pages the screen holds,
// next to the grid's (`SpanSession`, `OnePageSession`), with the same window and the same x: `BandInkWindow` says which pages,
// side by side from which x, and `BandInkSession` holds and saves them. `BandInkModel` is the ledger of the band's canvas
// (`Views/AllDayInkCanvas.swift`) over that window; it has no view, so the tests drive it as the canvas does.
//
// - One session for both paths: the joined path's window has as many bands as pages, the one-page path's has one. So there is
//   one way in and out for the band's lines, whichever path is on the screen (§18.3's gap: the contract's "one more
//   `OnePageSession`" on the one-page path is this session with a window of one page).
// - The frozen parts are used as they are: the ledger (`InkLedger`, with `ownerId`, so every line carries its page in its id),
//   the deltas of its journal (`SpanComposer.deltas`, `apply`) and the guard at the save (`PageSlot.persist`, `SpanGuard`). The
//   window's page is put together here: `SpanComposer.compose` leaves out pages whose id `PageNavigation` does not read
//   (`wa-` / `da-` are not pages of the grid's plan).
// - The canvas hands over each change in the turn it happens (no inbox to empty), and is read once more before anything that
//   saves or replaces what it shows (`collect`), so a line PencilKit finished and has not told of yet is never dropped.
// - Nothing is written while 「消して始める」 waits for the engine, nor from a canvas of before an erase (`epoch`).

// MARK: - The window

/// The bands on the screen, left to right: each band's page and the x (lu of the window) its page starts at.
struct BandInkWindow: Equatable {
    struct Page: Equatable {
        /// "wa-…" or "da-…".
        var pageId: String
        /// The band's geometry only: its bars, lanes and colours are taken off, so an event's change is no change here.
        var band: AllDayBandLayout
        var origin: CGFloat
    }

    var pages: [Page] = []

    static let empty = BandInkWindow()

    init() {}

    init(bands: [(band: AllDayBandLayout, origin: CGFloat)]) {
        pages = bands.compactMap { item in
            // The band's page (as the Kit's `BandInkLayout` names it): its first day says the week start in use (K-11).
            guard let first = item.band.days.first, item.band.kind == .week || item.band.kind == .day else { return nil }
            let id = item.band.kind == .week ? CardPageKey.bandWeek(firstDay: first) : CardPageKey.bandDay(first)
            var band = item.band
            band.bars = []
            band.laneCount = 0
            band.tones = []
            band.todayColumn = nil
            return Page(pageId: id, band: band, origin: item.origin)
        }
    }

    /// The joined path's: the bands of the heading's window, at their pages' x (none for months and years).
    init(span: PaperSpan) {
        self.init(bands: span.bands.enumerated().map { (band: $0.element, origin: span.origin(ofSlot: $0.offset)) })
    }

    /// The one-page path's: the band of the shown week (of the week start in use, K-11) or day; nothing for a month or a year.
    init(kind: PageKind, focus: DayKey, weekStart: WeekStart) {
        switch kind {
        case .week:
            let first = weekStart.firstDay(of: focus)
            self.init(bands: [(band: .empty(kind: .week, days: (0..<PaperSpec.weekColumns).map { first.adding(days: $0) }), origin: 0)])
        case .day:
            self.init(bands: [(band: .empty(kind: .day, days: [focus]), origin: 0)])
        case .month, .year:
            self.init()
        }
    }

    var isEmpty: Bool { pages.isEmpty }
    var pageIds: [String] { pages.map(\.pageId) }
    /// The window's width (lu).
    var width: CGFloat { pages.map { $0.origin + $0.band.paperWidth }.max() ?? 0 }

    /// The page under `x` (the nearest when `x` is left or right of them all, so a line always has a page).
    func page(atX x: CGFloat) -> Page? {
        guard x.isFinite else { return nil }
        return pages.last { $0.origin <= x + 1e-9 } ?? pages.first
    }

    /// The day of the band's column under `x`: nil in a time gutter or beside the pages.
    func day(atX x: CGFloat) -> DayKey? {
        guard let page = page(atX: x) else { return nil }
        return page.band.day(atPaperX: x - page.origin)
    }
}

/// The band's window as the ledger's paper: every band's cells side by side, each under its page's name ("wa-…|band:…"), y 0 at
/// the band's top (K-4). The cells are as deep as a point may lie, so the band's height in points never moves or cuts a line.
struct BandInkPaper: PageLayout, Equatable {
    let kind: PageKind
    let pageId: String
    let window: BandInkWindow
    let cells: [CellKey: CGRect]
    let size: CGSize

    /// A window name: `SpanGuard` refuses it at every way out.
    static let virtualPageId = SpanName.virtualPrefix + "band"
    static let depth: CGFloat = InkPoint.maxCoordinate

    init(_ window: BandInkWindow) {
        self.window = window
        kind = window.pages.first?.band.kind ?? .week
        pageId = Self.virtualPageId
        var cells: [CellKey: CGRect] = [:]
        for page in window.pages {
            for cell in BandInkLayout.cells(of: page.band) {
                cells[SpanName.prefixed(cell.key, page: page.pageId)] = CGRect(x: page.origin + cell.origin.x, y: cell.origin.y,
                                                                               width: cell.width, height: Self.depth)
            }
        }
        self.cells = cells
        size = CGSize(width: window.width, height: Self.depth)
    }

    var dateLabels: [DateLabel] { [] }
    var allDayBars: [AllDayBar] { [] }
    var timedBoxes: [TimedEventBox] { [] }
    var nowLine: NowLine? { nil }

    func cell(at point: CGPoint) -> CellKey? {
        cells.first { $0.value.contains(point) }?.key
    }

    func inkCell(forCenter point: CGPoint) -> CellKey {
        guard let page = window.page(atX: point.x),
              let cell = BandInkLayout.inkCell(forCenterX: point.x - page.origin, band: page.band) else { return CardPageKey.bandDayCell }
        return SpanName.prefixed(cell.key, page: page.pageId)
    }

    /// The band grows by its own rule (`BandInkLayout.metrics`), never the ledger's relayout.
    func growsWithInk(_ cell: CellKey) -> Bool { false }
    func hit(at point: CGPoint) -> HitTarget? { nil }
    func band(atY y: CGFloat) -> PageBand? { nil }
    func bandTop(_ band: PageBand) -> CGFloat? { nil }
    func eventRange(for rect: CGRect, now: Date, calendar: Calendar) -> EventRange? { nil }
    func snapRect(for range: EventRange, calendar: Calendar) -> CGRect? { nil }

    static func == (lhs: BandInkPaper, rhs: BandInkPaper) -> Bool { lhs.window == rhs.window }
}

// MARK: - Long ids

/// The window names of ids too long for one ("wa-…|" and 115 bytes or more, §3.2 of 1.3): `SpanComposer`'s own table is made by its
/// `compose` alone, so the band keeps its own, and its journal goes to `SpanComposer.deltas` with the real ids put back.
struct BandInkAliases: Equatable {
    private var full: [String: String] = [:]
    private var alias: [String: String] = [:]
    private var next = 0

    /// The name of `id` in the window.
    mutating func name(of id: String, page: String) -> String {
        let name = SpanName.prefixed(id: id, page: page)
        guard SpanName.needsAlias(name) else { return name }
        if let known = alias[name] { return known }
        next += 1
        let made = SpanName.alias(page: page, number: next)
        alias[name] = made
        full[made] = name
        return made
    }

    /// "<page>|<real id>" of a window name.
    func original(_ name: String) -> String { full[name] ?? name }

    /// The journal with the real ids behind their pages.
    func restored(_ journal: [SpanJournalEntry]) -> [SpanJournalEntry] {
        guard !full.isEmpty else { return journal }
        return journal.map { entry in
            SpanJournalEntry(added: entry.added.map { stroke in
                var out = stroke
                out.id = original(stroke.id)
                return out
            }, removed: entry.removed.map(original), at: entry.at, group: entry.group)
        }
    }
}

// MARK: - The session

/// The band's pages and their saving (see the file's note). `ScreenPaths` owns it and calls it, at every boundary, right after
/// the grid's session and in the same order: what the canvas holds → the safety net → the changed pages written.
@MainActor
final class BandInkSession: ObservableObject {
    /// The save timer: 1.5 s after the last change (the grid's).
    static let saveDelay: TimeInterval = OnePageSession.saveDelay

    let sync: SyncEngine
    @Published private(set) var window = BandInkWindow.empty
    /// The lowest point of the window's lines (lu below the band's top; nil without any): the band's height follows it.
    private(set) var inkBottom: CGFloat?
    /// Moved on when what the canvas shows changed without it (another window, an update, an erase).
    private(set) var version = 0
    /// Moved on by 「全て消す」 and 「消して始める」: a canvas of before writes nothing, and its ↶ is gone.
    private(set) var epoch = 0
    /// 「消して始める」 waits for the engine: no page is held, nothing is read or written.
    private(set) var savePaused = false
    /// Whether the band is written on (the screen: `ReliefFeatures.bandInk`, not in 1.7's photos). False — the default, so a
    /// path made without the screen is 1.7's — holds no page.
    var isOn: () -> Bool = { false }
    /// Where a page is read from (`ScreenPaths` gives its own: empty while 「全て消す」 deletes the files).
    var loader: ((String) -> InkPage)?
    /// Screenshot mode writes and fetches nothing.
    var writes = true
    var onSaveFailed: ((String) -> Void)?
    /// The person's own line changed a page of the band.
    var onOwnInk: ((Date) -> Void)?
    /// The canvas hands over what it holds and has not handed over (the model).
    var collect: (() -> Void)?
    /// The canvas shows the window again (the model), told in the turn `version` moved.
    var onChange: (() -> Void)?
    /// What the session recorded (names that reach no page, repairs, what the safety net found), newest last.
    private(set) var records: [String] = []

    private var slots: [String: PageSlot] = [:]
    private var aliases = BandInkAliases()
    /// The ledger's page as of the canvas's last hand-over, while it is of this `version` (the safety net's source).
    private var latest: InkPage?
    /// The pages whose steps ↶ and ↷ forget at the canvas's next turn (a record was deleted).
    private var forgotten: Set<String> = []
    /// The window asked for while saves are paused.
    private var wanted: BandInkWindow?

    private let sleep: @MainActor (TimeInterval) async -> Void
    private let clock: () -> Date
    private var saveTask: Task<Void, Never>?
    private var saveGeneration = 0

    init(sync: SyncEngine, sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
         clock: @escaping () -> Date = Date.init) {
        self.sync = sync
        self.sleep = sleep
        self.clock = clock
    }

    /// The band has pages to write on.
    var isShown: Bool { !window.isEmpty }

    /// A held page (of the window, or one that left it and is not written yet).
    func page(_ id: String) -> InkPage? { slots[id]?.page }

    /// The pages with changes not written yet: the window's in order, then the held ones.
    var dirtyPageIds: [String] {
        let shown = window.pageIds
        return shown.filter { slots[$0]?.dirty == true } + slots.keys.filter { slots[$0]?.dirty == true && !shown.contains($0) }.sorted()
    }

    // MARK: The window

    /// The screen shows these bands (the heading's window of the joined path, the one page's band; `.empty` for a month, a year or
    /// the desk). The pages that leave are written first; one that cannot be written stays here, out of sight, until it is. The
    /// pages that come are read, and fetched from iCloud as the grid's are.
    func show(_ asked: BandInkWindow) {
        let next = isOn() ? asked : .empty
        guard !savePaused else {
            wanted = next
            return
        }
        guard next != window else { return }
        let before = Set(window.pageIds)
        let after = Set(next.pageIds)
        if !before.isSubset(of: after) { saveAll() }
        var arriving: [String] = []
        for id in next.pageIds where !before.contains(id) {
            arriving.append(id)
            // A page still held keeps its unwritten lines; what the file holds is merged in.
            if var held = slots[id] {
                held.page = InkPage.merge(held.page, read(id))
                slots[id] = held
            } else {
                slots[id] = PageSlot(page: read(id))
            }
        }
        window = next
        letGo()
        changed()
        if !arriving.isEmpty, writes { sync.pagesOpened(arriving) }
    }

    /// The window's pages read again (after an import, or the account's answer): a page with unwritten lines keeps them.
    func reload() {
        guard !savePaused, !window.isEmpty else { return }
        collect?()
        for id in window.pageIds {
            guard var slot = slots[id] else { continue }
            let loaded = read(id)
            slot.page = slot.dirty ? InkPage.merge(slot.page, loaded) : loaded
            slots[id] = slot
        }
        changed()
    }

    private func read(_ id: String) -> InkPage {
        let loaded = loader?(id) ?? sync.load(id)
        guard loaded.pageId == id else {
            // A file that names another page is never taken for this one (nor written over it: the save merges with the file).
            fault("read: \(id) holds \(loaded.pageId)")
            return InkPage.empty(pageId: id)
        }
        return loaded
    }

    /// The pages out of the window that have nothing left to write go.
    private func letGo() {
        let shown = Set(window.pageIds)
        slots = slots.filter { shown.contains($0.key) || $0.value.dirty }
    }

    private func changed() {
        latest = nil
        version += 1
        measure()
        onChange?()
    }

    private func measure() {
        var bottom: CGFloat?
        for page in window.pages {
            let cells = Set(BandInkLayout.cells(of: page.band).map(\.key))
            guard let held = slots[page.pageId]?.page else { continue }
            for stroke in held.strokes.values where held.deleted[stroke.id] == nil && cells.contains(stroke.cell) {
                bottom = max(bottom ?? 0, stroke.bottom)
            }
        }
        if bottom != inkBottom { inkBottom = bottom }
    }

    // MARK: The canvas

    /// The window's pages as one page for the canvas's ledger: every line, tombstone and unknown item under its page's name (as
    /// `SpanComposer.compose` names them; a stored name that is itself a window name stays out).
    func ledgerPage() -> InkPage {
        var out = InkPage(pageId: BandInkPaper.virtualPageId)
        for id in window.pageIds {
            guard let page = slots[id]?.page else { continue }
            out.updatedAt = max(out.updatedAt, page.updatedAt)
            for (key, time) in page.deleted.sorted(by: { $0.key < $1.key }) where !SpanGuard.isWindowName(key) {
                out.deleted[aliases.name(of: key, page: id)] = time
            }
            for key in page.strokes.keys.sorted() where page.deleted[key] == nil && !SpanGuard.isWindowName(key) {
                guard var stroke = page.strokes[key], stroke.id == key, !SpanGuard.isWindowName(stroke.cell.raw) else { continue }
                stroke.id = aliases.name(of: key, page: id)
                stroke.cell = SpanName.prefixed(stroke.cell, page: id)
                out.strokes[stroke.id] = stroke
            }
        }
        return out
    }

    /// The pages whose steps the canvas's ↶ ↷ forget now (once).
    func takeForgotten() -> Set<String> {
        defer { forgotten = [] }
        return forgotten
    }

    /// The canvas's ledger changed: its journal's lines and tombstones go to their own pages, in this turn. `ledgerPage` is the
    /// ledger's page after the change, `epoch` and `version` those it was loaded with. Nothing of an earlier epoch is taken. A page
    /// that left the window meanwhile is read and held until it is written, so its line is not lost. True when a page changed.
    @discardableResult
    func canvasWrote(_ journal: [SpanJournalEntry], ledgerPage: InkPage, epoch madeIn: Int, version of: Int) -> Bool {
        guard !savePaused, madeIn == epoch else { return false }
        latest = of == version ? ledgerPage : nil
        guard !journal.isEmpty else { return false }
        let real = aliases.restored(journal)
        for name in SpanComposer.unroutedNames(in: real, aliases: .empty) { fault("unrouted: \(name)") }
        var changedPages = false
        for delta in SpanComposer.deltas(from: real, epoch: madeIn, aliases: .empty) where take(delta) { changedPages = true }
        guard changedPages else { return false }
        measure()
        onOwnInk?(clock())
        scheduleSave()
        return true
    }

    private func take(_ delta: PageDelta) -> Bool {
        switch CardPageKey.kind(of: delta.pageId) {
        case .bandWeek, .bandDay: break
        case .dayCard, .eventCard, nil:
            fault("not a band's page: \(delta.pageId)")
            return false
        }
        var slot = slots[delta.pageId] ?? PageSlot(page: read(delta.pageId))
        var page = SpanComposer.apply(delta, to: slot.page)
        guard page != slot.page else { return false }
        page.updatedAt = Self.raised(page.updatedAt, over: slot.page.updatedAt, now: InkPage.itemClock(clock()))
        slot.page = page
        slot.dirty = true
        slot.added.formUnion(delta.added.map(\.id))
        // The marks of the save order, as the grid's (`SpanSession.deliver`, D8).
        if !delta.added.isEmpty {
            slot.addedSinceSave = true
            if let group = delta.group { slot.destinationGroups.insert(group) }
        }
        if !delta.removed.isEmpty, let group = delta.group { slot.sourceGroups.insert(group) }
        slots[delta.pageId] = slot
        return true
    }

    /// 約束 9: `max(updatedAt + 1, now)`.
    static func raised(_ value: Int, over before: Int, now: Int64) -> Int {
        max(value, before < Int.max ? before + 1 : before, Int(min(max(now, 0), 999_999_999_999_999)))
    }

    /// Lines put on a page of the band from outside its canvas (`BandRestore`, P-7), written at once: the ids it could write, that is
    /// all of `strokes` or none (then nothing of them stays here either). The page need not be in the window.
    func addAndSave(_ strokes: [InkStroke], to pageId: String) -> Bool {
        guard !savePaused, isOn(), !strokes.isEmpty, writes else { return false }
        switch CardPageKey.kind(of: pageId) {
        case .bandWeek, .bandDay: break
        case .dayCard, .eventCard, nil: return false
        }
        collect?()
        let before = slots[pageId]
        var slot = before ?? PageSlot(page: read(pageId))
        let earlier = slot.page.strokes
        // A line that is there already (`BandRestore.copyId`) takes no more room.
        let incoming = strokes.filter { earlier[$0.id] == nil }.count
        guard StrokeBudget.accepted(incoming: incoming, count: slot.page.budgetCount) == incoming else { return false }
        let was = slot.page.updatedAt
        for stroke in strokes { slot.page.add(stroke) }
        guard strokes.allSatisfy({ slot.page.isLive($0.id) }) else { return false }
        slot.page.updatedAt = Self.raised(slot.page.updatedAt, over: was, now: InkPage.itemClock(clock()))
        slot.dirty = true
        slot.added.formUnion(strokes.map(\.id))
        slots[pageId] = slot
        guard writeInOrder([pageId]).isEmpty else {
            // Not written: the lines are taken out again (their originals stay where they are), the rest of the page as it was.
            if var now = slots[pageId] {
                for stroke in strokes {
                    now.page.strokes[stroke.id] = earlier[stroke.id]
                    if before?.added.contains(stroke.id) != true { now.added.remove(stroke.id) }
                }
                now.dirty = before?.dirty ?? false
                slots[pageId] = now
            }
            letGo()
            changed()
            return false
        }
        letGo()
        changed()
        return true
    }

    /// A line of this id was erased on `pageId`: one of the same id never comes back there.
    func isErased(_ id: String, on pageId: String) -> Bool { (slots[pageId]?.page ?? read(pageId)).deleted[id] != nil }

    // MARK: Saving

    /// `saveAll()` 1.5 s after the last call.
    private func scheduleSave() {
        guard !savePaused else { return }
        cancelSave()
        let generation = saveGeneration
        saveTask = Task { @MainActor [weak self] in
            guard let sleep = self?.sleep else { return }
            await sleep(Self.saveDelay)
            guard let self, !Task.isCancelled, generation == self.saveGeneration else { return }
            self.saveAll()
        }
    }

    private func cancelSave() {
        saveTask?.cancel()
        saveTask = nil
        saveGeneration += 1
    }

    /// Every changed page written now: what the canvas holds first, then the safety net, then the pages. The ids of the pages that
    /// could not be written (they stay changed, and are written at the next save).
    @discardableResult
    func saveAll() -> [String] {
        cancelSave()
        guard !savePaused, writes else { return [] }
        collect?()
        catchInNet()
        // `collect` may have started the timer again for what is written now.
        cancelSave()
        let failed = writeInOrder(dirtyPageIds)
        letGo()
        return failed
    }

    /// `ids` written in the grid's order (D8, `SpanSession.saveDirtyPages`): the pages that got lines first; a page that lost lines to a
    /// move across pages (one undo group) only after the group's destination was written, and not at all while that page could not be
    /// — two copies on the disk rather than none, should the app end here. The ones not written.
    private func writeInOrder(_ ids: [String]) -> [String] {
        let dirty = dirtyPageIds
        var attempted: [String: Bool] = [:]
        var inProgress: Set<String> = []
        func attempt(_ id: String) -> Bool {
            if let done = attempted[id] { return done }
            // Two moves in opposite directions point back here: the first page asked goes first.
            guard inProgress.insert(id).inserted else { return true }
            defer { inProgress.remove(id) }
            if let groups = slots[id]?.sourceGroups, !groups.isEmpty {
                for other in dirty where other != id && slots[other]?.destinationGroups.isDisjoint(with: groups) == false {
                    guard attempt(other) else {
                        record("not saved \(id): the destination \(other) of its move could not be saved (D8)")
                        attempted[id] = false
                        return false
                    }
                }
            }
            let ok = persist(id)
            attempted[id] = ok
            return ok
        }
        let order = ids.filter { slots[$0]?.addedSinceSave == true } + ids.filter { slots[$0]?.addedSinceSave != true }
        return order.filter { !attempt($0) }
    }

    /// One page through the one save of the screen (`PageSlot.persist`: the guard, then the engine).
    private func persist(_ id: String) -> Bool {
        guard let slot = slots[id] else { return true }
        let outcome = PageSlot.persist(slot.page, added: slot.added, mode: .release,
                                       willWrite: { [weak self] repaired in self?.slots[id]?.page = repaired },
                                       write: { [sync] page in try sync.save(page) })
        switch outcome {
        case .saved:
            written(id)
        case .repaired(let stripped, let dropped):
            written(id)
            fault("repaired \(id): stripped \(stripped.joined(separator: ",")), dropped \(dropped.joined(separator: ","))")
        case .refused:
            fault("refused \(id)")
            onSaveFailed?("")
        case .failed(let text):
            record("failed \(id)")
            onSaveFailed?(text)
        }
        return outcome.wrote
    }

    /// The page is on the disk: nothing of it waits any more, the marks of the save order neither.
    private func written(_ id: String) {
        slots[id]?.dirty = false
        slots[id]?.addedSinceSave = false
        slots[id]?.destinationGroups = []
        slots[id]?.sourceGroups = []
    }

    /// The safety net (B_DESIGN.md §2.4 5 (c)): what the ledger holds under a page's name and the page does not is merged into it —
    /// a union with the tombstones, so it loses nothing and brings nothing erased back. Every change was handed over in its own
    /// turn, so it finds something only after a fault, which is recorded.
    private func catchInNet() {
        guard let ledger = latest else { return }
        var ranges: [String: InkPage] = [:]
        for (name, time) in ledger.deleted {
            guard let owner = SpanName.split(aliases.original(name)) else { continue }
            ranges[owner.page, default: InkPage(pageId: owner.page)].deleted[owner.local] = time
        }
        for (name, stroke) in ledger.strokes where ledger.deleted[name] == nil {
            guard let owner = SpanName.split(aliases.original(name)) else { continue }
            var real = stroke
            real.id = owner.local
            real.cell = SpanName.strip(stroke.cell)
            ranges[owner.page, default: InkPage(pageId: owner.page)].strokes[owner.local] = real
        }
        for (id, range) in ranges.sorted(by: { $0.key < $1.key }) {
            guard var slot = slots[id] else { continue }
            let merged = InkPage.merge(slot.page, range)
            guard merged.pageId == id, merged.contentDiffers(from: slot.page) else { continue }
            record("safety net: \(id)")
            let was = slot.page.updatedAt
            slot.page = merged
            slot.page.updatedAt = Self.raised(merged.updatedAt, over: was, now: InkPage.itemClock(clock()))
            slot.dirty = true
            slots[id] = slot
        }
    }

    // MARK: From iCloud

    /// `SyncEngine.onRemoteUpdate`: a held page takes the update merged with its unwritten lines. True when the page changed.
    @discardableResult
    func applyRemote(_ updated: InkPage) -> Bool {
        guard slots[updated.pageId] != nil else { return false }
        // The line the canvas holds and has not told of is of this page as it was: taken in first.
        collect?()
        guard var slot = slots[updated.pageId] else { return false }
        let merged = InkPage.merge(slot.page, updated)
        guard merged.pageId == updated.pageId, merged.contentDiffers(from: slot.page) || merged.updatedAt != slot.page.updatedAt else { return false }
        let shows = merged.contentDiffers(from: slot.page) && window.pageIds.contains(updated.pageId)
        slot.page = merged
        if merged.contentDiffers(from: updated) {
            slot.dirty = true
            slots[updated.pageId] = slot
            scheduleSave()
        } else {
            slots[updated.pageId] = slot
        }
        if shows { changed() }
        return true
    }

    /// `SyncEngine.onRemoteDelete` (another device's 「全て消す」): the page empties, its unwritten lines with it, as the erase was for
    /// every device; ↶ ↷ forget it. The other pages keep theirs.
    @discardableResult
    func remoteDeleted(_ pageId: String) -> Bool {
        guard slots[pageId] != nil else { return false }
        collect?()
        slots[pageId] = PageSlot(page: InkPage.empty(pageId: pageId))
        forgotten.insert(pageId)
        letGo()
        changed()
        return true
    }

    // MARK: Erasing

    /// 「この端末の手書きを全て消す」: every page empties unsaved, the timer stops, and the canvas is of a new epoch.
    func eraseAll() {
        cancelSave()
        slots = [:]
        for id in window.pageIds { slots[id] = PageSlot(page: InkPage.empty(pageId: id)) }
        epoch += 1
        changed()
    }

    /// 「消して始める」 before the engine's `await`: every page goes unsaved and none is read, written or shown until the answer
    /// (`endEraseAndStart()`), so nothing of the account before reaches the new one.
    func beginEraseAndStart() {
        cancelSave()
        if !savePaused { wanted = window }
        savePaused = true
        slots = [:]
        window = .empty
        epoch += 1
        changed()
    }

    /// The answer came back and the screen's page was read again: the band's pages are read from the store of now.
    func endEraseAndStart() {
        guard savePaused else { return }
        savePaused = false
        if let next = wanted {
            wanted = nil
            show(next)
        }
    }

    // MARK: Records

    private func fault(_ message: String) {
        record(message)
        SpanSession.onFault(message)
    }

    private func record(_ message: String) {
        records.append(message)
        if records.count > 50 { records.removeFirst(records.count - 50) }
        #if DEBUG
        NSLog("band ink session: %@", message)
        #endif
    }
}

// MARK: - The model

/// The band's ledger and what its canvas asks of it (the frozen `InkLedger` on the joined path's footing: every id carries its
/// page, only live lines are tombstoned, and lines are erased only with the eraser): the drawing to show, a change of the canvas
/// taken in and handed to the session at once, the lasso, the dots of a finger's tap, and ↶ ↷ as one surface of the screen's line.
/// Whatever would replace the drawing waits while a pen is on the band and 0.3 s after it lifted (PencilKit tells of a line after
/// its End), and the canvas is read first.
@MainActor
final class BandInkModel: ObservableObject {
    /// The lasso's lines and their bounds (lu of the window).
    struct Selection: Equatable {
        var ids: [String]
        var bounds: CGRect
    }

    let session: BandInkSession
    private(set) var ledger: InkLedger
    private(set) var paper: BandInkPaper
    @Published private(set) var selection: Selection?
    /// `BandInkSession.inkBottom`, taken over only while nobody writes, on the band or on the paper under it (`holds`): the band's height
    /// never changes under a line.
    @Published private(set) var inkBottom: CGFloat?
    /// Someone writes on the paper, or did a moment ago (`WritingHold.isHeld`): the band's height waits (`paperRested`).
    var holds: () -> Bool = { false }
    /// The screen holds an event (`InkCanvasView.holdForEvent`).
    var holdsEvent: () -> Bool = { false }
    /// The selection changed (the lasso's box).
    var onSelection: ((CGRect?) -> Void)?
    /// The eraser took lines away and has left the band: how many (the toolbar's eraser goes back to the pen, as on the paper).
    var onEraseEnded: ((Int) -> Void)?
    /// The canvas shows this drawing (it holds it when this returns).
    var showDrawing: ((PKDrawing) -> Void)?
    /// What the canvas holds now.
    var heldDrawing: (() -> PKDrawing?)?
    /// What waited for the pen may move now (the canvas's place, which follows the paper's).
    var onRest: (() -> Void)?
    /// The ledger took a change of the canvas: the new lines' ids (none: an erasure).
    var onTaken: (([String]) -> Void)?
    /// Where the eraser went on the canvas (1.7's wide erase, `EraserWayRecorder`): what it came to is erased, however many lines.
    var eraserWays: (() -> [EraserWay])?
    /// A new step (a line, an erasure, a move): the screen's line of ↶ ↷ takes the band.
    var onStepped: (() -> Void)?
    /// `canUndo` or `canRedo` may have changed.
    var onHistory: (() -> Void)?
    /// A page's stroke budget (K-9): 15,000 reached, or a new line refused at 19,000.
    var onStrokeBudget: ((ScreenPaths.StrokeNotice, String) -> Void)?
    /// The tallest the band grows (lu): a line centred below it was drawn outside the band and is dropped (the canvas sets it).
    var maxDepth: CGFloat = BandInkPaper.depth

    private(set) var penDown = false
    private var settling = false
    private var settleGeneration = 0
    private var waiting: [Step] = []
    private var loadedVersion = -1
    private var loadedEpoch = -1
    /// The tool of the last change (PencilKit may tell of an erasure when the tool has gone back to the pen).
    private var tool: CanvasTool = .ink(InkPresets.defaultPen)
    private var touchedWithEraser = false
    private var moving = false
    private var recentAdds: [(at: TimeInterval, id: String)] = []
    /// The last finger's tap that was told (its place in the window's lu, when by the clock of the lines): PencilKit may tell of its
    /// dot only after it.
    private var tap: (point: CGPoint, zoom: CGFloat, at: Int, marks: [TouchMark]?)?
    /// 1.9 (§3.2): the dot that a writing finger's tap on a bar drew. The finger's next stroke may turn the bar's card back (`LateStroke`), so
    /// the dot stays until the screen says that none came (`take`). The tap's card holds this, the model does not: with the card it is gone,
    /// and no later tap can take a letter by it.
    struct TapsDot {
        /// The page, and where on it: the window may show others until then.
        fileprivate let pageId: String
        fileprivate let point: CGPoint
        fileprivate let zoom: CGFloat
        /// When the tap was told (`uptime`, and the clock of the lines).
        fileprivate let at: TimeInterval
        fileprivate let told: Int
        /// What the tap's touches may have left, seen from the page (`TouchMark`; nil: not known).
        fileprivate let marks: [TouchMark]?
    }

    /// Of the tap on a bar that is told now; nil at any other time (`barTapped`).
    private(set) var tapsDot: TapsDot?
    private var erased = 0
    private var erasedAt: TimeInterval?

    private let deviceId: String?
    private let nowMs: () -> Int
    private let uptime: () -> TimeInterval
    private let sleep: @MainActor (TimeInterval) async -> Void

    private enum Step { case undo, redo }

    init(session: BandInkSession, deviceId: String? = nil, nowMs: @escaping () -> Int = { InkLedger.wallClockMs() },
         uptime: @escaping () -> TimeInterval = { CACurrentMediaTime() },
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }) {
        self.session = session
        self.deviceId = deviceId
        self.nowMs = nowMs
        self.uptime = uptime
        self.sleep = sleep
        let paper = BandInkPaper(session.window)
        self.paper = paper
        ledger = InkLedger(page: InkPage(pageId: BandInkPaper.virtualPageId), layout: paper, deviceId: deviceId)
        load()
        session.collect = { [weak self] in self?.collect() }
        session.onChange = { [weak self] in self?.refresh() }
    }

    // MARK: The drawing

    /// The ledger's drawing, for a canvas that starts; it then holds it.
    func drawing() -> PKDrawing { ledger.drawing() }

    /// The canvas holds `drawing` (it showed the ledger's).
    func bind(_ drawing: PKDrawing) { ledger.bind(to: drawing) }

    /// The drawing of the ledger now, as the canvas shows it (the tests write on it).
    var shown: PKDrawing { heldDrawing?() ?? ledger.drawing() }

    /// The live lines of the window (window names).
    var liveIds: [String] { ledger.page.liveStrokeIds }

    /// A pen or the wait after it: nothing replaces the drawing or moves the canvas.
    var isBusy: Bool { penDown || settling || moving }

    /// The lasso's lines are off the canvas, following the pen.
    var isMoving: Bool { moving }

    /// The lasso's lines.
    var selectedStrokes: [InkStroke] { ledger.strokes(ids: selection?.ids ?? []) }

    private func takeHeight() {
        guard !isBusy, !holds(), session.inkBottom != inkBottom else { return }
        inkBottom = session.inkBottom
    }

    /// Nobody writes on the paper any more (`WritingHold.onRest`).
    func paperRested() { takeHeight() }

    /// The session's window or a page changed from outside: shown now, or when the pen has left.
    func refresh() {
        guard session.version != loadedVersion, !isBusy else { return }
        collect()
        load()
        present()
    }

    private func load() {
        let next = BandInkPaper(session.window)
        let page = session.ledgerPage()
        if session.epoch != loadedEpoch || next.window.pageIds != paper.window.pageIds { tap = nil }
        if session.epoch != loadedEpoch {
            _ = session.takeForgotten()
            ledger = InkLedger(page: page, layout: next, deviceId: deviceId)
            ledger.nowMs = nowMs
            ledger.ownerId = { cell in
                SpanName.prefixed(id: InkStroke.newId(), page: SpanName.split(cell.raw)?.page ?? "")
            }
            recentAdds = []
        } else {
            let left = Set(paper.window.pageIds).subtracting(next.window.pageIds)
            ledger.pruneHistory(touching: left.union(session.takeForgotten()))
            ledger.reload(page: page, keepHistory: true)
            ledger.adopt(next)
        }
        paper = next
        loadedVersion = session.version
        loadedEpoch = session.epoch
        takeHeight()
    }

    /// The ledger's drawing goes on the canvas; the selection keeps its lines that are still there.
    private func present() {
        showDrawing?(ledger.drawing())
        reselect()
        onHistory?()
    }

    // MARK: The canvas changed

    /// The canvas's drawing changed by the person's hand: the lines of nowhere and those over a page's budget leave it, the ledger
    /// takes the rest, and the session has them before this returns. True when a page changed.
    @discardableResult
    func canvasChanged(_ drawing: PKDrawing, tool now: CanvasTool) -> Bool {
        tool = now
        guard !moving else { return false }
        return take(drawing)
    }

    private func take(_ drawing: PKDrawing) -> Bool {
        var drawing = drawing
        var rebuild = false
        let screened = screen(drawing)
        if let kept = screened.kept {
            drawing = kept
            rebuild = true
        }
        let change = ledger.applyCanvasChange(drawing, allowRemovals: tool.isEraser || touchedWithEraser, ways: eraserWays?() ?? [])
        onTaken?(change.added.map(\.id))
        let wrote = handOver()
        if !change.isEmpty {
            let at = uptime()
            for stroke in change.added { recentAdds.append((at: at, id: stroke.id)) }
            recentAdds.removeAll { $0.at < at - Self.recentAddWindow }
        }
        // A line that was refused, or one the canvas lost without the eraser: the canvas shows what the ledger holds.
        if rebuild || change.needsRebuild { showDrawing?(ledger.drawing()) }
        guard !change.isEmpty else { return false }
        if !change.removedIds.isEmpty {
            erased += change.removedIds.count
            erasedAt = uptime()
            reselect()
        }
        for page in screened.crossed(change.added) { onStrokeBudget?(.many, page) }
        stepped()
        return wrote
    }

    /// The journal goes to the session (and leaves the ledger), with the ledger's page as it is now.
    @discardableResult
    private func handOver() -> Bool {
        let journal = ledger.journal
        ledger.journal = []
        defer { takeHeight() }
        return session.canvasWrote(journal, ledgerPage: ledger.page, epoch: loadedEpoch, version: loadedVersion)
    }

    private func stepped() {
        onStepped?()
        onHistory?()
    }

    /// What the canvas holds and has not told of (before a save, or before its drawing is replaced). Not while its lines are being
    /// moved by the lasso (they are off the canvas, the ledger still has them).
    private func collect() {
        guard !moving, let drawing = heldDrawing?() else { return }
        _ = take(drawing)
    }

    private struct Screened {
        var kept: PKDrawing?
        /// The budget counts of the pages before the new lines.
        var before: [String: Int] = [:]

        /// The pages the new lines took over the notice.
        func crossed(_ added: [InkStroke]) -> [String] {
            var counts: [String: Int] = [:]
            for stroke in added {
                if let page = SpanName.split(stroke.id)?.page { counts[page, default: 0] += 1 }
            }
            return counts.keys.sorted().filter { page in
                guard let was = before[page] else { return false }
                return StrokeBudget.crossesNotice(from: was, to: was + (counts[page] ?? 0))
            }
        }
    }

    /// The new lines (those the ledger did not build) centred outside the band, a tap's late dots, and those over their page's budget
    /// (the newest go, K-9), are taken off.
    private func screen(_ drawing: PKDrawing) -> Screened {
        var out = Screened()
        let strokes = drawing.strokes
        var keep = [Bool](repeating: true, count: strokes.count)
        var fresh: [String: [Int]] = [:]
        for (index, (stroke, id)) in zip(strokes, ledger.ids(of: strokes)).enumerated() where id == nil {
            let box = StrokeGeometry.paperBounds(of: stroke)
            let center = CGPoint(x: box.midX, y: box.midY)
            let began = Int((stroke.path.creationDate.timeIntervalSince1970 * 1000).rounded())
            // A tap's dot told after the tap is no line of anyone's (under a pen the canvas keeps its drawing: `rest` takes it).
            guard center.x.isFinite, center.y.isFinite, center.x >= 0, center.x <= paper.size.width, center.y >= 0, center.y <= maxDepth,
                  penDown || !isDotOfTheTap(box, began: began, from: stroke.path.first?.location.applying(stroke.transform)), let page = paper.window.page(atX: center.x) else {
                keep[index] = false
                continue
            }
            fresh[page.pageId, default: []].append(index)
        }
        for (page, indices) in fresh.sorted(by: { $0.key < $1.key }) {
            let before = session.page(page)?.budgetCount ?? 0
            out.before[page] = before
            let accepted = StrokeBudget.accepted(incoming: indices.count, count: before)
            guard accepted < indices.count else { continue }
            for index in indices.suffix(indices.count - accepted) { keep[index] = false }
            onStrokeBudget?(.full, page)
        }
        if keep.contains(false) {
            out.kept = PKDrawing(strokes: strokes.enumerated().filter { keep[$0.offset] }.map(\.element))
        }
        return out
    }

    // MARK: The pen

    /// A pen or a writing finger is on the band (PencilKit's Begin, the lasso's touch).
    func penTouched() {
        penDown = true
        settling = false
        settleGeneration += 1
        touchedWithEraser = tool.isEraser
    }

    /// The tool the next touch writes with.
    func toolChanged(_ now: CanvasTool) {
        tool = now
    }

    /// It lifted: what waited comes after the settle wait (`InkCanvasView.settleDelay`).
    func penLifted() {
        guard penDown else { return }
        penDown = false
        settling = true
        settleGeneration += 1
        let generation = settleGeneration
        settle = Task { @MainActor [weak self] in
            guard let sleep = self?.sleep else { return }
            await sleep(InkCanvasView.settleDelay)
            guard let self, self.settleGeneration == generation else { return }
            self.rest()
        }
    }

    /// Whose the receivers above are (`showDrawing` and the rest).
    private var canvasOwner: ObjectIdentifier?

    /// A canvas begins to show the model (before it gives its receivers). One that was there still and has not gone yet is taken leave
    /// of first, so nothing it holds is lost.
    func canvasCame(owner: AnyObject) {
        let next = ObjectIdentifier(owner)
        if canvasOwner != nil, canvasOwner != next { takeLeave() }
        canvasOwner = next
    }

    /// The canvas goes away (a month or a year opens, the screen closes). One whose place another has taken leaves the new one's
    /// receivers alone (SwiftUI may take the old view down after it made the new one).
    func canvasGone(owner: AnyObject) {
        guard canvasOwner == ObjectIdentifier(owner) else { return }
        canvasOwner = nil
        takeLeave()
    }

    /// What the canvas holds is taken first, and no pen is on it any more.
    private func takeLeave() {
        cancelMove()
        penDown = false
        settling = false
        settleGeneration += 1
        collect()
        tap = nil
        touchedWithEraser = false
        waiting = []
        showDrawing = nil
        heldDrawing = nil
        onRest = nil
        onTaken = nil
        eraserWays = nil
        onSelection = nil
        clearSelection()
        refresh()
    }

    private var settle: Task<Void, Never>?

    /// The end of the settle wait (the tests).
    func settled() async { await settle?.value }

    private func rest() {
        settling = false
        collect()
        removeLateDots()
        touchedWithEraser = false
        refresh()
        let steps = waiting
        waiting = []
        for step in steps {
            switch step {
            case .undo: undoStep()
            case .redo: redoStep()
            }
        }
        takeHeight()
        onRest?()
        if erased > 0 {
            let count = erased
            erased = 0
            onEraseEnded?(count)
        }
    }

    // MARK: ↶ ↷ (one surface of `SurfaceUndoBook`)

    var canUndo: Bool { ledger.canUndo && session.isShown }
    var canRedo: Bool { ledger.canRedo && session.isShown }

    /// ↶ on the band: its newest step. While a pen is on it, when it has left. False: nothing to undo.
    @discardableResult
    func undoStep() -> Bool { step(.undo, possible: canUndo) { ledger.undo() } }

    @discardableResult
    func redoStep() -> Bool { step(.redo, possible: canRedo) { ledger.redo() } }

    private func step(_ step: Step, possible: Bool, _ perform: () -> PKDrawing?) -> Bool {
        guard possible else { return false }
        if isBusy {
            waiting.append(step)
            return true
        }
        collect()
        guard perform() != nil else { return false }
        handOver()
        present()
        return true
    }

    // MARK: The lasso (the band only)

    /// The bounds (lu of the window) of the live lines among `ids`.
    func bounds(of ids: [String]) -> CGRect? { ledger.paperBounds(ids: ids) }

    /// The live lines at least half inside `polygon` (the paper's rule).
    func select(inside polygon: [CGPoint]) {
        guard let area = LassoGeometry.bounds(of: polygon) else { return }
        collect()
        let ids = ledger.page.liveStrokes.filter { stroke in
            guard let cell = paper.cells[stroke.cell], let box = stroke.paperBounds(cellOrigin: cell.origin),
                  !(box.maxX < area.minX || box.minX > area.maxX || box.maxY < area.minY || box.minY > area.maxY) else { return false }
            return LassoGeometry.strokeInLasso(points: stroke.paperPoints(cellOrigin: cell.origin), polygon: polygon, bounds: area)
        }.map(\.id)
        setSelection(ids)
    }

    func clearSelection() { setSelection([]) }

    private func setSelection(_ ids: [String]) {
        let live = ledger.strokes(ids: ids).map(\.id)
        let next = ledger.paperBounds(ids: live).map { Selection(ids: live, bounds: $0) }
        guard next != selection else { return }
        selection = next
        onSelection?(next?.bounds)
    }

    private func reselect() {
        if let selection { setSelection(selection.ids) }
    }

    /// The lasso drags the lines: they leave the canvas (the ledger keeps them) and are returned for their picture. Empty: none.
    func beginMove() -> [InkStroke] {
        guard let selection else { return [] }
        collect()
        let strokes = ledger.strokes(ids: selection.ids)
        guard !strokes.isEmpty else { return [] }
        let hidden = Set(strokes.map(\.id))
        moving = true
        if let drawing = heldDrawing?() {
            showDrawing?(PKDrawing(strokes: drawing.strokes.filter { ledger.id(of: $0).map { !hidden.contains($0) } ?? true }))
        }
        return strokes
    }

    /// The drag was cancelled: the lines are where they were.
    func cancelMove() {
        guard moving else { return }
        moving = false
        showDrawing?(ledger.drawing())
        catchUp()
    }

    /// The drag ended `delta` (lu) away: copies with new ids there, tombstones here, one step (K-2). False when nothing moved.
    @discardableResult
    func moveSelection(by delta: CGVector) -> Bool {
        if !moving { collect() }
        moving = false
        if session.version != loadedVersion {
            // The pages changed under the drag (an update, a deletion): only the lines that are still there move, so a line another
            // device erased is not copied back. The canvas first holds the ledger's lines again.
            showDrawing?(ledger.drawing())
            load()
            present()
        }
        let result = ledger.moveStrokes(ids: selection?.ids ?? [], by: delta)
        showDrawing?(ledger.drawing())
        defer { catchUp() }
        guard !result.change.isEmpty else {
            reselect()
            return false
        }
        handOver()
        setSelection(result.newIds)
        stepped()
        return true
    }

    /// 「削除」 of the lasso's lines, one step.
    @discardableResult
    func deleteSelection() -> Bool {
        guard let selection, !moving else { return false }
        collect()
        let change = ledger.removeStrokes(ids: selection.ids)
        setSelection([])
        guard !change.isEmpty else { return false }
        handOver()
        showDrawing?(ledger.drawing())
        stepped()
        return true
    }

    private func catchUp() {
        guard !isBusy else { return }
        refresh()
    }

    // MARK: A finger's tap with 「指でも書く」

    /// How long a line this canvas added may still be a tap's dot (the paper's `recentAddWindow`, `singleTapDotWindow`).
    static let recentAddWindow: TimeInterval = 2
    static let dotWindow: TimeInterval = 1

    /// The eraser took a line away within the last second (the touch of the tap that is told now).
    var erasedJustNow: Bool { erasedAt.map { uptime() - $0 < Self.dotWindow } ?? false }

    /// The dots a finger's taps drew at `point` (lu) go, as one step: lines of the last second, at most 16 pt across, within 24 pt
    /// (the paper's rule, `InkCanvasView.Coordinator.dotStrokeIds`). The tap may be told before PencilKit tells of its dot (a day's
    /// band waits for no second tap; a double tap's dots both come after it): it is kept, and such a dot goes as it comes.
    /// `told`: when the tap was, if not now. 1.9: `marks`, what the tap's own touches may have left: that goes, and no other small stroke.
    func removeDots(near point: CGPoint, zoom: CGFloat, within window: TimeInterval? = nil, told: Int? = nil, marks: [TouchMark]? = nil) {
        let z = max(zoom, 0.0001)
        tap = (point, z, told ?? nowMs(), marks)
        collect()
        if let marks { return remove(strokes(of: marks, zoom: z)) }
        let cutoff = uptime() - (window ?? Self.dotWindow)
        remove(recentAdds.filter { $0.at >= cutoff }.map(\.id).filter { id in
            ledger.page.isLive(id) && ledger.paperBounds(of: id).map { Self.isDot($0, near: point, zoom: z) } ?? false
        })
    }

    /// 1.9: a writing finger tapped a bar at `point` (lu): `open` has the tap's dot as `tapsDot`, and nobody after it.
    func barTapped(at point: CGPoint, zoom: CGFloat, marks: [TouchMark]? = nil, open: () -> Void) {
        tapsDot = paper.window.page(atX: point.x).map { page in
            TapsDot(pageId: page.pageId, point: CGPoint(x: point.x - page.origin, y: point.y), zoom: zoom, at: uptime(), told: nowMs(),
                    marks: marks?.map { $0.onPage(at: page.origin) })
        }
        defer { tapsDot = nil }
        open()
    }

    /// No stroke came after the tap of `dot`: it goes, as it would have at the tap, if its page is still here. What began after the tap is the
    /// person's (the Pencil that came through the card), but for the dot of a second tap in the same place (`again`; `marks`: both taps', of
    /// the point and the zoom given).
    func take(_ dot: TapsDot?, again: Bool = false, marks: (CGPoint, CGFloat) -> [TouchMark]? = { _, _ in nil }) {
        guard let dot, let page = paper.window.pages.first(where: { $0.pageId == dot.pageId }) else { return }
        let point = CGPoint(x: dot.point.x + page.origin, y: dot.point.y)
        removeDots(near: point, zoom: dot.zoom, within: uptime() - dot.at + Self.dotWindow, told: again ? nil : dot.told,
                   marks: again ? marks(point, dot.zoom) : dot.marks?.map { $0.onPage(at: -page.origin) })
    }

    /// The tap that is told now opens nothing.
    func takeTapsDot() { take(tapsDot) }

    private static func isDot(_ box: CGRect, near point: CGPoint, zoom z: CGFloat) -> Bool {
        box.width <= 16 / z && box.height <= 16 / z && hypot(box.midX - point.x, box.midY - point.y) <= 24 / z
    }

    /// A line that began at `began` (ms, PencilKit's own time of it) with the last tap, and is its dot. What began after the tap is
    /// the person's, the Pencil's own dot too.
    private func isDotOfTheTap(_ box: CGRect, began: Int, from start: CGPoint?) -> Bool {
        // 1.9: with the touches known, theirs alone; it is taken in, and goes as a step of ↶ (`removeLateDots`), when it went as far as a stroke.
        if let tap, let marks = tap.marks {
            return start.map { start in marks.contains { $0.moved < WrittenPair.movement && $0.distance(t: began, from: start, zoom: tap.zoom) != nil } } ?? false
        }
        guard let tap, began <= tap.at, began >= tap.at - Int(Self.recentAddWindow * 1000) else { return false }
        return Self.isDot(box, near: tap.point, zoom: tap.zoom)
    }

    /// The strokes this canvas took in just now that the touches of `marks` made.
    private func strokes(of marks: [TouchMark], zoom: CGFloat) -> [String] {
        TouchMark.strokes(of: marks, in: ledger.strokes(ids: recentAdds.map(\.id)).compactMap { stroke in
            ledger.layout.cells[stroke.cell].flatMap { stroke.start(cellOrigin: $0.origin) }
        }, zoom: zoom)
    }

    /// The late dots that came while the next touch was on the band.
    private func removeLateDots() {
        guard let tap else { return }
        if let marks = tap.marks { return remove(strokes(of: marks, zoom: tap.zoom)) }
        remove(ledger.strokes(ids: recentAdds.map(\.id)).filter { stroke in
            ledger.paperBounds(of: stroke.id).map { isDotOfTheTap($0, began: stroke.t, from: nil) } ?? false
        }.map(\.id))
    }

    private func remove(_ ids: [String]) {
        guard !ids.isEmpty, !ledger.removeStrokes(ids: ids).isEmpty else { return }
        handOver()
        showDrawing?(ledger.drawing())
        stepped()
    }
}
