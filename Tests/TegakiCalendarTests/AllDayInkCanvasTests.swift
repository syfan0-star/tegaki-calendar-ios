import InkModel
import Layout
import PencilKit
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.11, 0r-28〜0r-30; role B): the band as it is drawn and touched: its heights with the writable row, its
// PDF, and its canvas (`AllDayInkCoordinator` with a real `PKCanvasView` in a window: its place on the paper, what a pen, a finger, the
// eraser and the lasso do, what it hands over when it goes).

// MARK: - The heights

final class BandInkFrameTests: XCTestCase {
    private func frame(_ kind: PageKind = .week, lanes: Int, zoom: CGFloat = 0.6, laneZoom: CGFloat? = nil, page: CGFloat = 900, ink: CGFloat? = nil) -> BandInkFrame {
        BandInkFrame(kind: kind, laneCount: lanes, zoom: zoom, laneZoom: laneZoom, pageHeight: page, inkBottom: ink)
    }

    func testWithoutAnEventTheWritableRowShows() {
        let f = frame(lanes: 0)
        XCTAssertGreaterThanOrEqual(f.visibleHeight, 48)
        XCTAssertEqual(f.visibleHeight, f.contentHeight)
        XCTAssertFalse(f.scrollsInside)
        XCTAssertGreaterThanOrEqual(frame(.day, lanes: 0).visibleHeight, 48)
    }

    func testTheRowIsBelowTheLanesAndGrowsWithTheInk() {
        let today = AllDayBandMetrics.metrics(kind: .week, laneCount: 2, zoom: 0.6, pageHeight: 900)
        let f = frame(lanes: 2)
        XCTAssertEqual(f.lanes.lane, today.lane, "the bars are today's")
        XCTAssertGreaterThanOrEqual(f.visibleHeight, today.contentHeight + 48)
        let grown = frame(lanes: 2, ink: (f.contentHeight + 5) / 0.6)
        XCTAssertGreaterThan(grown.visibleHeight, f.visibleHeight)
        XCTAssertGreaterThanOrEqual(grown.contentHeight, f.contentHeight + 5 + 12 - 0.01)
    }

    /// The 35 % cap stays; past it, and for lines below the row's most, the band scrolls inside itself to every line.
    func testEveryLineCanBeScrolledTo() {
        for zoom in [CGFloat(0.5), 1, 3] {
            for ink in [CGFloat(10), 200, 900] {
                let f = frame(lanes: 3, zoom: zoom, page: 700, ink: ink)
                XCTAssertLessThanOrEqual(f.visibleHeight, 700 * 0.35 + 0.5)
                XCTAssertGreaterThanOrEqual(f.contentHeight, ink * zoom + 12 - 0.01, "zoom \(zoom), ink \(ink)")
                let end = f.scrolled(100_000)
                XCTAssertEqual(end.scrollY, max(0, f.contentHeight - f.visibleHeight))
                XCTAssertGreaterThanOrEqual(end.scrollY + end.visibleHeight, ink * zoom)
            }
        }
        XCTAssertEqual(frame(lanes: 0).scrolled(-5).scrollY, 0)
        XCTAssertEqual(frame(lanes: 0).scrolled(.nan).scrollY, 0)
    }

    /// While a pinch runs the heights are those of the frozen zoom.
    func testAPinchDoesNotChangeTheRowsHeight() {
        XCTAssertEqual(frame(lanes: 2, zoom: 0.6).visibleHeight, frame(lanes: 2, zoom: 0.9, laneZoom: 0.6).visibleHeight)
    }

