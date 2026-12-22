import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit

// 1.8 integration glue (r18-w-int2; docs/R1_8_CONTRACT.md §2.1, §3.5–§3.7, §3.10, 0r-84): what role F's card host shows
// (`FlipCardController.content`): role D's `DayCardView` / `EventCardView` in their hosted form (the frame's `CardScrollView`
// scrolls; the frame's header holds the grip, ×, ‹ › and 「‹ 12月19日」), built from plain values, with role M's margin
// (`CardMarginView`) in their `margin:` slot. The screen hands the values when a face is made (`ReliefCardValues`) and keeps
// what changes while a card shows in one object (`ReliefCardLive`: the tool, 「指でも書く」, read only, the events' revision,
// the open margins). The pages a day card gathers are read when the face appears (`CardInkPages`), the event's facts for that
// event alone (`EventStoreModel.cardFacts`), again when the events change. The margin's session opens when the face appears and
// closes when it goes (written; thrown away while the account question is pending and after 「全て消す」, as the screen's own
// page); iCloud's updates and deletions of its page reach it, and the screen's boundaries write it.

/// What the cards read of the screen while a card shows (the screen keeps one, `@StateObject`).
@MainActor
final class ReliefCardLive: ObservableObject {
    /// The screen's tool, 「指でも書く」 and read only: the margin follows them while the card shows (§3.10 RP-11, §3.5).
    @Published var tool: CanvasTool = .ink(InkPresets.defaultPen)
    @Published var allowFinger = false
    @Published var readOnly = false
    /// Moves on when the screen's events changed (an edit saved): the shown card reads its facts again (§3.5 「シートの間」).
    @Published private(set) var eventsRevision = 0
    /// Moves on at 「全て消す」: a margin opened before it is thrown away unsaved when it closes (§3.5 「止める時」).
    private(set) var marginEpoch = 0
    /// The card's host (the margin's canvas goes to its scroll; the event card's read bar follows its scroll).
    weak var host: FlipCardController?
    /// A margin opened: the screen's one line of ↶ ↷ takes it (`ScreenUndoLine`, S8).
    var onMargin: ((CardMarginModel) -> Void)?
    /// The margins open now (at most one per face: a day's card and an event's card over it).
    private var margins: [ObjectIdentifier: WeakMargin] = [:]

    private struct WeakMargin {
        weak var holder: ReliefCardMarginHolder?
    }

    init() {}

    func eventsChanged() {
        eventsRevision &+= 1
    }

    func register(_ holder: ReliefCardMarginHolder) {
        margins[ObjectIdentifier(holder)] = WeakMargin(holder: holder)
    }

    func unregister(_ holder: ReliefCardMarginHolder) {
        margins[ObjectIdentifier(holder)] = nil
    }

    var openMargins: [ReliefCardMarginHolder] {
        margins.values.compactMap(\.holder)
    }

    /// `SyncEngine.onRemoteUpdate`: a page that came from iCloud; an open margin of that page takes it.
    func pageArrived(_ page: InkPage) {
        for holder in openMargins { holder.arrived(page) }
    }

    /// `SyncEngine.onRemoteDelete`: another device's 「全て消す」 deleted a page; an open margin of that page empties.
    func pageRemoved(_ pageId: String) {
        for holder in openMargins { holder.removed(pageId) }
    }

    /// A boundary of the screen (the app goes to the background): what the margins wrote is saved now.
    func saveMargins() {
        for holder in openMargins { holder.saveNow() }
    }

    /// 「全て消す」: the open margins are thrown away unsaved, and so is any margin that closes after it but opened before.
    func discardMargins() {
        marginEpoch &+= 1
        for holder in openMargins { holder.close(discard: true) }
    }

    private var boundaries: [NSObjectProtocol] = []

    /// The app's boundaries, heard here (the screen keeps its three watches of the scene phase, `EventFetchWiringTests`): the
    /// open margins are written when the app resigns active, and the day index's table too when it goes to the background.
    func followBoundaries(index: ReliefDayIndex, center: NotificationCenter = .default) {
        guard boundaries.isEmpty else { return }
        boundaries.append(center.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.saveMargins() }
        })
        boundaries.append(center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self, weak index] _ in
            MainActor.assumeIsolated {
                self?.saveMargins()
                index?.writeNow()
            }
        })
    }
}

