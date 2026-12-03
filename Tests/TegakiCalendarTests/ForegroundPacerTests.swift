import Combine
import InkModel
import Network
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.2, §3.3, §5.4 ForegroundPacerTests; 0j-7 … 0j-9, 0j-12, 0j-26, 0j-28, 0j-29, 0j-46): the
/// periodic fetch, the follow-ups after becoming active and the header's smoothing, over a live `SyncEngine` and the fake
/// iCloud (`EngineRig`). The pacer's clock is a `TickerStandIn` (its `advance(by:)` settles the pacer and the engine after
/// each woken sleep), the network a real `NetworkWatch` over a `PathMonitorStandIn`, the power a `PowerStandIn`, the server
/// wait a stand-in. The pacer is made with `engineLive` said at every call (true, except P9 and H4's screenshot mode: §5,
/// 0j-46) and started with the test's own
/// `NotificationCenter`, to which the test posts `didBecomeActive` / `willResignActive`. The periodic tests leave the
/// follow-ups out (`Timing(followUps: [])`); the follow-up tests keep the default 5 s and 15 s. Tests 95–117 (P1–P10, P12,
/// P13, P14, A1–A4, H1–H5, and the idle stretch that is off by default) and 154–155 (P15, P16: the review of D1).
/// The pacer never uses the engine's sleep (P8).
@MainActor
final class ForegroundPacerTests: XCTestCase {
    private var rig: EngineRig!
    private var ticker: TickerStandIn!
    private var power: PowerStandIn!
    private var maker: PathMonitorMaker!
    private var watch: NetworkWatch!
    private var center: NotificationCenter!
    private var serverWaitUntil: Date?
    private var pacer: ForegroundPacer!
    private var subscription: AnyCancellable?

    private let month = "m1-2026-10"
    private let week = "w-2026-10-05"

    override func setUp() async throws {
        rig = try EngineRig("ForegroundPacerTests")
        ticker = TickerStandIn(clock: rig.clock)
        power = PowerStandIn()
        maker = PathMonitorMaker()
        watch = NetworkWatch(makeMonitor: maker.make, toMain: PathMonitorMaker.onMainNow)
        center = NotificationCenter()
        serverWaitUntil = nil
        // A3 reads the log (§5).
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
    }

    override func tearDown() async throws {
        SyncTimeLog.resetForTests()
        subscription = nil
        pacer = nil
        watch = nil
        rig?.tearDown()
        rig = nil
    }

    private static let periodicOnly = ForegroundPacer.Timing(followUps: [])

    /// `engineLive` has no default: every test says it (§5, 0j-46).
    @discardableResult
    private func makePacer(engineLive: Bool, timing: ForegroundPacer.Timing? = nil, isMac: Bool = false,
                           sync: SyncEngine? = nil) -> ForegroundPacer {
        let timing = timing ?? ForegroundPacerTests.periodicOnly
        let ticker = self.ticker!
        let clock = rig.clock
        let made = ForegroundPacer(sync: sync ?? rig.engine, engineLive: engineLive, network: watch, power: power.state,
                                   clock: { [weak clock] in clock?.now ?? EngineRig.start },
                                   sleep: { await ticker.sleep($0) }, timing: timing, isMac: isMac,
                                   serverWait: { [weak self] in self?.serverWaitUntil }, stateBytes: { 14_000 })
        made.start(center: center)
        let engine: SyncEngine = sync ?? rig.engine
        ticker.settle = { [weak made, weak engine] in
            await made?.settle()
            await engine?.waitUntilIdle()
        }
        pacer = made
        return made
    }

