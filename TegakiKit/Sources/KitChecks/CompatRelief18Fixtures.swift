// KitChecks: the maker of the compat-relief fixtures of 1.8 (docs/R1_8_CONTRACT.md §4 K-7, §5.4 "互換", §3.10, §3.11; role G):
// one page of each of the four page ids 1.8 adds, in TegakiKit/Tests/Fixtures/compat-relief, the shape of compat-span-17 (a
// fourth folder next to compat-span, compat-span-143 and compat-span-17). Every page holds strokes in the cells 1.8 writes
// there and one item of 1.7 (a photo, a PDF or a text label, made with `PaperItem.jsonValue` and `PaperItemEdit.add` as 1.7
// pastes it), then `InkPageCodec.encode`, so the bytes are what a 1.8 device saves. No version before 1.8 opens any of these
// pages (no page of their navigation has such an id); they carry them through the sync, the export and the import (F2).
//
// The fixture numbers (1–4, this folder's own):
// 1. `wa-2027-03-01` (the week's all-day band of the Monday 2027-03-01): strokes in three columns (`band:2027-03-01`,
//    `band:2027-03-03`, `band:2027-03-05`), a fourth stroke erased (its tombstone), and a text label in `band:2027-03-05`.
// 2. `da-2027-03-02` (the day's all-day band): two strokes in `band` and a photo.
// 3. `dc-2027-03-02` (the day card's margin, 1,000 lu wide): two strokes in `note` and a PDF.
// 4. `ec-5385a18d531e690c00d8aa77fabbc1e7` (an event card's margin): two strokes in `note:2027-03-02` (the occurrence's day) and a
//    text label. The id was made once with `CardPageKey.eventCard(seriesExternalId:occurrenceDay:)` (r18-w-base e422c35, the series
//    "4D2B7E10-1A8C-4F3E-9B65-0C7D2E8F1A30" on 2027-03-02) and is written out here, so a later change of the key's hash does not
//    change the fixture: what an old version does with the page depends only on its form ("ec-" + 32 lower-case hex).
//
// Ids are lower-case UUIDs made from the fixture and a number, times are 1,791,800,000,000 + … (after compat-span-17's,
// before the 1,792,000,000,000 the readers use for their own edits), and the sha256 values are those of short fixed texts,
// so the bytes are the same on every run and every machine. `KitChecks --write-compat-relief [<folder>]` calls `write(to:)`
// (CompatRelief18Checks.swift).
import Foundation
import CoreGraphics
import CryptoKit
import Layout
import InkModel
import CompatSpanFixtures

enum CompatRelief18 {
    typealias Entry = CompatSpanFixtures.Entry
    typealias WriteResult = CompatSpanFixtures.WriteResult

    static let folderName = "compat-relief"
    static let manifestName = "MANIFEST"
    static let device = "fixture-1.8"
    static let baseTime: Int64 = 1_791_800_000_000

    /// The day of the event card's occurrence (fixture 4) and of the day band and the day card (fixtures 2 and 3).
    static let eventDay = DayKey(year: 2027, month: 3, day: 2)
    /// The event card of fixture 4 (written out, see the head of this file).
    static let eventPageId = "ec-5385a18d531e690c00d8aa77fabbc1e7"

    static let weekBand = "wa-2027-03-01.band.json"
    static let dayBand = "da-2027-03-02.band.json"
    static let dayCard = "dc-2027-03-02.note.json"
    static var eventCard: String { eventPageId + ".note.json" }

    /// The MANIFEST's lines, in its order. Every page is of shape monday: the week band is of a Monday-start week, and the
    /// others are not weeks.
    static var entries: [Entry] {
        [
            Entry(name: weekBand, fixture: 1, shape: .monday),
            Entry(name: dayBand, fixture: 2, shape: .monday),
            Entry(name: dayCard, fixture: 3, shape: .monday),
            Entry(name: eventCard, fixture: 4, shape: .monday),
        ]
    }