    /// At the overview the paper's zoom goes with the height the band leaves it (`height` lu of paper on what is left): wherever the
    /// lowest line is, the row and the zoom come to rest. By the row's rule alone some depths have none: the row is too low at the
    /// larger zoom and taller than needed at the smaller one, and the band jumps between them for ever.
    func testTheRowComesToRestAtTheOverview() {
        // An iPhone's and an iPad's area under the header (pt), the overview's paper (lu), the old handwriting's row.
        for (area, paper, lanes, under) in [(565, 1_920, 1, 32), (565, 1_920, 3, 32), (565, 2_400, 1, 0), (1_146, 1_920, 1, 32), (1_146, 2_400, 4, 0)] as [(CGFloat, CGFloat, Int, CGFloat)] {
            func rest(_ depth: CGFloat, remembers: Bool) -> (settled: Bool, row: CGFloat, zoom: CGFloat) {
                var before: CGFloat?, zoom = (area - under - 73) / paper, last: CGFloat = -1
                for _ in 0..<40 {
                    let f = BandInkFrame(kind: .week, laneCount: lanes, zoom: zoom, laneZoom: nil, pageHeight: area, inkBottom: depth,
                                         before: remembers ? before : nil, under: under)
                    before = f.row
                    if f.visibleHeight == last { return (true, f.row, zoom) }
                    last = f.visibleHeight
                    zoom = (area - under - f.visibleHeight) / paper
                }
                return (false, before ?? 0, zoom)
            }
            var jumps = 0
            for step in 0..<900 {
                let depth = CGFloat(step)
                let settled = rest(depth, remembers: true)
                XCTAssertTrue(settled.settled, "a line at \(depth) lu, \(area) pt, \(lanes) lanes")
                let need = BandInkLayout.metrics(kind: .week, laneCount: lanes, zoom: settled.zoom, pageHeight: area, inkBottomLu: depth).writable
                XCTAssertGreaterThanOrEqual(settled.row, need, "the line has its margin")
                XCTAssertLessThanOrEqual(settled.row, need + 24, "at most one step more")
                if !rest(depth, remembers: false).settled { jumps += 1 }
            }
            XCTAssertGreaterThan(jumps, 0, "the rule alone jumps somewhere: this test can see it")
        }
    }

    /// The memory keeps nothing that is not needed: with the lines gone, or higher up, the row is low again at once.
    func testTheRowGetsLowerWhenTheLinesGo() {
        func row(_ ink: CGFloat?, before: CGFloat?) -> CGFloat {
            BandInkFrame(kind: .week, laneCount: 1, zoom: 0.24, laneZoom: nil, pageHeight: 565, inkBottom: ink, before: before, under: 0).row
        }
        XCTAssertEqual(row(nil, before: 96), 48)
        XCTAssertEqual(row(100, before: 192), 48)
        XCTAssertLessThanOrEqual(row(500, before: 192), row(500, before: nil) + 24, "from three steps too tall")
        XCTAssertEqual(row(500, before: 48), row(500, before: nil), "growing is not held back")
    }

    func testTodaysBandHasNoInkFrame() {
        let view = AllDayBandView(band: .empty(kind: .week, days: (0..<7).map { DayKey(year: 2026, month: 11, day: 16).adding(days: $0) }),
                                  viewport: PaperViewport(offsetX: 0, zoom: 0.6, width: 840), pageHeight: 900, onBarTap: { _ in }, onColumnTap: { _ in },
                                  onColumnDoubleTap: { _ in })
        XCTAssertNil(view.ink)
        XCTAssertEqual(view.inkFrame(inkBottom: nil), BandInkFrame(kind: .week, laneCount: 0, zoom: 0.6, laneZoom: nil, pageHeight: 900, inkBottom: nil))
    }
}

// MARK: - The PDF

