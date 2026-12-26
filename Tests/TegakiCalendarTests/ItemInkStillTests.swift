import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.4, R17): when only the items of a page change, the canvas builds no `PKDrawing` again. One item
// operation used to: with 2,000 strokes that was a quarter of a second and more. The real canvas (`InkCanvasView.Coordinator`
// in its container) on both paths, wired through `ScreenPaths` as the screen wires it (`pageBinding`, `applyLocalItemEdit`, the
// engine's two hooks); the rebuilds are the coordinator's own count (`setDrawingCount`), PencilKit's changes are made by hand
// (Begin, the canvas's drawing, one change, End, the settle wait's end). Every scene runs on the one page and on the joined
// window, and what must never happen is looked at in each: a stroke or an item lost, an item back that was taken away.
@MainActor
final class ItemInkStillTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var savedDefaults: UserDefaults!
    private var canvasSleeper: TestSleeper!
    private var screens: [Screen] = []

    private let w1116 = "w-2026-11-16"
    private let sha = String(repeating: "5c", count: 32)

    override func setUp() async throws {
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        suiteName = "ItemInkStillTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        canvasSleeper = TestSleeper()
        screens = []
    }

    override func tearDown() async throws {
        await close()
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping: the safety net found nothing missing")
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        SpanSession.onFault = savedOnFault
    }

    private func close() async {
        for screen in screens { screen.coordinator.detach() }
        await canvasSleeper?.advance()
        screens = []
        bed?.tearDown()
        bed = nil
    }

    // MARK: The screen

    /// What the screen does with the canvas: its view made from the path's page, layout and binding at every `render()`.
    @MainActor
    private final class Screen {
        let paths: ScreenPaths
        let joined: Bool
        let name: String
        let sleeper: TestSleeper
        unowned let bed: SessionTestBed
        let focus = DayKey(year: 2026, month: 11, day: 16)
        let pageId = "w-2026-11-16"
        var weekStart = "monday"
        var tool = CanvasTool.ink(InkPresets.defaultPen)
        var coordinator: InkCanvasView.Coordinator!
        var container: InkCanvasContainerView!
        var undone = 0, redone = 0, second = 0
        /// `setDrawingCount` when the scene began.
        var base = 0

        init(paths: ScreenPaths, joined: Bool, bed: SessionTestBed, sleeper: TestSleeper) {
            self.paths = paths
            self.joined = joined
            self.bed = bed
            self.sleeper = sleeper
            name = joined ? "joined" : "one page"
        }

        var canvas: PKCanvasView { container.canvasView }
        var rebuilt: Int { coordinator.setDrawingCount - base }
        var span: SpanSession { paths.span! }
        /// The real page as the path holds it.
        var page: InkPage { joined ? span.page(pageId)! : paths.onePage.page }
        var items: Set<String> { Set(PaperItems.items(in: page).map(\.id)) }
        /// The strokes on the canvas, as PencilKit has them.
        var drawn: Int { canvas.drawing.strokes.count }
        var identity: String { joined ? span.id : paths.onePage.canvasIdentity(base: base1) }
        private var base1: String { "\(pageId)|\(weekStart)" }

        func view() -> InkCanvasView {
            let sleeper = sleeper
            let clock: () -> Date = { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }
            if joined {
                let layout = span.layout
                return InkCanvasView(layout: layout, paper: .week(WeekPaperContent(layout: layout.pages[span.focusSlot] as! WeekPageLayout)), tool: tool,
                                     allowFinger: false, page: .constant(InkPage(pageId: layout.pageId)), initialScrollY: 0, onTap: { _, _ in },
                                     onInkBoundsChanged: {}, undoTrigger: undone, redoTrigger: redone, span: span,
                                     sleep: { await sleeper.sleep($0) }, clock: clock)
            }
            // As `CalendarRootScreen.makePaper`: the free memo as deep as its ink and its items.
            let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: [], inkBottoms: PaperItemsGrowth.screenBottoms(of: paths.onePage.page, kind: .week),
                                                                 now: bed.now, calendar: SessionTestBed.tokyo, freeMemo: true))
            let base1 = base1
            let pair = paths.pageBinding(base: base1, currentBase: { base1 }) {}
            return InkCanvasView(layout: layout, paper: .week(WeekPaperContent(layout: layout)), tool: tool,
                                 allowFinger: false, page: Binding(get: { pair.get() }, set: { pair.set($0) }), initialScrollY: 0, onTap: { _, _ in },
                                 onInkBoundsChanged: {}, undoTrigger: undone, redoTrigger: redone, sleep: { await sleeper.sleep($0) }, clock: clock)
        }

        /// The canvas made (`makeUIView`), laid out as an iPad's paper area.
        func make() async {
            coordinator?.detach()
            let view = view()
            coordinator = InkCanvasView.Coordinator(parent: view)
            container = joined ? InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
                : InkCanvasContainerView(paperView: PaperView(content: view.paper))
            coordinator.attach(container)
            container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
            container.layoutSubviews()
            await settle()
            base = coordinator.setDrawingCount
        }

        /// SwiftUI draws the screen again (`updateUIView`).
        func render() async {
            coordinator.update(from: view())
            await settle()
        }

        func settle(_ turns: Int = 24) async {
            for _ in 0..<turns { await Task.yield() }
        }

        /// The paper's point (x, y) of the week's own paper, on the canvas's paper.
        func paper(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x + (joined ? span.layout.origin(ofSlot: span.layout.slot(ofPage: pageId)!) : 0), y: y)
        }

        private func stroke(at p: CGPoint) -> PKStroke {
            second += 1
            let points = (0..<5).map { i in
                PKStrokePoint(location: CGPoint(x: p.x + CGFloat(i) * 5, y: p.y), timeOffset: TimeInterval(i) * 0.01, size: CGSize(width: 3.5, height: 3.5),
                              opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
            }
            return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 1_790_000_100 + TimeInterval(second))))
        }

        func penDown() { coordinator.canvasViewDidBeginUsingTool(canvas) }

        /// PencilKit's change of a stroke that ended.
        func ink(_ x: CGFloat, _ y: CGFloat) {
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [stroke(at: paper(x, y))])
            coordinator.canvasViewDrawingDidChange(canvas)
        }

        /// PencilKit's change of an eraser that took the canvas's `n`th stroke.
        func rub(_ n: Int) {
            var strokes = canvas.drawing.strokes
            strokes.remove(at: n)
            canvas.drawing = PKDrawing(strokes: strokes)
            coordinator.canvasViewDrawingDidChange(canvas)
        }

        func penUp() async {
            coordinator.canvasViewDidEndUsingTool(canvas)
            coordinator.endSettleWaitForTesting()
            await settle()
        }

        func write(_ x: CGFloat, _ y: CGFloat) async {
            penDown()
            ink(x, y)
            await penUp()
            await render()
        }

        func undo() async {
            undone += 1
            await render()
        }

        func redo() async {
            redone += 1
            await render()
        }

        /// An item operation of the screen, then the screen drawn again.
        @discardableResult
        func edit(render: Bool = true, _ edit: (InkPage) -> InkPage) async -> InkPage? {
            let out = paths.applyLocalItemEdit(pageId: pageId, edit)
            if render { await self.render() }
            return out
        }

        func save() {
            if joined { _ = span.saveAll() } else { paths.onePage.saveNow() }
        }
    }

    /// The screen at 11/16 with `page` in the store (and iCloud), on the one page or the joined window.
    private func open(_ page: InkPage, joined: Bool) async throws -> Screen {
        await close()
        bed = try SessionTestBed("ItemInkStillTests")
        await bed.startSynced()
        try bed.engine.save(page)
        await bed.flushDebounce()
        let sleeper = bed.sessionSleeper
        let paths = ScreenPaths(sync: bed.engine,
                                onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                                        clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }),
                                screenshot: false, shot: nil, settingOn: { joined }, defaults: scratch,
                                sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        bed.engine.onRemoteUpdate = { [weak paths] in _ = paths?.remoteUpdated($0, shownPageId: "w-2026-11-16") }
        bed.engine.onRemoteDelete = { [weak paths] in _ = paths?.remoteDeleted($0, shownPageId: "w-2026-11-16") }
        let screen = Screen(paths: paths, joined: joined, bed: bed, sleeper: canvasSleeper)
        XCTAssertEqual(paths.open(try opening()), joined ? .joined : .onePage)
        if joined { await screen.span.prefetch() }
        await screen.make()
        screens.append(screen)
        XCTAssertEqual(screen.drawn, page.liveStrokeCount, screen.name)
        return screen
    }

    private func opening() throws -> ScreenPaths.Opening {
        let size = CGSize(width: 834, height: 1194)
        let device = try XCTUnwrap(ScreenPaths.device(isPad: true, windowSize: size, screen: size))
        return ScreenPaths.Opening(kind: .week, focus: DayKey(year: 2026, month: 11, day: 16), weekStart: .monday, device: device,
                                   paperArea: CGSize(width: 834, height: 955),
                                   context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo))
    }

    // MARK: The pages

    private var now: Int64 { InkPage.itemClock(bed?.now ?? Date(timeIntervalSince1970: 1_790_000_000)) }

    private func id(_ n: Int) -> String { ItemHitTests.id(n) }

    private func photo(_ n: Int, x: CGFloat = 200, y: CGFloat = 900, cell: String = "grid") -> PaperItem {
        PaperItem(id: id(n), kind: .photo, cell: cell, rect: CGRect(x: x, y: y, width: 200, height: 150), t: now, dev: "tests",
                  img: sha, iw: 400, ih: 300, ib: 1_000)
    }

    /// `count` strokes "s-<n>" (30 lu long, 60 apart, 10 to a row) and the items.
    private func week(_ count: Int, items: [PaperItem] = [], from: Int = 0) -> InkPage {
        var page = InkPage.empty(pageId: w1116)
        for n in from..<(from + count) {
            let points = (0..<3).map { i in
                InkPoint(x: 200 + CGFloat(n % 10) * 60 + CGFloat(i * 15), y: 300 + CGFloat(n / 10) * 50, dtMs: i * 8, sizeW: 3.5, sizeH: 3.5, opacity: 1,
                         force: 0.5, azimuth: 0, altitude: .pi / 2)
            }
            page.add(InkStroke(id: "s-\(n)", cell: .grid, tool: .pen, color: "#1f2937", t: 1_790_000_001_000 + n, points: points))
        }
        for item in items { page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t) }
        return page
    }

    private func add(_ item: PaperItem) -> (InkPage) -> InkPage {
        let now = now
        return { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: now) }
    }

    /// The move and the resize: a copy under a new id, the old one a tombstone.
    private func move(_ n: Int, to m: Int, _ rect: CGRect = CGRect(x: 500, y: 1_100, width: 260, height: 195)) -> (InkPage) -> InkPage {
        let now = now
        let (old, new) = (id(n), id(m))
        return { PaperItemEdit.replace(id: old, newId: new, in: $0, now: now) { $0["rect"] = PaperItem.rectJSON(rect) } }
    }

    private func delete(_ n: Int) -> (InkPage) -> InkPage {
        let now = now
        let old = id(n)
        return { PaperItemEdit.remove(ids: [old], from: $0, now: now) }
    }

    /// What another device wrote: `edit` on what iCloud has, taken here.
    private func fromElsewhere(_ edit: (InkPage) -> InkPage) async throws {
        let record = try XCTUnwrap(bed.db.records[w1116])
        bed.db.simulateRemoteSave(try bed.record(edit(try InkPageRecord.page(from: record))))
        await bed.engine.syncNow()
    }

    /// The items and the strokes of the page in the store.
    private func stored() -> (items: Set<String>, strokes: Int, gone: Set<String>) {
        let page = bed.store.load(w1116)
        return (Set(PaperItems.items(in: page).map(\.id)), page.liveStrokeCount, Set(page.deleted.keys))
    }

    private let both = [false, true]

    // MARK: Only the items changed: nothing is built again

    /// A paste, a move, a resize, a deletion and what their ↶ and ↷ write (a copy under a new id again, a tombstone): after each
    /// the page has it, the canvas has its strokes, and no drawing was built. Then a stroke: it is there beside the items of the
    /// last operation, none that went is back, and the store has the same.
    func testAnItemOperationBuildsNoDrawing() async throws {
        for joined in both {
            let s = try await open(week(12, items: [photo(1)]), joined: joined)
            let rows: [(String, (InkPage) -> InkPage, [Int])] = [
                ("paste", add(photo(2, x: 420)), [1, 2]), ("move", move(1, to: 3), [2, 3]),
                ("resize", move(3, to: 4, CGRect(x: 500, y: 1_100, width: 120, height: 90)), [2, 4]), ("delete", delete(2), [4]),
                ("undo the deletion", add(photo(5, x: 420)), [4, 5]), ("undo the resize", move(4, to: 6), [5, 6]),
                ("redo", move(6, to: 7, CGRect(x: 500, y: 1_100, width: 120, height: 90)), [5, 7]), ("undo the paste", delete(5), [7]),
            ]
            for (what, edit, expected) in rows {
                let version = joined ? s.span.windowVersion : 0, before = s.page.updatedAt
                let made = await s.edit(edit)
                XCTAssertNotNil(made, "\(s.name) \(what)")
                XCTAssertEqual(s.items, Set(expected.map(id)), "\(s.name) \(what)")
                XCTAssertGreaterThan(s.page.updatedAt, before, "\(s.name) \(what): the paper reads the items again by it")
                if joined { XCTAssertGreaterThan(s.span.windowVersion, version, "\(what): and by the window's version") }
                XCTAssertEqual(s.rebuilt, 0, "\(s.name) \(what): drawings built")
                XCTAssertEqual(s.drawn, 12, "\(s.name) \(what)")
            }
            await s.write(300, 1_500)
            XCTAssertEqual(s.rebuilt, 0, "\(s.name): the stroke")
            XCTAssertEqual(s.page.liveStrokeCount, 13, s.name)
            XCTAssertEqual(s.items, [id(7)], s.name)
            s.save()
            let file = stored()
            XCTAssertEqual(file.items, [id(7)], s.name)
            XCTAssertEqual(file.strokes, 13, s.name)
            XCTAssertEqual(file.gone, Set([1, 2, 3, 4, 5, 6].map(id)), "\(s.name): a tombstone for each that went")
        }
    }

    /// The items another device added, moved twice and deleted, the ink the same: nothing is built, and the next stroke keeps it all.
    func testItemsFromAnotherDeviceBuildNoDrawing() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1), photo(2, x: 420)]), joined: joined)
            let (first, second, third, gone) = (move(1, to: 3), move(3, to: 4), add(photo(5, y: 1_400)), delete(2))
            try await fromElsewhere { first($0) }
            await s.render()
            XCTAssertEqual(s.items, [id(2), id(3)], s.name)
            // Two steps at once: this device never saw the item in between, only its tombstone.
            try await fromElsewhere { gone(third(self.move(4, to: 6)(second($0)))) }
            await s.render()
            XCTAssertEqual(s.items, [id(5), id(6)], s.name)
            XCTAssertEqual(s.rebuilt, 0, "\(s.name): drawings built")
            await s.write(300, 1_500)
            XCTAssertEqual(s.rebuilt, 0, s.name)
            s.save()
            XCTAssertEqual(stored().items, [id(5), id(6)], s.name)
            XCTAssertEqual(stored().strokes, 10, s.name)
            XCTAssertTrue(stored().gone.isSuperset(of: [1, 2, 3, 4].map(id)), s.name)
        }
    }

    /// Whatever composes the window or draws the screen later — the 30 s check, the events read again, the canvas's own call after
    /// ink, an update that changes nothing here — builds nothing either: the rebuild is not only put off.
    func testNothingIsBuiltLater() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1)]), joined: joined)
            await s.edit(move(1, to: 2))
            let calls: [(String, () -> Void)] = joined
                ? [("the 30 s check", { s.span.contextChanged() }), ("the events", { s.span.reloadEvents() }), ("the ink's bounds", { s.span.relayoutPages() })]
                : [("the page read again", { s.save(); s.paths.reloadShown(try! self.opening()) }), ("the screen", {})]
            for (what, call) in calls {
                call()
                await s.render()
                XCTAssertEqual(s.rebuilt, 0, "\(s.name) \(what)")
                XCTAssertEqual(s.items, [id(2)], "\(s.name) \(what)")
            }
            XCTAssertEqual(s.drawn, 9, s.name)
        }
    }

    /// An item low in the free memo makes the paper taller: the light path of a tail alone (1.1), no drawing built.
    func testAnItemDeepInTheMemoOnlyMakesThePaperTaller() async throws {
        for joined in both {
            let s = try await open(week(9), joined: joined)
            let height = s.canvas.contentSize.height
            await s.edit(add(photo(1, y: 7_000, cell: "extra")))
            XCTAssertEqual(s.items, [id(1)], s.name)
            XCTAssertGreaterThan(s.canvas.contentSize.height, height + 100, "\(s.name): the paper grew")
            XCTAssertEqual(s.rebuilt, 0, s.name)
            await s.edit(delete(1))
            XCTAssertEqual(s.canvas.contentSize.height, height, accuracy: 0.5, "\(s.name): and came back")
            XCTAssertEqual(s.rebuilt, 0, s.name)
        }
    }

    // MARK: The ink changed too: built as before

    /// An update with a stroke and a photo at once, then one that takes a stroke and moves the photo: one drawing built each time,
    /// both on the screen; the next stroke keeps them.
    func testInkAndItemsTogetherAreBothTaken() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1)]), joined: joined)
            await s.edit(move(1, to: 2))
            let (stroke, photo) = (week(1, from: 50), add(photo(3, y: 1_400)))
            try await fromElsewhere { photo(InkPage.merge($0, stroke)) }
            await s.render()
            XCTAssertEqual(s.rebuilt, 1, "\(s.name): a stroke came")
            XCTAssertEqual(s.drawn, 10, s.name)
            XCTAssertEqual(s.items, [id(2), id(3)], s.name)
            let moved = move(3, to: 4)
            try await fromElsewhere { page in
                var out = page
                out.remove(ids: ["s-50"], at: Int(self.now) + 5)
                return moved(out)
            }
            await s.render()
            XCTAssertEqual(s.rebuilt, 2, "\(s.name): a stroke went")
            XCTAssertEqual(s.drawn, 9, s.name)
            XCTAssertEqual(s.items, [id(2), id(4)], s.name)
            await s.edit(delete(2))
            XCTAssertEqual(s.rebuilt, 2, s.name)
            await s.write(300, 1_500)
            XCTAssertEqual(s.rebuilt, 2, s.name)
            s.save()
            XCTAssertEqual(stored().items, [id(4)], s.name)
            XCTAssertEqual(stored().strokes, 10, s.name)
        }
    }

    /// An item's edit that takes ink away with it (the dots of a tap on the item, `PaperItemDragController`): the canvas loses it.
    func testAnEditThatTakesInkIsTaken() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1)]), joined: joined)
            let now = Int(now)
            await s.edit(move(1, to: 2))
            await s.edit { page in
                var out = page
                out.remove(ids: ["s-3"], at: now)
                out.updatedAt = max(page.updatedAt + 1, now)
                return out
            }
            XCTAssertEqual(s.drawn, 8, s.name)
            XCTAssertEqual(s.rebuilt, 1, s.name)
            await s.write(300, 1_500)
            s.save()
            XCTAssertEqual(stored().strokes, 9, s.name)
            XCTAssertEqual(stored().items, [id(2)], s.name)
        }
    }

    // MARK: The ink's own ↶ after an item operation

    /// ↶ and ↷ of a stroke and of an erased line after items came, moved and went: the ink follows, the items stay.
    func testTheInksUndoLeavesTheItems() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1)]), joined: joined)
            await s.write(300, 1_500)
            await s.edit(add(photo(2, x: 420)))
            await s.edit(move(1, to: 3))
            await s.undo()
            XCTAssertEqual(s.drawn, 9, "\(s.name): ↶ of the stroke")
            XCTAssertEqual(s.page.liveStrokeCount, 9, s.name)
            XCTAssertEqual(s.items, [id(2), id(3)], s.name)
            await s.redo()
            XCTAssertEqual(s.drawn, 10, "\(s.name): ↷")
            s.tool = .eraser
            await s.render()
            s.penDown()
            s.rub(2)
            await s.edit(delete(2))
            await s.penUp()
            await s.render()
            XCTAssertEqual(s.page.liveStrokeCount, 9, "\(s.name): a line erased")
            await s.edit(move(3, to: 4))
            await s.undo()
            XCTAssertEqual(s.page.liveStrokeCount, 10, "\(s.name): ↶ of the eraser")
            XCTAssertEqual(s.drawn, 10, s.name)
            XCTAssertEqual(s.items, [id(4)], s.name)
            s.save()
            XCTAssertEqual(stored().strokes, 10, s.name)
            XCTAssertEqual(stored().items, [id(4)], s.name)
        }
    }

    // MARK: Written while the items change

    /// Under the pen: an item comes from this device and one from another while a stroke is being written, and a second stroke
    /// ends before the screen draws again. Both strokes and both items are there, on the canvas, the page and in the store.
    func testStrokesWrittenMeanwhileStay() async throws {
        for joined in both {
            let s = try await open(week(9, items: [photo(1)]), joined: joined)
            s.penDown()
            await s.edit(move(1, to: 2))
            let photo = add(photo(3, y: 1_400))
            try await fromElsewhere { photo($0) }
            await s.render()
            s.ink(300, 1_500)
            await s.edit(render: false, move(2, to: 4))
            await s.penUp()
            // The next one, its change told before the screen has drawn the last operation.
            await s.edit(render: false, move(4, to: 5))
            s.penDown()
            s.ink(300, 1_600)
            await s.edit(render: false, move(5, to: 6))
            await s.penUp()
            await s.render()
            XCTAssertEqual(s.drawn, 11, s.name)
            XCTAssertEqual(s.page.liveStrokeCount, 11, s.name)
            XCTAssertEqual(s.items, [id(3), id(6)], s.name)
            XCTAssertEqual(s.rebuilt, 0, s.name)
            s.save()
            XCTAssertEqual(stored().strokes, 11, s.name)
            XCTAssertEqual(stored().items, [id(3), id(6)], s.name)
        }
    }

    /// A stroke and a photo come from another device while the pen is down, and the canvas writes its own stroke before it has
    /// taken them: all of them are on the canvas after the lift. After an item operation here, and with nothing before it.
    func testInkFromElsewhereMeetsAStrokeOnItsWay() async throws {
        for joined in both {
            for edited in [true, false] {
                let s = try await open(week(9, items: [photo(1)]), joined: joined), name = "\(s.name) \(edited)"
                if edited { await s.edit(move(1, to: 2)) }
                let (stroke, photo) = (week(1, from: 50), add(photo(3, y: 1_400)))
                let items = [id(edited ? 2 : 1), id(3)]
                s.penDown()
                try await fromElsewhere { photo(InkPage.merge($0, stroke)) }
                s.ink(300, 1_500)
                XCTAssertEqual(s.page.liveStrokeCount, joined ? 10 : 11, "\(name): the window's inbox is read on the next turn")
                await s.penUp()
                await s.render()
                XCTAssertEqual(s.drawn, 11, name)
                XCTAssertEqual(s.page.liveStrokeCount, 11, name)
                XCTAssertEqual(s.items, Set(items), name)
                s.save()
                XCTAssertEqual(stored().strokes, 11, name)
                XCTAssertEqual(stored().items, Set(items), name)
            }
        }
    }

    // MARK: The page emptied, another canvas

    /// Another device's 「全て消す」 on a page whose items changed here: nothing is left on the canvas, the next stroke is alone, no
    /// item is back (the canvas still had the old ones; the safety net reads its page). With ink and with items only.
    func testAnErasedPageBringsNoItemBack() async throws {
        for joined in both {
            for count in [0, 9] {
                let s = try await open(week(count, items: [photo(1), photo(2, x: 420)]), joined: joined)
                await s.edit(move(1, to: 3))
                bed.db.simulateRemoteDelete(w1116)
                let before = s.identity
                await bed.engine.syncNow()
                XCTAssertEqual(s.items, [], "\(s.name) \(count)")
                if s.identity != before { await s.make() } else { await s.render() }
                XCTAssertEqual(s.drawn, 0, "\(s.name) \(count)")
                s.save()
                XCTAssertEqual(s.items, [], "\(s.name) \(count): after a save")
                await s.write(300, 1_500)
                s.save()
                XCTAssertEqual(stored().items, [], "\(s.name) \(count)")
                XCTAssertEqual(stored().strokes, 1, "\(s.name) \(count)")
            }
        }
    }

    /// A page erased on another device while the joined pages showed it (the one page kept what it had last), read again from the
    /// empty file when the one page comes back: the next stroke is alone, no item is back. With ink and with items only.
    func testAPageErasedWhileTheOnePageWasAwayStaysEmpty() async throws {
        for count in [0, 9] {
            let s = try await open(week(count, items: [photo(1), photo(2, x: 420)]), joined: false)
            bed.engine.onRemoteDelete = nil // the joined pages take it, not the one page
            bed.db.simulateRemoteDelete(w1116)
            await bed.engine.syncNow()
            s.paths.onePage.open(bed.engine.load(w1116))
            await s.make()
            XCTAssertEqual(s.items, [], "\(count)")
            await s.write(300, 1_500)
            XCTAssertEqual(s.items, [], "\(count)")
            s.save()
            XCTAssertEqual(stored().items, [], "\(count)")
            XCTAssertEqual(stored().strokes, 1, "\(count)")
        }
    }

    /// The one page: the week start switched under a page whose canvas is behind makes a canvas anew from the page the old one had;
    /// a stroke on it keeps the items. A page left and opened again is given whole.
    func testAnotherCanvasOfTheSamePageKeepsTheItems() async throws {
        let s = try await open(week(9, items: [photo(1)]), joined: false)
        await s.edit(move(1, to: 2))
        s.weekStart = "sunday"
        await s.make()
        XCTAssertEqual(s.drawn, 9)
        await s.write(300, 1_500)
        XCTAssertEqual(s.items, [id(2)])
        XCTAssertEqual(s.page.liveStrokeCount, 10)
        s.save()
        XCTAssertEqual(stored().items, [id(2)])
        s.paths.onePage.open(InkPage(pageId: "w-2026-11-23"))
        s.paths.onePage.open(bed.engine.load(w1116))
        await s.render()
        XCTAssertEqual(s.items, [id(2)])
        await s.write(300, 1_600)
        s.save()
        XCTAssertEqual(stored().strokes, 11)
        XCTAssertEqual(stored().items, [id(2)])
    }

    /// The joined window: it moves on by a week and comes back after item operations; the items and the ink are where they were.
    func testAWindowThatMovesKeepsTheItems() async throws {
        let s = try await open(week(9, items: [photo(1)]), joined: true)
        await s.edit(move(1, to: 2))
        await s.write(300, 1_500)
        await s.edit(add(photo(3, y: 1_400)))
        for step in [1, -1] {
            let index = s.span.focusIndex + step
            _ = s.span.shift(toFocusIndex: index)
            await s.span.prefetch()
            await s.render()
            XCTAssertEqual(s.items, [id(2), id(3)], "\(step)")
            XCTAssertEqual(s.page.liveStrokeCount, 10, "\(step)")
            XCTAssertEqual(s.drawn, 10, "\(step)")
        }
        let built = s.rebuilt
        await s.edit(delete(3))
        XCTAssertEqual(s.rebuilt, built)
        s.save()
        XCTAssertEqual(stored().items, [id(2)])
        XCTAssertEqual(stored().strokes, 10)
    }
}
