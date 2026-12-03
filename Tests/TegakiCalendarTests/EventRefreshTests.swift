import EventKit
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.5, §5.4 EventRefreshTests; 0j-13): ☁ and 「今すぐ同期」 ask iOS to fetch the calendars
/// (`EventStoreModel.refreshFromSources()`). The pure part (`EventRefresh.run`) is given closures to count (no EventKit is
/// asked: the XCTest host has no calendar permission), and the watcher of the first `.EKEventStoreChanged` its own
/// `NotificationCenter`, clock and sleep (`ParkedSleepStandIn`), so nothing waits real seconds. Tests 148–151 (E1–E4). E4
/// reads the time log, so `SyncTimeLog` is reset and enabled in `setUp` and reset in `tearDown` (§5). The centre is a
/// `CountingNotificationCenter` (the D1 review): E4 counts the observers the watcher has on it, so a `stop()` that forgot
/// `removeObserver` fails, and E2 sees that the watcher makes none while the time log is off (the App Store build).
@MainActor
final class EventRefreshTests: XCTestCase {
    private var center: CountingNotificationCenter!
    private var now = Date(timeIntervalSince1970: 1_760_150_500)
    private var sleeps: ParkedSleepStandIn!
    private var watch: EventRefresh.ChangeWatch!

    override func setUp() async throws {
        SyncTimeLog.resetForTests()
        SyncTimeLog.enable(true)
        center = CountingNotificationCenter()
        sleeps = ParkedSleepStandIn()
        let sleeps: ParkedSleepStandIn = self.sleeps
        watch = EventRefresh.ChangeWatch(center: center, clock: { [weak self] in self?.now ?? .distantPast },
                                         sleep: { await sleeps.sleep($0) })
    }

    override func tearDown() async throws {
        watch?.stop()
        sleeps?.wakeAll()
        watch = nil
        sleeps = nil
        center = nil
        SyncTimeLog.resetForTests()
    }

    private func logLines() -> [String] {
        SyncTimeLog.text.split(separator: "\n").map(String.init)
    }

    private func lines(containing token: String) -> [String] {
        logLines().filter { $0.contains(token) }
    }

    private func changed() {
        center.post(name: .EKEventStoreChanged, object: nil)
    }

    /// Yields until `condition` holds (the watcher's timer is a task that starts on a later turn; a cancelled sleep wakes
    /// on a later turn too).
    private func waitUntil(_ condition: () -> Bool, file: StaticString = #filePath, line: UInt = #line) async {
        for _ in 0..<2000 {
            if condition() { return }
            await Task.yield()
        }
        XCTFail("timed out", file: file, line: line)
    }

    /// 148 (E1): without the permission to read, and in screenshot mode, iOS is not asked and nothing is read again, logged
    /// or watched.
    func testNoPermissionOrScreenshotAsksNothing() {
        for (canRead, screenshot) in [(false, false), (false, true), (true, true)] {
            var refreshed = 0
            var reloaded = 0
            let asked = EventRefresh.run(canRead: canRead, screenshot: screenshot, refresh: { refreshed += 1 },
                                         reload: { reloaded += 1 }, watch: watch)
            XCTAssertFalse(asked, "canRead=\(canRead) screenshot=\(screenshot)")
            XCTAssertEqual(refreshed, 0)
            XCTAssertEqual(reloaded, 0)
            XCTAssertFalse(watch.isWatching)
        }
        XCTAssertEqual(lines(containing: "events"), [])
        XCTAssertEqual(sleeps.recorded, [])
        XCTAssertEqual(center.observerCounts, [0, 0, 0], "no observer either")
    }

    /// 149 (E2): with the permission: `refresh` once, then `reload` once; `events refresh` logged and the watcher started
    /// (one observer, one 60 s sleep). With the time log off (an App Store build, the D1 review) iOS is asked and the events
    /// read again just the same, but no observer is added and no 60 s task sleeps.
    func testPermissionRefreshesThenReloads() async {
        var order: [String] = []
        let asked = EventRefresh.run(canRead: true, screenshot: false, refresh: { order.append("refresh") },
                                     reload: { order.append("reload") }, watch: watch)
        XCTAssertTrue(asked)
        XCTAssertEqual(order, ["refresh", "reload"])
        XCTAssertEqual(lines(containing: "events refresh").count, 1)
        XCTAssertTrue(watch.isWatching)
        XCTAssertEqual(center.liveObservers, 1)
        await waitUntil { sleeps.waiting == 1 }
        XCTAssertEqual(sleeps.recorded, [EventRefresh.watchLimit])
        XCTAssertEqual(EventRefresh.watchLimit, 60)

        // The time log off: the same refresh and reload, nothing watched.
        watch.stop()
        await waitUntil { sleeps.waiting == 0 }
        XCTAssertEqual(center.liveObservers, 0)
        SyncTimeLog.enable(false)
        let added = center.added
        order = []
        XCTAssertTrue(EventRefresh.run(canRead: true, screenshot: false, refresh: { order.append("refresh") },
                                       reload: { order.append("reload") }, watch: watch))
        XCTAssertEqual(order, ["refresh", "reload"])
        XCTAssertFalse(watch.isWatching)
        XCTAssertEqual(center.added, added, "no observer while the time log is off")
        XCTAssertEqual(center.liveObservers, 0)
        for _ in 0..<20 { await Task.yield() }
        XCTAssertEqual(sleeps.recorded, [EventRefresh.watchLimit], "no 60 s task while the time log is off")
        XCTAssertEqual(sleeps.waiting, 0)
        changed()
        SyncTimeLog.enable(true)
        XCTAssertEqual(lines(containing: "events").count, 1, "only the first refresh's line")
    }

