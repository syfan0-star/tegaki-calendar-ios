import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 5 and 23, §3.13, §3.14, §5.4 ItemGateTests; RI-17): read only (no subscription) on
// the items, through the live controller (`PaperItemDragController` over `ItemDragRig`), not only the pure table. Every
// paste asks for `.draw` and writes nothing (the press of 「貼る」, 「文字の札」, photos, a file, the label sheet's 「貼る」);
// the year page refuses first, with its own toast, whatever the subscription (`PasteMenuLogic.press`'s order); a move, a
// corner, the label's words or colour and 「表示するページ」 ask for `.moveSelection`, 「削除」 for `.deleteSelection`, ↶ does
// nothing; VoiceOver's actions are stopped the same way; 「開く」 and the big view are never stopped.

@MainActor
final class ItemGateTests: XCTestCase {
    private let sha = String(repeating: "9a", count: 32)
    private var dayLayout: DayPageLayout!
    private var pageId: String { dayLayout.pageId }

    override func setUp() async throws {
        dayLayout = ItemHitTests.dayLayout(14)
    }

    /// The item `n`, each at its own place (none over another).
    private func item(_ n: Int, kind: PaperItemKind = .photo) -> PaperItem {
        PaperItem(id: ItemHitTests.id(n), kind: kind, cell: "grid", rect: CGRect(x: 100, y: 200 * CGFloat(n), width: 200, height: 150),
                  t: 1_790_000_000_000, dev: "tests", day: "2028-02-14", img: kind == .text ? nil : sha, iw: 400, ih: 300,
                  ib: 1_000, doc: kind == .pdf ? sha : nil, db: kind == .pdf ? 10 : nil, page: kind == .pdf ? 1 : nil,
                  pages: kind == .pdf ? 3 : nil, name: kind == .pdf ? "doc" : nil, text: kind == .text ? "a label" : nil)
    }

    /// A read-only rig on the day page with `items`, its paste going to the middle of the page.
    private func readOnlyRig(_ items: [PaperItem]) -> ItemDragRig {
        var page = InkPage(pageId: pageId)
        for item in items {
            page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
        }
        let rig = ItemDragRig(layout: dayLayout, pages: [page])
        rig.target = PaperItemPasteTarget(pageId: pageId, visible: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 1)
        rig.controller.readOnly = true
        return rig
    }

    // MARK: - Paste (`.draw`)

