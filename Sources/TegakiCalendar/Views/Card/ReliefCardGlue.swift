import InkModel
import Layout
import SwiftUI
import UIKit

// 1.8 integration glue (r18-w-int2; docs/R1_8_CONTRACT.md §2.1, 0r-84): what role F's card host shows
// (`FlipCardController.content`): role D's `DayCardView` / `EventCardView`, built from plain values, with role M's margin
// (`CardMarginView`) in their `margin:` slot. The screen hands the values when a face is made (`ReliefCardValues`); the pages a
// day card gathers are read when the face appears (`CardInkPages`), the event's facts for that event alone
// (`EventStoreModel.cardFacts`). The margin's session opens when the face appears and closes when it goes (written; thrown
// away while the account question is pending, as the screen's own page).

/// What the cards read of the screen.
struct ReliefCardValues {
    /// The events the screen holds (the day card takes those that touch its day).
    var events: [LayoutEvent]
    /// An event's card facts, read anew for that event (`EventStoreModel.cardFacts(eventId:)`).
    var facts: (String) -> EventCardFacts?
    var weekStart: WeekStart
    /// The page the card was opened over (`InkGather.Opener`).
    var opener: InkGather.Opener
    /// The pages open on the screen (their sessions' lines, the unsaved ones included).
    var openPages: [InkPage]
    /// The week or day page open on the screen with its layout (the event card's 「そばに書いたこと」 and items).
    var near: [(page: InkPage, layout: ReliefNearPage)]
    /// The device's pages (the day card reads the ones that are not open).
    var source: any MediaPageSource
    /// The day index's table once it is built (nil before).
    var table: ReliefDayTable?
    var imageSource: (any PaperItemImageSource)?
    var sync: SyncEngine
    var tool: CanvasTool
    var allowFinger: Bool
    var readOnly: Bool
    /// The card's form (`CardSize.isCompact`).
    var compact: Bool
    var holidayName: (DayKey) -> String?
    var now: Date
    /// Screenshot mode (the drawn sample maps).
    var sampleMap: Bool
    /// The card is an event's over a day's (「‹ 12月19日」), with the day's title.
    var backTitle: String?
    /// The host's steps (the day card's ‹ ›).
    var step: (CardStep) -> Void
    /// The margin is thrown away unsaved when its face goes (the account question is pending).
    var discardMargin: () -> Bool
}

/// The face of one card: role D's card of `subject`, with role M's margin.
struct ReliefCardContent: View {
    let subject: ReliefCardSubject
    let actions: ReliefCardActions
    let values: ReliefCardValues

    @StateObject private var margin = ReliefCardMarginHolder()
    @State private var pages: [InkPage]?
    @State private var dayFacts: [String: EventCardFacts] = [:]
    @State private var eventFacts: EventCardFacts?
    @State private var loaded = false

    var body: some View {
        content
            .task(id: subject) { await load() }
            .onDisappear { margin.close(discard: values.discardMargin()) }
    }

    @ViewBuilder
    private var content: some View {
        switch subject {
        case .day(let day, let pressed):
            dayCard(day, pressed: pressed)
        case .event(let id):
            if let facts = eventFacts {
                eventCard(id, facts: facts)
            } else {
                ReliefCardPlaceholder()
            }
        }
    }

    private func dayCard(_ day: DayKey, pressed: String?) -> some View {
        let pages = self.pages ?? values.openPages
        let contents = DayContents.make(day: day.description, events: values.events, pages: pages)
        let model = DayCardModel.make(day: day, events: values.events, facts: dayFacts, contents: contents,
                                      holidayName: values.holidayName(day), highlightId: pressed, now: values.now)
        let actions = self.actions
        let step = values.step
        return DayCardView(model: model,
                           ink: CardInk.dayCard(day, pages: pages, opener: values.opener, weekStart: values.weekStart),
                           items: CardItems.forDay(day, pages: pages, weekStart: values.weekStart),
                           imageSource: values.imageSource, sampleMap: values.sampleMap,
                           actions: DayCardActions(close: actions.close, previousDay: { step(.previous) }, nextDay: { step(.next) },
                                                   openDayPage: { actions.showDay(day) }, openEvent: actions.openEvent,
                                                   goToTime: { day, _ in actions.showDay(day) })) {
            ReliefCardMarginSlot(holder: margin, values: values)
        }
    }

