import SwiftUI

/// 1.8 (docs/R1_8_CONTRACT.md §2 (the P・B row), §3.1 row 5, §3.7, §3.15, §5.2 row 9; role P): what VoiceOver does with a bar of the
/// all-day band once the bar's tap opens the event's card (the screen's `onBarTap`). The default activation stays the edit
/// (`open`, the screen's `openEdit`; the spoken name still says 「予定を編集」, `allday.bar.spoken`), and a named action
/// 「この予定の中身」 opens the card (`content`). `open` nil (the default): nothing is added, the button's own activation stays
/// (1.7's bar). The bar's view (`barView`) only gains this one modifier on a new line after its spoken name; its read words and
/// the band's one `onBarTap(` do not change (the frozen `AllDayBandMenuTests`).
struct BandBarSpoken: ViewModifier {
    let eventId: String
    let open: ((String) -> Void)?
    let content: ((String) -> Void)?

    func body(content view: Content) -> some View {
        if let open {
            if let content {
                view
                    .accessibilityAction { open(eventId) }
                    .accessibilityAction(named: Text(Self.contentName)) { content(eventId) }
            } else {
                view.accessibilityAction { open(eventId) }
            }
        } else {
            view
        }
    }

    /// The named action's words 「この予定の中身」.
    static var contentName: String {
        L.text("allday.bar.action.content")
    }
}
