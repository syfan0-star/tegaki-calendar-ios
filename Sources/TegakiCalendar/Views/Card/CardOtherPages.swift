import Combine
import InkModel
import Layout
import SwiftUI

// 1.8 (docs/R1_8_CONTRACT.md §3.9 「読み方」, 0r-25, L306 2): the pages a card reads that are not open on the screen.
//
// An event's card shows the lines near its box on the week page (of the current week start) and on the day page. One of the two
// is open; the other one is read from its file: one page, read only, off the main actor. Where the event's box stands on that page
// comes from the screen's own way to the Kit's layout engines (`CalendarRootScreen.makePaper`) with the events that page itself
// would show, so events side by side stand in the same columns as on the paper: the screen's own events when its pages hold all the
// days of that page (`ReliefCardValues.shownEvents`), else the calendar's, asked once the card has turned over (`pageEvents`: EventKit
// answers on the main actor). A page that was never written asks for nothing. A day's card reads every page of its day the same way
// (`CardInkPages.ids`).
//
// `CardPageReader` does the reading for one face: the open pages' lines are there at once, the others when they are read. Nothing
// read before 「全て消す」, before the account question or before the face went is shown (`passes`); a page that iCloud brings or
// deletes while the card shows, or this device writes, is read again; what arrives waits while a finger or the Pencil is on the
// card, and what is being read stays where it is (`CardMark`, `CardAnchor`).

/// A page an event's card reads though it is not open: its form, its day and its id.
struct CardNearPage: Equatable, Sendable {
    /// `.week` or `.day`.
    var kind: PageKind
    var focus: DayKey
    var pageId: String

    /// The week page (under `weekStart`) and the day page of the event's day, those of them that are not among `open`. The event's
    /// day is the day of its first box on the open pages (an event over midnight whose first day is on another week), else the
    /// day it starts. An all-day event has no box, so nothing is read for it.
    static func toRead(event id: String, start: Date, allDay: Bool, open: [(page: InkPage, layout: ReliefNearPage)],
                       weekStart: WeekStart, calendar: Calendar = DayKey.deviceCalendar) -> [CardNearPage] {
        guard !allDay else { return [] }
        let day = open.lazy.compactMap { near in near.layout.timedBoxes.first { $0.eventId == id }?.day }.first
            ?? DayKey(start, calendar: calendar)
        let opened = Set(open.map(\.page.pageId))
        return [PageKind.week, .day].map { kind in
            CardNearPage(kind: kind, focus: day, pageId: PageNavigation.pageId(kind, focus: day, weekStart: weekStart))
        }.filter { !opened.contains($0.pageId) }
    }
}

extension ReliefNearPage {
    var timedBoxes: [TimedEventBox] {
        switch self {
        case .week(let layout): return layout.timedBoxes
        case .day(let layout): return layout.timedBoxes
        }
    }
}

/// What one page gives an event's card: the lines near its box and the items on it.
struct CardNearRead: Equatable, Sendable {
    var pageId: String
    var ink: CardInkGroup?
    var items: [CardItem]

    init(event id: String, page: InkPage, layout: ReliefNearPage) {
        pageId = page.pageId
        ink = CardInk.nearEvent(id, page: page, near: layout)
        items = CardItems.forEvent(id, pages: [(page, layout)])
    }

    /// Nothing of the event is on the page.
    var isEmpty: Bool { ink == nil && items.isEmpty }

    /// Those of `pages` that have something of the event, in their order.
    static func list(_ id: String, _ pages: [(page: InkPage, layout: ReliefNearPage)]) -> [CardNearRead] {
        pages.map { CardNearRead(event: id, page: $0.page, layout: $0.layout) }.filter { !$0.isEmpty }
    }
}

/// What the pages give a day's card: its lines, its items and their count (the day's events are counted by the card).
struct CardDayRead: Equatable, Sendable {
    var ink: CardInk
    var items: [CardItem]
    /// `DayContents` of the pages alone (no event counted).
    var pages: DayContents
    /// The events' margins with lines of the day that the card does not show (`CardMarginOrphans`): their event is on another day (it
    /// was moved, and its card there shows them), or whether it is has not been answered yet (`CardPageReader.lookForMoved`).
    var moved: Set<String> = []