    func testEveryPasteAsksForThePurchaseAndWritesNothing() async throws {
        let rig = readOnlyRig([])
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.readOnly), "no menu")
        XCTAssertEqual(rig.blocked, [.draw])
        XCTAssertEqual(rig.toasts.count, 0, "the screen's own notice, no toast of its own")

        rig.controller.newLabel()
        XCTAssertNil(rig.controller.presentation, "「文字の札」 opens no sheet")
        rig.controller.pastePictures([URL(fileURLWithPath: "/nonexistent/a.jpg")], origin: .file, copy: true)
        rig.controller.pasteFile(URL(fileURLWithPath: "/nonexistent/b.pdf"))
        rig.controller.pasteFile(URL(fileURLWithPath: "/nonexistent/c.png"))
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "x"))
        for _ in 0..<20 { await Task.yield() }
        XCTAssertEqual(rig.blocked, [.draw, .draw, .draw, .draw, .draw, .draw])
        XCTAssertEqual(rig.importer.pictureCalls, 0)
        XCTAssertEqual(rig.writes, [])
        XCTAssertFalse(rig.controller.importing)
    }

    func testReadOnlyWithNoPageUnderThePaperStillAsks() {
        let rig = readOnlyRig([])
        rig.target = nil
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.readOnly))
        XCTAssertEqual(rig.blocked, [.draw])
        rig.controller.readOnly = false
        XCTAssertEqual(rig.controller.pastePress(), .menu, "editing allowed: the menu")
    }

    /// The year page refuses first (no item can go there whatever the subscription), as `PasteMenuLogic.press` says.
    func testTheYearPageRefusesFirstAlsoWhenReadOnly() {
        let year = ItemHitTests.yearLayout()
        let rig = ItemDragRig(layout: year, pages: [InkPage(pageId: year.pageId)])
        rig.target = PaperItemPasteTarget(pageId: year.pageId, visible: CGRect(x: 0, y: 0, width: 800, height: 600), zoom: 1)
        rig.controller.readOnly = true
        XCTAssertEqual(rig.controller.pastePress(), PasteMenuLogic.press(kind: .year, canEdit: false, room: 0))
        XCTAssertEqual(rig.controller.pastePress(), .refuse(.yearPage))
        XCTAssertEqual(rig.toasts.map(\.text), [L.text("paste.yearRefused"), L.text("paste.yearRefused")])
        XCTAssertEqual(rig.blocked, [], "no paywall for the year page")
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "x"))
        XCTAssertEqual(rig.toasts.last?.text, L.text("paste.yearRefused"))
        XCTAssertEqual(rig.blocked, [])
        XCTAssertEqual(rig.writes, [])
    }

    // MARK: - Move, corners, label, pages (`.moveSelection`), delete (`.deleteSelection`), ↶

    func testMovesCornersAndChangesAskForMoveSelection() throws {
        let label = item(2, kind: .text)
        let pdf = item(3, kind: .pdf)
        let rig = readOnlyRig([item(1), label, pdf])
        let placed = try rig.press(ItemHitTests.id(1))
        let center = CGPoint(x: placed.rect.midX, y: placed.rect.midY)
        rig.controller.handle(.moved(paper: CGPoint(x: center.x + 80, y: center.y), screen: .zero))
        XCTAssertEqual(rig.blocked, [.moveSelection], "a long press lifts nothing; the move asks")
        rig.controller.handle(.ended(paper: center, screen: .zero, moved: false))
        rig.controller.dismissMenu()
        XCTAssertEqual(rig.controller.selection?.item.id, ItemHitTests.id(1))
        rig.controller.handle(.selectedDrag(phase: .began, paper: center, screen: .zero))
        XCTAssertEqual(rig.blocked.last, .moveSelection, "the selected item's body")
        rig.controller.resize(.br, phase: .began, paper: CGPoint(x: placed.rect.maxX, y: placed.rect.maxY))
        XCTAssertEqual(rig.blocked.last, .moveSelection, "a corner")
        rig.controller.editLabel(pageId: pageId, item: label, draft: PaperItemLabelDraft(text: "new words"))
        XCTAssertEqual(rig.blocked.last, .moveSelection, "the label's words")
        rig.controller.choosePage(2, pageId: pageId, item: pdf)
        XCTAssertEqual(rig.blocked.last, .moveSelection, "「表示するページ」")
        rig.controller.delete(pageId: pageId, item: item(1))
        XCTAssertEqual(rig.blocked.last, .deleteSelection)
        XCTAssertFalse(rig.controller.undo(), "↶ has nothing")
        XCTAssertEqual(rig.writes, [])
        XCTAssertEqual(rig.items(pageId).count, 3)
    }

    func testTheMenuStopsPagesAndDeleteButNeverOpen() throws {
        let rig = readOnlyRig([item(3, kind: .pdf)])
        func showMenu() throws -> PaperItemDragController.Menu {
            let placed = try rig.press(ItemHitTests.id(3))
            rig.controller.handle(.ended(paper: CGPoint(x: placed.rect.midX, y: placed.rect.midY), screen: .zero, moved: false))
            return try XCTUnwrap(rig.controller.menu)
        }
        _ = try showMenu()
        rig.controller.choose(.pages)
        XCTAssertEqual(rig.blocked.last, .moveSelection)
        XCTAssertNil(rig.controller.presentation)
        _ = try showMenu()
        rig.controller.choose(.delete)
        XCTAssertEqual(rig.blocked.last, .deleteSelection)
        let menu = try showMenu()
        let before = rig.blocked.count
        rig.controller.choose(.open)
        XCTAssertEqual(rig.controller.presentation, .preview(pageId: pageId, item: menu.item), "「開く」 is never stopped")
        XCTAssertEqual(rig.blocked.count, before)
        XCTAssertEqual(rig.writes, [])
    }

    // MARK: - VoiceOver (§3.13)

    func testVoiceOversActionsAreStoppedButOpen() throws {
        let rig = readOnlyRig([item(1)])
        let id = ItemHitTests.id(1)
        for action in ItemSpokenAction.allCases where action != .open {
            XCTAssertTrue(rig.controller.perform(action, itemId: id), "\(action)")
            XCTAssertEqual(rig.blocked.last, action == .delete ? .deleteSelection : .moveSelection, "\(action)")
            XCTAssertNil(rig.controller.spokenDelete, "\(action): no confirmation is asked")
        }
        XCTAssertEqual(rig.blocked.count, ItemSpokenAction.allCases.count - 1)
        XCTAssertTrue(rig.controller.perform(.open, itemId: id))
        XCTAssertEqual(rig.controller.presentation, .preview(pageId: pageId, item: rig.items(pageId)[0]), "the big view opens")
        XCTAssertEqual(rig.blocked.count, ItemSpokenAction.allCases.count - 1, "「開く」 asks nothing")
        XCTAssertEqual(rig.writes, [])
        XCTAssertFalse(ItemAccessibility.actions(readOnly: true).contains { $0.gatedAction != nil },
                       "read only: the element carries no stopped action")
    }

    // MARK: - The label sheet (§3.1 row 23)

    func testATappedLabelOpensAndAChangeTriedClosesTheSheetThenAsks() throws {
        let label = item(2, kind: .text)
        let rig = readOnlyRig([label])
        rig.controller.open(ItemHit.Placed(pageId: pageId, item: label, rect: label.rect))
        XCTAssertEqual(rig.controller.presentation, .label(pageId: pageId, item: label), "a label opens (never stopped)")
        XCTAssertTrue(LabelSheetLogic.blocksChange(readOnly: true))
        XCTAssertFalse(LabelSheetLogic.blocksChange(readOnly: false))
        XCTAssertEqual(LabelSheetLogic.commit(LabelDraft(text: "new", color: .sky, size: .large), initial: LabelDraft(item: label),
                                              mode: .edit, readOnly: true), .close, "「完了」 only closes")
        rig.controller.labelChangeBlocked()
        XCTAssertNil(rig.controller.presentation, "the sheet closes first")
        XCTAssertEqual(rig.blocked, [], "the notice waits for the sheet to go (one sheet at a time)")
        rig.clock.advance(CalendarRootScreen.sheetGap)
        XCTAssertEqual(rig.blocked, [.moveSelection])
        XCTAssertEqual(rig.writes, [])
    }
}
