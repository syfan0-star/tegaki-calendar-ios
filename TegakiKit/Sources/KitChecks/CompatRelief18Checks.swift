// KitChecks: the compat-relief fixtures of 1.8 (docs/R1_8_CONTRACT.md §4 K-7, §5.4 "互換", §3.10, §3.11; role G), section
// "compat-relief (1.8)": TegakiKit/Tests/Fixtures/compat-relief holds MANIFEST and every file byte for byte what the maker
// (CompatRelief18Fixtures.swift) writes; no name is that of a compat11, compat-span, compat-span-143 or compat-span-17 file (the
// 1.0 job copies the files into compat11's folder); each file as today's Kit reads it (its page id of the write form, its cells,
// its strokes, tombstone and item, no window name, saved and sent as it is); merges; and the frozen 1.0 copy file by file (1.0
// never opens such a page: no cell, nothing drawn, read and written back to the same bytes, kept through the merge, the band
// migration, the export and the import). main.swift calls `writeCompatReliefFixtures()` for `--write-compat-relief [<folder>]`
// before any check and `runCompatReliefChecks()` after `runCardPageChecks()`.
import Foundation
import CoreGraphics
import Layout
import InkModel
import Compat10
import CompatFixtures
import CompatSpanFixtures
import CompatSpan143Fixtures

// MARK: - --write-compat-relief [<folder>] (§5.4)

/// Writes the compat-relief fixtures and MANIFEST into TegakiKit/Tests/Fixtures/compat-relief/ or <folder> (the argument after
/// the flag; `--out <folder>` is read too, as the other writers take it), lists each file as new, unchanged or changed, and
/// exits without running the checks.
func writeCompatReliefFixtures() -> Never {
    let arguments = CommandLine.arguments
    var folder = CompatRelief18.committedFolder
    if let i = arguments.firstIndex(of: "--write-compat-relief"), i + 1 < arguments.count, !arguments[i + 1].hasPrefix("--") {
        folder = URL(fileURLWithPath: arguments[i + 1], isDirectory: true)
    } else if let i = arguments.firstIndex(of: "--out") {
        guard i + 1 < arguments.count else {
            print("KitChecks: --out needs a folder")
            exit(2)
        }
        folder = URL(fileURLWithPath: arguments[i + 1], isDirectory: true)
    }
    do {
        let results = try CompatRelief18.write(to: folder)
        for (name, result) in results {
            print("\(result.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0))\(name)")
        }
        let changed = results.filter { $0.result == .changed }.count
        let new = results.filter { $0.result == .new }.count
        print("KitChecks: wrote the compat-relief fixtures to \(folder.path) (\(results.count) files: \(new) new, \(changed) changed)")
        exit(0)
    } catch {
        print("KitChecks: writing the compat-relief fixtures failed: \(error)")
        exit(1)
    }
}

// MARK: - The checks

func runCompatReliefChecks() {
    section("compat-relief (1.8)")
    let before = passed + failures.count
    compatReliefChecks()
    print("   \(passed + failures.count - before) checks in this section")
}

/// What a fixture holds: live strokes (cell → count), tombstones, its item (kind, cell, day).
private struct HoldsRelief {
    let strokes: [String: Int]
    let tombstones: Int
    let item: (PaperItemKind, String, String)
}

