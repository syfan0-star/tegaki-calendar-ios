import EventKit
import Layout
import XCTest
@testable import TegakiCalendar

// 1.8 (docs/R1_8_CONTRACT.md §3.10, 0r-27; role M): the search for the event of a margin that no event of its day has: which days are read
// and in which order, when it stops, what is kept of the answers. EventKit itself is not asked here (a test has no calendar access).

@MainActor
final class EventCardKeysTests: XCTestCase {
    private let day = DayKey(year: 2026, month: 12, day: 23)

    /// A calendar of margins' pages by day; notes the days asked for.
    private final class Calendar {
        var pages: [(day: DayKey, id: String)] = []
        var asked: [Range<DayKey>] = []
        var told = 0

        func events(_ from: DayKey, _ to: DayKey, _ next: (String) -> Bool) {
            asked.append(from..<to)
            for event in pages.sorted(by: { $0.day < $1.day }) where event.day >= from && event.day < to {
                told += 1
                if !next(event.id) { return }
            }
        }
    }

    func testTheDaysNearAreLookedThroughFirst() {
        let calendar = Calendar()
        calendar.pages = [(day.adding(days: 3), "ec-a"), (day.adding(days: 9), "ec-x"), (day.adding(days: 20), "ec-b"), (day.adding(days: 21), "ec-y")]
        XCTAssertEqual(EventCardKeys.found(["ec-a", "ec-b"], around: day, isStopped: { false }, events: calendar.events), ["ec-a", "ec-b"])
        XCTAssertEqual(calendar.asked, [day.adding(days: -35)..<day.adding(days: 70)], "all found: no further day is read")
        XCTAssertEqual(calendar.told, 3, "nor the events after the last one")
    }

    /// The parts leave no day out, overlap nowhere, and each is what EventKit answers in one question (less than four years).
    func testEveryDayAroundIsLookedThroughOnce() {
        let parts = EventCardKeys.reach.sorted { $0.lowerBound < $1.lowerBound }
        for (a, b) in zip(parts, parts.dropFirst()) { XCTAssertEqual(a.upperBound, b.lowerBound) }
        XCTAssertLessThanOrEqual(parts[0].lowerBound, -1_095, "three years back")
        XCTAssertGreaterThanOrEqual(parts[parts.count - 1].upperBound, 1_095, "and ahead")
        for part in parts { XCTAssertLessThan(part.count, 4 * 365) }
        XCTAssertTrue(EventCardKeys.reach[0].contains(0), "first the days around the day itself")
        for days in [-1_300, -399, -36, -35, 69, 70, 399, 400, 1_399] {
            let calendar = Calendar()
            calendar.pages = [(day.adding(days: days), "ec-a")]
            XCTAssertEqual(EventCardKeys.found(["ec-a", "ec-none"], around: day, isStopped: { false }, events: calendar.events), ["ec-a"], "\(days) days")
            XCTAssertEqual(calendar.asked.count, EventCardKeys.reach.count, "one is still missing")
        }
        let calendar = Calendar()
        calendar.pages = [(day.adding(days: 4_000), "ec-a")]
        XCTAssertEqual(EventCardKeys.found(["ec-a"], around: day, isStopped: { false }, events: calendar.events), [], "further than it looks: unlinked, as before")
    }

    /// The card closed: no answer (it is not "no event has it").
    func testAStoppedSearchHasNoAnswer() {
        let calendar = Calendar()
        calendar.pages = (0..<50).map { (day.adding(days: $0), "ec-\($0)") }
        XCTAssertNil(EventCardKeys.found(["ec-none"], around: day, isStopped: { true }, events: calendar.events))
        XCTAssertEqual(calendar.asked, [])
        XCTAssertNil(EventCardKeys.found(["ec-none"], around: day, isStopped: { calendar.told >= 10 }, events: calendar.events))
        XCTAssertEqual(calendar.told, 10, "in the middle of the events")
        XCTAssertEqual(calendar.asked.count, 1)
    }

    /// An event that is not saved has no margin, and the card's facts, the slab's and the search give one name.
    func testTheNameIsTheCards() throws {
        let store = EKEventStore()
        let event = EKEvent(eventStore: store)
        event.title = "new"
        event.startDate = day.startOfDay()
        event.endDate = day.startOfDay().addingTimeInterval(3_600)
        XCTAssertNil(EventCardKeys.key(of: event))
        XCTAssertNil(ReliefOwnFacts(event).cardPageId)
        let facts = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/TegakiCalendar/Calendar/EventCardFacts.swift"), encoding: .utf8)
        XCTAssertTrue(facts.contains("cardPageId = EventCardKeys.key(of: event)"), "made in one place from the event itself")
    }

    // MARK: The answers kept

