import Foundation
import SwiftUI
import UIKit

// 1.6.1 (docs/R1_6_1_CONTRACT.md §2, §2.1, §3.1, §3.2, §3.6, §3.11): the 「開始」 and 「終了」 rows of the event sheet in the
// shape of Apple's Calendar. Each row has a day button and a time button; a tap opens that one's calendar or time wheel
// right under its row (the rows below are pushed down, not covered), one at a time: another button switches in one tap,
// the same button closes it. An end before the start is struck, not corrected (`EventEditorForm.endIsBeforeStart`).
//
// What is open after a tap or a change, where the sheet scrolls, which buttons are struck and what a button reads and
// shows are pure functions here (0n-3, 0n-34), so the unit tests and the mutations RD-2, RD-3, RD-5 and RD-11–RD-14 hold
// them without the UI tests: the mutation branch runs no UI test (§5.4, §5.7). The words come in as arguments (the sheet
// and the repeat section call `L.text`, 0n-13), so this file has no key and no Japanese string.
//
// The views: `EventDatePill` (a button), `EventDateRow` (a row, and `EventDateRow.pair`, which makes the two rows of a
// form), `EventDateEditor` (the container of an open editor) and `EventTimeWheel` (the one-minute wheel, §3.4, 0n-35).
// The week start of the calendars comes from the sheet (`WeekStartChoice.pickerCalendar`, lint L-14): this file never
// names a first day of the week.

// MARK: - What is open (pure)

/// The one editor open under a date row (nil = none): the calendar or the time wheel of 「開始」 or 「終了」, or the
/// calendar of the repeat's 「日付」 (0n-11). Screen state only, never saved (§4). The sheet keeps it in one
/// `openField` and sets it only to what `next` and `after` return (§3.2, RD-7).
enum EventDateField: Hashable {
    case startDay, startTime, endDay, endTime, repeatEnd

    /// The two time wheels; the other three open a calendar.
    var isTime: Bool {
        self == .startTime || self == .endTime
    }

    /// The case's name in the identifiers (ASCII, never translated): "startDay", "startTime", "endDay", "endTime",
    /// "repeatEnd".
    var name: String {
        switch self {
        case .startDay: return "startDay"
        case .startTime: return "startTime"
        case .endDay: return "endDay"
        case .endTime: return "endTime"
        case .repeatEnd: return "repeatEnd"
        }
    }

    /// The accessibility identifier of the button that opens this one (`EventDatePill.identifier`; the UI tests press it):
    /// "event.date.start.day", "event.date.start.time", "event.date.end.day", "event.date.end.time", "event.date.repeat.end".
    var pillIdentifier: String {
        switch self {
        case .startDay: return "event.date.start.day"
        case .startTime: return "event.date.start.time"
        case .endDay: return "event.date.end.day"
        case .endTime: return "event.date.end.time"
        case .repeatEnd: return "event.date.repeat.end"
        }
    }

    /// The accessibility identifier of the open editor's row (§3.2; the UI tests look for it): "event.date.picker." + `name`.
    var pickerIdentifier: String {
        "event.date.picker." + name
    }

    /// What is open after the button of `tapped` is tapped while `open` is: the same one closes (nil), any other opens
    /// in that one tap (the same row's other button, the other row's, or the repeat's 「日付」), as Apple's Calendar
    /// (§3.1 11). RD-3.
    static func next(open: EventDateField?, tapped: EventDateField) -> EventDateField? {
        open == tapped ? nil : tapped
    }

    /// What is open after `change` while `open` is (the ways it closes besides a tap, §3.2): 終日 on closes the time wheels
    /// and keeps a calendar (終日 off changes nothing); the fields becoming disabled (view only, saving) close it; a
    /// refused 「保存」 closes it (the sheet then scrolls to the red text, RD-12); the repeat's 「日付」 row going away or
    /// becoming disabled closes `.repeatEnd` only, so it does not open by itself when the row comes back (RD-11).
    static func after(_ change: EventDateChange, open: EventDateField?) -> EventDateField? {
        guard let open = open else { return nil }
        switch change {
        case .allDay(let on):
            return on && open.isTime ? nil : open
        case .fieldsDisabled(let disabled):
            return disabled ? nil : open
        case .refused:
            return nil
        case .repeatEndRow(let shown):
            return !shown && open == .repeatEnd ? nil : open
        }
    }

