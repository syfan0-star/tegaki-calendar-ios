import Layout
import SwiftUI

/// 設定 ›「写真と PDF」 (1.7, docs/R1_7_CONTRACT.md §3.11; 0q-14, 0q-27, 0q-28): one section between 「同期」 and 「データ」
/// (where it goes is `SettingsScreen`'s, role G). It is not shown at all while this device has no photo and no PDF: no body,
/// and no item that points at one (text labels make no row; `MediaSettingsModel.isShown`: the settings' pictures and J-4's
/// `sheet-*` stay as they are). The lines: 「この端末: 写真
/// 12・PDF 3、合計 48 MB」, 「送っていない: 2」 (not at 0, nor while iCloud is not used), the sentence when iCloud is full,
/// and the button 「写真と PDF を書き出す」 (`onExport`: `MediaExport`, then the share sheet). iCloud's free space is not
/// shown (no public API reads it).
struct MediaSettingsSection: View {
    let model: MediaSettingsModel
    let onExport: () -> Void

    static let totalIdentifier = "settings.media.total"
    static let unsentIdentifier = "settings.media.unsent"
    static let quotaIdentifier = "settings.media.quota"
    static let exportIdentifier = "settings.media.export"

    var body: some View {
        Section {
            Text(model.totalText)
                .accessibilityIdentifier(Self.totalIdentifier)
            if let unsent = model.unsentText {
                Text(unsent)
                    .accessibilityIdentifier(Self.unsentIdentifier)
            }
            if let quota = model.quotaText {
                Text(quota)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(Self.quotaIdentifier)
            }
            Button(L.text("settings.media.export"), action: onExport)
                .accessibilityIdentifier(Self.exportIdentifier)
        } header: {
            Text(L.text("settings.media.header"))
        } footer: {
            Text(L.text("settings.media.footer"))
        }
    }
}

/// The section's numbers and words, pure (MediaSettingsTests).
struct MediaSettingsModel: Equatable {
    var photos: Int
    var pdfs: Int
    var bytes: Int64
    var unsent: Int
    var quotaFull: Bool
    /// Any row of the table: a photo's or a PDF's body, or an item that points at one (text labels make no row).
    var hasMedia: Bool
    /// iCloud is used (not 「この端末のみ」).
    var usesICloud: Bool
    var language: UILanguage = L.language

    init(photos: Int, pdfs: Int, bytes: Int64, unsent: Int, quotaFull: Bool, hasMedia: Bool, usesICloud: Bool,
         language: UILanguage = L.language) {
        self.photos = photos
        self.pdfs = pdfs
        self.bytes = bytes
        self.unsent = unsent
        self.quotaFull = quotaFull
        self.hasMedia = hasMedia
        self.usesICloud = usesICloud
        self.language = language
    }

    /// From the store's table and the ink engine's state.
    @MainActor
    init(summary: MediaSummary, usesICloud: Bool, language: UILanguage = L.language) {
        self.init(photos: summary.photos, pdfs: summary.pdfs, bytes: summary.bytes, unsent: summary.unsent,
                  quotaFull: summary.quotaFull, hasMedia: summary.hasMedia, usesICloud: usesICloud, language: language)
    }

    /// The section is there only when this device has a body or an item. An item is a photo's or a PDF's (a row of the
    /// table): a text label has no body, so labels alone do not show the section (its lines count photos and PDFs only).
    var isShown: Bool {
        hasMedia || photos > 0 || pdfs > 0
    }

    /// The values `settings.media.total` is filled with: the photos, the PDFs, the size (「48 MB」).
    var totalArguments: [String] {
        [L.count(photos, in: language), L.count(pdfs, in: language), ExportSheet.byteText(Int(clamping: bytes), language: language)]
    }

    /// 「この端末: 写真 12・PDF 3、合計 48 MB」.
    var totalText: String {
        let args = totalArguments
        return L.format("settings.media.total", args[0], args[1], args[2])
    }

    /// 「送っていない: 2」, nil at 0 and while iCloud is not used.
    var unsentText: String? {
        guard unsent > 0, usesICloud else { return nil }
        return L.plural("settings.media.unsent", count: unsent, L.count(unsent, in: language))
    }

    /// 「iCloud の空きが足りません」 while sending stopped for the quota (and iCloud is used).
    var quotaText: String? {
        guard quotaFull, usesICloud else { return nil }
        return L.text("settings.media.quota")
    }

    /// The sentence added after 「全て消す」's confirmation (「貼った写真・PDF・文字の札も、この端末と iCloud から消えます。」),
    /// only when this device has photos or PDFs; nil leaves today's words as they are. `erasesCloud`: the erase reaches iCloud
    /// (the ink's confirmation is its iCloud one, `SettingsScreen.erasesCloud`); without it the sentence names this device
    /// only, 「…この端末から消えます。」 (`settings.data.erase.media.local`, D2's X2), as the bodies in iCloud stay.
    static func eraseSentence(hasMedia: Bool, erasesCloud: Bool) -> String? {
        guard hasMedia else { return nil }
        return erasesCloud ? L.text("settings.data.erase.media") : L.text("settings.data.erase.media.local")
    }
}
