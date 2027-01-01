import Combine
import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.11; role B): the all-day band keeps its height from the moment a pen comes down anywhere in the window
// until 0.3 s after the last one lifted (`WritingHold`): its writable row, its lanes and the row of the old handwriting. PencilKit ends a
// line at the moment its canvas moves, so a band that grew under the paper's pen cut the line in two.

@MainActor
final class WritingHoldTests: XCTestCase {
    private var bed: SessionTestBed!
    private let sleeper = TestSleeper()
    private var hold: WritingHold!
    private var draws = 0
    private var watching: AnyCancellable?
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private var fingerWrites = false

    override func setUp() async throws {
        bed = try SessionTestBed("WritingHoldTests")
        let sleeper = sleeper
        hold = WritingHold(sleep: { await sleeper.sleep($0) })
        hold.fingerWrites = { [weak self] in self?.fingerWrites ?? false }
        fingerWrites = false
        draws = 0
        watching = hold.objectWillChange.sink { [weak self] in self?.draws += 1 }
    }

    override func tearDown() async throws {
        watching = nil
        hold = nil
        bed?.tearDown()
        bed = nil
    }

    private func down(_ id: Int, _ kind: PencilRecencyBook.Kind = .pencil) {
        hold.receive(.began(id: id, kind: kind, at: CGPoint(x: 300, y: 600), time: 1))
    }

    private func up(_ id: Int, _ kind: PencilRecencyBook.Kind = .pencil) {
        hold.receive(.ended(id: id, kind: kind, at: CGPoint(x: 340, y: 600), time: 2, cancelled: false))
    }

    /// The wait after the last pen lifted runs out.
    private func rest() async {
        await untilItWaits()
        XCTAssertEqual(sleeper.recorded.last, InkCanvasView.settleDelay)
        await sleeper.advance()
        await hold.settled()
    }

    private func untilItWaits() async {
        for _ in 0..<1_000 where sleeper.waiting == 0 { await Task.yield() }
        XCTAssertEqual(sleeper.waiting, 1)
    }

    // MARK: When

    func testAPenHoldsAndSoDoesTheMomentAfterIt() async {
        XCTAssertFalse(hold.isHeld)
        down(1)
        XCTAssertTrue(hold.isHeld)
        hold.receive(.moved(id: 1, to: CGPoint(x: 400, y: 600)))
        up(1)
        XCTAssertTrue(hold.isHeld, "PencilKit tells of the line after its End")
        await rest()
        XCTAssertFalse(hold.isHeld)
        XCTAssertEqual(draws, 0, "nothing waited: the screen is not drawn again for a line")
    }

    /// The next stroke of a letter comes down within the wait: the wait of the first ends nothing.
    func testTheNextStrokeKeepsIt() async {
        down(1)
        up(1)
        await untilItWaits()
        down(2)
        await sleeper.advance()
        await hold.settled()
        XCTAssertTrue(hold.isHeld, "the second line is under way")
        up(2)
        await rest()
        XCTAssertFalse(hold.isHeld)
    }

    /// A palm lifts while the Pencil writes; a finger counts only where it writes.
    func testWhoseTouchesCount() async {
        down(1, .finger)
        down(2, .pointer)
        XCTAssertFalse(hold.isHeld, "a finger that scrolls writes nothing")
        down(3)
        up(1, .finger)
        XCTAssertTrue(hold.isHeld)
        up(3)
        await rest()
        XCTAssertFalse(hold.isHeld)
        fingerWrites = true
        down(4, .finger)
        XCTAssertTrue(hold.isHeld, "「指でも書く」")
        fingerWrites = false
        up(4, .finger)
        await rest()
        XCTAssertFalse(hold.isHeld, "what held lets go, whatever the setting is by then")
    }

    func testAnotherWindowForgetsTheTouches() {
        down(1)
        hold.wait()
        hold.reset()
        XCTAssertFalse(hold.isHeld)
        XCTAssertEqual(draws, 1)
        up(1)
        XCTAssertFalse(hold.isHeld, "its lift never comes here, or late")
    }

    // MARK: What

