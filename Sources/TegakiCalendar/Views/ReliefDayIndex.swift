import Foundation
import InkModel
import Layout

/// 1.8 (docs/R1_8_CONTRACT.md §2 row D, §3.12 「ほかのページの日の表」, 0r-18, 0r-57; L288 2; L293 4–5; role D): the table
/// of the days each page holds (`ReliefDayTable`, Kit: the rules), kept in one file in `Caches` so the month and the year
/// count the other pages' handwriting and items of a day without opening their files. Rebuildable: never synced, never
/// exported, no saved name of its own beyond the cache file, and no file date or size is read.
///
/// - Launch (`start()`): the saved table is read; each page file's `updatedAt` is read from its bytes without decoding
///   (`MediaSync.updatedAt(in:)`), and only the pages that are new, whose stamp differs from the one the table kept, or
///   whose `updatedAt` is newer than the moment the table was written are decoded and replaced (L293 5). Pages that are
///   gone are dropped. Only when there is no table, or one of another form, is every page decoded (in the background).
/// - While the app runs: a page saved, arrived or removed is put in alone (`pageSaved`, `pageArrived`, `pageRemoved`); the
///   page ids of `PaperItemsBoard.didChange` are read again from their files (`reread`). `reset()` after 「全て消す」 and
///   the change of account.
/// - Until the table is built (`isBuilt`), the other pages' handwriting is not counted (`ReliefDayScores` takes nil); once
///   it is, `didChange` is posted once (the papers draw again).
///
/// The file: one line of JSON (`{"stamps":{…},"v":1,"writtenAt":…}`), a line feed, then the Kit table's own bytes
/// (`ReliefDayTable.encoded()`, compact JSON without a raw line feed).
@MainActor
final class ReliefDayIndex {
    /// The screen's index.
    static let shared = ReliefDayIndex()

    /// Posted (object: the index) after the table changed. `userInfo[pageIdsKey]` is the `Set<String>` of the page ids that
    /// changed; no key after a launch's build or a reset (every day may have changed).
    nonisolated static let didChange = Notification.Name("ReliefDayIndex.didChange")
    nonisolated static let pageIdsKey = "pageIds"

    /// The envelope's form. Another form is read as no table (it is built again).
    nonisolated static let envelopeVersion = 1
    /// How long a change waits before the table is written (several saves in a row write once).
    static let writeDelay: TimeInterval = 2

    /// The table (empty until `start()` applied it).
    private(set) var table = ReliefDayTable()
    /// The table is read (and the diff pages are in): the other pages' handwriting may be counted.
    private(set) var isBuilt = false
    /// The `updatedAt` each page had when its entry was made.
    private(set) var stamps: [String: Int] = [:]
    /// What the last `start()` did (the tests count the reads, RF-45).
    private(set) var lastLaunch: LaunchReport?

    private let fileURL: URL
    private let source: any MediaPageSource
    private let clock: () -> Int
    private var loading = false
    /// Changes that came before the table was built (also before `start()`); applied after it, in order.
    private var pending: [Change] = []
    private var writeTask: Task<Void, Never>?
    private var generation = 0
    private var boardObserver: NSObjectProtocol?

    /// - Parameters:
    ///   - fileURL: the cache file (default `Caches/TegakiCalendar/relief-days.json`).
    ///   - source: the pages (default the device's, `InkPageStore`).
    ///   - clock: milliseconds since 1970 (the `writtenAt` of the file).
    init(fileURL: URL? = nil, source: (any MediaPageSource)? = nil,
         clock: @escaping () -> Int = { Int((Date().timeIntervalSince1970 * 1000).rounded()) }) {
        self.fileURL = fileURL ?? Self.defaultFileURL()
        self.source = source ?? InkPageFiles(store: InkPageStore())
        self.clock = clock
    }