    /// Where the sheet scrolls after `open` opened (§3.2, 0n-31; the sheet sends `ids` in order, one a run loop, each
    /// with `anchor`, and a least scroll once more after `EventDateScroll.settleDelay`, L14). Roomy (not a compact
    /// height, not an accessibility text size): the row just under the open one, then the tapped row, both with the
    /// least scroll (anchor nil), so the 「終了」 row stays in sight under a 「開始」 calendar on the iPad's card (R22) and
    /// the tapped row too (R26): 「開始」's → [「終了」, 「開始」], 「終了」's → [「終日」, 「終了」]. The repeat's calendar is
    /// the open editor itself. Narrow (an iPhone on its side, the largest text): the open editor itself; a calendar from
    /// its top (the month and its arrows; on an iPhone on its side it is taller than the screen, R27), a wheel with the
    /// least scroll. RD-13.
    static func scrollTarget(open: EventDateField, roomy: Bool) -> EventDateScroll {
        guard roomy else {
            return EventDateScroll(ids: [.picker(open)], anchor: open.isTime ? nil : .top)
        }
        switch open {
        case .startDay, .startTime:
            return EventDateScroll(ids: [.endRow, .startRow], anchor: nil)
        case .endDay, .endTime:
            return EventDateScroll(ids: [.allDayRow, .endRow], anchor: nil)
        case .repeatEnd:
            return EventDateScroll(ids: [.picker(.repeatEnd)], anchor: nil)
        }
    }
}

/// The scroll after an editor opened (`EventDateField.scrollTarget`): the rows to bring into sight, in order, and the
/// anchor of each `scrollTo` (nil: the least scroll).
///
/// A least scroll settles (`settles`; docs/R1_6_1.md L14, L18): the first send can come before the Form has laid the open
/// editor out at its height. A `.graphical` calendar is first laid out shorter than it renders (UIKit logs that its height
/// is too small, twice at each opening) and has its 375.5 pt later; a row under it that was in sight by the short layout
/// is then not scrolled to, and ends below the iPad's card (D1 run 50677518462, `DateRowsUITests` 2; V run 51001338929,
/// the photo `de/ipad13-portrait-sheet-date-start-day.png`). So the sheet sends it again `settleDelay` after the first,
/// and again each time the open editor's or the form's laid-out height changes while it settles (`EventDateSettle`), each
/// time only to the rows that are not in sight (`EventDateSight`, L21): a least scroll that has nothing to do is not
/// always harmless.
struct EventDateScroll: Equatable {
    var ids: [EventDateRowID]
    var anchor: UnitPoint?

    /// How long after the first send the sheet sends a settling scroll again whatever the layout did: not before the
    /// open's `.snappy` (0.5 s) is over, and within the settling (`EventDateSettle.window`).
    static let settleDelay: TimeInterval = 0.6

    /// How long after a settling send the sheet sends it once more (s): a height reported now is the editor's own, and the
    /// Form moves the rows below it only in a later layout pass (24 ms later on the iPad 13 with a calendar that grew
    /// late, docs/R1_6_1.md L18), so a send on the next run loop alone can still see the old rows. A timer fires in a
    /// later run loop than the height, after at least one layout pass. A pair of sends after that pass can move nothing
    /// (L21; likely in 4 of the 6 logged failures of eff7c01 too, L18): the later one, to a row in sight, replaces the
    /// other. So a settling send leaves such a row out (`EventDateSight.missing`).
    static let layoutDelay: TimeInterval = 0.2

    /// How long after the form reported a height (`EventDateFormWatch`) the sheet sends (s; docs/R1_6_1.md L21). When an
    /// opened calendar's animation ends, that report comes just before the list lays itself out again from estimated row
    /// heights (`EventDateSight`): 0.7–13.8 ms before, on iOS 27.3. A row that is out of sight then does need the scroll,
    /// and a scroll taken up in that pass ends at the wrong place, so the send waits a few frames, until the pass is over.
    static let reportDelay: TimeInterval = 0.05

    /// Whether the scroll settles (is sent again after `settleDelay` and when a height changes, `EventDateSettle`): a least
    /// scroll (anchor nil), which never moves a row that is in sight. An anchored one (a narrow calendar from its top,
    /// R27) is sent once: the calendar's top does not move when it grows below it, and sending it again would pull the
    /// sheet back under a finger that has begun to scroll to the calendar's lower weeks.
    var settles: Bool {
        anchor == nil
    }
}

