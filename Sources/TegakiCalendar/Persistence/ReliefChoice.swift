import Foundation

/// 1.8 (docs/R1_8_CONTRACT.md §3.14, 0r-22, 0r-23; role S): 設定 › 表示 「立体のマス」, on unless it was turned off, one value per
/// device (`relief.enabled`, UserDefaults; never sent to iCloud, never in an export).
///
/// What the paper, the all-day band and the heading draw is `ReliefStyle?`, and its nil is 1.7's flat look, byte for byte. Only
/// the screen makes that value, and only from here (`ReliefPaperBook`, Views/ReliefStyleGlue.swift): off, it hands nil to all three.
/// No view that draws reads the setting itself (`PaperView`, `InkCanvasView`, `AllDayBandView`, `StickyHeaderView`), nor do the tap
/// and the card (`ReliefTap`, `FlipCardController`): the cards open by a tap whatever the setting is, and the all-day row and the
/// card's margin are written on whatever it is (§3.14). Off, a card's face is only not built ahead (`buildsFacesAhead`).
///
/// Screenshot mode never reads or writes the stored value: the value is `--screenshot-relief`'s, off without it (0r-23). That off
/// is "1.7's picture" (`ScreenshotMode.showsBandInk` too), not a person's off.
enum ReliefChoice {
    static let key = "relief.enabled"

    /// Posted on the main thread by `set` when `current` changed; the screen makes its values again.
    static let didChange = Notification.Name("ReliefChoice.didChange")

    /// The value kept on this device: on when nothing was kept.
    static func stored(_ defaults: UserDefaults = AppSettings.defaults) -> Bool {
        defaults.object(forKey: key) == nil ? true : defaults.bool(forKey: key)
    }

    /// The value a launch starts with: the argument's in screenshot mode (off without it), the device's otherwise.
    static func atLaunch(shot: ScreenshotMode.Config?, _ defaults: UserDefaults = AppSettings.defaults) -> Bool {
        if let shot { return MUT("RF-24") ? shot.relief != .off : shot.relief == .on }
        return stored(defaults)
    }

    /// The value in force: read once, when the screen first asks, then changed by `set`.
    @MainActor private(set) static var current: Bool = atLaunch(shot: ScreenshotMode.current)

    /// Puts `value` in force; the same value does nothing. The settings store it first (`ReliefSettingsSection.changed`).
    @MainActor static func set(_ value: Bool) {
        guard value != current else { return }
        current = value
        NotificationCenter.default.post(name: didChange, object: nil)
    }

    /// Off, the paper has no slab to lift, so the card's face is not built in the double tap's wait: it is built when the card
    /// opens (docs/R1_8.md, the lead's decision 2 of the "switch side").
    @MainActor static var buildsFacesAhead: Bool { current }
}