    static func defaultFileURL() -> URL {
        let fm = FileManager.default
        let caches = fm.urls(for: .cachesDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        return caches.appendingPathComponent("TegakiCalendar", isDirectory: true)
            .appendingPathComponent("relief-days.json", isDirectory: false)
    }

    // MARK: - Launch

    /// What one launch read.
    struct LaunchReport: Equatable, Sendable {
        /// Every page was decoded (no table, or one of another form).
        var rebuilt: Bool
        /// The page files whose bytes were read (each once).
        var filesRead: Int
        /// The pages decoded in full (the slow part, RP-3).
        var decoded: [String]
        /// The pages dropped (gone from the device).
        var dropped: [String]
    }

    /// The table read and brought up to date, off the main actor.
    struct Loaded: Sendable {
        var table: ReliefDayTable
        var stamps: [String: Int]
        var report: LaunchReport
    }

    /// Reads the saved table and the changed pages in the background, then applies them (once; a second call does nothing
    /// while the first runs). The tests await it.
    func start() async {
        guard !loading else { return }
        loading = true
        isBuilt = false
        let url = fileURL, source = source, mine = generation
        let loaded = await Task.detached(priority: .utility) {
            Self.load(saved: try? Data(contentsOf: url), source: source)
        }.value
        guard mine == generation else { return } // a reset came meanwhile: its empty table stands
        apply(loaded)
    }

    /// The launch's work, pure but for reading `source`: the plan of the Kit table (`launchPlan`), then each kept page's
    /// stamp from its bytes; a page is decoded when it is new, when its bytes cannot give a stamp, when the stamp differs
    /// from the kept one, or when it is newer than the moment the table was written.
    nonisolated static func load(saved: Data?, source: any MediaPageSource) -> Loaded {
        let ids = source.pageIds()
        let envelope = saved.flatMap(Envelope.init(data:))
        let plan = ReliefDayTable.launchPlan(saved: envelope?.table, pageIds: ids)
        var report = LaunchReport(rebuilt: false, filesRead: 0, decoded: [], dropped: [])
        var stamps: [String: Int] = [:]
        var table: ReliefDayTable
        let toDecode: Set<String>
        switch plan {
        case .rebuild(let read):
            report.rebuilt = true
            table = ReliefDayTable()
            toDecode = Set(read)
        case .refresh(let saved, let read, let dropped):
            table = saved
            report.dropped = dropped
            toDecode = Set(read)
            stamps = (envelope?.stamps ?? [:]).filter { saved.contains(pageId: $0.key) }
        }
        let writtenAt = envelope?.writtenAt ?? 0
        for id in ids.sorted() {
            guard let json = source.pageJSON(id) else {
                // The file cannot be read now: it is not counted (and is read again at the next launch).
                table.remove(pageId: id)
                stamps[id] = nil
                continue
            }
            report.filesRead += 1
            let stamp = MediaSync.updatedAt(in: json)
            let changed = toDecode.contains(id) || stamp == nil || stamps[id] != stamp || (stamp ?? 0) > writtenAt
            guard changed else { continue }
            report.decoded.append(id)
            guard let page = try? InkPageCodec.decode(json) else {
                table.remove(pageId: id)
                stamps[id] = nil
                continue
            }
            table.update(page)
            stamps[id] = page.updatedAt
        }
        return Loaded(table: table, stamps: stamps, report: report)
    }

    private func apply(_ loaded: Loaded) {
        table = loaded.table
        stamps = loaded.stamps
        lastLaunch = loaded.report
        loading = false
        isBuilt = true
        let changes = pending
        pending = []
        for change in changes { perform(change, post: false) }
        scheduleWrite()
        NotificationCenter.default.post(name: Self.didChange, object: self)
    }

    // MARK: - While the app runs

    private enum Change {
        case page(InkPage)
        case removed(String)
    }

    /// A page this device saved: its entry is replaced.
    func pageSaved(_ page: InkPage) {
        enqueue(.page(page))
    }

    /// A page that arrived from the other device (after its merge): its entry is replaced.
    func pageArrived(_ page: InkPage) {
        enqueue(.page(page))
    }

    /// A page that is gone (removed here or on the other device).
    func pageRemoved(_ pageId: String) {
        enqueue(.removed(pageId))
    }

    /// Reads the pages `pageIds` again from their files (the page ids of `PaperItemsBoard.didChange`), off the main actor.
    func reread(pageIds: Set<String>) async {
        guard !pageIds.isEmpty else { return }
        let source = source, mine = generation
        let read: [(String, InkPage?)] = await Task.detached(priority: .utility) {
            pageIds.sorted().map { id in (id, source.pageJSON(id).flatMap { try? InkPageCodec.decode($0) }) }
        }.value
        guard mine == generation else { return }
        for (id, page) in read {
            enqueue(page.map(Change.page) ?? .removed(id))
        }
    }

    /// Follows `board`'s `didChange` (the page ids are read again from their files).
    func follow(_ board: PaperItemsBoard) {
        if let boardObserver { NotificationCenter.default.removeObserver(boardObserver) }
        boardObserver = NotificationCenter.default.addObserver(forName: PaperItemsBoard.didChange, object: board, queue: .main) { [weak self] note in
            let info = note.userInfo
            MainActor.assumeIsolated {
                let ids = info?[PaperItemsBoard.pageIdsKey] as? Set<String> ?? []
                Task { @MainActor [weak self] in await self?.reread(pageIds: ids) }
            }
        }
    }

    /// 「全て消す」 and the change of account: the table is empty and built (no page is left), the file is written so.
    func reset() {
        generation += 1
        loading = false
        pending = []
        table = ReliefDayTable()
        stamps = [:]
        isBuilt = true
        scheduleWrite()
        NotificationCenter.default.post(name: Self.didChange, object: self)
    }

    private func enqueue(_ change: Change) {
        if !isBuilt {
            pending.append(change)
            return
        }
        perform(change, post: true)
    }

    private func perform(_ change: Change, post: Bool) {
        let id: String
        switch change {
        case .page(let page):
            id = page.pageId
            let before = table.pages[id]
            table.update(page)
            stamps[id] = page.updatedAt
            guard table.pages[id] != before else { return }
        case .removed(let pageId):
            id = pageId
            guard table.contains(pageId: pageId) || stamps[pageId] != nil else { return }
            table.remove(pageId: pageId)
            stamps[pageId] = nil
        }
        scheduleWrite()
        if post {
            NotificationCenter.default.post(name: Self.didChange, object: self, userInfo: [Self.pageIdsKey: Set([id])])
        }
    }

    // MARK: - Writing

    private func scheduleWrite() {
        writeTask?.cancel()
        writeTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(Self.writeDelay * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.writeNow()
        }
    }

    /// Writes the table now (the tests, and before the app goes to the background).
    func writeNow() {
        writeTask?.cancel()
        writeTask = nil
        let data = Envelope(writtenAt: clock(), stamps: stamps, table: table.encoded()).data()
        let url = fileURL
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: [.atomic])
    }

