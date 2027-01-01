import Combine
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
// the open margins). The pages a card gathers are read when the face appears (`CardPageReader`: the day's pages, the page of the
// other form an event's box is on), the event's facts for that event alone (`EventStoreModel.cardFacts`), again when the events
// change. The margin's session opens when the face appears and
// closes when it goes (written; thrown away while the account question is pending and after 「全て消す」, as the screen's own
// page); iCloud's updates and deletions of its page reach it, and the screen's boundaries write it. Its lines are taken back
// with ↶ ↷ above it and ⌘Z (one row, `SurfaceUndoBook`). A card follows its event when an edit gives it another id
// (`ReliefCardLive.successor`), and reads its pages again when their items change (the label sheet over the card) and when iCloud
// or this device writes one of them.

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
    /// ↶ ↷ while a card shows (§3.10): one row of the surfaces. Today the open margins (the paper and the band join with role B:
    /// under the card's curtain only the card is written).
    let undoBook = SurfaceUndoBook()
    /// Moves on when the row changed: the buttons ↶ ↷ above the margin follow it.
    @Published private(set) var undoRevision = 0
    /// Who registered a surface last (a face that goes after the next one came leaves the next one's undo alone).
    private var undoOwners: [UndoSurface: ObjectIdentifier] = [:]
    /// The events of the card that got another id while it shows (old → now; `follow`).
    private var links: [String: String] = [:]
    /// The card margin's page id of an event whose card was read (`EventCardFacts.cardPageId`): the same event under a new id.
    private var pageIds: [String: String] = [:]
    /// The events as the shown card last read them.
    private(set) var knownEvents: Set<String> = []
    /// The page of the label whose sheet was opened from a card last: only that page may be edited without being open
    /// (`ReliefLabelPage`). Kept when the card closes: the sheet may still be up, and 1.7's undo of the label comes after.
    var labelPageId: String?
    /// The light on the paper after the card gave way to a page (one at a time).
    var lightTask: Task<Void, Never>?
    /// The margins open now (at most one per face: a day's card and an event's card over it).
    private var margins: [ObjectIdentifier: WeakMargin] = [:]

    /// The id of a page whose file changed (iCloud brought or deleted it, this device wrote it): the shown card reads it again when it
    /// is one of its pages (`CardPageReader`).
    let pageChanged = PassthroughSubject<String, Never>()
    /// 1.9: strokes (the ids) that were no handwriting, a tap's dots, went from an open page: a card that shows one of them all the same reads
    /// its pages again (`CardPageReader`).
    let strokesGone = PassthroughSubject<[String], Never>()

    private struct WeakMargin {
        weak var holder: ReliefCardMarginHolder?
    }

    init() {}

    func eventsChanged() {
        eventsRevision &+= 1
    }

    /// Moves on when the items of a page that is not open changed (`ReliefLabelPage`; the open pages' tell `PaperItemsBoard`).
    @Published private(set) var itemsRevision = 0

    func itemsChanged() {
        itemsRevision &+= 1
    }

    // MARK: The card's event under a new id (§3.5 「シートの間」)

    /// The card read the screen's events.
    func read(events: [LayoutEvent]) {
        knownEvents = Set(events.map(\.id))
    }

    /// The card read its event's facts.
    func read(event id: String, cardPageId: String?) {
        pageIds[id] = cardPageId
    }

    /// The id the card's event has now.
    func current(_ id: String) -> String {
        links[id] ?? id
    }

    /// The event `old` of the card, gone from the screen's events, under its new id (its time or its day moved: the layout id
    /// is `calendarItemIdentifier@start`): the one event that came since the card read them and has the same margin's page
    /// (`cardPageId` of an id). nil when none or more than one has it (the event was deleted, or left the screen's pages).
    func successor(of old: String, among events: [LayoutEvent], cardPageId: (String) -> String?) -> String? {
        guard let wanted = pageIds[old] else { return nil }
        let came = Set(events.map(\.id)).subtracting(knownEvents)
        let same = came.filter { cardPageId($0) == wanted }
        return same.count == 1 ? same.first : nil
    }

    func follow(_ old: String, to new: String) {
        for (id, now) in links where now == old { links[id] = new }
        links[old] = new
        links[new] = nil
        pageIds[new] = pageIds[old]
    }

    /// No card shows: what belonged to it is forgotten.
    func cardClosed() {
        links = [:]
        pageIds = [:]
    }

    // MARK: ↶ ↷

    func registerUndo(_ surface: UndoSurface, owner: AnyObject, _ handlers: SurfaceUndoHandlers) {
        undoOwners[surface] = ObjectIdentifier(owner)
        undoBook.register(surface, handlers)
        undoChanged()
    }

    func unregisterUndo(_ surface: UndoSurface, owner: AnyObject) {
        guard undoOwners[surface] == ObjectIdentifier(owner) else { return }
        undoOwners[surface] = nil
        undoBook.unregister(surface)
        undoChanged()
    }

    func wrote(on surface: UndoSurface) {
        undoBook.wrote(on: surface)
        undoChanged()
    }

    private func undoChanged() {
        undoRevision &+= 1
    }

    var canUndo: Bool { !readOnly && undoBook.canUndo }
    var canRedo: Bool { !readOnly && undoBook.canRedo }

    func undo() {
        guard !readOnly else { return }
        undoBook.undo()
        undoChanged()
    }

    func redo() {
        guard !readOnly else { return }
        undoBook.redo()
        undoChanged()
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

    /// `SyncEngine.onRemoteUpdate`: a page that came from iCloud; an open margin of that page takes it, a card that shows the
    /// page's lines reads it again.
    func pageArrived(_ page: InkPage) {
        for holder in openMargins { holder.arrived(page) }
        pageChanged.send(page.pageId)
    }

    /// `PageSlot.didWrite`: this device wrote a page (a window that still closes writes a moment after the card opened). The cards'
    /// own margins are not read again.
    func pageWritten(_ page: InkPage) {
        guard ![.dayCard, .eventCard].contains(InkGather.place(of: page.pageId)) else { return }
        pageChanged.send(page.pageId)
    }

    /// `SyncEngine.onRemoteDelete`: another device's 「全て消す」 deleted a page; an open margin of that page empties.
    func pageRemoved(_ pageId: String) {
        for holder in openMargins { holder.removed(pageId) }
        pageChanged.send(pageId)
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
    /// The pages open on the screen (their sessions' lines, the unsaved ones included), as they are when asked.
    var openPages: () -> [InkPage]
    /// The week and day pages open on the screen with their layouts (the one page, or every page of the window; the event card's
    /// 「そばに書いたこと」 and items), as they are when asked.
    var near: () -> [(page: InkPage, layout: ReliefNearPage)]
    /// The events the week or the day page of a day shows when the screen opens it: the event card lays out the page that is not open
    /// with them (`CardPageReader`). `shownEvents`: out of the screen's own, when its pages hold every day of that page (else nil);
    /// `pageEvents`: from the calendar (`EventStoreModel.eventsForCard(from:to:)`).
    var shownEvents: (PageKind, DayKey) -> [LayoutEvent]? = { _, _ in nil }
    var pageEvents: (PageKind, DayKey) -> [LayoutEvent] = { _, _ in [] }
    /// Of a day's events' margins that no event of the day has, those whose event is on another day (`EventStoreModel.movedEventPages`).
    var movedEventPages: @MainActor (Set<String>, DayKey, CardReadStop) async -> Set<String> = { _, _, _ in [] }
    /// The device's pages (the day card reads the ones that are not open).
    var source: any MediaPageSource
    /// The day index's table once it is built (nil before).
    var table: ReliefDayTable?
    /// The same as it is when asked (it may be built, or have taken a page of iCloud's, since the face was made); nil: `table`.
    var tableNow: () -> ReliefDayTable? = { nil }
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
    /// The Pencil touched the read-only margin (the paper's notice, once in 2 s, §3.5).
    var blockedInput: () -> Void = {}
    /// The photos, the documents and the labels of the card (1.7's ways, §3.8).
    var items = CardItemActions()
}

/// The face of one card: role D's card of `subject` in its hosted form, with role M's margin. Tells the frame its height (the
/// frame scrolls it) and the pressed event's place.
struct ReliefCardContent: View {
    let subject: ReliefCardSubject
    let actions: ReliefCardActions
    let values: ReliefCardValues
    /// The events as the face was made (its first frame draws from them; `load` reads them again when it appears).
    let opening: [LayoutEvent]

    @ObservedObject private var live: ReliefCardLive
    @StateObject private var margin = ReliefCardMarginHolder()
    @StateObject private var progress = CardReadProgress()
    /// The gathered handwriting and items (§3.8, §3.9): the open pages' and the read ones'.
    @StateObject private var reader = CardPageReader()
    @State private var events: [LayoutEvent] = []
    @State private var dayFacts: [String: EventCardFacts] = [:]
    @State private var eventFacts: EventCardFacts?
    @State private var loaded = false

    init(subject: ReliefCardSubject, actions: ReliefCardActions, values: ReliefCardValues, opening: [LayoutEvent] = []) {
        self.subject = subject
        self.actions = actions
        self.values = values
        self.opening = opening
        _live = ObservedObject(wrappedValue: values.live)
    }

    var body: some View {
        VStack(spacing: 0) {
            content
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }, action: { height in actions.contentHeight(height) })
                .coordinateSpace(name: CardMark.space)
            Spacer(minLength: 0)
        }
        // `minHeight: 0`: content taller than its face (until the frame lays it out again) hangs from the top, never centered.
        .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .top)
        .onPreferenceChange(CardMarksKey.self) { marks in actions.contentMarks(marks) }
        .task(id: subject) { load() }
        .onChange(of: live.eventsRevision) { reread() }
        // An item of a page changed while the card shows (its label's words edited, §3.8; iCloud brought one): the pages are read
        // again. The margin stays.
        .onReceive(NotificationCenter.default.publisher(for: PaperItemsBoard.didChange)) { note in
            reader.itemsChanged(note.userInfo?[PaperItemsBoard.pageIdsKey] as? Set<String>)
        }
        .onChange(of: live.itemsRevision) { reader.read() }
        // The day index's table was built while the card showed: the events' margins of the day are found now.
        .onReceive(NotificationCenter.default.publisher(for: ReliefDayIndex.didChange)) { note in
            if note.userInfo?[ReliefDayIndex.pageIdsKey] == nil { reader.read() }
        }
        .onAppear { followScroll() }
        .onDisappear {
            reader.close()
            margin.close(discard: values.discardMargin())
        }
    }

    @ViewBuilder
    private var content: some View {
        switch subject {
        case .day(let day, let pressed):
            dayCard(day, pressed: pressed)
        case .event(let id):
            if let facts = eventFacts {
                eventCard(live.current(id), facts: facts)
            } else {
                ReliefCardPlaceholder()
            }
        }
    }

    private func dayCard(_ day: DayKey, pressed: String?) -> some View {
        let events = loaded ? self.events : opening
        // Before the face appeared nothing is read yet: the open pages alone.
        let read = reader.day ?? reader.atOpening(day, values: values)
        let contents = read.contents(of: day, events: events)
        let model = DayCardModel.make(day: day, events: events, facts: dayFacts, contents: contents,
                                      holidayName: values.holidayName(day), highlightId: pressed, now: values.now)
        let actions = self.actions
        let values = self.values
        return DayCardView(model: model,
                           ink: read.ink, moved: read.moved, items: read.items,
                           imageSource: values.imageSource, sampleMap: values.sampleMap,
                           actions: DayCardActions(close: actions.close, previousDay: { values.step(.previous) },
                                                   nextDay: { values.step(.next) }, openDayPage: { actions.showDay(day) },
                                                   openEvent: actions.openEvent, edit: actions.edit, goToTime: actions.goToTime,
                                                   showSource: { actions.showSource($0, day) }, items: values.items,
                                                   reveal: actions.reveal),
                           chrome: .hosted, marginTools: marginTools) {
            ReliefCardMarginSlot(holder: margin, live: live, compact: values.compact)
        }
    }

    private func eventCard(_ id: String, facts: EventCardFacts) -> some View {
        let actions = self.actions
        let values = self.values
        let near = reader.near
        return EventCardView(model: EventCardModel.make(facts, now: values.now),
                             nearby: near.compactMap(\.ink), items: CardItems.ordered(near.flatMap(\.items)),
                             imageSource: values.imageSource, backTitle: nil, sampleMap: values.sampleMap,
                             actions: EventCardActions(close: actions.close, back: nil, edit: { actions.edit(id) },
                                                       duplicate: { actions.duplicate(id) }, goToTime: actions.goToTime,
                                                       showSource: { actions.showSource($0, DayKey(facts.start)) }, items: values.items),
                             chrome: .hosted, progress: progress, marginTools: marginTools) {
            ReliefCardMarginSlot(holder: margin, live: live, compact: values.compact)
        }
    }

    private var marginTools: AnyView { AnyView(ReliefCardMarginTools(holder: margin, live: live)) }

    /// The event card's read bar follows the frame's scroll (the day card has none).
    private func followScroll() {
        live.host?.marginWritten = { [weak margin] in margin?.model?.canUndo == true }
        guard case .event = subject else {
            live.host?.onScroll = nil
            return
        }
        live.host?.onScroll = { [weak progress] position in
            progress?.update(offset: position.offset, viewport: position.viewport, content: position.content)
        }
    }

    /// The face appeared: the facts and the pages are read, then the margin's session opens.
    private func load() {
        guard !loaded else { return }
        loaded = true
        events = values.events()
        live.read(events: events)
        switch subject {
        case .day(let day, _):
            dayFacts = readDayFacts(day)
            margin.open(.day(day), values: values)
            reader.open(subject, dayEvents: dayEventPages, values: values)
        case .event(let id):
            let id = live.current(id)
            let facts = values.facts(id)
            eventFacts = facts
            guard let facts else { return }
            live.read(event: id, cardPageId: facts.cardPageId())
            // Before the event is saved there is no margin (RF-42): `event` gives nil.
            margin.open(CardMarginTarget.event(facts.marginIdentity, deviceTimeZone: .current), values: values)
            reader.open(subject, facts: facts, values: values)
        }
    }

    /// The events changed while the card shows (an edit saved): the facts are read again; the margin stays.
    private func reread() {
        guard loaded else { return }
        events = values.events()
        live.read(events: events)
        switch subject {
        case .day(let day, _):
            dayFacts = readDayFacts(day)
            reader.eventsChanged(dayEventPages)
        case .event(let id):
            let id = live.current(id)
            guard let facts = values.facts(id) else { return }
            live.read(event: id, cardPageId: facts.cardPageId())
            if facts != eventFacts { eventFacts = facts }
            // The event's box may stand elsewhere now.
            reader.read(facts: facts)
        }
    }

    /// The margins' page ids of the day's events.
    private var dayEventPages: Set<String> { Set(dayFacts.values.compactMap { $0.cardPageId() }) }

    private func readDayFacts(_ day: DayKey) -> [String: EventCardFacts] {
        let start = day.startOfDay(), end = day.adding(days: 1).startOfDay()
        var facts: [String: EventCardFacts] = [:]
        for event in events where event.overlaps(start, end) {
            if let read = values.facts(event.id) { facts[event.id] = read }
        }
        return facts
    }
}

