@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md, F6): `InkStays`: a line just written that PencilKit left without a picture is painted again. That PencilKit
// leaves it out is not visible to XCTest (`InkStaysUITests` looks at the screen), so the canvas's picture is stood in for
// here, and the tests hold when the canvas is looked at, what is set (the drawing without the line, then the whole one, in one step), and
// that nothing else changes: no step of ↶, no page written again, no line lost, nothing under the pen. The picture itself is read
// from a canvas whose tiles are stood in for. The canvases are built as `InkFirstDrawingTests`, `AllDayInkCanvasTests` and
// `CardMarginCanvasTests` build them. Not frozen.

/// The waits and the picture of an `InkStays`, stood in for: every wait is over at once, each look takes the next answer.
@MainActor
private final class Looks {
    var answers: [[Bool?]]
    private(set) var asked: [Int] = []
    private(set) var waits: [TimeInterval] = []
    var now: TimeInterval = 100
    var live = false
    /// Run in the wait before the look (the first is 0).
    var during: [Int: @MainActor () -> Void] = [:]

    init(_ stays: InkStays, _ answers: [[Bool?]]) {
        self.answers = answers
        stays.uptime = { [weak self] in self?.now ?? 0 }
        stays.sleep = { [weak self] seconds in
            guard let self else { return }
            let turn = self.waits.count
            self.waits.append(seconds)
            await Task.yield()
            self.now += seconds
            self.during[turn]?()
        }
        stays.live = { [weak self] _ in self?.live ?? false }
        stays.painted = { [weak self] strokes, _ in
            guard let self else { return strokes.map { _ in nil } }
            self.asked.append(strokes.count)
            return self.answers.isEmpty ? strokes.map { _ in true } : self.answers.removeFirst()
        }
    }
}

@MainActor
final class InkStaysTests: XCTestCase {
    private let now = DayKey(year: 2026, month: 10, day: 7).startOfDay().addingTimeInterval(10 * 3600)
    private let pen = CanvasTool.ink(InkPresets.defaultPen)

    private final class PageWrites: @unchecked Sendable {
        private(set) var page: InkPage
        private(set) var pages: [InkPage] = []

        init(_ page: InkPage) { self.page = page }

        var binding: Binding<InkPage> {
            Binding(get: { self.page }, set: { page in
                self.page = page
                self.pages.append(page)
            })
        }
    }

    @MainActor
    private struct Rig {
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        let written: PageWrites
        var canvas: PKCanvasView { container.canvasView }
        var shownIds: [String?] { canvas.drawing.strokes.map { coordinator.ledger.id(of: $0) } }
    }