    // MARK: - The file

    /// The cache file's form: a header line, then the Kit table's bytes.
    struct Envelope: Equatable {
        var writtenAt: Int
        var stamps: [String: Int]
        var table: Data

        init(writtenAt: Int, stamps: [String: Int], table: Data) {
            self.writtenAt = writtenAt
            self.stamps = stamps
            self.table = table
        }

        /// nil when the bytes are not of this form (the table is then built again).
        init?(data: Data) {
            guard let cut = data.firstIndex(of: 0x0A) else { return nil }
            let head = data[data.startIndex..<cut]
            guard let object = try? JSONSerialization.jsonObject(with: Data(head)) as? [String: Any],
                  (object["v"] as? Int) == ReliefDayIndex.envelopeVersion,
                  let writtenAt = object["writtenAt"] as? Int,
                  let stamps = object["stamps"] as? [String: Int] else { return nil }
            self.writtenAt = writtenAt
            self.stamps = stamps
            self.table = Data(data[data.index(after: cut)...])
        }

        func data() -> Data {
            let head: [String: Any] = ["v": ReliefDayIndex.envelopeVersion, "writtenAt": writtenAt, "stamps": stamps]
            var out = (try? JSONSerialization.data(withJSONObject: head, options: [.sortedKeys])) ?? Data("{}".utf8)
            out.append(0x0A)
            out.append(table)
            return out
        }
    }
}

// MARK: - The day's and the event's scores (§3.12)

/// 1.8 (§3.12, 0r-49): the scores the papers' slabs are drawn from, pure. The screen gives the shown page's events, the
/// open pages (the session's current pages: their lines are counted as they are, also before they are saved) and the
/// index's table (nil until it is built: the other pages' handwriting is then not counted, RF-45).
enum ReliefDayScores {
    /// The day's score of each of `days` (month and year): 0.5 × events + 1 × places with handwriting + 0.5 × items
    /// (`DayScore`).
    /// - events: the events of `events` that touch the day (`DayContents`), plus the year's timed events of the day
    ///   (`yearTimed`, the year page reads its all-day events only);
    /// - places: the open pages of the current week form that hold a line of the day (`DayContents.inkPageIds`, the same
    ///   rule as the table), together with the table's other pages (`ReliefDayTable.day(_:weekStart:excluding:)`), each
    ///   page once;
    /// - items: the open pages' items of the day and the table's (the other pages).
    static func dayScores(days: [DayKey], events: [LayoutEvent], yearTimed: [DayKey: ReliefEventNotes.YearTimedNote] = [:],
                          openPages: [InkPage], table: ReliefDayTable?, weekStart: WeekStart,
                          calendar: Calendar = DayKey.deviceCalendar) -> [DayKey: DayScore] {
        let open = openPages.filter { InkGather.isCurrentForm(pageId: $0.pageId, weekStart: weekStart) }
        let openIds = Set(openPages.map(\.pageId))
        // The days each open page may hold (one pass over its lines and items); `DayContents` decides each of them.
        var candidates: [String: Set<String>] = [:]
        for page in open {
            let entry = ReliefDayTable.Entry(page: page)
            candidates[page.pageId] = Set(entry.ink).union(entry.items.keys)
        }
        let others = table?.days(weekStart: weekStart, excluding: openIds) ?? [:]
        var out: [DayKey: DayScore] = [:]
        for day in days {
            let ymd = day.description
            let pages = open.filter { candidates[$0.pageId]?.contains(ymd) == true }
            let contents = DayContents.make(day: ymd, events: events, pages: pages, calendar: calendar)
            let other = others[day]
            let places = Set(contents.inkPageIds).union(other?.inkPageIds ?? [])
            let score = DayScore(events: contents.timedEvents + contents.allDayEvents + (yearTimed[day]?.count ?? 0),
                                 inkPlaces: places.count,
                                 items: contents.photos + contents.pdfs + contents.labels + (other?.items ?? 0))
            out[day] = score
        }
        return out
    }

