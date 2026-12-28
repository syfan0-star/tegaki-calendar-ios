import XCTest
import Foundation
import CoreGraphics
import CryptoKit
import Compat10
import InkModel
import Layout

/// K-7 for 1.8 (docs/R1_8_CONTRACT.md §4, §5.4 "互換", §3.10, §3.11): the compat-relief fixtures (TegakiKit/Tests/Fixtures/
/// compat-relief, one page of each id 1.8 adds: the week's all-day band `wa-`, the day's `da-`, the day card's margin `dc-` and
/// an event card's margin `ec-`, each with strokes, one item of 1.7 and, on the week band, a tombstone) read through the frozen
/// 1.0 copy (Compat10) and through today's InkModel. The shape of CompatSpan143Tests, in a target of its own (D1a's role G put
/// it at TegakiKit/Tests/CompatRelief18Tests, next to CompatSpanTests and CompatSpan143Tests); it does not import KitChecks'
/// maker (CompatRelief18Fixtures.swift). What it pins, written out by hand from the committed files: the MANIFEST rows, each
/// file's SHA-256 (any byte of a file fails here; the same values as tools/span/FIXTURES_1_8.sha256), and per file the page id,
/// `updatedAt`, the stroke ids, cells, point counts and x ranges, the tombstones and the item. No version before 1.8 has a page
/// of these ids: 1.0 has no cell for them and draws nothing, and every version carries them unchanged (F2): read and written
/// back to the same bytes, merged, exported and imported. A fixture made again on purpose changes this table and
/// tools/span/FIXTURES_1_8.sha256 in the same commit.
///
/// The real old Kits (1.0, <1.1.1>, 1.2.3, 1.3) read the same files in tools/span-compat (the compat-relief folder), the real
/// 1.0 also through tools/compat10 (the files copied into compat11's folder), and the 1.2.3 and 1.3 apps' ledgers in
/// tools/span-compat/AppTests (TEGAKI_COMPAT_RELIEF_FIXTURES).
final class CompatRelief18Tests: XCTestCase {
    // MARK: - The folder and its MANIFEST

    /// TegakiKit/Tests/Fixtures/compat-relief of this checkout (found from this file, no bundle resources).
    private static let folder = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()   // CompatRelief18Tests/
        .deletingLastPathComponent()   // Tests/
        .appendingPathComponent("Fixtures", isDirectory: true)
        .appendingPathComponent("compat-relief", isDirectory: true)

    private struct Row: Equatable, CustomStringConvertible {
        let file: String
        let fixture: Int
        let shape: String
        var description: String { "\(file) \(fixture) \(shape)" }
    }

    private static let eventCardId = "ec-5385a18d531e690c00d8aa77fabbc1e7"

    /// The MANIFEST's rows as committed (1.8, D1a): fixtures 1–4, in its order.
    private static let manifest: [Row] = [
        Row(file: "wa-2027-03-01.band.json", fixture: 1, shape: "monday"),
        Row(file: "da-2027-03-02.band.json", fixture: 2, shape: "monday"),
        Row(file: "dc-2027-03-02.note.json", fixture: 3, shape: "monday"),
        Row(file: "\(eventCardId).note.json", fixture: 4, shape: "monday"),
    ]

    /// Each committed file's SHA-256 (lower-case hex, as `shasum -a 256` prints it; the same as tools/span/FIXTURES_1_8.sha256).
    private static let sha256: [String: String] = [
        "MANIFEST": "f057014c6b67a53b48362ada0f5acbafac878da3c89e60577b1bf52240cc8b56",
        "da-2027-03-02.band.json": "263efd2669200c44aa804402804b8b4ffa11d8f95416b55ae72f398d1b4b3783",
        "dc-2027-03-02.note.json": "a5cc4108e3c1a6e9834b77c73fe07e431d6732b3f400eb2b1074f425c4fc0dc1",
        "\(eventCardId).note.json": "0c02791fe9de809f0e815786672495ef781b5b494ff018e66cd981715e86e797",
        "wa-2027-03-01.band.json": "03183c6356b34425e71b2e323da5079e4f3630382630f12cad24eb2131f89dc7",
    ]

    /// SHA-256 of `bytes` as lower-case hex.
    private static func hex(_ bytes: Data) -> String {
        SHA256.hash(data: bytes).map { String(format: "%02x", $0) }.joined()
    }

    private func data(_ file: String) throws -> Data {
        try Data(contentsOf: Self.folder.appendingPathComponent(file))
    }

