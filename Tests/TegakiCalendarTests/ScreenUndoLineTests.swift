import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.10, §18.3 S8, 0r-54, RF-28; role B): the screen's one line of ↶ ↷ over the paper, the band and the
// cards' margins: the surface written on last goes first, a closed card's steps are nobody's, the paper alone is 1.7's, and no ↶
// takes a line from a surface the person did not write on last.

@MainActor
final class ScreenUndoLineTests: XCTestCase {
    private var bed: SessionTestBed!
    private var line: ScreenUndoLine!
    private var log: [String] = []
    private var time: TimeInterval = 50
    private var marks: [UndoSurface: ObjectIdentifier] = [:]
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)

    override func setUp() async throws {
        bed = try SessionTestBed("ScreenUndoLineTests")
        log = []
        time = 50
        line = ScreenUndoLine(uptime: { [weak self] in self?.time ?? 0 })
    }

    override func tearDown() async throws {
        line = nil
        bed?.tearDown()
        bed = nil
    }

    /// The screen's `undo()` and `redo()`: the paper's trigger when the line says it is the paper's turn.
    private func undo() {
        if !line.takesUndo() { log.append("undo") }
    }

    private func redo() {
        if !line.takesRedo() { log.append("redo") }
    }

    private func makeBand() -> BandInkModel {
        let sleeper = bed.sessionSleeper
        let session = BandInkSession(sync: bed.engine, sleep: { await sleeper.sleep($0) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov16), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "undo-line", nowMs: { BandBed.nowMs }, uptime: { 100 }, sleep: { _ in })
        line.attach(model)
        return model
    }

    private func makeMargin(_ day: DayKey) -> CardMarginModel {
        let session = CardMarginSession(target: .day(day), sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        let model = CardMarginModel(session: session, deviceId: "undo-line", nowMs: { BandBed.nowMs })
        // As the cards register their margins in the row (`SurfaceUndoBook`, §3.10).
        let surface = UndoSurface.margin(model.undoSurfaceId)
        let row = line.book
        row.unregister(surface)
        row.register(surface, SurfaceUndoHandlers(canUndo: { [weak model] in model?.canUndo ?? false }, canRedo: { [weak model] in model?.canRedo ?? false },
                                                  undo: { [weak model] in model?.undoStep() }, redo: { [weak model] in model?.redoStep() }))
        let mark = ObjectIdentifier(model)
        marks[surface] = mark
        model.onUndoNote = { [weak self] note in
            switch note {
            case .stepped: row.wrote(on: surface)
            case .closed:
                guard self?.marks[surface] == mark else { return }
                row.unregister(surface)
            }
        }
        return model
    }

    /// The paper wrote a line: its two notes, in the canvas's order.
    private func paperWrites(canRedo: Bool = false) {
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: canRedo)
    }

    private func band(_ model: BandInkModel, second: TimeInterval = 0) {
        BandBed.write(model, at: CGPoint(x: 300 + second * 40, y: 20), second: second)
    }

    private func margin(_ model: CardMarginModel) {
        let drawing = model.drawing()
        model.bind(drawing)
        let n = TimeInterval(model.ledger.page.strokes.count)
        model.take(PKDrawing(strokes: drawing.strokes + [BandBed.pen(at: CGPoint(x: 100 + n * 40, y: 20), second: n)]))
    }

    // MARK: The paper alone (1.7's)

    func testThePaperAloneIsAskedWhateverTheLineHolds() {
        undo()
        redo()
        XCTAssertEqual(log, ["undo", "redo"], "as 1.7: the canvas decides")
        paperWrites()
        undo()
        XCTAssertEqual(log, ["undo", "redo", "undo"])
        line.refresh()
        XCTAssertEqual(line.buttons, ScreenUndoLine.Buttons(), "the bar as it is")
    }

    // MARK: The order

    func testTheSurfaceWrittenOnLastGoesFirst() {
        let model = makeBand()
        paperWrites()
        band(model)
        paperWrites()
        band(model, second: 1)
        XCTAssertEqual(model.liveIds.count, 2)
        undo()
        XCTAssertEqual(model.liveIds.count, 1)
        XCTAssertEqual(log, [])
        undo()
        XCTAssertEqual(log, ["undo"], "then the paper's")
        line.paperInk() // its ↶ arrives
        line.paperHistory(canUndo: true, canRedo: true)
        XCTAssertEqual(model.liveIds.count, 1)
        undo()
        XCTAssertEqual(model.liveIds.count, 0)
        undo()
        XCTAssertEqual(log, ["undo", "undo"])
        line.paperInk()
        line.paperHistory(canUndo: false, canRedo: true)
        // ↷ the other way.
        redo()
        XCTAssertEqual(log, ["undo", "undo", "redo"])
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: true)
        redo()
        XCTAssertEqual(model.liveIds.count, 1)
        redo()
        XCTAssertEqual(log, ["undo", "undo", "redo", "redo"])
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: false)
        redo()
        XCTAssertEqual(model.liveIds.count, 2)
    }

    /// The paper's ↶ is not taken for something new it wrote: what was taken back can come again.
    func testThePapersOwnUndoIsNotANewLine() {
        paperWrites()
        paperWrites()
        undo()
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: true)
        XCTAssertEqual(line.book.order.done, [.paper])
        XCTAssertEqual(line.book.order.undone, [.paper])
        // Long after it (its answer never came): a new line is a new line.
        undo()
        time += 10
        line.paperInk()
        XCTAssertEqual(line.book.order.done, [.paper])
        XCTAssertEqual(line.book.order.undone, [])
    }

    /// A ↶ that changed nothing on the paper (its line was deleted on another device): the canvas tells of its history alone. The next
    /// line the person writes, at once after it, is a new line: the newest of the row, before the band's older one.
    func testAnUndoThatChangedNothingIsNotTheNextLine() async {
        let model = makeBand()
        band(model)
        paperWrites()
        undo()
        XCTAssertEqual(log, ["undo"])
        line.paperHistory(canUndo: true, canRedo: true)
        for _ in 0..<4 { await Task.yield() }
        paperWrites()
        XCTAssertEqual(line.book.order.done, [.band, .paper])
        XCTAssertEqual(line.book.order.undone, [])
        undo()
        XCTAssertEqual(log, ["undo", "undo"], "the paper's line, written last")
        XCTAssertEqual(model.liveIds.count, 1)
    }

    /// The window's canvas may tell of its history first and of its ink on the next turn: that ink is the ↶'s all the same. And a ↶
    /// asked after the note waits for its own answer.
    func testTheWindowsInkComesATurnAfterItsHistory() async {
        paperWrites()
        paperWrites()
        undo()
        Task { line.paperInk() } // the inbox's arrival, on its way before the history is told
        line.paperHistory(canUndo: true, canRedo: true)
        for _ in 0..<4 { await Task.yield() }
        XCTAssertEqual(line.book.order.done, [.paper])
        XCTAssertEqual(line.book.order.undone, [.paper])
        // An empty ↶'s note, and in the same turn another ↶.
        paperWrites()
        paperWrites()
        undo()
        line.paperHistory(canUndo: true, canRedo: true)
        undo()
        for _ in 0..<4 { await Task.yield() }
        line.paperInk()
        XCTAssertEqual(line.book.order.done, [.paper], "the second one's ink is its answer")
        XCTAssertEqual(line.book.order.undone, [.paper, .paper])
    }

    /// Something written elsewhere after a ↶ of the paper: ↷ brings nothing back on the paper.
    func testRedoDoesNotCrossANewLine() {
        let model = makeBand()
        paperWrites()
        undo()
        line.paperInk()
        line.paperHistory(canUndo: false, canRedo: true)
        band(model)
        line.refresh()
        XCTAssertTrue(line.buttons.paperRedoIsGone)
        XCTAssertTrue(line.buttons.undo)
        log = []
        redo()
        XCTAssertEqual(log, [])
        XCTAssertEqual(model.liveIds.count, 1)
        // A new line on the paper ends that.
        paperWrites()
        line.refresh()
        XCTAssertFalse(line.buttons.paperRedoIsGone)
    }

    /// The old all-day handwriting went to the band: a move of one of its lines that was taken back before is not made again by ↷ (it would
    /// write the line on the paper a second time). ↶ keeps its line, and what it takes back from now on comes again.
    func testAfterTheOldHandwritingWentBackNothingOlderComesAgain() {
        paperWrites()
        paperWrites()
        undo()
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: true)
        line.redoEnds()
        line.refresh()
        XCTAssertTrue(line.buttons.paperRedoIsGone)
        log = []
        redo()
        XCTAssertEqual(log, [], "the step taken back before")
        undo()
        XCTAssertEqual(log, ["undo"])
        line.paperInk()
        line.paperHistory(canUndo: false, canRedo: true)
        line.refresh()
        XCTAssertFalse(line.buttons.paperRedoIsGone, "that one may come again")
        redo()
        XCTAssertEqual(log, ["undo", "redo"])
        line.paperInk()
        line.paperHistory(canUndo: true, canRedo: true)
        redo()
        XCTAssertEqual(log, ["undo", "redo"], "and no further")
    }

    // MARK: Closing and changing pages

    func testAClosedCardsStepsAreNobodys() {
        let model = makeBand()
        band(model)
        let card = makeMargin(nov16)
        margin(card)
        margin(card)
        XCTAssertEqual(line.book.order.done.count, 3)
        undo()
        XCTAssertEqual(card.ledger.page.liveStrokeCount, 1)
        card.close()
        XCTAssertEqual(line.book.order.done, [.band])
        XCTAssertEqual(line.book.order.undone, [])
        XCTAssertEqual(bed.store.load(CardPageKey.dayCard(nov16)).liveStrokeCount, 1, "the card's line stays")
        undo()
        XCTAssertEqual(model.liveIds.count, 0)
    }

    /// The same day's card again before the first one's close is told: the new card's ↶ works.
    func testACardOpenedAgainOnItsPage() {
        let first = makeMargin(nov16)
        margin(first)
        let second = makeMargin(nov16)
        XCTAssertEqual(line.book.order.done, [])
        margin(second)
        first.close()
        undo()
        XCTAssertEqual(second.ledger.page.liveStrokeCount, 0)
    }

    /// A canvas made anew has no history: its entries go, and the band's older step is next.
    func testAPaperMadeAnewLeavesTheLine() {
        let model = makeBand()
        band(model)
        paperWrites()
        line.paperHistory(canUndo: false, canRedo: false)
        XCTAssertEqual(line.book.order.done, [.band])
        undo()
        XCTAssertEqual(log, [])
        XCTAssertEqual(model.liveIds.count, 0)
    }

    /// 「全て消す」: the band's steps go; ↶ brings nothing of them back.
    func testAnErasedBandLeavesTheLine() {
        let model = makeBand()
        band(model)
        model.session.eraseAll()
        XCTAssertFalse(line.book.order.done.contains(.band))
        undo()
        XCTAssertEqual(model.liveIds, [])
    }

    /// While a card is up, ↶ ↷ are its margin's: nothing under the curtain is taken back unseen, and it waits in its place.
    func testNothingUnderACardIsTakenBack() {
        let model = makeBand()
        band(model)
        paperWrites()
        var shown = true
        line.isCovered = { shown }
        let card = makeMargin(nov16)
        margin(card)
        undo()
        XCTAssertEqual(card.ledger.page.liveStrokeCount, 0)
        undo()
        undo()
        XCTAssertEqual(log, [])
        XCTAssertEqual(model.liveIds.count, 1)
        redo()
        XCTAssertEqual(card.ledger.page.liveStrokeCount, 1)
        redo()
        XCTAssertEqual(log, [])
        card.close()
        shown = false
        undo()
        XCTAssertEqual(log, ["undo"], "the paper's, written before the card")
        line.paperInk()
        line.paperHistory(canUndo: false, canRedo: true)
        undo()
        XCTAssertEqual(model.liveIds.count, 0)
    }

    /// The cards' own row (their margins register themselves): the paper and the band join it, in one order.
    func testTheCardsRowIsJoined() {
        let model = makeBand()
        var notes = 0
        line.onOwnInk = { notes += 1 }
        let row = SurfaceUndoBook()
        line.use(row)
        XCTAssertTrue(line.book === row)
        var margins = 0
        row.register(.margin("dc-x"), SurfaceUndoHandlers(canUndo: { margins > 0 }, canRedo: { false }, undo: { margins -= 1 }, redo: {}))
        band(model)
        paperWrites(canRedo: true)
        margins = 1
        row.wrote(on: .margin("dc-x"))
        XCTAssertEqual(row.order.done, [.band, .paper, .margin("dc-x")])
        XCTAssertEqual(notes, 1)
        line.refresh()
        XCTAssertEqual(line.buttons, .init(undo: true, redo: false, paperRedoIsGone: true))
        undo()
        XCTAssertEqual(margins, 0)
        undo()
        XCTAssertEqual(log, ["undo"])
        row.unregister(.margin("dc-x"))
        line.paperInk()
        line.paperHistory(canUndo: false, canRedo: true)
        undo()
        XCTAssertEqual(model.liveIds.count, 0)
    }

    // MARK: The buttons and the notes

    func testTheButtonsFollowTheOtherSurfaces() async {
        let model = makeBand()
        line.refresh()
        XCTAssertEqual(line.buttons, .init())
        band(model)
        await Task.yield()
        line.refresh()
        XCTAssertEqual(line.buttons, .init(undo: true, redo: false, paperRedoIsGone: false))
        undo()
        line.refresh()
        XCTAssertEqual(line.buttons, .init(undo: false, redo: true, paperRedoIsGone: false))
    }

    /// A margin's line is the person's own ink for the events' and the items' ↶ (they go first only while nothing came after them).
    func testAMarginsLineIsOwnInk() {
        var notes = 0
        line.onOwnInk = { notes += 1 }
        let card = makeMargin(nov16)
        margin(card)
        XCTAssertEqual(notes, 1)
        undo()
        XCTAssertEqual(notes, 1)
    }

    func testTheBarsButtons() {
        func bar(undo: Bool, redo: Bool, _ buttons: ScreenUndoLine.Buttons, readOnly: Bool = false) -> [Bool] {
            let made = ToolbarView(tool: .constant(.eraser), allowFinger: .constant(false), canUndo: undo, canRedo: redo, onUndo: {}, onRedo: {})
                .undoing(line: buttons, readOnly: readOnly)
            return [made.canUndo, made.canRedo]
        }
        XCTAssertEqual(bar(undo: false, redo: true, .init()), [false, true])
        XCTAssertEqual(bar(undo: true, redo: false, .init()), [true, false])
        XCTAssertEqual(bar(undo: false, redo: false, .init(undo: true, redo: true)), [true, true])
        XCTAssertEqual(bar(undo: false, redo: false, .init(undo: true, redo: true), readOnly: true), [false, false])
        XCTAssertEqual(bar(undo: false, redo: true, .init(undo: true, paperRedoIsGone: true)), [true, false])
    }
}