    /// The slabs of `dayScores`: only the days whose score is above 0 (a day without anything stays flat).
    static func dayLevels(_ scores: [DayKey: DayScore]) -> [DayKey: ReliefLevel] {
        var out: [DayKey: ReliefLevel] = [:]
        for (day, score) in scores where score.score > 0 {
            out[day] = score.level
        }
        return out
    }

    /// The scores of the timed events of a week or day page (§3.12): the event's own facts (`own`), the items near its box
    /// (`CardItems.isNear`: labels and PDFs 0.5 each, photos 1 each), handwriting near it (`InkGather.nearStrokes`, form C)
    /// and handwriting in its card's margin (`cardInk`, the `ec-` page holding a line).
    static func eventScores(boxes: [TimedEventBox], page: ReliefNearPage, own: [String: ReliefOwnFacts],
                            items: [PaperItem], strokes: [InkGather.Stroke],
                            cardInk: (String) -> Bool) -> [String: EventScore] {
        var out: [String: EventScore] = [:]
        let placed: [(PaperItem, CGRect)] = items.compactMap { item in
            PaperItems.paperRect(of: item, layout: page.layout).map { (item, $0) }
        }
        for box in boxes {
            var score = own[box.eventId]?.score ?? EventScore()
            for (item, rect) in placed where CardItems.isNear(itemRect: rect, box: box.frame) {
                switch item.kind {
                case .photo: score.nearPhotos += 1
                case .pdf, .text: score.nearLabelsAndPDFs += 1
                }
            }
            score.nearInk = !page.nearStrokes(box: box, strokes: strokes).isEmpty
            if let id = own[box.eventId]?.cardPageId { score.cardInk = cardInk(id) }
            out[box.eventId] = score
        }
        return out
    }

    /// The open pages' lines as the rules read them (`InkGather.Stroke`: the cell and the bounding box in the cell's
    /// coordinates).
    static func strokes(of page: InkPage) -> [InkGather.Stroke] {
        page.liveStrokes.map { InkGather.Stroke(id: $0.id, cell: $0.cell, bounds: $0.paperBounds(cellOrigin: .zero)) }
    }

    /// Does the card margin `pageId` hold a line: from the open page when it is open (its current lines), else from the
    /// table (nil table: not known yet, no).
    static func cardHoldsInk(_ pageId: String, openPages: [InkPage], table: ReliefDayTable?) -> Bool {
        if let page = openPages.first(where: { $0.pageId == pageId }) { return !page.liveStrokes.isEmpty }
        return !(table?.pages[pageId]?.ink.isEmpty ?? true)
    }
}

/// The week or the day page an event's box is on (form C reads them differently).
enum ReliefNearPage {
    case week(WeekPageLayout)
    case day(DayPageLayout)

    var layout: any PageLayout {
        switch self {
        case .week(let layout): return layout
        case .day(let layout): return layout
        }
    }

    func nearStrokes(box: TimedEventBox, strokes: [InkGather.Stroke]) -> [String] {
        switch self {
        case .week(let layout): return InkGather.nearStrokes(box: box, week: layout, strokes: strokes)
        case .day(let layout): return InkGather.nearStrokes(box: box, day: layout, strokes: strokes)
        }
    }
}

extension ReliefDayIndex {
    /// `ReliefDayScores.dayScores` with this index's table (nil until it is built).
    func dayScores(days: [DayKey], events: [LayoutEvent], yearTimed: [DayKey: ReliefEventNotes.YearTimedNote] = [:],
                   openPages: [InkPage], weekStart: WeekStart, calendar: Calendar = DayKey.deviceCalendar) -> [DayKey: DayScore] {
        ReliefDayScores.dayScores(days: days, events: events, yearTimed: yearTimed, openPages: openPages,
                                  table: isBuilt ? table : nil, weekStart: weekStart, calendar: calendar)
    }
}
