import CoreGraphics
import Foundation
import InkModel
import Layout

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §2.1, §3.1, §3.2, §5.2 rows 1–3; 0r-5, 0r-6, 0r-7, 0r-67; role F): where a finger's
// tap on the paper goes in 1.8, pure. The frozen tests' `CalendarRootScreen.tapTarget` (and Kit's `HitTarget`) is asked as it
// is and never changed; this adds the items' layer (1.7's `ItemHit`) and the slabs' layer on top of its answer:
// 予定 ＞ 写真・PDF・札 ＞ 日付の字の枠 ＞ 中身のある日の板 ＞ 紙 — the order the paper draws them in (§3.12).

/// What a finger's tap on the paper opens in 1.8.
enum ReliefTarget: Equatable {
    /// A timed box of the week or the day (its layout id): the event's card.
    case event(String)
    /// A photo, a PDF or a label of 1.7 (its id): 1.7's own tap (`withItems` takes it before the relief).
    case item(String)
    /// A date's 1.0 frame (on a small screen's month the 44 pt square around the number, kept in the cell), the year's gutter
    /// number, or any date of a day without contents: the day's page, as today.
    case dateLabel(DayKey)
    /// A day with contents (its empty part, 「+n件」, a month's bar or chip, a year's chip; `pressed`: the event under the
    /// finger, the day under the point for a bar across days): the day's card.
    case daySlab(DayKey, pressed: String?)
    /// A card would open, but the Pencil is touching or lifted less than 0.5 s ago, the finger was held 0.25 s or more, or the
    /// tap is part of a double tap: nothing opens (§3.1 rows 17 and 17a, §3.4). Nor for what a finger wrote, on a day's number too (§3.2).
    case quiet
    /// The paper (and anything 1.8 does not open): the screen's tap as before.
    case paper

    /// The relief's own destinations: a card opens.
    var opensCard: Bool {
        switch self {
        case .event, .daySlab: return true
        case .item, .dateLabel, .quiet, .paper: return false
        }
    }
}

/// Which days hold contents — events, handwriting on any page, items (the day's score s > 0, §3.12). The screen answers it from
/// `DayContents` (its page) and the other pages' table (`ReliefDayIndex`, role D); a test gives a set.
struct ReliefDayMap {
    private let test: (DayKey) -> Bool

    init(days: Set<DayKey>) {
        test = { days.contains($0) }
    }

    init(_ test: @escaping (DayKey) -> Bool) {
        self.test = test
    }

    /// The days `style` draws a slab for: what the paper shows as holding something is what a finger finds, without counting again.
    init(drawn style: ReliefStyle) {
        let levels = style.dayLevels
        test = { levels[$0] != nil }
    }

    /// No day holds anything.
    static let none = ReliefDayMap(days: [])

    func hasContents(_ day: DayKey) -> Bool {
        test(day)
    }
}

/// What the days held when the tap's finger (or the pointer's click) came down (§3.1 row 9). With 「指でも書く」 the press's own dot is on
/// the paper before the tap is told (it waits about 0.35 s for a second one), so a day that held nothing would answer with a card and
/// the dot would go: the tap asks the days of its own touch-down instead.
@MainActor
final class ReliefPressDays {
    private var kept: [(began: TimeInterval, days: ReliefDayMap)] = []
    /// The click now or last down, while no finger and no Pencil came after it (the window's watch counts no click as a tap).
    private var click: TimeInterval?
    /// How many touches are remembered: a tap is told after the touches that follow it within the double tap's wait.
    static let limit = 4

    /// A touch's change (`PencilRecency.onChange`); `days`: the days now, nil where a press leaves no dot (「指でも書く」 off, read only,
    /// the week and the day).
    func receive(_ change: PencilRecencyObserver.Change, days: () -> ReliefDayMap?) {
        guard case .began(_, let kind, _, let time) = change else { return }
        click = kind == .pointer ? time : nil
        guard kind != .pencil, let map = days() else { return }
        kept = Array((kept + [(time, map)]).suffix(Self.limit))
    }

    /// The days at the touch-down of the tap whose finger came down at `began` (`PencilRecency.tapBegan`); nil: not kept, the days now.
    func days(ofTapAt began: TimeInterval?) -> ReliefDayMap? {
        guard let began = click ?? began else { return nil }
        return kept.last { $0.began == began }?.days
    }
}

