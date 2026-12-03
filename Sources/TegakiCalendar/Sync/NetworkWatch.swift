import Foundation
import Network

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.3, 0j-10): the network as `ForegroundPacer` sees it.
struct NetworkState: Equatable {
    var reachable: Bool
    /// `NWPath.isExpensive` (cellular, a personal hotspot): the periodic fetch waits 60 s instead of 30.
    var expensive: Bool
    /// `NWPath.isConstrained` (Low Data Mode): no periodic fetch.
    var constrained: Bool

    /// Pure (N11, 第 4 版): `.satisfied` and `.requiresConnection` (satisfiable: "a connection attempt will trigger network
    /// attachment", Network's path.h:57) are reachable; `.unsatisfied` is not.
    static func from(status: NWPath.Status, expensive: Bool, constrained: Bool) -> NetworkState {
        let reachable: Bool
        switch status {
        case .satisfied, .requiresConnection:
            reachable = true
        case .unsatisfied:
            reachable = false
        @unknown default:
            reachable = false
        }
        return NetworkState(reachable: reachable, expensive: expensive, constrained: constrained)
    }

    /// `up wifi`, `up cell low`, `down` (the time log's words).
    var logWords: String {
        guard reachable else { return "down" }
        return "up " + (expensive ? "cell" : "wifi") + (constrained ? " low" : "")
    }
}

/// What `ForegroundPacer` needs from the network watch: the changes, the state now, a start.
@MainActor
protocol NetworkWatching: AnyObject {
    var onChange: ((NetworkState) -> Void)? { get set }
    /// nil before the first report ("not known": the pacer's gate 4 is open).
    var current: NetworkState? { get }
    /// However often it is called, one monitor; it is never cancelled (0j-10).
    func start()
    // MUTATION MN6: the background's cancel (ForegroundPacer.resignedActive calls it)
    func stop()
}

/// The part of `NWPathMonitor` `NetworkWatch` uses (第 4 版). The real one is `SystemPathMonitor`; the tests hand a
/// `PathMonitorStandIn` (a stand-in for `NWPathMonitor`, not for `NetworkWatching`) that counts what was made, started and
/// cancelled and reports nothing after a cancel (a cancelled monitor is taken as one that cannot start again, 0j-10).
protocol PathMonitoring: AnyObject {
    /// Called on the queue given to `start(queue:)` with every path: the first when it starts, then on every change.
    var onPath: (@Sendable (_ status: NWPath.Status, _ expensive: Bool, _ constrained: Bool) -> Void)? { get set }
    func start(queue: DispatchQueue)
    func cancel()
}

/// `NWPathMonitor` behind `PathMonitoring`.
final class SystemPathMonitor: PathMonitoring, @unchecked Sendable {
    /// Set once, before `start(queue:)` (which hands it to the monitor).
    var onPath: (@Sendable (_ status: NWPath.Status, _ expensive: Bool, _ constrained: Bool) -> Void)?
    private let monitor = NWPathMonitor()

    func start(queue: DispatchQueue) {
        let report = onPath
        monitor.pathUpdateHandler = { path in
            report?(path.status, path.isExpensive, path.isConstrained)
        }
        monitor.start(queue: queue)
    }

    func cancel() {
        monitor.cancel()
    }
}

/// 1.4.5 (§3.3, 0j-10): one path monitor for the life of the process, on its own queue, started once and never cancelled
/// (a cancelled `NWPathMonitor` is taken as one that cannot be started again: Network's path_monitor.h says nothing of a
/// start after a cancel). Every report is turned into a `NetworkState` (`NetworkState.from`) and handed to the main actor
/// (`current`, then `onChange`). It only passes the news on: waiting 2 s and starting a round trip is `ForegroundPacer`'s.
@MainActor
final class NetworkWatch: NetworkWatching {
    var onChange: ((NetworkState) -> Void)?
    private(set) var current: NetworkState?

    private let makeMonitor: () -> any PathMonitoring
    private let toMain: (@escaping @MainActor @Sendable () -> Void) -> Void
    private var monitor: (any PathMonitoring)?
    private let queue = DispatchQueue(label: "com.syfan0.tegakicalendar.network-watch")
    // MUTATION MN6: set by stop(), cleared when start() starts the same monitor again
    private var stopped = false

    /// The tests (ForegroundPacerTests, NetworkWatchTests) hand a `PathMonitorStandIn` maker and a `toMain` that runs the
    /// job at once on the main actor (the stand-in reports on the main thread), then wait for the pacer's `settle()`.
    init(makeMonitor: @escaping () -> any PathMonitoring = { SystemPathMonitor() },
         toMain: @escaping (@escaping @MainActor @Sendable () -> Void) -> Void = NetworkWatch.onMainQueue) {
        self.makeMonitor = makeMonitor
        self.toMain = toMain
    }

    func start() {
        // MUTATION MN6: a monitor cancelled in the background is started again (the same one)
        if let monitor, stopped { stopped = false; monitor.start(queue: queue); return }
        guard monitor == nil else { return }
        let made = makeMonitor()
        let toMain = self.toMain
        made.onPath = { [weak self] status, expensive, constrained in
            let state = NetworkState.from(status: status, expensive: expensive, constrained: constrained)
            let watch = self
            toMain { watch?.heard(state) }
        }
        monitor = made
        made.start(queue: queue)
    }

    // MUTATION MN6: the monitor cancelled in the background (ForegroundPacer.resignedActive)
    func stop() { monitor?.cancel(); stopped = monitor != nil }

    private func heard(_ state: NetworkState) {
        current = state
        onChange?(state)
    }

    /// The real `toMain`: the main queue, then the main actor.
    nonisolated static func onMainQueue(_ job: @escaping @MainActor @Sendable () -> Void) {
        DispatchQueue.main.async {
            MainActor.assumeIsolated(job)
        }
    }
}
