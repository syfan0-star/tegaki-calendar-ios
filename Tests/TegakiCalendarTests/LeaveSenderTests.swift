import InkModel
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.1, §5.4 LeaveSenderTests; 0j-4 … 0j-6, 0j-27, 0j-28, 0j-30, 0j-31, 0j-43, 0j-46): the
/// send on leaving the screen, over a live `SyncEngine` and the fake iCloud (`EngineRig`), with `BackgroundTimeStandIn` for
/// iOS's background time and a `serverWait` stand-in. Tests 63–89 (L1–L18, K1–K9). Every test first says the screen was in
/// the foreground (`cameBack()`), except L12, and says `engineLive: true`, except L11; each awaits the task `sceneLeft`
/// returns before `waitUntilIdle()` (0j-31). The tests that lean on the account check (L1, L5, L6, L7, L10, L13, L14, L15,
/// L16) leave in the background form (0j-43): `applicationDidEnterBackground()` → `sceneLeft(background: true)`, since a
/// foreground-confirmed engine checks nothing (`needsAccountCheck`, SyncEngine.swift:532-541). L2, L12, K5 and L18's start
/// are `.inactive`.
@MainActor
final class LeaveSenderTests: XCTestCase {
    private var rig: EngineRig!
    private var time: BackgroundTimeStandIn!
    private var serverWaitUntil: Date?
    private var saves = 0
    private var leave: LeaveSender!

    private let month = "m1-2026-10"
    private let week = "w-2026-10-05"
    private let day = "d-2026-10-07"

    override func setUp() async throws {
        rig = try EngineRig("LeaveSenderTests")
        time = BackgroundTimeStandIn()
        let db = rig.db
        time.callCount = { [weak db] in db?.calls.count ?? 0 }
        serverWaitUntil = nil
        saves = 0
        // K8 reads the log (§5: the log is one per process; other tests' sends write it too).
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        leave = makeSender(engineLive: true) // every test but L11, which makes its own sender
    }

    override func tearDown() async throws {
        SyncTimeLog.resetForTests()
        leave = nil
        rig?.tearDown()
        rig = nil
        time = nil
    }

    /// `engineLive` has no default: every caller says it (§5, 0j-46).
    private func makeSender(engineLive: Bool, sync: SyncEngine? = nil) -> LeaveSender {
        let clock = rig.clock
        return LeaveSender(sync: sync ?? rig.engine, engineLive: engineLive,
                           saveFirst: { [weak self] in self?.saves += 1 },
                           time: time.time,
                           serverWait: { [weak self] in self?.serverWaitUntil },
                           clock: { [weak clock] in clock?.now ?? EngineRig.start })
    }

    /// The screen's background branch: the engine told first (`paths.sceneLeft`), then the send.
    private func leaveToTheBackground() -> Task<Void, Never>? {
        rig.engine.applicationDidEnterBackground()
        return leave.sceneLeft(background: true)
    }

    private func finish(_ task: Task<Void, Never>?) async {
        await task?.value
        await rig.engine.waitUntilIdle()
    }

    private var status: SyncStatus { rig.status }

    // MARK: - The send

