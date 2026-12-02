import UIKit

/// 1.5 (docs/R1_5_CONTRACT.md §3.13, 0i-20): the haptics of the finger's operations on the events.
enum EventHaptic: Equatable, Sendable {
    /// An event is lifted: medium.
    case lift
    /// The landing time or day changed while it floats: the selection's tick.
    case snap
    /// It was written where it landed: light.
    case drop
    /// It may not be moved, or a write failed: the error notification.
    case refuse
    /// A long press that lifts nothing (the month's and the year's menu, read only): light.
    case press
}

/// What plays `EventHaptic` (the controller's; the tests record it).
@MainActor
protocol EventHapticsPlaying: AnyObject {
    /// When a long press begins: the generators get ready (§3.13).
    func prepare()
    func play(_ haptic: EventHaptic)
}

/// The haptics of §3.13 with UIKit's feedback generators. Only an iPhone has the parts: on an iPad these APIs do nothing,
/// so the owner's check table never asks an iPad to vibrate (0i-20). Silent in screenshot mode. No permission: they follow
/// the device's "System Haptics" setting.
@MainActor
final class EventHaptics: EventHapticsPlaying {
    /// Which generator plays a haptic.
    enum Feedback: Equatable {
        case impact(UIImpactFeedbackGenerator.FeedbackStyle)
        case selection
        case notification(UINotificationFeedbackGenerator.FeedbackType)
    }

    /// §3.13: lifted = medium, a step = the selection's, written = light, refused = the error notification; a press that
    /// lifts nothing = light.
    static func feedback(for haptic: EventHaptic) -> Feedback {
        switch haptic {
        case .lift: return .impact(.medium)
        case .snap: return .selection
        case .drop, .press: return .impact(.light)
        case .refuse: return .notification(.error)
        }
    }

    /// Screenshot mode never plays.
    let isSilent: Bool
    private var medium: UIImpactFeedbackGenerator?
    private var light: UIImpactFeedbackGenerator?
    private var selection: UISelectionFeedbackGenerator?
    private var notification: UINotificationFeedbackGenerator?

    init(silent: Bool = ScreenshotMode.isActive) {
        isSilent = silent
    }

    func prepare() {
        guard !isSilent else { return }
        mediumGenerator().prepare()
        lightGenerator().prepare()
        selectionGenerator().prepare()
        notificationGenerator().prepare()
    }

    func play(_ haptic: EventHaptic) {
        guard !isSilent else { return }
        switch Self.feedback(for: haptic) {
        case .impact(let style):
            (style == .medium ? mediumGenerator() : lightGenerator()).impactOccurred()
        case .selection:
            selectionGenerator().selectionChanged()
        case .notification(let type):
            notificationGenerator().notificationOccurred(type)
        }
    }

    private func mediumGenerator() -> UIImpactFeedbackGenerator {
        if let medium { return medium }
        let made = UIImpactFeedbackGenerator(style: .medium)
        medium = made
        return made
    }

    private func lightGenerator() -> UIImpactFeedbackGenerator {
        if let light { return light }
        let made = UIImpactFeedbackGenerator(style: .light)
        light = made
        return made
    }

    private func selectionGenerator() -> UISelectionFeedbackGenerator {
        if let selection { return selection }
        let made = UISelectionFeedbackGenerator()
        selection = made
        return made
    }

    private func notificationGenerator() -> UINotificationFeedbackGenerator {
        if let notification { return notification }
        let made = UINotificationFeedbackGenerator()
        notification = made
        return made
    }
}
