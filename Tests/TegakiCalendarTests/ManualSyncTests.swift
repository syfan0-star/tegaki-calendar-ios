import InkModel
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.4, §3.5, §5.4 ManualSyncTests; 0j-11, 0j-13, 0j-14, 0j-28, 0j-31, 0j-47, 0j-48): ☁'s tap
/// and the one way of ☁ and 設定's 「今すぐ同期」 (`ManualSync.run`), over a live `SyncEngine` and the fake iCloud (`EngineRig`).
/// Tests 138–147 (C1–C10). `run` is awaited before `waitUntilIdle()` (0j-31); the clock moves before every `run` (`lastSyncAt`
/// is `clock()` in ms, and `reached` compares it with the one before); the limit's sleep is a `ParkedSleepStandIn` (C4 never
/// waits 20 real seconds). Only C9 writes `ServerWait` (0j-48), so the class resets it in `setUp` and `tearDown`. `engineLive`
/// is said at every `run` (§5, 0j-46): true, except C5's screenshot-mode engine.
@MainActor
final class ManualSyncTests: XCTestCase {
    private var rig: EngineRig!
    private var limitSleep: ParkedSleepStandIn!

    private let month = "m1-2026-10"

    override func setUp() async throws {
        ServerWait.resetForTests()
        rig = try EngineRig("ManualSyncTests")
        limitSleep = ParkedSleepStandIn()
    }

    override func tearDown() async throws {
        ServerWait.resetForTests()
        limitSleep?.wakeAll()
        limitSleep = nil
        rig?.tearDown()
        rig = nil
    }

    private var synced: String { L.text("sync.status.synced") }
    private var syncing: String { L.text("sync.status.syncing") }

    /// `ManualSync.run` over the rig's engine, as the screen calls it (`ManualSync.limit`), with the limit's stand-in.
    /// `engineLive` has no default: every caller says it (§5, 0j-46).
    private func run(save: () -> Void = {}, events: () -> Void = {}, engine: SyncEngine? = nil,
                     engineLive: Bool) async -> ManualSync.Outcome? {
        let sleeps = limitSleep!
        return await ManualSync.run(save: save, events: events, sync: engine ?? rig.engine, engineLive: engineLive,
                                    limit: ManualSync.limit, sleep: { await sleeps.sleep($0) })
    }

    /// The screen's save of the month page (a method: a closure with `try` in an assertion would be inferred as throwing).
    private func saveMonth(_ ids: [String]) {
        XCTAssertNoThrow(try rig.engine.save(rig.page(month, ids)))
    }

    /// ☁'s tap as the screen's `syncTapped()` runs it (SyncWiringTests W1 reads its four branches): `tapAction` with the
    /// screen's inputs (no pacer round trip here; the server's wait handed in, since only C9 writes `ServerWait`), then
    /// `.syncNow` → `run` (awaited where the screen starts a `Task`) and its toast, `.showStatus` → `waitingToast()` only,
    /// `.openSettings` and `.ignore` → no toast. The engine's counted work is waited for before it returns.
    private func tap(serverWaiting: Bool) async -> (action: SyncTapAction, toast: String?) {
        let action = ManualSync.tapAction(status: rig.status, running: ManualSync.isRunning, pacerRound: false,
                                          serverWaiting: serverWaiting)
        var toast: String?
        switch action {
        case .openSettings, .ignore:
            break
        case .showStatus:
            toast = ManualSync.waitingToast().text
        case .syncNow:
            toast = ManualSync.toast(after: await run(engineLive: true))?.text
        }
        await rig.engine.waitUntilIdle()
        return (action, toast)
    }

    /// The 120 s wait of the server (`retryLater(after: 120)` on the debounced push): `.pending`, the engine's retry asleep
    /// for 120 s, the page still dirty.
    private func serverSaidWait() async throws {
        await rig.startSynced()
        rig.db.failNext[.save] = .retryLater(after: 120)
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        XCTAssertEqual(rig.status, .pending)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
        XCTAssertEqual(rig.engine.state.dirty, [month])
    }

    // MARK: - ☁'s tap

