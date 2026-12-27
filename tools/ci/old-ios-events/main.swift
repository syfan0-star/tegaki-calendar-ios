import EventKit
import Layout
import UIKit

// The app's own writes of a repeating event against the calendar store of the simulator it runs on
// (tools/ci/old-ios-events.sh; docs/ci/BUILD_YML_NOTES.md N269; docs/R1_7_CONTRACT.md §12.1 52). It is no part of the app: a
// small app of its own, built from the app's files that write events. The unit tests cannot do this: their host has no calendar
// access (0m-18), so a fake writer stands in for the store there.
// Every scene is made twice, in two calendars of this app alone (removed at the end):
//   app    `EventKitService.update` / `updateMoving`: ok, refused (a message, and the store is as it was) or WRONG.
//   plain  EventKit's own save of the same change, which is what 1.6.1 commits: ok or WRONG.
//   look   whether that save, read back before the commit, was what a second store read after it. 1.7 decides by that reading.
// One line a scene, without an id or a clock time of the run, so that two systems' lists can be compared with diff.

struct One: Hashable, Comparable {
    var day: Int, allDay: Bool, size: Int, title: String, calendar: String
    var text: String { "\(DayKey(dayNumber: day).month)/\(DayKey(dayNumber: day).day)\(allDay ? "+\(size)" : " \(size / 60):\(size % 60)")\(title == "own" ? " own" : "")" }
    static func < (a: One, b: One) -> Bool { (a.day, a.allDay ? 0 : 1, a.size, a.title, a.calendar) < (b.day, b.allDay ? 0 : 1, b.size, b.title, b.calendar) }
}

enum Prep: String { case none = "", changed = ", 5th changed", deleted = ", 5th deleted", split = ", split at the 4th" }
enum End { case never, times(Int), day(Int) }
enum Act: Equatable { case turn(EventSpan), title(EventSpan), move(Int) }

struct Scene {
    var allDay: Bool, frequency = RepeatFrequency.weekly, end = End.times(6), open = 2, prep = Prep.none, act: Act
    var name: String {
        let last: String, what: String
        switch end {
        case .never: last = "no end"
        case .times(let n): last = "\(n) times"
        case .day(let n): last = "until day \(n)"
        }
        switch act {
        case .turn(let span): what = "turned, " + (span == .thisEvent ? "this one" : "all future")
        case .title(let span): what = "title, " + (span == .thisEvent ? "this one" : "all future")
        case .move(let n): what = "calendar changed, time \(n)"
        }
        return "\(allDay ? "all-day" : "timed") \(frequency.rawValue), \(last)\(prep.rawValue), #\(open + 1) \(what)"
    }

    static let all: [Scene] = [true, false].flatMap { allDay -> [Scene] in
        var list = [EventSpan.thisEvent, .futureEvents].flatMap { span in [0, 2, 5].map { Scene(allDay: allDay, open: $0, act: .turn(span)) } }
        list += [0, 2].map { Scene(allDay: allDay, end: .never, open: $0, act: .turn(.futureEvents)) }
        for frequency in [RepeatFrequency.weekly, .daily] {
            list.append(Scene(allDay: allDay, frequency: frequency, end: .day(frequency == .daily ? 7 : 35), act: .turn(.futureEvents)))
            list += [Prep.changed, .deleted].map { Scene(allDay: allDay, frequency: frequency, prep: $0, act: .turn(.futureEvents)) }
            list += (1...3).map { Scene(allDay: allDay, frequency: frequency, end: .never, open: 0, prep: .split, act: .move($0)) }
        }
        return list + [Scene(allDay: allDay, act: .move(1)), Scene(allDay: allDay, act: .title(.futureEvents))]
    }
}

@MainActor
final class Probe {
    let service = EventKitService(), second = EKEventStore(), device = DayKey.deviceCalendar
    var store: EKEventStore { service.store }
    var ids: [String] = []
    let first = DayKey(year: 2027, month: 2, day: 1) // a Monday

    func say(_ text: String) { print(text); fflush(stdout) }
    func calendars(_ store: EKEventStore) -> [EKCalendar] { ids.compactMap { store.calendar(withIdentifier: $0) } }

    func events(_ store: EKEventStore) -> [EKEvent] {
        let from = first.adding(days: -40).startOfDay(), to = first.adding(days: 300).startOfDay()
        return store.events(matching: store.predicateForEvents(withStart: from, end: to, calendars: calendars(store))).sorted { $0.startDate < $1.startDate }
    }