    /// 63 (L1): a page saved in the foreground (the 1.5 s debounce asleep) goes at once when the screen leaves: the account
    /// check (the background), the pull, the push. The debounce it dropped sends nothing later.
    func testLeavingSendsAtOnceAfterTheCheck() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.sleeper.recorded, [1.5])
        XCTAssertEqual(rig.count(.save), 0)
        leave.cameBack()
        let mark = rig.db.calls.count
        let task = leaveToTheBackground()
        XCTAssertNotNil(task)
        await finish(task)
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus, .userRecordName, .fetchChanges, .save])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(status, .synced)
        XCTAssertEqual(try rig.storedIds(month), ["a"])
        XCTAssertEqual(saves, 1, "the screen's saveFirst once")
        let calls = rig.db.calls.count
        await rig.sleeper.advance() // the 1.5 s the send dropped
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, calls)
    }

    /// 64 (L2): `.inactive` from `.active` sends too, without a check (the foreground's confirmation stands).
    func testInactiveSendsWithoutACheck() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leave.sceneLeft(background: false))
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .save])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(status, .synced)
    }

    /// 65 (L3): nothing to send: no request; the time is begun and given back at gate B.
    func testNothingToSendMakesNoRequest() async throws {
        await rig.startSynced()
        leave.cameBack()
        let mark = rig.db.calls.count
        let task = leaveToTheBackground()
        XCTAssertNotNil(task)
        await finish(task)
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 1)
        XCTAssertEqual(time.ends.count, 1)
    }

    /// 66 (L4): `.localOnly` and `.accountMismatch`: no request and no time (gate A).
    func testLocalOnlyAndAccountMismatchDoNothing() async throws {
        rig.db.status = .noAccount
        rig.engine.start()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(status, .localOnly(.noAccount))
        try rig.engine.save(rig.page(month, ["a"]))
        leave.cameBack()
        var mark = rig.db.calls.count
        XCTAssertNil(leaveToTheBackground())
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 0)

        rig.db.status = .available
        rig.engine.applicationDidBecomeActive()
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(status, .synced)
        rig.db.simulateAccountChange(status: .available, userName: "_user-b")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(status, .accountMismatch)
        try rig.engine.save(rig.page(week, ["b"]))
        leave.cameBack()
        mark = rig.db.calls.count
        XCTAssertNil(leaveToTheBackground())
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 0)
    }

    /// 67 (L5): the account switched without a notification: in the background the send checks first and stops; the page
    /// stays marked and never reaches the other account.
    func testSilentAccountSwitchStopsTheSend() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        rig.db.userName = "_user-b"
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leaveToTheBackground())
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus, .userRecordName])
        XCTAssertEqual(status, .accountMismatch)
        XCTAssertEqual(rig.engine.state.dirty, [month])
        XCTAssertNil(rig.db.records[month])
    }

    /// 68 (L6): `.CKAccountChanged` (the same name) during the send's check: the epoch stops the first round trip right
    /// after its check; the one `accountChanged` queued checks again and only then pulls and pushes (frozen test 52's form).
    func testAccountChangeDuringTheCheckChecksAgainBeforeSending() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.userRecordName)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.userRecordName) }
        rig.db.simulateAccountChange(status: .available, userName: "_user-a")
        await rig.waitUntil { self.rig.engine.accountChangesHandled == 1 }
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus, .userRecordName, .accountStatus, .userRecordName, .fetchChanges, .save])
        XCTAssertEqual(rig.count(.fetchChanges) - 1, 1, "one pull after the start's")
        XCTAssertEqual(status, .synced)
        XCTAssertEqual(rig.engine.state.dirty, [])
    }

    /// 69 (L7): three pages; the clock moves 11 s during the first save: `checkStillFresh` stops before the second page and
    /// the round trip it queued checks again; every page is sent.
    func testStaleCheckDuringTheSendChecksAgain() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        try rig.engine.save(rig.page(week, ["b"]))
        try rig.engine.save(rig.page(day, ["c"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        rig.now = rig.now.addingTimeInterval(11)
        rig.db.resume()
        await finish(task)
        let calls = rig.calls(since: mark)
        XCTAssertEqual(calls.filter { $0 == .userRecordName }.count, 2)
        XCTAssertEqual(calls.filter { $0 == .save }.count, 3)
        XCTAssertEqual(Array(calls.prefix(4)), [.accountStatus, .userRecordName, .fetchChanges, .save])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(status, .synced)
        for (id, ink) in [(month, "a"), (week, "b"), (day, "c")] {
            XCTAssertEqual(try rig.storedIds(id), [ink], id)
        }
    }

    /// 70 (L8): back in the foreground while the send is under way: the foreground's round trip sends the rest; every page
    /// ends as its record.
    func testBackDuringTheSendLetsTheForegroundFinish() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        try rig.engine.save(rig.page(week, ["b"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        leave.cameBack()
        rig.engine.applicationDidBecomeActive()
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(status, .synced)
        for id in [month, week] {
            XCTAssertEqual(try rig.storedIds(id), Set(rig.store.load(id).liveStrokeIds), id)
        }
    }

    /// 71 (L9): no network: `.offline`, the page stays marked, the engine's 15 s retry.
    func testNoNetworkLeavesThePageMarked() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.db.failNext[.fetchChanges] = .networkUnavailable
        await finish(leave.sceneLeft(background: false))
        XCTAssertEqual(status, .offline)
        XCTAssertEqual(rig.engine.state.dirty, [month])
        XCTAssertEqual(rig.sleeper.recorded.last, 15)
    }

    /// 72 (L10): the iCloud half of 「全て消す」 pending and nothing to send: gate B lets it through, the check comes first,
    /// then the deletion.
    func testPendingCloudEraseIsFinishedOnLeaving() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        XCTAssertNotNil(rig.db.records[month])
        rig.db.failNext[.delete] = .networkUnavailable
        do {
            try await rig.engine.eraseEverything()
            XCTFail("the iCloud half failed")
        } catch {}
        XCTAssertTrue(rig.engine.state.pendingCloudErase)
        XCTAssertEqual(rig.engine.snapshot.dirtyCount, 0)
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leaveToTheBackground())
        let calls = rig.calls(since: mark)
        XCTAssertEqual(Array(calls.prefix(2)), [.accountStatus, .userRecordName])
        XCTAssertTrue(calls.contains(.delete))
        XCTAssertNil(rig.db.records[month])
        XCTAssertFalse(rig.engine.state.pendingCloudErase)
    }

    /// 73 (L11): `engineLive: false` over the inert engine (screenshot mode, the XCTest host): no request, no time.
    func testInertEngineDoesNothing() async throws {
        let inert = SyncEngine.screenshotDemo(now: rig.now)
        // false: the case itself (the app passes `SyncEngine.usesCloudKit`, false in screenshot mode and the XCTest host).
        let sender = makeSender(engineLive: false, sync: inert)
        sender.cameBack()
        XCTAssertNil(sender.sceneLeft(background: false))
        sender.cameBack()
        XCTAssertNil(sender.sceneLeft(background: true))
        await sender.settle()
        XCTAssertEqual((inert.database as? InMemoryCloudDatabase)?.calls ?? [.save], [])
        XCTAssertEqual(time.begins.count, 0)
    }

    /// 74 (L12, 0j-27): an `.inactive` that does not come from `.active` (after the launch, or on the way back from the
    /// background) starts nothing.
    func testInactiveOnTheWayBackDoesNothing() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        var mark = rig.db.calls.count
        XCTAssertNil(leave.sceneLeft(background: false), "after the launch")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 0)

        leave.cameBack()
        await finish(leaveToTheBackground())
        XCTAssertEqual(time.begins.count, 1)
        try rig.engine.save(rig.page(week, ["b"]))
        await rig.engine.waitUntilIdle()
        mark = rig.db.calls.count
        XCTAssertNil(leave.sceneLeft(background: false), "background → inactive on the way back")
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 1)
    }

    /// 75 (L13, 0j-30): another device erased every page; this one, not knowing, wrote on a page it had sent and leaves: the
    /// pull applies the erase first, the ink just written goes with it (H1), nothing is sent back to iCloud.
    func testEraseElsewhereIsAppliedBeforeAnythingIsSent() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        rig.db.simulateRemoteDelete(month)
        try rig.engine.save(rig.page(month, ["a", "b"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leaveToTheBackground())
        XCTAssertEqual(rig.calls(since: mark), [.accountStatus, .userRecordName, .fetchChanges])
        XCTAssertEqual(rig.count(.save), 1, "only the first send")
        XCTAssertFalse(rig.store.exists(month))
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertNil(rig.db.records[month])
    }

    /// 76 (L14): the time runs out during the background send; the account is switched and a minute passes before the save
    /// returns: the next page is not sent, `.accountMismatch` (frozen test 50 for the leaving send).
    func testExpiredSendWokenLaterChecksTheAccount() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        try rig.engine.save(rig.page(week, ["b"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        time.expire()
        XCTAssertEqual(time.ends.count, 1)
        rig.db.userName = "_user-b"
        rig.now = rig.now.addingTimeInterval(60)
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.count(.save), 1)
        XCTAssertEqual(rig.db.records.count, 1)
        XCTAssertEqual(status, .accountMismatch)
        XCTAssertEqual(rig.engine.state.dirty.count, 1)
        XCTAssertEqual(time.ends.count, 1)
    }

    /// 77 (L15): a save during the background send: `pushAgain` sends the page once more; the record holds both versions.
    func testSaveDuringTheSendIsSentAgain() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        try rig.engine.save(rig.page(month, ["a", "b"]))
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.count(.save), 2)
        XCTAssertEqual(try rig.storedIds(month), ["a", "b"])
        XCTAssertEqual(rig.engine.state.dirty, [])
    }

    /// 78 (L16, MG1's mark): L15 with the account switched silently before the save returns: the second send (`pushAgain`'s
    /// `run(.pushOnly)`) is checked by `confirmedForSending` (a check is due in the background) and stops.
    func testSaveDuringTheSendAfterASilentSwitchIsNotSent() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        try rig.engine.save(rig.page(month, ["a", "b"]))
        rig.db.userName = "_user-b"
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.count(.save), 1)
        XCTAssertEqual(status, .accountMismatch)
        XCTAssertEqual(rig.engine.state.dirty, [month])
        XCTAssertEqual(try rig.storedIds(month), ["a"])
    }

    /// 79 (L17, 0j-28): the server said wait (`retryLater(after: 120)`, `.pending`, something to send, the server wait 120 s
    /// ahead): no request, no time, the engine's 120 s retry untouched.
    func testServerWaitStartsNothing() async throws {
        await rig.startSynced()
        rig.db.failNext[.save] = .retryLater(after: 120)
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.flushDebounce()
        XCTAssertEqual(status, .pending)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
        serverWaitUntil = rig.now.addingTimeInterval(120)
        leave.cameBack()
        let mark = rig.db.calls.count
        XCTAssertNil(leaveToTheBackground())
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(rig.db.calls.count, mark)
        XCTAssertEqual(time.begins.count, 0)
        XCTAssertEqual(rig.sleeper.recorded.last, 120)
        XCTAssertEqual(rig.engine.state.dirty, [month])
    }

    /// 80 (L18): the commonest way out on a device: the send starts on `.inactive`, the app reaches the background 11 s
    /// into the pull: the first round trip stops at `checkStillFresh` before the save; the one it queued checks and sends,
    /// and the time is given back only after that save (the send waits with `waitUntilIdle()`).
    func testInactiveSendThatReachesTheBackgroundIsFinishedByTheNextRound() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        rig.db.pause(.fetchChanges)
        let task = leave.sceneLeft(background: false)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.fetchChanges) }
        rig.now = rig.now.addingTimeInterval(11)
        rig.engine.applicationDidEnterBackground()
        XCTAssertNil(leave.sceneLeft(background: true), "the same leaving: no second send")
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(rig.calls(since: mark), [.fetchChanges, .accountStatus, .userRecordName, .fetchChanges, .save])
        XCTAssertEqual(rig.engine.state.dirty, [])
        XCTAssertEqual(time.begins.count, 1)
        XCTAssertEqual(time.ends.count, 1)
        XCTAssertEqual(time.callsAtEnd, [rig.db.calls.count], "given back after the second round trip's save")
    }

    // MARK: - The background time

    /// 81 (K1): begin → the requests → end, one each, named `tegaki.sync.leave`.
    func testTimeIsHeldAroundTheRequests() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leaveToTheBackground())
        XCTAssertEqual(time.begins, ["tegaki.sync.leave"])
        XCTAssertEqual(time.callsAtBegin, [mark])
        XCTAssertEqual(time.ends, time.given)
        XCTAssertEqual(time.callsAtEnd, [rig.db.calls.count])
        XCTAssertGreaterThan(rig.db.calls.count, mark)
    }

    /// 82 (K2): the time runs out: given back once, at once; the pages not sent yet are still marked; the send that goes on
    /// afterwards does not give it back again.
    func testExpiryGivesTheTimeBackOnce() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        try rig.engine.save(rig.page(week, ["b"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.engine.applicationDidEnterBackground()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let task = leave.sceneLeft(background: true)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        time.expire()
        XCTAssertEqual(time.ends.count, 1)
        XCTAssertEqual(Set(rig.engine.state.dirty), [month, week])
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(time.ends.count, 1)
    }

    /// 83 (K3): no time given (`.invalid`): nothing to give back, the send goes on.
    func testNoTimeStillSends() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        time.gives = false
        leave.cameBack()
        await finish(leaveToTheBackground())
        XCTAssertEqual(time.begins.count, 1)
        XCTAssertEqual(time.ends, [])
        XCTAssertEqual(rig.count(.save), 1)
        XCTAssertEqual(rig.engine.state.dirty, [])
    }

    /// 84 (K4): a failed send (no network, the quota, another account) gives the time back too.
    func testFailedSendsGiveTheTimeBack() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.db.failNext[.fetchChanges] = .networkUnavailable
        await finish(leave.sceneLeft(background: false))
        XCTAssertEqual(status, .offline)
        XCTAssertEqual(time.ends.count, 1)

        await rig.engine.syncNow()
        XCTAssertEqual(status, .synced)
        try rig.engine.save(rig.page(week, ["b"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        rig.db.failNext[.save] = .quotaExceeded
        await finish(leave.sceneLeft(background: false))
        XCTAssertEqual(status, .error(.quota))
        XCTAssertEqual(time.ends.count, 2)

        await rig.engine.syncNow()
        XCTAssertEqual(status, .synced)
        try rig.engine.save(rig.page(day, ["c"]))
        await rig.engine.waitUntilIdle()
        rig.db.userName = "_user-b"
        leave.cameBack()
        await finish(leaveToTheBackground())
        XCTAssertEqual(status, .accountMismatch)
        XCTAssertEqual(time.ends.count, 3)
        XCTAssertEqual(time.ends, time.given)
    }

    /// 85 (K5): `.inactive` then `.background` of one leaving: one time.
    func testInactiveThenBackgroundBeginsOnce() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let first = leave.sceneLeft(background: false)
        XCTAssertNotNil(first)
        XCTAssertNil(leaveToTheBackground())
        await finish(first)
        XCTAssertEqual(time.begins.count, 1)
        XCTAssertEqual(time.ends.count, 1)
        XCTAssertEqual(rig.count(.save), 1)
    }

    /// 86 (K6): back in the foreground: the time held is given back; the send's end gives back nothing more.
    func testComingBackGivesTheTimeBack() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        rig.db.pause(.fetchChanges)
        let task = leave.sceneLeft(background: false)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.fetchChanges) }
        leave.cameBack()
        XCTAssertEqual(time.ends.count, 1)
        rig.db.resume()
        await finish(task)
        XCTAssertEqual(time.ends.count, 1)
    }

    /// 87 (K7): the expiry comes inside `begin` (before its id is known): given back once as soon as `begin` returns; the
    /// send goes on.
    func testExpiryInsideBeginGivesTheTimeBackOnce() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        time.expireInsideBegin = true
        leave.cameBack()
        let mark = rig.db.calls.count
        await finish(leaveToTheBackground())
        XCTAssertEqual(time.ends, time.given)
        XCTAssertEqual(time.ends.count, 1)
        XCTAssertEqual(time.callsAtEnd, [mark], "given back at once, before any request")
        XCTAssertEqual(rig.count(.save), 1)
    }

    /// 88 (K8): on reaching the background the time left is read once and logged once (`leave budget=`).
    func testBudgetIsLoggedOnceInTheBackground() async throws {
        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let task = leave.sceneLeft(background: false)
        XCTAssertEqual(time.remainingReads, 0, "not on .inactive")
        XCTAssertNil(leaveToTheBackground())
        await finish(task)
        XCTAssertEqual(time.remainingReads, 1)
        let lines = SyncTimeLog.text.split(separator: "\n").filter { $0.contains("leave budget=") }
        XCTAssertEqual(lines.count, 1)
        XCTAssertTrue(lines.first?.hasSuffix("leave budget=29.9s") ?? false, "\(lines)")
    }

    /// 89 (K9, §3.1 4): only the latest call's send gives the time back. The rule itself (pure: a send of an earlier turn
    /// that ends after a later turn began gives nothing back), then the sender: leave (paused) → back → leave again →
    /// resume: two times given back in all, each once (the first by `cameBack()`).
    func testOnlyTheLatestSendGivesTheTimeBack() async throws {
        XCTAssertTrue(LeaveSender.endsTime(finishedTurn: 1, latestTurn: 1))
        XCTAssertFalse(LeaveSender.endsTime(finishedTurn: 1, latestTurn: 2))
        XCTAssertTrue(LeaveSender.endsTime(finishedTurn: 2, latestTurn: 2))

        await rig.startSynced()
        try rig.engine.save(rig.page(month, ["a"]))
        await rig.engine.waitUntilIdle()
        leave.cameBack()
        let mark = rig.db.calls.count
        rig.db.pause(.save)
        let first = leave.sceneLeft(background: false)
        await rig.waitUntil { self.rig.db.calls[mark...].contains(.save) }
        leave.cameBack()
        XCTAssertEqual(time.ends.count, 1)
        let second = leave.sceneLeft(background: false)
        XCTAssertNotNil(second)
        XCTAssertEqual(time.begins.count, 2)
        rig.db.resume()
        await first?.value
        await second?.value
        await rig.engine.waitUntilIdle()
        XCTAssertEqual(time.ends.count, 2)
        XCTAssertEqual(time.ends, time.given)
        XCTAssertEqual(Set(time.ends).count, 2, "each time once")
    }
}