    /// `TegakiKit/Tests/Fixtures/compat-relief/` of this checkout (found from this file, no bundle resources).
    static var committedFolder: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // KitChecks/
            .deletingLastPathComponent()   // Sources/
            .deletingLastPathComponent()   // TegakiKit/
            .appendingPathComponent("Tests", isDirectory: true)
            .appendingPathComponent("Fixtures", isDirectory: true)
            .appendingPathComponent(folderName, isDirectory: true)
    }

    /// `MANIFEST`: two comment lines, then "<file> <fixture> <shape>" per file (compat-span's form).
    static func manifestData() -> Data {
        var text = "# compat-relief fixtures (docs/R1_8_CONTRACT.md §4 K-7, §5.4): the four pages of 1.8 (the week's and the day's all-day band, the day card's and an event card's margin), made by KitChecks --write-compat-relief.\n"
        text += "# One line per file: <file> <fixture number> <shape>.\n"
        for e in entries { text += "\(e.name) \(e.fixture) \(e.shape.rawValue)\n" }
        return Data(text.utf8)
    }

    // MARK: - Ids, times, digests

    /// The id of item n of fixture f: a lower-case UUID (K-10).
    static func itemId(_ f: Int, _ n: Int) -> String {
        String(format: "%08x-0018-4000-8000-%012x", f, n)
    }

    /// The id of stroke n of fixture f.
    static func strokeId(_ f: Int, _ n: Int) -> String {
        String(format: "%08x-0018-4000-9000-%012x", f, n)
    }

    /// The time of step n of fixture f.
    static func time(_ f: Int, _ n: Int) -> Int64 {
        baseTime + Int64(f) * 100_000 + Int64(n) * 1_000
    }

    /// The sha256 (64 lower-case hexadecimal characters) of a fixed text: what stands for a picture or a PDF here.
    static func digest(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Writing

    /// A pen stroke of `count` points from (x0, y) to (x1, y), cell-relative, written at t.
    static func stroke(_ id: String, cell: CellKey, x0: CGFloat, x1: CGFloat, y: CGFloat, t: Int64, count: Int = 6) -> InkStroke {
        let points = (0..<count).map { i -> InkPoint in
            let x = x0 + (x1 - x0) * CGFloat(i) / CGFloat(max(1, count - 1))
            return InkPoint(x: x, y: y + CGFloat(i % 2) * 4, dtMs: i * 16, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 1.571, altitude: 0.785)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: Int(t), dev: device, points: points)
    }

    static func write(_ page: inout InkPage, _ s: InkStroke) {
        page.add(s, at: s.t)
        precondition(page.strokes[s.id] != nil, "compat-relief: \(page.pageId) refused the stroke \(s.id)")
    }

    /// Pastes `item` as 1.7 does (`PaperItemEdit.add`); traps when the page refuses it (a maker that cannot make its fixture
    /// must not write a smaller one).
    static func paste(_ page: inout InkPage, _ item: PaperItem) {
        let before = page
        page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
        precondition(page != before && page.unknownStrokes[item.id] != nil, "compat-relief: \(page.pageId) refused \(item.id)")
    }

    // MARK: - The fixtures

    static func fixture1() -> InkPage {
        var page = InkPage(pageId: "wa-2027-03-01")
        // Three columns of the Monday-start week (x from the column's left edge, y from the band's top, lu).
        write(&page, stroke(strokeId(1, 1), cell: CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 1)), x0: 12, x1: 170, y: 14, t: time(1, 1)))
        write(&page, stroke(strokeId(1, 2), cell: CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 3)), x0: 20, x1: 150, y: 22, t: time(1, 2)))
        write(&page, stroke(strokeId(1, 3), cell: CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 3)), x0: 20, x1: 120, y: 40, t: time(1, 3)))
        write(&page, stroke(strokeId(1, 4), cell: CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 5)), x0: 8, x1: 182, y: 30, t: time(1, 4)))
        // The second stroke of 2027-03-03 erased: its tombstone.
        page.remove(ids: [strokeId(1, 3)], at: Int(time(1, 5)))
        precondition(page.deleted[strokeId(1, 3)] == Int(time(1, 5)), "compat-relief: the erase of fixture 1")
        paste(&page, PaperItem(id: itemId(1, 1), kind: .text, cell: CardPageKey.bandCell(DayKey(year: 2027, month: 3, day: 5)).raw,
                               rect: CGRect(x: 10, y: 4, width: 170, height: 40), t: time(1, 6), dev: device, day: "2027-03-05",
                               text: "Holiday", color: "sage", size: 16))
        return page
    }

    static func fixture2() -> InkPage {
        var page = InkPage(pageId: "da-2027-03-02")
        write(&page, stroke(strokeId(2, 1), cell: CardPageKey.bandDayCell, x0: 40, x1: 420, y: 16, t: time(2, 1)))
        write(&page, stroke(strokeId(2, 2), cell: CardPageKey.bandDayCell, x0: 460, x1: 900, y: 34, t: time(2, 2)))
        paste(&page, PaperItem(id: itemId(2, 1), kind: .photo, cell: CardPageKey.bandDayCell.raw, rect: CGRect(x: 600, y: 2, width: 64, height: 44),
                               t: time(2, 3), dev: device, day: "2027-03-02", img: digest("compat-relief photo 2-a"), iw: 4032, ih: 3024, ib: 2_048_000))
        return page
    }

    static func fixture3() -> InkPage {
        var page = InkPage(pageId: "dc-2027-03-02")
        // The margin is 1,000 lu wide, its origin the margin's top-left (K-4).
        write(&page, stroke(strokeId(3, 1), cell: CardPageKey.dayNoteCell, x0: 40, x1: 940, y: 60, t: time(3, 1)))
        write(&page, stroke(strokeId(3, 2), cell: CardPageKey.dayNoteCell, x0: 40, x1: 520, y: 180, t: time(3, 2)))
        paste(&page, PaperItem(id: itemId(3, 1), kind: .pdf, cell: CardPageKey.dayNoteCell.raw, rect: CGRect(x: 620, y: 120, width: 140, height: 198),
                               t: time(3, 3), dev: device, day: "2027-03-02", img: digest("compat-relief pdf page 3-a"), iw: 1448, ih: 2048, ib: 300_000,
                               doc: digest("compat-relief pdf 3-a"), db: 1_500_000, page: 1, pages: 2, name: "Agenda"))
        return page
    }

    static func fixture4() -> InkPage {
        var page = InkPage(pageId: eventPageId)
        let cell = CardPageKey.eventNoteCell(eventDay)
        write(&page, stroke(strokeId(4, 1), cell: cell, x0: 30, x1: 960, y: 50, t: time(4, 1)))
        write(&page, stroke(strokeId(4, 2), cell: cell, x0: 30, x1: 600, y: 140, t: time(4, 2)))
        paste(&page, PaperItem(id: itemId(4, 1), kind: .text, cell: cell.raw, rect: CGRect(x: 640, y: 100, width: 300, height: 70), t: time(4, 3),
                               dev: device, day: "2027-03-02", text: "Bring the slides\nRoom 4", color: "sky", size: 22))
        return page
    }

    // MARK: - Making them

    static var pages: [String: InkPage] {
        [weekBand: fixture1(), dayBand: fixture2(), dayCard: fixture3(), eventCard: fixture4()]
    }

    /// The files, in `entries` order.
    static func make() -> [(name: String, data: Data)] {
        let made = pages
        return entries.map { e in (e.name, try! InkPageCodec.encode(made[e.name]!)) }
    }

    /// Writes every fixture and `MANIFEST` into `folder` (made when missing) and says, per file, whether it was new,
    /// unchanged or changed. Other files are not touched.
    @discardableResult
    static func write(to folder: URL) throws -> [(name: String, result: WriteResult)] {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var out: [(name: String, result: WriteResult)] = []
        for (name, data) in make() + [(manifestName, manifestData())] {
            let url = folder.appendingPathComponent(name)
            let old = try? Data(contentsOf: url)
            let result: WriteResult = old == nil ? .new : (old == data ? .unchanged : .changed)
            if result != .unchanged { try data.write(to: url, options: .atomic) }
            out.append((name, result))
        }
        return out
    }
}
