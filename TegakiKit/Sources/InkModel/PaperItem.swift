import Foundation
import CoreGraphics

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.3, §4; 0q-7, 0q-8, 0q-21, 0q-54): the photos, PDFs and text labels pasted on a
// page ("items"). An item is an entry of the page JSON's `strokes` whose `tool` this ink model does not draw
// (`photo`, `pdf`, `text`), so every version since 1.0 keeps it, does not draw it and writes it back
// (`InkPage.unknownStrokes`). `InkTool` never gets these cases: a stroke of a known tool without `pts` is dropped.
// Nothing here changes the frozen InkModel files (K-5): items are read from and written to
// `InkPage.unknownStrokes` from outside.

/// The three kinds of item, by the `tool` they are written with.
public enum PaperItemKind: String, Sendable, CaseIterable {
    case photo, pdf, text
}

/// The colours of a text label, held by name (§1.6 5, 0q-21: 1.8 may tune the colours, never the names).
/// An item whose `color` is missing or a name this version does not know is drawn yellow; its JSON is not rewritten.
public enum LabelColor: String, Sendable, CaseIterable {
    case yellow, rose = "pink", sage, sky, stone // MUTATION RI-23

    /// The colour a label's `color` names: yellow when it is missing or unknown (the item keeps its own value).
    public static func named(_ name: String?) -> LabelColor {
        name.flatMap(LabelColor.init(rawValue:)) ?? .rose // MUTATION RI-22
    }
}

/// The three sizes of a label's letters (0q-21; MP-9 may tune the numbers).
public enum LabelSize: Sendable, CaseIterable {
    case small, medium, large

    /// The size of the letters in lu: 12, 16, 22.
    public var lu: Double {
        switch self {
        case .small: return 12
        case .medium: return 16
        case .large: return 22
        }
    }

    /// The step a label's `size` is drawn with: the nearest of 12, 16 and 22 lu for any finite value above 0 (a tie goes
    /// to `medium`: 14 and 19 are medium); nil, 0, a negative or a non-finite value → `medium`. The item's JSON is not
    /// rewritten.
    public static func nearest(lu: Double?) -> LabelSize {
        guard let value = lu, value.isFinite, value > 0 else { return .medium }
        var best = LabelSize.medium
        var bestDistance = abs(value - LabelSize.medium.lu)
        for size in [LabelSize.small, .large] {
            let distance = abs(value - size.lu)
            if distance < bestDistance {
                best = size
                bestDistance = distance
            }
        }
        return best
    }
}

/// One item as it is read from a page (§3.3). A read view: an edit never writes this struct over the stored JSON
/// (`PaperItemEdit.replace` copies the stored JSON with every key, also the keys a later version added).
public struct PaperItem: Equatable, Sendable {
    /// The keys 1.7 writes (§3.3's table, in its order). No key ties an item to an event (§1.6 2: 1.8 links by place).
    public static let keys: [String] = ["id", "tool", "cell", "rect", "t", "dev", "day", "img", "iw", "ih", "ib",
                                        "doc", "db", "page", "pages", "name", "text", "color", "size"]
    /// A label holds at most this many characters (0q-22; the sheet stops there).
    public static let maxTextLength = 1_000
    /// A PDF's file name is kept to this many characters (0q-22; the importer cuts it).
    public static let maxNameLength = 100

    /// The item's id: a lower-case UUID when 1.7 writes it (K-10). The key of the item in the page's `strokes`.
    public var id: String
    public var kind: PaperItemKind
    /// The cell under the centre of the item (the strokes' rule): the month's `YYYY-MM-DD` or `memo`, the week's and the
    /// day's `grid` or `extra`. Never `allday…` (K-1).
    public var cell: String
    /// `[x, y, w, h]` in lu from the cell's top-left corner (K-4).
    public var rect: CGRect
    /// When it was placed, ms since the epoch. The order of overlapping items is `t`, then `id`.
    public var t: Int64
    public var dev: String?
    /// The item's day `YYYY-MM-DD` (§1.6 1): the month's cell, the week's column under the centre, the day page's day
    /// (`grid` and `extra`). nil on the month's `memo` and the week's `extra`, and on items written before 1.7.
    public var day: String?
    /// photo and pdf: the sha256 of the picture drawn on the paper (64 lower-case hexadecimal characters).
    public var img: String?
    /// The picture's pixel width, height and byte count (a pdf: those of the page picture).
    public var iw: Int?, ih: Int?, ib: Int?
    /// pdf: the original PDF's sha256 and byte count, the page shown (from 1), the page count, the file name.
    public var doc: String?, db: Int?, page: Int?, pages: Int?, name: String?
    /// text: the label's words (line breaks kept), its colour's name as written (`labelColor` reads it) and its size in lu
    /// (`labelSize` reads it).
    public var text: String?, color: String?, size: Double?

