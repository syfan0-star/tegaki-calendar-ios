import CoreGraphics
import XCTest
@_spi(SpanLedger) @testable import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §3.4, R17): what says that only a page's items changed (`hasSameInk`), the union of a page with what
/// a canvas made of an older state of it (`adding(canvas:)`), and the window a canvas may keep (`keepingItems(of:)`).
final class SpanItemsTests: XCTestCase {
    private let w16 = "w-2026-11-16"
    private let w23 = "w-2026-11-23"

    private func stroke(_ id: String, x: Double = 10, t: Int = 1_000) -> InkStroke {
        let points = (0..<3).map { InkPoint(x: x + Double($0), y: 20, dtMs: $0 * 8, sizeW: 3, sizeH: 3, opacity: 1, force: 0.5, azimuth: 0, altitude: 1) }
        return InkStroke(id: id, cell: .grid, tool: .pen, color: "#1f2937", t: t, points: points)
    }

    private func item(_ text: String) -> JSONValue { .object(["tool": .string("photo"), "x": .string(text)]) }

    private func page(_ strokes: [String], on id: String = "w-2026-11-16", items: [String] = [], gone: [String] = [], at: Int = 2_000) -> InkPage {
        var page = InkPage.empty(pageId: id)
        for s in strokes { page.add(stroke(s)) }
        for i in items { page.unknownStrokes[i] = item(i) }
        for g in gone { page.deleted[g] = 1_500 }
        page.updatedAt = at
        return page
    }

    func testSameInkLooksAtTheLiveStrokesOnly() {
        let base = page(["a", "b"], items: ["i"])
        XCTAssertTrue(base.hasSameInk(as: page(["b", "a"], items: ["j"], gone: ["i", "z"], at: 9)), "items, tombstones and the time are not ink")
        XCTAssertFalse(base.hasSameInk(as: page(["a"])))
        XCTAssertFalse(page(["a"]).hasSameInk(as: base))
        XCTAssertFalse(base.hasSameInk(as: page(["a", "c"])))
        var other = base
        other.strokes["b"] = stroke("b", x: 11)
        XCTAssertFalse(base.hasSameInk(as: other), "the same id, other points")
        var erased = base
        erased.deleted["b"] = 5
        XCTAssertFalse(base.hasSameInk(as: erased), "a stroke that is a tombstone too is not live")
        XCTAssertTrue(erased.hasSameInk(as: page(["a"])))
    }

    /// The same rounds at every run (SplitMix64).
    private struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
            z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
            return z ^ (z >> 31)
        }
    }

    /// `adding(canvas:)` is the merge, for every mix of strokes, items and tombstones on both sides, also one id with two
    /// contents; and `moreInk` tells whether the union's ink is the canvas's.
    func testAddingTheCanvasIsTheMerge() {
        var random = Seeded(state: 0x17_2A_5C)
        for round in 0..<2_000 {
            func side() -> InkPage {
                var page = InkPage.empty(pageId: w16)
                for n in 0..<8 {
                    switch Int.random(in: 0..<6, using: &random) {
                    case 0, 1: page.strokes["s\(n)"] = stroke("s\(n)", x: Bool.random(using: &random) ? 10 : Double(Int.random(in: 10...12, using: &random)))
                    case 2: page.deleted["s\(n)"] = Int.random(in: 1...3, using: &random)
                    default: break
                    }
                    switch Int.random(in: 0..<6, using: &random) {
                    case 0, 1: page.unknownStrokes["i\(n)"] = item(Bool.random(using: &random) ? "a" : "b")
                    case 2: page.deleted["i\(n)"] = Int.random(in: 1...3, using: &random)
                    default: break
                    }
                }
                if Bool.random(using: &random) { page.unknown["k"] = .string(Bool.random(using: &random) ? "a" : "b") }
                page.updatedAt = Int.random(in: 0...5, using: &random)
                page.v = Int.random(in: 1...2, using: &random)
                return page
            }
            let (mine, canvas) = (side(), side())
            let merged = InkPage.merge(mine, canvas), made = mine.adding(canvas: canvas)
            XCTAssertEqual(made.page, merged, "round \(round)")
            XCTAssertEqual(made.moreInk, !merged.hasSameInk(as: canvas), "round \(round)")
        }
    }

    private func window(_ pages: [InkPage]) -> SpanVirtualPage {
        SpanComposer.compose(pages, plan: SpanPlan(kind: .week, weekStart: .monday, deviceClass: .iPad11, orientation: .portrait))
    }

    /// Only the items changed: the window has the canvas's items and tombstones, so the canvas finds nothing that differs. Other
    /// ink, other pages, no canvas yet, or something only the canvas has: the window as it is.
    func testTheWindowKeepsTheCanvassItemsWhileTheInkIsTheSame() {
        let next = page(["n"], on: w23, items: ["m"])
        let canvas = window([page(["a", "b"], items: ["i"], gone: ["old"]), next])
        let rows: [(String, [InkPage], Bool)] = [
            ("added", [page(["a", "b"], items: ["i", "j"], gone: ["old"], at: 3_000), next], true),
            ("moved", [page(["a", "b"], items: ["j"], gone: ["old", "i"], at: 3_000), next], true),
            ("deleted, on both pages", [page(["a", "b"], gone: ["old", "i"], at: 3_000), page(["n"], on: w23, gone: ["m"])], true),
            ("a stroke came", [page(["a", "b", "c"], items: ["j"], gone: ["old", "i"]), next], false),
            ("a stroke went", [page(["a"], items: ["j"], gone: ["old", "i", "b"]), next], false),
            ("emptied from outside", [page([], at: 0), next], false),
            ("an item gone without a tombstone", [page(["a", "b"], gone: ["old"]), next], false),
            ("a tombstone gone", [page(["a", "b"], items: ["i", "j"]), next], false),
            ("a page less", [page(["a", "b"], items: ["i", "j"], gone: ["old"])], false),
        ]
        for (what, pages, kept) in rows {
            let made = window(pages), given = made.keepingItems(of: canvas)
            XCTAssertEqual(given.ledgerPage.contentDiffers(from: canvas.ledgerPage), !kept, what)
            XCTAssertEqual(given.ledgerPage.updatedAt, made.ledgerPage.updatedAt, what)
            if !kept { XCTAssertEqual(given, made, "\(what): as it is") }
            XCTAssertEqual(made.keepingItems(of: nil), made, what)
            // What the safety net would read from the canvas brings nothing to the pages while the window was kept.
            if kept {
                for page in pages {
                    let merged = InkPage.merge(page, SpanComposer.extract(pageId: page.pageId, from: canvas.with(ledgerPage: given.ledgerPage)))
                    XCTAssertFalse(merged.contentDiffers(from: page), what)
                }
            }
        }
        XCTAssertEqual(canvas.keepingItems(of: canvas), canvas)
    }
}
