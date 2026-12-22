import CoreGraphics
import Foundation
import InkModel
import Layout

// 1.8 (docs/R1_8_CONTRACT.md §3.10, §4 K-2 K-3 K-4 K-9 K-10, 0r-26, 0r-27, 0r-63, 0r-71; role M): the pure parts of a card's
// margin — which page and cell it writes, its one layout (1,000 lu wide, origin at the margin's top-left, K-4), its height in
// points, and which event margins of a day no event reaches any more (「結び先の無い手書き」). No UIKit, no PencilKit: the canvas
// (`CardMarginCanvas.swift`) and the session (`CardMarginSession.swift`) build on these, and `CardInkPageTests` reads them alone.
// The ids and the cells themselves are the Kit's (`CardPageKey`, role K); nothing here makes an id another way.

/// What a card's margin writes into (§3.10): the day card's `dc-YYYY-MM-DD` with its one cell `note`, or an event card's
/// `ec-<32 lower-case hex>` with the cell `note:YYYY-MM-DD` of the event's start day when the line is written (0r-27). One margin
/// is one page, and only the margin writes it (K-3).
struct CardMarginTarget: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case day, event
    }

    let kind: Kind
    let pageId: String
    /// The cell a new line goes into.
    let writeCell: CellKey

    /// The day card of `day`: `dc-YYYY-MM-DD`, cell `note`.
    static func day(_ day: DayKey) -> CardMarginTarget {
        CardMarginTarget(kind: .day, pageId: CardPageKey.dayCard(day), writeCell: CardPageKey.dayNoteCell)
    }

    /// The card of a saved event (`CardEventIdentity.key`), cell `note:<its start day>`; nil while the event is not saved yet
    /// (its external id changes at the first save, RP-8 (1); RF-42) and for an event without any id.
    static func event(_ event: CardEventIdentity, deviceTimeZone: TimeZone = .current) -> CardMarginTarget? {
        guard let pageId = event.key(deviceTimeZone: deviceTimeZone) else { return nil }
        return CardMarginTarget(kind: .event, pageId: pageId, writeCell: CardPageKey.eventNoteCell(event.startDay))
    }
}

/// An event as its card reads it, as far as the margin's key needs (§3.10): plain values, so the card host (role F) and the
/// card's facts (role D) hand them over without EventKit. The key is the Kit's (`CardPageKey.eventCard(externalId:…)`, 0r-63,
/// 0r-71): a repeating event's occurrence keys on its series and its day, an event that does not repeat on its id alone.
struct CardEventIdentity: Equatable, Sendable {
    /// `calendarItemExternalIdentifier` (nil or empty when EventKit gives none).
    var externalId: String?
    /// `calendarItemIdentifier`: the key's source when the external id is missing or empty — then the margin is bound on this
    /// device only and shows on another device as 「結び先の無い手書き」 (§3.10 「外の id が無い…時」).
    var itemId: String
    /// `occurrenceDate` (the start for an event that does not repeat).
    var occurrenceDate: Date
    /// The event's own time zone (nil: floating).
    var timeZone: TimeZone?
    var allDay: Bool
    /// `hasRecurrenceRules || isDetached` (0r-71: only these add the day to the key).
    var repeats: Bool
    /// The event is saved in the store (false for an event being made: no key before its first save, RF-42).
    var isSaved: Bool
    /// The event's start day as the paper shows it (the day of the cell `note:YYYY-MM-DD` a new line goes into, 0r-27).
    var startDay: DayKey

    /// The id the key is made from: the external id, else `calendarItemIdentifier`.
    var sourceId: String {
        if let external = externalId, !external.isEmpty { return external }
        return itemId
    }

    /// The margin's page id (`ec-…`), nil before the save and without any id.
    func key(deviceTimeZone: TimeZone = .current) -> String? {
        CardPageKey.eventCard(externalId: sourceId, occurrenceDate: occurrenceDate, timeZone: timeZone, allDay: allDay,
                              repeats: repeats, isSaved: isSaved, deviceTimeZone: deviceTimeZone)
    }
}

// MARK: - The layout