    private func eventCard(_ id: String, facts: EventCardFacts) -> some View {
        let actions = self.actions
        return EventCardView(model: EventCardModel.make(facts, now: values.now),
                             nearby: values.near.compactMap { CardInk.nearEvent(id, page: $0.page, near: $0.layout) },
                             items: CardItems.forEvent(id, pages: values.near),
                             imageSource: values.imageSource, backTitle: values.backTitle, sampleMap: values.sampleMap,
                             actions: EventCardActions(close: actions.close, back: values.backTitle == nil ? nil : actions.back,
                                                       edit: { actions.edit(id) },
                                                       goToTime: { day, _ in actions.showDay(day) })) {
            ReliefCardMarginSlot(holder: margin, values: values)
        }
    }

    /// The face appeared: the facts and the pages are read, then the margin's session opens.
    private func load() async {
        guard !loaded else { return }
        loaded = true
        switch subject {
        case .day(let day, _):
            let start = day.startOfDay(), end = day.adding(days: 1).startOfDay()
            var facts: [String: EventCardFacts] = [:]
            for event in values.events where event.overlaps(start, end) {
                if let read = values.facts(event.id) { facts[event.id] = read }
            }
            dayFacts = facts
            margin.open(.day(day), sync: values.sync)
            let ids = CardInkPages.ids(forDay: day, weekStart: values.weekStart, table: values.table)
            pages = await CardInkPages.read(ids: ids, open: values.openPages, source: values.source)
        case .event(let id):
            let facts = values.facts(id)
            eventFacts = facts
            guard let facts else { return }
            let identity = CardEventIdentity(externalId: facts.externalId, itemId: facts.calendarItemIdentifier,
                                             occurrenceDate: facts.occurrenceDate ?? facts.start, timeZone: facts.timeZone,
                                             allDay: facts.allDay, repeats: facts.repeats, isSaved: facts.isSaved,
                                             startDay: DayKey(facts.start))
            // Before the event is saved there is no margin (RF-42): `event` gives nil.
            margin.open(CardMarginTarget.event(identity, deviceTimeZone: .current), sync: values.sync)
        }
    }
}

/// The margin's session and model while one face shows it (made when the face appears, never for a face built in the double
/// tap's wait and dropped).
@MainActor
final class ReliefCardMarginHolder: ObservableObject {
    @Published private(set) var model: CardMarginModel?
    /// Closed once: it never opens again.
    private var closed = false

    func open(_ target: CardMarginTarget?, sync: SyncEngine) {
        guard !closed, model == nil, let target else { return }
        let session = CardMarginSession(target: target, sync: sync)
        model = CardMarginModel(session: session, deviceId: UIDevice.current.identifierForVendor?.uuidString)
    }

    func close(discard: Bool) {
        closed = true
        guard let model else { return }
        if discard { model.closeWithoutSaving() } else { model.close() }
        self.model = nil
    }
}

/// The margin in a card's slot, as wide as the slot.
struct ReliefCardMarginSlot: View {
    @ObservedObject var holder: ReliefCardMarginHolder
    let values: ReliefCardValues
    @State private var width: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let model = holder.model, width > 0 {
                CardMarginView(model: model, width: width, compact: values.compact, tool: values.tool,
                               allowFinger: values.allowFinger, readOnly: values.readOnly)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GeometryReader { proxy in
            Color.clear
                .onAppear { width = proxy.size.width }
                .onChange(of: proxy.size.width) { _, new in width = new }
        })
    }
}
