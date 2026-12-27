import Foundation
import CoreGraphics
import InkModel
import Layout

// tools/span-compat (docs/M7C_CONTRACT.md §6.3, §10.4): an old version's REAL TegakiKit reads EVERY compat-span
// fixture (TegakiKit/Tests/Fixtures/compat-span, the Monday and the Sunday shapes) and must neither lose nor
// change anything: the items and tombstones it reads, the bytes it writes back, what its layout draws and its
// lasso reaches (`InkLedger.drawing()` and the lasso's candidates: the live strokes of the cells the layout has),
// what opening, merging and its own erase and edit do, and the app export's round trip.
// 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3, 0g-30): the same for the folder compat-span-143 (the month and the year joined
// sideways), one folder per run; its expectations are `expectedDrawn143` of the Version.swift.
// 1.7 (docs/R1_7_CONTRACT.md §4.2, 0q-35): the same for the folder compat-span-17 (pages with 1.7's items: photos, PDFs and
// text labels, unknown tools to every version here); its expectations are `expectedDrawn17` (strokes only: an item is not one).
// 1.8 (docs/R1_8_CONTRACT.md §4, §5.4): the same for the folder compat-relief (one page of each id 1.8 adds: wa-, da-, dc-,
// ec-). No version here has a page of these ids: it never opens them and draws nothing (`expectedDrawnRelief`, every row
// nil), and it carries them unchanged (read, written back, merged, erased nothing, exported and imported).
//
//   Probe <compat-span, compat-span-143, compat-span-17 or compat-relief folder>
//
// Prints a line per file, FAIL lines, and last `span-compat <version>: N checks, F failed`; exits 1 on a failure.

let arguments = CommandLine.arguments
guard arguments.count == 2 else {
    print("usage: Probe <compat-span, compat-span-143, compat-span-17 or compat-relief folder>")
    exit(2)
}
let folder = URL(fileURLWithPath: arguments[1], isDirectory: true)
// 1.4.3: each folder has its own table of what this version draws (a file is in one folder only).
let is143 = folder.lastPathComponent == "compat-span-143"
let is17 = folder.lastPathComponent == "compat-span-17"
let isRelief = folder.lastPathComponent == "compat-relief"
let expectations: [String: Int?] = is143 ? expectedDrawn143 : (is17 ? expectedDrawn17 : (isRelief ? expectedDrawnRelief : expectedDrawn))
let expectationsName = is143 ? "expectedDrawn143" : (is17 ? "expectedDrawn17" : (isRelief ? "expectedDrawnRelief" : "expectedDrawn"))

