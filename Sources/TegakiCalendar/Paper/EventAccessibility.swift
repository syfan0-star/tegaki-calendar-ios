import Foundation
import Layout
import UIKit

// 1.5 (docs/R1_5_CONTRACT.md §2 (the V row), §2.1, §3.5, §3.8, §3.9, §3.14, §5.5, §7.1; 0i-21, 0i-24, 0i-64): VoiceOver on
// the events of the paper. The canvas knows nothing of this file: the screen builds the items here
// (`EventAccessibility.items`), hands them to the canvas as `InkCanvasView.eventSpoken`, and hands it the closure
// `makeEventElements`, which calls `EventAccessibility.elements` with the screen's ports (`EventSpokenPorts`). The canvas puts
// what the closure returns into `canvas.accessibilityElements` (R4-13), never into its container. In screenshot mode the
// screen passes no items, and the canvas leaves its elements alone (0i-24).
//
// What V decided here (to be written in docs/R1_5.md by the lead):
// - The elements: one per box of the week's and the day's time grid (an event cut at midnight has one per day), one per bar
//   of the month (an all-day event over two week rows has two) and per event chip of the month (not 「+n件」), and one per
//   event and month column of the year (its chips of that month joined, since an all-day event of ten days would be read
//   ten times; a thin chip, whose tap opens the day, has none). The band of the week and the day keeps its buttons.
// - The order (§3.14 "近い順"): on a page, the order a reader reads it — the week's and the day's day column, then from the
//   top, then from the left; the month's week row, then its day column, then from the top; the year's month column, then
//   its day. A joined window: its middle page first (the page the window is built around), then the pages by their
//   distance from it, the right one before the left one. VoiceOver starts on the page in view, not on the far left one.
// - 「開く」 is the element's activation (VoiceOver's double tap) and, when the screen passes its name (`openName`, the text
//   of `event.menu.open`, which is S's key, §7.1), also the first custom action. The activation never lets VoiceOver tap
//   the paper: with 「指でも書く」 a tap there could leave a dot.
// - 「削除」 only asks the screen for the menu's confirmation (`EventSpokenPorts.confirmDelete`); the delete port is reached
//   only from that confirmation, once (E-1).
// - The moves come and go with one switch the screen passes (`moves:`, S's `EventFeatures`, §8.5's third part).

/// What VoiceOver's actions reach (§3.14). The screen (S, `CalendarRootScreen.swift`) fills it with the same paths as the
/// finger's: `EventDragController` for the moves (the recurring question, the read-only gate, the toast with 「取り消す」),
/// the menu's confirmation for 「削除」, `openEdit` for 「開く」. Each port answers whether it did something (VoiceOver's
/// answer to the action).
struct EventSpokenPorts {
    /// 「開く」: the screen's `openEdit` (the view-only sheet for an event that cannot be changed and in the read-only state).
    var open: (_ eventId: String) -> Bool
    /// 「15分早く」「15分遅く」「前の日へ」「次の日へ」: the finger's move of the event by `days` days and `minutes` minutes
    /// (`EventSpokenAction.step`), with everything a finger's move goes through.
    var move: (_ eventId: String, _ days: Int, _ minutes: Int) -> Bool
    /// 「削除」: shows the confirmation of the finger's menu for the event (`event.deleteConfirm` with `event.delete` and
    /// `event.cancel`; for a recurring event `RecurrenceScopeDialog`'s delete question, which chooses the span) and calls
    /// `confirmed` only from that confirmation's 「削除」, with the span chosen. The read-only gate (`.deleteEvent`) is the
    /// screen's. It never deletes by itself.
    var confirmDelete: (_ eventId: String, _ confirmed: @escaping (EventSpan) -> Void) -> Bool
    /// The delete port (`EventStoreModel.delete(eventId:span:)` with the menu's toasts). VoiceOver reaches it only through
    /// `confirmDelete`'s `confirmed`.
    var delete: (_ eventId: String, _ span: EventSpan) -> Void
}

/// One event's VoiceOver element on the canvas (§3.14): its name, its frame (the paper rectangle × the zoom, in the
/// canvas's own coordinates, so it follows the scroll), the activation (「開く」) and the custom actions of its item.
final class EventSpokenElement: UIAccessibilityElement {
    let eventId: String
    let actions: [EventSpokenAction]
    private let perform: (String, EventSpokenAction) -> Bool

