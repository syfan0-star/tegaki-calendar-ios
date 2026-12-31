@_spi(SpanLedger) import InkModel
import Holidays
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.11, §4 K-2〜K-11, §5.4, 0r-28〜0r-32; role B): the handwriting of the all-day band is never lost,
// moved or doubled. `BandInkSession` (the pages `wa-…` / `da-…` and their saving) and `BandInkModel` (the ledger, as its canvas drives
// it) over a live `SyncEngine` (`SessionTestBed`), alone and through `ScreenPaths`, whose one function saves, erases and closes the
// grid's session and the band's in the same order. A line is written as PencilKit writes it: the canvas's drawing with one more
// `PKStroke`. No real sleep (`TestSleeper`).

// MARK: - The band as the tests write on it

@MainActor
enum BandBed {
    static let now = Date(timeIntervalSince1970: 1_790_000_000)
    static let nowMs = 1_790_000_000_000

    /// A pen line of `count` points from `origin` (lu of the window: x from the window's left edge, y from the band's top).
    static func pen(at origin: CGPoint, second: TimeInterval = 0, count: Int = 5, step: CGFloat = 4) -> PKStroke {
        let points = (0..<count).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * step, y: origin.y + CGFloat(i) * 0.5), timeOffset: TimeInterval(i) * 0.016,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black),
                        path: PKStrokePath(controlPoints: points, creationDate: now.addingTimeInterval(second)), transform: .identity, mask: nil)
    }

    /// The canvas wrote one more line at `origin`: what it holds and the line.
    @discardableResult
    static func write(_ model: BandInkModel, at origin: CGPoint, second: TimeInterval = 0) -> Bool {
        let drawing = PKDrawing(strokes: model.shown.strokes + [pen(at: origin, second: second)])
        return model.canvasChanged(drawing, tool: .ink(InkPresets.defaultPen))
    }

    /// The eraser took the `index`-th line of the canvas away.
    @discardableResult
    static func erase(_ model: BandInkModel, index: Int, tool: CanvasTool = .eraser) -> Bool {
        var strokes = Array(model.shown.strokes)
        strokes.remove(at: index)
        return model.canvasChanged(PKDrawing(strokes: strokes), tool: tool)
    }

    /// A stored stroke of a band page.
    static func stroke(_ id: String, cell: CellKey, x: CGFloat = 20, y: CGFloat = 40, t: Int = 1_789_000_000_000) -> InkStroke {
        let points = (0..<3).map { i in
            InkPoint(x: x + CGFloat(i) * 5, y: y + CGFloat(i), dtMs: i * 8, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, points: points)
    }

    static func week(_ firstDay: DayKey) -> AllDayBandLayout {
        .empty(kind: .week, days: (0..<7).map { firstDay.adding(days: $0) })
    }

    static func day(_ day: DayKey) -> AllDayBandLayout {
        .empty(kind: .day, days: [day])
    }
}

/// A canvas stand-in: it holds the drawing the model showed (or the person changed), as `AllDayInkCanvas` does.
@MainActor
final class BandCanvasStandIn {
    var drawing = PKDrawing()
    private(set) var shows = 0

    init(_ model: BandInkModel) {
        model.canvasCame(owner: self)
        model.showDrawing = { [weak self] in
            self?.drawing = $0
            self?.shows += 1
        }
        model.heldDrawing = { [weak self] in self?.drawing }
        drawing = model.drawing()
    }
}

