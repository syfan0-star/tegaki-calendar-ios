import Combine
import Foundation
import InkModel
import Layout
import PencilKit
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the Y row), §3.12, §3.14, §3.15, §5.4, §5.7 RF-22, §9 row 18; 0r-36; role Y): VoiceOver on the days.
// `Paper/EventAccessibility.swift` (the events of the paper) is not changed: its names, its activation (the edit) and its actions
// stay, and `EventSpokenAction` gets no case.
//
// - The month's and the year's days with contents (the day's score s > 0: an event, handwriting or an item, on this page or on
//   another one) get an element each. Its frame is the whole cell, its name 「12月19日 土曜日、予定 3、手書きあり、写真 2」, its
//   activation the day's card (as a finger's tap on the cell), and its one named action 「この日のページへ」. A day without
//   contents has none (a finger's tap there goes to its page, §3.1).
// - The frozen canvas makes elements only from `eventSpoken`, and again only when that list or the zoom changed. So the screen
//   mixes the days into the list as `day:YYYY-MM-DD` entries (`ReliefCanvasWiring.daySpoken`), as 1.7 does its items: a change
//   of a day's contents changes its name, so the list, so the elements.
// - The reading order: a cell's day first, then the events that begin in the cell, then the items in it, then the next day
//   (`inCellOrder`; the events' order among themselves is `EventAccessibility`'s, the items' `ItemAccessibility`'s). A joined
//   window: its middle page first, then by distance (`EventAccessibility.pageOrder`), as the events'.
// - PencilKit answers for a canvas itself (its lines) and never gives the elements the app put on it, so the elements of every
//   page, with days or without, are given by a clear view over the canvas (`SpokenPaperView`).
// - The week's and the day's heading: a date whose day has contents reads the same name, activates to the same card and has the
//   same action, only while VoiceOver (or Switch Control) is on (`DaySpokenHeader`, an environment value; nil otherwise, and
//   then the heading is as it was, its words included). A date without contents keeps today's name 「…（日表示へ）」 and goes to
//   its page.
// - The counts are the card's and the slab's (§3.12): the events that touch the day, the pages that hold a line of the day and
//   the items of the day, the other pages' from `ReliefDayTable` (the current week form only). The table does not tell the kind
//   of the other pages' items, so they are read as 「ほかのページの写真・PDF・札 n」.
// - Independent of 「立体のマス」 (§3.14: the taps open the cards also with it off, so VoiceOver's do too).
// - `SpokenFocus`: VoiceOver's focus goes back to the element that opened the card when the card is gone (§3.15).

/// What a day holds, as VoiceOver reads it.
struct DaySpokenContents: Equatable, Sendable {
    /// The events that touch the day (timed and all-day).
    var events = 0
    /// Handwriting of the day on any page.
    var ink = false
    /// The items of the day on the open pages, by kind.
    var photos = 0, documents = 0, labels = 0
    /// The items of the day on the other pages (the table has only their number).
    var others = 0

    /// Nothing on the day (the day's score is 0).
    var isEmpty: Bool {
        events == 0 && !ink && photos == 0 && documents == 0 && labels == 0 && others == 0
    }
}

/// What VoiceOver can do with a day.
enum DaySpokenAction: String, CaseIterable, Sendable {
    /// The day's card (the activation).
    case card
    /// 「この日のページへ」.
    case page
}

/// VoiceOver's days (the decisions are at the top of this file).
enum DayAccessibility {
    /// The days get their elements while VoiceOver or Switch Control is on, and never in the screenshots and the UI tests (their
    /// tree stays, 0i-24). Whatever 「立体のマス」 says.
    static func speaks(voiceOver: Bool, switchControl: Bool, screenshot: Bool) -> Bool {
        (voiceOver || switchControl) && !screenshot
    }

    // MARK: Names