/// The settling of an opened editor's least scroll (§3.2; docs/R1_6_1.md L18). For `window` seconds after the editor
/// opened, or after it was first laid out when that came later (`laidOut`), its scroll target is sent again
/// `settleDelay` after the first send and whenever the open editor's laid-out height (`EventDateEditor` reports it) or the
/// form's changes, so the row under it stays in sight however late the editor or the card gets its height: in V run
/// 51001338929 neither the first send nor the one 0.6 s later moved the de sheet on the CI's iPad, and the calendar's
/// late height pushed 「Ende」 out of the card (locally both sends ran before the Form moved the rows, or after it and
/// moved nothing; L18).
/// It ends when another editor opens or this one closes (the open one is compared), when the person touches the form (the
/// sheet ends it on a change of the form's values, on the person's scroll, `EventDateFormWatch`, and on a keyboard), and
/// after `window`. On iOS 18 and later a finger's or a trackpad's scroll of the sheet ends it, so it does not pull back a
/// sheet the person scrolls; iOS 17 has no scroll phase, and there only the window, a change of the form and a keyboard
/// end it (a scroll within the window can be pulled back; not seen on a device, as no iOS 17 run was made). Only a least
/// scroll settles (`EventDateScroll.settles`): an anchored one is sent once (R27). Screen state only, never saved.
struct EventDateSettle: Equatable {
    /// The editor that opened.
    var field: EventDateField
    /// When it opened (the process's uptime, seconds; the sheet reads `ProcessInfo.systemUptime`).
    var since: TimeInterval
    /// When the editor first reported its laid-out height (nil until then; `heightReported`). A busy device lays the
    /// editor out late, and its calendar grows tens of milliseconds after that first layout, so the window counts from
    /// here when it is later than the open. The person cannot touch an editor that is not laid out yet.
    var laidOut: TimeInterval?

    /// How long the settling lasts after the open or the first layout (s): the open's `.snappy` (0.5 s), the calendar's
    /// late heights (24–56 ms after its first layout on the CI's iPad, later on a busy one) and some room, ending before a
    /// person has scrolled far.
    static let window: TimeInterval = 2.0

    /// The settling of `field` that opened at `now` with the scroll `target`; nil when the target does not settle (an
    /// anchored scroll, R27).
    static func start(_ field: EventDateField, target: EventDateScroll, at now: TimeInterval) -> EventDateSettle? {
        target.settles ? EventDateSettle(field: field, since: now) : nil
    }

    /// The settling after `field`'s editor reported its laid-out height at `now`: its first report (not before the open)
    /// sets `laidOut`; a later report, or another editor's, changes nothing.
    func heightReported(_ field: EventDateField, at now: TimeInterval) -> EventDateSettle {
        guard field == self.field, laidOut == nil, now >= since else { return self }
        var settle = self
        settle.laidOut = now
        return settle
    }

    /// Whether `target`, the scroll of `field`, is sent again at `now` (a height changed, or `settleDelay` passed) while
    /// `open` is open: a least scroll, of the editor that opened, still the open one, within `window` after the open or
    /// after the editor's first layout (the later).
    func sendsAgain(_ field: EventDateField, open: EventDateField?, target: EventDateScroll, at now: TimeInterval) -> Bool {
        target.settles && field == self.field && open == field && now >= since
            && now - max(since, laidOut ?? since) <= Self.window
    }
}

/// Where the rows a settling scroll brings into sight are on the screen (§3.2; docs/R1_6_1.md L21): a settling send goes
/// only to the rows that are out of sight or not known (`missing`), and none goes when all of them are in sight.
/// A `scrollTo` with nothing to do is not always harmless:
/// - When the animation of an opened calendar ends (about 0.45 s after the open, iOS 27.3), the list lays itself out once
///   more, first from its rows' estimated heights and then from their real ones, and the form reports its new height just
///   before that, so a settling send comes at that very time. A scroll taken up in that pass finds its row at the
///   estimated place, and the list then keeps that row where it was on the screen: the paper went 354 pt up for a frame
///   and 163 pt back, though nothing was hidden. Without a send the list has no row to keep and stays where it is.
/// - Two sends with no update of the Form between them are taken up as one, the later: a tapped row that is in sight then
///   undid the send to the row under the editor (the iPad's 「Ende」 stayed below the card under a calendar that grew late).
/// The first send of an open does not ask: it goes before all that, when the rows are not laid out yet.
struct EventDateSight: Equatable {
    /// The form's visible area (its frame between the bars, in the window); nil until the form reported it.
    var visible: CGRect?
    /// Each row's content, in the window, as it was last laid out or scrolled (`EventDateSightReport`); a row that has no
    /// cell has none.
    var rows: [EventDateRowID: CGRect] = [:]