private func compatReliefChecks() {
    let fm = FileManager.default
    typealias F = CompatRelief18
    let folder = F.committedFolder

    // MANIFEST and the files, byte for byte what the maker writes; the maker writes the same bytes twice.
    let manifest = try? Data(contentsOf: folder.appendingPathComponent(F.manifestName))
    checkEqual(manifest, F.manifestData(), "compat-relief: MANIFEST is what the maker writes (KitChecks --write-compat-relief)")
    let listed = manifest.flatMap(CompatSpanFixtures.parseManifest) ?? []
    checkEqual(listed, F.entries, "compat-relief: MANIFEST lists every file with its fixture number and shape")
    checkEqual(listed.map(\.fixture), [1, 2, 3, 4], "compat-relief: fixtures 1–4 of §5.4, one file each")
    check(listed.allSatisfy { $0.shape == .monday }, "compat-relief: every file is of shape monday (the week band is of a Monday-start week)")
    let onDisk = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).filter { $0.hasSuffix(".json") }.sorted()
    checkEqual(onDisk, listed.map(\.name).sorted(), "compat-relief: every *.json of the folder is in MANIFEST, and every listed file is there")
    let others = Set((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).subtracting(onDisk).subtracting([F.manifestName])
    check(others.isEmpty, "compat-relief: the folder holds only MANIFEST and the fixtures (\(others.sorted()))")
    let made = F.make()
    for (name, data) in made {
        check((try? Data(contentsOf: folder.appendingPathComponent(name))) == data, "compat-relief: \(name) is what the maker writes")
    }
    check(F.make().map(\.data) == made.map(\.data) && F.manifestData() == F.manifestData(), "compat-relief: the maker writes the same bytes again")
    let taken = Set(CompatSpanFixtures.entries.map(\.name) + CompatSpan143Fixtures.entries.map(\.name) + CompatSpan17.entries.map(\.name)
                    + CompatFixtures.smallNames + CompatFixtures.largeNames + [CompatFixtures.digests])
    check(listed.allSatisfy { !taken.contains($0.name) },
          "compat-relief: no file has the name of a compat11, compat-span, compat-span-143 or compat-span-17 file (the 1.0 job copies them into compat11)")
    let listedIds: Set<String> = Set(listed.map { e -> String in String(e.name.prefix { $0 != "." }) })
    let takenIds: Set<String> = Set(taken.map { name -> String in String(name.prefix { $0 != "." }) })
    check(listedIds.isDisjoint(with: takenIds), "compat-relief: no page id is that of a file of the other folders")

    // Each file as today's Kit reads it.
    var pages: [String: InkPage] = [:]
    var files: [String: Data] = [:]
    for e in listed {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent(e.name)), let page = try? InkPageCodec.decode(data),
              let raw = try? JSONValue.parse(data) else {
            check(false, "compat-relief: \(e.name) reads")
            continue
        }
        pages[e.name] = page
        files[e.name] = data
        check((try? InkPageCodec.encode(page)) == data, "compat-relief: \(e.name) is read and written back unchanged")
        check(e.name.hasPrefix(page.pageId + ".") && page.v == 1 && page.unknown.isEmpty,
              "compat-relief: \(e.name) holds \(page.pageId), v 1, no new top-level key (K-5)")
        check(SpanGuard.isWriteForm(page.pageId) && CardPageKey.kind(of: page.pageId) != nil && PageNavigation.parse(pageId: page.pageId) == nil,
              "compat-relief: \(e.name)'s page id is of the write form (G8), read by CardPageKey, no page of the navigation")
        check(SpanGuard.checkForSave(page) == .ok && SpanGuard.checkForTransfer(page), "compat-relief: \(e.name) has no window name (saves and goes out as it is)")
        checkEqual(SpanGuard.checkForSave(page, mode: .prototype), .refused, "compat-relief: \(e.name) the prototype does not save the real id (G8-3)")
        let items = PaperItems.items(in: page)
        checkEqual(items.count, page.unknownStrokes.count, "compat-relief: \(e.name) every unknown-tool entry reads as an item")
        check(items.allSatisfy { PaperItem.isWritableId($0.id) && PaperItem.isWritableCell($0.cell) && $0.dev == F.device && $0.day != nil },
              "compat-relief: \(e.name) every item id is a lower-case UUID (K-10), its cell not allday (K-1), its day written")
        check(page.strokes.values.allSatisfy { InkStroke.isValidId($0.id) && !$0.id.contains("|") && !$0.cell.raw.hasPrefix("allday") && $0.dev == F.device },
              "compat-relief: \(e.name) every stroke id and cell is of 1.8's own (no |, no allday)")
        let times = page.strokes.values.map { Int64($0.t) } + items.map(\.t) + page.deleted.values.map(Int64.init) + [Int64(page.updatedAt)]
        check(times.allSatisfy { $0 > 1_791_700_000_000 && $0 < 1_792_000_000_000 },
              "compat-relief: \(e.name) every time is after compat-span-17's and before the readers' own edits (1,792,000,000,000)")
        checkEqual(page.updatedAt, Int(times.max() ?? 0), "compat-relief: \(e.name) updatedAt is the time of its last edit")
        check(InkPage.merge(page, page) == page, "compat-relief: \(e.name) merged with itself, the same page")
        check(raw["strokes"]?.objectValue?.count == page.strokes.count + page.unknownStrokes.count,
              "compat-relief: \(e.name) every entry of the file is a stroke or an item")
    }

    // What each file holds (§5.4: the week band's three columns with a tombstone, one item of 1.7 each).
    let expected: [String: HoldsRelief] = [
        F.weekBand: HoldsRelief(strokes: ["band:2027-03-01": 1, "band:2027-03-03": 1, "band:2027-03-05": 1], tombstones: 1,
                                item: (.text, "band:2027-03-05", "2027-03-05")),
        F.dayBand: HoldsRelief(strokes: ["band": 2], tombstones: 0, item: (.photo, "band", "2027-03-02")),
        F.dayCard: HoldsRelief(strokes: ["note": 2], tombstones: 0, item: (.pdf, "note", "2027-03-02")),
        F.eventCard: HoldsRelief(strokes: ["note:2027-03-02": 2], tombstones: 0, item: (.text, "note:2027-03-02", "2027-03-02")),
    ]
    checkEqual(Set(expected.keys), Set(listed.map(\.name)), "compat-relief: every MANIFEST row has what it holds written out here")
    for (name, holds) in expected {
        guard let page = pages[name] else { continue }
        var cells: [String: Int] = [:]
        for s in page.liveStrokes { cells[s.cell.raw, default: 0] += 1 }
        let items = PaperItems.items(in: page)
        check(cells == holds.strokes && page.deleted.count == holds.tombstones && items.count == 1
              && items.first.map { $0.kind == holds.item.0 && $0.cell == holds.item.1 && $0.day == holds.item.2 } == true,
              "compat-relief: \(name) holds \(holds.strokes), \(holds.tombstones) tombstone(s), a \(holds.item.0.rawValue) in \(holds.item.1) on \(holds.item.2) (got \(cells), \(page.deleted.count), \(items.map { "\($0.kind.rawValue) \($0.cell) \($0.day ?? "-")" }))")
    }
    // The page ids: the week band of the Monday 2027-03-01, the band and the card of 2027-03-02, the event card's key.
    checkEqual(pages[F.weekBand]?.pageId, CardPageKey.bandWeek(containing: DayKey(year: 2027, month: 3, day: 3), weekStart: .monday),
               "compat-relief: 1 is the week band of the Monday-start week of 2027-03-03")
    checkEqual(pages[F.weekBand].flatMap { CardPageKey.bandWeekStart($0.pageId) }, .monday, "compat-relief: 1 the week band's start is Monday")
    checkEqual(pages[F.dayBand]?.pageId, CardPageKey.bandDay(F.eventDay), "compat-relief: 2 is the day band of 2027-03-02")
    checkEqual(pages[F.dayCard]?.pageId, CardPageKey.dayCard(F.eventDay), "compat-relief: 3 is the day card of 2027-03-02")
    checkEqual(pages[F.eventCard]?.pageId, F.eventPageId, "compat-relief: 4 is the event card ec-5385a18d531e690c00d8aa77fabbc1e7")
    check(pages[F.eventCard].map { CardPageKey.kind(of: $0.pageId) == .eventCard && CardPageKey.day(of: $0.pageId) == nil } == true,
          "compat-relief: 4 the event card's id is 32 lower-case hex, no date in it")
    if let page = pages[F.weekBand] {
        checkEqual(page.deleted.keys.sorted(), [F.strokeId(1, 3)], "compat-relief: 1 the erased stroke's tombstone")
        check(page.strokes[F.strokeId(1, 3)] == nil, "compat-relief: 1 the erased stroke is gone from the strokes")
    }
    if let pdf = pages[F.dayCard].flatMap({ PaperItems.items(in: $0).first }) {
        check(pdf.doc != nil && pdf.db != nil && pdf.page == 1 && pdf.pages == 2 && pdf.name == "Agenda" && pdf.img != pdf.doc,
              "compat-relief: 3 the PDF has doc, db, page, pages, name (the page's picture is another img)")
    }
    if let label = pages[F.eventCard].flatMap({ PaperItems.items(in: $0).first }) {
        check(label.text?.contains("\n") == true && label.labelColor == .sky && label.labelSize == .large,
              "compat-relief: 4 the label keeps its line break, sky, large")
    }

    // Merges: a late clock, two moves at once, a delete; the round trip.
    let later: Int64 = 1_791_950_000_000
    for (name, page) in pages.sorted(by: { $0.key < $1.key }) {
        let lateId = "0f0e0d0c-0b0a-4000-8000-0000000000e8"
        let lateLabel = PaperItem(id: lateId, kind: .text, cell: PaperItems.items(in: page).first?.cell ?? "note", rect: CGRect(x: 10, y: 10, width: 80, height: 30),
                                  t: 1_700_000_000_000, dev: "late", day: "2027-03-02", text: "late", color: "rose", size: 16)
        let late = PaperItemEdit.add(lateLabel.jsonValue, id: lateId, to: InkPage(pageId: page.pageId), now: 1_700_000_000_000)
        let mergedLate = InkPage.merge(page, late)
        check(mergedLate == InkPage.merge(late, page) && mergedLate.unknownStrokes[lateId] != nil && mergedLate.updatedAt == page.updatedAt
              && page.unknownStrokes.allSatisfy { mergedLate.unknownStrokes[$0.key] == $0.value } && mergedLate.liveStrokeCount == page.liveStrokeCount
              && mergedLate.deleted == page.deleted,
              "compat-relief: \(name) an item from a late clock merges in both ways, every item, stroke and tombstone kept")
        guard let first = PaperItems.items(in: page).first else { continue }
        let one = PaperItemEdit.replace(id: first.id, newId: "0f0e0d0c-0b0a-4000-8000-0000000000c8", in: page, now: later) { $0["t"] = .number(Double(later)) }
        let two = PaperItemEdit.replace(id: first.id, newId: "0f0e0d0c-0b0a-4000-8000-0000000000c9", in: page, now: later + 7) { $0["t"] = .number(Double(later + 7)) }
        let both = InkPage.merge(one, two)
        check(both == InkPage.merge(two, one) && both.unknownStrokes["0f0e0d0c-0b0a-4000-8000-0000000000c8"] != nil
              && both.unknownStrokes["0f0e0d0c-0b0a-4000-8000-0000000000c9"] != nil && both.unknownStrokes[first.id] == nil
              && both.deleted[first.id] == Int(later + 7) && PaperItems.count(in: both) == PaperItems.count(in: page) + 1,
              "compat-relief: \(name) two moves at once leave two copies and one tombstone (K-2)")
        check(SpanGuard.checkForSave(both) == .ok && SpanGuard.checkForTransfer(both), "compat-relief: \(name) the merged page saves and goes out as it is")
        var erased = page
        if let s = page.liveStrokes.first { erased.remove(ids: [s.id], at: Int(later)) }
        let mergedErase = InkPage.merge(page, erased)
        check(mergedErase == InkPage.merge(erased, page) && mergedErase.liveStrokeCount == page.liveStrokeCount - 1,
              "compat-relief: \(name) an erased stroke stays erased when merged with a page that still has it")
        if let bytes = try? InkPageCodec.encode(both), let back = try? InkPageCodec.decode(bytes) {
            check(back == both && (try? InkPageCodec.encode(back)) == bytes, "compat-relief: \(name) the merged page reads back to the same bytes")
        } else {
            check(false, "compat-relief: \(name) the merged page encodes")
        }
    }

    // The frozen 1.0 copy, file by file: 1.0 never opens these pages (no cell), reads them, keeps every stroke, item and
    // tombstone, writes the same bytes, draws nothing, and its band migration and merge leave them alone.
    for e in listed {
        guard let data = files[e.name], let new = pages[e.name], let old = try? InkPageCodecV10.decode(data) else {
            check(false, "compat-relief 1.0: \(e.name) reads on 1.0")
            continue
        }
        let newJSON = new.jsonValue["strokes"]?.objectValue ?? [:]
        let oldJSON = old.jsonValue["strokes"]?.objectValue ?? [:]
        check(old.strokes.count == new.strokes.count && old.unknownStrokes.count == new.unknownStrokes.count && old.deleted == new.deleted
              && Set(oldJSON.keys) == Set(newJSON.keys) && newJSON.allSatisfy { oldJSON[$0.key]?.serialized() == $0.value.serialized() },
              "compat-relief 1.0: \(e.name) every stroke, item and tombstone is the same on 1.0")
        checkEqual((try? InkPageCodecV10.encode(old)), data, "compat-relief 1.0: \(e.name) 1.0 writes back the same bytes")
        let cells = cellsV10(pageId: old.pageId)
        check(cells.isEmpty, "compat-relief 1.0: \(e.name) 1.0 has no page of this id (no cell)")
        checkEqual(LedgerV10.drawnIds(page: old, cells: cells), [], "compat-relief 1.0: \(e.name) 1.0 draws nothing of it")
        check(LedgerV10.lassoCandidates(page: old, cells: cells).isEmpty, "compat-relief 1.0: \(e.name) 1.0's lasso reaches nothing of it")
        check(BandMigrationV10.migrate(old) == old && InkPageV10.merge(old, old) == old && !LedgerV10.displayWouldSave(loaded: old),
              "compat-relief 1.0: \(e.name) 1.0's band migration and merge leave it alone, it saves nothing of its own")
    }

    // Export and import: today's Kit writes, 1.0 reads and writes the same bytes, today's Kit imports the same pages.
    let all = listed.compactMap { pages[$0.name] }
    let export = AppExport.encode(AppExport.Document(exportedAt: "2027-03-02T09:00:00+09:00", app: "ios/1.8 (0)", pages: all))
    if let json10 = try? JSONValueV10.parse(export), let doc10 = try? AppExportV10.parse(json: json10) {
        check(AppExportV10.encode(doc10) == export && doc10.pages.count == all.count
              && zip(doc10.pages, all).allSatisfy { (try? InkPageCodecV10.encode($0.0)) == (try? InkPageCodec.encode($0.1)) },
              "compat-relief: 1.0 reads the export of every fixture page and writes the same bytes back")
    } else {
        check(false, "compat-relief: 1.0 reads the export of the fixture pages")
    }
    if case .app(let doc, let skipped)? = try? InkImport.parse(export) {
        check(skipped == 0 && doc.pages == all && doc.pages.allSatisfy(SpanGuard.checkForTransfer),
              "compat-relief: the export imports into the same pages and every page passes the import door")
    } else {
        check(false, "compat-relief: the export of the fixture pages imports")
    }
}