    func read(_ store: EKEventStore) -> [One] {
        if store === second { second.reset() }
        return events(store).map { event in
            let day = DayKey(event.startDate).dayNumber
            return One(day: day, allDay: event.isAllDay, size: event.isAllDay ? DayKey(event.endDate.addingTimeInterval(-1)).dayNumber - day
                : EventEditorForm.minutes(of: event.startDate, calendar: device), title: event.title, calendar: event.calendar.calendarIdentifier)
        }.filter { $0.day < first.dayNumber + 290 }.sorted() // not the edge of the reading
    }

    // MARK: The scene

    /// The two calendars, empty: made anew for every scene.
    func newCalendars() throws {
        store.reset()
        for calendar in store.calendars(for: .event) where calendar.title.hasPrefix("old-ios-events/") { try store.removeCalendar(calendar, commit: true) }
        ids = try ["A", "B"].map { name in
            let calendar = EKCalendar(for: .event, eventStore: store)
            (calendar.title, calendar.source) = ("old-ios-events/" + name, store.sources.first { $0.sourceType == .local })
            try store.saveCalendar(calendar, commit: true)
            return calendar.calendarIdentifier
        }
    }

    func make(_ scene: Scene) throws {
        try newCalendars()
        let event = EKEvent(eventStore: store)
        event.calendar = calendars(store)[0]
        event.title = "w"
        set(event, allDay: scene.allDay, day: first)
        let end: RepeatEnd
        switch scene.end {
        case .never: end = .never
        case .times(let n): end = .count(n)
        case .day(let n): end = .until(first.adding(days: n))
        }
        event.recurrenceRules = [EventRepeat.makeRule(RepeatChoice(frequency: scene.frequency, end: end), start: event.startDate, calendar: device)].compactMap { $0 }
        try store.save(event, span: .futureEvents, commit: true)
        let all = events(store)
        switch scene.prep {
        case .none: break
        case .changed: all[4].title = "own"; try store.save(all[4], span: .thisEvent, commit: true)
        case .deleted: try store.remove(all[4], span: .thisEvent, commit: true)
        case .split: all[3].title = "later part"; try store.save(all[3], span: .futureEvents, commit: true)
        }
        store.reset()
    }

    func set(_ event: EKEvent, allDay: Bool, day: DayKey) {
        event.isAllDay = allDay
        event.startDate = day.startOfDay().addingTimeInterval(allDay ? 0 : 36_000)
        event.endDate = allDay ? day.adding(days: 1).startOfDay().addingTimeInterval(-1) : event.startDate.addingTimeInterval(3_600)
    }

    /// What must be there afterwards: a turn and a title reach the opened one, or it and the later ones that were not changed on their own.
    func asked(_ scene: Scene, _ before: [One]) -> [One] {
        before.enumerated().map { index, one in
            var one = one
            switch scene.act {
            case .move: one.calendar = ids[1]
            case .turn(let span), .title(let span):
                guard index == scene.open || (span == .futureEvents && index > scene.open && one.title == "w") else { break }
                if case .title = scene.act { one.title = "new" } else { (one.allDay, one.size) = (!one.allDay, one.allDay ? 600 : 0) }
            }
            return one
        }
    }

    /// "ok", or how many there are and the first day that is not as asked. One changed on its own counts by its day alone, a move's calendar
    /// by the opened one alone (a part split off before may stay where it was).
    func judge(_ now: [One], _ asked: [One], _ scene: Scene) -> String {
        func loose(_ list: [One]) -> [One] {
            list.map { One(day: $0.day, allDay: $0.title == "own" ? false : $0.allDay, size: $0.title == "own" ? 0 : $0.size, title: $0.title, calendar: "") }.sorted()
        }
        let a = loose(now), b = loose(asked)
        guard a == b else {
            let extra = a.first { one in a.filter { $0 == one }.count > b.filter { $0 == one }.count }, gone = b.first { one in b.filter { $0 == one }.count > a.filter { $0 == one }.count }
            return "WRONG \(b.count)->\(a.count)" + (extra.map { ", there: \($0.text)" } ?? "") + (gone.map { ", not there: \($0.text)" } ?? "")
        }
        if case .move = scene.act, now[scene.open].calendar != asked[scene.open].calendar { return "WRONG calendar" }
        return "ok"
    }

    // MARK: The two ways

