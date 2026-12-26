import InkModel
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.10, §3.19): the frame of a picture that is not here. Close up it was one picture as big as the
// window, for an empty sheet with a dashed line: thirty of them on one place took 395 MB. A big one is drawn in pieces.

@MainActor
final class PaperItemFrameTests: XCTestCase {
    private let window = CGRect(x: 0, y: 0, width: 1_024, height: 1_366)
    private let scale: CGFloat = 2

    private func layer(_ kind: PaperItemKind = .photo, lu: CGSize, at origin: CGPoint, zoom: CGFloat,
                       _ status: PaperItemImageStatus = .loading) -> PaperItemLayer {
        let layer = PaperItemLayer()
        show(.missing(status), in: layer, kind, lu: lu, at: origin, zoom: zoom)
        return layer
    }

    private func show(_ picture: PaperItemLayer.Picture, in layer: PaperItemLayer, _ kind: PaperItemKind = .photo, lu: CGSize,
                      at origin: CGPoint, zoom: CGFloat, over: Bool = true) {
        let rect = CGRect(origin: .zero, size: lu)
        let item = PaperItem(id: "00000000-0000-4000-8000-000000000001", kind: kind, cell: "memo", rect: rect, t: 1,
                             img: String(repeating: "a", count: 64))
        layer.update(PaperItemPlacement(pageId: "2028-02-m", slot: 0, item: item, pageRect: rect, rect: rect),
                     frame: CGRect(x: origin.x, y: origin.y, width: lu.width * zoom, height: lu.height * zoom),
                     window: window, zoom: zoom, scale: scale, picture: picture, over: over)
    }

    private func display(_ layer: CALayer) {
        layer.displayIfNeeded()
        layer.sublayers?.forEach(display)
    }

    /// The pixels of the pictures this layer and the ones in it made.
    private func pixels(_ layer: CALayer) -> CGFloat {
        let own = layer.contents == nil ? 0 : layer.bounds.width * layer.bounds.height * layer.contentsScale * layer.contentsScale
        return (layer.sublayers ?? []).reduce(own) { $0 + pixels($1) }
    }

    private func bitmap(_ size: CGSize, _ draw: (CGContext) -> Void) throws -> Data {
        let width = Int((size.width * scale).rounded()), height = Int((size.height * scale).rounded())
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: scale, y: -scale)
        draw(context)
        return Data(bytes: try XCTUnwrap(context.data), count: width * height * 4)
    }

    /// The layer with its pieces, and the frame drawn at once, must be the same picture.
    private func assertTheOnePicture(_ layer: PaperItemLayer, _ words: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let pieces = try bitmap(layer.bounds.size) { context in
            for piece in layer.sublayers ?? [] {
                context.saveGState()
                context.translateBy(x: piece.frame.minX, y: piece.frame.minY)
                context.clip(to: piece.bounds)
                if let color = piece.backgroundColor {
                    context.setFillColor(color)
                    context.fill(piece.bounds)
                }
                piece.draw(in: context)
                context.restoreGState()
            }
        }
        let one = try bitmap(layer.bounds.size) { layer.draw(in: $0) }
        // As whole blocks of memory: byte by byte in a loop this took over a minute.
        XCTAssertTrue(pieces == one, words, file: file, line: line)
        let values = one.withUnsafeBytes { bytes in (0...255).filter { memchr(bytes.baseAddress!, Int32($0), bytes.count) != nil }.count }
        XCTAssertGreaterThan(values, 5, "nothing is drawn: \(words)", file: file, line: line)
    }

    func testABigFrameTakesLittleMemory() {
        for (origin, zoom) in [(CGPoint(x: -300, y: -500), CGFloat(4)), (CGPoint(x: 20, y: 30), 1.5), (CGPoint(x: 40, y: -90), 2.6)] {
            for status in [PaperItemImageStatus.loading, .notArrived, .missingInCloud] {
                let layer = self.layer(lu: CGSize(width: 600, height: 800), at: origin, zoom: zoom, status)
                display(layer)
                XCTAssertNil(layer.contents, "a picture of the whole layer")
                let whole = layer.bounds.width * layer.bounds.height * scale * scale
                XCTAssertGreaterThan(whole, 2_000_000)
                XCTAssertGreaterThan(pixels(layer), 0)
                XCTAssertLessThan(pixels(layer), whole / 10, "\(status) at \(zoom)")
            }
        }
    }

    func testThePiecesAreTheOnePicture() throws {
        let sizes = [CGSize(width: 600, height: 800), CGSize(width: 333, height: 217), CGSize(width: 90, height: 700)]
        for (n, lu) in sizes.enumerated() {
            for (origin, zoom) in [(CGPoint(x: 0, y: 0), CGFloat(2)), (CGPoint(x: -300, y: -500), 4), (CGPoint(x: 612, y: 40), 3.5), (CGPoint(x: -40, y: 900), 3)] {
                for (kind, status) in [(PaperItemKind.photo, PaperItemImageStatus.loading), (.photo, .notArrived), (.pdf, .missingInCloud)] {
                    let layer = self.layer(kind, lu: lu, at: origin, zoom: zoom, status)
                    guard !layer.isHidden else { continue }
                    try assertTheOnePicture(layer, "size \(n) at \(origin), zoom \(zoom), \(kind) \(status)")
                }
            }
        }
    }

    func testASmallFrameIsOnePiece() throws {
        let layer = self.layer(lu: CGSize(width: 120, height: 160), at: CGPoint(x: 10.3, y: 20.6), zoom: 1, .notArrived)
        XCTAssertEqual(layer.sublayers?.count, 1)
        let piece = try XCTUnwrap(layer.sublayers?.first).frame
        XCTAssertEqual(piece.width, layer.bounds.width, accuracy: 0.001)
        XCTAssertEqual(piece.height, layer.bounds.height, accuracy: 0.001)
        try assertTheOnePicture(layer, "one piece")
    }

    func testANewStatusIsDrawnAndThePiecesGoWithTheFrame() throws {
        let lu = CGSize(width: 600, height: 800), origin = CGPoint(x: 20, y: 30)
        let layer = self.layer(lu: lu, at: origin, zoom: 2)
        display(layer)
        XCTAssertEqual(layer.sublayers?.filter { $0.needsDisplay() }.count, 0)
        show(.missing(.missingInCloud), in: layer, lu: lu, at: origin, zoom: 2)
        XCTAssertEqual(layer.placeholderStatus, .missingInCloud)
        XCTAssertEqual(layer.sublayers?.filter { $0.backgroundColor == nil && !$0.needsDisplay() }.count, 0, "an old piece stays")
        try assertTheOnePicture(layer, "the new status")
        // Smaller: one piece again.
        show(.missing(.missingInCloud), in: layer, lu: lu, at: origin, zoom: 0.3)
        XCTAssertEqual(layer.sublayers?.count, 1)
        show(.missing(.missingInCloud), in: layer, lu: lu, at: origin, zoom: 2)
        let picture = try XCTUnwrap(UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }.cgImage)
        show(.image(picture), in: layer, lu: lu, at: origin, zoom: 2)
        XCTAssertNotNil(layer.shownImage)
        XCTAssertEqual(layer.sublayers?.count, 1, "the picture alone")
        // Off the window nothing is kept.
        let other = self.layer(lu: lu, at: origin, zoom: 2)
        show(.none, in: other, lu: lu, at: CGPoint(x: 5_000, y: 0), zoom: 2, over: false)
        XCTAssertTrue(other.isHidden)
        XCTAssertEqual(other.sublayers?.count ?? 0, 0)
    }
}
