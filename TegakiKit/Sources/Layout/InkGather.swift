import Foundation
import CoreGraphics

/// 1.8 (docs/R1_8_CONTRACT.md §3.9, §3.12, 0r-25; L288 5 (form C); the owner's answer (3) of 2026-12-20; role K): which
/// lines of which pages belong to a day and to an event. Pure: the card reads the pages when it opens, `ReliefDayTable`
/// keeps the days of each page for the slabs, and both decide with these functions (one rule for the cards, the slabs'
/// scores and `DayContents`).
///
/// A day's lines (`inkDays`, `strokeIds(of:in:)`):
/// - year `y-YYYY`: the cell `MM-DD` of a date that exists in that year;
/// - month `m1-YYYY-MM`: the cell `YYYY-MM-DD` (also a neighbour month's faded day);
/// - week `w-<first day>`: a `grid` line whose bounding box's centre is in the day's column (the nearest column: the time
///   gutter counts as the first column, as `DayContents` and 1.7's `PaperItems` count; the week memo `extra` is no day's);
/// - day `d-YYYY-MM-DD`: every line (`grid` and `extra`);
/// - week band `wa-<first day>`: the cell `band:YYYY-MM-DD` of a day of that week; day band `da-YYYY-MM-DD`: every line;
/// - day card `dc-YYYY-MM-DD`: every line; event card `ec-…`: the cell `note:YYYY-MM-DD`.
///
/// K-11: the two week starts are two pages; only the pages of the current setting's form are read (`isCurrentForm`). A
/// page's own days do not depend on the setting (its id says its form), so a saved table stays right when it changes.
///
/// An event's lines (`nearStrokes`, form C): on the week and day pages, a `grid` line whose bounding box's centre lies from
/// 30 minutes before the box's start to 30 minutes after its end, and from 8 lu left of the box to 8 lu right of it (the
/// edges belong to it); on the day page also a line at that height in the memo column on the right (x 660…1000).
public enum InkGather {
    /// ±30 minutes around the box (form C).
    public static let nearMinutes = 30
    /// The box widened by 8 lu on both sides (form C).
    public static let nearWiden: CGFloat = 8

    /// One live line as the rules read it: its id, its cell and its bounding box in its cell's coordinates (lu; for
    /// `grid`, whose corner is the paper's, the same as paper coordinates). `bounds` is nil for a line without points
    /// (it then belongs to no week column and is near no event).
    public struct Stroke: Equatable, Sendable {
        public var id: String
        public var cell: CellKey
        public var bounds: CGRect?

        public init(id: String, cell: CellKey, bounds: CGRect?) {
            self.id = id
            self.cell = cell
            self.bounds = bounds
        }
    }

    /// One page: its id and its live lines.
    public struct Page: Equatable, Sendable {
        public var pageId: String
        public var strokes: [Stroke]

        public init(pageId: String, strokes: [Stroke]) {
            self.pageId = pageId
            self.strokes = strokes
        }
    }

    /// Where a day's lines lie, in the order the day card lists the other pages.
    public enum Place: Int, CaseIterable, Comparable, Sendable {
        case year, month, weekColumn, day, bandWeek, bandDay, dayCard, eventCard

        public static func < (lhs: Place, rhs: Place) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    // MARK: - The days of a page

    /// The place of a page id, nil for an id none of the rules reads.
    public static func place(of pageId: String) -> Place? {
        if let kind = CardPageKey.kind(of: pageId) {
            switch kind {
            case .bandWeek: return .bandWeek
            case .bandDay: return .bandDay
            case .dayCard: return .dayCard
            case .eventCard: return .eventCard
            }
        }
        guard let parsed = PageNavigation.parse(pageId: pageId) else { return nil }
        switch parsed.kind {
        case .year: return .year
        case .month: return .month
        case .week: return .weekColumn
        case .day: return .day
        }
    }

    /// Is the page read under `weekStart`? A week page `w-` and a week band `wa-` only when their date is the first day of
    /// a week of that form (a Monday for `.monday`, a Sunday for `.sunday`); every other page always.
    public static func isCurrentForm(pageId: String, weekStart: WeekStart) -> Bool {
        if let parsed = PageNavigation.parse(pageId: pageId), parsed.kind == .week {
            return WeekStart(weekPageDate: parsed.focus) == weekStart
        }
        if let start = CardPageKey.bandWeekStart(pageId) {
            return start == weekStart
        }
        return true
    }

    /// The days the page holds a line of (the rules above, from the page's own id; empty for an id none reads). A page holds
    /// thousands of lines and a paper asks at every line written: the id is read once, and where a line's day is its cell's,
    /// each cell once.
    public static func inkDays(pageId: String, strokes: [Stroke]) -> Set<DayKey> {
        guard let form = PageForm(pageId) else { return [] }
        var out = Set<DayKey>()
        if form.cellDecides {
            var cells = Set<CellKey>()
            for stroke in strokes where cells.insert(stroke.cell).inserted {
                if let day = form.day(of: stroke) { out.insert(day) }
            }
        } else {
            for stroke in strokes {
                if let day = form.day(of: stroke) { out.insert(day) }
            }
        }
        return out
    }