extension EventCardFacts {
    /// The event's margin as role M keys it: one place for the values both sides read (`cardPageId` gives the same page).
    var marginIdentity: CardEventIdentity {
        CardEventIdentity(externalId: externalId, itemId: calendarItemIdentifier, occurrenceDate: occurrenceDate ?? start,
                          timeZone: timeZone, allDay: allDay, repeats: repeats, isSaved: isSaved, startDay: DayKey(start))
    }
}

extension ReliefDayMap {
    /// The days that hold anything, for many days at once (a year's page asks 366, a window of years three times that): the
    /// open pages' lines and items read once (`ReliefDayTable`, the rule of `DayContents`) and the table's days in one pass,
    /// where one day at a time reads every line again for each day. The answers are the same.
    static func every(events: [LayoutEvent], pages: [InkPage], table: ReliefDayTable?, weekStart: WeekStart) -> ReliefDayMap {
        let open = ReliefDayTable(reading: pages).days(weekStart: weekStart)
        let others = table?.days(weekStart: weekStart, excluding: Set(pages.map(\.pageId))) ?? [:]
        return ReliefDayMap { day in
            open[day] != nil || others[day] != nil || !DayContents.make(day: day.description, events: events, pages: []).isEmpty
        }
    }
}

/// A label's page that is not open on the screen (§3.8, K-3): the label sheet over a card edits it through the save path — the
/// file as it is now (never a copy kept from before), the edit, `PageSlot.persist` and the engine's `save` (which queues it for
/// iCloud) — with 1.7's `OnePageSession`. Nothing is kept between two edits, so an undo later reads the page anew too.
@MainActor
enum ReliefLabelPage {
    static func page(_ pageId: String, sync: SyncEngine) -> InkPage {
        sync.load(pageId)
    }

