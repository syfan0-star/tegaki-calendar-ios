import Foundation

/// 1.7: `--screenshot-calendar <state>` (screenshot mode only, off unless given, so without it every photo, UI test and
/// fixture is what it was): what the edit sheet's demo event (`ScreenshotMode.editDemoEventId`) and the calendars are, for the
/// photos and the UI tests of the row 「カレンダー」. No demo event repeats, is an invitation or lies in a calendar that cannot be
/// changed, and no demo calendar goes away, so the states come in here. With `--screenshot-event-writes` the sheet's save is written to the demo book, else nothing is.
extension ScreenshotMode {
    enum CalendarShot: String, Equatable, Sendable, CaseIterable {
        /// The event repeats every week (one event stands for the series: the demo book has no occurrences).
        case repeating
        /// Its calendar cannot be changed.
        case readOnly = "read-only"
        /// It is an invitation from someone else.
        case invited
        /// The demo calendars are of two accounts.
        case accounts
        /// `repeating` and `accounts` together: the event cannot go to the other account with other changes.
        case repeatingAccounts = "repeating-accounts"
        /// 「仕事」 in the list is gone since it was read: a save there is refused (`EventWriteError.calendarNotFound`).
        case gone
        /// 1.8: 「仕事」 is off in the settings' 「表示するカレンダー」 (for the sheet and the toast; the demo paper still shows its events).
        case hidden

        /// The state of the arguments; nil outside screenshot mode, without a value and for an unknown one.
        static func parse(_ arguments: [String]) -> CalendarShot? {
            guard arguments.contains("--screenshot-mode"), let index = arguments.firstIndex(of: "--screenshot-calendar"),
                  index + 1 < arguments.count else { return nil }
            return CalendarShot(rawValue: arguments[index + 1])
        }

        /// The repeat and its lock of the edit sheet's event; nil when this state says nothing of them.
        func repeatNow(eventId: String) -> RepeatNow? {
            guard Self.isDemoEvent(eventId) else { return nil }
            switch self {
            case .repeating, .repeatingAccounts:
                return RepeatNow(shown: .simple(RepeatChoice(frequency: .weekly, end: .never)), lock: .open)
            case .invited: return RepeatNow(shown: .none, lock: .invitation)
            case .readOnly, .accounts, .gone, .hidden: return nil
            }
        }

        func isRecurring(eventId: String) -> Bool {
            (self == .repeating || self == .repeatingAccounts) && Self.isDemoEvent(eventId)
        }

        func isEditable(eventId: String) -> Bool { !(self == .readOnly && Self.isDemoEvent(eventId)) }

        /// The demo calendars: with the two accounts, the first two in one of their own; with `gone`, 「仕事」 under an id the
        /// demo book does not know; with `hidden`, 「仕事」 not shown.
        func options(_ demo: [CalendarOption]) -> [CalendarOption] {
            demo.enumerated().map { index, option in
                var option = option
                if self == .accounts || self == .repeatingAccounts, index < 2 { option.sourceTitle = "iCloud" }
                if self == .gone, option.id == "demo-work" { option.id = "demo-gone" }
                if self == .hidden, option.id == "demo-work" { option.isHidden = true }
                return option
            }
        }

        /// The edit sheet's event, wherever it was moved (`DemoEventBook.itemId(of:)`).
        private static func isDemoEvent(_ eventId: String) -> Bool {
            DemoEventBook.itemId(of: eventId) == ScreenshotMode.editDemoEventId
        }
    }

    /// The launch's state (as `items`).
    static let calendarShot: CalendarShot? = CalendarShot.parse(ProcessInfo.processInfo.arguments)
}
