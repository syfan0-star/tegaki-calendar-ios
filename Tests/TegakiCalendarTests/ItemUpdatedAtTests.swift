@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.4, §5.4 ItemUpdatedAtTests; RI-1's app side, RI-2): an item counts in neither of the one-page
// canvas's counts (`InkCanvasView.PageSignature`: the page id, `updatedAt`, the strokes, the tombstones), so every item
// operation must move `updatedAt` or the canvas keeps its ledger without the item and writes the page back without it at its
// next stroke. On both paths: paste → one stroke → the photo stays; a photo from a device whose clock is behind → one stroke →
// it stays; a move → one stroke → only the copy stays, the original a tombstone; a paste on a page whose `updatedAt` is an
// hour ahead → one stroke → it stays.

/// The one-page canvas as far as the items need it (Ink/InkCanvasView.swift `update(from:)` and `publishPage`): the real
/// `InkLedger`, reloaded from the screen's page only when its `PageSignature` moved (the page id, `updatedAt`, the strokes,
/// the tombstones: an item counts in neither count), and written back whole at every stroke (`OnePageSession.canvasWrote`).
@MainActor
final class ItemCanvasGateStandIn {
    let session: OnePageSession
    let ledger: InkLedger
    private let base = "item-tests"
    private var published: InkCanvasView.PageSignature
    private var second: TimeInterval = 0

    init(_ session: OnePageSession, layout: any PageLayout) {
        self.session = session
        ledger = InkLedger(page: session.page, layout: layout, deviceId: "item-test")
        var n = 0
        ledger.makeId = {
            n += 1
            return String(format: "1e1e0000-0000-4000-8000-%012x", n)
        }
        var ms = 1_790_000_200_000
        ledger.nowMs = {
            ms += 1
            return ms
        }
        _ = ledger.drawing()
        published = InkCanvasView.PageSignature(session.page)
    }

    /// The screen drew again: the canvas reloads the page only when its signature moved.
    func update() {
        let signature = InkCanvasView.PageSignature(session.page)
        guard signature != published else { return }
        ledger.reload(page: session.page, keepHistory: true)
        published = signature
    }

    /// The pen writes a short stroke at `origin` (after the screen drew again) and the page is written back.
    func draw(at origin: CGPoint = CGPoint(x: 300, y: 500)) {
        update()
        second += 1
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 3, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.016,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        let stroke = PKStroke(ink: PKInk(.pen, color: .black),
                              path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 1_790_000_000 + second)),
                              transform: .identity, mask: nil)
        _ = ledger.applyCanvasChange(PKDrawing(strokes: ledger.drawing().strokes + [stroke]))
        let page = ledger.page
        published = InkCanvasView.PageSignature(page)
        XCTAssertTrue(session.canvasWrote(page, madeFor: session.canvasIdentity(base: base), base: base))
    }
}

@MainActor
final class ItemUpdatedAtTests: XCTestCase {
    private var bed: SessionTestBed!
    private let sha = String(repeating: "9a", count: 32)
    private let d16 = "d-2026-11-16"

    override func setUp() async throws {
        bed = try SessionTestBed("ItemUpdatedAtTests")
    }

    override func tearDown() async throws {
        bed?.tearDown()
        bed = nil
    }

    private var nowMs: Int64 { InkPage.itemClock(bed.now) }

