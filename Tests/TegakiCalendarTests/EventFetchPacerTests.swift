import UIKit
import XCTest
@testable import TegakiCalendar

/// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.1–§3.4, §5.4 EventFetchPacerTests; 0k-5 … 0k-10, 0k-40): when the app asks iOS to fetch
/// the calendars by itself. The pacer is made with `live: true` said plainly (the XCTest host is not live), its clock and
/// sleep a `TickerStandIn` over a `SyncClockStandIn` (its `advance(by:)` settles the pacer after each woken sleep), the power
/// a `PowerStandIn`, and it is started with the test's own `CountingNotificationCenter`, to which the test posts
/// `didBecomeActive` / `willResignActive`. What it asks is an `EventSourceStandIn` that counts (the screen's model in the
/// app). Its log is its own `EventFetchLog` (live, on while the time log is), so the lines are the time log's: the log is
/// emptied and enabled in `setUp` and emptied in `tearDown`, as `EventRefresh.nextTrigger` (☁ and 「今すぐ同期」 set it).
/// Nothing waits real seconds; a value that differs is a real failure (§8.1: these clocks are stand-ins).
@MainActor
final class EventFetchPacerTests: XCTestCase {
    private var clock: SyncClockStandIn!
    private var ticker: TickerStandIn!
    private var power: PowerStandIn!
    private var center: CountingNotificationCenter!
    private var source: EventSourceStandIn!
    private var pacers: [EventFetchPacer] = []

    private static let noFollowUps = EventFetchPacer.Timing(followUps: [])

    override func setUp() async throws {
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        EventRefresh.nextTrigger = nil
        clock = SyncClockStandIn(now: EngineRig.start)
        ticker = TickerStandIn(clock: clock)
        power = PowerStandIn()
        center = CountingNotificationCenter()
        source = EventSourceStandIn()
    }

    override func tearDown() async throws {
        pacers = []
        source = nil
        center = nil
        SyncTimeLog.resetForTests()
        EventRefresh.nextTrigger = nil
    }

    /// A pacer over the stand-ins, started with `center` (the test's by default) unless `start` is false.
    @discardableResult
    private func makePacer(timing: EventFetchPacer.Timing = EventFetchPacer.Timing(), isMac: Bool = false, live: Bool = true,
                           center: NotificationCenter? = nil, start: Bool = true) -> EventFetchPacer {
        let clock = self.clock!
        let ticker = self.ticker!
        let now: () -> Date = { [weak clock] in clock?.now ?? EngineRig.start }
        let log = EventFetchLog(live: live, enabled: { SyncTimeLog.isEnabled }, clock: now, budget: { 29.9 })
        let made = EventFetchPacer(live: live, power: power.state, clock: now, sleep: { await ticker.sleep($0) },
                                   timing: timing, isMac: isMac, log: log)
        ticker.settle = { [weak made] in await made?.settle() }
        if start {
            made.start(center: center ?? self.center)
        }
        pacers.append(made)
        return made
    }