    /// How far inside the visible area a row's content must be to count as in sight (pt): a cell has more than this around
    /// its content above and below, so a row the least scroll brought to an edge counts, and one cut by the edge does not.
    static let margin: CGFloat = 8

    /// The ones of `ids`, the scroll target of the open `field`, that a settling send has to bring into sight, in their
    /// order: those that are out of sight or not known; all of them while the visible area is not known. When the rows and
    /// the editor between them are too tall for the visible area together (a low window), only the last one, the tapped
    /// row, counts: the two would push each other out at every send.
    func missing(_ ids: [EventDateRowID], open field: EventDateField) -> [EventDateRowID] {
        guard let visible else { return ids }
        let room = visible.insetBy(dx: 0, dy: Self.margin)
        let known = ids.compactMap { rows[$0] }
        let all = known.reduce(rows[.picker(field)] ?? .null) { $0.union($1) }
        // A row that has no cell counts with another's height.
        let needed = all.height + CGFloat(ids.count - known.count) * (known.map(\.height).min() ?? 0)
        return ids.filter { id in
            guard let row = rows[id], row.minY >= room.minY, row.maxY <= room.maxY else {
                return needed <= room.height || id == ids.last
            }
            return false
        }
    }
}

/// The sheet's one `EventDateSight`, which its form and its rows write and its `scroll` reads. A class, so that a report
/// (each frame of a scroll makes some) draws nothing again. Screen state only, never saved.
final class EventDateSightBox {
    var now = EventDateSight()
}

/// What changed besides a tap, for `EventDateField.after` (§3.2).
enum EventDateChange: Equatable {
    /// 終日 switched (true: on). On closes the time wheels only; a calendar stays open.
    case allDay(Bool)
    /// The fields became disabled (true: view only, or saving) or enabled again. True closes.
    case fieldsDisabled(Bool)
    /// 「保存」 was refused (`dateError` or `repeatError` became non-nil). Closes.
    case refused
    /// Whether the repeat's 「日付」 row is there and enabled. False closes `.repeatEnd`.
    case repeatEndRow(shown: Bool)
}

/// The ids the sheet scrolls to (`ScrollViewReader`): `.picker` is the row of the open editor, the others are the rows
/// of 「開始」, 「終了」 and 「終日」 and the two red texts (the dates' and the repeat's). 1.7: the row 「カレンダー」, the
/// sentences under it and the red text of a refused save at the sheet's end.
enum EventDateRowID: Hashable {
    case picker(EventDateField)
    case startRow, endRow, allDayRow, dateError, repeatError
    case calendarRow, calendarNote, hiddenNote, footerError
}

// MARK: - The buttons' decisions (pure)

extension EventDatePill {
    /// The accessibility label of a button: the row's name and the text it shows ("開始 17:00"). The shown text is
    /// always in the label, never only in the value, and nothing joins the two: the frozen
    /// `EventDragUITests.sheetShows` finds the sheet by a label holding "17:00" (or 「17時00分」) and not 「から」
    /// (§5.2 1, R1). RD-5.
    nonisolated static func label(_ spokenTitle: String, _ text: String) -> String {
        spokenTitle + " " + text
    }

    /// Whether the button of `field` is struck: the two of 「終了」 (day and time, together, as Apple's Calendar) while the
    /// end is not after the start; never the two of 「開始」, and never the repeat's 「日付」 (a day before the start is
    /// refused on 「保存」 as in 1.6, 0n-11). The caller passes `form.endIsBeforeStart` (§3.6). RD-2.
    nonisolated static func isStruck(_ field: EventDateField, endIsBeforeStart: Bool) -> Bool {
        switch field {
        case .endDay, .endTime:
            return endIsBeforeStart
        case .startDay, .startTime, .repeatEnd:
            return false
        }
    }