    /// 138 (C1): `tapAction` over every status × a manual sync running or not × the pacer's round trip or not × the server's
    /// wait or not: `.localOnly` / `.accountMismatch` → 設定; the server's wait → `.showStatus` (on `.synced` and `.pending`
    /// too); running, or a `.syncing` that is not the pacer's → nothing; the pacer's `.syncing` and everything else → sync now.
    func testTapActionTable() {
        let statuses: [SyncStatus] = [.synced, .pending, .syncing, .offline, .error(.quota), .error(.permission),
                                      .error(.server("x")), .localOnly(.noAccount), .localOnly(.restricted),
                                      .localOnly(.unknown), .localOnly(.notAuthenticated), .accountMismatch]
        for status in statuses {
            for running in [false, true] {
                for pacerRound in [false, true] {
                    for serverWaiting in [false, true] {
                        let expected: SyncTapAction
                        switch status {
                        case .localOnly, .accountMismatch:
                            expected = .openSettings
                        default:
                            if serverWaiting {
                                expected = .showStatus
                            } else if running || (status == .syncing && !pacerRound) {
                                expected = .ignore
                            } else {
                                expected = .syncNow
                            }
                        }
                        XCTAssertEqual(ManualSync.tapAction(status: status, running: running, pacerRound: pacerRound,
                                                            serverWaiting: serverWaiting), expected,
                                       "\(status) running=\(running) pacer=\(pacerRound) wait=\(serverWaiting)")
                    }
                }
            }
        }
        // The rows the contract names.
        XCTAssertEqual(ManualSync.tapAction(status: .synced, running: false, pacerRound: false, serverWaiting: false), .syncNow)
        XCTAssertEqual(ManualSync.tapAction(status: .syncing, running: false, pacerRound: true, serverWaiting: false), .syncNow,
                       "the pacer's round trip (shown as 「保存済み」) syncs")
        XCTAssertEqual(ManualSync.tapAction(status: .syncing, running: false, pacerRound: false, serverWaiting: false), .ignore,
                       "a push or the foreground's round trip: nothing, never 設定")
        XCTAssertEqual(ManualSync.tapAction(status: .synced, running: true, pacerRound: false, serverWaiting: false), .ignore)
        XCTAssertEqual(ManualSync.tapAction(status: .synced, running: false, pacerRound: false, serverWaiting: true), .showStatus)
        XCTAssertEqual(ManualSync.tapAction(status: .pending, running: false, pacerRound: false, serverWaiting: true), .showStatus)
        XCTAssertEqual(ManualSync.tapAction(status: .pending, running: false, pacerRound: false, serverWaiting: false), .syncNow)
        XCTAssertEqual(ManualSync.tapAction(status: .offline, running: false, pacerRound: false, serverWaiting: false), .syncNow)
        XCTAssertEqual(ManualSync.tapAction(status: .error(.quota), running: false, pacerRound: false, serverWaiting: false), .syncNow)
        XCTAssertEqual(ManualSync.tapAction(status: .localOnly(.noAccount), running: false, pacerRound: false, serverWaiting: true),
                       .openSettings)
        XCTAssertEqual(ManualSync.tapAction(status: .accountMismatch, running: true, pacerRound: true, serverWaiting: true),
                       .openSettings)
    }

    // MARK: - The one way (☁ and 「今すぐ同期」)