    init(_ day: DayKey, pages: [InkPage], opener: InkGather.Opener, weekStart: WeekStart) {
        ink = CardInk.dayCard(day, pages: pages, opener: opener, weekStart: weekStart)
        items = CardItems.forDay(day, pages: pages, weekStart: weekStart)
        self.pages = DayContents.make(day: day.description, events: [], pages: pages)
    }

    /// The day's contents with `events` counted.
    func contents(of day: DayKey, events: [LayoutEvent]) -> DayContents {
        var out = pages
        let counted = DayContents.make(day: day.description, events: events, pages: [])
        out.timedEvents = counted.timedEvents
        out.allDayEvents = counted.allDayEvents
        out.inkPageIds.removeAll(where: moved.contains)
        return out
    }
}

/// Tells a reading that runs off the main actor that its card is closed: the pages not read yet are left (a card stepped past).
final class CardReadStop: @unchecked Sendable {
    private let lock = NSLock()
    private var on = false

    func stop() {
        lock.withLock { on = true }
    }

    var isStopped: Bool { lock.withLock { on } }
}

/// The reading of one face (see the top of the file). `ReliefCardContent` opens it when the face appears and closes it when the face
/// goes; a closed one never shows anything again.
@MainActor
final class CardPageReader: ObservableObject {
    /// The day card's content (the open pages' at first).
    @Published private(set) var day: CardDayRead?
    /// The event card's pages: the open ones first, then the ones read, so what comes later is added below.
    @Published private(set) var near: [CardNearRead] = []
    /// How many readings were shown and how many were thrown away (the tests).
    private(set) var shown = 0
    private(set) var dropped = 0

    private var subject: ReliefCardSubject?
    private var values: ReliefCardValues?
    /// The event's facts as its card read them last (when it starts, all-day or not).
    private var facts: EventCardFacts?
    /// `ReliefCardLive.marginEpoch` when the face appeared: 「全て消す」 or 「消して始める」 since shuts this face's reading for good.
    private var epoch = 0
    /// The account question was pending already when the face appeared (answered 「あとで」: the paper shows this device's pages, and
    /// so does the card). One that comes later shuts the reading.
    private var wasPending = false
    /// The pages an event's card reads, as last planned.
    private var eventPages: Set<String> = []
    /// The margins' page ids of the events on the card's day.
    private var dayEvents: Set<String> = []
    /// The day's other events' margins and whether an event on another day has them, as last answered.
    private var elsewhere: [String: Bool] = [:]
    /// The day card's first content, gathered when its first frame was made (`atOpening`).
    private var opening: CardDayRead?
    /// The open pages as the last reading had them (`strokesGone`).
    private var lastRead: [InkPage] = []
    private var closed = false
    private var running = false
    private var again = false
    private var listening: Set<AnyCancellable> = []
    private let stop = CardReadStop()

    // MARK: Opening and closing

    /// The face appeared: the open pages' content now, the others' when they are read. `facts`: an event card's event; `dayEvents`: the
    /// margins' page ids of a day card's events.
    func open(_ subject: ReliefCardSubject, facts: EventCardFacts? = nil, dayEvents: Set<String> = [], values: ReliefCardValues) {
        guard !closed, self.values == nil else { return }
        self.subject = subject
        self.facts = facts
        self.dayEvents = dayEvents
        self.values = values
        epoch = values.live.marginEpoch
        wasPending = values.discardMargin()
        listening = [values.live.pageChanged.sink { [weak self] pageId in self?.pageChanged(pageId) },
                     values.live.strokesGone.sink { [weak self] ids in self?.strokesGone(ids) }]
        showOpenPages()
        read()
    }

    /// The face went. A reading that still runs is thrown away when it ends.
    func close() {
        closed = true
        stop.stop()
        listening = []
        lastRead = []
        values = nil
        day = nil
        near = []
    }

    // MARK: What makes it read again