    /// The day's name: 「12月19日 土曜日、予定 3、手書きあり、写真 2」, en "Saturday, December 19, 3 events, handwriting,
    /// 2 photos". The holiday's name, when there is one, comes after the date (the heading's date has it too).
    /// `early` (1.9): one more part at the end, already in words (`earlyText`).
    static func name(_ day: DayKey, holiday: String? = nil, contents: DaySpokenContents, early: String? = nil,
                     language: UILanguage = L.language) -> String {
        Words(language: language).name(day, holiday: holiday, contents: contents, early: early)
    }

    /// 1.9: 「6:00より前に予定か手書きか写真などがあります」, what the sign at the top edge of a column says (`EarlyMarks`); `hour` as the
    /// paper writes it ("6:00").
    static func earlyText(_ hour: String, language: UILanguage = L.language) -> String {
        KitStrings.fill(Words.text("day.spoken.early", language), [hour])
    }

    // MARK: Contents

    /// The contents of each of `days`; a day without any has no entry. The rules are the slab's and the card's
    /// (`ReliefDayScores.dayScores`, `DayContents`), in one pass over the events:
    /// - `events`: the canvas's events (one that comes twice in a joined window counts once); `yearTimed`: how many timed events
    ///   the year's day has (the year page reads its all-day events only, §3.12);
    /// - `openPages`: the pages as the session has them (also before they are saved); `table`: the other pages (nil until the
    ///   index is built), the open ones left out; a week page of the other week form counts on neither side.
    static func contents(of days: Set<DayKey>, events: [LayoutEvent], yearTimed: [DayKey: Int] = [:], openPages: [InkPage],
                         table: ReliefDayTable?, weekStart: WeekStart,
                         calendar: Calendar = DayKey.deviceCalendar) -> [DayKey: DaySpokenContents] {
        guard let first = days.min(), let last = days.max() else { return [:] }
        var out: [DayKey: DaySpokenContents] = [:]
        var seen = Set<String>()
        for event in events where seen.insert(event.id).inserted {
            var day = max(first, DayKey(event.start, calendar: calendar))
            let end = min(last, DayKey(max(event.start, event.end), calendar: calendar))
            while day <= end {
                if days.contains(day), event.overlaps(day.startOfDay(in: calendar), day.adding(days: 1).startOfDay(in: calendar)) {
                    out[day, default: DaySpokenContents()].events += 1
                }
                day = day.adding(days: 1)
            }
        }
        for (day, count) in yearTimed where count > 0 && days.contains(day) {
            out[day, default: DaySpokenContents()].events += count
        }
        for page in openPages where InkGather.isCurrentForm(pageId: page.pageId, weekStart: weekStart) {
            for ymd in ReliefDayTable.Entry(page: page).ink {
                guard let day = DayKey(ymd: ymd), days.contains(day) else { continue }
                out[day, default: DaySpokenContents()].ink = true
            }
            for item in PaperItems.items(in: page) {
                guard let ymd = item.day, let day = DayKey(ymd: ymd), day.description == ymd, days.contains(day) else { continue }
                switch item.kind {
                case .photo: out[day, default: DaySpokenContents()].photos += 1
                case .pdf: out[day, default: DaySpokenContents()].documents += 1
                case .text: out[day, default: DaySpokenContents()].labels += 1
                }
            }
        }
        for (day, other) in table?.days(weekStart: weekStart, excluding: Set(openPages.map(\.pageId))) ?? [:] where days.contains(day) {
            if !other.inkPageIds.isEmpty { out[day, default: DaySpokenContents()].ink = true }
            if other.items > 0 { out[day, default: DaySpokenContents()].others += other.items }
        }
        return out
    }

    // MARK: The paper's days

    /// A day's cell on the canvas (paper lu; a joined window's band lu) and its holiday.
    struct Cell: Equatable {
        var day: DayKey
        var rect: CGRect
        var holiday: String?
    }

