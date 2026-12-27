@_spi(SpanLedger) import InkModel
import Layout
import PencilKit
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.11 P-7, §4 K-2, 0r-31, RF-20; role B): the former band's handwriting goes back to the band without a
// loss or a double: which lines are offered, the inverse of `BandMigration`'s x, the order (the band's page on disk first, the
// originals' tombstones after it, neither when the band's page cannot be written), and the pages where the row was closed.

final class BandRestoreTests: XCTestCase {
    private let monday = DayKey(year: 2026, month: 8, day: 10)
    private let week = "w-2026-08-10"
    private let ms = 1_800_000_000_000
    /// 2026-10-14 12:00 in Japan: the band was on the paper.
    static let inTheBand = 1_791_946_800_000

    private func stroke(_ id: String, cell: CellKey = .grid, x: CGFloat, y: CGFloat, t: Int = BandRestoreTests.inTheBand, dev: String? = "old") -> InkStroke {
        let points = (0..<4).map { i in
            InkPoint(x: x + CGFloat(i) * 6, y: y + CGFloat(i), dtMs: i * 8, sizeW: 3, sizeH: 3, opacity: 0.9, force: 0.4, azimuth: 0.2, altitude: 1.1)
        }
        return InkStroke(id: id, cell: cell, tool: .pen, color: "#2563eb", t: t, dev: dev, points: points)
    }

    private func page(_ id: String, _ strokes: [InkStroke]) -> InkPage {
        var page = InkPage.empty(pageId: id)
        for stroke in strokes { page.add(stroke) }
        page.updatedAt = 5
        return page
    }

    // MARK: The page

    func testTheBandsPageOfAGridPage() {
        XCTAssertEqual(BandRestore.bandPageId(of: week), "wa-2026-08-10")
        XCTAssertEqual(BandRestore.bandPageId(of: "w-2026-08-09"), "wa-2026-08-09", "a Sunday week keeps its first day (K-11)")
        XCTAssertEqual(BandRestore.bandPageId(of: "d-2026-08-12"), "da-2026-08-12")
        for other in ["m1-2026-08", "y-2026", "wa-2026-08-10", "da-2026-08-12", "w-", "w-x", ""] {
            XCTAssertNil(BandRestore.bandPageId(of: other), other)
        }
    }

    // MARK: Which lines

    func testTheOldBandsHeight() {
        XCTAssertEqual(BandRestore.oldBandHeight(week: true, laneCount: 0), 60)
        XCTAssertEqual(BandRestore.oldBandHeight(week: true, laneCount: 1), 60)
        XCTAssertEqual(BandRestore.oldBandHeight(week: true, laneCount: 3), 105)
        XCTAssertEqual(BandRestore.oldBandHeight(week: false, laneCount: 3), 102)
        XCTAssertEqual(BandRestore.oldBandHeight(week: true, laneCount: 100), 800)
        XCTAssertEqual(BandRestore.oldBandHeight(week: true, laneCount: -2), 60)
    }

    func testOnlyLinesWhollyInsideTheOldBandAreOffered() {
        let p = page(week, [
            stroke("in", x: 300, y: 20), stroke("over", x: 300, y: 56), stroke("below", x: 300, y: 400), stroke("above", x: 300, y: -1),
            stroke("memo", cell: .memo, x: 20, y: 20),
        ])
        XCTAssertEqual(BandRestore.candidates(in: p, laneCount: 0).map(\.id), ["in"])
        XCTAssertEqual(BandRestore.candidates(in: p, laneCount: 3).map(\.id), ["in", "over"], "a taller band")
        var erased = p
        erased.remove(ids: ["in"], at: ms)
        XCTAssertEqual(BandRestore.candidates(in: erased, laneCount: 0).map(\.id), [])
        XCTAssertEqual(BandRestore.candidates(in: page("m1-2026-08", [stroke("a", x: 100, y: 10)]), laneCount: 0), [], "a month has no band")
        XCTAssertEqual(BandRestore.candidates(in: page("w-2026-08-10", []), laneCount: 2), [])
    }

