import CoreGraphics
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 row 20, brief decision 7, §5.4 the ExportBuilder items test): the PDF of a page carries its
// items. `loadItems` waits for them (`PDFPageItems.load`) before `exportPDF`, which draws them; a page without items comes out
// byte for byte as before (the clock's fields aside), and items loaded for another page are never drawn on this one.

@MainActor
final class ExportBuilderItemsTests: XCTestCase {
    private var base: URL!
    private var builder: ExportBuilder!
    private let wednesday = DayKey(year: 2026, month: 10, day: 7)

    override func setUp() async throws {
        base = FileManager.default.temporaryDirectory.appendingPathComponent("ExportBuilderItemsTests-\(UUID().uuidString)", isDirectory: true)
        let pages = base.appendingPathComponent("ink", isDirectory: true)
        try FileManager.default.createDirectory(at: pages, withIntermediateDirectories: true)
        builder = ExportBuilder(store: InkPageStore(directory: pages), directory: base.appendingPathComponent("export", isDirectory: true))
    }

    override func tearDown() async throws {
        builder = nil
        try? FileManager.default.removeItem(at: base)
    }

    /// The bytes without CoreGraphics's clock fields (as ExportBuilderTests).
    private static func stableBytes(_ data: Data) -> Data {
        guard var text = String(data: data, encoding: .isoLatin1) else { return data }
        for pattern in ["/CreationDate\\s*\\(D:[^)]*\\)", "/ModDate\\s*\\(D:[^)]*\\)", "/ID\\s*\\[[^\\]]*\\]"] {
            text = text.replacingOccurrences(of: pattern, with: "", options: .regularExpression)
        }
        return text.data(using: .isoLatin1) ?? data
    }

    private var layout: DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: wednesday, events: [], inkBottoms: [:], now: Date(timeIntervalSince1970: 1_791_000_000)))
    }

    private func label(_ text: String, n: Int = 1) -> PaperItem {
        PaperItem(id: ItemHitTests.id(n), kind: .text, cell: "grid", rect: CGRect(x: 120, y: 300, width: 192, height: 60),
                  t: 1_791_000_000_000, dev: "tests", text: text)
    }

    private func pageWithLabel() -> InkPage {
        let item = label("PDF")
        return PaperItemEdit.add(item.jsonValue, id: item.id, to: InkPage(pageId: layout.pageId), now: item.t)
    }

    private func export(_ page: InkPage) throws -> Data {
        let result = try builder.exportPDF(paper: .day(DayPaperContent(layout: layout)), page: page, kind: .day, focus: wednesday)
        return Self.stableBytes(try Data(contentsOf: result.url))
    }

    func testLoadedItemsAreDrawnInThePDF() async throws {
        let page = pageWithLabel()
        let without = try export(page)
        await builder.loadItems(page: page, layout: layout, source: nil)
        XCTAssertEqual(builder.itemsPageId, page.pageId)
        XCTAssertEqual(builder.items?.items.map(\.id), [ItemHitTests.id(1)])
        let with = try export(page)
        XCTAssertNotEqual(with, without, "the label is drawn")
        // Passed directly, the same.
        let items = try XCTUnwrap(builder.items)
        let direct = try builder.exportPDF(paper: .day(DayPaperContent(layout: layout)), page: page, kind: .day, focus: wednesday,
                                           items: items)
        XCTAssertEqual(Self.stableBytes(try Data(contentsOf: direct.url)), with)
    }

    func testAPageWithoutItemsIsTheSameBytes() async throws {
        let empty = InkPage(pageId: layout.pageId)
        let before = try export(empty)
        await builder.loadItems(page: empty, layout: layout, source: nil)
        XCTAssertNil(builder.items)
        XCTAssertNil(builder.itemsPageId)
        XCTAssertEqual(try export(empty), before)
    }

    func testItemsOfAnotherPageAreNotDrawn() async throws {
        let day8 = DayKey(year: 2026, month: 10, day: 8)
        let otherLayout = DayLayoutEngine.layout(DayLayoutInput(day: day8, events: [], inkBottoms: [:],
                                                                now: Date(timeIntervalSince1970: 1_791_000_000)))
        let other = InkPage(pageId: otherLayout.pageId)
        func exportOther() throws -> Data {
            let result = try builder.exportPDF(paper: .day(DayPaperContent(layout: otherLayout)), page: other, kind: .day, focus: day8)
            return Self.stableBytes(try Data(contentsOf: result.url))
        }
        let plain = try exportOther()
        await builder.loadItems(page: pageWithLabel(), layout: layout, source: nil)
        XCTAssertNotNil(builder.items)
        XCTAssertEqual(try exportOther(), plain, "the loaded items belong to another page")
    }
}