    /// The cells of the month's and the year's days in reading order (the month row by row, its neighbours' faded days too; the
    /// year month by month), a joined window's middle page first. The week and the day have none (their days are in the heading).
    static func cells(_ layout: any PageLayout) -> [Cell] {
        if let span = layout as? SpanLayout {
            return EventAccessibility.pageOrder(count: span.pages.count, middle: span.middleSlot ?? 0).flatMap { slot in
                cells(span.pages[slot]).map { Cell(day: $0.day, rect: $0.rect.offsetBy(dx: span.origin(ofSlot: slot), dy: 0), holiday: $0.holiday) }
            }
        }
        let labels: [DateLabel]
        if let month = layout as? MonthPageLayout {
            labels = month.dateLabels
        } else if let year = layout as? YearPageLayout {
            labels = year.dateLabels
        } else {
            return []
        }
        return labels.sorted { $0.day < $1.day }.compactMap { label in
            ReliefTap.dayCell(layout, label.day).map { Cell(day: label.day, rect: $0, holiday: label.holidayName) }
        }
    }

    /// The days' entries of the canvas's `eventSpoken` (§3.15): one per cell whose day has contents, `day:YYYY-MM-DD`, in the
    /// cells' order.
    @MainActor
    static func items(_ cells: [Cell], contents: [DayKey: DaySpokenContents], language: UILanguage = L.language) -> [EventSpokenItem] {
        let words = Words(language: language)
        return cells.compactMap { cell in
            guard let contents = contents[cell.day], !contents.isEmpty else { return nil }
            return EventSpokenItem(eventId: ReliefCanvasWiring.dayIdPrefix + cell.day.description, paperRect: cell.rect,
                                   label: words.name(cell.day, holiday: cell.holiday, contents: contents), actions: [.open])
        }
    }

    /// The elements of the days' entries (`ReliefCanvasWiring.makeDayElements`), each in the canvas's own coordinates as the
    /// events'. `perform` gets the day, what to do and the cell on the window (pt; where the card turns over from).
    @MainActor
    static func elements(_ items: [EventSpokenItem], zoom: CGFloat, container: UIView,
                         perform: @escaping (DayKey, DaySpokenAction, CGRect) -> Bool) -> [UIAccessibilityElement] {
        items.compactMap { item in
            ReliefCanvasWiring.day(of: item.eventId).map {
                DaySpokenElement(item: item, day: $0, zoom: zoom, container: container, perform: perform)
            }
        }
    }

    /// The elements of a page with days, in reading order, where VoiceOver finds them (`make` gets their container).
    @MainActor
    static func onPaper(_ container: UIView, make: (UIView) -> [UIAccessibilityElement]) -> [UIAccessibilityElement] {
        inCellOrder(make(SpokenPaperView.place(for: container)))
    }

    /// The canvas's elements in reading order: each day, then the events that begin in its cell, then the items whose middle is
    /// in it; what is in no day's cell comes last (the month's memo). Each kind keeps its own order. Without days the list is as
    /// it was (1.7's).
    @MainActor
    static func inCellOrder(_ elements: [UIAccessibilityElement]) -> [UIAccessibilityElement] {
        let days = elements.compactMap { $0 as? DaySpokenElement }
        guard !days.isEmpty else { return elements }
        let cells = days.map(\.accessibilityFrameInContainerSpace)
        var inside = [[UIAccessibilityElement]](repeating: [], count: days.count)
        var outside: [UIAccessibilityElement] = []
        for element in elements where !(element is DaySpokenElement) {
            let frame = element.accessibilityFrameInContainerSpace
            let point = element is ItemSpokenElement
                ? CGPoint(x: frame.midX, y: frame.midY)
                : CGPoint(x: frame.minX + min(1, frame.width / 2), y: frame.minY + min(1, frame.height / 2))
            if let index = cells.firstIndex(where: { $0.contains(point) }) {
                inside[index].append(element)
            } else {
                outside.append(element)
            }
        }
        return zip(days, inside).flatMap { [$0] + $1 } + outside
    }

    // MARK: Words

    /// The words of one language and its date's format, made once for a page's days.
    private struct Words {
        let language: UILanguage
        private let date: DateFormatter

