import EventKit
import Foundation
import Layout

/// What the event sheet edits (M3b contract §4.1; the web version's EventInput). An all-day
/// draft's `end` is the **exclusive next midnight**, like `LayoutEvent`; `EventKitService.apply`
/// turns it into EventKit's "end of the last day" when saving.
struct EventDraft: Equatable {
    var title: String
    var allDay: Bool
    var start: Date
    var end: Date
    /// The calendar to create the event in (create), or the event's calendar (edit; written only when `calendarMove` says so).
    var calendarId: String
    var location: String
    var notes: String
    /// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.1, 0m-4): the repeat of the event the sheet opened (`openEdit` reads it from the
    /// store; a new event's is the default: no repeat, open). It travels in the draft so `EventDetail`, the requests and the
    /// results keep their shapes (F-1–F-3).
    var repeatNow: RepeatNow = RepeatNow()
    /// 1.6 (§2.1, §3.1 2, §3.5): what the save does to the rules; the default `.keep` touches nothing. The initialisers do
    /// not take either field, so every draft made as before has the defaults (F-2).
    var repeatEdit: RepeatEdit = .keep
    /// 1.7: what the save does to the calendar of an event that is there (`EventCalendarMove`); the default `.keep` leaves it
    /// where it is, whatever `calendarId` holds. Not taken by the initialisers either; only the edit sheet's form sets it.
    var calendarMove: EventCalendarMove = .keep
    /// 1.7: the alarms EventKit gave the occurrence when it turned between timed and all-day (`turnWrite`), for plan S's new event,
    /// which has none after its turn; nil in every other draft: its alarms are left as they are.
    var turnedAlarms: [EKAlarm]?

    init(title: String = "", allDay: Bool, start: Date, end: Date, calendarId: String, location: String = "", notes: String = "") {
        self.title = title
        self.allDay = allDay
        self.start = start
        self.end = end
        self.calendarId = calendarId
        self.location = location
        self.notes = notes
    }

    /// An empty draft for the range the page geometry produced (予定 tool, 投げなわ, ＋予定).
    init(range: EventRange, calendarId: String) {
        self.init(allDay: range.allDay, start: range.start, end: range.end, calendarId: calendarId)
    }

    /// The initial values of the edit sheet.
    init(detail: EventDetail) {
        self.init(
            title: detail.title,
            allDay: detail.allDay,
            start: detail.start,
            end: detail.end,
            calendarId: detail.calendarId,
            location: detail.location ?? "",
            notes: detail.notes ?? ""
        )
    }
}

/// How far a change to a recurring event reaches (DESIGN §4.6).
enum EventSpan: Equatable {
    case thisEvent
    case futureEvents

    var ekSpan: EKSpan {
        switch self {
        case .thisEvent: return .thisEvent
        case .futureEvents: return .futureEvents
        }
    }
}

/// A failed write. `errorDescription` is shown as it is (toast, sheet footer).
enum EventWriteError: LocalizedError, Equatable {
    case noAccess
    case noWritableCalendar
    case calendarNotFound
    case readOnlyCalendar
    case eventNotFound
    case invalidRange
    /// 1.6 (§3.5, §3.14 2 1): the repeat of the event changed elsewhere since the sheet opened (it repeats now while a
    /// new rule was to be written for this occurrence, its row is locked, or plan S found the item without rules).
    case repeatChanged
    /// 1.6 (§3.14 2 1 3 (1)): plan S would change the earlier occurrences of this repeat (another calendar than the
    /// Gregorian one, or a first day of the week the copy cannot keep).
    case repeatSplitBlocked
    /// 1.6 (§3.14 2 1 3 (2), 0m-64): the occurrence was moved to the last day of a shorter month, so 毎月 or 毎年 cannot be
    /// kept from it.
    case repeatMonthEndBlocked
    /// 1.7: a series is to go to another account together with other fields (`EventCalendarRule.Refusal.account`): the
    /// calendar has to be saved alone.
    case calendarAlone
    /// 1.7: 「以降すべて」 cannot be written rightly (`EventDayTurn`): an occurrence would be lost, or be there twice. Nothing was
    /// written.
    case repeatFutureBlocked
    /// EventKit's own message.
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .noAccess: return L.text("event.error.noAccess")
        case .noWritableCalendar: return L.text("event.error.noWritableCalendar")
        case .calendarNotFound: return L.text("event.error.calendarNotFound")
        case .readOnlyCalendar: return L.text("event.error.readOnlyCalendar")
        case .eventNotFound: return L.text("event.error.eventNotFound")
        case .invalidRange: return L.text("event.error.endBeforeStart")
        case .repeatChanged: return L.text("event.error.repeatChanged")
        case .repeatSplitBlocked: return L.text("event.error.repeatSplitBlocked")
        case .repeatMonthEndBlocked: return L.text("event.error.repeatMonthEndBlocked")
        case .calendarAlone: return L.text("event.error.calendarAlone")
        case .repeatFutureBlocked: return L.text("event.error.repeatFutureBlocked")
        case .failed(let message): return L.format("event.error.failed", message)
        }
    }
}

/// A calendar as the settings screen and the sheets show it: a thin copy of `EKCalendar`
/// (demo values in screenshot mode).
struct CalendarOption: Identifiable, Equatable {
    /// `calendarIdentifier`
    var id: String
    var title: String
    /// "#rrggbb"
    var colorHex: String
    /// `EKSource.title` (「iCloud」…); 「見本」 for the demo calendars.
    var sourceTitle: String
    /// 1.7: `EKSource.sourceIdentifier`: two accounts can have the same name. Empty for the demo calendars (`account`).
    var sourceId: String = ""
    /// `allowsContentModifications`
    var isWritable: Bool
    /// `type == .subscription`
    var isSubscribed: Bool
    /// `type == .birthday`
    var isBirthday: Bool
    /// 1.8: off in the settings' 「表示するカレンダー」 when the list was made (`EventStoreModel.calendarOptions`): its events are
    /// not on the paper. The event sheet says so under the row, and the toast after the save.
    var isHidden: Bool = false

    init(id: String, title: String, colorHex: String, sourceTitle: String, isWritable: Bool, isSubscribed: Bool, isBirthday: Bool) {
        self.id = id
        self.title = title
        self.colorHex = colorHex
        self.sourceTitle = sourceTitle
        self.isWritable = isWritable
        self.isSubscribed = isSubscribed
        self.isBirthday = isBirthday
    }

    init(calendar: EKCalendar) {
        self.init(
            id: calendar.calendarIdentifier,
            title: calendar.title,
            colorHex: EventKitService.hexString(from: calendar.cgColor),
            sourceTitle: calendar.source?.title ?? "",
            isWritable: calendar.allowsContentModifications,
            isSubscribed: calendar.type == .subscription,
            isBirthday: calendar.type == .birthday
        )
        sourceId = calendar.source?.sourceIdentifier ?? ""
    }

    /// 1.7: what tells its account from another's: the source's id, else its name.
    var account: String {
        sourceId.isEmpty ? sourceTitle : sourceId
    }

    /// Writable and able to receive new events (no birthday or subscribed calendar).
    var acceptsNewEvents: Bool {
        isWritable && !isSubscribed && !isBirthday
    }
}
