import XCTest
import Foundation
import CoreGraphics
import InkModel

/// 1.8 (docs/R1_8_CONTRACT.md §3.12, §5.4, RF-31, RF-45; L288 2): the pure part of `ReliefDayIndex` — the saved table of
/// the days each page holds, the per-page update, the launch plan (read only the new pages, drop the gone ones, build
/// again only without a table or with one of another form) and the week form.
final class ReliefDayTableTests: XCTestCase {
    private let sha = String(repeating: "ab", count: 32)
    private let colW = PaperSpec.weekColumnWidth

    private func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

    private func stroke(_ n: Int, cell: CellKey, x: CGFloat = 20, y: CGFloat = 20) -> InkStroke {
        let points = (0..<3).map { InkPoint(x: x + CGFloat($0) * 2 - 2, y: y, dtMs: $0 * 16, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", n), cell: cell, tool: .pen, color: "#1f2937", t: 1_800_000_000_000,
                         dev: "tests", points: points)
    }

    private func page(_ id: String, _ strokes: [InkStroke]) -> InkPage {
        var p = InkPage.empty(pageId: id)
        for s in strokes { p.add(s, at: 1_800_000_000_000) }
        return p
    }

    private func paste(_ page: inout InkPage, _ n: Int, cell: String = "grid", day: String?) {
        let id = String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n)
        let item = PaperItem(id: id, kind: .photo, cell: cell, rect: CGRect(x: 10, y: 10, width: 100, height: 80), t: 1_800_000_000_000 + Int64(n),
                             day: day, img: sha)
        page = PaperItemEdit.add(item.jsonValue, id: id, to: page, now: item.t)
    }

    private var pages: [InkPage] {
        var month = page("m1-2027-03", [stroke(1, cell: .day(day(2027, 3, 3))), stroke(2, cell: .memo)])
        paste(&month, 1, cell: "2027-03-03", day: "2027-03-03")
        paste(&month, 2, cell: "memo", day: nil)
        var dayPage = page("d-2027-03-04", [])
        paste(&dayPage, 3, day: "2027-03-04")
        paste(&dayPage, 4, day: "2027-03-04")
        return [
            month,
            page("y-2027", [stroke(3, cell: .yearDay(month: 3, day: 3))]),
            page("w-2027-03-01", [stroke(4, cell: .grid, x: 64 + 2.5 * colW, y: 300)]),
            page("w-2027-02-28", [stroke(5, cell: .grid, x: 64 + 3.5 * colW, y: 300)]),
            page("wa-2027-03-01", [stroke(6, cell: CellKey(raw: "band:2027-03-03"))]),
            page("dc-2027-03-03", [stroke(7, cell: CellKey(raw: "note"))]),
            dayPage,
            page("d-2027-03-05", []),
        ]
    }

    func testTheEntriesOfPages() {
        let table = ReliefDayTable(reading: pages)
        XCTAssertEqual(table.pages.count, 8, "every read page has an entry, also an empty one")
        XCTAssertEqual(table.pages["m1-2027-03"], ReliefDayTable.Entry(ink: ["2027-03-03"], items: ["2027-03-03": 1]),
                       "the memo's line and the memo's item are no day's")
        XCTAssertEqual(table.pages["w-2027-02-28"]?.ink, ["2027-03-03"], "a page's own days do not depend on the setting")
        XCTAssertEqual(table.pages["d-2027-03-04"], ReliefDayTable.Entry(ink: [], items: ["2027-03-04": 2]))
        XCTAssertEqual(table.pages["d-2027-03-05"], ReliefDayTable.Entry())
        XCTAssertTrue(table.pages["d-2027-03-05"]!.isEmpty)
    }