/// The one layout of a margin page for the frozen `InkLedger` (K-4): every cell starts at the margin's top-left (0, 0) and is
/// `CardPageKey.marginWidth` (1,000 lu) wide, whatever the card's width in points (that only changes the canvas's zoom). New
/// lines go into `writeCell`; an event margin also shows its lines of the other days (`note:YYYY-MM-DD` of an event that moved
/// since, §3.10: they stay where they were written and keep their own cell, K-2). A cell that is not a margin cell of this page's
/// form stays in the page but is not drawn (a newer version's).
struct CardMarginLayout: PageLayout, Equatable {
    let kind: PageKind = .day
    let pageId: String
    let writeCell: CellKey
    let cells: [CellKey: CGRect]
    let size: CGSize

    init(target: CardMarginTarget, page: InkPage) {
        pageId = target.pageId
        writeCell = target.writeCell
        let rect = CGRect(x: 0, y: 0, width: CardPageKey.marginWidth, height: CardMarginMetrics.cellHeight)
        var cells: [CellKey: CGRect] = [target.writeCell: rect]
        if target.kind == .event {
            for stroke in page.strokes.values where page.deleted[stroke.id] == nil && CardPageKey.noteCellDay(stroke.cell) != nil {
                cells[stroke.cell] = rect
            }
        }
        self.cells = cells
        size = CGSize(width: CardPageKey.marginWidth, height: CardMarginMetrics.cellHeight)
    }

    var dateLabels: [DateLabel] { [] }
    var allDayBars: [AllDayBar] { [] }
    var timedBoxes: [TimedEventBox] { [] }
    var nowLine: NowLine? { nil }

    func cell(at point: CGPoint) -> CellKey? {
        guard point.x.isFinite, point.y.isFinite, point.x >= 0, point.x <= size.width, point.y >= 0, point.y <= size.height else { return nil }
        return writeCell
    }

    /// Every new line goes into the write cell (the margin is one cell; K-4).
    func inkCell(forCenter point: CGPoint) -> CellKey {
        writeCell
    }

    /// The margin grows by its own rule (`CardMarginMetrics.height`), never the ledger's relayout.
    func growsWithInk(_ cell: CellKey) -> Bool { false }
    func hit(at point: CGPoint) -> HitTarget? { nil }
    func band(atY y: CGFloat) -> PageBand? { nil }
    func bandTop(_ band: PageBand) -> CGFloat? { nil }
    func eventRange(for rect: CGRect, now: Date, calendar: Calendar) -> EventRange? { nil }
    func snapRect(for range: EventRange, calendar: Calendar) -> CGRect? { nil }

    static func == (lhs: CardMarginLayout, rhs: CardMarginLayout) -> Bool {
        lhs.pageId == rhs.pageId && lhs.writeCell == rhs.writeCell && lhs.cells == rhs.cells && lhs.size == rhs.size
    }
}

// MARK: - The height

/// The margin's height in points (§3.10, 0r-26): the day card 160〜210 pt, the event card 160 pt; 80 pt more each time the
/// handwriting comes within `growMargin` of the bottom, at most 480 pt more. The numbers are 【見込み】 (§3.10) and the day card's
/// two bases (iPhone 160, iPad 210) and `growMargin` are role M's reading 【仮】, to be looked at in the D1 photos and the owner's
/// table.
enum CardMarginMetrics {
    /// The day card's margin on an iPad's card (the regular form, `CardSize.isCompact` false).
    static let dayRegularBase: CGFloat = 210
    /// The day card's margin on an iPhone's card (the compact form).
    static let dayCompactBase: CGFloat = 160
    /// The event card's margin.
    static let eventBase: CGFloat = 160
    static let growStep: CGFloat = 80
    static let maxGrow: CGFloat = 480
    /// The margin grows when the handwriting's bottom comes closer than this to the margin's bottom (pt; as the band's
    /// `BandInkLayout.growMarginPoints`).
    static let growMargin: CGFloat = 12
    /// The ruled lines' spacing (lu: they scale with the card, so a line written on a rule stays on it on every device).
    static let ruleSpacing: CGFloat = 56
    /// The height of a margin cell for the ledger (lu): the largest coordinate a point may have (`InkPoint.maxCoordinate`), so
    /// every line of the margin, however tall it grew, is in its cell.
    static let cellHeight: CGFloat = InkPoint.maxCoordinate

