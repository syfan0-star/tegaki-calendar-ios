// KitChecks: the maker of the compat-span-17 fixtures of 1.7 (docs/R1_7_CONTRACT.md §4.2, 0q-35, K-7; role K): pages with
// the items 1.7 pastes (photos, PDFs, text labels), in TegakiKit/Tests/Fixtures/compat-span-17. Every item is made the way the
// app makes it: a paper rect on the page's own layout, `PaperItems.place` (moved inside the page's paper, the cell under the
// centre, the rect relative to that cell, the item's `day`), `PaperItem.jsonValue`, `PaperItemEdit.add`; a move is
// `PaperItemEdit.replace` (a copy with a new id and a tombstone on the old one, K-2), a delete `PaperItemEdit.remove`. Then
// `InkPageCodec.encode`, so the bytes are what a 1.7 device saves.
//
// The fixture numbers are the contract's (§4.2's table, 1–8; the folder is a third folder next to compat-span and
// compat-span-143):
// 1. `m1-2028-02`: a photo with every key (`day`, `iw`, `ih`, `ib`), a PDF (`doc`, `db`, `page`, `pages`, `name`), three
//    labels (three colours, the three sizes), two strokes.
// 2. `m1-2028-02` written with the Sunday start (shape sunday): a label in the month's `memo` (no `day`) and a photo flush
//    with the bottom-right corner of the Sunday grid (2028-03-11, the page's right edge). A month's id has no week start and
//    its memo is the same rectangle under both starts; the day cells move (2028-03-11 is column 6 of row 6 here, column 5
//    of row 6 with the Monday start), and an item stays on its day's cell.
// 3. `w-2028-02-07` (a Monday week): a photo in `grid`, a label in the week memo `extra` (no `day`), a photo over an event's
//    time (Wednesday 10:00–11:00, the event's box of the layout).
// 4. `w-2028-02-06` (a Sunday week, K-11): the same form.
// 5. `d-2028-02-14`: a photo, a PDF and a label in `grid` and in `extra` (all of the day 2028-02-14), three strokes.
// 6. `d-2028-02-15`: a moved copy (a tombstone on the original id, the copy's id live) and the tombstone of a deleted item.
// 7. `d-2028-02-16`: 30 items (the cap, `PaperItems.maxPerPage`) and one stroke.
// 8. `m1-2028-03`: a photo with a key of a later version (`"x-future": 1`), a label whose colour is a name 1.7 does not know
//    (`"mint"`) and a label whose size is outside the three steps (40).
//
// Ids are lower-case UUIDs made from the fixture and a number, times are 1,791,600,000,000 + …(after compat-span-143's,
// before the 1,792,000,000,000 the readers use for their own edits), the layouts use `CompatFixtures.now` and Tokyo, and the
// sha256 values are those of short fixed texts, so the bytes are the same on every run and every machine.
// `KitChecks --write-compat-span-17 [<folder>]` calls `write(to:)` (PaperItemChecks.swift).
import Foundation
import CoreGraphics
import CryptoKit
import Layout
import InkModel
import CompatFixtures
import CompatSpanFixtures

enum CompatSpan17 {
    typealias Shape = CompatSpanFixtures.Shape
    typealias Entry = CompatSpanFixtures.Entry
    typealias WriteResult = CompatSpanFixtures.WriteResult

    static let folderName = "compat-span-17"
    static let manifestName = "MANIFEST"
    static let device = "fixture-1.7"
    static let baseTime: Int64 = 1_791_600_000_000

    static let monthItems = "m1-2028-02.items.json"
    static let monthSunday = "m1-2028-02.sunday-memo.json"
    static let weekMonday = "w-2028-02-07.items.json"
    static let weekSunday = "w-2028-02-06.items-sunday.json"
    static let dayItems = "d-2028-02-14.items.json"
    static let dayMoved = "d-2028-02-15.moved.json"
    static let dayCap = "d-2028-02-16.cap.json"
    static let monthFuture = "m1-2028-03.future.json"

