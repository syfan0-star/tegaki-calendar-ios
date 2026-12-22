import Combine
import InkModel
import Layout
import SwiftUI
import UIKit

// 1.8 (docs/R1_8_CONTRACT.md §2.1, §3.12, §3.14, 0r-22, 0r-23; role S): the one place where the screen makes the relief's value
// (`ReliefStyle?`) for the paper (the canvas's `paperRelief`), the all-day band and the heading. With 「立体のマス」 off
// (`ReliefChoice`) the value is nil for all three, at once and before anything is counted: 1.7's flat look, byte for byte. On, the
// value is the days' and the events' levels (§3.12) of what the screen shows, the time on the week and the day, and the system's
// two display settings.
//
// The levels are counted again only when something they are counted from changed (`ReliefPaperInput.Key`); the time and the
// display settings are put on afterwards, so the minute's turn and a scroll count nothing.

/// What the levels are counted from: what the screen shows and holds now.
struct ReliefPaperInput {
    var kind: PageKind
    /// The pages on the paper: the one page, or every page of the joined window.
    var layouts: [any PageLayout]
    /// The pages' handwriting and items as their sessions hold them (the lines not saved yet included).
    var ink: [InkPage]
    /// The events by page id ("" for the one page's); the joined window's pages may hold the same event.
    var events: [String: [LayoutEvent]]
    /// The other pages' days (`ReliefDayIndex`); nil until it is built: their handwriting is then not counted (RF-45).
    var table: ReliefDayTable?
    var weekStart: WeekStart
    /// The year's timed events (the year reads its all-day events only) and the events' own facts, as the readings kept them.
    var notes = ReliefEventNotes()
    /// The own facts of the shown timed events (`EventStoreModel.reliefFacts(layoutIds:)`); asked on the week and the day only.
    var own: ([String]) -> [String: ReliefOwnFacts] = { _ in [:] }

    /// Everything the levels depend on (the closure's answer follows `events` and `notes`). Equal values share their storage, so
    /// comparing them while nothing changed costs nothing to speak of.
    struct Key: Equatable {
        struct Page: Equatable {
            var id: String
            var boxes: [TimedEventBox]
        }

        var kind: PageKind
        var pages: [Page]
        var ink: [InkPage]
        var events: [String: [LayoutEvent]]
        var table: ReliefDayTable?
        var weekStart: WeekStart
        var notes: ReliefEventNotes
    }

    var key: Key {
        Key(kind: kind, pages: layouts.map { Key.Page(id: $0.pageId, boxes: $0.timedBoxes) }, ink: ink, events: events, table: table,
            weekStart: weekStart, notes: notes)
    }

    /// The days on the paper, in order, each once.
    var days: [DayKey] {
        var seen = Set<DayKey>()
        return layouts.flatMap(Self.days(of:)).filter { seen.insert($0).inserted }
    }

    static func days(of layout: any PageLayout) -> [DayKey] {
        switch layout {
        case let year as YearPageLayout:
            let first = DayKey(year: year.year, month: 1, day: 1)
            return (0..<366).map { first.adding(days: $0) }.filter { $0.year == year.year }
        case let day as DayPageLayout: return [day.day]
        case let week as WeekPageLayout: return week.days
        case let month as MonthPageLayout: return month.dateLabels.map(\.day)
        default: return []
        }
    }

    /// The events, each once. The year's are its all-day events: its timed ones are the notes' (`yearTimed`), and the screenshot
    /// procedure's year holds both.
    var distinctEvents: [LayoutEvent] {
        var seen = Set<String>()
        let all = events.count <= 1 ? events.first?.value ?? [] : events.sorted { $0.key < $1.key }.flatMap(\.value).filter { seen.insert($0.id).inserted }
        return kind == .year ? all.filter(\.allDay) : all
    }
}

/// The levels from the input, pure.
enum ReliefStyleMaker {
    /// The style without the time and the display settings.
    static func levels(_ input: ReliefPaperInput) -> ReliefStyle {
        var style = ReliefStyle()
        let yearTimed = input.kind == .year ? input.notes.yearTimed() : [:]
        let events = input.distinctEvents
        style.dayLevels = ReliefDayScores.dayLevels(ReliefDayScores.dayScores(
            days: daysToCount(input, events: events, yearTimed: yearTimed), events: events, yearTimed: yearTimed, openPages: input.ink,
            table: input.table, weekStart: input.weekStart))
        switch input.kind {
        case .year:
            style.yearSummaries = yearTimed.mapValues { YearDaySummary(count: $0.count, colors: $0.colors) }
        case .week, .day:
            style.eventRelief = eventRelief(input)
        case .month:
            break
        }
        return style
    }

    /// The shown days that may hold something: the others' score is 0 without counting (a year of 365 days, most of them empty).
    static func daysToCount(_ input: ReliefPaperInput, events: [LayoutEvent], yearTimed: [DayKey: ReliefEventNotes.YearTimedNote]) -> [DayKey] {
        let days = input.days
        guard days.count > 7, let first = days.min(), let last = days.max() else { return days }
        var held = Set(yearTimed.keys)
        for event in events {
            var day = max(first, DayKey(event.start))
            while day <= last, day.startOfDay() < event.end || day == DayKey(event.start) {
                held.insert(day)
                day = day.adding(days: 1)
            }
        }
        for page in input.ink {
            let entry = ReliefDayTable.Entry(page: page)
            held.formUnion(entry.ink.compactMap(DayKey.init(ymd:)))
            held.formUnion(entry.items.keys.compactMap(DayKey.init(ymd:)))
        }
        if let table = input.table {
            held.formUnion(table.days(weekStart: input.weekStart, excluding: Set(input.ink.map(\.pageId))).keys)
        }
        return days.filter(held.contains)
    }

