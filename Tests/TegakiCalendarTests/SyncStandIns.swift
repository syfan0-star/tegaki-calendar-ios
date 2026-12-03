import Foundation
import InkModel
import Network
import XCTest
@testable import TegakiCalendar

// 1.4.5 (docs/R1_4_5_CONTRACT.md §5, §5.4; role Y): the stand-ins of the new sync parts and the engine they run over,
// shared by LeaveSenderTests, ScreenLeaveOrderTests, ForegroundPacerTests, NetworkWatchTests and SyncTimeLogEngineTests.
// No real sleep, no real network, no background time, no iCloud: a live `SyncEngine` over `InMemoryCloudDatabase` with
// `TestSleeper` for the engine's waits (as SyncEngineTests), `TickerStandIn` for the pacer's own clock, `PathMonitorStandIn`
// for `NWPathMonitor`, `PowerStandIn` and `BackgroundTimeStandIn`. `TestSleeper`'s cautions hold (docs/R1_2_3.md §4.3):
// one `advance()` at a time, never while the fake has an operation paused; the same for `TickerStandIn`.

/// The time the engine and the pacer read (one clock for both, as on a device).
@MainActor
final class SyncClockStandIn {
    var now: Date
    /// P3: the engine's clock this far ahead of the pacer's, so every round trip's pull ends (`lastSyncAt`) that long after
    /// the tick that started it.
    var engineLead: TimeInterval = 0

    init(now: Date) {
        self.now = now
    }
}

/// A live engine over a temporary store, the fake database and `TestSleeper`, as SyncEngineTests makes it (that file's
/// helpers are private), with the same helpers.
@MainActor
final class EngineRig {
    static let start = Date(timeIntervalSince1970: 1_760_150_500)

    let directory: URL
    let store: InkPageStore
    let stateStore: SyncStateStore
    let db = InMemoryCloudDatabase()
    let sleeper = TestSleeper()
    let clock = SyncClockStandIn(now: EngineRig.start)
    private(set) var engine: SyncEngine!

    var now: Date {
        get { clock.now }
        set { clock.now = newValue }
    }

    init(_ name: String) throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(name)-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        store = InkPageStore(directory: directory)
        stateStore = SyncStateStore(fileURL: store.stateFileURL)
        let sleeper = self.sleeper
        let clock = self.clock
        engine = SyncEngine(store: store, stateStore: stateStore, database: db,
                            clock: { [weak clock] in
                                guard let clock else { return EngineRig.start }
                                return clock.now.addingTimeInterval(clock.engineLead)
                            },
                            sleep: { await sleeper.sleep($0) })
        let made: SyncEngine = engine
        sleeper.settle = { [weak made] in await made?.waitUntilIdle() }
    }

    func tearDown() {
        engine?.onRemoteUpdate = nil
        engine?.onRemoteDelete = nil
        try? FileManager.default.removeItem(at: directory)
    }

    var status: SyncStatus { engine.snapshot.status }

    func stroke(_ id: String, t: Int = 1_760_000_001_000) -> InkStroke {
        let points = (0..<3).map { i in
            InkPoint(x: CGFloat(10 + i * 5), y: CGFloat(20 + i), dtMs: i * 8, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5, azimuth: 0, altitude: .pi / 2)
        }
        return InkStroke(id: id, cell: .grid, tool: .pen, color: "#1f2937", t: t, points: points)
    }

    func page(_ id: String, _ strokeIds: [String]) -> InkPage {
        var page = InkPage.empty(pageId: id)
        for (index, strokeId) in strokeIds.enumerated() {
            page.add(stroke(strokeId, t: 1_760_000_001_000 + index))
        }
        return page
    }

    /// A record as another device would send it (never saved: no change tag).
    func record(_ page: InkPage) throws -> CloudRecord {
        try InkPageRecord.make(page, seen: nil)
    }

    func storedIds(_ name: String) throws -> Set<String> {
        Set(try InkPageRecord.page(from: XCTUnwrap(db.records[name], "record \(name)")).liveStrokeIds)
    }

    func count(_ op: InMemoryCloudDatabase.Operation) -> Int {
        db.calls.filter { $0 == op }.count
    }

    func calls(since mark: Int) -> [InMemoryCloudDatabase.Operation] {
        Array(db.calls[mark...])
    }

    func startSynced(file: StaticString = #filePath, line: UInt = #line) async {
        engine.start()
        await engine.waitUntilIdle()
        XCTAssertEqual(status, .synced, file: file, line: line)
    }

    /// Lets the 1.5 s debounce pass and the push finish.
    func flushDebounce() async {
        await engine.waitUntilIdle()
        await sleeper.advance()
        await engine.waitUntilIdle()
    }

    /// Yields until `condition` holds (work paused inside the fake), as SyncEngineTests' `waitUntil`.
    func waitUntil(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<4000 {
            if condition() { return }
            await Task.yield()
        }
        let deadline = Date().addingTimeInterval(5)
        while Date() < deadline {
            if condition() { return }
            try? await Task.sleep(nanoseconds: 1_000_000)
        }
        if condition() { return }
        XCTFail("timed out", file: file, line: line)
    }
}

