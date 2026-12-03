import InkModel
import Network
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.3, §5.4 NetworkWatchTests; 0j-10, 0j-28): the network's return, through the real
/// `NetworkWatch` over a `PathMonitorStandIn` (a stand-in for `NWPathMonitor`) and `ForegroundPacer`, which waits 2 s and
/// starts the round trip, over a live `SyncEngine` and the fake iCloud. After a report the test awaits the pacer's
/// `settle()` (in `TickerStandIn.advance`) before `waitUntilIdle()` (0j-31; `NetworkWatching` has no `settle()`). The pacer
/// is made with `engineLive: true`, started with the test's `NotificationCenter`, and a periodic interval far beyond these
/// tests (only the network's round trips run). Tests 118–129 (N1–N12).
@MainActor
final class NetworkWatchTests: XCTestCase {
    private var rig: EngineRig!
    private var ticker: TickerStandIn!
    private var maker: PathMonitorMaker!
    private var watch: NetworkWatch!
    private var center: NotificationCenter!
    private var serverWaitUntil: Date?
    private var pacer: ForegroundPacer!

    override func setUp() async throws {
        rig = try EngineRig("NetworkWatchTests")
        ticker = TickerStandIn(clock: rig.clock)
        maker = PathMonitorMaker()
        watch = NetworkWatch(makeMonitor: maker.make, toMain: PathMonitorMaker.onMainNow)
        center = NotificationCenter()
        serverWaitUntil = nil
    }

    override func tearDown() async throws {
        pacer = nil
        watch = nil
        rig?.tearDown()
        rig = nil
    }

    /// No periodic fetch within these tests, no follow-up (unless asked).
    private static let networkOnly = ForegroundPacer.Timing(wifi: 100_000, cellular: 100_000, followUps: [])

    @discardableResult
    private func makePacer(timing: ForegroundPacer.Timing? = nil) -> ForegroundPacer {
        let timing = timing ?? NetworkWatchTests.networkOnly
        let ticker = self.ticker!
        let clock = rig.clock
        let made = ForegroundPacer(sync: rig.engine, engineLive: true, network: watch, power: PowerStandIn().state,
                                   clock: { [weak clock] in clock?.now ?? EngineRig.start },
                                   sleep: { await ticker.sleep($0) }, timing: timing, isMac: false,
                                   serverWait: { [weak self] in self?.serverWaitUntil }, stateBytes: { nil })
        made.start(center: center)
        let engine: SyncEngine = rig.engine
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

    private var monitor: PathMonitorStandIn { maker.last! }

    private func up(expensive: Bool = false) {
        monitor.send(.satisfied, expensive: expensive)
    }

    private func down() {
        monitor.send(.unsatisfied)
    }

    private func settle() async {
        await pacer.settle()
        await rig.engine.waitUntilIdle()
    }

    private func goOffline() async {
        rig.db.failNext[.fetchChanges] = .networkUnavailable
        await rig.engine.syncNow()
        XCTAssertEqual(rig.status, .offline)
    }

    /// 118 (N1): the first report (reachable) is only the state now: no round trip, even `.offline`.
    func testFirstReportStartsNothing() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(watch.current, NetworkState(reachable: true, expensive: false, constrained: false))
    }