    /// The ids of the page's lines of `day`, sorted.
    public static func strokeIds(of day: DayKey, in page: Page) -> [String] {
        guard let form = PageForm(page.pageId) else { return [] }
        return page.strokes.filter { form.day(of: $0) == day }.map(\.id).sorted()
    }

    /// The day one line of the page belongs to, nil when none.
    public static func day(of stroke: Stroke, pageId: String) -> DayKey? {
        PageForm(pageId)?.day(of: stroke)
    }

    /// What a page's id says about its lines' days, read once for all of them.
    private enum PageForm {
        case year(Int), month, week(DayKey), bandWeek(DayKey), eventCard
        /// Every line is of this day (the day page, the day's band, the day card's margin).
        case whole(DayKey)

        init?(_ pageId: String) {
            if let kind = CardPageKey.kind(of: pageId) {
                switch kind {
                case .bandWeek:
                    guard let first = CardPageKey.day(of: pageId) else { return nil }
                    self = .bandWeek(first)
                case .bandDay, .dayCard:
                    guard let day = CardPageKey.day(of: pageId) else { return nil }
                    self = .whole(day)
                case .eventCard:
                    self = .eventCard
                }
                return
            }
            guard let parsed = PageNavigation.parse(pageId: pageId) else { return nil }
            switch parsed.kind {
            case .day: self = .whole(parsed.focus)
            case .week: self = .week(parsed.focus)
            case .month: self = .month
            case .year: self = .year(parsed.focus.year)
            }
        }

        /// Do two lines of the same cell always have the same day? (On the week page the column under the line decides.)
        var cellDecides: Bool {
            if case .week = self { return false }
            return true
        }

        func day(of stroke: Stroke) -> DayKey? {
            switch self {
            case .whole(let day):
                return day
            case .week(let first):
                guard stroke.cell == .grid, let bounds = stroke.bounds, bounds.midX.isFinite else { return nil }
                return first.adding(days: weekColumn(atX: MUT("RF-13") ? bounds.minX : bounds.midX))
            case .month:
                guard let d = stroke.cell.day, d.description == stroke.cell.raw else { return nil }
                return d
            case .year(let year):
                guard let md = stroke.cell.yearMonthDay else { return nil }
                let d = DayKey(year: year, month: md.month, day: md.day)
                return d.isValid ? d : nil
            case .bandWeek(let first):
                guard let d = CardPageKey.bandCellDay(stroke.cell),
                      (0..<PaperSpec.weekColumns).contains(d.dayNumber - first.dayNumber) else { return nil }
                return d
            case .eventCard:
                return CardPageKey.noteCellDay(stroke.cell)
            }
        }
    }

    /// The week's column (0…6) under paper x: the nearest column, so the time gutter and anything left of the paper is the
    /// first column and anything right of it the last (the same as 1.7's `PaperItems.weekColumn(atX:)`, which
    /// `DayContents` uses; `InkGatherTests` holds the two together).
    public static func weekColumn(atX x: CGFloat) -> Int {
        let raw = floor((x - PaperSpec.weekGutter) / PaperSpec.weekColumnWidth + 1e-9)
        guard raw.isFinite else { return 0 }
        return Int(min(max(raw, 0), CGFloat(PaperSpec.weekColumns - 1)))
    }

    // MARK: - The day card

    /// The page the card was opened over.
    public enum Opener: Equatable, Sendable {
        /// A cell of the year or month page `pageId` (its slab, 「+n件」, an event of the cell, the day's element): that page's
        /// lines of the day come first as 「このページ」.
        case cell(pageId: String)
        /// The paper of `pageId` is open behind the card (the week or day header, an item's menu): its lines are read on
        /// the paper and are not shown.
        case paper(pageId: String)
        /// No page is open (tests, tools).
        case none
    }

    /// One page's lines of the day.
    public struct Group: Equatable, Sendable {
        public var pageId: String
        public var place: Place
        public var strokeIds: [String]

        public init(pageId: String, place: Place, strokeIds: [String]) {
            self.pageId = pageId
            self.place = place
            self.strokeIds = strokeIds
        }
    }

    /// What the day card gathers.
    public struct DayCard: Equatable, Sendable {
        /// The opened year or month page's lines of the day (`Opener.cell`), shown first and large.
        public var thisPage: Group?
        /// The other pages' lines of the day, by place (year, month, week column, day, week band, day band), then page id.
        /// The opened page is never here.
        public var otherPages: [Group]
        /// The day card's own margin `dc-` (shown as the margin; counted here).
        public var margin: Group?
        /// The margins `ec-` of events written on the day (`note:YYYY-MM-DD`), by page id (shown in the events' section).
        public var eventMargins: [Group]