    private func jst(_ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) throws -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute)))
        return Int((date.timeIntervalSince1970 * 1000).rounded())
    }

    /// Only the lines of the days when the band lay on the paper (2026-10-12 up to 2026-10-16): what everyone wrote near 0:00 since
    /// 1.0 (2026-10-30) is the grid's.
    func testOnlyTheLinesOfTheBandsDaysAreOffered() throws {
        XCTAssertEqual(BandRestore.bandDays, try jst(10, 12)..<(try jst(10, 16)))
        let times: [(String, Int, Bool)] = [
            ("firstDay", try jst(10, 12), true), ("noon", try jst(10, 14, 12), true), ("lastMinute", try jst(10, 15, 23, 59), true),
            ("before", try jst(10, 12) - 1, false), ("left", try jst(10, 16), false), ("public", try jst(10, 30, 9), false),
            ("now", try jst(12, 23, 9), false),
        ]
        for (name, t, offered) in times {
            for id in [week, "d-2026-10-14"] {
                let p = page(id, [stroke(name, x: 300, y: 10, t: t)])
                XCTAssertEqual(BandRestore.candidates(in: p, laneCount: 0).map(\.id), offered ? [name] : [], "\(name) \(id)")
            }
        }
        XCTAssertEqual(try jst(10, 14, 12), Self.inTheBand)
    }

    /// A line without a time or with a wrong one, and a line of the web version (it never had a band on the paper), is not offered; it
    /// stays on the page as it was, and asking to put it back by its name changes nothing.
    func testALineWhoseTimeCannotBeReadIsLeftAlone() throws {
        for (name, line) in [
            ("no time", stroke("x", x: 300, y: 10, t: 0)),
            ("a negative time", stroke("x", x: 300, y: 10, t: -5)),
            ("a clock years behind", stroke("x", x: 300, y: 10, t: 946_684_800_000)),
            ("a clock years ahead", stroke("x", x: 300, y: 10, t: 4_102_444_800_000)),
            ("the web's", stroke("x", x: 300, y: 10, dev: "web")),
        ] {
            let p = page(week, [line])
            XCTAssertEqual(BandRestore.candidates(in: p, laneCount: 3), [], name)
            let asked = run(p, ids: ["x"])
            XCTAssertEqual(asked.outcome, .nothing, name)
            XCTAssertEqual(asked.log, [], "\(name): nothing written, nothing erased")
            XCTAssertEqual(p.liveStrokeIds, ["x"], name)
        }
        XCTAssertEqual(BandRestore.candidates(in: page(week, [stroke("x", x: 300, y: 10, dev: nil)]), laneCount: 0).map(\.id), ["x"],
                       "a line that does not name its device is told by its time")
        // A time that JSON cannot give reads as 0 (`InkStroke`): not offered either.
        let whole = try JSONEncoder().encode(page(week, [stroke("x", x: 300, y: 10)]))
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: whole) as? [String: Any])
        XCTAssertEqual(BandRestore.candidates(in: try JSONDecoder().decode(InkPage.self, from: whole), laneCount: 0).map(\.id), ["x"])
        for broken in [nil, "soon", NSNull()] as [Any?] {
            json["strokes"] = Self.replacingTime(json["strokes"], with: broken)
            let read = try JSONDecoder().decode(InkPage.self, from: try JSONSerialization.data(withJSONObject: json))
            XCTAssertEqual(read.liveStrokeIds, ["x"], "the line is read all the same")
            XCTAssertEqual(BandRestore.candidates(in: read, laneCount: 0), [])
        }
    }

    /// Every `t` of the page's strokes replaced (taken away for nil), whether the file keeps them in a list or by id.
    private static func replacingTime(_ strokes: Any?, with t: Any?) -> Any {
        func one(_ stroke: Any) -> Any {
            guard var dict = stroke as? [String: Any] else { return stroke }
            dict["t"] = t
            return dict
        }
        if let list = strokes as? [Any] { return list.map(one) }
        return (strokes as? [String: Any] ?? [:]).mapValues(one)
    }

    /// The samples of the photos hold no such line, so the row is on none of them but those that ask for it
    /// (`--screenshot-band-restore`): there the lines at 0:00 are offered, and nothing of the page but its lines' time is changed.
    func testTheSamplesOfThePhotosOfferNothing() {
        let focus = DayKey(year: 2026, month: 11, day: 11)
        for kind in [PageKind.week, .day] {
            for start in [WeekStart.monday, .sunday] {
                for memo in [true, false] {
                    let samples = [ScreenshotMode.demoPage(kind: kind, focus: focus, grown: memo, empty: false, tallYear: false, weekStart: start, storeInk: false, weekMemo: memo),
                                   ScreenshotMode.storeInkPage(kind: kind, focus: focus, weekStart: start, memo: memo)]
                    for sample in samples {
                        XCTAssertFalse(sample.liveStrokes.isEmpty)
                        XCTAssertEqual(BandRestore.candidates(in: sample, laneCount: 40), [], "\(sample.pageId)")
                    }
                }
                let asked = ScreenshotMode.demoPage(kind: kind, focus: focus, weekStart: start, bandRestore: true)
                XCTAssertEqual(BandRestore.candidates(in: asked, laneCount: 0).map(\.id), [kind == .week ? "demo-stroke-week-wave" : "demo-stroke-day-circle"])
                var plain = ScreenshotMode.demoPage(kind: kind, focus: focus, weekStart: start)
                for id in plain.strokes.keys { plain.strokes[id]?.t = BandRestore.bandDays.lowerBound }
                XCTAssertEqual(asked, plain)
            }
        }
    }

    // MARK: Where they go

    /// The inverse of `BandMigration`, point by point: the former band's lines come back to the columns they were written in.
    func testTheCopiesAreWhereTheLinesWereInTheOldBand() throws {
        for column in 0..<7 {
            let day = monday.adding(days: column)
            let written = stroke("old", cell: CellKey(raw: "allday:\(day.description)"), x: 30, y: 14)
            let grid = BandMigration.migrate(page(week, [written]))
            XCTAssertEqual(grid.liveStrokes.first?.cell, .grid)
            let lines = BandRestore.candidates(in: grid, laneCount: 0)
            XCTAssertEqual(lines.map(\.id), ["old"])
            let copy = try XCTUnwrap(BandRestore.copies(of: lines, gridPageId: week, at: ms).first)
            XCTAssertEqual(copy.cell, CardPageKey.bandCell(day))
            XCTAssertEqual(copy.id, "band-old", "made from its original's")
            XCTAssertEqual(copy.t, ms)
            XCTAssertEqual(copy.tool, written.tool)
            XCTAssertEqual(copy.color, written.color)
            XCTAssertEqual(copy.points.count, written.points.count)
            for (a, b) in zip(copy.points, written.points) {
                XCTAssertEqual(a.x, b.x, accuracy: 1e-6)
                XCTAssertEqual(a.y, b.y, accuracy: 1e-9)
                XCTAssertEqual(a.sizeW, b.sizeW)
                XCTAssertEqual(a.opacity, b.opacity)
                XCTAssertEqual(a.force, b.force)
            }
        }
    }

    /// The day's old band began at the paper's left edge; the new one's cell begins at the column's (K-4), so the line stays put.
    func testTheDaysLineStaysWhereItIsOnThePaper() throws {
        let written = stroke("old", cell: CellKey(raw: "allday"), x: 200, y: 14)
        let grid = BandMigration.migrate(page("d-2026-08-12", [written]))
        let copy = try XCTUnwrap(BandRestore.copies(of: BandRestore.candidates(in: grid, laneCount: 0), gridPageId: grid.pageId, at: ms).first)
        XCTAssertEqual(copy.cell, CardPageKey.bandDayCell)
        let origin = try XCTUnwrap(BandInkLayout.origin(of: copy.cell, band: .empty(kind: .day, days: [DayKey(year: 2026, month: 8, day: 12)])))
        XCTAssertEqual(try XCTUnwrap(copy.points.first).x + origin.x, 200, accuracy: 1e-6)
        XCTAssertEqual(try XCTUnwrap(copy.points.first).y, 14, accuracy: 1e-9)
    }

    /// Which line lies over which stays: the copies' times keep the order, and no two are the same.
    func testTheCopiesKeepTheirOrder() {
        let lines = BandRestore.candidates(in: page(week, [stroke("b", x: 300, y: 10, t: Self.inTheBand + 20), stroke("a", x: 300, y: 10, t: Self.inTheBand + 10),
                                                             stroke("c", x: 300, y: 10, t: Self.inTheBand + 20)]),
                                           laneCount: 0)
        XCTAssertEqual(lines.map(\.id), ["a", "b", "c"])
        XCTAssertEqual(BandRestore.copies(of: lines, gridPageId: week, at: ms).map(\.t), [ms, ms + 1, ms + 2])
    }

    // MARK: The order (K-2, RF-20)

    private func run(_ p: InkPage, ids chosen: Set<String>, save: Bool = true, erase: Bool = true) -> (outcome: BandRestore.Outcome, log: [String]) {
        var log: [String] = []
        let outcome = BandRestore.restore(ids: chosen, in: p, laneCount: 0, at: ms, bandSave: { strokes, id in
            log.append("save \(id) \(strokes.map(\.id).joined(separator: ","))")
            return save
        }, eraseOriginals: { ids in
            log.append("erase \(ids.joined(separator: ","))")
            return erase
        })
        return (outcome, log)
    }

    func testTheOriginalsGoOnlyAfterTheBandIsSaved() {
        let p = page(week, [stroke("a", x: 300, y: 10, t: Self.inTheBand + 1), stroke("b", x: 500, y: 12, t: Self.inTheBand + 2), stroke("far", x: 300, y: 900)])
        let done = run(p, ids: ["a", "b"])
        XCTAssertEqual(done.log, ["save wa-2026-08-10 band-a,band-b", "erase a,b"])
        XCTAssertEqual(done.outcome, .restored(2))
        let failed = run(p, ids: ["a", "b"], save: false)
        XCTAssertEqual(failed.log, ["save wa-2026-08-10 band-a,band-b"], "no tombstone when the band's page was not written (RF-20)")
        XCTAssertEqual(failed.outcome, .failed)
        let stuck = run(p, ids: ["a", "b"], erase: false)
        XCTAssertEqual(stuck.log, ["save wa-2026-08-10 band-a,band-b", "erase a,b"], "the copies stay: the next try makes the same ones")
        XCTAssertEqual(stuck.outcome, .failed)
    }

    /// A copy's id: the same on every device and at every try, one that a page can hold (128 bytes), and the next one where the copy was
    /// erased already.
    func testTheCopysIdIsMadeFromItsOriginals() {
        XCTAssertEqual(BandRestore.copyId(of: "a"), "band-a")
        XCTAssertEqual(BandRestore.copyId(of: "a", isErased: { $0 == "band-a" }), "band2-a")
        XCTAssertEqual(BandRestore.copyId(of: "a", isErased: { ["band-a", "band2-a"].contains($0) }), "band3-a")
        let uuid = InkStroke.newId()
        XCTAssertEqual(BandRestore.copyId(of: uuid), "band-" + uuid)
        for length in [100, 101, InkStroke.maxIdLength] {
            let long = String(repeating: "x", count: length), other = String(repeating: "x", count: length - 1) + "y"
            XCTAssertTrue(InkStroke.isValidId(long))
            let copy = BandRestore.copyId(of: long)
            XCTAssertTrue(InkStroke.isValidId(copy), "\(length)")
            XCTAssertEqual(copy, BandRestore.copyId(of: long))
            XCTAssertNotEqual(copy, BandRestore.copyId(of: other))
        }
    }

    /// Only what the person was shown, and only while it is still there.
    func testOnlyTheShownLinesGo() {
        let p = page(week, [stroke("a", x: 300, y: 10), stroke("new", x: 500, y: 12)])
        XCTAssertEqual(run(p, ids: ["a", "gone"]).log, ["save wa-2026-08-10 band-a", "erase a"])
        let none = run(p, ids: ["gone"])
        XCTAssertEqual(none.log, [])
        XCTAssertEqual(none.outcome, .nothing)
        XCTAssertEqual(run(p, ids: []).outcome, .nothing)
    }

    // MARK: The closed rows

    func testAClosedRowStaysClosedOnItsPageAlone() throws {
        let suite = "BandRestoreTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(BandRestore.dismissedKey, "relief.bandRestore.dismissed")
        XCTAssertFalse(BandRestore.isDismissed(week, defaults))
        BandRestore.dismiss(week, defaults)
        BandRestore.dismiss(week, defaults)
        XCTAssertTrue(BandRestore.isDismissed(week, defaults))
        XCTAssertFalse(BandRestore.isDismissed("w-2026-08-17", defaults))
        XCTAssertEqual(defaults.stringArray(forKey: BandRestore.dismissedKey), [week])
        BandRestore.showAgain(week, defaults)
        XCTAssertFalse(BandRestore.isDismissed(week, defaults))
        for i in 0..<(BandRestore.dismissedLimit + 5) { BandRestore.dismiss("w-\(i)", defaults) }
        XCTAssertEqual(defaults.stringArray(forKey: BandRestore.dismissedKey)?.count, BandRestore.dismissedLimit)
        XCTAssertTrue(BandRestore.isDismissed("w-\(BandRestore.dismissedLimit + 4)", defaults), "the newest stay")
    }
}