    /// The MANIFEST's lines, in its order.
    static let entries: [Entry] = [
        Entry(name: monthItems, fixture: 1, shape: .monday),
        Entry(name: monthSunday, fixture: 2, shape: .sunday),
        Entry(name: weekMonday, fixture: 3, shape: .monday),
        Entry(name: weekSunday, fixture: 4, shape: .sunday),
        Entry(name: dayItems, fixture: 5, shape: .monday),
        Entry(name: dayMoved, fixture: 6, shape: .monday),
        Entry(name: dayCap, fixture: 7, shape: .monday),
        Entry(name: monthFuture, fixture: 8, shape: .monday),
    ]

    /// `TegakiKit/Tests/Fixtures/compat-span-17/` of this checkout (found from this file, no bundle resources).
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
        var text = "# compat-span-17 fixtures (docs/R1_7_CONTRACT.md §4.2, 0q-35): pages with the items of 1.7, made by KitChecks --write-compat-span-17.\n"
        text += "# One line per file: <file> <fixture number> <shape>.\n"
        for e in entries { text += "\(e.name) \(e.fixture) \(e.shape.rawValue)\n" }
        return Data(text.utf8)
    }

    // MARK: - Ids, times, digests

    /// The id of item n of fixture f: a lower-case UUID (K-10).
    static func itemId(_ f: Int, _ n: Int) -> String {
        String(format: "%08x-0017-4000-8000-%012x", f, n)
    }

    /// The id of stroke n of fixture f (strokes of 1.7 are lower-case UUIDs too).
    static func strokeId(_ f: Int, _ n: Int) -> String {
        String(format: "%08x-0017-4000-9000-%012x", f, n)
    }

    /// The time of step n of fixture f.
    static func time(_ f: Int, _ n: Int) -> Int64 {
        baseTime + Int64(f) * 100_000 + Int64(n) * 1_000
    }

    /// The sha256 (64 lower-case hexadecimal characters) of a fixed text: what stands for a picture or a PDF here.
    static func digest(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Layouts (no event unless one is given, the page's ink, Tokyo, CompatFixtures.now)

    static func monthLayout(_ page: InkPage, weekStart: WeekStart = .monday) -> MonthPageLayout {
        let focus = PageNavigation.parse(pageId: page.pageId)!.focus
        return MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: focus.year, month: focus.month), events: [],
                                                         inkBottoms: page.inkBottoms(), now: CompatFixtures.now,
                                                         calendar: CompatFixtures.tokyo, weekStart: weekStart))
    }

    /// The week as 1.7 lays it out (with the week memo, `freeMemo`), with the Sunday start on a Sunday page (K-11).
    static func weekLayout(_ page: InkPage, events: [LayoutEvent] = []) -> WeekPageLayout {
        let focus = PageNavigation.parse(pageId: page.pageId)!.focus
        let start: WeekStart = focus.weekday == 0 ? .sunday : .monday
        return WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: events, inkBottoms: page.inkBottoms(), now: CompatFixtures.now,
                                                       calendar: CompatFixtures.tokyo, weekStart: start, freeMemo: true))
    }

    static func dayLayout(_ page: InkPage) -> DayPageLayout {
        let focus = PageNavigation.parse(pageId: page.pageId)!.focus
        return DayLayoutEngine.layout(DayLayoutInput(day: focus, events: [], inkBottoms: page.inkBottoms(), now: CompatFixtures.now,
                                                     calendar: CompatFixtures.tokyo))
    }

    /// The event box of `event` on the week (paper coordinates).
    static func eventBox(_ page: InkPage, _ event: LayoutEvent) -> CGRect {
        weekLayout(page, events: [event]).timedBoxes.first { $0.eventId == event.id }!.frame
    }

    // MARK: - Pasting

    /// What an item holds besides its place (the keys of its kind).
    struct Body {
        var kind: PaperItemKind
        var img: String? = nil
        var iw: Int? = nil, ih: Int? = nil, ib: Int? = nil
        var doc: String? = nil, db: Int? = nil, page: Int? = nil, pages: Int? = nil, name: String? = nil
        var text: String? = nil, color: String? = nil, size: Double? = nil
        /// Keys a later version writes (fixture 8).
        var extra: [String: JSONValue] = [:]

        static func photo(_ seed: String, _ iw: Int, _ ih: Int, _ ib: Int) -> Body {
            Body(kind: .photo, img: digest("compat-span-17 photo " + seed), iw: iw, ih: ih, ib: ib)
        }

        static func pdf(_ seed: String, page: Int, pages: Int, name: String, db: Int, ib: Int) -> Body {
            Body(kind: .pdf, img: digest("compat-span-17 pdf page " + seed), iw: 1448, ih: 2048, ib: ib,
                 doc: digest("compat-span-17 pdf " + seed), db: db, page: page, pages: pages, name: name)
        }

        static func label(_ text: String, color: String?, size: Double?) -> Body {
            Body(kind: .text, text: text, color: color, size: size)
        }
    }

    /// Pastes `body` at `paperRect` of `layout` (`PaperItems.place`) as item `id` at `t`; traps when the page refuses it
    /// (a maker that cannot make its fixture must not write a smaller one).
    static func paste(_ page: inout InkPage, _ body: Body, at paperRect: CGRect, layout: any PageLayout, id: String, t: Int64) {
        guard let placed = PaperItems.place(paperRect: paperRect, layout: layout) else {
            preconditionFailure("compat-span-17: \(page.pageId) \(id) cannot be placed at \(paperRect)")
        }
        let item = PaperItem(id: id, kind: body.kind, cell: placed.cell, rect: placed.rect, t: t, dev: device, day: placed.day,
                             img: body.img, iw: body.iw, ih: body.ih, ib: body.ib,
                             doc: body.doc, db: body.db, page: body.page, pages: body.pages, name: body.name,
                             text: body.text, color: body.color, size: body.size)
        var json = item.jsonValue.objectValue!
        for (key, value) in body.extra { json[key] = value }
        let before = page
        page = PaperItemEdit.add(.object(json), id: id, to: page, now: t)
        precondition(page != before && page.unknownStrokes[id] != nil, "compat-span-17: \(page.pageId) refused \(id)")
    }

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
        precondition(page.strokes[s.id] != nil, "compat-span-17: \(page.pageId) refused the stroke \(s.id)")
    }

    // MARK: - The fixtures

    static func fixture1() -> InkPage {
        var page = InkPage(pageId: "m1-2028-02")
        let layout = monthLayout(page)
        // The Monday grid: 2028-01-31 … 2028-03-12, 200 × 175 cells; the memo from y 1,050.
        write(&page, stroke(strokeId(1, 1), cell: .day(DayKey(year: 2028, month: 2, day: 10)), x0: 20, x1: 180, y: 150, t: time(1, 1)))
        write(&page, stroke(strokeId(1, 2), cell: .memo, x0: 60, x1: 420, y: 300, t: time(1, 2)))
        paste(&page, .photo("1-a", 4032, 3024, 2_345_678), at: CGRect(x: 620, y: 195, width: 160, height: 120), layout: layout,
              id: itemId(1, 1), t: time(1, 3))
        paste(&page, .pdf("1-b", page: 2, pages: 5, name: "Handout", db: 1_234_567, ib: 345_678),
              at: CGRect(x: 210, y: 362, width: 110, height: 155.6), layout: layout, id: itemId(1, 2), t: time(1, 4))
        paste(&page, .label("歯医者 10:00", color: "rose", size: 12), at: CGRect(x: 610, y: 40, width: 170, height: 40), layout: layout,
              id: itemId(1, 3), t: time(1, 5))
        paste(&page, .label("Pay the rent\nbefore noon", color: "sage", size: 16), at: CGRect(x: 210, y: 560, width: 180, height: 56),
              layout: layout, id: itemId(1, 4), t: time(1, 6))
        paste(&page, .label("Trip!", color: "sky", size: 22), at: CGRect(x: 1010, y: 550, width: 180, height: 70), layout: layout,
              id: itemId(1, 5), t: time(1, 7))
        return page
    }

    static func fixture2() -> InkPage {
        var page = InkPage(pageId: "m1-2028-02")
        let layout = monthLayout(page, weekStart: .sunday)
        // The Sunday grid: 2028-01-30 … 2028-03-11; its last cell (2028-03-11) is x 1,200…1,400, y 875…1,050.
        paste(&page, .label("Notes for February", color: "yellow", size: 16), at: CGRect(x: 40, y: 1100, width: 260, height: 60),
              layout: layout, id: itemId(2, 1), t: time(2, 1))
        paste(&page, .photo("2-a", 3000, 2000, 1_048_576), at: CGRect(x: 1260, y: 910, width: 210, height: 140), layout: layout,
              id: itemId(2, 2), t: time(2, 2))
        return page
    }

    /// Fixtures 3 and 4: the same form on a Monday and a Sunday week.
    static func weekFixture(_ f: Int, pageId: String, eventDay: DayKey) -> InkPage {
        var page = InkPage(pageId: pageId)
        let layout = weekLayout(page)
        // Column 0 (the page's own first day), 14:00 onwards.
        paste(&page, .photo("\(f)-a", 4032, 3024, 2_100_000), at: CGRect(x: 80, y: 1120, width: 160, height: 120), layout: layout,
              id: itemId(f, 1), t: time(f, 1))
        // The week memo below 24:00 (`extra`): no day.
        paste(&page, .label("Goals of the week", color: "stone", size: 22), at: CGRect(x: 100, y: 2000, width: 320, height: 70),
              layout: layout, id: itemId(f, 2), t: time(f, 2))
        // A photo over the time of an event (10:00–11:00): the event's box on the layout.
        let start = eventDay.startOfDay(in: CompatFixtures.tokyo).addingTimeInterval(10 * 3600)
        let event = LayoutEvent(id: "compat-span-17-event-\(f)", title: "Meeting", allDay: false, start: start,
                                end: start.addingTimeInterval(3600), colorHex: "#3b82f6", calendarId: "compat-span-17")
        let box = eventBox(page, event)
        paste(&page, .photo("\(f)-b", 1920, 1080, 456_789), at: box.insetBy(dx: 4, dy: 2), layout: layout, id: itemId(f, 3), t: time(f, 3))
        return page
    }

    static func fixture5() -> InkPage {
        var page = InkPage(pageId: "d-2028-02-14")
        write(&page, stroke(strokeId(5, 1), cell: .grid, x0: 60, x1: 300, y: 1300, t: time(5, 1)))
        write(&page, stroke(strokeId(5, 2), cell: .grid, x0: 60, x1: 300, y: 1400, t: time(5, 2)))
        write(&page, stroke(strokeId(5, 3), cell: .extra, x0: 60, x1: 380, y: 300, t: time(5, 3)))
        let layout = dayLayout(page)
        // grid (0, 0, 1000, 2400), extra from y 2,400.
        paste(&page, .photo("5-a", 4032, 3024, 2_222_222), at: CGRect(x: 100, y: 300, width: 240, height: 180), layout: layout,
              id: itemId(5, 1), t: time(5, 4))
        paste(&page, .pdf("5-b", page: 1, pages: 12, name: "Programme", db: 2_500_000, ib: 400_000),
              at: CGRect(x: 400, y: 300, width: 150, height: 212.1), layout: layout, id: itemId(5, 2), t: time(5, 5))
        paste(&page, .label("Call the bank", color: "sky", size: 16), at: CGRect(x: 600, y: 900, width: 300, height: 60), layout: layout,
              id: itemId(5, 3), t: time(5, 6))
        paste(&page, .photo("5-c", 3024, 4032, 1_900_000), at: CGRect(x: 100, y: 2500, width: 150, height: 200), layout: layout,
              id: itemId(5, 4), t: time(5, 7))
        paste(&page, .pdf("5-d", page: 3, pages: 3, name: "Receipt", db: 80_000, ib: 120_000),
              at: CGRect(x: 400, y: 2500, width: 140, height: 198), layout: layout, id: itemId(5, 5), t: time(5, 8))
        paste(&page, .label("Shopping\nmilk\neggs", color: "rose", size: 12), at: CGRect(x: 600, y: 2550, width: 260, height: 80),
              layout: layout, id: itemId(5, 6), t: time(5, 9))
        return page
    }

    static func fixture6() -> InkPage {
        var page = InkPage(pageId: "d-2028-02-15")
        let layout = dayLayout(page)
        paste(&page, .photo("6-a", 4032, 3024, 2_000_000), at: CGRect(x: 100, y: 800, width: 240, height: 180), layout: layout,
              id: itemId(6, 1), t: time(6, 1))
        paste(&page, .label("Cancelled", color: "stone", size: 16), at: CGRect(x: 500, y: 1000, width: 200, height: 50), layout: layout,
              id: itemId(6, 2), t: time(6, 2))
        // Moved 300 lu down (to 13:00), brought to the top: a copy with a new id, a tombstone on the original (K-2).
        let moveTime = time(6, 3)
        let moved = PaperItems.place(paperRect: CGRect(x: 100, y: 1100, width: 240, height: 180), layout: layout)!
        let before = page
        page = PaperItemEdit.replace(id: itemId(6, 1), newId: itemId(6, 3), in: page, now: moveTime) { json in
            json["cell"] = .string(moved.cell)
            json["rect"] = PaperItem.rectJSON(moved.rect)
            json["day"] = moved.day.map { .string($0) }
            json["t"] = .number(Double(moveTime))
        }
        precondition(page != before, "compat-span-17: the move of fixture 6 was refused")
        // The label deleted.
        page = PaperItemEdit.remove(ids: [itemId(6, 2)], from: page, now: time(6, 4))
        return page
    }

    static func fixture7() -> InkPage {
        var page = InkPage(pageId: "d-2028-02-16")
        write(&page, stroke(strokeId(7, 1), cell: .grid, x0: 40, x1: 360, y: 60, t: time(7, 1)))
        let layout = dayLayout(page)
        // 30 items in 6 rows of 5 (grid), photos, PDFs and labels in turn.
        for n in 0..<PaperItems.maxPerPage {
            let rect = CGRect(x: 20 + CGFloat(n % 5) * 195, y: 120 + CGFloat(n / 5) * 380, width: 170, height: 120)
            let body: Body
            switch n % 3 {
            case 0: body = .photo("7-\(n)", 1600, 1200, 300_000 + n)
            case 1: body = .pdf("7-\(n)", page: 1 + n % 4, pages: 4, name: "Sheet \(n + 1)", db: 90_000 + n, ib: 60_000 + n)
            default: body = .label("Item \(n + 1)", color: LabelColor.allCases[(n / 3) % 5].rawValue, size: LabelSize.allCases[(n / 3) % 3].lu)
            }
            paste(&page, body, at: rect, layout: layout, id: itemId(7, n + 1), t: time(7, n + 2))
        }
        return page
    }

    static func fixture8() -> InkPage {
        var page = InkPage(pageId: "m1-2028-03")
        let layout = monthLayout(page)
        // The Monday grid: 2028-02-28 … 2028-04-09.
        var future = Body.photo("8-a", 4032, 3024, 2_500_000)
        future.extra = ["x-future": .number(1)]
        paste(&page, future, at: CGRect(x: 420, y: 195, width: 160, height: 120), layout: layout, id: itemId(8, 1), t: time(8, 1))
        paste(&page, .label("New colour", color: "mint", size: 16), at: CGRect(x: 410, y: 380, width: 180, height: 50), layout: layout,
              id: itemId(8, 2), t: time(8, 2))
        paste(&page, .label("Big letters", color: "sky", size: 40), at: CGRect(x: 410, y: 560, width: 180, height: 90), layout: layout,
              id: itemId(8, 3), t: time(8, 3))
        return page
    }

    // MARK: - Making them

    static let pages: [String: InkPage] = [
        monthItems: fixture1(),
        monthSunday: fixture2(),
        weekMonday: weekFixture(3, pageId: "w-2028-02-07", eventDay: DayKey(year: 2028, month: 2, day: 9)),
        weekSunday: weekFixture(4, pageId: "w-2028-02-06", eventDay: DayKey(year: 2028, month: 2, day: 8)),
        dayItems: fixture5(),
        dayMoved: fixture6(),
        dayCap: fixture7(),
        monthFuture: fixture8(),
    ]

    /// The files, in `entries` order.
    static func make() -> [(name: String, data: Data)] {
        entries.map { e in (e.name, try! InkPageCodec.encode(pages[e.name]!)) }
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