    /// The day button's text: `DateFormatter`'s `.medium` date in `locale` (`L.locale`, 0n-30), on `calendar` and its time
    /// zone (the form's). The same text as the compact `DatePicker` until 1.6 (DP-4, 0n-34): ja_JP 「2026/12/20」, de_DE
    /// "20.12.2026", en_US "Dec 20, 2026". The width templates are made with it too. RD-14.
    nonisolated static func dayText(_ date: Date, locale: Locale, calendar: Calendar) -> String {
        formatter(locale: locale, calendar: calendar, dateStyle: .medium, timeStyle: .none).string(from: date)
    }

    /// The time button's text: `DateFormatter`'s `.short` time, as `dayText` (DP-4): ja_JP "9:00", de_DE "09:00", en_US
    /// "9:00 AM" (U+202F before AM). RD-14.
    nonisolated static func timeText(_ date: Date, locale: Locale, calendar: Calendar) -> String {
        formatter(locale: locale, calendar: calendar, dateStyle: .none, timeStyle: .short).string(from: date)
    }

    /// A formatter of the two texts. The locale goes first: setting it gives the formatter the locale's calendar, which
    /// `calendar` then replaces (the form's Gregorian one, as the rows and the pickers use).
    private nonisolated static func formatter(locale: Locale, calendar: Calendar, dateStyle: DateFormatter.Style,
                                              timeStyle: DateFormatter.Style) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle
        return formatter
    }
}

// MARK: - The button (view)

/// The gray rounded button of a row's day or time (§2.1, §3.1 3–5, §3.11). `templates` are the texts of the same kind of
/// button (its own and the other row's): laid under the text, hidden, they make both rows' buttons as wide as the widest,
/// so the two rows line up (0n-7). They are hidden (`.hidden()`), so they are not read; their `ForEach` goes by position,
/// not by text, because the two rows often show the same text. The text's colour does not change while the button's
/// editor is open (as Apple's Calendar, 0n-8); the reader hears `.isSelected` instead. The value is read only while
/// struck: today's red text (`struckNote`, `EventFormError`'s, §3.6). `.borderless`, so the two buttons of one row act
/// alone (R3); no `.accessibilityElement(children: .ignore)` on the button, which can drop its button trait.
struct EventDatePill: View {
    /// The shown text (`dayText` / `timeText`, e.g. "2026/12/20", "17:00").
    var text: String
    /// The texts that set the width (this button's and the other row's of the same kind).
    var templates: [String]
    /// The name read before the text: 「開始」 / 「終了」, all-day 「開始日」 / 「終了日」, the repeat's 「日付」 (keys that exist).
    var spokenTitle: String
    var isOpen: Bool
    /// `EventDatePill.isStruck(_:endIsBeforeStart:)` of this button.
    var isStruck: Bool
    /// What is read as the value while struck (`EventFormError.endBeforeStart` / `.endDayBeforeStart`'s text).
    var struckNote: String?
    /// "event.date.start.day" and the like (ASCII, not translated).
    var identifier: String
    var action: () -> Void

    /// Disabled (view only, saving, §3.10): the text stays readable, in the secondary colour.
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            ZStack {
                ForEach(templates.indices, id: \.self) { index in
                    Text(templates[index]).hidden()
                }
                Text(text)
                    .strikethrough(isStruck)
            }
            .lineLimit(1)
            .padding(.horizontal, 11)
            .padding(.vertical, 6)
            .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .fixedSize()
        }
        .buttonStyle(.borderless)
        .foregroundStyle(Color(uiColor: isEnabled ? .label : .secondaryLabel))
        .accessibilityLabel(Self.label(spokenTitle, text))
        .accessibilityValue(isStruck ? (struckNote ?? "") : "")
        .accessibilityAddTraits(isOpen ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }
}

// MARK: - The rows (view)

/// The words of the 「開始」 and 「終了」 rows, which the sheet looks up (`L.text` in `EventEditorSheet.swift`, where the
/// keys are used, 0n-13): this file holds no key.
struct EventDateTitles: Equatable {
    /// The rows' names, timed or all-day (0n-6): `event.start` 「開始」, `event.end` 「終了」.
    var start: String
    var end: String
    /// What an all-day day button is read as (§3.7, kept for the reader): `event.startDay` 「開始日」, `event.endDay` 「終了日」.
    var startDay: String
    var endDay: String
}