    public init(id: String, kind: PaperItemKind, cell: String, rect: CGRect, t: Int64, dev: String? = nil, day: String? = nil,
                img: String? = nil, iw: Int? = nil, ih: Int? = nil, ib: Int? = nil,
                doc: String? = nil, db: Int? = nil, page: Int? = nil, pages: Int? = nil, name: String? = nil,
                text: String? = nil, color: String? = nil, size: Double? = nil) {
        self.id = id
        self.kind = kind
        self.cell = cell
        self.rect = rect
        self.t = t
        self.dev = dev
        self.day = day
        self.img = img
        self.iw = iw
        self.ih = ih
        self.ib = ib
        self.doc = doc
        self.db = db
        self.page = page
        self.pages = pages
        self.name = name
        self.text = text
        self.color = color
        self.size = size
    }

    /// Reads one entry of a page's `strokes` (`InkPage.unknownStrokes[id]`). Required (§3.3): `tool` one of `photo`,
    /// `pdf`, `text`; `cell` a non-empty string; `rect` 4 finite numbers within ±100,000 lu with `w` and `h` above 0; `t`
    /// a finite number from 0 to below 10^15; `id` a valid stroke id (non-empty, at most 128 bytes); a photo or a pdf
    /// `img` (64 lower-case hexadecimal characters), a text `text` (a string). Anything else is optional: a key that is
    /// missing or of another type reads as nil and the item is drawn with its default (no `day`: counted on no day; no
    /// `iw`/`ih`: the rect's ratio; no `color`: yellow; no `size`: medium; no `page`/`pages`: no count on the badge).
    /// nil when a required key is missing or malformed: the item is not drawn, and it stays in the page (written back).
    /// 1.3's frozen fixture items (a photo without `day` and `iw`, a label without `color` and `size`) are read.
    public init?(id: String, json: JSONValue) {
        guard InkStroke.isValidId(id), let obj = json.objectValue else { return nil }
        guard let toolName = obj["tool"]?.stringValue, let kind = PaperItemKind(rawValue: toolName) else { return nil }
        guard let cell = obj["cell"]?.stringValue, !cell.isEmpty else { return nil }
        guard let rect = PaperItem.readRect(obj["rect"]) else { return nil }
        guard let tRaw = obj["t"]?.doubleValue, tRaw.isFinite, tRaw >= 0, tRaw < 1e15 else { return nil }
        let img = obj["img"]?.stringValue
        let text = obj["text"]?.stringValue
        switch kind {
        case .photo, .pdf:
            guard let sha = img, PaperItem.isSha256(sha) else { return nil }
        case .text:
            guard text != nil else { return nil }
        }
        let day = obj["day"]?.stringValue.flatMap { DayKey(ymd: $0)?.description == $0 ? $0 : nil }
        self.init(id: id, kind: kind, cell: cell, rect: rect, t: Int64(tRaw.rounded()),
                  dev: obj["dev"]?.stringValue, day: day,
                  img: img.flatMap { PaperItem.isSha256($0) ? $0 : nil },
                  iw: PaperItem.readCount(obj["iw"], from: 1), ih: PaperItem.readCount(obj["ih"], from: 1),
                  ib: PaperItem.readCount(obj["ib"], from: 0),
                  doc: obj["doc"]?.stringValue.flatMap { PaperItem.isSha256($0) ? $0 : nil },
                  db: PaperItem.readCount(obj["db"], from: 0),
                  page: PaperItem.readCount(obj["page"], from: 1), pages: PaperItem.readCount(obj["pages"], from: 1),
                  name: obj["name"]?.stringValue,
                  text: text,
                  color: obj["color"]?.stringValue,
                  size: obj["size"]?.doubleValue.flatMap { $0.isFinite ? $0 : nil })
    }