    /// 150 (E3): `EventStoreModel(defaults:screenshot:)` can still be made (the frozen EventStoreModelSpanTests' assumption;
    /// its text is not read: r15 adds arguments to the init), and `refreshFromSources` has the shape `ManualSync.run` takes.
    func testModelCanStillBeMade() throws {
        let suite = "EventRefreshTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = EventStoreModel(defaults: defaults, screenshot: true)
        let events: @MainActor () -> Void = model.refreshFromSources
        _ = events
        XCTAssertEqual(model.status, .fullAccess)
    }

    /// 151 (E4): after `events refresh`, the first `.EKEventStoreChanged` writes one `events changed +Ns` line (a second
    /// does not); a change later than 60 s writes none; two refreshes in a row leave one observer (one change, one line);
    /// the watcher is gone once its 60 s have passed. The observers are counted on the centre (the D1 review): every
    /// observer the watcher adds is removed once, and there is never more than one, so a `stop()` (or a heard change, or
    /// the end of the 60 s) that left its observer on the centre fails here, not only the log's lines.
    func testFirstChangeAfterARefreshIsLoggedOnce() async {
        EventRefresh.run(canRead: true, screenshot: false, refresh: {}, reload: {}, watch: watch)
        XCTAssertEqual(center.observerCounts, [1, 0, 1], "added, removed, live")
        now = now.addingTimeInterval(3.2)
        changed()
        XCTAssertEqual(lines(containing: "events changed"), lines(containing: "events changed +3.2s"))
        XCTAssertEqual(lines(containing: "events changed").count, 1)
        XCTAssertFalse(watch.isWatching, "heard once, then gone")
        XCTAssertEqual(center.observerCounts, [1, 1, 0], "the heard change removed its observer")
        changed()
        XCTAssertEqual(lines(containing: "events changed").count, 1, "a second change writes nothing")
        await waitUntil { sleeps.cancelled == 1 && sleeps.waiting == 0 }

        // Later than 60 s: nothing.
        EventRefresh.run(canRead: true, screenshot: false, refresh: {}, reload: {}, watch: watch)
        XCTAssertEqual(center.observerCounts, [2, 1, 1])
        now = now.addingTimeInterval(61)
        changed()
        XCTAssertEqual(lines(containing: "events changed").count, 1)
        XCTAssertFalse(watch.isWatching)
        XCTAssertEqual(center.observerCounts, [2, 2, 0])

        // Two refreshes in a row: one observer, one line for one change.
        EventRefresh.run(canRead: true, screenshot: false, refresh: {}, reload: {}, watch: watch)
        XCTAssertEqual(center.observerCounts, [3, 2, 1])
        EventRefresh.run(canRead: true, screenshot: false, refresh: {}, reload: {}, watch: watch)
        XCTAssertEqual(center.observerCounts, [4, 3, 1], "the second refresh removed the first one's observer (stop)")
        XCTAssertEqual(lines(containing: "events refresh").count, 4)
        now = now.addingTimeInterval(1)
        changed()
        XCTAssertEqual(lines(containing: "events changed").count, 2)
        XCTAssertEqual(lines(containing: "events changed +1.0s").count, 1)
        XCTAssertEqual(center.observerCounts, [4, 4, 0])
        changed()
        XCTAssertEqual(lines(containing: "events changed").count, 2)

        // The 60 s pass without a change: the observer goes, and a change after it writes nothing.
        EventRefresh.run(canRead: true, screenshot: false, refresh: {}, reload: {}, watch: watch)
        XCTAssertTrue(watch.isWatching)
        XCTAssertEqual(center.observerCounts, [5, 4, 1])
        await waitUntil { sleeps.cancelled == 4 && sleeps.waiting == 1 }
        sleeps.wakeAll()
        await watch.settle()
        XCTAssertFalse(watch.isWatching, "gone after 60 s")
        XCTAssertEqual(center.observerCounts, [5, 5, 0], "the end of the 60 s removed its observer")
        now = now.addingTimeInterval(2)
        changed()
        XCTAssertEqual(lines(containing: "events changed").count, 2)
    }
}

/// A `NotificationCenter` that counts the block observers added to it and the ones removed by their token (E2, E4; the D1
/// review). `liveObservers` is the number added and not yet removed: the watcher must never leave one behind. The counts are
/// read and written on the main actor only (the tests and the watcher are `@MainActor`), hence `@unchecked Sendable`, the
/// conformance `NotificationCenter` has.
final class CountingNotificationCenter: NotificationCenter, @unchecked Sendable {
    private(set) var added = 0
    private(set) var removed = 0
    private var live = Set<ObjectIdentifier>()

    /// Added and not yet removed.
    var liveObservers: Int {
        live.count
    }

    /// `[added, removed, live]`, for one assertion.
    var observerCounts: [Int] {
        [added, removed, live.count]
    }

    override func addObserver(forName name: NSNotification.Name?, object obj: Any?, queue: OperationQueue?,
                              using block: @escaping @Sendable (Notification) -> Void) -> NSObjectProtocol {
        let token = super.addObserver(forName: name, object: obj, queue: queue, using: block)
        added += 1
        live.insert(ObjectIdentifier(token))
        return token
    }

    override func removeObserver(_ observer: Any) {
        if live.remove(ObjectIdentifier(observer as AnyObject)) != nil {
            removed += 1
        }
        super.removeObserver(observer)
    }
}