        init(language: UILanguage) {
            self.language = language
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = TimeZone(identifier: "UTC") ?? calendar.timeZone
            date = DateFormatter()
            date.locale = language.locale()
            date.calendar = calendar
            date.timeZone = calendar.timeZone
            date.setLocalizedDateFormatFromTemplate(language == .ja ? "MMMMd" : "MMMMEEEEd")
        }

        func name(_ day: DayKey, holiday: String?, contents: DaySpokenContents, early: String? = nil) -> String {
            var parts = [dateText(day)]
            if let holiday, !holiday.isEmpty { parts.append(holiday) }
            // The card's own words for its chips, so the element and the card it opens say the same.
            if contents.events > 0 { parts.append(count("card.chip.events", contents.events)) }
            if contents.ink { parts.append(text("day.spoken.ink")) }
            if contents.photos > 0 { parts.append(count("card.chip.photos", contents.photos)) }
            if contents.documents > 0 { parts.append(count("card.chip.documents", contents.documents)) }
            if contents.labels > 0 { parts.append(count("card.chip.labels", contents.labels)) }
            if contents.others > 0 { parts.append(count("day.spoken.others", contents.others)) }
            if let early { parts.append(early) }
            let join = text("day.spoken.join")
            return parts.dropFirst().reduce(parts[0]) { KitStrings.fill(join, [$0, $1]) }
        }

        /// ja 「12月19日 土曜日」; the others the language's own order ("Saturday, December 19").
        private func dateText(_ day: DayKey) -> String {
            let text = date.string(from: Date(timeIntervalSince1970: Double(day.dayNumber) * 86_400 + 43_200))
            return language == .ja ? text + " " + DateText.weekdays(.full, language)[day.weekday] : text
        }

        /// The words of `day.spoken.*` and of the card's chips (`card.chip.*`), in the screen's language or, for the tests, another.
        static func text(_ key: String, _ language: UILanguage) -> String {
            // l10n-dynamic: day.spoken.
            language == L.language ? L.text(key) : L.text(key, in: language)
        }

        private func text(_ key: String) -> String {
            Self.text(key, language)
        }

        private func count(_ key: String, _ n: Int) -> String {
            KitStrings.fill(text(key + "." + language.pluralCategory(n).rawValue), [L.count(n, in: language)])
        }
    }
}

/// One day's VoiceOver element on the canvas (§3.15): its name, its cell (the paper rectangle × the zoom, so it follows the
/// scroll), the activation (the day's card) and the named action 「この日のページへ」.
final class DaySpokenElement: UIAccessibilityElement {
    let day: DayKey
    private let perform: (DayKey, DaySpokenAction, CGRect) -> Bool

    init(item: EventSpokenItem, day: DayKey, zoom: CGFloat, container: UIView,
         perform: @escaping (DayKey, DaySpokenAction, CGRect) -> Bool) {
        self.day = day
        self.perform = perform
        super.init(accessibilityContainer: container)
        isAccessibilityElement = true
        accessibilityLabel = item.label
        accessibilityFrameInContainerSpace = EventAccessibility.frame(of: item.paperRect, zoom: zoom)
        accessibilityTraits = .button
        accessibilityCustomActions = [UIAccessibilityCustomAction(name: L.text("card.toDayPage")) { [weak self] _ in
            self?.send(.page) ?? false
        }]
    }

    /// VoiceOver's double tap: the day's card. It answers true either way, so VoiceOver never taps the paper in its place (a tap
    /// there with 「指でも書く」 could leave a dot).
    override func accessibilityActivate() -> Bool {
        _ = send(.card)
        return true
    }

    private func send(_ action: DaySpokenAction) -> Bool {
        let frame = accessibilityFrameInContainerSpace
        return perform(day, action, (accessibilityContainer as? UIView)?.convert(frame, to: nil) ?? frame)
    }
}

// MARK: - The heading's dates