/// `UIApplication`'s background time for `LeaveSender` (§5): ids from 101, what was begun and ended, how often the time
/// left was read, and the number of the fake's calls at each begin and end (K1, L18).
@MainActor
final class BackgroundTimeStandIn {
    /// False: `begin` gives no time (`.invalid`, K3).
    var gives = true
    /// True: the expiry handler is called inside `begin`, before the id is returned (K7).
    var expireInsideBegin = false
    var remaining: TimeInterval? = 29.9
    /// The fake's call count (set by the test).
    var callCount: () -> Int = { 0 }

    private(set) var begins: [String] = []
    private(set) var ends: [Int] = []
    private(set) var given: [Int] = []
    private(set) var remainingReads = 0
    private(set) var callsAtBegin: [Int] = []
    private(set) var callsAtEnd: [Int] = []
    private var handlers: [(id: Int, handler: @MainActor () -> Void)] = []
    private var nextId = 100

    var time: LeaveSender.BackgroundTime {
        LeaveSender.BackgroundTime(
            begin: { [weak self] name, onExpire in self?.begin(name, onExpire) },
            end: { [weak self] id in self?.end(id) },
            remaining: { [weak self] in
                guard let self else { return nil }
                self.remainingReads += 1
                return self.remaining
            }
        )
    }

    private func begin(_ name: String, _ onExpire: @escaping @MainActor () -> Void) -> Int? {
        begins.append(name)
        callsAtBegin.append(callCount())
        guard gives else {
            onExpire() // UIKit calls the handler at once when it cannot give time (§3.1)
            return nil
        }
        nextId += 1
        let id = nextId
        given.append(id)
        handlers.append((id: id, handler: onExpire))
        if expireInsideBegin {
            onExpire()
        }
        return id
    }

    private func end(_ id: Int) {
        ends.append(id)
        callsAtEnd.append(callCount())
    }

    /// The time runs out: the handler of the latest time given.
    func expire() {
        handlers.last?.handler()
    }
}

/// `PowerState` with switches (§5).
@MainActor
final class PowerStandIn {
    var lowPower = false
    var hot = false

    var state: PowerState {
        PowerState(lowPowerMode: { [weak self] in self?.lowPower ?? false }, hot: { [weak self] in self?.hot ?? false })
    }
}

/// A stand-in for `NWPathMonitor` (not for `NetworkWatching`, 第 4 版): counts its starts and cancels, reports only what the
/// test sends (on the main thread), and nothing after a cancel, even when started again (0j-10).
final class PathMonitorStandIn: PathMonitoring {
    var onPath: (@Sendable (_ status: NWPath.Status, _ expensive: Bool, _ constrained: Bool) -> Void)?
    private(set) var starts = 0
    private(set) var cancels = 0
    private var cancelled = false

