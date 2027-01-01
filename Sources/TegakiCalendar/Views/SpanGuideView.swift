import Layout
import SwiftUI

// 1.3 (docs/M7C_CONTRACT.md §3.14, §3.16, §8.1 N-4 … N-8; B_DESIGN.md §3.1 「初めての案内」): the first-time guide
// of the joined pages. The first time this device opens a kind joined sideways (week or day, the setting on), a
// small dark card at the top edge of the paper (right under the all-day band; at the bottom it would cover the
// day's free memo) tells how to slide to the next page: one finger with 「指でも書く」 off, two fingers with it on
// (a finger then writes). It goes after 8 seconds or at a touch, and comes once per device and kind
// (`AppSettings.spanGuideShown`, written once the card was seen: its 8 seconds or a touch, not a sheet or a question
// over it; the lead's decision 9 of wave C1). Never in screenshot mode (where `--screenshot-span-guide` shows it for the
// photo, §3.12) nor with the setting off. Where the card sits and when a page counts as opened is the screen's
// (`CalendarRootScreen`, S5's screen wave); this file holds the rules, the words and the card.
// 1.4.3 (docs/R1_4_3_CONTRACT.md §7.3, §13.1, 0g-33): every kind of `SpanKinds.joined` has its card — the month's since
// 1.4.3, whose words say the memo band below crosses the boundary (a month's grid does not run on from one table to the
// next), and the year's (D1y), whose words say the boundary is crossed as the week's and the day's (its rows run on).
// 1.9: every card says that one can write on across the boundary, so it comes only while writing is possible (`SpanGuideModel.canWrite`):
// read only, it is neither shown nor recorded, and it comes at the first calm moment after writing is possible again.

/// The first-time guide's rules and words (pure functions, fixed in SettingsPageSectionTests).
enum SpanGuide {
    /// §3.16: the card stays 8 seconds, a fixed number (1.4, docs/M7D_CONTRACT.md §1.5 (c): the prototype that could
    /// tune §3.16's numbers went at S6; the tag r13-proto-1 keeps it).
    static let duration: TimeInterval = 8

    /// The kinds joined sideways (D2): in 1.3 the week and the day; since 1.4.3 the month and the year too, each with its
    /// guide.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §7.3, 0g-8): the kinds of `SpanKinds.joined` in their order (`SpanKinds.ordered`:
    /// the week, the day, the month, the year).
    static var joinedKinds: [PageKind] { SpanKinds.ordered }

    /// The fixed text of §8.1: N-4 (week) and N-6 (day) with 「指でも書く」 off, where one finger slides the band;
    /// N-5 and N-7 with it on, where a finger writes and two fingers slide. nil for a kind that is not joined.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §7.3, §13.1, 0g-33): the month's two cards (`span.guide.month.oneFinger` and
    /// `.twoFingers`: the neighbouring month comes in, and the memo band below crosses the boundary) and the year's two
    /// (`span.guide.year.oneFinger` and `.twoFingers`: the neighbouring year comes in, and the boundary is crossed as the
    /// week's and the day's, its rows running on to the next year); nil for a kind that is not in `SpanKinds.joined`.
    static func text(kind: PageKind, allowFinger: Bool) -> String? {
        guard SpanKinds.joined.contains(kind) else { return nil }
        switch (kind, allowFinger) {
        case (.week, false): return L.text("span.guide.week.oneFinger")
        case (.week, true): return L.text("span.guide.week.twoFingers")
        case (.day, false): return L.text("span.guide.day.oneFinger")
        case (.day, true): return L.text("span.guide.day.twoFingers")
        case (.month, false): return L.text("span.guide.month.oneFinger")
        case (.month, true): return L.text("span.guide.month.twoFingers")
        case (.year, false): return L.text("span.guide.year.oneFinger")
        case (.year, true): return L.text("span.guide.year.twoFingers")
        }
    }

    /// Whether the guide of `kind` is due when a page of that kind opens: a joined kind (`joinedKinds`), this
    /// device's setting on (`setting`: `AppSettings.pageSpan`, §3.14 「設定オフでは出さない」, read here and not
    /// left to the caller), shown joined (`joined`: the kind not fallen back to one page by stage 2, §3.15), not
    /// shown on this device yet (`shown`), and neither screenshot mode nor the XCTest host (like the pinch hint's
    /// `CalendarRootScreen.pinchHintDue`; the host would write the record without anyone seeing the card).
    static func isDue(kind: PageKind, setting: Bool, joined: Bool, shown: Bool, screenshot: Bool, testHost: Bool) -> Bool {
        joinedKinds.contains(kind) && setting && joined && !shown && !screenshot && !testHost
    }

    /// §3.15 stage 2 (N-8): the one-time notice when a kind falls back to one page at a time because its window
    /// holds too many strokes. The screen shows it (S5's screen wave); the words are here with the guide's.
    static let stageTwoNotice = L.text("span.stageTwo.notice")

    /// The lines of N-8's toast (review C2-SHOTS-1). In a toast's three lines (1.2.3's `ToastView`) de was cut on an
    /// iPhone 17 (402 pt) and en, fr and de on the 375 pt iPhones (SE, mini); four hold every language down to 375 pt
    /// at the default text size (StageTwoNoticeSpanTests measures them). The other toasts keep three.
    static let stageTwoNoticeLines = 4
}

/// The guide's state on the screen: the card that is up, its 8 seconds and this device's record. The 8 seconds
/// go through `sleep` (the real one by default; the tests pass `TestSleeper`, §3.16, so no test waits for real).
/// `clock` completes the shape §3.16 gives every new timer (`SyncEngine.init`'s `sleep:` and `clock:`, the real
/// ones by default); the guide reads no time of day today, only the 8 seconds' wait.
@MainActor
final class SpanGuideModel: ObservableObject {
    struct Card: Equatable {
        let kind: PageKind
        let text: String
        /// Counts the cards of this model: the timer of a card already gone leaves a later card alone.
        let serial: Int
        /// False only for screenshot mode's card (`showForPhoto`), which stays for the photo.
        let timed: Bool
    }

