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
    /// with `anchor`). Roomy (not a compact height, not an accessibility text size): the row just under the open one,
    /// then the tapped row, both with the least scroll (anchor nil), so the 「終了」 row stays in sight under a 「開始」
    /// calendar on the iPad's card (R22) and the tapped row too (R26): 「開始」's → [「終了」, 「開始」], 「終了」's →
    /// [「終日」, 「終了」]. The repeat's calendar is the open editor itself. Narrow (an iPhone on its side, the largest
    /// text): the open editor itself; a calendar from its top (the month and its arrows; on an iPhone on its side it is
    /// taller than the screen, R27), a wheel with the least scroll. RD-13.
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
struct EventDateScroll: Equatable {
    var ids: [EventDateRowID]
    var anchor: UnitPoint?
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
/// of 「開始」, 「終了」 and 「終日」 and the two red texts (the dates' and the repeat's).
enum EventDateRowID: Hashable {
    case picker(EventDateField)
    case startRow, endRow, allDayRow, dateError, repeatError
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