    func start(queue: DispatchQueue) {
        starts += 1
    }

    func cancel() {
        cancels += 1
        cancelled = true
    }

    /// A path report (the first is the state at start, the next ones the changes).
    func send(_ status: NWPath.Status, expensive: Bool = false, constrained: Bool = false) {
        guard starts > 0, !cancelled else { return }
        onPath?(status, expensive, constrained)
    }
}

/// `NetworkWatch(makeMonitor:)`'s maker: keeps every monitor it made (N10 counts them).
final class PathMonitorMaker {
    private(set) var made: [PathMonitorStandIn] = []

    func make() -> any PathMonitoring {
        let monitor = PathMonitorStandIn()
        made.append(monitor)
        return monitor
    }

    var last: PathMonitorStandIn? { made.last }

    /// `NetworkWatch`'s `toMain` in the tests: the stand-in reports on the main thread, so the job runs at once.
    static func onMainNow(_ job: @escaping @MainActor @Sendable () -> Void) {
        MainActor.assumeIsolated(job)
    }
}

/// The pacer's clock (§5, 第 4 版): every `sleep` records its length and its due time and parks; waking one moves the
/// clock to its due time and returns only once the woken task is back on the main actor and counted by the pacer again
/// (as `TestSleeper`'s landing); `advance(by:)` wakes every sleep due by then, earliest first, with `settle` after each.
@MainActor
final class TickerStandIn {
    let clock: SyncClockStandIn
    /// Run after each woken sleep in `advance(by:)` (the tests set the pacer's `settle()` and the engine's `waitUntilIdle()`).
    var settle: @MainActor () async -> Void = {}
    private(set) var recorded: [TimeInterval] = []

    private struct Parked {
        let due: Date
        let order: Int
        let continuation: CheckedContinuation<Void, Never>
    }

    private var parked: [Parked] = []
    private var order = 0
    private var landing: CheckedContinuation<Void, Never>?

    init(clock: SyncClockStandIn) {
        self.clock = clock
    }

    var waiting: Int { parked.count }

    /// When the earliest parked sleep is due.
    var nextDue: Date? {
        earliestIndex.map { parked[$0].due }
    }

    func sleep(_ seconds: TimeInterval) async {
        recorded.append(seconds)
        order += 1
        let mine = order
        let due = clock.now.addingTimeInterval(seconds)
        await withCheckedContinuation { continuation in
            parked.append(Parked(due: due, order: mine, continuation: continuation))
        }
        let landed = landing
        landing = nil
        landed?.resume()
    }

    /// Wakes the earliest sleep (the clock at its due time when that is later), after `settle` has let every task just
    /// started reach its sleep; no settle after it. False when none is parked.
    @discardableResult
    func wakeNext() async -> Bool {
        await settle()
        guard let index = earliestIndex else { return false }
        let item = parked.remove(at: index)
        if item.due > clock.now { clock.now = item.due }
        await withCheckedContinuation { (landed: CheckedContinuation<Void, Never>) in
            landing = landed
            item.continuation.resume()
        }
        return true
    }

    /// The clock forward by `seconds`, every sleep due by then woken in order with `settle` after each (and before the
    /// first, so a task started just now has reached its sleep: a spawned task first runs on a later turn).
    func advance(by seconds: TimeInterval) async {
        let target = clock.now.addingTimeInterval(seconds)
        await settle()
        while let index = earliestIndex, parked[index].due <= target {
            await wakeNext()
            await settle()
        }
        if target > clock.now { clock.now = target }
    }

    private var earliestIndex: Int? {
        parked.indices.min { (parked[$0].due, parked[$0].order) < (parked[$1].due, parked[$1].order) }
    }
}