@MainActor
final class BandInkPDFTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 11, day: 16)
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func week(_ events: [LayoutEvent] = []) -> PaperContent {
        .week(WeekPaperContent(layout: WeekLayoutEngine.layout(WeekLayoutInput(focus: monday, events: events, inkBottoms: [:], now: now))))
    }

    private func band(y: CGFloat) -> InkPage {
        var page = InkPage.empty(pageId: "wa-2026-11-16")
        let points = (0..<40).map { i in
            InkPoint(x: 20 + CGFloat(i) * 3, y: y, dtMs: i * 8, sizeW: 8, sizeH: 8, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.4)
        }
        page.add(InkStroke(id: "line", cell: CardPageKey.bandCell(monday.adding(days: 2)), tool: .pen, color: "#dc2626", t: 1_789_000_000_000, points: points))
        return page
    }

    private struct Bitmap: Equatable {
        var bytes: [UInt8]
        var width: Int
        var height: Int

        func red(_ x: CGFloat, _ y: CGFloat) -> Bool {
            let i = (Int(y) * width + Int(x)) * 4
            return bytes[i] > 150 && bytes[i + 1] < 120 && bytes[i + 2] < 120
        }
    }

    private func bitmap(_ data: Data) throws -> Bitmap {
        let document = try XCTUnwrap(CGPDFDocument(try XCTUnwrap(CGDataProvider(data: data as CFData))))
        let page = try XCTUnwrap(document.page(at: 1))
        let box = page.getBoxRect(.mediaBox)
        let width = Int(box.width.rounded(.up)), height = Int(box.height.rounded(.up))
        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            ctx.drawPDFPage(page)
        }
        return Bitmap(bytes: bytes, width: width, height: height)
    }

    /// Without handwriting in the band nothing changes: the heights and every pixel are 1.7's.
    func testNoLineInTheBandIsTodaysPDF() throws {
        let paper = week()
        let page = InkPage.empty(pageId: "w-2026-11-16")
        let empty = InkPage.empty(pageId: "wa-2026-11-16")
        XCTAssertEqual(PDFPageRenderer.headingHeight(paper, band: empty), PDFPageRenderer.headingHeight(paper))
        XCTAssertEqual(PDFPageRenderer.pageSize(paper, page: page, band: empty), PDFPageRenderer.pageSize(paper, page: page))
        XCTAssertEqual(try bitmap(PDFPageRenderer.render(paper, page: page, title: "t", band: empty)), try bitmap(PDFPageRenderer.render(paper, page: page, title: "t")))
    }

    /// The line is over the band, at its column and depth; the paper below it only moves down by the band's height.
    func testTheBandsLineIsAtItsPlace() throws {
        let paper = week()
        let page = InkPage.empty(pageId: "w-2026-11-16")
        let inked = band(y: 30)
        let height = PDFPageRenderer.bandHeight(paper, band: inked)
        XCTAssertEqual(PDFPageRenderer.bandHeight(paper), 0)
        XCTAssertEqual(height, 34 + PDFPageRenderer.bandPad, accuracy: 0.01)
        XCTAssertEqual(PDFPageRenderer.pageSize(paper, page: page, band: inked).height, PDFPageRenderer.pageSize(paper, page: page).height + height, accuracy: 0.01)
        let bits = try bitmap(PDFPageRenderer.render(paper, page: page, title: "t", band: inked))
        let x = PaperSpec.weekGutter + 2 * PaperSpec.weekColumnWidth + 80
        XCTAssertTrue(bits.red(x, 76 + 30), "x from the column's left edge, y from the band's top")
        XCTAssertFalse(bits.red(x - PaperSpec.weekColumnWidth, 76 + 30))
        XCTAssertFalse(bits.red(x, 76 + 10))
        XCTAssertFalse(bits.red(x, 76 + height + 30), "not on the paper")
        let plain = try bitmap(PDFPageRenderer.render(paper, page: page, title: "t"))
        let shift = Int(height.rounded())
        guard abs(height - CGFloat(shift)) < 0.01 else { return }
        let from = 90, rows = 400
        XCTAssertEqual(Array(bits.bytes[((from + shift) * bits.width * 4)..<((from + shift + rows) * bits.width * 4)]),
                       Array(plain.bytes[(from * plain.width * 4)..<((from + rows) * plain.width * 4)]), "the paper is the same, flat")
    }

    /// The same door as the page's: a page with a window name is refused, nothing half drawn is shared.
    func testABandPageWithAWindowNameIsRefused() {
        var bad = InkPage.empty(pageId: "span~band")
        bad.add(BandBed.stroke("wa-2026-11-16|x", cell: CellKey(raw: "wa-2026-11-16|band:2026-11-18")))
        let saved = TransferGuard.onRefused
        defer { TransferGuard.onRefused = saved }
        var refused: [String] = []
        TransferGuard.onRefused = { refused.append($0) }
        XCTAssertTrue(PDFPageRenderer.render(week(), page: InkPage.empty(pageId: "w-2026-11-16"), title: "t", band: bad).isEmpty)
        XCTAssertEqual(refused.count, 1)
    }
}