    /// 119 (N2): `.offline`, the network comes back: one round trip 2 s later, `.synced`; the engine's old 15 s retry, woken
    /// afterwards, adds nothing.
    func testReturnSyncsTwoSecondsLater() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 1.9)
        XCTAssertEqual(rig.db.calls.count, mark)
        await ticker.advance(by: 0.1)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        XCTAssertEqual(rig.status, .synced)
        let calls = rig.db.calls.count
        await rig.sleeper.advance()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, calls)
    }

    /// 120 (N3): `.synced`: a return starts nothing (the clock fetches).
    func testReturnWhileSyncedDoesNothing() async throws {
        await rig.startSynced()
        makePacer()
        becomeActive()
        up()
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 121 (N4): five ups and downs with no time between (each heard and settled): one round trip, 2 s after the last up.
    /// (iCloud stays unreachable, so every round trip would end `.offline` and a second one would show.)
    func testFlickerMakesOneRound() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        down()
        rig.db.alwaysFail = .networkUnavailable
        let mark = rig.db.calls.count
        for report in [true, false, true, false, true] {
            if report { up() } else { down() }
            await settle()
        }
        XCTAssertEqual(rig.db.calls.count, mark)
        await ticker.advance(by: 2)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        XCTAssertEqual(rig.status, .offline)
    }

    /// 122 (N5): `.pending` after `retryLater(after: 120)`: a return starts nothing; the engine's 120 s untouched (no server
    /// wait given: the status alone).
    func testReturnDuringTheServerRetryDoesNothing() async throws {
        await rig.startSynced()
        rig.db.failNext[.fetchChanges] = .retryLater(after: 120)
        await rig.engine.syncNow()
        XCTAssertEqual(rig.status, .pending)
        makePacer()
        becomeActive()
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
    }

    /// 123 (N6): the launch's check failed without a network: the return's round trip checks the account first.
    func testReturnAfterAFailedLaunchCheckChecksFirst() async throws {
        rig.db.failNext[.accountStatus] = .networkUnavailable
        rig.engine.start()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .offline)
        makePacer()
        becomeActive()
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 2)
        XCTAssertEqual(Array(rig.calls(since: mark).prefix(2)), [.accountStatus, .userRecordName])
        XCTAssertEqual(rig.status, .synced)
    }

    /// 124 (N7): `.accountMismatch` and `.localOnly`: a return starts nothing.
    func testReturnWithoutAnAccountDoesNothing() async throws {
        await rig.startSynced()
        rig.db.simulateAccountChange(status: .available, userName: "_user-b")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .accountMismatch)
        makePacer()
        becomeActive()
        down()
        var mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)

        rig.db.simulateAccountChange(status: .noAccount, userName: "_user-b")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.status, .localOnly(.noAccount))
        down()
        mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 125 (N8): away from the foreground: a return starts nothing.
    func testReturnInTheBackgroundDoesNothing() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        resignActive()
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
    }

    /// 126 (N9): still `.offline` after the first round trip: once more 5 s later, never a third.
    func testStillOfflineTriesOnceMore() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        down()
        rig.db.alwaysFail = .networkUnavailable
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 2)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        await ticker.advance(by: 5)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .fetchChanges])
        await ticker.advance(by: 60)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .fetchChanges])
        XCTAssertEqual(rig.status, .offline)
    }

    /// 127 (N10, 0j-10): `start()` twice (the pacer's and the watch's): one monitor made, never cancelled; after the
    /// background and the foreground the same monitor still reports, and a return makes one round trip.
    func testOneMonitorForTheProcess() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        pacer.start(center: center)
        watch.start()
        XCTAssertEqual(maker.made.count, 1)
        XCTAssertEqual(monitor.starts, 1)
        XCTAssertEqual(monitor.cancels, 0)
        becomeActive()
        resignActive()
        becomeActive()
        XCTAssertEqual(maker.made.count, 1)
        XCTAssertEqual(monitor.cancels, 0)
        down()
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 2)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        XCTAssertEqual(rig.status, .synced)
    }

    /// 128 (N11): before the first report `current` is nil and gate 4 is open (a follow-up runs); `.requiresConnection` is
    /// reachable (`NetworkState.from`, pure).
    func testUnknownNetworkIsOpen() async throws {
        XCTAssertTrue(NetworkState.from(status: .satisfied, expensive: false, constrained: false).reachable)
        XCTAssertTrue(NetworkState.from(status: .requiresConnection, expensive: false, constrained: false).reachable)
        XCTAssertFalse(NetworkState.from(status: .unsatisfied, expensive: false, constrained: false).reachable)
        XCTAssertEqual(NetworkState.from(status: .satisfied, expensive: true, constrained: true),
                       NetworkState(reachable: true, expensive: true, constrained: true))

        await rig.startSynced()
        makePacer(timing: ForegroundPacer.Timing(wifi: 100_000, cellular: 100_000, followUps: [5]))
        XCTAssertNil(watch.current)
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        becomeActive()
        let mark = rig.db.calls.count
        await ticker.advance(by: 5)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges])
        monitor.send(.requiresConnection)
        XCTAssertEqual(watch.current?.reachable, true)
    }

    /// 129 (N12, 0j-28): the server wait ahead: a return starts nothing.
    func testReturnDuringTheServerWaitDoesNothing() async throws {
        await rig.startSynced()
        await goOffline()
        makePacer()
        becomeActive()
        down()
        serverWaitUntil = rig.now.addingTimeInterval(120)
        let mark = rig.db.calls.count
        up()
        await ticker.advance(by: 7)
        XCTAssertEqual(rig.db.calls.count, mark)
    }
}
