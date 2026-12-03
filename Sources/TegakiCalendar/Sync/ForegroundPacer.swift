import Foundation
import UIKit

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.2, §3.3; 0j-7 … 0j-10, 0j-12, 0j-26, 0j-28, 0j-29, 0j-31, 0j-46): while the app is in
/// the foreground, the light fetches 1.4.4 did not make. Until 1.4.4 an open device never went to iCloud by itself: only a
/// silent push (not always delivered), a return to the foreground and 「今すぐ同期」 brought another device's ink.
///
/// - The periodic fetch: one `syncNow()` (a zone-changes fetch, one request when nothing is to be sent) every 30 s, 60 s on
///   an expensive network, when every gate is open: 1 the app is active (between `didBecomeActive` and `willResignActive`),
///   2 `.synced` (nothing to send, no wait of the server), 3 the last sync (`lastSyncAt`, moved by every pull and push) at
///   least the interval − 2 s ago, 4 the network reachable (or not known yet), 5 neither Low Power Mode, Low Data Mode nor
///   `thermalState` `.serious` or above, 6 `engineLive` (no clock at all otherwise), 7 no server wait (`serverWait`), 8 not
///   on a Mac (no periodic clock there, 0j-29). The next wake is max(now + 1 s, `lastSyncAt` + interval), never later
///   than now + interval (now + interval without one); a tick whose gates are shut, and a round trip of its own that
///   left `lastSyncAt` where it was, sleep one interval. So from the end of one of its round trips to the start of the
///   next is about one interval, never two (a fixed beat with gate 3 compared without slack skips every other beat).
///   No backoff of its own (第 3 版): failures shut gate 2 and the engine retries; a failure that keeps `.synced` (the
///   account check `.temporarilyUnavailable`) is asked once an interval (P15).
/// - The follow-ups (0j-9, 0j-26): `syncNow()` 5 s and 15 s after `didBecomeActive` (the screen's own round trip at 0 s
///   moves `lastSyncAt`, so gate 3 would stop them; they use gates 1, 2, 4, 6, 7 and skip a follow-up within 3 s of the
///   last sync). Gate 2 is `statusAllowsRound`, the one function both ask.
/// - The network's return (0j-10): `NetworkWatch` reports, this waits 2 s and, still reachable, active, `.offline` and no
///   server wait, calls `syncNow()`; once more 5 s later when still `.offline` (two at most for one return). The first
///   report is only recorded. A success resets the engine's backoff (`finishRoundTrip`).
/// - The header (0j-12): during a round trip this started, `.syncing` with nothing dirty shows as `.synced` (「保存済み」),
///   so a fetch every 30 s does not look like endless syncing. Nothing else is smoothed.
///
/// Its own clock and sleep (the tests hand a `TickerStandIn`), never the engine's sleep or pause (`TestSleeper.advance()`
/// wakes every engine sleep). Its work is counted like the engine's (a sleeping task is not), and `settle()` waits for it.
@MainActor
final class ForegroundPacer {
    /// The app's: `engineLive` is `SyncEngine.usesCloudKit`; the AppDelegate calls `start()` only then.
    static let shared = ForegroundPacer(sync: SyncEngine.shared, engineLive: SyncEngine.usesCloudKit, network: NetworkWatch(),
                                        power: .live, clock: Date.init,
                                        sleep: { try? await Task.sleep(for: .seconds($0)) })

    struct Timing {
        // MUTATION MP2: the periodic interval is 5 s (Wi-Fi and cellular)
        var wifi: TimeInterval = 5
        var cellular: TimeInterval = 5
        /// Gate 3's slack (the ticks' drift and `lastSyncAt`'s rounding to ms).
        var slack: TimeInterval = 2
        var followUps: [TimeInterval] = [5, 15]
        /// A follow-up within this of the last sync is skipped.
        var followUpSpacing: TimeInterval = 3
        /// The wait after the network came back (Wi-Fi joining flickers).
        var networkSettle: TimeInterval = 2
        /// The second try after the network came back, when still `.offline`.
        var networkRetry: TimeInterval = 5
        /// Not used by default (§8.5): after this long without anything to send, the periodic interval is `idleInterval`.
        var idleAfter: TimeInterval?
        var idleInterval: TimeInterval = 120
    }

    private let sync: SyncEngine
    private let engineLive: Bool
    private let network: any NetworkWatching
    private let power: PowerState
    private let clock: () -> Date
    private let sleep: @MainActor (TimeInterval) async -> Void
    private let timing: Timing
    private let isMac: Bool
    private let serverWait: () -> Date?
    private let stateBytes: () -> Int?

