import Foundation

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §2.1, §3.2 gate 5, 0j-46): what the power gate of `ForegroundPacer`'s periodic fetch
/// reads. Read on every tick (no notification is observed: a stopped clock sleeps one interval and reads again). Low Data
/// Mode is `NetworkState.constrained`, not here. The tests hand a `PowerStandIn`'s value.
struct PowerState {
    /// The real one is `ProcessInfo.isLowPowerModeEnabled`.
    var lowPowerMode: () -> Bool
    /// The real one is `ProcessInfo.thermalState` at `.serious` or above.
    var hot: () -> Bool

    static let live = PowerState(
        lowPowerMode: { ProcessInfo.processInfo.isLowPowerModeEnabled },
        hot: {
            switch ProcessInfo.processInfo.thermalState {
            case .serious, .critical:
                return true
            default:
                return false
            }
        }
    )
}
