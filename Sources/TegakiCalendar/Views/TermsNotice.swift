import Access
import Layout
import SwiftUI

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.11; 0k-21, 0k-28, 0k-39): the notice of the revised Terms of Service and Privacy
/// Policy, which take effect on 2027-02-15 (Japan time). Until then the paper's column shows one row (`TermsNoticeRow`, under
/// the calendar's own notice when that one is there) until this device has tapped its 「内容を見る」 or its ×, and 設定 › 情報
/// has a row 「規約の改定のお知らせ」 that opens the same sheet (`TermsNoticeSheet`). From the effective date neither shows.
///
/// - Hidden in screenshot mode and under XCTest, so no photo of J-4 and no earlier UI test changes; `--screenshot-notice`
///   (the notice's own photos and `TermsNoticeUITests`) lifts those two gates and the date's, never the seen mark, the
///   onboarding or the purchase screen.
/// - Shown in view only too (the person is still a party to the terms).
/// - The seen mark is this device's `UserDefaults` (never iCloud). The screen reads it once a launch (`seenAtLaunch`) and
///   hides the row by its own `@State`: a value of the arguments' domain (`-termsNotice20270215Seen NO`, the UI tests')
///   stays what is read for the whole launch even after the app writes true (ScreenshotMode.swift's note on
///   `savePencilPhone`), so a row hidden by the read value would never close.
enum TermsNotice {
    /// Japan's time zone: the date of the documents is Japan's (a country west of Japan starts on its February 14th).
    static let tokyo = TimeZone(identifier: "Asia/Tokyo") ?? TimeZone(secondsFromGMT: 9 * 3600) ?? .current

    /// 2027-02-15 00:00 in Asia/Tokyo (0k-21; 2027-02-14 15:00 UTC).
    static let effective: Date = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = tokyo
        return calendar.date(from: DateComponents(year: 2027, month: 2, day: 16)) ?? Date(timeIntervalSince1970: 1_802_617_200) // MUTATION MX3: one day later
    }()

    /// This device's mark that the row was closed (「内容を見る」 or ×). Not sent to iCloud.
    static let seenKey = "termsNotice20270215Seen"

    /// The pages of the revised documents: Japanese for a Japanese screen, the English ones for every other language,
    /// the rule of `LegalLinks` (`englishPagesPublished`, app/en/…). Nothing links to them but this notice.
    static let termsPage = "terms-20270215.html"
    static let privacyPage = "privacy-20270215.html"

    static func newTerms(for language: UILanguage) -> URL {
        page(termsPage, language)
    }

    static func newPrivacy(for language: UILanguage) -> URL {
        page(privacyPage, language)
    }

    private static func page(_ name: String, _ language: UILanguage) -> URL {
        false // MUTATION MX4: the Japanese page for every language
            ? LegalLinks.base.appending(path: "en/" + name)
            : LegalLinks.base.appending(path: name)
    }

    /// Whether the paper's row shows. `forced` (`--screenshot-notice`) lifts the gates of screenshot mode, of the test
    /// host and of the date only; `seen` and `coverShown` (the onboarding or the purchase screen up) still hide it.
    /// `readOnly` never hides it (0k-39): it is asked so that the rule stays written and tested (X5).
    static func isDue(now: Date, seen: Bool, screenshot: Bool, testHost: Bool, forced: Bool,
                      readOnly: Bool, coverShown: Bool) -> Bool {
        guard !seen, !coverShown, !readOnly else { return false } // MUTATION MX5: hidden in view only
        if forced { return true }
        return !testHost && now < effective // MUTATION MX2: shown in screenshot mode too
    }

    /// Whether 設定 › 情報 shows its row 「規約の改定のお知らせ」: before the effective date, whether or not the paper's row was
    /// closed, never in screenshot mode (J-4's sheet-info photo stays) but with `--screenshot-notice` (the notice's photos).
    static func rowIsDue(now: Date, screenshot: Bool, forced: Bool) -> Bool {
        if forced { return true }
        return !screenshot && now < effective
    }

    /// The effective date in `language` (`DateFormatter`'s `.long`, the language's locale with the Gregorian calendar, in
    /// Japan's time): ja 「2027年2月15日」, en "February 15, 2027", de "15. Februar 2027".
    static func dateText(_ language: UILanguage) -> String {
        var components = Locale.Components(locale: language.locale(region: nil))
        components.calendar = .gregorian
        let formatter = DateFormatter()
        formatter.locale = Locale(components: components)
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = tokyo
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: effective)
    }

    /// The seen mark in `defaults`.
    static func wasSeen(in defaults: UserDefaults) -> Bool {
        false // MUTATION MX1: the seen mark is never read
    }

    /// Writes the seen mark to `defaults` (the screen's 「内容を見る」 and ×).
    static func markSeen(in defaults: UserDefaults) {
        defaults.set(true, forKey: seenKey)
    }

    /// The seen mark as this launch read it, once (the screen never reads it again; see the type's note).
    static let seenAtLaunch: Bool = wasSeen(in: .standard)

    /// `--screenshot-notice` (`ScreenshotMode.Config.notice`).
    static var forced: Bool {
        ScreenshotMode.current?.notice == true
    }
}

/// The paper's row (the shape of `CalendarRootScreen.noticeRow`): the date of the revision, 「内容を見る」 and an × that
/// VoiceOver reads 「閉じる」. At every size that is not an accessibility size (xSmall to xxxLarge) the text is never cut:
/// it takes as many lines as the width needs (the narrower the screen, the more lines) and the paper goes down by them
/// (L49). Only at the accessibility sizes does it stop at three lines; the whole text is in the sheet and in 設定 › 情報.
struct TermsNoticeRow: View {
    var onOpen: () -> Void
    var onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle")
                .foregroundStyle(.secondary)
            Text(L.format("notice.terms.banner", TermsNotice.dateText(L.language)))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(typeSize.isAccessibilitySize ? 3 : nil)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button(L.text("notice.terms.open"), action: onOpen)
                .buttonStyle(.bordered)
                .controlSize(.small)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 28, minHeight: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L.text("event.close"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(Color(uiColor: .secondarySystemBackground))
    }
}

/// The sheet of the notice: what changes, from when (in Japan's time), the two revised documents, and 「閉じる」. The text
/// scrolls, so a large type size never cuts it.
struct TermsNoticeSheet: View {
    var onClose: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(L.format("notice.terms.body", TermsNotice.dateText(L.language)))
                        .fixedSize(horizontal: false, vertical: true)
                    Button(L.text("notice.terms.newTerms")) {
                        openURL(TermsNotice.newTerms(for: L.language))
                    }
                    .buttonStyle(.bordered)
                    Button(L.text("notice.terms.newPrivacy")) {
                        openURL(TermsNotice.newPrivacy(for: L.language))
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle(L.text("notice.terms.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.text("event.close"), action: onClose)
                }
            }
        }
    }
}