    private var dayLayout: DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: DayKey(year: 2026, month: 11, day: 16), events: [], inkBottoms: [:], now: bed.now,
                                              calendar: SessionTestBed.tokyo))
    }

    private func photo(_ n: Int, t: Int64? = nil) -> PaperItem {
        PaperItem(id: ItemHitTests.id(n), kind: .photo, cell: "grid", rect: CGRect(x: 40, y: 60, width: 200, height: 150),
                  t: t ?? InkPage.itemClock(bed.now), dev: "tests", day: "2026-11-16", img: sha, iw: 400, ih: 300, ib: 1_000)
    }

    private func onePage(_ page: InkPage) -> OnePageSession {
        let sleeper = bed.sessionSleeper
        let session = OnePageSession(sync: bed.engine, page: page, sleep: { await sleeper.sleep($0) },
                                     clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        return session
    }

    private func live(_ page: InkPage?) -> [String] {
        page.map { PaperItems.items(in: $0).map(\.id) } ?? []
    }

    // MARK: - The one page

    func testOnePagePasteThenAStrokeKeepsThePhoto() throws {
        let session = onePage(bed.page(d16, ["a"]))
        let canvas = ItemCanvasGateStandIn(session, layout: dayLayout)
        let added = photo(1)
        let now = nowMs
        XCTAssertNotNil(session.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(added.jsonValue, id: added.id, to: $0, now: now) })
        XCTAssertTrue(session.isDirty)
        canvas.draw()
        XCTAssertEqual(live(session.page), [added.id], "the photo stays after the stroke")
        XCTAssertEqual(session.page.liveStrokeIds.count, 2, "the stroke is written")
    }

    func testOnePagePhotoFromADeviceBehindThenAStrokeKeepsIt() throws {
        var local = bed.page(d16, ["a"])
        local.updatedAt = 1_790_000_500_000
        let session = onePage(local)
        let canvas = ItemCanvasGateStandIn(session, layout: dayLayout)
        // Another device, its clock an hour behind, pasted a photo: its page's updatedAt is older than this device's.
        let late = photo(2, t: 1_790_000_000_000 - 3_600_000)
        var remote = PaperItemEdit.add(late.jsonValue, id: late.id, to: bed.page(d16, ["a"]), now: late.t)
        remote.updatedAt = 1_790_000_000_000 - 3_600_000
        XCTAssertLessThan(remote.updatedAt, local.updatedAt)
        XCTAssertTrue(session.applyRemote(remote))
        XCTAssertGreaterThan(session.page.updatedAt, local.updatedAt, "the items changed: updatedAt goes up (RI-2)")
        canvas.draw()
        XCTAssertEqual(live(session.page), [late.id], "the arrived photo stays after the stroke")
    }

    func testOnePageMoveThenAStrokeKeepsOnlyTheCopy() throws {
        let original = photo(3)
        let start = PaperItemEdit.add(original.jsonValue, id: original.id, to: bed.page(d16, ["a"]), now: original.t)
        let session = onePage(start)
        let canvas = ItemCanvasGateStandIn(session, layout: dayLayout)
        let copyId = ItemHitTests.id(30)
        let now = nowMs + 5
        XCTAssertNotNil(session.applyLocalItemEdit(pageId: d16) {
            PaperItemEdit.replace(id: original.id, newId: copyId, in: $0, now: now) { $0["rect"] = PaperItem.rectJSON(CGRect(x: 300, y: 60, width: 200, height: 150)) }
        })
        canvas.draw()
        XCTAssertEqual(live(session.page), [copyId], "only the copy")
        XCTAssertNotNil(session.page.deleted[original.id], "the original is a tombstone")
    }

    func testOnePagePasteOnAPageAnHourAheadThenAStrokeKeepsThePhoto() throws {
        var ahead = bed.page(d16, ["a"])
        ahead.updatedAt = Int(nowMs) + 3_600_000
        let session = onePage(ahead)
        let canvas = ItemCanvasGateStandIn(session, layout: dayLayout)
        let added = photo(4)
        let now = nowMs
        let edited = try XCTUnwrap(session.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(added.jsonValue, id: added.id, to: $0, now: now) })
        XCTAssertEqual(edited.updatedAt, ahead.updatedAt + 1, "max(updatedAt + 1, now)")
        canvas.draw()
        XCTAssertEqual(live(session.page), [added.id])
    }

    func testOnePageRemoteWithoutItemChangesKeepsItsUpdatedAt() throws {
        let local = bed.page(d16, ["a"])
        let session = onePage(local)
        var remote = bed.page(d16, ["a", "z"])
        remote.updatedAt = local.updatedAt
        XCTAssertTrue(session.applyRemote(remote))
        XCTAssertEqual(session.page.updatedAt, max(local.updatedAt, remote.updatedAt), "no item changed: 1.6.1's merge")
    }

    // MARK: - The joined window

    private func openDays() async -> SpanSession {
        let session = bed.session(.day, focus: DayKey(year: 2026, month: 11, day: 16))
        await session.prefetch()
        XCTAssertTrue(session.pageIds.contains(d16), "\(session.pageIds)")
        return session
    }

    func testJoinedPasteThenAStrokeKeepsThePhoto() async throws {
        await bed.startSynced()
        try bed.engine.save(bed.page(d16, ["a"]))
        await bed.flushDebounce()
        let session = await openDays()
        let ledger = JoinedLedgerStandIn(session)
        let before = try XCTUnwrap(session.page(d16))
        let version = session.windowVersion
        let added = photo(5)
        let now = nowMs
        let edited = try XCTUnwrap(session.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(added.jsonValue, id: added.id, to: $0, now: now) })
        XCTAssertGreaterThan(edited.updatedAt, before.updatedAt)
        XCTAssertGreaterThan(session.windowVersion, version, "the window is composed again (the canvas reads it)")
        ledger.take()
        ledger.draw(on: d16)
        ledger.deliver()
        XCTAssertEqual(live(session.page(d16)), [added.id], "the photo stays after the stroke")
        XCTAssertEqual(session.page(d16)?.liveStrokeIds.count, 2)
        _ = session.saveAll()
        XCTAssertEqual(live(bed.store.load(d16)), [added.id], "saved with the owner page")
    }

    func testJoinedPhotoFromADeviceBehindThenAStrokeKeepsIt() async throws {
        await bed.startSynced()
        var local = bed.page(d16, ["a"])
        local.updatedAt = 1_790_000_500_000
        try bed.engine.save(local)
        await bed.flushDebounce()
        let session = await openDays()
        let ledger = JoinedLedgerStandIn(session)
        let before = try XCTUnwrap(session.page(d16)?.updatedAt)
        let late = photo(6, t: 1_790_000_000_000 - 3_600_000)
        var remote = PaperItemEdit.add(late.jsonValue, id: late.id, to: bed.page(d16, ["a"]), now: late.t)
        remote.updatedAt = 1_790_000_000_000 - 3_600_000
        bed.db.simulateRemoteSave(try bed.record(remote))
        await bed.engine.syncNow()
        XCTAssertEqual(live(session.page(d16)), [late.id])
        XCTAssertGreaterThan(try XCTUnwrap(session.page(d16)?.updatedAt), before, "the items changed: updatedAt goes up")
        ledger.take()
        ledger.draw(on: d16)
        ledger.deliver()
        XCTAssertEqual(live(session.page(d16)), [late.id], "the arrived photo stays after the stroke")
    }

    func testJoinedMoveThenAStrokeKeepsOnlyTheCopy() async throws {
        await bed.startSynced()
        let original = photo(7)
        try bed.engine.save(PaperItemEdit.add(original.jsonValue, id: original.id, to: bed.page(d16, ["a"]), now: original.t))
        await bed.flushDebounce()
        let session = await openDays()
        let ledger = JoinedLedgerStandIn(session)
        let copyId = ItemHitTests.id(70)
        let now = nowMs + 5
        XCTAssertNotNil(session.applyLocalItemEdit(pageId: d16) {
            PaperItemEdit.replace(id: original.id, newId: copyId, in: $0, now: now) { $0["rect"] = PaperItem.rectJSON(CGRect(x: 300, y: 60, width: 200, height: 150)) }
        })
        ledger.take()
        ledger.draw(on: d16)
        ledger.deliver()
        XCTAssertEqual(live(session.page(d16)), [copyId])
        XCTAssertNotNil(session.page(d16)?.deleted[original.id])
    }

    func testJoinedPasteOnAPageAnHourAheadThenAStrokeKeepsThePhoto() async throws {
        await bed.startSynced()
        var ahead = bed.page(d16, ["a"])
        ahead.updatedAt = Int(nowMs) + 3_600_000
        try bed.engine.save(ahead)
        await bed.flushDebounce()
        let session = await openDays()
        let ledger = JoinedLedgerStandIn(session)
        let held = try XCTUnwrap(session.page(d16)?.updatedAt)
        let added = photo(8)
        let now = nowMs
        let edited = try XCTUnwrap(session.applyLocalItemEdit(pageId: d16) { PaperItemEdit.add(added.jsonValue, id: added.id, to: $0, now: now) })
        XCTAssertEqual(edited.updatedAt, held + 1)
        ledger.take()
        ledger.draw(on: d16)
        ledger.deliver()
        XCTAssertEqual(live(session.page(d16)), [added.id])
    }
}
