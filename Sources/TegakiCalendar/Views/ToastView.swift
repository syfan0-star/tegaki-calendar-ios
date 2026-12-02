import SwiftUI
import UIKit

/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §3.11, §3.14): the button of a toast, 「取り消す」 after the finger moved, changed or
/// duplicated an event. `id` tells two buttons of the same title apart.
struct ToastAction: Equatable {
    var title: String
    var id: UUID = UUID()
}

/// A short message at the bottom of the screen (M3b contract §4.9).
struct ToastMessage: Equatable, Identifiable {
    var id: UUID = UUID()
    var text: String
    var isError: Bool = false
    /// 1.3 (review C2-SHOTS-1): the most lines the text wraps to. 1.2.3's three for every toast but stage 2's
    /// notice N-8 (`SpanGuide.stageTwoNoticeLines`).
    var lineLimit: Int = ToastView.lineLimit
    /// 1.5 (§3.11): the button (「取り消す」); nil, the default, is every toast before 1.5.
    var action: ToastAction? = nil
}

/// The capsule that shows a `ToastMessage` above the toolbar. `CalendarRootScreen` shows it for
/// `duration` seconds (`errorDuration` for an error) and then removes it.
///
/// 1.5 (§2.1, §3.11, §3.14): a toast with a button (`ToastMessage.action`) stays `actionDuration` (10 s), its text and its
/// button are two elements for VoiceOver (the text one, the button its own) and its text is announced when it appears; a
/// toast without one is drawn and read as before, one element.
struct ToastView: View {
    var message: ToastMessage
    /// 1.5: the button's action (the screen's undo of the event).
    var onAction: () -> Void = {}

    static let duration: TimeInterval = 3
    static let errorDuration: TimeInterval = 6
    /// The lines of a toast (1.2.3's `lineLimit(3)`).
    static let lineLimit = 3
    /// 1.5 (§3.11): a toast with 「取り消す」 stays this long (s).
    // MUTATION MS4: a toast with a button stays 3 s (was: 10)
    static let actionDuration: TimeInterval = 3
    /// 1.5: the accessibility identifier of the button (the UI tests find 「取り消す」 in any language).
    static let actionIdentifier = "toast.action"

    /// How long the screen shows `message`: 10 s with a button, else 3 s (6 s for an error), as before.
    static func shownDuration(_ message: ToastMessage) -> TimeInterval {
        if message.action != nil { return actionDuration }
        return message.isError ? errorDuration : duration
    }

    /// Is the toast one element for VoiceOver (every toast without a button, as before)? With a button, the button is an
    /// element of its own (§2.1).
    static func isOneElement(_ message: ToastMessage) -> Bool {
        message.action == nil
    }

    var body: some View {
        if Self.isOneElement(message) {
            HStack(spacing: 8) {
                if message.isError {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.red)
                }
                Text(message.text)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(message.lineLimit)
                    .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.regularMaterial, in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(message.isError ? Color.red.opacity(0.45) : Color.primary.opacity(0.08))
            )
            .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
            .padding(.horizontal, 16)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isStaticText)
        } else {
            withAction
        }
    }

    /// 1.5: the text (one element) and the button (another), in the same capsule.
    private var withAction: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                if message.isError {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.red)
                }
                Text(message.text)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(message.lineLimit)
                    .multilineTextAlignment(.leading)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isStaticText)
            if let action = message.action {
                Button(action: onAction) {
                    Text(action.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .fixedSize()
                        .frame(minHeight: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
                .accessibilityLabel(action.title)
                .accessibilityIdentifier(Self.actionIdentifier)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.regularMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(message.isError ? Color.red.opacity(0.45) : Color.primary.opacity(0.08))
        )
        .shadow(color: .black.opacity(0.12), radius: 8, y: 2)
        .padding(.horizontal, 16)
        .onAppear {
            UIAccessibility.post(notification: .announcement, argument: message.text)
        }
    }
}
