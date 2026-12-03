import InkModel
import Network
import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.6, §5.4 T5, §6.1; 0j-15): the time log changes nothing the engine does. Its own class
/// (第 4 版), so the repeated sync step lists it by its class name. The same day over the fake iCloud — the launch, a
/// follow-up, a write sent on leaving, a periodic fetch — is run with the log off and on: the same requests in the same
/// order, and `state.json` keeps its 11 keys both times. (The real adapter's lines never run on CI; the lead's line-by-line
/// review checks `CloudKitDatabase.swift`, §3.6.) Test 136 (T5).
@MainActor
final class SyncTimeLogEngineTests: XCTestCase {
    override func setUp() async throws {
        SyncTimeLog.resetForTests()
    }

    override func tearDown() async throws {
        SyncTimeLog.resetForTests()
    }

    /// 136 (T5).
    func testTheLogChangesNoRequestAndNoStateKey() async throws {
        let off = try await day(logged: false)
        let on = try await day(logged: true)
        XCTAssertEqual(off.calls, on.calls)
        XCTAssertTrue(off.calls.contains(.save))
        XCTAssertEqual(off.keys, 11)
        XCTAssertEqual(on.keys, 11)
        XCTAssertEqual(off.text, "")
        XCTAssertTrue(on.text.contains("leave bg=1 dirty=1"), on.text)
        XCTAssertTrue(on.text.contains("follow +5"), on.text)
    }

    private func day(logged: Bool) async throws -> (calls: [InMemoryCloudDatabase.Operation], keys: Int, text: String) {
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(logged)
        let rig = try EngineRig("SyncTimeLogEngineTests")
        defer { rig.tearDown() }
        let ticker = TickerStandIn(clock: rig.clock)
        let maker = PathMonitorMaker()
        let watch = NetworkWatch(makeMonitor: maker.make, toMain: PathMonitorMaker.onMainNow)
        let center = NotificationCenter()
        let clock = rig.clock
        let pacer = ForegroundPacer(sync: rig.engine, engineLive: true, network: watch, power: PowerStandIn().state,
                                    clock: { [weak clock] in clock?.now ?? EngineRig.start },
                                    sleep: { await ticker.sleep($0) }, timing: ForegroundPacer.Timing(followUps: [5]),
                                    isMac: false, serverWait: { nil }, stateBytes: { 2_048 })
        let engine: SyncEngine = rig.engine
        ticker.settle = { [weak pacer, weak engine] in
            await pacer?.settle()
            await engine?.waitUntilIdle()
        }
        let time = BackgroundTimeStandIn()
        let leave = LeaveSender(sync: rig.engine, engineLive: true, saveFirst: {}, time: time.time, serverWait: { nil },
                                clock: { [weak clock] in clock?.now ?? EngineRig.start })

        await rig.startSynced()
        pacer.start(center: center)
        maker.last?.send(.satisfied)
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        center.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        await ticker.advance(by: 5)
        try rig.engine.save(rig.page("m1-2026-10", ["a"]))
        await rig.engine.waitUntilIdle()
        center.post(name: UIApplication.willResignActiveNotification, object: nil)
        rig.engine.applicationDidEnterBackground()
        await leave.sceneLeft(background: true)?.value
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        center.post(name: UIApplication.didBecomeActiveNotification, object: nil)
        await ticker.advance(by: 30)

        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: rig.stateStore.fileURL))
        let keys = (object as? [String: Any])?.count ?? -1
        return (rig.db.calls, keys, SyncTimeLog.text)
    }
}