    /// The week's and the day's event slabs. Each box is scored alone, and an event with several boxes (over midnight, or on two
    /// pages of the window) takes its highest: a note beside one of them is a note of the event.
    static func eventRelief(_ input: ReliefPaperInput) -> [String: EventRelief] {
        let own = input.own(Array(Set(input.layouts.flatMap { $0.timedBoxes.map(\.eventId) })).sorted())
        let ink = Dictionary(input.ink.map { ($0.pageId, $0) }, uniquingKeysWith: { a, _ in a })
        var out: [String: EventRelief] = [:]
        for layout in input.layouts {
            let near: ReliefNearPage
            switch layout {
            case let week as WeekPageLayout: near = .week(week)
            case let day as DayPageLayout: near = .day(day)
            default: continue
            }
            let page = ink[layout.pageId]
            let strokes = page.map(ReliefDayScores.strokes(of:)) ?? []
            let items = page.map(PaperItems.items(in:)) ?? []
            for box in layout.timedBoxes {
                let scores = ReliefDayScores.eventScores(boxes: [box], page: near, own: own, items: items, strokes: strokes) { id in
                    ReliefDayScores.cardHoldsInk(id, openPages: input.ink, table: input.table)
                }
                guard let score = scores[box.eventId] else { continue }
                let relief = EventRelief(score: score)
                if let before = out[box.eventId], before.level >= relief.level { continue }
                out[box.eventId] = relief
            }
        }
        return out
    }

    /// The time (§3.12: the week and the day only, so the month and the year are not drawn again every minute; and only while today
    /// is on the paper, so a page of another day is not either) and the display settings, put on `levels`.
    static func style(_ levels: ReliefStyle, kind: PageKind, days: [DayKey], now: Date, display: ReliefDisplaySettings) -> ReliefStyle {
        var style = levels
        style.now = (kind == .week || kind == .day) && days.contains(DayKey(now)) ? now : nil
        style.increasedContrast = display.increasedContrast
        style.reduceTransparency = display.reduceTransparency
        return style
    }
}

/// The system's display settings the relief follows (§3.15).
struct ReliefDisplaySettings: Equatable {
    var increasedContrast = false
    var reduceTransparency = false

    @MainActor static var system: ReliefDisplaySettings {
        ReliefDisplaySettings(increasedContrast: UIAccessibility.isDarkerSystemColorsEnabled,
                              reduceTransparency: UIAccessibility.isReduceTransparencyEnabled)
    }
}

/// The screen's relief value (one `@StateObject` of the screen): nil at once when 「立体のマス」 is off; otherwise the levels, counted
/// again when what they are counted from changed. It tells the screen to draw again when the switch, the day index or a display
/// setting changed (what the screen itself watches — the page, the events, the time — draws it again anyway).
@MainActor
final class ReliefPaperBook: ObservableObject {
    private let isOn: @MainActor () -> Bool
    private let display: @MainActor () -> ReliefDisplaySettings
    private var kept: (key: ReliefPaperInput.Key, days: [DayKey], levels: ReliefStyle)?
    /// How many times the levels were counted (the tests).
    private(set) var counted = 0
    private var watches: [NSObjectProtocol] = []
    private let center: NotificationCenter
    private var telling = false

    init(isOn: @escaping @MainActor () -> Bool = { ReliefChoice.current }, display: @escaping @MainActor () -> ReliefDisplaySettings = { .system },
         center: NotificationCenter = .default) {
        self.isOn = isOn
        self.display = display
        self.center = center
        watch(ReliefChoice.didChange, always: true)
        watch(ReliefDayIndex.didChange)
        watch(UIAccessibility.darkerSystemColorsStatusDidChangeNotification)
        watch(UIAccessibility.reduceTransparencyStatusDidChangeNotification)
    }

    deinit {
        for watch in watches { center.removeObserver(watch) }
    }

    /// The value for the paper, the band and the heading; nil: 1.7's flat look. `input` is not even read when the switch is off.
    func style(now: Date, _ input: () -> ReliefPaperInput) -> ReliefStyle? {
        guard isOn() else {
            kept = nil
            return nil
        }
        let input = input()
        let key = input.key
        if kept?.key != key {
            counted += 1
            kept = (key, input.days, ReliefStyleMaker.levels(input))
        }
        guard let kept else { return nil }
        return ReliefStyleMaker.style(kept.levels, kind: input.kind, days: kept.days, now: now, display: display())
    }

    /// A joined window's page was written (`PageSlot.didWrite`): its handwriting is not published by the window, so the screen
    /// is told here (the one page's is published).
    func pageWritten() {
        guard isOn() else { return }
        tell()
    }

    private func watch(_ name: Notification.Name, always: Bool = false) {
        watches.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, always || self.isOn() else { return }
                self.tell()
            }
        })
    }

    /// Once per turn of the run loop, never inside the drawing that caused it.
    private func tell() {
        guard !telling else { return }
        telling = true
        Task { @MainActor [weak self] in
            self?.telling = false
            self?.objectWillChange.send()
        }
    }
}

// MARK: - The band and the heading take the value on a line of their own

extension StickyHeaderView {
    /// 1.8 (§3.14): the heading in the relief of `style`; nil keeps 1.7's heading (the property's default).
    func inRelief(_ style: ReliefStyle?) -> StickyHeaderView {
        var view = self
        view.relief = style
        return view
    }
}

extension AllDayBandView {
    /// 1.8 (§3.14): the band in the relief of `style`; nil keeps 1.7's band (the property's default).
    func inRelief(_ style: ReliefStyle?) -> AllDayBandView {
        var view = self
        view.relief = style
        return view
    }
}