    /// The MANIFEST's rows (comment and empty lines skipped). A malformed line fails the test.
    private func manifestRows() throws -> [Row] {
        let text = try XCTUnwrap(String(data: try data("MANIFEST"), encoding: .utf8), "MANIFEST is UTF-8")
        var rows: [Row] = []
        for line in text.split(separator: "\n", omittingEmptySubsequences: true) where !line.hasPrefix("#") {
            let parts = line.split(separator: " ", omittingEmptySubsequences: false)
            XCTAssertEqual(parts.count, 3, "MANIFEST line \"\(line)\": <file> <fixture> <shape>")
            guard parts.count == 3, let n = Int(parts[1]) else { continue }
            rows.append(Row(file: String(parts[0]), fixture: n, shape: String(parts[2])))
        }
        return rows
    }

    // MARK: - What each file holds (written out from the committed files)

    private struct Stroke {
        let id: String
        let cell: String
        let minX: CGFloat
        let maxX: CGFloat
        let points: Int
    }

    private struct Item {
        let id: String
        let tool: String
        let cell: String
        let day: String
    }

    private struct Expected {
        let file: String
        let pageId: String
        let updatedAt: Int
        /// Live strokes, sorted by id.
        let live: [Stroke]
        let tombstones: [String: Int]
        let item: Item
    }

    private static func strokeId(_ f: Int, _ n: Int) -> String { String(format: "%08x-0018-4000-9000-%012x", f, n) }
    private static func itemId(_ f: Int, _ n: Int) -> String { String(format: "%08x-0018-4000-8000-%012x", f, n) }

    private static let expected: [Expected] = [
        // 1. The week band of the Monday 2027-03-01: three columns, the second line of 2027-03-03 erased, a label on 2027-03-05.
        Expected(file: "wa-2027-03-01.band.json", pageId: "wa-2027-03-01", updatedAt: 1_791_800_106_000,
                 live: [Stroke(id: strokeId(1, 1), cell: "band:2027-03-01", minX: 12, maxX: 170, points: 6),
                        Stroke(id: strokeId(1, 2), cell: "band:2027-03-03", minX: 20, maxX: 150, points: 6),
                        Stroke(id: strokeId(1, 4), cell: "band:2027-03-05", minX: 8, maxX: 182, points: 6)],
                 tombstones: [strokeId(1, 3): 1_791_800_105_000],
                 item: Item(id: itemId(1, 1), tool: "text", cell: "band:2027-03-05", day: "2027-03-05")),
        // 2. The day band of 2027-03-02: two lines and a photo.
        Expected(file: "da-2027-03-02.band.json", pageId: "da-2027-03-02", updatedAt: 1_791_800_203_000,
                 live: [Stroke(id: strokeId(2, 1), cell: "band", minX: 40, maxX: 420, points: 6),
                        Stroke(id: strokeId(2, 2), cell: "band", minX: 460, maxX: 900, points: 6)],
                 tombstones: [:], item: Item(id: itemId(2, 1), tool: "photo", cell: "band", day: "2027-03-02")),
        // 3. The day card's margin of 2027-03-02: two lines and a PDF.
        Expected(file: "dc-2027-03-02.note.json", pageId: "dc-2027-03-02", updatedAt: 1_791_800_303_000,
                 live: [Stroke(id: strokeId(3, 1), cell: "note", minX: 40, maxX: 940, points: 6),
                        Stroke(id: strokeId(3, 2), cell: "note", minX: 40, maxX: 520, points: 6)],
                 tombstones: [:], item: Item(id: itemId(3, 1), tool: "pdf", cell: "note", day: "2027-03-02")),
        // 4. An event card's margin, the occurrence of 2027-03-02: two lines and a label.
        Expected(file: "\(eventCardId).note.json", pageId: eventCardId, updatedAt: 1_791_800_403_000,
                 live: [Stroke(id: strokeId(4, 1), cell: "note:2027-03-02", minX: 30, maxX: 960, points: 6),
                        Stroke(id: strokeId(4, 2), cell: "note:2027-03-02", minX: 30, maxX: 600, points: 6)],
                 tombstones: [:], item: Item(id: itemId(4, 1), tool: "text", cell: "note:2027-03-02", day: "2027-03-02")),
    ]

    /// A time after every fixture's (the readers' own edits).
    private static let later = 1_792_000_000_000

    // MARK: - One file, both sides

