@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.7 (the wide erase): the canvas with a window of joined pages records where the eraser's touches go (`EraserWayRecorder`) and
/// hands the ways to the ledger with every change, so what was swept stays gone however many lines it was. The rig is
/// `InkCanvasSpanTests`' (its helpers are private there): `InkCanvasContainerView` with an `InkBandCanvasView` over a `SpanSession`
/// of the live engine of `SessionTestBed`. PencilKit is stood in for in the order it was measured in: the touches, the lift, ONE
/// change with everything the touch erased, End, then the settle wait's end. Real touches on PencilKit's own eraser:
/// `WideEraseUITests`.
@MainActor
final class InkCanvasEraserWayTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var canvasSleeper: TestSleeper!
    private var rigs: [Rig] = []

    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let w1109 = "w-2026-11-09"
    private let w1116 = "w-2026-11-16"
    private let w1123 = "w-2026-11-23"
    private let pen = CanvasTool.ink(InkPresets.defaultPen)

    override func setUp() async throws {
        bed = try SessionTestBed("InkCanvasEraserWayTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        canvasSleeper = TestSleeper()
        rigs = []
    }

    override func tearDown() async throws {
        for rig in rigs { rig.coordinator.detach() }
        await canvasSleeper?.advance()
        rigs = []
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping")
        SpanSession.onFault = savedOnFault
        bed?.tearDown()
        bed = nil
    }

    // MARK: The rig

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let session: SpanSession
        var canvas: PKCanvasView { container.canvasView }
        var ledger: InkLedger { coordinator.ledger }
        var recorder: EraserWayRecorder { coordinator.spanEraserWay! }
        var live: Int { ledger.page.liveStrokeCount }
        /// The canvas's own point (its content, pt) of a point of the paper (lu).
        func content(_ paper: CGPoint) -> CGPoint { CGPoint(x: paper.x * canvas.zoomScale, y: paper.y * canvas.zoomScale) }
    }

    private func view(_ session: SpanSession, tool: CanvasTool, finger: Bool, readOnly: Bool, undoTrigger: Int) -> InkCanvasView {
        let focus = session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)]
        let sleeper = canvasSleeper!
        return InkCanvasView(layout: session.layout, paper: .week(WeekPaperContent(layout: focus as! WeekPageLayout)), tool: tool, allowFinger: finger,
                             page: .constant(InkPage(pageId: session.layout.pageId)), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                             undoTrigger: undoTrigger, redoTrigger: 0, readOnly: readOnly, span: session,
                             sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
    }

    /// The canvas over the five weeks around 11/16 with `stored` in the store, laid out as an iPad's paper area.
    private func rig(_ stored: [InkPage], tool: CanvasTool = .eraser, finger: Bool = false) async throws -> Rig {
        for page in stored { try bed.store.save(page) }
        let session = bed.session(.week, focus: nov16, number: rigs.count + 1)
        await session.prefetch()
        let view = view(session, tool: tool, finger: finger, readOnly: false, undoTrigger: 0)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        await settle()
        let rig = Rig(coordinator: coordinator, container: container, session: session)
        rigs.append(rig)
        return rig
    }

    private func update(_ rig: Rig, tool: CanvasTool? = nil, finger: Bool? = nil, readOnly: Bool = false, undoTrigger: Int = 0) {
        rig.coordinator.update(from: view(rig.session, tool: tool ?? rig.coordinator.parent.tool, finger: finger ?? rig.coordinator.parent.allowFinger,
                                          readOnly: readOnly, undoTrigger: undoTrigger))
    }

    private func settle(_ turns: Int = 24) async {
        for _ in 0..<turns { await Task.yield() }
    }

    /// `count` short strokes "s-<n>" in the week's grid: 10 to a row, 60 lu apart, the rows 50 lu apart; with `only`, just those.
    private func crowded(_ pageId: String, count: Int, only: Set<Int>? = nil) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        for n in 0..<count where only?.contains(n) ?? true {
            page.add(bed.stroke("s-\(n)", x: 200 + CGFloat(n % 10) * 60, y: 300 + CGFloat(n / 10) * 50, t: 1_790_000_001_000 + n))
        }
        return page
    }

    private func ids(_ range: Range<Int>, on page: String) -> [String] { range.map { SpanName.prefixed(id: "s-\($0)", page: page) } }

    /// The middle of a stroke on the paper (lu).
    private func place(_ id: String, _ rig: Rig) throws -> CGPoint {
        let stroke = try XCTUnwrap(rig.ledger.page.strokes[id]), cell = try XCTUnwrap(rig.ledger.layout.cells[stroke.cell])
        return stroke.paperPoints(cellOrigin: cell.origin)[1]
    }

    // MARK: The touches and PencilKit's part

    /// A touch with a type and a place on the paper as it lies now; `samples` what the event holds since the last one (points of
    /// the canvas's content, pt), the newest last.
    private final class StandInTouch: UITouch {
        let kind: UITouch.TouchType
        weak var canvas: UIView?
        var place = CGPoint.zero

        init(_ kind: UITouch.TouchType, on canvas: UIView) {
            self.kind = kind
            self.canvas = canvas
            super.init()
        }

        override var type: UITouch.TouchType { kind }
        override func location(in view: UIView?) -> CGPoint { canvas?.convert(place, to: view) ?? place }
        override func preciseLocation(in view: UIView?) -> CGPoint { location(in: view) }
    }

    private final class StandInEvent: UIEvent {
        var samples: [UITouch]?
        override func coalescedTouches(for touch: UITouch) -> [UITouch]? { samples }
    }

    /// One event of the touch: at `points` (content, pt) since the last one, the touch itself at the last.
    private func event(_ touch: StandInTouch, _ points: [CGPoint]) -> StandInEvent {
        let event = StandInEvent()
        event.samples = points.map { point in
            let sample = StandInTouch(touch.kind, on: touch.canvas!)
            sample.place = point
            return sample
        }
        touch.place = points.last ?? touch.place
        return event
    }

    /// A touch over the strokes of `ids`, `perEvent` samples to an event, lifted at its last place.
    private func sweep(_ ids: [String], on rig: Rig, type: UITouch.TouchType = .pencil, perEvent: Int = 8) throws {
        let places = try ids.map { rig.content(try place($0, rig)) }
        let touch = StandInTouch(type, on: rig.canvas)
        rig.recorder.touchesBegan([touch], with: event(touch, [places[0]]))
        for start in stride(from: 0, to: places.count, by: perEvent) {
            rig.recorder.touchesMoved([touch], with: event(touch, Array(places[start..<min(start + perEvent, places.count)])))
        }
        rig.recorder.touchesEnded([touch], with: event(touch, [places[places.count - 1]]))
    }

    /// PencilKit's one change after the lift: the canvas without the strokes of `ids`, told.
    private func lose(_ ids: [String], on rig: Rig, told: Bool = true) {
        let lost = Set(ids)
        if !told { rig.canvas.delegate = nil }
        rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes.filter { pk in !(rig.ledger.id(of: pk).map { lost.contains($0) } ?? false) })
        if told { rig.coordinator.canvasViewDrawingDidChange(rig.canvas) } else { rig.canvas.delegate = rig.coordinator }
    }

    private func begin(_ rig: Rig) { rig.coordinator.canvasViewDidBeginUsingTool(rig.canvas) }

    private func end(_ rig: Rig) {
        rig.coordinator.canvasViewDidEndUsingTool(rig.canvas)
        rig.coordinator.endSettleWaitForTesting()
    }

    private func stroke(at paper: CGPoint, second: TimeInterval = 1) -> PKStroke {
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: paper.x + CGFloat(i) * 5, y: paper.y), timeOffset: TimeInterval(i) * 0.01, size: CGSize(width: 3.5, height: 3.5),
                          opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date(timeIntervalSince1970: 1_790_000_100 + second)))
    }

    // MARK: A wide sweep

    /// 20, 45 and 100 lines, all that the week holds, swept with one touch: gone at PencilKit's change, still gone after the settle
    /// wait, one ↶ brings all of them back; the page in the store has a tombstone for each. The same loss without a touch of the
    /// eraser (the control) comes back at the end of the settle wait and nothing reaches the store.
    /// Fails if the recorder were not on the container's canvas, if the ways did not reach the ledger, or if the guard were gone.
    func testAWideSweepStaysGone() async throws {
        for count in [20, 45, 100] {
            for swept in [true, false] {
                let name = "\(count) swept \(swept)"
                let rig = try await rig([crowded(w1116, count: count)])
                let lost = ids(0..<count, on: w1116)
                XCTAssertEqual(rig.canvas.drawing.strokes.count, count, name)
                begin(rig)
                if swept { try sweep(lost, on: rig) }
                lose(lost, on: rig)
                XCTAssertEqual(rig.live, swept ? 0 : count, name)
                end(rig)
                await settle()
                XCTAssertEqual(rig.live, swept ? 0 : count, name)
                XCTAssertEqual(rig.canvas.drawing.strokes.count, swept ? 0 : count, "\(name): what the canvas shows")
                XCTAssertEqual(rig.session.saveAll(), [], name)
                XCTAssertEqual(bed.store.load(w1116).liveStrokeCount, swept ? 0 : count, "\(name): the store")
                XCTAssertEqual(bed.store.load(w1116).deleted.count, swept ? count : 0, "\(name): the store's tombstones")
                update(rig, undoTrigger: 1)
                await settle()
                XCTAssertEqual(rig.live, count, "\(name): after one ↶")
                XCTAssertEqual(rig.canvas.drawing.strokes.count, count, name)
                rig.coordinator.detach()
                rigs.removeLast()
                try bed.store.save(.empty(pageId: w1116))
                await bed.engine.waitUntilIdle()
            }
        }
    }

    /// PencilKit loses 30 swept lines and, with them, all 40 of the next week (which nobody touched): the 30 go, the 40 come back
    /// once the pen is up.
    func testWhatWasNotSweptComesBack() async throws {
        let rig = try await rig([crowded(w1116, count: 30), crowded(w1123, count: 40)])
        let swept = ids(0..<30, on: w1116)
        begin(rig)
        try sweep(swept, on: rig)
        lose(swept + ids(0..<40, on: w1123), on: rig)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 0, "not rebuilt under the pen")
        end(rig)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 40)
        XCTAssertEqual(rig.live, 40)
        await settle()
        XCTAssertEqual(rig.session.page(w1116)?.liveStrokeCount, 0)
        XCTAssertEqual(rig.session.page(w1123)?.liveStrokeCount, 40)
    }

    /// The canvas comes back empty after a sweep (a mix-up). Nothing goes that the eraser did not come to: the other 40 of a week of
    /// 100 lines, or the 15 and 19 of the light weeks beside a week swept clean — fewer lines than the limits, each time. Not when the
    /// change comes, and not when the settle wait's end asks once more before the drawing is built, or the page is left at once.
    /// Fails if the limits counted only the lines off the way, or if the refused lines were asked about anew.
    func testAnEmptiedCanvasTakesOnlyTheSweptLines() async throws {
        let light = ids(0..<15, on: w1109) + ids(0..<19, on: w1123)
        // Of the 100, the row under the swept ones lies at the edge of the reach: it stays on the canvas.
        for (counts, swept, off, stay) in [([0, 100, 0], ids(0..<50, on: w1116), ids(60..<100, on: w1116), [0, 50, 0]),
                                           ([15, 60, 19], ids(0..<60, on: w1116), light, [15, 0, 19])] {
            for leaving in [false, true] {
                let name = "\(counts) leaving \(leaving)", weeks = [w1109, w1116, w1123]
                let rig = try await rig(zip(weeks, counts).map { crowded($0, count: $1) })
                begin(rig)
                try sweep(swept, on: rig)
                lose(swept + off, on: rig)
                XCTAssertEqual(rig.live, stay.reduce(0, +), name)
                if !leaving {
                    end(rig)
                    XCTAssertEqual(rig.canvas.drawing.strokes.count, stay.reduce(0, +), name)
                    await settle()
                }
                rig.coordinator.detach()
                rigs.removeLast()
                XCTAssertEqual(rig.session.saveAll(), [], name)
                XCTAssertEqual(weeks.map { bed.store.load($0).liveStrokeCount }, stay, name)
                for week in weeks { try bed.store.save(.empty(pageId: week)) }
                await bed.engine.waitUntilIdle()
            }
        }
    }

    /// Lines were refused and are not shown for the moment; the next touch comes before the drawing is built and goes over their
    /// place. It can have erased none of them.
    /// Fails if a refused line on the second touch's way counted as swept.
    func testASecondTouchBeforeTheRebuild() async throws {
        let rig = try await rig([crowded(w1116, count: 40), crowded(w1123, count: 100)])
        begin(rig)
        try sweep(ids(0..<40, on: w1116), on: rig)
        lose(ids(0..<40, on: w1116) + ids(0..<100, on: w1123), on: rig)
        XCTAssertEqual(rig.live, 100)
        rig.coordinator.canvasViewDidEndUsingTool(rig.canvas)
        begin(rig)
        try sweep(ids(0..<30, on: w1123), on: rig)
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 0, "not rebuilt under the pen")
        end(rig)
        await settle()
        XCTAssertEqual(rig.live, 100)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 100)
    }

    /// PencilKit is late (a heavy page): the change comes after the settle wait, with the eraser still in hand, and even when the next
    /// touch is down. The way is still known; `lateness` after the settle wait the next touch ends it.
    /// Fails if the next touch ended a way at once (60 of 100 lines would come back).
    func testALateChangeStillCounts() async throws {
        let rig = try await rig([crowded(w1116, count: 130)])
        var now: TimeInterval = 1000
        rig.recorder.uptime = { now }
        begin(rig)
        try sweep(ids(0..<30, on: w1116), on: rig)
        end(rig)
        lose(ids(0..<30, on: w1116), on: rig)
        XCTAssertEqual(rig.live, 100)

        now += EraserWayRecorder.lateness
        begin(rig)
        try sweep(ids(30..<90, on: w1116), on: rig)
        XCTAssertEqual(rig.recorder.ways.count, 1, "the first touch's is over")
        end(rig)
        now += EraserWayRecorder.lateness - 0.1
        let next = StandInTouch(.pencil, on: rig.canvas)
        rig.recorder.touchesBegan([next], with: event(next, [rig.content(try place(ids(129..<130, on: w1116)[0], rig))]))
        begin(rig)
        XCTAssertEqual(rig.recorder.ways.count, 2)
        lose(ids(30..<90, on: w1116), on: rig)
        XCTAssertEqual(rig.live, 40)
    }

    /// The person leaves the page before PencilKit told: `detach` takes what the canvas lost with the ways, and the page is saved
    /// without the swept lines.
    /// Fails if `detachSpan` asked the ledger without the ways (60 lines at once would be refused there and be back next time).
    func testLeavingAtOnceKeepsTheSweep() async throws {
        let rig = try await rig([crowded(w1116, count: 60)])
        begin(rig)
        try sweep(ids(0..<60, on: w1116), on: rig)
        lose(ids(0..<60, on: w1116), on: rig, told: false)
        XCTAssertEqual(rig.live, 60, "PencilKit has not told")
        rig.coordinator.detach()
        XCTAssertEqual(rig.session.saveAll(), [])
        XCTAssertEqual(bed.store.load(w1116).liveStrokeCount, 0)
        XCTAssertTrue(rig.recorder.ways.isEmpty)
    }

    /// 45 lines over a photo and a text label are swept. While the eraser is down the photo's picture arrives and iCloud hands on the
    /// page with one photo more: the canvas is not rebuilt under the eraser, the lines go for good and the photos and the label stay.
    /// A label pasted after it changes nothing of that: one ↶ of the handwriting brings the lines back, on the canvas and in the
    /// store, beside all four.
    /// Fails if the window composed under the touch lost its way, or if the page saved after the sweep were without its items.
    func testASweepOverPhotosWhileOneMoreComes() async throws {
        let sha = String(repeating: "7b", count: 32)
        func item(_ n: Int, _ kind: PaperItemKind, x: CGFloat) -> PaperItem {
            PaperItem(id: ItemHitTests.id(n), kind: kind, cell: "grid", rect: CGRect(x: x, y: 280, width: 250, height: 180),
                      t: InkPage.itemClock(bed.now) + Int64(n), dev: "tests", img: kind == .photo ? sha : nil, text: kind == .photo ? nil : "a label")
        }
        func adding(_ item: PaperItem) -> (InkPage) -> InkPage { { PaperItemEdit.add(item.jsonValue, id: item.id, to: $0, now: item.t) } }
        func live(_ page: InkPage?) -> [String] { page.map { PaperItems.items(in: $0).map(\.id).sorted() } ?? [] }
        let numbers = (1...4).map { ItemHitTests.id($0) }.sorted()
        let start = adding(item(2, .text, x: 480))(adding(item(1, .photo, x: 180))(crowded(w1116, count: 45)))
        let rig = try await rig([start]), board = PaperItemsBoard()
        let paper = rig.container.paperView
        paper.itemsBoard = board
        func show() throws { board.set(page: try XCTUnwrap(rig.session.page(w1116))) }
        try show()
        XCTAssertEqual(paper.itemPlacements.count, 2)

        let lost = ids(0..<45, on: w1116), places = try lost.map { rig.content(try place($0, rig)) }
        let touch = StandInTouch(.pencil, on: rig.canvas), version = rig.session.windowVersion
        begin(rig)
        rig.recorder.touchesBegan([touch], with: event(touch, [places[0]]))
        rig.recorder.touchesMoved([touch], with: event(touch, Array(places[1..<25])))
        NotificationCenter.default.post(name: PaperItemImages.didArrive, object: nil, userInfo: [PaperItemImages.shaKey: sha])
        rig.session.remoteUpdated(adding(item(3, .photo, x: 700))(start))
        await settle()
        try show()
        update(rig)
        XCTAssertGreaterThan(rig.session.windowVersion, version, "the window has the new photo's page")
        XCTAssertEqual(paper.itemPlacements.count, 3)
        XCTAssertEqual(rig.coordinator.spanAppliedWindowVersion, version, "not rebuilt under the eraser")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 45)
        rig.recorder.touchesMoved([touch], with: event(touch, Array(places[25...])))
        rig.recorder.touchesEnded([touch], with: event(touch, [places[44]]))
        lose(lost, on: rig)
        XCTAssertEqual(rig.live, 0)
        end(rig)
        await settle()
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 0, "gone for good")
        XCTAssertEqual(rig.coordinator.spanAppliedWindowVersion, rig.session.windowVersion)

        XCTAssertNotNil(rig.session.applyLocalItemEdit(pageId: w1116, adding(item(4, .text, x: 200))))
        await settle()
        update(rig)
        XCTAssertEqual(rig.session.saveAll(), [])
        XCTAssertEqual(live(bed.store.load(w1116)), numbers)
        XCTAssertEqual(bed.store.load(w1116).liveStrokeCount, 0)
        XCTAssertEqual(bed.store.load(w1116).deleted.count, 45, "a tombstone for each line and no item's")

        update(rig, undoTrigger: 1)
        await settle()
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 45, "one ↶")
        XCTAssertEqual(rig.session.saveAll(), [])
        XCTAssertEqual(bed.store.load(w1116).liveStrokeCount, 45)
        XCTAssertEqual(live(bed.store.load(w1116)), numbers)
    }

    // MARK: Where the way is

    /// The way is on the paper: at three zooms, and with the paper moved and zoomed under the touch, every line the finger passed is
    /// on it and a line 400 lu beside it is not.
    /// Fails if the points were taken in the screen's units, with the zoom of the start, or without the canvas's offset.
    func testTheWayIsOnThePaper() async throws {
        let rig = try await rig([crowded(w1116, count: 40)])
        let places = try ids(0..<40, on: w1116).map { try place($0, rig) }
        func on(_ p: CGPoint) -> Bool { rig.recorder.ways.contains { $0.passes([p, CGPoint(x: p.x + 5, y: p.y)], half: 1.75) } }
        for zoom in [rig.canvas.zoomScale, 1, 2.6] {
            rig.canvas.zoomScale = zoom
            try sweep(ids(0..<40, on: w1116), on: rig)
            XCTAssertEqual(rig.recorder.ways.count, 1, "zoom \(zoom)")
            for p in places {
                XCTAssertTrue(on(p), "zoom \(zoom) \(p)")
                XCTAssertFalse(on(CGPoint(x: p.x, y: p.y + 600)), "zoom \(zoom) \(p)")
            }
            rig.recorder.forgetLifted()
        }

        // The finger stays at one place of the screen; the paper goes under it, then is zoomed out about the top left.
        rig.canvas.zoomScale = 1
        let touch = StandInTouch(.pencil, on: rig.canvas)
        rig.canvas.contentOffset = CGPoint(x: places[0].x - 200, y: places[0].y - 200)
        rig.recorder.touchesBegan([touch], with: event(touch, [places[0]]))
        rig.canvas.contentOffset = CGPoint(x: places[9].x - 200, y: places[9].y - 200)
        rig.recorder.touchesMoved([touch], with: event(touch, [places[9]]))
        rig.canvas.zoomScale = 0.5
        rig.recorder.touchesMoved([touch], with: event(touch, [CGPoint(x: places[39].x * 0.5, y: places[39].y * 0.5)]))
        rig.recorder.touchesEnded([touch], with: event(touch, [touch.place]))
        for n in [0, 4, 9, 39] { XCTAssertTrue(on(places[n]), "line \(n)") }
        XCTAssertFalse(on(places[30]))
    }

    /// Everything a fast touch did between two events is in the event's coalesced touches: a zigzag of 40 points in one event.
    /// Fails if only the event's own touch were read (the way would be one straight line).
    func testEveryCoalescedPointCounts() async throws {
        let rig = try await rig([crowded(w1116, count: 40)])
        let lost = ids(0..<40, on: w1116)
        begin(rig)
        try sweep(lost, on: rig, perEvent: 40)
        lose(lost, on: rig)
        XCTAssertEqual(rig.live, 0)
        end(rig)
    }

    /// A busy app gets a long piece of a fast touch in one event, and PencilKit's eraser then goes straight over it, off the hand's own
    /// way (seen with real touches: up to 15 of 64 lines). Here the hand goes round three sides of the writing, in one event, and the
    /// straight way along the fourth side takes four lines more: gone from the canvas, they stay gone with the others. Two inside,
    /// on neither way, come back. With an event for every point there is no such straight way: the fourth side comes back too.
    /// Fails if only the samples counted, or if the straight way were taken for the whole inside.
    func testWherePencilKitGoesStraightOverABusyMomentCounts() async throws {
        // Up the left side, along the top, down the right side of 8 rows of 10; the fourth side is row 7 between its ends.
        let hand = (0..<8).reversed().map { $0 * 10 } + Array(1..<9) + (0..<8).map { $0 * 10 + 9 }
        let fourth = [73, 74, 75, 76], inside = [34, 35], other = 45
        for busy in [true, false] {
            let rig = try await rig([crowded(w1116, count: 80, only: Set(hand + fourth + inside + [other]))])
            func names(_ numbers: [Int]) -> [String] { numbers.map { SpanName.prefixed(id: "s-\($0)", page: w1116) } }
            let points = try names(hand).map { rig.content(try place($0, rig)) }, touch = StandInTouch(.pencil, on: rig.canvas)
            begin(rig)
            rig.recorder.touchesBegan([touch], with: event(touch, [points[0]]))
            if busy {
                rig.recorder.touchesMoved([touch], with: event(touch, Array(points.dropFirst())))
            } else {
                for point in points.dropFirst() { rig.recorder.touchesMoved([touch], with: event(touch, [point])) }
            }
            rig.recorder.touchesEnded([touch], with: event(touch, [points[points.count - 1]]))
            lose(names(hand + fourth + inside), on: rig)
            let stay = Set(names(inside + [other] + (busy ? [] : fourth)))
            XCTAssertEqual(Set(rig.ledger.page.strokes.keys.filter { rig.ledger.page.isLive($0) }), stay, "busy \(busy)")
            end(rig)
            XCTAssertEqual(rig.canvas.drawing.strokes.count, stay.count, "busy \(busy)")
        }
    }

    /// The four ends of a way: the first touch point and the last (the lift's own) count, not only the moves between.
    func testTheFirstAndTheLastPointCount() async throws {
        let rig = try await rig([crowded(w1116, count: 40)])
        let first = try place(ids(0..<1, on: w1116)[0], rig), last = try place(ids(39..<40, on: w1116)[0], rig)
        let touch = StandInTouch(.pencil, on: rig.canvas)
        rig.recorder.touchesBegan([touch], with: event(touch, [rig.content(first)]))
        XCTAssertTrue(try XCTUnwrap(rig.recorder.ways.first).passes([first], half: 0))
        XCTAssertFalse(try XCTUnwrap(rig.recorder.ways.first).passes([last], half: 0))
        rig.recorder.touchesEnded([touch], with: event(touch, [rig.content(last)]))
        XCTAssertTrue(try XCTUnwrap(rig.recorder.ways.first).passes([last], half: 0))
    }

    // MARK: Whose touches

    /// The Pencil erases always, a finger only with 「指でも書く」, nobody on a read-only page or with another tool.
    /// Fails if a finger that scrolls the page beside the Pencil laid a way.
    func testOnlyATouchThatErasesLaysAWay() async throws {
        let rig = try await rig([crowded(w1116, count: 30)])
        let some = ids(0..<30, on: w1116)
        for (tool, type, finger, readOnly, lays) in [
            (CanvasTool.eraser, UITouch.TouchType.pencil, false, false, true), (.eraser, .pencil, true, false, true), (.eraser, .direct, true, false, true),
            (.eraser, .indirectPointer, false, false, true), (.eraser, .direct, false, false, false), (.eraser, .pencil, false, true, false),
            (pen, .pencil, false, false, false), (pen, .direct, true, false, false), (.lasso, .pencil, false, false, false), (.eventRect, .pencil, false, false, false),
        ] {
            let name = "\(tool) \(type.rawValue) finger \(finger) readOnly \(readOnly)"
            update(rig, tool: tool, finger: finger, readOnly: readOnly)
            try sweep(some, on: rig, type: type)
            XCTAssertEqual(rig.recorder.ways.count, lays ? 1 : 0, name)
            rig.recorder.forgetLifted()
        }
    }

    /// The tool changes under the touch or right after it. A touch that began with the eraser goes on laying its way to the lift
    /// (PencilKit keeps the tool of the touch), and what it swept goes although the pen is in hand when the change comes; one that
    /// began with the pen counts from when the tool became the eraser.
    /// Fails if the change were asked for the tool of now, or if the way stopped with the tool.
    func testTheToolChangesUnderTheTouch() async throws {
        let rig = try await rig([crowded(w1116, count: 100)])
        let all = ids(0..<100, on: w1116), places = try all.map { rig.content(try place($0, rig)) }
        begin(rig)
        let touch = StandInTouch(.pencil, on: rig.canvas)
        rig.recorder.touchesBegan([touch], with: event(touch, Array(places[0..<10])))
        update(rig, tool: pen)
        rig.recorder.touchesMoved([touch], with: event(touch, Array(places[10..<70])))
        rig.recorder.touchesEnded([touch], with: event(touch, [places[69]]))
        lose(Array(all[0..<70]), on: rig)
        XCTAssertEqual(rig.live, 30, "the 60 after the change of the tool are on the way too")
        end(rig)
        XCTAssertTrue(rig.recorder.ways.isEmpty, "the pen in hand and the settle wait over: nothing is still to come")
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 30)

        let later = StandInTouch(.pencil, on: rig.canvas)
        rig.recorder.touchesBegan([later], with: event(later, [places[70]]))
        update(rig, tool: .eraser)
        rig.recorder.touchesMoved([later], with: event(later, Array(places[90..<100])))
        rig.recorder.touchesEnded([later], with: event(later, [places[99]]))
        let way = try XCTUnwrap(rig.recorder.ways.first)
        XCTAssertFalse(way.passes([try place(all[70], rig)], half: 0))
        XCTAssertTrue(way.passes([try place(all[95], rig)], half: 0))
    }

    /// Two fingers erase at once: both ways are kept while one is down and after both lifted; a touch UIKit cancels keeps the way it
    /// has, without the place of the cancel.
    func testTwoTouchesAndACancelledOne() async throws {
        let rig = try await rig([crowded(w1116, count: 60)], finger: true)
        let all = ids(0..<60, on: w1116), places = try all.map { rig.content(try place($0, rig)) }
        let a = StandInTouch(.direct, on: rig.canvas), b = StandInTouch(.direct, on: rig.canvas)
        begin(rig)
        rig.recorder.touchesBegan([a], with: event(a, [places[0]]))
        rig.recorder.touchesBegan([b], with: event(b, [places[30]]))
        rig.recorder.touchesMoved([a], with: event(a, Array(places[1..<30])))
        rig.recorder.touchesMoved([b], with: event(b, Array(places[31..<50])))
        rig.recorder.touchesEnded([a], with: event(a, [places[29]]))
        XCTAssertEqual(rig.recorder.ways.count, 2)
        let away = CGPoint(x: places[49].x, y: places[49].y + rig.content(CGPoint(x: 0, y: 600)).y)
        rig.recorder.touchesCancelled([b], with: event(b, [away]))
        XCTAssertEqual(rig.recorder.ways.count, 2)
        lose(Array(all[0..<50]), on: rig)
        XCTAssertEqual(rig.live, 10)
        end(rig)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 10)
        let last = try place(all[59], rig)
        XCTAssertFalse(rig.recorder.ways.contains { $0.passes([CGPoint(x: last.x, y: last.y + 550)], half: 0) }, "not where it was cancelled")
    }

    // MARK: When a way is over

    /// A lifted touch's way is over with a new line of the pen, with a drawing built from the ledger, with the settle wait when
    /// the eraser is no longer in hand, and with the next touch some time after the settle wait; a touch still down keeps its own.
    /// So a line written where the eraser went a moment ago is not lost to an old way.
    func testWhenALiftedTouchsWayIsOver() async throws {
        let rig = try await rig([crowded(w1116, count: 40)])
        let all = ids(0..<40, on: w1116), some = Array(all[0..<5])
        let g = try place(all[2], rig)

        // A new line, and then the canvas loses all: refused.
        begin(rig)
        try sweep(some, on: rig)
        lose(some, on: rig)
        end(rig)
        update(rig, tool: pen)
        XCTAssertEqual(rig.recorder.ways.count, 1)
        begin(rig)
        rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes + [stroke(at: g)])
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
        XCTAssertTrue(rig.recorder.ways.isEmpty, "a new line")
        XCTAssertEqual(rig.live, 36)
        rig.canvas.drawing = PKDrawing(strokes: [])
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
        XCTAssertEqual(rig.live, 36, "nothing goes by the old way")
        end(rig)
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 36)

        // A drawing built from the ledger.
        update(rig, tool: .eraser)
        try sweep(Array(all[20..<25]), on: rig)
        XCTAssertEqual(rig.recorder.ways.count, 1)
        update(rig, undoTrigger: 1)
        XCTAssertTrue(rig.recorder.ways.isEmpty, "↶ rebuilt the drawing")

        // The settle wait with the pen in hand; and with the eraser, then a later touch.
        var now: TimeInterval = 1000
        rig.recorder.uptime = { now }
        begin(rig)
        try sweep([all[10]], on: rig)
        end(rig)
        XCTAssertEqual(rig.recorder.ways.count, 1, "the eraser is still in hand: PencilKit may be late")
        now += EraserWayRecorder.lateness
        let down = StandInTouch(.pencil, on: rig.canvas)
        rig.recorder.touchesBegan([down], with: event(down, [rig.content(g)]))
        XCTAssertEqual(rig.recorder.ways.count, 1, "the next touch's only")
        rig.recorder.forgetLifted()
        XCTAssertEqual(rig.recorder.ways.count, 1, "a touch still down keeps its way")
        rig.recorder.touchesEnded([down], with: event(down, [rig.content(g)]))
        rig.recorder.forgetLifted()
        XCTAssertTrue(rig.recorder.ways.isEmpty)
    }

    /// Many quick touches with no rest between them: at most `limit` ways are kept, the oldest go.
    func testNoMoreWaysThanTheLimit() async throws {
        let rig = try await rig([crowded(w1116, count: 40)])
        for n in 0..<40 { try sweep([ids(n..<n + 1, on: w1116)[0]], on: rig) }
        XCTAssertEqual(rig.recorder.ways.count, EraserWayRecorder.limit)
        XCTAssertTrue(rig.recorder.ways.last?.passes([try place(ids(39..<40, on: w1116)[0], rig)], half: 0) ?? false)
    }

    // MARK: The recogniser

    /// It stands on the container beside the touch observer, sees every kind of touch that can erase, delays and cancels nothing,
    /// prevents nothing, is prevented by nothing and never recognises: PencilKit, the pan and the pinch are as before. The one page
    /// has none (no window: its ledger refuses nothing).
    func testTheRecogniserHoldsNothingUp() async throws {
        let rig = try await rig([crowded(w1116, count: 30)])
        let recorder = rig.recorder
        XCTAssertTrue(rig.container.gestureRecognizers?.contains { $0 === recorder } ?? false)
        XCTAssertFalse(recorder.cancelsTouchesInView)
        XCTAssertFalse(recorder.delaysTouchesBegan)
        XCTAssertFalse(recorder.delaysTouchesEnded)
        XCTAssertFalse(recorder.requiresExclusiveTouchType)
        XCTAssertEqual(Set(recorder.allowedTouchTypes.map(\.intValue)), Set([UITouch.TouchType.pencil, .direct, .indirectPointer].map(\.rawValue)))
        XCTAssertFalse(recorder.canPrevent(rig.canvas.panGestureRecognizer))
        XCTAssertFalse(recorder.canBePrevented(by: rig.canvas.drawingGestureRecognizer))
        try sweep(ids(0..<30, on: w1116), on: rig)
        XCTAssertFalse([UIGestureRecognizer.State.began, .changed, .ended].contains(recorder.state))
    }

    // MARK: The finger's taps (0q-153, 0q-154)

    /// With the eraser under 「指でも書く」, a finger that went more than 12 pt from where it came down is no tap, for the single and
    /// the double tap: in one step, in many, or there and back within one event. Up to 12 pt it still may be one. Every other tool,
    /// a finger that does not write, and a read-only page leave UIKit's own answer (a tap may move further than this).
    /// Fails if the taps were UIKit's own again (a stroke of 39 pt over a photo opened it and put the line back).
    func testAFingerThatErasedOnItsWayDoesNotTap() async throws {
        let rig = try await rig([crowded(w1116, count: 10)], finger: true)
        let from = rig.content(try place(ids(0..<1, on: w1116)[0], rig))
        let taps = try [rig.coordinator.tapRecognizer, rig.coordinator.doubleTapRecognizer].map { try XCTUnwrap($0 as? PaperTapRecognizer) }
        /// What the taps answer to a finger that goes to `steps` (pt from where it came down), the places of one event in one of them.
        func erased(_ steps: [[CGFloat]], down: Bool = false) -> [Bool] {
            taps.map { tap in
                let touch = StandInTouch(.direct, on: rig.canvas)
                tap.touchesBegan([touch], with: event(touch, [from]))
                return steps.contains { step in
                    tap.erased(touch, with: event(touch, step.map { CGPoint(x: from.x + (down ? 0 : $0), y: from.y + (down ? $0 : 0)) }))
                }
            }
        }
        XCTAssertEqual(erased([[12]]), [false, false], "12 pt")
        XCTAssertEqual(erased([[4], [8], [-11], [3]], down: true), [false, false], "a finger that rolls")
        XCTAssertEqual(erased([[12.5]]), [true, true], "12.5 pt")
        XCTAssertEqual(erased([[-6], [-14], [-39]], down: true), [true, true], "39 pt, step by step")
        XCTAssertEqual(erased([[10, 20, 10, 0]]), [true, true], "there and back within one event")
        for (tool, finger, readOnly) in [(pen, true, false), (.eraser, false, false), (.eraser, true, true), (.lasso, true, false)] {
            update(rig, tool: tool, finger: finger, readOnly: readOnly)
            XCTAssertEqual(erased([[20], [39]]), [false, false], "\(tool) finger \(finger) readOnly \(readOnly)")
        }
    }

    /// A tap that PencilKit has inside the canvas waits for the canvas's single tap: over an event or an item (PencilKit's
    /// 「すべてを選択」「空白を挿入」 came over the photo or the sheet that had opened), and since 1.9 on the empty paper and where the finger
    /// writes too. Not for the double tap; a long press there and the canvas's own taps never wait for it.
    /// Fails if the menu's tap did not wait at one of these places.
    func testPencilKitsTapWaitsWhereATapOpensSomething() async throws {
        let rig = try await rig([crowded(w1116, count: 10)], tool: pen), inside = UIView()
        rig.canvas.addSubview(inside)
        let theirs = UITapGestureRecognizer(), long = UILongPressGestureRecognizer(), outside = UITapGestureRecognizer()
        inside.addGestureRecognizer(theirs)
        inside.addGestureRecognizer(long)
        rig.container.addGestureRecognizer(outside)
        let single = rig.coordinator.tapRecognizer, double = rig.coordinator.doubleTapRecognizer
        (single as? PaperTapRecognizer)?.clipboard = StrokeClipboard { [] } // no strokes there, whatever this machine's holds
        func show(_ kind: EventHit.Kind?, finger: Bool = false) {
            var view = view(rig.session, tool: pen, finger: finger, readOnly: false, undoTrigger: 0)
            view.eventAt = { _, _ in kind.map { EventHit(eventId: "e", paperRect: CGRect(x: 0, y: 0, width: 100, height: 100), kind: $0) } }
            rig.coordinator.update(from: view)
        }
        for kind in [EventHit.Kind.item, .timedBox, .monthItem, .yearChip] {
            show(kind)
            XCTAssertTrue(single.shouldBeRequiredToFail(by: theirs), "\(kind): PencilKit's tap waits")
            XCTAssertFalse(double.shouldBeRequiredToFail(by: theirs), "\(kind): not for the double tap")
            for (other, what) in [(long, "a long press"), (outside, "a tap outside the canvas"), (double, "the double tap")] {
                XCTAssertFalse(single.shouldBeRequiredToFail(by: other), "\(kind): \(what)")
            }
        }
        show(nil)
        XCTAssertTrue(single.shouldBeRequiredToFail(by: theirs), "the empty paper: no menu by a tap (1.9)")
        XCTAssertFalse(double.shouldBeRequiredToFail(by: theirs), "the empty paper: not for the double tap")
        show(nil, finger: true)
        XCTAssertTrue(single.shouldBeRequiredToFail(by: theirs), "the finger writes: the tap that puts a photo's handles away brought it")
    }
}