enum ReliefTap {
    /// Where a finger's tap at `point` (the canvas's paper lu; a joined window's band lu) at `zoom` goes (§3.2).
    /// - `event`: the events' answer of the canvas (`withEvents`' `eventAt`, asked before `withItems`); an item's hit
    ///   (`EventHit.Kind.item`) is no event. Only the items' layer reads it (1.7's `ItemHit.target(point:event:placed:)`).
    /// - `placed`: 1.7's `PaperItemDragController.placements()` (every page of the window).
    /// - `selecting`: an event or an item is selected (or its menu is up): no card opens, the tap only clears it (1.7's R2, R3).
    /// - `recency`: the window's watch of this tap (the same value for `tapLeavesPage` and `onTap`, §3.2).
    /// - `readOnly`: 「指でも書く」 writes nothing there, a finger that went far scrolled.
    /// - `onlyWaits`: 1.9: the tap waited for a finger's next stroke on a page without a double tap (the day's).
    static func target(layout: any PageLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool,
                       currentMonth: Int, event: EventHit?, placed: [ItemHit.Placed], days: ReliefDayMap,
                       selecting: Bool, recency: PencilRecency.Snapshot, readOnly: Bool = false, onlyWaits: Bool = false) -> ReliefTarget {
        let answer = relief(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                            currentMonth: currentMonth, event: event, placed: placed, days: days)
        // 「指でも書く」: a short line on a slab is writing (「1」, a stroke of a letter), and so are the dot right after a line (「い」, a
        // dakuten) and what the next stroke follows at once: they stay, and nothing opens. A stroke that sets out beside a day's number is
        // no tap on the number either.
        let writes = allowFinger && !readOnly
        if case .dateLabel = answer, writes, !selecting, recency.wroteByTheNumber { return .quiet }
        guard answer.opensCard else { return answer }
        if selecting { return .paper }
        if (onlyWaits ? recency.quietWhereOnlyWaiting : recency.quiet) || (writes && recency.wrote) { return .quiet }
        return answer
    }

    /// The answer of the hit's layers alone (no selection, no Pencil, no hold): what `target` gives a calm finger.
    static func relief(layout: any PageLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool,
                       currentMonth: Int, event: EventHit?, placed: [ItemHit.Placed], days: ReliefDayMap) -> ReliefTarget {
        guard point.x.isFinite, point.y.isFinite else { return .paper }
        let page = local(layout, point)
        let opening = slabLayer(page: page.layout, point: page.point, zoom: zoom, smallScreen: smallScreen,
                                allowFinger: allowFinger, currentMonth: currentMonth, days: days)
        // An event (a box, a bar, a chip) wins over an item; an item over the date frames, the day slabs and the paper.
        if case .event = opening.layer { return opening.target }
        let realEvent = event?.kind == .item ? nil : event
        if case .item(let id, _, _)? = ItemHit.target(point: point, event: realEvent, placed: realEvent == nil ? placed : []) {
            return .item(id)
        }
        return opening.target
    }

    /// The slab under `point` for hold then up (`InkCanvasView.reliefSlabAt`, §3.3): the timed box, or the day with contents
    /// (a date number or a chip lies on its day's slab: the day is answered). nil on the paper, on a day without contents, on the
    /// year's gutter, outside the pages and on an item of `placed` no `event` covers (§3.1 row 13, 0r-133: a finger that sets out
    /// too early to drag it scrolls, as in 1.7). `paperRect` is the canvas's lu (the window's on a joined path).
    static func slab(layout: any PageLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool,
                     currentMonth: Int, days: ReliefDayMap, event: EventHit? = nil, placed: [ItemHit.Placed] = []) -> ReliefSlab? {
        guard point.x.isFinite, point.y.isFinite, event != nil || ItemHit.top(at: point, in: placed) == nil else { return nil }
        let page = local(layout, point)
        let found = slabLayer(page: page.layout, point: page.point, zoom: zoom, smallScreen: smallScreen,
                              allowFinger: allowFinger, currentMonth: currentMonth, days: days)
        switch found.target {
        case .event(let id):
            guard let box = page.layout.timedBoxes.first(where: { $0.eventId == id && $0.frame.contains(page.point) })
                    ?? page.layout.timedBoxes.first(where: { $0.eventId == id }) else { return nil }
            return ReliefSlab(kind: .event(id), paperRect: box.frame.offsetBy(dx: page.originX, dy: 0))
        case .daySlab(let day, let pressed):
            guard let slab = daySlab(page.layout, day) else { return nil }
            return ReliefSlab(kind: .day(day, pressed: pressed), paperRect: slab.offsetBy(dx: page.originX, dy: 0))
        case .dateLabel(let day):
            guard found.layer != .gutter, days.hasContents(day), let slab = daySlab(page.layout, day) else { return nil }
            return ReliefSlab(kind: .day(day, pressed: nil), paperRect: slab.offsetBy(dx: page.originX, dy: 0))
        case .item, .quiet, .paper:
            return nil
        }
    }