    init(item: EventSpokenItem, zoom: CGFloat, container: UIView, openName: String?,
         perform: @escaping (String, EventSpokenAction) -> Bool) {
        eventId = item.eventId
        actions = item.actions
        self.perform = perform
        super.init(accessibilityContainer: container)
        isAccessibilityElement = true
        accessibilityLabel = item.label
        accessibilityFrameInContainerSpace = EventAccessibility.frame(of: item.paperRect, zoom: zoom)
        accessibilityTraits = item.actions.contains(.open) ? .button : .none
        let id = item.eventId
        accessibilityCustomActions = item.actions.compactMap { action in
            guard let name = action == .open ? openName : EventAccessibility.actionName(action) else { return nil }
            return UIAccessibilityCustomAction(name: name) { _ in perform(id, action) }
        }
    }

    /// VoiceOver's double tap: 「開く」 when the event has it. It answers true either way, so VoiceOver never taps the
    /// paper in its place (a tap there with 「指でも書く」 could leave a dot, and the event's tap is 「開く」 anyway).
    override func accessibilityActivate() -> Bool {
        if actions.contains(.open) {
            _ = perform(eventId, .open)
        }
        return true
    }
}

/// VoiceOver's names, items and elements for the events of the paper (§3.14; the decisions are at the top of this file).
enum EventAccessibility {
    // MARK: Names

    /// The name of an event: 「10:00から11:00、会議」 (`event.spoken.timed`, the times in the short time form of the app's
    /// language and the device's region), 「終日、会議」 (`event.spoken.allDay`). The times are the event's own start and
    /// end, also on the second day of an event over midnight.
    static func label(title: String, start: Date, end: Date, allDay: Bool, language: UILanguage = L.language) -> String {
        Words(language: language).label(title: title, start: start, end: end, allDay: allDay)
    }

    /// The short time of the app's language (ja 「9:05」, en_US "9:05 AM", de "09:05"): Gregorian, the device's time zone.
    static func timeText(_ date: Date, language: UILanguage = L.language) -> String {
        Words(language: language).time(date)
    }

    /// The name of a custom action: 「15分早く」「15分遅く」「前の日へ」「次の日へ」 (V's keys) and 「削除」 (the menu's
    /// `event.delete`). nil for 「開く」, which is the activation, named by the screen when it passes `openName`.
    static func actionName(_ action: EventSpokenAction) -> String? {
        switch action {
        case .open: return nil
        case .earlier: return L.text("event.action.earlier")
        case .later: return L.text("event.action.later")
        case .previousDay: return L.text("event.action.previousDay")
        case .nextDay: return L.text("event.action.nextDay")
        case .delete: return L.text("event.delete")
        }
    }

    // MARK: Actions

    /// VoiceOver's actions of an event (§3.14), from the finger's menu (`EventMoveRules.menu(for:readOnly:)`, one rule for the
    /// menu, the band and VoiceOver) and `refusal` (`EventMoveRules.canDrag`'s answer; nil = movable):
    /// - a movable event of the week's or the day's time grid: open, the four moves (when `moves`), delete;
    /// - an invitation, a calendar that cannot be changed, an event with attendees: open only (VoiceOver has no 「複製」);
    /// - over two days, zero-length, and on the month and the year an event of the person's own (all-day or not): open,
    ///   delete (moving by days on the month and the year is 1.5.1);
    /// - gone: none.
    /// The read-only state does not change the list: the screen stops the moves and 「削除」 when they are used (§3.9).
    static func actions(for refusal: EventMoveRules.Refusal?, onTimeGrid: Bool, moves: Bool = true) -> [EventSpokenAction] {
        let menu = EventMoveRules.menu(for: refusal, readOnly: false)
        var actions: [EventSpokenAction] = []
        if menu.contains(.open) {
            actions.append(.open)
        }
        if onTimeGrid, moves, refusal == nil {
            actions += [.earlier, .later, .previousDay, .nextDay]
        }
        if menu.contains(.delete) {
            actions.append(.delete)
        }
        return actions
    }

