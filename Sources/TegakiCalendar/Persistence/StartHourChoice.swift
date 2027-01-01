import Foundation

/// 1.9: 設定 「表示開始時刻」, the hour at the top of a week or a day page when it opens; nil is 「自動」, 1.8's openings to the point.
/// One value per device (`page.startHour`, UserDefaults; never sent to iCloud, never in an export, not one of
/// `AppSettings.isExistingUser`'s keys). Only where the paper stands changes with it: no stroke, no event and no zoom.
///
/// The key and its rules live here, as `ReliefChoice`'s do. The screen reads `current` (`ScreenPaths.startHour`) and hears `didChange`.
/// Screenshot mode never reads or writes the stored value: the value is `--screenshot-start-hour`'s, 「自動」 without it.
enum StartHourChoice {
    static let key = "page.startHour"

    /// The hours one can choose. Later ones would open on more memo paper than hours.
    static let hours = 0...12

    /// Posted on the main thread by `set` when `current` changed; the screen moves the paper.
    static let didChange = Notification.Name("StartHourChoice.didChange")

    /// The value kept on this device: a whole number of `hours`. Anything else (nothing kept, 13, 6.5, a text, a switch's true) is
    /// 「自動」, and reading writes nothing.
    static func stored(_ defaults: UserDefaults = AppSettings.defaults) -> Int? {
        guard let number = defaults.object(forKey: key) as? NSNumber, CFGetTypeID(number) != CFBooleanGetTypeID(),
              let hour = Int(exactly: number.doubleValue), hours.contains(hour) else { return nil }
        return hour
    }

    /// The value a launch starts with: the argument's in screenshot mode (「自動」 without it), the device's otherwise.
    static func atLaunch(shot: ScreenshotMode.Config?, _ defaults: UserDefaults = AppSettings.defaults) -> Int? {
        if let shot { return shot.startHour ?? (MUT("P1") ? 6 : nil) }
        return stored(defaults)
    }

    /// The value in force: read once, when the screen first asks, then changed by `set`.
    @MainActor private(set) static var current: Int? = atLaunch(shot: ScreenshotMode.current)

    /// Puts `value` in force (an hour outside `hours` is 「自動」); the same value does nothing. The settings store it first
    /// (`StartHourSettingsSection.changed`).
    @MainActor static func set(_ value: Int?) {
        let next = value.flatMap { hours.contains($0) ? $0 : nil }
        guard next != current else { return }
        current = next
        NotificationCenter.default.post(name: didChange, object: nil)
    }
}