// MARK: - The canvas (a simulator: a `PKCanvasView` needs an app)

@MainActor
final class AllDayInkCanvasTests: XCTestCase {
    private var bed: SessionTestBed!
    private var session: BandInkSession!
    private var model: BandInkModel!
    private var coordinator: AllDayInkCoordinator!
    private var container: BandInkContainer!
    private var window: UIWindow!
    private var time: TimeInterval = 100
    private var tapped: [DayKey] = []
    private var doubled: [DayKey] = []
    private var scrolled: [CGFloat] = []
    private let nov9 = DayKey(year: 2026, month: 11, day: 9)
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)

    override func setUp() async throws {
        bed = try SessionTestBed("AllDayInkCanvasTests")
        time = 100
        tapped = []
        doubled = []
        scrolled = []
        session = BandInkSession(sync: bed.engine, sleep: { _ in try? await Task.sleep(for: .seconds(3600)) }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(nov9), origin: 0), (band: BandBed.week(nov16), origin: PaperSpec.weekWidth)]))
        model = BandInkModel(session: session, deviceId: "canvas-tests", nowMs: { BandBed.nowMs }, uptime: { [weak self] in self?.time ?? 0 }, sleep: { _ in })
        coordinator = AllDayInkCoordinator(model: model)
        coordinator.onColumnTap = { [weak self] in self?.tapped.append($0) }
        coordinator.onColumnDoubleTap = { [weak self] in self?.doubled.append($0) }
        coordinator.onScroll = { [weak self] in self?.scrolled.append($0) }
        container = BandInkContainer()
    }

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
        coordinator = nil
        model = nil
        session = nil
        bed?.tearDown()
        bed = nil
    }

    private func settings(x: CGFloat = 0, zoom: CGFloat = 0.6, content: CGFloat = 60, visible: CGFloat = 60, tool: CanvasTool = .ink(InkPresets.defaultPen),
                          finger: Bool = false, readOnly: Bool = false) -> AllDayInkCoordinator.Settings {
        AllDayInkCoordinator.Settings(offsetX: x, zoom: zoom, width: 840, contentHeight: content, visibleHeight: visible, maxDepth: 400, tool: tool,
                                      allowFinger: finger, readOnly: readOnly, doubleTap: true)
    }

    private func start(_ s: AllDayInkCoordinator.Settings) {
        coordinator.attach(container, settings: s)
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 840, height: 600))
        let root = UIViewController()
        window.rootViewController = root
        root.view.addSubview(container)
        container.frame = CGRect(x: 0, y: 0, width: 840, height: s.visibleHeight)
        window.isHidden = false
        container.layoutIfNeeded()
    }

    /// PencilKit's line: the canvas's drawing with one more stroke, told by its delegate.
    private func write(at point: CGPoint, second: TimeInterval = 0, count: Int = 5) {
        container.canvas.drawing = PKDrawing(strokes: container.canvas.drawing.strokes + [BandBed.pen(at: point, second: second, count: count)])
        coordinator.canvasViewDrawingDidChange(container.canvas)
    }

    private func live(_ id: String) -> Int { session.page(id)?.liveStrokeCount ?? -1 }

    /// Nothing of the system blurs the band under its canvas, and the status bar's tap is the paper's.
    func testTheBandIsSeenThroughItsCanvas() {
        start(settings())
        XCTAssertFalse(container.canvas.scrollsToTop)
        guard #available(iOS 26.0, *) else { return }
        let canvas = container.canvas
        XCTAssertEqual([canvas.topEdgeEffect, canvas.bottomEdgeEffect, canvas.leftEdgeEffect, canvas.rightEdgeEffect].map(\.isHidden), [true, true, true, true])
    }

    // MARK: The place

    /// x and zoom are the paper's: the canvas's lu lie under the paper's lu, at the first layout, zoomed in and while centred.
    func testTheCanvasFollowsThePaper() {
        start(settings(x: 300, zoom: 0.6))
        let canvas = container.canvas
        XCTAssertEqual(canvas.zoomScale, 0.6, accuracy: 0.0001)
        XCTAssertEqual(canvas.contentOffset.x, 300, accuracy: 0.01)
        XCTAssertEqual(canvas.contentSize.width, 2 * PaperSpec.weekWidth * 0.6, accuracy: 0.5)
        coordinator.update(settings(x: 1_250.5, zoom: 1.75))
        XCTAssertEqual(canvas.zoomScale, 1.75, accuracy: 0.0001)
        XCTAssertEqual(canvas.contentOffset.x, 1_250.5, accuracy: 0.5)
        coordinator.update(settings(x: -120, zoom: 0.2))
        XCTAssertEqual(canvas.contentOffset.x, -120, accuracy: 0.5, "a centred page")
        XCTAssertFalse(canvas.isScrollEnabled, "nothing to scroll inside")
    }

    /// A finger moves the band only up and down inside itself; the x stays the paper's.
    func testTheBandScrollsOnlyUpAndDown() async {
        start(settings(x: 200, content: 300, visible: 100))
        let canvas = container.canvas
        XCTAssertTrue(canvas.isScrollEnabled)
        canvas.contentOffset = CGPoint(x: 260, y: 40)
        XCTAssertEqual(canvas.contentOffset.x, 200, accuracy: 0.01)
        XCTAssertEqual(canvas.contentOffset.y, 40, accuracy: 0.01)
        XCTAssertEqual(scrolled.last, 40)
        coordinator.update(settings(x: 210, content: 300, visible: 100))
        XCTAssertEqual(canvas.contentOffset.y, 40, accuracy: 0.01, "the paper's move keeps the band's own y")
        coordinator.update(settings(x: 210, content: 100, visible: 100))
        XCTAssertEqual(canvas.contentOffset.y, 0, accuracy: 0.01)
    }

    /// Under a pen the canvas stays where it is; the paper's place comes when the pen has left.
    func testThePlaceWaitsForThePen() async {
        start(settings(x: 100))
        coordinator.canvasViewDidBeginUsingTool(container.canvas)
        coordinator.update(settings(x: 160))
        XCTAssertEqual(container.canvas.contentOffset.x, 100, accuracy: 0.01)
        coordinator.canvasViewDidEndUsingTool(container.canvas)
        await model.settled()
        XCTAssertEqual(container.canvas.contentOffset.x, 160, accuracy: 0.01)
    }

    // MARK: Writing

    func testALineIsHandedOverAndSurvivesTheCanvas() {
        start(settings())
        write(at: CGPoint(x: PaperSpec.weekWidth + 300, y: 20))
        XCTAssertEqual(live("wa-2026-11-16"), 1, "in the turn it was written")
        // A line PencilKit has not told of when the canvas goes (a month opens): taken from what it holds.
        container.canvas.delegate = nil
        container.canvas.drawing = PKDrawing(strokes: container.canvas.drawing.strokes + [BandBed.pen(at: CGPoint(x: 300, y: 20), second: 1)])
        coordinator.detach()
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        session.saveAll()
        XCTAssertEqual(bed.store.load("wa-2026-11-09").liveStrokeCount, 1)
        XCTAssertEqual(bed.store.load("wa-2026-11-16").liveStrokeCount, 1)
    }

    /// The old canvas taken down after the new one came: what comes from iCloud is drawn on the new one.
    func testTheOldCanvasTakenDownLateLeavesTheNewOne() {
        start(settings())
        write(at: CGPoint(x: 300, y: 20))
        let old = coordinator!, oldContainer = container!
        coordinator = AllDayInkCoordinator(model: model)
        container = BandInkContainer()
        start(settings())
        XCTAssertEqual(container.canvas.drawing.strokes.count, 1)
        old.detach()
        XCTAssertNil(oldContainer.onLayout)
        var theirs = InkPage.empty(pageId: "wa-2026-11-09")
        theirs.add(BandBed.stroke("theirs", cell: CardPageKey.bandCell(nov9.adding(days: 3))))
        XCTAssertTrue(session.applyRemote(theirs))
        XCTAssertEqual(container.canvas.drawing.strokes.count, 2)
        coordinator.detach()
        XCTAssertNil(model.showDrawing)
    }

    /// An update from iCloud is drawn, and is not taken for the person's.
    func testAnUpdateIsShown() {
        start(settings())
        write(at: CGPoint(x: 300, y: 20))
        var theirs = InkPage.empty(pageId: "wa-2026-11-09")
        theirs.add(BandBed.stroke("theirs", cell: CardPageKey.bandCell(nov9.adding(days: 3))))
        XCTAssertTrue(session.applyRemote(theirs))
        XCTAssertEqual(container.canvas.drawing.strokes.count, 2)
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        write(at: CGPoint(x: 500, y: 20), second: 2)
        XCTAssertEqual(live("wa-2026-11-09"), 3, "the canvas and the ledger agree on every line")
    }

    func testUndoOnTheCanvas() {
        start(settings())
        write(at: CGPoint(x: 300, y: 20))
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(container.canvas.drawing.strokes.count, 0)
        XCTAssertTrue(model.redoStep())
        XCTAssertEqual(container.canvas.drawing.strokes.count, 1)
        XCTAssertEqual(live("wa-2026-11-09"), 1)
    }

    // MARK: The tools

    func testTheToolsOfTheBand() {
        start(settings())
        let canvas = container.canvas
        XCTAssertEqual(canvas.drawingPolicy, .pencilOnly)
        XCTAssertTrue(canvas.drawingGestureRecognizer.isEnabled)
        coordinator.update(settings(finger: true))
        XCTAssertEqual(canvas.drawingPolicy, .anyInput)
        coordinator.update(settings(tool: .eraser))
        XCTAssertTrue(canvas.tool is PKEraserTool)
        coordinator.update(settings(tool: .lasso))
        XCTAssertFalse(canvas.drawingGestureRecognizer.isEnabled)
        XCTAssertEqual(container.overlay.tool, .lasso)
        coordinator.update(settings(tool: .eventRect))
        XCTAssertFalse(canvas.drawingGestureRecognizer.isEnabled, "the event tool does nothing here (0r-30)")
        XCTAssertNotEqual(container.overlay.tool, .eventRect)
        XCTAssertFalse(container.overlay.isUserInteractionEnabled)
        coordinator.update(settings(readOnly: true))
        XCTAssertFalse(canvas.drawingGestureRecognizer.isEnabled)
    }

    // MARK: A finger's taps

    func testATapOnAColumnIsTheDays() {
        start(settings())
        coordinator.fingerTapped(at: CGPoint(x: PaperSpec.weekWidth + PaperSpec.weekGutter + 3.5 * PaperSpec.weekColumnWidth, y: 20))
        XCTAssertEqual(tapped, [nov16.adding(days: 3)])
        coordinator.fingerDoubleTapped(at: CGPoint(x: PaperSpec.weekGutter + 10, y: 20))
        XCTAssertEqual(doubled, [nov9])
        XCTAssertEqual(coordinator.tapRecognizer.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)], "the Pencil writes")
        XCTAssertEqual(coordinator.doubleTapRecognizer.allowedTouchTypes, [NSNumber(value: UITouch.TouchType.direct.rawValue)])
    }

    /// 「指でも書く」: a finger's short stroke is a line, not a tap that opens the create sheet (UIKit's tap lets the finger go 45 pt);
    /// where no finger writes, UIKit's own rule stays.
    func testAShortStrokeIsNoTap() {
        start(settings(finger: true))
        for r in [coordinator.tapRecognizer, coordinator.doubleTapRecognizer] {
            r.began(at: CGPoint(x: 100, y: 50))
            XCTAssertFalse(r.hasWritten(at: CGPoint(x: 100, y: 50)))
            XCTAssertFalse(r.hasWritten(at: CGPoint(x: 106, y: 57)), "a finger is never quite still")
            XCTAssertTrue(r.hasWritten(at: CGPoint(x: 110, y: 50)))
            XCTAssertTrue(r.hasWritten(at: CGPoint(x: 100, y: 32)), "a letter's short stroke")
            r.began(at: CGPoint(x: 110, y: 50))
            XCTAssertFalse(r.hasWritten(at: CGPoint(x: 112, y: 52)), "the next finger's own start")
        }
        for off in [settings(finger: false), settings(finger: true, readOnly: true)] {
            coordinator.update(off)
            XCTAssertNil(coordinator.tapRecognizer.reach)
            XCTAssertNil(coordinator.doubleTapRecognizer.reach)
            coordinator.tapRecognizer.began(at: .zero)
            XCTAssertFalse(coordinator.tapRecognizer.hasWritten(at: CGPoint(x: 30, y: 0)))
        }
        coordinator.update(settings(tool: .eraser, finger: true))
        XCTAssertEqual(coordinator.tapRecognizer.reach, PencilRecencyBook.tapSlop, "the eraser's short stroke too")
    }

    /// 「指でも書く」: the tap's dot goes, a line written before stays; a tap that erased a line opens nothing.
    func testTheDotOfATapGoes() {
        start(settings(finger: true))
        write(at: CGPoint(x: 300, y: 20), count: 20)
        time += 5
        write(at: CGPoint(x: 400, y: 20), second: 5, count: 1)
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        coordinator.fingerTapped(at: CGPoint(x: 401, y: 21))
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        XCTAssertEqual(tapped.count, 1)
        coordinator.update(settings(tool: .eraser, finger: true))
        container.canvas.drawing = PKDrawing()
        coordinator.canvasViewDrawingDidChange(container.canvas)
        XCTAssertEqual(live("wa-2026-11-09"), 0)
        coordinator.fingerTapped(at: CGPoint(x: 310, y: 21))
        XCTAssertEqual(tapped.count, 1, "the eraser's tap")
    }

    // MARK: The lasso

    func testTheLassoMovesItsLinesOnce() {
        start(settings(tool: .lasso))
        write(at: CGPoint(x: 300, y: 20))
        write(at: CGPoint(x: 600, y: 20), second: 1)
        let overlay = container.overlay
        coordinator.overlay(overlay, didFinishLasso: [CGPoint(x: 280, y: 0), CGPoint(x: 340, y: 0), CGPoint(x: 340, y: 50), CGPoint(x: 280, y: 50)])
        XCTAssertEqual(model.selection?.ids.count, 1)
        XCTAssertNotNil(overlay.selectionBBox)
        XCTAssertNotNil(coordinator.overlayWillBeginMove(overlay))
        XCTAssertEqual(container.canvas.drawing.strokes.count, 1, "off the canvas while it moves")
        XCTAssertEqual(live("wa-2026-11-09"), 2, "and still the page's")
        coordinator.overlay(overlay, didEndMoveBy: CGVector(dx: 150, dy: 5))
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        XCTAssertEqual(container.canvas.drawing.strokes.count, 2)
        XCTAssertNotNil(coordinator.overlayWillBeginMove(overlay))
        coordinator.overlayDidCancelMove(overlay)
        XCTAssertEqual(container.canvas.drawing.strokes.count, 2)
        coordinator.update(settings())
        XCTAssertNil(model.selection, "another tool: no selection")
        XCTAssertNil(overlay.selectionBBox)
    }
}