/// One row of 「開始」 or 「終了」 (§2.1, §3.1 3, §3.11): its name on the left, its day button and (timed) its time button on
/// the right. Three shapes by `ViewThatFits`: one line; two tiers (the name, then the buttons on the right under it); and
/// a stack (the name, the day, the time, one under the other: the largest text sizes, R25). The name is laid over the
/// hidden `titleTemplates` (both rows' names), so both rows' contents are as wide as each other and `ViewThatFits`, which
/// decides each row on its own, picks the same shape for both (R24, DP-8); the buttons line up because each is as wide as
/// the widest text of its kind (`EventDatePill.templates`). The row itself does nothing when tapped (as Apple's Calendar,
/// whose 「開始」 does nothing either): only its `.borderless` buttons act (R3).
struct EventDateRow: View {
    var title: String
    var titleTemplates: [String]
    var day: EventDatePill
    var time: EventDatePill?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                name.fixedSize()
                Spacer(minLength: 8)
                HStack(spacing: 6) {
                    day
                    if let time { time }
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                name.fixedSize()
                HStack(spacing: 6) {
                    Spacer(minLength: 0)
                    day
                    if let time { time }
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                name
                day
                if let time { time }
            }
        }
    }

    /// The name over its hidden templates (by position: the two names may be the same text in a language).
    private var name: some View {
        ZStack(alignment: .leading) {
            ForEach(titleTemplates.indices, id: \.self) { index in
                Text(titleTemplates[index]).hidden()
            }
            Text(title)
        }
    }

    /// The 「開始」 and 「終了」 rows of `form` (§2.1, §3.1 3–5, §3.6, §3.7; 0n-6, 0n-7, 0n-34), decided here and not in the
    /// sheet's body so the unit tests read them: the texts are `EventDatePill.dayText` / `timeText` in `locale` (the sheet
    /// passes `L.locale`, 0n-30) on the form's calendar; a button's templates are both rows' texts of its kind and both
    /// rows' `titleTemplates` are the two names, so the two rows line up and take the same shape; the names stay 「開始」
    /// 「終了」 when all-day, whose day buttons are read as 「開始日」 「終了日」 and have no time button; the two buttons of
    /// 「終了」 are struck by `EventDatePill.isStruck` of `form.endIsBeforeStart` and read today's red text while struck
    /// (`EventFormError`'s, §3.6); the open one is selected; a tap calls `tap` with its field.
    static func pair(form: EventEditorForm, titles: EventDateTitles, open: EventDateField?, locale: Locale,
                     tap: @escaping (EventDateField) -> Void) -> (start: EventDateRow, end: EventDateRow) {
        let calendar = form.calendar
        let startDay = EventDatePill.dayText(form.start, locale: locale, calendar: calendar)
        let endDay = EventDatePill.dayText(form.endPickerDate, locale: locale, calendar: calendar)
        let startTime = EventDatePill.timeText(form.start, locale: locale, calendar: calendar)
        let endTime = EventDatePill.timeText(form.end, locale: locale, calendar: calendar)
        let dayTemplates = [startDay, endDay]
        let timeTemplates = [startTime, endTime]
        let names = [titles.start, titles.end]
        let struckNote = form.allDay ? EventFormError.endDayBeforeStart.errorDescription
                                     : EventFormError.endBeforeStart.errorDescription
        func pill(_ field: EventDateField, _ text: String, _ templates: [String], _ spokenTitle: String,
                  _ note: String?) -> EventDatePill {
            EventDatePill(text: text, templates: templates, spokenTitle: spokenTitle, isOpen: open == field,
                          isStruck: EventDatePill.isStruck(field, endIsBeforeStart: form.endIsBeforeStart), struckNote: note,
                          identifier: field.pillIdentifier, action: { tap(field) })
        }
        let start = EventDateRow(
            title: titles.start, titleTemplates: names,
            day: pill(.startDay, startDay, dayTemplates, form.allDay ? titles.startDay : titles.start, nil),
            time: form.allDay ? nil : pill(.startTime, startTime, timeTemplates, titles.start, nil))
        let end = EventDateRow(
            title: titles.end, titleTemplates: names,
            day: pill(.endDay, endDay, dayTemplates, form.allDay ? titles.endDay : titles.end, struckNote),
            time: form.allDay ? nil : pill(.endTime, endTime, timeTemplates, titles.end, struckNote))
        return (start, end)
    }
}