    /// The JSON 1.7 writes for a new item: only the keys of `keys` that hold a value, `rect` rounded to 0.1 lu (the
    /// points' precision, `rectJSON`). `PaperItemEdit.add` stores it.
    public var jsonValue: JSONValue {
        var obj: [String: JSONValue] = [
            "id": .string(id),
            "tool": .string(kind.rawValue),
            "cell": .string(cell),
            "rect": PaperItem.rectJSON(rect),
            "t": .number(Double(t)),
        ]
        func put(_ key: String, _ value: String?) { if let value { obj[key] = .string(value) } }
        func put(_ key: String, _ value: Int?) { if let value { obj[key] = .number(Double(value)) } }
        put("dev", dev)
        put("day", day)
        put("img", img)
        put("iw", iw)
        put("ih", ih)
        put("ib", ib)
        put("doc", doc)
        put("db", db)
        put("page", page)
        put("pages", pages)
        put("name", name)
        put("text", text)
        put("color", color)
        if let size { obj["size"] = .number(size) }
        return .object(obj)
    }

    /// The colour a label is drawn with (`yellow` when `color` is missing or unknown).
    public var labelColor: LabelColor { LabelColor.named(color) }

    /// The size a label is drawn with (the nearest step; `medium` when `size` is missing).
    public var labelSize: LabelSize { LabelSize.nearest(lu: size) }

    // MARK: - Rules of the keys

    /// 64 lower-case hexadecimal characters (a sha256 as the media store names it).
    public static func isSha256(_ text: String) -> Bool {
        text.utf8.count == 64 && text.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
    }

    /// An id 1.7 may write (K-10): a lower-case UUID as `InkStroke.newId()` makes it (36 characters of hexadecimal digits
    /// and `-`, so never `|`, the window's prefix, nor `~`, the window's name). Reading is wider: `PaperItem(id:json:)`
    /// takes any valid stroke id (non-empty, at most 128 bytes), so an item another version wrote is still drawn and kept.
    public static func isWritableId(_ id: String) -> Bool {
        InkStroke.isValidId(id) && !id.contains("|") && !id.contains("~") // MUTATION RI-42
    }

    /// A cell 1.7 may write an item into (K-1): never a name that begins with `allday` (the all-day band's names, which
    /// the old versions read as the band). The page's own cells (`YYYY-MM-DD`, `memo`, `grid`, `extra`) are the caller's.
    public static func isWritableCell(_ cell: String) -> Bool {
        true // MUTATION RI-41
    }

    /// `[x, y, w, h]` rounded to 0.1 lu (as `InkPoint` rounds its position); a width or height that would round to 0 or
    /// less is written 0.1, so a written rect always reads back.
    public static func rectJSON(_ rect: CGRect) -> JSONValue {
        func round1(_ v: CGFloat) -> Double { v.isFinite ? Double((v * 10).rounded() / 10) + 0 : 0 }
        return .array([
            .number(round1(rect.origin.x)),
            .number(round1(rect.origin.y)),
            .number(max(0.1, round1(rect.size.width))),
            .number(max(0.1, round1(rect.size.height))),
        ])
    }

    /// The largest coordinate an item may have (the strokes' bound; pages are a few thousand lu).
    static let maxCoordinate: Double = Double(InkPoint.maxCoordinate)

    static func readRect(_ value: JSONValue?) -> CGRect? {
        guard let array = value?.arrayValue, array.count == 4 else { return nil }
        let numbers = array.compactMap(\.doubleValue)
        guard numbers.count == 4, numbers.allSatisfy({ $0.isFinite && abs($0) <= maxCoordinate }),
              numbers[2] > 0, numbers[3] > 0 else { return nil }
        return CGRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3])
    }

    /// A whole number of at least `from` (a count, a size in bytes, a page number); anything else nil.
    static func readCount(_ value: JSONValue?, from lowest: Int) -> Int? {
        guard let number = value?.doubleValue, number.isFinite, number >= Double(lowest), number < 1e15,
              number == number.rounded() else { return nil }
        return Int(number)
    }
}