    private var started = false
    /// Gate 1.
    private var foreground = false
    /// Moved by every `becameActive()` / `resignedActive()`: a clock of an older one stops when it wakes.
    private var generation = 0
    /// Moved by every network change that counts: an older wait stops when it wakes.
    private var networkGeneration = 0
    /// The last network report (nil before the first).
    private var heardNetwork: NetworkState?
    private var pacerRounds = 0
    /// The last time something was to be sent (the idle stretch, off by default).
    private var lastBusyAt: Date?
    private var clocks: [Task<Void, Never>] = []
    private var observers: [NSObjectProtocol] = []
    private var activeJobs = 0
    private var idleWaiters: [CheckedContinuation<Void, Never>] = []

    /// `engineLive` as `LeaveSender`'s (0j-46): false makes no clock, no follow-up and no network receiver. `sleep` is
    /// @MainActor, as the engine's: a sleep that returns goes on without leaving the main actor, so a `TickerStandIn` sees
    /// the woken task counted again before it returns.
    init(sync: SyncEngine, engineLive: Bool, network: any NetworkWatching, power: PowerState, clock: @escaping () -> Date,
         sleep: @escaping @MainActor (TimeInterval) async -> Void, timing: Timing = Timing(),
         isMac: Bool = ProcessInfo.processInfo.isiOSAppOnMac, serverWait: @escaping () -> Date? = ServerWait.notBefore,
         stateBytes: @escaping () -> Int? = ForegroundPacer.liveStateBytes) {
        self.sync = sync
        self.engineLive = engineLive
        self.network = network
        self.power = power
        self.clock = clock
        self.sleep = sleep
        self.timing = timing
        self.isMac = isMac
        self.serverWait = serverWait
        self.stateBytes = stateBytes
    }