        public init(thisPage: Group? = nil, otherPages: [Group] = [], margin: Group? = nil, eventMargins: [Group] = []) {
            self.thisPage = thisPage
            self.otherPages = otherPages
            self.margin = margin
            self.eventMargins = eventMargins
        }

        /// Every page that holds a line of the day, sorted (what the slab's score counts as places).
        public var inkPageIds: [String] {
            ([thisPage, margin].compactMap { $0 } + otherPages + eventMargins).map(\.pageId).sorted()
        }
    }

    /// The day card's lines of `day` from `pages` under `weekStart` (pages of the other week form are left out).
    public static func dayCard(_ day: DayKey, pages: [Page], opener: Opener, weekStart: WeekStart) -> DayCard {
        var out = DayCard()
        for page in pages where isCurrentForm(pageId: page.pageId, weekStart: weekStart) {
            guard let place = place(of: page.pageId) else { continue }
            let ids = strokeIds(of: day, in: page)
            guard !ids.isEmpty else { continue }
            let group = Group(pageId: page.pageId, place: place, strokeIds: ids)
            switch opener {
            case .cell(let opened) where opened == page.pageId:
                if !MUT("RF-14") { out.thisPage = group }
                continue
            case .paper(let opened) where opened == page.pageId:
                continue
            default:
                break
            }
            switch place {
            case .dayCard: out.margin = group
            case .eventCard: out.eventMargins.append(group)
            default: out.otherPages.append(group)
            }
        }
        out.otherPages.sort { $0.place != $1.place ? $0.place < $1.place : $0.pageId < $1.pageId }
        out.eventMargins.sort { $0.pageId < $1.pageId }
        return out
    }

    // MARK: - An event's lines (form C)

    /// The ids of the lines near the event's box on the week page `layout` (form C), sorted.
    public static func nearStrokes(box: TimedEventBox, week layout: WeekPageLayout, strokes: [Stroke]) -> [String] {
        let near = isNear(box: box, week: layout)
        return strokes.compactMap { near($0) ? $0.id : nil }.sorted()
    }

    /// Is any line near the event's box on the week page (`nearStrokes` is not empty)?
    public static func holdsNear(box: TimedEventBox, week layout: WeekPageLayout, strokes: [Stroke]) -> Bool {
        strokes.contains(where: isNear(box: box, week: layout))
    }

    /// The ids of the lines near the event's box on the day page `layout` (form C, and the memo column at that height),
    /// sorted.
    public static func nearStrokes(box: TimedEventBox, day layout: DayPageLayout, strokes: [Stroke]) -> [String] {
        let near = isNear(box: box, day: layout)
        return strokes.compactMap { near($0) ? $0.id : nil }.sorted()
    }

    /// Is any line near the event's box on the day page (`nearStrokes` is not empty)?
    public static func holdsNear(box: TimedEventBox, day layout: DayPageLayout, strokes: [Stroke]) -> Bool {
        strokes.contains(where: isNear(box: box, day: layout))
    }

    private static func isNear(box: TimedEventBox, week layout: WeekPageLayout) -> (Stroke) -> Bool {
        let y0 = layout.minutesToY(box.startMinute - nearMinutes), y1 = layout.minutesToY(box.endMinute + nearMinutes)
        let left = box.frame.minX - nearWiden, right = box.frame.maxX + nearWiden
        if MUT("RF-46") { return { near($0, y0: y0, y1: y1) { x in layout.column(atX: x) == layout.days.firstIndex(of: box.day) } } }
        if MUT("RF-56") { return { near($0, y0: y0, y1: y1) { x in x >= box.frame.minX - PaperSpec.weekBoxGap / 2 && x <= box.frame.maxX + PaperSpec.weekBoxGap / 2 } } }
        return { near($0, y0: y0, y1: y1) { x in x >= left && x <= right } }
    }

    private static func isNear(box: TimedEventBox, day layout: DayPageLayout) -> (Stroke) -> Bool {
        let y0 = layout.minutesToY(box.startMinute - nearMinutes), y1 = layout.minutesToY(box.endMinute + nearMinutes)
        let left = box.frame.minX - nearWiden, right = box.frame.maxX + nearWiden
        return {
            near($0, y0: y0, y1: y1) { x in
                (x >= left && x <= right) || (x >= PaperSpec.dayTimelineRight && x <= PaperSpec.dayWidth)
            }
        }
    }

    private static func near(_ stroke: Stroke, y0: CGFloat, y1: CGFloat, x inside: (CGFloat) -> Bool) -> Bool {
        guard let b = stroke.bounds, b.midX.isFinite, b.midY.isFinite, b.midY >= y0, b.midY <= y1, inside(b.midX) else { return false }
        return stroke.cell == .grid
    }
}