    /// Every slab the paper draws in `style` on `layout` (the canvas's lu), with its level.
    static func slabs(of style: ReliefStyle, layout: any PageLayout) -> [(rect: CGRect, level: ReliefLevel)] {
        let subjects = style.eventRelief.isEmpty ? style.dayLevels.filter { $0.value != .flat }.map { ReliefCardSubject.day($0.key, pressed: nil) }
            : style.eventRelief.keys.map { .event($0) }
        return subjects.flatMap { subject in slabRects(of: subject, layout: layout).map { ($0, style.level(of: subject)) } }
    }

    /// The places of `subject`'s slab on `layout` (the canvas's lu): an event over midnight has two boxes, and a joined window may
    /// hold a day on two pages.
    static func slabRects(of subject: ReliefCardSubject, layout: any PageLayout) -> [CGRect] {
        let pages: [(layout: any PageLayout, x: CGFloat)]
        if let span = layout as? SpanLayout {
            pages = span.pages.enumerated().map { ($0.element, span.origin(ofSlot: $0.offset)) }
        } else {
            pages = [(layout, 0)]
        }
        return pages.flatMap { page, x -> [CGRect] in
            switch subject {
            case .event(let id): return page.timedBoxes.filter { $0.eventId == id }.map { $0.frame.offsetBy(dx: x, dy: 0) }
            case .day(let day, _): return daySlab(page, day).map { [$0.offsetBy(dx: x, dy: 0)] } ?? []
            }
        }
    }

    /// 立体の行き先（event・daySlab）は true、quiet は false、ほか（item・dateLabel・paper）は nil: the screen's
    /// `tapLeavesPage:` closure (today's `CalendarRootScreen.leavesPage`) answers those, and the items' answer is the outer
    /// `withItems`'s (`ItemHit.leavesPage`) before this.
    static func leavesPage(_ target: ReliefTarget) -> Bool? {
        switch target {
        case .event, .daySlab: return true
        case .quiet: return false
        case .item, .dateLabel, .paper: return nil
        }
    }

    // MARK: - The layers

    private enum Layer: Equatable {
        case event, date, gutter, slab, paper
    }

    /// The page under a point (a joined window: the slot's page and the point in its lu) and its left edge in the canvas's lu.
    private static func local(_ layout: any PageLayout, _ point: CGPoint) -> (layout: any PageLayout, point: CGPoint, originX: CGFloat) {
        guard let span = layout as? SpanLayout, !span.pages.isEmpty else { return (layout, point, 0) }
        let slot = span.slot(atX: point.x)
        return (span.pages[slot], span.localPoint(point, inSlot: slot), span.origin(ofSlot: slot))
    }

    /// The events', the date frames' and the slabs' layers on one page (its own lu), from the frozen `tapTarget`'s answer.
    private static func slabLayer(page: any PageLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool,
                                  currentMonth: Int, days: ReliefDayMap) -> (target: ReliefTarget, layer: Layer) {
        // A year's chip (thick or thin) is its day's slab with the event pressed (the frozen answer of a thin chip is `.date`).
        if let year = page as? YearPageLayout, let chip = year.chips.first(where: { $0.frame.contains(point) }) {
            return (.daySlab(chip.day, pressed: chip.eventId), .event)
        }
        let base = CalendarRootScreen.tapTarget(layout: page, point: point, zoom: zoom, smallScreen: smallScreen,
                                                allowFinger: allowFinger, currentMonth: currentMonth)
        switch base {
        case .timedBox(let id)?:
            return (.event(id), .event)
        case .allDayBar(let id)?, .timedChip(let id)?:
            // A month's bar or chip (a year's is above): the day under the point (a bar across days: the cell under the finger).
            guard let day = page.dayAt(point: point) else { return (.paper, .paper) }
            return (.daySlab(day, pressed: id), .event)
        case .moreChips(let day)?:
            return (.daySlab(day, pressed: nil), .slab)
        case .date(let day)?:
            if let year = page as? YearPageLayout, year.gutterDay(at: point, numberOnly: false) != nil {
                return (.dateLabel(day), .gutter)
            }
            guard days.hasContents(day) else { return (.dateLabel(day), .date) }
            if onDateFrame(page: page, point: point, day: day, zoom: zoom, smallScreen: smallScreen) {
                return (.dateLabel(day), .date)
            }
            return (.daySlab(day, pressed: nil), .slab)
        case nil:
            guard page.kind == .month || page.kind == .year, let day = page.dayAt(point: point), days.hasContents(day) else {
                return (.paper, .paper)
            }
            return (.daySlab(day, pressed: nil), .slab)
        }
    }

