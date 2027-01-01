import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.9 「予定のカード」・「読み方」, §3.6 「ほかのページ」, §3.10, 0r-25, L306 2): the pages a card reads that are not
// open (`CardPageReader`). The week open: the day page is read from its file; the day open: the week page of the current week start;
// a month or a year: both. The boxes come from the Kit's own engines with the events the page itself would show (checked against
// the engines called here directly, many events side by side included), the lines by form C. No page is written, moved or made.
// A page that is missing, that iCloud brings or deletes while the card shows, that this device writes; 「全て消す」, another account
// and a card closed while the reading runs: nothing of before is shown. In a window (the simulator): what is being read stays where
// it is when lines arrive above it, a held card takes nothing, and a picture's room is there before the picture.

/// The device's pages, read as the cards read them, with a gate: while it is shut a reading waits inside it (off the main thread).
private final class GatedPages: MediaPageSource, @unchecked Sendable {
    private let files: InkPageFiles
    private let condition = NSCondition()
    private var shut = false
    private var log: [String] = []
    private var onMain = 0

    init(_ store: InkPageStore) {
        files = InkPageFiles(store: store)
    }

    func pageIds() -> [String] { files.pageIds() }

    func pageJSON(_ pageId: String) -> Data? {
        let data = files.pageJSON(pageId)
        condition.lock()
        log.append(pageId)
        if Thread.isMainThread { onMain += 1 }
        let limit = Date().addingTimeInterval(10)
        while shut, condition.wait(until: limit) {}
        condition.unlock()
        // As it was before the gate: a reading that began before the change.
        return data
    }

    func hold() {
        condition.lock()
        shut = true
        condition.unlock()
    }

    func release() {
        condition.lock()
        shut = false
        condition.broadcast()
        condition.unlock()
    }

    var asked: [String] {
        condition.lock()
        defer { condition.unlock() }
        return log
    }

    var askedOnMain: Int {
        condition.lock()
        defer { condition.unlock() }
        return onMain
    }
}

@MainActor
final class CardOtherPagesTests: XCTestCase {
    private var bed: CardMarginBed!
    private var pages: GatedPages!
    private var window: UIWindow?
    /// Wednesday; its week pages start on Monday the 1st and on Sunday the 28th.
    private let d = DayKey(year: 2027, month: 3, day: 3)
    private let mondayWeek = "w-2027-03-01", sundayWeek = "w-2027-02-28", dayPage = "d-2027-03-03"

    override func setUp() async throws {
        bed = try CardMarginBed("CardOtherPagesTests")
        pages = GatedPages(bed.store)
    }

    override func tearDown() async throws {
        pages?.release()
        window?.isHidden = true
        window = nil
        bed?.tearDown()
        bed = nil
    }

    // MARK: - What the tests put on the pages

    private func event(_ id: String, day: DayKey? = nil, from: Double, to: Double, allDay: Bool = false) -> LayoutEvent {
        let start = (day ?? d).startOfDay()
        return LayoutEvent(id: id, title: id, allDay: allDay, start: start.addingTimeInterval(from * 3600),
                           end: start.addingTimeInterval(to * 3600), colorHex: "#2563eb", calendarId: "c")
    }

    /// The event of the card with one beside it at the same time, and one in the afternoon.
    private var side: [LayoutEvent] {
        [event("e@1", from: 10, to: 11), event("beside@1", from: 10, to: 11), event("later@1", from: 15, to: 16)]
    }

    private func facts(_ event: LayoutEvent) -> EventCardFacts {
        EventCardFacts(layoutId: event.id, externalId: "X-" + event.id, calendarItemIdentifier: event.id, occurrenceDate: event.start,
                       timeZone: nil, title: event.title, allDay: event.allDay, start: event.start, end: event.end, location: nil,
                       coordinate: nil, notes: nil, url: nil, alarms: [], calendarId: "c", calendarTitle: "Work", colorHex: "#2563eb",
                       repeats: false, repeatShown: .none, hasAttendees: false, writable: true, isSaved: true)
    }

    /// The Kit's own week and day of `events`, called here directly (not the app's way to them).
    private func week(_ events: [LayoutEvent], _ weekStart: WeekStart = .monday) -> WeekPageLayout {
        WeekLayoutEngine.layout(WeekLayoutInput(focus: d, events: events, inkBottoms: [:], now: CardMarginBed.now, weekStart: weekStart, freeMemo: true))
    }

    private func dayLayout(_ events: [LayoutEvent], _ day: DayKey? = nil) -> DayPageLayout {
        DayLayoutEngine.layout(DayLayoutInput(day: day ?? d, events: events, inkBottoms: [:], now: CardMarginBed.now))
    }

    /// A short line whose middle is at `centre` of the time grid.
    private func line(_ id: String, at centre: CGPoint) -> InkStroke {
        CardMarginBed.stroke(id, cell: .grid, x: centre.x - 5, y: centre.y - 1)
    }

    private func middle(of id: String, _ boxes: [TimedEventBox]) throws -> CGPoint {
        let frame = try XCTUnwrap(boxes.first { $0.eventId == id }?.frame)
        return CGPoint(x: frame.midX, y: frame.midY)
    }