    private func checkFile(_ e: Expected, file: StaticString = #filePath, line: UInt = #line) throws {
        let bytes = try data(e.file)
        let old = try InkPageCodecV10.decode(bytes)
        let new = try InkPageCodec.decode(bytes)
        let name = e.file

        // What the file holds, on both sides.
        XCTAssertEqual(old.pageId, e.pageId, name, file: file, line: line)
        XCTAssertEqual(new.pageId, e.pageId, name, file: file, line: line)
        XCTAssertEqual(old.updatedAt, e.updatedAt, name, file: file, line: line)
        XCTAssertEqual(new.updatedAt, e.updatedAt, name, file: file, line: line)
        XCTAssertEqual(old.v, 1, name, file: file, line: line)
        XCTAssertTrue(old.unknown.isEmpty && new.unknown.isEmpty, "\(name): no new top-level item (K-5)", file: file, line: line)
        let oldLive = old.liveStrokes.sorted { $0.id < $1.id }
        let newLive = new.liveStrokes.sorted { $0.id < $1.id }
        XCTAssertEqual(oldLive.map(\.id), e.live.map(\.id), "\(name): the live strokes on 1.0", file: file, line: line)
        XCTAssertEqual(newLive.map(\.id), e.live.map(\.id), "\(name): the live strokes today", file: file, line: line)
        for (s, want) in zip(oldLive, e.live) {
            XCTAssertEqual(s.cell.raw, want.cell, "\(name) \(s.id): cell on 1.0", file: file, line: line)
            XCTAssertEqual(s.points.count, want.points, "\(name) \(s.id): no point dropped on 1.0", file: file, line: line)
            XCTAssertEqual(s.points.map(\.x).min(), want.minX, "\(name) \(s.id): left end on 1.0", file: file, line: line)
            XCTAssertEqual(s.points.map(\.x).max(), want.maxX, "\(name) \(s.id): right end on 1.0", file: file, line: line)
        }
        for (s, want) in zip(newLive, e.live) {
            XCTAssertEqual(s.cell.raw, want.cell, "\(name) \(s.id): cell today", file: file, line: line)
            XCTAssertEqual(s.points.count, want.points, "\(name) \(s.id): no point dropped today", file: file, line: line)
            XCTAssertEqual(s.points.map(\.x).min(), want.minX, "\(name) \(s.id): left end today", file: file, line: line)
            XCTAssertEqual(s.points.map(\.x).max(), want.maxX, "\(name) \(s.id): right end today", file: file, line: line)
            XCTAssertEqual(s.dev, "fixture-1.8", "\(name) \(s.id): written by the fixtures' device", file: file, line: line)
        }
        for (a, b) in zip(oldLive, newLive) {
            XCTAssertEqual(a.points.map(\.x), b.points.map(\.x), "\(name) \(a.id): the same x on both", file: file, line: line)
            XCTAssertEqual(a.points.map(\.y), b.points.map(\.y), "\(name) \(a.id): the same y on both", file: file, line: line)
            XCTAssertEqual(a.t, b.t, name, file: file, line: line)
        }
        XCTAssertEqual(old.deleted, e.tombstones, "\(name): tombstones on 1.0", file: file, line: line)
        XCTAssertEqual(new.deleted, e.tombstones, "\(name): tombstones today", file: file, line: line)

        // The item: an entry of an unknown tool on 1.0, kept byte for byte; today an item of 1.7.
        XCTAssertEqual(Array(old.unknownStrokes.keys), [e.item.id], "\(name): the item is kept by 1.0 as an unknown tool", file: file, line: line)
        XCTAssertEqual(old.unknownStrokes[e.item.id]?.serialized(), new.unknownStrokes[e.item.id]?.serialized(),
                       "\(name): the item's JSON is the same on both", file: file, line: line)
        let items = PaperItems.items(in: new)
        XCTAssertEqual(items.map(\.id), [e.item.id], name, file: file, line: line)
        XCTAssertEqual(items.first?.kind.rawValue, e.item.tool, name, file: file, line: line)
        XCTAssertEqual(items.first?.cell, e.item.cell, name, file: file, line: line)
        XCTAssertEqual(items.first?.day, e.item.day, name, file: file, line: line)

        // The bytes each side writes back.
        XCTAssertEqual(try InkPageCodecV10.encode(old), bytes, "\(name): 1.0 writes back the same bytes", file: file, line: line)
        XCTAssertEqual(try InkPageCodec.encode(new), bytes, "\(name): today's Kit writes back the same bytes", file: file, line: line)
        XCTAssertEqual(try InkPageCodecV10.decode(InkPageCodecV10.decompress(InkPageCodecV10.compress(bytes))), old,
                       "\(name): the stored (compressed) form on 1.0", file: file, line: line)

        // 1.0 has no page of this id: no cell, nothing drawn, its lasso reaches nothing; its band migration and merge leave it
        // alone and holding it saves nothing of its own.
        let cells = cellsV10(pageId: e.pageId)
        XCTAssertTrue(cells.isEmpty, "\(name): 1.0 has no cell of this page", file: file, line: line)
        XCTAssertEqual(LedgerV10.drawnIds(page: old, cells: cells), [], "\(name): 1.0 draws nothing", file: file, line: line)
        XCTAssertEqual(LedgerV10.lassoCandidates(page: old, cells: cells), [], "\(name): 1.0's lasso reaches nothing", file: file, line: line)
        XCTAssertEqual(BandMigrationV10.migrate(old), old, name, file: file, line: line)
        XCTAssertFalse(LedgerV10.displayWouldSave(loaded: old), name, file: file, line: line)
        XCTAssertEqual(InkPageV10.merge(old, old), old, name, file: file, line: line)
        XCTAssertEqual(BandMigration.migrate(new), new, name, file: file, line: line)
        XCTAssertEqual(InkPage.merge(new, new), new, name, file: file, line: line)

        // Another 1.8 device's later line on the same page reaches 1.0 by the sync: 1.0's merge, both ways, keeps every entry
        // byte for byte and adds the line.
        let raw = old.jsonValue["strokes"]?.objectValue ?? [:]
        var other = InkPageV10.empty(pageId: e.pageId)
        let cell = try XCTUnwrap(oldLive.first?.cell, name, file: file, line: line)
        other.add(InkStrokeV10(id: "0f0e0d0c-0b0a-4000-9000-0000000018ff", cell: cell, tool: .pen, color: "#1f2937", t: Self.later, dev: "ipad-18",
                               points: [InkPointV10(x: 40, y: 40, dtMs: 0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)]))
        for merged in [InkPageV10.merge(other, old), InkPageV10.merge(old, other)] {
            XCTAssertEqual(merged.liveStrokeIds.sorted(), (e.live.map(\.id) + ["0f0e0d0c-0b0a-4000-9000-0000000018ff"]).sorted(), name, file: file, line: line)
            XCTAssertEqual(merged.deleted, e.tombstones, name, file: file, line: line)
            XCTAssertEqual(merged.unknownStrokes.keys.sorted(), [e.item.id], name, file: file, line: line)
            let mergedRaw = merged.jsonValue["strokes"]?.objectValue ?? [:]
            for (id, json) in raw {
                XCTAssertEqual(mergedRaw[id]?.serialized(), json.serialized(), "\(name) \(id): unchanged by 1.0's merge", file: file, line: line)
            }
        }

        // Today: the id is of the write form (G8), read by CardPageKey, no page of the navigation; the save and transfer doors
        // leave the file as it is (no window name in it); the prototype does not save the real id.
        XCTAssertTrue(SpanGuard.isWriteForm(e.pageId), name, file: file, line: line)
        XCTAssertNotNil(CardPageKey.kind(of: e.pageId), name, file: file, line: line)
        XCTAssertNil(PageNavigation.parse(pageId: e.pageId), name, file: file, line: line)
        XCTAssertEqual(SpanGuard.checkForSave(new), .ok, name, file: file, line: line)
        XCTAssertEqual(SpanGuard.checkForSave(new, mode: .prototype), .refused, name, file: file, line: line)
        XCTAssertTrue(SpanGuard.checkForTransfer(new), name, file: file, line: line)
    }

