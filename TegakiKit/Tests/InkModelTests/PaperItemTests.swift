import XCTest
import Foundation
import CoreGraphics
import InkModel

/// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.3, §3.4, §4.2, §5.4; 0q-7, 0q-8, 0q-21, 0q-54): the shape of an item (`PaperItem`), its
/// edits (`PaperItemEdit`), the compat-span-17 fixtures as 1.7's Kit reads them, and MP-3 (§3.18): pages with items merged
/// (a late clock, two copies at once, tombstones) and their round trip. RI-1, RI-3, RI-4, RI-6, RI-22, RI-23 and RI-34 fail here.
final class PaperItemTests: XCTestCase {
    private let now: Int64 = 1_791_700_000_000
    private let a = "0f0e0d0c-0b0a-4000-8000-00000000000a"
    private let b = "0f0e0d0c-0b0a-4000-8000-00000000000b"
    private let c = "0f0e0d0c-0b0a-4000-8000-00000000000c"
    private let sha = String(repeating: "ab", count: 32)

    private static let tokyo: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }()

    private static let layoutNow = Date(timeIntervalSince1970: 1_790_000_000)

    private func photo(_ id: String, cell: String = "grid", rect: CGRect = CGRect(x: 100, y: 200, width: 160, height: 120),
                       t: Int64 = 1_791_700_000_000, day: String? = "2028-02-14") -> PaperItem {
        PaperItem(id: id, kind: .photo, cell: cell, rect: rect, t: t, dev: "tests", day: day, img: sha, iw: 4032, ih: 3024, ib: 2_000_000)
    }

    private func label(_ id: String, text: String = "Note", color: String? = "rose", size: Double? = 16, t: Int64 = 1_791_700_000_000) -> PaperItem {
        PaperItem(id: id, kind: .text, cell: "grid", rect: CGRect(x: 40, y: 60, width: 200, height: 50), t: t, dev: "tests",
                  day: "2028-02-14", text: text, color: color, size: size)
    }

    private func object(_ value: JSONValue?) -> [String: JSONValue] {
        value?.objectValue ?? [:]
    }

    private func stroke(_ id: String, cell: CellKey = .grid, x: CGFloat = 30, y: CGFloat = 40, t: Int = 1_791_700_000_000) -> InkStroke {
        let points = (0..<4).map { InkPoint(x: x + CGFloat($0) * 10, y: y, dtMs: $0 * 16, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, dev: "tests", points: points)
    }

    // MARK: - The fixtures

    private static let fixturesFolder = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()   // InkModelTests/
        .deletingLastPathComponent()   // Tests/
        .appendingPathComponent("Fixtures", isDirectory: true)

    private func fixtureData(_ folder: String, _ name: String) throws -> Data {
        try Data(contentsOf: Self.fixturesFolder.appendingPathComponent(folder, isDirectory: true).appendingPathComponent(name))
    }

    private func fixture17(_ name: String) throws -> InkPage {
        try InkPageCodec.decode(fixtureData("compat-span-17", name))
    }

    /// The MANIFEST rows of compat-span-17: (file, fixture, shape).
    private func manifest17() throws -> [(String, Int, String)] {
        let text = try XCTUnwrap(String(data: fixtureData("compat-span-17", "MANIFEST"), encoding: .utf8))
        return text.split(separator: "\n").filter { !$0.hasPrefix("#") }.map { line in
            let parts = line.split(separator: " ").map(String.init)
            return (parts[0], Int(parts[1]) ?? 0, parts[2])
        }
    }

    // MARK: - Keys and kinds

    func testTheKeysAreTheTablesOnlyAndNoneNamesAnEvent() {
        XCTAssertEqual(PaperItem.keys, ["id", "tool", "cell", "rect", "t", "dev", "day", "img", "iw", "ih", "ib", "doc", "db", "page", "pages",
                                        "name", "text", "color", "size"])
        XCTAssertFalse(PaperItem.keys.contains { $0.lowercased().contains("event") || $0.lowercased().contains("calendar") })
        let pdf = PaperItem(id: a, kind: .pdf, cell: "extra", rect: CGRect(x: -12.3, y: 40, width: 150, height: 212.1), t: now, dev: "tests",
                            day: "2028-02-14", img: sha, iw: 1448, ih: 2048, ib: 345_678, doc: String(repeating: "cd", count: 32), db: 1_234_567,
                            page: 2, pages: 9, name: "Handout")
        let keys = Set(object(pdf.jsonValue).keys)
        XCTAssertTrue(keys.isSubset(of: Set(PaperItem.keys)))
        XCTAssertEqual(keys, Set(PaperItem.keys).subtracting(["text", "color", "size"]))
        XCTAssertEqual(Set(object(label(b).jsonValue).keys), Set(PaperItem.keys).subtracting(["img", "iw", "ih", "ib", "doc", "db", "page", "pages", "name"]))
        let bare = PaperItem(id: c, kind: .text, cell: "memo", rect: CGRect(x: 1, y: 2, width: 3, height: 4), t: now, text: "x")
        XCTAssertEqual(Set(object(bare.jsonValue).keys), ["id", "tool", "cell", "rect", "t", "text"], "only the keys that hold a value")
    }

    func testInkToolHasNoItemKind() {
        XCTAssertEqual(InkTool.allCases, [.pen, .marker])
        XCTAssertNil(InkTool(rawValue: "photo"))
        XCTAssertNil(InkTool(rawValue: "pdf"))
        XCTAssertNil(InkTool(rawValue: "text"))
        XCTAssertEqual(PaperItemKind.allCases.map(\.rawValue), ["photo", "pdf", "text"])
    }

    func testEachKindReadsBack() throws {
        let items = [
            photo(a),
            PaperItem(id: b, kind: .pdf, cell: "2028-02-15", rect: CGRect(x: 10, y: 12, width: 110, height: 155.6), t: now + 1, dev: "tests",
                      day: "2028-02-15", img: sha, iw: 1448, ih: 2048, ib: 345_678, doc: String(repeating: "01", count: 32), db: 1_234_567,
                      page: 2, pages: 5, name: "Handout"),
            label(c, text: "line 1\nline 2 歯医者", color: "sky", size: 22),
        ]
        for item in items {
            XCTAssertEqual(PaperItem(id: item.id, json: item.jsonValue), item, item.kind.rawValue)
            let bytes = Data(item.jsonValue.serialized().utf8)
            XCTAssertEqual(PaperItem(id: item.id, json: try JSONValue.parse(bytes)), item, "\(item.kind.rawValue) from its bytes")
        }
        XCTAssertEqual(PaperItem.rectJSON(CGRect(x: 10.04, y: -0.04, width: 0.01, height: 33.35)).serialized(), "[10,0,0.1,33.4]")
    }

    func testTheRequiredKeys() {
        let base = object(photo(a).jsonValue)
        XCTAssertNotNil(PaperItem(id: a, json: .object(base)))
        let broken: [(String, (inout [String: JSONValue]) -> Void)] = [
            ("no tool", { $0["tool"] = nil }), ("tool pen", { $0["tool"] = .string("pen") }), ("tool video", { $0["tool"] = .string("video") }),
            ("no cell", { $0["cell"] = nil }), ("empty cell", { $0["cell"] = .string("") }), ("cell a number", { $0["cell"] = .number(3) }),
            ("no rect", { $0["rect"] = nil }), ("rect of 3", { $0["rect"] = .array([.number(1), .number(2), .number(3)]) }),
            ("rect of 5", { $0["rect"] = .array([.number(1), .number(2), .number(3), .number(4), .number(5)]) }),
            ("rect w 0", { $0["rect"] = .array([.number(1), .number(2), .number(0), .number(4)]) }),
            ("rect h < 0", { $0["rect"] = .array([.number(1), .number(2), .number(3), .number(-4)]) }),
            ("rect NaN", { $0["rect"] = .array([.number(.nan), .number(2), .number(3), .number(4)]) }),
            ("rect infinite", { $0["rect"] = .array([.number(1), .number(.infinity), .number(3), .number(4)]) }),
            ("rect strings", { $0["rect"] = .array([.string("1"), .number(2), .number(3), .number(4)]) }),
            ("rect an object", { $0["rect"] = .object(["x": .number(1)]) }),
            ("no t", { $0["t"] = nil }), ("t a string", { $0["t"] = .string("1") }), ("t negative", { $0["t"] = .number(-1) }),
            ("t NaN", { $0["t"] = .number(.nan) }),
            ("no img", { $0["img"] = nil }), ("img upper case", { $0["img"] = .string(String(repeating: "AB", count: 32)) }),
            ("img 62", { $0["img"] = .string(String(repeating: "ab", count: 31)) }), ("img not hex", { $0["img"] = .string(String(repeating: "zz", count: 32)) }),
            ("img a number", { $0["img"] = .number(1) }),
        ]
        for (what, change) in broken {
            var obj = base
            change(&obj)
            XCTAssertNil(PaperItem(id: a, json: .object(obj)), what)
        }
        XCTAssertNil(PaperItem(id: "", json: .object(base)))
        XCTAssertNil(PaperItem(id: String(repeating: "a", count: 129), json: .object(base)))
        XCTAssertNotNil(PaperItem(id: String(repeating: "a", count: 128), json: .object(base)), "128 bytes is a valid id to read")
        XCTAssertNil(PaperItem(id: a, json: .array([])))
        var pdf = base
        pdf["tool"] = .string("pdf")
        XCTAssertNotNil(PaperItem(id: a, json: .object(pdf)), "a pdf needs img, not doc")
        pdf["img"] = nil
        XCTAssertNil(PaperItem(id: a, json: .object(pdf)))
        var text = object(label(a).jsonValue)
        text["text"] = nil
        XCTAssertNil(PaperItem(id: a, json: .object(text)), "a label needs text")
        text["text"] = .string("")
        XCTAssertNotNil(PaperItem(id: a, json: .object(text)), "an empty label is still a label")
    }

    func testOptionalKeysOfAnotherTypeReadAsNil() throws {
        var obj = object(photo(a).jsonValue)
        obj["day"] = .string("2028-2-14")
        obj["iw"] = .string("4032")
        obj["ib"] = .number(-1)
        obj["page"] = .number(1.5)
        obj["color"] = .number(3)
        obj["dev"] = .bool(true)
        let item = try XCTUnwrap(PaperItem(id: a, json: .object(obj)))
        XCTAssertNil(item.day)
        XCTAssertNil(item.iw)
        XCTAssertNil(item.ib)
        XCTAssertNil(item.page)
        XCTAssertNil(item.color)
        XCTAssertNil(item.dev)
        XCTAssertEqual(item.ih, 3024)
    }

    func testABrokenItemIsNotReadButStaysInThePage() throws {
        var obj = object(photo(a).jsonValue)
        obj["img"] = nil
        let page = InkPage(pageId: "d-2028-02-14", updatedAt: 5, unknownStrokes: [a: .object(obj), b: photo(b).jsonValue])
        XCTAssertEqual(PaperItems.items(in: page).map(\.id), [b], "the broken item is not drawn")
        let back = try InkPageCodec.decode(InkPageCodec.encode(page))
        XCTAssertEqual(back.unknownStrokes[a]?.serialized(), JSONValue.object(obj).serialized(), "the broken item is written back as it was")
        XCTAssertEqual(back, page)
    }

    /// 1.3's frozen fixture items (a photo without `day` and `iw`, a label without `color` and `size`) are drawn (§3.3).
    func testThe13FixtureItemsAreDrawn() throws {
        var items: [PaperItem] = []
        for name in ["w-2026-11-30.photo-text.json", "w-2026-12-07.photo-text-neighbor.json"] {
            let page = try InkPageCodec.decode(fixtureData("compat-span", name))
            let read = PaperItems.items(in: page)
            XCTAssertEqual(read.count, page.unknownStrokes.count, name)
            items += read
        }
        let photo = try XCTUnwrap(items.first { $0.kind == .photo })
        XCTAssertNil(photo.day)
        XCTAssertNil(photo.iw)
        let text = try XCTUnwrap(items.first { $0.kind == .text })
        XCTAssertNil(text.color)
        XCTAssertNil(text.size)
        XCTAssertEqual(text.labelColor, .yellow)
        XCTAssertEqual(text.labelSize, .medium)
    }

    // MARK: - Colours and sizes

    func testTheFiveColourNamesAndYellowByDefault() {
        XCTAssertEqual(LabelColor.allCases.map(\.rawValue), ["yellow", "rose", "sage", "sky", "stone"])
        XCTAssertEqual(LabelColor.named(nil), .yellow)
        XCTAssertEqual(LabelColor.named("mint"), .yellow)
        XCTAssertEqual(LabelColor.named("Rose"), .yellow, "names are lower case")
        XCTAssertEqual(LabelColor.named("rose"), .rose)
        XCTAssertEqual(label(a, color: nil).labelColor, .yellow)
        XCTAssertEqual(label(a, color: "pink").labelColor, .yellow)
        XCTAssertEqual(label(a, color: "stone").labelColor, .stone)
    }

    func testTheSizeSteps() {
        XCTAssertEqual(LabelSize.allCases.map(\.lu), [12, 16, 22])
        let table: [(Double?, LabelSize)] = [(nil, .medium), (0, .medium), (-4, .medium), (.nan, .medium), (.infinity, .medium),
                                             (1, .small), (12, .small), (13.9, .small), (14, .medium), (16, .medium), (19, .medium),
                                             (19.1, .large), (22, .large), (40, .large)]
        for (lu, size) in table {
            XCTAssertEqual(LabelSize.nearest(lu: lu), size, "\(String(describing: lu))")
        }
        XCTAssertEqual(label(a, size: nil).labelSize, .medium)
        XCTAssertEqual(label(a, size: 40).labelSize, .large)
    }

    // MARK: - Add (RI-1, RI-3, RI-34)

    func testAddPutsTheItemInUnknownStrokesNotAmongTheStrokes() {
        let page = PaperItemEdit.add(photo(a).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        XCTAssertNotNil(page.unknownStrokes[a])
        XCTAssertTrue(page.strokes.isEmpty)
        XCTAssertEqual(page.liveStrokeCount, 0)
        XCTAssertEqual(page.budgetCount, 1, "an item counts in the stroke budget (K-9)")
        XCTAssertEqual(PaperItems.items(in: page), [photo(a)])
        let back = InkPage(json: page.jsonValue)
        XCTAssertEqual(back.unknownStrokes[a], page.unknownStrokes[a], "read again, still an item")
        XCTAssertNil(back.strokes[a])
    }

    func testAddRaisesUpdatedAt() {
        XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now).updatedAt, Int(now))
        let behind = InkPage(pageId: "d-2028-02-14", updatedAt: Int(now) - 60_000)
        XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: a, to: behind, now: now).updatedAt, Int(now))
    }

    func testAddRaisesUpdatedAtByOneOnAPageAheadOfTheClock() {
        let ahead = InkPage(pageId: "d-2028-02-14", updatedAt: Int(now) + 3_600_000)
        XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: a, to: ahead, now: now).updatedAt, Int(now) + 3_600_001,
                       "a page written by a clock an hour ahead still changes (0q-54)")
        let same = InkPage(pageId: "d-2028-02-14", updatedAt: Int(now))
        XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: a, to: same, now: now).updatedAt, Int(now) + 1)
    }

    func testAddRefusesWhatItMustNotAdd() {
        let empty = InkPage(pageId: "d-2028-02-14")
        var tombstoned = empty
        tombstoned.remove(ids: [a], at: Int(now) - 5)
        let holding = PaperItemEdit.add(photo(a).jsonValue, id: a, to: empty, now: now)
        var withStroke = empty
        withStroke.add(stroke(a))
        let cases: [(String, InkPage, String)] = [
            ("a tombstoned id", tombstoned, a), ("an id with |", empty, "d-2028-02-14|" + a), ("an id with ~", empty, "span~1"),
            ("an empty id", empty, ""), ("an id over 128 bytes", empty, String(repeating: "a", count: 129)),
            ("an id it holds as an item", holding, a), ("an id it holds as a stroke", withStroke, a),
            ("an upper-case UUID (K-10)", empty, a.uppercased()), ("an id that is not a UUID (K-10)", empty, "item-1"),
        ]
        for (what, page, id) in cases {
            XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: id, to: page, now: now + 10), page, what)
        }
        XCTAssertEqual(PaperItemEdit.add(photo(a, cell: "allday").jsonValue, id: a, to: empty, now: now), empty, "a cell of the all-day band (K-1)")
        XCTAssertEqual(PaperItemEdit.add(photo(a, cell: "allday-2028-02-14").jsonValue, id: a, to: empty, now: now), empty, "a cell that begins with allday (K-1)")
        XCTAssertTrue(PaperItem.isWritableId(InkStroke.newId()), "a fresh InkStroke.newId() is writable")
        var noImg = object(photo(a).jsonValue)
        noImg["img"] = nil
        XCTAssertEqual(PaperItemEdit.add(.object(noImg), id: a, to: empty, now: now), empty, "not an item")
        XCTAssertEqual(PaperItemEdit.add(stroke(a).jsonValue, id: a, to: empty, now: now), empty, "a stroke's JSON")
        XCTAssertEqual(PaperItemEdit.add(.string("photo"), id: a, to: empty, now: now), empty, "not an object")
    }

    func testAddWritesTheIdItIsGiven() {
        let page = PaperItemEdit.add(photo(b).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        XCTAssertEqual(page.unknownStrokes[a]?["id"]?.stringValue, a)
        XCTAssertNil(page.unknownStrokes[b])
    }

    // MARK: - Copy and tombstone (RI-6), remove

    func testAMoveIsACopyWithANewIdAndATombstone() throws {
        let start = PaperItemEdit.add(photo(a).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        let moved = PaperItemEdit.replace(id: a, newId: b, in: start, now: now + 500) { json in
            json["rect"] = PaperItem.rectJSON(CGRect(x: 300, y: 400, width: 160, height: 120))
            json["t"] = .number(Double(self.now + 500))
        }
        XCTAssertNil(moved.unknownStrokes[a])
        XCTAssertEqual(moved.deleted[a], Int(now + 500), "the old id is a tombstone at the move's time (K-2)")
        let copy = try XCTUnwrap(PaperItems.items(in: moved).first)
        XCTAssertEqual(copy.id, b)
        XCTAssertEqual(copy.rect, CGRect(x: 300, y: 400, width: 160, height: 120))
        XCTAssertEqual(copy.t, now + 500)
        XCTAssertEqual(copy.img, sha)
        XCTAssertEqual(moved.updatedAt, Int(now + 500))
        XCTAssertEqual(PaperItems.items(in: moved).count, 1)
    }

    func testACopyKeepsTheKeysOfALaterVersion() {
        var obj = object(photo(a).jsonValue)
        obj["x-future"] = .number(1)
        obj["x-later"] = .object(["k": .array([.bool(true)])])
        let start = PaperItemEdit.add(.object(obj), id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        let moved = PaperItemEdit.replace(id: a, newId: b, in: start, now: now + 1) { $0["rect"] = PaperItem.rectJSON(CGRect(x: 1, y: 2, width: 3, height: 4)) }
        XCTAssertEqual(moved.unknownStrokes[b]?["x-future"]?.serialized(), "1")
        XCTAssertEqual(moved.unknownStrokes[b]?["x-later"]?.serialized(), obj["x-later"]?.serialized())
        XCTAssertEqual(Set(object(moved.unknownStrokes[b]).keys), Set(obj.keys))
    }

    func testReplaceRaisesUpdatedAtAndRefusesWhatItMustNot() {
        let start = PaperItemEdit.add(photo(a).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        let ahead = InkPage(pageId: start.pageId, updatedAt: Int(now) + 9_000_000, unknownStrokes: start.unknownStrokes)
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: b, in: ahead, now: now) { _ in }.updatedAt, Int(now) + 9_000_001)
        let moved = PaperItemEdit.replace(id: a, newId: b, in: start, now: now + 1) { _ in }
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: a, in: start, now: now + 2) { _ in }, start, "the same id")
        XCTAssertEqual(PaperItemEdit.replace(id: b, newId: a, in: moved, now: now + 2) { _ in }, moved, "a tombstoned new id")
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: c, in: moved, now: now + 2) { _ in }, moved, "an id that is not live")
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: c, in: start, now: now + 2) { $0["img"] = nil }, start, "a copy that is not an item")
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: "x~y", in: start, now: now + 2) { _ in }, start, "a new id with ~")
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: c.uppercased(), in: start, now: now + 2) { _ in }, start, "an upper-case new id (K-10)")
        XCTAssertEqual(PaperItemEdit.replace(id: a, newId: c, in: start, now: now + 2) { $0["cell"] = .string("allday") }, start,
                       "a copy into the all-day band (K-1)")
    }

    func testRemoveTombstonesAndRaisesUpdatedAt() {
        let start = PaperItemEdit.add(photo(a).jsonValue, id: a, to: InkPage(pageId: "d-2028-02-14"), now: now)
        let removed = PaperItemEdit.remove(ids: [a], from: start, now: now + 900)
        XCTAssertTrue(removed.unknownStrokes.isEmpty)
        XCTAssertEqual(removed.deleted[a], Int(now + 900))
        XCTAssertEqual(removed.updatedAt, Int(now + 900))
        XCTAssertEqual(PaperItemEdit.remove(ids: [], from: start, now: now + 900), start)
        let ahead = InkPage(pageId: start.pageId, updatedAt: Int(now) + 9_000_000, unknownStrokes: start.unknownStrokes)
        XCTAssertEqual(PaperItemEdit.remove(ids: [a], from: ahead, now: now).updatedAt, Int(now) + 9_000_001)
        var withStroke = start
        withStroke.add(stroke(b))
        XCTAssertEqual(PaperItemEdit.remove(ids: [b], from: withStroke, now: now + 900), withStroke, "a live stroke is not the items' to remove")
        // A tombstoned id never comes back: an undo is a new id.
        XCTAssertEqual(PaperItemEdit.add(photo(a).jsonValue, id: a, to: removed, now: now + 1000), removed)
        let undone = PaperItemEdit.add(start.unknownStrokes[a]!, id: c, to: removed, now: now + 1000)
        XCTAssertNotNil(undone.unknownStrokes[c])
        XCTAssertNotNil(undone.deleted[a])
    }

    // MARK: - The day of an item (RI-4)

    func testTheDayOfAnItem() {
        let r = CGRect(x: 0, y: 0, width: 10, height: 10)
        // The month: the cell's day (also a day of the neighbour month), none in the memo.
        XCTAssertEqual(PaperItems.day(pageId: "m1-2028-02", cell: "2028-02-10", rect: r), "2028-02-10")
        XCTAssertEqual(PaperItems.day(pageId: "m1-2028-02", cell: "2028-03-11", rect: r), "2028-03-11")
        XCTAssertNil(PaperItems.day(pageId: "m1-2028-02", cell: "memo", rect: r))
        // The week: the column of the rect's centre from the page's first day (Monday or Sunday); none in the week memo.
        let colW = PaperSpec.weekColumnWidth
        func atColumn(_ x: CGFloat) -> CGRect { CGRect(x: x - 5, y: 100, width: 10, height: 10) }
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-07", cell: "grid", rect: atColumn(64 + colW * 0.5)), "2028-02-07")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-07", cell: "grid", rect: atColumn(64 + colW * 2.5)), "2028-02-09")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-07", cell: "grid", rect: atColumn(64 + colW * 6.5)), "2028-02-13")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-07", cell: "grid", rect: atColumn(20)), "2028-02-07", "the time gutter: the first column")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-07", cell: "grid", rect: atColumn(1500)), "2028-02-13", "right of the grid: the last column")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-06", cell: "grid", rect: atColumn(64 + colW * 0.5)), "2028-02-06", "a Sunday week (K-11)")
        XCTAssertEqual(PaperItems.day(pageId: "w-2028-02-06", cell: "grid", rect: atColumn(64 + colW * 2.5)), "2028-02-08")
        XCTAssertNil(PaperItems.day(pageId: "w-2028-02-07", cell: "extra", rect: r))
        // The day page: its day for grid and extra.
        XCTAssertEqual(PaperItems.day(pageId: "d-2028-02-14", cell: "grid", rect: r), "2028-02-14")
        XCTAssertEqual(PaperItems.day(pageId: "d-2028-02-14", cell: "extra", rect: r), "2028-02-14")
        // Nothing else.
        XCTAssertNil(PaperItems.day(pageId: "y-2028", cell: "02-14", rect: r))
        XCTAssertNil(PaperItems.day(pageId: "d-2028-02-14", cell: "allday", rect: r))
        XCTAssertNil(PaperItems.day(pageId: "nonsense", cell: "grid", rect: r))
    }

    func testPlaceGivesTheCellTheRectAndTheDay() throws {
        let week = WeekLayoutEngine.layout(WeekLayoutInput(focus: DayKey(year: 2028, month: 2, day: 7), events: [], inkBottoms: [:], now: Self.layoutNow,
                                                           calendar: Self.tokyo, freeMemo: true))
        let colW = PaperSpec.weekColumnWidth
        let inGrid = try XCTUnwrap(PaperItems.place(paperRect: CGRect(x: 64 + colW * 3 + 10, y: 800, width: 120, height: 90), layout: week))
        XCTAssertEqual(inGrid.cell, "grid")
        XCTAssertEqual(inGrid.day, "2028-02-10", "the week writes the day of its column (RI-4)")
        XCTAssertEqual(inGrid.rect, CGRect(x: 64 + colW * 3 + 10, y: 800, width: 120, height: 90))
        let inMemo = try XCTUnwrap(PaperItems.place(paperRect: CGRect(x: 100, y: 2000, width: 300, height: 70), layout: week))
        XCTAssertEqual(inMemo.cell, "extra")
        XCTAssertNil(inMemo.day)
        XCTAssertEqual(inMemo.rect, CGRect(x: 100, y: 80, width: 300, height: 70), "relative to the memo's top-left corner (K-4)")
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2028, month: 2), events: [], inkBottoms: [:], now: Self.layoutNow,
                                                              calendar: Self.tokyo))
        let inCell = try XCTUnwrap(PaperItems.place(paperRect: CGRect(x: 1350, y: 195, width: 120, height: 90), layout: month))
        XCTAssertEqual(inCell.cell, "2028-02-13", "moved inside the page first, then the cell of its centre")
        XCTAssertEqual(inCell.day, "2028-02-13")
        XCTAssertEqual(inCell.rect, CGRect(x: 80, y: 20, width: 120, height: 90))
        let day = DayLayoutEngine.layout(DayLayoutInput(day: DayKey(year: 2028, month: 2, day: 14), events: [], inkBottoms: [:], now: Self.layoutNow,
                                                        calendar: Self.tokyo))
        XCTAssertEqual(PaperItems.place(paperRect: CGRect(x: 100, y: 2500, width: 200, height: 150), layout: day)?.day, "2028-02-14")
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2028, events: [], inkBottoms: [:], now: Self.layoutNow, calendar: Self.tokyo))
        XCTAssertNil(PaperItems.place(paperRect: CGRect(x: 100, y: 100, width: 50, height: 50), layout: year), "no item on the year (§1.4)")
        XCTAssertNil(PaperItems.place(paperRect: CGRect(x: 100, y: 100, width: 0, height: 50), layout: day))
        XCTAssertNil(PaperItems.place(paperRect: CGRect(x: CGFloat.nan, y: 100, width: 10, height: 50), layout: day))
    }

    // MARK: - The compat-span-17 fixtures as 1.7's Kit reads them (§4.2)

    func testTheCompatSpan17FixturesAreReadWithEveryItem() throws {
        let rows = try manifest17()
        XCTAssertEqual(rows.map(\.1), [1, 2, 3, 4, 5, 6, 7, 8])
        XCTAssertEqual(rows.filter { $0.2 == "sunday" }.map(\.0), ["m1-2028-02.sunday-memo.json", "w-2028-02-06.items-sunday.json"])
        // (file, live strokes, photos, pdfs, labels, tombstones)
        let table: [(String, Int, Int, Int, Int, Int)] = [
            ("m1-2028-02.items.json", 2, 1, 1, 3, 0),
            ("m1-2028-02.sunday-memo.json", 0, 1, 0, 1, 0),
            ("w-2028-02-07.items.json", 0, 2, 0, 1, 0),
            ("w-2028-02-06.items-sunday.json", 0, 2, 0, 1, 0),
            ("d-2028-02-14.items.json", 3, 2, 2, 2, 0),
            ("d-2028-02-15.moved.json", 0, 1, 0, 0, 2),
            ("d-2028-02-16.cap.json", 1, 10, 10, 10, 0),
            ("m1-2028-03.future.json", 0, 1, 0, 2, 0),
        ]
        XCTAssertEqual(table.map(\.0), rows.map(\.0))
        for (name, strokes, photos, pdfs, labels, tombstones) in table {
            let data = try fixtureData("compat-span-17", name)
            let page = try InkPageCodec.decode(data)
            XCTAssertEqual(try InkPageCodec.encode(page), data, "\(name): written back byte for byte")
            let items = PaperItems.items(in: page)
            XCTAssertEqual(items.count, page.unknownStrokes.count, "\(name): every entry of an unknown tool is an item")
            XCTAssertEqual(page.liveStrokeCount, strokes, name)
            XCTAssertEqual(items.filter { $0.kind == .photo }.count, photos, name)
            XCTAssertEqual(items.filter { $0.kind == .pdf }.count, pdfs, name)
            XCTAssertEqual(items.filter { $0.kind == .text }.count, labels, name)
            XCTAssertEqual(page.deleted.count, tombstones, name)
            XCTAssertTrue(items.allSatisfy { PaperItem.isWritableId($0.id) && UUID(uuidString: $0.id) != nil && $0.id == $0.id.lowercased() }, name)
            for item in items {
                XCTAssertEqual(item.day, PaperItems.day(pageId: page.pageId, cell: item.cell, rect: item.rect), "\(name): \(item.id)'s day is its place's")
            }
        }
        let cap = try fixture17("d-2028-02-16.cap.json")
        XCTAssertEqual(PaperItems.count(in: cap), PaperItems.maxPerPage)
        XCTAssertEqual(cap.budgetCount, 31)
        let moved = try fixture17("d-2028-02-15.moved.json")
        let copy = try XCTUnwrap(PaperItems.items(in: moved).first)
        XCTAssertTrue(moved.deleted.values.contains(Int(copy.t)), "fixture 6: the original's tombstone is at the copy's time")
        XCTAssertNil(moved.deleted[copy.id])
    }

    func testFixture8KeepsItsLaterKeyThroughAMoveAndDrawsAnUnknownColourYellow() throws {
        let data = try fixtureData("compat-span-17", "m1-2028-03.future.json")
        let page = try InkPageCodec.decode(data)
        let items = PaperItems.items(in: page)
        let mint = try XCTUnwrap(items.first { $0.color == "mint" })
        XCTAssertEqual(mint.labelColor, .yellow)
        let big = try XCTUnwrap(items.first { $0.size == 40 })
        XCTAssertEqual(big.labelSize, .large)
        XCTAssertEqual(try InkPageCodec.encode(page), data, "reading it rewrites neither mint nor 40")
        let future = try XCTUnwrap(items.first { page.unknownStrokes[$0.id]?["x-future"] != nil })
        let moved = PaperItemEdit.replace(id: future.id, newId: c, in: page, now: now) { json in
            json["rect"] = PaperItem.rectJSON(CGRect(x: 30, y: 30, width: 150, height: 112.5))
            json["t"] = .number(Double(self.now))
        }
        XCTAssertEqual(moved.unknownStrokes[c]?["x-future"]?.serialized(), "1", "the later key survives the move")
        XCTAssertEqual(moved.deleted[future.id], Int(now))
        let recolored = PaperItemEdit.replace(id: mint.id, newId: b, in: page, now: now) { $0["text"] = .string("New words") }
        XCTAssertEqual(recolored.unknownStrokes[b]?["color"]?.stringValue, "mint", "an edit of the words keeps the colour's name")
    }

    // MARK: - MP-3: merges and round trips (§3.18)

    func testMP3ALateClockLosesNoItem() throws {
        for (name, _, _) in try manifest17() {
            let page = try fixture17(name)
            // A device whose clock is a month late pastes on its own copy of the page.
            let late: Int64 = 1_789_000_000_000
            let theirs = PaperItemEdit.add(label(a, t: late).jsonValue, id: a, to: InkPage(pageId: page.pageId), now: late)
            let merged = InkPage.merge(page, theirs)
            XCTAssertEqual(merged, InkPage.merge(theirs, page), name)
            XCTAssertNotNil(merged.unknownStrokes[a], name)
            XCTAssertEqual(merged.updatedAt, page.updatedAt, name)
            for (id, json) in page.unknownStrokes {
                XCTAssertEqual(merged.unknownStrokes[id], json, "\(name): \(id)")
            }
            XCTAssertEqual(merged.strokes, page.strokes, name)
            // On a page whose updatedAt is ahead of this device's clock, a paste still moves it on.
            let ahead = PaperItemEdit.add(label(b, t: late).jsonValue, id: b, to: page, now: late)
            XCTAssertEqual(ahead.updatedAt, page.updatedAt + 1, name)
        }
    }

    func testMP3TwoMovesAtOnceLeaveTwoCopies() throws {
        for (name, _, _) in try manifest17() {
            let page = try fixture17(name)
            guard let first = PaperItems.items(in: page).first else { continue }
            let t1 = now, t2 = now + 7
            let one = PaperItemEdit.replace(id: first.id, newId: b, in: page, now: t1) { $0["t"] = .number(Double(t1)) }
            let two = PaperItemEdit.replace(id: first.id, newId: c, in: page, now: t2) {
                $0["t"] = .number(Double(t2))
                $0["rect"] = PaperItem.rectJSON(first.rect.offsetBy(dx: 5, dy: 5))
            }
            let merged = InkPage.merge(one, two)
            XCTAssertEqual(merged, InkPage.merge(two, one), name)
            XCTAssertNotNil(merged.unknownStrokes[b], name)
            XCTAssertNotNil(merged.unknownStrokes[c], name)
            XCTAssertNil(merged.unknownStrokes[first.id], name)
            XCTAssertEqual(merged.deleted[first.id], Int(t2), "\(name): the later tombstone")
            XCTAssertEqual(PaperItems.count(in: merged), PaperItems.count(in: page) + 1, "\(name): two copies (K-2)")
            XCTAssertEqual(Array(PaperItems.items(in: merged).suffix(2)).map(\.id), [b, c], "\(name): the copies on top, by t")
        }
    }

    func testMP3ATombstoneWinsAndADeletedItemStaysDeleted() throws {
        for (name, _, _) in try manifest17() {
            let page = try fixture17(name)
            guard let first = PaperItems.items(in: page).first else { continue }
            let gone = PaperItemEdit.remove(ids: [first.id], from: page, now: now)
            let merged = InkPage.merge(page, gone)
            XCTAssertEqual(merged, InkPage.merge(gone, page), name)
            XCTAssertNil(merged.unknownStrokes[first.id], name)
            XCTAssertEqual(merged.deleted[first.id], Int(now), name)
            XCTAssertEqual(PaperItems.count(in: merged), PaperItems.count(in: page) - 1, name)
            for (id, ms) in page.deleted {
                XCTAssertEqual(merged.deleted[id], ms, "\(name): the old tombstones stay")
            }
        }
        // Fixture 6's tombstones keep its moved and deleted items out of a page that still has them.
        let moved = try fixture17("d-2028-02-15.moved.json")
        let stale = InkPage(pageId: moved.pageId, updatedAt: 1, unknownStrokes: [
            "00000006-0017-4000-8000-000000000001": photo("00000006-0017-4000-8000-000000000001").jsonValue,
            "00000006-0017-4000-8000-000000000002": label("00000006-0017-4000-8000-000000000002").jsonValue,
        ])
        let merged = InkPage.merge(stale, moved)
        XCTAssertEqual(merged, moved, "the stale copies of the moved and the deleted item do not come back")
    }

    func testMP3RoundTripsGiveTheSameBytes() throws {
        for (name, _, _) in try manifest17() {
            let data = try fixtureData("compat-span-17", name)
            let page = try InkPageCodec.decode(data)
            XCTAssertEqual(try InkPageCodec.encode(page), data, name)
            XCTAssertEqual(try InkPageCodec.decode(InkPageCodec.decompress(InkPageCodec.compress(data))), page, name)
            XCTAssertEqual(InkPage(json: page.jsonValue), page, name)
            XCTAssertEqual(InkPage.merge(page, page), page, name)
            let edited = PaperItemEdit.add(label(a).jsonValue, id: a, to: page, now: now)
            let bytes = try InkPageCodec.encode(edited)
            XCTAssertEqual(try InkPageCodec.encode(InkPageCodec.decode(bytes)), bytes, "\(name): an edited page round-trips")
        }
        let pages = try manifest17().map { try fixture17($0.0) }
        let export = AppExport.encode(AppExport.Document(exportedAt: "2028-02-16T09:00:00+09:00", app: "ios/1.7 (0)", pages: pages))
        guard case .app(let doc, let skipped) = try InkImport.parse(export) else { return XCTFail("the export imports") }
        XCTAssertEqual(skipped, 0)
        XCTAssertEqual(doc.pages, pages)
    }

    func testAStrokeWrittenAfterAPasteKeepsTheItem() throws {
        // The Kit side of §3.4's case: an item pasted on a page ahead of the clock, then a stroke; merged with the page
        // before the paste, the item stays.
        let before = InkPage(pageId: "d-2028-02-14", updatedAt: Int(now) + 3_600_000)
        var after = PaperItemEdit.add(photo(a).jsonValue, id: a, to: before, now: now)
        XCTAssertGreaterThan(after.updatedAt, before.updatedAt)
        after.add(stroke(b, t: Int(now) + 10))
        let merged = InkPage.merge(before, after)
        XCTAssertNotNil(merged.unknownStrokes[a])
        XCTAssertNotNil(merged.strokes[b])
    }
}