    private func page(_ pageId: String, _ strokes: [InkStroke]) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        for stroke in strokes { page.add(stroke) }
        return page
    }

    /// A page with a label of the day at each place, its text the key.
    private func labels(_ pageId: String, _ rects: [String: CGRect]) -> InkPage {
        var page = InkPage.empty(pageId: pageId)
        for (n, entry) in rects.sorted(by: { $0.key < $1.key }).enumerated() {
            let item = PaperItem(id: String(format: "0f0e0d0c-0b0a-4000-8000-%012x", n + 1), kind: .text, cell: CellKey.grid.raw, rect: entry.value,
                                 t: 1_800_000_000_000 + Int64(n), day: d.description, img: nil, text: entry.key)
            page = PaperItemEdit.add(item.jsonValue, id: item.id, to: page, now: item.t)
        }
        return page
    }

    /// What the screen hands to a card, with `calendar` as the device's events: a page asks for the events of its own days.
    private func values(_ calendar: @escaping () -> [LayoutEvent], near: @escaping () -> [(page: InkPage, layout: ReliefNearPage)],
                        weekStart: WeekStart = .monday, live: ReliefCardLive, discard: @escaping () -> Bool = { false }) -> ReliefCardValues {
        var values = ReliefCardValues(
            events: calendar, facts: { [unowned self] id in calendar().first { $0.id == id }.map(self.facts) }, weekStart: weekStart,
            opener: .none, openPages: { near().map(\.page) }, near: near, source: pages, table: nil, imageSource: nil, sync: bed.engine,
            live: live, compact: false, holidayName: { _ in nil }, now: CardMarginBed.now, sampleMap: true, step: { _ in },
            discardMargin: discard)
        values.pageEvents = { kind, focus in
            let days = PageNavigation.dayRange(kind, focus: focus, weekStart: weekStart)
            return calendar().filter { $0.overlaps(days.start.startOfDay(), days.end.startOfDay()) }
        }
        return values
    }

    private func until(_ what: String = "", _ done: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        let limit = Date().addingTimeInterval(5)
        while !done() {
            if Date() > limit { return XCTFail("never: \(what)", file: file, line: line) }
            try? await Task.sleep(for: .milliseconds(4))
        }
    }

    /// The names and the bytes of every file of the store.
    private func files() -> [String: Data] {
        let all = (try? FileManager.default.contentsOfDirectory(at: bed.directory, includingPropertiesForKeys: nil)) ?? []
        return Dictionary(uniqueKeysWithValues: all.map { ($0.lastPathComponent, (try? Data(contentsOf: $0)) ?? Data()) })
    }

    // MARK: - Which page

    func testThePageOfTheOtherFormIsReadAndOnlyThat() {
        let start = event("e@1", from: 10, to: 11).start
        let events = side
        let weekOpen: [(page: InkPage, layout: ReliefNearPage)] = [(InkPage.empty(pageId: mondayWeek), .week(week(events)))]
        let dayOpen: [(page: InkPage, layout: ReliefNearPage)] = [(InkPage.empty(pageId: dayPage), .day(dayLayout(events)))]
        func read(_ open: [(page: InkPage, layout: ReliefNearPage)], _ weekStart: WeekStart = .monday, allDay: Bool = false) -> [String] {
            CardNearPage.toRead(event: "e@1", start: start, allDay: allDay, open: open, weekStart: weekStart).map(\.pageId)
        }
        XCTAssertEqual(read(weekOpen), [dayPage], "the week is open: its day page")
        XCTAssertEqual(read(dayOpen), [mondayWeek], "the day is open: its week page")
        XCTAssertEqual(read(dayOpen, .sunday), [sundayWeek], "the week page of the current week start (K-11)")
        XCTAssertEqual(read([]), [mondayWeek, dayPage], "a month or a year is open: both (§3.9)")
        XCTAssertEqual(read(weekOpen, allDay: true), [], "no box, nothing is near it")
    }

    /// An event over midnight from the week before: the open week shows it on Monday, so Monday's page is read, not Sunday's.
    func testAnEventOverMidnightIsReadOnTheDayItsBoxIsOn() {
        let monday = DayKey(year: 2027, month: 3, day: 1)
        let night = event("e@1", day: monday.adding(days: -1), from: 23, to: 26)
        let open: [(page: InkPage, layout: ReliefNearPage)] = [(InkPage.empty(pageId: mondayWeek), .week(week([night])))]
        XCTAssertEqual(CardNearPage.toRead(event: "e@1", start: night.start, allDay: false, open: open, weekStart: .monday).map(\.pageId), ["d-2027-03-01"])
        XCTAssertEqual(CardNearPage.toRead(event: "e@1", start: night.start, allDay: false, open: [], weekStart: .monday).map(\.pageId),
                       ["w-2027-02-22", "d-2027-02-28"], "nothing open: the day it starts")
    }

    // MARK: - Week open, day open

    /// The week is open: its lines are there at once; the day page's come when they are read, below them, by form C (both boxes and
    /// the memo column at their height), and no file is written, moved or made.
    func testTheWeekIsOpenAndTheDayPageIsRead() async throws {
        let events = side
        let week = week(events), day = dayLayout(events)
        let open = page(mondayWeek, [line("w-near", at: try middle(of: "e@1", week.timedBoxes)), line("w-beside", at: try middle(of: "beside@1", week.timedBoxes))])
        let box = try middle(of: "e@1", day.timedBoxes)
        try bed.store.save(page(dayPage, [
            line("d-near", at: box), line("d-beside", at: try middle(of: "beside@1", day.timedBoxes)),
            line("d-memo", at: CGPoint(x: 800, y: box.y)), line("d-memo-late", at: CGPoint(x: 800, y: day.minutesToY(15 * 60 + 30))),
        ]))
        let before = files()
        let live = ReliefCardLive()
        let reader = CardPageReader()
        pages.hold()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
        XCTAssertEqual(reader.near.map(\.pageId), [mondayWeek], "the open page's lines at once")
        XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), ["w-near"])
        await until("the day page is asked for") { self.pages.asked == [self.dayPage] }
        XCTAssertEqual(reader.near.map(\.pageId), [mondayWeek], "nothing before it is read")
        pages.release()
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.map(\.pageId), [mondayWeek, dayPage], "added below")
        XCTAssertEqual(Set(reader.near[1].ink?.strokes.map(\.id) ?? []), ["d-near", "d-memo"], "form C: its box and the memo column at its height")
        XCTAssertEqual(reader.near[1].ink?.source, .day)
        XCTAssertEqual(pages.asked, [dayPage], "one page, once")
        XCTAssertEqual(pages.askedOnMain, 0, "off the main thread")
        XCTAssertEqual(files(), before, "no page is written, moved or made")
    }

    /// The day is open: the week page of the current week start is read, never the other form's (its file is on the device too).
    func testTheDayIsOpenAndTheWeekPageOfTheCurrentFormIsRead() async throws {
        let events = side
        let day = dayLayout(events)
        for (weekStart, id, other) in [(WeekStart.monday, mondayWeek, sundayWeek), (.sunday, sundayWeek, mondayWeek)] {
            let week = week(events, weekStart)
            for (name, form) in [(id, week), (other, self.week(events, weekStart == .monday ? .sunday : .monday))] {
                try bed.store.save(page(name, [line(name + "-near", at: try middle(of: "e@1", form.timedBoxes)),
                                               line(name + "-beside", at: try middle(of: "beside@1", form.timedBoxes))]))
            }
            pages = GatedPages(bed.store)
            let reader = CardPageReader()
            let open = page(dayPage, [])
            reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .day(day))] }, weekStart: weekStart, live: ReliefCardLive()))
            await until("read") { reader.shown == 1 }
            XCTAssertEqual(reader.near.map(\.pageId), [id])
            XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), [id + "-near"])
            XCTAssertEqual(pages.asked, [id], "the other week start's page is not even read")
        }
    }

    /// A month is open (an event of a day's card): both pages, the week's first.
    func testAMonthIsOpenAndBothPagesAreRead() async throws {
        let events = side
        try bed.store.save(page(mondayWeek, [line("w-near", at: try middle(of: "e@1", week(events).timedBoxes))]))
        try bed.store.save(page(dayPage, [line("d-near", at: try middle(of: "e@1", dayLayout(events).timedBoxes))]))
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [] }, live: ReliefCardLive()))
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.map { $0.ink?.strokes.map(\.id) ?? [] }, [["w-near"], ["d-near"]])
    }

    /// The items on the event's box of the page that is not open come too (§3.8).
    func testTheItemsOfThePageThatIsNotOpenCome() async throws {
        let events = side
        let frame = try XCTUnwrap(dayLayout(events).timedBoxes.first { $0.eventId == "e@1" }?.frame)
        try bed.store.save(labels(dayPage, ["on": CGRect(x: frame.minX + 4, y: frame.minY + 4, width: 60, height: 30),
                                            "off": CGRect(x: frame.minX + 4, y: frame.maxY + 200, width: 60, height: 30)]))
        let reader = CardPageReader()
        let week = week(events), open = page(mondayWeek, [])
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: ReliefCardLive()))
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.map { $0.items.map(\.item.text) }, [["on"]])
        XCTAssertNil(reader.near.first?.ink, "no line near it")
    }

    // MARK: - Many events on one day

    /// Forty events that overlap: the box of each on the page that is not open is the one the Kit's engine gives that page, whichever
    /// page is open, and each card's lines are its own box's (form C on that box).
    func testManyEventsOnOneDay() async throws {
        var events: [LayoutEvent] = []
        for i in 0..<40 {
            let from = 8 + Double(i % 8) * 0.5
            events.append(event("m\(i)@1", from: from, to: from + 1.5 + Double(i % 3) * 0.25))
        }
        for i in 0..<12 { events.append(event("n\(i)@1", day: d.adding(days: i % 7 - 2), from: 8, to: 12)) }
        let week = week(events), day = dayLayout(events)
        XCTAssertGreaterThan(day.timedBoxes.map(\.columns).max() ?? 0, 10, "a crowded day")
        func boxes(_ near: ReliefNearPage?) -> [TimedEventBox] { near?.timedBoxes ?? [] }
        let values = values({ events }, near: { [] }, live: ReliefCardLive())
        XCTAssertEqual(boxes(CardPageReader.layout(CardNearPage(kind: .day, focus: d, pageId: dayPage), bottoms: [:], events: values.pageEvents(.day, d),
                                                   now: CardMarginBed.now, weekStart: .monday)).map(\.frame), day.timedBoxes.map(\.frame), "the day's boxes")
        XCTAssertEqual(boxes(CardPageReader.layout(CardNearPage(kind: .week, focus: d, pageId: mondayWeek), bottoms: [:], events: values.pageEvents(.week, d),
                                                   now: CardMarginBed.now, weekStart: .monday)).map(\.frame), week.timedBoxes.map(\.frame), "the week's boxes")
        let dayLines = day.timedBoxes.map { line("d-" + $0.eventId, at: CGPoint(x: $0.frame.midX, y: $0.frame.midY)) }
        let weekLines = week.timedBoxes.filter { $0.day == d }.map { line("w-" + $0.eventId, at: CGPoint(x: $0.frame.midX, y: $0.frame.midY)) }
        try bed.store.save(page(dayPage, dayLines))
        try bed.store.save(page(mondayWeek, weekLines))
        let cases: [(open: (page: InkPage, layout: ReliefNearPage), read: String, form: ReliefNearPage)] = [
            ((page(mondayWeek, []), .week(week)), dayPage, .day(day)), ((page(dayPage, []), .day(day)), mondayWeek, .week(week)),
        ]
        for (open, read, form) in cases {
            let stored = bed.store.load(read)
            for i in [0, 7, 19, 33] {
                let id = "m\(i)@1"
                let box = try XCTUnwrap(form.timedBoxes.first { $0.eventId == id })
                let expected = form.nearStrokes(box: box, strokes: ReliefDayScores.strokes(of: stored))
                XCTAssertLessThan(expected.count, 20, "its own lines, not the day's")
                let reader = CardPageReader()
                reader.open(.event(id), facts: events.first { $0.id == id }.map(facts), values: self.values({ events }, near: { [open] }, live: ReliefCardLive()))
                await until("read \(id)") { reader.shown == 1 }
                XCTAssertEqual(reader.near.map(\.pageId), [read])
                XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id).sorted(), expected, "\(id) on \(read)")
                XCTAssertTrue(expected.contains((read == dayPage ? "d-" : "w-") + id))
                reader.close()
            }
        }
    }

    // MARK: - Missing, arrived, deleted, written

    func testAPageThatIsNotOnTheDevice() async throws {
        let events = side
        let week = week(events), open = page(mondayWeek, [line("w-near", at: try middle(of: "e@1", week.timedBoxes))])
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: ReliefCardLive()))
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(pages.asked, [dayPage])
        XCTAssertEqual(reader.near.map(\.pageId), [mondayWeek], "the open page's alone")
        XCTAssertEqual(files().keys.filter { $0.contains("d-") }, [], "and none is made")
        // A file that is no page: as if it were not there (and it is left as it is).
        try Data("not a page".utf8).write(to: bed.directory.appendingPathComponent("d-2027-03-03.json.lzfse"))
        let before = files()
        reader.read()
        await until("read again") { reader.shown == 2 }
        XCTAssertEqual(reader.near.map(\.pageId), [mondayWeek])
        XCTAssertEqual(files(), before)
    }

    /// iCloud brings the page while the card shows, then a newer one, then deletes it; the other form's page, another day's and the
    /// cards' own margins are not the card's.
    func testAPageThatICloudBringsWhileTheCardShows() async throws {
        let events = side
        let week = week(events), day = dayLayout(events)
        let open = page(mondayWeek, [])
        let live = ReliefCardLive()
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near, [])
        let box = try middle(of: "e@1", day.timedBoxes)
        var arrived = page(dayPage, [line("a", at: box)])
        try bed.store.save(arrived)
        live.pageArrived(arrived)
        await until("the page came") { reader.near.first?.ink?.strokes.map(\.id) == ["a"] }
        arrived.add(line("b", at: CGPoint(x: box.x, y: box.y + 8)))
        try bed.store.save(arrived)
        live.pageArrived(arrived)
        await until("its next line came") { reader.near.first?.ink?.strokes.count == 2 }
        let asked = pages.asked.count, shown = reader.shown
        for id in [sundayWeek, "d-2027-03-04", "m1-2027-03", "dc-2027-03-03"] {
            try bed.store.save(page(id, [line("x-" + id, at: box)]))
            live.pageArrived(bed.store.load(id))
        }
        try await Task.sleep(for: .milliseconds(80))
        XCTAssertEqual(pages.asked.count, asked, "no page of the card's")
        XCTAssertEqual(reader.shown, shown)
        try bed.store.remove(dayPage)
        live.pageRemoved(dayPage)
        await until("deleted by another device") { reader.near.isEmpty }
    }

    /// `PageSlot.didWrite` → the card (`reliefAppear`'s line).
    func testAPageThisDeviceWritesIsReadAgain() async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        let open = page(mondayWeek, [])
        let live = ReliefCardLive()
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
        await until("read") { reader.shown == 1 }
        // A window that still closes writes its day page a moment later.
        let late = page(dayPage, [line("late", at: box)])
        try bed.store.save(late)
        live.pageWritten(late)
        await until("the late line") { reader.near.first?.ink?.strokes.map(\.id) == ["late"] }
    }

    /// 1.9: a card was filled with a dot that its own tap had drawn: when that goes from the page the card reads again (the event's and the day's);
    /// for a stroke that it does not show it does not.
    func testADotThatWentIsReadAway() async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", week.timedBoxes)
        for subject in [.event("e@1"), .day(d, pressed: nil)] as [ReliefCardSubject] {
            var open = page(mondayWeek, [line("dot", at: box), line("written", at: CGPoint(x: box.x, y: box.y + 4))])
            let live = ReliefCardLive()
            let reader = CardPageReader()
            defer { reader.close() }
            func shown() -> Set<String> {
                Set((reader.near.map(\.ink) + (reader.day.map { [$0.ink.thisPage] + $0.ink.otherPages } ?? [])).flatMap { $0?.strokes.map(\.id) ?? [] })
            }
            reader.open(subject, facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
            await until("read") { reader.shown == 1 }
            XCTAssertEqual(shown(), ["dot", "written"], "\(subject)")
            live.strokesGone.send(["another"])
            try await Task.sleep(for: .milliseconds(80))
            XCTAssertEqual(reader.shown, 1, "\(subject)")
            open.remove(ids: ["dot"], at: 2)
            live.strokesGone.send(["dot"])
            await until("read again") { reader.shown == 2 }
            XCTAssertEqual(shown(), ["written"], "\(subject)")
        }
    }

    /// The day card's own margin is one of its pages: writing on it reads nothing again (every line would read the day's nine pages);
    /// the same page from iCloud, and any other page of the day this device writes, does.
    func testWritingOnTheCardsOwnMarginReadsNothingAgain() async throws {
        let live = ReliefCardLive()
        let reader = CardPageReader()
        let margin = CardPageKey.dayCard(d)
        reader.open(.day(d, pressed: nil), values: values({ [] }, near: { [] }, live: live))
        await until("read") { reader.shown == 1 }
        XCTAssertTrue(pages.asked.contains(margin), "the margin is one of the card's pages")
        let asked = pages.asked.count
        let written = page(margin, [CardMarginBed.stroke("n", cell: CardPageKey.dayNoteCell)])
        try bed.store.save(written)
        live.pageWritten(written)
        live.pageWritten(page("ec-" + String(repeating: "0", count: 32), []))
        try await Task.sleep(for: .milliseconds(80))
        XCTAssertEqual(pages.asked.count, asked, "the cards' own margins are not read again")
        live.pageArrived(written)
        await until("from iCloud it is") { reader.shown == 2 }
        live.pageWritten(page("m1-2027-03", []))
        await until("another page of the day is") { reader.shown == 3 }
    }

    // MARK: - The events of the page that is not open

    /// Counts what the calendar is asked.
    private final class Asked { var days: [PageKind] = [] }

    /// The screen's own events when they hold the page's days: the calendar is not asked at all. Without them it is asked once for each
    /// page that is on the device, and not for one that was never written.
    func testTheCalendarIsAskedOnlyForWhatTheScreenDoesNotHold() async throws {
        let events = side
        let near = try middle(of: "e@1", dayLayout(events).timedBoxes)
        let asked = Asked()
        func open(shown: Bool) -> CardPageReader {
            var values = values({ events }, near: { [] }, live: ReliefCardLive())
            let calendar = values.pageEvents
            values.pageEvents = { asked.days.append($0); return calendar($0, $1) }
            if shown { values.shownEvents = { calendar($0, $1) } }
            let reader = CardPageReader()
            reader.open(.event("e@1"), facts: facts(side[0]), values: values)
            return reader
        }
        let none = open(shown: false)
        await until("read") { none.shown == 1 }
        XCTAssertEqual(asked.days, [], "neither page was ever written: nothing to lay out")
        try bed.store.save(page(dayPage, [line("d-near", at: near)]))
        let held = open(shown: true)
        await until("read") { held.shown == 1 }
        XCTAssertEqual(held.near.first?.ink?.strokes.map(\.id), ["d-near"])
        XCTAssertEqual(asked.days, [], "the screen's own events")
        let other = open(shown: false)
        await until("read") { other.shown == 1 }
        XCTAssertEqual(other.near.first?.ink?.strokes.map(\.id), ["d-near"])
        XCTAssertEqual(asked.days, [.day], "once, for the page that is there")
    }

    /// While the card turns over the calendar is not asked (it answers on the main actor); once it has landed, it is.
    func testTheCalendarIsNotAskedWhileTheCardTurnsOver() async throws {
        let events = side
        try bed.store.save(page(dayPage, [line("d-near", at: try middle(of: "e@1", dayLayout(events).timedBoxes))]))
        let window = try openWindow()
        let card = FlipCardController()
        let host = FlipCardHostView(frame: window.bounds)
        window.addSubview(host)
        host.controller = card
        card.host = host
        card.reduceMotion = { false }
        let live = ReliefCardLive()
        live.host = card
        let asked = Asked()
        var values = values({ events }, near: { [] }, live: live)
        let calendar = values.pageEvents
        values.pageEvents = { [weak card] in
            XCTAssertEqual(card?.isTurning, false)
            asked.days.append($0)
            return calendar($0, $1)
        }
        XCTAssertFalse(card.isTurning)
        card.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: CGRect(x: 100, y: 100, width: 80, height: 60)))
        XCTAssertTrue(card.isTurning)
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values)
        await until("the file is read") { self.pages.asked.count == 2 }
        await until("landed and read") { reader.shown == 1 }
        XCTAssertFalse(card.isTurning)
        XCTAssertEqual(asked.days, [.day])
        XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), ["d-near"])
        card.closeNow()
    }

    /// The day page is open and the screen holds that day's events alone: the week page is laid out with the week's own events (an event
    /// over midnight from the day before pushes the boxes of the day aside there), not with the day's.
    func testTheWeekPageIsLaidOutWithTheWeeksEventsNotTheDays() async throws {
        let today = [event("e@1", from: 10, to: 11)]
        let other = event("late@1", from: 9.5, to: 11.5)
        let whole = today + [other]
        let alone = try middle(of: "e@1", week(today).timedBoxes), beside = try middle(of: "e@1", week(whole).timedBoxes)
        XCTAssertGreaterThan(abs(alone.x - beside.x), 20, "the box stands elsewhere with the week's events")
        let left = try XCTUnwrap(week(whole).timedBoxes.first { $0.eventId == "late@1" }?.frame)
        try bed.store.save(page(mondayWeek, [line("w-near", at: beside), line("w-other", at: CGPoint(x: left.minX + 4, y: beside.y))]))
        let day = dayLayout(today), open = page(dayPage, [])
        var values = values({ today }, near: { [(open, .day(day))] }, live: ReliefCardLive())
        values.pageEvents = { kind, _ in kind == .week ? whole : today }
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(today[0]), values: values)
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), ["w-near"], "the page's own events decide where the box is")
    }

    /// A file that names another page inside is not that page: neither an event's card nor a day's reads it.
    func testAFileThatNamesAnotherPageIsLeftOut() async throws {
        let events = side
        let stranger = page("d-2027-03-09", [line("x", at: try middle(of: "e@1", dayLayout(events).timedBoxes))])
        try bed.store.save(stranger)
        let data = try XCTUnwrap(files().first { $0.key.hasPrefix("d-2027-03-09") })
        try data.value.write(to: bed.directory.appendingPathComponent(data.key.replacingOccurrences(of: "03-09", with: "03-03")))
        let near = CardPageReader()
        near.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [] }, live: ReliefCardLive()))
        await until("read") { near.shown == 1 }
        XCTAssertTrue(pages.asked.contains(dayPage))
        XCTAssertEqual(near.near, [])
        let day = CardPageReader()
        day.open(.day(d, pressed: nil), values: values({ events }, near: { [] }, live: ReliefCardLive()))
        await until("read") { day.shown == 1 }
        XCTAssertEqual(day.day?.ink.otherPages ?? [], [])
        XCTAssertEqual(day.day?.ink.thisPage?.strokes.map(\.id) ?? [], [])
    }

    /// Several pages come while a reading runs: one more reading, and only its answer is shown.
    func testOnlyTheNewestAnswerIsShown() async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        try bed.store.save(page(dayPage, [line("old", at: box)]))
        let open = page(mondayWeek, [])
        let live = ReliefCardLive()
        let reader = CardPageReader()
        pages.hold()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
        await until("asked") { self.pages.asked.count == 1 }
        try bed.store.save(page(dayPage, [line("new", at: box)]))
        for _ in 0..<5 { live.pageArrived(bed.store.load(dayPage)) }
        pages.release()
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), ["new"])
        XCTAssertEqual(reader.dropped, 1, "the old answer was never shown")
        XCTAssertEqual(pages.asked.count, 2)
    }

    // MARK: - Erased, another account, closed

    /// 「全て消す」 and 「消して始める」 while the reading runs: nothing of before is shown, and this face reads nothing any more.
    func testEraseAllWhileTheReadingRuns() async throws {
        try await shutWhileReading { live, _ in live.discardMargins() }
    }

    /// The account question comes up while the reading runs: nothing of the account before is shown, also when it ends later.
    func testAnotherAccountWhileTheReadingRuns() async throws {
        try await shutWhileReading { _, pending in pending.value = true }
    }

    private final class Flag { var value = false }

    private func shutWhileReading(_ change: (ReliefCardLive, Flag) -> Void) async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        let live = ReliefCardLive()
        let pending = Flag()
        try bed.store.save(page(dayPage, [line("before", at: box)]))
        let open = page(mondayWeek, [])
        for subject in [ReliefCardSubject.event("e@1"), .day(d, pressed: nil)] {
            pages = GatedPages(bed.store)
            pages.hold()
            let reader = CardPageReader()
            reader.open(subject, facts: facts(events[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live, discard: { pending.value }))
            await until("asked") { self.pages.asked.contains(self.dayPage) || !self.pages.asked.isEmpty }
            change(live, pending)
            pages.release()
            await until("ended") { reader.dropped == 1 }
            XCTAssertEqual(reader.near, [])
            XCTAssertEqual(reader.day?.ink.otherPages ?? [], [], "\(subject)")
            XCTAssertEqual(reader.shown, 0)
            live.pageArrived(bed.store.load(dayPage))
            try await Task.sleep(for: .milliseconds(60))
            XCTAssertEqual(reader.shown, 0, "this face stays shut")
            XCTAssertEqual(reader.near, [])
            pending.value = false
        }
    }

    /// 「あとで」: the question was pending when the card opened; the paper shows this device's pages and so does the card. 「消して始める」
    /// while it reads is as above.
    func testTheQuestionLeftForLater() async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        try bed.store.save(page(dayPage, [line("mine", at: box)]))
        let open = page(mondayWeek, [])
        let live = ReliefCardLive()
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live, discard: { true }))
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.near.first?.ink?.strokes.map(\.id), ["mine"])
        pages.hold()
        reader.read()
        await until("asked") { self.pages.asked.count == 2 }
        live.discardMargins()
        pages.release()
        await until("ended") { reader.dropped == 1 }
        XCTAssertEqual(reader.shown, 1)
    }

    /// The card is closed before the reading ends: nothing is shown and nothing is kept.
    func testTheCardIsClosedBeforeTheReadingEnds() async throws {
        let events = side
        let week = week(events), box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        try bed.store.save(page(dayPage, [line("late", at: box)]))
        let live = ReliefCardLive()
        let open = page(mondayWeek, [line("w-near", at: try middle(of: "e@1", week.timedBoxes))])
        var reader: CardPageReader? = CardPageReader()
        let kept = Kept(reader: reader)
        pages.hold()
        reader?.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: live))
        await until("asked") { self.pages.asked.count == 1 }
        reader?.close()
        XCTAssertEqual(reader?.near, [])
        pages.release()
        await until("ended") { reader?.dropped == 1 }
        XCTAssertEqual(reader?.shown, 0)
        live.pageArrived(bed.store.load(dayPage))
        reader?.read()
        reader?.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [] }, live: live))
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(pages.asked.count, 1, "a closed one reads nothing again")
        XCTAssertEqual(reader?.near, [])
        reader = nil
        await until("let go") { kept.reader == nil }
    }

    /// A day's card stepped past: the pages it has not come to yet are not read.
    func testAClosedCardLeavesTheRestUnread() async throws {
        for id in [dayPage, mondayWeek, "m1-2027-03", "y-2027"] { try bed.store.save(page(id, [])) }
        let reader = CardPageReader()
        pages.hold()
        reader.open(.day(d, pressed: nil), values: values({ [] }, near: { [] }, live: ReliefCardLive()))
        await until("the first page is asked for") { self.pages.asked.count == 1 }
        reader.close()
        pages.release()
        await until("ended") { reader.dropped == 1 }
        XCTAssertEqual(pages.asked.count, 1)
    }

    /// The items' board tells of a page that is not the card's: nothing is read; of one of its pages, or of any: read again.
    func testOnlyTheCardsOwnPagesAreReadAgainForItems() async throws {
        let events = side
        let week = week(events), open = page(mondayWeek, [])
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(week))] }, live: ReliefCardLive()))
        await until("read") { reader.shown == 1 }
        reader.itemsChanged(["m1-2027-03", sundayWeek])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(pages.asked.count, 1)
        reader.itemsChanged(["m1-2027-03", mondayWeek])
        await until("read again") { reader.shown == 2 }
        reader.itemsChanged(nil)
        await until("and again") { reader.shown == 3 }
    }

    private struct Kept {
        weak var reader: CardPageReader?
    }

    /// The event moved (an edit saved while the card shows): the page of its new day is read, and the old day's lines go.
    func testTheEventMovedToAnotherDay() async throws {
        let next = d.adding(days: 1)
        var events = [event("e@1", from: 10, to: 11)]
        let week = week(events)
        try bed.store.save(page(dayPage, [line("wed", at: try middle(of: "e@1", dayLayout(events).timedBoxes))]))
        let moved = [event("e@1", day: next, from: 18, to: 19)]
        try bed.store.save(page("d-2027-03-04", [line("thu", at: try middle(of: "e@1", dayLayout(moved, next).timedBoxes))]))
        var form = week
        let open = page(mondayWeek, [])
        let reader = CardPageReader()
        reader.open(.event("e@1"), facts: facts(side[0]), values: values({ events }, near: { [(open, .week(form))] }, live: ReliefCardLive()))
        await until("read") { reader.near.first?.ink?.strokes.map(\.id) == ["wed"] }
        events = moved
        form = self.week(moved)
        reader.read(facts: facts(moved[0]))
        await until("read again") { reader.near.first?.ink?.strokes.map(\.id) == ["thu"] }
        XCTAssertEqual(reader.near.map(\.pageId), ["d-2027-03-04"])
    }

    // MARK: - The day's card

    /// The day card's pages by the same reading: the open page's lines at once, the others when they are read; a page of the other
    /// week start is not read even when the day table names it (an item of the day on it); an event's margin that arrives while the
    /// card shows is found by the table as it is then, and shows as unlinked when its event is gone.
    func testTheDayCardsOtherPages() async throws {
        let week = page(mondayWeek, [line("w", at: CGPoint(x: PaperSpec.weekGutter + 2.5 * PaperSpec.weekColumnWidth, y: 300))])
        let otherForm = labels(sundayWeek, ["other": CGRect(x: 400, y: 300, width: 60, height: 30)])
        try bed.store.save(page(dayPage, [line("d", at: CGPoint(x: 300, y: 300))]))
        try bed.store.save(page("m1-2027-03", [CardMarginBed.stroke("m", cell: .day(d))]))
        try bed.store.save(otherForm)
        var table = ReliefDayTable(reading: [otherForm, bed.store.load(dayPage), bed.store.load("m1-2027-03")])
        let live = ReliefCardLive()
        var values = values({ [] }, near: { [(week, .week(self.week([])))] }, live: live)
        values.tableNow = { table }
        let reader = CardPageReader()
        reader.open(.day(d, pressed: nil), values: values)
        XCTAssertEqual(reader.day?.ink.otherPages.map(\.pageId), [mondayWeek], "the open page at once")
        await until("read") { reader.shown == 1 }
        XCTAssertEqual(reader.day?.ink.otherPages.map(\.pageId), ["m1-2027-03", mondayWeek, dayPage])
        XCTAssertFalse(pages.asked.contains(sundayWeek), "never the other week start's page")
        XCTAssertEqual(reader.day?.items, [])
        XCTAssertEqual(reader.day?.contents(of: d, events: side), DayContents.make(day: d.description, events: side, pages: [week, bed.store.load(dayPage), bed.store.load("m1-2027-03")]))
        let gone = CardPageKey.eventCard(seriesExternalId: "GONE", occurrenceDay: nil)
        let margin = page(gone, [CardMarginBed.stroke("n", cell: CardPageKey.eventNoteCell(d))])
        try bed.store.save(margin)
        table = ReliefDayTable(reading: [otherForm, bed.store.load(dayPage), margin])
        live.pageArrived(margin)
        await until("the margin came") { reader.day?.ink.eventMargins.map(\.pageId) == [gone] }
        XCTAssertEqual(CardMarginOrphans.unlinked(reader.day?.ink.eventMargins ?? [], liveKeys: []).map(\.pageId), [gone])
        XCTAssertEqual(CardMarginOrphans.unlinked(reader.day?.ink.eventMargins ?? [], liveKeys: [gone]), [])
    }

    // MARK: - An event that was moved (§3.10)

    private let gone = CardPageKey.eventCard(seriesExternalId: "GONE", occurrenceDay: nil)

    /// The calendar's answers, let out one by one.
    private final class MovedAnswers {
        var asked: [Set<String>] = []
        var waiting: [CheckedContinuation<Set<String>, Never>] = []

        func answer(_ pages: Set<String>) {
            guard !waiting.isEmpty else { return XCTFail("nobody asked") }
            waiting.removeFirst().resume(returning: pages)
        }
    }

    /// The day's card with a margin of an event that is not on the day (and a line on the day's page).
    private func movedDay(_ live: ReliefCardLive, _ calendar: @escaping () -> [LayoutEvent]) throws -> (CardPageReader, ReliefCardValues, MovedAnswers) {
        let margin = page(gone, [CardMarginBed.stroke("n", cell: CardPageKey.eventNoteCell(d))])
        try bed.store.save(margin)
        try bed.store.save(page(dayPage, [line("d", at: CGPoint(x: 300, y: 300))]))
        let table = ReliefDayTable(reading: [bed.store.load(dayPage), margin])
        var values = values(calendar, near: { [] }, live: live)
        values.tableNow = { table }
        let answers = MovedAnswers()
        values.movedEventPages = { pages, _, _ in
            answers.asked.append(pages)
            return await withCheckedContinuation { answers.waiting.append($0) }
        }
        return (CardPageReader(), values, answers)
    }

    /// The groups under 「結び先の無い手書き」 as the day card shows them.
    private func unlinked(_ reader: CardPageReader, _ liveKeys: Set<String> = []) -> [String] {
        CardMarginOrphans.unlinked(reader.day?.ink.eventMargins ?? [], liveKeys: liveKeys, moved: reader.day?.moved ?? []).map(\.pageId)
    }

    private func ink(_ reader: CardPageReader) -> [String]? {
        reader.day?.contents(of: d, events: side).inkPageIds
    }

    /// The event is on another day: its handwriting is on its card there, and this day's card never shows it, not for a moment; the
    /// 「手書き」 chip does not count it either.
    func testAMovedEventsMarginIsNotUnlinkedOnItsOldDay() async throws {
        let (reader, values, answers) = try movedDay(ReliefCardLive()) { self.side }
        reader.open(.day(d, pressed: nil), values: values)
        await until("asked") { answers.waiting.count == 1 }
        XCTAssertEqual(reader.shown, 1, "the pages show before the calendar has answered")
        XCTAssertEqual(reader.day?.ink.otherPages.map(\.pageId), [dayPage])
        XCTAssertEqual(reader.day?.ink.eventMargins.map(\.pageId), [gone])
        XCTAssertEqual(unlinked(reader), [], "not known yet: not shown")
        XCTAssertEqual(ink(reader), [dayPage])
        answers.answer([gone])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(unlinked(reader), [])
        XCTAssertEqual(ink(reader), [dayPage])
        XCTAssertEqual(answers.asked, [[gone]])
        XCTAssertEqual(reader.shown, 1)
    }

    /// No event has it anywhere: it shows, once that is known.
    func testAMarginWithoutAnEventIsUnlinked() async throws {
        let (reader, values, answers) = try movedDay(ReliefCardLive()) { self.side }
        reader.open(.day(d, pressed: nil), values: values)
        await until("asked") { answers.waiting.count == 1 }
        answers.answer([])
        await until("shown") { self.unlinked(reader) == [self.gone] }
        XCTAssertEqual(ink(reader)?.sorted(), [dayPage, gone].sorted())
        // Read again (a line on one of its pages): what is known stays while it is asked again.
        reader.read()
        await until("asked again") { answers.waiting.count == 1 }
        XCTAssertEqual(unlinked(reader), [gone])
        answers.answer([])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(unlinked(reader), [gone])
    }

    /// Without the calendar (`ReliefCardValues.movedEventPages` answers none) every margin of no event of the day shows, as it did.
    func testWithoutAnAnswerEveryMarginShows() async throws {
        let (reader, made, _) = try movedDay(ReliefCardLive()) { self.side }
        var values = made
        values.movedEventPages = ReliefCardValues(
            events: { [] }, facts: { _ in nil }, weekStart: .monday, opener: .none, openPages: { [] }, near: { [] }, source: pages, table: nil,
            imageSource: nil, sync: bed.engine, live: ReliefCardLive(), compact: false, holidayName: { _ in nil }, now: CardMarginBed.now,
            sampleMap: true, step: { _ in }, discardMargin: { false }).movedEventPages
        reader.open(.day(d, pressed: nil), values: values)
        await until("shown") { self.unlinked(reader) == [self.gone] }
    }

    /// The day's own events' margins are never asked about; when the events change, a margin that lost its event is asked about before it
    /// shows, and one that got its event back is that event's.
    func testTheEventsChangeWhileTheCardShows() async throws {
        let (reader, values, answers) = try movedDay(ReliefCardLive()) { self.side }
        reader.open(.day(d, pressed: nil), dayEvents: [gone], values: values)
        await until("read") { reader.shown == 1 }
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(answers.asked, [], "its event is on the day")
        XCTAssertEqual(reader.day?.moved, [])
        XCTAssertEqual(unlinked(reader, [gone]), [])
        reader.eventsChanged([gone])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(reader.shown, 1, "nothing to read again")
        // The event moves to another day.
        reader.eventsChanged([])
        XCTAssertEqual(unlinked(reader), [], "in the same turn")
        XCTAssertEqual(ink(reader), [dayPage])
        await until("asked") { answers.waiting.count == 1 }
        XCTAssertEqual(unlinked(reader), [])
        answers.answer([gone])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(unlinked(reader), [])
        // It is deleted there.
        reader.eventsChanged([])
        await until("asked again") { answers.waiting.count == 1 }
        XCTAssertEqual(unlinked(reader), [], "what was known stays until the answer")
        answers.answer([])
        await until("shown") { self.unlinked(reader) == [self.gone] }
        // An undo brings it back to this day, and it moves away once more: what was known of it before is not used.
        reader.eventsChanged([gone])
        XCTAssertEqual(unlinked(reader, [gone]), [])
        XCTAssertEqual(ink(reader)?.sorted(), [dayPage, gone].sorted(), "the chip counts the event's margin")
        reader.eventsChanged([])
        XCTAssertEqual(unlinked(reader), [])
        await until("asked at last") { answers.waiting.count == 1 }
        answers.answer([gone])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(unlinked(reader), [])
        XCTAssertEqual(ink(reader), [dayPage])
    }

    /// The card is closed, or 「全て消す」 comes, before the calendar has answered: nothing is shown.
    func testACardThatClosedShowsNoAnswer() async throws {
        let live = ReliefCardLive()
        let (closed, values, answers) = try movedDay(live) { self.side }
        var stops: [CardReadStop] = []
        var watched = values
        let ask = values.movedEventPages
        watched.movedEventPages = { pages, day, stop in
            stops.append(stop)
            return await ask(pages, day, stop)
        }
        closed.open(.day(d, pressed: nil), values: watched)
        await until("asked") { answers.waiting.count == 1 }
        let stop = try XCTUnwrap(stops.first)
        XCTAssertFalse(stop.isStopped)
        closed.close()
        XCTAssertTrue(stop.isStopped, "the search is told")
        answers.answer([])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertNil(closed.day)

        let erased = CardPageReader()
        erased.open(.day(d, pressed: nil), values: watched)
        await until("asked") { answers.waiting.count == 1 }
        live.discardMargins()
        answers.answer([])
        try await Task.sleep(for: .milliseconds(60))
        XCTAssertEqual(unlinked(erased), [])
    }

    // MARK: - What is being read stays

    func testWhatIsBeingReadStaysWhereItIs() {
        let old: [String: CGFloat] = ["ink:w": 300, "items": 500, "margin": 700, "end": 950]
        let new: [String: CGFloat] = ["ink:w": 300, "ink:d": 480, "items": 680, "margin": 880, "end": 1130]
        func view(_ top: CGFloat, writing: Bool = false, content: CGFloat = 1300) -> CardAnchor.View {
            CardAnchor.View(top: top, height: 400, content: content, writing: writing)
        }
        func part(_ top: CGFloat, writing: Bool = false) -> String? { CardAnchor.part(old, view(top, writing: writing)) }
        XCTAssertNil(part(0), "the top of the card: what comes is added below")
        XCTAssertNil(part(100), "the memo is read, every part is below")
        XCTAssertEqual(part(250), "ink:w", "a few lines of the memo are left: the next part is what is read")
        XCTAssertEqual(part(320), "ink:w")
        XCTAssertEqual(part(520), "items")
        XCTAssertEqual(part(640), "margin", "60 pt of the items are left")
        XCTAssertEqual(part(880), "end")
        XCTAssertEqual(part(320, writing: true), "margin", "the margin in sight was written: never under the hand")
        XCTAssertEqual(part(0, writing: true), nil, "the margin is not in sight")
        XCTAssertEqual(CardAnchor.part(old, view(320, content: 720)), "margin", "scrolled to the end: the margin there")
        XCTAssertNil(CardAnchor.part(old, view(0, content: 380)), "nothing to scroll")
        func shift(_ top: CGFloat, writing: Bool = false) -> CGFloat { CardAnchor.shift(old: old, new: new, view(top, writing: writing)) }
        XCTAssertEqual(shift(0), 0)
        XCTAssertEqual(shift(320), 0, "the open page's lines are read: they do not move")
        XCTAssertEqual(shift(520), 180, "the items are read: the scroll goes with them")
        XCTAssertEqual(shift(640), 180, "so the margin stays")
        XCTAssertEqual(shift(320, writing: true), 180)
        XCTAssertEqual(CardAnchor.shift(old: new, new: old, view(700)), -180, "a page deleted above")
        XCTAssertEqual(CardAnchor.shift(old: new, new: old, view(490)), -180, "the page that was read went: the next part stays")
        XCTAssertEqual(CardAnchor.shift(old: [:], new: new, view(700)), 0)
        XCTAssertEqual(CardAnchor.shift(old: old, new: [:], view(700)), 0)
    }

    // MARK: - In a window

    private func openWindow() throws -> UIWindow {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        try XCTSkipIf(scene == nil, "no window scene")
        let window = UIWindow(windowScene: scene!)
        window.frame = CGRect(x: 0, y: 0, width: 820, height: 700)
        window.isHidden = false
        self.window = window
        return window
    }

    private func all(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap(all)
    }

    /// A place on the screen, read at every frame.
    private final class Frames: NSObject {
        private let read: () -> CGFloat
        private var link: CADisplayLink?
        private(set) var places: [CGFloat] = []

        init(_ read: @escaping () -> CGFloat) {
            self.read = read
            super.init()
            link = CADisplayLink(target: self, selector: #selector(tick))
            link?.add(to: .main, forMode: .common)
        }

        @objc private func tick() { places.append(read()) }

        func stop() { link?.invalidate() }
    }

    /// The event's card in the frame over the week page, with a memo long enough to scroll; its margin's canvas and the frame's scroll.
    private func openCard(_ events: [LayoutEvent], live: ReliefCardLive, in window: UIWindow, lines: Int = 40, motion: Bool = false) async throws
        -> (controller: FlipCardController, scroll: CardScrollView, margin: UIView) {
        let week = week(events), open = page(mondayWeek, [line("w-near", at: try middle(of: "e@1", week.timedBoxes))])
        var values = values({ events }, near: { [(open, .week(week))] }, live: live)
        let plain = values.facts
        values.facts = { id in
            var facts = plain(id)
            facts?.notes = (1...lines).map { "Line \($0) of the memo." }.joined(separator: "\n")
            return facts
        }
        let controller = FlipCardController()
        controller.reduceMotion = { !motion }
        controller.content = { [values] subject, actions in AnyView(ReliefCardContent(subject: subject, actions: actions, values: values)) }
        let view = FlipCardHostView(frame: window.bounds)
        view.controller = controller
        controller.host = view
        live.host = controller
        window.addSubview(view)
        XCTAssertTrue(controller.open(ReliefCardOpening(subject: .event("e@1"), source: .box, from: nil)))
        try await Task.sleep(for: .seconds(1.2))
        let scroll = try XCTUnwrap(all(view).compactMap { $0 as? CardScrollView }.first)
        let margin = try XCTUnwrap(view.scrollMargin, "the margin's canvas")
        return (controller, scroll, margin)
    }

    /// The day page comes from iCloud while the margin is at the top of what the frame shows: the lines come above it, the scroll goes
    /// with them, and the margin does not move on the screen; nor does it when the picture is drawn, nor when the page is deleted.
    /// With the top of the card in view nothing scrolls. A finger on the card: the lines wait until it lifts.
    func testLinesThatComeAboveDoNotMoveWhatIsRead() async throws {
        let window = try openWindow()
        let events = side
        let live = ReliefCardLive()
        let (controller, scroll, margin) = try await openCard(events, live: live, in: window)
        let box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        let arrived = page(dayPage, [line("a", at: box), line("b", at: CGPoint(x: box.x, y: box.y + 20))])
        func place() -> CGFloat { margin.convert(margin.bounds, to: window).minY }
        let inset = scroll.adjustedContentInset.top
        let top = margin.convert(margin.bounds, to: scroll).minY - inset - 60
        scroll.contentOffset.y = min(top, scroll.contentSize.height - scroll.bounds.height)
        XCTAssertGreaterThan(scroll.contentOffset.y, 0, "scrolled down to the margin (the end of the card)")
        let before = place(), height = scroll.contentSize.height
        let frames = Frames(place)
        try bed.store.save(arrived)
        live.pageArrived(arrived)
        await until("the lines came") { scroll.contentSize.height > height + 20 }
        XCTAssertEqual(place(), before, accuracy: 1, "the margin stays where it is on the screen")
        let grown = scroll.contentSize.height
        try await Task.sleep(for: .seconds(0.5))
        XCTAssertEqual(scroll.contentSize.height, grown, accuracy: 1, "the picture's room was there before the picture")
        XCTAssertEqual(place(), before, accuracy: 1)
        try bed.store.remove(dayPage)
        live.pageRemoved(dayPage)
        await until("the lines went") { abs(scroll.contentSize.height - height) < 1 }
        XCTAssertEqual(place(), before, accuracy: 1)
        try await Task.sleep(for: .seconds(0.1))
        XCTAssertGreaterThan(frames.places.count, 10)
        XCTAssertEqual(frames.places.map { abs($0 - before) }.max() ?? 0, 0, accuracy: 1, "in no frame")
        frames.stop()
        // A memo opened by a tap, no arrival: the scroll stays.
        let offset = scroll.contentOffset.y
        let view = try XCTUnwrap(controller.host)
        view.contentMarks([CardMark.margin: 100])
        view.contentMarks([CardMark.margin: 60])
        view.layoutIfNeeded()
        XCTAssertEqual(scroll.contentOffset.y, offset)
        // At the top of the card: what comes is added below and nothing scrolls.
        scroll.contentOffset.y = -inset
        try bed.store.save(arrived)
        live.pageArrived(arrived)
        await until("the lines came again") { abs(scroll.contentSize.height - grown) < 1 }
        XCTAssertEqual(scroll.contentOffset.y, -inset, accuracy: 0.5)
        // Held: the page goes, but the card waits for the finger.
        let touch: Set<UITouch> = [UITouch()]
        scroll.tracker.touchesBegan(touch, with: UIEvent())
        XCTAssertTrue(controller.isHeld)
        try bed.store.remove(dayPage)
        live.pageRemoved(dayPage)
        try await Task.sleep(for: .seconds(0.4))
        XCTAssertEqual(scroll.contentSize.height, grown, accuracy: 1, "it waits while the card is held")
        scroll.tracker.touchesEnded(touch, with: UIEvent())
        XCTAssertFalse(controller.isHeld)
        await until("let go") { abs(scroll.contentSize.height - height) < 1 }
        controller.closeNow()
    }

    /// At the top of the card, with motion: the lines come below what is read and the margin under them slides down to its new place;
    /// it never goes up first, nor does anything above move.
    func testWhatStandsBelowAnArrivalSlidesDown() async throws {
        let window = try openWindow()
        let events = side
        let live = ReliefCardLive()
        let (controller, scroll, margin) = try await openCard(events, live: live, in: window, lines: 1, motion: true)
        let box = try middle(of: "e@1", dayLayout(events).timedBoxes)
        let arrived = page(dayPage, [line("a", at: box), line("b", at: CGPoint(x: box.x, y: box.y + 20))])
        func place() -> CGFloat { margin.convert(margin.bounds, to: window).minY }
        // The card's top: its time and title, far above the arrival.
        let above = CGRect(x: 0, y: 0, width: window.bounds.width, height: scroll.convert(CGPoint(x: 0, y: 110), to: window).y)
        func top() throws -> [UInt8] {
            let format = UIGraphicsImageRendererFormat()
            format.scale = window.screen.scale
            format.preferredRange = .standard
            let image = try XCTUnwrap(UIGraphicsImageRenderer(bounds: above, format: format).image { _ in window.drawHierarchy(in: window.bounds, afterScreenUpdates: false) }.cgImage)
            var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
            let ctx = try XCTUnwrap(CGContext(data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: image.width * 4,
                                              space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return bytes
        }
        /// The furthest a channel of a pixel is from the other picture's (a glass edge is not drawn quite the same twice: 2 steps of 255 seen).
        func apart(_ one: [UInt8], _ two: [UInt8]) -> Int {
            one.count == two.count ? zip(one, two).reduce(0) { max($0, abs(Int($1.0) - Int($1.1))) } : 256
        }
        // The first card of a process is still coming out here now and then: the picture is taken once two in a row are the same.
        var picture = try top(), rests = false
        for _ in 0..<50 where !rests {
            try await Task.sleep(for: .seconds(0.1))
            let next = try top()
            rests = next == picture && controller.arrivalSlides
            picture = next
        }
        XCTAssertTrue(controller.arrivalSlides, "the card is still coming out after 5 s")
        XCTAssertTrue(rests, "the card's top is still changing 5 s after the card came out")
        let before = place(), height = scroll.contentSize.height
        let frames = Frames(place)
        try bed.store.save(arrived)
        live.pageArrived(arrived)
        await until("the lines came") { scroll.contentSize.height > height + 20 }
        let during = try top()
        try await Task.sleep(for: .seconds(0.6))
        frames.stop()
        let grown = scroll.contentSize.height - height
        XCTAssertEqual(place(), before + grown, accuracy: 1)
        let moves = zip(frames.places, frames.places.dropFirst()).map { $1 - $0 }
        XCTAssertGreaterThanOrEqual(moves.min() ?? 0, -0.5, "never up")
        XCTAssertGreaterThan(moves.filter { $0 > 0.1 }.count, 2, "it slides: \(frames.places)")
        XCTAssertLessThanOrEqual(apart(during, picture), 2, "nothing above moves")
        XCTAssertLessThanOrEqual(apart(try top(), picture), 2, "nothing above has moved")
        controller.closeNow()
    }

    /// The picture's room is as tall as the picture, before it is drawn, and never larger than it asks for.
    func testAPicturesRoomIsItsSize() throws {
        for (width, height, large) in [(40, 20, false), (900, 60, false), (120, 900, false), (900, 900, true)] as [(CGFloat, CGFloat, Bool)] {
            var stroke = CardMarginBed.stroke("s", cell: .grid, x: 100, y: 100)
            stroke.points[2].x = 100 + width
            stroke.points[2].y = 100 + height
            let group = CardInkGroup(pageId: dayPage, source: .day, strokes: [stroke])
            let room = CardPictureRoom.picture(of: group.strips, width: 680, large: large)
            let picture = try XCTUnwrap(CardInk.picture(group, width: 680, large: large, scale: 1))
            XCTAssertEqual(picture.size, room, "\(width)×\(height)")
            XCTAssertLessThanOrEqual(room.width, 680)
            XCTAssertLessThanOrEqual(room.height, large ? 680 : 408)
        }
        XCTAssertEqual(CardPictureRoom.picture(of: [], width: 680, large: false), .zero)
    }

    /// A few words are shown about as large as they were written, never blown up to the card's width; a tall empty stretch between lines
    /// is folded (the lines stay readable and what stood under what still does), a short one is not.
    func testAPictureIsNeverBlownUpNorMostlyEmpty() throws {
        let words = CGRect(x: 100, y: 100, width: 60, height: 20)
        let small = try XCTUnwrap(CardPictureLayout.make([words], width: 680, large: false))
        XCTAssertEqual(small.zoom, 2)
        XCTAssertEqual(small.size, CGSize(width: 168, height: 88), "the words and 12 lu around them, twice as large")
        XCTAssertEqual(CardPictureLayout.make([words], width: 680, large: true)?.zoom, 3, "「このページ」")
        // 8:00 and 18:00 of a week, 80 lu an hour.
        let morning = CGRect(x: 10, y: 640, width: 120, height: 30), evening = CGRect(x: 60, y: 1440, width: 100, height: 40)
        let strips = CardPictureLayout.strips([evening, morning])
        XCTAssertEqual(strips, [CGRect(x: 10, y: 640, width: 150, height: 30), CGRect(x: 10, y: 1440, width: 150, height: 40)])
        let folded = try XCTUnwrap(CardPictureLayout.make(strips, width: 342, large: false))
        XCTAssertEqual(folded.zoom, 342.0 / 174, accuracy: 0.001)
        XCTAssertEqual(folded.size.height, (54 + 64) * folded.zoom, accuracy: 1)
        XCTAssertEqual(CardPictureLayout.strips([morning, morning.offsetBy(dx: 0, dy: 30 + CardPictureLayout.foldAbove)]).count, 1)
        XCTAssertEqual(CardPictureLayout.strips([]), [])
        // The picture of folded lines has both, one under the other.
        var above = CardMarginBed.stroke("above", cell: .grid, x: 100, y: 100), below = CardMarginBed.stroke("below", cell: .grid, x: 100, y: 1200)
        for i in above.points.indices { above.points[i].y = 100; below.points[i].y = 1200 }
        let group = CardInkGroup(pageId: dayPage, source: .day, strokes: [below, above])
        XCTAssertEqual(group.strips.count, 2)
        let drawn = try XCTUnwrap(CardInk.picture(group, width: 342, large: false, scale: 1))
        XCTAssertEqual(drawn.size, CardPictureRoom.picture(of: group.strips, width: 342, large: false))
        let image = try XCTUnwrap(drawn.image.cgImage)
        func inked(_ rows: Range<Int>) throws -> Bool {
            let part = try XCTUnwrap(image.cropping(to: CGRect(x: 0, y: rows.lowerBound, width: image.width, height: rows.count)))
            var bytes = [UInt8](repeating: 0, count: part.width * part.height * 4)
            let ctx = CGContext(data: &bytes, width: part.width, height: part.height, bitsPerComponent: 8, bytesPerRow: part.width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            ctx?.draw(part, in: CGRect(x: 0, y: 0, width: part.width, height: part.height))
            return stride(from: 3, to: bytes.count, by: 4).contains { bytes[$0] > 128 }
        }
        XCTAssertTrue(try inked(4..<(image.height / 2 - 4)), "the line above")
        XCTAssertTrue(try inked((image.height / 2 + 4)..<(image.height - 4)), "the line below")
    }
}