    /// The app's: read as the page reads, the draft as the sheet makes it, written by the service.
    func app(_ scene: Scene, to calendar: String) throws {
        let page = service.events(from: first, to: first.adding(days: 300), calendars: calendars(store))
        let opened = events(store)[scene.open]
        guard let one = page.first(where: { $0.id == EventKitService.layoutId(for: opened) }) else { throw EventWriteError.eventNotFound }
        var draft = EventDraft(title: opened.title, allDay: one.allDay, start: one.start, end: one.end, calendarId: calendar)
        var span = EventSpan.futureEvents
        switch scene.act {
        case .title(let of): draft.title = "new"; span = of
        case .move: draft.calendarMove = .only
        case .turn(let of):
            let day = DayKey(one.start)
            draft.allDay = !one.allDay
            draft.start = day.startOfDay().addingTimeInterval(draft.allDay ? 0 : 36_000)
            draft.end = draft.allDay ? day.adding(days: 1).startOfDay() : draft.start.addingTimeInterval(3_600)
            span = of
        }
        if draft.calendarMove == .keep { try service.update(eventId: one.id, with: draft, span: span) } else { try service.updateMoving(eventId: one.id, with: draft, span: span) }
    }

    /// EventKit's; what the same store reads before the commit.
    func plain(_ scene: Scene, to calendar: String) throws -> [One] {
        let opened = events(store)[scene.open]
        var span = EKSpan.futureEvents
        switch scene.act {
        case .title(let of): opened.title = "new"; span = of.ekSpan
        case .move: opened.calendar = store.calendar(withIdentifier: calendar)
        case .turn(let of): set(opened, allDay: !scene.allDay, day: DayKey(opened.startDate)); span = of.ekSpan
        }
        try store.save(opened, span: span, commit: false)
        let look = read(store)
        try store.commit()
        store.reset()
        return look
    }

    func run(_ scene: Scene) throws -> (app: String, plain: String, look: String) {
        let times: Int
        if case .move(let n) = scene.act { times = n } else { times = 1 }
        try make(scene)
        let before = read(second), want = asked(scene, before)
        var one = "ok", last = before
        do {
            for n in 1...times { last = read(second); try app(scene, to: ids[n % 2]) }
        } catch { one = "refused" + (read(second) == last ? "" : " but WRONG") }
        if one == "ok" { one = judge(read(second), times % 2 == 1 ? want : before, scene) }
        try make(scene)
        var look: [One] = []
        for n in 1...times { look = try plain(scene, to: ids[n % 2]) }
        let after = read(second)
        return (one, judge(after, times % 2 == 1 ? want : before, scene), look == after ? "same" : "differs")
    }

    /// A save that is taken back (`reset`) is not written by the next commit: the refusal and plan S stand on it.
    func takenBack() throws -> Bool {
        try make(Scene(allDay: true, act: .title(.futureEvents)))
        let before = read(second), opened = events(store)[2]
        set(opened, allDay: false, day: DayKey(opened.startDate))
        try store.save(opened, span: .futureEvents, commit: false)
        store.reset()
        let other = EKEvent(eventStore: store)
        (other.title, other.calendar) = ("other", calendars(store)[0])
        set(other, allDay: true, day: first.adding(days: -7))
        try store.save(other, span: .thisEvent, commit: true)
        return read(second).filter { $0.title != "other" } == before
    }

    func main() -> Int32 {
        guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else { say("NOACCESS"); return 3 }
        do { try newCalendars() } catch { say("NOCALENDAR \(error)"); return 3 }
        defer { store.reset(); for calendar in calendars(store) { try? store.removeCalendar(calendar, commit: true) } }
        let zone = device.timeZone.identifier
        var counts: [String: Int] = [:]
        for scene in Scene.all {
            do {
                let (app, plain, look) = try run(scene)
                for key in ["app " + app.split(separator: " ")[0], "plain " + plain.split(separator: " ")[0], "look " + look] { counts[key, default: 0] += 1 }
                say("EV \(zone) | \(scene.name) | app \(app) | plain \(plain) | look \(look)")
            } catch { counts["error", default: 0] += 1; say("EV \(zone) | \(scene.name) | ERROR \((error as NSError).domain) \((error as NSError).code)") }
        }
        say("EV \(zone) | a save taken back is not written by the next one: \((try? takenBack()).map { $0 ? "ok" : "WRONG" } ?? "ERROR")")
        say("SUM \(zone) \(Scene.all.count) scenes: " + counts.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: ", "))
        return 0
    }
}

// An app built with the SDK of iOS 27 needs a scene to start.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        window = (scene as? UIWindowScene).map { UIWindow(windowScene: $0) }
        window?.rootViewController = UIViewController()
        window?.makeKeyAndVisible()
        // Two lines, with the type written: Xcode 26.6, which builds this at GitHub, finds no type for a closure that only calls exit.
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { _ in
            let code: Int32 = MainActor.assumeIsolated { Probe().main() }
            exit(code)
        }
    }
}

final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