    func testTheDayUnderEachWeekForm() {
        let table = ReliefDayTable(reading: pages)
        let monday = table.day(day(2027, 3, 3), weekStart: .monday)
        XCTAssertEqual(monday.inkPageIds, ["dc-2027-03-03", "m1-2027-03", "w-2027-03-01", "wa-2027-03-01", "y-2027"])
        XCTAssertEqual(monday.items, 1)
        let sunday = table.day(day(2027, 3, 3), weekStart: .sunday)
        XCTAssertEqual(sunday.inkPageIds, ["dc-2027-03-03", "m1-2027-03", "w-2027-02-28", "y-2027"], "K-11: only the current form")
        XCTAssertEqual(table.day(day(2027, 3, 4), weekStart: .monday), ReliefDayTable.Day(inkPageIds: [], items: 2))
        XCTAssertEqual(table.day(day(2027, 3, 10), weekStart: .monday), ReliefDayTable.Day())
        // The open page is counted from its session, not from the table.
        XCTAssertEqual(table.day(day(2027, 3, 3), weekStart: .monday, excluding: ["m1-2027-03"]).inkPageIds,
                       ["dc-2027-03-03", "w-2027-03-01", "wa-2027-03-01", "y-2027"])
        XCTAssertEqual(table.day(day(2027, 3, 3), weekStart: .monday, excluding: ["m1-2027-03"]).items, 0)
        // `days` says the same as `day` for every day.
        for ws in [WeekStart.monday, .sunday] {
            let all = table.days(weekStart: ws)
            XCTAssertEqual(Set(all.keys), [day(2027, 3, 3), day(2027, 3, 4)])
            for (key, value) in all {
                XCTAssertEqual(value, table.day(key, weekStart: ws), "\(key) \(ws)")
            }
        }
    }

    func testOnePageIsReplaced() {
        var table = ReliefDayTable(reading: pages)
        let before = table
        // A line written on the week's Friday column and saved: only that page's entry changes.
        let week = page("w-2027-03-01", [stroke(4, cell: .grid, x: 64 + 2.5 * colW, y: 300), stroke(8, cell: .grid, x: 64 + 4.5 * colW, y: 300)])
        table.update(week)
        XCTAssertEqual(table.pages["w-2027-03-01"]?.ink, ["2027-03-03", "2027-03-05"])
        for (id, entry) in before.pages where id != "w-2027-03-01" {
            XCTAssertEqual(table.pages[id], entry, id)
        }
        XCTAssertEqual(table.day(day(2027, 3, 5), weekStart: .monday).inkPageIds, ["w-2027-03-01"])
        // All its lines erased: the entry stays, empty.
        var erased = week
        erased.remove(ids: erased.liveStrokeIds, at: 1_800_000_001_000)
        table.update(erased)
        XCTAssertEqual(table.pages["w-2027-03-01"], ReliefDayTable.Entry())
        XCTAssertEqual(table.day(day(2027, 3, 3), weekStart: .monday).inkPageIds, ["dc-2027-03-03", "m1-2027-03", "wa-2027-03-01", "y-2027"])
        // A page gone on the other device.
        table.remove(pageId: "dc-2027-03-03")
        XCTAssertFalse(table.contains(pageId: "dc-2027-03-03"))
        XCTAssertEqual(table.day(day(2027, 3, 3), weekStart: .monday).inkPageIds, ["m1-2027-03", "wa-2027-03-01", "y-2027"])
        // set(_:pageId:) is update with a made entry.
        var other = before
        other.set(ReliefDayTable.Entry(page: week), pageId: week.pageId)
        var direct = before
        direct.update(week)
        XCTAssertEqual(other, direct)
    }

    func testTheSavedForm() {
        let table = ReliefDayTable(reading: pages)
        let data = table.encoded()
        XCTAssertEqual(ReliefDayTable.decoded(data), table)
        XCTAssertEqual(table.encoded(), ReliefDayTable(reading: pages.reversed()).encoded(), "the same table gives the same bytes")
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertTrue(text.hasPrefix("{\"pages\":{"), text.prefix(40).description)
        XCTAssertTrue(text.hasSuffix(",\"v\":1}"))
        XCTAssertNil(ReliefDayTable.decoded(Data()))
        XCTAssertNil(ReliefDayTable.decoded(Data("{\"v\":2,\"pages\":{}}".utf8)), "another form is not read")
        XCTAssertNil(ReliefDayTable.decoded(Data("{\"pages\":{}}".utf8)))
        XCTAssertNil(ReliefDayTable.decoded(Data("[1,2]".utf8)))
        XCTAssertEqual(ReliefDayTable.decoded(Data("{\"v\":1,\"pages\":{}}".utf8)), ReliefDayTable())
    }

