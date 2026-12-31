import InkModel
import Layout
import PencilKit
import XCTest
@testable import TegakiCalendar

/// 1.9 (`WebInkWidth`): the thin lines of the web version are on the canvas, on the pictures and on the PDF, their stored widths are not touched, and
/// nothing else is drawn another way.
@MainActor
final class WebInkWidthTests: XCTestCase {
    private let pageId = "m1-2026-10"
    private let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 10), events: [], inkBottoms: [:], now: Date(timeIntervalSince1970: 1_790_000_000)))

    /// A page of the web version read by the app's own import: a level line for each pen size and pressure, 40 lu apart in the cells of a row.
    private func imported(_ lines: [(tool: String, size: Double, pressure: Double)]) throws -> InkPage {
        var strokes: [String: Any] = [:]
        for (i, line) in lines.enumerated() {
            let x = 230.0 + Double(i % 5) * 200, y = 240.0 + Double(i / 5) * 40
            strokes["w\(i)"] = ["id": "w\(i)", "tool": line.tool, "color": line.tool == "pen" ? "#1f2937" : "#fde047", "size": line.size, "t": 1_760_000_000_000 + i,
                                "pts": (0..<9).flatMap { [x + Double($0) * 15, y, line.pressure] }] as [String: Any]
        }
        let page: [String: Any] = ["v": 1, "pageId": pageId, "updatedAt": 1_760_000_002_000, "deleted": [String: Any](), "strokes": strokes]
        let file: [String: Any] = ["format": "tegaki-web-export", "v": 1, "exportedAt": "2026-10-14T09:41:00.000+09:00", "app": "web/1.0.6", "includesDemo": false, "pages": [page]]
        return try XCTUnwrap(WebImport.convert(WebImport.parse(JSONSerialization.data(withJSONObject: file))).pages.first)
    }

    /// The sizes PencilKit is handed, to two places as the page has them (PencilKit keeps a Float).
    private func handed(_ stroke: InkStroke) -> [CGSize] {
        StrokeGeometry.makePKStroke(stroke, cellOrigin: CGPoint(x: 200, y: 175), avoiding: [:]).path.map {
            CGSize(width: StrokeGeometry.round($0.size.width, places: 2), height: StrokeGeometry.round($0.size.height, places: 2))
        }
    }

    private func kept(_ stroke: InkStroke) -> [CGSize] { stroke.points.map { CGSize(width: $0.sizeW, height: $0.sizeH) } }

    /// The most ink of any pixel of the stroke's picture (0...1), and how many pixels have more than half of it: what the lasso's picture, the cards and the PDF draw.
    private func ink(_ strokes: [InkStroke], scale: CGFloat = 2) throws -> (most: Double, half: Int) {
        let image = try XCTUnwrap(InkSnapshot.image(strokes: strokes, cells: layout.cells, bounds: CGRect(x: 200, y: 175, width: 1000, height: 200), zoom: 1, scale: scale)?.cgImage)
        var alpha = [UInt8](repeating: 0, count: image.width * image.height)
        alpha.withUnsafeMutableBytes { bytes in
            CGContext(data: bytes.baseAddress, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width, space: CGColorSpaceCreateDeviceGray(),
                      bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)?.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        }
        return (Double(alpha.max() ?? 0) / 255, alpha.filter { $0 > 127 }.count)
    }

    func testTheWebsThinLinesAreHandedToPencilKitWideEnoughToBeDrawn() throws {
        let page = try imported([("pen", 2, 0.02), ("pen", 2, 0.24), ("pen", 2, 0.5), ("pen", 2, 1), ("pen", 3.5, 0.05), ("pen", 3.5, 0.24)])
        XCTAssertEqual(page.liveStrokes.count, 6)
        XCTAssertEqual(page.liveStrokes.map { $0.points[0].sizeW }, [0.84, 1.23, 1.7, 2.6, 1.56, 2.16], "as the web version drew them, and as they are kept")
        for stroke in page.liveStrokes {
            XCTAssertEqual(handed(stroke), Array(repeating: CGSize(width: 2.6, height: 2.6), count: 9), stroke.id)
        }
    }

    func testAThinWebLineCanBeSeen() throws {
        let page = try imported([("pen", 2, 0.24), ("pen", 2, 0.5), ("pen", 3.5, 0.05), ("pen", 3.5, 0.24)])
        for stroke in page.liveStrokes {
            let seen = try ink([stroke])
            XCTAssertGreaterThan(seen.most, 0.8, "\(stroke.id), \(stroke.points[0].sizeW)")
            XCTAssertGreaterThan(seen.half, 220, "a line of 120 lu, 2 px each and 1.2 lu wide")
        }
        // Not wider than the web version drew them: beside its middle pen (a mouse), which was always seen.
        let middle = try ink(try imported([("pen", 3.5, 0.5)]).liveStrokes)
        XCTAssertLessThan(try ink([page.liveStrokes[0]]).half, middle.half)
    }

    /// Beside the thin pen lines of the web version every line has its own widths, whatever they are.
    func testOtherLinesAreHandedOverAsTheyAre() throws {
        for stroke in try imported([("pen", 3.5, 0.5), ("pen", 6, 0.24), ("pen", 6, 1), ("highlighter", 18, 0.5), ("highlighter", 1, 0.5)]).liveStrokes {
            XCTAssertEqual(handed(stroke), kept(stroke), stroke.id)
        }
        for dev in [nil, "", "A1B2C3D4-0000-4000-8000-000000000000", "ipad-10"] as [String?] {
            for tool in [InkModel.InkTool.pen, .marker] {
                let points = [0, 0.5, 1.7, 2, 2.67, 3.21, 25.66].enumerated().map { i, w in
                    InkPoint(x: CGFloat(i) * 10, y: 20, dtMs: i * 8, sizeW: w, sizeH: w, opacity: 1, force: 0.5, azimuth: 0.785, altitude: 1.2)
                }
                let stroke = InkStroke(id: "a", cell: .grid, tool: tool, color: "#1f2937", t: 1_790_000_000_000, dev: dev, points: points)
                XCTAssertEqual(handed(stroke), kept(stroke), "\(dev ?? "nil") \(tool)")
            }
        }
    }

    /// Only the width goes up: place, time, opacity, force and angles are the stored ones, so is what the ledger tells the line by.
    func testOnlyTheWidthGoesUp() throws {
        let stroke = try XCTUnwrap(imported([("pen", 2, 0.24)]).liveStrokes.first)
        let pk = StrokeGeometry.makePKStroke(stroke, cellOrigin: CGPoint(x: 200, y: 175), avoiding: [:])
        XCTAssertEqual(pk.path.count, stroke.points.count)
        for (drawn, kept) in zip(pk.path, stroke.points) {
            XCTAssertEqual(drawn.location, CGPoint(x: kept.x, y: kept.y))
            XCTAssertEqual(drawn.timeOffset, Double(kept.dtMs) / 1000, accuracy: 1e-6)
            XCTAssertEqual(drawn.opacity, kept.opacity, accuracy: 0.001)
            XCTAssertEqual(drawn.force, kept.force, accuracy: 0.001)
            XCTAssertEqual(drawn.azimuth, kept.azimuth, accuracy: 0.001)
            XCTAssertEqual(drawn.altitude, kept.altitude, accuracy: 0.001)
        }
        var app = stroke
        app = InkStroke(id: app.id, cell: app.cell, tool: app.tool, color: app.color, t: app.t, dev: "ipad", points: app.points)
        XCTAssertEqual(StrokeGeometry.fingerprint(of: pk), StrokeGeometry.fingerprint(of: StrokeGeometry.makePKStroke(app, cellOrigin: CGPoint(x: 200, y: 175), avoiding: [:])))
    }

    /// What the canvas gives back is no change, and an erase, a lasso's move and ↶ keep the widths that were read.
    func testTheStoredWidthsStayThroughTheCanvas() throws {
        let page = try imported([("pen", 2, 0.24), ("pen", 2, 0.5), ("pen", 3.5, 0.24), ("pen", 3.5, 0.5)])
        let file = try InkPageCodec.encode(page)
        let widths = page.liveStrokes.map { $0.points.map(\.sizeW) }
        let ledger = InkLedger(page: page, layout: layout)
        ledger.deviceId = "ipad"
        // Through a canvas, as PencilKit gives them.
        let canvas = PKCanvasView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        canvas.drawing = ledger.drawing()
        XCTAssertEqual(canvas.drawing.strokes.count, 4)
        XCTAssertTrue(ledger.applyCanvasChange(canvas.drawing).isEmpty)
        XCTAssertEqual(try InkPageCodec.encode(ledger.page), file, "not a byte of the page")

        // A new line beside them is the only change.
        let new = PKStroke(ink: PKInk(.pen, color: .black), path: PKStrokePath(controlPoints: (0..<4).map {
            PKStrokePoint(location: CGPoint(x: 500 + CGFloat($0) * 10, y: 600), timeOffset: Double($0) * 0.01, size: CGSize(width: 3.2, height: 3.2), opacity: 1, force: 1, azimuth: 0, altitude: 1.5)
        }, creationDate: Date(timeIntervalSince1970: 1_790_000_000)))
        let added = ledger.applyCanvasChange(PKDrawing(strokes: canvas.drawing.strokes + [new]))
        XCTAssertEqual(added.added.count, 1)
        XCTAssertEqual(added.removedIds, [])
        XCTAssertEqual(ledger.strokes(ids: page.liveStrokes.map(\.id)), page.liveStrokes)

        // The eraser takes the first; ↶ brings its widths back.
        let erased = ledger.applyCanvasChange(PKDrawing(strokes: Array(ledger.drawing().strokes.filter { ledger.id(of: $0) != "w0" })))
        XCTAssertEqual(erased.removedIds, ["w0"])
        XCTAssertEqual(erased.added.count, 0)
        XCTAssertNotNil(ledger.undo())
        XCTAssertTrue(ledger.applyCanvasChange(ledger.drawing()).isEmpty)
        let back = try XCTUnwrap(ledger.page.liveStrokes.first { $0.dev == WebImport.deviceId && page.strokes[$0.id] == nil })
        XCTAssertEqual(back.points, page.strokes["w0"]?.points)

        // The lasso's copy, drawn as wide as before.
        let moved = ledger.moveStrokes(ids: ["w1", "w2"], by: CGVector(dx: 200, dy: 175))
        XCTAssertEqual(moved.change.added.map { $0.points.map(\.sizeW) }, [widths[1], widths[2]])
        XCTAssertEqual(moved.change.added.map(\.dev), ["web", "web"])
        XCTAssertTrue(ledger.applyCanvasChange(ledger.drawing()).isEmpty)
        for stroke in moved.change.added { XCTAssertEqual(handed(stroke).map(\.width).min(), 2.6) }
        XCTAssertEqual(ledger.page.liveStrokes.count, 5)
    }
}