    /// The page after the edit; nil when nothing was written.
    static func edit(_ pageId: String, sync: SyncEngine, saveFailed: @escaping (String) -> Void = { _ in },
                     _ edit: (InkPage) -> InkPage) -> InkPage? {
        let session = OnePageSession(sync: sync)
        var failed = false
        session.onSaveFailed = { text in
            failed = true
            saveFailed(text)
        }
        session.open(sync.load(pageId))
        guard let edited = session.applyLocalItemEdit(pageId: pageId, edit) else { return nil }
        session.saveNow()
        return failed ? nil : edited
    }
}

/// Where 「元のページで見る」 and 「紙の上で見る」 go (§3.6 2, §3.8), pure.
enum ReliefSourcePage {
    /// The page `pageId` and the day it is opened at: the card's `day` when the page holds it, else the page's own first day.
    /// The band's page is seen on its week or its day; a margin has no page.
    static func place(of pageId: String, day: DayKey, weekStart: WeekStart) -> (kind: PageKind, focus: DayKey)? {
        switch InkGather.place(of: pageId) {
        case .year, .month, .weekColumn, .day:
            guard let page = PageNavigation.parse(pageId: pageId) else { return nil }
            let holds = PageNavigation.pageId(page.kind, focus: day, weekStart: weekStart) == pageId
            return (page.kind, holds ? day : page.focus)
        case .bandWeek:
            return (.week, day)
        case .bandDay:
            return (.day, day)
        case .dayCard, .eventCard, nil:
            return nil
        }
    }

