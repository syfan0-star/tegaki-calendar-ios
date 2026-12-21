import Layout
import SwiftUI

/// 1.6 (docs/R1_6_CONTRACT.md §2, §3.7, §3.8; 0m-7–0m-12, 0m-21): the 「繰り返し」 and 「終わり」 rows of the event sheet,
/// placed below the dates and above the calendar (as Apple's Calendar app does), the same on the iPad and the iPhone (no
/// idiom is read).
///
/// - 「繰り返し」: a menu of しない・毎日・毎週・2 週ごと・毎月・毎年, with 「カスタム」 on top only while the event's own repeat
///   is one these cannot express (picking it again keeps that repeat).
/// - 「終わり」 (only for one of the five): なし・日付・回数. 「日付」 is a day-only picker whose range is not limited (a day
///   before the start is refused when saving, §3.8 2); 「回数」 is a stepper of 2…999 with 「N 回」.
///   1.6.1 (docs/R1_6_1_CONTRACT.md §2, §2.1, §3.2, §3.8; 0n-11, the owner's answer 「揃える」): 「日付」 is a day button
///   like the date rows' (`EventDatePill`, read 「日付 …」, never starting with 「終わり」), whose calendar opens right under
///   its row, in the sheet's one `openField`: this view reads it (`open`) and hands a tap to the sheet (`onTapDate`, the
///   same function as the date rows'), keeping no open state of its own, so opening it closes a date row's editor and the
///   other way round. The calendar is the sheet's (`pickerCalendar`: the app's week start). No strikethrough here (a day
///   before the start is still refused on 「保存」, as in 1.6).
/// - Under them, the notes `EventRepeat.note` chooses besides the scope note (which the sheet keeps where 1.5.1 showed
///   `event.recurringNote`, `scopeNote`), then the repeat's error in red (`EventFormError.isRepeatError`).
/// Every value lives in the pure `EventEditorForm`; this view only binds it. Changing a row never changes 終日, the start
/// or the end (the length is checked when saving).
struct EventRepeatSection: View {
    @Binding var form: EventEditorForm
    /// The keys of the notes under the rows (`rowNotes`).
    var notes: [String]
    /// The repeat's error, shown in red under the rows.
    var error: String?
    /// The sheet's fields are frozen (read only, or a save running) or the repeat is locked (§3.9).
    var disabled: Bool
    /// After a row changed (the sheet clears the repeat's error).
    var onChange: () -> Void
    /// 1.6.1 (§3.2): the editor open under the sheet's date rows or here (the sheet's `openField`, read only).
    var open: EventDateField?
    /// 1.6.1 (§3.5): the `Calendar` that 「日付」's calendar shows (the sheet's `pickerCalendar`: the app's week start).
    var pickerCalendar: Calendar
    /// 1.6.1 (§3.2): 「日付」's button was tapped (the sheet's `tapDate`, with `.repeatEnd`).
    var onTapDate: (EventDateField) -> Void
    @State private var ownOpen: EventDateField? // MUTATION RD-8