    private final class Asked: @unchecked Sendable {
        private let lock = NSLock()
        private var list: [Set<String>] = []
        var all: [Set<String>] { lock.withLock { list } }
        func add(_ pages: Set<String>) { lock.withLock { list.append(pages) } }
    }

    func testAPageIsAskedForOnceUntilTheCalendarChanges() async {
        let asked = Asked()
        let search = EventMarginSearch { pages, _, hidden, _ in
            asked.add(pages)
            return hidden.isEmpty ? pages.intersection(["ec-a"]) : []
        }
        let stop = CardReadStop()
        var found = await search.moved(["ec-a", "ec-b"], from: day, hidden: [], stop: stop)
        XCTAssertEqual(found, ["ec-a"])
        found = await search.moved(["ec-a", "ec-b", "ec-c"], from: day, hidden: [], stop: stop)
        XCTAssertEqual(found, ["ec-a"])
        XCTAssertEqual(asked.all, [["ec-a", "ec-b"], ["ec-c"]])
        search.forget()
        found = await search.moved(["ec-a"], from: day, hidden: ["its calendar"], stop: stop)
        XCTAssertEqual(found, [], "its calendar is not shown any more: its card cannot be opened, so the day's card shows the handwriting")
        XCTAssertEqual(asked.all.count, 3)
    }

    /// The calendar changed, or the card closed, while the search ran: the answer is not kept.
    func testAnAnswerFromBeforeAChangeIsNotKept() async {
        let asked = Asked()
        let gate = DispatchSemaphore(value: 0)
        let search = EventMarginSearch { pages, _, _, stop in
            asked.add(pages)
            gate.wait()
            return stop.isStopped ? nil : pages
        }
        let stop = CardReadStop()
        let first = Task { await search.moved(["ec-a"], from: self.day, hidden: [], stop: stop) }
        while asked.all.isEmpty { try? await Task.sleep(for: .milliseconds(2)) }
        search.forget()
        gate.signal()
        var found = await first.value
        XCTAssertEqual(found, ["ec-a"], "this card's answer (it asks again for the change)")
        gate.signal()
        _ = await search.moved(["ec-a"], from: day, hidden: [], stop: stop)
        XCTAssertEqual(asked.all.count, 2)
        stop.stop()
        gate.signal()
        found = await search.moved(["ec-b"], from: day, hidden: [], stop: stop)
        XCTAssertEqual(found, [])
        gate.signal()
        found = await search.moved(["ec-b"], from: day, hidden: [], stop: CardReadStop())
        XCTAssertEqual(found, ["ec-b"], "a closed card's search left no answer behind")
    }

    // MARK: The model

    /// Screenshot mode's own events answer (one that was moved in the demo keeps its margin's name); without calendar access nothing is
    /// known of any page.
    func testTheModelsAnswers() async throws {
        let suite = "EventCardKeysTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let start = day.startOfDay().addingTimeInterval(10 * 3_600)
        let demo = LayoutEvent(id: "demo-1", title: "a", allDay: false, start: start, end: start.addingTimeInterval(3_600), colorHex: "#3366CC", calendarId: "demo-work")
        let model = EventStoreModel(defaults: defaults, screenshot: true, demoBook: DemoEventBook(events: [demo]))
        model.load(kind: .month, focus: day, weekStart: .monday)
        let page = try XCTUnwrap(model.cardFacts(eventId: "demo-1")?.cardPageId())
        let facts = try XCTUnwrap(model.facts(eventId: "demo-1"))
        let later = start.addingTimeInterval(9 * 86_400)
        _ = try model.move(eventId: "demo-1", expected: facts, start: later, end: later.addingTimeInterval(3_600))
        var found = await model.movedEventPages([page, "ec-none"], from: day, stop: CardReadStop())
        XCTAssertEqual(found, [page])
        let blind = EventStoreModel(defaults: defaults, screenshot: false)
        XCTAssertFalse(blind.status.canRead)
        found = await blind.movedEventPages([page], from: day, stop: CardReadStop())
        XCTAssertEqual(found, [])
    }

    /// The screen hands the model's search to the day's card, and a new reading of the calendar forgets the answers.
    func testTheWiring() throws {
        func code(_ path: String) throws -> String {
            try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Sources/TegakiCalendar/\(path)"), encoding: .utf8)
        }
        let screen = try code("Views/CalendarRootScreen.swift")
        XCTAssertEqual(screen.components(separatedBy: "movedEventPages: { await model.movedEventPages($0, from: $1, stop: $2) }").count, 2)
        XCTAssertTrue(try code("Views/Card/ReliefCardGlue.swift").contains("ink: read.ink, moved: read.moved,"), "the card gets the reader's answer")
        let model = try code("Calendar/EventStoreModel.swift")
        let reload = try XCTUnwrap(model.range(of: "    func reload() {"))
        XCTAssertTrue(model[reload.upperBound...].prefix(400).contains("marginSearch.forget()"))
    }
}