    private func becomeActive(_ to: NotificationCenter? = nil) {
        (to ?? center).post(name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    private func resignActive(_ to: NotificationCenter? = nil) {
        (to ?? center).post(name: UIApplication.willResignActiveNotification, object: nil)
    }

    private var lines: [String] {
        SyncTimeLog.text.split(separator: "\n").map(String.init)
    }

    /// The lines that end with `token` or have it followed by a space (`events refresh poll` also matches the folded
    /// `… events refresh poll x3`).
    private func lines(_ token: String) -> [String] {
        lines.filter { $0.hasSuffix(" " + token) || $0.contains(" " + token + " ") }
    }

    // MARK: - The launch and the returns

    /// `launch` is asked once both the first `didBecomeActive` and the screen's `attach` came, in either order; a screen
    /// made again (a second `attach`) asks nothing; a later `didBecomeActive` is an `active`, never a second `launch`.
    func testLaunchAsksOnceAfterActiveAndAttachInEitherOrder() {
        // Active first, then the screen.
        let first = makePacer(timing: Self.noFollowUps, isMac: true)
        becomeActive()
        XCTAssertEqual(source.asked, 0, "no screen yet")
        first.attach(source)
        XCTAssertEqual(source.asked, 1)
        XCTAssertEqual(lines("events refresh launch").count, 1)
        first.attach(source)
        XCTAssertEqual(source.asked, 1, "the screen made again: no second launch")

        // The screen first, then active (another pacer and centre).
        let otherCenter = CountingNotificationCenter()
        let otherSource = EventSourceStandIn()
        let second = makePacer(timing: Self.noFollowUps, isMac: true, center: otherCenter)
        second.attach(otherSource)
        XCTAssertEqual(otherSource.asked, 0, "not active yet")
        becomeActive(otherCenter)
        XCTAssertEqual(otherSource.asked, 1)
        XCTAssertEqual(lines("events refresh launch").count, 2)

        // The next return is an `active`.
        resignActive(otherCenter)
        clock.now += 30
        becomeActive(otherCenter)
        XCTAssertEqual(otherSource.asked, 2)
        XCTAssertEqual(lines("events refresh active").count, 1)
        XCTAssertEqual(lines("events refresh launch").count, 2)
        XCTAssertEqual(source.asked, 1, "the first pacer heard nothing of the other centre")
    }

    /// A return asks at once, then 5 s and 15 s after `didBecomeActive` (the launch's: after its ask). When the ask at
    /// once is folded (an ask 1 s before), the follow-ups still come at 5 s and 15 s after `didBecomeActive` (MQ4).
    func testReturnAsksAtOnceThenAtFiveAndFifteen() async {
        let pacer = makePacer(isMac: true)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1, "launch")
        await ticker.advance(by: 4.9)
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 0.1)
        XCTAssertEqual(source.asked, 2, "+5")
        await ticker.advance(by: 9.9)
        XCTAssertEqual(source.asked, 2)
        await ticker.advance(by: 0.1)
        XCTAssertEqual(source.asked, 3, "+15")
        await ticker.advance(by: 100)
        XCTAssertEqual(source.asked, 3, "nothing more (no poll on a Mac)")

        resignActive()
        await ticker.advance(by: 30)
        becomeActive()
        XCTAssertEqual(source.asked, 4, "active at once")
        await ticker.advance(by: 5)
        XCTAssertEqual(source.asked, 5)
        await ticker.advance(by: 10)
        XCTAssertEqual(source.asked, 6)
        XCTAssertEqual(lines("events refresh active").count, 1)
        XCTAssertEqual(lines("events refresh follow5").count, 2)
        XCTAssertEqual(lines("events refresh follow15").count, 2)

        // The ask at once folded by ☁'s ask a second before: the follow-ups still at +5 and +15 of `didBecomeActive`.
        resignActive()
        await ticker.advance(by: 30)
        pacer.tapped(.openSettings, status: .localOnly(.noAccount), running: false, ask: { source.askSources() })
        XCTAssertEqual(source.asked, 7)
        clock.now += 1
        becomeActive()
        XCTAssertEqual(source.asked, 7, "within 3 s of ☁'s ask")
        XCTAssertEqual(lines("events skip active recent").count, 1)
        await ticker.advance(by: 4.9)
        XCTAssertEqual(source.asked, 7)
        await ticker.advance(by: 0.1)
        XCTAssertEqual(source.asked, 8, "+5 of didBecomeActive")
        await ticker.advance(by: 10)
        XCTAssertEqual(source.asked, 9, "+15 of didBecomeActive")
        XCTAssertEqual(lines("events refresh follow15").count, 3)
    }

    /// `willResignActive` drops the poll's clock, the follow-ups and the waiting write: an hour behind asks nothing and no
    /// clock is left; a write that comes back behind waits for nothing (MQ9).
    func testBackgroundDropsTheClocksAndThePendingWrite() async {
        let pacer = makePacer()
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 4)
        pacer.wrote() // due at +6
        resignActive()
        await ticker.advance(by: 3600)
        XCTAssertEqual(source.asked, 1, "no follow-up, no write, no poll behind")
        XCTAssertEqual(ticker.waiting, 0, "the clocks stopped")
        XCTAssertEqual(lines("events refresh write").count, 0)
        XCTAssertEqual(lines("events refresh poll").count, 0)
        pacer.wrote()
        await ticker.advance(by: 10)
        XCTAssertEqual(source.asked, 1, "a write that came back behind waits for nothing")
        XCTAssertEqual(ticker.waiting, 0)