/// The same through `ScreenPaths` and the store: what is on disk and what the engine sends, on the window and on the one page.
@MainActor
final class BandRestorePathsTests: XCTestCase {
    private var bed: SessionTestBed!
    private var savedDefaults: UserDefaults!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var setting = true
    private var paths: ScreenPaths!
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let w1116 = "w-2026-11-16"
    private let wa1116 = "wa-2026-11-16"

    override func setUp() async throws {
        bed = try SessionTestBed("BandRestorePathsTests")
        suiteName = "BandRestorePathsTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        setting = true
        let sleeper = bed.sessionSleeper
        paths = ScreenPaths(sync: bed.engine,
                            onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? BandBed.now }),
                            screenshot: false, shot: nil, settingOn: { [weak self] in self?.setting ?? true }, defaults: scratch,
                            sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? BandBed.now })
        paths.band.isOn = { true }
    }

    override func tearDown() async throws {
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        paths = nil
        bed?.tearDown()
        bed = nil
    }

    private func old(_ id: String, column: CGFloat, y: CGFloat = 20, cell: CellKey = .grid) -> InkStroke {
        BandBed.stroke(id, cell: cell, x: PaperSpec.weekGutter + (column + 0.3) * PaperSpec.weekColumnWidth, y: y, t: BandRestoreTests.inTheBand)
    }

    /// The week's page on disk: two lines of the former band and one of the grid.
    private func store() throws {
        var page = InkPage.empty(pageId: w1116)
        for stroke in [old("one", column: 1), old("two", column: 4, y: 30), old("grid", column: 2, y: 700)] { page.add(stroke) }
        page.updatedAt = 7
        try bed.store.save(page)
    }

    private func open(joined: Bool) async throws {
        setting = joined
        let ipad = ScreenPaths.Device(deviceClass: .iPad11, orientation: .portrait)
        let opening = ScreenPaths.Opening(kind: .week, focus: nov16, weekStart: .monday, device: ipad, paperArea: nil,
                                          context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo))
        XCTAssertEqual(paths.open(opening), joined ? .joined : .onePage)
        if joined { await (try XCTUnwrap(paths.span)).prefetch() }
    }

    private func live(_ id: String) -> [String] { bed.store.load(id).liveStrokeIds.sorted() }

    private func restore(_ ids: Set<String> = ["one", "two"]) -> BandRestore.Outcome {
        paths.restoreBand(ids: ids, gridPageId: w1116, laneCount: 0)
    }

    private func check(joined: Bool) async throws {
        try store()
        try await open(joined: joined)
        XCTAssertEqual(restore(), .restored(2))
        XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
        XCTAssertEqual(live(w1116), ["grid"], "gone from the grid, the grid's own line stays")
        let grid = bed.store.load(w1116)
        XCTAssertNotNil(grid.deleted["one"], "a tombstone, so the other device's copy goes too")
        XCTAssertGreaterThan(grid.updatedAt, 7)
        let band = bed.store.load(wa1116)
        XCTAssertEqual(Set(band.liveStrokes.map(\.cell.raw)), ["band:2026-11-17", "band:2026-11-20"])
        XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeIds.sorted(), ["band-one", "band-two"], "and on the screen")
        XCTAssertEqual(paths.itemPage(w1116)?.liveStrokeIds, ["grid"])
        XCTAssertEqual(restore(), .nothing, "again: nothing is copied twice")
        XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
        // Everything of now is written: opening it again shows the same.
        try await open(joined: joined)
        XCTAssertEqual(live(w1116), ["grid"])
        XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
    }

    func testTheLinesMoveOnTheWindow() async throws { try await check(joined: true) }

    func testTheLinesMoveOnTheOnePage() async throws { try await check(joined: false) }

    /// The row takes the paper to 0:00: on the window a rect made for that window (another window does not take it), on the one page
    /// one of no width at the middle of what shows.
    func testTheRowsPlaceIsMadeForItsWindow() async throws {
        try store()
        try await open(joined: true)
        let span = try XCTUnwrap(paths.span)
        XCTAssertNil(paths.revealWindowId)
        let rect = paths.bandTopRect(midX: 400)
        XCTAssertTrue(rect.minX.isNaN, "y alone (`InkCanvasView.nowLineRevealRect`)")
        XCTAssertEqual([rect.minY, rect.height], [0, 1])
        XCTAssertEqual(paths.revealWindowId, span.id)
        XCTAssertNotNil(paths.revealRect(rect, for: span))
        try await open(joined: false)
        XCTAssertEqual(paths.bandTopRect(midX: 400), CGRect(x: 400, y: 0, width: 0, height: 60))
        XCTAssertNil(paths.revealOnWindow(rect))
    }

    /// RF-20: the band's page cannot be written — nothing changed anywhere, and it works later.
    func testNothingChangesWhenTheBandCannotBeSaved() async throws {
        for joined in [true, false] {
            try store()
            try await open(joined: joined)
            try bed.failSaves(of: wa1116)
            XCTAssertEqual(restore(), .failed)
            XCTAssertEqual(live(w1116), ["grid", "one", "two"], "no tombstone")
            XCTAssertEqual(paths.itemPage(w1116)?.liveStrokeIds.sorted(), ["grid", "one", "two"])
            XCTAssertEqual(paths.band.page(wa1116)?.liveStrokeCount, 0, "no copy left behind")
            XCTAssertEqual(paths.band.dirtyPageIds, [])
            bed.allowSaves(of: wa1116)
            XCTAssertEqual(live(wa1116), [])
            XCTAssertEqual(restore(), .restored(2))
            XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
            try bed.store.remove(wa1116)
            paths.band.eraseAll()
        }
    }

    /// The grid's page cannot be written after the band's was: its tombstones stay to be written, and the next save writes them.
    func testTheTombstonesWaitForTheGridsNextSave() async throws {
        for joined in [true, false] {
            try store()
            try await open(joined: joined)
            try bed.failSaves(of: w1116)
            XCTAssertEqual(restore(), .restored(2))
            XCTAssertEqual(paths.itemPage(w1116)?.liveStrokeIds, ["grid"])
            bed.allowSaves(of: w1116)
            paths.saveCurrent()
            XCTAssertEqual(live(w1116), ["grid"])
            XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
            try bed.store.remove(wa1116)
            paths.band.eraseAll()
        }
    }

    /// The budget of the band's page (K-9) refuses them all, never a part.
    func testAFullBandTakesNone() async throws {
        try store()
        var full = InkPage.empty(pageId: wa1116)
        for i in 0..<(StrokeBudget.refuseAt - 1) {
            full.unknownStrokes["x\(i)"] = .object(["id": .string("x\(i)"), "tool": .string("later")])
        }
        try bed.store.save(full)
        try await open(joined: true)
        XCTAssertEqual(restore(), .failed)
        XCTAssertEqual(live(w1116), ["grid", "one", "two"])
        XCTAssertEqual(live(wa1116), [])
    }

    /// A page of nobody (the account's answer is waited for, the app has the feature off) takes nothing.
    func testNothingMovesWhileTheBandIsOff() async throws {
        try store()
        try await open(joined: true)
        paths.band.isOn = { false }
        XCTAssertEqual(restore(), .failed)
        XCTAssertEqual(live(w1116), ["grid", "one", "two"])
    }

    /// Another device pressed 「戻す」 on the same lines before either heard of the other: its pages come, and each line is there once.
    func testTwoDevicesPutTheSameLinesBackOnce() async throws {
        for joined in [true, false] {
            try store()
            try await open(joined: joined)
            let grid = bed.store.load(w1116)
            XCTAssertEqual(restore(), .restored(2))
            // The other device's copies, as it made them from the same page a minute later, and its tombstones.
            var band = InkPage.empty(pageId: wa1116), other = grid
            for copy in BandRestore.copies(of: BandRestore.candidates(in: grid, laneCount: 0), gridPageId: w1116, at: InkLedger.wallClockMs() + 60_000) { band.add(copy) }
            other.remove(ids: ["one", "two"], at: InkLedger.wallClockMs() + 60_000)
            XCTAssertEqual(band.liveStrokeCount, 2)
            _ = try await bed.engine.importPages([band, other], progress: { _, _ in })
            XCTAssertEqual(live(wa1116), ["band-one", "band-two"], "joined \(joined)")
            XCTAssertEqual(live(w1116), ["grid"])
            try bed.store.remove(wa1116)
            try bed.store.remove(w1116)
            paths.band.eraseAll()
        }
    }

    /// The app ended after the band's page was written and before the grid's was: the row offers the lines again, and putting them back
    /// again makes no second copy.
    func testTheAppEndsBetweenTheTwoWrites() async throws {
        try store()
        try await open(joined: true)
        try bed.failSaves(of: w1116)
        XCTAssertEqual(restore(), .restored(2))
        bed.allowSaves(of: w1116) // it ended here: the grid's page was never written
        XCTAssertEqual(live(w1116), ["grid", "one", "two"])
        XCTAssertEqual(live(wa1116), ["band-one", "band-two"])
        let sleeper = bed.sessionSleeper
        let first = paths
        paths = ScreenPaths(sync: bed.engine,
                            onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? BandBed.now }),
                            screenshot: false, shot: nil, settingOn: { false }, defaults: scratch,
                            sleep: { await sleeper.sleep($0) }, clock: { [weak bed] in bed?.now ?? BandBed.now })
        paths.band.isOn = { true }
        try await open(joined: false)
        XCTAssertNotNil(first)
        XCTAssertEqual(BandRestore.candidates(in: try XCTUnwrap(paths.bandGridPage), laneCount: 0).map(\.id).sorted(), ["one", "two"])
        XCTAssertEqual(restore(), .restored(2))
        XCTAssertEqual(live(wa1116), ["band-one", "band-two"], "each once")
        XCTAssertEqual(live(w1116), ["grid"])
    }

    /// A copy that was erased in the band while its original stayed on the grid (as above) does not keep the line from going back.
    func testALineWhoseCopyWasErasedGoesBackAllTheSame() async throws {
        try store()
        var band = InkPage.empty(pageId: wa1116)
        band.remove(ids: ["band-one"], at: 9)
        try bed.store.save(band)
        try await open(joined: true)
        XCTAssertEqual(restore(), .restored(2))
        XCTAssertEqual(live(wa1116), ["band-two", "band2-one"])
        XCTAssertEqual(live(w1116), ["grid"])
    }

    /// A page that is not on the screen is not touched.
    func testAnotherPageIsNotTouched() async throws {
        try store()
        try await open(joined: false)
        XCTAssertEqual(paths.restoreBand(ids: ["one"], gridPageId: "w-2026-11-09", laneCount: 0), .nothing)
        XCTAssertEqual(live(w1116), ["grid", "one", "two"])
    }
}