    /// The app export of every fixture page written by today's Kit, read by 1.0 (the same pages, the same bytes written back)
    /// and imported again.
    private func checkExport(_ expected: [Expected], file: StaticString = #filePath, line: UInt = #line) throws {
        let pages = try expected.map { try InkPageCodec.decode(try data($0.file)) }
        let document = AppExport.Document(exportedAt: "2027-03-02T09:00:00+09:00", app: "ios/1.8 (0)", pages: pages)
        let bytes = AppExport.encode(document)
        let read = try AppExportV10.parse(json: JSONValueV10.parse(bytes))
        XCTAssertEqual(read.pages.map(\.pageId), expected.map(\.pageId), file: file, line: line)
        XCTAssertEqual(read.pages, try expected.map { try InkPageCodecV10.decode(try data($0.file)) }, "1.0 reads the export's pages whole", file: file, line: line)
        XCTAssertEqual(AppExportV10.encode(AppExportV10.Document(exportedAt: read.exportedAt, app: read.app, pages: read.pages)), bytes,
                       "1.0 writes the export back byte for byte", file: file, line: line)
        guard case .app(let imported, let skipped) = try InkImport.parse(bytes) else {
            return XCTFail("the export imports as an app export", file: file, line: line)
        }
        XCTAssertEqual(skipped, 0, file: file, line: line)
        XCTAssertEqual(imported.pages, pages, "today's Kit imports the same pages", file: file, line: line)
    }