    private func becomeActive() {
        center.post(name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    private func resignActive() {
        center.post(name: UIApplication.willResignActiveNotification, object: nil)
    }

    private func settle() async {
        await pacer.settle()
        await rig.engine.waitUntilIdle()
    }

    /// The network as the first report says (a stand-in for `NWPathMonitor`'s first path).
    private func network(expensive: Bool = false, constrained: Bool = false) {
        maker.last?.send(.satisfied, expensive: expensive, constrained: constrained)
    }

    private var fetches: Int { rig.count(.fetchChanges) }

    /// The engine `.offline` (its 15 s retry asleep in the engine's sleeper).
    private func goOffline() async {
        rig.db.failNext[.fetchChanges] = .networkUnavailable
        await rig.engine.syncNow()
        XCTAssertEqual(rig.status, .offline)
    }

    // MARK: - The periodic fetch

    /// 95 (P1): `engineLive: true` said plainly (the XCTest host's `usesCloudKit` is false): in the foreground a tick adds
    /// one `fetchChanges` and nothing else; after resigning, an hour adds nothing and the clock is gone.
    func testPeriodicFetchRunsOnlyInTheForeground() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        var mark = rig.db.calls.count
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .fetchChanges])

        resignActive()
        mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(ticker.waiting, 0, "the clock stopped")

