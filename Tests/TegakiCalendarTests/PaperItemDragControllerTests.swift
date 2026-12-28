import CoreGraphics
import InkModel
import Layout
import PencilKit
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 2–6 and 12–15, §3.2 R0–R5, §3.14, §5.4 PaperItemDragControllerTests; RI-26): the
// finger on the items, over a rig of pages in memory (the screen's `applyEdit` as a dictionary), the events' fake clock and
// haptics, a fake importer. Lift, move, kept inside the owner page, the corners (ratio, the opposite corner, 44 pt and the
// page's width), ↶'s one frame and the ink after it, the menu (by `contains`: 1.8 adds rows), a second finger, the selected
// item's drag never reaching the events' controller, the toasts with 「取り消す」, read only, paste.

/// The importers of a test: a fixed picture, a PDF refused unless `pdfResult` is set; `onPicture` runs inside each import.
@MainActor
final class ItemFakeImporter: PaperItemImporting {
    var picture = MediaImported(sha: String(repeating: "ef", count: 32), use: .photo, ext: "jpg", bytes: 1_000, w: 400, h: 300, pages: 0)
    var pdfResult: PDFImport.Imported?
    var onPicture: (() -> Void)?
    private(set) var pictureCalls = 0
    /// True: every import waits until `letGo()`.
    var waits = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    /// The imports that wait go on.
    func letGo() {
        let these = waiting
        waiting = []
        these.forEach { $0.resume() }
    }

    private func wait() async {
        guard waits else { return await Task.yield() }
        await withCheckedContinuation { waiting.append($0) }
    }

    func picture(at url: URL, origin: PhotoImport.Origin, copy: Bool) async throws -> MediaImported {
        pictureCalls += 1
        await wait()
        onPicture?()
        return picture
    }

    func pdf(at url: URL) async throws -> PDFImport.Imported {
        if waits { await wait() }
        guard let pdfResult else { throw PDFImport.Failure.refused }
        return pdfResult
    }

    func pdfPage(documentSha: String, page: Int) async throws -> MediaImported {
        if waits { await wait() }
        return MediaImported(sha: String(repeating: "0\(page)", count: 32), use: .pdfPage, ext: "jpg", bytes: 2_000, w: 300, h: 400, pages: 0)
    }

    /// The bodies kept and let go, by sha.
    private(set) var kept: [String] = []
    private(set) var gone: [String] = []

    func keep(_ bodies: [MediaImported]) {
        kept += bodies.map(\.sha)
    }

    func letGo(_ bodies: [MediaImported]) {
        gone += bodies.map(\.sha)
    }
}

/// What VoiceOver is told, in order.
@MainActor
final class ItemFakeAnnouncer: EventAnnouncing {
    private(set) var said: [String] = []

    func announce(_ text: String) {
        said.append(text)
    }
}

/// Lower-case UUIDs in order (`PaperItemDragController.makeId`).
final class ItemIdMaker {
    private var next = 0x100

    func make() -> String {
        next += 1
        return String(format: "0d0e0f00-0a0b-4000-8000-%012x", next)
    }
}

/// The controller over pages in memory: what the screen does for it (the board, `page`, `applyEdit`, `pasteTarget`,
/// `onEffect`), kept as values.
@MainActor
final class ItemDragRig {
    let board = PaperItemsBoard()
    let clock = EventDragFakeClock()
    let haptics = EventDragFakeHaptics()
    let importer = ItemFakeImporter()
    let announcer = ItemFakeAnnouncer()
    let ids = ItemIdMaker()
    let controller: PaperItemDragController
    var pages: [String: InkPage] = [:]
    var effects: [PaperItemEffect] = []
    var target: PaperItemPasteTarget?
    /// Every edit the controller asked for, by page id.
    private(set) var writes: [String] = []

    init(layout: any PageLayout, pages: [InkPage]) {
        let ids = self.ids
        controller = PaperItemDragController(board: board, clock: clock, haptics: haptics, importer: importer, announcer: announcer,
                                             makeId: { ids.make() }, deviceId: { "rig" })
        for page in pages {
            self.pages[page.pageId] = page
            board.set(page: page)
        }
        controller.page = { [unowned self] in self.pages[$0] }
        controller.applyEdit = { [unowned self] pageId, edit in
            guard let page = self.pages[pageId] else { return nil }
            let edited = edit(page)
            guard edited != page else { return nil }
            self.pages[pageId] = edited
            self.writes.append(pageId)
            return edited
        }
        controller.pasteTarget = { [unowned self] in self.target }
        controller.onEffect = { [unowned self] in self.effects.append($0) }
        controller.layout = layout
    }

    /// The live items of `pageId` (the page as stored).
    func items(_ pageId: String) -> [PaperItem] {
        pages[pageId].map(PaperItems.items(in:)) ?? []
    }

    /// The toasts shown, in order.
    var toasts: [(text: String, undo: UUID?)] {
        effects.compactMap { effect in
            if case .toast(let text, _, let undo) = effect { return (text, undo) }
            return nil
        }
    }

    var blocked: [GatedAction] {
        effects.compactMap { effect in
            if case .blocked(let action) = effect { return action }
            return nil
        }
    }

    /// A long press on the item `id` at its centre (`zoom` 1), as the canvas sends it.
    @discardableResult
    func press(_ id: String, zoom: CGFloat = 1, file: StaticString = #filePath, line: UInt = #line) throws -> ItemHit.Placed {
        let placed = try XCTUnwrap(controller.placements().last { $0.item.id == id }, "item \(id) on the paper", file: file, line: line)
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        let hit = try XCTUnwrap(controller.eventHit(at: center), file: file, line: line)
        XCTAssertTrue(controller.takes(.pressBegan(hit, paper: center, screen: center, zoom: zoom)), file: file, line: line)
        controller.handle(.pressBegan(hit, paper: center, screen: center, zoom: zoom))
        return placed
    }

    /// The finger moves by (dx, dy) from where it pressed `placed`, then lifts.
    func drag(_ placed: ItemHit.Placed, dx: CGFloat, dy: CGFloat) {
        let start = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        let end = CGPoint(x: start.x + dx, y: start.y + dy)
        controller.handle(.moved(paper: end, screen: end))
        controller.handle(.ended(paper: end, screen: end, moved: true))
    }

    /// Lets the controller's tasks run until `condition` holds.
    func yieldUntil(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<10_000 {
            if condition() { return }
            await Task.yield()
        }
        XCTFail("the condition did not hold after 10,000 yields", file: file, line: line)
    }
}

@MainActor
final class PaperItemDragControllerTests: XCTestCase {
    private let sha = String(repeating: "ab", count: 32)
    private var dayLayout: DayPageLayout!
    private var pageId: String { dayLayout.pageId }

    override func setUp() async throws {
        dayLayout = ItemHitTests.dayLayout(14)
    }

    private func photo(_ n: Int, rect: CGRect = CGRect(x: 100, y: 200, width: 200, height: 150), t: Int64 = 1_790_000_000_000,
                       kind: PaperItemKind = .photo) -> PaperItem {
        PaperItem(id: ItemHitTests.id(n), kind: kind, cell: "grid", rect: rect, t: t, dev: "tests", day: "2028-02-14",
                  img: kind == .text ? nil : sha, iw: 400, ih: 300, ib: 1_000, doc: kind == .pdf ? sha : nil, db: kind == .pdf ? 10 : nil,
                  page: kind == .pdf ? 1 : nil, pages: kind == .pdf ? 3 : nil, name: kind == .pdf ? "doc" : nil,
                  text: kind == .text ? "a label" : nil)
    }

    private func page(_ items: [PaperItem], id: String? = nil) -> InkPage {
        var page = InkPage(pageId: id ?? pageId)
        for item in items {
            page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
        }
        return page
    }

    private func rig(_ items: [PaperItem]) -> ItemDragRig {
        ItemDragRig(layout: dayLayout, pages: [page(items)])
    }

    private func pageRect(of item: PaperItem) -> CGRect? {
        PaperItems.paperRect(of: item, layout: dayLayout)
    }

    // MARK: - Lift and move (§3.1 row 12)