    static func base(_ kind: CardMarginTarget.Kind, compact: Bool) -> CGFloat {
        switch kind {
        case .day: return compact ? dayCompactBase : dayRegularBase
        case .event: return eventBase
        }
    }

    /// The tallest margin of `base` (pt).
    static func maxHeight(base: CGFloat) -> CGFloat {
        base + maxGrow
    }

    /// The height (pt) for handwriting whose bottom is `inkBottom` points below the margin's top (nil: none): `base`, then
    /// `growStep` more each time the bottom comes within `growMargin` of the bottom, at most `base + maxGrow`.
    static func height(base: CGFloat, inkBottom: CGFloat?) -> CGFloat {
        let base = base.isFinite && base > 0 ? base : eventBase
        guard let bottom = inkBottom, bottom.isFinite, bottom > 0 else { return base }
        let need = bottom + growMargin - base
        guard need > 0 else { return base }
        let steps = (need / growStep).rounded(.up)
        return min(maxHeight(base: base), base + steps * growStep)
    }

    /// The lowest point (lu below the margin's top) of the live lines of `page` that the margin draws (`layout`'s cells), nil
    /// without any.
    static func inkBottom(of page: InkPage, layout: CardMarginLayout) -> CGFloat? {
        var bottom: CGFloat?
        for stroke in page.strokes.values where page.deleted[stroke.id] == nil && layout.cells[stroke.cell] != nil {
            bottom = max(bottom ?? 0, stroke.bottom)
        }
        return bottom
    }

    /// Is a new line centred at `center` (lu) inside a margin that may grow to `maxHeightLu`? A line centred outside is
    /// dropped before it reaches the ledger (as the paper's M4C-25).
    static func keeps(center: CGPoint, maxHeightLu: CGFloat) -> Bool {
        guard center.x.isFinite, center.y.isFinite else { return false }
        return center.x >= 0 && center.x <= CardPageKey.marginWidth && center.y >= 0 && center.y <= maxHeightLu
    }
}

// MARK: - 「結び先の無い手書き」

/// The event margins of a day that no current event reaches (§3.10 「結び先の無い手書き」): an `ec-` page whose key no event
/// has any more — the event was made anew by the calendar, 「この回から後」 split it, the whole series moved across days, it
/// gained or lost its repeat, or its external id changed with a sync — is shown on the day card of its cells' days, read
/// only (erased only with the eraser in its own margin; never moved onto another key, K-2).
///
/// The table that finds them (page id → the days of its lines) is the one day table in `Caches` (the Kit's `ReliefDayTable`,
/// kept by role D's `ReliefDayIndex`: an `ec-` page's days are its `note:YYYY-MM-DD` cells, `InkGather.inkDays`). No second
/// table is kept (0r-54: one table), and no file date is read.
enum CardMarginOrphans {
    /// The `ec-` pages of `table` with a live line on `day`, sorted.
    static func eventMarginPages(on day: DayKey, table: ReliefDayTable) -> [String] {
        let key = day.description
        return table.pages.compactMap { pageId, entry in
            CardPageKey.kind(of: pageId) == .eventCard && entry.ink.contains(key) ? pageId : nil
        }.sorted()
    }

    /// The keys of `events` (the events the card host knows now; events not saved yet give none).
    static func liveKeys(_ events: [CardEventIdentity], deviceTimeZone: TimeZone = .current) -> Set<String> {
        Set(events.compactMap { $0.key(deviceTimeZone: deviceTimeZone) })
    }

    /// Of `pageIds` (event margins with lines of one day), those `liveKeys` does not hold, in their order; ids that are not
    /// `ec-` pages are left out.
    static func orphans(_ pageIds: [String], liveKeys: Set<String>) -> [String] {
        pageIds.filter { CardPageKey.kind(of: $0) == .eventCard && !liveKeys.contains($0) }
    }

    /// The orphans of `day`: `eventMarginPages(on:table:)` less the keys of `events`.
    static func orphans(on day: DayKey, table: ReliefDayTable, events: [CardEventIdentity],
                        deviceTimeZone: TimeZone = .current) -> [String] {
        orphans(eventMarginPages(on: day, table: table), liveKeys: liveKeys(events, deviceTimeZone: deviceTimeZone))
    }
}