    /// An item's day (`PaperItem.day`, 「2027-03-03」); nil without one (an item in a memo).
    static func day(_ text: String?) -> DayKey? {
        text.flatMap { PageNavigation.parse(pageId: "d-" + $0)?.focus }
    }

    /// The minutes around `minute` a day's page brings on screen (half an hour before, an hour after, inside the day).
    static func around(minute: Int) -> ClosedRange<Int> {
        let minute = min(max(0, minute), 24 * 60)
        return max(0, minute - 30)...min(24 * 60, minute + 60)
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
        model.onBlockedInput = { values.blockedInput() }
        // ↶ ↷ (§3.10): the margin's steps join the one row, and leave it when this margin goes.
        let surface = UndoSurface.margin(session.pageId)
        live.registerUndo(surface, owner: self, SurfaceUndoHandlers(
            canUndo: { [weak model] in model?.canUndo ?? false }, canRedo: { [weak model] in model?.canRedo ?? false },
            undo: { [weak model] in _ = model?.undoStep() }, redo: { [weak model] in _ = model?.redoStep() }))
        model.onUndoNote = { [weak live, weak self] note in
            guard let live, let self else { return }
            switch note {
            case .stepped: live.wrote(on: surface)
            case .closed: live.unregisterUndo(surface, owner: self)
            }
        }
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
        // At least 0: the margin, as wide as it was measured before, must not hold the slot open when the card grows narrower (a turned
        // iPhone), or the width is never measured again.
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .cardWidth($width)
    }
}

