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

    override func tearDown() {
        (InkStays.isBlind, InkStays.hasRead, InkStays.unread) = (false, false, 0)
        super.tearDown()
    }

    /// October with the strokes a and b, laid out and past the redraw of its first zoom. The page's own lines are not looked for any more.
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
        coordinator.inkStays.stop()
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

    /// The same on a canvas some line was seen on: that one line cannot be seen, which says nothing of the canvas. The next ones are looked for and painted
    /// again, both ways, also when a line comes between the two and the looks start anew.
    func testANewLineThatCannotBeSeenSaysNothingOfACanvasThatWasRead() async {
        let rig = await october(), stays = rig.coordinator.inkStays
        InkStays.hasRead = true
        let looks = Looks(stays, Array(repeating: [false], count: 6))
        write(rig)
        await stays.done()
        XCTAssertEqual(looks.asked.count, 6)
        XCTAssertEqual(stays.repainted, 2, "both forms")
        XCTAssertFalse(InkStays.isBlind)
        XCTAssertTrue(stays.fresh.isEmpty, "left alone")
        let told = Told(rig.coordinator)
        rig.canvas.delegate = told
        looks.answers = Array(repeating: [false], count: 2) + Array(repeating: [false, false], count: 4)
        looks.during[looks.waits.count + 2] = { self.write(rig, at: CGPoint(x: 600, y: 700)) }
        write(rig, at: CGPoint(x: 500, y: 700))
        await stays.done()
        await stays.done()
        XCTAssertEqual(told.strokes, [4, 3, 4, 5, 3, 5, 0, 5], "the next line, painted again; one more; both without them first, then from the empty drawing")
        XCTAssertEqual(looks.asked.suffix(7), [1, 1, 2, 2, 2, 2, 2])
        XCTAssertTrue(stays.fresh.isEmpty, "seen")
        XCTAssertFalse(InkStays.isBlind)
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
        coordinator.inkStays.stop()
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
        coordinator.inkStays.stop()
        let canvas = container.canvasView
        canvas.contentOffset.x += (session.layout.origin(ofSlot: 1) - session.layout.origin(ofSlot: 0)) * canvas.zoomScale
        coordinator.scrollViewDidScroll(canvas)
        await turns()
        coordinator.inkStays.stop()
        return (coordinator, container, session)
    }

    /// 1.8 (r18m): the window moved (a swipe) and a tile stayed bare: the lines in view, and no others, are looked for once PencilKit has had time, and
    /// the missing one is painted again. No page has anything new. A line written later is looked for as ever, without them.
    func testTheLinesOfAWindowThatMovedAreLookedFor() async throws {
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, session) = try await movedWindow(bed)
        let looks = Looks(coordinator.inkStays, [[false, true], [false], [true]]), canvas = container.canvasView
        InkStays.hasRead = true
        _ = coordinator.shiftIfAtRest()
        XCTAssertEqual(coordinator.spanShiftCount, 1)
        let builds = coordinator.setDrawingCount, told = Told(coordinator)
        canvas.delegate = told
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.waits, [InkStays.opening, InkStays.calm, InkStays.opening])
        XCTAssertGreaterThanOrEqual(InkStays.opening + InkStays.calm, 3, "a busy machine needed 2 s")
        XCTAssertEqual(looks.asked, [2, 1, 1], "the week in view, not the one that left it, and neither the dot nor the hair")
        XCTAssertEqual(told.strokes, [0, 5], "the empty drawing, then the whole one")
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

    /// A canvas no line was ever seen on (an iOS whose picture cannot be read this way), and nothing written yet: painted twice, then no page is painted
    /// again, however many are turned. One line seen tells the canvas can be read.
    func testACanvasNothingWasEverSeenOnIsLeftAloneWhileReading() async throws {
        (InkStays.isBlind, InkStays.hasRead, InkStays.unread) = (false, false, 0)
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays
        let looks = Looks(stays, Array(repeating: [false, false], count: 12))
        _ = coordinator.shiftIfAtRest()
        await stays.done()
        XCTAssertTrue(InkStays.isBlind)
        let repainted = stays.repainted, asked = looks.asked.count
        XCTAssertEqual(repainted, 4, "two lines, twice")
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(stays.repainted, repainted, "the next page is left alone")
        XCTAssertEqual(looks.asked.count, asked)
        coordinator.detach()
        withExtendedLifetime(container) {}

        // Also when nobody stays on a page long enough for the second time.
        (InkStays.isBlind, InkStays.unread) = (false, 0)
        for page in 1...3 {
            let (coordinator, container, _) = try await movedWindow(bed)
            let looks = Looks(coordinator.inkStays, Array(repeating: [false, false], count: 12))
            looks.during[2] = { coordinator.inkStays.stop() }
            _ = coordinator.shiftIfAtRest()
            await coordinator.inkStays.done()
            XCTAssertEqual(coordinator.inkStays.repainted, page < 3 ? 2 : 0, "page \(page)")
            XCTAssertEqual(InkStays.isBlind, page == 3)
            coordinator.detach()
            withExtendedLifetime(container) {}
        }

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
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays, told = Told(coordinator)
        let looks = Looks(stays, Array(repeating: [false, false], count: 8))
        _ = coordinator.shiftIfAtRest()
        container.canvasView.delegate = told
        await stays.done()
        XCTAssertEqual(told.strokes, [0, 5, 0, 5, 0, 5], "three times")
        XCTAssertEqual(looks.waits, [2, 1, 2, 1, 4, 1, 6, 1], "a longer wait after each")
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

    // MARK: Old lines (1.9, docs/R1_9_CONTRACT.md §3.12)

    /// PencilKit still at it: as long as some of the missing lines come, and while the canvas moves, nothing is painted; then the empty drawing and the whole
    /// one, and again after a longer wait when that was lost as well. A line that came back counts no more.
    func testOldLinesArePaintedOnceNothingComesAnyMore() async throws {
        InkStays.hasRead = true
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays, told = Told(coordinator)
        let looks = Looks(stays, [[false, false], [true, false], [false], [false], [false], [true]])
        _ = coordinator.shiftIfAtRest()
        container.canvasView.delegate = told
        // Each frame of a slide or a pinch says it: one look waits, for the rest.
        for frame in 1...3 { looks.during[frame - 1] = { for _ in 0..<5 { stays.windowShown() } } }
        await stays.done()
        XCTAssertEqual(looks.waits, [2, 2, 2, 2, 1, 1, 2, 1, 4])
        XCTAssertEqual(looks.asked, [2, 2, 1, 1, 1, 1])
        XCTAssertEqual(told.strokes, [0, 5, 0, 5])
        XCTAssertEqual(stays.repainted, 2)
        XCTAssertTrue(stays.fresh.isEmpty)
        XCTAssertTrue(coordinator.ledger.journal.isEmpty, "nothing new for the pages")
        // Moved while a tile was still bare: the lines are looked for anew, and none is taken for a new one (`isBlind`).
        looks.answers = Array(repeating: [false, false], count: 7)
        stays.windowShown()
        looks.during[looks.waits.count + 1] = { stays.windowShown() }
        let asked = looks.asked.count
        await stays.done()
        await stays.done()
        XCTAssertFalse(InkStays.isBlind)
        XCTAssertEqual(looks.asked.count, asked + 8, "one, then two for each of three repaints, and the one that sees them")
        XCTAssertEqual(stays.repainted, 8)
        coordinator.detach()
    }

    /// Nothing old is looked at while a hand is on the glass, wherever: the pen may write on another canvas. A line just written is looked for all the same.
    func testOldLinesWaitForTheHandToGo() async throws {
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let (coordinator, container, _) = try await movedWindow(bed)
        let stays = coordinator.inkStays, looks = Looks(stays, [])
        var touched = true
        stays.isTouched = { _ in touched }
        _ = coordinator.shiftIfAtRest()
        looks.during[5] = { XCTAssertEqual(looks.asked, []); touched = false }
        await stays.done()
        XCTAssertFalse(touched, "it waited")
        XCTAssertEqual(looks.asked, [2])
        touched = true
        stays.arrived(["w-2026-11-16|d"])
        await stays.done()
        XCTAssertEqual(looks.asked, [2, 1])
        // A hand between the two looks: what the first missed may have come meanwhile, so it is looked for twice again.
        touched = false
        looks.answers = [[false, false], [false, false], [true, true]]
        let waits = looks.waits.count, before = looks.asked.count
        looks.during[waits + 1] = { touched = true }
        looks.during[waits + 2] = { touched = false }
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(looks.asked.count, before + 3)
        XCTAssertEqual(stays.repainted, 0, "they came")
        coordinator.detach()
        withExtendedLifetime(container) {}

        var book = PencilRecencyBook()
        XCTAssertFalse(book.isTouched)
        for kind in [PencilRecencyBook.Kind.pencil, .finger] {
            book.began(id: 1, kind: kind, at: .zero, time: 1)
            XCTAssertTrue(book.isTouched)
            book.ended(id: 1, kind: kind, at: .zero, time: 2, cancelled: false)
            XCTAssertFalse(book.isTouched)
        }
    }

    /// Two lines of each square of the view: a tile on the right or far down is found too, however many lines the first one has.
    func testLinesAllOverTheViewAreLookedFor() async {
        let month = month(10)
        var page = InkPage.empty(pageId: month.layout.pageId), n = 0
        func add(_ day: Int, _ count: Int) {
            for i in 0..<count {
                let points = (0..<3).map { InkPoint(x: 20 + CGFloat($0) * 20, y: 40 + CGFloat(i), dtMs: $0 * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571) }
                n += 1
                page.add(InkStroke(id: "s\(n)", cell: .day(DayKey(year: 2026, month: 10, day: day)), tool: .pen, color: "#1f2937", t: 1_790_000_000_000 + n, dev: "ipad-1", points: points))
            }
        }
        add(7, 80)
        add(10, 1)
        add(28, 3)
        let written = PageWrites(page), coordinator = InkCanvasView.Coordinator(parent: view(month, written)), container = InkCanvasContainerView(paperView: PaperView(content: month.paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await turns()
        coordinator.inkStays.stop()
        let looks = Looks(coordinator.inkStays, [])
        coordinator.inkStays.windowShown()
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [5], "two of the eighty, the one, and two of the three")
        coordinator.detach()
    }

    /// The paper's own lines are looked for after its first drawing, a scroll and a zoom, `opening` after the last of them.
    func testThePaperAsks() async {
        let rig = await october(), stays = rig.coordinator.inkStays
        for (name, act) in [("a scroll", { rig.coordinator.scrollViewDidScroll(rig.canvas) }), ("a zoom", { rig.coordinator.scrollViewDidZoom(rig.canvas) })] as [(String, () -> Void)] {
            let looks = Looks(stays, [])
            act()
            await stays.done()
            XCTAssertEqual(looks.waits, [InkStays.opening], name)
            XCTAssertEqual(looks.asked, [2], name)
        }
        rig.coordinator.detach()

        // The first drawing: said as soon as the canvas is laid out, so this look waits with the clock of the machine.
        let month = month(10), coordinator = InkCanvasView.Coordinator(parent: view(month, rig.written)), container = InkCanvasContainerView(paperView: PaperView(content: month.paper))
        coordinator.attach(container)
        let looks = Looks(coordinator.inkStays, [])
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await turns()
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [2])
        coordinator.detach()
    }

    /// A first redraw the pen held up comes after the lift, with the drawing's tiles made anew: its lines are looked for then. The paper and the band.
    func testARedrawThatWaitedForThePenIsLookedForToo() async throws {
        let paper = await october(), month = month(10), coordinator = InkCanvasView.Coordinator(parent: view(month, paper.written)), container = InkCanvasContainerView(paperView: PaperView(content: month.paper))
        paper.coordinator.detach()
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        coordinator.canvasViewDidBeginUsingTool(container.canvasView)
        await turns()
        XCTAssertNil(coordinator.lastFirstRedraw)
        coordinator.canvasViewDidEndUsingTool(container.canvasView)
        coordinator.endSettleWaitForTesting()
        coordinator.inkStays.stop()
        var looks = Looks(coordinator.inkStays, [])
        await turns()
        XCTAssertNotNil(coordinator.lastFirstRedraw)
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [2])
        coordinator.detach()

        let bed = try SessionTestBed("InkStaysTests"), nov9 = DayKey(year: 2026, month: 11, day: 9)
        defer { bed.tearDown() }
        var page = InkPage.empty(pageId: "wa-2026-11-09")
        page.add(BandBed.stroke("x", cell: CardPageKey.bandCell(nov9.adding(days: 3))))
        try bed.store.save(page)
        let session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "stays-tests", nowMs: { BandBed.nowMs }, uptime: { 0 }, sleep: { _ in })
        let band = AllDayInkCoordinator(model: model), box = BandInkContainer()
        band.attach(box, settings: AllDayInkCoordinator.Settings(offsetX: 0, zoom: 0.6, width: 600, contentHeight: 60, visibleHeight: 60, maxDepth: 400,
                                                                 tool: pen, allowFinger: false, readOnly: false, doubleTap: true))
        box.frame = CGRect(x: 0, y: 0, width: 600, height: 60)
        band.canvasViewDidBeginUsingTool(box.canvas)
        box.layoutIfNeeded()
        await turns()
        band.inkStays.stop()
        looks = Looks(band.inkStays, [])
        await band.inkStays.done()
        XCTAssertEqual(looks.asked, [], "not yet")
        band.canvasViewDidEndUsingTool(box.canvas)
        await turns()
        await band.inkStays.done()
        XCTAssertEqual(looks.asked, [1])
        band.detach()
    }

    /// The band's canvas: its first drawing, another week's, another zoom, and a place the paper moved it to: the lines in view are looked for after each, and
    /// what is bare is painted again from the empty drawing, in one step; no page changes, and no line is erased. Not under an event the screen holds.
    func testTheBandsOldLines() async throws {
        InkStays.hasRead = true
        let bed = try SessionTestBed("InkStaysTests")
        defer { bed.tearDown() }
        let nov9 = DayKey(year: 2026, month: 11, day: 9)
        for (id, day) in [("wa-2026-11-09", nov9), ("wa-2026-11-16", nov9.adding(days: 7))] {
            var page = InkPage.empty(pageId: id)
            page.add(BandBed.stroke(id + "-1", cell: CardPageKey.bandCell(day)))
            page.add(BandBed.stroke(id + "-2", cell: CardPageKey.bandCell(day.adding(days: 3))))
            try bed.store.save(page)
        }
        let session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "stays-tests", nowMs: { BandBed.nowMs }, uptime: { 0 }, sleep: { _ in })
        let coordinator = AllDayInkCoordinator(model: model), container = BandInkContainer(), canvas = container.canvas, stays = coordinator.inkStays
        var settings = AllDayInkCoordinator.Settings(offsetX: 0, zoom: 0.6, width: 600, contentHeight: 60, visibleHeight: 60, maxDepth: 400,
                                                     tool: pen, allowFinger: false, readOnly: false, doubleTap: true)
        var looks = Looks(stays, [[false, false], [false, false]])
        coordinator.attach(container, settings: settings)
        container.frame = CGRect(x: 0, y: 0, width: 600, height: 60)
        container.layoutIfNeeded()
        await turns()
        await stays.done()
        XCTAssertEqual(looks.asked, [2, 2, 2], "the first drawing")
        XCTAssertEqual(stays.repainted, 2)

        for name in ["another week", "another zoom", "another place"] {
            looks = Looks(stays, [[false, false], [false, false]])
            let told = Told(coordinator)
            switch name {
            case "another week": session.show(BandInkWindow(bands: [(band: BandBed.week(nov9.adding(days: 7)), origin: 0)]))
            case "another zoom": settings.zoom = 0.7; coordinator.update(settings)
            default: settings.offsetX = 10; coordinator.update(settings)
            }
            canvas.delegate = told
            let version = session.version, before = stays.repainted
            canvas.undoManager?.registerUndo(withTarget: canvas) { _ in }
            await stays.done()
            canvas.delegate = coordinator
            XCTAssertEqual(looks.waits, [InkStays.opening, InkStays.calm, InkStays.opening], name)
            XCTAssertEqual(told.strokes, [0, 2], name)
            XCTAssertEqual(stays.repainted, before + 2, name)
            XCTAssertEqual(session.version, version, "no page changed")
            XCTAssertNotEqual(canvas.undoManager?.canUndo, true, "PencilKit has no step of its own")
        }
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(session.page("wa-2026-11-16")?.liveStrokeCount, 2, "the canvas and the ledger agree on every line")

        // The same settings once more move nothing, and ask for nothing.
        looks = Looks(stays, [])
        coordinator.update(settings)
        await stays.done()
        XCTAssertEqual(looks.waits, [])

        // A finger slides the band up and down.
        coordinator.scrollViewDidScroll(canvas)
        await stays.done()
        XCTAssertEqual(looks.asked, [2])

        // Nothing is looked at under the pen and the settle wait, or while the screen holds an event.
        looks = Looks(stays, [[false, false], [false, false]])
        var holds = true
        model.holdsEvent = { holds }
        stays.windowShown()
        looks.during[4] = { XCTAssertEqual(looks.asked, [], "the event is held"); holds = false; coordinator.canvasViewDidBeginUsingTool(canvas) }
        looks.during[8] = { XCTAssertEqual(looks.asked, [], "the pen is down"); coordinator.canvasViewDidEndUsingTool(canvas) }
        let before = stays.repainted
        await stays.done()
        XCTAssertEqual(stays.repainted, before + 2, "after them")
        coordinator.detach()
        stays.windowShown()
        XCTAssertEqual(session.page("wa-2026-11-16")?.liveStrokeCount, 2)
        XCTAssertTrue(try screenCode().contains("ink.holdsEvent = { [eventDrag] in eventDrag.holdForEvent }"))
    }

    private func screenCode() throws -> String {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// A card's margin: the same after its first drawing, a page from another device, and another size of the card.
    func testTheMarginsOldLines() async throws {
        InkStays.hasRead = true
        let bed = try CardMarginBed("InkStaysTests")
        defer { bed.tearDown() }
        let mar2 = DayKey(year: 2027, month: 3, day: 2), id = CardPageKey.dayCard(mar2)
        var page = InkPage.empty(pageId: id)
        page.add(CardMarginBed.stroke("m-1", cell: CardPageKey.dayNoteCell), at: 1_789_000_000_000)
        try bed.store.save(page)
        let model = bed.model(.day(mar2)), coordinator = CardMarginCoordinator(model: model), canvas = PKCanvasView(frame: CGRect(x: 0, y: 0, width: 720, height: 210)), stays = coordinator.inkStays
        var settings = CardMarginCoordinator.Settings(scale: 0.72, height: 210, maxHeightLu: 900, tool: pen, allowFinger: false, readOnly: false)
        for (name, lines) in [("the first drawing", 1), ("another device's", 2), ("another size", 2)] {
            let looks = Looks(stays, Array(repeating: Array(repeating: false, count: lines), count: 2)), before = stays.repainted, told = Told(coordinator)
            switch name {
            case "the first drawing": coordinator.attach(canvas, settings: settings)
            case "another device's":
                page.add(CardMarginBed.stroke("m-2", cell: CardPageKey.dayNoteCell, x: 600, y: 150), at: 1_789_000_000_001)
                _ = model.session.applyRemote(page)
                model.refreshFromSession()
            default: settings.scale = 0.9; coordinator.update(settings: settings, page: model.session.page)
            }
            let updatedAt = model.session.page.updatedAt
            canvas.delegate = told
            await stays.done()
            canvas.delegate = coordinator
            XCTAssertEqual(looks.asked, [lines, lines, lines], name)
            XCTAssertEqual(told.strokes, [0, lines], name)
            XCTAssertEqual(stays.repainted, before + lines, name)
            XCTAssertEqual(model.session.page.updatedAt, updatedAt, "the page is not written again")
        }
        coordinator.canvasViewDrawingDidChange(canvas)
        XCTAssertEqual(model.session.page.liveStrokeCount, 2)
        coordinator.detach()
    }

    /// The margin's drawing is set while the canvas has no size: it goes on again, the empty one first, one turn after the first layout in a window.
    /// Once; the page is not written again; not under the pen. What is on the screen is looked at after it.
    func testTheMarginGoesOnAgainOnceItHasItsSize() async throws {
        InkStays.hasRead = true
        let bed = try CardMarginBed("InkStaysTests")
        defer { bed.tearDown() }
        let mar2 = DayKey(year: 2027, month: 3, day: 2)
        var page = InkPage.empty(pageId: CardPageKey.dayCard(mar2))
        page.add(CardMarginBed.stroke("m-1", cell: CardPageKey.dayNoteCell, x: 800), at: 1_789_000_000_000)
        try bed.store.save(page)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 720, height: 210))
        for pen in [false, true] {
            let model = bed.model(.day(mar2)), coordinator = CardMarginCoordinator(model: model), canvas = MarginCanvasView(frame: .zero), told = Told(coordinator)
            func layout() { canvas.setNeedsLayout(); canvas.layoutIfNeeded() }
            coordinator.attach(canvas, settings: CardMarginCoordinator.Settings(scale: 0.72, height: 210, maxHeightLu: 900, tool: self.pen, allowFinger: false, readOnly: false))
            let updatedAt = model.session.page.updatedAt
            coordinator.inkStays.stop()
            let looks = Looks(coordinator.inkStays, [[true]])
            canvas.delegate = told
            layout()
            await turns()
            window.addSubview(canvas)
            layout()
            await turns()
            XCTAssertEqual(told.strokes, [], "no size yet")
            canvas.frame = window.bounds
            layout()
            XCTAssertEqual(told.strokes, [], "not inside the layout")
            if pen { coordinator.canvasViewDidBeginUsingTool(canvas) }
            await turns()
            XCTAssertEqual(told.strokes, pen ? [] : [0, 1])
            canvas.frame.size.height = 190
            layout()
            await turns()
            XCTAssertEqual(told.strokes, pen ? [] : [0, 1], "once")
            await coordinator.inkStays.done()
            XCTAssertEqual(looks.asked, pen ? [] : [1])
            XCTAssertEqual(model.session.page.liveStrokeCount, 1)
            XCTAssertEqual(model.session.page.updatedAt, updatedAt, "the page is not written again")
            coordinator.detach()
            canvas.removeFromSuperview()
        }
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
        coordinator.inkStays.stop()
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
        coordinator.inkStays.stop()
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

    /// The thin pen's level line is one pixel of the screen's three to a point: in a picture of one pixel a point it can fall between two. It is there
    /// all the same, and a line that is not there is still missing.
    func testALineOfOnePixelOfTheScreenIsSeen() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 400)), canvas = PKCanvasView(frame: window.bounds)
        window.addSubview(canvas)
        defer { canvas.removeFromSuperview() }
        canvas.traitOverrides.displayScale = 3
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.updateTraitsIfNeeded()
        XCTAssertEqual(canvas.traitCollection.displayScale, 3)
        func line(_ y: CGFloat) -> PKStroke {
            let points = (0...10).map { PKStrokePoint(location: CGPoint(x: 50 + CGFloat($0) * 10, y: y), timeOffset: Double($0) * 0.01, size: CGSize(width: 2.67, height: 2.67), opacity: 1, force: 1, azimuth: 0, altitude: 1.5) }
            return PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: points, creationDate: Date()), transform: .identity, mask: nil)
        }
        // A tile as PencilKit's: a picture of three pixels a point, with level lines of one pixel at each of the three places within a point.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        let rows = (0..<3).map { 100 + CGFloat($0) * 40 + CGFloat($0) / 3 }
        let picture = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 400), format: format).image { context in
            for y in rows { context.fill(CGRect(x: 45, y: y, width: 110, height: 1 / 3.0)) }
        }
        let tile = FineTile()
        tile.frame = canvas.bounds
        tile.contentsScale = 3
        tile.contents = picture.cgImage
        canvas.layer.addSublayer(tile)
        defer { tile.removeFromSuperlayer() }
        XCTAssertEqual(InkStays.painted(rows.map(line) + [line(300)], on: canvas), [true, true, true, false])
        XCTAssertEqual(InkStays.painted(rows.map { line($0 + 0.8) }, on: canvas), [true, true, true], "within a point of the place")
    }

    /// Every part of the view is asked about, not only the busiest: seven days of a month's row with three lines each are two of each day.
    func testEachDayOfARowIsLookedFor() async {
        let month = month(10)
        var page = InkPage.empty(pageId: month.layout.pageId), n = 0
        for day in 11...17 {
            for i in 0..<3 {
                let points = (0..<3).map { InkPoint(x: 20 + CGFloat($0) * 20, y: 40 + CGFloat(i), dtMs: $0 * 10, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.571) }
                n += 1
                page.add(InkStroke(id: "s\(n)", cell: .day(DayKey(year: 2026, month: 10, day: day)), tool: .pen, color: "#1f2937", t: 1_790_000_000_000 + n, dev: "ipad-1", points: points))
            }
        }
        let written = PageWrites(page), coordinator = InkCanvasView.Coordinator(parent: view(month, written)), container = InkCanvasContainerView(paperView: PaperView(content: month.paper))
        coordinator.attach(container)
        container.frame = CGRect(x: 0, y: 0, width: 1024, height: 1180)
        container.layoutSubviews()
        await turns()
        coordinator.inkStays.stop()
        let looks = Looks(coordinator.inkStays, [])
        coordinator.inkStays.windowShown()
        await coordinator.inkStays.done()
        XCTAssertEqual(looks.asked, [14])
        coordinator.detach()
    }

    /// A hand that stays on the glass until the looks are over: the page is looked at again once something is shown anew.
    func testAfterTheLooksAreOverTheNextDrawingIsLookedFor() async {
        let rig = await october()
        let stays = rig.coordinator.inkStays, looks = Looks(stays, [])
        var isTouched = true
        stays.isTouched = { _ in isTouched }
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(looks.waits.count, InkStays.looks)
        XCTAssertEqual(looks.asked, [])
        isTouched = false
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(looks.asked, [2], "a and b")
        rig.coordinator.detach()
    }

    /// Nothing is looked at, and nothing painted, while the app is away: its tiles may be gone, and none are made there.
    func testNothingIsLookedAtWhileTheAppIsAway() async {
        let rig = await october()
        let stays = rig.coordinator.inkStays, looks = Looks(stays, [[false, false], [false, false]])
        var isAway = true
        stays.isAway = { isAway }
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(looks.waits.count, InkStays.looks)
        XCTAssertEqual(looks.asked, [])
        XCTAssertEqual(stays.repainted, 0)
        isAway = false
        stays.windowShown()
        await stays.done()
        XCTAssertEqual(stays.repainted, 2)
        rig.coordinator.detach()
    }

    /// PencilKit's tile loses such a line in a smaller picture now and then, this one always.
    private final class FineTile: CALayer {
        override func render(in context: CGContext) {
            if abs(context.ctm.a) >= 3 { super.render(in: context) }
        }
    }

    private final class Zoomed: NSObject, PKCanvasViewDelegate {
        func viewForZooming(in scrollView: UIScrollView) -> UIView? { scrollView.subviews.first }
    }
}
