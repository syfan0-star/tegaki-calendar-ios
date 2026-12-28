@_spi(SpanLedger) import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.5, §5.4 ItemSpanTests; RI-28): the items on both paths as a table. In a joined window an item
// of a neighbouring page is added, moved and deleted on its owner page's slot only (the other slots stay, the window's page is
// never saved); the one page takes only its own page; `ScreenPaths` hands each edit to the path on the screen. A paste whose
// paper seen is centred on the neighbouring page goes on the heading's page, kept inside it; a paste whose heading's page
// changed during the import adds nothing more and says so; the window's second page's item reaches the paper through the
// board.

@MainActor
final class ItemSpanTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: (String) -> Void = { _ in }
    private var paths: ScreenPaths!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var savedDefaults: UserDefaults!
    private let sha = String(repeating: "7b", count: 32)
    private let d16 = "d-2026-11-16"
    private let d17 = "d-2026-11-17"

    override func setUp() async throws {
        bed = try SessionTestBed("ItemSpanTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        suiteName = "ItemSpanTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
    }

    override func tearDown() async throws {
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        SpanSession.onFault = savedOnFault
        paths = nil
        bed?.tearDown()
        bed = nil
    }

    private var nowMs: Int64 { InkPage.itemClock(bed.now) }

    private func photo(_ n: Int, x: CGFloat = 40) -> PaperItem {
        PaperItem(id: ItemHitTests.id(n), kind: .photo, cell: "grid", rect: CGRect(x: x, y: 60, width: 200, height: 150),
                  t: InkPage.itemClock(bed.now), dev: "tests", img: sha, iw: 400, ih: 300, ib: 1_000)
    }

    private func live(_ page: InkPage?) -> [String] {
        page.map { PaperItems.items(in: $0).map(\.id) } ?? []
    }

    private func makePaths(joined: Bool) {
        let sleeper = bed.sessionSleeper
        paths = ScreenPaths(sync: bed.engine,
                            onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                                    clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }),
                            screenshot: false, shot: nil, settingOn: { joined }, defaults: scratch,
                            sleep: { await sleeper.sleep($0) },
                            clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
    }

    private func opening() throws -> ScreenPaths.Opening {
        let size = CGSize(width: 1024, height: 1366)
        let device = try XCTUnwrap(ScreenPaths.device(isPad: true, windowSize: size, screen: size))
        return ScreenPaths.Opening(kind: .day, focus: DayKey(year: 2026, month: 11, day: 16), weekStart: .monday, device: device,
                                   paperArea: CGSize(width: 1024, height: 1200),
                                   context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo))
    }

    private func openDays() async -> SpanSession {
        let session = bed.session(.day, focus: DayKey(year: 2026, month: 11, day: 16))
        await session.prefetch()
        XCTAssertTrue(session.pageIds.contains(d17), "\(session.pageIds)")
        return session
    }

    // MARK: - The joined window (RI-28)

    func testJoinedEditsChangeOnlyTheOwnerPage() async throws {
        await bed.startSynced()
        let first = photo(1)
        try bed.engine.save(PaperItemEdit.add(first.jsonValue, id: first.id, to: bed.page(d17, ["a"]), now: first.t))
        try bed.engine.save(bed.page(d16, ["b"]))
        await bed.flushDebounce()
        let session = await openDays()
        let others = session.pageIds.filter { $0 != d17 }
        let before = Dictionary(uniqueKeysWithValues: others.map { ($0, session.page($0)) })
        let windowId = session.window.ledgerPage.pageId
        let now = nowMs
        let copyId = ItemHitTests.id(10)
        let second = photo(2, x: 400)
        let rows: [(String, (InkPage) -> InkPage, [String])] = [
            ("add", { PaperItemEdit.add(second.jsonValue, id: second.id, to: $0, now: now) }, [first.id, second.id]),
            ("move", { PaperItemEdit.replace(id: first.id, newId: copyId, in: $0, now: now + 1) { $0["rect"] = PaperItem.rectJSON(CGRect(x: 90, y: 60, width: 200, height: 150)) } },
             [second.id, copyId]),
            ("delete", { PaperItemEdit.remove(ids: [second.id], from: $0, now: now + 2) }, [copyId]),
        ]
        for (what, edit, expected) in rows {
            let edited = try XCTUnwrap(session.applyLocalItemEdit(pageId: d17, edit), what)
            XCTAssertEqual(edited.pageId, d17, "\(what): the owner page, not the window's")
            XCTAssertEqual(Set(live(session.page(d17))), Set(expected), what)
            XCTAssertEqual(session.slots[d17]?.dirty, true, what)
            for id in others {
                XCTAssertEqual(session.page(id), before[id] ?? nil, "\(what): \(id) untouched")
                XCTAssertEqual(session.slots[id]?.dirty, false, "\(what): \(id) not dirty")
            }
        }
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(Set(live(bed.store.load(d17))), [copyId], "saved on the owner page")
        XCTAssertFalse(bed.store.exists(windowId), "the window's page is never saved")
        XCTAssertNil(session.applyLocalItemEdit(pageId: "d-2027-01-01") { $0 }, "a page outside the window: nothing")
        XCTAssertNil(session.applyLocalItemEdit(pageId: d17) { $0 }, "nothing changed: nil")
    }

    func testTheSecondPagesItemReachesThePaperThroughTheBoard() async throws {
        await bed.startSynced()
        let item = photo(3)
        try bed.engine.save(PaperItemEdit.add(item.jsonValue, id: item.id, to: bed.page(d17, []), now: item.t))
        await bed.flushDebounce()
        let session = await openDays()
        let board = PaperItemsBoard()
        for id in session.pageIds where session.isRead(id) {
            if let page = session.page(id) { board.set(page: page) }
        }
        let placed = ItemHit.placements(layout: session.layout, items: { board.items(pageId: $0) })
        let found = try XCTUnwrap(placed.first { $0.item.id == item.id })
        XCTAssertEqual(found.pageId, d17)
        let slot = try XCTUnwrap(session.layout.slot(ofPage: d17))
        XCTAssertGreaterThanOrEqual(found.rect.minX, session.layout.origin(ofSlot: slot), "at its page's slot")
    }

    // MARK: - The one page

    func testOnePageTakesOnlyItsOwnPage() {
        let sleeper = bed.sessionSleeper
        let session = OnePageSession(sync: bed.engine, page: bed.page(d16, ["a"]), sleep: { await sleeper.sleep($0) },
                                     clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        let item = photo(4)
        let now = nowMs
        XCTAssertNil(session.applyLocalItemEdit(pageId: d17) { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) })
        XCTAssertFalse(session.isDirty)
        XCTAssertNotNil(session.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) })
        XCTAssertEqual(live(session.page), [item.id])
        XCTAssertTrue(session.isDirty)
    }

    // MARK: - ScreenPaths hands the edit to the path on the screen

    func testScreenPathsOnBothPaths() async throws {
        await bed.startSynced()
        try bed.engine.save(bed.page(d16, ["a"]))
        try bed.engine.save(bed.page(d17, ["b"]))
        await bed.flushDebounce()
        let now = nowMs
        let item = photo(5)

        makePaths(joined: false)
        XCTAssertEqual(paths.open(try opening()), .onePage)
        XCTAssertEqual(paths.itemPage(d16)?.pageId, d16)
        XCTAssertNil(paths.itemPage(d17), "the one page holds only its page")
        XCTAssertNil(paths.applyLocalItemEdit(pageId: d17) { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) })
        XCTAssertNotNil(paths.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) })
        XCTAssertEqual(live(paths.itemPage(d16)), [item.id])

        makePaths(joined: true)
        XCTAssertEqual(paths.open(try opening()), .joined)
        let session = try XCTUnwrap(paths.span)
        await session.prefetch()
        XCTAssertEqual(paths.itemPage(d17)?.pageId, d17, "a neighbouring page of the window")
        XCTAssertNotNil(paths.applyLocalItemEdit(pageId: d17) { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) })
        XCTAssertEqual(live(session.page(d17)), [item.id])
        XCTAssertEqual(session.slots[d17]?.dirty, true)
    }

    // MARK: - Where a paste goes (§3.5)

    private func spanRig() throws -> (ItemDragRig, SpanLayout) {
        let plan = SpanPlan(kind: .day, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let days = [13, 14, 15].map(ItemHitTests.dayLayout)
        let span = SpanLayout(pages: days, plan: plan, firstIndex: try XCTUnwrap(plan.index(of: days[0].pageId)))
        return (ItemDragRig(layout: span, pages: days.map { InkPage(pageId: $0.pageId) }), span)
    }

    func testAPasteCentredOnTheNeighbourGoesOnTheHeadingsPageInsideIt() throws {
        let (rig, span) = try spanRig()
        let heading = span.pages[1]
        let neighbour = span.origin(ofSlot: 2)
        // The paper seen is centred 300 lu inside the right-hand page.
        rig.target = PaperItemPasteTarget(pageId: heading.pageId, visible: CGRect(x: neighbour + 300 - 400, y: 200, width: 800, height: 600),
                                          zoom: 1)
        rig.controller.pasteLabel(PaperItemLabelDraft(text: "here"))
        XCTAssertEqual(rig.items(span.pages[2].pageId), [], "nothing on the neighbour")
        let label = try XCTUnwrap(rig.items(heading.pageId).first, "on the heading's page")
        let rect = try XCTUnwrap(PaperItems.paperRect(of: label, layout: heading))
        XCTAssertTrue(CGRect(origin: .zero, size: heading.size).contains(rect), "kept inside it: \(rect)")
        XCTAssertEqual(rect.maxX, heading.size.width, accuracy: 0.5, "the nearest place inside")
    }

    func testAPasteWhoseHeadingChangedDuringTheImportAddsNothingMore() async throws {
        let (rig, span) = try spanRig()
        let heading = span.pages[1].pageId
        rig.target = PaperItemPasteTarget(pageId: heading, visible: CGRect(x: span.origin(ofSlot: 1), y: 0, width: 800, height: 600), zoom: 1)
        var calls = 0
        rig.importer.onPicture = {
            calls += 1
            // During the second picture's import the heading moves to the next page.
            if calls == 2 {
                rig.target = PaperItemPasteTarget(pageId: span.pages[2].pageId, visible: .zero, zoom: 1)
            }
        }
        let urls = (1...3).map { URL(fileURLWithPath: "/nonexistent/\($0).jpg") }
        rig.controller.pastePictures(urls, origin: .file, copy: true)
        await rig.yieldUntil { !rig.controller.importing && calls >= 2 }
        XCTAssertEqual(rig.items(heading).count, 1, "the first picture stays")
        XCTAssertEqual(rig.items(span.pages[2].pageId), [], "nothing on the new page")
        XCTAssertEqual(rig.toasts.last?.text, L.plural("paste.pageChanged", count: 2, L.count(2)), "two not pasted")
    }
}