        becomeActive()
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
    }

    /// 96 (P2): another round trip a moment ago (`lastSyncAt` new): the tick fetches nothing.
    func testRecentSyncSkipsTheTick() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        await ticker.advance(by: 25)
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce() // a push 25 s in
        XCTAssertEqual(rig.status, .synced)
        let mark = rig.db.calls.count
        await ticker.advance(by: 5)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 97 (P3): an hour of ticks, every round trip ending 1 s after its tick (`engineLead`: the pull's `lastSyncAt` is 1 s
    /// later than the clock the gates read): 100–121 fetches on Wi-Fi, 50–61 on cellular. The interval never doubles.
    func testAnHourOfTicksKeepsTheInterval() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network(expensive: false)
        becomeActive()
        rig.clock.engineLead = 1
        let wifi = await countAnHour()
        XCTAssertGreaterThanOrEqual(wifi, 100)
        XCTAssertLessThanOrEqual(wifi, 121)

        maker.last?.send(.satisfied, expensive: true)
        await ticker.advance(by: 60) // the change is heard; the clock takes the cellular interval
        let cellular = await countAnHour()
        XCTAssertGreaterThanOrEqual(cellular, 50)
        XCTAssertLessThanOrEqual(cellular, 61)
    }

    private func countAnHour(file: StaticString = #filePath, line: UInt = #line) async -> Int {
        let before = fetches
        let end = rig.now.addingTimeInterval(3600)
        await settle() // the clock just started has reached its sleep
        while let due = ticker.nextDue, due <= end {
            await ticker.wakeNext()
            await settle()
        }
        XCTAssertGreaterThan(ticker.waiting, 0, "the clock goes on", file: file, line: line)
        rig.now = end
        return fetches - before
    }

    /// 98 (P4): `.error(.quota)`, `.error(.permission)`, `.error(.server)`: no fetch for an hour.
    func testErrorsStopTheClock() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        for error in [CloudError.quotaExceeded, .permissionFailure, .configuration("bad")] {
            rig.db.failNext[.fetchChanges] = error
            await rig.engine.syncNow()
            XCTAssertTrue(rig.status.isError, "\(error)")
            let mark = rig.db.calls.count
            await ticker.advance(by: 3600)
            XCTAssertEqual(rig.db.calls.count, mark, "\(error)")
        }
    }

    /// 99 (P5): `.offline` (the engine's 15 s retry waiting) and `.pending` after `retryLater(after: 120)`: no fetch, the
    /// engine's 120 s untouched (no server wait given here: gate 2 alone).
    func testOfflineAndServerRetryStopTheClock() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        await goOffline()
        var mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)

        await rig.engine.syncNow()
        XCTAssertEqual(rig.status, .synced)
        rig.db.failNext[.fetchChanges] = .retryLater(after: 120)
        await rig.engine.syncNow()
        XCTAssertEqual(rig.status, .pending)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
        mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
    }

    /// 100 (P6): in the foreground, the account switched without a notification and the zone gone: the tick's pull meets
    /// the missing zone, G4 checks the account first, `.accountMismatch`; nothing is sent and no zone is made.
    func testZoneLossOnATickChecksTheAccount() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.userName = "_user-b"
        rig.db.simulateZoneDeleted()
        let mark = rig.db.calls.count
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .accountStatus, .userRecordName])
        XCTAssertEqual(rig.status, .accountMismatch)
        XCTAssertFalse(rig.calls(since: mark).contains(.save))
        XCTAssertFalse(rig.calls(since: mark).contains(.ensureZone))
    }

    /// 101 (P7): `.localOnly` and `.accountMismatch`: no fetch.
    func testLocalOnlyAndAccountMismatchStopTheClock() async throws {
        rig.db.status = .noAccount
        rig.engine.start()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .localOnly(.noAccount))
        makePacer(engineLive: true)
        network()
        becomeActive()
        var mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)

        rig.db.status = .available
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        rig.db.simulateAccountChange(status: .available, userName: "_user-b")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .accountMismatch)
        mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 102 (P8): the ticks never use the engine's sleep.
    func testTicksDoNotUseTheEngineSleep() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        let recorded = rig.sleeper.recorded
        await ticker.advance(by: 300)
        XCTAssertGreaterThan(fetches, 1)
        XCTAssertEqual(rig.sleeper.recorded, recorded)
    }

    /// 103 (P9): `engineLive: false` (screenshot mode, the XCTest host, `--no-icloud`): no clock, no follow-up.
    func testNoClockWithoutALiveEngine() async throws {
        await rig.startSynced()
        // false: the case itself (the app passes `SyncEngine.usesCloudKit`, false in screenshot mode, the host, --no-icloud).
        makePacer(engineLive: false, timing: ForegroundPacer.Timing())
        network()
        becomeActive()
        pacer.becameActive()
        let mark = rig.db.calls.count
        await ticker.advance(by: 3600)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(ticker.waiting, 0)
        XCTAssertEqual(maker.made.count, 0, "no network receiver either")
    }

    /// 104 (P10): Low Power Mode, Low Data Mode, a hot device: no fetch; each starts again once it is over.
    func testPowerGateStopsAndRestarts() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        power.lowPower = true
        var mark = rig.db.calls.count
        await ticker.advance(by: 300)
        XCTAssertEqual(rig.db.calls.count, mark, "Low Power Mode")
        power.lowPower = false
        await ticker.advance(by: 30)
        XCTAssertGreaterThan(rig.db.calls.count, mark)

        network(constrained: true)
        mark = rig.db.calls.count
        await ticker.advance(by: 300)
        XCTAssertEqual(rig.db.calls.count, mark, "Low Data Mode")
        network(constrained: false)
        await ticker.advance(by: 30)
        XCTAssertGreaterThan(rig.db.calls.count, mark)

        power.hot = true
        mark = rig.db.calls.count
        await ticker.advance(by: 300)
        XCTAssertEqual(rig.db.calls.count, mark, "hot")
        power.hot = false
        await ticker.advance(by: 30)
        XCTAssertGreaterThan(rig.db.calls.count, mark)
    }

    /// 105 (P12, 0j-29: the hole 1.4.4 has, kept as it is): in the foreground, confirmed, the account switched without a
    /// notification (zone and token as they were): the tick fetches without a check and stays `.synced`, as 1.4.4's
    /// foreground round trip. (Changes with making way E-3.)
    func testSilentSwitchInTheForegroundIsNotCheckedByATick() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.userName = "_user-b"
        let mark = rig.db.calls.count
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        XCTAssertEqual(rig.status, .synced)
    }

    /// 106 (P13, 0j-29): on a Mac no periodic clock is made; the follow-ups still run, twice (A1's order).
    func testNoPeriodicClockOnAMac() async throws {
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing(), isMac: true)
        network()
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        becomeActive()
        let before = fetches
        await ticker.advance(by: 3600)
        XCTAssertEqual(fetches - before, 2)
        XCTAssertEqual(ticker.waiting, 0)
    }

    /// 107 (P14, 0j-28): `.synced`, but the server wait is ahead: no fetch.
    func testServerWaitStopsTheClock() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        serverWaitUntil = rig.now.addingTimeInterval(3600)
        let mark = rig.db.calls.count
        await ticker.advance(by: 600)
        XCTAssertEqual(rig.db.calls.count, mark)
        serverWaitUntil = nil
        await ticker.advance(by: 30)
        XCTAssertGreaterThan(rig.db.calls.count, mark)
    }

    /// 154 (P15, the review of D1): a pacer round trip that does not reach iCloud and leaves the status `.synced` and
    /// `lastSyncAt` where they were (the account check due after the background answers `.temporarilyUnavailable`:
    /// the engine asks for the check again, schedules its retry and stays `.synced`, so gates 2 and 3 stay open): the
    /// next tick is one interval later, never the 1 s floor. Five minutes: one `accountStatus` a tick, 10 in all (271
    /// before the fix). The account back: that tick checks it and fetches, the next one only fetches.
    func testRoundThatLeavesLastSyncAtSleepsAnInterval() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        rig.engine.applicationDidEnterBackground()
        rig.db.status = .temporarilyUnavailable
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .synced)
        let last = rig.engine.snapshot.lastSyncAt
        becomeActive()
        var mark = rig.db.calls.count
        await ticker.advance(by: 300)
        XCTAssertEqual(rig.calls(since: mark), Array(repeating: .accountStatus, count: 10), "one check a tick")
        XCTAssertEqual(rig.engine.snapshot.lastSyncAt, last)
        XCTAssertEqual(rig.status, .synced)

        rig.db.status = .available
        mark = rig.db.calls.count
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus, .userRecordName, .fetchChanges])
        mark = rig.db.calls.count
        await ticker.advance(by: 30)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
    }

    /// 155 (P16, the review of D1): the device's clock set back an hour (`lastSyncAt` an hour ahead of it): the first
    /// wake is one interval away, not `lastSyncAt` + interval (an hour and 30 s); once the foreground's round trip has
    /// moved `lastSyncAt` to the clock, that tick fetches.
    func testLastSyncAtAheadOfTheClockWakesWithinAnInterval() async throws {
        await rig.startSynced()
        rig.now = rig.now.addingTimeInterval(-3600)
        makePacer(engineLive: true)
        network()
        becomeActive()
        await settle()
        XCTAssertEqual(ticker.nextDue, rig.now.addingTimeInterval(30))
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.engine.snapshot.lastSyncAt, rig.now)
        let before = fetches
        await ticker.advance(by: 30)
        XCTAssertEqual(fetches, before + 1)
    }

    // MARK: - The follow-ups

    /// 108 (A1, 0j-26; a device's order): the screen's round trip on becoming active (`lastSyncAt` now), then the pacer
    /// hears `didBecomeActive`: one fetch at +5 s and one at +15 s, none at 0 s.
    func testFollowUpsAfterBecomingActive() async throws {
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing())
        network()
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        becomeActive()
        let before = fetches
        await settle()
        XCTAssertEqual(fetches, before, "nothing at 0 s")
        await ticker.advance(by: 5)
        XCTAssertEqual(fetches, before + 1)
        await ticker.advance(by: 10)
        XCTAssertEqual(fetches, before + 2)
    }

    /// 109 (A2): `.pending` (written here, the debounce asleep): no follow-up.
    func testNoFollowUpWhilePending() async throws {
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing())
        network()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .pending)
        becomeActive()
        let mark = rig.db.calls.count
        await ticker.advance(by: 15)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 110 (A3): a push round trip at +4 s: the +5 s follow-up (within 3 s of it) is skipped and logged, the +15 s one runs.
    func testFollowUpRightAfterAnotherRoundIsSkipped() async throws {
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing())
        network()
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        becomeActive()
        await ticker.advance(by: 4)
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        XCTAssertEqual(rig.status, .synced)
        let before = fetches
        await ticker.advance(by: 1)
        XCTAssertEqual(fetches, before)
        XCTAssertTrue(SyncTimeLog.text.contains("follow skip"))
        await ticker.advance(by: 10)
        XCTAssertEqual(fetches, before + 1)
    }

    /// 111 (A4, 0j-28): the server wait ahead: no follow-up.
    func testNoFollowUpDuringTheServerWait() async throws {
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing())
        network()
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        serverWaitUntil = rig.now.addingTimeInterval(120)
        becomeActive()
        let mark = rig.db.calls.count
        await ticker.advance(by: 15)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    // MARK: - The header (0j-12)

    /// 112 (H1): during the pacer's round trip, `.syncing` with nothing dirty shows `.synced`'s header (「保存済み」).
    func testPacerRoundShowsSaved() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.pause(.fetchChanges)
        await ticker.wakeNext()
        await rig.waitUntil { self.rig.db.calls.last == .fetchChanges && self.rig.status == .syncing }
        XCTAssertTrue(pacer.roundRunning)
        XCTAssertEqual(pacer.header(for: rig.engine.snapshot), SyncStatus.synced.header)
        rig.db.resume()
        await settle()
        XCTAssertFalse(pacer.roundRunning)
        XCTAssertEqual(pacer.header(for: rig.engine.snapshot), SyncStatus.synced.header)
    }

    /// 113 (H2): a round trip the pacer did not start (☁, a push, the foreground's) shows the status's own header.
    func testOtherRoundsShowTheirOwnHeader() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.pause(.fetchChanges)
        let other = Task { await self.rig.engine.syncNow() }
        await rig.waitUntil { self.rig.db.calls.last == .fetchChanges && self.rig.status == .syncing }
        XCTAssertFalse(pacer.roundRunning)
        XCTAssertEqual(pacer.header(for: rig.engine.snapshot), SyncStatus.syncing.header)
        rig.db.resume()
        await other.value
        await rig.engine.waitUntilIdle()
    }

    /// 114 (H3): something to send during the pacer's round trip: the status's own header.
    func testDirtyDuringThePacerRoundIsNotSmoothed() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.pause(.fetchChanges)
        await ticker.wakeNext()
        await rig.waitUntil { self.rig.db.calls.last == .fetchChanges && self.rig.status == .syncing }
        try rig.engine.save(rig.page(month, ["a"]))
        XCTAssertEqual(rig.engine.snapshot.dirtyCount, 1)
        XCTAssertTrue(pacer.roundRunning)
        XCTAssertEqual(pacer.header(for: rig.engine.snapshot), SyncStatus.syncing.header)
        rig.db.resume()
        await settle()
    }

    /// 115 (H4): screenshot mode (`engineLive: false`, the inert engine): always the status's own header. The pacer made as
    /// the app makes it there hears `didBecomeActive` and an hour passes: no clock and no round trip of its own, and every
    /// status, `.syncing` with nothing dirty included, has its own header. The variant with `engineLive: true` (the D1
    /// review: one that can fail) is what H4 rules out: a live pacer during its own round trip gives the same `.syncing`
    /// snapshot `.synced`'s header (H1), so the equalities hold only because the inert pacer never starts a round trip.
    func testScreenshotModeHeaderIsTheStatusHeader() async throws {
        await rig.startSynced()
        let inert = SyncEngine.screenshotDemo(now: rig.now)
        // false: the case itself, screenshot mode's pacer (the app passes `SyncEngine.usesCloudKit`, false there).
        let screenshot = makePacer(engineLive: false, sync: inert)
        network()
        becomeActive()
        await ticker.advance(by: 3600)
        XCTAssertEqual(ticker.waiting, 0, "no clock in screenshot mode")
        XCTAssertFalse(screenshot.roundRunning)
        let statuses: [SyncStatus] = [.synced, .syncing, .pending, .offline]
        for status in statuses {
            let snapshot = SyncSnapshot(status: status, lastSyncAt: rig.now, dirtyCount: 0, webImportedAt: nil)
            XCTAssertEqual(screenshot.header(for: snapshot), status.header, "\(status)")
        }
        XCTAssertEqual(screenshot.header(for: inert.snapshot), inert.snapshot.status.header)

        // The variant that can fail: `engineLive: true` over the live engine, during the pacer's own round trip.
        let live = makePacer(engineLive: true)
        network()
        becomeActive()
        rig.db.pause(.fetchChanges)
        await ticker.wakeNext()
        await rig.waitUntil { self.rig.db.calls.last == .fetchChanges && self.rig.status == .syncing }
        XCTAssertTrue(live.roundRunning)
        XCTAssertNotEqual(SyncStatus.synced.header, SyncStatus.syncing.header)
        for status in statuses {
            let snapshot = SyncSnapshot(status: status, lastSyncAt: rig.now, dirtyCount: 0, webImportedAt: nil)
            XCTAssertEqual(live.header(for: snapshot), status == .syncing ? SyncStatus.synced.header : status.header,
                           "\(status): the live pacer's round trip smooths .syncing alone")
            XCTAssertEqual(screenshot.header(for: snapshot), status.header, "\(status): never the inert pacer")
        }
        rig.db.resume()
        await settle()
        XCTAssertFalse(live.roundRunning)
    }

    /// 116 (H5): the pacer's round trip ending `.offline`, `.error` or `.localOnly` shows that header at once (read at each
    /// change of the snapshot, as the screen draws it, while the round trip still counts as the pacer's).
    func testFailedPacerRoundShowsItsHeaderAtOnce() async throws {
        await rig.startSynced()
        makePacer(engineLive: true)
        network()
        becomeActive()
        var headers: [HeaderSync] = []
        subscription = rig.engine.$snapshot.sink { [weak self] snapshot in
            guard let self, let pacer = self.pacer else { return }
            headers.append(pacer.header(for: snapshot))
        }
        let cases: [(CloudError, SyncStatus)] = [(.networkUnavailable, .offline), (.quotaExceeded, .error(.quota)),
                                                 (.notAuthenticated, .localOnly(.notAuthenticated))]
        for (error, status) in cases {
            if rig.status != .synced {
                await rig.engine.syncNow()
                XCTAssertEqual(rig.status, .synced)
            }
            headers = []
            rig.db.failNext[.fetchChanges] = error
            await ticker.advance(by: 60) // a tick right after the last sync is skipped (gate 3); the next one fails
            XCTAssertEqual(rig.status, status)
            XCTAssertEqual(headers.last, status.header, "\(status)")
            XCTAssertFalse(headers.contains(SyncStatus.syncing.header), "the pacer's .syncing is smoothed")
        }
    }

    // MARK: - The idle stretch (§8.5, off by default)

    /// 117: `Timing.idleAfter` is off by default (P3's hour keeps 30 s); when set, a quiet foreground stretches to
    /// `idleInterval`.
    func testIdleStretchOnlyWhenAsked() async throws {
        XCTAssertNil(ForegroundPacer.Timing().idleAfter)
        await rig.startSynced()
        makePacer(engineLive: true, timing: ForegroundPacer.Timing(followUps: [], idleAfter: 600, idleInterval: 120))
        network()
        becomeActive()
        let start = fetches
        await ticker.advance(by: 600)
        let early = fetches - start
        XCTAssertGreaterThanOrEqual(early, 19)
        let mark = fetches
        await ticker.advance(by: 1200)
        XCTAssertLessThanOrEqual(fetches - mark, 11)
        XCTAssertGreaterThanOrEqual(fetches - mark, 9)
    }
}