    /// The events (`facts`: the event as it is now), the items or the open pages changed, or the day index's table came: everything
    /// is read anew.
    func read(facts: EventCardFacts? = nil) {
        guard !closed, values != nil else { return }
        if let facts { self.facts = facts }
        if running {
            again = true
        } else {
            running = true
            Task { await run() }
        }
    }

    /// A day card's events changed (`dayEvents`: their margins' page ids now). In the same turn, a margin whose event came back is that
    /// event's, and one that lost its event is not shown until it is known where the event is; when the day has such a margin, that is
    /// asked again. The pages are the same.
    func eventsChanged(_ dayEvents: Set<String>) {
        guard !closed, values != nil else { return }
        self.dayEvents = dayEvents
        for id in dayEvents { elsewhere[id] = nil }
        guard let day else { return }
        apply(.day(day))
        if day.ink.eventMargins.contains(where: { !dayEvents.contains($0.pageId) }) { read() }
    }

    /// The items of `pageIds` changed (nil: of any page).
    func itemsChanged(_ pageIds: Set<String>?) {
        guard !closed, let values, pageIds?.contains(where: { reads($0, values: values) }) ?? true else { return }
        read()
    }

    private func pageChanged(_ pageId: String) {
        guard !closed, let values, reads(pageId, values: values) else { return }
        read()
    }

    /// 1.9: the last reading had one of these strokes: the card reads again.
    private func strokesGone(_ ids: [String]) {
        if lastRead.contains(where: { page in ids.contains { page.strokes[$0] != nil } }) { read() }
    }

    /// Is `pageId` one of the pages this card shows (open or read)?
    private func reads(_ pageId: String, values: ReliefCardValues) -> Bool {
        switch subject {
        case .day(let day, _):
            return dayIds(day, values: values).contains(pageId)
        case .event:
            return eventPages.contains(pageId) || values.near().contains { $0.page.pageId == pageId }
        case nil:
            return false
        }
    }

    // MARK: One reading

    private func run() async {
        defer { running = false }
        repeat {
            again = false
            guard passes, let values, let reading = reading(values) else { return }
            let answer = await reading()
            await untilLeftAlone(values)
            // Closed, erased or another account since the reading began: nothing of it is shown.
            guard passes else {
                dropped += 1
                return
            }
            // Something changed meanwhile: only the newer answer is shown.
            if again {
                dropped += 1
                continue
            }
            show(answer)
            await lookForMoved(values)
        } while again
    }

    /// A finger or the Pencil on the card: what came waits (a line being written must not move).
    private func untilLeftAlone(_ values: ReliefCardValues) async {
        while passes, values.live.host?.isHeld == true { try? await Task.sleep(for: .milliseconds(60)) }
    }

    /// The day's margins of other events, once the pages show: is their event on another day? Until it is answered they are not shown
    /// (what was answered before stays), so a moved event's handwriting never flashes up here.
    private func lookForMoved(_ values: ReliefCardValues) async {
        guard case .day(let day, _) = subject, let read = self.day else { return }
        let others = Set(read.ink.eventMargins.map(\.pageId)).subtracting(dayEvents)
        guard !others.isEmpty else { return }
        let found = await values.movedEventPages(others, day, stop)
        await untilLeftAlone(values)
        // Closed, or something changed meanwhile (then it is asked again).
        guard passes, !again else { return }
        for id in others { elsewhere[id] = found.contains(id) }
        guard let now = self.day else { return }
        apply(.day(now))
    }

    private func moved(_ margins: [CardInkGroup]) -> Set<String> {
        Set(margins.map(\.pageId)).subtracting(dayEvents).filter { elsewhere[$0] != false }
    }

    /// May this face still show what it reads: it is open, nothing was erased and no other account came since it appeared.
    private var passes: Bool {
        guard !closed, let values else { return false }
        return epoch == values.live.marginEpoch && (wasPending || !values.discardMargin())
    }

    private enum Answer: Sendable {
        case day(CardDayRead)
        case near([CardNearRead])
    }