/// The margin's title with ↶ ↷ at its right (§3.10). The buttons are 44 pt high and take no height of the row.
struct CardMarginTitle: View {
    var tools: AnyView?

    var body: some View {
        HStack(spacing: 8) {
            CardSectionTitle(text: L.text("card.margin"))
            Spacer(minLength: 0)
            if let tools { tools.padding(.vertical, -11) }
        }
    }
}

/// ↶ ↷ once the margin is open (an event not saved yet has none, RF-42).
struct ReliefCardMarginTools: View {
    @ObservedObject var holder: ReliefCardMarginHolder
    let live: ReliefCardLive

    var body: some View {
        if holder.model != nil { ReliefCardUndoButtons(live: live) }
    }
}

/// ↶ ↷ beside the margin's title (§3.10; the bar's own lie under the card's curtain): the row's newest step back or again, off when
/// there is none and while read only.
struct ReliefCardUndoButtons: View {
    @ObservedObject var live: ReliefCardLive

    var body: some View {
        HStack(spacing: 4) {
            Button {
                live.undo()
            } label: {
                Image(systemName: "arrow.uturn.backward").frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .disabled(!live.canUndo)
            .accessibilityLabel(L.text("toolbar.undo"))
            .accessibilityIdentifier("card.undo")
            Button {
                live.redo()
            } label: {
                Image(systemName: "arrow.uturn.forward").frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .disabled(!live.canRedo)
            .accessibilityLabel(L.text("toolbar.redo"))
            .accessibilityIdentifier("card.redo")
        }
        // One size at every text size: they are symbols in a 44 pt square.
        .font(.system(size: 20))
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
    }
}