    func testALongPressLiftsAndAMoveWritesACopyWithAToast() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        XCTAssertTrue(rig.controller.lifted)
        XCTAssertEqual(rig.haptics.played, [.lift])
        XCTAssertEqual(rig.controller.selection?.item.id, ItemHitTests.id(1))
        XCTAssertTrue(rig.controller.mirror.active)
        rig.drag(placed, dx: 60, dy: 40)
        XCTAssertFalse(rig.controller.lifted)
        let items = rig.items(pageId)
        XCTAssertEqual(items.count, 1, "the copy only")
        let copy = try XCTUnwrap(items.first)
        XCTAssertNotEqual(copy.id, ItemHitTests.id(1), "a copy with a new id")
        XCTAssertNotNil(rig.pages[pageId]?.deleted[ItemHitTests.id(1)], "the original is a tombstone")
        XCTAssertEqual(pageRect(of: copy), placed.rect.offsetBy(dx: 60, dy: 40))
        XCTAssertEqual(rig.controller.selection?.item.id, copy.id, "the copy stays selected")
        XCTAssertEqual(rig.haptics.played.last, .drop)
        XCTAssertEqual(rig.toasts.last?.text, L.text("toast.item.moved"))
        XCTAssertNotNil(rig.toasts.last?.undo, "with 「取り消す」")
        XCTAssertTrue(rig.effects.contains(.keptUndo), "the events' frame goes (one frame at a time)")
        XCTAssertTrue(rig.effects.contains { if case .pageEdited(let p) = $0 { return p.pageId == pageId } else { return false } })
        XCTAssertEqual(rig.board.items(pageId: pageId).map(\.id), [copy.id], "the board follows the write")
    }

    func testAMoveIsKeptInsideTheOwnerPage() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 50_000, dy: 50_000)
        let copy = try XCTUnwrap(rig.items(pageId).first)
        let rect = try XCTUnwrap(pageRect(of: copy))
        let paper = CGRect(origin: .zero, size: dayLayout.size)
        XCTAssertTrue(paper.contains(rect), "\(rect) inside \(paper)")
        XCTAssertEqual(rect.size, placed.rect.size, "the size stays")
    }

    func testAMoveInPlaceShowsTheMenuAndWritesNothing() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        rig.controller.handle(.ended(paper: center, screen: center, moved: false))
        XCTAssertEqual(rig.writes, [])
        let menu = try XCTUnwrap(rig.controller.menu)
        XCTAssertTrue(menu.actions.contains(.open))
        XCTAssertTrue(menu.actions.contains(.delete))
        XCTAssertFalse(menu.actions.contains(.pages), "only a PDF shows 「表示するページ」")
    }

    /// The menu goes after 10 s with the selection, as the events' menu does; a finger on the item meanwhile starts them anew.
    func testTheMenuGoesAfterTenSeconds() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        rig.controller.handle(.ended(paper: center, screen: center, moved: false))
        rig.clock.advance(PaperItemDragController.selectionTimeout - 0.1)
        XCTAssertNotNil(rig.controller.menu)
        rig.clock.advance(0.2)
        XCTAssertNil(rig.controller.menu)
        XCTAssertNil(rig.controller.selection)
        XCTAssertNil(rig.controller.mirror.selectionRect)
        XCTAssertEqual(rig.writes, [])
    }

    /// The paper is moved on until the item is off the screen: its menu goes (a 「削除」 there would delete what nobody sees), and
    /// its selection. An item seen in part keeps them, and so does one whose first news of the paper's place is an old one, one
    /// under the finger and one whose sheet is up.
    func testNoMenuForAnItemThatIsNotSeen() throws {
        let away = EventOverlayGeometry(zoom: 1, paperOrigin: CGPoint(x: -2_000, y: 0))
        func shown(_ readOnly: Bool = false) throws -> (rig: ItemDragRig, placed: ItemHit.Placed) {
            let rig = rig([photo(1)])
            rig.controller.readOnly = readOnly
            rig.controller.overlaySize = CGSize(width: 800, height: 600)
            let placed = try rig.press(ItemHitTests.id(1))
            let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
            rig.controller.handle(.overlay(away)) // where the paper lay the last time something was selected
            XCTAssertNotNil(rig.controller.selection)
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1, paperOrigin: .zero)))
            rig.controller.handle(.ended(paper: center, screen: center, moved: false))
            XCTAssertNotNil(rig.controller.menu)
            return (rig, placed)
        }
        for readOnly in [false, true] {
            let (rig, placed) = try shown(readOnly)
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1, paperOrigin: CGPoint(x: -placed.rect.maxX + 5, y: 0))))
            XCTAssertNotNil(rig.controller.menu, "5 pt of it are still there")
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1, paperOrigin: CGPoint(x: -placed.rect.maxX - 5, y: 0))))
            XCTAssertNil(rig.controller.menu)
            XCTAssertNil(rig.controller.selection)
            XCTAssertNil(rig.controller.mirror.selectionRect)
            rig.controller.choose(.delete)
            XCTAssertEqual(rig.items(pageId).count, 1)
        }
        // Its sheet is up: the canvas behind a keyboard is another size.
        let (sheet, _) = try shown()
        sheet.controller.choose(.open)
        sheet.controller.handle(.overlay(away))
        XCTAssertNotNil(sheet.controller.selection)
        // Under the finger: the drag's own rules hold.
        let (held, placed) = try shown()
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        held.controller.handle(.selectedDrag(phase: .began, paper: center, screen: center))
        held.controller.handle(.overlay(away))
        XCTAssertNotNil(held.controller.selection)
    }

    func testThePDFMenuHasPages() throws {
        let rig = rig([photo(1, kind: .pdf)])
        let placed = try rig.press(ItemHitTests.id(1))
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        rig.controller.handle(.ended(paper: center, screen: center, moved: false))
        let menu = try XCTUnwrap(rig.controller.menu)
        XCTAssertTrue(menu.actions.contains(.open))
        XCTAssertTrue(menu.actions.contains(.pages))
        XCTAssertTrue(menu.actions.contains(.delete))
        rig.controller.choose(.pages)
        XCTAssertEqual(rig.controller.presentation, .pages(pageId: pageId, item: menu.item))
    }

    func testASecondFingerPutsTheItemBackUnwritten() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        let moved = CGPoint(x: placed.rect.midX + 80, y: placed.rect.midY)
        rig.controller.handle(.moved(paper: moved, screen: moved))
        XCTAssertEqual(rig.controller.selection?.rect, placed.rect.offsetBy(dx: 80, dy: 0))
        XCTAssertTrue(rig.controller.takes(.cancelled(.secondFinger)))
        rig.controller.handle(.cancelled(.secondFinger))
        XCTAssertEqual(rig.writes, [])
        XCTAssertEqual(rig.controller.selection?.rect, placed.rect, "back where it was")
        XCTAssertFalse(rig.controller.lifted)
        XCTAssertFalse(rig.controller.isActive)
    }

    // MARK: - The corners (§3.1 row 13)

    func testACornerKeepsTheRatioAndTheOppositeCorner() throws {
        let rig = rig([photo(1, rect: CGRect(x: 100, y: 200, width: 200, height: 100))])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.dismissMenu()
        let start = placed.rect
        rig.controller.resize(.br, phase: .began, paper: CGPoint(x: start.maxX, y: start.maxY))
        rig.controller.resize(.br, phase: .changed, paper: CGPoint(x: start.maxX + 200, y: start.maxY + 20))
        rig.controller.resize(.br, phase: .ended, paper: CGPoint(x: start.maxX + 200, y: start.maxY + 20))
        let copy = try XCTUnwrap(rig.items(pageId).first)
        let rect = try XCTUnwrap(pageRect(of: copy))
        XCTAssertEqual(rect.minX, start.minX, accuracy: 0.001, "the opposite corner stays")
        XCTAssertEqual(rect.minY, start.minY, accuracy: 0.001)
        XCTAssertEqual(rect.width, 400, accuracy: 0.001, "the farther axis decides")
        XCTAssertEqual(rect.width / rect.height, 2, accuracy: 0.001, "the ratio stays")
        XCTAssertEqual(rig.toasts.last?.text, L.text("toast.item.resized"))
        XCTAssertNotNil(rig.toasts.last?.undo)

        // The top-left corner: the bottom-right one stays.
        let now = try XCTUnwrap(rig.controller.selection)
        rig.controller.resize(.tl, phase: .began, paper: CGPoint(x: now.rect.minX, y: now.rect.minY))
        rig.controller.resize(.tl, phase: .ended, paper: CGPoint(x: now.rect.minX + 100, y: now.rect.minY))
        let again = try XCTUnwrap(rig.items(pageId).first)
        let smaller = try XCTUnwrap(pageRect(of: again))
        XCTAssertEqual(smaller.maxX, now.rect.maxX, accuracy: 0.001)
        XCTAssertEqual(smaller.maxY, now.rect.maxY, accuracy: 0.001)
        XCTAssertEqual(smaller.width / smaller.height, 2, accuracy: 0.001)
    }

    func testTheCornerStopsAt44PointsOnTheScreenAndAtThePageWidth() throws {
        for zoom: CGFloat in [1, 2] {
            let rig = rig([photo(1, rect: CGRect(x: 100, y: 200, width: 200, height: 100))])
            let placed = try rig.press(ItemHitTests.id(1), zoom: zoom)
            rig.controller.handle(.overlay(EventOverlayGeometry(zoom: zoom, paperOrigin: .zero, originalRect: placed.rect)))
            rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
            rig.controller.dismissMenu()
            let start = placed.rect
            rig.controller.resize(.br, phase: .began, paper: CGPoint(x: start.maxX, y: start.maxY))
            rig.controller.resize(.br, phase: .ended, paper: CGPoint(x: start.minX + 1, y: start.minY + 1))
            let small = try XCTUnwrap(pageRect(of: try XCTUnwrap(rig.items(pageId).first)))
            XCTAssertEqual(min(small.width, small.height), 44 / zoom, accuracy: 0.001, "zoom \(zoom): 44 pt on the screen")
        }
        let rig = rig([photo(1, rect: CGRect(x: 0, y: 0, width: 200, height: 100))])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.dismissMenu()
        rig.controller.resize(.br, phase: .began, paper: CGPoint(x: placed.rect.maxX, y: placed.rect.maxY))
        rig.controller.resize(.br, phase: .ended, paper: CGPoint(x: 100_000, y: placed.rect.maxY))
        let big = try XCTUnwrap(pageRect(of: try XCTUnwrap(rig.items(pageId).first)))
        XCTAssertLessThanOrEqual(big.width, dayLayout.size.width + 0.001, "at most the page's width")
        XCTAssertEqual(big.width / big.height, 2, accuracy: 0.01)
    }

    /// R0 on the corners: a second finger that moves or zooms the paper under a corner's drag puts the item back unwritten and
    /// ends the corner's drag (`handleCancel`); the overlay told again without a move cancels nothing.
    func testThePaperMovingUnderACornerPutsTheItemBack() throws {
        let rig = rig([photo(1, rect: CGRect(x: 100, y: 200, width: 200, height: 100))])
        let placed = try rig.press(ItemHitTests.id(1))
        let still = EventOverlayGeometry(zoom: 1, paperOrigin: .zero, originalRect: nil)
        rig.controller.handle(.overlay(still))
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.dismissMenu()
        let cancels = rig.controller.handleCancel
        let corner = CGPoint(x: placed.rect.maxX, y: placed.rect.maxY)
        rig.controller.resize(.br, phase: .began, paper: corner)
        rig.controller.handle(.overlay(still))
        XCTAssertTrue(rig.controller.isActive, "the same geometry: the drag goes on")
        rig.controller.resize(.br, phase: .changed, paper: CGPoint(x: corner.x + 100, y: corner.y + 50))
        XCTAssertNotEqual(rig.controller.selection?.rect, placed.rect)
        rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1, paperOrigin: CGPoint(x: 0, y: -120), originalRect: nil)))
        XCTAssertEqual(rig.controller.selection?.rect, placed.rect, "back where it was")
        XCTAssertFalse(rig.controller.isActive)
        XCTAssertFalse(rig.controller.lifted)
        XCTAssertEqual(rig.controller.handleCancel, cancels + 1, "the corner's drag is ended")
        rig.controller.resize(.br, phase: .ended, paper: CGPoint(x: corner.x + 100, y: corner.y + 50))
        XCTAssertEqual(rig.writes, [], "the finger's late lift writes nothing")

        // A zoom under the corner does the same.
        rig.controller.resize(.br, phase: .began, paper: corner)
        rig.controller.handle(.overlay(EventOverlayGeometry(zoom: 1.5, paperOrigin: CGPoint(x: 0, y: -120), originalRect: nil)))
        XCTAssertFalse(rig.controller.isActive)
        XCTAssertEqual(rig.controller.handleCancel, cancels + 2)
        XCTAssertEqual(rig.writes, [])
    }

    func testALabelCornerChangesItsWidthAndItsHeightFollowsItsWords() throws {
        let label = photo(1, rect: CGRect(x: 100, y: 200, width: 192, height: 40), kind: .text)
        let rig = rig([label])
        let placed = try rig.press(label.id)
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.dismissMenu()
        rig.controller.resize(.br, phase: .began, paper: CGPoint(x: placed.rect.maxX, y: placed.rect.maxY))
        rig.controller.resize(.br, phase: .ended, paper: CGPoint(x: placed.rect.maxX + 108, y: placed.rect.maxY + 500))
        let copy = try XCTUnwrap(rig.items(pageId).first)
        let rect = try XCTUnwrap(pageRect(of: copy))
        XCTAssertEqual(rect.width, 300, accuracy: 0.001)
        let draft = PaperItemLabelDraft(item: label)
        XCTAssertEqual(rect.height, PaperLabelText.height(text: draft.text, width: 300, size: draft.size), accuracy: 0.001)
    }

    // MARK: - ↶ (§3.1 row 15, RI-26)

    func testUndoBringsTheItemBackOnce() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 60, dy: 0)
        XCTAssertTrue(rig.controller.canUndo)
        XCTAssertTrue(rig.controller.mirror.undoable)
        XCTAssertTrue(rig.controller.undo())
        let back = try XCTUnwrap(rig.items(pageId).first)
        XCTAssertEqual(rig.items(pageId).count, 1)
        XCTAssertEqual(pageRect(of: back), placed.rect, "where it was")
        XCTAssertNotEqual(back.id, ItemHitTests.id(1), "a new id (a tombstone never comes back to life)")
        XCTAssertEqual(rig.toasts.last?.text, L.text("toast.event.undone"))
        XCTAssertFalse(rig.controller.undo(), "one frame")
        XCTAssertFalse(rig.controller.mirror.undoable)
    }

    func testInkAfterTheItemMakesUndoTheInks() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 60, dy: 0)
        let moved = rig.items(pageId)
        let frame = try XCTUnwrap(rig.toasts.last?.undo)
        rig.controller.noteOwnInk()
        XCTAssertFalse(rig.controller.mirror.undoable, "↶ is enabled by the ink's own canUndo only")
        XCTAssertFalse(rig.controller.undo(), "↶ is the ink's")
        XCTAssertEqual(rig.items(pageId), moved, "the item stays")
        // The toast's 「取り消す」 still undoes its own frame.
        rig.controller.undoFromToast(frame)
        XCTAssertEqual(rig.items(pageId).count, 1)
        XCTAssertEqual(pageRect(of: try XCTUnwrap(rig.items(pageId).first)), placed.rect)
    }

    func testDeleteShowsAToastWithUndoThatBringsTheItemBack() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.choose(.delete)
        XCTAssertEqual(rig.items(pageId), [])
        XCTAssertNil(rig.controller.selection)
        XCTAssertEqual(rig.toasts.last?.text, L.text("toast.item.deleted"))
        let frame = try XCTUnwrap(rig.toasts.last?.undo)
        rig.controller.undoFromToast(UUID())
        XCTAssertEqual(rig.items(pageId), [], "another frame's id: nothing")
        rig.controller.undoFromToast(frame)
        let back = try XCTUnwrap(rig.items(pageId).first)
        XCTAssertEqual(pageRect(of: back), placed.rect)
        XCTAssertNotEqual(back.id, ItemHitTests.id(1))
    }

    func testTheFramesGoAfterTenMinutesAndWithAnEventsFrame() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 60, dy: 0)
        rig.clock.advance(PaperItemDragController.undoLifetime + 1)
        XCTAssertFalse(rig.controller.canUndo)
        XCTAssertFalse(rig.controller.mirror.undoable)

        let other = self.rig([photo(2)])
        let second = try other.press(ItemHitTests.id(2))
        other.drag(second, dx: 60, dy: 0)
        other.controller.eventKeptUndo()
        XCTAssertFalse(other.controller.undo(), "the event's write is the newer: its frame is ↶'s")
    }

    func testTheSelectionGoesAfterTenSeconds() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 10, dy: 0)
        XCTAssertNotNil(rig.controller.selection)
        rig.clock.advance(PaperItemDragController.selectionTimeout + 0.1)
        XCTAssertNil(rig.controller.selection)
        XCTAssertNil(rig.controller.mirror.selectionRect)
    }

    // MARK: - The router (§3.2 R5)

    func testTheSelectedItemsDragNeverReachesTheEventController() throws {
        let rig = rig([photo(1)])
        let events = EventDragController(clock: EventDragFakeClock(), haptics: EventDragFakeHaptics())
        var reached: [EventGesture] = []
        let route = PaperItemRouting.onGesture(base: { reached.append($0) }, items: rig.controller, events: events)
        let placed = try XCTUnwrap(rig.controller.placements().first)
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        route(.pressBegan(rig.controller.eventHit(at: center), paper: center, screen: center, zoom: 1))
        route(.moved(paper: CGPoint(x: center.x + 30, y: center.y), screen: .zero))
        route(.ended(paper: CGPoint(x: center.x + 30, y: center.y), screen: .zero, moved: true))
        XCTAssertNotNil(rig.controller.selection, "the moved item stays selected")
        // The canvas's selection box is the item's now: its body's drag and its handles.
        let moved = try XCTUnwrap(rig.controller.selection?.rect)
        let inside = CGPoint(x: moved.midX, y: moved.midY)
        route(.selectedDrag(phase: .began, paper: inside, screen: .zero))
        route(.selectedDrag(phase: .changed, paper: CGPoint(x: inside.x, y: inside.y + 40), screen: .zero))
        route(.selectedDrag(phase: .ended, paper: CGPoint(x: inside.x, y: inside.y + 40), screen: .zero))
        route(.handle(.end, phase: .began, paper: inside, screen: .zero))
        route(.handle(.end, phase: .ended, paper: inside, screen: .zero))
        XCTAssertEqual(reached, [], "nothing of the item reached the events' controller")
        XCTAssertEqual(pageRect(of: try XCTUnwrap(rig.items(pageId).first))?.minY, moved.minY + 40, "the body's drag moved it")
        // The overlay goes to both; a press elsewhere is the events' (and clears the item's selection).
        let geometry = EventOverlayGeometry(zoom: 1, paperOrigin: .zero, originalRect: moved)
        route(.overlay(geometry))
        XCTAssertEqual(reached, [.overlay(geometry)])
        route(.pressBegan(nil, paper: CGPoint(x: 5, y: 5), screen: .zero, zoom: 1))
        XCTAssertEqual(reached.count, 2)
        XCTAssertNil(rig.controller.selection)
    }

    func testTheTapsAndTheCanvasClosures() throws {
        let rig = rig([photo(1)])
        let events = EventDragController(clock: EventDragFakeClock(), haptics: EventDragFakeHaptics())
        var tapped: [CGPoint] = []
        let eventAt: (CGPoint, CGFloat) -> EventHit? = { point, _ in
            point.x < 10 ? EventHit(eventId: "dentist", paperRect: CGRect(x: 0, y: 0, width: 10, height: 10), kind: .timedBox) : nil
        }
        let onTap = PaperItemRouting.onTap(base: { point, _ in tapped.append(point) }, eventAt: eventAt, items: rig.controller,
                                           events: events)
        let leaves = PaperItemRouting.tapLeavesPage(base: { _, _ in false }, eventAt: eventAt, items: rig.controller)
        let at = PaperItemRouting.eventAt(base: eventAt, items: rig.controller)
        let placed = try XCTUnwrap(rig.controller.placements().first)
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        XCTAssertEqual(at(center, 1)?.kind, .item, "the item after the events")
        XCTAssertEqual(at(CGPoint(x: 1, y: 1), 1)?.eventId, "dentist", "the event first")
        XCTAssertTrue(leaves(center, 1), "a tap on an item is no ink")
        XCTAssertFalse(leaves(CGPoint(x: 1, y: 1), 1), "an event: the screen's answer")
        onTap(center, 1)
        XCTAssertEqual(rig.controller.presentation, .preview(pageId: pageId, item: placed.item), "the tap opens the photo")
        XCTAssertEqual(tapped, [])
        onTap(CGPoint(x: 5_000, y: 5_000), 1)
        XCTAssertEqual(tapped.count, 1, "elsewhere: the screen's tap")
        // The finger writes too: the canvas is not asked to take the dot away (its removal would be a step of ↶); the items'
        // controller does (`tapAfterInk`).
        let writing = PaperItemRouting.tapLeavesPage(base: { _, _ in true }, eventAt: eventAt, items: rig.controller, inkWait: 0)
        XCTAssertFalse(writing(center, 1), "on an item")
        XCTAssertTrue(writing(CGPoint(x: 1, y: 1), 1), "an event: the screen's answer")
        XCTAssertTrue(writing(CGPoint(x: 5_000, y: 5_000), 1), "elsewhere: the screen's answer")
    }

    // MARK: - A tap while the finger writes too (§3.2 R3, 0q-5)

    /// PencilKit's ink of a finger that came down at `at` (the page's paper units) and went `dx` to the right: told as the
    /// canvas tells it — the stroke began (`penDown`), then its ink is on the page (`noteOwnInk`).
    @discardableResult
    private func ink(_ rig: ItemDragRig, at: CGPoint, dx: CGFloat = 0, nib: CGFloat = 3.5, tool: InkTool = .pen,
                     dev: String? = "rig", lasts: TimeInterval = 0.06, ago: TimeInterval = 0, began: Bool = true) throws -> String {
        let grid = try XCTUnwrap(dayLayout.cells[.grid])
        func point(_ x: CGFloat, _ ms: Int) -> InkPoint {
            InkPoint(x: x - grid.minX, y: at.y - grid.minY, dtMs: ms, sizeW: nib, sizeH: nib, opacity: 1, force: 1, azimuth: 0, altitude: 1)
        }
        let ms = Int(InkPage.itemClock(rig.clock.now.addingTimeInterval(-ago)))
        let stroke = InkStroke(cell: .grid, tool: tool, color: "#dc2626", t: ms, dev: dev,
                               points: [point(at.x, 0), point(at.x + dx, Int(lasts * 1_000))])
        if began { rig.controller.penDown() }
        rig.pages[pageId]?.strokes[stroke.id] = stroke
        rig.controller.noteOwnInk()
        return stroke.id
    }

    private func center(_ rig: ItemDragRig) throws -> CGPoint {
        let placed = try XCTUnwrap(rig.controller.placements().last)
        return CGPoint(x: placed.rect.midX, y: placed.rect.midY)
    }

    private func finger(_ rig: ItemDragRig, wait: TimeInterval?) -> (CGPoint, CGFloat) -> Void {
        let events = EventDragController(clock: EventDragFakeClock(), haptics: EventDragFakeHaptics())
        return PaperItemRouting.onTap(base: { _, _ in }, eventAt: { _, _ in nil }, items: rig.controller, events: events, inkWait: wait)
    }

    func testWhichTapsWaitForTheirInk() {
        func wait(_ tool: CanvasTool, finger: Bool = true, readOnly: Bool = false, doubleTap: Bool = true) -> TimeInterval? {
            PaperItemRouting.inkWait(tool: tool, allowFinger: finger, readOnly: readOnly, doubleTap: doubleTap)
        }
        XCTAssertEqual(wait(.ink(InkPresets.defaultPen)), 0, "the double tap was waited for: the ink is here")
        XCTAssertEqual(wait(.ink(InkPresets.defaultPen), doubleTap: false), 0.35, "the day page")
        XCTAssertEqual(wait(.ink(InkPresets.defaultMarker), doubleTap: false), 0.35)
        XCTAssertNil(wait(.ink(InkPresets.defaultPen), finger: false), "the finger writes nothing")
        XCTAssertNil(wait(.ink(InkPresets.defaultPen), readOnly: true))
        XCTAssertNil(wait(.eraser), "the canvas brings back what the tap erased")
        XCTAssertNil(wait(.lasso))
    }

    /// The day page has no double tap: the tap comes before PencilKit's ink. The page's strokes are the same before and after.
    func testATapThatOpensAnItemOnTheDayPageLeavesNoDot() throws {
        let rig = rig([photo(1)])
        let center = try center(rig)
        let written = try ink(rig, at: CGPoint(x: center.x, y: center.y + 300), dx: 80, ago: 5)
        let before = rig.pages[pageId]?.strokes
        finger(rig, wait: PaperItemRouting.inkWait(tool: .ink(InkPresets.defaultPen), allowFinger: true, readOnly: false, doubleTap: false))(center, 1)
        XCTAssertNil(rig.controller.presentation, "the ink of the tap is on its way")
        rig.clock.advance(0.1)
        let dot = try ink(rig, at: CGPoint(x: center.x + 3, y: center.y - 2), dx: 2)
        rig.clock.advance(0.3)
        XCTAssertEqual(rig.controller.presentation, .preview(pageId: pageId, item: try XCTUnwrap(rig.items(pageId).first)))
        XCTAssertEqual(rig.pages[pageId]?.strokes, before, "no dot stays")
        XCTAssertEqual(rig.pages[pageId]?.strokes.keys.first, written)
        XCTAssertNotNil(rig.pages[pageId]?.deleted[dot], "the other devices take it away too")
    }

    /// The week, the month and the year: the ink is here when the tap is. A marker's dot (18 lu wide) goes too.
    func testATapThatOpensAnItemTakesItsDotAwayAtOnce() throws {
        for (tool, nib) in [(InkTool.pen, CGFloat(3.5)), (.marker, 18)] {
            let rig = rig([photo(1)])
            let center = try center(rig)
            try ink(rig, at: center, dx: 1, nib: nib, tool: tool, ago: 0.5)
            finger(rig, wait: 0)(center, 1)
            XCTAssertNotNil(rig.controller.presentation, "\(tool)")
            XCTAssertEqual(rig.pages[pageId]?.strokes, [:], "\(tool)")
        }
    }

    /// A short, quick stroke is a tap to UIKit; it is the person's writing.
    func testAShortStrokeOverAnItemStaysAndOpensNothing() throws {
        for (wait, dx) in [(0, 30), (0.35, 30), (0, 13)] as [(TimeInterval, CGFloat)] {
            let rig = rig([photo(1)])
            let center = try center(rig)
            let stroke = try ink(rig, at: center, dx: dx, ago: wait == 0 ? 0.5 : 0)
            finger(rig, wait: wait)(CGPoint(x: center.x + dx, y: center.y), 1)
            rig.clock.advance(3)
            XCTAssertNil(rig.controller.presentation, "\(dx) pt")
            XCTAssertNotNil(rig.pages[pageId]?.strokes[stroke], "\(dx) pt")
        }
        // The same way on the paper is a dot when the paper is small on the screen (30 lu at a zoom of 0.3: 9 pt).
        let small = rig([photo(1)])
        let center = try center(small)
        try ink(small, at: center, dx: 30, ago: 0.5)
        finger(small, wait: 0)(center, 0.3)
        XCTAssertNotNil(small.controller.presentation)
    }

    /// The dot of a letter: right after a longer stroke, or with the next stroke already begun, a tap is writing.
    func testADotOfALetterOverAnItemStays() throws {
        let after = rig([photo(1)])
        let center = try center(after)
        try ink(after, at: CGPoint(x: center.x - 20, y: center.y), dx: 40, ago: 1)
        try ink(after, at: CGPoint(x: center.x + 26, y: center.y - 20), dx: 5, ago: 0.4)
        finger(after, wait: 0)(CGPoint(x: center.x + 30, y: center.y - 20), 1)
        XCTAssertNil(after.controller.presentation)
        XCTAssertEqual(after.pages[pageId]?.strokes.count, 2)

        let before = rig([photo(1)])
        try ink(before, at: center, dx: 5, ago: 0.4)
        before.controller.penDown()
        finger(before, wait: 0)(center, 1)
        before.clock.advance(3)
        XCTAssertNil(before.controller.presentation)
        XCTAssertEqual(before.pages[pageId]?.strokes.count, 1)
    }

    /// Only this device's ink of a moment ago near the tap goes.
    func testOtherInkNearTheTapStays() throws {
        let rig = rig([photo(1)])
        let center = try center(rig)
        try ink(rig, at: center, dx: 1, ago: 4)
        try ink(rig, at: center, dx: 1, dev: "another device", ago: 0.3)
        try ink(rig, at: CGPoint(x: center.x + 40, y: center.y), dx: 1, ago: 0.3)
        let before = rig.pages[pageId]?.strokes
        finger(rig, wait: 0)(center, 1)
        XCTAssertNotNil(rig.controller.presentation)
        XCTAssertEqual(rig.pages[pageId]?.strokes, before)
    }

    /// Ink that comes late is waited for; a touch whose ink never comes (the page is full) opens the item all the same.
    func testATapWaitsForLateInkButNotForEver() throws {
        let late = rig([photo(1)])
        let center = try center(late)
        finger(late, wait: 0.35)(center, 1)
        late.controller.penDown()
        late.clock.advance(0.35)
        XCTAssertNil(late.controller.presentation, "a stroke began, its ink is not here")
        late.clock.advance(0.1)
        try ink(late, at: center, dx: 1, ago: 0.45, began: false)
        late.clock.advance(0.35)
        XCTAssertNotNil(late.controller.presentation)
        XCTAssertEqual(late.pages[pageId]?.strokes, [:])

        let never = rig([photo(1)])
        finger(never, wait: 0.35)(center, 1)
        never.controller.penDown()
        never.clock.advance(0.36)
        never.clock.advance(0.36)
        XCTAssertNil(never.controller.presentation)
        never.clock.advance(0.36)
        XCTAssertNotNil(never.controller.presentation, "after about a second")

        let left = rig([photo(1)])
        finger(left, wait: 0.35)(center, 1)
        left.controller.pageWillOpen(dropsUndo: false)
        left.clock.advance(2)
        XCTAssertNil(left.controller.presentation, "another page opened meanwhile")
    }

    /// The page's live strokes among `ids`.
    private func left(_ rig: ItemDragRig, _ ids: [String]) -> [String] {
        ids.filter { rig.pages[pageId]?.strokes[$0] != nil }
    }

    /// Only the tap's own dot goes: a full stop, small Pencil writing or a bullet beside the photo written just before stays.
    func testSmallWritingNearTheTapStays() throws {
        // A caption with the finger, its full stop last; the photo is tapped a little later (the day page).
        let caption = rig([photo(1)])
        let c = try center(caption)
        let letter = try ink(caption, at: CGPoint(x: c.x - 40, y: c.y), dx: 25)
        caption.clock.advance(0.6)
        let stop = try ink(caption, at: CGPoint(x: c.x, y: c.y + 18), dx: 5)
        finger(caption, wait: 0.35)(CGPoint(x: c.x + 2, y: c.y + 18), 1)
        caption.clock.advance(1.05)
        XCTAssertNil(caption.controller.presentation, "the full stop's own tap is writing")
        let dot = try ink(caption, at: CGPoint(x: c.x + 8, y: c.y + 6), dx: 1)
        finger(caption, wait: 0.35)(CGPoint(x: c.x + 8, y: c.y + 6), 1)
        caption.clock.advance(0.36)
        XCTAssertNotNil(caption.controller.presentation)
        XCTAssertEqual(left(caption, [letter, stop, dot]), [letter, stop])

        // Four small strokes of the Pencil on the photo, then the finger's tap on them.
        for wait in [0.35, 0] {
            let small = rig([photo(1)])
            var written: [String] = []
            for (n, x) in [CGFloat(-14), -4, 4, 8].enumerated() {
                written.append(try ink(small, at: CGPoint(x: c.x + x, y: c.y + 5), dx: 5, ago: 1.2 - Double(n) * 0.2))
            }
            let dot = try ink(small, at: CGPoint(x: c.x + 5, y: c.y + 4), dx: 1, ago: wait > 0 ? 0.05 : 0.4)
            finger(small, wait: wait)(CGPoint(x: c.x + 5, y: c.y + 4), 1)
            small.clock.advance(0.36)
            XCTAssertNotNil(small.controller.presentation, "\(wait)")
            XCTAssertEqual(left(small, written + [dot]), written, "\(wait)")
        }

        // A bullet on the paper beside the photo, then a tap inside the photo's edge.
        let beside = rig([photo(1)])
        let edge = try XCTUnwrap(beside.controller.placements().last).rect.minX
        let bullet = try ink(beside, at: CGPoint(x: edge - 8, y: c.y), dx: 1)
        beside.clock.advance(1)
        let own = try ink(beside, at: CGPoint(x: edge + 10, y: c.y), dx: 1)
        finger(beside, wait: 0.35)(CGPoint(x: edge + 10, y: c.y), 1)
        beside.clock.advance(0.36)
        XCTAssertNotNil(beside.controller.presentation)
        XCTAssertEqual(left(beside, [bullet, own]), [bullet])
    }

    /// A long stroke counts from its end: the full stop after a slow one is still writing.
    func testTheDotAfterASlowStrokeIsWriting() throws {
        let rig = rig([photo(1)])
        let center = try center(rig)
        let slow = try ink(rig, at: CGPoint(x: center.x - 60, y: center.y), dx: 50, lasts: 1.4, ago: 2)
        let stop = try ink(rig, at: CGPoint(x: center.x, y: center.y + 10), dx: 4, ago: 0.1)
        finger(rig, wait: 0.35)(CGPoint(x: center.x + 2, y: center.y + 10), 1)
        rig.clock.advance(3)
        XCTAssertNil(rig.controller.presentation)
        XCTAssertEqual(left(rig, [slow, stop]), [slow, stop])
    }

    /// Ink written while the device's clock was ahead (its time is still to come) is old: it neither goes nor stops the opening.
    func testInkOfAClockThatWasAheadIsOld() throws {
        let rig = rig([photo(1)])
        let center = try center(rig)
        let dot = try ink(rig, at: CGPoint(x: center.x + 10, y: center.y), dx: 4, ago: -86_400)
        let line = try ink(rig, at: CGPoint(x: center.x - 30, y: center.y + 20), dx: 60, ago: -86_400)
        rig.clock.advance(600)
        let own = try ink(rig, at: center, dx: 1)
        finger(rig, wait: 0.35)(center, 1)
        rig.clock.advance(0.36)
        XCTAssertNotNil(rig.controller.presentation)
        XCTAssertEqual(left(rig, [dot, line, own]), [dot, line])
    }

    /// A tap that waits for its ink opens nothing over a sheet, another tool or another page, nor after the app left; its dot goes
    /// all the same, at once when the page or the app leaves.
    func testATapThatWaitsOpensNothingAfterThePersonWentOn() throws {
        let ways: [(name: String, now: Bool, go: (PaperItemDragController) -> Void)] = [
            ("a sheet, a tool, ◀ ▶", false, { $0.leaveForScreen() }), ("another page", true, { $0.pageWillOpen(dropsUndo: false) }),
            ("the background", true, { $0.appWentToBackground() }), ("before the save", true, { $0.dropInkTap() }),
        ]
        for way in ways {
            let rig = rig([photo(1)])
            let center = try center(rig)
            let line = try ink(rig, at: CGPoint(x: center.x, y: center.y + 300), dx: 80)
            finger(rig, wait: 0.35)(center, 1)
            rig.clock.advance(0.1)
            let dot = try ink(rig, at: center, dx: 1)
            rig.clock.advance(0.1)
            way.go(rig.controller)
            XCTAssertEqual(left(rig, [dot]).isEmpty, way.now, way.name)
            rig.clock.advance(3)
            XCTAssertNil(rig.controller.presentation, way.name)
            XCTAssertEqual(left(rig, [line, dot]), [line], way.name)
        }
        // The selection's end by a stroke of the Pencil (`penDown`, the toolbar's fold) is not such a moment.
        let rig = rig([photo(1)])
        let center = try center(rig)
        finger(rig, wait: 0.35)(center, 1)
        try ink(rig, at: center, dx: 1)
        rig.controller.cancelForScreen()
        rig.clock.advance(0.36)
        XCTAssertNotNil(rig.controller.presentation)
    }

    /// Each tap takes its own dot with it: a second tap on another photo, or on the same one before it opened; and the dot goes
    /// when the item is gone meanwhile.
    func testEveryTapTakesItsOwnDot() throws {
        let two = rig([photo(1), photo(2, rect: CGRect(x: 100, y: 500, width: 200, height: 150))])
        func middle(_ rig: ItemDragRig, _ n: Int) throws -> CGPoint {
            let rect = try XCTUnwrap(rig.controller.placements().last { $0.item.id == ItemHitTests.id(n) }).rect
            return CGPoint(x: rect.midX, y: rect.midY)
        }
        let first = try ink(two, at: try middle(two, 1), dx: 1)
        finger(two, wait: 0.35)(try middle(two, 1), 1)
        two.clock.advance(0.3)
        // The second touch is told, its ink is not here when its tap comes.
        two.controller.penDown()
        finger(two, wait: 0.35)(try middle(two, 2), 1)
        XCTAssertEqual(left(two, [first]), [], "the first tap's dot")
        two.clock.advance(0.4)
        XCTAssertNil(two.controller.presentation, "its ink is still on its way")
        let second = try ink(two, at: try middle(two, 2), dx: 1, ago: 0.45, began: false)
        two.clock.advance(1)
        XCTAssertEqual(two.controller.presentation?.id, PaperItemPresentation.preview(pageId: pageId, item: try XCTUnwrap(two.items(pageId).last)).id)
        XCTAssertEqual(left(two, [second]), [])

        // Twice on the same photo; the second time a little late, its touch begun before the first tap was decided.
        for gap in [0.25, 0.45] {
            let twice = rig([photo(1)])
            let center = try center(twice)
            finger(twice, wait: 0.35)(center, 1)
            let one = try ink(twice, at: center, dx: 1)
            twice.clock.advance(gap - 0.15)
            twice.controller.penDown()
            twice.clock.advance(0.15)
            XCTAssertNil(twice.controller.presentation, "\(gap)")
            finger(twice, wait: 0.35)(CGPoint(x: center.x + 3, y: center.y), 1)
            let other = try ink(twice, at: CGPoint(x: center.x + 3, y: center.y), dx: 1, ago: 0.1, began: false)
            twice.clock.advance(0.36)
            XCTAssertNotNil(twice.controller.presentation, "\(gap)")
            XCTAssertEqual(left(twice, [one, other]), [], "\(gap)")
        }

        // Twice quickly: PencilKit hands over both dots only after the second tap.
        let quick = rig([photo(1)])
        let there = try center(quick)
        quick.controller.penDown()
        finger(quick, wait: 0.35)(there, 1)
        quick.clock.advance(0.2)
        quick.controller.penDown()
        finger(quick, wait: 0.35)(there, 1)
        let both = [try ink(quick, at: there, dx: 1, ago: 0.25, began: false), try ink(quick, at: there, dx: 1, ago: 0.05, began: false)]
        quick.clock.advance(1)
        XCTAssertNotNil(quick.controller.presentation)
        XCTAssertEqual(left(quick, both), [], "both taps' dots")

        let gone = rig([photo(1)])
        let center = try center(gone)
        let dot = try ink(gone, at: center, dx: 1)
        finger(gone, wait: 0.35)(center, 1)
        gone.pages[pageId] = PaperItemEdit.remove(ids: [ItemHitTests.id(1)], from: try XCTUnwrap(gone.pages[pageId]), now: 1_790_000_000_500)
        gone.board.set(page: try XCTUnwrap(gone.pages[pageId]))
        gone.clock.advance(1)
        XCTAssertNil(gone.controller.presentation)
        XCTAssertEqual(left(gone, [dot]), [])
    }

    /// The dot of the tap that opened an item is not the person's ink: ↶ is still the item's (§3.1 row 15).
    func testTheTapsDotKeepsTheItemsUndo() throws {
        let rig = rig([photo(1)])
        let placed = try rig.press(ItemHitTests.id(1))
        rig.drag(placed, dx: 0, dy: 100)
        rig.controller.cancelForScreen()
        XCTAssertTrue(rig.controller.canUndo)
        let center = try center(rig)
        try ink(rig, at: center, dx: 1, ago: 0.4)
        XCTAssertFalse(rig.controller.canUndo, "ink after it")
        finger(rig, wait: 0)(center, 1)
        XCTAssertNotNil(rig.controller.presentation)
        rig.controller.dismissPresentation()
        XCTAssertTrue(rig.controller.canUndo)
        XCTAssertTrue(rig.controller.undo())
        XCTAssertEqual(pageRect(of: try XCTUnwrap(rig.items(pageId).first)), placed.rect, "the item goes back")
        try ink(rig, at: CGPoint(x: 20, y: 20), dx: 60)
        XCTAssertFalse(rig.controller.canUndo)
    }

    // MARK: - The cover (§3.10)

    /// While an item is lifted, moved or resized, the place it was taken from is covered.
    func testTheLiftedItemsOldPlaceIsKnown() throws {
        let rig = rig([photo(1)])
        XCTAssertNil(rig.controller.liftedFrom)
        let placed = try rig.press(ItemHitTests.id(1))
        let start = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        rig.controller.handle(.moved(paper: CGPoint(x: start.x, y: start.y + 60), screen: .zero))
        XCTAssertTrue(rig.controller.lifted)
        XCTAssertEqual(rig.controller.liftedFrom, placed.rect)
        XCTAssertEqual(rig.controller.selection?.rect, placed.rect.offsetBy(dx: 0, dy: 60))
        rig.controller.handle(.ended(paper: CGPoint(x: start.x, y: start.y + 60), screen: .zero, moved: true))
        XCTAssertNil(rig.controller.liftedFrom, "dropped")
        let moved = try XCTUnwrap(rig.controller.selection?.rect)
        rig.controller.resize(.br, phase: .began, paper: CGPoint(x: moved.maxX, y: moved.maxY))
        rig.controller.resize(.br, phase: .changed, paper: CGPoint(x: moved.maxX + 80, y: moved.maxY + 60))
        XCTAssertEqual(rig.controller.liftedFrom, moved)
        rig.controller.resize(.br, phase: .cancelled, paper: .zero)
        XCTAssertNil(rig.controller.liftedFrom)
    }

    // MARK: - Read only (§3.14)

    func testReadOnlyLiftsNothingAndAsksForThePurchase() throws {
        let rig = rig([photo(1)])
        rig.controller.readOnly = true
        let placed = try rig.press(ItemHitTests.id(1))
        XCTAssertFalse(rig.controller.lifted)
        rig.drag(placed, dx: 60, dy: 0)
        XCTAssertEqual(rig.writes, [])
        XCTAssertEqual(rig.blocked, [.moveSelection], "once")
        let menu = try XCTUnwrap(rig.controller.menu, "the release shows the menu (open is allowed)")
        rig.controller.choose(.delete)
        XCTAssertEqual(rig.blocked, [.moveSelection, .deleteSelection])
        XCTAssertEqual(rig.items(pageId).count, 1)
        _ = try rig.press(ItemHitTests.id(1))
        rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
        rig.controller.choose(.open)
        XCTAssertEqual(rig.controller.presentation, .preview(pageId: pageId, item: menu.item), "「開く」 is never stopped")
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.readOnly))
        XCTAssertEqual(rig.blocked.last, .draw)
        XCTAssertFalse(rig.controller.undo())
    }

    // MARK: - Paste (§3.1 rows 2–6)

    func testPastedPhotosGoInTheMiddleOfThePaperSeenAndUndoRemovesThem() async throws {
        let rig = rig([])
        let visible = CGRect(x: 100, y: 300, width: 800, height: 600)
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: visible, zoom: 1)
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg"), URL(fileURLWithPath: "/nonexistent/b.jpg")],
                                     origin: .file, copy: true)
        await rig.yieldUntil { !rig.controller.importing && rig.importer.pictureCalls == 2 }
        let items = rig.items(pageId)
        XCTAssertEqual(items.count, 2)
        let first = try XCTUnwrap(pageRect(of: items[0]))
        XCTAssertEqual(first.midX, visible.midX, accuracy: 0.5)
        XCTAssertEqual(first.midY, visible.midY, accuracy: 0.5)
        XCTAssertEqual(max(first.width, first.height), 0.4 * 600, accuracy: 0.5, "40% of the short side of the paper seen")
        let second = try XCTUnwrap(pageRect(of: items[1]))
        XCTAssertEqual(second.minX - first.minX, PaperItemDragController.pasteStep, accuracy: 0.5, "20 pt right and down")
        XCTAssertEqual(items.map(\.dev), ["rig", "rig"])
        XCTAssertEqual(rig.controller.selection?.item.id, items.last?.id, "the last one selected")
        XCTAssertTrue(rig.controller.undo())
        XCTAssertEqual(rig.items(pageId), [], "↶ takes the paste away")
    }

    func testAFullPageAndAYearPageRefuseThePaste() async throws {
        let full = rig((1...30).map { photo($0, t: 1_790_000_000_000 + Int64($0)) })
        full.target = PaperItemPasteTarget(pageId: pageId, visible: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 1)
        full.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg")], origin: .file, copy: true)
        XCTAssertEqual(full.toasts.last?.text, L.text("paste.full"))
        XCTAssertEqual(full.importer.pictureCalls, 0)

        let year = ItemHitTests.yearLayout()
        let yearRig = ItemDragRig(layout: year, pages: [InkPage(pageId: year.pageId)])
        yearRig.target = PaperItemPasteTarget(pageId: year.pageId, visible: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 1)
        XCTAssertEqual(yearRig.controller.pastePress(), .refuse(.yearPage))
        XCTAssertEqual(yearRig.toasts.last?.text, L.text("paste.yearRefused"))
        yearRig.controller.pasteLabel(PaperItemLabelDraft(text: "x"))
        XCTAssertEqual(yearRig.items(year.pageId), [])
    }

    // MARK: A paste on its way (§3.19)

    private let seen = CGRect(x: 100, y: 300, width: 800, height: 600)

    /// A quick import shows nothing; one that takes longer than a moment shows its sign in the middle of the place it will get,
    /// VoiceOver hears it once, and the sign goes with the item.
    func testASlowImportShowsItsSignWhereThePasteWillLie() async throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.importer.waits = true
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg"), URL(fileURLWithPath: "/nonexistent/b.jpg")],
                                     origin: .file, copy: true)
        await rig.yieldUntil { rig.importer.pictureCalls == 1 }
        XCTAssertTrue(rig.controller.importing)
        rig.clock.advance(PDFImport.slowAfter - 0.01)
        XCTAssertNil(rig.controller.importSign, "a quick one shows none")
        XCTAssertFalse(rig.controller.mirror.pasteBusy)
        rig.clock.advance(0.02)
        XCTAssertEqual(rig.controller.importSign?.pageId, pageId)
        let first = try XCTUnwrap(rig.controller.importSignPaper)
        XCTAssertEqual(first.x, seen.midX, accuracy: 0.5)
        XCTAssertEqual(first.y, seen.midY, accuracy: 0.5)
        XCTAssertTrue(rig.controller.mirror.pasteBusy, "「貼る」 shows the wheel")
        XCTAssertEqual(rig.announcer.said, ["取り込んでいます…"])

        rig.importer.letGo()
        await rig.yieldUntil { rig.importer.pictureCalls == 2 }
        XCTAssertEqual(rig.items(pageId).count, 1)
        let second = try XCTUnwrap(rig.controller.importSignPaper)
        XCTAssertEqual(second.x - first.x, PaperItemDragController.pasteStep, accuracy: 0.5, "on to the next photo's place")
        rig.importer.letGo()
        await rig.yieldUntil { !rig.controller.importing }
        XCTAssertNil(rig.controller.importSign, "it goes with the item")
        XCTAssertFalse(rig.controller.mirror.pasteBusy)
        XCTAssertEqual(rig.items(pageId).count, 2)
        XCTAssertEqual(rig.announcer.said.count, 1, "VoiceOver hears it once")
    }

    /// A PDF's too; it goes with the notice of a failure.
    func testASlowPDFShowsTheSignUntilItsFailure() async throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.importer.waits = true
        rig.controller.pasteFile(URL(fileURLWithPath: "/nonexistent/a.pdf"))
        await Task.yield()
        rig.clock.advance(PDFImport.slowAfter)
        XCTAssertNotNil(rig.controller.importSignPaper)
        await rig.yieldUntil {
            rig.importer.letGo()
            return !rig.controller.importing
        }
        XCTAssertNil(rig.controller.importSign)
        XCTAssertEqual(rig.toasts.last?.text, L.text("import.pdfRefused"))
    }

    /// The photo picker still hands its photos over (one of them is only in iCloud): the sign and the button already know, and
    /// nothing flickers when the import itself begins. A pick that brought nothing ends it too.
    func testThePickersOwnWaitCounts() async throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.importer.waits = true
        rig.controller.pickBegan()
        rig.clock.advance(PDFImport.slowAfter)
        XCTAssertNotNil(rig.controller.importSignPaper)
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.importing))
        var signs = 0
        let watch = rig.controller.$importSign.dropFirst().sink { signs += $0 == nil ? 1 : 0 }
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg")], origin: .picker, copy: false)
        XCTAssertTrue(rig.controller.importing)
        await rig.yieldUntil { rig.importer.pictureCalls == 1 }
        XCTAssertEqual(signs, 0, "the sign stays from the pick to the import")
        rig.importer.letGo()
        await rig.yieldUntil { !rig.controller.importing }
        watch.cancel()

        rig.controller.pickBegan()
        rig.clock.advance(PDFImport.slowAfter)
        XCTAssertNotNil(rig.controller.importSign)
        rig.controller.pastePictures([], origin: .picker, copy: false, pickerFailed: 1)
        XCTAssertFalse(rig.controller.importing)
        XCTAssertNil(rig.controller.importSign)
        XCTAssertEqual(rig.toasts.last?.text, L.text("import.photoFailed"))
    }

    /// While a paste is on its way a press of 「貼る」 says so and opens no menu, but not for ever: a photo the picker cannot get
    /// must not take the button away. A paste made then comes after the first; none is lost.
    func testAPressDuringAnImportSaysSoAndNoPasteIsLost() async throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.importer.waits = true
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg")], origin: .file, copy: true)
        await rig.yieldUntil { rig.importer.pictureCalls == 1 }
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.importing), "from the first moment")
        XCTAssertEqual(rig.toasts.last?.text, "取り込んでいます…")
        XCTAssertEqual(rig.announcer.said, ["取り込んでいます…"], "VoiceOver hears the refusal")
        rig.clock.advance(PaperItemDragController.importHold)
        XCTAssertEqual(rig.controller.pastePress(), .menu)
        XCTAssertFalse(rig.controller.mirror.pasteBusy)
        XCTAssertNotNil(rig.controller.importSign, "the sign stays as long as the import")
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/b.jpg")], origin: .file, copy: true)
        await Task.yield()
        XCTAssertEqual(rig.importer.pictureCalls, 1, "one at a time")
        await rig.yieldUntil {
            rig.importer.letGo()
            return !rig.controller.importing
        }
        XCTAssertEqual(rig.items(pageId).count, 2, "the first is not lost to the second")
        XCTAssertEqual(rig.controller.pastePress(), .menu)
    }

    /// Another page was opened while a photo or a PDF was read: 「貼りませんでした」, and nothing of it stays or goes to iCloud. What
    /// is pasted is kept, before its item is on the page.
    func testAPasteThatIsRefusedKeepsNothing() async throws {
        let photoSha = String(repeating: "ef", count: 32), docSha = String(repeating: "cd", count: 32)
        for refused in [false, true] {
            let rig = rig([])
            rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
            rig.importer.waits = true
            rig.importer.pdfResult = PDFImport.Imported(document: MediaImported(sha: docSha, use: .pdf, ext: "pdf", bytes: 10, w: 0, h: 0, pages: 3),
                                                        picture: rig.importer.picture, name: "doc", page: 1)
            rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg"), URL(fileURLWithPath: "/nonexistent/b.jpg")],
                                         origin: .file, copy: true)
            await rig.yieldUntil { rig.importer.pictureCalls == 1 }
            if refused { rig.target?.pageId = "d1-2028-02-20" }
            await rig.yieldUntil {
                rig.importer.letGo()
                return !rig.controller.importing
            }
            XCTAssertEqual(rig.importer.kept, refused ? [] : [photoSha, photoSha])
            XCTAssertEqual(rig.importer.gone, refused ? [photoSha] : [], "the first was read, the second was not begun")
            XCTAssertEqual(rig.items(pageId).count, refused ? 0 : 2)

            rig.target?.pageId = pageId
            rig.controller.pasteFile(URL(fileURLWithPath: "/nonexistent/a.pdf"))
            await Task.yield()
            if refused { rig.target?.pageId = "d1-2028-02-20" }
            await rig.yieldUntil {
                rig.importer.letGo()
                return !rig.controller.importing
            }
            XCTAssertEqual(rig.importer.kept, refused ? [] : [photoSha, photoSha, docSha, photoSha])
            XCTAssertEqual(rig.importer.gone, refused ? [photoSha, docSha, photoSha] : [])
        }
    }

    /// The page was filled up (from another device) while a photo or a PDF was read: the notice of the limit, and nothing kept.
    func testAPageFilledDuringTheImportKeepsNothing() async throws {
        for pdf in [false, true] {
            let rig = rig((1...29).map { photo($0, t: 1_790_000_000_000 + Int64($0)) })
            rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
            rig.importer.waits = true
            let doc = MediaImported(sha: String(repeating: "cd", count: 32), use: .pdf, ext: "pdf", bytes: 10, w: 0, h: 0, pages: 3)
            rig.importer.pdfResult = PDFImport.Imported(document: doc, picture: rig.importer.picture, name: "doc", page: 1)
            rig.controller.pasteFile(URL(fileURLWithPath: pdf ? "/nonexistent/a.pdf" : "/nonexistent/a.jpg"))
            await Task.yield()
            let last = photo(30)
            rig.pages[pageId] = PaperItemEdit.add(last.jsonValue, id: last.id, to: try XCTUnwrap(rig.pages[pageId]), now: last.t + 100)
            await rig.yieldUntil {
                rig.importer.letGo()
                return !rig.controller.importing
            }
            XCTAssertEqual(rig.items(pageId).count, 30)
            XCTAssertEqual(rig.importer.kept, [])
            XCTAssertEqual(rig.importer.gone, (pdf ? [doc.sha] : []) + [rig.importer.picture.sha])
            XCTAssertEqual(rig.toasts.last?.text, PasteMenuLogic.skippedText(1))
        }
    }

    /// 「表示するページ」 of a PDF that was deleted while its page was drawn: the picture goes again.
    func testAPageChosenForADeletedPDFKeepsNothing() async throws {
        for deleted in [false, true] {
            let rig = rig([photo(1, kind: .pdf)])
            let item = try XCTUnwrap(rig.items(pageId).first)
            rig.importer.waits = true
            rig.controller.choosePage(2, pageId: pageId, item: item)
            await Task.yield()
            if deleted { _ = rig.controller.applyEdit(pageId) { PaperItemEdit.remove(ids: [item.id], from: $0, now: 1_790_000_000_001) } }
            let picture = String(repeating: "02", count: 32)
            await rig.yieldUntil {
                rig.importer.letGo()
                return !rig.importer.kept.isEmpty || !rig.importer.gone.isEmpty
            }
            XCTAssertEqual(rig.importer.kept, deleted ? [] : [picture])
            XCTAssertEqual(rig.importer.gone, deleted ? [picture] : [])
        }
    }

    /// The app's importer over a real store: until it is kept a photo is in no table, so nothing sends it; let go, its files are
    /// away too. Kept, the paper has its picture at the first ask, without an empty frame and without another decode.
    func testTheAppsImporterKeepsOnlyWhatIsPasted() async throws {
        let store = MediaStore(folders: MediaFixtures.folders())
        let importer = PaperItemMediaImporter(store: store)
        let url = store.folders.incoming.appendingPathComponent("a.jpg")
        try FileManager.default.createDirectory(at: store.folders.incoming, withIntermediateDirectories: true)
        try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 900, height: 600), type: "public.jpeg")).write(to: url)
        let read = try await importer.picture(at: url, origin: .file, copy: true)
        XCTAssertTrue(store.table.rows.isEmpty)
        importer.letGo([read])
        XCTAssertTrue(store.table.rows.isEmpty)
        XCTAssertFalse(store.hasBody(read.sha))
        XCTAssertFalse(store.hasThumb(read.sha))

        let again = try await importer.picture(at: url, origin: .file, copy: true)
        importer.keep([again])
        XCTAssertEqual(store.phase(again.sha), .local)
        XCTAssertNotNil(store.image(sha: again.sha, pixels: 300), "at once")
        XCTAssertEqual(store.decodeCount, 0)
        // The same photo again on another page, refused: the first one stays.
        let twice = try await importer.picture(at: url, origin: .file, copy: true)
        importer.letGo([twice])
        XCTAssertTrue(store.hasBody(again.sha))
        XCTAssertEqual(store.phase(again.sha), .local)
    }

    /// The bottom sign stands above the notice there, however high that one is, and not beside its own words.
    func testTheBottomSignStandsAboveTheNotice() {
        let other = ToastMessage(text: "a notice")
        XCTAssertEqual(PaperImportNotice.lift(over: nil, height: 90), 0)
        for height: CGFloat in [40, 58, 170] {
            XCTAssertGreaterThanOrEqual(PaperImportNotice.lift(over: other, height: height), height + 4)
        }
        XCTAssertTrue(PaperImportNotice.isUp(true, with: nil))
        XCTAssertTrue(PaperImportNotice.isUp(true, with: other))
        XCTAssertFalse(PaperImportNotice.isUp(false, with: nil))
        XCTAssertFalse(PaperImportNotice.isUp(true, with: ToastMessage(text: L.text("import.progress.reading"))))
    }

    /// The place is not on the screen (the overlay says so): the sign is the screen's, at the bottom; also when another page is
    /// shown. The state is not kept for the next import.
    func testTheSignGoesToTheBottomWhenItsPlaceIsNotSeen() async throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.importer.waits = true
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg")], origin: .file, copy: true)
        rig.clock.advance(PDFImport.slowAfter)
        XCTAssertFalse(rig.controller.mirror.importNotice)
        rig.controller.importSignSeen(false)
        XCTAssertTrue(rig.controller.mirror.importNotice)
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.importing))
        XCTAssertTrue(rig.toasts.isEmpty, "the notice says it already: \(rig.toasts.map(\.text))")
        rig.controller.importSignSeen(true)
        XCTAssertFalse(rig.controller.mirror.importNotice)
        rig.controller.importSignSeen(false)
        await rig.yieldUntil {
            rig.importer.letGo()
            return !rig.controller.importing
        }
        XCTAssertFalse(rig.controller.mirror.importNotice)

        let bounds = CGRect(x: 0, y: 0, width: 400, height: 600)
        let geometry = EventOverlayGeometry(zoom: 0.5, paperOrigin: CGPoint(x: 10, y: -100))
        XCTAssertEqual(PaperImportWheelOnPaper.wheelPlace(CGPoint(x: 100, y: 800), geometry: geometry, in: bounds), CGPoint(x: 60, y: 300))
        XCTAssertNil(PaperImportWheelOnPaper.wheelPlace(CGPoint(x: 100, y: 200), geometry: geometry, in: bounds), "at the very top: not wholly seen")
        XCTAssertNil(PaperImportWheelOnPaper.wheelPlace(nil, geometry: geometry, in: bounds))
    }

    /// The wheel over a real canvas with nothing selected on it (the canvas tells the screen its scroll only while something is):
    /// it lies on the paste's place and goes with the scroll, and it says when the place has left the screen.
    func testTheWheelFollowsTheCanvasByItself() async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 360, height: 640)
        let root = UIViewController()
        window.rootViewController = root
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let canvas = PKCanvasView()
        let container = InkCanvasContainerView(paperView: PaperView(content: .day(DayPaperContent(layout: dayLayout))), canvasView: canvas)
        container.frame = root.view.bounds
        canvas.frame = container.bounds
        canvas.contentInsetAdjustmentBehavior = .never
        canvas.contentSize = CGSize(width: 1_000, height: 3_000)
        root.view.addSubview(container)
        var seen: [Bool] = []
        let host = UIHostingController(rootView: PaperImportWheelOnPaper(paper: CGPoint(x: 150, y: 900)) { seen.append($0) })
        host.view.backgroundColor = .clear
        host.view.frame = root.view.bounds
        root.addChild(host)
        root.view.addSubview(host.view)

        canvas.contentOffset = CGPoint(x: 0, y: 700)
        func wait(for want: Bool) async {
            let deadline = Date().addingTimeInterval(10)
            while seen.last != want, Date() < deadline { try? await Task.sleep(for: .milliseconds(20)) }
        }
        await wait(for: true)
        XCTAssertEqual(seen.last, true, "150, 900 lies at 150, 200")
        canvas.contentOffset = CGPoint(x: 0, y: 2_000)
        await wait(for: false)
        XCTAssertEqual(seen.last, false, "scrolled away")
        canvas.contentOffset = CGPoint(x: 0, y: 500)
        await wait(for: true)
        XCTAssertEqual(seen.last, true, "and back")
    }

    /// The toolbar's icons and the sign's box keep their size at every text size, so the wheel in them does too.
    func testTheWheelKeepsItsSizeAtTheLargestText() {
        func size(_ text: DynamicTypeSize) -> CGSize {
            UIHostingController(rootView: PasteBusyWheel().environment(\.dynamicTypeSize, text)).sizeThatFits(in: CGSize(width: 400, height: 400))
        }
        XCTAssertGreaterThan(size(.large).width, 10)
        XCTAssertLessThanOrEqual(size(.accessibility5).width, size(.large).width)
        XCTAssertLessThanOrEqual(size(.accessibility5).width, PaperImportWheel.side - 12)
    }

    // MARK: A sheet that does not come up (the walk of 1.7: 「貼る」›「文字の札」)

    /// UIKit refuses a sheet while something else still comes up or closes. The controller asks once more from a new view, then
    /// lets it go: the canvas's press would stay off and no sheet could be asked for again.
    func testASheetThatNeverComesUpIsLetGo() throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.controller.newLabel()
        XCTAssertTrue(rig.controller.mirror.presenting)
        let first = rig.controller.sheetHost
        rig.clock.advance(PaperItemDragController.presentationWait - 0.1)
        XCTAssertEqual(rig.controller.sheetHost, first)
        for _ in 0..<2 { rig.clock.advance(0.1) }
        XCTAssertNotNil(rig.controller.presentation, "asked once more")
        XCTAssertEqual(rig.controller.sheetHost, first + 1, "by a new view")
        for _ in 0..<2 { rig.clock.advance(PaperItemDragController.presentationWait) }
        XCTAssertNil(rig.controller.presentation, "given up")
        XCTAssertFalse(rig.controller.mirror.presenting)
        XCTAssertEqual(rig.controller.sheetHost, first + 2, "the next sheet has a fresh view")

        // The next press of 「貼る」 ends it at once: the button is on the screen, so no sheet is.
        rig.controller.newLabel()
        XCTAssertEqual(rig.controller.pastePress(), .menu)
        XCTAssertNil(rig.controller.presentation)
        XCTAssertEqual(rig.controller.sheetHost, first + 3)

        // A sheet that came up stays as long as the person wants, also one that needed the second view.
        rig.controller.newLabel()
        let shown = try XCTUnwrap(rig.controller.presentation)
        for _ in 0..<2 { rig.clock.advance(PaperItemDragController.presentationWait) }
        XCTAssertEqual(rig.controller.sheetHost, first + 4)
        rig.controller.presentationAppeared("label|another|new")
        rig.controller.presentationAppeared(shown.id)
        rig.clock.advance(600)
        XCTAssertEqual(rig.controller.presentation, shown)
        rig.controller.dismissPresentation()
        rig.controller.presentationGone(shown.id)
        XCTAssertEqual(rig.clock.waiting, 0)
    }

    /// The sheet comes up on the menu that is closing and goes with it: it comes once more, and only a sheet nobody closed.
    func testASheetTakenAwayWithTheMenuComesAgain() throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.controller.newLabel()
        let id = try XCTUnwrap(rig.controller.presentation?.id)
        rig.controller.presentationAppeared(id)
        rig.controller.presentationGone(id)
        for _ in 0..<4 { rig.clock.advance(0.1) }
        XCTAssertEqual(rig.controller.sheetHost, 1, "a new view brings it")
        XCTAssertEqual(rig.controller.presentation?.id, id)
        rig.controller.presentationAppeared(id)
        rig.clock.advance(PaperItemDragController.sheetSettles)
        XCTAssertEqual(rig.controller.presentation?.id, id, "it stays")

        // Gone after a while, and nobody closed it: the state does not stay set, and the sheet does not jump up again.
        rig.controller.presentationGone(id)
        for _ in 0..<4 { rig.clock.advance(0.1) }
        XCTAssertNil(rig.controller.presentation)

        // The person closed it: the view goes first, SwiftUI tells it right after.
        rig.controller.newLabel()
        rig.controller.presentationAppeared(id)
        let host = rig.controller.sheetHost
        rig.controller.presentationGone(id)
        rig.controller.dismissPresentation()
        for _ in 0..<4 { rig.clock.advance(1) }
        XCTAssertNil(rig.controller.presentation)
        XCTAssertEqual(rig.controller.sheetHost, host)
        XCTAssertEqual(rig.clock.waiting, 0)
    }

    /// While a sheet is on the screen, and until its last frame has gone, no ring is drawn (the keyboard makes the canvas behind
    /// it shorter); it comes back even if the view never told that the sheet went.
    func testTheRingWaitsUntilTheSheetHasGone() throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: seen, zoom: 1)
        rig.controller.newLabel()
        let id = try XCTUnwrap(rig.controller.presentation?.id)
        XCTAssertNil(rig.controller.sheetOnScreen, "not up yet")
        rig.controller.presentationAppeared(id)
        XCTAssertEqual(rig.controller.sheetOnScreen, id)
        rig.controller.dismissPresentation()
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "a"))
        XCTAssertNotNil(rig.controller.selection, "the new label is chosen at once")
        XCTAssertEqual(rig.controller.sheetOnScreen, id, "its ring waits for the sheet")
        rig.controller.presentationGone("another")
        XCTAssertEqual(rig.controller.sheetOnScreen, id)
        rig.controller.presentationGone(id)
        XCTAssertNil(rig.controller.sheetOnScreen)

        rig.controller.newLabel()
        rig.controller.presentationAppeared(id)
        rig.controller.dismissPresentation()
        rig.clock.advance(PaperItemDragController.sheetLeaves)
        XCTAssertNil(rig.controller.sheetOnScreen)
    }

    func testANewLabelOpensTheSheetAndItsPasteAddsTheLabel() throws {
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 1)
        rig.controller.newLabel()
        XCTAssertEqual(rig.controller.presentation, .label(pageId: pageId, item: nil))
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "買い物", color: .sky, size: .large))
        let label = try XCTUnwrap(rig.items(pageId).first)
        XCTAssertEqual(label.kind, .text)
        XCTAssertEqual(label.text, "買い物")
        XCTAssertEqual(label.labelColor, .sky)
        XCTAssertEqual(label.rect.width, PaperItemStyle.labelWidth, accuracy: 0.001)
    }

    /// At the sheet's 「貼る」 the keyboard may still make the canvas short: the label goes where the paper was seen as the
    /// sheet opened. On another page, or without the sheet, where it is seen now.
    func testANewLabelGoesWhereThePaperWasSeenWhenItsSheetOpened() throws {
        let opened = CGRect(x: 0, y: 200, width: 800, height: 360)
        let short = CGRect(x: 0, y: 200, width: 800, height: 40)
        let rig = rig([])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: opened, zoom: 1)
        rig.controller.newLabel()
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: short, zoom: 1)
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "a"))
        XCTAssertEqual(try XCTUnwrap(pageRect(of: try XCTUnwrap(rig.items(pageId).first))).midY, opened.midY, accuracy: 0.5)
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "b"))
        XCTAssertEqual(try XCTUnwrap(pageRect(of: try XCTUnwrap(rig.items(pageId).last))).midY, short.midY, accuracy: 20)

        let turned = self.rig([])
        turned.target = PaperItemPasteTarget(pageId: "d-2028-02-13", visible: opened, zoom: 1)
        turned.controller.newLabel()
        turned.target = PaperItemPasteTarget(pageId: pageId, visible: short.offsetBy(dx: 0, dy: 400), zoom: 1)
        turned.controller.pasteLabel(PaperItemLabelDraft(text: "c"))
        XCTAssertEqual(try XCTUnwrap(pageRect(of: try XCTUnwrap(turned.items(pageId).first))).midY, 620, accuracy: 0.5)
    }
}