    var body: some View {
        Section {
            Picker(L.text("event.repeat"), selection: pickBinding) {
                ForEach(form.repeatMenu, id: \.self) { pick in
                    Text(Self.pickName(pick)).tag(pick)
                }
            }
            .pickerStyle(.menu)
            .disabled(disabled)
            if form.repeatPick.frequency != nil {
                Picker(L.text("event.repeat.end"), selection: endKindBinding) {
                    ForEach(RepeatEndKind.allCases, id: \.self) { kind in
                        Text(Self.endName(kind)).tag(kind)
                    }
                }
                .pickerStyle(.menu)
                .disabled(disabled)
                switch form.repeatEndKind {
                case .never:
                    EmptyView()
                case .date:
                    EventDateRow(title: L.text("event.repeat.end.date"), titleTemplates: [L.text("event.repeat.end.date")],
                                 day: untilPill, time: nil)
                        .disabled(disabled)
                    if ownOpen == .repeatEnd { // MUTATION RD-8
                        EventDateEditor(field: .repeatEnd) {
                            DatePicker("", selection: untilBinding, displayedComponents: [.date])
                                .datePickerStyle(.graphical)
                                .labelsHidden()
                                .environment(\.calendar, pickerCalendar)
                                .environment(\.locale, L.locale)
                        }
                        .disabled(disabled)
                        .id(EventDateRowID.picker(.repeatEnd))
                    }
                case .count:
                    Stepper(value: countBinding, in: EventEditorForm.repeatCounts) {
                        Text(Self.timesText(form.repeatCount))
                    }
                    .disabled(disabled)
                }
            }
            ForEach(notes, id: \.self) { key in
                // l10n-dynamic: event.repeat.note.
                Text(L.text(key))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            if let error {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .id(EventDateRowID.repeatError)
            }
        }
    }

    /// 1.6.1 (§2.1, §3.8): 「日付」's button: the day in the app's words (`EventDatePill.dayText`, as the date rows'), read
    /// 「日付 …」, selected while its calendar is open, never struck.
    private var untilPill: EventDatePill {
        let text = EventDatePill.dayText(form.repeatUntilDay.startOfDay(in: form.calendar), locale: L.locale, calendar: form.calendar)
        return EventDatePill(text: text, templates: [text], spokenTitle: L.text("event.repeat.end.date"), isOpen: ownOpen == .repeatEnd, // MUTATION RD-8
                             isStruck: EventDatePill.isStruck(.repeatEnd, endIsBeforeStart: form.endIsBeforeStart), struckNote: nil,
                             identifier: EventDateField.repeatEnd.pillIdentifier, action: { ownOpen = ownOpen == .repeatEnd ? nil : .repeatEnd }) // MUTATION RD-8
    }

    // MARK: - Bindings (every change goes through the pure form)

    private var pickBinding: Binding<RepeatPick> {
        Binding(
            get: { form.repeatPick },
            set: { pick in
                form.repeatPick = pick
                onChange()
            }
        )
    }

    private var endKindBinding: Binding<RepeatEndKind> {
        Binding(
            get: { form.repeatEndKind },
            set: { kind in
                form.repeatEndKind = kind
                onChange()
            }
        )
    }

    /// The day of 「日付」 at its 0:00 in the form's calendar.
    private var untilBinding: Binding<Date> {
        Binding(
            get: { form.repeatUntilDay.startOfDay(in: form.calendar) },
            set: { date in
                form.repeatEndDay = DayKey(date, calendar: form.calendar)
                onChange()
            }
        )
    }

    private var countBinding: Binding<Int> {
        Binding(
            get: { form.repeatCount },
            set: { count in
                form.setRepeatCount(count)
                onChange()
            }
        )
    }

    // MARK: - Words

    /// The words of a pick of the 「繰り返し」 row.
    static func pickName(_ pick: RepeatPick) -> String {
        switch pick {
        case .custom: return L.text("event.repeat.custom")
        case .never: return L.text("event.repeat.never")
        case .daily: return L.text("event.repeat.daily")
        case .weekly: return L.text("event.repeat.weekly")
        case .biweekly: return L.text("event.repeat.biweekly")
        case .monthly: return L.text("event.repeat.monthly")
        case .yearly: return L.text("event.repeat.yearly")
        }
    }

    /// The words of a pick of the 「終わり」 row.
    static func endName(_ kind: RepeatEndKind) -> String {
        switch kind {
        case .never: return L.text("event.repeat.end.never")
        case .date: return L.text("event.repeat.end.date")
        case .count: return L.text("event.repeat.end.count")
        }
    }

    /// 「N 回」 (§7.1: the pair `.one` / `.other`, the number formatted for the language).
    static func timesText(_ count: Int) -> String {
        L.plural("event.repeat.end.times", count: count, DateText.number(count, L.language))
    }

    // MARK: - The notes (§3.7, 0m-21)

    /// The two notes about the save's question, which the sheet shows where 1.5.1 showed `event.recurringNote` (the same
    /// place and look): `event.recurringNote` while the repeat is not changed, `event.repeat.note.future` while it is.
    static let scopeNoteKeys: Set<String> = ["event.recurringNote", "event.repeat.note.future"]

    /// The scope note among `EventRepeat.note`'s keys; nil when there is none (not a repeating event's edit sheet).
    static func scopeNote(_ keys: [String]) -> String? {
        keys.first { scopeNoteKeys.contains($0) }
    }

    /// The words of the scope note: `event.repeat.note.future` when the keys have it, else 1.5.1's `event.recurringNote`.
    static func scopeNoteText(_ keys: [String]) -> String {
        scopeNote(keys) == "event.repeat.note.future" ? L.text("event.repeat.note.future") : L.text("event.recurringNote")
    }

    /// The notes under the rows: `EventRepeat.note`'s keys but the scope note, in its order. None in the view-only sheet
    /// (`readOnly`, the sheet's `.readOnly` mode: every row frozen, though the calendar may be writable and the lock `.open`),
    /// as for a calendar that cannot be changed (lock `.readOnly`, §3.9): the notes tell how to change the repeat (the custom
    /// note's replacement, the detached note's other occurrence), which no row there can do (§0.1: a view-only screen shows
    /// the row only; the sheet's own footnote says why; the D1 review).
    static func rowNotes(_ keys: [String], readOnly: Bool = false) -> [String] {
        readOnly ? [] : keys.filter { !scopeNoteKeys.contains($0) }
    }
}