    /// 139 (C2): `run` saves, then asks the calendars, then syncs: nothing is sent before the calendars are asked, and the
    /// page saved goes in the same round trip's `save` (the pull first, then the push). The debounce the save started is
    /// dropped by `syncNow()` and sends nothing later.
    func testRunSavesThenAsksTheCalendarsThenSyncs() async throws {
        await rig.startSynced()
        rig.now += 1
        let mark = rig.db.calls.count
        var order: [String] = []
        let outcome = await run(save: {
            order.append("save")
            XCTAssertEqual(rig.db.calls.count, mark)
            saveMonth(["a"])
        }, events: {
            order.append("events")
            XCTAssertEqual(rig.engine.state.dirty, [month], "the page saved before the calendars")
            XCTAssertEqual(rig.db.calls.count, mark, "the round trip after the calendars")
        }, engineLive: true)
        order.append("synced")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(order, ["save", "events", "synced"])
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .save])
        XCTAssertEqual(try rig.storedIds(month), ["a"])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(outcome, ManualSync.Outcome(status: .synced, reached: true))
        XCTAssertEqual(rig.sleeper.recorded, [1.5], "the save's debounce")
        let calls = rig.db.calls.count
        await rig.sleeper.advance() // the debounce `syncNow()` dropped
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, calls)
        XCTAssertEqual(limitSleep.recorded, [ManualSync.limit])
        XCTAssertEqual(ManualSync.limit, 20)
    }

    /// 140 (C3): the toast after `run`: 「同期済み」 only for `.synced` that reached iCloud; `.synced` that did not, `.pending` and
    /// `.syncing` say 「同期中…」 (the status's 設定 text); the failures their 設定 text (`.error` red); nothing after the limit
    /// (nil), for `.localOnly` and for `.accountMismatch`. The app's own texts (no new key, 0j-14).
    func testToastAfterTheRound() {
        XCTAssertEqual(synced, "同期済み")
        XCTAssertEqual(syncing, "同期中…")
        func toast(_ status: SyncStatus, _ reached: Bool) -> (text: String, isError: Bool)? {
            ManualSync.toast(after: ManualSync.Outcome(status: status, reached: reached))
        }
        XCTAssertEqual(toast(.synced, true)?.text, synced)
        XCTAssertEqual(toast(.synced, true)?.isError, false)
        XCTAssertEqual(toast(.synced, false)?.text, syncing, "a round trip that did not reach iCloud (第 4 版)")
        XCTAssertEqual(toast(.synced, false)?.isError, false)
        for reached in [false, true] {
            XCTAssertEqual(toast(.pending, reached)?.text, syncing, "still something to send: never 「同期済み」")
            XCTAssertEqual(toast(.pending, reached)?.isError, false)
            XCTAssertEqual(toast(.syncing, reached)?.text, syncing)
            XCTAssertEqual(toast(.offline, reached)?.text, SyncStatus.offline.settingsText)
            XCTAssertEqual(toast(.offline, reached)?.isError, false)
            for error in [SyncStatus.error(.quota), .error(.permission), .error(.server("x"))] {
                XCTAssertEqual(toast(error, reached)?.text, error.settingsText)
                XCTAssertEqual(toast(error, reached)?.isError, true, "\(error) is red")
            }
            for quiet in [SyncStatus.localOnly(.noAccount), .localOnly(.restricted), .localOnly(.unknown),
                          .localOnly(.notAuthenticated), .accountMismatch] {
                XCTAssertNil(toast(quiet, reached), "\(quiet)")
            }
        }
        XCTAssertNil(ManualSync.toast(after: nil), "past the limit")
        let every: [SyncStatus] = [.synced, .pending, .syncing, .offline, .error(.quota), .localOnly(.noAccount), .accountMismatch]
        for status in every {
            for reached in [false, true] where toast(status, reached)?.text == synced {
                XCTAssertEqual(status, .synced)
                XCTAssertTrue(reached)
            }
        }
    }

    /// 141 (C4): past the limit `run` stops waiting and gives nil (the round trip paused in the fake's pull); after
    /// `resume` the round trip ends anyway and the engine is `.synced`.
    func testRunStopsWaitingAtTheLimit() async throws {
        await rig.startSynced()
        rig.now += 1
        rig.db.pause(.fetchChanges)
        let mark = rig.db.calls.count
        let engine: SyncEngine = rig.engine
        let sleeps: ParkedSleepStandIn = limitSleep
        let running = Task { @MainActor in
            await ManualSync.run(save: {}, events: {}, sync: engine, engineLive: true, limit: ManualSync.limit,
                                 sleep: { await sleeps.sleep($0) })
        }
        await rig.waitUntil { rig.db.calls.count > mark && sleeps.waiting == 1 }
        XCTAssertEqual(sleeps.recorded, [20])
        XCTAssertTrue(ManualSync.isRunning)
        sleeps.wakeAll()
        let outcome = await running.value
        XCTAssertNil(outcome)
        XCTAssertNil(ManualSync.toast(after: outcome))
        XCTAssertFalse(ManualSync.isRunning)
        rig.db.resume()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .synced)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
    }

    /// 142 (C5): the engine that does not run (screenshot mode's, `engineLive: false`): no request, `.synced`, `reached`, and
    /// so 「同期済み」 (what the UI test sees). The page is still saved and the calendars asked.
    func testInertEngineSaysSynced() async throws {
        let inert = SyncEngine.screenshotDemo(now: EngineRig.start)
        let fake = try XCTUnwrap(inert.database as? InMemoryCloudDatabase)
        let before = inert.snapshot
        var saved = 0
        var asked = 0
        // false: screenshot mode's engine, which the app makes with `engineLive: SyncEngine.usesCloudKit` (false there).
        let outcome = await run(save: { saved += 1 }, events: { asked += 1 }, engine: inert, engineLive: false)
        XCTAssertEqual(outcome, ManualSync.Outcome(status: .synced, reached: true))
        XCTAssertEqual(fake.calls, [])
        XCTAssertEqual(inert.snapshot, before)
        XCTAssertEqual(saved, 1)
        XCTAssertEqual(asked, 1)
        XCTAssertEqual(ManualSync.toast(after: outcome)?.text, synced)
        XCTAssertFalse(ManualSync.moved(from: before.lastSyncAt, to: inert.snapshot.lastSyncAt),
                       "the inert engine's last sync does not move: `reached` comes from engineLive")
    }

    /// 143 (C6): the ☁'s spoken name stays 「同期: 保存済み」: the screen's header (`ForegroundPacer.shared.header(for:)`) of the
    /// inert engine's snapshot (screenshot mode's and the XCTest host's, what the UI tests see) and of a `.synced` snapshot,
    /// with no round trip of the pacer running, is the status's own.
    func testSpokenNameStaysSaved() {
        let inert = SyncEngine.screenshotDemo(now: EngineRig.start)
        XCTAssertEqual(PageHeaderView.syncLabel(ForegroundPacer.shared.header(for: inert.snapshot)), "同期: 保存済み")
        XCTAssertFalse(ForegroundPacer.shared.roundRunning)
        let snapshot = SyncSnapshot(status: .synced, lastSyncAt: EngineRig.start, dirtyCount: 0, webImportedAt: nil)
        XCTAssertEqual(ForegroundPacer.shared.header(for: snapshot), SyncStatus.synced.header)
        XCTAssertEqual(PageHeaderView.syncLabel(ForegroundPacer.shared.header(for: snapshot)), "同期: 保存済み")
    }

    /// 144 (C7): five taps while the first one's round trip runs (paused in the pull) start at most two round trips: the
    /// first tap syncs, the others do nothing (`ManualSync.isRunning`, and the engine's `.syncing` is not the pacer's).
    func testTapsWhileRunningStartAtMostTwoRoundTrips() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        rig.now += 1
        rig.db.pause(.fetchChanges)
        let mark = rig.db.calls.count
        let engine: SyncEngine = rig.engine
        let sleeps: ParkedSleepStandIn = limitSleep
        var actions: [SyncTapAction] = []
        var runs: [Task<ManualSync.Outcome?, Never>] = []
        for _ in 0..<5 {
            let action = ManualSync.tapAction(status: rig.status, running: ManualSync.isRunning, pacerRound: false,
                                              serverWaiting: false)
            actions.append(action)
            if action == .syncNow {
                runs.append(Task { @MainActor in
                    await ManualSync.run(save: {}, events: {}, sync: engine, engineLive: true, limit: ManualSync.limit,
                                         sleep: { await sleeps.sleep($0) })
                })
                await rig.waitUntil { ManualSync.isRunning && rig.db.calls.count > mark }
            }
        }
        XCTAssertEqual(actions, [.syncNow, .ignore, .ignore, .ignore, .ignore])
        rig.db.resume()
        for task in runs {
            _ = await task.value
        }
        await rig.engine.waitUntilIdle()
        XCTAssertLessThanOrEqual(rig.calls(since: mark).filter { $0 == .fetchChanges }.count, 2)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .save])
        XCTAssertEqual(rig.status, .synced)
        XCTAssertFalse(ManualSync.isRunning)
    }

    /// 145 (C8, 0j-28, ☁'s way): while the server said wait, ☁ only shows 「同期中…」: the tap, run as the screen runs it
    /// (`tap`, which calls `run` on `.syncNow`), is `.showStatus`: no request on the fake DB, `run`'s limit never slept, the
    /// engine's 120 s retry untouched; also when `ServerWait` is ahead and the status says `.synced`, never 「同期済み」
    /// (第 3 版). The no-request checks can fail (the D1 review): the same tap without the server's wait calls `run`, and the
    /// fake DB sees its round trip.
    func testServerWaitTapShowsOnlySyncing() async throws {
        try await serverSaidWait()
        var mark = rig.db.calls.count
        let waiting = await tap(serverWaiting: true)
        XCTAssertEqual(waiting.action, .showStatus)
        XCTAssertEqual(waiting.toast, syncing)
        XCTAssertFalse(ManualSync.waitingToast().isError)
        XCTAssertEqual(rig.db.calls.count, mark, "no request while the server said wait")
        XCTAssertEqual(limitSleep.recorded, [], "no run")
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
        XCTAssertEqual(rig.status, .pending)
        XCTAssertEqual(rig.engine.state.dirty, [month])

        // The same tap without the wait: `run`, whose round trip the fake DB sees (so the checks above can fail).
        rig.now += 1
        mark = rig.db.calls.count
        let control = await tap(serverWaiting: false)
        XCTAssertEqual(control.action, .syncNow)
        XCTAssertEqual(control.toast, synced)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .save])
        await rig.waitUntil { self.limitSleep.recorded.count == 1 }
        XCTAssertEqual(limitSleep.recorded, [ManualSync.limit])
        XCTAssertEqual(rig.status, .synced)
        XCTAssertEqual(rig.engine.state.dirty, [])

        // `.synced` with the server's wait still ahead (`ServerWait` can be ahead of the status, §3.2): only 「同期中…」, no
        // request.
        mark = rig.db.calls.count
        let ahead = await tap(serverWaiting: true)
        XCTAssertEqual(ahead.action, .showStatus)
        XCTAssertEqual(ahead.toast, syncing)
        XCTAssertNotEqual(ahead.toast, synced, "the waiting toast never reads the status")
        XCTAssertEqual(rig.db.calls.count, mark, "no request while the server said wait, on .synced too")
        XCTAssertEqual(limitSleep.recorded, [ManualSync.limit], "no second run")
        XCTAssertEqual(ManualSync.tapAction(status: .synced, running: false, pacerRound: true, serverWaiting: true), .showStatus)
    }

    /// 146 (C9, 0j-47, 0j-48, 設定's way): the same wait, `ServerWait` written as `map` would (the fake does not go through
    /// `map`), and `run` called as 設定's 「今すぐ同期」 calls it: 1.4.4's `syncNow()` runs (one `fetchChanges`, the page sent),
    /// the 120 s retry is gone, `.synced` and `reached` (`run` never reads `ServerWait`).
    func testSettingsSyncNowKeeps144sWayDuringTheServerWait() async throws {
        try await serverSaidWait()
        ServerWait.note(after: 120)
        XCTAssertNotNil(ServerWait.notBefore())
        rig.now += 1
        let mark = rig.db.calls.count
        let outcome = await run(engineLive: true)
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.calls(since: mark).filter { $0 == .fetchChanges }.count, 1)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .save])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(outcome, ManualSync.Outcome(status: .synced, reached: true))
        let calls = rig.db.calls.count
        await rig.sleeper.advance() // the 120 s retry `syncNow()` dropped
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, calls)
        XCTAssertEqual(rig.status, .synced)
    }

    /// 147 (C10, 第 4 版): a round trip that did not reach iCloud (the check in the background form, the account
    /// `.temporarilyUnavailable`): only `accountStatus`, the status still the `.synced` before it, `reached` false, and the
    /// toast 「同期中…」, never 「同期済み」.
    func testRoundThatDidNotReachICloudSaysSyncing() async throws {
        await rig.startSynced()
        rig.engine.applicationDidEnterBackground()
        rig.db.status = .temporarilyUnavailable
        rig.now += 1
        let mark = rig.db.calls.count
        let outcome = await run(engineLive: true)
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus])
        XCTAssertEqual(rig.status, .synced)
        XCTAssertEqual(outcome, ManualSync.Outcome(status: .synced, reached: false))
        let shown = try XCTUnwrap(ManualSync.toast(after: outcome))
        XCTAssertEqual(shown.text, syncing)
        XCTAssertNotEqual(shown.text, synced)
    }
}

/// A sleep that parks until `wakeAll()` or until its task is cancelled (`ManualSync.run`'s limit when the round trip wins,
/// `EventRefresh.ChangeWatch`'s timer when it stops): the tests never wait real seconds.
@MainActor
final class ParkedSleepStandIn {
    private(set) var recorded: [TimeInterval] = []
    private(set) var cancelled = 0
    private var parked: [Int: CheckedContinuation<Void, Never>] = [:]
    private var next = 0

    /// How many sleeps are parked now.
    var waiting: Int { parked.count }

    func sleep(_ seconds: TimeInterval) async {
        recorded.append(seconds)
        next += 1
        let mine = next
        await withTaskCancellationHandler {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                parked[mine] = continuation
            }
        } onCancel: { [weak self] in
            Task { @MainActor in self?.wake(mine, cancelled: true) }
        }
    }

    /// Every parked sleep returns.
    func wakeAll() {
        for id in parked.keys.sorted() {
            wake(id, cancelled: false)
        }
    }

    private func wake(_ id: Int, cancelled byCancel: Bool) {
        guard let continuation = parked.removeValue(forKey: id) else { return }
        if byCancel { cancelled += 1 }
        continuation.resume()
    }
}