    /// The reading of the shown card, made on the main actor and run off it; nil when the card has nothing to read.
    private func reading(_ values: ReliefCardValues) -> (() async -> Answer)? {
        let source = values.source, stop = stop
        switch subject {
        case .day(let day, _):
            let ids = dayIds(day, values: values)
            let open = values.openPages(), opener = values.opener, weekStart = values.weekStart
            lastRead = open
            return {
                let pages = await CardInkPages.read(ids: ids, open: open, source: source, stop: stop)
                return .day(await Task.detached(priority: .userInitiated) {
                    CardDayRead(day, pages: pages, opener: opener, weekStart: weekStart)
                }.value)
            }
        case .event(let id):
            let id = values.live.current(id)
            let open = values.near()
            lastRead = open.map(\.page)
            let pages = nearPages(id, values: values)
            eventPages = Set(pages.map(\.pageId))
            let now = values.now, weekStart = values.weekStart
            let events: @MainActor (CardNearPage) async -> [LayoutEvent] = { page in
                if let shown = values.shownEvents(page.kind, page.focus) { return shown }
                while !stop.isStopped, values.live.host?.isTurning == true { try? await Task.sleep(for: .milliseconds(30)) }
                return stop.isStopped ? [] : values.pageEvents(page.kind, page.focus)
            }
            return {
                var read = await Task.detached(priority: .userInitiated) { CardNearRead.list(id, open) }.value
                for page in pages where !stop.isStopped {
                    if let near = await Self.near(id, on: page, events: events, now: now, weekStart: weekStart, source: source) { read.append(near) }
                }
                return .near(read)
            }
        case nil:
            return nil
        }
    }

    /// The event's lines and items on one page read from its file: nil when there is no page or nothing of the event is on it.
    /// `events`: those of the page's days, asked for once there is a page.
    nonisolated static func near(_ id: String, on near: CardNearPage, events: @MainActor (CardNearPage) async -> [LayoutEvent], now: Date,
                                 weekStart: WeekStart, source: any MediaPageSource) async -> CardNearRead? {
        let page: (page: InkPage, bottoms: [CellKey: CGFloat])? = await Task.detached(priority: .userInitiated) {
            guard let data = source.pageJSON(near.pageId), let page = try? InkPageCodec.decode(data), page.pageId == near.pageId else { return nil }
            return (page, PaperItemsGrowth.screenBottoms(of: page, kind: near.kind))
        }.value
        guard let page else { return nil }
        let events = await events(near)
        guard let layout = await layout(near, bottoms: page.bottoms, events: events, now: now, weekStart: weekStart) else { return nil }
        let read = await Task.detached(priority: .userInitiated) { CardNearRead(event: id, page: page.page, layout: layout) }.value
        return read.isEmpty ? nil : read
    }

    /// The page's layout as the screen makes it when it opens the page.
    static func layout(_ near: CardNearPage, bottoms: [CellKey: CGFloat], events: [LayoutEvent], now: Date,
                       weekStart: WeekStart) -> ReliefNearPage? {
        let paper = CalendarRootScreen.makePaper(kind: near.kind, focus: near.focus, events: events, inkBottoms: bottoms, now: now,
                                                 holidays: HolidayChoice.current, weekStart: weekStart)
        switch paper {
        case .week(let content): return .week(content.layout)
        case .day(let content): return .day(content.layout)
        case .month, .year: return nil
        }
    }

    // MARK: What is read

    private func dayIds(_ day: DayKey, values: ReliefCardValues) -> [String] {
        CardInkPages.ids(forDay: day, weekStart: values.weekStart, table: values.tableNow() ?? values.table)
    }

    private func nearPages(_ id: String, values: ReliefCardValues) -> [CardNearPage] {
        guard let facts else { return [] }
        return CardNearPage.toRead(event: id, start: facts.start, allDay: facts.allDay, open: values.near(), weekStart: values.weekStart)
    }

    // MARK: Showing

    /// A day card's content before it reads: the open pages alone (their sessions' lines, the unsaved ones included), gathered once.
    func atOpening(_ day: DayKey, values: ReliefCardValues) -> CardDayRead {
        if let opening { return opening }
        let read = CardDayRead(day, pages: values.openPages(), opener: values.opener, weekStart: values.weekStart)
        opening = read
        return read
    }

