// KitChecks: the items of 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.3, §3.4, §4.2, §5.4; 0q-7, 0q-8, 0q-35, 0q-54; role K), section
// "paper items (1.7)": `InkTool` is pen and marker only, the shape of an item (`PaperItem`), the edits (`PaperItemEdit`: add,
// copy and tombstone, remove, `updatedAt = max(updatedAt + 1, now)`), the stroke budget (K-9), the compat-span-17 fixtures
// (TegakiKit/Tests/Fixtures/compat-span-17: MANIFEST and every file byte for byte what the maker writes, each file as today's
// Kit reads it, its items, their round trip and merge, a late clock, tombstones; the frozen 1.0 copy file by file) and
// `DayContents`. main.swift calls `writeCompatSpan17Fixtures()` for `--write-compat-span-17 [<folder>]` before any check and
// `runPaperItemChecks()` after `runEventDragChecks()`.
import Foundation
import CoreGraphics
import Layout
import InkModel
import Compat10
import CompatFixtures
import CompatSpanFixtures
import CompatSpan143Fixtures

// MARK: - --write-compat-span-17 [<folder>] (§4.2)

/// Writes the compat-span-17 fixtures and MANIFEST into TegakiKit/Tests/Fixtures/compat-span-17/ or <folder> (the argument
/// after the flag; `--out <folder>` is read too, as the other writers take it), lists each file as new, unchanged or changed,
/// and exits without running the checks.
func writeCompatSpan17Fixtures() -> Never {
    let arguments = CommandLine.arguments
    var folder = CompatSpan17.committedFolder
    if let i = arguments.firstIndex(of: "--write-compat-span-17"), i + 1 < arguments.count, !arguments[i + 1].hasPrefix("--") {
        folder = URL(fileURLWithPath: arguments[i + 1], isDirectory: true)
    } else if let i = arguments.firstIndex(of: "--out") {
        guard i + 1 < arguments.count else {
            print("KitChecks: --out needs a folder")
            exit(2)
        }
        folder = URL(fileURLWithPath: arguments[i + 1], isDirectory: true)
    }
    do {
        let results = try CompatSpan17.write(to: folder)
        for (name, result) in results {
            print("\(result.rawValue.padding(toLength: 10, withPad: " ", startingAt: 0))\(name)")
        }
        let changed = results.filter { $0.result == .changed }.count
        let new = results.filter { $0.result == .new }.count
        print("KitChecks: wrote the compat-span-17 fixtures to \(folder.path) (\(results.count) files: \(new) new, \(changed) changed)")
        exit(0)
    } catch {
        print("KitChecks: writing the compat-span-17 fixtures failed: \(error)")
        exit(1)
    }
}

// MARK: - The checks

func runPaperItemChecks() {
    section("paper items (1.7)")
    let before = passed + failures.count
    paperItemShapeChecks()
    paperItemEditChecks()
    compatSpan17Checks()
    dayContentsChecks()
    print("   \(passed + failures.count - before) checks in this section")
}

// MARK: - Helpers

/// A photo item as 1.7 writes it, at `rect` of `cell`.
private func piPhoto(_ id: String, cell: String = "grid", rect: CGRect = CGRect(x: 100, y: 200, width: 160, height: 120),
                     t: Int64 = 1_791_700_000_000, day: String? = "2028-02-14") -> PaperItem {
    PaperItem(id: id, kind: .photo, cell: cell, rect: rect, t: t, dev: "kitchecks", day: day,
              img: String(repeating: "ab", count: 32), iw: 4032, ih: 3024, ib: 2_000_000)
}

private func piLabel(_ id: String, text: String = "Note", color: String? = "rose", size: Double? = 16, t: Int64 = 1_791_700_000_000) -> PaperItem {
    PaperItem(id: id, kind: .text, cell: "grid", rect: CGRect(x: 40, y: 60, width: 200, height: 50), t: t, dev: "kitchecks",
              day: "2028-02-14", text: text, color: color, size: size)
}

/// The object of a JSON value (empty when it is not one).
private func piObject(_ value: JSONValue?) -> [String: JSONValue] {
    value?.objectValue ?? [:]
}