/// What VoiceOver does with the dates of the week's and the day's heading (§3.15), handed down as an environment value while it is
/// on: the names of the days with contents, whether 「この日のページへ」 leads anywhere (not on the one day page itself), and the
/// screen's dispatcher.
struct DaySpokenHeader {
    var names: [DayKey: String]
    var offersPage: Bool
    var perform: (DayKey, DaySpokenAction) -> Void

    /// The heading's names of `labels` (the dates with contents only). `early` (1.9): the days with something above the start hour
    /// `hour` ("6:00"), whether their sign is lit or not (`EarlyMarksBoard`); their names end with it.
    static func names(_ labels: [DateLabel], contents: [DayKey: DaySpokenContents], early: Set<DayKey> = [], hour: String = "",
                      language: UILanguage = L.language) -> [DayKey: String] {
        var out: [DayKey: String] = [:]
        let earlyText = early.isEmpty ? nil : DayAccessibility.earlyText(hour, language: language)
        for label in labels {
            guard let contents = contents[label.day], !contents.isEmpty else { continue }
            out[label.day] = DayAccessibility.name(label.day, holiday: label.holidayName, contents: contents,
                                                   early: early.contains(label.day) ? earlyText : nil, language: language)
        }
        return out
    }
}

private struct DaySpokenHeaderKey: EnvironmentKey {
    static let defaultValue: DaySpokenHeader? = nil
}

extension EnvironmentValues {
    /// 1.8 (§3.15): nil (the default): the heading's dates are as they were.
    var daySpokenHeader: DaySpokenHeader? {
        get { self[DaySpokenHeaderKey.self] }
        set { self[DaySpokenHeaderKey.self] = newValue }
    }
}

/// One date of the heading, put after its spoken name: with contents and VoiceOver on, one element that reads the day's name,
/// opens the day's card and has 「この日のページへ」; otherwise the date as it was.
struct DaySpokenDate: ViewModifier {
    var day: DayKey?
    @Environment(\.daySpokenHeader) private var header

    func body(content: Content) -> some View {
        if let header, let day, let name = header.names[day] {
            let element = content
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(name)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { header.perform(day, .card) }
            if header.offersPage {
                element.accessibilityAction(named: Text(L.text("card.toDayPage"))) { header.perform(day, .page) }
            } else {
                element
            }
        } else {
            content
        }
    }
}

// MARK: - The paper's elements where VoiceOver finds them

/// A clear view over the canvas that gives VoiceOver the canvas's elements (the days, their events and items).
///
/// PencilKit answers `accessibilityElements` of a `PKCanvasView` itself: its lines, each an element, and none when nothing is
/// drawn. What the app sets there (`InkCanvasView`, R4-13) is kept but never read (iOS 27.2, seen with VoiceOver on: a month's
/// events were not read, with lines on the page or without). So on every page (the week's and the day's events and items too) the
/// elements' container is this view, laid over the canvas with the canvas's own coordinates (its bounds begin at the content
/// offset), and it answers with what the canvas was last given: the same list, gone when the canvas's is. The canvas's lines are
/// read after it, as before.
///
/// VoiceOver scrolls for an element only a scroll view above it, and the canvas lies beside this view: so the paper follows the
/// element VoiceOver goes to here (`focusCame`), and VoiceOver's scroll gestures on it are handed to the canvas.
///
/// It takes no touch, draws nothing and is made only while the paper speaks (VoiceOver; the days also with Switch Control).
final class SpokenPaperView: UIView {
    private weak var canvas: UIScrollView?
    private var scrolling: NSKeyValueObservation?

    /// The view to be the elements' container for `container`: this view, over a canvas; `container` itself otherwise (the tests'
    /// plain views). It does not ask whether PencilKit answers now: that part of PencilKit is loaded when VoiceOver comes on,
    /// which may be after the elements were made, and the canvas makes them again only when the list changes.
    static func place(for container: UIView) -> UIView {
        guard let canvas = container as? PKCanvasView, let host = canvas.superview else { return container }
        let view = over(canvas) ?? {
            let view = SpokenPaperView(over: canvas)
            host.insertSubview(view, aboveSubview: canvas)
            return view
        }()
        view.follow()
        return view
    }