@MainActor
final class BandInkSessionTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var savedDidWrite: ((InkPage) -> Void)?
    private var written: [String] = []

    private let nov9 = DayKey(year: 2026, month: 11, day: 9)
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let nov19 = DayKey(year: 2026, month: 11, day: 19)
    private let nov23 = DayKey(year: 2026, month: 11, day: 23)
    private let nov30 = DayKey(year: 2026, month: 11, day: 30)
    private let wa1109 = "wa-2026-11-09"
    private let wa1116 = "wa-2026-11-16"
    private let wa1123 = "wa-2026-11-23"
    private let wa1130 = "wa-2026-11-30"
    private let ipad = ScreenPaths.Device(deviceClass: .iPad11, orientation: .portrait)

    override func setUp() async throws {
        bed = try SessionTestBed("BandInkSessionTests")
        faults = []
        written = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        savedDidWrite = PageSlot.didWrite
        PageSlot.didWrite = { [weak self] in self?.written.append($0.pageId) }
    }

    override func tearDown() async throws {
        SpanSession.onFault = savedOnFault
        PageSlot.didWrite = savedDidWrite
        bed?.tearDown()
        bed = nil
    }

    // MARK: Making

    /// The band's session over the bed's engine, the engine's two hooks routed to it as the screen routes them.
    private func makeSession() -> BandInkSession {
        let sleeper = bed.sessionSleeper
        let session = BandInkSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                     clock: { [weak bed] in bed?.now ?? BandBed.now })
        session.isOn = { true }
        bed.engine.onRemoteUpdate = { [weak session] in _ = session?.applyRemote($0) }
        bed.engine.onRemoteDelete = { [weak session] in _ = session?.remoteDeleted($0) }
        return session
    }

    private func makeModel(_ session: BandInkSession) -> BandInkModel {
        BandInkModel(session: session, deviceId: "band-tests", nowMs: { BandBed.nowMs }, uptime: { 100 }, sleep: { _ in })
    }

    /// Weeks side by side from slot 0.
    private func weeks(_ days: [DayKey]) -> BandInkWindow {
        BandInkWindow(bands: days.enumerated().map { (band: BandBed.week($0.element), origin: CGFloat($0.offset) * PaperSpec.weekWidth) })
    }

    private func live(_ id: String) -> [String] { bed.store.load(id).liveStrokeIds.sorted() }

    /// The x (lu) of column `col`'s middle in slot `slot`.
    private func columnX(_ col: Int, slot: Int = 0) -> CGFloat {
        CGFloat(slot) * PaperSpec.weekWidth + PaperSpec.weekGutter + (CGFloat(col) + 0.4) * PaperSpec.weekColumnWidth
    }

    // MARK: - A line goes to its own page, cell and place (K-4)

    func testALineGoesToTheCellOfItsColumnOnItsWeeksBandPage() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16, nov23]))
        XCTAssertEqual(session.window.pageIds, [wa1109, wa1116, wa1123])
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        XCTAssertTrue(BandBed.write(model, at: CGPoint(x: columnX(3, slot: 1), y: 30)))
        XCTAssertEqual(session.saveAll(), [])
        let page = bed.store.load(wa1116)
        XCTAssertEqual(page.liveStrokeCount, 1)
        let stroke = try XCTUnwrap(page.liveStrokes.first)
        XCTAssertEqual(stroke.cell.raw, "band:2026-11-19")
        XCTAssertFalse(stroke.id.contains("|"), "the real page keeps real ids")
        XCTAssertEqual(try XCTUnwrap(stroke.points.first).x, 0.4 * PaperSpec.weekColumnWidth, accuracy: 0.06, "x from the column's left edge (K-4)")
        XCTAssertEqual(try XCTUnwrap(stroke.points.first).y, 30, accuracy: 0.06, "y from the band's top")
        XCTAssertEqual(live(wa1109), [])
        XCTAssertEqual(live(wa1123), [])
        XCTAssertEqual(written, [wa1116], "only the page that changed is written")
        XCTAssertEqual(faults, [])
        _ = canvas
    }

    func testTheDaysBandIsOneCellFromItsColumnsLeftEdge() throws {
        let session = makeSession()
        session.show(BandInkWindow(bands: [(band: BandBed.day(nov16), origin: 0)]))
        let model = makeModel(session)
        XCTAssertTrue(BandBed.write(model, at: CGPoint(x: 172, y: 12)))
        session.saveAll()
        let stroke = try XCTUnwrap(bed.store.load("da-2026-11-16").liveStrokes.first)
        XCTAssertEqual(stroke.cell.raw, "band")
        XCTAssertEqual(try XCTUnwrap(stroke.points.first).x, 100, accuracy: 0.06)
    }

    /// The grid's session never sees the band's lines, the band's never the grid's (「差分は帯のセッションにだけ」).
    func testTheBandsLinesReachTheBandsPagesOnly() async throws {
        try bed.store.save(bed.page("w-2026-11-16", ["grid-1"]))
        let grid = bed.session(focus: nov16)
        await grid.prefetch()
        let session = makeSession()
        session.show(weeks([nov9, nov16, nov23]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(0, slot: 1), y: 20))
        grid.saveAll()
        session.saveAll()
        XCTAssertEqual(live("w-2026-11-16"), ["grid-1"])
        XCTAssertEqual(bed.store.load(wa1116).liveStrokeCount, 1)
        XCTAssertFalse(bed.store.allPageIds().contains { $0.hasPrefix("wb-") || $0.hasPrefix("db-") || $0.hasPrefix("span~") })
        for id in bed.store.allPageIds() {
            XCTAssertTrue(SpanGuard.isWriteForm(id), id)
            for stroke in bed.store.load(id).liveStrokes { XCTAssertFalse(SpanGuard.isWindowName(stroke.id) || SpanGuard.isWindowName(stroke.cell.raw)) }
        }
        XCTAssertEqual(faults, [])
    }

    // MARK: - Saving

    func testTheTimerSavesAfterTheLastLine() async throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(0), y: 20))
        XCTAssertEqual(live(wa1116), [], "not before the timer")
        await bed.flushSessionTimers()
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(session.dirtyPageIds, [])
    }

    func testAFailedSaveKeepsTheLineAndWritesItOnceLater() throws {
        let session = makeSession()
        var told: [String] = []
        session.onSaveFailed = { told.append($0) }
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(1, slot: 0), y: 20))
        BandBed.write(model, at: CGPoint(x: columnX(1, slot: 1), y: 20), second: 1)
        try bed.failSaves(of: wa1109)
        XCTAssertEqual(session.saveAll(), [wa1109])
        XCTAssertEqual(told.count, 1)
        XCTAssertEqual(session.dirtyPageIds, [wa1109])
        XCTAssertEqual(live(wa1116).count, 1, "the other page is saved")
        XCTAssertEqual(session.page(wa1109)?.liveStrokeCount, 1, "the line is still here")
        bed.allowSaves(of: wa1109)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(live(wa1109).count, 1, "never twice")
    }

    /// 約束 9: every change raises `updatedAt` past what it was.
    func testEveryChangeRaisesUpdatedAt() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(0), y: 20))
        let first = try XCTUnwrap(session.page(wa1116)?.updatedAt)
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 20), second: 1)
        let second = try XCTUnwrap(session.page(wa1116)?.updatedAt)
        XCTAssertGreaterThan(second, first)
        XCTAssertGreaterThanOrEqual(first, BandBed.nowMs)
    }

    // MARK: - The window moves

    func testALineOnAPageThatLeavesIsSavedBeforeItLeaves() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16, nov23]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(2, slot: 0), y: 24))
        BandBed.write(model, at: CGPoint(x: columnX(5, slot: 1), y: 24), second: 1)
        canvas.drawing = model.shown
        session.show(weeks([nov16, nov23, nov30]))
        XCTAssertEqual(live(wa1109).count, 1, "written before it left")
        XCTAssertEqual(session.window.pageIds, [wa1116, wa1123, wa1130])
        XCTAssertNil(session.page(wa1109))
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1)
        // The canvas shows the line that stays, one slot further left.
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        let box = StrokeGeometry.paperBounds(of: try XCTUnwrap(canvas.drawing.strokes.first))
        XCTAssertEqual(box.minX, columnX(5, slot: 0), accuracy: 4)
        // Back again: both, each once.
        session.show(weeks([nov9, nov16, nov23]))
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        session.saveAll()
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(faults, [])
    }

    func testALeavingPageThatCannotBeSavedIsKeptAndSavedLater() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(2, slot: 0), y: 24))
        try bed.failSaves(of: wa1109)
        session.show(weeks([nov23, nov30]))
        XCTAssertEqual(live(wa1109), [])
        XCTAssertEqual(session.dirtyPageIds, [wa1109], "held: not in the window, not lost")
        // An update from iCloud meanwhile reaches the held page too.
        var other = InkPage.empty(pageId: wa1109)
        other.add(BandBed.stroke("other-device", cell: CellKey(raw: "band:2026-11-09")))
        session.applyRemote(other)
        bed.allowSaves(of: wa1109)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(live(wa1109).count, 2)
        XCTAssertNil(session.page(wa1109), "let go once written")
        session.show(weeks([nov9, nov16]))
        XCTAssertEqual(session.page(wa1109)?.liveStrokeCount, 2)
    }

    /// The pen is on the band while the window moves (a fling still runs): the canvas keeps its window until the pen lifted, and
    /// the line goes to the page it was written on, also when that page left meanwhile.
    func testALineUnderWayWhileTheWindowMovesGoesToThePageItWasWrittenOn() async throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        model.penTouched()
        session.show(weeks([nov23, nov30]))
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        XCTAssertTrue(BandBed.write(model, at: CGPoint(x: columnX(4, slot: 0), y: 24)))
        model.penLifted()
        await model.settled()
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "the new window has no line")
        session.saveAll()
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(live(wa1123), [])
        XCTAssertEqual(try XCTUnwrap(bed.store.load(wa1109).liveStrokes.first).cell.raw, "band:2026-11-13")
        XCTAssertEqual(faults, [])
    }

    func testUndoForgetsAPageThatLeft() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        _ = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(2, slot: 0), y: 24))
        session.show(weeks([nov16, nov23]))
        XCTAssertFalse(model.canUndo, "a line nobody sees is never undone")
        BandBed.write(model, at: CGPoint(x: columnX(2, slot: 0), y: 24), second: 1)
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(live(wa1116), [])
    }

    // MARK: - Erasing, ↶ ↷, the lasso

    func testTheEraserTombstonesTheRealIdAndUndoMakesANewOne() throws {
        let session = makeSession()
        var page = InkPage.empty(pageId: wa1116)
        page.add(BandBed.stroke("first", cell: CellKey(raw: "band:2026-11-16")))
        page.add(BandBed.stroke("second", cell: CellKey(raw: "band:2026-11-18"), t: 1_789_000_000_001))
        try bed.store.save(page)
        session.show(weeks([nov16]))
        let model = makeModel(session)
        XCTAssertEqual(model.shown.strokes.count, 2)
        BandBed.erase(model, index: 0)
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["second"])
        XCTAssertNotNil(bed.store.load(wa1116).deleted["first"])
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 2)
        XCTAssertFalse(live(wa1116).contains("first"), "K-2: a new id")
        XCTAssertTrue(model.redoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["second"])
    }

    /// 1.7's wide erase, on the band: what the eraser went over stays gone, however many lines one touch took (more than the ledger's
    /// limits); a line it did not come to is put back, and with no way known the limits hold as before.
    func testAWideEraseStaysErased() throws {
        let session = makeSession()
        var page = InkPage.empty(pageId: wa1116)
        for n in 0..<30 {
            page.add(BandBed.stroke("s\(n)", cell: CellKey(raw: "band:2026-11-16"), x: 10 + CGFloat(n % 6) * 18, y: 10 + CGFloat(n / 6) * 8, t: 1_789_000_000_000 + n))
        }
        page.add(BandBed.stroke("far", cell: CellKey(raw: "band:2026-11-20"), t: 1_789_000_000_100))
        try bed.store.save(page)
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        canvas.drawing = model.drawing()
        XCTAssertEqual(canvas.drawing.strokes.count, 31)
        canvas.drawing = PKDrawing()
        model.canvasChanged(PKDrawing(), tool: .eraser)
        XCTAssertEqual(canvas.drawing.strokes.count, 31, "no way: too many at once")
        var way = EraserWay()
        for id in model.liveIds where !id.hasSuffix("far") {
            let box = try XCTUnwrap(model.bounds(of: [id]))
            way.add(CGPoint(x: box.midX, y: box.midY), reach: EraserWay.reach(zoom: 1))
        }
        model.eraserWays = { [way] }
        canvas.drawing = PKDrawing()
        model.canvasChanged(PKDrawing(), tool: .eraser)
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "the swept lines are gone, the far one is back")
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["far"])
        XCTAssertEqual(bed.store.load(wa1116).deleted.count, 30)
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(canvas.drawing.strokes.count, 31, "one step brings them back")
    }

    /// The canvas lost lines while the pen is the tool (a drawing PencilKit dropped): nothing is erased, the canvas is put right.
    func testLostLinesAreNotErasedWithoutTheEraser() throws {
        let session = makeSession()
        var page = InkPage.empty(pageId: wa1116)
        page.add(BandBed.stroke("first", cell: CellKey(raw: "band:2026-11-16")))
        try bed.store.save(page)
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        canvas.drawing = PKDrawing()
        model.canvasChanged(PKDrawing(), tool: .ink(InkPresets.defaultPen))
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["first"])
        XCTAssertEqual(bed.store.load(wa1116).deleted, [:])
    }

    func testTheLassoMovesALineToAnotherWeekAsANewLine() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(6, slot: 0), y: 24))
        session.saveAll()
        let old = try XCTUnwrap(live(wa1109).first)
        let box = try XCTUnwrap(model.bounds(of: [try XCTUnwrap(model.liveIds.first)]))
        model.select(inside: [CGPoint(x: box.minX - 5, y: box.minY - 5), CGPoint(x: box.maxX + 5, y: box.minY - 5),
                              CGPoint(x: box.maxX + 5, y: box.maxY + 5), CGPoint(x: box.minX - 5, y: box.maxY + 5)])
        XCTAssertEqual(model.selection?.ids.count, 1)
        XCTAssertTrue(model.moveSelection(by: CGVector(dx: 2 * PaperSpec.weekColumnWidth, dy: 0)))
        session.saveAll()
        XCTAssertEqual(live(wa1109), [])
        XCTAssertNotNil(bed.store.load(wa1109).deleted[old])
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertNotEqual(live(wa1116).first, old)
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(live(wa1116), [])
        XCTAssertEqual(faults, [])
    }

    /// The live line of the window alone, dragged by the lasso two columns to the right: from the Sunday to the Tuesday of the next week.
    @discardableResult
    private func dragTheLineToTheNextWeek(_ model: BandInkModel) throws -> Bool {
        let box = try XCTUnwrap(model.bounds(of: [try XCTUnwrap(model.liveIds.first)]))
        model.select(inside: [CGPoint(x: box.minX - 5, y: box.minY - 5), CGPoint(x: box.maxX + 5, y: box.minY - 5),
                              CGPoint(x: box.maxX + 5, y: box.maxY + 5), CGPoint(x: box.minX - 5, y: box.maxY + 5)])
        return model.moveSelection(by: CGVector(dx: 2 * PaperSpec.weekColumnWidth, dy: 0))
    }

    /// D8, as the grid's: of a move across pages the page that got the line is written first, whichever is left, and its ↶ the other way round.
    func testAMoveWritesThePageThatGotTheLineFirst() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(6, slot: 0), y: 24))
        session.saveAll()
        written = []
        XCTAssertTrue(try dragTheLineToTheNextWeek(model))
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(written, [wa1116, wa1109])
        written = []
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(written, [wa1109, wa1116])
        // The marks are gone with the save: a later change of the one page asks nothing of the other.
        written = []
        try bed.failSaves(of: wa1116)
        BandBed.erase(model, index: 0)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(written, [wa1109])
        XCTAssertEqual(faults, [])
        _ = canvas
    }

    /// D8: the page a line was moved to cannot be written (the disk is full): the page it left is not written either, so the disk has the line
    /// whatever happens to the app; both are written at the next save, each line once.
    func testAMoveWhoseDestinationCannotBeWrittenLeavesTheLineOnTheDisk() throws {
        let session = makeSession()
        var told = 0
        session.onSaveFailed = { _ in told += 1 }
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(6, slot: 0), y: 24))
        session.saveAll()
        let old = live(wa1109)
        XCTAssertEqual(old.count, 1)
        try bed.failSaves(of: wa1116)
        XCTAssertTrue(try dragTheLineToTheNextWeek(model))
        written = []
        XCTAssertEqual(Set(session.saveAll()), [wa1109, wa1116])
        XCTAssertEqual(written, [])
        XCTAssertEqual(told, 1, "one notice, of the page that could not be written")
        XCTAssertEqual(live(wa1109), old, "the line is still where the disk had it")
        XCTAssertEqual(bed.store.load(wa1109).deleted, [:])
        // The app ends here: a new session reads the line.
        let again = makeSession()
        again.show(weeks([nov9, nov16]))
        XCTAssertEqual(again.page(wa1109)?.liveStrokeIds, old)
        // It goes on: the window moves away (both pages are held), and the disk has room again.
        session.show(weeks([nov23, nov30]))
        XCTAssertEqual(session.dirtyPageIds, [wa1109, wa1116])
        XCTAssertEqual(live(wa1109), old)
        bed.allowSaves(of: wa1116)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(written, [wa1116, wa1109])
        XCTAssertEqual(live(wa1109), [])
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(session.dirtyPageIds, [])
        XCTAssertEqual(faults, [])
        _ = canvas
    }

    /// ↶ of a move that is not on the disk yet: the two pages point at each other, and both are written once the disk lets them.
    func testUndoOfAMoveThatCouldNotBeWritten() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(6, slot: 0), y: 24))
        session.saveAll()
        let old = live(wa1109)
        try bed.failSaves(of: wa1116)
        XCTAssertTrue(try dragTheLineToTheNextWeek(model))
        session.saveAll()
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1109), old, "never none on the disk")
        bed.allowSaves(of: wa1116)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(live(wa1109).count, 1)
        XCTAssertEqual(live(wa1116), [])
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        XCTAssertEqual(faults, [])
    }

    /// Lines put on the page a moved line left (`addAndSave`, P-7) do not write that line's tombstone before its new page.
    func testLinesFromOutsideWaitForTheMoveOfTheirPage() throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(6, slot: 0), y: 24))
        session.saveAll()
        let old = live(wa1109)
        try bed.failSaves(of: wa1116)
        XCTAssertTrue(try dragTheLineToTheNextWeek(model))
        let extra = BandBed.stroke("extra", cell: CellKey(raw: "band:2026-11-10"))
        XCTAssertFalse(session.addAndSave([extra], to: wa1109), "not written: nothing of it stays")
        XCTAssertEqual(live(wa1109), old)
        XCTAssertNil(session.page(wa1109)?.strokes["extra"])
        bed.allowSaves(of: wa1116)
        XCTAssertTrue(session.addAndSave([extra], to: wa1109))
        XCTAssertEqual(live(wa1109), ["extra"])
        XCTAssertEqual(live(wa1116).count, 1)
        _ = canvas
    }

    /// A line of the same id that is there already (`BandRestore.copyId`: put back a second time) stays when the write fails, and takes no
    /// second place on a full page.
    func testALineThatIsThereAlreadyStaysWhenTheWriteFails() throws {
        var page = InkPage.empty(pageId: wa1116)
        page.add(BandBed.stroke("band-a", cell: CellKey(raw: "band:2026-11-17")))
        try bed.store.save(page)
        for shown in [false, true] {
            let session = makeSession()
            if shown { session.show(weeks([nov16])) }
            let again = BandBed.stroke("band-a", cell: CellKey(raw: "band:2026-11-17"), y: 40), other = BandBed.stroke("band-b", cell: CellKey(raw: "band:2026-11-17"))
            try bed.failSaves(of: wa1116)
            XCTAssertFalse(session.addAndSave([again, other], to: wa1116))
            if shown { XCTAssertEqual(session.page(wa1116)?.liveStrokeIds, ["band-a"], "as it was") }
            bed.allowSaves(of: wa1116)
            XCTAssertEqual(session.saveAll(), [])
            XCTAssertEqual(live(wa1116), ["band-a"])
        }
        for n in 1..<StrokeBudget.refuseAt { page.add(BandBed.stroke("s\(n)", cell: CellKey(raw: "band:2026-11-17"))) }
        try bed.store.save(page)
        let session = makeSession()
        XCTAssertTrue(session.addAndSave([BandBed.stroke("band-a", cell: CellKey(raw: "band:2026-11-17"), y: 40)], to: wa1116), "the page is full, and it is there")
        XCTAssertFalse(session.addAndSave([BandBed.stroke("band-b", cell: CellKey(raw: "band:2026-11-17"))], to: wa1116))
        XCTAssertEqual(live(wa1116).count, StrokeBudget.refuseAt)
    }

    /// Another device erased the line (or the whole page) while the lasso drags it: the drop makes no copy of it.
    func testALassoDragBringsNoErasedLineBack() throws {
        for wholePage in [false, true] {
            let session = makeSession()
            var page = InkPage.empty(pageId: wa1116)
            page.add(BandBed.stroke("kept", cell: CellKey(raw: "band:2026-11-16")))
            page.add(BandBed.stroke("gone", cell: CellKey(raw: "band:2026-11-17")))
            try bed.store.save(page)
            session.show(weeks([nov16]))
            let model = makeModel(session)
            let canvas = BandCanvasStandIn(model)
            model.select(inside: [CGPoint(x: 0, y: 0), CGPoint(x: 1400, y: 0), CGPoint(x: 1400, y: 80), CGPoint(x: 0, y: 80)])
            XCTAssertEqual(model.beginMove().count, 2)
            XCTAssertEqual(canvas.drawing.strokes.count, 0, "their picture moves, not they")
            session.saveAll()
            XCTAssertEqual(live(wa1116), ["gone", "kept"], "a save in the middle loses nothing")
            if wholePage {
                try bed.store.remove(wa1116)
                session.remoteDeleted(wa1116)
            } else {
                page.remove(ids: ["gone"], at: BandBed.nowMs)
                try bed.store.save(page)
                session.applyRemote(page)
            }
            model.moveSelection(by: CGVector(dx: 0, dy: 20))
            session.saveAll()
            XCTAssertEqual(live(wa1116).count, wholePage ? 0 : 1)
            XCTAssertEqual(canvas.drawing.strokes.count, wholePage ? 0 : 1)
            try bed.store.remove(wa1116)
        }
    }

    func testACancelledDragLeavesTheLinesWhereTheyWere() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(1), y: 24))
        canvas.drawing = model.drawing()
        model.select(inside: [CGPoint(x: 0, y: 0), CGPoint(x: 1400, y: 0), CGPoint(x: 1400, y: 80), CGPoint(x: 0, y: 80)])
        _ = model.beginMove()
        model.cancelMove()
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(bed.store.load(wa1116).deleted, [:])
    }

    /// The canvas goes away with a line it has not told of, or under the pen: the line is kept.
    func testTheCanvasThatGoesAwayLeavesItsLines() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        model.penTouched()
        canvas.drawing = PKDrawing(strokes: [BandBed.pen(at: CGPoint(x: columnX(2), y: 24))])
        model.canvasGone(owner: canvas)
        XCTAssertFalse(model.isBusy)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(model.drawing().strokes.count, 1)
    }

    /// SwiftUI may make a new canvas before it takes the old one down: the old one's going leaves the new one's receivers alone, and
    /// what the old one held untold is taken when the new one comes.
    func testACanvasWhosePlaceIsTakenLeavesTheNewOneAlone() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let old = BandCanvasStandIn(model)
        model.penTouched()
        old.drawing = PKDrawing(strokes: [BandBed.pen(at: CGPoint(x: columnX(2), y: 24))])
        let new = BandCanvasStandIn(model)
        XCTAssertFalse(model.isBusy, "the pen that was on the old one is on none")
        XCTAssertEqual(new.drawing.strokes.count, 1, "the old one's line")
        model.canvasGone(owner: old)
        XCTAssertNotNil(model.showDrawing)
        XCTAssertNotNil(model.heldDrawing)
        let shows = new.shows
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(new.shows, shows + 1, "↶ is drawn on the new one")
        XCTAssertEqual(new.drawing.strokes.count, 0)
        XCTAssertTrue(model.redoStep())
        model.canvasGone(owner: new)
        XCTAssertNil(model.showDrawing)
        XCTAssertNil(model.heldDrawing)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 1)
    }

    func testDeletingTheSelectionIsOneStep() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        for i in 0..<3 { BandBed.write(model, at: CGPoint(x: columnX(i), y: 24), second: Double(i)) }
        model.select(inside: [CGPoint(x: 0, y: 0), CGPoint(x: 1400, y: 0), CGPoint(x: 1400, y: 60), CGPoint(x: 0, y: 60)])
        XCTAssertEqual(model.selection?.ids.count, 3)
        XCTAssertTrue(model.deleteSelection())
        XCTAssertNil(model.selection)
        session.saveAll()
        XCTAssertEqual(live(wa1116), [])
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 3)
    }

    /// An id so long that its window name passes 128 bytes: erased and undone under its real id.
    func testALongIdIsErasedUnderItsRealName() throws {
        let long = String(repeating: "a", count: 120)
        let session = makeSession()
        var page = InkPage.empty(pageId: wa1116)
        page.add(BandBed.stroke(long, cell: CellKey(raw: "band:2026-11-16")))
        try bed.store.save(page)
        session.show(weeks([nov16]))
        let model = makeModel(session)
        XCTAssertEqual(model.shown.strokes.count, 1)
        BandBed.erase(model, index: 0)
        session.saveAll()
        XCTAssertEqual(live(wa1116), [])
        XCTAssertNotNil(bed.store.load(wa1116).deleted[long])
        XCTAssertEqual(faults, [])
    }

    /// The dot a finger's tap drew with 「指でも書く」 goes; the line beside it and another device's stay.
    func testATapsDotGoesAndNothingElse() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(1), y: 24))
        var dotted = Array(model.shown.strokes)
        dotted.append(BandBed.pen(at: CGPoint(x: columnX(3), y: 30), second: 1, count: 2, step: 0.2))
        model.canvasChanged(PKDrawing(strokes: dotted), tool: .ink(InkPresets.defaultPen))
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 2)
        model.removeDots(near: CGPoint(x: columnX(3), y: 30), zoom: 1)
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1)
        model.removeDots(near: CGPoint(x: columnX(1), y: 24), zoom: 1)
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1, "a line is no dot")
    }

    /// The day's tap is told before PencilKit tells of its dot: the dot leaves the canvas as it comes, is no step and writes no page.
    /// What began after the tap (the Pencil's own dot), a line and a dot elsewhere stay.
    func testADotToldAfterItsTapGoes() async throws {
        let session = makeSession()
        session.show(BandInkWindow(bands: [(band: BandBed.day(nov16), origin: 0)]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        let tap = CGPoint(x: 300, y: 30)
        func tell(_ stroke: PKStroke) { model.canvasChanged(PKDrawing(strokes: model.shown.strokes + [stroke]), tool: .ink(InkPresets.defaultPen)) }
        func dot(_ x: CGFloat, second: TimeInterval) -> PKStroke { BandBed.pen(at: CGPoint(x: x, y: 30), second: second, count: 2, step: 0.2) }

        model.penTouched()
        model.removeDots(near: tap, zoom: 1)
        model.penLifted()
        canvas.drawing = PKDrawing(strokes: [dot(300, second: -0.1)])
        model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "off the canvas")
        XCTAssertFalse(model.canUndo, "no step")
        await model.settled()
        session.saveAll()
        XCTAssertEqual(written, [])

        tell(dot(300, second: 0.2))
        XCTAssertEqual(session.page("da-2026-11-16")?.liveStrokeCount, 1, "the Pencil's dot, later at the same place")
        tell(dot(340, second: -0.1))
        tell(BandBed.pen(at: CGPoint(x: 296, y: 30), second: -0.12))
        tell(dot(301, second: -3))
        XCTAssertEqual(session.page("da-2026-11-16")?.liveStrokeCount, 4, "elsewhere, longer, long before")
        await model.settled()
        XCTAssertEqual(session.page("da-2026-11-16")?.liveStrokeCount, 4)
    }

    /// 1.9: with the tap's touches known (`TouchMark`) their marks alone go, here already or told late; the small strokes around stay, whenever they
    /// were written, and so does everything when no touch is known.
    func testOnlyTheMarkOfTheTapsOwnTouchGoes() async throws {
        let session = makeSession()
        session.show(BandInkWindow(bands: [(band: BandBed.day(nov16), origin: 0)]))
        let model = makeModel(session), page = "da-2026-11-16"
        let canvas = BandCanvasStandIn(model)
        func tell(_ x: CGFloat, _ second: TimeInterval, dy: CGFloat = 0.2) {
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: x, y: 30), second: second, count: 2, step: dy)])
            model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        }
        func mark(_ x: CGFloat, _ second: TimeInterval, moved: CGFloat = 0) throws -> TouchMark {
            let start = try XCTUnwrap(BandBed.pen(at: CGPoint(x: x, y: 30), second: second, count: 2, step: 0.2).path.first).location
            let t = BandBed.nowMs + Int((second * 1_000).rounded())
            return TouchMark(began: t, told: t, places: [start], moved: moved)
        }
        let tap = CGPoint(x: 300, y: 30)
        for (x, second) in [(292, -0.5), (308, -0.3), (300, -0.1)] { tell(CGFloat(x), second) }
        await model.settled()
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 3)
        model.removeDots(near: tap, zoom: 1, marks: [])
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 3, "no touch is known")
        model.removeDots(near: tap, zoom: 1, marks: [try mark(300, -0.1)])
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 2)
        // Told late: the tap's own dot does not come in, the dot of the same moment beside it does; one that went as far as a stroke is taken in
        // and goes as a step of ↶.
        model.removeDots(near: tap, zoom: 1, marks: [try mark(300, -0.05)])
        tell(300, -0.05)
        tell(306, -0.05)
        await model.settled()
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 3)
        model.removeDots(near: tap, zoom: 1, marks: [try mark(300, -0.02, moved: 7)])
        model.penTouched()
        tell(300, -0.02, dy: 7)
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 4)
        model.penLifted()
        await model.settled()
        XCTAssertEqual(session.page(page)?.liveStrokeCount, 3)
        XCTAssertTrue(model.canUndo)
        XCTAssertEqual(faults, [])
    }

    /// 1.9: a bar's dot by its touch: the small strokes beside the bar's tap stay, and the mark is found on its page wherever the window stands then.
    func testABarsDotIsItsTouchs() throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let place = CGPoint(x: columnX(3), y: 30)
        var dotted: [PKStroke] = []
        for (dx, second) in [(-8, -0.4), (0, -0.1)] as [(CGFloat, TimeInterval)] {
            dotted.append(BandBed.pen(at: CGPoint(x: place.x + dx, y: 30), second: second, count: 2, step: 0.2))
            model.canvasChanged(PKDrawing(strokes: dotted), tool: .ink(InkPresets.defaultPen))
        }
        let start = try XCTUnwrap(dotted[1].path.first).location, t = BandBed.nowMs - 100
        var dot: BandInkModel.TapsDot?
        model.barTapped(at: place, zoom: 1, marks: [TouchMark(began: t, told: t, places: [start])]) { dot = model.tapsDot }
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 2)
        model.take(dot)
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1)
        model.take(dot, again: true) { point, _ in
            XCTAssertEqual(point, place)
            return [TouchMark(began: t - 300, told: t - 300, places: [CGPoint(x: start.x - 8, y: start.y)])]
        }
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 0, "the second tap's too")
    }

    /// 1.9: the finger is up and the tap told when PencilKit tells of its mark. One that went as far as a short stroke comes in all the same and goes at
    /// rest as one step, so ↶ brings it back; one that stood still never comes in, and is no step.
    func testTheLateMarkOfAShortStrokeCanComeBack() async throws {
        for (moved, comesBack) in [(5, false), (7, true)] as [(CGFloat, Bool)] {
            let session = makeSession()
            session.show(BandInkWindow(bands: [(band: BandBed.day(nov16), origin: 0)]))
            let model = makeModel(session), canvas = BandCanvasStandIn(model), page = "da-2026-11-16"
            let stroke = BandBed.pen(at: CGPoint(x: 300, y: 30), second: -0.1, count: 2, step: moved), t = BandBed.nowMs - 100
            model.penTouched()
            model.removeDots(near: CGPoint(x: 300, y: 30), zoom: 1, marks: [TouchMark(began: t, told: t, places: [try XCTUnwrap(stroke.path.first).location], moved: moved)])
            model.penLifted()
            canvas.drawing = PKDrawing(strokes: [stroke])
            model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
            XCTAssertEqual(session.page(page)?.liveStrokeCount, comesBack ? 1 : 0, "\(moved) pt")
            await model.settled()
            XCTAssertEqual(session.page(page)?.liveStrokeCount, 0, "\(moved) pt: gone at rest")
            XCTAssertEqual(canvas.drawing.strokes.count, 0, "\(moved) pt")
            XCTAssertEqual(model.undoStep(), comesBack, "\(moved) pt")
            XCTAssertEqual(session.page(page)?.liveStrokeCount, comesBack ? 1 : 0, "\(moved) pt")
        }
        XCTAssertEqual(faults, [])
    }

    /// 1.9: the mark of a tap on a bar is kept as its page sees it: a bar of the second week, and the window stands a week further when the dot goes.
    func testABarsDotGoesWhereTheWindowStandsThen() async throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session), canvas = BandCanvasStandIn(model)
        let place = CGPoint(x: columnX(3, slot: 1), y: 30)
        for (dx, second) in [(-8, -0.4), (0, -0.1)] as [(CGFloat, TimeInterval)] {
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: place.x + dx, y: 30), second: second, count: 2, step: 0.2)])
            model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        }
        let start = try XCTUnwrap(canvas.drawing.strokes.last?.path.first).location, t = BandBed.nowMs - 100
        var dot: BandInkModel.TapsDot?
        model.barTapped(at: place, zoom: 1, marks: [TouchMark(began: t, told: t, places: [start])]) { dot = model.tapsDot }
        session.show(weeks([nov16, nov23]))
        await model.settled()
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 2)
        model.take(dot)
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1)
        XCTAssertEqual(session.page(wa1116)?.liveStrokes.first?.t, BandBed.nowMs - 400, "the dot beside the tap stays")
        XCTAssertEqual(faults, [])
    }

    /// A double tap: the first dot is told while the finger is down again, the second after the double tap was; both go, before the
    /// week's band makes room for the day's.
    func testTheDotsOfADoubleTapGo() async throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        let tap = CGPoint(x: columnX(3), y: 30)
        func tell(_ second: TimeInterval) {
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: tap, second: second, count: 2, step: 0.2)])
            model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        }
        model.penTouched()
        model.penLifted()
        model.penTouched()
        model.removeDots(near: tap, zoom: 1)
        session.show(BandInkWindow(bands: [(band: BandBed.day(nov19), origin: 0)]))
        tell(-0.3)
        XCTAssertEqual(canvas.drawing.strokes.count, 1, "the canvas keeps its drawing under the finger")
        model.penLifted()
        tell(-0.05)
        XCTAssertEqual(canvas.drawing.strokes.count, 1)
        await model.settled()
        session.saveAll()
        XCTAssertEqual(live(wa1116), [])
        XCTAssertEqual(live("da-2026-11-19"), [])
        XCTAssertEqual(model.paper.window.pageIds, ["da-2026-11-19"])
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        XCTAssertEqual(faults, [])
        // The tap was the week's: a dot at its place on the day's band is the person's.
        tell(-0.05)
        XCTAssertEqual(session.page("da-2026-11-19")?.liveStrokeCount, 1)
    }

    // MARK: - The budget (K-9)

    func testAFullPageTakesNoNewLineAndTheOthersDo() throws {
        let session = makeSession()
        var full = InkPage.empty(pageId: wa1109)
        // The budget counts the lines of a tool this version does not know too (K-9); they are not drawn, so the test stays light.
        for i in 0..<StrokeBudget.refuseAt { full.unknownStrokes["later-\(i)"] = .object(["id": .string("later-\(i)"), "tool": .string("later")]) }
        try bed.store.save(full)
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        var notices: [String] = []
        model.onStrokeBudget = { notice, page in notices.append("\(notice) \(page)") }
        BandBed.write(model, at: CGPoint(x: columnX(1, slot: 0), y: 24))
        XCTAssertEqual(notices, ["full \(wa1109)"])
        XCTAssertEqual(canvas.drawing.strokes.count, 0, "the refused line leaves the canvas")
        XCTAssertEqual(session.page(wa1109)?.liveStrokeCount, 0)
        XCTAssertTrue(BandBed.write(model, at: CGPoint(x: columnX(1, slot: 1), y: 24), second: 1))
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 1)
        XCTAssertTrue(model.undoStep())
        XCTAssertFalse(model.canUndo, "the refused line is no step")
        XCTAssertEqual(session.page(wa1109)?.budgetCount, StrokeBudget.refuseAt, "nothing of the full page is lost")
    }

    /// 15,000 on a page is told once, with the line kept.
    func testTheManyNoticeComesAsAPagePassesFifteenThousand() throws {
        let session = makeSession()
        var many = InkPage.empty(pageId: wa1116)
        for i in 0..<(StrokeBudget.noticeAt - 1) { many.unknownStrokes["later-\(i)"] = .object(["id": .string("later-\(i)"), "tool": .string("later")]) }
        try bed.store.save(many)
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        var notices: [String] = []
        model.onStrokeBudget = { notice, page in notices.append("\(notice) \(page)") }
        BandBed.write(model, at: CGPoint(x: columnX(1, slot: 1), y: 24))
        BandBed.write(model, at: CGPoint(x: columnX(2, slot: 1), y: 24), second: 1)
        XCTAssertEqual(notices, ["many \(wa1116)"])
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 2)
    }

    // MARK: - From iCloud

    func testAnUpdateIsMergedOnceAndKeepsTheUnsavedLine() async throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(0), y: 24))
        canvas.drawing = model.shown
        var update = InkPage.empty(pageId: wa1116)
        update.add(BandBed.stroke("other", cell: CellKey(raw: "band:2026-11-20")))
        XCTAssertTrue(session.applyRemote(update))
        XCTAssertEqual(canvas.drawing.strokes.count, 2, "shown, with the line just written")
        XCTAssertFalse(session.applyRemote(update), "the same update again changes nothing")
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 2)
        XCTAssertTrue(model.undoStep())
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["other"], "↶ takes back the line of this device only")
    }

    func testAnUpdateWaitsWhileThePenIsDownAndTheLineIsKept() async throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        model.penTouched()
        var update = InkPage.empty(pageId: wa1116)
        update.add(BandBed.stroke("other", cell: CellKey(raw: "band:2026-11-20")))
        session.applyRemote(update)
        XCTAssertEqual(canvas.shows, 0, "never under the pen")
        model.penLifted()
        // PencilKit tells of the line after its End.
        canvas.drawing = PKDrawing(strokes: [BandBed.pen(at: CGPoint(x: columnX(2), y: 24))])
        model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        await model.settled()
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 2)
    }

    /// PencilKit has not told of a finished line yet when the drawing is about to be replaced: the canvas is read first.
    func testALineTheCanvasHoldsButNeverToldOfIsTakenBeforeTheDrawingChanges() async throws {
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        canvas.drawing = PKDrawing(strokes: [BandBed.pen(at: CGPoint(x: columnX(2), y: 24))])
        var update = InkPage.empty(pageId: wa1116)
        update.add(BandBed.stroke("other", cell: CellKey(raw: "band:2026-11-20")))
        session.applyRemote(update)
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 2)
        // And a save alone reads it too (the app goes to the background).
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: columnX(5), y: 24), second: 3)])
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 3)
    }

    func testARecordDeletionEmptiesThePageAndNothingBringsItBack() throws {
        let session = makeSession()
        var page = InkPage.empty(pageId: wa1116)
        page.add(BandBed.stroke("first", cell: CellKey(raw: "band:2026-11-16")))
        try bed.store.save(page)
        session.show(weeks([nov16, nov23]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(3, slot: 1), y: 24))
        canvas.drawing = model.shown
        BandBed.erase(model, index: 0)
        canvas.drawing = model.shown
        // Another device's 「全て消す」: the engine removed the file and tells of the record.
        try bed.store.remove(wa1116)
        XCTAssertTrue(session.remoteDeleted(wa1116))
        XCTAssertEqual(session.page(wa1116)?.liveStrokeCount, 0)
        while model.canUndo { _ = model.undoStep() }
        session.saveAll()
        XCTAssertEqual(live(wa1116), [], "↶ does not bring the erased line back")
        XCTAssertFalse(session.remoteDeleted("w-2026-11-16"), "another page's record is not the band's")
    }

    func testARecordDeletionOfAHeldPageLetsItGo() throws {
        let session = makeSession()
        session.show(weeks([nov9]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 24))
        try bed.failSaves(of: wa1109)
        session.show(weeks([nov16]))
        XCTAssertEqual(session.dirtyPageIds, [wa1109])
        XCTAssertTrue(session.remoteDeleted(wa1109))
        bed.allowSaves(of: wa1109)
        session.saveAll()
        XCTAssertEqual(live(wa1109), [])
    }

    // MARK: - 「全て消す」 and the account

    func testEraseAllThrowsTheBandAwayUnsaved() async throws {
        let session = makeSession()
        session.show(weeks([nov9, nov16]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 24))
        canvas.drawing = model.shown
        session.eraseAll()
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        XCTAssertFalse(model.canUndo)
        XCTAssertFalse(model.undoStep())
        await bed.flushSessionTimers()
        session.saveAll()
        XCTAssertEqual(bed.store.allPageIds(), [], "nothing is written after the erase")
        // What is written afterwards is new handwriting and is kept.
        BandBed.write(model, at: CGPoint(x: columnX(4), y: 24), second: 5)
        session.saveAll()
        XCTAssertEqual(live(wa1109).count, 1)
    }

    /// The line under the pen when 「全て消す」 ran is dropped as the grid's is: its canvas is of the epoch before.
    func testALineUnderWayWhenAllIsErasedIsDropped() async throws {
        let session = makeSession()
        session.show(weeks([nov9]))
        let model = makeModel(session)
        _ = BandCanvasStandIn(model)
        model.penTouched()
        session.eraseAll()
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 24))
        model.penLifted()
        await model.settled()
        session.saveAll()
        XCTAssertEqual(bed.store.allPageIds(), [])
        XCTAssertEqual(model.shown.strokes.count, 0)
    }

    func testNothingOfTheOldAccountIsWrittenWhileTheAnswerIsAwaited() async throws {
        let session = makeSession()
        session.show(weeks([nov9]))
        let model = makeModel(session)
        let canvas = BandCanvasStandIn(model)
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 24))
        canvas.drawing = model.shown
        session.beginEraseAndStart()
        XCTAssertEqual(session.window, .empty, "nothing can be written on")
        XCTAssertEqual(canvas.drawing.strokes.count, 0)
        BandBed.write(model, at: CGPoint(x: columnX(2), y: 24), second: 2)
        session.show(weeks([nov16]))
        XCTAssertEqual(session.window, .empty)
        await bed.flushSessionTimers()
        session.saveAll()
        XCTAssertEqual(bed.store.allPageIds(), [])
        // The new account's page is in the store now.
        var theirs = InkPage.empty(pageId: wa1116)
        theirs.add(BandBed.stroke("theirs", cell: CellKey(raw: "band:2026-11-16")))
        try bed.store.save(theirs)
        session.endEraseAndStart()
        XCTAssertEqual(session.window.pageIds, [wa1116])
        XCTAssertEqual(session.page(wa1116)?.liveStrokeIds, ["theirs"])
        session.saveAll()
        XCTAssertEqual(live(wa1116), ["theirs"])
        XCTAssertEqual(live(wa1109), [])
    }

    // MARK: - The week start (K-11)

    func testTheTwoWeekFormsAreTwoPages() throws {
        let sunday = DayKey(year: 2026, month: 11, day: 15)
        let session = makeSession()
        session.show(weeks([nov16]))
        let model = makeModel(session)
        BandBed.write(model, at: CGPoint(x: columnX(0), y: 24))
        session.show(weeks([sunday]))
        XCTAssertEqual(session.window.pageIds, ["wa-2026-11-15"])
        XCTAssertEqual(model.shown.strokes.count, 0, "the other form's line is not shown")
        BandBed.write(model, at: CGPoint(x: columnX(1), y: 24), second: 1)
        session.saveAll()
        XCTAssertEqual(live(wa1116).count, 1, "and it stays where it was")
        XCTAssertEqual(live("wa-2026-11-15").count, 1)
        XCTAssertEqual(try XCTUnwrap(bed.store.load("wa-2026-11-15").liveStrokes.first).cell.raw, "band:2026-11-16")
        XCTAssertNotEqual(live(wa1116), live("wa-2026-11-15"))
        session.show(weeks([nov16]))
        XCTAssertEqual(model.shown.strokes.count, 1)
    }

    // MARK: - The band off

    func testWithTheBandOffNothingIsReadOrWritten() throws {
        let session = makeSession()
        session.isOn = { false }
        session.show(weeks([nov16]))
        XCTAssertEqual(session.window, .empty)
        XCTAssertFalse(session.isShown)
        XCTAssertEqual(session.saveAll(), [])
        XCTAssertEqual(bed.db.calls.filter { $0 == .fetchRecords }.count, 0)
    }
}