    private func showOpenPages() {
        guard let values else { return }
        switch subject {
        case .day(let day, _):
            var read = atOpening(day, values: values)
            read.moved = moved(read.ink.eventMargins)
            self.day = read
            opening = nil
        case .event(let id):
            near = CardNearRead.list(values.live.current(id), values.near())
        case nil:
            break
        }
    }

    private func show(_ answer: Answer) {
        shown += 1
        apply(answer)
    }

    private func apply(_ answer: Answer) {
        let change: () -> Void
        switch answer {
        case .day(var read):
            read.moved = moved(read.ink.eventMargins)
            guard read != day else { return }
            change = { self.day = read }
        case .near(let read):
            guard read != near else { return }
            change = { self.near = read }
        }
        values?.live.host?.arrives()
        // What stands below the arrival slides down when it is in sight; what is being read never moves (`CardAnchor`).
        if values?.live.host?.arrivalSlides == true {
            withAnimation(.smooth(duration: MotionPlan.full.arrive), change)
        } else {
            change()
        }
    }
}

// MARK: - What is being read stays where it is

/// The parts of a card that tell the frame where they stand (`cardMark`): the tops of the gathered groups and of the parts below
/// them, in the content's points.
enum CardMark {
    static let space = "card-content"
    static let items = "items"
    static let details = "details"
    static let margin = "margin"
    static let end = "end"

    /// One group of handwriting.
    static func ink(_ pageId: String) -> String { "ink:" + pageId }
}

struct CardMarksKey: PreferenceKey {
    static let defaultValue: [String: CGFloat] = [:]
    static func reduce(value: inout [String: CGFloat], nextValue: () -> [String: CGFloat]) {
        value.merge(nextValue()) { a, _ in a }
    }
}

extension View {
    /// Tells the frame where this part of the card stands.
    func cardMark(_ id: String) -> some View {
        background(GeometryReader { proxy in
            Color.clear.preference(key: CardMarksKey.self, value: [id: proxy.frame(in: .named(CardMark.space)).minY])
        })
    }
}

/// How far the frame scrolls with its content when the parts of the content moved, so what is being read stays where it is. Pure.
enum CardAnchor {
    /// Of the part at the top of what the frame shows, this share of the view at least is still in sight: it is what is being read;
    /// with less left of it, the next part is【仮】.
    static let share: CGFloat = 0.25

    /// What the frame shows of the content (its points) and whether the margin has lines written since the card opened.
    struct View: Equatable {
        var top: CGFloat
        var height: CGFloat
        /// The content's height.
        var content: CGFloat
        var writing: Bool
    }

    /// The part that stays where it is on the screen (`marks`: where the parts stand). The margin while it is in sight and written, or
    /// when the card is scrolled to its end; else what is at the top of the view. nil: nothing has to be held (the top of the
    /// card, or its text above every part): what comes is added below.
    static func part(_ marks: [String: CGFloat], _ view: View) -> String? {
        let top = view.top, viewport = view.height
        let margin = marks[CardMark.margin].map { $0 < top + viewport } ?? false
        if margin, view.writing { return CardMark.margin }
        guard top > 1 else { return nil }
        if margin, top + viewport >= view.content - 1 { return CardMark.margin }
        let order = ordered(marks)
        if let next = order.first(where: { $0.value > top + 1 }), next.value < top + viewport * share { return next.key }
        return order.last { $0.value <= top + 1 }?.key
    }

    /// The move of the part that stays between `old` and `new`; when it went with its page, that of the next part, else of the one
    /// before.
    static func shift(old: [String: CGFloat], new: [String: CGFloat], _ view: View) -> CGFloat {
        guard let part = part(old, view), let was = old[part] else { return 0 }
        if let now = new[part] { return now - was }
        let order = ordered(old).filter { new[$0.key] != nil }
        guard let other = order.first(where: { $0.value >= was }) ?? order.last, let now = new[other.key] else { return 0 }
        return now - other.value
    }

    private static func ordered(_ marks: [String: CGFloat]) -> [(key: String, value: CGFloat)] {
        marks.sorted { $0.value != $1.value ? $0.value < $1.value : $0.key < $1.key }
    }
}
