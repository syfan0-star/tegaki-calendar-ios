import Layout
import SwiftUI
import TipKit

// 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.16 11, 0r-38, R19, RF-25; role F, int3): the one-time tip (TipKit). A press opens;
// with 「指でも書く」 off, holding a moment and pulling up turns the slab over (without the hold the paper scrolls, so the words name
// it). While it is offered one slab on the screen tilts and comes back once, so it is plain what "it" is. It waits for a calm paper,
// goes when a card opens, by its × or after `ReliefTipGuide.shown`, and is never offered again. Never in the screenshot procedure and the
// UI tests (`Tips.hideAllTipsForTesting()` at the screenshot procedure's entrance, role S; `mayShow` here).

struct ReliefTip: Tip {
    /// 「指でも書く」 when the tip was made: a finger pulled up writes then, so only the press is told.
    var fingerWrites: Bool

    /// One tip whatever its words: seen with one, it is not offered with the other.
    var id: String { "relief.card" }

    static var pressWords: String { L.text("relief.tip.press") }
    static func pullWords(fingerWrites: Bool) -> String? { fingerWrites || !ReliefFeatures.stopUp ? nil : L.text("relief.tip.pull") }

    var title: Text { Text(verbatim: Self.pressWords) }
    var message: Text? { Self.pullWords(fingerWrites: fingerWrites).map { Text(verbatim: $0) } }
    var image: Image? { Image(systemName: "hand.tap") }

    var options: [any TipOption] {
        [Tips.MaxDisplayCount(1), Tips.IgnoresDisplayFrequency(true)]
    }

    /// The tip may be shown: slabs are on the paper, not in screenshot mode, not in a test's host.
    static func mayShow(drawn: Bool, screenshot: Bool, testHost: Bool) -> Bool {
        drawn && !screenshot && !testHost
    }
}

/// When the tip is offered, once for good.
@MainActor
final class ReliefTipGuide: ObservableObject {
    @Published private(set) var tip: ReliefTip?
    /// The paper has been calm this long before the tip comes, and the tip stays this long (s)【仮】.
    static let wait: TimeInterval = 2
    static let shown: TimeInterval = 9
    /// Looks at the calm this often while something is in the way, at most so many times.
    static let tries = 20

    private var finished = false
    var sleep: (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) }
    /// TipKit's answer: not shown before, on this device (`Tips.configure` reads its store the first time).
    var isNew: (ReliefTip) async -> Bool = { tip in
        try? Tips.configure()
        for _ in 0..<10 {
            if tip.shouldDisplay { return true }
            if case .invalidated = tip.status { return false }
            try? await Task.sleep(for: .milliseconds(100))
        }
        return false
    }
    var forget: (ReliefTip) -> Void = { tip in
        try? Tips.configure()
        tip.invalidate(reason: .actionPerformed)
    }

    /// Offers the tip when `calm` answers true and a slab shows (`place`: its rect on the window and its level), and tilts that slab.
    /// Ends with its task (the page changed, something covers the paper): the next calm begins again.
    func offer(fingerWrites: Bool, calm: () -> Bool, place: () -> (rect: CGRect, level: ReliefLevel)?, nod: (CGRect, ReliefLevel) -> Void) async {
        guard !finished, tip == nil else { return }
        for _ in 0..<Self.tries {
            await sleep(Self.wait)
            guard !Task.isCancelled, !finished else { return }
            guard calm(), let found = place() else { continue }
            let new = ReliefTip(fingerWrites: fingerWrites)
            guard await isNew(new) else {
                finished = true
                return
            }
            guard !Task.isCancelled, !finished, calm() else { return }
            tip = new
            nod(found.rect, found.level)
            await sleep(Self.shown)
            // Its time is over (or its page went): it was seen.
            end()
            return
        }
    }

    /// A card opened from a slab: who opens one needs no tip any more.
    func cardOpened() {
        end()
    }

    private func end() {
        guard !finished else { return }
        finished = true
        if let tip { forget(tip) } else { forget(ReliefTip(fingerWrites: false)) }
        tip = nil
    }
}

/// The tip over the bottom of the paper.
struct ReliefTipCard: View {
    @ObservedObject var guide: ReliefTipGuide

    /// Its widest (pt): on the iPad a small note, not a bar【仮】.
    static let width: CGFloat = 380

    var body: some View {
        ZStack {
            if let tip = guide.tip {
                TipView(tip)
                    .frame(maxWidth: Self.width)
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: guide.tip == nil)
    }
}

/// What a wait for the tip belongs to: another value begins it anew.
struct ReliefTipMoment: Equatable {
    var page: ReliefPageKey
    var covered: Bool
    var fingerWrites: Bool
    /// Slabs are on the paper (「立体のマス」 on).
    var drawn: Bool
}