/// The row of the open editor under its date row (§3.2): one accessibility container named `field.pickerIdentifier`
/// ("event.date.picker.startDay" …), which the UI tests look for, around the calendar or the time wheel (a container, so the
/// name is there whatever the system's control or the wrapped `UIDatePicker` makes of its own elements). The caller gives
/// it the row's `.id(EventDateRowID.picker(field))` (the scroll's target, on the row itself, with no modifier after it: a
/// Form row wrapped outside its id is not found by `scrollTo`). Its laid-out height, each time it changes, goes to the
/// sheet's settling from inside the row (`eventDateEditorHeightChanged`, `EventDateSettle`; docs/R1_6_1.md L18).
struct EventDateEditor<Content: View>: View {
    var field: EventDateField
    @ViewBuilder var content: () -> Content
    @Environment(\.eventDateEditorHeightChanged) private var heightChanged

    var body: some View {
        VStack(spacing: 0) {
            content()
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { _ in heightChanged?(field) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(field.pickerIdentifier)
        .modifier(EventDateSightReport(id: .picker(field)))
    }
}

/// Reports where a row's content is on the screen to the sheet's `EventDateSight`, each time it is laid out elsewhere or
/// scrolled, and that it has gone when its cell goes. Always inside the row's `.id`, never after it: a Form row wrapped
/// outside its id is not found by `scrollTo` (docs/R1_6_1.md L18). iOS 17 has both (`onGeometryChange` is back-deployed).
struct EventDateSightReport: ViewModifier {
    var id: EventDateRowID
    @Environment(\.eventDateSight) private var sight

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }) { sight?.now.rows[id] = $0 }
            .onDisappear { sight?.now.rows[id] = nil }
    }
}

extension EnvironmentValues {
    /// 1.6.1 (§3.2; docs/R1_6_1.md L18): what an open editor (`EventDateEditor`) calls with its field when its laid-out
    /// height changes: the sheet's settling (`EventDateSettle`), which sends the scroll target again. The sheet sets it on
    /// its form (so the repeat's 「日付」 editor has it too); nil, the default, does nothing.
    var eventDateEditorHeightChanged: ((EventDateField) -> Void)? {
        get { self[EventDateEditorHeightKey.self] }
        set { self[EventDateEditorHeightKey.self] = newValue }
    }

    /// 1.6.1 (§3.2; docs/R1_6_1.md L21): where a row reports its place on the screen
    /// (`EventDateSightReport`). The sheet sets it on its form; nil, the default, takes no report.
    var eventDateSight: EventDateSightBox? {
        get { self[EventDateSightKey.self] }
        set { self[EventDateSightKey.self] = newValue }
    }
}

/// The key of `EnvironmentValues.eventDateEditorHeightChanged`.
private struct EventDateEditorHeightKey: EnvironmentKey {
    static let defaultValue: ((EventDateField) -> Void)? = nil
}

/// The key of `EnvironmentValues.eventDateSight`.
private struct EventDateSightKey: EnvironmentKey {
    static let defaultValue: EventDateSightBox? = nil
}

/// 1.6.1 (§3.2; docs/R1_6_1.md L18): what the sheet's form tells its settling (`EventDateSettle`). `heightChanged`: the
/// form's laid-out height changed: on iOS 18 and later its content's height or its visible height (`onScrollGeometryChange`,
/// read after the Form has laid its rows out, so a calendar that grew late and pushed the rows below it is seen here), on
/// iOS 17 its own frame's height. `personScrolled`: the person scrolls it: its scroll phase becomes one a finger or a
/// trackpad makes (`personScrolls`; the sheet's own `scrollTo` is not animated and makes none). iOS 17 has no scroll
/// phase, and there the settling ends by its window, a change of the form and the keyboard.
struct EventDateFormWatch: ViewModifier {
    var heightChanged: () -> Void
    var personScrolled: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .onScrollGeometryChange(for: [CGFloat].self, of: { [$0.contentSize.height, $0.containerSize.height] }) { _, _ in
                    heightChanged()
                }
                .onScrollPhaseChange { _, phase in
                    if Self.personScrolls(phase) { personScrolled() }
                }
        } else {
            content.onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { _ in heightChanged() }
        }
    }

    /// Whether `phase` is a person's scroll: touched (`.tracking`), dragged (`.interacting`) or let go (`.decelerating`);
    /// not `.idle` and not `.animating` (a scroll the app animates).
    @available(iOS 18.0, *)
    static func personScrolls(_ phase: ScrollPhase) -> Bool {
        switch phase {
        case .tracking, .interacting, .decelerating:
            return true
        default:
            return false
        }
    }
}

