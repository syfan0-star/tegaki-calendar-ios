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

    /// One day page without the relief (0r-127): the heading above the band is taller where the zoom makes its column narrow (52 pt, or 62.5
    /// wrapped, 89 in ja near a holiday), so the paper gains more than the row's step when the row gets lower. With the heading's play counted
    /// the row, the heading and the zoom come to rest wherever the lowest line and the width at which the heading wraps are; without it a line
    /// at the edge of a step made the page jump for ever (seen on an iPhone's 「日」 at 183 to 185 lu).
    func testTheRowComesToRestUnderAHeadingThatGetsLower() {
        var jumps = 0
        for (total, paper, lanes, tall) in [(617, 1_920, 0, 62.5), (617, 1_920, 0, 89), (617, 1_920, 2, 89), (560, 1_920, 1, 62.5), (1_198, 1_920, 0, 89)]
            as [(CGFloat, CGFloat, Int, CGFloat)] {
            func rests(_ depth: CGFloat, wrapsBelow: CGFloat, play: CGFloat) -> Bool {
                var before: CGFloat?, zoom = (total - 52 - 73) / paper, last = CGPoint(x: -1, y: -1)
                for _ in 0..<60 {
                    let area = total - (zoom < wrapsBelow ? tall : 52)
                    let f = BandInkFrame(kind: .day, laneCount: lanes, zoom: zoom, laneZoom: nil, pageHeight: area, inkBottom: depth, before: before,
                                         headingPlay: play)
                    before = f.row
                    if last == CGPoint(x: area, y: f.visibleHeight) { return true }
                    last = CGPoint(x: area, y: f.visibleHeight)
                    zoom = (area - f.visibleHeight) / paper
                }
                return false
            }
            let play = BandInkFrame.headingPlay(relief: false, joined: false)
            XCTAssertGreaterThanOrEqual(play, tall - 52)
            for step in 0..<20 {
                let wraps = (total - 52 - 73) / paper * (0.8 + CGFloat(step) * 0.0125)
                for depth in stride(from: CGFloat(60), to: 900, by: 3) {
                    XCTAssertTrue(rests(depth, wrapsBelow: wraps, play: play), "a line at \(depth) lu, wraps below \(wraps), \(total) pt, \(lanes) lanes")
                    if !rests(depth, wrapsBelow: wraps, play: 0) { jumps += 1 }
                }
            }
        }
        XCTAssertGreaterThan(jumps, 0, "without the heading's play it jumps somewhere: this test can see it")
    }

    /// Only one page without the relief has a heading that changes with the zoom (`HeadingHeightTests`); the band asks for its play there alone.
    func testTheBandCountsTheHeadingsPlayOnOnePlainPageAlone() {
        XCTAssertEqual(BandInkFrame.headingPlay(relief: true, joined: false), 0)
        XCTAssertEqual(BandInkFrame.headingPlay(relief: false, joined: true), 0)
        let day = DayKey(year: 2026, month: 12, day: 17)
        let plain = AllDayBandView(band: .empty(kind: .day, days: [day]), viewport: PaperViewport(offsetX: 0, zoom: 0.24, width: 402), pageHeight: 565,
                                   onBarTap: { _ in }, onColumnTap: { _ in })
        func rows(_ view: AllDayBandView) -> [CGFloat] { (0..<200).map { view.inkFrame(inkBottom: CGFloat($0) * 2, before: 96).row } }
        func made(_ play: CGFloat) -> [CGFloat] {
            (0..<200).map { BandInkFrame(kind: .day, laneCount: 0, zoom: 0.24, laneZoom: nil, pageHeight: 565, inkBottom: CGFloat($0) * 2, before: 96, headingPlay: play).row }
        }
        XCTAssertEqual(rows(plain), made(BandInkFrame.headingPlay(relief: false, joined: false)))
        XCTAssertEqual(rows(plain.inRelief(ReliefStyle())), made(0))
        XCTAssertNotEqual(made(0), made(BandInkFrame.headingPlay(relief: false, joined: false)))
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

// MARK: - The bars under the canvas

@MainActor
final class BandBarsPlaceTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 11, day: 9)

    private func week(_ first: DayKey, _ bars: [AllDayBandBar]) -> AllDayBandLayout {
        var band = AllDayBandLayout.empty(kind: .week, days: (0..<7).map { first.adding(days: $0) })
        band.bars = bars
        band.laneCount = 2
        return band
    }

    private func bar(_ id: String, lane: Int, column: Int) -> AllDayBandBar {
        let x = PaperSpec.weekGutter + CGFloat(column) * PaperSpec.weekColumnWidth
        return AllDayBandBar(eventId: id, title: id, colorHex: "#2563eb", lane: lane, startCol: column, endCol: column, continuesLeft: false, continuesRight: false,
                             minX: x + 4, maxX: x + PaperSpec.weekColumnWidth - 4)
    }

    private func view(_ bars: [AllDayBandBar], x: CGFloat = 100, zoom: CGFloat = 0.5) -> AllDayBandView {
        AllDayBandView(band: week(monday, bars), viewport: PaperViewport(offsetX: x, zoom: zoom, width: 700), pageHeight: 600, onBarTap: { _ in }, onColumnTap: { _ in })
    }

    /// A bar is found where it is drawn: at the paper's x and zoom, in its lane, and nowhere beside.
    func testABarIsFoundWhereItIsDrawn() throws {
        let view = view([bar("a", lane: 0, column: 1), bar("b", lane: 1, column: 2)])
        let lanes = view.inkFrame(inkBottom: nil).lanes
        for (id, lane, column) in [("a", 0, 1), ("b", 1, 2)] {
            let left = (PaperSpec.weekGutter + CGFloat(column) * PaperSpec.weekColumnWidth + 4) * 0.5 - 100
            let right = (PaperSpec.weekGutter + CGFloat(column + 1) * PaperSpec.weekColumnWidth - 4) * 0.5 - 100
            let top = lanes.laneTop(lane)
            let found = try XCTUnwrap(view.bar(at: CGPoint(x: (left + right) / 2, y: top + 1), lanes))
            XCTAssertEqual(found.eventId, id)
            XCTAssertEqual(found.rect.minX, left, accuracy: 0.001)
            XCTAssertEqual(found.rect.maxX, right, accuracy: 0.001)
            XCTAssertEqual(found.rect.minY, top, accuracy: 0.001)
            XCTAssertEqual(found.rect.height, lanes.lane, accuracy: 0.001)
            for beside in [CGPoint(x: left - 1, y: top + 1), CGPoint(x: right + 1, y: top + 1), CGPoint(x: left + 5, y: lanes.laneTop(1 - lane) + 1)] {
                XCTAssertNil(view.bar(at: beside, lanes))
            }
        }
    }

    /// The menu of a bar as UIKit's: its items in their order, 「削除」 destructive, each tells the screen; without items none.
    func testTheMenuOfABar() throws {
        var view = view([bar("a", lane: 0, column: 1)])
        XCTAssertNil(view.uiMenu(of: "a"))
        var chosen: [String] = []
        view.barMenu = { $0 == "a" ? [.open, .duplicate, .delete] : [] }
        view.menuTitle = { "\($0)" }
        view.onBarMenu = { chosen.append("\($0) \($1)") }
        XCTAssertNil(view.uiMenu(of: "gone"))
        let actions = try XCTUnwrap(view.uiMenu(of: "a")).children.compactMap { $0 as? UIAction }
        XCTAssertEqual(actions.map(\.title), ["open", "duplicate", "delete"])
        XCTAssertEqual(actions.map { $0.attributes.contains(.destructive) }, [false, false, true])
        XCTAssertTrue(actions.allSatisfy { $0.image != nil })
        for action in actions { action.performWithSender(nil, target: nil) }
        XCTAssertEqual(chosen, ["a open", "a duplicate", "a delete"])
    }

    /// The canvas is the topmost of the band: over a bar too, so the handwriting shows and the Pencil writes there.
    func testTheCanvasLiesOverTheBars() async throws {
        let bed = try SessionTestBed("BandBarsPlaceTests")
        defer { bed.tearDown() }
        let session = BandInkSession(sync: bed.engine, sleep: { _ in }, clock: { BandBed.now })
        session.isOn = { true }
        session.show(BandInkWindow(bands: [(band: BandBed.week(monday), origin: 0)]))
        let model = BandInkModel(session: session, deviceId: "bars-tests", nowMs: { BandBed.nowMs }, uptime: { 0 }, sleep: { _ in })
        let view = view([bar("a", lane: 0, column: 1)], x: 0)
        let host = BandInkHost(model: model, tool: .ink(InkPresets.defaultPen), allowFinger: false, readOnly: false)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 700, height: 300))
        let root = UIHostingController(rootView: view.bandInk(host).frame(maxHeight: .infinity, alignment: .top).ignoresSafeArea())
        window.rootViewController = root
        window.isHidden = false
        defer { window.isHidden = true; window.rootViewController = nil }
        for _ in 0..<20 {
            root.view.layoutIfNeeded()
            if Self.container(in: root.view)?.bounds.height ?? 0 > 0 { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        let container = try XCTUnwrap(Self.container(in: root.view))
        let lanes = view.inkFrame(inkBottom: nil).lanes
        let onTheBar = CGPoint(x: (PaperSpec.weekGutter + 1.5 * PaperSpec.weekColumnWidth) * 0.5, y: lanes.laneTop(0) + lanes.lane / 2)
        XCTAssertNotNil(view.bar(at: onTheBar, lanes))
        let hit = try XCTUnwrap(window.hitTest(container.convert(onTheBar, to: window), with: nil))
        XCTAssertTrue(hit.isDescendant(of: container), "\(type(of: hit))")
    }

    private static func container(in view: UIView) -> BandInkContainer? {
        (view as? BandInkContainer) ?? view.subviews.lazy.compactMap { container(in: $0) }.first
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

    /// What PencilKit tells while the canvas is set from the app: the lines it holds at each assignment.
    private final class Told: NSObject, PKCanvasViewDelegate {
        var strokes: [Int] = []
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) { strokes.append(canvasView.drawing.strokes.count) }
    }

    /// 0k-59 (L74): the drawing the band opened with goes on again one turn after the first place, the empty one first (the same one again
    /// is no change to PencilKit: tiles stayed undrawn), and nothing is lost or remembered by it. Once: not at the next place.
    func testTheDrawingItOpensWithGoesOnAgainEmptyFirst() async {
        var page = InkPage.empty(pageId: "wa-2026-11-09")
        page.add(BandBed.stroke("mine", cell: CardPageKey.bandCell(nov9.adding(days: 3))))
        XCTAssertTrue(session.applyRemote(page))
        start(settings())
        XCTAssertEqual(container.canvas.drawing.strokes.count, 1)
        let told = Told()
        container.canvas.delegate = told
        for _ in 0..<50 where told.strokes.count < 2 { await Task.yield() }
        XCTAssertEqual(told.strokes, [0, 1], "the empty drawing, then the line")
        XCTAssertEqual(container.canvas.drawing.strokes.count, 1)
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        XCTAssertFalse(model.canUndo)
        XCTAssertEqual(container.canvas.undoManager?.canUndo ?? false, false)
        coordinator.update(settings(x: 160))
        container.setNeedsLayout()
        container.layoutIfNeeded()
        for _ in 0..<50 { await Task.yield() }
        XCTAssertEqual(told.strokes, [0, 1], "once")
        // Nor after the pen has rested.
        for _ in 0..<3 {
            model.onRest?()
            for _ in 0..<50 { await Task.yield() }
        }
        XCTAssertEqual(told.strokes, [0, 1], "once, however often the pen rests")
        container.canvas.delegate = coordinator
        write(at: CGPoint(x: 500, y: 20), second: 2)
        XCTAssertEqual(live("wa-2026-11-09"), 2, "the canvas and the ledger agree on every line")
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

    // MARK: The wide erase (1.7's, on the band)

    /// A touch at a place of the canvas's content (pt).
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
    }

    /// One touch over `places` (lu), lifted at the last.
    private func sweep(_ places: [CGPoint], type: UITouch.TouchType = .pencil) {
        let touch = StandInTouch(type, on: container.canvas), zoom = container.canvas.zoomScale, event = UIEvent()
        func go(_ point: CGPoint) { touch.place = CGPoint(x: point.x * zoom, y: point.y * zoom) }
        go(places[0])
        coordinator.eraserWay.touchesBegan([touch], with: event)
        for place in places {
            go(place)
            coordinator.eraserWay.touchesMoved([touch], with: event)
        }
        coordinator.eraserWay.touchesEnded([touch], with: event)
    }

    /// Thirty lines under one touch of the eraser: they stay gone (the canvas put them back before, as the paper did before 1.7).
    func testAWideEraseOnTheBandStaysErased() async {
        start(settings())
        XCTAssertTrue(container.gestureRecognizers?.contains(coordinator.eraserWay) ?? false)
        let places = (0..<30).map { CGPoint(x: PaperSpec.weekGutter + 6 + CGFloat($0 % 6) * 20, y: 8 + CGFloat($0 / 6) * 8) }
        for (n, place) in places.enumerated() { write(at: place, second: TimeInterval(n)) }
        XCTAssertEqual(container.canvas.drawing.strokes.count, 30)
        let middles = places.map { CGPoint(x: $0.x + 8, y: $0.y + 1) }
        sweep(middles)
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "the pen erases nothing")
        coordinator.update(settings(tool: .eraser))
        sweep(middles, type: .direct)
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "no finger writes here")
        coordinator.update(settings(tool: .eraser, readOnly: true))
        sweep(middles)
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "nothing is written here")
        coordinator.update(settings(tool: .eraser, finger: true))
        coordinator.canvasViewDidBeginUsingTool(container.canvas)
        sweep(middles, type: .direct)
        XCTAssertEqual(coordinator.eraserWay.ways.count, 1)
        container.canvas.drawing = PKDrawing()
        coordinator.canvasViewDrawingDidChange(container.canvas)
        coordinator.canvasViewDidEndUsingTool(container.canvas)
        await model.settled()
        XCTAssertEqual(container.canvas.drawing.strokes.count, 0)
        XCTAssertEqual(live("wa-2026-11-09"), 0)
        XCTAssertEqual(coordinator.eraserWay.ways.count, 1, "PencilKit may be late while the eraser is in hand")
        XCTAssertTrue(model.undoStep())
        XCTAssertEqual(container.canvas.drawing.strokes.count, 30, "one step brings them back")
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "the canvas holds what the ledger holds")
        sweep(middles, type: .direct)
        coordinator.update(settings())
        write(at: CGPoint(x: PaperSpec.weekGutter + 300, y: 20), second: 40)
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "a line written since is not judged by it")
        coordinator.update(settings(tool: .eraser, finger: true))
        coordinator.canvasViewDidBeginUsingTool(container.canvas)
        sweep(middles, type: .direct)
        coordinator.canvasViewDidEndUsingTool(container.canvas)
        coordinator.update(settings())
        await model.settled()
        XCTAssertTrue(coordinator.eraserWay.ways.isEmpty, "at rest with the pen in hand nothing is late")
    }

    // MARK: A finger's taps

    func testATapOnAColumnIsTheDays() {
        start(settings())
        coordinator.fingerTapped(at: CGPoint(x: PaperSpec.weekWidth + PaperSpec.weekGutter + 3.5 * PaperSpec.weekColumnWidth, y: 20))
        XCTAssertEqual(tapped, [nov16.adding(days: 3)])
        coordinator.fingerDoubleTapped(at: CGPoint(x: PaperSpec.weekGutter + 10, y: 20))
        XCTAssertEqual(doubled, [nov9])
        for r in [coordinator.tapRecognizer, coordinator.doubleTapRecognizer, coordinator.barTapRecognizer] {
            XCTAssertEqual(r.allowedTouchTypes, [UITouch.TouchType.direct, .indirectPointer].map { NSNumber(value: $0.rawValue) },
                           "a finger, or a pointer's click as in 1.7; the Pencil writes")
        }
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

    /// 「指でも書く」 with a pen or a marker (`StrokePairTapRecognizer`): two short strokes in a row (a small 「い」) are no double tap, and a
    /// long second stroke (「う」) does not end the double tap, which would let the tap of the first one open the create sheet.
    func testTwoStrokesInARowAreNoDoubleTap() {
        start(settings(finger: true))
        let double = coordinator.doubleTapRecognizer, single = coordinator.tapRecognizer
        /// Two touches, each `moves` pt down from its place: did they write?
        func wrote(_ moves: [CGFloat]) -> Bool {
            for (n, move) in moves.enumerated() {
                let touch = StandInTouch(.direct, on: container.canvas), event = UIEvent(), x = 200 + 20 * CGFloat(n)
                touch.place = CGPoint(x: x, y: 20)
                double.touchesBegan([touch], with: event)
                touch.place = CGPoint(x: x, y: 20 + move)
                double.touchesMoved([touch], with: event)
                double.touchesEnded([touch], with: event)
            }
            defer { double.reset() }
            return double.pair.wrote
        }
        for tool in [CanvasTool.ink(InkPresets.defaultPen), .ink(InkPresets.defaultMarker)] {
            coordinator.update(settings(tool: tool, finger: true))
            XCTAssertTrue(wrote([7, 7]), "「い」")
            XCTAssertTrue(wrote([4, 17]), "「う」")
            XCTAssertFalse(wrote([0, 4]), "a double tap opens the day")
            for r in [double, single] { r.began(at: .zero) }
            XCTAssertFalse(double.fails(at: CGPoint(x: 0, y: 17)))
            XCTAssertTrue(single.fails(at: CGPoint(x: 0, y: 17)), "one stroke is no tap, as before")
        }
        for off in [settings(tool: .eraser, finger: true), settings(finger: false), settings(finger: true, readOnly: true), settings(tool: .lasso, finger: true)] {
            coordinator.update(off)
            XCTAssertFalse(wrote([7, 7]), "\(off.tool) finger \(off.allowFinger) readOnly \(off.readOnly)")
            for r in [double, single] { r.began(at: .zero) }
            XCTAssertEqual(double.fails(at: CGPoint(x: 0, y: 17)), single.fails(at: CGPoint(x: 0, y: 17)), "as before")
        }
    }

    /// 「指でも書く」: a tap told beside another stroke is a stroke (「う」 with a second stroke too long for a double tap, the third of
    /// three short ones): no create sheet, and it stays.
    func testATapBesideAnotherStrokeIsWritten() {
        start(settings(finger: true))
        var two = true
        coordinator.pencil = BandPencil(twoStrokes: { two })
        write(at: CGPoint(x: 400, y: 20), count: 1)
        coordinator.fingerTapped(at: CGPoint(x: 401, y: 21))
        XCTAssertEqual(tapped, [])
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        coordinator.fingerDoubleTapped(at: CGPoint(x: 700, y: 21))
        XCTAssertEqual(doubled.count, 1, "a double tap that is told is one")
        two = false
        coordinator.fingerTapped(at: CGPoint(x: 401, y: 21))
        XCTAssertEqual(tapped.count, 1)
        XCTAssertEqual(live("wa-2026-11-09"), 0)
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

    // MARK: The bars under the canvas (§3.11: the handwriting lies over them)

    /// Two bars, the second below the band's edge until it is scrolled.
    private func bars(_ opened: @escaping (String) -> Void = { _ in }, menu: @escaping (String) -> UIMenu? = { _ in nil }) -> BandBars {
        BandBars(at: { point in CGRect(x: 60, y: 4, width: 100, height: 22).contains(point) ? BandBars.Place(eventId: "trip", rect: CGRect(x: 60, y: 4, width: 100, height: 22)) : nil },
                 open: opened, menu: menu)
    }

    /// A finger's or a pointer's tap on a bar is the bar's alone, beside it the column's; the Pencil is nobody's tap: it writes there.
    func testATouchOnABarIsTheBars() {
        start(settings(finger: true))
        coordinator.bars = bars()
        let on = CGPoint(x: 80, y: 10), beside = CGPoint(x: 30, y: 10), below = CGPoint(x: 80, y: 40)
        for type in [UITouch.TouchType.direct, .indirectPointer] {
            XCTAssertTrue(coordinator.takes(coordinator.barTapRecognizer, type, at: on))
            for place in [beside, below] { XCTAssertFalse(coordinator.takes(coordinator.barTapRecognizer, type, at: place)) }
        }
        XCTAssertFalse(coordinator.takes(coordinator.barTapRecognizer, .pencil, at: on))
        XCTAssertFalse(coordinator.barTapRecognizer.allowedTouchTypes.contains(NSNumber(value: UITouch.TouchType.pencil.rawValue)))
        for r in [coordinator.tapRecognizer, coordinator.doubleTapRecognizer] {
            for type in [UITouch.TouchType.direct, .indirectPointer] {
                XCTAssertFalse(coordinator.takes(r, type, at: on))
                XCTAssertTrue(coordinator.takes(r, type, at: beside))
                XCTAssertTrue(coordinator.takes(r, type, at: below))
            }
            XCTAssertFalse(coordinator.takes(r, .pencil, at: beside))
        }
        let drawing = container.canvas.drawingGestureRecognizer
        XCTAssertTrue(coordinator.takes(drawing, .pencil, at: on), "the Pencil writes on a bar")
        XCTAssertTrue(coordinator.gestureRecognizer(coordinator.barTapRecognizer, shouldRecognizeSimultaneouslyWith: drawing))
        XCTAssertEqual(coordinator.barTapRecognizer.reach, PencilRecencyBook.tapSlop, "a finger's short stroke on a bar is a line")
    }

    /// The bar's tap opens it at once, without the dot a writing finger drew; the eraser's tap opens nothing.
    func testAFingersTapOnABarOpensIt() {
        start(settings(finger: true))
        var opened: [String] = []
        coordinator.bars = bars { opened.append($0) }
        write(at: CGPoint(x: 150, y: 20), count: 1)
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 151, y: 21))
        XCTAssertEqual(opened, ["trip"])
        XCTAssertEqual(live("wa-2026-11-09"), 0, "the tap's dot")
        XCTAssertEqual(tapped, [])
        coordinator.barTapped(at: CGPoint(x: 300, y: 12), paper: CGPoint(x: 500, y: 20))
        XCTAssertEqual(opened, ["trip"], "beside the bar")
        write(at: CGPoint(x: 150, y: 20), second: 1, count: 20)
        coordinator.update(settings(tool: .eraser, finger: true))
        container.canvas.drawing = PKDrawing()
        coordinator.canvasViewDrawingDidChange(container.canvas)
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 150, y: 20))
        XCTAssertEqual(opened, ["trip"], "the eraser's tap")
        coordinator.update(settings(readOnly: true))
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 150, y: 20))
        XCTAssertEqual(opened, ["trip", "trip"], "read only: one may look")
    }

    /// 1.9 (§3.2): with a finger that writes the bar's tap, and the tap of a day's column, wait for the next stroke; a pointer's click does not.
    /// Else both are told at once as before.
    func testATapWaitsForTheNextStrokeOfAWritingFinger() {
        func day(_ waits: Bool, week: Bool = false, tool: CanvasTool = .ink(InkPresets.defaultPen)) -> AllDayInkCoordinator.Settings {
            var s = settings(tool: tool, finger: waits)
            (s.doubleTap, s.tapWaits) = (week, waits)
            return s
        }
        start(day(true))
        coordinator.bars = bars()
        let bar = coordinator.barTapRecognizer, pair = coordinator.barPairRecognizer, double = coordinator.doubleTapRecognizer
        let on = CGPoint(x: 80, y: 10), beside = CGPoint(x: 30, y: 10)
        XCTAssertEqual(pair.numberOfTapsRequired, 2)
        XCTAssertTrue(container.canvas.gestureRecognizers?.contains(pair) == true)
        XCTAssertTrue(pair.isEnabled && pair.onlyWaits && pair.fingerWrites)
        XCTAssertTrue(double.isEnabled && double.onlyWaits && double.fingerWrites, "a day's column")
        XCTAssertTrue(coordinator.takes(pair, .direct, at: on) && coordinator.takes(double, .direct, at: beside))
        XCTAssertFalse(coordinator.takes(pair, .direct, at: beside) || coordinator.takes(double, .direct, at: on))
        for type in [UITouch.TouchType.indirectPointer, .pencil] {
            XCTAssertFalse(coordinator.takes(pair, type, at: on), "a click waits for nothing")
            XCTAssertFalse(coordinator.takes(double, type, at: beside))
        }
        XCTAssertTrue(coordinator.takes(bar, .indirectPointer, at: on))
        XCTAssertTrue(coordinator.gestureRecognizer(pair, shouldRecognizeSimultaneouslyWith: container.canvas.drawingGestureRecognizer))
        coordinator.update(day(true, week: true))
        XCTAssertTrue(double.isEnabled && !double.onlyWaits, "a week's column has its double tap")
        XCTAssertTrue(coordinator.takes(double, .indirectPointer, at: beside))
        XCTAssertTrue(pair.isEnabled && pair.onlyWaits, "its bars have none")
        for off in [day(false), day(false, tool: .eraser), settings(readOnly: true)] {
            coordinator.update(off)
            XCTAssertFalse(pair.isEnabled)
            XCTAssertEqual(double.isEnabled, off.doubleTap)
        }
        // The screen's host tells it, and what kind of band it is.
        XCTAssertFalse(BandInkHost(model: model, tool: .lasso, allowFinger: true, readOnly: false).tapWaits)
    }

    /// Which bar a finger touches on the window, and what of it shows; none beside it, nor under what lies over the band.
    func testTheBarUnderAFingerOnTheWindow() {
        start(settings(finger: true))
        coordinator.bars = bars()
        container.frame.origin.y = 100
        let on = CGPoint(x: 80, y: 110)
        XCTAssertEqual(BandInkContainer.bar(at: on, in: window), BandBars.Place(eventId: "trip", rect: CGRect(x: 60, y: 104, width: 100, height: 22)))
        XCTAssertNil(BandInkContainer.bar(at: CGPoint(x: 30, y: 110), in: window))
        XCTAssertNil(BandInkContainer.bar(at: CGPoint(x: 80, y: 300), in: window), "the paper")
        coordinator.bars.at = { _ in BandBars.Place(eventId: "trip", rect: CGRect(x: 60, y: -8, width: 100, height: 22)) }
        XCTAssertEqual(BandInkContainer.bar(at: on, in: window)?.rect, CGRect(x: 60, y: 100, width: 100, height: 14), "scrolled half away")
        let over = UIView(frame: window.bounds)
        window.rootViewController?.view.addSubview(over)
        XCTAssertNil(BandInkContainer.bar(at: on, in: window))
    }

    /// A bar whose tap waited opens for one tap and for two in one place; one of two strokes (the next one may be beside the bar) opens nothing
    /// and stays. The same on a day's column.
    func testWhatATapThatWaitedOpens() {
        var s = settings(finger: true)
        (s.doubleTap, s.tapWaits) = (false, true)
        start(s)
        var opened: [String] = [], two = true, again = false
        coordinator.bars = bars { opened.append($0) }
        coordinator.pencil = BandPencil(twoStrokes: { two }, tappedAgain: { again })
        write(at: CGPoint(x: 150, y: 20), count: 1)
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 151, y: 21))
        coordinator.fingerTapped(at: CGPoint(x: 151, y: 21))
        XCTAssertEqual(opened, [])
        XCTAssertEqual(tapped, [])
        XCTAssertEqual(live("wa-2026-11-09"), 1, "the stroke stays")
        again = true
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 151, y: 21))
        coordinator.fingerTapped(at: CGPoint(x: 151, y: 21))
        XCTAssertEqual(opened, ["trip"])
        XCTAssertEqual(tapped.count, 1)
        XCTAssertEqual(live("wa-2026-11-09"), 0)
        s.doubleTap = true
        coordinator.update(s)
        coordinator.fingerTapped(at: CGPoint(x: 151, y: 21))
        XCTAssertEqual(tapped.count, 1, "on the week the two are a double tap: the third of three dots opens nothing")
        // Where nothing waits a bar opens as before, whatever came before it.
        (again, s.tapWaits) = (false, false)
        coordinator.update(s)
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 151, y: 21))
        XCTAssertEqual(opened, ["trip", "trip"])
    }

    /// 1.9: a bar's card may be turned back by the next stroke, so the tap's dot stays until the screen says that none came; a line does not go
    /// with it. The column's sheet cannot, so it opens when none came (`PencilRecency.whenNoStrokeFollows`).
    func testTheDotStaysUntilNoStrokeCame() {
        var s = settings(finger: true)
        (s.doubleTap, s.tapWaits) = (false, true)
        start(s)
        var opened: [String] = [], waiting: [() -> Void] = [], dot: BandInkModel.TapsDot?
        coordinator.bars = bars({ [model] in
            opened.append($0)
            dot = model?.tapsDot
        })
        coordinator.pencil = BandPencil(whenNoStrokeFollows: { waiting.append($0) }, tapped: { 1.3 })
        write(at: CGPoint(x: 150, y: 20), count: 20)
        time += 0.3
        write(at: CGPoint(x: 150, y: 20), second: 0.3, count: 1)
        coordinator.barTapped(at: CGPoint(x: 90, y: 12), paper: CGPoint(x: 151, y: 21))
        XCTAssertEqual(opened, ["trip"])
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        XCTAssertNil(model.tapsDot, "the tap's card has it, and no later tap")
        time += 1.5
        model.takeTapsDot()
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        model.take(dot)
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        write(at: CGPoint(x: 150, y: 20), second: 1.8, count: 1)
        model.takeTapsDot()
        XCTAssertEqual(live("wa-2026-11-09"), 2, "once")
        coordinator.fingerTapped(at: CGPoint(x: 151, y: 21))
        XCTAssertEqual(tapped, [])
        XCTAssertEqual(live("wa-2026-11-09"), 2)
        time += 1.2
        write(at: CGPoint(x: 152, y: 20), second: 3, count: 1)
        waiting.forEach { $0() }
        XCTAssertEqual(tapped.count, 1)
        XCTAssertEqual(live("wa-2026-11-09"), 1, "two slow taps in one place drew two dots")
    }

    /// 1.9: a double tap on the week's row takes the marks of its own two touches, the second one also when PencilKit tells of it after the tap, and
    /// nothing else: a dot and a short stroke that the person wrote beside them just before stay (by size, place and time alone they went too).
    func testADoubleTapTakesItsOwnTwoDots() {
        start(settings(finger: true))
        for late in [false, true] {
            let recency = PencilRecency(), begun: TimeInterval = late ? 10 : 0, before = doubled.count, stay = max(0, live("wa-2026-11-09"))
            var now = begun
            recency.uptime = { now }
            recency.nowMs = { BandBed.nowMs + Int((now * 1000).rounded()) }
            coordinator.pencil = BandPencil(marks: { recency.marks(ofTapAt: $0, zoom: $1, taps: $2) })
            time = 100 + begun
            write(at: CGPoint(x: 392, y: 20), second: begun, count: 1)
            write(at: CGPoint(x: 408, y: 22), second: begun + 0.15, count: 2)
            let places = [CGPoint(x: 400, y: 20), CGPoint(x: 404, y: 21)]
            for (i, place) in places.enumerated() {
                let down = begun + 0.4 + 0.25 * Double(i), at = CGPoint(x: place.x * 0.6, y: place.y * 0.6)
                now = down
                recency.receive(.began(id: i, kind: .finger, at: at, time: down))
                now = down + 0.07
                recency.receive(.ended(id: i, kind: .finger, at: at, time: now, cancelled: false))
                time = 100 + now
                if i == 0 || !late { write(at: place, second: down + 0.002, count: 1) }
            }
            coordinator.fingerDoubleTapped(at: places[1])
            if late { write(at: places[1], second: begun + 0.652, count: 1) }
            XCTAssertEqual(doubled.count, before + 1, "\(late)")
            XCTAssertEqual(live("wa-2026-11-09"), stay + 2, "what was written stays, the two dots go (told late: \(late))")
        }
    }

    /// 1.9: a finger that went as far as a short stroke wrote on the day's column: no sheet waits for it, and its ink stays. One that stood still opens
    /// the sheet, and where nothing waits (no pen in the finger) the way it went asks nothing, as before.
    func testAShortStrokeOnTheColumnOpensNoSheet() {
        var s = settings(finger: true)
        (s.doubleTap, s.tapWaits) = (false, true)
        start(s)
        var moved: CGFloat = WrittenPair.movement, waiting: [() -> Void] = []
        let place = CGPoint(x: 150, y: 20)
        coordinator.pencil = BandPencil(whenNoStrokeFollows: { waiting.append($0) }, tapped: { 1.3 },
                                        marks: { point, _, taps in
                                            XCTAssertEqual(taps, 1)
                                            return [TouchMark(began: BandBed.nowMs, told: BandBed.nowMs, places: [point], moved: moved)]
                                        })
        write(at: place, count: 2)
        coordinator.fingerTapped(at: place)
        waiting.forEach { $0() }
        XCTAssertEqual(tapped, [])
        XCTAssertEqual(live("wa-2026-11-09"), 1)
        moved = WrittenPair.movement - 0.1
        coordinator.fingerTapped(at: place)
        XCTAssertEqual(waiting.count, 1, "the sheet waits for a stroke")
        waiting.forEach { $0() }
        XCTAssertEqual(tapped.count, 1)
        (moved, s.tapWaits) = (WrittenPair.movement, false)
        coordinator.update(s)
        coordinator.fingerTapped(at: place)
        XCTAssertEqual(tapped.count, 2)
    }

    /// Held, a bar shows its menu to a finger and a pointer; the Pencil held on a bar writes.
    func testAHeldBarShowsItsMenu() {
        start(settings())
        coordinator.bars = bars(menu: { UIMenu(children: [UIAction(title: $0) { _ in }]) })
        let on = CGPoint(x: 80, y: 10)
        coordinator.touches.onChange(.down(.direct))
        XCTAssertEqual(coordinator.barMenu(at: on)?.menu.children.map(\.title), ["trip"])
        XCTAssertEqual(coordinator.barMenu(at: on)?.place.rect, CGRect(x: 60, y: 4, width: 100, height: 22))
        XCTAssertNil(coordinator.barMenu(at: CGPoint(x: 30, y: 10)))
        coordinator.touches.onChange(.down(.pencil))
        XCTAssertNil(coordinator.barMenu(at: on))
        coordinator.touches.onChange(.down(.indirectPointer))
        XCTAssertNotNil(coordinator.barMenu(at: on))
        coordinator.bars.menu = { _ in UIMenu(children: []) }
        XCTAssertNil(coordinator.barMenu(at: on), "no item, no menu")
        XCTAssertEqual(container.interactions.filter { $0 is UIContextMenuInteraction }.count, 1)
    }

    /// The palm or another finger on the band while the Pencil writes there, or a moment after: no menu, no card, no create sheet, and the
    /// Pencil's line is not let go. A finger that writes and rests on a bar still gets its menu.
    func testTheWritingHandOpensNothing() {
        start(settings())
        let recency = PencilRecency()
        var now: TimeInterval = 10
        recency.uptime = { now }
        coordinator.pencil = BandPencil(writes: { recency.pencilWrites(within: $0) }, handTapped: { recency.tapIsTheWritingHands },
                                        handDoubleTapped: { recency.doubleTapIsTheWritingHands })
        var opened: [String] = []
        coordinator.bars = bars({ opened.append($0) }, menu: { UIMenu(children: [UIAction(title: $0) { _ in }]) })
        let on = CGPoint(x: 80, y: 10), column = CGPoint(x: PaperSpec.weekGutter + 10, y: 20)
        let menu = UIContextMenuInteraction(delegate: coordinator)
        /// A finger comes down on a bar at `time` and lifts 0.1 s later: its menu while it rests, then its taps.
        func finger(_ id: Int, at time: TimeInterval) -> (menu: Bool, taps: Int) {
            now = time
            recency.receive(.began(id: id, kind: .finger, at: on, time: time))
            coordinator.touches.onChange(.down(.direct))
            let shown = coordinator.barMenu(at: on) != nil
            now = time + 0.1
            recency.receive(.ended(id: id, kind: .finger, at: on, time: now, cancelled: false))
            let before = opened.count + tapped.count + doubled.count
            now += 0.4 // a column's tap waits for a second one
            coordinator.barTapped(at: on, paper: CGPoint(x: 150, y: 20))
            coordinator.fingerTapped(at: column)
            coordinator.fingerDoubleTapped(at: column)
            return (shown, opened.count + tapped.count + doubled.count - before)
        }

        recency.receive(.began(id: 1, kind: .pencil, at: on, time: 10))
        coordinator.touches.onChange(.down(.pencil))
        coordinator.canvasViewDidBeginUsingTool(container.canvas)
        var palm = finger(2, at: 10.2)
        XCTAssertFalse(palm.menu)
        XCTAssertEqual(palm.taps, 0)
        coordinator.contextMenuInteraction(menu, willDisplayMenuFor: UIContextMenuConfiguration(identifier: nil), animator: nil)
        XCTAssertTrue(model.penDown, "the Pencil is still down: its line is not let go")
        XCTAssertTrue(container.canvas.drawingGestureRecognizer.isEnabled)

        now = 12
        recency.receive(.ended(id: 1, kind: .pencil, at: on, time: now, cancelled: false))
        coordinator.canvasViewDidEndUsingTool(container.canvas)
        palm = finger(3, at: 12.3)
        XCTAssertFalse(palm.menu)
        XCTAssertEqual(palm.taps, 0, "it lifted 0.4 s after the Pencil, however late its tap is told")
        palm = finger(4, at: 13.3)
        XCTAssertFalse(palm.menu, "1.3 s after")
        XCTAssertEqual(palm.taps, 3)
        palm = finger(5, at: 14)
        XCTAssertTrue(palm.menu)
        XCTAssertEqual(palm.taps, 3)

        // 「指でも書く」: the resting finger writes; the menu that comes ends its line.
        coordinator.update(settings(finger: true))
        now = 20
        recency.receive(.began(id: 6, kind: .finger, at: on, time: now))
        coordinator.touches.onChange(.down(.direct))
        coordinator.canvasViewDidBeginUsingTool(container.canvas)
        XCTAssertNotNil(coordinator.barMenu(at: on))
        coordinator.contextMenuInteraction(menu, willDisplayMenuFor: UIContextMenuConfiguration(identifier: nil), animator: nil)
        XCTAssertFalse(model.penDown)
        recency.receive(.ended(id: 6, kind: .finger, at: on, time: 20.6, cancelled: false))

        // The dot less than 1 s after its line is written, not a tap (1.8, §3.2: 「い」, a dakuten); a second later it is one.
        for (writes, line, wait, taps) in [(true, 60, 0.99, 0), (true, 60, 1.01, 3), (true, 9, 0.5, 3), (false, 60, 0.5, 3)] as [(Bool, CGFloat, TimeInterval, Int)] {
            recency.fingerWrites = { writes }
            let start = now + 5
            recency.receive(.began(id: 7, kind: .finger, at: on, time: start))
            recency.receive(.ended(id: 7, kind: .finger, at: CGPoint(x: on.x + line, y: on.y), time: start + 0.2, cancelled: false))
            XCTAssertEqual(finger(8, at: start + 0.2 + wait).taps, taps, "a line of \(line) pt, a dot \(wait) s after it, writing \(writes)")
        }
        // A double tap made again after a line opens the day; the bar and the create sheet wait until the dots rest.
        recency.fingerWrites = { true }
        let start = now + 5
        recency.receive(.began(id: 9, kind: .finger, at: on, time: start))
        recency.receive(.ended(id: 9, kind: .finger, at: CGPoint(x: on.x + 60, y: on.y), time: start + 0.2, cancelled: false))
        XCTAssertEqual(finger(10, at: start + 0.8).taps, 0)
        let days = doubled.count
        XCTAssertEqual(finger(11, at: start + 1.4).taps, 1)
        XCTAssertEqual(doubled.count, days + 1)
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
