import Foundation
import Layout

// 1.8 (docs/R1_8_CONTRACT.md §3.11; role B): nothing over the paper changes its height while someone writes. PencilKit ends a line at the
// moment its canvas gets another place or size, so the all-day band (its writable row, its lanes and the row of the old handwriting) keeps
// the height it has from the moment a pen comes down, on the paper or on the band, until `InkCanvasView.settleDelay` after the last
// one lifted. What waited comes then, once. The band's own pen alone did not cover the paper's: a line low in the band makes the
// row grow 0.3 s after its pen lifted, when the pen may be writing on the paper already.
//
// It hears of the touches from the window's watch (`PencilRecency.onChange`); the frozen canvas is not asked. A pen that comes down
// changes nothing on the screen: only a rest that something waited for draws it again.
@MainActor
final class WritingHold: ObservableObject {
    /// A finger (or a pointer) writes: 「指でも書く」, not read only. The Pencil always counts.
    var fingerWrites: () -> Bool = { false }
    /// The heights may follow again (before the screen is drawn again).
    var onRest: () -> Void = {}

    private var down: Set<Int> = []
    private var settling = false
    private var generation = 0
    private var waits = false
    private var lanes: (days: [DayKey], count: Int)?
    private var settle: Task<Void, Never>?
    private let sleep: @MainActor (TimeInterval) async -> Void

    init(sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }) {
        self.sleep = sleep
    }

    /// A line is being written, or was a moment ago.
    var isHeld: Bool { !MUT("RF-67") && (!down.isEmpty || settling) }

    /// One change of the window's touches.
    func receive(_ change: PencilRecencyObserver.Change) {
        switch change {
        case .began(let id, let kind, _, _):
            guard kind == .pencil || fingerWrites() else { return }
            down.insert(id)
            settling = false
            generation += 1
        case .moved:
            break
        case .ended(let id, _, _, _, _):
            guard down.remove(id) != nil, down.isEmpty else { return }
            settling = true
            generation += 1
            let generation = generation
            settle = Task { @MainActor [weak self] in
                guard let sleep = self?.sleep else { return }
                await sleep(InkCanvasView.settleDelay)
                guard let self, self.generation == generation else { return }
                self.rest()
            }
        }
    }

    /// Another window: no touch of the last one lifts here.
    func reset() {
        guard isHeld else { return }
        down = []
        generation += 1
        rest()
    }

    /// Something keeps the height it had: the screen is drawn again at the rest.
    func wait() { waits = true }

    /// The lanes the band takes its height for: `count`, or the count the same days had when the pen came down.
    func laneCount(of days: [DayKey], now count: Int) -> Int {
        if isHeld, let lanes, lanes.days == days {
            if lanes.count != count { wait() }
            return lanes.count
        }
        lanes = (days, count)
        return count
    }

    /// The end of the wait (the tests).
    func settled() async { await settle?.value }

    private func rest() {
        settling = false
        onRest()
        guard waits else { return }
        waits = false
        objectWillChange.send()
    }
}