    /// Once (a second call does nothing; nothing at all without `engineLive`): `didBecomeActiveNotification` /
    /// `willResignActiveNotification` of `center` call `becameActive()` / `resignedActive()`, and the network watch starts.
    /// The tests (the repeated sync step too) hand their own `NotificationCenter()` and post to it.
    func start(center: NotificationCenter = .default) {
        guard engineLive, !started else { return }
        started = true
        observers.append(center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let pacer = self
            ForegroundPacer.onMain { pacer?.becameActive() }
        })
        observers.append(center.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: nil) { [weak self] _ in
            let pacer = self
            ForegroundPacer.onMain { pacer?.resignedActive() }
        })
        network.onChange = { [weak self] state in
            self?.networkChanged(state)
        }
        network.start()
        SyncTimeLog.trigger(.launch, note: "launch")
        noteStateSize()
    }

    /// The app became active: the periodic clock (not on a Mac) and the follow-ups at +5 s and +15 s.
    func becameActive() {
        // MUTATION MP6: the clock is made without a live engine too (screenshot mode)
        stopClocks()
        foreground = true
        // MUTATION MN6: the network watch's monitor started again in the foreground
        network.start()
        lastBusyAt = clock()
        let current = generation
        SyncTimeLog.trigger(.active, note: "active")
        noteStateSize()
        // MUTATION MA1: no follow-ups after becoming active
        // MUTATION MP10: the periodic clock is made on a Mac too
        clocks.append(spawn { await self.periodic(current) })
    }

    /// The app resigned active: the clock stops, the follow-ups not yet run are dropped.
    func resignedActive() {
        guard engineLive else { return }
        // MUTATION MP1: resigning active no longer stops the periodic clock (gate 1, part 1)
        foreground = false
        // MUTATION MN6: the network watch's monitor cancelled in the background
        network.stop()
    }

    /// True only during a round trip this started (periodic, follow-up, network): ☁'s tap (`ManualSync.tapAction`).
    var roundRunning: Bool {
        pacerRounds > 0
    }

    /// The ☁ (0j-12): `.synced`'s header for this pacer's round trip while it is `.syncing` with nothing dirty; otherwise the
    /// status's own (☁, a push, the return to the foreground; anything to send; `.offline`, `.error`, `.localOnly` …).
    func header(for snapshot: SyncSnapshot) -> HeaderSync {
        // MUTATION MH1: every round trip is smoothed (☁'s, a push's, the foreground's), not only the pacer's
        // MUTATION MH2: smoothed even with something to send
        // MUTATION MH3: .offline, .error and .localOnly are smoothed too (as .syncing; .pending and .accountMismatch are not)
        if snapshot.status != .synced, snapshot.status != .pending, snapshot.status != .accountMismatch {
            return SyncStatus.synced.header
        }
        return snapshot.status.header
    }

    /// Until the clock, the follow-ups and the network's round trips have ended their current round trip (a sleeping one
    /// does not count).
    func settle() async {
        while activeJobs > 0 {
            await withCheckedContinuation { continuation in
                idleWaiters.append(continuation)
            }
        }
    }

    // MARK: - Gates

    /// Gate 2 (§3.2): the one function the periodic clock and the follow-ups both ask.
    nonisolated static func statusAllowsRound(_ status: SyncStatus) -> Bool {
        // MUTATION MP3: gate 2 loosened to "not .localOnly, not .accountMismatch" (.error, .offline, .pending go round too)
        if case .localOnly = status { return false }
        return status != .accountMismatch
    }

    private var periodicInterval: TimeInterval {
        if let idleAfter = timing.idleAfter, let busy = lastBusyAt, clock().timeIntervalSince(busy) >= idleAfter {
            return timing.idleInterval
        }
        return network.current?.expensive == true ? timing.cellular : timing.wifi
    }

    private func serverWaiting(at now: Date) -> Bool {
        guard let until = serverWait() else { return false }
        return until > now
    }

    /// Gates 1–8 of the periodic fetch (6 and 8 also decide that no clock is made at all).
    private func periodicGatesOpen() -> Bool {
        // MUTATION MP1: the periodic gates no longer look at the foreground (gate 1, part 2)
        // MUTATION MP6: (the periodic gates no longer ask for a live engine)
        // MUTATION MP10: (the periodic gates no longer ask for not-a-Mac)
        let snapshot = sync.snapshot
        let now = clock()
        if snapshot.dirtyCount > 0 || snapshot.status != .synced {
            lastBusyAt = now
        }
        guard ForegroundPacer.statusAllowsRound(snapshot.status) else { return false }
        // MUTATION MP5: gate 3 (the last round trip, `lastSyncAt`) is not looked at
        // MUTATION MP9: (gate 3 compared without the slack: gate 3 is gone with MP5 above)
        if let state = network.current, !state.reachable || state.constrained {
            return false
        }
        // MUTATION MP7: the power gate (Low Power Mode, thermal state) is not looked at
        return !serverWaiting(at: now)
    }

    /// Gates 1, 2, 4, 6, 7 and the follow-ups' spacing (no gate 3, 0j-26; no power or Mac gate: two calls only).
    private func followUpGatesOpen() -> Bool {
        guard foreground, engineLive else { return false }
        let snapshot = sync.snapshot
        guard ForegroundPacer.statusAllowsRound(snapshot.status) else { return false }
        if let state = network.current, !state.reachable {
            return false
        }
        let now = clock()
        guard !serverWaiting(at: now) else { return false }
        // MUTATION MA2: the follow-ups get gate 3 (`lastSyncAt` older than the interval - slack) instead of the 3 s spacing
        if let last = snapshot.lastSyncAt, now.timeIntervalSince(last) < periodicInterval - timing.slack {
            return false
        }
        return true
    }

    /// The network's return: active, still reachable, `.offline` (nothing in `.synced`: the clock fetches; nothing in
    /// `.pending`, `.error`, `.localOnly`, `.accountMismatch`), no server wait.
    private func networkGatesOpen() -> Bool {
        guard foreground, engineLive, (network.current ?? heardNetwork)?.reachable == true else { return false }
        // MUTATION MN2: .synced also starts the return's round trip
        // MUTATION MN4: .pending (the server's retryLater) also starts the return's round trip
        // MUTATION MN5: .accountMismatch and .localOnly also start the return's round trip
        switch sync.snapshot.status { case .offline, .synced, .pending, .accountMismatch, .localOnly: break; default: return false }
        return !serverWaiting(at: clock())
    }

    // MARK: - The clocks

    private func periodic(_ current: Int) async {
        var delay = nextPeriodicDelay()
        while true {
            await pause(delay)
            guard current == generation else { return }
            if periodicGatesOpen() {
                // MUTATION MP11: after its own round trip it sleeps by the formula even when `lastSyncAt` did not move
                await round(.poll)
                guard current == generation else { return }
                // A round trip that left `lastSyncAt` where it was did not reach iCloud and may have left `.synced`
                // as it was (the account check answering `.temporarilyUnavailable` asks for the check again and
                // schedules the engine's retry, nothing more): gates 2 and 3 stay open, so the formula's 1 s floor
                // would ask every second (P15).
                delay = nextPeriodicDelay()
            } else {
                delay = periodicInterval
            }
        }
    }

    /// max(now + 1 s, `lastSyncAt` + interval) − now, never more than the interval (a `lastSyncAt` ahead of the clock,
    /// the device's clock set back, would park the clock until `lastSyncAt` + interval, P16); the interval without a
    /// `lastSyncAt`.
    private func nextPeriodicDelay() -> TimeInterval {
        let interval = periodicInterval
        // MUTATION MP9: a fixed beat (always the interval, whatever `lastSyncAt` says)
        // MUTATION MP12: (the next wake not held to now + the interval: no formula is left with MP9 above)
        return interval
    }

    private func followUps(_ current: Int) async {
        let start = clock()
        for offset in timing.followUps {
            await pause(max(0, start.addingTimeInterval(offset).timeIntervalSince(clock())))
            guard current == generation else { return }
            if followUpGatesOpen() {
                SyncTimeLog.note("follow +\(Int(offset.rounded()))")
                await round(.follow)
                guard current == generation else { return }
            } else {
                SyncTimeLog.note("follow skip")
            }
        }
    }

    private func networkChanged(_ state: NetworkState) {
        let previous = heardNetwork
        heardNetwork = state
        guard let previous else {
            SyncTimeLog.note("net now \(state.logWords)")
            // MUTATION MN1: the first report starts a round trip (at once, when the return's gates are open)
            if networkGatesOpen() { spawn { await self.round(.network) } }
            return
        }
        guard state.reachable else {
            if previous.reachable {
                networkGeneration += 1
                SyncTimeLog.note("net lost")
            }
            return
        }
        guard !previous.reachable || previous.expensive != state.expensive else { return }
        networkGeneration += 1
        let current = networkGeneration
        SyncTimeLog.note("net back \(state.logWords)")
        spawn { await self.networkBack(current) }
    }

    private func networkBack(_ current: Int) async {
        // MUTATION MN3: no 2 s wait (the ups and downs are not gathered: every up starts its round trip at once)
        guard current == networkGeneration, networkGatesOpen() else { return }
        await round(.network)
        guard current == networkGeneration, sync.snapshot.status == .offline else { return }
        await pause(timing.networkRetry)
        guard current == networkGeneration, networkGatesOpen() else { return }
        await round(.network)
    }

    private func round(_ trigger: SyncTimeLog.Trigger) async {
        pacerRounds += 1
        SyncTimeLog.setTrigger(trigger)
        await sync.syncNow()
        pacerRounds -= 1
    }

    private func stopClocks() {
        generation += 1
        for task in clocks {
            task.cancel()
        }
        clocks = []
    }

    // MARK: - The work count (as the engine's: a sleeping task is not counted)

    @discardableResult
    private func spawn(_ body: @escaping @MainActor () async -> Void) -> Task<Void, Never> {
        activeJobs += 1
        return Task { @MainActor in
            await body()
            self.endJob()
        }
    }

    private func pause(_ seconds: TimeInterval) async {
        endJob()
        // MUTATION MP4: the pacer ticks with the engine's sleep (read from the engine), not its own `sleep`
        await (Mirror(reflecting: sync).descendant("sleep") as! @MainActor (TimeInterval) async -> Void)(seconds)
        activeJobs += 1
    }

    private func endJob() {
        activeJobs -= 1
        guard activeJobs <= 0 else { return }
        activeJobs = 0
        let waiters = idleWaiters
        idleWaiters = []
        for waiter in waiters {
            waiter.resume()
        }
    }

    // MARK: - The time log

    /// `state 14KB`: the size of `state.json` (its cost grows with the pages), at launch and every return to the foreground.
    private func noteStateSize() {
        guard SyncTimeLog.isEnabled else { return }
        if let bytes = stateBytes() {
            SyncTimeLog.note("state \(max(1, (bytes + 512) / 1024))KB")
        } else {
            SyncTimeLog.note("state ?")
        }
    }

    /// The size of the app's `state.json` (only its attributes are read).
    nonisolated static func liveStateBytes() -> Int? {
        let path = SyncStateStore().fileURL.path
        return (try? FileManager.default.attributesOfItem(atPath: path)[.size] as? NSNumber)?.intValue
    }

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
