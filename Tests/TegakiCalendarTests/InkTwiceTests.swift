import InkModel
import Layout
import PencilKit
import SwiftUI
import XCTest
@testable import TegakiCalendar

/// 1.9: the same strokes pasted twice. A paste of strokes copied in another app keeps their date and their points and only lies elsewhere, and up to
/// 1.8 the ledger took the second copy for the first: it was on the screen, was never saved and was gone when the page opened again. Now every stroke
/// the canvas shows is on the page, whatever is pasted, written, erased, moved, undone or laid out again, and none is there twice.
/// PencilKit is stood in for by what it does to a canvas: its drawing is another one, and the ledger or the canvas's delegate hears of it.
@MainActor
final class InkTwiceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)
    private var bed: SessionTestBed!

    override func setUp() async throws { bed = try SessionTestBed("InkTwiceTests") }

    override func tearDown() async throws {
        bed?.tearDown()
        bed = nil
    }

    // MARK: The ledger, one page

    /// Three copies on two days and twice at one place: each has its own id and its day, the eraser takes the one it came to, ↶ brings that one back,
    /// ↷ takes it again, and the page that is saved and opened again is the same byte for byte and shows the same.
    func testEveryCopyIsOnThePageAndGoesAlone() throws {
        let layout = month(), days = [7, 7, 20, 20].map { DayKey(year: 2026, month: 10, day: $0) }
        for gone in days.indices {
            let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
            var canvas = ledger.drawing().strokes
            for (n, day) in days.enumerated() {
                let cell = try XCTUnwrap(layout.cells[.day(day)]), place = CGPoint(x: cell.minX + 20, y: cell.minY + (n == 1 ? 90 : 40))
                canvas.append(clip(at: place))
                let change = ledger.applyCanvasChange(PKDrawing(strokes: canvas))
                XCTAssertEqual(change.added.map(\.cell), [.day(day)], "copy \(n + 1)")
                XCTAssertEqual(change.removedIds, [], "copy \(n + 1)")
                agree(canvas, ledger, "copy \(n + 1)")
                XCTAssertTrue(ledger.applyCanvasChange(PKDrawing(strokes: canvas)).isEmpty, "told of again: nothing new")
            }
            let id = try XCTUnwrap(ledger.ids(of: canvas)[gone])
            canvas.remove(at: gone)
            XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: canvas)).removedIds.count, 1)
            // The third and the fourth lie on each other: either may stand for the other.
            if gone < 2 { XCTAssertFalse(ledger.page.isLive(id), "copy \(gone + 1) itself") }
            agree(canvas, ledger, "without copy \(gone + 1)")
            let three = places(canvas)
            canvas = try XCTUnwrap(ledger.undo()).strokes
            XCTAssertEqual(canvas.count, 4)
            agree(canvas, ledger, "↶")
            canvas = try XCTUnwrap(ledger.redo()).strokes
            XCTAssertEqual(places(canvas), three)
            agree(canvas, ledger, "↷")
            let saved = try InkPageCodec.encode(ledger.page), opened = InkLedger(page: try InkPageCodec.decode(saved), layout: layout)
            let shown = opened.drawing()
            XCTAssertEqual(places(shown.strokes), three)
            XCTAssertTrue(opened.applyCanvasChange(shown).isEmpty)
            XCTAssertEqual(try InkPageCodec.encode(opened.page), saved)
        }
    }

    /// Several copies in one paste, and the first undone: ↶ takes all of one paste and nothing of another.
    func testAPasteOfSeveralIsOneStep() throws {
        let layout = month(), ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
        let first = [clip(at: CGPoint(x: 300, y: 400)), clip(at: CGPoint(x: 300, y: 430))], second = [clip(at: CGPoint(x: 700, y: 400)), clip(at: CGPoint(x: 700, y: 430))]
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: first)).added.count, 2)
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: first + second)).added.count, 2)
        XCTAssertEqual(places(try XCTUnwrap(ledger.undo()).strokes), places(first))
        XCTAssertEqual(ledger.undo()?.strokes.count, 0)
        XCTAssertNil(ledger.undo())
        XCTAssertEqual(places(try XCTUnwrap(ledger.redo()).strokes), places(first))
        XCTAssertEqual(places(try XCTUnwrap(ledger.redo()).strokes), places(first + second))
    }

    /// Two strokes of one date that begin at one place and are not the same, in another colour or going elsewhere (a copy coloured anew; an app that gives
    /// all its strokes one date): both are on the page, and the one the eraser leaves is the one that stays, whichever PencilKit holds first.
    func testStrokesThatOnlyBeginAlikeAreToldApart() {
        let layout = month(), at = CGPoint(x: 300, y: 400)
        for (what, other) in [("another colour", clip(at: at, color: .red)), ("another way", clip(at: at, step: CGVector(dx: -3, dy: 7)))] {
            for order in [[clip(at: at), other], [other, clip(at: at)]] {
                for stays in [0, 1] {
                    let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
                    XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: order)).added.count, 2, what)
                    agree(order, ledger, what)
                    _ = ledger.applyCanvasChange(PKDrawing(strokes: [order[stays]]))
                    agree([order[stays]], ledger, "\(what), \(stays) stays")
                }
                // The known one second in the canvas's order: the new one is the other.
                let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
                _ = ledger.applyCanvasChange(PKDrawing(strokes: [order[1]]))
                XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: order)).added.count, 1, what)
                agree(order, ledger, what)
            }
        }
    }

    /// The lasso moves one copy to another day: its twin stays, and ↶ puts it back.
    func testTheLassoMovesOneCopy() throws {
        let layout = month(), ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
        let canvas = [clip(at: CGPoint(x: 300, y: 400)), clip(at: CGPoint(x: 700, y: 400))]
        _ = ledger.applyCanvasChange(PKDrawing(strokes: canvas))
        let id = try XCTUnwrap(ledger.ids(of: canvas)[1])
        XCTAssertEqual(ledger.moveStrokes(ids: [id], by: CGVector(dx: 0, dy: 200)).newIds.count, 1)
        let moved = ledger.drawing().strokes
        XCTAssertEqual(places(moved), places([clip(at: CGPoint(x: 300, y: 400)), clip(at: CGPoint(x: 700, y: 600))]))
        agree(moved, ledger, "moved")
        let back = try XCTUnwrap(ledger.undo()).strokes
        XCTAssertEqual(places(back), places(canvas))
        agree(back, ledger, "↶")
    }

    /// Another device's page lands under the pen, with one copy of its own at the place of ours and one of ours erased; the canvas is not redrawn yet. The
    /// pen lifts, or the same strokes are pasted once more: that one line is new, the erased copy does not come back and nothing is there twice.
    func testAnotherDevicesPageUnderThePen() throws {
        let layout = month(), here = CGPoint(x: 300, y: 400), there = CGPoint(x: 700, y: 400)
        for (what, last) in [("the pen's", pen(at: CGPoint(x: 300, y: 600), second: 5)), ("a third copy", clip(at: CGPoint(x: 300, y: 600)))] {
            let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout), canvas = [clip(at: here), clip(at: there)]
            _ = ledger.applyCanvasChange(PKDrawing(strokes: canvas))
            let ids = ledger.ids(of: canvas).compactMap { $0 }
            var page = ledger.page
            page.remove(ids: [ids[1]], at: 1_790_000_009_000)
            var theirs = try XCTUnwrap(ledger.page.strokes[ids[0]])
            theirs.id = "theirs"
            page.add(theirs)
            ledger.reload(page: page, keepHistory: true)
            let change = ledger.applyCanvasChange(PKDrawing(strokes: canvas + [last]))
            XCTAssertEqual([change.added.count, change.removedIds.count], [1, 0], what)
            let shown = ledger.drawing().strokes
            XCTAssertEqual(places(shown), places([clip(at: here), clip(at: here), last]), what)
            agree(shown, ledger, what)
        }
        // Ours is erased here before the canvas is shown again: that one goes, and what stands there of the other's is nobody's.
        for first in [here, there] {
            let ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout), canvas = [clip(at: first), clip(at: first == here ? there : here)]
            _ = ledger.applyCanvasChange(PKDrawing(strokes: canvas))
            let ids = ledger.ids(of: canvas).compactMap { $0 }
            var page = ledger.page
            page.remove(ids: [ids[1]], at: 1_790_000_009_000)
            ledger.reload(page: page, keepHistory: true)
            XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: [canvas[1]])).removedIds, [ids[0]])
            XCTAssertEqual(ledger.page.liveStrokeCount, 0)
            XCTAssertEqual(ledger.drawing().strokes.count, 0)
        }
    }

    /// PencilKit moves strokes by itself (「空白を挿入」: all below a place go down), and the page has never kept that. Copies or not, nothing is new then,
    /// nothing erased, and the eraser still takes the one it came to.
    func testWhatPencilKitMovesIsNeverTwice() {
        let layout = month(), ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
        let canvas = [clip(at: CGPoint(x: 300, y: 400)), clip(at: CGPoint(x: 300, y: 500)), clip(at: CGPoint(x: 700, y: 500)), pen(at: CGPoint(x: 320, y: 520), second: 1)]
        _ = ledger.applyCanvasChange(PKDrawing(strokes: canvas))
        let page = ledger.page
        var down = canvas.map { $0.transform.ty < 450 && $0.path.first!.location.applying($0.transform).y < 450 ? $0 : moved($0, by: CGVector(dx: 0, dy: 68)) }
        XCTAssertTrue(ledger.applyCanvasChange(PKDrawing(strokes: down)).isEmpty)
        XCTAssertEqual(ledger.page, page)
        down.remove(at: 1)
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: down)).removedIds.count, 1)
        XCTAssertEqual(places(ledger.drawing().strokes), places([canvas[0], canvas[2], canvas[3]]))
        // Told in another order, each is still the one it was nearest to.
        let two = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout), pair = Array(canvas[0..<2])
        _ = two.applyCanvasChange(PKDrawing(strokes: pair))
        let turned = pair.reversed().map { moved($0, by: CGVector(dx: 0, dy: 30)) }
        XCTAssertTrue(two.applyCanvasChange(PKDrawing(strokes: turned)).isEmpty)
        XCTAssertEqual(two.applyCanvasChange(PKDrawing(strokes: [turned[0]])).removedIds.count, 1)
        XCTAssertEqual(places(two.drawing().strokes), places([pair[1]]))
        // Moved and one of them erased in one change: the one that is left is the nearest. Moved far first: where they lie since then counts.
        for far in [false, true] {
            let both = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout), away = pair.map { moved($0, by: CGVector(dx: 0, dy: far ? 200 : 30)) }
            _ = both.applyCanvasChange(PKDrawing(strokes: pair))
            if far { XCTAssertTrue(both.applyCanvasChange(PKDrawing(strokes: away)).isEmpty) }
            XCTAssertEqual(both.applyCanvasChange(PKDrawing(strokes: [away[far ? 0 : 1]])).removedIds.count, 1)
            XCTAssertEqual(places(both.drawing().strokes), places([pair[far ? 0 : 1]]))
        }
    }

    /// More copies than the drawing can give a date of their own (64): every one is drawn, known and erased alone, and the page opens with all of them.
    func testAHundredCopies() {
        let layout = month(), ledger = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
        let canvas = (0..<100).map { clip(at: CGPoint(x: 300 + CGFloat($0 % 10) * 30, y: 400 + CGFloat($0 / 10) * 12)) }
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: canvas)).added.count, 100)
        var shown = ledger.drawing().strokes
        XCTAssertTrue(ledger.applyCanvasChange(PKDrawing(strokes: shown)).isEmpty)
        agree(shown, ledger, "a hundred")
        shown.removeSubrange(70..<75)
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: shown)).removedIds.count, 5)
        agree(shown, ledger, "five less")
        // One place: the 65th and later have one fingerprint in the rebuilt drawing too.
        let pile = InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout), at = CGPoint(x: 300, y: 400)
        XCTAssertEqual(pile.applyCanvasChange(PKDrawing(strokes: Array(repeating: clip(at: at), count: 80))).added.count, 80)
        var heap = pile.drawing().strokes
        XCTAssertEqual(heap.count, 80)
        pile.bind(to: PKDrawing(strokes: heap))
        XCTAssertTrue(pile.applyCanvasChange(PKDrawing(strokes: heap)).isEmpty)
        heap.removeLast()
        XCTAssertEqual(pile.applyCanvasChange(PKDrawing(strokes: heap)).removedIds.count, 1)
        agree(heap, pile, "a heap")
    }

    // MARK: The joined pages

    /// A copy on each of two joined pages: each stroke is its own page's. A copy the canvas lost without the eraser comes back, and one pasted before the
    /// canvas shows it again is new, not the lost one.
    func testCopiesAcrossTwoJoinedPages() throws {
        let layout = weeks(), ledger = joined(layout), pages = layout.pages.map(\.pageId)
        let origins = try pages.map { try XCTUnwrap(layout.cells[SpanName.prefixed(.grid, page: $0)]).origin }
        let place = CGVector(dx: 300, dy: 400)
        var canvas = origins.map { clip(at: CGPoint(x: $0.x + place.dx, y: $0.y + place.dy)) }
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: [canvas[0]]), allowRemovals: false).added.count, 1)
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: canvas), allowRemovals: false).added.count, canvas.count - 1)
        XCTAssertEqual(Set(ledger.page.liveStrokes.compactMap { SpanName.split($0.id)?.page }), Set(pages), "each its page's")
        agree(canvas, ledger, "a copy on each page")
        // The pen is the tool: the canvas lost one, and before it is shown again another is pasted elsewhere.
        let lost = try XCTUnwrap(ledger.ids(of: canvas)[1])
        canvas.remove(at: 1)
        XCTAssertEqual(ledger.applyCanvasChange(PKDrawing(strokes: canvas), allowRemovals: false).refusedRemovals, [lost])
        canvas.append(clip(at: CGPoint(x: origins[0].x + 300, y: origins[0].y + 700)))
        let change = ledger.applyCanvasChange(PKDrawing(strokes: canvas), allowRemovals: false)
        XCTAssertEqual([change.added.count, change.removedIds.count], [1, 0])
        XCTAssertEqual(change.refusedRemovals, [lost])
        canvas = ledger.drawing().strokes
        XCTAssertEqual(canvas.count, pages.count + 1)
        agree(canvas, ledger, "shown again")
        // The only one of its fingerprint, lost and pasted again elsewhere.
        let alone = joined(layout), here = clip(at: CGPoint(x: origins[0].x + 300, y: origins[0].y + 400)), there = clip(at: CGPoint(x: origins[1].x + 300, y: origins[1].y + 400))
        _ = alone.applyCanvasChange(PKDrawing(strokes: [here]), allowRemovals: false)
        XCTAssertEqual(alone.applyCanvasChange(PKDrawing(), allowRemovals: false).refusedRemovals.count, 1)
        XCTAssertEqual(alone.applyCanvasChange(PKDrawing(strokes: [there]), allowRemovals: false).added.count, 1)
        XCTAssertEqual(places(alone.drawing().strokes), places([here, there]))
    }

    // MARK: Anything in any order

    /// 200 sessions of 30 steps on one page and on the joined pages: paste (one to three copies, also on each other and of strokes that only begin alike),
    /// write, erase, the lasso, ↶, ↷, the rows laid out again, another device's page under the pen, PencilKit's own move and the page saved and opened again.
    /// After every step each stroke of the canvas is one of the page's at its place, and the page has no other.
    func testTheCanvasAndThePageAgreeAfterEveryStep() throws {
        var steps: [String: Int] = [:]
        for seed in 0..<200 {
            var random = Seeded(state: UInt64(seed) &* 0x9E37_79B9_7F4A_7C15 &+ 1)
            let isJoined = seed % 2 == 1
            var layout: any PageLayout = isJoined ? weeks() : month()
            var ledger = isJoined ? joined(layout) : InkLedger(page: InkPage.empty(pageId: layout.pageId), layout: layout)
            var canvas: [PKStroke] = ledger.drawing().strokes, count = 0, second = 0.0
            let size = isJoined ? CGSize(width: 2_800, height: 2_000) : CGSize(width: 1_300, height: 900)
            func anywhere() -> CGPoint { CGPoint(x: CGFloat.random(in: 60...size.width, using: &random), y: CGFloat.random(in: 60...size.height, using: &random)) }
            func show(_ drawing: PKDrawing) {
                canvas = drawing.strokes
                ledger.bind(to: drawing)
            }
            func tell(erasing: Bool = false) -> InkChange { ledger.applyCanvasChange(PKDrawing(strokes: canvas), allowRemovals: erasing) }
            for step in 0..<30 {
                let what = ["paste", "paste", "paste", "write", "erase", "erase", "lasso", "undo", "redo", "relayout", "remote", "space", "open"].randomElement(using: &random)!
                let name = "session \(seed), step \(step): \(what)"
                steps[what, default: 0] += 1
                switch what {
                case "paste":
                    let n = Int.random(in: 1...3, using: &random)
                    for _ in 0..<n {
                        let on = Bool.random(using: &random) ? canvas.randomElement(using: &random) : nil
                        let kind = Int.random(in: 0..<6, using: &random)
                        canvas.append(clip(at: on.map { $0.path.first!.location.applying($0.transform) } ?? anywhere(), color: kind == 4 ? .red : .black,
                                           step: kind == 5 ? CGVector(dx: -3, dy: 7) : CGVector(dx: 5, dy: 1)))
                    }
                    let change = tell()
                    XCTAssertEqual([change.added.count, change.removedIds.count], [n, 0], name)
                    count += n
                case "write":
                    second += 1
                    canvas.append(pen(at: anywhere(), second: second))
                    XCTAssertEqual(tell().added.count, 1, name)
                    count += 1
                case "erase":
                    guard !canvas.isEmpty else { continue }
                    let n = min(canvas.count, Int.random(in: 1...2, using: &random))
                    for _ in 0..<n { canvas.remove(at: Int.random(in: canvas.indices, using: &random)) }
                    XCTAssertEqual(tell(erasing: true).removedIds.count, n, name)
                    count -= n
                case "lasso":
                    let ids = ledger.ids(of: canvas).compactMap { $0 }.filter { _ in Int.random(in: 0..<3, using: &random) == 0 }
                    let others = ledger.page.strokes.filter { !ids.contains($0.key) }
                    let result = ledger.moveStrokes(ids: ids, by: CGVector(dx: Int.random(in: -90...90, using: &random), dy: 31))
                    XCTAssertEqual(result.newIds.count, ids.count, name)
                    XCTAssertEqual(ledger.page.strokes.filter { !result.newIds.contains($0.key) }, others, "\(name): the others stay")
                    show(ledger.drawing())
                case "undo":
                    if let drawing = ledger.undo() { show(drawing) }
                    count = ledger.page.liveStrokeCount
                case "redo":
                    if let drawing = ledger.redo() { show(drawing) }
                    count = ledger.page.liveStrokeCount
                case "relayout":
                    if !isJoined { layout = month(rows: Bool.random(using: &random) ? 288 : 0) }
                    show(ledger.relayout(layout))
                case "remote":
                    var page = ledger.page
                    let mine = page.liveStrokes.randomElement(using: &random), gone = page.liveStrokeIds.randomElement(using: &random)
                    if var theirs = mine {
                        theirs.id = (SpanName.split(theirs.id).map { $0.page + "|" } ?? "") + "theirs-\(step)"
                        page.add(theirs)
                        count += 1
                    }
                    if let gone { page.remove(ids: [gone], at: 1_790_000_100_000 + step) }
                    if gone != nil { count -= 1 }
                    ledger.reload(page: page, keepHistory: true)
                    canvas.append(clip(at: anywhere()))
                    let change = tell()
                    XCTAssertEqual([change.added.count, change.removedIds.count], [1, 0], name)
                    count += 1
                    show(ledger.drawing())
                case "space":
                    let from = CGFloat.random(in: 60...size.height, using: &random), page = ledger.page
                    canvas = canvas.map { $0.path.first!.location.applying($0.transform).y < from ? $0 : moved($0, by: CGVector(dx: 0, dy: 68)) }
                    XCTAssertTrue(tell().isEmpty, name)
                    XCTAssertEqual(ledger.page, page, name)
                    show(ledger.drawing())
                default:
                    let saved = try InkPageCodec.encode(ledger.page), page = try InkPageCodec.decode(saved)
                    ledger = isJoined ? joined(layout, page) : InkLedger(page: page, layout: layout)
                    show(ledger.drawing())
                    XCTAssertTrue(tell().isEmpty, name)
                    XCTAssertEqual(try InkPageCodec.encode(ledger.page), saved, name)
                }
                XCTAssertEqual(ledger.page.liveStrokeCount, count, name)
                XCTAssertEqual(ledger.journal.contains { !$0.added.allSatisfy { SpanName.split($0.id) != nil } }, false, name)
                agree(canvas, ledger, name)
                if testRun?.failureCount ?? 0 > 0 { return }
            }
        }
        XCTAssertEqual(steps.count, 10, "\(steps)")
    }

    // MARK: The canvases

    /// The paper itself, one page and the joined ones: PencilKit pastes three copies, one after another. The page that is handed on has them, and the canvas's
    /// drawing was not set meanwhile. A copy that lands off the paper leaves alone. The lasso lifts the one it holds.
    func testThePapersCanvas() async throws {
        let nov16 = DayKey(year: 2026, month: 11, day: 16), session = bed.session(.week, focus: nov16)
        await session.prefetch()
        let week = try XCTUnwrap(session.layout.pages.first { $0.pageId == "w-2026-11-16" } as? WeekPageLayout)
        let from = try XCTUnwrap(session.layout.cells[SpanName.prefixed(.grid, page: "w-2026-11-16")]).origin
        for (name, span, origin) in [("one page", nil, CGPoint.zero), ("the joined pages", session, from)] as [(String, SpanSession?, CGPoint)] {
            final class Owner { var page: InkPage; init(_ page: InkPage) { self.page = page } }
            let layout: any PageLayout = span?.layout ?? week, owner = Owner(InkPage.empty(pageId: layout.pageId))
            let view = InkCanvasView(layout: layout, paper: .week(WeekPaperContent(layout: week)), tool: .ink(InkPresets.defaultPen), allowFinger: false,
                                     page: Binding(get: { owner.page }, set: { owner.page = $0 }), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                                     undoTrigger: 0, redoTrigger: 0, span: span)
            let coordinator = InkCanvasView.Coordinator(parent: view), canvas = span == nil ? PaperCanvasView() : InkBandCanvasView()
            let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: canvas)
            coordinator.attach(container)
            container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
            container.layoutIfNeeded()
            for _ in 0..<24 { await Task.yield() }
            func paste(_ point: CGPoint) {
                canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [clip(at: point)])
                coordinator.canvasViewDrawingDidChange(canvas)
            }
            let sets = coordinator.setDrawingCount, at = [CGPoint(x: 300, y: 400), CGPoint(x: 700, y: 600), CGPoint(x: 300, y: 400)].map { CGPoint(x: origin.x + $0.x, y: origin.y + $0.y) }
            for (n, point) in at.enumerated() {
                paste(point)
                XCTAssertEqual(canvas.drawing.strokes.count, n + 1, name)
                XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, n + 1, name)
                XCTAssertEqual(span == nil ? owner.page.liveStrokeCount : { _ = session.saveAll(); return bed.store.load("w-2026-11-16").liveStrokeCount }(), n + 1, "\(name): saved")
                agree(canvas.drawing.strokes, coordinator.ledger, name)
            }
            XCTAssertEqual(coordinator.setDrawingCount, sets, "\(name): the drawing is PencilKit's")
            paste(CGPoint(x: origin.x + 300, y: -500))
            XCTAssertEqual(places(canvas.drawing.strokes), places(at.map { clip(at: $0) }), "\(name): off the paper, it leaves, and the others stay")
            XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, 3, name)
            // The lasso round a fourth, and one more beside it that PencilKit has not told of: that is not the one the lasso holds.
            let fourth = CGPoint(x: origin.x + 500, y: origin.y + 700), box = CGRect(x: fourth.x - 20, y: fourth.y - 20, width: 80, height: 60)
            paste(fourth)
            coordinator.overlay(container.overlayView, didFinishLasso: [CGPoint(x: box.minX, y: box.minY), CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.maxX, y: box.maxY), CGPoint(x: box.minX, y: box.maxY)])
            let untold = clip(at: CGPoint(x: fourth.x + 2, y: fourth.y + 4))
            canvas.delegate = nil
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [untold])
            canvas.delegate = coordinator
            XCTAssertNotNil(coordinator.overlayWillBeginMove(container.overlayView), name)
            XCTAssertEqual(places(canvas.drawing.strokes), places(at.map { clip(at: $0) } + [untold]), "\(name): the lasso holds one")
            coordinator.overlay(container.overlayView, didEndMoveBy: CGVector(dx: 0, dy: 90))
            XCTAssertEqual(places(canvas.drawing.strokes), places((at + [CGPoint(x: fourth.x, y: fourth.y + 90)]).map { clip(at: $0) }), name)
            agree(canvas.drawing.strokes, coordinator.ledger, name)
            coordinator.detach()
        }
    }

    /// A line is painted again only on a canvas whose every stroke the ledger has: a second copy PencilKit has not told of is not set over.
    func testACopyOnItsWayIsNotPaintedOver() async throws {
        let layout = month(), view = InkCanvasView(layout: layout, paper: .month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: [], chips: [], holidayNames: [:])),
                                                   tool: .ink(InkPresets.defaultPen), allowFinger: false, page: .constant(InkPage.empty(pageId: layout.pageId)), initialScrollY: 0,
                                                   onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0)
        let coordinator = InkCanvasView.Coordinator(parent: view), container = InkCanvasContainerView(paperView: PaperView(content: view.paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutIfNeeded()
        for _ in 0..<24 { await Task.yield() }
        let canvas = container.canvasView, both = [clip(at: CGPoint(x: 300, y: 400)), clip(at: CGPoint(x: 700, y: 400))]
        coordinator.inkStays.sleep = { _ in }
        coordinator.inkStays.live = { _ in false }
        coordinator.inkStays.painted = { strokes, _ in strokes.map { _ in false } }
        canvas.drawing = PKDrawing(strokes: [both[0]])
        coordinator.canvasViewDrawingDidChange(canvas)
        canvas.delegate = nil
        canvas.drawing = PKDrawing(strokes: both)
        canvas.delegate = coordinator
        await coordinator.inkStays.done()
        XCTAssertEqual(coordinator.inkStays.repainted, 0)
        XCTAssertEqual(places(canvas.drawing.strokes), places(both), "it is still there")
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(coordinator.ledger.page.liveStrokeCount, 2, "and taken when PencilKit tells")
        coordinator.inkStays.stop()
        coordinator.detach()
    }

    /// The all-day band of two weeks: copies in one week, in the other and on each other; each goes alone, ↶ and ↷ bring it and take it, the lasso lifts one.
    func testTheAllDayBand() throws {
        let nov9 = DayKey(year: 2026, month: 11, day: 9), session = BandInkSession(sync: bed.engine, sleep: { _ in }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0), (band: BandBed.week(nov9.adding(days: 7)), origin: PaperSpec.weekWidth)]))
        let model = BandInkModel(session: session, deviceId: "twice", nowMs: { BandBed.nowMs }, uptime: { 100 }, sleep: { _ in }), canvas = BandCanvasStandIn(model)
        func tell(_ strokes: [PKStroke], _ tool: CanvasTool = .ink(InkPresets.defaultPen)) {
            canvas.drawing = PKDrawing(strokes: strokes)
            model.canvasChanged(canvas.drawing, tool: tool)
        }
        let at = [CGPoint(x: 300, y: 12), CGPoint(x: PaperSpec.weekWidth + 300, y: 12), CGPoint(x: 300, y: 12), CGPoint(x: 600, y: 30)]
        for n in at.indices {
            tell(canvas.drawing.strokes + [clip(at: at[n])])
            XCTAssertEqual(model.liveIds.count, n + 1)
        }
        XCTAssertEqual(canvas.shows, 0, "the drawing is PencilKit's")
        // Above the band: it leaves, and its twins stay.
        tell(canvas.drawing.strokes + [clip(at: CGPoint(x: 500, y: -60))])
        XCTAssertEqual(places(canvas.drawing.strokes), places(at.map { clip(at: $0) }))
        XCTAssertEqual(model.liveIds.count, 4)
        _ = session.saveAll()
        XCTAssertEqual(["wa-2026-11-09", "wa-2026-11-16"].map { bed.store.load($0).liveStrokeCount }, [3, 1])
        tell(canvas.drawing.strokes.filter { StrokeGeometry.paperBounds(of: $0).midX < PaperSpec.weekWidth }, .eraser)
        _ = session.saveAll()
        XCTAssertEqual(["wa-2026-11-09", "wa-2026-11-16"].map { bed.store.load($0).liveStrokeCount }, [3, 0], "the other week's alone")
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(places(canvas.drawing.strokes), places(at.map { clip(at: $0) }))
        XCTAssertTrue(model.redoStep())
        XCTAssertEqual(places(canvas.drawing.strokes), places([at[0], at[2], at[3]].map { clip(at: $0) }))
        // Pasted once more and at once the lasso, before the canvas showed the page again: one of the two is lifted.
        tell(canvas.drawing.strokes + [clip(at: CGPoint(x: 700, y: 30)), clip(at: CGPoint(x: 800, y: 30))])
        model.select(inside: [CGPoint(x: 690, y: 10), CGPoint(x: 760, y: 10), CGPoint(x: 760, y: 60), CGPoint(x: 690, y: 60)])
        // One more beside it that PencilKit has not told of: it is not the one the lasso holds, and is taken before that moves.
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [clip(at: CGPoint(x: 702, y: 34))])
        XCTAssertEqual(model.beginMove().count, 1)
        XCTAssertEqual(places(canvas.drawing.strokes), places([at[0], at[2], at[3], CGPoint(x: 800, y: 30), CGPoint(x: 702, y: 34)].map { clip(at: $0) }))
        XCTAssertTrue(model.moveSelection(by: CGVector(dx: 0, dy: 8)))
        XCTAssertEqual(places(canvas.drawing.strokes), places([at[0], at[2], at[3], CGPoint(x: 800, y: 30), CGPoint(x: 702, y: 34), CGPoint(x: 700, y: 38)].map { clip(at: $0) }))
    }

    /// A card's margin: as the paper, and a copy below the margin is dropped without the others.
    func testACardsMargin() throws {
        let card = try CardMarginBed("InkTwiceTests")
        defer { card.tearDown() }
        let model = card.model(.day(DayKey(year: 2027, month: 3, day: 2)))
        var canvas: [PKStroke] = []
        func tell(_ strokes: [PKStroke]) {
            canvas = strokes
            if let kept = model.screened(PKDrawing(strokes: canvas), maxHeightLu: 600) { canvas = kept.strokes }
            model.take(PKDrawing(strokes: canvas))
        }
        let at = [CGPoint(x: 100, y: 40), CGPoint(x: 500, y: 90), CGPoint(x: 100, y: 40)]
        for n in at.indices {
            tell(canvas + [clip(at: at[n])])
            XCTAssertEqual(model.session.page.liveStrokeCount, n + 1)
        }
        tell(canvas + [clip(at: CGPoint(x: 100, y: 700))])
        XCTAssertEqual(places(canvas), places(at.map { clip(at: $0) }))
        XCTAssertEqual(model.session.page.liveStrokeCount, 3)
        tell([canvas[0], canvas[2]])
        agree(canvas, model.ledger, "the margin")
        model.showDrawing = { canvas = $0.strokes }
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(places(canvas), places(at.map { clip(at: $0) }))
        XCTAssertTrue(model.redoStep())
        XCTAssertEqual(places(canvas), places([at[0], at[2]].map { clip(at: $0) }))
    }

    // MARK: Helpers

    /// What PencilKit pastes of strokes copied in another app: always the same date and the same points, at another place each time.
    private func clip(at place: CGPoint, color: UIColor = .black, step: CGVector = CGVector(dx: 5, dy: 1)) -> PKStroke {
        stroke(from: CGPoint(x: 100, y: 200), step: step, date: Date(timeIntervalSince1970: 1_780_000_000.123_456), color: color,
               transform: CGAffineTransform(translationX: place.x - 100, y: place.y - 200))
    }

    /// A line the pen writes.
    private func pen(at place: CGPoint, second: TimeInterval) -> PKStroke {
        stroke(from: place, step: CGVector(dx: 3, dy: 2), date: now.addingTimeInterval(second), color: .black, transform: .identity)
    }

    private func stroke(from: CGPoint, step: CGVector, date: Date, color: UIColor, transform: CGAffineTransform) -> PKStroke {
        let points = (0..<6).map { i in
            PKStrokePoint(location: CGPoint(x: from.x + CGFloat(i) * step.dx, y: from.y + CGFloat(i) * step.dy), timeOffset: TimeInterval(i) * 0.01,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: color), path: PKStrokePath(controlPoints: points, creationDate: date), transform: transform, mask: nil)
    }

    private func moved(_ stroke: PKStroke, by delta: CGVector) -> PKStroke {
        PKStroke(ink: stroke.ink, path: stroke.path, transform: stroke.transform.concatenating(CGAffineTransform(translationX: delta.dx, y: delta.dy)), mask: nil)
    }

    private func month(rows bottom: CGFloat = 0) -> MonthPageLayout {
        let first = CellKey.day(DayKey(year: 2026, month: 9, day: 29))
        return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: bottom > 0 ? [first: bottom] : [:], now: now))
    }

    /// Two weeks side by side.
    private func weeks() -> SpanLayout {
        let plan = SpanPlan(kind: .week, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait)
        let first = plan.index(containing: DayKey(year: 2026, month: 11, day: 9))
        let pages: [any PageLayout] = (first..<first + 2).map { WeekLayoutEngine.layout(WeekLayoutInput(focus: plan.firstDay(at: $0), events: [], inkBottoms: [:], now: now, weekStart: .monday)) }
        return SpanLayout(pages: pages, plan: plan, firstIndex: first, session: 1)
    }

    /// The ledger of joined pages, as the canvas makes it.
    private func joined(_ layout: any PageLayout, _ page: InkPage? = nil) -> InkLedger {
        let ledger = InkLedger(page: page ?? InkPage(pageId: layout.pageId), layout: layout)
        ledger.ownerId = { cell in SpanName.prefixed(id: InkStroke.newId(), page: SpanName.split(cell.raw)?.page ?? "") }
        return ledger
    }

    /// Every stroke of `canvas` is one of the ledger's page, there and of that colour, and the page has no other.
    private func agree(_ canvas: [PKStroke], _ ledger: InkLedger, _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        let ids = ledger.ids(of: canvas)
        XCTAssertEqual(Set(ids.compactMap { $0 }), Set(ledger.page.liveStrokeIds), "\(what): the page has what the canvas shows", file: file, line: line)
        XCTAssertEqual(ids.compactMap { $0 }.count, ledger.page.liveStrokeCount, "\(what): each once", file: file, line: line)
        XCTAssertFalse(ids.contains(nil), "\(what): all known", file: file, line: line)
        for (pk, id) in zip(canvas, ids) {
            guard let id, let stroke = ledger.page.strokes[id], let origin = ledger.layout.cells[stroke.cell]?.origin else { continue }
            let points = stroke.paperPoints(cellOrigin: origin)
            for (a, b) in [(points.first, pk.path.first), (points.last, pk.path.last)] {
                guard let a, let b = b?.location.applying(pk.transform) else { return XCTFail("\(what): no points", file: file, line: line) }
                XCTAssertLessThan(hypot(a.x - b.x, a.y - b.y), 0.2, "\(what): \(id) at its place", file: file, line: line)
            }
            XCTAssertEqual(stroke.color, InkColors.hex(of: pk.ink.color), "\(what): its colour", file: file, line: line)
        }
    }

    /// Where each stroke begins and ends (lu), and its colour.
    private func places(_ strokes: [PKStroke]) -> [String] {
        strokes.map { stroke in
            [stroke.path.first, stroke.path.last].compactMap { $0?.location.applying(stroke.transform) }.map { String(format: "%.0f %.0f", $0.x, $0.y) }.joined(separator: " > ")
                + " " + (InkColors.hex(of: stroke.ink.color) ?? "?")
        }.sorted()
    }
}

/// The same numbers for the same seed (SplitMix64).
private struct Seeded: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