    /// What an action does with the screen's ports (§3.14): 「開く」 opens, a move moves by its step, 「削除」 asks for the
    /// confirmation and deletes only from its 「削除」, at most once (a second answer of the same confirmation does nothing).
    static func perform(_ action: EventSpokenAction, eventId: String, ports: EventSpokenPorts) -> Bool {
        switch action {
        case .open:
            return ports.open(eventId)
        case .earlier, .later, .previousDay, .nextDay:
            guard let step = action.step else { return false }
            return ports.move(eventId, step.days, step.minutes)
        case .delete:
            let once = Once()
            return ports.confirmDelete(eventId) { span in
                guard once.first() else { return }
                ports.delete(eventId, span)
            }
        }
    }

    /// `perform` with the ports bound: the `perform` closure of `elements`.
    static func handler(_ ports: EventSpokenPorts) -> (String, EventSpokenAction) -> Bool {
        { eventId, action in perform(action, eventId: eventId, ports: ports) }
    }

    // MARK: Items

    /// The items of one page (week, day, month, year; a joined window goes to the other `items`), in the order of the top of
    /// this file. `events` are the page's events (for the names); `refusal` answers `EventMoveRules.canDrag` for an event id
    /// (nil = movable); `moves` is S's switch of the spoken moves (`EventFeatures`, §8.5).
    static func items(for layout: any PageLayout, events: [LayoutEvent], refusal: (String) -> EventMoveRules.Refusal?,
                      moves: Bool = true, language: UILanguage = L.language) -> [EventSpokenItem] {
        if let span = layout as? SpanLayout {
            return items(for: span, events: ["": events], refusal: refusal, moves: moves, language: language)
        }
        let words = Words(language: language)
        return pageItems(layout, dx: 0, events: byId(events), refusal: refusal, moves: moves, words: words)
    }

    /// The items of a joined window: each page's items moved to the window (its slot's x), the middle page first, then the
    /// pages by their distance from it, the right one first. `events` are the window's events by page id (an event read
    /// for two pages is the same event).
    static func items(for span: SpanLayout, events: [String: [LayoutEvent]], refusal: (String) -> EventMoveRules.Refusal?,
                      moves: Bool = true, language: UILanguage = L.language) -> [EventSpokenItem] {
        let words = Words(language: language)
        let known = byId(events.keys.sorted().flatMap { events[$0] ?? [] })
        return pageOrder(count: span.pages.count, middle: span.middleSlot ?? 0).flatMap { slot in
            pageItems(span.pages[slot], dx: span.origin(ofSlot: slot), events: known, refusal: refusal, moves: moves, words: words)
        }
    }

    /// The slots of a window in the order VoiceOver reads them: `middle`, then by distance, the right one before the left one
    /// (5 pages, middle 2: 2, 3, 1, 4, 0).
    static func pageOrder(count: Int, middle: Int) -> [Int] {
        guard count > 0 else { return [] }
        let centre = min(max(0, middle), count - 1)
        var order = [centre]
        var step = 1
        while order.count < count {
            if centre + step < count { order.append(centre + step) }
            if centre - step >= 0 { order.append(centre - step) }
            step += 1
        }
        return order
    }

    // MARK: Elements

    /// The elements of `items` on the canvas (§3.14). `container` is the canvas itself (the scroll view): each element's
    /// container, whose bounds' coordinates `accessibilityFrameInContainerSpace` is written in (the paper rectangle × `zoom`),
    /// so the element follows the scroll. Never InkCanvasView's container (the probe makes it an element there, which hides
    /// its children). Nothing is attached here: the canvas sets `canvas.accessibilityElements` to the result (R4-13), and makes
    /// them again when the items or the zoom change. `openName` is the name of the custom action 「開く」 (the screen passes
    /// `event.menu.open`'s text; nil: 「開く」 is the activation only). `perform` is the screen's ports (`handler(_:)`).
    @MainActor
    static func elements(_ items: [EventSpokenItem], zoom: CGFloat, container: UIView, openName: String? = nil,
                         perform: @escaping (String, EventSpokenAction) -> Bool) -> [UIAccessibilityElement] {
        items.map { EventSpokenElement(item: $0, zoom: zoom, container: container, openName: openName, perform: perform) }
    }

    /// The paper rectangle in the canvas's coordinates: × the zoom (a zoom that is not finite or not positive counts as 1).
    static func frame(of paperRect: CGRect, zoom: CGFloat) -> CGRect {
        let z = zoom.isFinite && zoom > 0 ? zoom : 1
        return CGRect(x: paperRect.minX * z, y: paperRect.minY * z, width: paperRect.width * z, height: paperRect.height * z)
    }