private func piStroke(_ id: String, cell: CellKey, x: CGFloat, y: CGFloat, t: Int = 1_791_700_000_000) -> InkStroke {
    let points = (0..<4).map { InkPoint(x: x + CGFloat($0) * 10, y: y, dtMs: $0 * 16, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
    return InkStroke(id: id, cell: cell, tool: .pen, color: "#1f2937", t: t, dev: "kitchecks", points: points)
}

// MARK: - The shape (§2.1, §3.3)

private func paperItemShapeChecks() {
    // InkTool stays pen and marker (an item of a known tool without points would be dropped by every version).
    checkEqual(InkTool.allCases.map(\.rawValue), ["pen", "marker"], "items: InkTool is pen and marker only (an item is never a tool)")
    for kind in PaperItemKind.allCases {
        check(InkTool(rawValue: kind.rawValue) == nil, "items: InkTool(rawValue: \"\(kind.rawValue)\") is nil")
    }
    checkEqual(PaperItemKind.allCases.map(\.rawValue), ["photo", "pdf", "text"], "items: the three tools of an item")
    checkEqual(LabelColor.allCases.map(\.rawValue), ["yellow", "rose", "sage", "sky", "stone"], "items: the five colour names (0q-21)")
    checkEqual(LabelColor.named(nil), .yellow, "items: a label without colour is yellow")
    checkEqual(LabelColor.named("mint"), .yellow, "items: an unknown colour name is drawn yellow")
    for c in LabelColor.allCases { checkEqual(LabelColor.named(c.rawValue), c, "items: the colour \(c.rawValue) reads as itself") }
    checkEqual(LabelSize.allCases.map(\.lu), [12, 16, 22], "items: the three sizes 12, 16, 22 lu")
    let sizes: [(Double?, LabelSize)] = [(nil, .medium), (0, .medium), (-4, .medium), (.nan, .medium), (.infinity, .medium),
                                         (1, .small), (12, .small), (13.9, .small), (14, .medium), (16, .medium), (19, .medium),
                                         (19.1, .large), (22, .large), (40, .large)]
    for (lu, size) in sizes {
        checkEqual(LabelSize.nearest(lu: lu), size, "items: LabelSize.nearest(\(lu.map { "\($0)" } ?? "nil")) is \(size)")
    }

    // The keys 1.7 writes: §3.3's table and nothing else; no key names an event.
    checkEqual(PaperItem.keys, ["id", "tool", "cell", "rect", "t", "dev", "day", "img", "iw", "ih", "ib", "doc", "db", "page", "pages",
                                "name", "text", "color", "size"], "items: the keys of §3.3")
    check(PaperItem.keys.allSatisfy { !$0.lowercased().contains("event") }, "items: no key ties an item to an event (§1.6 2)")
    let full = PaperItem(id: "0f0e0d0c-0b0a-4000-8000-000000000001", kind: .pdf, cell: "extra", rect: CGRect(x: -12.3, y: 40, width: 150, height: 212.1),
                         t: 1_791_700_000_123, dev: "kitchecks", day: "2028-02-14", img: String(repeating: "0f", count: 32), iw: 1448, ih: 2048,
                         ib: 345_678, doc: String(repeating: "e1", count: 32), db: 1_234_567, page: 2, pages: 9, name: "Handout",
                         text: nil, color: nil, size: nil)
    let fullJSON = full.jsonValue
    check(Set(piObject(fullJSON).keys).isSubset(of: Set(PaperItem.keys)) && piObject(fullJSON).count == 16,
          "items: a PDF writes its 16 keys of the table (all but text, colour, size)")
    checkEqual(PaperItem(id: full.id, json: fullJSON), full, "items: a PDF reads back to the same item")
    checkEqual(PaperItem(id: full.id, json: (try? JSONValue.parse(Data(fullJSON.serialized().utf8))) ?? .null), full,
               "items: a PDF reads back from its bytes")
    let label = piLabel("0f0e0d0c-0b0a-4000-8000-000000000002", text: "line 1\nline 2", color: "sky", size: 22)
    checkEqual(PaperItem(id: label.id, json: label.jsonValue), label, "items: a label reads back (line breaks kept)")
    checkEqual(PaperItem.rectJSON(CGRect(x: 10.04, y: -0.04, width: 0.01, height: 33.35)).serialized(), "[10,0,0.1,33.4]",
               "items: rect is written to 0.1 lu, never with a width or height of 0")

    // The required keys (§3.3): any of them missing or malformed → nil (not drawn, kept).
    let base = piObject(piPhoto("0f0e0d0c-0b0a-4000-8000-000000000003").jsonValue)
    let broken: [(String, (inout [String: JSONValue]) -> Void)] = [
        ("no tool", { $0["tool"] = nil }), ("tool pen", { $0["tool"] = .string("pen") }), ("tool video", { $0["tool"] = .string("video") }),
        ("no cell", { $0["cell"] = nil }), ("empty cell", { $0["cell"] = .string("") }), ("cell a number", { $0["cell"] = .number(3) }),
        ("no rect", { $0["rect"] = nil }), ("rect of 3", { $0["rect"] = .array([.number(1), .number(2), .number(3)]) }),
        ("rect w 0", { $0["rect"] = .array([.number(1), .number(2), .number(0), .number(4)]) }),
        ("rect h < 0", { $0["rect"] = .array([.number(1), .number(2), .number(3), .number(-4)]) }),
        ("rect NaN", { $0["rect"] = .array([.number(.nan), .number(2), .number(3), .number(4)]) }),
        ("rect far", { $0["rect"] = .array([.number(1e9), .number(2), .number(3), .number(4)]) }),
        ("rect strings", { $0["rect"] = .array([.string("1"), .number(2), .number(3), .number(4)]) }),
        ("no t", { $0["t"] = nil }), ("t a string", { $0["t"] = .string("1") }), ("t negative", { $0["t"] = .number(-1) }),
        ("no img", { $0["img"] = nil }), ("img upper case", { $0["img"] = .string(String(repeating: "AB", count: 32)) }),
        ("img 62", { $0["img"] = .string(String(repeating: "ab", count: 31)) }), ("img not hex", { $0["img"] = .string(String(repeating: "zz", count: 32)) }),
    ]
    for (what, change) in broken {
        var obj = base
        change(&obj)
        check(PaperItem(id: "0f0e0d0c-0b0a-4000-8000-000000000003", json: .object(obj)) == nil, "items: a photo with \(what) is not read")
    }
    check(PaperItem(id: "", json: .object(base)) == nil && PaperItem(id: String(repeating: "a", count: 129), json: .object(base)) == nil,
          "items: an empty id or one over 128 bytes is not read")
    check(PaperItem(id: "x", json: .array([])) == nil && PaperItem(id: "x", json: .string("photo")) == nil, "items: only an object is read")
    var noText = piObject(label.jsonValue)
    noText["text"] = nil
    check(PaperItem(id: label.id, json: .object(noText)) == nil, "items: a label without text is not read")
    noText["text"] = .number(5)
    check(PaperItem(id: label.id, json: .object(noText)) == nil, "items: a label whose text is not a string is not read")
    // The optional keys: of another type → nil, the item still read with its defaults.
    var loose = base
    loose["day"] = .string("2028-2-14")
    loose["iw"] = .string("4032")
    loose["ib"] = .number(-1)
    loose["page"] = .number(1.5)
    loose["color"] = .number(3)
    loose["x-later"] = .object(["a": .bool(true)])
    let read = PaperItem(id: "0f0e0d0c-0b0a-4000-8000-000000000003", json: .object(loose))
    check(read != nil && read?.day == nil && read?.iw == nil && read?.ib == nil && read?.page == nil && read?.color == nil && read?.ih == 3024,
          "items: an optional key of another type reads as nil, the item is read")

    // 1.3's frozen fixture items (a photo without day and iw, a label without colour and size) are read and drawn.
    let folder = CompatSpanFixtures.committedFolder
    var frozen: [PaperItem] = []
    for name in [CompatSpanFixtures.photoText, CompatSpanFixtures.photoTextNeighbor] {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent(name)), let page = try? InkPageCodec.decode(data) else {
            check(false, "items: \(name) reads")
            continue
        }
        let items = PaperItems.items(in: page)
        checkEqual(items.count, page.unknownStrokes.count, "items: every unknown-tool entry of 1.3's \(name) reads as an item")
        frozen += items
    }
    check(frozen.contains { $0.kind == .photo && $0.day == nil && $0.iw == nil } && frozen.contains { $0.kind == .text && $0.color == nil && $0.size == nil },
          "items: 1.3's photo (no day, no iw) and label (no colour, no size) are read")
    check(frozen.filter { $0.kind == .text }.allSatisfy { $0.labelColor == .yellow && $0.labelSize == .medium },
          "items: 1.3's label is drawn yellow, medium")
}

// MARK: - The edits (§3.3, §3.4)

private func paperItemEditChecks() {
    let a = "0f0e0d0c-0b0a-4000-8000-00000000000a"
    let b = "0f0e0d0c-0b0a-4000-8000-00000000000b"
    let c = "0f0e0d0c-0b0a-4000-8000-00000000000c"
    let now: Int64 = 1_791_700_000_000

    // Add: unknownStrokes, not a stroke; updatedAt = max(updatedAt + 1, now).
    let empty = InkPage(pageId: "d-2028-02-14")
    let added = PaperItemEdit.add(piPhoto(a).jsonValue, id: a, to: empty, now: now)
    check(added.unknownStrokes[a] != nil && added.strokes.isEmpty && added.liveStrokeCount == 0, "items: an added item is in unknownStrokes, not a stroke (RI-3)")
    checkEqual(added.updatedAt, Int(now), "items: add raises updatedAt to now")
    checkEqual(added.budgetCount, 1, "items: an item counts in the stroke budget (K-9)")
    checkEqual(PaperItems.items(in: added).map(\.id), [a], "items: the added item is read")
    let ahead = InkPage(pageId: "d-2028-02-14", updatedAt: Int(now) + 3_600_000)
    checkEqual(PaperItemEdit.add(piPhoto(a).jsonValue, id: a, to: ahead, now: now).updatedAt, Int(now) + 3_600_001,
               "items: on a page whose updatedAt is ahead of now, add still raises it by 1 (RI-34, 0q-54)")
    var tombstoned = empty
    tombstoned.remove(ids: [a], at: Int(now) - 5)
    for (what, page, id) in [("a tombstoned id", tombstoned, a), ("an id with |", empty, "d-2028-02-14|" + a), ("an id with ~", empty, "span~1"),
                             ("an empty id", empty, ""), ("an id over 128 bytes", empty, String(repeating: "a", count: 129)),
                             ("an id it already holds", added, a),
                             ("an upper-case UUID (K-10)", empty, a.uppercased()), ("an id that is not a UUID (K-10)", empty, "item-1")] {
        checkEqual(PaperItemEdit.add(piPhoto(a).jsonValue, id: id, to: page, now: now + 10), page, "items: add refuses \(what) (the page is unchanged)")
    }
    checkEqual(PaperItemEdit.add(piPhoto(a, cell: "allday").jsonValue, id: a, to: empty, now: now), empty, "items: add refuses a cell of the all-day band (K-1)")
    check(PaperItem.isWritableId(InkStroke.newId()), "items: a fresh InkStroke.newId() is a writable id (K-10)")
    var withStroke = empty
    withStroke.add(piStroke(a, cell: .grid, x: 10, y: 10))
    checkEqual(PaperItemEdit.add(piPhoto(a).jsonValue, id: a, to: withStroke, now: now + 10), withStroke, "items: add refuses the id of a stroke")
    var noImg = piObject(piPhoto(a).jsonValue)
    noImg["img"] = nil
    checkEqual(PaperItemEdit.add(.object(noImg), id: a, to: empty, now: now), empty, "items: add refuses what does not read as an item")
    checkEqual(PaperItemEdit.add(piStroke(a, cell: .grid, x: 1, y: 1).jsonValue, id: a, to: empty, now: now), empty, "items: add refuses a stroke's JSON")
    let renamed = PaperItemEdit.add(piPhoto(b).jsonValue, id: a, to: empty, now: now)
    checkEqual(renamed.unknownStrokes[a]?["id"]?.stringValue, a, "items: add writes the id it is given into the item")

    // Replace: a copy with a new id keeping every key, a tombstone on the old id (K-2), updatedAt raised.
    var withFuture = piObject(piPhoto(a).jsonValue)
    withFuture["x-future"] = .number(1)
    let start = PaperItemEdit.add(.object(withFuture), id: a, to: empty, now: now)
    let moved = PaperItemEdit.replace(id: a, newId: b, in: start, now: now + 500) { json in
        json["rect"] = PaperItem.rectJSON(CGRect(x: 300, y: 400, width: 160, height: 120))
        json["t"] = .number(Double(now + 500))
    }
    check(moved.unknownStrokes[a] == nil && moved.deleted[a] == Int(now + 500) && moved.unknownStrokes[b] != nil,
          "items: a move is a copy with a new id and a tombstone on the old id at the move's time (K-2, RI-6)")
    checkEqual(moved.unknownStrokes[b]?["x-future"]?.serialized(), "1", "items: the copy keeps a key of a later version")
    checkEqual(Set(piObject(moved.unknownStrokes[b]).keys), Set(withFuture.keys), "items: the copy keeps every key")
    checkEqual(PaperItems.items(in: moved).first?.rect, CGRect(x: 300, y: 400, width: 160, height: 120), "items: the copy has the new rect")
    checkEqual(moved.updatedAt, Int(now + 500), "items: replace raises updatedAt")
    checkEqual(PaperItemEdit.replace(id: a, newId: c, in: InkPage(pageId: start.pageId, updatedAt: Int(now) + 9_000_000,
                                                                  unknownStrokes: start.unknownStrokes), now: now) { _ in }.updatedAt,
               Int(now) + 9_000_001, "items: replace on a page whose updatedAt is ahead raises it by 1")
    checkEqual(PaperItemEdit.replace(id: a, newId: a, in: start, now: now + 1) { _ in }, start, "items: replace refuses the same id")
    checkEqual(PaperItemEdit.replace(id: b, newId: a, in: moved, now: now + 1) { _ in }, moved, "items: replace refuses a tombstoned new id")
    checkEqual(PaperItemEdit.replace(id: a, newId: c, in: moved, now: now + 1) { _ in }, moved, "items: replace refuses an id that is not live")
    checkEqual(PaperItemEdit.replace(id: a, newId: c, in: start, now: now + 1) { $0["img"] = nil }, start, "items: replace refuses a copy that is not an item")
    checkEqual(PaperItemEdit.replace(id: a, newId: "x|y", in: start, now: now + 1) { _ in }, start, "items: replace refuses a new id with |")
    checkEqual(PaperItemEdit.replace(id: a, newId: c.uppercased(), in: start, now: now + 1) { _ in }, start, "items: replace refuses an upper-case new id (K-10)")
    checkEqual(PaperItemEdit.replace(id: a, newId: c, in: start, now: now + 1) { $0["cell"] = .string("allday") }, start,
               "items: replace refuses a copy into the all-day band (K-1)")

    // Remove: a tombstone, updatedAt raised; a live stroke's id is not the items' to remove.
    let removed = PaperItemEdit.remove(ids: [b], from: moved, now: now + 900)
    check(removed.unknownStrokes.isEmpty && removed.deleted[b] == Int(now + 900) && removed.updatedAt == Int(now + 900),
          "items: remove tombstones the item and raises updatedAt")
    checkEqual(PaperItemEdit.remove(ids: [], from: moved, now: now + 900), moved, "items: removing nothing changes nothing")
    let strokeKept = PaperItemEdit.remove(ids: [a], from: withStroke, now: now + 900)
    checkEqual(strokeKept, withStroke, "items: remove leaves a live stroke alone")
    let aheadRemove = PaperItemEdit.remove(ids: [a], from: InkPage(pageId: start.pageId, updatedAt: Int(now) + 9_000_000, unknownStrokes: start.unknownStrokes), now: now)
    checkEqual(aheadRemove.updatedAt, Int(now) + 9_000_001, "items: remove on a page whose updatedAt is ahead raises it by 1")
    // A tombstoned id never comes back: the undo of a delete is a new id.
    checkEqual(PaperItemEdit.add(piPhoto(b).jsonValue, id: b, to: removed, now: now + 1000), removed, "items: a deleted item's id is never added again")
    let undone = PaperItemEdit.add(moved.unknownStrokes[b]!, id: c, to: removed, now: now + 1000)
    check(undone.unknownStrokes[c] != nil && undone.deleted[b] != nil, "items: an undo comes back with a new id, the tombstone stays")

    // The budget (K-9): strokes and items count alike; the cap of 30 is the app's (room).
    var thirty = InkPage(pageId: "d-2028-02-14")
    for n in 0..<PaperItems.maxPerPage {
        let id = String(format: "0f0e0d0c-0b0a-4000-8000-%012x", 100 + n)
        thirty = PaperItemEdit.add(piPhoto(id).jsonValue, id: id, to: thirty, now: now + Int64(n))
    }
    thirty.add(piStroke("0f0e0d0c-0b0a-4000-9000-000000000001", cell: .grid, x: 30, y: 30))
    check(PaperItems.count(in: thirty) == 30 && PaperItems.room(in: thirty) == 0 && thirty.budgetCount == 31,
          "items: 30 items and a stroke count 31 in the budget, no room for another item")
    checkEqual(PaperItems.maxPerPage, 30, "items: at most 30 items on a page (0q-22)")
}

// MARK: - The compat-span-17 fixtures (§4.2)

/// What a fixture file holds: its live strokes, its items (tool, cell, day, bottom first) and its tombstones.
private struct Holds17 {
    let strokes: Int
    let items: [(PaperItemKind, String, String?)]
    let tombstones: Int
}

private func compatSpan17Checks() {
    let fm = FileManager.default
    typealias F = CompatSpan17
    let folder = F.committedFolder

    // MANIFEST and the files, byte for byte what the maker writes.
    let manifest = try? Data(contentsOf: folder.appendingPathComponent(F.manifestName))
    checkEqual(manifest, F.manifestData(), "compat-span-17: MANIFEST is what the maker writes (KitChecks --write-compat-span-17)")
    let listed = manifest.flatMap(CompatSpanFixtures.parseManifest) ?? []
    checkEqual(listed, F.entries, "compat-span-17: MANIFEST lists every file with its fixture number and shape")
    checkEqual(listed.map(\.fixture), [1, 2, 3, 4, 5, 6, 7, 8], "compat-span-17: fixtures 1–8 of §4.2, one file each")
    checkEqual(listed.filter { $0.shape == .sunday }.map(\.name), [F.monthSunday, F.weekSunday], "compat-span-17: fixtures 2 and 4 are of shape sunday")
    let onDisk = ((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).filter { $0.hasSuffix(".json") }.sorted()
    checkEqual(onDisk, listed.map(\.name).sorted(), "compat-span-17: every *.json of the folder is in MANIFEST, and every listed file is there")
    let others = Set((try? fm.contentsOfDirectory(atPath: folder.path)) ?? []).subtracting(onDisk).subtracting([F.manifestName])
    check(others.isEmpty, "compat-span-17: the folder holds only MANIFEST and the fixtures (\(others.sorted()))")
    for (name, data) in F.make() {
        check((try? Data(contentsOf: folder.appendingPathComponent(name))) == data, "compat-span-17: \(name) is what the maker writes")
    }
    let taken = Set(CompatSpanFixtures.entries.map(\.name) + CompatSpan143Fixtures.entries.map(\.name)
                    + CompatFixtures.smallNames + CompatFixtures.largeNames + [CompatFixtures.digests])
    check(listed.allSatisfy { !taken.contains($0.name) }, "compat-span-17: no file has the name of a compat-span, compat-span-143 or compat11 file")

    // Each file as today's Kit reads it.
    var pages: [String: InkPage] = [:]
    var files: [String: Data] = [:]
    for e in listed {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent(e.name)), let page = try? InkPageCodec.decode(data),
              let raw = try? JSONValue.parse(data) else {
            check(false, "compat-span-17: \(e.name) reads")
            continue
        }
        pages[e.name] = page
        files[e.name] = data
        check((try? InkPageCodec.encode(page)) == data, "compat-span-17: \(e.name) is read and written back unchanged")
        check(SpanGuard.checkForSave(page) == .ok && SpanGuard.checkForTransfer(page), "compat-span-17: \(e.name) has no window name (saves and goes out as it is)")
        check(e.name.hasPrefix(page.pageId + ".") && page.v == 1 && page.unknown.isEmpty,
              "compat-span-17: \(e.name) holds \(page.pageId), v 1, no new top-level key (K-5)")
        let items = PaperItems.items(in: page)
        checkEqual(items.count, page.unknownStrokes.count, "compat-span-17: \(e.name) every unknown-tool entry reads as an item")
        check(items.allSatisfy { PaperItem.isWritableId($0.id) && $0.id == $0.id.lowercased() && UUID(uuidString: $0.id) != nil && $0.dev == F.device },
              "compat-span-17: \(e.name) every item id is a lower-case UUID without | and ~ (K-10)")
        check(items.allSatisfy { Set(piObject(page.unknownStrokes[$0.id]).keys).isSubset(of: Set(PaperItem.keys).union(["x-future"])) },
              "compat-span-17: \(e.name) the items write only the keys of §3.3 (and fixture 8's later key)")
        let times = page.strokes.values.map { Int64($0.t) } + items.map(\.t) + page.deleted.values.map(Int64.init) + [Int64(page.updatedAt)]
        check(times.allSatisfy { $0 > 1_791_430_100_000 && $0 < 1_792_000_000_000 },
              "compat-span-17: \(e.name) every time is after compat-span-143's and before the readers' own edits (1,792,000,000,000)")
        checkEqual(page.updatedAt, Int(times.max() ?? 0), "compat-span-17: \(e.name) updatedAt is the time of its last edit")
        check(InkPage.merge(page, page) == page, "compat-span-17: \(e.name) merged with itself, the same page")
        check(raw["strokes"]?.objectValue?.count == page.strokes.count + page.unknownStrokes.count,
              "compat-span-17: \(e.name) every entry of the file is a stroke or an item")
    }

    // What each file holds.
    let photo = PaperItemKind.photo, pdf = PaperItemKind.pdf, text = PaperItemKind.text
    let d14 = "2028-02-14", d16 = "2028-02-16"
    let expected: [String: Holds17] = [
        F.monthItems: Holds17(strokes: 2, items: [(photo, "2028-02-10", "2028-02-10"), (pdf, "2028-02-15", "2028-02-15"), (text, "2028-02-03", "2028-02-03"),
                                                  (text, "2028-02-22", "2028-02-22"), (text, "2028-02-26", "2028-02-26")], tombstones: 0),
        F.monthSunday: Holds17(strokes: 0, items: [(text, "memo", nil), (photo, "2028-03-11", "2028-03-11")], tombstones: 0),
        F.weekMonday: Holds17(strokes: 0, items: [(photo, "grid", "2028-02-07"), (text, "extra", nil), (photo, "grid", "2028-02-09")], tombstones: 0),
        F.weekSunday: Holds17(strokes: 0, items: [(photo, "grid", "2028-02-06"), (text, "extra", nil), (photo, "grid", "2028-02-08")], tombstones: 0),
        F.dayItems: Holds17(strokes: 3, items: [(photo, "grid", d14), (pdf, "grid", d14), (text, "grid", d14),
                                                (photo, "extra", d14), (pdf, "extra", d14), (text, "extra", d14)], tombstones: 0),
        F.dayMoved: Holds17(strokes: 0, items: [(photo, "grid", "2028-02-15")], tombstones: 2),
        F.dayCap: Holds17(strokes: 1, items: (0..<30).map { n in ([photo, pdf, text][n % 3], "grid", d16) }, tombstones: 0),
        F.monthFuture: Holds17(strokes: 0, items: [(photo, "2028-03-08", "2028-03-08"), (text, "2028-03-15", "2028-03-15"),
                                                   (text, "2028-03-22", "2028-03-22")], tombstones: 0),
    ]
    checkEqual(Set(expected.keys), Set(listed.map(\.name)), "compat-span-17: every MANIFEST row has what it holds written out here")
    for (name, holds) in expected {
        guard let page = pages[name] else { continue }
        let items = PaperItems.items(in: page)
        let got = items.map { "\($0.kind.rawValue) \($0.cell) \($0.day ?? "-")" }
        let want = holds.items.map { "\($0.0.rawValue) \($0.1) \($0.2 ?? "-")" }
        check(page.liveStrokeCount == holds.strokes && got == want && page.deleted.count == holds.tombstones,
              "compat-span-17: \(name) holds \(holds.strokes) strokes, \(want), \(holds.tombstones) tombstone(s) (got \(page.liveStrokeCount), \(got), \(page.deleted.count))")
    }

    // Each item's day is the one its place gives (§3.3: month cell, week column of the centre, the day page's day; none on the
    // month memo and the week memo).
    for (name, page) in pages {
        for item in PaperItems.items(in: page) {
            checkEqual(item.day, PaperItems.day(pageId: page.pageId, cell: item.cell, rect: item.rect), "compat-span-17: \(name) \(item.id)'s day is its place's")
        }
    }

    // 1: every key of a photo and of a PDF, three colours, three sizes.
    if let page = pages[F.monthItems] {
        let items = PaperItems.items(in: page)
        let p = items.first { $0.kind == .photo }, d = items.first { $0.kind == .pdf }
        check(p.map { $0.day != nil && $0.iw != nil && $0.ih != nil && $0.ib != nil && $0.img != nil } == true, "compat-span-17: 1 the photo has day, iw, ih, ib")
        check(d.map { $0.doc != nil && $0.db != nil && $0.page == 2 && $0.pages == 5 && $0.name == "Handout" && $0.img != nil && $0.doc != $0.img } == true,
              "compat-span-17: 1 the PDF has doc, db, page, pages, name (the page's picture is another img)")
        let labels = items.filter { $0.kind == .text }
        checkEqual(Set(labels.map(\.labelColor)), [.rose, .sage, .sky], "compat-span-17: 1 three labels in three colours")
        checkEqual(Set(labels.map(\.labelSize)), [.small, .medium, .large], "compat-span-17: 1 three labels in the three sizes")
        check(labels.contains { $0.text?.contains("\n") == true } && labels.contains { $0.text?.unicodeScalars.contains { $0.value > 0x3000 } == true },
              "compat-span-17: 1 a label keeps its line break, another its Japanese letters")
    }
    // 2: written with the Sunday start; the memo is the same under both starts, the day cells are not.
    if let page = pages[F.monthSunday] {
        let sunday = F.monthLayout(page, weekStart: .sunday), monday = F.monthLayout(page, weekStart: .monday)
        let items = PaperItems.items(in: page)
        let corner = DayKey(year: 2028, month: 3, day: 11)
        check(sunday.cells[.memo] == monday.cells[.memo] && sunday.cells[.memo]?.minY == 1050,
              "compat-span-17: 2 the memo is the same rectangle under both week starts (6 rows of 42 days)")
        check(sunday.cells[.day(corner)]?.origin == CGPoint(x: 1200, y: 875) && monday.cells[.day(corner)]?.origin == CGPoint(x: 1000, y: 875),
              "compat-span-17: 2 2028-03-11 is the Sunday grid's last cell and column 5 of the Monday grid's last row")
        if let photoItem = items.first(where: { $0.kind == .photo }), let r = PaperItems.paperRect(of: photoItem, layout: sunday) {
            check(r.maxX == 1400 && r.maxY == 1050 && photoItem.rect.minX < 0,
                  "compat-span-17: 2 the photo is flush with the Sunday grid's bottom-right corner and the page's right edge (\(r))")
            check(PaperItems.paperRect(of: photoItem, layout: monday).map { $0.minX >= 1000 - 10 && $0.maxX <= 1200 + 1 } == true,
                  "compat-span-17: 2 on a Monday-start device the photo stays on its day 2028-03-11 (the page's id has no week start)")
        } else {
            check(false, "compat-span-17: 2 the photo lays out")
        }
        check(items.first { $0.kind == .text }.map { $0.cell == "memo" && $0.day == nil } == true, "compat-span-17: 2 the memo label has no day")
    }
    // 3 and 4: the week's photo over an event's time, its label in the week memo.
    for (name, eventDay) in [(F.weekMonday, DayKey(year: 2028, month: 2, day: 9)), (F.weekSunday, DayKey(year: 2028, month: 2, day: 8))] {
        guard let page = pages[name] else { continue }
        let start = eventDay.startOfDay(in: CompatFixtures.tokyo).addingTimeInterval(10 * 3600)
        let event = LayoutEvent(id: "e", title: "Meeting", allDay: false, start: start, end: start.addingTimeInterval(3600), colorHex: "#3b82f6", calendarId: "c")
        let box = F.eventBox(page, event)
        let layout = F.weekLayout(page)
        let over = PaperItems.items(in: page).last
        check(over.flatMap { PaperItems.paperRect(of: $0, layout: layout) }.map { box.contains($0) && $0.width > 100 } == true && over?.day == eventDay.description,
              "compat-span-17: \(name) the last photo lies over the event's time (\(box)), on the event's day")
        let hit = PaperItems.items(in: page, layout: layout, intersecting: box)
        checkEqual(hit.map(\.id), over.map { [$0.id] } ?? [], "compat-span-17: \(name) the items over the event's box: that photo")
        check(layout.cells[.extra] != nil && PaperItems.items(in: page).contains { $0.cell == "extra" && $0.day == nil },
              "compat-span-17: \(name) the week memo's label has no day")
    }
    // 5: the day's grid and memo; the memo's bottom.
    if let page = pages[F.dayItems] {
        let layout = F.dayLayout(page)
        checkEqual(PaperItems.bottom(of: page, layout: layout), 300, "compat-span-17: 5 the items' bottom in the memo is 300 lu (the photo's)")
        checkEqual(layout.cells[.extra]?.height, 6000, "compat-span-17: 5 the memo stays 6,000 lu")
    }
    // 6: the move (a copy, a tombstone on the original) and the delete.
    if let page = pages[F.dayMoved], let copy = PaperItems.items(in: page).first {
        let original = F.itemId(6, 1), deletedLabel = F.itemId(6, 2)
        check(copy.id == F.itemId(6, 3) && page.deleted[original] == Int(copy.t) && page.deleted[deletedLabel].map { $0 > Int(copy.t) } == true
              && page.unknownStrokes[original] == nil && page.unknownStrokes[deletedLabel] == nil,
              "compat-span-17: 6 the moved copy is live with a new id, the original and the deleted label are tombstones (K-2)")
    }
    // 7: the cap.
    if let page = pages[F.dayCap] {
        check(PaperItems.count(in: page) == PaperItems.maxPerPage && PaperItems.room(in: page) == 0 && page.budgetCount == 31,
              "compat-span-17: 7 30 items (the cap) and a stroke: 31 in the budget")
    }
    // 8: a key of a later version survives a move; an unknown colour is drawn yellow, an odd size the nearest step, the JSON unchanged.
    if let page = pages[F.monthFuture], let data = files[F.monthFuture] {
        let items = PaperItems.items(in: page)
        let future = F.itemId(8, 1)
        check(items.first { $0.color == "mint" }.map { $0.labelColor == .yellow } == true, "compat-span-17: 8 the colour mint is drawn yellow")
        check(items.first { $0.size == 40 }.map { $0.labelSize == .large } == true, "compat-span-17: 8 the size 40 is drawn large")
        check((try? InkPageCodec.encode(page)) == data, "compat-span-17: 8 reading it changes nothing (mint and 40 stay)")
        let newId = "0f0e0d0c-0b0a-4000-8000-0000000000f8"
        let moved = PaperItemEdit.replace(id: future, newId: newId, in: page, now: 1_791_700_000_000) { json in
            json["rect"] = PaperItem.rectJSON(CGRect(x: 30, y: 30, width: 150, height: 112.5))
        }
        checkEqual(moved.unknownStrokes[newId]?["x-future"]?.serialized(), "1", "compat-span-17: 8 the later key survives a move")
        checkEqual(moved.deleted[future], 1_791_700_000_000, "compat-span-17: 8 the moved photo's old id is a tombstone")
    }

    // Merges (MP-3's cases on the fixtures): a late clock, two copies at once, tombstones; the round trip.
    let later: Int64 = 1_791_900_000_000
    for (name, page) in pages.sorted(by: { $0.key < $1.key }) {
        // A device whose clock runs late pastes onto its own (empty) copy of the page; merged both ways, nothing is lost.
        let lateId = "0f0e0d0c-0b0a-4000-8000-0000000000e1"
        let late = PaperItemEdit.add(piLabel(lateId, t: 1_700_000_000_000).jsonValue, id: lateId, to: InkPage(pageId: page.pageId), now: 1_700_000_000_000)
        let mergedLate = InkPage.merge(page, late)
        check(mergedLate == InkPage.merge(late, page) && mergedLate.unknownStrokes[lateId] != nil && mergedLate.updatedAt == page.updatedAt
              && page.unknownStrokes.allSatisfy { mergedLate.unknownStrokes[$0.key] == $0.value } && mergedLate.liveStrokeCount == page.liveStrokeCount,
              "compat-span-17: \(name) an item from a late clock merges in both ways, every item and stroke kept")
        guard let first = PaperItems.items(in: page).first else { continue }
        // Two devices move the same item at once: two copies, the original a tombstone (K-2).
        let one = PaperItemEdit.replace(id: first.id, newId: "0f0e0d0c-0b0a-4000-8000-0000000000c1", in: page, now: later) { $0["t"] = .number(Double(later)) }
        let two = PaperItemEdit.replace(id: first.id, newId: "0f0e0d0c-0b0a-4000-8000-0000000000c2", in: page, now: later + 7) { $0["t"] = .number(Double(later + 7)) }
        let both = InkPage.merge(one, two)
        check(both == InkPage.merge(two, one) && both.unknownStrokes["0f0e0d0c-0b0a-4000-8000-0000000000c1"] != nil
              && both.unknownStrokes["0f0e0d0c-0b0a-4000-8000-0000000000c2"] != nil && both.unknownStrokes[first.id] == nil
              && both.deleted[first.id] == Int(later + 7) && PaperItems.count(in: both) == PaperItems.count(in: page) + 1,
              "compat-span-17: \(name) two moves at once leave two copies and one tombstone (K-2)")
        // One device deletes the item, the other still has it: it stays deleted.
        let gone = PaperItemEdit.remove(ids: [first.id], from: page, now: later)
        let mergedGone = InkPage.merge(page, gone)
        check(mergedGone == InkPage.merge(gone, page) && mergedGone.unknownStrokes[first.id] == nil && mergedGone.deleted[first.id] == Int(later),
              "compat-span-17: \(name) a deleted item stays deleted when merged with a page that still has it")
        // The round trip of a merged page: the same bytes.
        if let bytes = try? InkPageCodec.encode(both), let back = try? InkPageCodec.decode(bytes) {
            check(back == both && (try? InkPageCodec.encode(back)) == bytes, "compat-span-17: \(name) the merged page reads back to the same bytes")
        } else {
            check(false, "compat-span-17: \(name) the merged page encodes")
        }
    }

    // The frozen 1.0 copy, file by file: 1.0 reads, keeps every item and tombstone, writes the same bytes, draws only strokes.
    let drawnBy10: [String: Int] = [F.monthItems: 2, F.monthSunday: 0, F.weekMonday: 0, F.weekSunday: 0, F.dayItems: 2, F.dayMoved: 0, F.dayCap: 1, F.monthFuture: 0]
    for e in listed {
        guard let data = files[e.name], let new = pages[e.name], let old = try? InkPageCodecV10.decode(data) else {
            check(false, "compat-span-17 1.0: \(e.name) reads on 1.0")
            continue
        }
        let newJSON = new.jsonValue["strokes"]?.objectValue ?? [:]
        let oldJSON = old.jsonValue["strokes"]?.objectValue ?? [:]
        check(old.strokes.count == new.strokes.count && old.unknownStrokes.count == new.unknownStrokes.count && old.deleted == new.deleted
              && Set(oldJSON.keys) == Set(newJSON.keys) && newJSON.allSatisfy { oldJSON[$0.key]?.serialized() == $0.value.serialized() },
              "compat-span-17 1.0: \(e.name) every stroke, item and tombstone is the same on 1.0")
        checkEqual((try? InkPageCodecV10.encode(old)), data, "compat-span-17 1.0: \(e.name) 1.0 writes back the same bytes")
        let cells = cellsV10(pageId: old.pageId)
        let drawn = LedgerV10.drawnIds(page: old, cells: cells)
        checkEqual(drawn.count, drawnBy10[e.name], "compat-span-17 1.0: \(e.name) 1.0 draws its strokes only (the items are not strokes)")
        check(Set(drawn).isDisjoint(with: old.unknownStrokes.keys) && Set(LedgerV10.lassoCandidates(page: old, cells: cells)) == Set(drawn),
              "compat-span-17 1.0: \(e.name) 1.0's lasso reaches the drawn strokes, no item")
        check(BandMigrationV10.migrate(old) == old && InkPageV10.merge(old, old) == old && !LedgerV10.displayWouldSave(loaded: old),
              "compat-span-17 1.0: \(e.name) 1.0's band migration and merge leave it alone, opening it saves nothing")
    }

    // Export and import: today's Kit writes, 1.0 reads and writes the same bytes, today's Kit imports the same pages.
    let all = listed.compactMap { pages[$0.name] }
    let export = AppExport.encode(AppExport.Document(exportedAt: "2028-02-16T09:00:00+09:00", app: "ios/1.7 (0)", pages: all))
    if let json10 = try? JSONValueV10.parse(export), let doc10 = try? AppExportV10.parse(json: json10) {
        check(AppExportV10.encode(doc10) == export && doc10.pages.count == all.count
              && zip(doc10.pages, all).allSatisfy { (try? InkPageCodecV10.encode($0.0)) == (try? InkPageCodec.encode($0.1)) },
              "compat-span-17: 1.0 reads the export of every fixture page and writes the same bytes back")
    } else {
        check(false, "compat-span-17: 1.0 reads the export of the fixture pages")
    }
    if case .app(let doc, let skipped)? = try? InkImport.parse(export) {
        check(skipped == 0 && doc.pages == all && doc.pages.allSatisfy(SpanGuard.checkForTransfer),
              "compat-span-17: the export imports into the same pages and every page passes the import door")
    } else {
        check(false, "compat-span-17: the export of the fixture pages imports")
    }
}

// MARK: - DayContents (§2.1)

private func dayContentsChecks() {
    let pages = CompatSpan17.entries.compactMap { CompatSpan17.pages[$0.name] }
    let tokyo = CompatFixtures.tokyo
    func contents(_ day: String, _ events: [LayoutEvent] = [], extra: [InkPage] = []) -> DayContents {
        DayContents.make(day: day, events: events, pages: pages + extra, calendar: tokyo)
    }
    checkEqual(contents("2028-02-14"), DayContents(inkPageIds: ["d-2028-02-14"], photos: 2, pdfs: 2, labels: 2),
               "day contents: 2028-02-14 holds the day page's strokes and its 6 items")
    checkEqual(contents("2028-02-10"), DayContents(inkPageIds: ["m1-2028-02"], photos: 1), "day contents: 2028-02-10 the month's stroke and photo")
    checkEqual(contents("2028-02-15"), DayContents(photos: 1, pdfs: 1), "day contents: 2028-02-15 the month's PDF and the day page's moved photo, no stroke")
    checkEqual(contents("2028-02-16"), DayContents(inkPageIds: ["d-2028-02-16"], photos: 10, pdfs: 10, labels: 10), "day contents: 2028-02-16 the cap")
    checkEqual(contents("2028-03-11"), DayContents(photos: 1), "day contents: 2028-03-11 the photo of the Sunday-start month")
    checkEqual(contents("2028-02-20"), DayContents(), "day contents: an empty day")
    check(contents("2028-02-20").isEmpty && !contents("2028-02-14").isEmpty, "day contents: isEmpty")
    checkEqual(contents("2028-2-14"), DayContents(), "day contents: a day not written YYYY-MM-DD is empty")

    // Events: timed and all-day touching the day (an all-day event's end is exclusive).
    func at(_ d: Int, _ h: Double) -> Date { DayKey(year: 2028, month: 2, day: d).startOfDay(in: tokyo).addingTimeInterval(h * 3600) }
    let events = [
        LayoutEvent(id: "1", title: "a", allDay: false, start: at(14, 10), end: at(14, 11), colorHex: "#000000", calendarId: "c"),
        LayoutEvent(id: "2", title: "b", allDay: false, start: at(13, 23), end: at(14, 1), colorHex: "#000000", calendarId: "c"),
        LayoutEvent(id: "3", title: "c", allDay: true, start: at(14, 0), end: at(15, 0), colorHex: "#000000", calendarId: "c"),
        LayoutEvent(id: "4", title: "d", allDay: true, start: at(13, 0), end: at(14, 0), colorHex: "#000000", calendarId: "c"),
        LayoutEvent(id: "5", title: "e", allDay: false, start: at(15, 0), end: at(15, 1), colorHex: "#000000", calendarId: "c"),
    ]
    let withEvents = contents("2028-02-14", events)
    check(withEvents.timedEvents == 2 && withEvents.allDayEvents == 1, "day contents: 2 timed (one from the day before) and 1 all-day event on 2028-02-14 (\(withEvents))")

    // Handwriting on the week (the column of the stroke's centre; the week memo is no day's) and the year (MM-DD).
    var week = InkPage(pageId: "w-2028-02-07")
    week.add(piStroke("0f0e0d0c-0b0a-4000-9000-0000000000a1", cell: .grid, x: 64 + PaperSpec.weekColumnWidth * 7 + 20, y: 500)) // column 7 → nearest 6
    week.add(piStroke("0f0e0d0c-0b0a-4000-9000-0000000000a2", cell: .grid, x: 64 + PaperSpec.weekColumnWidth + 30, y: 500)) // column 1: 2028-02-08
    week.add(piStroke("0f0e0d0c-0b0a-4000-9000-0000000000a3", cell: .extra, x: 300, y: 100)) // the week memo
    var year = InkPage(pageId: "y-2028")
    year.add(piStroke("0f0e0d0c-0b0a-4000-9000-0000000000a4", cell: .yearDay(month: 2, day: 8), x: 10, y: 10))
    var otherYear = InkPage(pageId: "y-2027")
    otherYear.add(piStroke("0f0e0d0c-0b0a-4000-9000-0000000000a5", cell: .yearDay(month: 2, day: 8), x: 10, y: 10))
    checkEqual(contents("2028-02-08", extra: [week, year, otherYear]).inkPageIds, ["w-2028-02-06", "w-2028-02-07", "y-2028"].filter { $0 != "w-2028-02-06" },
               "day contents: 2028-02-08 the week's column 1 and the year's 02-08 (not 2027's)")
    checkEqual(contents("2028-02-13", extra: [week]).inkPageIds, ["w-2028-02-07"], "day contents: a stroke right of the grid is the last column's")
    checkEqual(contents("2028-02-07", extra: [week]).inkPageIds, [], "day contents: the week memo's stroke is on no day")
}