/// The row's book: it looks for the lines once for each state of the page, and the settings' entry opens a closed row again.
@MainActor
final class BandRestoreBookTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite = ""

    override func setUp() async throws {
        suite = "BandRestoreBookTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() async throws { defaults.removePersistentDomain(forName: suite) }

    private func page(_ ids: [String], updatedAt: Int = 5) -> InkPage {
        var page = InkPage.empty(pageId: "w-2026-11-16")
        for id in ids { page.add(BandBed.stroke(id, cell: .grid, x: 300, y: 20, t: BandRestoreTests.inTheBand)) }
        page.updatedAt = updatedAt
        return page
    }

    /// The question hangs under a row of 32 pt: its words (the other device's warning among them) are whole however little room it is told.
    func testTheQuestionIsNeverCut() {
        let strokes = [BandBed.stroke("x", cell: .grid, x: 300, y: 20)]
        for width in [320, 420] as [CGFloat] {
            let host = UIHostingController(rootView: BandRestoreQuestion(strokes: strokes, onRestore: {}, onCancel: {}))
            let whole = host.sizeThatFits(in: CGSize(width: width, height: 2_000)).height
            XCTAssertGreaterThan(whole, 100)
            XCTAssertEqual(host.sizeThatFits(in: CGSize(width: width, height: 16)).height, whole, accuracy: 0.5)
        }
        // At the largest text size both answers are still above an iPhone's tools (about 400 pt under the row).
        let large = UIHostingController(rootView: BandRestoreQuestion(strokes: strokes, onRestore: {}, onCancel: {}).dynamicTypeSize(.accessibility5))
        let height = large.sizeThatFits(in: CGSize(width: 386, height: 2_000)).height
        XCTAssertLessThan(height, 400)
        XCTAssertGreaterThan(height, 250, "larger than usual")
    }

    /// The row and its question are paper: in Dark Mode the lines' dark ink is read on the same light ground as in the light one; with the
    /// relief on the row's ground ends where the paper ends and the desk lies beside it (§6.5, what to look at, 7).
    func testTheRowAndItsQuestionArePaperInDarkModeToo() throws {
        func picture<V: View>(_ view: V, dark: Bool) throws -> (width: Int, height: Int, pixels: [UInt8]) {
            let renderer = ImageRenderer(content: view.environment(\.colorScheme, dark ? .dark : .light))
            let cg = try XCTUnwrap(renderer.cgImage)
            var bytes = [UInt8](repeating: 0, count: cg.width * cg.height * 4)
            CGContext(data: &bytes, width: cg.width, height: cg.height, bitsPerComponent: 8, bytesPerRow: cg.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)?.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
            return (cg.width, cg.height, bytes)
        }
        let question = BandRestoreQuestion(strokes: [BandBed.stroke("x", cell: .grid, x: 300, y: 20)], onRestore: {}, onCancel: {}).frame(width: 380)
        let light = try picture(question, dark: false), dark = try picture(question, dark: true)
        XCTAssertEqual(light.pixels, dark.pixels, "the same panel in both")
        let ground = (dark.height / 2 * dark.width + 6) * 4
        XCTAssertEqual(Array(dark.pixels[ground..<ground + 3]), [0xff, 0xfe, 0xfc], "the slabs' paper")

        // The paper's 300 pt in the middle of 500: the desk at both sides under the slip's level, with the relief off the paper everywhere.
        func row(relief: Bool, dark: Bool) throws -> (left: String, paper: String, right: String) {
            let viewport = PaperViewport(offsetX: -100, zoom: 0.5, width: 500)
            let row = BandRestoreRow(strokes: [], asking: .constant(false), onOpen: {}, onClose: {}, onRestore: {},
                                     ground: BandRestoreGround(relief: relief, paperWidth: 600, viewport: viewport)).frame(width: 500)
            let p = try picture(row, dark: dark)
            XCTAssertEqual(p.height, Int(BandRestoreRow.height))
            func at(_ x: Int, _ y: Int) -> String {
                let i = (y * p.width + x) * 4
                return String(format: "#%02x%02x%02x", p.pixels[i], p.pixels[i + 1], p.pixels[i + 2])
            }
            return (at(2, 16), at(395, 0), at(490, 16))
        }
        let on = try row(relief: true, dark: true)
        XCTAssertEqual(on.left, ReliefPalette.deskDark)
        XCTAssertEqual(on.right, ReliefPalette.deskDark)
        XCTAssertEqual(on.paper, ReliefPalette.paper)
        XCTAssertEqual(try row(relief: true, dark: false).right, ReliefPalette.deskLight)
        // At the largest text size the slip is still inside its 32 pt: above and below it there is only the row's ground.
        let large = try picture(BandRestoreRow(strokes: [], asking: .constant(false), onOpen: {}, onClose: {}, onRestore: {},
                                               ground: BandRestoreGround(relief: false)).frame(width: 380).padding(.vertical, 20)
            .dynamicTypeSize(.accessibility5), dark: false)
        XCTAssertEqual(large.height, Int(BandRestoreRow.height) + 40)
        for y in [Int](4..<16) + [Int](58..<70) {
            XCTAssertTrue(large.pixels[(y * large.width) * 4..<((y + 1) * large.width) * 4].allSatisfy { $0 == 0 }, "\(y): beside the row")
        }
        let off = try row(relief: false, dark: true)
        XCTAssertEqual(off.left, off.right)
        XCTAssertEqual(off.right, off.paper)
    }

    func testTheLinesAreLookedForOnceForEachState() {
        let book = BandRestoreBook(defaults: defaults)
        let p = page(["a", "b"])
        for _ in 0..<5 { XCTAssertEqual(book.offered(on: p, laneCount: 0).map(\.id), ["a", "b"]) }
        XCTAssertEqual(book.searches, 1, "asked at every scroll, looked for once")
        XCTAssertEqual(book.offered(on: page(["a"], updatedAt: 6), laneCount: 0).map(\.id), ["a"])
        XCTAssertEqual(book.offered(on: p, laneCount: 0).map(\.id), ["a", "b"])
        XCTAssertEqual(book.offered(on: p, laneCount: 5).count, 2)
        XCTAssertEqual(book.searches, 4)
        XCTAssertEqual(book.offered(on: nil, laneCount: 0), [])
    }

    func testTheRowClosesAndTheSettingsOpenItAgain() {
        let book = BandRestoreBook(defaults: defaults)
        let p = page(["a"])
        book.asking = true
        book.close(p.pageId)
        XCTAssertFalse(book.asking)
        XCTAssertEqual(book.offered(on: p, laneCount: 0), [])
        XCTAssertEqual(BandRestoreBook(defaults: defaults).offered(on: p, laneCount: 0), [], "after a launch too")
        XCTAssertTrue(book.has(on: p, laneCount: 0), "the settings' row is there for a closed page")
        XCTAssertFalse(book.has(on: page([]), laneCount: 0))
        XCTAssertFalse(book.has(on: nil, laneCount: 0))
        XCTAssertTrue(book.ask(on: p, laneCount: 0))
        XCTAssertTrue(book.asking)
        XCTAssertEqual(book.offered(on: p, laneCount: 0).map(\.id), ["a"])
        XCTAssertEqual(BandRestoreBook(defaults: defaults).offered(on: p, laneCount: 0).map(\.id), ["a"])
        book.asking = false
        XCTAssertFalse(book.ask(on: page([]), laneCount: 0))
        XCTAssertFalse(book.asking)
        XCTAssertFalse(book.ask(on: nil, laneCount: 0))
    }
}