/// What the cards read of the screen.
struct ReliefCardValues {
    /// The events the screen holds now (the day card takes those that touch its day; read again when the events change).
    var events: () -> [LayoutEvent]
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
    /// What changes while the card shows (the tool, 「指でも書く」, read only, the events' revision, the open margins).
    var live: ReliefCardLive
    /// The card's form (`CardSize.isCompact`).
    var compact: Bool
    var holidayName: (DayKey) -> String?
    var now: Date
    /// Screenshot mode (the drawn sample maps).
    var sampleMap: Bool
    /// The host's steps (the frame's ‹ › step the cards; the day card's own ‹ › are not shown in the frame).
    var step: (CardStep) -> Void
    /// The margin is thrown away unsaved when its face goes (the account question is pending).
    var discardMargin: () -> Bool
    /// The margin refused new lines at its page's budget (the count of its lines; the paper's refusal notice).
    var budgetFull: (Int) -> Void = { _ in }
    /// The margin's page could not be saved (the screen's 「手書きを保存できませんでした」).
    var saveFailed: (String) -> Void = { _ in }
}

/// The face of one card: role D's card of `subject` in its hosted form, with role M's margin. Tells the frame its height (the
/// frame scrolls it) and the pressed event's place.
struct ReliefCardContent: View {
    let subject: ReliefCardSubject
    let actions: ReliefCardActions
    let values: ReliefCardValues

    @ObservedObject private var live: ReliefCardLive
    @StateObject private var margin = ReliefCardMarginHolder()
    @StateObject private var progress = CardReadProgress()
    @State private var pages: [InkPage]?
    @State private var events: [LayoutEvent] = []
    @State private var dayFacts: [String: EventCardFacts] = [:]
    @State private var eventFacts: EventCardFacts?
    @State private var loaded = false

    init(subject: ReliefCardSubject, actions: ReliefCardActions, values: ReliefCardValues) {
        self.subject = subject
        self.actions = actions
        self.values = values
        _live = ObservedObject(wrappedValue: values.live)
    }

    var body: some View {
        VStack(spacing: 0) {
            content
                .fixedSize(horizontal: false, vertical: true)
                .background(GeometryReader { proxy in
                    Color.clear.preference(key: ReliefCardHeightKey.self, value: proxy.size.height)
                })
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onPreferenceChange(ReliefCardHeightKey.self) { height in actions.contentHeight(height) }
        .task(id: subject) { await load() }
        .onChange(of: live.eventsRevision) { reread() }
        .onAppear { followScroll() }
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
        let events = loaded ? self.events : values.events()
        let contents = DayContents.make(day: day.description, events: events, pages: pages)
        let model = DayCardModel.make(day: day, events: events, facts: dayFacts, contents: contents,
                                      holidayName: values.holidayName(day), highlightId: pressed, now: values.now)
        let actions = self.actions
        let values = self.values
        return DayCardView(model: model,
                           ink: CardInk.dayCard(day, pages: pages, opener: values.opener, weekStart: values.weekStart),
                           items: CardItems.forDay(day, pages: pages, weekStart: values.weekStart),
                           imageSource: values.imageSource, sampleMap: values.sampleMap,
                           actions: DayCardActions(close: actions.close, previousDay: { values.step(.previous) },
                                                   nextDay: { values.step(.next) }, openDayPage: { actions.showDay(day) },
                                                   openEvent: actions.openEvent, goToTime: { day, _ in actions.showDay(day) },
                                                   reveal: actions.reveal),
                           chrome: .hosted) {
            ReliefCardMarginSlot(holder: margin, live: live, compact: values.compact)
        }
    }

    private func eventCard(_ id: String, facts: EventCardFacts) -> some View {
        let actions = self.actions
        let values = self.values
        return EventCardView(model: EventCardModel.make(facts, now: values.now),
                             nearby: values.near.compactMap { CardInk.nearEvent(id, page: $0.page, near: $0.layout) },
                             items: CardItems.forEvent(id, pages: values.near),
                             imageSource: values.imageSource, backTitle: nil, sampleMap: values.sampleMap,
                             actions: EventCardActions(close: actions.close, back: nil, edit: { actions.edit(id) },
                                                       goToTime: { day, _ in actions.showDay(day) }),
                             chrome: .hosted, progress: progress) {
            ReliefCardMarginSlot(holder: margin, live: live, compact: values.compact)
        }
    }

    /// The event card's read bar follows the frame's scroll (the day card has none).
    private func followScroll() {
        guard case .event = subject else {
            live.host?.onScroll = nil
            return
        }
        live.host?.onScroll = { [weak progress] position in
            progress?.update(offset: position.offset, viewport: position.viewport, content: position.content)
        }
    }

    /// The face appeared: the facts and the pages are read, then the margin's session opens.
    private func load() async {
        guard !loaded else { return }
        loaded = true
        events = values.events()
        switch subject {
        case .day(let day, _):
            dayFacts = readDayFacts(day)
            margin.open(.day(day), values: values)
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
            margin.open(CardMarginTarget.event(identity, deviceTimeZone: .current), values: values)
        }
    }

    /// The events changed while the card shows (an edit saved): the facts are read again; the margin stays.
    private func reread() {
        guard loaded else { return }
        events = values.events()
        switch subject {
        case .day(let day, _):
            dayFacts = readDayFacts(day)
        case .event(let id):
            if let facts = values.facts(id), facts != eventFacts { eventFacts = facts }
        }
    }

    private func readDayFacts(_ day: DayKey) -> [String: EventCardFacts] {
        let start = day.startOfDay(), end = day.adding(days: 1).startOfDay()
        var facts: [String: EventCardFacts] = [:]
        for event in events where event.overlaps(start, end) {
            if let read = values.facts(event.id) { facts[event.id] = read }
        }
        return facts
    }
}

/// The face's height as it lays itself out (the frame scrolls it).
private struct ReliefCardHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// The margin's session and model while one face shows it (made when the face appears, never for a face built in the double
/// tap's wait and dropped).
@MainActor
final class ReliefCardMarginHolder: ObservableObject {
    @Published private(set) var model: CardMarginModel?
    /// Closed once: it never opens again.
    private var closed = false
    private weak var live: ReliefCardLive?
    /// `ReliefCardLive.marginEpoch` when it opened: a 「全て消す」 since throws it away.
    private var epoch = 0

