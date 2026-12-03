import Foundation

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.4): what a tap on the header's ☁ does (`ManualSync.tapAction`).
enum SyncTapAction: Equatable {
    /// One round trip now (`ManualSync.run`), then a toast.
    case syncNow
    /// 設定, as before 1.4.5: there is nothing to sync with (`.localOnly`, `.accountMismatch`), and the reason and the answer
    /// are there.
    case openSettings
    /// Nothing: a sync started by ☁ or 「今すぐ同期」 is running, or a `.syncing` that is not the pacer's (a push, the return to
    /// the foreground). A second tap never opens 設定.
    case ignore
    /// The server said wait: only `waitingToast()`, no round trip (0j-28).
    case showStatus
}

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.4, §3.5; 0j-11, 0j-13, 0j-14, 0j-28, 0j-47): ☁ and 設定's 「今すぐ同期」. Until 1.4.4 the ☁
/// opened 設定 and 「今すぐ同期」 only asked the engine for a round trip; now both go one way, `run`: every page on the screen
/// saved (without the screen's 1.5 s wait), the calendars asked to fetch (`EventStoreModel.refreshFromSources()`), then
/// `SyncEngine.syncNow()` (the pull first, then the push, so the ink just saved goes in the same round trip).
///
/// - The server's wait (`ServerWait`) is ☁'s gate only (`tapAction`): 「今すぐ同期」 is a trigger 1.4.4 had, and its sync part
///   stays 1.4.4's (0j-47: `run` never reads `ServerWait`; `syncNow()` drops the engine's retry, as in 1.4.4).
/// - The texts are the app's (no new key, 0j-14): 「同期済み」 (`sync.status.synced`) only when the round trip reached iCloud,
///   else the status's 設定 text (「同期中…」 for `.pending` and `.syncing`).
/// - Nothing here talks to `CloudDatabase`, writes the engine's `state` or uses its sleep; the round trip is the engine's and
///   counted there (`waitUntilIdle` waits for it).
enum ManualSync {
    /// How long ☁ and 「今すぐ同期」 wait for the round trip (the round trip goes on after it; the ☁'s symbol tells).
    static let limit: TimeInterval = 20

    /// ☁'s tap (0j-11, 0j-28), in this order: `.localOnly`, `.accountMismatch` → 設定; the server's wait → `showStatus` (only
    /// 「同期中…」, even while the status is `.synced`: `ServerWait` can be ahead of the status, §3.2); a sync of ☁ or
    /// 「今すぐ同期」 running, or a `.syncing` that is not the pacer's → nothing; anything else (the pacer's round trip, whose
    /// `.syncing` the header shows as 「保存済み」, included) → sync now.
    static func tapAction(status: SyncStatus, running: Bool, pacerRound: Bool, serverWaiting: Bool) -> SyncTapAction {
        // MUTATION MC1: always 設定 (1.4.4's ☁)
        return .openSettings
        switch status {
        case .localOnly, .accountMismatch:
            return .openSettings
        case .synced, .pending, .syncing, .offline, .error:
            break
        }
        // MUTATION MC5: no gate of the server's wait (☁ syncs during it too)
        if running {
            return .ignore
        }
        // MUTATION MC6: the pacer's round trip's .syncing is ignored too (☁ does nothing during it)
        if status == .syncing {
            return .ignore
        }
        return .syncNow
    }

    /// `showStatus`'s toast: always 「同期中…」, whatever the status (第 3 版): `ServerWait` is written by every operation's
    /// `.retryLater` (a page fetch or `ensureZone` the engine drops silently too, SyncEngine.swift:862, :1321-1322, :681-700),
    /// so the status may still say `.synced` while nothing was synced.
    static func waitingToast() -> (text: String, isError: Bool) {
        // MUTATION MC8: the status's own text (status.settingsText, 「同期済み」 for .synced): the screen's engine's status
        let status = MainActor.assumeIsolated { SyncEngine.shared.snapshot.status }
        return (status.settingsText, status.isError)
    }

    /// The end of a manual sync: the status after the round trip, and whether it reached iCloud.
    struct Outcome: Equatable {
        var status: SyncStatus
        /// `lastSyncAt` moved on during the round trip (the end of a pull or a push moves it, SyncEngine.swift:752, :898); a
        /// round trip that stopped before iCloud (the check's `.temporarilyUnavailable` at :626-629, an epoch at :476, :480,
        /// :504 → :517) leaves it, and the status, as they were. True without `engineLive` (screenshot mode: the inert engine
        /// shows 「同期済み」).
        var reached: Bool
    }