// MARK: - Through the screen's two paths

@MainActor
final class BandInkPathsTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var savedDidWrite: ((InkPage) -> Void)?
    private var savedDefaults: UserDefaults!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var written: [String] = []
    private var setting = true
    private var paths: ScreenPaths!

    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let ipad = ScreenPaths.Device(deviceClass: .iPad11, orientation: .portrait)
    private let w1116 = "w-2026-11-16"
    private let wa1116 = "wa-2026-11-16"

    override func setUp() async throws {
        bed = try SessionTestBed("BandInkPathsTests")
        faults = []
        written = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        savedDidWrite = PageSlot.didWrite
        PageSlot.didWrite = { [weak self] in self?.written.append($0.pageId) }
        suiteName = "BandInkPathsTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        setting = true
        paths = makePaths()
    }

    override func tearDown() async throws {
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        SpanSession.onFault = savedOnFault
        PageSlot.didWrite = savedDidWrite
        paths = nil
        bed?.tearDown()
        bed = nil
    }

    private func makePaths() -> ScreenPaths {
        let sleeper = bed.sessionSleeper
        let made = ScreenPaths(sync: bed.engine,
                               onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                                       clock: { [weak bed] in bed?.now ?? BandBed.now }),
                               screenshot: false, shot: nil,
                               settingOn: { [weak self] in self?.setting ?? true },
                               defaults: scratch,
                               sleep: { await sleeper.sleep($0) },
                               clock: { [weak bed] in bed?.now ?? BandBed.now })
        made.band.isOn = { true }
        bed.engine.onRemoteUpdate = { [weak made] page in
            guard let made else { return }
            _ = made.remoteUpdated(page, shownPageId: made.onePage.page.pageId)
        }
        bed.engine.onRemoteDelete = { [weak made] id in
            guard let made else { return }
            _ = made.remoteDeleted(id, shownPageId: made.onePage.page.pageId)
        }
        return made
    }

    private func opening(_ kind: PageKind = .week, focus: DayKey? = nil, weekStart: WeekStart = .monday) -> ScreenPaths.Opening {
        ScreenPaths.Opening(kind: kind, focus: focus ?? nov16, weekStart: weekStart, device: ipad, paperArea: nil,
                            context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo))
    }

    private func openWindow(_ o: ScreenPaths.Opening? = nil) async throws -> SpanSession {
        XCTAssertEqual(paths.open(o ?? opening()), .joined)
        let session = try XCTUnwrap(paths.span)
        await session.prefetch()
        return session
    }

    private func model() -> BandInkModel {
        BandInkModel(session: paths.band, deviceId: "band-tests", nowMs: { BandBed.nowMs }, uptime: { 100 }, sleep: { _ in })
    }

    private func live(_ id: String) -> [String] { bed.store.load(id).liveStrokeIds.sorted() }

    /// Column 2's middle of the page `id` in the band's window.
    private func x(on id: String, column: Int = 2) throws -> CGFloat {
        let page = try XCTUnwrap(paths.band.window.pages.first { $0.pageId == id })
        return page.origin + PaperSpec.weekGutter + (CGFloat(column) + 0.4) * PaperSpec.weekColumnWidth
    }

    /// A line on the joined path's grid, through a stand-in for its canvas.
    private func writeGrid(_ session: SpanSession) {
        let ledger = JoinedLedgerStandIn(session, seed: 7)
        let x = CGFloat(session.focusSlot) * session.plan.pageWidth + 400
        ledger.draw([CGPoint(x: x, y: 600), CGPoint(x: x + 20, y: 604), CGPoint(x: x + 40, y: 600)])
        ledger.put()
    }

    private func writeOnePage(_ id: String) {
        var page = paths.onePage.page
        page.add(bed.stroke(id, x: 600))
        paths.pageBinding(base: "b", currentBase: { "b" }, ownInk: {}).set(page)
    }

    // MARK: The windows

    func testTheJoinedWeeksHaveTheBandsOfTheSameWeeks() async throws {
        let session = try await openWindow()
        XCTAssertEqual(paths.band.window.pageIds, session.pageIds.map { "wa-" + $0.dropFirst(2) })
        XCTAssertEqual(paths.band.window.pages.map(\.origin), session.pageIds.indices.map { CGFloat($0) * session.plan.pageWidth })
    }

    func testTheJoinedDaysHaveTheBandsOfTheSameDays() async throws {
        let session = try await openWindow(opening(.day))
        XCTAssertEqual(paths.band.window.pageIds, session.pageIds.map { "da-" + $0.dropFirst(2) })
    }

    func testTheOnePagePathHasOneBand() throws {
        setting = false
        XCTAssertEqual(paths.open(opening()), .onePage)
        XCTAssertEqual(paths.band.window.pageIds, [wa1116])
        XCTAssertEqual(paths.band.window.pages.first?.origin, 0)
        XCTAssertEqual(paths.open(opening(weekStart: .sunday)), .onePage)
        XCTAssertEqual(paths.band.window.pageIds, ["wa-2026-11-15"])
        XCTAssertEqual(paths.open(opening(.day)), .onePage)
        XCTAssertEqual(paths.band.window.pageIds, ["da-2026-11-16"])
    }

    func testAMonthAndAYearHaveNoBand() async throws {
        _ = try await openWindow()
        _ = try await openWindow(opening(.month))
        XCTAssertEqual(paths.band.window, .empty)
        setting = false
        XCTAssertEqual(paths.open(opening(.year)), .onePage)
        XCTAssertEqual(paths.band.window, .empty)
    }

    // MARK: One function, both sessions, the same order (R7)

    func testTheGridIsSavedThenTheBandOnTheJoinedPath() async throws {
        let session = try await openWindow()
        writeGrid(session)
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        XCTAssertEqual(paths.saveCurrent(), [])
        XCTAssertEqual(written, [w1116, wa1116])
        XCTAssertEqual(live(w1116).count, 1)
        XCTAssertEqual(live(wa1116).count, 1)
        XCTAssertEqual(faults, [])
    }

    func testTheGridIsSavedThenTheBandOnTheOnePagePath() throws {
        setting = false
        paths.open(opening())
        writeOnePage("grid-1")
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        paths.saveCurrent()
        XCTAssertEqual(written, [w1116, wa1116])
        XCTAssertEqual(live(w1116), ["grid-1"])
        XCTAssertEqual(live(wa1116).count, 1)
    }

    /// The pages a day's card and VoiceOver read as open: the band's too, so a line written a moment ago is on the card at once.
    func testALineOfTheBandIsOnTheDaysCardBeforeItIsSaved() async throws {
        _ = try await openWindow()
        try checkTheDaysCard()
    }

    func testALineOfTheOnePagesBandIsOnTheDaysCardBeforeItIsSaved() throws {
        setting = false
        XCTAssertEqual(paths.open(opening()), .onePage)
        try checkTheDaysCard()
    }

    private func checkTheDaysCard() throws {
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        XCTAssertEqual(live(wa1116), [], "not saved yet")
        let open = paths.openPages
        XCTAssertEqual(open.map(\.pageId).filter { $0 == w1116 || $0 == wa1116 }, [w1116, wa1116])
        let day = CardDayRead(nov16.adding(days: 2), pages: open, opener: .paper(pageId: w1116), weekStart: .monday)
        XCTAssertEqual(day.pages.inkPageIds, [wa1116])
    }

    func testGoingToTheBackgroundSavesBothBeforeTheEngineHears() async throws {
        let session = try await openWindow()
        writeGrid(session)
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        var atEngine: [String] = []
        paths.engineWentToBackground = { [weak self] in atEngine = self?.written ?? [] }
        paths.enterBackground()
        XCTAssertEqual(atEngine, [w1116, wa1116])
    }

    func testAnotherPageAnotherKindAndTheExportSaveTheBand() async throws {
        _ = try await openWindow()
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        _ = try await openWindow(opening(.month))
        XCTAssertEqual(live(wa1116).count, 1)
        _ = try await openWindow()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116, column: 4), y: 24), second: 1)
        paths.exportWillOpen()
        XCTAssertEqual(live(wa1116).count, 2)
        paths.importWillRun()
        paths.importDidFinish(opening())
        XCTAssertEqual(live(wa1116).count, 2)
        XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeCount, 2)
    }

    func testEraseAllThrowsBothAway() async throws {
        let session = try await openWindow()
        writeGrid(session)
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        paths.eraseAll(reopen: opening())
        await bed.flushSessionTimers()
        paths.saveCurrent()
        XCTAssertEqual(bed.store.allPageIds(), [])
        XCTAssertEqual(paths.band.window.pageIds.count, paths.span?.pageIds.count)
        XCTAssertEqual(band.shown.strokes.count, 0)
        XCTAssertFalse(band.canUndo)
    }

    func testEraseAllThrowsBothAwayOnTheOnePagePath() async throws {
        setting = false
        paths.open(opening())
        writeOnePage("grid-1")
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        paths.eraseAll(reopen: opening())
        await bed.flushSessionTimers()
        paths.saveCurrent()
        XCTAssertEqual(bed.store.allPageIds(), [])
        XCTAssertEqual(band.shown.strokes.count, 0)
    }

    /// 「消して始める」 (G4's type): neither session writes anything of the old account; both read again after the answer.
    func testTheAccountsAnswerThrowsBothAway() async throws {
        for joined in [true, false] {
            setting = joined
            paths = makePaths()
            if joined { writeGrid(try await openWindow()) } else { paths.open(opening()); writeOnePage("grid-1") }
            let band = model()
            BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
            let task = paths.chooseAccount(.eraseInk, resolve: { [weak self] _ in
                guard let self else { return }
                XCTAssertEqual(self.bed.store.allPageIds(), [], "joined \(joined)")
                XCTAssertEqual(self.paths.saveCurrent(), [])
                XCTAssertEqual(self.bed.store.allPageIds(), [], "joined \(joined)")
                var theirs = InkPage.empty(pageId: self.wa1116)
                theirs.add(BandBed.stroke("theirs", cell: CellKey(raw: "band:2026-11-17")))
                try? self.bed.store.save(theirs)
            }, reload: { [weak self] in
                guard let self else { return }
                self.paths.reloadShown(self.opening())
            })
            await task.value
            await bed.flushSessionTimers()
            paths.saveCurrent()
            XCTAssertEqual(live(wa1116), ["theirs"], "joined \(joined)")
            XCTAssertEqual(live(w1116), [], "joined \(joined)")
            XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeIds, ["theirs"], "joined \(joined)")
            try bed.store.remove(wa1116)
        }
    }

    func testKeepingTheHandwritingSavesBothFirst() async throws {
        let session = try await openWindow()
        writeGrid(session)
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        var atEngine: [String] = []
        let task = paths.chooseAccount(.keepInk, resolve: { [weak self] _ in atEngine = self?.written ?? [] },
                                       reload: { [weak self] in self.map { $0.paths.reloadShown($0.opening()) } })
        await task.value
        XCTAssertEqual(atEngine, [w1116, wa1116])
        paths.saveCurrent()
        XCTAssertEqual(live(wa1116).count, 1)
    }

    func testICloudsUpdatesAndDeletionsReachTheBand() async throws {
        _ = try await openWindow()
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        var update = InkPage.empty(pageId: wa1116)
        update.add(BandBed.stroke("other", cell: CellKey(raw: "band:2026-11-20")))
        paths.remoteUpdated(update, shownPageId: w1116)
        XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeCount, 2)
        XCTAssertEqual(band.shown.strokes.count, 2)
        paths.remoteDeleted(wa1116, shownPageId: w1116)
        XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeCount, 0)
        XCTAssertEqual(band.shown.strokes.count, 0)
        paths.saveCurrent()
        XCTAssertEqual(live(wa1116), [])
    }

    /// The week start's data check never switches the form over a line of the band that is not on disk yet.
    func testAnUnsavedBandCountsForTheWeekStartsCheck() async throws {
        setting = false
        paths.open(opening())
        XCTAssertNil(paths.dirtyPageForWeekStartCheck(shownPageId: w1116))
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        XCTAssertEqual(paths.dirtyPageForWeekStartCheck(shownPageId: w1116), wa1116)
        setting = true
        paths.settingChanged(true)
        _ = try await openWindow()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24), second: 1)
        XCTAssertNil(paths.dirtyPageForWeekStartCheck(shownPageId: w1116), "saved first on the joined path")
        try bed.failSaves(of: wa1116)
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24), second: 2)
        XCTAssertEqual(paths.dirtyPageForWeekStartCheck(shownPageId: w1116), wa1116)
        bed.allowSaves(of: wa1116)
    }

    func testAFailedBandSaveTellsOnce() async throws {
        setting = false
        paths.open(opening())
        var told = 0
        paths.onSaveFailed = { _ in told += 1 }
        let band = model()
        BandBed.write(band, at: CGPoint(x: try x(on: wa1116), y: 24))
        try bed.failSaves(of: wa1116)
        paths.saveCurrent()
        paths.saveCurrent()
        XCTAssertEqual(told, 1, "one notice while it is up")
        bed.allowSaves(of: wa1116)
        paths.saveCurrent()
        XCTAssertEqual(live(wa1116).count, 1)
    }

    /// A band page the store lacks is fetched as the grid's are (another device wrote it just before).
    func testTheBandsPagesAreFetchedWhenTheyOpen() async throws {
        await bed.startSynced()
        var theirs = InkPage.empty(pageId: wa1116)
        theirs.add(BandBed.stroke("theirs", cell: CellKey(raw: "band:2026-11-17")))
        _ = bed.db.simulateRemoteSave(try bed.record(theirs))
        _ = try await openWindow()
        await bed.engine.waitUntilIdle()
        XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeIds, ["theirs"])
    }
}