    // MARK: - The pages

    /// Where an item comes in its page's order (see the top of this file).
    private struct Order: Comparable {
        var first: Int
        var second: Int
        var y: CGFloat
        var x: CGFloat

        static func < (a: Order, b: Order) -> Bool {
            (a.first, a.second, a.y, a.x) < (b.first, b.second, b.y, b.x)
        }
    }

    private static func byId(_ events: [LayoutEvent]) -> [String: LayoutEvent] {
        var known: [String: LayoutEvent] = [:]
        for event in events where known[event.id] == nil {
            known[event.id] = event
        }
        return known
    }

    private static func pageItems(_ page: any PageLayout, dx: CGFloat, events: [String: LayoutEvent],
                                  refusal: (String) -> EventMoveRules.Refusal?, moves: Bool, words: Words) -> [EventSpokenItem] {
        var found: [(order: Order, id: String, rect: CGRect, title: String, onTimeGrid: Bool)] = []
        if let month = page as? MonthPageLayout {
            func order(_ rect: CGRect) -> Order {
                let column = Int(floor(max(0, rect.minX) / PaperSpec.monthColumnWidth))
                return Order(first: month.rowIndex(atY: rect.midY) ?? Int.max, second: column, y: rect.minY, x: rect.minX)
            }
            for bar in month.allDayBars {
                found.append((order(bar.frame), bar.eventId, bar.frame, bar.title, false))
            }
            for chip in month.timedChips where chip.moreCount == 0 {
                guard let id = chip.eventId else { continue }
                found.append((order(chip.frame), id, chip.frame, chip.title, false))
            }
        } else if let year = page as? YearPageLayout {
            var joined: [String: Int] = [:]  // "<month> <event id>" → index in `found`
            for chip in year.chips where !chip.isThin {
                let key = "\(chip.day.month) \(chip.eventId)"
                if let index = joined[key] {
                    found[index].rect = found[index].rect.union(chip.frame)
                    found[index].order = min(found[index].order, Order(first: chip.day.month, second: chip.day.day, y: chip.frame.minY,
                                                                       x: chip.frame.minX))
                } else {
                    joined[key] = found.count
                    found.append((Order(first: chip.day.month, second: chip.day.day, y: chip.frame.minY, x: chip.frame.minX),
                                  chip.eventId, chip.frame, chip.title, false))
                }
            }
        } else {
            for box in page.timedBoxes {
                found.append((Order(first: box.day.dayNumber, second: 0, y: box.frame.minY, x: box.frame.minX),
                              box.eventId, box.frame, box.title, true))
            }
        }
        return found.sorted { $0.order < $1.order }.map { entry in
            let label = events[entry.id].map {
                words.label(title: $0.title, start: $0.start, end: $0.end, allDay: $0.allDay)
            } ?? entry.title
            return EventSpokenItem(eventId: entry.id, paperRect: entry.rect.offsetBy(dx: dx, dy: 0), label: label,
                                   actions: actions(for: refusal(entry.id), onTimeGrid: entry.onTimeGrid, moves: moves))
        }
    }

    // MARK: - Words

    /// The two names' texts and the time formatter of one language, made once for a page's items.
    private struct Words {
        let timed: String
        let allDay: String
        let formatter: DateFormatter

        init(language: UILanguage) {
            timed = language == L.language ? L.text("event.spoken.timed") : L.text("event.spoken.timed", in: language)
            allDay = language == L.language ? L.text("event.spoken.allDay") : L.text("event.spoken.allDay", in: language)
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = DayKey.deviceCalendar.timeZone
            let formatter = DateFormatter()
            formatter.locale = language.locale()
            formatter.calendar = calendar
            formatter.timeZone = calendar.timeZone
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            self.formatter = formatter
        }

        func time(_ date: Date) -> String {
            formatter.string(from: date)
        }

        func label(title: String, start: Date, end: Date, allDay isAllDay: Bool) -> String {
            isAllDay ? KitStrings.fill(allDay, [title]) : KitStrings.fill(timed, [time(start), time(end), title])
        }
    }

    /// True the first time only (the confirmation's answer deletes once).
    private final class Once {
        private var used = false

        func first() -> Bool {
            defer { used = true }
            return !used
        }
    }
}