    /// Is `point` on the 1.0 date frame of `day` (a day with contents)? The month: the 1.0 frame (`hit(at:)`'s 192 × 24), on a
    /// small screen the 44 pt square centred on the number and kept in the cell. The year: the 1.0 weekday frame (40 × 28) on a
    /// large screen; on a small screen none (the whole cell is the slab: it is smaller than 44 pt).
    static func onDateFrame(page: any PageLayout, point: CGPoint, day: DayKey, zoom: CGFloat, smallScreen: Bool) -> Bool {
        if let month = page as? MonthPageLayout {
            guard let label = month.dateLabels.first(where: { $0.day == day }) else { return false }
            if smallScreen, zoom.isFinite, zoom > 0, let cell = month.cells[.day(day)] {
                return smallMonthTarget(label: label.frame, cell: cell, zoom: zoom).contains(point)
            }
            return label.frame.contains(point)
        }
        if let year = page as? YearPageLayout {
            guard !smallScreen else { return false }
            return year.dateLabels.contains { $0.day == day && $0.frame.contains(point) }
        }
        return false
    }

    /// The small screen's month date target (§3.1 row 8): `ReliefNumbers.smallScreenDateTarget` pt (in lu at `zoom`) square,
    /// centred on the number (the number's box starts at the label's left and is as tall as the label), moved into the cell and
    /// cut to it.
    static func smallMonthTarget(label: CGRect, cell: CGRect, zoom: CGFloat) -> CGRect {
        let side = ReliefNumbers.smallScreenDateTarget / zoom
        let centre = CGPoint(x: label.minX + label.height / 2, y: label.midY)
        var square = CGRect(x: centre.x - side / 2, y: centre.y - side / 2, width: side, height: side)
        if square.minX < cell.minX { square.origin.x = cell.minX }
        if square.maxX > cell.maxX { square.origin.x = cell.maxX - side }
        if square.minY < cell.minY { square.origin.y = cell.minY }
        if square.maxY > cell.maxY { square.origin.y = cell.maxY - side }
        return square.intersection(cell)
    }

    /// The slab of `day` as the paper draws it (`ReliefSlabPlan.geometry`: its face and its side band): the cell less the paper around it,
    /// so a slab that rises leaves its neighbours and the cells' lines where they are.
    static func daySlab(_ page: any PageLayout, _ day: DayKey) -> CGRect? {
        dayCell(page, day)?.insetBy(dx: ReliefPaper.dayMargin(page.kind), dy: ReliefPaper.dayMargin(page.kind))
    }

    /// The cell of `day` on a month or a year page (its own lu).
    static func dayCell(_ page: any PageLayout, _ day: DayKey) -> CGRect? {
        if let month = page as? MonthPageLayout { return month.cells[.day(day)] }
        if let year = page as? YearPageLayout, year.year == day.year { return year.cellFrame(month: day.month, day: day.day) }
        return nil
    }
}

/// The neighbours of a card on its page or in its joined window (§3.5: ‹ ›, a swipe and 「2 / 7」): in the order of time, each of them once.
enum ReliefSteps {
    /// The timed events of a week or a day. By their times, not by where their boxes stand: of two at one time the right one would come
    /// after everything below the left one.
    static func events(of page: any PageLayout) -> [ReliefCardSubject] {
        var seen = Set<String>()
        return page.timedBoxes.sorted { ($0.day, $0.startMinute, $0.column) < ($1.day, $1.startMinute, $1.column) }
            .compactMap { seen.insert($0.eventId).inserted ? .event($0.eventId) : nil }
    }

    /// The days with contents of a month or a year. A month's grid also has the last and the first days of its neighbours, so in a joined
    /// window a day is on two pages: twice in the list, › would go from the first place of it back to the days before.
    static func days(of page: any PageLayout, holding days: ReliefDayMap) -> [ReliefCardSubject] {
        var shown = Set<DayKey>()
        for page in (page as? SpanLayout)?.pages ?? [page] {
            if let month = page as? MonthPageLayout {
                shown.formUnion(month.dateLabels.map(\.day))
            } else if let year = page as? YearPageLayout {
                shown.formUnion((0..<366).map { DayKey(year: year.year, month: 1, day: 1).adding(days: $0) }.filter { $0.year == year.year })
            }
        }
        return shown.sorted().filter(days.hasContents).map { .day($0, pressed: nil) }
    }
}