    /// The manual syncs (☁ and 「今すぐ同期」) running now: `tapAction`'s `running`.
    @MainActor private(set) static var runs = 0

    @MainActor static var isRunning: Bool {
        runs > 0
    }

    /// ☁ and 「今すぐ同期」 (§3.4, §3.5): `save()` (the screen's `saveNow()`) → `events()` (the calendars,
    /// `refreshFromSources`) → `await sync.syncNow()`, and the status after it with `reached`. nil once `limit` seconds have
    /// passed (the round trip goes on, counted by the engine). The race is `SyncEngine.handleRemoteNotification`'s: one
    /// continuation, a task awaiting `syncNow()` and a task sleeping `limit`, and only the first to end resumes it; the sleep
    /// is cancelled when the round trip wins. No task group: `syncNow()` does not answer cancellation, so a group would wait
    /// for it and the limit would never work. No gate of the server's wait here (0j-47). `sleep`: `Task.sleep` in the app,
    /// a stand-in in the tests (C4 never waits 20 real seconds).
    @MainActor
    static func run(save: () -> Void, events: () -> Void, sync: SyncEngine, engineLive: Bool, limit: TimeInterval,
                    sleep: @escaping @MainActor (TimeInterval) async -> Void) async -> Outcome? {
        // MUTATION MC7: a gate of the server's wait in run (0j-47 undone): no save, no syncNow while ServerWait is ahead
        if ServerWait.notBefore() != nil { return Outcome(status: sync.snapshot.status, reached: false) }
        runs += 1
        defer { runs -= 1 }
        let before = sync.snapshot.lastSyncAt
        // MUTATION MC3: syncNow without saving (save() is not called)
        // MUTATION MC2: the calendars are not asked again (events() is not called)
        SyncTimeLog.setTrigger(.tap)
        let inTime = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            let race = Race(continuation)
            Task { @MainActor in
                await sync.syncNow()
                race.finish(inTime: true)
            }
            race.sleeper = Task { @MainActor in
                await sleep(limit)
                race.finish(inTime: false)
            }
        }
        guard inTime else { return nil }
        let snapshot = sync.snapshot
        return Outcome(status: snapshot.status, reached: !engineLive || moved(from: before, to: snapshot.lastSyncAt))
    }

    /// The toast after `run` (no new key, 0j-14): `.synced` that reached iCloud → 「同期済み」; `.synced` that did not → 「同期中…」
    /// (a next round trip or a retry is queued, 第 4 版); `.pending`, `.syncing`, `.offline`, `.error` → the status's 設定 text
    /// (「同期中…」 for `.pending` and `.syncing` — a `.syncing` comes when `pushAgain`'s push is already running, :510-514 —
    /// and red for `.error`); nil (past the limit), `.localOnly` and `.accountMismatch` → none.
    static func toast(after outcome: Outcome?) -> (text: String, isError: Bool)? {
        guard let outcome else { return nil }
        switch outcome.status {
        case .localOnly, .accountMismatch:
            return nil
        case .synced:
            // MUTATION MC9: 「同期済み」 for every .synced (reached not read)
            return (L.text("sync.status.synced"), false)
        // MUTATION MC4: .pending says 「同期済み」
        case .pending: return (L.text("sync.status.synced"), false)
        case .syncing, .offline, .error:
            return (outcome.status.settingsText, outcome.status.isError)
        }
    }

    /// Whether `lastSyncAt` moved on (a first one counts).
    static func moved(from before: Date?, to after: Date?) -> Bool {
        guard let after else { return false }
        guard let before else { return true }
        return after > before
    }

    /// The race of `run`: the first of the round trip and the limit resumes, once.
    @MainActor
    private final class Race {
        private var continuation: CheckedContinuation<Bool, Never>?
        var sleeper: Task<Void, Never>?

        init(_ continuation: CheckedContinuation<Bool, Never>) {
            self.continuation = continuation
        }

        func finish(inTime: Bool) {
            guard let continuation else { return }
            self.continuation = nil
            continuation.resume(returning: inTime)
            if inTime {
                sleeper?.cancel()
            }
            sleeper = nil
        }
    }
}
