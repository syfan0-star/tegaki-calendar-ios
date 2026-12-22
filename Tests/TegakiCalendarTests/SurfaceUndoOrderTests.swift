import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.10, §5.4 SurfaceUndoOrderTests; RF-28, 0r-54; role F): ↶ ↷ as one line across the surfaces.
// Written on the paper, then the band, then a card's margin, then an item: ↶ takes them back newest first, each with its own
// surface's undo; ↷ redoes in the opposite order; a new write drops what was taken back; closing the card takes its margin's
// entries off the line.

@MainActor
final class SurfaceUndoOrderTests: XCTestCase {
    func testUndoGoesNewestFirstAcrossTheSurfaces() {
        var order = SurfaceUndoOrder()
        for surface in [UndoSurface.paper, .band, .margin("ec-1"), .items] { order.wrote(on: surface) }
        var taken: [UndoSurface] = []
        while let surface = order.undo(canUndo: { _ in true }) { taken.append(surface) }
        XCTAssertEqual(taken, [.items, .margin("ec-1"), .band, .paper])
        var redone: [UndoSurface] = []
        while let surface = order.redo(canRedo: { _ in true }) { redone.append(surface) }
        XCTAssertEqual(redone, [.paper, .band, .margin("ec-1"), .items])
    }

    func testANewWriteDropsTheRedo() {
        var order = SurfaceUndoOrder()
        order.wrote(on: .paper)
        order.wrote(on: .band)
        XCTAssertEqual(order.undo(canUndo: { _ in true }), .band)
        order.wrote(on: .items)
        XCTAssertNil(order.redo(canRedo: { _ in true }))
        XCTAssertEqual(order.undone, [])
    }

    func testClosingTheCardTakesItsMarginOff() {
        var order = SurfaceUndoOrder()
        for surface in [UndoSurface.paper, .margin("ec-1"), .band, .margin("ec-1"), .margin("dc-2")] { order.wrote(on: surface) }
        order.cardClosed(margin: "ec-1")
        XCTAssertEqual(order.done, [.paper, .band, .margin("dc-2")])
        order.cardClosed()
        XCTAssertEqual(order.done, [.paper, .band])
        XCTAssertEqual(order.undo(canUndo: { _ in true }), .band, "never a closed card's stroke")
    }

    /// An entry whose surface can no longer undo (its own stack was emptied) is skipped.
    func testASurfaceThatCannotUndoIsSkipped() {
        var order = SurfaceUndoOrder()
        order.wrote(on: .paper)
        order.wrote(on: .items)
        XCTAssertEqual(order.nextUndo { $0 != .items }, .paper)
        XCTAssertEqual(order.undo { $0 != .items }, .paper)
        XCTAssertNil(order.undo { _ in true })
    }

    /// The book calls each surface's own undo in the line's order.
    func testTheBookCallsTheSurfacesUndo() {
        let book = SurfaceUndoBook()
        var log: [String] = []
        func handlers(_ name: String) -> SurfaceUndoHandlers {
            SurfaceUndoHandlers(canUndo: { true }, canRedo: { true }, undo: { log.append("undo \(name)") }, redo: { log.append("redo \(name)") })
        }
        book.register(.paper, handlers("paper"))
        book.register(.margin("ec-1"), handlers("margin"))
        book.register(.items, handlers("items"))
        book.wrote(on: .paper)
        book.wrote(on: .margin("ec-1"))
        book.wrote(on: .items)
        XCTAssertTrue(book.canUndo)
        book.undo()
        book.undo()
        book.redo()
        XCTAssertEqual(log, ["undo items", "undo margin", "redo margin"])
        book.cardClosed()
        book.undo()
        XCTAssertEqual(log.last, "undo paper", "the margin left with the card")
        XCTAssertFalse(book.undo())
        XCTAssertFalse(book.canUndo)
    }
}