// MARK: - The time wheel (view)

/// The time wheel under a row (§2.1, §3.4; 0n-5, 0n-35): a `UIDatePicker` (`.time`, `.wheels`), its minute column turning
/// **one minute** at a time (00…59, as the floating picker until 1.6; the owner's decision of 2026-12-20 13:40, for a
/// train's or a bus's 7:23: the one place the owner chose to differ from Apple's Calendar, whose wheel turns by 5).
/// `roundsToMinuteInterval` is left as UIKit has it (the form's values are whole minutes already).
///
/// - The value is written only on `.valueChanged` (the coordinator's `valueChanged`, the one place that writes): opening
///   and closing the wheel writes nothing, so another app's 9:07 stays 9:07 until the wheel is turned (§3.1 24).
/// - `setDate` only when the form's value is 60 s or more from the last value the coordinator put or read (`needsSet`),
///   never compared with `picker.date`: a wheel being turned is not put back when something else redraws the sheet, and a
///   difference of seconds alone puts nothing (DP-2 (a), (c), (d); R4).
/// - The calendar, its time zone and the locale (`L.locale`, 0n-30) are set only when they change (setting them rebuilds
///   the wheel); enabled with the environment (view only, saving).
/// - `sizeThatFits` gives the picker's own height (about 216 pt), so the Form's row is as tall as the wheel (R23, DP-3).
struct EventTimeWheel: UIViewRepresentable {
    /// The minute column's step: 1 (00…59, one by one; the owner's decision, 0n-35). Apple's Calendar's 5 is not copied;
    /// the unit tests read 1 here and on a real `UIDatePicker` (RD-4 makes it 5).
    static let minuteInterval = 1

    @Binding var date: Date
    var calendar: Calendar
    var locale: Locale

    /// The wheel's settings (`makeUIView` calls it and adds the `.valueChanged` target; the unit tests call it on a real
    /// `UIDatePicker`): the time only, as wheels, by `minuteInterval` (written here, not left to UIKit's default of 1).
    static func configure(_ picker: UIDatePicker) {
        picker.datePickerMode = .time
        picker.preferredDatePickerStyle = .wheels
        picker.minuteInterval = minuteInterval
    }

    /// Whether `updateUIView` puts `model` on the wheel: when nothing was put or read yet (`lastSet` nil), or `model` is 60 s
    /// or more from `lastSet` (a minute of the wheel; seconds alone never put a value).
    nonisolated static func needsSet(lastSet: Date?, model: Date) -> Bool {
        guard let lastSet else { return true }
        return abs(model.timeIntervalSince(lastSet)) >= 60
    }

    final class Coordinator: NSObject {
        var parent: EventTimeWheel
        /// The value last put on the wheel (`setDate`) or read from it (`.valueChanged`); nil before the first.
        var lastSet: Date?
        var calendar: Calendar?
        var locale: Locale?

        init(_ parent: EventTimeWheel) {
            self.parent = parent
        }

        /// The person turned the wheel: the one place that writes the value.
        @objc func valueChanged(_ picker: UIDatePicker) {
            lastSet = picker.date
            parent.date = picker.date
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UIDatePicker {
        let picker = UIDatePicker()
        Self.configure(picker)
        picker.addTarget(context.coordinator, action: #selector(Coordinator.valueChanged(_:)), for: .valueChanged)
        return picker
    }

    func updateUIView(_ picker: UIDatePicker, context: Context) {
        let coordinator = context.coordinator
        coordinator.parent = self
        if coordinator.calendar != calendar {
            picker.calendar = calendar
            picker.timeZone = calendar.timeZone
            coordinator.calendar = calendar
        }
        if coordinator.locale != locale {
            picker.locale = locale
            coordinator.locale = locale
        }
        picker.isEnabled = context.environment.isEnabled
        if Self.needsSet(lastSet: coordinator.lastSet, model: date) {
            picker.setDate(date, animated: false)
            coordinator.lastSet = date
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView picker: UIDatePicker, context: Context) -> CGSize? {
        let size = picker.intrinsicContentSize
        return CGSize(width: proposal.width ?? size.width, height: size.height)
    }
}