    func open(_ target: CardMarginTarget?, values: ReliefCardValues) {
        guard !closed, model == nil, let target else { return }
        let live = values.live
        self.live = live
        epoch = live.marginEpoch
        let session = CardMarginSession(target: target, sync: values.sync)
        session.onSaveFailed = values.saveFailed
        let model = CardMarginModel(session: session, deviceId: UIDevice.current.identifierForVendor?.uuidString)
        model.onBudgetFull = { count in values.budgetFull(count) }
        // The margin's canvas goes to the frame's scroll (「指でも書く」 and the Pencil's own touches, §3.5).
        model.onCanvas = { [weak live] canvas, attached in
            guard let live, let host = live.host else { return }
            if attached {
                host.setMargin(canvas, fingerWrites: live.allowFinger)
            } else {
                host.marginGone(canvas)
            }
        }
        self.model = model
        live.register(self)
        live.onMargin?(model)
    }

    func close(discard: Bool) {
        closed = true
        live?.unregister(self)
        guard let model else { return }
        if discard || epoch != live?.marginEpoch {
            model.closeWithoutSaving()
        } else {
            model.close()
        }
        self.model = nil
    }

    func arrived(_ page: InkPage) {
        guard let model, page.pageId == model.session.pageId else { return }
        if model.session.applyRemote(page) { model.refreshFromSession() }
    }

    func removed(_ pageId: String) {
        guard let model, pageId == model.session.pageId else { return }
        if model.session.remoteDeleted(pageId) { model.refreshFromSession() }
    }

    func saveNow() {
        model?.session.saveNow()
    }
}

/// The margin in a card's slot, as wide as the slot, with the screen's tool, 「指でも書く」 and read only as they are now.
struct ReliefCardMarginSlot: View {
    @ObservedObject var holder: ReliefCardMarginHolder
    @ObservedObject var live: ReliefCardLive
    let compact: Bool
    @State private var width: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let model = holder.model, width > 0 {
                CardMarginView(model: model, width: width, compact: compact, tool: live.tool, allowFinger: live.allowFinger,
                               readOnly: live.readOnly)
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