    /// The clear view of `canvas`; nil: it has none yet.
    static func over(_ canvas: PKCanvasView) -> SpokenPaperView? {
        canvas.superview?.subviews.lazy.compactMap { $0 as? SpokenPaperView }.first { $0.canvas === canvas }
    }

    private init(over canvas: UIScrollView) {
        super.init(frame: canvas.frame)
        self.canvas = canvas
        backgroundColor = .clear
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scrolling = canvas.observe(\.contentOffset) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.follow() }
        }
        NotificationCenter.default.addObserver(self, selector: #selector(focusCame(_:)), name: UIAccessibility.elementFocusedNotification, object: nil)
    }

    required init?(coder: NSCoder) {
        nil
    }

    /// The canvas's place and coordinates.
    private func follow() {
        guard let canvas else { return }
        if frame != canvas.frame { frame = canvas.frame }
        if bounds.origin != canvas.contentOffset { bounds.origin = canvas.contentOffset }
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        nil
    }

    // MARK: The paper follows VoiceOver

    /// Tells VoiceOver that its element moved.
    var moved: (UIAccessibilityElement) -> Void = { UIAccessibility.post(notification: .layoutChanged, argument: $0) }

    /// VoiceOver (or Switch Control) went to an element. One of this view's that is not wholly on the screen: the paper comes to it.
    @objc private func focusCame(_ note: Notification) {
        guard let canvas, let element = note.userInfo?[UIAccessibility.focusedElementUserInfoKey] as? UIAccessibilityElement,
              (element.accessibilityContainer as AnyObject?) === self else { return }
        let insets = canvas.adjustedContentInset
        let shown = canvas.bounds.inset(by: insets)
        let by = Self.step(toShow: element.accessibilityFrameInContainerSpace, in: shown)
        let was = canvas.contentOffset
        let to = CGPoint(x: min(max(was.x + by.dx, -insets.left), max(-insets.left, canvas.contentSize.width + insets.right - canvas.bounds.width)),
                         y: min(max(was.y + by.dy, -insets.top), max(-insets.top, canvas.contentSize.height + insets.bottom - canvas.bounds.height)))
        guard by != .zero, to != was else { return }
        canvas.setContentOffset(to, animated: false)
        follow()
        // Told again for the same element, it is on the screen and nothing moves.
        if canvas.contentOffset != was { moved(element) }
    }

    /// The least move of `shown` that has `frame` in it; for a frame longer than `shown`, that fills it with the frame.
    static func step(toShow frame: CGRect, in shown: CGRect) -> CGVector {
        guard !frame.isNull, !frame.isInfinite, shown.width > 0, shown.height > 0 else { return .zero }
        func least(_ low: CGFloat, _ high: CGFloat, _ from: CGFloat, _ to: CGFloat) -> CGFloat {
            let start = low - from, end = high - to
            // Both ends inside, or both beyond (a longer frame that fills what shows): there already.
            if start >= -0.5 && end <= 0.5 || start <= 0.5 && end >= -0.5 { return 0 }
            return abs(start) < abs(end) ? start : end
        }
        return CGVector(dx: least(frame.minX, frame.maxX, shown.minX, shown.maxX), dy: least(frame.minY, frame.maxY, shown.minY, shown.maxY))
    }

    /// VoiceOver's three fingers on an element of this view: the paper's own scroll.
    override func accessibilityScroll(_ direction: UIAccessibilityScrollDirection) -> Bool {
        canvas?.accessibilityScroll(direction) ?? false
    }

    // MARK: The elements

    /// What the canvas was given; nil when it gives that itself (each element once) or was given nothing.
    override var accessibilityElements: [Any]? {
        get {
            guard let canvas, let given = Self.given(to: canvas), let first = given.first as AnyObject? else { return nil }
            if let read = canvas.accessibilityElements?.first as AnyObject?, read === first { return nil }
            follow()
            return given
        }
        set {}
    }

    private static let elementsGetter = NSSelectorFromString("accessibilityElements")

    /// The list the canvas was last given (`UIScrollView`'s own answer, past PencilKit's).
    private static func given(to canvas: UIScrollView) -> [Any]? {
        typealias Getter = @convention(c) (AnyObject, Selector) -> NSArray?
        guard let method = UIScrollView.instanceMethod(for: elementsGetter) else { return nil }
        return unsafeBitCast(method, to: Getter.self)(canvas, elementsGetter) as? [Any]
    }
}

