import SwiftUI

/// The 「カレンダー」 row of the event sheet (M3b contract §4.3; its own file since 1.7, when an existing event's calendar can
/// be changed too): with two calendars or more to choose from, a picker that pushes their list (the dot and the name of
/// each, a check at the present one, under the accounts' names when there are two or more); with one, the calendar as it is.
/// The same for a new event and for one that is there.
struct EventCalendarRow: View {
    var calendars: [CalendarOption]
    @Binding var selection: String
    /// The view-only sheet: the calendar is only shown, whatever `calendars` has.
    var isReadOnly: Bool
    var isDisabled: Bool

    var body: some View {
        if !isReadOnly, calendars.count > 1 {
            Picker(L.text("event.calendar"), selection: $selection) {
                ForEach(CalendarGroup.groups(calendars)) { group in
                    if let title = group.title {
                        Section(title) { options(group.calendars) }
                    } else {
                        options(group.calendars)
                    }
                }
            }
            .pickerStyle(.navigationLink)
            .disabled(isDisabled)
        } else if let option = calendars.first(where: { $0.id == selection }) ?? calendars.first {
            Self.label(option)
        }
    }

    private func options(_ calendars: [CalendarOption]) -> some View {
        ForEach(calendars) { option in
            Self.label(option).tag(option.id)
        }
    }

    /// The dot in the calendar's colour and its name.
    static func label(_ option: CalendarOption) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color(uiColor: PaperPalette.color(hex: option.colorHex)))
                .frame(width: 10, height: 10)
            Text(option.title)
        }
    }
}