    private func month(_ number: Int) -> (layout: MonthPageLayout, paper: PaperContent) {
        let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: number), events: [], inkBottoms: [:], now: now))
        return (layout, .month(MonthPaperContent(layout: layout, labels: layout.dateLabels, bars: layout.allDayBars, chips: layout.timedChips, holidayNames: [:])))
    }

    private func view(_ month: (layout: MonthPageLayout, paper: PaperContent), _ written: PageWrites, tool: CanvasTool? = nil, undo: Int = 0) -> InkCanvasView {
        InkCanvasView(layout: month.layout, paper: month.paper, tool: tool ?? pen, allowFinger: false, page: written.binding,
                      initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: undo, redoTrigger: 0)
    }

    /// October with the strokes a and b, laid out and past the redraw of its first zoom.
    private func october() async -> Rig {
        let month = month(10)
        var page = InkPage.empty(pageId: month.layout.pageId)
        for (i, id) in ["a", "b"].enumerated() {
            let points = (0..<3).map { InkPoint(x: 20 + CGFloat($0) * 30, y: 40 + CGFloat(i) * 30, dtMs: $0 * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571) }
            page.add(InkStroke(id: id, cell: .day(DayKey(year: 2026, month: 10, day: 7)), tool: .pen, color: "#1f2937", t: 1_790_000_000_000 + i, dev: "ipad-1", points: points))
        }
        let written = PageWrites(page)
        let coordinator = InkCanvasView.Coordinator(parent: view(month, written))
        let container = InkCanvasContainerView(paperView: PaperView(content: month.paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await turns()
        XCTAssertNotNil(coordinator.lastFirstRedraw)
        return Rig(coordinator: coordinator, container: container, written: written)
    }

    private func stroke(at origin: CGPoint) -> PKStroke {
        let points = (0..<5).map { i in
            PKStrokePoint(location: CGPoint(x: origin.x + CGFloat(i) * 3, y: origin.y + CGFloat(i)), timeOffset: TimeInterval(i) * 0.01,
                          size: CGSize(width: 3.5, height: 3.5), opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()), transform: .identity, mask: nil)
    }

    private func turns(_ n: Int = 24) async { for _ in 0..<n { await Task.yield() } }

    /// PencilKit's Begin and End, then (when `told`) the change with the new stroke, and the end of the settle wait.
    private func write(_ rig: Rig, at origin: CGPoint = CGPoint(x: 300, y: 600), told: Bool = true, settled: Bool = true) {
        rig.coordinator.canvasViewDidBeginUsingTool(rig.canvas)
        rig.coordinator.canvasViewDidEndUsingTool(rig.canvas)
        if told { tell(rig, at: origin) }
        if settled { rig.coordinator.endSettleWaitForTesting() }
    }

    private func tell(_ rig: Rig, at origin: CGPoint) {
        rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes + [stroke(at: origin)])
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
    }

    /// The strokes the canvas held at each assignment of the app's own (PencilKit tells of each at once; the coordinator skips them).
    private final class Told: NSObject, PKCanvasViewDelegate {
        let next: PKCanvasViewDelegate
        var strokes: [Int] = []
        init(_ next: PKCanvasViewDelegate) { self.next = next }
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            strokes.append(canvasView.drawing.strokes.count)
            next.canvasViewDrawingDidChange?(canvasView)
        }
    }

    // MARK: The paper

    /// The fault: the line is the ledger's, the canvas's drawing has it, the picture has not, twice. The drawing without it, then the whole
    /// one, in one step. The line and the others stay as they were, the page was written once (by the stroke), and ↶ has one step.
    func testALineThatIsNotOnTheScreenIsPaintedAgain() async {
        let rig = await october()
        let window = UIWindow(frame: rig.container.frame)
        window.addSubview(rig.container)
        defer { rig.container.removeFromSuperview() }
        let looks = Looks(rig.coordinator.inkStays, [[false], [false]])
        write(rig)
        rig.canvas.undoManager?.registerUndo(withTarget: rig.canvas) { _ in }
        XCTAssertEqual(rig.canvas.undoManager?.canUndo, true)
        let told = Told(rig.coordinator)
        rig.canvas.delegate = told
        let builds = rig.coordinator.setDrawingCount, ids = rig.coordinator.ledger.page.liveStrokeIds.sorted()
        XCTAssertEqual(ids.count, 3)
        XCTAssertEqual(rig.written.pages.count, 1)
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.waits, [InkStays.pause, InkStays.again, InkStays.pause], "a pause, a second look, and one after the repaint")
        XCTAssertEqual(looks.asked, [1, 1, 1], "only the new line is looked for")
        XCTAssertEqual(told.strokes, [2, 3], "the drawing without the line, then the whole one")
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds + 1)
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 1)
        XCTAssertEqual(rig.shownIds.compactMap { $0 }.sorted(), ids, "every stroke shown is the ledger's")
        XCTAssertEqual(rig.coordinator.ledger.page.liveStrokeIds.sorted(), ids)
        XCTAssertTrue(rig.coordinator.ledger.page.deleted.isEmpty, "nothing erased")
        XCTAssertEqual(rig.written.pages.count, 1, "the page is not written again")
        XCTAssertEqual(rig.canvas.undoManager?.canUndo, false, "PencilKit has no step of its own")
        // The canvas and the ledger still agree on every line: a change after it adds only its own.
        tell(rig, at: CGPoint(x: 500, y: 700))
        XCTAssertEqual(rig.coordinator.ledger.page.liveStrokeCount, 4)
        XCTAssertTrue(rig.coordinator.ledger.page.deleted.isEmpty)
        // One step of ↶ a line: the repaint is none.
        rig.coordinator.update(from: view(month(10), rig.written, undo: 1))
        XCTAssertEqual(rig.coordinator.ledger.page.liveStrokeIds.sorted(), ids)
        rig.coordinator.detach()
    }

    /// A page that opened bare: the line does not come with the first form, so the empty drawing goes first; the rest is as above.
    func testAPageThatStaysBareIsPaintedFromTheEmptyDrawing() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[false], [false], [false], [false], [true]])
        write(rig)
        let told = Told(rig.coordinator), ids = rig.coordinator.ledger.page.liveStrokeIds.sorted()
        rig.canvas.delegate = told
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(told.strokes, [2, 3, 0, 3])
        XCTAssertEqual(looks.waits, [InkStays.pause, InkStays.again, InkStays.pause, InkStays.again, InkStays.pause])
        XCTAssertEqual(rig.shownIds.compactMap { $0 }.sorted(), ids)
        XCTAssertTrue(rig.coordinator.ledger.page.deleted.isEmpty)
        XCTAssertEqual(rig.written.pages.count, 1)
        XCTAssertFalse(InkStays.isBlind)
        rig.coordinator.detach()
    }

    /// Neither form helps: the picture cannot be read here. No line is looked for any more, on any canvas.
    func testAPictureThatCannotBeReadIsLeftAlone() async {
        defer { InkStays.isBlind = false }
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, Array(repeating: [false], count: 6))
        write(rig)
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked.count, 6)
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 2)
        XCTAssertTrue(InkStays.isBlind)
        XCTAssertTrue(rig.coordinator.inkStays.fresh.isEmpty)
        let builds = rig.coordinator.setDrawingCount
        looks.answers = [[false], [false]]
        write(rig, at: CGPoint(x: 500, y: 700))
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked.count, 6)
        XCTAssertEqual(rig.coordinator.setDrawingCount, builds)
        rig.coordinator.detach()
    }

    /// A line that is there (every normal one), one out of view, and one whose tile came between the two looks: nothing is set.
    func testALineOnTheScreenIsLeftAlone() async {
        for (answers, asked) in [([[true]], 1), ([[nil]], 1), ([[false], [true]], 2), ([[false], [nil]], 2)] as [([[Bool?]], Int)] {
            let rig = await october()
            let looks = Looks(rig.coordinator.inkStays, answers)
            write(rig)
            let builds = rig.coordinator.setDrawingCount
            await rig.coordinator.inkStays.done()
            XCTAssertEqual(looks.asked.count, asked, "\(answers)")
            XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "\(answers)")
            XCTAssertEqual(rig.coordinator.inkStays.repainted, 0)
            XCTAssertTrue(rig.coordinator.inkStays.fresh.isEmpty, "done with")
            rig.coordinator.detach()
        }
    }

    /// Two lines in one pause, one of them missing: one look for both, and only the missing one goes and comes back.
    func testOneLookForTheLinesOfAPause() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[true, false], [false]])
        write(rig)
        write(rig, at: CGPoint(x: 500, y: 700))
        let told = Told(rig.coordinator)
        rig.canvas.delegate = told
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [2, 1, 1])
        XCTAssertEqual(told.strokes, [3, 4])
        rig.coordinator.detach()
    }

    /// Nothing is looked at or set while a pen is down, in the settle wait, or while a stroke is on its way (its End came, its change has
    /// not); then the line is painted again. An End that left no stroke is waited for `flight` seconds at most.
    func testItWaitsForThePenAndForAStrokeOnItsWay() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[false], [false]])
        write(rig)
        let builds = rig.coordinator.setDrawingCount
        rig.coordinator.canvasViewDidBeginUsingTool(rig.canvas)
        looks.during[1] = { XCTAssertEqual(looks.asked, [], "not under the pen"); rig.coordinator.canvasViewDidEndUsingTool(rig.canvas) }
        looks.during[3] = { XCTAssertEqual(looks.asked, [], "not in the settle wait"); rig.coordinator.endSettleWaitForTesting() }
        looks.during[5] = {
            XCTAssertEqual(looks.asked, [], "not before the stroke has come")
            XCTAssertEqual(rig.coordinator.setDrawingCount, builds)
        }
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 1, "the touch left no stroke")
        XCTAssertGreaterThan(looks.now - 100, InkStays.flight)
        rig.coordinator.detach()
    }

    /// 1.9: a stroke is on its way from its End until it is told, the newest End first; a scroll's touch ends without one, and stays the oldest.
    func testTheStrokesOnTheirWay() async {
        let rig = await october(), stays = rig.coordinator.inkStays
        var now: TimeInterval = 100
        stays.uptime = { now }
        XCTAssertFalse(stays.isWaiting(since: 0))
        stays.lifted() // a scroll's touch: no stroke comes
        now = 101
        for _ in 0..<2 { stays.lifted() }
        XCTAssertTrue(stays.isWaiting(since: 101))
        XCTAssertFalse(stays.isWaiting(since: 101.1))
        stays.arrived(["a"])
        XCTAssertTrue(stays.isWaiting(since: 101))
        stays.arrived(["b"])
        XCTAssertFalse(stays.isWaiting(since: 101), "both are here")
        XCTAssertTrue(stays.isWaiting(since: 100), "and what is left is the scroll's")
        // A canvas whose picture cannot be read tells of its strokes all the same.
        InkStays.isBlind = true
        defer { InkStays.isBlind = false }
        stays.lifted()
        stays.arrived(["c"])
        XCTAssertFalse(stays.isWaiting(since: 101))
        stays.stop()
    }

    /// 1.9: another device's stroke waits for the end of the settle wait; it does not set the drawing before PencilKit has told of the stroke
    /// whose live picture still shows, for that one would go with the old drawing. Without that picture nothing comes: it lands as before.
    func testNoDrawingIsSetBeforeAStrokeOnItsWayIsTold() async throws {
        for live in [true, false] {
            let rig = await october(), stays = rig.coordinator.inkStays
            stays.uptime = { 100 }
            stays.live = { _ in live }
            write(rig, told: false, settled: false)
            var page = rig.written.page
            page.add(InkStroke(id: "theirs", cell: .day(DayKey(year: 2026, month: 10, day: 8)), tool: .pen, color: "#1f2937", t: 1_790_000_000_100, dev: "ipad-2", points: page.strokes["a"]!.points))
            let builds = rig.coordinator.setDrawingCount
            rig.coordinator.update(from: view(month(10), PageWrites(page)))
            XCTAssertEqual(rig.coordinator.setDrawingCount, builds, "the settle wait")
            for _ in 0..<(live ? 12 : 200) where rig.coordinator.setDrawingCount == builds { try await Task.sleep(for: .milliseconds(50)) }
            XCTAssertEqual(rig.coordinator.setDrawingCount, live ? builds : builds + 1, "live \(live)")
            if live {
                tell(rig, at: CGPoint(x: 300, y: 600))
                for _ in 0..<200 where rig.coordinator.setDrawingCount == builds { try await Task.sleep(for: .milliseconds(50)) }
                XCTAssertEqual(rig.coordinator.setDrawingCount, builds + 1)
                XCTAssertEqual(rig.canvas.drawing.strokes.count, 4, "both are there")
            }
            rig.coordinator.detach()
        }
    }

    /// How long that is: until the stroke is told, `PencilRecency.inkWait` at most, and not at all when nothing is on its way.
    func testHowLongAStrokeOnItsWayIsWaitedFor() async {
        let rig = await october(), stays = rig.coordinator.inkStays
        for (comes, shows, waits) in [(9, 9, 1.5), (0.2, 9, 0.2), (9, 0.2, 0.2), (0, 9, 0), (9, 0, 0)] as [(TimeInterval, TimeInterval, TimeInterval)] {
            var now: TimeInterval = 100
            stays.uptime = { now }
            stays.live = { _ in now - 100 < shows - 0.001 }
            stays.stop()
            stays.lifted()
            stays.sleep = { now += $0; if now - 100 >= comes - 0.001 { stays.arrived(["c"]) } }
            if comes == 0 { stays.arrived(["c"]) }
            await stays.strokeOnItsWay()
            XCTAssertEqual(now - 100, waits, accuracy: 0.06, "comes after \(comes) s, shows for \(shows) s")
        }
        stays.stop()
    }

    /// The eraser lifted and PencilKit has not told what it took (1.7 waits for that until `EraserWayRecorder.lateness` after the settle
    /// wait): nothing is looked at or painted meanwhile, or the erased lines would come back.
    func testItWaitsAsLongAsALateEraseMayCome() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[false], [false]])
        write(rig)
        let builds = rig.coordinator.setDrawingCount
        var stillWaiting = false
        looks.during[0] = { self.write(rig, told: false) }
        looks.during[17] = {
            stillWaiting = true
            XCTAssertGreaterThan(looks.now - 100, InkStays.pause + 2.5, "2.5 s after the lift")
            XCTAssertEqual(looks.asked, [], "the erase may still come")
            XCTAssertEqual(rig.coordinator.setDrawingCount, builds)
        }
        await rig.coordinator.inkStays.done()
        XCTAssertTrue(stillWaiting, "it was not over before")
        XCTAssertGreaterThan(looks.now - 100, InkStays.pause + InkCanvasView.settleDelay + EraserWayRecorder.lateness)
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 1, "then the line is painted")
        rig.coordinator.detach()
    }

    /// The settle wait after a stroke that has come: nothing is looked at before its end.
    func testItWaitsForTheSettleWait() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[true]])
        write(rig, settled: false)
        looks.during[3] = { XCTAssertEqual(looks.asked, []); rig.coordinator.endSettleWaitForTesting() }
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.waits.count, 4)
        XCTAssertEqual(looks.asked, [1])
        rig.coordinator.detach()
    }

    /// PencilKit's live picture is still up (the marker's, while the marker is the tool): the line is looked for when it is gone.
    func testItWaitsForPencilKitsLivePictureToGo() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[false], [false]])
        looks.live = true
        write(rig)
        looks.during[6] = { XCTAssertEqual(looks.asked, []); looks.live = false }
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [1, 1, 1])
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 1)
        // It never goes: the looks end, and the next line's take this one along.
        looks.live = true
        looks.answers = [[true, false], [false]]
        write(rig, at: CGPoint(x: 500, y: 700))
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(rig.coordinator.inkStays.fresh.count, 1)
        XCTAssertEqual(looks.waits.suffix(InkStays.looks), [InkStays.pause] + Array(repeating: InkStays.again, count: InkStays.quick - 1)
                       + Array(repeating: InkStays.slow, count: InkStays.looks - InkStays.quick), "a minute, and seldom after the first seconds")
        looks.live = false
        write(rig, at: CGPoint(x: 500, y: 800))
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [1, 1, 1, 2, 1, 1])
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 2)
        rig.coordinator.detach()
    }

    /// The live picture is a Metal layer under layers that are all shown.
    func testTheLivePictureIsAMetalLayerThatIsShown() {
        let canvas = CALayer(), container = CALayer()
        canvas.addSublayer(container)
        container.addSublayer(CALayer())
        XCTAssertFalse(InkStays.showsLivePicture(canvas), "the tiles alone")
        container.addSublayer(CAMetalLayer())
        XCTAssertTrue(InkStays.showsLivePicture(canvas))
        container.isHidden = true
        XCTAssertFalse(InkStays.showsLivePicture(canvas))
    }

    /// A line the canvas holds and has not told of is never set over: nothing is set, and its own change starts the looks anew.
    func testALineNotToldOfYetIsNotSetOver() async {
        let rig = await october()
        let looks = Looks(rig.coordinator.inkStays, [[false], [false], [false, false], [false, false]])
        write(rig)
        looks.during[1] = {
            rig.canvas.delegate = nil
            rig.canvas.drawing = PKDrawing(strokes: rig.canvas.drawing.strokes + [self.stroke(at: CGPoint(x: 500, y: 700))])
            rig.canvas.delegate = rig.coordinator
        }
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(rig.canvas.drawing.strokes.count, 4, "still there")
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 0)
        rig.coordinator.canvasViewDrawingDidChange(rig.canvas)
        await rig.coordinator.inkStays.done()
        XCTAssertEqual(rig.coordinator.inkStays.repainted, 2)
        XCTAssertEqual(rig.coordinator.ledger.page.liveStrokeCount, 4)
        XCTAssertTrue(rig.coordinator.ledger.page.deleted.isEmpty)
        rig.coordinator.detach()
    }

    /// A line taken away before the look (↶) is not looked for; a page that came in its place, an event hold and a detach set nothing.
    func testALineOrACanvasThatIsGone() async {
        let undone = await october()
        var looks = Looks(undone.coordinator.inkStays, [[false], [false]])
        write(undone)
        undone.coordinator.update(from: view(month(10), undone.written, undo: 1))
        var builds = undone.coordinator.setDrawingCount
        await undone.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [])
        XCTAssertEqual(undone.coordinator.setDrawingCount, builds)

        write(undone)
        let other = PageWrites(InkPage.empty(pageId: month(11).layout.pageId))
        undone.coordinator.update(from: view(month(11), other))
        await undone.coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [])
        XCTAssertTrue(undone.canvas.drawing.strokes.isEmpty)
        XCTAssertTrue(other.pages.isEmpty)
        undone.coordinator.detach()

        let held = await october()
        looks = Looks(held.coordinator.inkStays, [[false], [false]])
        write(held)
        held.coordinator.parent.holdForEvent = true
        builds = held.coordinator.setDrawingCount
        looks.during[3] = {
            XCTAssertEqual(looks.asked, [], "nothing lands while the screen holds an event")
            XCTAssertEqual(held.coordinator.setDrawingCount, builds)
            held.coordinator.parent.holdForEvent = false
        }
        await held.coordinator.inkStays.done()
        XCTAssertEqual(held.coordinator.inkStays.repainted, 1, "after the hold")
        XCTAssertEqual(looks.waits.count, 6, "the two looks after it, and one after the repaint")

        write(held, at: CGPoint(x: 500, y: 700))
        builds = held.coordinator.setDrawingCount
        looks.answers = [[false], [false]]
        held.coordinator.detach()
        await held.coordinator.inkStays.done()
        XCTAssertEqual(held.coordinator.setDrawingCount, builds, "nothing after the detach")
        XCTAssertEqual(looks.waits.last, InkStays.pause, "and no further wait")
        XCTAssertTrue(held.coordinator.inkStays.fresh.isEmpty)
    }

    /// The joined window: the same step, and nothing of it reaches the pages (no delta).
    func testTheJoinedWindow() async throws {
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        var stored = InkPage.empty(pageId: "w-2026-11-16")
        stored.add(bed.stroke("d", cell: .grid, x: 300, y: 400, t: 1_790_000_001_000))
        try bed.store.save(stored)
        let session = bed.session(.week, focus: DayKey(year: 2026, month: 11, day: 16))
        await session.prefetch()
        let focus = try XCTUnwrap(session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)] as? WeekPageLayout)
        let sleeper = TestSleeper()
        let view = InkCanvasView(layout: session.layout, paper: .week(WeekPaperContent(layout: focus)), tool: pen, allowFinger: false,
                                 page: .constant(InkPage(pageId: session.layout.pageId)), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                                 undoTrigger: 0, redoTrigger: 0, span: session, sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? .distantPast })
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        await turns()
        let looks = Looks(coordinator.inkStays, [[false], [false]]), canvas = container.canvasView
        coordinator.canvasViewDidBeginUsingTool(canvas)
        coordinator.canvasViewDidEndUsingTool(canvas)
        let zoom = canvas.zoomScale
        canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [stroke(at: CGPoint(x: (canvas.contentOffset.x + 300) / zoom, y: 500))])
        coordinator.canvasViewDrawingDidChange(canvas)
        coordinator.endSettleWaitForTesting()
        let builds = coordinator.setDrawingCount
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [1, 1, 1])
        XCTAssertEqual(coordinator.setDrawingCount, builds + 1)
        XCTAssertEqual(coordinator.inkStays.repainted, 1)
        XCTAssertEqual(canvas.drawing.strokes.count, 2)
        XCTAssertFalse(canvas.drawing.strokes.map { coordinator.ledger.id(of: $0) }.contains(nil))
        XCTAssertTrue(coordinator.ledger.page.deleted.isEmpty)
        XCTAssertTrue(coordinator.ledger.journal.isEmpty, "nothing new for the pages")
        XCTAssertTrue(session.inbox.deltas.isEmpty, "the stroke's own is taken, and none came after it")
        coordinator.detach()
        await sleeper.advance()
    }

    /// The weeks of November joined, a line on the 16th's (d), two on the 23rd's (e, f) with a dot (g) and a hair (h); the paper moved a week on and
    /// stopped, and the window with it: its drawing was set, and the 23rd's week is in the middle.
    private func movedWindow(_ bed: SessionTestBed) async throws -> (coordinator: InkCanvasView.Coordinator, container: InkCanvasContainerView, session: SpanSession) {
        for (id, lines) in [("w-2026-11-16", ["d"]), ("w-2026-11-23", ["e", "f", "g", "h"])] {
            var stored = InkPage.empty(pageId: id)
            for (i, line) in lines.enumerated() {
                let points = (0..<4).map { InkPoint(x: 300 + CGFloat($0) * (line == "g" ? 1 : 20), y: 400 + CGFloat(i) * 100, dtMs: $0 * 8, sizeW: line == "h" ? 0.8 : 3.5,
                                                    sizeH: line == "h" ? 0.8 : 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2) }
                stored.add(InkStroke(id: line, cell: .grid, tool: .pen, color: "#1f2937", t: 1_790_000_001_000, dev: "ipad-1", points: points))
            }
            try bed.store.save(stored)
        }
        let session = bed.session(.week, focus: DayKey(year: 2026, month: 11, day: 16))
        await session.prefetch()
        let focus = try XCTUnwrap(session.layout.pages[min(max(0, session.focusSlot), session.layout.pages.count - 1)] as? WeekPageLayout)
        let view = InkCanvasView(layout: session.layout, paper: .week(WeekPaperContent(layout: focus)), tool: pen, allowFinger: false,
                                 page: .constant(InkPage(pageId: session.layout.pageId)), initialScrollY: 0, onTap: { _, _ in }, onInkBoundsChanged: {},
                                 undoTrigger: 0, redoTrigger: 0, span: session)
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 834, height: 955)
        container.layoutSubviews()
        await turns()
        let canvas = container.canvasView
        canvas.contentOffset.x += (session.layout.origin(ofSlot: 1) - session.layout.origin(ofSlot: 0)) * canvas.zoomScale
        coordinator.scrollViewDidScroll(canvas)
        await turns()
        return (coordinator, container, session)
    }

    /// 1.8 (r18m): the window moved (a swipe) and a tile stayed bare: the lines in view, and no others, are looked for once PencilKit has had time, and
    /// the missing one is painted again. No page has anything new. A line written later is looked for as ever, without them.
    func testTheLinesOfAWindowThatMovedAreLookedFor() async throws {
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, session) = try await movedWindow(bed)
        let looks = Looks(coordinator.inkStays, [[false, true], [false], [true]]), canvas = container.canvasView
        _ = coordinator.shiftIfAtRest()
        XCTAssertEqual(coordinator.spanShiftCount, 1)
        let builds = coordinator.setDrawingCount, told = Told(coordinator)
        canvas.delegate = told
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.waits, [InkStays.opening, InkStays.again, InkStays.pause])
        XCTAssertGreaterThanOrEqual(InkStays.opening, 3, "a busy machine needed 2 s")
        XCTAssertEqual(looks.asked, [2, 1, 1], "the week in view, not the one that left it, and neither the dot nor the hair")
        XCTAssertEqual(told.strokes, [4, 5], "the drawing without the line, then the whole one")
        XCTAssertEqual(coordinator.setDrawingCount, builds + 1)
        XCTAssertFalse(canvas.drawing.strokes.map { coordinator.ledger.id(of: $0) }.contains(nil))
        XCTAssertTrue(coordinator.ledger.page.deleted.isEmpty)
        XCTAssertTrue(coordinator.ledger.journal.isEmpty, "nothing new for the pages")
        XCTAssertTrue(session.inbox.deltas.isEmpty)
        coordinator.inkStays.arrived(["w-2026-11-16|d"])
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.waits.suffix(1), [InkStays.pause])
        XCTAssertEqual(looks.asked, [2, 1, 1, 1])
        coordinator.detach()
    }

    /// A canvas no line was ever seen on (an iOS whose picture cannot be read this way), and nothing written yet: both forms once, then no page is painted
    /// again, however many are turned. One line seen tells the canvas can be read.
    func testACanvasNothingWasEverSeenOnIsLeftAloneWhileReading() async throws {
        (InkStays.isBlind, InkStays.hasRead) = (false, false)
        defer { (InkStays.isBlind, InkStays.hasRead) = (false, false) }
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays
        let looks = Looks(stays, Array(repeating: [false, false], count: 12))
        _ = coordinator.shiftIfAtRest()
        await stays.done()
        XCTAssertTrue(InkStays.isBlind)
        let repainted = stays.repainted, asked = looks.asked.count
        XCTAssertGreaterThan(repainted, 0)
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(stays.repainted, repainted, "the next page is left alone")
        XCTAssertEqual(looks.asked.count, asked)
        coordinator.detach()
        withExtendedLifetime(container) {}

        InkStays.isBlind = false
        let other = try await movedWindow(bed)
        let seen = Looks(other.coordinator.inkStays, [[true, true]])
        _ = other.coordinator.shiftIfAtRest()
        await other.coordinator.inkStays.done()
        XCTAssertEqual(seen.asked.count, 1)
        XCTAssertTrue(InkStays.hasRead)
        XCTAssertFalse(InkStays.isBlind)
        other.coordinator.detach()
        withExtendedLifetime(other.container) {}
    }

    /// An old line no form brings to the picture is left alone from then on, and the new ones are still looked for. A line written before the look goes
    /// first, at its own time. Nothing is looked at while the app is away, nor after the detach.
    func testAnOldLineThatCannotBeSeenSaysNothingOfTheCanvas() async throws {
        InkStays.hasRead = true
        defer { (InkStays.isBlind, InkStays.hasRead) = (false, false) }
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays, told = Told(coordinator)
        let looks = Looks(stays, Array(repeating: [false, false], count: 6))
        _ = coordinator.shiftIfAtRest()
        container.canvasView.delegate = told
        await stays.done()
        XCTAssertEqual(told.strokes, [3, 5, 0, 5], "both forms")
        XCTAssertFalse(InkStays.isBlind)
        XCTAssertTrue(stays.fresh.isEmpty)

        looks.answers = [[true]]
        let first = looks.asked.count, waits = looks.waits.count, shown = looks.now
        stays.arrived(["w-2026-11-16|d"])
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(Array(looks.asked[first...]), [1], "the written line, then none: e and f are not looked for again")
        XCTAssertEqual(Array(looks.waits[waits...].prefix(2)), [InkStays.pause, InkStays.pause], "the written line's own time (its first look gave way)")
        XCTAssertEqual(looks.waits.count, waits + 3)
        XCTAssertGreaterThanOrEqual(looks.now - shown, InkStays.opening, "then the window's")

        let asked = looks.asked.count, start = looks.waits.count
        var away = true
        stays.isAway = { away }
        looks.answers = [[true]]
        looks.during[start + 4] = { XCTAssertEqual(looks.asked.count, asked, "the app is away"); away = false }
        stays.arrived(["w-2026-11-16|d"])
        await stays.done()
        XCTAssertEqual(looks.asked.count, asked + 1)
        stays.windowShown()
        coordinator.detach()
        await stays.done()
        XCTAssertEqual(looks.asked.count, asked + 1, "the canvas is gone")
    }

    // MARK: The band and the margin

    /// The band's and the margin's canvas (`write`: a stroke with its Begin, End and change): nothing is looked at under the pen, nor while
    /// a stroke may be on its way; after `leave` (the detach) nothing is waited for.
    private func holdsOff(_ delegate: PKCanvasViewDelegate, _ canvas: PKCanvasView, _ stays: InkStays, write: () -> Void, leave: () -> Void) async {
        let looks = Looks(stays, [[true]])
        write()
        delegate.canvasViewDidBeginUsingTool?(canvas)
        looks.during[6] = { XCTAssertEqual(looks.asked, [], "not under the pen"); delegate.canvasViewDidEndUsingTool?(canvas) }
        looks.during[14] = { XCTAssertEqual(looks.asked, [], "not before the stroke has come") }
        await stays.done()
        XCTAssertEqual(looks.asked, [1])
        XCTAssertGreaterThan(looks.now - 100, InkStays.pause + InkStays.again * 6 + InkStays.flight)
        let last = Looks(stays, [[false], [false]])
        write()
        leave()
        await stays.done()
        XCTAssertEqual(last.waits, [InkStays.pause], "the canvas is gone: no further wait")
        XCTAssertEqual(last.asked, [])
        XCTAssertTrue(stays.fresh.isEmpty)
    }

    func testTheBand() async throws {
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let nov9 = DayKey(year: 2026, month: 11, day: 9)
        let session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "stays-tests", nowMs: { BandBed.nowMs }, uptime: { 0 }, sleep: { _ in })
        let coordinator = AllDayInkCoordinator(model: model), container = BandInkContainer(), canvas = container.canvas
        coordinator.attach(container, settings: AllDayInkCoordinator.Settings(offsetX: 0, zoom: 0.6, width: 840, contentHeight: 60, visibleHeight: 60, maxDepth: 400,
                                                                             tool: pen, allowFinger: false, readOnly: false, doubleTap: true))
        container.frame = CGRect(x: 0, y: 0, width: 840, height: 60)
        container.layoutIfNeeded()
        await turns()
        for (answers, repainted) in [([[true]], 0), ([[false], [false]], 1)] as [([[Bool?]], Int)] {
            let looks = Looks(coordinator.inkStays, answers), before = canvas.drawing.strokes.count
            coordinator.canvasViewDidBeginUsingTool(canvas)
            coordinator.canvasViewDidEndUsingTool(canvas)
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: 300, y: 20 + CGFloat(before) * 10), second: Double(before))])
            coordinator.canvasViewDrawingDidChange(canvas)
            await model.settled()
            let version = session.version, told = Told(coordinator)
            canvas.delegate = told
            await coordinator.inkStays.done()
            canvas.delegate = coordinator
            XCTAssertEqual(looks.asked.count, answers.count + repainted)
            XCTAssertEqual(told.strokes, repainted == 0 ? [] : [before, before + 1], "the drawing without the line, then the whole one")
            XCTAssertEqual(coordinator.inkStays.repainted, repainted)
            XCTAssertEqual(canvas.drawing.strokes.count, before + 1)
            XCTAssertEqual(session.page("wa-2026-11-09")?.liveStrokeCount, before + 1)
            XCTAssertEqual(session.version, version, "no page changed")
        }
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(session.page("wa-2026-11-09")?.liveStrokeCount, 2, "the canvas and the ledger agree on every line")
        await holdsOff(coordinator, canvas, coordinator.inkStays, write: {
            coordinator.canvasViewDidBeginUsingTool(canvas)
            coordinator.canvasViewDidEndUsingTool(canvas)
            let k = canvas.drawing.strokes.count
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: 500, y: 20 + CGFloat(k) * 10), second: Double(k))])
            coordinator.canvasViewDrawingDidChange(canvas)
        }, leave: { coordinator.detach() })
        XCTAssertNil(model.onTaken)
    }

    func testTheMargin() async throws {
        let bed = try CardMarginBed("InkStaysTests")
        defer { bed.tearDown() }
        let model = bed.model(.day(DayKey(year: 2027, month: 3, day: 2)))
        var notes = 0
        model.onUndoNote = { _ in notes += 1 }
        let coordinator = CardMarginCoordinator(model: model), canvas = PKCanvasView(frame: CGRect(x: 0, y: 0, width: 720, height: 210))
        coordinator.attach(canvas, settings: CardMarginCoordinator.Settings(scale: 0.72, height: 210, maxHeightLu: 900, tool: pen, allowFinger: false, readOnly: false))
        for (answers, repainted) in [([[true]], 0), ([[false], [false]], 1)] as [([[Bool?]], Int)] {
            let looks = Looks(coordinator.inkStays, answers), before = canvas.drawing.strokes.count
            coordinator.canvasViewDidBeginUsingTool(canvas)
            coordinator.canvasViewDidEndUsingTool(canvas)
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [CardMarginBed.pen(at: CGPoint(x: 300, y: 80 + CGFloat(before) * 30), second: Double(before))])
            coordinator.canvasViewDrawingDidChange(canvas)
            let updatedAt = model.session.page.updatedAt, told = Told(coordinator)
            canvas.delegate = told
            await coordinator.inkStays.done()
            canvas.delegate = coordinator
            XCTAssertEqual(looks.asked.count, answers.count + repainted)
            XCTAssertEqual(told.strokes, repainted == 0 ? [] : [before, before + 1], "the drawing without the line, then the whole one")
            XCTAssertEqual(coordinator.inkStays.repainted, repainted)
            XCTAssertEqual(canvas.drawing.strokes.count, before + 1)
            XCTAssertEqual(model.session.page.liveStrokeCount, before + 1)
            XCTAssertEqual(model.session.page.updatedAt, updatedAt, "the page is not written again")
        }
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(model.session.page.liveStrokeCount, 2)
        XCTAssertEqual(notes, 2, "one step of ↶ a line")
        await holdsOff(coordinator, canvas, coordinator.inkStays, write: {
            coordinator.canvasViewDidBeginUsingTool(canvas)
            coordinator.canvasViewDidEndUsingTool(canvas)
            let k = canvas.drawing.strokes.count
            canvas.drawing = PKDrawing(strokes: canvas.drawing.strokes + [CardMarginBed.pen(at: CGPoint(x: 500, y: 60 + CGFloat(k) * 20), second: Double(k))])
            coordinator.canvasViewDrawingDidChange(canvas)
        }, leave: { coordinator.detach() })
        XCTAssertNil(model.onTaken)
    }

    // MARK: The picture

    /// The canvas's picture, its tiles stood in for (a layer with ink where a tile would have it): a line on it is there; one on a part
    /// without a picture is not, also when only a part of it is missing; out of view nothing is said. Any colour, however pale, is
    /// ink. The places are read at the canvas's zoom and scroll.
    func testThePictureOfTheCanvas() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 400)), canvas = PKCanvasView(frame: window.bounds)
        window.addSubview(canvas)
        defer { canvas.removeFromSuperview() }
        let pick = Zoomed()
        canvas.delegate = pick
        canvas.minimumZoomScale = 0.5
        canvas.maximumZoomScale = 0.5
        canvas.zoomScale = 0.5
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.contentSize = CGSize(width: 1000, height: 1000)
        canvas.contentOffset = CGPoint(x: 200, y: 100)
        XCTAssertEqual(canvas.zoomScale, 0.5)
        func line(_ x0: CGFloat, _ x1: CGFloat, _ y: CGFloat, _ w: CGFloat = 4) -> PKStroke {
            let points = (0...10).map { i in
                PKStrokePoint(location: CGPoint(x: x0 + (x1 - x0) * CGFloat(i) / 10, y: y), timeOffset: Double(i) * 0.01, size: CGSize(width: w, height: w), opacity: 1, force: 1, azimuth: 0, altitude: 1.5)
            }
            return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()), transform: .identity, mask: nil)
        }
        // 500...700 x 400 lu is 250...350 x 200 pt of the content, 50...150 x 100 on the screen.
        let here = line(500, 700, 400), dot = line(600, 600, 600), away = line(20, 200, 40), hair = line(500, 700, 400, 1.6), web = line(500, 700, 400, WebInkWidth.thinnest), thin = line(500, 700, 400, 2.67)
        func painted(_ rects: [CGRect], _ colour: UIColor = .black) -> [Bool?] {
            let tiles = CALayer()
            tiles.frame = CGRect(x: 0, y: 0, width: 1000, height: 1000)
            for rect in rects {
                let ink = CALayer()
                ink.frame = rect
                ink.backgroundColor = colour.cgColor
                tiles.addSublayer(ink)
            }
            canvas.layer.addSublayer(tiles)
            defer { tiles.removeFromSuperlayer() }
            return InkStays.painted([here, dot, away], on: canvas)
        }
        XCTAssertEqual(painted([]), [false, false, nil])
        XCTAssertEqual(InkStays.painted([hair, web, thin], on: canvas), [nil, nil, false], "PencilKit draws no line that thin, or hardly: it is not missing")
        XCTAssertEqual(painted([CGRect(x: 248, y: 199, width: 104, height: 2)]), [true, false, nil])
        XCTAssertEqual(painted([CGRect(x: 299, y: 299, width: 2, height: 2)]), [false, true, nil])
        XCTAssertEqual(painted([CGRect(x: 248, y: 199, width: 52, height: 2)]), [false, false, nil], "the right half has no picture")
        XCTAssertEqual(painted([CGRect(x: 248, y: 199, width: 40, height: 2), CGRect(x: 300, y: 199, width: 52, height: 2)]), [true, false, nil], "a gap of a place is no fault")
        XCTAssertEqual(painted([CGRect(x: 248, y: 199, width: 104, height: 2)], .white), [true, false, nil])
        XCTAssertEqual(painted([CGRect(x: 248, y: 199, width: 104, height: 2)], UIColor.yellow.withAlphaComponent(0.1)), [true, false, nil])
        canvas.contentOffset = CGPoint(x: 600, y: 600)
        XCTAssertEqual(painted([]), [nil, nil, nil])
        canvas.removeFromSuperview()
        XCTAssertEqual(painted([]), [nil, nil, nil], "off the screen")
    }

    private final class Zoomed: NSObject, PKCanvasViewDelegate {
        func viewForZooming(in scrollView: UIScrollView) -> UIView? { scrollView.subviews.first }
    }
}