    /// An entry keeps one form: a damaged saved file or a made entry with a day twice, out of order, or with no item does
    /// not count a page twice for a day, and reads back as the same bytes.
    func testAnEntryKeepsItsOneForm() {
        let entry = ReliefDayTable.Entry(ink: ["2027-03-04", "2027-03-03", "2027-03-04"], items: ["2027-03-03": 2, "2027-03-05": 0, "2027-03-06": -1])
        XCTAssertEqual(entry.ink, ["2027-03-03", "2027-03-04"])
        XCTAssertEqual(entry.items, ["2027-03-03": 2])
        let file = #"{"pages":{"dc-2027-03-04":{"ink":["2027-03-04","2027-03-04"],"items":{"2027-03-04":0}}},"v":1}"#
        guard let table = ReliefDayTable.decoded(Data(file.utf8)) else { return XCTFail("a table of this form is read") }
        XCTAssertEqual(table.day(day(2027, 3, 4), weekStart: .monday), ReliefDayTable.Day(inkPageIds: ["dc-2027-03-04"], items: 0))
        XCTAssertEqual(table.days(weekStart: .monday)[day(2027, 3, 4)]?.inkPageIds, ["dc-2027-03-04"], "the page once")
        XCTAssertEqual(ReliefDayTable.decoded(table.encoded()), table)
        XCTAssertEqual(String(decoding: table.encoded(), as: UTF8.self), #"{"pages":{"dc-2027-03-04":{"ink":["2027-03-04"],"items":{}}},"v":1}"#)
        var made = ReliefDayTable()
        made.set(entry, pageId: "m1-2027-03")
        XCTAssertEqual(ReliefDayTable.decoded(made.encoded()), made)
    }

    /// RF-45: with a saved table, the launch reads only the pages the table does not hold.
    func testTheLaunchReadsOnlyTheNewPages() {
        let table = ReliefDayTable(reading: pages)
        let saved = table.encoded()
        let ids = pages.map(\.pageId) + ["d-2027-03-09", "ec-" + String(repeating: "0a", count: 16)]
        guard case let .refresh(loaded, read, dropped) = ReliefDayTable.launchPlan(saved: saved, pageIds: ids) else {
            return XCTFail("a saved table is read, not built again")
        }
        XCTAssertEqual(loaded, table)
        XCTAssertEqual(read, ["d-2027-03-09", "ec-" + String(repeating: "0a", count: 16)], "two pages are opened, not ten")
        XCTAssertEqual(dropped, [])
        // A page gone while the app was closed is dropped from the table.
        let fewer = ids.filter { $0 != "y-2027" && $0 != "dc-2027-03-03" }
        guard case let .refresh(trimmed, read2, dropped2) = ReliefDayTable.launchPlan(saved: saved, pageIds: fewer) else {
            return XCTFail("a saved table is read")
        }
        XCTAssertEqual(dropped2, ["dc-2027-03-03", "y-2027"])
        XCTAssertFalse(trimmed.contains(pageId: "y-2027"))
        XCTAssertEqual(read2.count, 2)
        // Nothing new: nothing is read.
        guard case let .refresh(_, read3, _) = ReliefDayTable.launchPlan(saved: saved, pageIds: pages.map(\.pageId) + pages.map(\.pageId)) else {
            return XCTFail("a saved table is read")
        }
        XCTAssertEqual(read3, [])
    }

    /// The saved table and its per-page changes give the table a full read gives: pages written, erased, arrived and
    /// removed while the app runs (`update`, `remove`), the table saved, then at the next launch a page added and one gone
    /// while the app was closed (only the new page is read). Every day then says what `DayContents` says for the pages of
    /// the current week form.
    func testThePerPageWayEqualsAFullRead() {
        var disk = pages
        var table = ReliefDayTable(reading: disk)
        func put(_ p: InkPage) {
            disk.removeAll { $0.pageId == p.pageId }
            disk.append(p)
            table.update(p)
        }
        // A line on the week's Friday column; the day card's margin erased; a band page arrives from the other device; a
        // photo pasted on the day page; the year page removed on the other device.
        put(page("w-2027-03-01", [stroke(4, cell: .grid, x: 64 + 2.5 * colW, y: 300), stroke(9, cell: .grid, x: 64 + 4.5 * colW, y: 300)]))
        var margin = disk.first { $0.pageId == "dc-2027-03-03" }!
        margin.remove(ids: margin.liveStrokeIds, at: 1_800_000_002_000)
        put(margin)
        put(page("da-2027-03-06", [stroke(10, cell: CellKey(raw: "band"))]))
        var dayPage = disk.first { $0.pageId == "d-2027-03-05" }!
        paste(&dayPage, 5, day: "2027-03-05")
        put(dayPage)
        disk.removeAll { $0.pageId == "y-2027" }
        table.remove(pageId: "y-2027")
        XCTAssertEqual(table, ReliefDayTable(reading: disk), "while the app runs")
        // Saved; while closed, an event card's margin is added and the month page is gone.
        let saved = table.encoded()
        disk.append(page("ec-" + String(repeating: "7e", count: 16), [stroke(11, cell: CellKey(raw: "note:2027-03-04"))]))
        disk.removeAll { $0.pageId == "m1-2027-03" }
        guard case let .refresh(loaded, read, dropped) = ReliefDayTable.launchPlan(saved: saved, pageIds: disk.map(\.pageId)) else {
            return XCTFail("a saved table is read")
        }
        XCTAssertEqual(read, ["ec-" + String(repeating: "7e", count: 16)])
        XCTAssertEqual(dropped, ["m1-2027-03"])
        var launched = loaded
        for id in read { launched.update(disk.first { $0.pageId == id }!) }
        XCTAssertEqual(launched, ReliefDayTable(reading: disk), "after the launch")
        // Every day of the fortnight: the table says what DayContents (with the pages of the current form) and the day card
        // say: one rule.
        let gathered = disk.map { p in
            InkGather.Page(pageId: p.pageId, strokes: p.liveStrokes.map { InkGather.Stroke(id: $0.id, cell: $0.cell, bounds: $0.paperBounds(cellOrigin: .zero)) })
        }
        for ws in [WeekStart.monday, .sunday] {
            let current = disk.filter { InkGather.isCurrentForm(pageId: $0.pageId, weekStart: ws) }
            for d in 0..<14 {
                let key = day(2027, 3, 1).adding(days: d)
                let contents = DayContents.make(day: key.description, events: [], pages: current)
                XCTAssertEqual(launched.day(key, weekStart: ws).inkPageIds, contents.inkPageIds, "\(key) \(ws)")
                XCTAssertEqual(launched.day(key, weekStart: ws).inkPageIds, InkGather.dayCard(key, pages: gathered, opener: .none, weekStart: ws).inkPageIds,
                               "\(key) \(ws)")
                XCTAssertEqual(launched.day(key, weekStart: ws).items, contents.photos + contents.pdfs + contents.labels, "\(key) \(ws)")
            }
        }
    }

    func testTheLaunchBuildsAgainOnlyWithoutATable() {
        let ids = ["y-2027", "m1-2027-03", "y-2027"]
        XCTAssertEqual(ReliefDayTable.launchPlan(saved: nil, pageIds: ids), .rebuild(read: ["m1-2027-03", "y-2027"]))
        XCTAssertEqual(ReliefDayTable.launchPlan(saved: Data("{\"v\":0,\"pages\":{}}".utf8), pageIds: ids), .rebuild(read: ["m1-2027-03", "y-2027"]),
                       "a table of another form")
        XCTAssertEqual(ReliefDayTable.launchPlan(saved: Data("broken".utf8), pageIds: ids), .rebuild(read: ["m1-2027-03", "y-2027"]))
        XCTAssertEqual(ReliefDayTable.formatVersion, 1)
    }
}