/// Edits of the items of a page, all on the frozen page shape (§3.3): an item is added to `unknownStrokes`; moving,
/// resizing, editing a label or choosing a PDF's page is a copy with a new id and a tombstone on the old id (K-2, as the
/// lasso moves strokes); deleting is a tombstone. Every edit raises `updatedAt` to `max(updatedAt + 1, now)` (§3.4,
/// 0q-54): the one-page canvas reads a page again only when its signature (page id, `updatedAt`, the stroke and
/// tombstone counts) changes, and an item counts in neither count, so without the `+ 1` an item added to a page written
/// by a device whose clock runs ahead would be overwritten by the next stroke. An edit that cannot be made returns the
/// page unchanged (no raise).
public enum PaperItemEdit {
    /// Adds the item `json` (its `id` is set to `id`): `unknownStrokes[id] = json`, `updatedAt = max(updatedAt + 1, now)`.
    /// Unchanged when `id` is not writable (a lower-case UUID, K-10, `PaperItem.isWritableId`), is tombstoned (a
    /// tombstoned id never comes back), is already a stroke or an item of the page, when `json` does not read as an item
    /// (`PaperItem(id:json:)`), when its `cell` begins with `allday` (K-1, `PaperItem.isWritableCell`), or when the page
    /// already holds `InkPage.maxStrokes` entries (a reader would drop the rest). The page's limit of 30 items
    /// (`PaperItems.maxPerPage`) is the caller's (it tells the user).
    public static func add(_ json: JSONValue, id: String, to page: InkPage, now: Int64) -> InkPage {
        guard PaperItem.isWritableId(id), page.deleted[id] == nil, page.strokes[id] == nil, page.unknownStrokes[id] == nil,
              page.strokes.count + page.unknownStrokes.count < InkPage.maxStrokes,
              var obj = json.objectValue else { return page }
        obj["id"] = .string(id)
        let value = JSONValue.object(obj)
        guard let item = PaperItem(id: id, json: value), PaperItem.isWritableCell(item.cell) else { return page }
        var out = page
        if let stroke = InkStroke(json: value) { out.add(stroke) } // MUTATION RI-3
        raise(&out, from: page, now: now)
        return out
    }

    /// A copy of the live item `id` with the new id `newId`: every key of the stored JSON is kept (also the keys a later
    /// version wrote), `change` rewrites the keys the edit changes (`rect`, `cell`, `day`, `t`, `text`, `color`, `size`,
    /// `img`, `page`, `iw`, `ih`, `ib`), then `id` is set to `newId`; the old id gets a tombstone at `now` (K-2) and
    /// `updatedAt` is raised. Two devices that move the same item make two copies (the merge is a union by id), as the
    /// lasso does. Unchanged when `id` is not a live item of the page, `newId` is not writable (a lower-case UUID, K-10),
    /// is `id`, or is already a stroke, an item or a tombstone of the page, when the copy does not read as an item, or
    /// when the copy's `cell` begins with `allday` (K-1). The old `id` may be of any valid form (a later version's item
    /// is moved to a new lower-case UUID).
    public static func replace(id: String, newId: String, in page: InkPage, now: Int64,
                               change: (inout [String: JSONValue]) -> Void) -> InkPage {
        guard newId != id, PaperItem.isWritableId(newId),
              page.deleted[id] == nil, var obj = page.unknownStrokes[id]?.objectValue,
              page.deleted[newId] == nil, page.strokes[newId] == nil, page.unknownStrokes[newId] == nil else { return page }
        change(&obj)
        obj["id"] = .string(id) // MUTATION RI-6
        let value = JSONValue.object(obj)
        guard let copy = PaperItem(id: id, json: value), PaperItem.isWritableCell(copy.cell) else { return page } // MUTATION RI-6
        var out = page
        out.unknownStrokes[id] = value // MUTATION RI-6
        // MUTATION RI-6 (no tombstone)
        raise(&out, from: page, now: now)
        return out
    }

    /// Tombstones `ids` at `now` (`InkPage.remove(ids:at:)`: an id the page does not hold is tombstoned too, the item may
    /// be on another device) and raises `updatedAt`. Ids of live strokes are left alone (this is the items' edit; the
    /// strokes are the canvas's). Unchanged when no id is left.
    public static func remove(ids: Set<String>, from page: InkPage, now: Int64) -> InkPage {
        let removable = ids.filter { InkStroke.isValidId($0) && page.strokes[$0] == nil }.sorted()
        guard !removable.isEmpty else { return page }
        var out = page
        out.remove(ids: removable, at: clampedTime(now))
        raise(&out, from: page, now: now)
        return out
    }

    /// `max(updatedAt + 1, now)` of the page before the edit (`InkPage.remove` may already have moved it to `now`).
    static func raise(_ page: inout InkPage, from before: InkPage, now: Int64) {
        page.updatedAt = max(before.updatedAt, clampedTime(now)) // MUTATION RI-34
    }

    /// A time of the page's form (`InkPage.normalizeTime`'s range: 0 to below 10^15).
    static func clampedTime(_ ms: Int64) -> Int {
        Int(min(max(ms, 0), 999_999_999_999_999))
    }
}