    /// A line low in the band grows its row when its own pen has rested; with the pen on the paper by then, only when that one has.
    func testTheRowDoesNotGrowUnderThePapersPen() async throws {
        let session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov16), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "hold", nowMs: { BandBed.nowMs }, uptime: { 100 }, sleep: { _ in })
        let canvas = BandCanvasStandIn(model)
        model.holds = { [hold] in hold?.isHeld ?? false }
        hold.onRest = { [weak model] in model?.paperRested() }
        XCTAssertNil(model.inkBottom)

        model.penTouched()
        canvas.drawing = PKDrawing(strokes: [BandBed.pen(at: CGPoint(x: 300, y: 90))])
        model.canvasChanged(canvas.drawing, tool: .ink(InkPresets.defaultPen))
        model.penLifted()
        down(1) // on the paper, before the band's own wait is over
        await model.settled()
        XCTAssertFalse(model.isBusy)
        XCTAssertNil(model.inkBottom, "the band would grow, and the paper's line would be cut")
        // An update from iCloud meanwhile does not grow it either.
        var update = InkPage.empty(pageId: "wa-2026-11-16")
        update.add(BandBed.stroke("other", cell: CellKey(raw: "band:2026-11-20"), y: 200))
        session.applyRemote(update)
        XCTAssertEqual(canvas.drawing.strokes.count, 2, "it is shown")
        XCTAssertNil(model.inkBottom)
        up(1)
        XCTAssertNil(model.inkBottom)
        await rest()
        XCTAssertEqual(model.inkBottom, session.inkBottom)
        XCTAssertGreaterThan(try XCTUnwrap(model.inkBottom), 200)
    }

    /// An event of the same days that needs another lane waits; other days have their own count at once.
    func testTheLanesWait() async {
        let week = (0..<7).map { nov16.adding(days: $0) }, next = week.map { $0.adding(days: 7) }
        XCTAssertEqual(hold.laneCount(of: week, now: 1), 1)
        XCTAssertEqual(hold.laneCount(of: week, now: 2), 2)
        down(1)
        XCTAssertEqual(hold.laneCount(of: week, now: 2), 2)
        XCTAssertEqual(draws, 0)
        XCTAssertEqual(hold.laneCount(of: week, now: 3), 2)
        XCTAssertEqual(hold.laneCount(of: week, now: 0), 2)
        up(1)
        XCTAssertEqual(hold.laneCount(of: week, now: 3), 2, "nor in the moment after")
        await rest()
        XCTAssertEqual(draws, 1, "drawn again, once")
        XCTAssertEqual(hold.laneCount(of: week, now: 3), 3)
        down(2)
        XCTAssertEqual(hold.laneCount(of: next, now: 0), 0)
    }

    /// The row of the old handwriting: the eraser takes the last of its lines from the paper, or iCloud brings one.
    func testTheRowOfTheOldHandwritingWaits() async throws {
        let suite = "WritingHoldTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        func page(_ id: String, _ strokes: [String]) -> InkPage {
            var page = InkPage.empty(pageId: id)
            for stroke in strokes { page.add(BandBed.stroke(stroke, cell: .grid, x: 300, y: 20, t: BandRestoreTests.inTheBand)) }
            page.updatedAt = 5 + strokes.count
            return page
        }
        let book = BandRestoreBook(defaults: defaults)
        book.hold = hold
        let none = page("w-2026-11-16", []), one = page("w-2026-11-16", ["a"])
        XCTAssertEqual(book.offered(on: one, laneCount: 0).map(\.id), ["a"])
        down(1)
        XCTAssertEqual(book.offered(on: none, laneCount: 0).map(\.id), ["a"], "the row stays under the pen")
        XCTAssertEqual(book.offered(on: page("w-2026-11-23", []), laneCount: 0), [], "another page has its own row at once")
        XCTAssertEqual(book.offered(on: nil, laneCount: 0), [], "read only: none at once")
        up(1)
        await rest()
        XCTAssertEqual(draws, 1)
        XCTAssertEqual(book.offered(on: none, laneCount: 0), [])
        down(2)
        XCTAssertEqual(book.offered(on: one, laneCount: 0), [], "none comes under the pen")
        up(2)
        await rest()
        XCTAssertEqual(book.offered(on: one, laneCount: 0).map(\.id), ["a"])
        // The × is the person's own: at once.
        down(3)
        book.close(one.pageId)
        XCTAssertEqual(book.offered(on: one, laneCount: 0), [])
    }

    // MARK: On the screen

    func testTheScreensHeightsAskTheHold() throws {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        for line in [
            "pencilRecency.onChange = { [pencilRecency, writingHold] change in writingHold.receive(change) ",
            "writingHold.fingerWrites = { allowFinger && !readOnly }",
            "ink.holds = { [writingHold] in writingHold.isHeld }",
            "writingHold.onRest = { [weak ink] in ink?.paperRested() }",
            "bandRestore.hold = writingHold",
            "band.laneCount = writingHold.laneCount(of: band.days, now: band.laneCount)",
            "heldLanes: writingHold.isHeld ? band.laneCount : nil",
        ] {
            XCTAssertEqual(code.components(separatedBy: line).count - 1, 1, line)
        }
    }
}
