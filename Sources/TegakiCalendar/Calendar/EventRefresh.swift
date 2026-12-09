import EventKit
import Foundation

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.5, 0j-13): ☁ and 設定's 「今すぐ同期」 also ask iOS to fetch the calendars (Google's
/// included) before the events are read again. Until 1.4.4 nothing asked: the events came when iOS fetched by itself
/// (設定 › カレンダー › アカウント › データの取得方法) and `EventStoreModel` read the device's copy on `.EKEventStoreChanged`
/// and on every return to the foreground. iOS fetches only when it deems it necessary and tells nothing back
/// (`EKEventStore.refreshSourcesIfNecessary()`, "this sync only occurs if deemed necessary"), so the reload right after
/// may still read the old copy; what iOS brings later comes as `.EKEventStoreChanged`, which the model's 1 s debounce
/// reads as before. `EventStoreModel.swift` and `EventKitService.swift` are not changed (r15 changes them): this file only
/// adds an extension.
///
/// The time log (TestFlight builds only, `SyncTimeLog`): `events refresh` when iOS was asked, then `events changed +3.2s`
/// for the first `.EKEventStoreChanged` after it, so the check list's row 10 can tell "iOS did not fetch" from "it came
/// late". One watcher at a time (a new refresh replaces it), gone after `EventRefresh.watchLimit` (60 s): a watcher left
/// over would write `+3600s` for some unrelated change later, and every ☁ would add one (第 3 版). Only while the time log is
/// on (`SyncTimeLog.isEnabled`, the D1 review): an App Store build writes nothing from the watcher, so it makes no observer and
/// no 60 s task at all (iOS is still asked and the events still read again).
@MainActor
enum EventRefresh {
    /// How long the watcher waits for the first `.EKEventStoreChanged` after a refresh.
    static let watchLimit: TimeInterval = 60

    /// The app's one watcher (static: every refresh replaces the one before).
    static let watch = ChangeWatch()

    /// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.1, §3.2): what the next `run` was asked by (`EventFetchPacer.tapped` sets `.tap`,
    /// `manual` `.now`); used up by that `run`, gate or not. nil writes 1.4.5's `events refresh` (E2).
    static var nextTrigger: EventFetchTrigger?

    /// The pure part (E1, E2): only with the permission to read and outside screenshot mode, `refresh` (iOS asked to fetch)
    /// and then `reload` (the device's copy read again); `events refresh` written and `watch` started before `refresh`, so a
    /// change iOS reports at once is heard too (`watch.start()` makes nothing while the time log is off). False when it asked
    /// nothing.
    @discardableResult
    static func run(canRead: Bool, screenshot: Bool, refresh: () -> Void, reload: () -> Void, watch: ChangeWatch) -> Bool {
        let trigger = nextTrigger
        nextTrigger = nil
        guard canRead, !screenshot else { return false }
        SyncTimeLog.note("events refresh" + (trigger.map { " \($0.rawValue)" } ?? ""))
        watch.start()
        refresh()
        reload()
        return true
    }

    /// The watcher of the first `.EKEventStoreChanged` after a refresh (E4): one observer at a time, removed when it heard
    /// one, when `start()` replaces it, or `watchLimit` seconds after its start; a change heard later than that writes
    /// nothing. Nothing at all while `enabled()` is false (the time log off: the App Store build). Its clock, sleep,
    /// notification centre, log and `enabled` are handed in (the tests hand stand-ins; E4's centre counts the observers).
    @MainActor
    final class ChangeWatch {
        private let center: NotificationCenter
        private let clock: () -> Date
        private let sleep: @MainActor (TimeInterval) async -> Void
        private let note: (String) -> Void
        private let enabled: () -> Bool
        private var observer: NSObjectProtocol?
        private var since: Date?
        private var generation = 0
        private var timer: Task<Void, Never>?

        init(center: NotificationCenter = .default, clock: @escaping () -> Date = Date.init,
             sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
             note: @escaping (String) -> Void = { SyncTimeLog.note($0) },
             enabled: @escaping () -> Bool = { SyncTimeLog.isEnabled }) {
            self.center = center
            self.clock = clock
            self.sleep = sleep
            self.note = note
            self.enabled = enabled
        }

        /// True while an observer waits.
        var isWatching: Bool {
            observer != nil
        }

        /// A new watch (the one before removed first): from now, for `watchLimit` seconds. While `enabled()` is false only the
        /// one before is removed: no observer and no timer (nothing would be written).
        func start() {
            stop()
            guard enabled() else { return }
            generation += 1
            let mine = generation
            since = clock()
            observer = center.addObserver(forName: .EKEventStoreChanged, object: nil, queue: nil) { [weak self] _ in
                let watch = self
                ChangeWatch.onMain { watch?.heard(mine) }
            }
            let limit = EventRefresh.watchLimit
            let sleep = self.sleep
            timer = Task { @MainActor [weak self] in
                await sleep(limit)
                self?.expired(mine)
            }
        }

        /// The observer and the timer gone.
        func stop() {
            if let observer {
                center.removeObserver(observer)
            }
            observer = nil
            since = nil
            timer?.cancel()
            timer = nil
        }

        /// Until the timer of the watch now has ended (the tests call it after their sleep stand-in woke it).
        func settle() async {
            await timer?.value
        }

        private func heard(_ watch: Int) {
            guard watch == generation, observer != nil, let since else { return }
            let elapsed = clock().timeIntervalSince(since)
            stop()
            guard elapsed <= EventRefresh.watchLimit else { return }
            note("events changed +\(SyncTimeLog.seconds(max(0, elapsed)))")
        }

        private func expired(_ watch: Int) {
            guard watch == generation, observer != nil else { return }
            if let observer {
                center.removeObserver(observer)
            }
            observer = nil
            since = nil
            timer = nil
            note("events quiet 60s") // 1.5.1 (§3.5 6): 60 s and no change heard after the refresh
        }

        /// `.EKEventStoreChanged` may come on any thread: on the main actor at once when it is the main thread.
        nonisolated private static func onMain(_ job: @escaping @MainActor @Sendable () -> Void) {
            if Thread.isMainThread {
                MainActor.assumeIsolated(job)
            } else {
                DispatchQueue.main.async {
                    MainActor.assumeIsolated(job)
                }
            }
        }
    }
}

extension EventStoreModel {
    /// 1.4.5 (0j-13): ☁ and 「今すぐ同期」 (`ManualSync.run`'s `events`): with the permission to read (`status.canRead`) and
    /// outside screenshot mode only, iOS is asked to fetch the calendars (`refreshSourcesIfNecessary()` on the service's
    /// store), then the events of the page are read again (`reload()`), with the time log's `events refresh` and the
    /// watcher of the first change after it. The automatic asks are `EventFetchPacer`'s (1.5.1, docs/R1_5_1_CONTRACT.md
    /// §3.3: they never read again). 1.5.1 (§3.1): first the tag of the reload for the time log's `events load refresh`.
    func refreshFromSources() {
        EventFetchLog.shared.expectLoad(.refresh)
        let store = service.store
        EventRefresh.run(canRead: status.canRead, screenshot: ScreenshotMode.isActive,
                         refresh: { store.refreshSourcesIfNecessary() }, reload: { reload() }, watch: EventRefresh.watch)
    }
}