    // MARK: - The tests

    /// MANIFEST ⇄ folder both ways, the hashes, every row of shape monday (the 1.0 job copies them into compat11's folder).
    func testEveryCompatReliefFixtureIsPresent() throws {
        let rows = try manifestRows()
        XCTAssertEqual(rows, Self.manifest, "MANIFEST lists the 4 files of fixtures 1–4")
        let all = try FileManager.default.contentsOfDirectory(atPath: Self.folder.path)
        let onDisk = all.filter { $0.hasSuffix(".json") }.sorted()
        XCTAssertEqual(onDisk, rows.map(\.file).sorted(), "every *.json of the folder is in MANIFEST, and every row's file is there")
        XCTAssertEqual(Set(all).subtracting(onDisk), ["MANIFEST"], "the folder holds MANIFEST and the fixtures only")
        XCTAssertEqual(Self.sha256.keys.sorted(), (rows.map(\.file) + ["MANIFEST"]).sorted(), "every file has its SHA-256 in `sha256`")
        for file in rows.map(\.file) + ["MANIFEST"] {
            let bytes = try data(file)
            XCTAssertFalse(bytes.isEmpty, file)
            XCTAssertEqual(Self.hex(bytes), Self.sha256[file], "\(file): the committed bytes (a fixture made again changes `sha256` in the same commit)")
        }
        for row in rows {
            XCTAssertTrue(row.file.hasPrefix(try InkPageCodec.decode(try data(row.file)).pageId + "."), "\(row.file) holds the page its name says")
        }
        XCTAssertEqual(rows.map(\.fixture), [1, 2, 3, 4])
        XCTAssertEqual(Set(rows.map(\.shape)), ["monday"], "every row is of shape monday (the week band's week starts on Monday)")
        XCTAssertEqual(Self.expected.map(\.file), rows.map(\.file), "every MANIFEST row is checked below")
        try checkExport(Self.expected)
    }

    /// Each page as 1.0 and today's Kit read it, write it back and merge it.
    func testEveryReliefPageIsCarriedUnchanged() throws {
        for e in Self.expected {
            try checkFile(e)
        }
    }

    /// The four forms: the week band's date is a Monday (its week's first day), the day band and the day card are of the
    /// same day, the event card's id is 32 lower-case hex with no date; the cells are those 1.8 writes on each.
    func testThePageIdsAndCellsAreTheFormsOf18() throws {
        XCTAssertEqual(CardPageKey.kind(of: "wa-2027-03-01"), .bandWeek)
        XCTAssertEqual(CardPageKey.bandWeekStart("wa-2027-03-01"), .monday)
        XCTAssertEqual(CardPageKey.bandWeek(containing: DayKey(year: 2027, month: 3, day: 5), weekStart: .monday), "wa-2027-03-01")
        XCTAssertEqual(CardPageKey.bandDay(DayKey(year: 2027, month: 3, day: 2)), "da-2027-03-02")
        XCTAssertEqual(CardPageKey.dayCard(DayKey(year: 2027, month: 3, day: 2)), "dc-2027-03-02")
        XCTAssertEqual(CardPageKey.kind(of: Self.eventCardId), .eventCard)
        XCTAssertNil(CardPageKey.day(of: Self.eventCardId))
        XCTAssertEqual(CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 3)).raw, "band:2027-03-03")
        XCTAssertEqual(CardPageKey.bandDayCell.raw, "band")
        XCTAssertEqual(CardPageKey.dayNoteCell.raw, "note")
        XCTAssertEqual(CardPageKey.eventNoteCell(DayKey(year: 2027, month: 3, day: 2)).raw, "note:2027-03-02")
        // No old version's navigation has such a page, and no cell begins with "allday" (1.0's band migration leaves them).
        for e in Self.expected {
            XCTAssertNil(PageNavigation.parse(pageId: e.pageId), e.file)
            XCTAssertTrue((e.live.map(\.cell) + [e.item.cell]).allSatisfy { !$0.hasPrefix("allday") && !$0.contains("|") }, e.file)
        }
    }
}
