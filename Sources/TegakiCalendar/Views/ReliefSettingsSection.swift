import SwiftUI

/// 1.8 (docs/R1_8_CONTRACT.md §3.14, §3.11, 0r-22, 0r-31; role S): 設定 › 「表示」: the switch 「立体のマス」 and the row that says how
/// the handwriting of the old all-day band is brought back. The last line of `SettingsScreen.inputSections` (between 「利き手」 and
/// 「ページ」), so the `Form`'s nine elements stay 1.3's (`SettingsPageSectionTests`; 1.4.1's and 1.4.2's sections are inside
/// `inputSections` for the same reason). One setting per device; read only too, as every row of the settings.
///
/// The switch outside screenshot mode is stored for this device first, then put in force (`ReliefChoice.set`: the screen makes its
/// values again); screenshot mode stores nothing and only puts it in force, and the switch shows what is in force (§6.3: the
/// argument's value, off without it), so a photo and a UI test leave nothing on the simulator (`MemoPaperSettingsSection`'s shape).
struct ReliefSettingsSection: View {
    /// 「以前の終日欄の手書きを戻す」 pressed: the owner closes the settings and asks role B's `BandRestore`. nil (the default, until B's
    /// part is wired): the row is the explanation alone, with nothing to press (§3.11 「説明の行」; the bringing back itself starts
    /// in the band of a page that has such handwriting).
    var onBandRestore: (() -> Void)? = nil
    /// The row of the old all-day band's handwriting: not shown when the writable all-day row is left out of the version (§8.5).
    var showsBandRestore = ReliefFeatures.bandInk

    /// The switch as the sheet opens: the value in force, then the last choice.
    @State private var isOn: Bool = ReliefChoice.current

    private var choice: Binding<Bool> {
        Binding(get: { isOn }, set: { choose($0) })
    }

    var body: some View {
        Section {
            Toggle(Self.title, isOn: choice)
                .accessibilityIdentifier(Self.identifier)
        } header: {
            Text(Self.header)
        } footer: {
            Text(Self.footer)
        }
        if showsBandRestore {
            Section {
                if let onBandRestore {
                    Button(Self.bandRestoreTitle, action: onBandRestore)
                        .accessibilityIdentifier(Self.bandRestoreIdentifier)
                } else {
                    Text(Self.bandRestoreTitle)
                        .accessibilityIdentifier(Self.bandRestoreIdentifier)
                }
            } footer: {
                Text(Self.bandRestoreText)
            }
        }
    }

    private func choose(_ next: Bool) {
        guard next != isOn else { return }
        isOn = next
        Self.changed(to: next, screenshot: ScreenshotMode.isActive)
    }

    // MARK: - The words and the rule (tests call these)

    /// 「表示」.
    static let header = L.text("relief.header")
    /// 「立体のマス」.
    static let title = L.text("relief.title")
    /// What the switch changes, and that pressing a day or an event opens its card with it off too.
    static let footer = L.text("relief.footer")
    /// The row, for the UI tests.
    static let identifier = "settings.relief"

    /// 「以前の終日欄の手書きを戻す」.
    static let bandRestoreTitle = L.text("relief.bandRestore.title")
    /// Where the old handwriting is, where it is brought back, and that the other device must have 1.8 first (K-8).
    static let bandRestoreText = L.text("relief.bandRestore.text")
    static let bandRestoreIdentifier = "settings.relief.bandRestore"

    /// The switch was put to `value`: outside screenshot mode it is stored for this device (`ReliefChoice.key`) and then put in
    /// force; screenshot mode stores nothing and only puts it in force.
    @MainActor static func changed(to value: Bool, screenshot: Bool, _ defaults: UserDefaults = AppSettings.defaults) {
        if !screenshot {
            defaults.set(value, forKey: ReliefChoice.key)
        }
        ReliefChoice.set(value)
    }
}

extension SettingsScreen {
    /// These settings with the row that asks the band's question (a line of its own: 1.7's arguments keep their order).
    func restoringBand(_ ask: @escaping () -> Void) -> SettingsScreen {
        var out = self
        out.onBandRestore = ask
        return out
    }
}