// MANIFEST ⇄ folder, both ways; every row has this version's expectation.
let rows = readManifest(folder)
let onDisk = ((try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []).filter { $0.hasSuffix(".json") }.sorted()
check(!rows.isEmpty, "MANIFEST: has rows")
check(onDisk == rows.map(\.file).sorted(), "MANIFEST ⇄ folder: every *.json is listed and every row's file is there (\(onDisk.count) files, \(rows.count) rows)")
if isRelief {
    // 1.8: the week band of compat-relief is of a Monday-start week, the other pages are not weeks.
    check(Set(rows.map(\.shape)) == ["monday"], "MANIFEST: Monday rows only (compat-relief)")
} else {
    check(Set(rows.map(\.shape)) == ["monday", "sunday"], "MANIFEST: Monday and Sunday rows")
}
check(Set(expectations.keys) == Set(rows.map(\.file)),
      "every MANIFEST row has this version's expectation in tools/span-compat/\(versionFolder)/Version.swift's \(expectationsName) (missing: \(Set(rows.map(\.file)).subtracting(expectations.keys).sorted()), not in MANIFEST: \(Set(expectations.keys).subtracting(rows.map(\.file)).sorted()))")

var pages: [InkPage] = []
for row in rows {
    let name = row.file
    let before = (checkCount, failureCount)
    guard let data = try? Data(contentsOf: folder.appendingPathComponent(name)),
          let page = try? InkPageCodec.decode(data),
          let raw = try? JSONValue.parse(data) else {
        check(false, "\(name): reads")
        continue
    }
    pages.append(page)

    // What it reads and writes back.
    check(name.hasPrefix(page.pageId + "."), "\(name): holds the page its name says (\(page.pageId))")
    check((try? InkPageCodec.encode(page)) == data, "\(name): writes back the same bytes")
    check(InkPage(json: page.jsonValue) == page, "\(name): its JSON reads back to the same page")
    check((try? InkPageCodec.decode(InkPageCodec.decompress(InkPageCodec.compress(data)))) == page, "\(name): the stored (compressed) form reads to the same page")
    let rawItems = raw["strokes"]?.objectValue ?? [:]
    check(Set(page.strokes.keys).union(page.unknownStrokes.keys) == Set(rawItems.keys) && Set(page.strokes.keys).isDisjoint(with: page.unknownStrokes.keys),
          "\(name): every item of the file is kept (\(rawItems.count) items: \(page.strokes.count) strokes, \(page.unknownStrokes.count) of unknown tools)")
    check(page.strokes.allSatisfy { $0.value.jsonValue.serialized() == rawItems[$0.key]?.serialized() },
          "\(name): every stroke as written (id, cell, tool, every point: none cut, none moved)")
    check(page.unknownStrokes.allSatisfy { $0.value.serialized() == rawItems[$0.key]?.serialized() }, "\(name): every item of an unknown tool as written")
    check(page.jsonValue["deleted"]?.serialized() == raw["deleted"]?.serialized(), "\(name): every tombstone as written (\(page.deleted.count))")
    if case .week(let first)? = pageRef(page.pageId) {
        check((first.weekday == 0) == (row.shape == "sunday"), "\(name): the MANIFEST's shape \(row.shape) is the week's (weekday \(first.weekday), 0 = Sunday)")
    } else if is143 || is17, case .month? = pageRef(page.pageId) {
        // 1.4.3 (fixture 11; compat-span-143 and, since 1.7, compat-span-17's fixture 2; compat-span's months stay monday): a month written in a Sunday-start
        // window is of shape sunday. Its id and its memo are the same under both starts (always 6 rows of 42 days), but
        // every version here lays a month out Monday-first, so a day cell of a Sunday grid would be read in another place:
        // a month of shape sunday holds memo strokes only.
        let notMemo = page.liveStrokes.filter { $0.cell != .memo }.map(\.cell.raw)
        check(row.shape == "monday" || notMemo.isEmpty,
              "\(name): a month page is of shape monday, or of shape sunday with memo strokes only (shape \(row.shape), cells not memo: \(notMemo))")
    } else {
        check(row.shape == "monday", "\(name): a page that is not a week is of shape monday")
    }

    // What this version's layout of the page draws and lassoes (nil: it never opens the page).
    var drawn: [String] = []
    var opened = ""
    if isRelief, pageRef(page.pageId) == nil {
        // 1.8: a page of an id this version does not have (wa-, da-, dc-, ec-): no layout, never opened, nothing drawn.
        check(expectations[name] == .some(nil),
              "\(name): this version has no page \(page.pageId) and never opens it (expected \(expectations[name].map { $0.map { "\($0) drawn" } ?? "never opened" } ?? "no row"))")
        opened = "has no page of this id, never opens it"
    } else {
        guard let ref = pageRef(page.pageId), let expected = expectations[name] else {
            check(false, "\(name): a page id this probe knows, with an expectation")
            continue
        }
        let layout = versionLayout(ref, page: page)
        opened = layout.pageId == page.pageId ? "opens it" : "never opens it (\(layout.pageId))"
        if layout.pageId == page.pageId {
            drawn = page.liveStrokes.filter { !$0.points.isEmpty && layout.cells[$0.cell] != nil }.map(\.id)
            let lasso = page.liveStrokes.filter { layout.cells[$0.cell] != nil && $0.paperBounds(cellOrigin: .zero) != nil }.map(\.id)
            check(expected == drawn.count, "\(name): opens and draws \(drawn.count) of its \(page.liveStrokeCount) live strokes (expected \(expected.map { "\($0)" } ?? "never opened"))")
            check(Set(lasso) == Set(drawn), "\(name): the lasso reaches exactly the drawn strokes")
            check(page.liveStrokes.allSatisfy { layout.cells[$0.cell] == nil || $0.paperBounds(cellOrigin: layout.cells[$0.cell]!.origin) != nil },
                  "\(name): every drawn stroke has bounds on the paper (overhanging or not)")
            if is143 {
                // 1.4.3 (docs/R1_4_3_CONTRACT.md §8.3 12 and 13, K-4, B_DESIGN §3.1): on this version's own layout every drawn
                // stroke lies inside its cell from top to bottom, so a line written where 1.4.3 lengthened a row (the year's
                // row floor, form ア's last row) is seen: this version's row grows from the page's own ink (its bottom + 12).
                // x is not compared: 8 and 10 reach past the page's side on purpose.
                var outside: [String] = []
                for s in page.liveStrokes where !s.points.isEmpty {
                    guard let rect = layout.cells[s.cell] else { continue }
                    let inside = s.paperBounds(cellOrigin: rect.origin).map { $0.minY >= rect.minY && $0.maxY <= rect.maxY } ?? false
                    if !inside { outside.append("\(s.id) in \(s.cell.raw) y \(rect.minY)…\(rect.maxY)") }
                }
                check(outside.isEmpty, "\(name): every drawn stroke lies inside its cell from top to bottom on this version's layout (outside: \(outside))")
            }
        } else {
            check(expected == nil, "\(name): this version never opens \(page.pageId) (its page for that day is \(layout.pageId); expected \(expected.map { "\($0) drawn" } ?? "never opened"))")
        }
    }

    // Opening it moves nothing (so nothing is saved); merging with itself changes nothing.
    check(BandMigration.migrate(page) == page, "\(name): opening it moves nothing (band migration)")
    check(InkPage.merge(page, page) == page, "\(name): merged with itself, the same page")

    // This version erases everything it draws: the other items stay byte for byte.
    var erased = page
    erased.remove(ids: drawn, at: later)
    let erasedItems = erased.jsonValue["strokes"]?.objectValue ?? [:]
    check(Set(erasedItems.keys) == Set(rawItems.keys).subtracting(drawn) && erasedItems.allSatisfy { $0.value.serialized() == rawItems[$0.key]?.serialized() },
          "\(name): erasing what it draws keeps every other item byte for byte")

    // A stroke this version writes into a cell of its own, merged both ways: nothing else changes. (1.8: on a page this version
    // does not have, the stroke is another device's, in the page's own cell, reaching it by the sync.)
    var other = InkPage.empty(pageId: page.pageId)
    let point = InkPoint(x: 40, y: 40, dtMs: 0, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5)
    let otherCell = isRelief && pageRef(page.pageId) == nil ? (page.liveStrokes.first?.cell ?? ownCell(page.pageId)) : ownCell(page.pageId)
    other.add(InkStroke(id: "span-compat-probe", cell: otherCell, tool: .pen, color: "#1f2937", t: later, dev: "span-compat", points: [point]))
    for (order, merged) in [("theirs first", InkPage.merge(other, page)), ("ours first", InkPage.merge(page, other))] {
        let mergedItems = merged.jsonValue["strokes"]?.objectValue ?? [:]
        check(merged.liveStrokeCount == page.liveStrokeCount + 1 && merged.pageId == page.pageId
              && merged.jsonValue["deleted"]?.serialized() == raw["deleted"]?.serialized()
              && rawItems.allSatisfy { mergedItems[$0.key]?.serialized() == $0.value.serialized() },
              "\(name): merged with this version's own stroke (\(order)): every item and tombstone unchanged")
    }

    if opened == "opens it" { opened = "opens it, draws \(drawn.count)/\(page.liveStrokeCount)" }
    print("\(name) [\(row.shape)]: \(opened), \(page.unknownStrokes.count) unknown, \(page.deleted.count) tombstone(s); \(checkCount - before.0) checks, \(failureCount - before.1) failed")
}

// The app export of every fixture page: imported whole by this version, written back byte for byte.
let document = AppExport.Document(exportedAt: "2026-11-12T09:00:00+09:00", app: "ios/1.3 (0)", pages: pages)
let exported = AppExport.encode(document)
if let parsed = try? InkImport.parse(exported) {
    let outcome = InkImport.pages(parsed)
    check(outcome.isAppExport && outcome.skipped == 0 && outcome.pages == pages, "export → import: the \(pages.count) pages come in whole, skipped \(outcome.skipped)")
    check(AppExport.encode(AppExport.Document(exportedAt: document.exportedAt, app: document.app, pages: outcome.pages)) == exported,
          "export → import → export: the same bytes")
} else {
    check(false, "export → import: the export of the fixture pages parses")
}

// 1.4 (docs/M7D_CONTRACT.md §5.3 2): what only this version checks (<version>/Version.swift; 1.3's guard of the save).
versionExtraChecks(pages: pages)

print("span-compat \(versionName): \(checkCount) checks, \(failureCount) failed")
exit(failureCount == 0 ? 0 : 1)
