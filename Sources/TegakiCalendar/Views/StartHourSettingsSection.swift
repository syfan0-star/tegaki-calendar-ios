import SwiftUI

/// 1.9: 設定 › 「表示開始時刻」: one row with 「自動」 and 0:00 … 12:00 on its own screen (`.navigationLink`, the shape of 「週の始まり」
/// and 「メモ欄の紙」), no header, one footnote. In `SettingsScreen.inputSections` between 「利き手」 and 「表示」, so the `Form`'s nine
/// elements stay 1.3's (`SettingsPageSectionTests`). One value for the week and the day, per device; read only too, as every row.
///
/// A choice outside screenshot mode is stored for this device first, then put in force (`StartHourChoice.set`: the screen moves the
/// paper behind the sheet); screenshot mode stores nothing and only puts it in force (`MemoPaperSettingsSection`'s shape).
struct StartHourSettingsSection: View {
    /// The row's value as the sheet opens: the value in force, then the last choice.
    @State private var hour: Int? = StartHourChoice.current

    private var selection: Binding<Int?> {
        Binding(get: { hour }, set: { choose($0) })
    }

    var body: some View {
        Section {
            Picker(Self.title, selection: selection) {
                ForEach(Self.choices, id: \.self) { choice in
                    Text(Self.name(choice)).tag(choice)
                }
            }
            // The same as 「週の始まり」 and 「メモ欄の紙」: a list on its own screen.
            .pickerStyle(.navigationLink)
            .accessibilityIdentifier(Self.identifier)
        } footer: {
            Text(Self.footer)
        }
    }

    private func choose(_ next: Int?) {
        guard next != hour else { return }
        hour = next
        Self.changed(to: next, screenshot: ScreenshotMode.isActive)
    }

    // MARK: - The words and the rule (tests call these)

    /// The row's title (and its screen's).
    static let title = L.text("settings.startHour.title")
    /// The footnote: what stands at the top, how to see what is above it, and that nothing written moves.
    static let footer = L.text("settings.startHour.footer")
    /// The row, for the UI tests.
    static let identifier = "settings.startHour"
    /// The rows in order: 「自動」, then the hours.
    static let choices: [Int?] = [nil] + StartHourChoice.hours.map { $0 }

    /// The name of a choice: 「自動」, or the hour as the paper writes it (「6:00」, the same in every language).
    static func name(_ hour: Int?) -> String {
        guard let hour else { return L.text("settings.startHour.auto") }
        return "\(hour):00"
    }

    /// `value` was chosen: outside screenshot mode it is stored for this device (`StartHourChoice.key`; 「自動」 removes the key) and
    /// then put in force; screenshot mode stores nothing and only puts it in force.
    @MainActor static func changed(to value: Int?, screenshot: Bool, _ defaults: UserDefaults = AppSettings.defaults) {
        if !screenshot {
            if let value {
                defaults.set(value, forKey: StartHourChoice.key)
            } else {
                defaults.removeObject(forKey: StartHourChoice.key)
            }
        }
        StartHourChoice.set(value)
    }
}