        becomeActive()
        XCTAssertEqual(source.asked, 2, "active")
        await ticker.advance(by: 5)
        XCTAssertEqual(source.asked, 3, "the clocks run again")
    }

    // MARK: - The poll

    /// The poll asks 60 s after the last ask of any kind: from the launch, then from each poll; a write and ☁ in between
    /// move the next poll to 60 s after them (MQ11).
    func testPollEverySixtySecondsFromTheLastAsk() async {
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 59)
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 1)
        XCTAssertEqual(source.asked, 2, "60 s after the launch")
        await ticker.advance(by: 60)
        XCTAssertEqual(source.asked, 3, "60 s after the poll")

        // A write 20 s after the poll: asked 2 s later, and the next poll 60 s after that.
        await ticker.advance(by: 20)
        pacer.wrote()
        await ticker.advance(by: 2)
        XCTAssertEqual(source.asked, 4, "the write")
        await ticker.advance(by: 38) // 60 s after the poll
        XCTAssertEqual(source.asked, 4, "not 60 s after the poll")
        await ticker.advance(by: 22) // 60 s after the write's ask
        XCTAssertEqual(source.asked, 5)

        // ☁ 30 s after that poll (its ask is `ManualSync.run`'s): the next poll 60 s after ☁.
        await ticker.advance(by: 30)
        pacer.tapped(.syncNow, status: .synced, running: false, ask: { XCTFail("syncNow asks through ManualSync.run") })
        await ticker.advance(by: 30)
        XCTAssertEqual(source.asked, 5, "not 60 s after the poll")
        await ticker.advance(by: 30)
        XCTAssertEqual(source.asked, 6, "60 s after ☁")
        XCTAssertEqual(lines.filter { $0.contains("events refresh poll") }.count, 2,
                       "the polls at 60 and 120, the write's line, the polls at 202 and 292: two folded lines")
        XCTAssertEqual(lines.filter { $0.hasSuffix(" events refresh poll x2") }.count, 2)
        XCTAssertTrue(ticker.recorded.allSatisfy { $0 <= 60 }, "\(ticker.recorded)")
    }

    /// Between `willResignActive` and the next `didBecomeActive` (inactive only, as for 通知センター) no poll asks and no
    /// clock is left (MQ15).
    ///
    /// For the mutant (docs/R1_5_1_CONTRACT.md §5.7 MQ15, written in `r151-q-m1`): the pacer's `foreground` gate
    /// (`pollGatesOpen()` and the head of `ask(_:fold:)`) stands behind `resignedActive()`, which moves the generation and
    /// drops the poll's clock, so a woken poll returns before any gate. Taking the gate away alone (in `pollGatesOpen()`,
    /// or in both) is an equivalent mutant: no test fails. MQ15 that really polls while inactive is `resignedActive()`
    /// setting `foreground = false` only (the clocks kept) with both gates ignoring `foreground`; this test, the MQ9 test
    /// (`testBackgroundDropsTheClocksAndThePendingWrite`) and `testNoPollInLowPowerHotOrOnAMac` (it resigns and counts the
    /// clocks left) then fail, the same three as MQ9 (§5.7 (2): replayed on macOS with this file's stand-ins, 2026-12-09).
    func testPollNeverRunsWhileInactive() async {
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        await ticker.advance(by: 60)
        XCTAssertEqual(source.asked, 2, "the launch and one poll")
        resignActive()
        await ticker.advance(by: 600)
        XCTAssertEqual(source.asked, 2)
        XCTAssertEqual(ticker.waiting, 0, "no clock while inactive")
        XCTAssertEqual(lines.filter { $0.contains("events refresh poll") }.count, 1)
        XCTAssertEqual(lines.filter { $0.contains("events skip") }.count, 0)
    }

    /// In Low Power Mode or hot the poll asks nothing, and its dropped ticks sleep 60 s (never the formula's 1 s); the
    /// launch is asked all the same. On a Mac the poll has no clock at all (MQ1, MQ2, MQ16).
    func testNoPollInLowPowerHotOrOnAMac() async {
        power.lowPower = true
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1, "the launch has no power gate")
        await ticker.advance(by: 600)
        XCTAssertEqual(source.asked, 1, "Low Power Mode: no poll")
        XCTAssertEqual(ticker.recorded, Array(repeating: 60, count: 11), "the dropped ticks sleep 60 s")
        power.lowPower = false
        await ticker.advance(by: 60)
        XCTAssertEqual(source.asked, 2, "the poll again")
        power.hot = true
        await ticker.advance(by: 600)
        XCTAssertEqual(source.asked, 2, "hot: no poll")
        XCTAssertFalse(ticker.recorded.contains(1), "\(ticker.recorded)")
        XCTAssertTrue(ticker.recorded.allSatisfy { $0 == 60 }, "\(ticker.recorded)")
        XCTAssertEqual(lines.filter { $0.contains("events skip poll") }.count, 0, "a dropped poll writes nothing")
        resignActive()
        await ticker.advance(by: 120)
        XCTAssertEqual(ticker.waiting, 0)

        // A Mac: no poll clock (the follow-ups have none here either).
        power.hot = false
        let macCenter = CountingNotificationCenter()
        let macSource = EventSourceStandIn()
        let mac = makePacer(timing: Self.noFollowUps, isMac: true, center: macCenter)
        mac.attach(macSource)
        becomeActive(macCenter)
        XCTAssertEqual(macSource.asked, 1)
        await mac.settle()
        XCTAssertEqual(ticker.waiting, 0, "no clock on a Mac")
        await ticker.advance(by: 600)
        XCTAssertEqual(macSource.asked, 1)
    }

    /// The device's clock set back (the last ask now ahead of it): the poll's next sleep is still 60 s at most, and the
    /// poll asks after it (MQ17).
    func testPollNeverWaitsPastSixtyWhenTheClockGoesBack() async {
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        clock.now -= 3600 // before the poll's clock first reads it
        await pacer.settle()
        XCTAssertEqual(ticker.recorded, [60])
        await ticker.advance(by: 60)
        XCTAssertEqual(source.asked, 2, "the poll asks 60 s later")
        await ticker.advance(by: 60)
        XCTAssertEqual(source.asked, 3)
        XCTAssertTrue(ticker.recorded.allSatisfy { $0 <= 60 }, "\(ticker.recorded)")
    }

    /// The pacer never hears `.EKEventStoreChanged` nor the model's `revision`: ten changes ask nothing (no ask → change →
    /// ask loop, MQ18). Its observers on the centre are its two.
    func testStoreChangesNeverAsk() async {
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        for _ in 0..<10 {
            center.post(name: .EKEventStoreChanged, object: nil)
            source.revision += 1
            await ticker.advance(by: 1)
        }
        await ticker.advance(by: 40)
        XCTAssertEqual(source.asked, 1, "no ask for a change")
        XCTAssertEqual(center.observerCounts, [2, 0, 2], "didBecomeActive and willResignActive only")
    }

    // MARK: - The writes, the fold, the gates

    /// The follow-ups and the write have no power gate and no Mac gate: in Low Power Mode, hot, on a Mac, they still ask.
    func testFollowUpsAndWritesIgnoreThePowerGate() async {
        power.lowPower = true
        power.hot = true
        let pacer = makePacer(isMac: true)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 5)
        XCTAssertEqual(source.asked, 2, "+5")
        await ticker.advance(by: 10)
        XCTAssertEqual(source.asked, 3, "+15")
        await ticker.advance(by: 10)
        pacer.wrote()
        await ticker.advance(by: 2)
        XCTAssertEqual(source.asked, 4, "the write")
        XCTAssertEqual(lines("events refresh write").count, 1)
        resignActive()
        await ticker.advance(by: 60)
        becomeActive()
        XCTAssertEqual(source.asked, 5, "active")
    }

    /// Writes in a row are one ask, 2 s after the last; a write within 3 s of the last ask waits until that ask + 3 s
    /// (MQ5).
    func testWritesCoalesceIntoOneAskTwoSecondsLater() async {
        let pacer = makePacer(timing: Self.noFollowUps, isMac: true)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 10)
        pacer.wrote()
        await ticker.advance(by: 1)
        pacer.wrote()
        await ticker.advance(by: 1)
        pacer.wrote() // the last: due 2 s from now
        await ticker.advance(by: 1.9)
        XCTAssertEqual(source.asked, 1, "not yet")
        await ticker.advance(by: 0.1)
        XCTAssertEqual(source.asked, 2, "one ask, 2 s after the last write")
        await ticker.advance(by: 20)
        XCTAssertEqual(source.asked, 2)

        // ☁ asks, a write comes back at once: 2 s would be within 3 s of ☁'s ask, so the write's ask waits to 3 s.
        pacer.tapped(.ignore, status: .syncing, running: true, ask: { source.askSources() })
        XCTAssertEqual(source.asked, 3)
        pacer.wrote()
        await ticker.advance(by: 2.9)
        XCTAssertEqual(source.asked, 3)
        await ticker.advance(by: 0.1)
        XCTAssertEqual(source.asked, 4, "3 s after ☁'s ask")
        XCTAssertEqual(lines("events refresh write").count, 2)
        XCTAssertEqual(ticker.waiting, 0)
    }

    /// An ask within 3 s of the last is dropped (`events skip <trigger> recent`), never ☁'s or 「今すぐ同期」's (MQ10).
    func testAsksWithinThreeSecondsAreFolded() async {
        let pacer = makePacer(timing: Self.noFollowUps, isMac: true)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1, "launch")
        resignActive()
        clock.now += 10
        becomeActive()
        XCTAssertEqual(source.asked, 2, "active 10 s later")
        resignActive()
        clock.now += 2
        becomeActive()
        XCTAssertEqual(source.asked, 2, "2 s later: folded")
        XCTAssertEqual(lines("events skip active recent").count, 1)
        resignActive()
        clock.now += 1.5
        becomeActive()
        XCTAssertEqual(source.asked, 3, "3.5 s after the last ask")
        pacer.tapped(.ignore, status: .syncing, running: false, ask: { source.askSources() })
        XCTAssertEqual(source.asked, 4, "☁ is never folded")
        var asked = 0
        XCTAssertFalse(pacer.manual(fromTap: false, status: .localOnly(.noAccount), askOnly: { asked += 1 }))
        XCTAssertEqual(asked, 1, "「今すぐ同期」 is never folded")
        XCTAssertEqual(lines.filter { $0.contains("events skip") }.count, 1)
    }

    /// ☁ and 「今すぐ同期」 move the poll's 60 s on, whatever they ask (MQ11).
    func testTapAndNowRestartThePollClock() async {
        let pacer = makePacer(timing: Self.noFollowUps)
        pacer.attach(source)
        becomeActive()
        XCTAssertEqual(source.asked, 1)
        await ticker.advance(by: 40)
        pacer.tapped(.syncNow, status: .synced, running: false, ask: { XCTFail("syncNow asks through ManualSync.run") })
        XCTAssertEqual(EventRefresh.nextTrigger, .tap)
        await ticker.advance(by: 20)
        XCTAssertEqual(source.asked, 1, "60 s after the launch, 20 s after ☁")
        await ticker.advance(by: 40)
        XCTAssertEqual(source.asked, 2, "60 s after ☁")

        await ticker.advance(by: 30)
        XCTAssertTrue(pacer.manual(fromTap: false, status: .synced, askOnly: { XCTFail("the ink syncs: run's events() asks") }))
        XCTAssertEqual(EventRefresh.nextTrigger, .now)
        await ticker.advance(by: 30)
        XCTAssertEqual(source.asked, 2, "60 s after the poll, 30 s after 「今すぐ同期」")
        await ticker.advance(by: 30)
        XCTAssertEqual(source.asked, 3, "60 s after 「今すぐ同期」")
    }

    /// Without the permission to read (or in screenshot mode: `canAskSources` false) nothing is asked: the launch, the
    /// follow-ups and a write say `events skip <trigger> noread`; a poll's drop says nothing (MQ14).
    func testNoPermissionAsksNothing() async {
        source.canAskSources = false
        let pacer = makePacer()
        pacer.attach(source)
        becomeActive()
        await ticker.advance(by: 20)
        pacer.wrote()
        await ticker.advance(by: 200)
        XCTAssertEqual(source.asked, 0)
        XCTAssertEqual(lines("events skip launch noread").count, 1)
        XCTAssertEqual(lines("events skip follow5 noread").count, 1)
        XCTAssertEqual(lines("events skip follow15 noread").count, 1)
        XCTAssertEqual(lines("events skip write noread").count, 1)
        XCTAssertEqual(lines.filter { $0.contains("poll") }.count, 0, "a poll's drop writes nothing")
        XCTAssertEqual(lines.filter { $0.contains("events refresh") }.count, 0)
    }

    /// Not live (the XCTest host and screenshot mode, `EventFetchPacer.isLive` false here): no observer, no clock, no line,
    /// nothing asked by itself; ☁ and 「今すぐ同期」 still decide what they ask (MQ3).
    func testNotLiveMakesNoObserverAndNoClock() async {
        XCTAssertFalse(EventFetchPacer.isLive, "the XCTest host is never live")
        let pacer = makePacer(live: false)
        XCTAssertEqual(center.observerCounts, [0, 0, 0])
        pacer.attach(source)
        becomeActive()
        pacer.becameActive()
        pacer.wrote()
        await pacer.settle()
        await ticker.advance(by: 600)
        XCTAssertEqual(source.asked, 0)
        XCTAssertEqual(ticker.recorded, [])
        XCTAssertEqual(SyncTimeLog.text, "")

        var asked = 0
        pacer.tapped(.openSettings, status: .accountMismatch, running: false, ask: { asked += 1 })
        XCTAssertEqual(asked, 1, "☁ asks the same")
        XCTAssertFalse(pacer.manual(fromTap: false, status: .syncing, askOnly: { asked += 1 }))
        XCTAssertEqual(asked, 2, "「今すぐ同期」 asks the same")
        XCTAssertEqual(SyncTimeLog.text, "", "no line")
        XCTAssertEqual(ticker.recorded, [])
    }

    /// An ask is iOS asked and nothing more: never a reload (the stand-in's count, and the real model's
    /// `askSources()` over the host's store without the permission leaves `revision` where it was) (MQ6).
    func testAsksNeverReload() async throws {
        let pacer = makePacer(timing: Self.noFollowUps, isMac: true)
        pacer.attach(source)
        becomeActive()
        pacer.wrote()
        await ticker.advance(by: 3)
        XCTAssertEqual(source.asked, 2)
        XCTAssertEqual(source.reloads, 0)

        let suite = "EventFetchPacerTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = EventStoreModel(defaults: defaults, screenshot: false)
        let revision = model.revision
        let events = model.events
        model.askSources()
        XCTAssertEqual(model.revision, revision, "askSources never reads the events again")
        XCTAssertEqual(model.events, events)

        // The real model through the pacer (CI's host has no permission: `events skip launch noread`).
        let modelCenter = CountingNotificationCenter()
        let other = makePacer(timing: Self.noFollowUps, isMac: true, center: modelCenter)
        other.attach(model)
        becomeActive(modelCenter)
        XCTAssertEqual(model.revision, revision, "the launch's ask read nothing again")
        if model.canAskSources {
            XCTAssertEqual(lines("events refresh launch").count, 2)
        } else {
            XCTAssertEqual(lines("events skip launch noread").count, 1)
        }
    }

    // MARK: - ☁ and 「今すぐ同期」

    /// ☁ asks exactly once whatever its outcome: here for `.openSettings`, `.showStatus` and `.ignore`, through
    /// `ManualSync.run`'s `events()` for `.syncNow` (the screen's `manualSync(fromTap: true)`, whose head lets it through).
    /// The six states of §3.1's table (each checked against the real `tapAction`) × the four outcomes (MQ7, MQ8).
    func testTapAsksExactlyOnceForEveryOutcome() {
        let pacer = makePacer(timing: Self.noFollowUps, isMac: true)
        /// What the screen does for one tap: `tapped`, then for `.syncNow` `manualSync(fromTap: true)` → `ManualSync.run`.
        func asksForOneTap(_ action: SyncTapAction, status: SyncStatus, running: Bool) -> Int {
            var asks = 0
            pacer.tapped(action, status: status, running: running, ask: { asks += 1 })
            if action == .syncNow {
                XCTAssertTrue(pacer.manual(fromTap: true, status: status, askOnly: { asks += 100 }))
                asks += 1 // `ManualSync.run`'s `events()`
            }
            return asks
        }
        let rows: [(status: SyncStatus, running: Bool, pacerRound: Bool, serverWaiting: Bool, action: SyncTapAction)] = [
            (.synced, false, false, false, .syncNow),
            (.synced, true, false, false, .ignore),
            (.syncing, false, false, false, .ignore),
            (.synced, false, false, true, .showStatus),
            (.localOnly(.noAccount), false, false, false, .openSettings),
            (.accountMismatch, false, false, false, .openSettings),
        ]
        let actions: [SyncTapAction] = [.syncNow, .openSettings, .ignore, .showStatus]
        for row in rows {
            let action = ManualSync.tapAction(status: row.status, running: row.running, pacerRound: row.pacerRound,
                                              serverWaiting: row.serverWaiting)
            XCTAssertEqual(action, row.action, "\(row)")
            for outcome in actions {
                XCTAssertEqual(asksForOneTap(outcome, status: row.status, running: row.running), 1, "\(row) \(outcome)")
            }
        }
        for action in actions {
            XCTAssertEqual(EventFetchPacer.tapAsksEvents(action), action != .syncNow, "\(action)")
        }
        XCTAssertEqual(lines.filter { $0.contains(" tap ") }.count, rows.count * actions.count, "one line per tap")
    }

    /// 「今すぐ同期」 while the ink cannot sync (`.localOnly`, `.accountMismatch`, `.syncing`): the events once, no ink sync
    /// (false); otherwise the ink's sync (true), whose `events()` asks; ☁'s way (`fromTap`) is let through untouched.
    func testSettingsNowAsksOnlyEventsWhenInkCannotSync() {
        let pacer = makePacer(timing: Self.noFollowUps, isMac: true)
        for status: SyncStatus in [.localOnly(.noAccount), .localOnly(.restricted), .accountMismatch, .syncing] {
            var asks = 0
            XCTAssertFalse(pacer.manual(fromTap: false, status: status, askOnly: { asks += 1 }), "\(status)")
            XCTAssertEqual(asks, 1, "\(status)")
            XCTAssertEqual(EventRefresh.nextTrigger, .now)
            EventRefresh.nextTrigger = nil
        }
        for status: SyncStatus in [.synced, .pending, .offline, .error(.permission)] {
            var asks = 0
            XCTAssertTrue(pacer.manual(fromTap: false, status: status, askOnly: { asks += 1 }), "\(status)")
            XCTAssertEqual(asks, 0, "\(status): ManualSync.run's events() asks")
            XCTAssertEqual(EventRefresh.nextTrigger, .now)
            EventRefresh.nextTrigger = nil
        }
        var asks = 0
        XCTAssertTrue(pacer.manual(fromTap: true, status: .localOnly(.noAccount), askOnly: { asks += 1 }))
        XCTAssertEqual(asks, 0)
        XCTAssertNil(EventRefresh.nextTrigger, "☁'s way: tapped set it")
        XCTAssertEqual(lines("now events localOnly").count, 2)
        XCTAssertEqual(lines("now events mismatch").count, 1)
        XCTAssertEqual(lines("now events syncing").count, 1)
        XCTAssertEqual(lines("now sync").count, 4)
    }

    /// The finger's writes go through to the model; `expect` before each, and `report` (the pacer's `wrote()` and the kind)
    /// only for a write that came back: the moved event's calendar, the copy's, and the deleted event's read before the
    /// delete. A write that throws reports nothing and is thrown again (MQ13).
    func testWriteWatchForwardsAndReportsOnlyWritesThatReturned() throws {
        let fake = EventDragFakeModel()
        var lifted = EventDragFixture.facts("a", start: EventDragFixture.at(7, 600), end: EventDragFixture.at(7, 660))
        lifted.calendarId = "cal-google"
        let other = EventDragFixture.facts("b", start: EventDragFixture.at(8, 600), end: EventDragFixture.at(8, 660))
        fake.store = [lifted.layoutId: lifted, other.layoutId: other]
        fake.revision = 7
        var expects = 0
        var reports: [EventSourceCensus.SourceKind] = []
        var eventKinds: [String] = []
        let watch = EventWriteWatch(inner: fake,
                                    kindOfCalendar: { $0 == "cal-google" ? .caldavOther : .icloud },
                                    kindOfEvent: { id in
                                        eventKinds.append(id)
                                        return fake.store[id] == nil ? .unknown : .exchange
                                    },
                                    expect: { expects += 1 },
                                    report: { reports.append($0) })
        let model: any EventDragModel = watch
        XCTAssertEqual(model.revision, 7)
        XCTAssertEqual(model.facts(eventId: other.layoutId), other)
        XCTAssertEqual(fake.factsCalls, 1)
        XCTAssertEqual(model.find(id: other.layoutId, near: other.start), other)
        XCTAssertEqual(expects, 0, "reads expect nothing")

        let start = EventDragFixture.at(7, 720)
        let moved = try model.move(eventId: lifted.layoutId, expected: lifted, start: start, end: start.addingTimeInterval(3600))
        XCTAssertEqual(fake.moves.count, 1)
        XCTAssertNotNil(fake.store[moved])
        XCTAssertEqual(reports, [.caldavOther], "the moved event's calendar")
        XCTAssertEqual(expects, 1)

        fake.moveError = EventWriteError.eventNotFound
        XCTAssertThrowsError(try model.move(eventId: other.layoutId, expected: other, start: start, end: start)) { error in
            XCTAssertEqual(error as? EventWriteError, .eventNotFound)
        }
        XCTAssertEqual(reports, [.caldavOther], "a move that threw reports nothing")
        XCTAssertEqual(expects, 2)

        let copy = try model.duplicate(eventId: other.layoutId)
        XCTAssertEqual(fake.duplicates, [other.layoutId])
        XCTAssertEqual(copy.written.calendarId, other.calendarId)
        XCTAssertEqual(reports, [.caldavOther, .icloud], "the copy's calendar")
        XCTAssertThrowsError(try model.duplicate(eventId: "gone@0"))
        XCTAssertEqual(reports.count, 2, "a duplicate that threw reports nothing")

        try model.delete(eventId: other.layoutId, span: .thisEvent)
        XCTAssertEqual(fake.deletes.map(\.id), [other.layoutId])
        XCTAssertEqual(reports, [.caldavOther, .icloud, .exchange], "the kind read before the delete took it")
        XCTAssertEqual(eventKinds, [other.layoutId])
        XCTAssertEqual(expects, 5)
    }
}

/// What the pacer asks, counted (`EventSourceAsking`; the screen's model in the app). `reloads` stays 0: asking never reads
/// the events again. `revision` is only moved by the tests (the pacer never reads it).
@MainActor
final class EventSourceStandIn: EventSourceAsking {
    var canAskSources = true
    var revision = 0
    private(set) var asked = 0
    private(set) var reloads = 0

    func askSources() {
        asked += 1
    }
}
