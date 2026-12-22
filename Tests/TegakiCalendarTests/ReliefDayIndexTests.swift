import XCTest
import Foundation
import CoreGraphics
import InkModel
import Layout
@testable import TegakiCalendar

/// 1.8 (docs/R1_8_CONTRACT.md §2 row D, §3.12 「ほかのページの日の表」, §5.4, RF-45; L288 2; L293 5): `ReliefDayIndex`, the
/// `Caches` side of the Kit's `ReliefDayTable` — the rebuild without a table, the launch with a saved table that decodes
/// no page but the new and changed ones (the reads are counted), the page newer than the table's written time, the old
/// form, one page replaced and removed while the app runs, the week form, the open page's unsaved lines, and no other
/// page's handwriting before the table is built.
@MainActor
final class ReliefDayIndexTests: XCTestCase {
    private var folder: URL!

    override func setUp() {
        super.setUp()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("ReliefDayIndexTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() {
        if let folder { try? FileManager.default.removeItem(at: folder) }
        super.tearDown()
    }

    private var file: URL { folder.appendingPathComponent("relief-days.json") }

    nonisolated static func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d) }

    nonisolated static func stroke(_ n: Int, cell: CellKey, x: CGFloat = 20, y: CGFloat = 20) -> InkStroke {
        let points = (0..<3).map { InkPoint(x: x + CGFloat($0) * 2 - 2, y: y, dtMs: $0 * 16, sizeW: 2, sizeH: 2, opacity: 1, force: 0.5, azimuth: 0, altitude: 1.5) }
        return InkStroke(id: String(format: "0f0e0d0c-0b0a-4000-9000-%012x", n), cell: cell, tool: .pen, color: "#1f2937",
                         t: 1_800_000_000_000, dev: "tests", points: points)
    }

    nonisolated static func page(_ id: String, _ strokes: [InkStroke], at time: Int = 1_800_000_000_000) -> InkPage {
        var p = InkPage.empty(pageId: id)
        for s in strokes { p.add(s, at: time) }
        return p
    }

    nonisolated static func paste(_ page: inout InkPage, _ n: Int, cell: String = "grid", day: String?, kind: PaperItemKind = .photo) {
        let id = String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n)
        let item = PaperItem(id: id, kind: kind, cell: cell, rect: CGRect(x: 10, y: 10, width: 100, height: 80), t: 1_800_000_000_000 + Int64(n),
                             day: day, img: String(repeating: "ab", count: 32))
        page = PaperItemEdit.add(item.jsonValue, id: id, to: page, now: item.t)
    }

    nonisolated private static let colW = PaperSpec.weekColumnWidth

    /// Pages of March 2027 (3/3 is a Wednesday; the Monday week starts 3/1, the Sunday week 2/28).
    nonisolated static var pages: [InkPage] {
        var month = page("m1-2027-03", [stroke(1, cell: .day(day(2027, 3, 3)))])
        paste(&month, 1, cell: "2027-03-03", day: "2027-03-03")
        return [
            month,
            page("y-2027", [stroke(3, cell: .yearDay(month: 3, day: 3))]),
            page("w-2027-03-01", [stroke(4, cell: .grid, x: 64 + 2.5 * colW, y: 300)]),
            page("w-2027-02-28", [stroke(5, cell: .grid, x: 64 + 3.5 * colW, y: 300)]),
            page("wa-2027-03-01", [stroke(6, cell: CellKey(raw: "band:2027-03-03"))]),
            page("dc-2027-03-03", [stroke(7, cell: CellKey(raw: "note"))]),
            page("d-2027-03-05", []),
        ]
    }

    private func index(_ source: CountingPages, clock: Int = 1_900_000_000_000) -> ReliefDayIndex {
        ReliefDayIndex(fileURL: file, source: source, clock: { clock })
    }

    // MARK: - Launch

    func testWithoutATableEveryPageIsReadAndTheTableIsBuilt() async {
        let source = CountingPages(Self.pages)
        let index = index(source)
        XCTAssertFalse(index.isBuilt)
        await index.start()
        XCTAssertTrue(index.isBuilt)
        XCTAssertEqual(index.lastLaunch?.rebuilt, true)
        XCTAssertEqual(index.lastLaunch?.decoded.count, Self.pages.count, "every page is decoded once")
        XCTAssertEqual(source.reads, Self.pages.count, "each file is read once")
        XCTAssertEqual(index.table, ReliefDayTable(reading: Self.pages), "the Kit's table of the pages")
    }

    func testWithASavedTableLaunchDecodesNoPage() async {
        let source = CountingPages(Self.pages)
        let first = index(source)
        await first.start()
        first.writeNow()
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))

        source.reads = 0
        let second = index(source)
        await second.start()
        XCTAssertEqual(second.lastLaunch?.rebuilt, false, "the saved table is read, not built again (RF-45)")
        XCTAssertEqual(second.lastLaunch?.decoded, [], "no page is decoded")
        XCTAssertEqual(second.lastLaunch?.filesRead, 0)
        XCTAssertEqual(source.reads, 0, "no page file is opened: the pages are only listed")
        XCTAssertEqual(second.table, first.table)
        XCTAssertTrue(second.isBuilt)
    }

    /// The changed page of these tests: y-2027 with one more line, saved later.
    private static let changedYear = page("y-2027", [stroke(3, cell: .yearDay(month: 3, day: 3)), stroke(30, cell: .yearDay(month: 3, day: 9))],
                                          at: 1_900_000_500_000)

    func testOnlyTheNewTheChangedAndTheGonePagesAreOpened() async {
        let source = CountingPages(Self.pages)
        let first = index(source)
        await first.start()
        first.writeNow()
        // The year page is saved, the app ends before the table is written (the journal holds it).
        first.pageSaved(Self.changedYear)
        XCTAssertEqual(first.journal, ["y-2027": Self.changedYear.updatedAt])

        var pages = Self.pages.filter { $0.pageId != "d-2027-03-05" }
        pages[pages.firstIndex { $0.pageId == "y-2027" }!] = Self.changedYear
        pages.append(Self.page("d-2027-03-09", [Self.stroke(40, cell: .grid)]))
        let later = CountingPages(pages)
        let second = index(later)
        await second.start()
        XCTAssertEqual(second.lastLaunch?.rebuilt, false)
        XCTAssertEqual(second.lastLaunch?.decoded, ["d-2027-03-09", "y-2027"], "the new page and the journal's changed one only")
        XCTAssertEqual(later.reads, 2, "the other pages are not opened")
        XCTAssertEqual(second.lastLaunch?.dropped, ["d-2027-03-05"], "the gone page is dropped")
        XCTAssertEqual(second.table, ReliefDayTable(reading: pages), "the same table as a full read")
    }

    func testAPageNewerThanTheTablesWrittenTimeIsReadAgain() async {
        let source = CountingPages(Self.pages)
        let first = ReliefDayIndex(fileURL: file, source: source, clock: { 1_900_000_000_000 })
        await first.start()
        first.writeNow()
        XCTAssertEqual(first.journal, [:], "writing the table empties the journal")
        let saved = Self.changedYear
        first.pageSaved(saved) // and the app ends: the table was written before it
        let pages = Self.pages.map { $0.pageId == "y-2027" ? saved : $0 }

        let second = index(CountingPages(pages))
        await second.start()
        XCTAssertEqual(second.lastLaunch?.decoded, ["y-2027"], "updatedAt newer than the table's written time: read again (L293 5)")
        XCTAssertEqual(second.table.pages["y-2027"]?.ink, ["2027-03-03", "2027-03-09"])
        XCTAssertEqual(second.journal, ["y-2027": saved.updatedAt], "kept until the table is written again")
        second.writeNow()
        XCTAssertEqual(second.journal, [:])

        let third = index(CountingPages(pages))
        await third.start()
        XCTAssertEqual(third.lastLaunch?.decoded, [], "written: nothing to read again")
    }

    func testAJournalLeftOverAfterTheTableWasWrittenReadsNothing() async throws {
        let source = CountingPages(Self.pages)
        let first = ReliefDayIndex(fileURL: file, source: source, clock: { 1_900_000_000_000 })
        await first.start()
        first.writeNow()
        // The app ended between writing the table and emptying the journal: the journal names a page the table already read.
        let journal = folder.appendingPathComponent("relief-days.journal")
        let stamp = try XCTUnwrap(first.stamps["y-2027"])
        try ReliefDayIndex.Journal.data(["y-2027": stamp]).write(to: journal)
        let second = index(source)
        source.reads = 0
        await second.start()
        XCTAssertEqual(second.lastLaunch?.decoded, [], "older than the written time and the same as the table's: not read")
        XCTAssertEqual(source.reads, 0)

        try Data("broken".utf8).write(to: journal)
        let third = index(source)
        await third.start()
        XCTAssertEqual(third.lastLaunch?.rebuilt, true, "a journal that cannot be read: every page is read")
    }

    func testATableOfAnotherFormIsBuiltAgain() async throws {
        let source = CountingPages(Self.pages)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let oldKit = ReliefDayIndex.Envelope(writtenAt: 1_900_000_000_000, stamps: [:], table: Data(#"{"v":99,"pages":{}}"#.utf8))
        try oldKit.data().write(to: file)
        let first = index(source)
        await first.start()
        XCTAssertEqual(first.lastLaunch?.rebuilt, true, "a Kit table of another form is not read")

        var other = oldKit.data()
        other.replaceSubrange(other.startIndex..<other.firstIndex(of: 0x0A)!, with: Data(#"{"stamps":{},"v":2,"writtenAt":1}"#.utf8))
        try other.write(to: file)
        let second = index(source)
        await second.start()
        XCTAssertEqual(second.lastLaunch?.rebuilt, true, "an envelope of another form is not read")

        try Data("broken".utf8).write(to: file)
        let third = index(source)
        await third.start()
        XCTAssertEqual(third.lastLaunch?.rebuilt, true, "broken bytes are no table")
    }

    func testTheEnvelopeRoundTrips() {
        let envelope = ReliefDayIndex.Envelope(writtenAt: 42, stamps: ["y-2027": 7], table: ReliefDayTable(reading: Self.pages).encoded())
        XCTAssertEqual(ReliefDayIndex.Envelope(data: envelope.data()), envelope)
        XCTAssertNotNil(ReliefDayTable.decoded(envelope.table))
    }

    // MARK: - While the app runs

    func testOnePageIsReplacedAndRemovedAlone() async {
        let source = CountingPages(Self.pages)
        let index = index(source)
        await index.start()
        var posted: [Set<String>?] = []
        let observer = NotificationCenter.default.addObserver(forName: ReliefDayIndex.didChange, object: index, queue: nil) { note in
            posted.append(note.userInfo?[ReliefDayIndex.pageIdsKey] as? Set<String>)
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        source.reads = 0

        let saved = Self.page("d-2027-03-05", [Self.stroke(50, cell: .grid)], at: 1_800_000_900_000)
        index.pageSaved(saved)
        XCTAssertEqual(index.table.pages["d-2027-03-05"]?.ink, ["2027-03-05"])
        XCTAssertEqual(index.stamps["d-2027-03-05"], saved.updatedAt)
        index.pageRemoved("dc-2027-03-03")
        XCTAssertFalse(index.table.contains(pageId: "dc-2027-03-03"))
        index.pageSaved(saved)
        XCTAssertEqual(posted, [["d-2027-03-05"], ["dc-2027-03-03"]], "one post per page that changed; the same page again posts nothing")
        XCTAssertEqual(source.reads, 0, "no file is read for a page the screen hands in")
    }

    func testChangesDuringTheLaunchAreKept() async {
        let source = CountingPages(Self.pages)
        let index = index(source)
        let launch = Task { await index.start() }
        index.pageSaved(Self.page("d-2027-03-20", [Self.stroke(60, cell: .grid)]))
        await launch.value
        XCTAssertTrue(index.isBuilt)
        XCTAssertEqual(index.table.pages["d-2027-03-20"]?.ink, ["2027-03-20"], "a page saved while the launch read is not lost")
    }

    func testResetEmptiesTheTable() async {
        let index = index(CountingPages(Self.pages))
        await index.start()
        index.reset()
        XCTAssertTrue(index.isBuilt)
        XCTAssertEqual(index.table, ReliefDayTable())
        index.writeNow()
        let read = ReliefDayIndex.Envelope(data: try! Data(contentsOf: file))
        XCTAssertEqual(read?.stamps, [:])
    }

    // MARK: - The day's score

    func testTheWeekFormAndTheOpenPagesUnsavedLines() async {
        let index = index(CountingPages(Self.pages))
        await index.start()
        let day = Self.day(2027, 3, 3)
        let monday = index.dayScores(days: [day], events: [], openPages: [], weekStart: .monday)[day]
        XCTAssertEqual(monday?.inkPlaces, 5, "m1, y, w-03-01, wa-03-01, dc-03-03 (not the Sunday week)")
        let sunday = index.dayScores(days: [day], events: [], openPages: [], weekStart: .sunday)[day]
        XCTAssertEqual(sunday?.inkPlaces, 4, "m1, y, w-02-28, dc (the Sunday week; not the Monday week or its band)")
        XCTAssertEqual(monday?.items, 1)

        // The month page is open and its line of 3/3 erased, not saved yet: the session's page counts, not the table's.
        var openMonth = Self.page("m1-2027-03", [])
        Self.paste(&openMonth, 1, cell: "2027-03-03", day: "2027-03-03")
        let erased = index.dayScores(days: [day], events: [], openPages: [openMonth], weekStart: .monday)[day]
        XCTAssertEqual(erased?.inkPlaces, 4, "the open page's current lines")
        XCTAssertEqual(erased?.items, 1, "its item once (from the session, not twice)")
        let openDay = Self.page("d-2027-03-03", [Self.stroke(70, cell: .grid)])
        let written = index.dayScores(days: [day], events: [], openPages: [openMonth, openDay], weekStart: .monday)[day]
        XCTAssertEqual(written?.inkPlaces, 5, "an unsaved line of an open page counts")
    }

    func testNoOtherPagesHandwritingBeforeTheTableIsBuilt() async {
        let index = index(CountingPages(Self.pages))
        let day = Self.day(2027, 3, 3)
        let before = index.dayScores(days: [day], events: [], openPages: [], weekStart: .monday)[day]
        XCTAssertEqual(before?.inkPlaces, 0, "until it is built the other pages are not counted (RF-45)")
        let own = Self.page("d-2027-03-03", [Self.stroke(70, cell: .grid)])
        XCTAssertEqual(index.dayScores(days: [day], events: [], openPages: [own], weekStart: .monday)[day]?.inkPlaces, 1,
                       "the open page's own lines are")
        var posted = 0
        let observer = NotificationCenter.default.addObserver(forName: ReliefDayIndex.didChange, object: index, queue: nil) { _ in posted += 1 }
        defer { NotificationCenter.default.removeObserver(observer) }
        await index.start()
        XCTAssertEqual(posted, 1, "built: one post (the papers draw once more)")
        XCTAssertEqual(index.dayScores(days: [day], events: [], openPages: [], weekStart: .monday)[day]?.inkPlaces, 5)
    }

    func testTheDayLevelsLeaveEmptyDaysFlat() {
        let a = Self.day(2027, 3, 1), b = Self.day(2027, 3, 2)
        let levels = ReliefDayScores.dayLevels([a: DayScore(), b: DayScore(items: 1)])
        XCTAssertNil(levels[a])
        XCTAssertEqual(levels[b], .one)
    }
}

/// Pages in memory that count how often a page's bytes are read.
final class CountingPages: MediaPageSource, @unchecked Sendable {
    private let lock = NSLock()
    private let pages: [String: Data]
    private var count = 0

    init(_ pages: [InkPage]) {
        var out: [String: Data] = [:]
        for page in pages { out[page.pageId] = try? InkPageCodec.encode(page) }
        self.pages = out
    }

    var reads: Int {
        get { lock.lock(); defer { lock.unlock() }; return count }
        set { lock.lock(); count = newValue; lock.unlock() }
    }

    func pageIds() -> [String] {
        pages.keys.sorted()
    }

    func pageJSON(_ pageId: String) -> Data? {
        lock.lock()
        count += 1
        lock.unlock()
        return pages[pageId]
    }
}
