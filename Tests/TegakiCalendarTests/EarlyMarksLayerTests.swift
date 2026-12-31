import InkModel
import Layout
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.9 (the start hour): the signs on the paper (`EarlyMarksLayer`, made and led by `PaperView`): where they are at every zoom and
/// on joined pages, when they are lit and hidden, that the paper is never drawn again for them, and that a paper without marks has
/// 1.8's layers and redraws. Which columns get one is in `EarlyMarksTests`.
@MainActor
final class EarlyMarksLayerTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 10, day: 5)
    private var now: Date { monday.startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600) }
    /// A paper area (pt).
    private let area = CGSize(width: 700, height: 500)

    // MARK: Fixtures

    private func week(_ first: DayKey) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: first, events: [], inkBottoms: [:], now: now, weekStart: .monday, extraFloor: 0, freeMemo: true))
    }

    private var day: DayPageLayout { DayLayoutEngine.layout(DayLayoutInput(day: monday, events: [], inkBottoms: [:], now: now)) }

    private func content(_ layout: any PageLayout) throws -> PaperContent { try XCTUnwrap(PaperSpan.paperContent(of: layout)) }

    private func mark(_ index: Int, _ top: CGFloat, on page: WeekPageLayout) -> EarlyMarks.Mark {
        EarlyMarks.Mark(day: page.days[index], rightX: page.columnFrame(index).maxX, topY: top)
    }

    private func paper(_ content: PaperContent, _ board: EarlyMarksBoard) -> PaperView {
        let view = PaperView(content: content)
        view.itemsBoard = PaperItemsBoard()
        view.earlyBoard = board
        view.contentScaleFactor = 2
        return view
    }

    /// The paper's point (`x`, `y`) lu at the top left corner of the area.
    private func scroll(_ view: PaperView, x: CGFloat = 0, y: CGFloat, zoom: CGFloat = 0.5, live: Bool = false) {
        let size = view.span?.size ?? view.content.size
        view.show(visible: CGRect(origin: CGPoint(x: x * zoom, y: y * zoom), size: area), zoom: zoom,
                  contentSize: CGSize(width: size.width * zoom, height: size.height * zoom), live: live)
    }

    /// Where each lit sign's triangle is on the screen (pt; the area's corner is 0, 0), left to right as the marks.
    private func lit(_ view: PaperView) -> [CGRect] {
        guard let signs = view.earlySigns, signs.layer.superlayer === view.layer, !signs.layer.isHidden else { return [] }
        return signs.signs.filter { !$0.layer.isHidden }.map { sign in
            let picture = sign.layer.frame.offsetBy(dx: signs.layer.position.x + view.frame.minX, dy: signs.layer.position.y + view.frame.minY)
            return CGRect(x: picture.midX - EarlyMarksLayer.triangle.width / 2, y: picture.minY + EarlyMarksLayer.topGap,
                          width: EarlyMarksLayer.triangle.width, height: EarlyMarksLayer.triangle.height)
        }
    }

    private func assertAt(_ rects: [CGRect], _ rights: [CGFloat], _ message: String, line: UInt = #line) {
        XCTAssertEqual(rects.count, rights.count, message, line: line)
        for (rect, right) in zip(rects, rights) {
            // On whole pixels: half a pixel off at most.
            XCTAssertEqual(rect.maxX, right - 4, accuracy: 0.2501, message, line: line)
            XCTAssertEqual(rect.minY, 2, accuracy: 0.001, message, line: line)
            XCTAssertEqual(rect.size, CGSize(width: 9, height: 7), message, line: line)
        }
    }

    // MARK: No marks

    /// Without marks (an empty board; one with another page's marks) the paper has no layer of its own through a scroll, a new
    /// window, a pinch and another page, and asks for the redraws 1.8 asked for (the numbers are those of 1.8's code).
    func testWithoutMarksThePaperIsAsIn18() throws {
        let page = week(monday), next = week(monday.adding(days: 7))
        let other = EarlyMarksBoard()
        other.set(pageId: "w-2001-01-01", marks: [mark(2, 100, on: page)])
        for board in [EarlyMarksBoard(), other] {
            let view = paper(try content(page), board)
            var counts = [view.displayRequestCount]
            scroll(view, y: 480)
            counts.append(view.displayRequestCount)
            for y in stride(from: CGFloat(480), through: 900, by: 10) { scroll(view, y: y) }
            counts.append(view.displayRequestCount)
            scroll(view, y: 2_000)
            counts.append(view.displayRequestCount)
            scroll(view, y: 2_000, zoom: 0.8, live: true)
            scroll(view, y: 2_000, zoom: 0.8)
            counts.append(view.displayRequestCount)
            view.content = try content(next)
            view.span = PaperSpan(pages: [try content(page), try content(next)], bands: [page.allDayBand, next.allDayBand], focus: 0)
            scroll(view, y: 480)
            counts.append(view.displayRequestCount)
            XCTAssertEqual(counts.map { $0 - counts[0] }, [0, 1, 1, 2, 3, 6])
            XCTAssertNil(view.layer.sublayers)
            XCTAssertNil(view.earlySigns)
        }
    }

    /// A view that is never shown (the PDF's own paper) makes no layer whatever the board holds.
    func testAViewNeverShownHasNoSigns() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(2, 100, on: page)])
        let view = paper(try content(page), board)
        board.set(pageId: page.pageId, marks: [mark(3, 100, on: page)])
        XCTAssertNil(view.earlySigns)
        XCTAssertNil(view.layer.sublayers)
    }

    /// Once 24:00 has gone up past the top edge only the free memo is on the screen: no sign there, where no column is in sight and it would
    /// seem to speak of the memo's lines. Back with the hours.
    func testNoSignOverTheFreeMemoAlone() throws {
        let board = EarlyMarksBoard(), week = week(monday), day = day
        board.set(pageId: week.pageId, marks: [mark(2, 100, on: week)])
        board.set(pageId: day.pageId, marks: [EarlyMarks.Mark(day: monday, rightX: 660, topY: 100), EarlyMarks.Mark(day: monday, rightX: 1_000, topY: 0)])
        for (page, midnight, signs) in [(week, 1_920, 1), (day, 2_400, 2)] as [(any PageLayout, CGFloat, Int)] {
            let view = paper(try content(page), board)
            for (y, count) in [(midnight - 10, signs), (midnight, 0), (6_000, 0), (midnight - 200, signs)] {
                scroll(view, y: y)
                XCTAssertEqual(lit(view).count, count, "\(page.kind) at \(y)")
            }
        }
    }

    // MARK: The place

    /// At every zoom the same size, 2 pt under the top edge and 4 pt inside the column's right end, wherever the paper is scrolled.
    func testThePlaceAtThreeZooms() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(0, 100, on: page), mark(4, 400, on: page)])
        let view = paper(try content(page), board)
        for zoom in [0.256, 0.5, 1.3] as [CGFloat] {
            for (x, y) in [(0, 480), (0, 500), (37, 731.3), (300, 1_900)] as [(CGFloat, CGFloat)] {
                scroll(view, x: x, y: y, zoom: zoom)
                assertAt(lit(view), [0, 4].map { (page.columnFrame($0).maxX - x) * zoom }, "zoom \(zoom) at \(x), \(y)")
            }
        }
    }

    /// The day page's two columns.
    func testThePlaceOnADay() throws {
        let page = day, board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [EarlyMarks.Mark(day: monday, rightX: 660, topY: 100), EarlyMarks.Mark(day: monday, rightX: 1_000, topY: 0)])
        let view = paper(try content(page), board)
        scroll(view, y: 700)
        assertAt(lit(view), [330, 500], "the hours and the memo")
        // Narrower than the area, in its middle.
        view.show(visible: CGRect(x: -100, y: 350, width: 700, height: 500), zoom: 0.5, contentSize: CGSize(width: 500, height: page.size.height / 2))
        assertAt(lit(view), [430, 600], "in the middle")
    }

    /// A day page made so large that the hours' right end is out of sight: their sign waits at the screen's right end and goes back
    /// to the column's when that is in sight. The memo's comes when there is room for it in its column. A week's columns, never
    /// half as wide as the screen here, keep their signs at their ends.
    func testAWideColumnKeepsItsSignInSight() throws {
        let page = day, board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [EarlyMarks.Mark(day: monday, rightX: 660, topY: 100), EarlyMarks.Mark(day: monday, rightX: 1_000, topY: 0)])
        let view = paper(try content(page), board), zoom: CGFloat = 1.3
        // The hours end at 858 pt, the page at 1,300; the area is 700 wide.
        for (x, hours, memo) in [(0, 700, 1_300), (100, 700, 1_170), (130, 689, 1_131), (136, 681.2, 700), (300, 468, 700), (460, 260, 700), (461.5, 258, 700)] as [(CGFloat, CGFloat, CGFloat)] {
            scroll(view, x: x, y: 700, zoom: zoom)
            assertAt(lit(view), [hours, memo], "at \(x)")
        }
        let wide = week(monday)
        board.set(pageId: wide.pageId, marks: [mark(2, 100, on: wide)])
        view.content = try content(wide)
        scroll(view, x: 0, y: 700, zoom: 1.3)
        assertAt(lit(view), [wide.columnFrame(2).maxX * 1.3], "a week")
    }

    /// On joined pages each page's signs are at its own place; a page off the board has none.
    func testThePlaceOnJoinedPages() throws {
        let pages = (0..<3).map { week(monday.adding(days: 7 * $0)) }, board = EarlyMarksBoard()
        board.set(pageId: pages[0].pageId, marks: [mark(6, 100, on: pages[0])])
        board.set(pageId: pages[2].pageId, marks: [mark(1, 100, on: pages[2])])
        let view = paper(try content(pages[1]), board)
        view.span = PaperSpan(pages: try pages.map { try content($0) }, bands: pages.map(\.allDayBand), focus: 1)
        scroll(view, x: 1_400, y: 480, zoom: 0.4)
        assertAt(lit(view), [0, (1_400 + pages[2].columnFrame(1).maxX) * 0.4], "three weeks, the middle one at the left end")
    }

    // MARK: Lit and hidden

    /// Pulled down until the thing is in sight the sign goes, each column's own; scrolled up again it is back.
    func testItGoesWhenTheThingIsInSight() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(0, 100, on: page), mark(4, 400, on: page)])
        let view = paper(try content(page), board)
        for (y, expected) in [(480, 2), (402, 2), (401, 1), (400, 1), (101.5, 1), (101, 0), (0, 0), (-60, 0), (101.5, 1), (480, 2), (1_900, 2), (7_000, 0)] as [(CGFloat, Int)] {
            scroll(view, y: y)
            XCTAssertEqual(lit(view).count, expected, "at \(y)")
        }
    }

    /// During a pinch the signs are hidden; at its end they are back at their size.
    func testHiddenDuringAPinch() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(4, 100, on: page)])
        let view = paper(try content(page), board)
        scroll(view, y: 480)
        XCTAssertEqual(lit(view).count, 1)
        for zoom in [0.5, 0.6, 0.9] as [CGFloat] {
            scroll(view, y: 480, zoom: zoom, live: true)
            XCTAssertEqual(lit(view).count, 0, "\(zoom)")
        }
        // Marks that come meanwhile wait too.
        board.set(pageId: page.pageId, marks: [mark(4, 100, on: page), mark(5, 100, on: page)])
        XCTAssertEqual(lit(view).count, 0)
        scroll(view, y: 480, zoom: 0.9)
        assertAt(lit(view), [4, 5].map { page.columnFrame($0).maxX * 0.9 }, "after the pinch")
    }

    /// The board's change is taken at once, for the pages shown only; the layer goes with the last mark.
    func testTheBoardsChanges() throws {
        let page = week(monday), next = week(monday.adding(days: 7)), board = EarlyMarksBoard()
        let view = paper(try content(page), board)
        scroll(view, y: 480)
        XCTAssertNil(view.earlySigns)
        board.set(pageId: next.pageId, marks: [mark(1, 100, on: next)])
        XCTAssertNil(view.earlySigns, "another page's")
        board.set(pageId: page.pageId, marks: [mark(2, 100, on: page)])
        assertAt(lit(view), [page.columnFrame(2).maxX * 0.5], "it came")
        board.set(pageId: page.pageId, marks: [mark(2, 100, on: page), mark(3, 470, on: page)])
        assertAt(lit(view), [2, 3].map { page.columnFrame($0).maxX * 0.5 }, "one more")
        board.set(pageId: page.pageId, marks: [mark(3, 470, on: page)])
        assertAt(lit(view), [page.columnFrame(3).maxX * 0.5], "one less")
        XCTAssertEqual(view.earlySigns?.layer.sublayers?.count, 1)
        view.content = try content(next)
        scroll(view, y: 480)
        assertAt(lit(view), [next.columnFrame(1).maxX * 0.5], "the other page")
        board.removeAll()
        XCTAssertNil(view.earlySigns)
        XCTAssertEqual(view.layer.sublayers?.count ?? 0, 0)
        let own = EarlyMarksBoard()
        own.set(pageId: next.pageId, marks: [mark(5, 100, on: next)])
        view.earlyBoard = own
        assertAt(lit(view), [next.columnFrame(5).maxX * 0.5], "another board")
    }

    // MARK: What it costs

    /// Signs that come, move, go and are hidden ask for no redraw of the paper, and a scroll moves one layer: neither the signs'
    /// own layers nor their picture change while the same ones are lit.
    func testThePaperIsNeverDrawnAgain() throws {
        let page = week(monday), board = EarlyMarksBoard()
        let view = paper(try content(page), board)
        scroll(view, y: 480)
        let count = view.displayRequestCount
        board.set(pageId: page.pageId, marks: (0..<7).map { mark($0, 100, on: page) })
        XCTAssertEqual(view.displayRequestCount, count)
        XCTAssertEqual(lit(view).count, 7)
        let signs = try XCTUnwrap(view.earlySigns)
        let layers = signs.signs.map(\.layer), places = layers.map(\.position)
        let picture = try XCTUnwrap(layers[0].contents) as AnyObject
        for y in stride(from: CGFloat(480), through: 700, by: 7) { scroll(view, x: y / 10, y: y) }
        XCTAssertEqual(view.displayRequestCount, count, "inside the window")
        XCTAssertTrue(zip(signs.signs.map(\.layer), layers).allSatisfy { $0 === $1 })
        XCTAssertEqual(layers.map(\.position), places)
        XCTAssertTrue(layers.allSatisfy { ($0.contents as AnyObject) === picture }, "one picture for all")
        scroll(view, y: 100)
        XCTAssertEqual(lit(view).count, 0)
        board.removeAll()
        XCTAssertEqual(view.displayRequestCount, count)
        for layer in [signs.layer] + layers {
            for key in ["position", "hidden", "contents", "sublayers", "onOrderIn", "onOrderOut"] {
                XCTAssertTrue(layer.actions?[key] is NSNull, "\(key) is not animated")
            }
        }
    }

    // MARK: Over the paper, under the ink

    /// Over the items' and the events' layers also when those come later; the signs take no touch, and the canvas lies over them.
    func testOverTheItemsAndUnderTheCanvas() throws {
        let page = week(monday), board = EarlyMarksBoard(), items = PaperItemsBoard()
        board.set(pageId: page.pageId, marks: [mark(4, 100, on: page)])
        let view = paper(try content(page), board)
        view.itemsBoard = items
        let container = InkCanvasContainerView(paperView: view)
        container.frame = CGRect(origin: .zero, size: area)
        container.layoutIfNeeded()
        scroll(view, y: 480)
        let place = try XCTUnwrap(PaperItems.place(paperRect: CGRect(x: 800, y: 450, width: 300, height: 200), layout: page))
        items.set(pageId: page.pageId, items: [PaperItem(id: UUID().uuidString.lowercased(), kind: .text, cell: place.cell, rect: place.rect, t: 1,
                                                         day: place.day, text: "a label")])
        view.layoutIfNeeded()
        let signs = try XCTUnwrap(view.earlySigns?.layer)
        XCTAssertGreaterThan(view.layer.sublayers?.count ?? 0, 1)
        XCTAssertTrue(view.layer.sublayers?.allSatisfy { $0 === signs || $0.zPosition < signs.zPosition } ?? false)
        let rect = try XCTUnwrap(lit(view).first), point = CGPoint(x: rect.midX, y: rect.midY)
        XCTAssertNil(view.hitTest(container.convert(point, to: view), with: nil))
        let hit = container.hitTest(point, with: nil)
        board.removeAll()
        XCTAssertTrue(container.hitTest(point, with: nil) === hit, "the same view with the sign and without")
        XCTAssertLessThan(try XCTUnwrap(container.subviews.firstIndex(of: view)), try XCTUnwrap(container.subviews.firstIndex(of: container.canvasView)))
    }

    /// The picture is as sharp as the screen and takes the relief's colours with it; neither asks for more than the relief's redraw.
    func testThePictureFollowsTheScaleAndTheRelief() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(4, 100, on: page)])
        let view = paper(try content(page), board)
        view.contentScaleFactor = 3
        scroll(view, y: 480)
        let layer = try XCTUnwrap(view.earlySigns?.signs.first?.layer)
        XCTAssertEqual(layer.contentsScale, 3)
        let flat = try XCTUnwrap(layer.contents) as AnyObject
        XCTAssertEqual((flat as! CGImage).width, 36)
        let count = view.displayRequestCount
        view.relief = ReliefStyle()
        XCTAssertFalse((layer.contents as AnyObject) === flat)
        XCTAssertEqual(view.displayRequestCount, count + 1)
        view.relief = nil
        XCTAssertTrue((layer.contents as AnyObject) === flat)
    }

    /// The triangle is the paper's second ink and its rim the paper's own colour, each of the look in force.
    func testTheColoursOfThePaperInForce() throws {
        let page = week(monday), board = EarlyMarksBoard()
        board.set(pageId: page.pageId, marks: [mark(4, 100, on: page)])
        let view = paper(try content(page), board)
        view.contentScaleFactor = 2
        scroll(view, y: 480)
        let layer = try XCTUnwrap(view.earlySigns?.signs.first?.layer)
        for (relief, ink, paper) in [(nil, PaperPalette.ink2, PaperPalette.paper), (ReliefStyle(), ReliefInk.ink2, ReliefInk.paper)] as [(ReliefStyle?, UIColor, UIColor)] {
            view.relief = relief
            let picture = try XCTUnwrap(layer.contents) as! CGImage
            // In the middle of the triangle, and just under its lower side.
            assertColour(of: picture, at: CGPoint(x: 6, y: 7), ink)
            assertColour(of: picture, at: CGPoint(x: 6, y: 9.75), paper)
        }
    }

    /// The colour of `picture` (2 pixels to the point) at `point`, within 3 of 255 of `expected`.
    private func assertColour(of picture: CGImage, at point: CGPoint, _ expected: UIColor, line: UInt = #line) {
        var bytes = [UInt8](repeating: 0, count: 4), want: (r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat) = (0, 0, 0, 0)
        let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        let height = CGFloat(picture.height)
        context?.draw(picture, in: CGRect(x: -point.x * 2, y: point.y * 2 + 1 - height, width: CGFloat(picture.width), height: height))
        expected.getRed(&want.r, green: &want.g, blue: &want.b, alpha: &want.a)
        for (got, value) in zip(bytes, [want.r, want.g, want.b, 1]) { XCTAssertEqual(CGFloat(got), value * 255, accuracy: 3, line: line) }
    }
}
