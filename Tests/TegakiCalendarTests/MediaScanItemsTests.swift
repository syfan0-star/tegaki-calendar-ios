import CoreGraphics
import InkModel
import XCTest
@testable import TegakiCalendar

/// 1.7 (docs/R1_7_CONTRACT.md §3.7, §3.19 MP-2'): the scan reads a page with items without the strokes this app draws
/// (`MediaSync.itemsPage`), and reads of the items what `InkPageCodec.decode` reads, on plain pages and on odd ones.
@MainActor
final class MediaScanItemsTests: XCTestCase {
    private let page = "m1-2026-12"

    private func stroke(_ id: String, points: Int = 12) -> InkStroke {
        InkStroke(id: id, cell: CellKey(raw: "2026-12-05"), tool: .pen, color: "#1f2937", t: 5, points: (0..<points).map {
            InkPoint(x: CGFloat($0), y: 3.5, dtMs: $0 * 8, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0.785, altitude: 1.2)
        })
    }

    /// The light read against the whole one: the items, the bodies they point at, the page's time.
    private func assertSame(_ json: Data, light: Bool = true, _ name: String, file: StaticString = #filePath, line: UInt = #line) {
        guard let whole = try? InkPageCodec.decode(json) else {
            XCTAssertThrowsError(try MediaSync.itemsPage(json), name, file: file, line: line)
            return
        }
        guard let read = try? MediaSync.itemsPage(json) else { return XCTFail("\(name): not read", file: file, line: line) }
        XCTAssertEqual(PaperItems.items(in: read), PaperItems.items(in: whole), name, file: file, line: line)
        XCTAssertEqual(MediaSync.uses(in: read), MediaSync.uses(in: whole), name, file: file, line: line)
        XCTAssertEqual(read.updatedAt, whole.updatedAt, name, file: file, line: line)
        XCTAssertEqual(read.strokes.isEmpty, light || whole.strokes.isEmpty, "\(name): the points of the handwriting", file: file, line: line)
    }

    private func written() -> InkPage {
        var made = MediaFixtures.page(page, photos: [MediaFixtures.sha(1), MediaFixtures.sha(2)], pdfs: [(MediaFixtures.sha(3), MediaFixtures.sha(4))],
                                      labels: ["a \"label\"\n📷 日本語"], updatedAt: 1_800_000_000_123)
        for n in 100..<140 { made.add(stroke(MediaFixtures.uuid(n))) }
        made.updatedAt = 1_800_000_000_123
        return made
    }

    /// An ordinary page: the same items, none of the handwriting; the scan finds the bodies and counts the page as decoded.
    func testAPageWithHandwritingIsReadForItsItemsAlone() async throws {
        let json = try InkPageCodec.encode(written())
        assertSame(json, "written")
        XCTAssertEqual(MediaSync.uses(in: try MediaSync.itemsPage(json)).count, 4)

        let read = MediaSync.readPages(MediaPageList([written(), InkPage(pageId: "m1-2026-11", updatedAt: 7)]), known: [:], lastMax: nil, full: true)
        XCTAssertEqual(read.decoded, 1)
        XCTAssertEqual(read.failed, [])
        XCTAssertEqual(read.refs[page], MediaPageRefs(updatedAt: 1_800_000_000_123, uses: MediaSync.uses(in: written())))
    }

    /// A tombstone, a later version's keys, an entry whose tool is no word, strokes without points: as the whole read has it.
    func testWhatTheWholeReadLeavesOutStaysOut() throws {
        var gone = written()
        gone.remove(ids: [MediaFixtures.uuid(1)], at: 9)
        assertSame(try InkPageCodec.encode(gone), "a photo with a tombstone")
        guard case .object(var top) = written().jsonValue, case .object(var entries)? = top["strokes"] else { return XCTFail("an object") }
        top["later"] = .object(["img": .string(MediaFixtures.sha(9)), "n": .number(0.1)])
        top["deleted"] = .object([MediaFixtures.uuid(2): .number(1), "": .number(3), "x": .string("no time")])
        entries["slab"] = .object(["tool": .string("slab"), "img": .string(MediaFixtures.sha(10)), "deep": .array([.number(1e-7), .bool(true), .null])])
        entries["number"] = .object(["tool": .number(1), "img": .string(MediaFixtures.sha(11))])
        entries["nothing"] = .object(["img": .string(MediaFixtures.sha(12))])
        entries["word"] = .string("photo")
        entries["bare"] = .object(["tool": .string("pen"), "cell": .string("memo")])
        entries[String(repeating: "k", count: 200)] = .object(["tool": .string("photo"), "cell": .string("memo"), "rect": .array([1, 2, 30, 40].map { .number($0) }),
                                                               "t": .number(1), "img": .string(MediaFixtures.sha(13))])
        top["strokes"] = .object(entries)
        assertSame(JSONValue.object(top).serializedData(), "odd entries")
        assertSame(JSONValue.object(top).serializedData(pretty: true), "with spaces")
    }