    /// The card on screen; nil when none is.
    @Published private(set) var card: Card?

    /// 1.9: writing is possible (not read only). While it is not, no card comes, and one that is up goes unseen (`dismiss`).
    var canWrite = true {
        didSet { if !canWrite, card?.timed == true { dismiss() } }
    }

    private let screenshot: Bool
    private let testHost: Bool
    private let sleep: @MainActor (TimeInterval) async -> Void
    private let clock: () -> Date
    private var serial = 0
    private var timer: Task<Void, Never>?

    /// `screenshot` and `testHost` are the process's by default (the tests pass false to see the card).
    init(
        screenshot: Bool = ScreenshotMode.isActive,
        testHost: Bool = SyncEngine.isTestHost,
        sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
        clock: @escaping () -> Date = Date.init
    ) {
        self.screenshot = screenshot
        self.testHost = testHost
        self.sleep = sleep
        self.clock = clock
    }

    /// A page of `kind` is on screen (`joined`: shown joined sideways, not fallen back by stage 2) with nothing
    /// over it: shows the card when it is due (`SpanGuide.isDue`, which also reads this device's setting
    /// `AppSettings.pageSpan`). Returns whether it was shown. The text follows 「指でも書く」 (`allowFinger`) as it is now.
    /// 1.3 (the lead's decision 9 of wave C1, docs/M7C.md; the rest of review J2): the card is recorded for this device
    /// and kind only once the person saw it — it stayed its 8 seconds, or they closed it (`close`) — and not here, so a
    /// card a sheet or a question took away (`dismiss`) comes again at the next calm moment; once seen, never again.
    /// A card of `kind` already up stays with its own seconds (it is not shown again over itself).
    @discardableResult
    func showIfDue(_ kind: PageKind, joined: Bool, allowFinger: Bool) -> Bool {
        guard canWrite,
              SpanGuide.isDue(kind: kind, setting: AppSettings.pageSpan, joined: joined,
                              shown: AppSettings.spanGuideShown(kind), screenshot: screenshot, testHost: testHost),
              let text = SpanGuide.text(kind: kind, allowFinger: allowFinger) else { return false }
        if let up = card, up.kind == kind, up.timed { return false }
        present(kind, text, timed: true)
        return true
    }

    /// Screenshot mode's `--screenshot-span-guide` (§3.12): the card of `kind` without the record and without
    /// the 8 seconds, so it stays for the photo. Nothing for a kind that is not joined.
    func showForPhoto(_ kind: PageKind, allowFinger: Bool) {
        guard let text = SpanGuide.text(kind: kind, allowFinger: allowFinger) else { return }
        present(kind, text, timed: false)
    }

    /// The person closed the card: a touch on it or on the paper (the pen, a finger's tap, drag or pinch). The card
    /// they saw is recorded for this device and its kind (decision 9); the photo's card (`showForPhoto`) records
    /// nothing. Then it goes as `dismiss` takes it.
    func close() {
        if let up = card, up.timed {
            AppSettings.markSpanGuideShown(up.kind)
        }
        dismiss()
    }

    /// The card goes at once without counting as seen (decision 9): a sheet or a question came over it (1.2.2's age
    /// range sheet is one of the sheets), or the screen left the joined page (another kind, the setting off, stage 2,
    /// 「消して始める」). Nothing is recorded, so it comes again at the next calm moment. Nothing when no card is up.
    func dismiss() {
        timer?.cancel()
        timer = nil
        if card != nil {
            card = nil
        }
    }

    private func present(_ kind: PageKind, _ text: String, timed: Bool) {
        timer?.cancel()
        timer = nil
        serial += 1
        let shown = Card(kind: kind, text: text, serial: serial, timed: timed)
        card = shown
        guard timed else { return }
        let sleep = self.sleep
        timer = Task { @MainActor [weak self] in
            await sleep(SpanGuide.duration)
            // A cancelled real sleep returns at once; only the card this timer belongs to goes. It stayed its
            // 8 seconds, so it was seen (decision 9).
            guard let self, self.card?.serial == shown.serial else { return }
            AppSettings.markSpanGuideShown(shown.kind)
            self.card = nil
            self.timer = nil
        }
    }
}

/// The card itself (B_DESIGN.md §3.1, the black card of b2-iphone.svg; the prototype's guide card, tag r13-proto-1):
/// white footnote text on a dark rounded card at most 520 pt wide. The screen lays it over the top edge of the
/// paper. It goes at any touch on it (§3.14 「触れても消える」), not only at a tap: the first touch down of a
/// finger or the Pencil, so a stroke or a drag begun on the card takes it away too (a tap alone would leave it
/// for the 8 seconds, and the card covers the paper there). The tap stays for VoiceOver's activation. A touch is the
/// person closing it (`SpanGuideModel.close`): the card counts as seen.
struct SpanGuideView: View {
    @ObservedObject var model: SpanGuideModel

    /// For the UI tests and the photos (§10.3, §10.5).
    static let accessibilityIdentifier = "span.guide"

    var body: some View {
        if let card = model.card {
            Text(card.text)
                .font(.footnote)
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 10))
                .frame(maxWidth: 520)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in model.close() })
                .onTapGesture { model.close() }
                .accessibilityIdentifier(Self.accessibilityIdentifier)
                .id(card.serial)
                .transition(.opacity)
        }
    }
}