// MARK: - The focus

/// VoiceOver's focus over a card (§3.15: 「閉じてフォーカスを元の要素へ」): the element VoiceOver was on when the card came, and
/// back to it when the card is gone. Nothing is asked or posted while VoiceOver is off.
@MainActor
final class SpokenFocus {
    /// VoiceOver's element now (nil: off).
    var focused: () -> Any? = { UIAccessibility.focusedElement(using: .notificationVoiceOver) }
    /// Tells VoiceOver where to go.
    var post: (Any?) -> Void = { UIAccessibility.post(notification: .screenChanged, argument: $0) }
    /// After the screen took the change: 「この日のページへ」 closes the card and changes the page at once, and the screen under the
    /// card is VoiceOver's again only after the next update (the card's layer is modal while it shows).
    var later: (@escaping @MainActor () -> Void) -> Void = { work in
        DispatchQueue.main.asyncAfter(deadline: .now() + SpokenFocus.wait) { MainActor.assumeIsolated(work) }
    }
    /// How long the screen gets for it (s).
    static let wait: TimeInterval = 0.3
    /// Kept while the card shows: the canvas may make its elements again under it.
    private var element: AnyObject?

    private var isShown = false
    private var watch: AnyCancellable?

    /// Follows the card's state from now on. The publisher tells at once, before the screen is drawn again: VoiceOver is still on
    /// the element that opened the card then (once the screen is covered it is not).
    func follow<P: Publisher>(_ shown: P) where P.Output == Bool, P.Failure == Never {
        watch = shown.sink { [weak self] shown in MainActor.assumeIsolated { self?.cardShown(shown) } }
    }

    /// The card came (`true`) or is gone (`false`); told again, nothing.
    func cardShown(_ shown: Bool) {
        guard shown != isShown else { return }
        isShown = shown
        if shown {
            element = focused().map { $0 as AnyObject }
            return
        }
        guard let element else { return }
        self.element = nil
        later { [post] in post(Self.current(element)) }
    }

    /// The element in the tree now: itself, or the one made again for the same day or event (an edit in the card changed the
    /// names); nil when its canvas is gone (another page: VoiceOver begins at the top).
    static func current(_ element: AnyObject) -> AnyObject? {
        guard let old = element as? UIAccessibilityElement, let canvas = old.accessibilityContainer as? UIView else { return element }
        guard canvas.window != nil, let now = canvas.accessibilityElements as? [UIAccessibilityElement] else { return nil }
        if now.contains(where: { $0 === old }) { return old }
        if let day = old as? DaySpokenElement {
            return nearest(now.filter { ($0 as? DaySpokenElement)?.day == day.day }, to: old)
        }
        if let event = old as? EventSpokenElement {
            return nearest(now.filter { ($0 as? EventSpokenElement)?.eventId == event.eventId }, to: old)
        }
        return nil
    }

    /// Of the elements of one day or event, the one where VoiceOver was: the joined months show a day at their seam twice, and an event's
    /// bar once a week and once a page.
    private static func nearest(_ elements: [UIAccessibilityElement], to old: UIAccessibilityElement) -> UIAccessibilityElement? {
        func middle(_ element: UIAccessibilityElement) -> CGPoint {
            CGPoint(x: element.accessibilityFrameInContainerSpace.midX, y: element.accessibilityFrameInContainerSpace.midY)
        }
        let was = middle(old)
        return elements.min { hypot(middle($0).x - was.x, middle($0).y - was.y) < hypot(middle($1).x - was.x, middle($1).y - was.y) }
    }
}