    /// The light read writes the items' JSON once more: numbers and words come out of it as they went in.
    func testNumbersAndWordsAreTheSameAfterTheSecondWriting() throws {
        let numbers = ["0.1", "33.333333333333336", "1e-7", "98765.432101234567", "5e-324", "0.30000000000000004", "1e2", "-0.0", "4.0"]
        let times = ["1800000000123", "9007199254740993", "1e12", "1.5", "-3", "18446744073709551616", "true", "null"]
        let words = [#"a\"b\\c\/d"#, #"\u00e9 \ud83d\udcf7"#, "e\u{301} é ﬁ", #"\u0000\u001f\n"#, #"\u2028 日本語 👩‍👩‍👧"#, ""]
        let pen = String(decoding: stroke(MediaFixtures.uuid(500)).jsonValue.serializedData(), as: UTF8.self)
        var entries = [#""\#(MediaFixtures.uuid(500))":\#(pen)"#]
        for (n, x) in numbers.enumerated() {
            for (m, t) in times.enumerated() {
                let id = n * times.count + m
                entries.append(#""\#(MediaFixtures.uuid(id + 1))":{"tool":"photo","cell":"memo","rect":[\#(x),2.2,30.7,40.1],"t":\#(t),"img":"\#(MediaFixtures.sha(id))","iw":4,"ih":\#(m).5}"#)
            }
        }
        for (n, word) in words.enumerated() {
            entries.append(#""\#(MediaFixtures.uuid(600 + n))":{"tool":"pdf","cell":"memo","rect":[1,2,30,40],"t":1,"img":"\#(MediaFixtures.sha(600 + n))","doc":"\#(MediaFixtures.sha(700 + n))","name":"\#(word)","page":1,"pages":2}"#)
            entries.append(#""\#(MediaFixtures.uuid(800 + n))":{"tool":"text","cell":"memo","rect":[1,2,30,40],"t":1,"text":"\#(word)"}"#)
        }
        let json = Data(#"{"pageId":"\#(page)","updatedAt":1800000000123,"strokes":{\#(entries.joined(separator: ","))}}"#.utf8)
        assertSame(json, "odd numbers and words")
        XCTAssertEqual(try InkPageCodec.decode(json).strokes.count, 1, "a stroke that the light read left out")
        // Three of the times are times (a number of 0 up to 1e15), with each of the nine numbers; and the twelve with words.
        XCTAssertEqual(PaperItems.items(in: try MediaSync.itemsPage(json)).count, 9 * 3 + 12)
    }

    /// Where the strokes could change what is read of the items, the page is read whole: a stroke and a photo of one id, `strokes`
    /// as a list.
    func testAnIdTwiceAndAListAreReadWhole() throws {
        guard case .object(var top) = written().jsonValue, case .object(var entries)? = top["strokes"] else { return XCTFail("an object") }
        var twin = entries[MediaFixtures.uuid(1)]?.objectValue ?? [:]
        twin["id"] = .string(MediaFixtures.uuid(100))
        entries["a"] = .object(twin)
        top["strokes"] = .object(entries)
        let twins = JSONValue.object(top).serializedData()
        assertSame(twins, light: false, "a photo with a stroke's id")
        XCTAssertFalse(PaperItems.items(in: try MediaSync.itemsPage(twins)).contains { $0.id == MediaFixtures.uuid(100) }, "the stroke has the id")

        top["strokes"] = .array(Array(written().jsonValue["strokes"]?.objectValue?.values ?? [:].values))
        assertSame(JSONValue.object(top).serializedData(), light: false, "a list")
    }

    /// What is no page stays unread (the scan keeps what it knew of it).
    func testWhatIsNoPageStaysUnread() throws {
        for text in ["", "{", "[\"img\"]", "\"img\"", "3", "{\"strokes\":{\"a\":{\"img\":"] { assertSame(Data(text.utf8), text) }
        for text in ["{}", "{\"strokes\":3,\"img\":\"a\"}", "{\"strokes\":{},\"updatedAt\":\"no\"}", "{\"strokes\":{\"a\":{\"tool\":\"photo\",\"t\":1e400}}}"] { assertSame(Data(text.utf8), text) }
    }
}
