import Combine
import CoreGraphics
import Foundation
import Holidays
import InkModel
import Layout

// The screen's two paths (1.3, docs/M7C_CONTRACT.md §3.1, §3.5, §3.7, §3.10, §3.11, §3.15, §6.6, D2, D7, D20, D21;
// wave C's plan §2, §3, §5, §7.1 and the lead's decisions on it): which path a page opens on (`joins`, the one place
// that decides), the one-page path's page (`OnePageSession`, 1.2.3's lines) or the window of joined weeks and days
// (`SpanSession`), and every call of the screen that goes one way or the other — the saves at every boundary, the
// opening anew with the old window kept until its canvas has handed over its last strokes (`closing`), the import, the
// export and its PDF, the account's answer, 「全て消す」, the updates and deletions from iCloud, the stops of the paper
// (the title, `remember`, the rating prompt's visit, the week start's boundary, stage 2), ◀ ▶ and 「今日」, the notices
// per page, the heading paired with its window's version, and the points of the band routed to the page under them.
// Screenshot mode's joined pages (§3.12; C3-B1, C3-M4; the plan §4.2–§4.4, §7.3): `--screenshot-span on` opens the joined
// path (its own switch, off by default), the window's pages are the demo pages with the crossing demo,
// `--screenshot-single-page` stays on one page with the focus page's halves, `--screenshot-offset-x` /
// `--screenshot-span-shift` place the band, the shift is held until `span.release`, and `span.state` reads out the window.
// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.1, §3.6, §3.7, §4.7, §5.4, §5.5, §12.4, 0g-8): the window holds the kinds of
// `SpanKinds.joined` — the weeks and the days of 1.3, the months and the years — and every call here that names a kind reads
// that set: the path, the paper and the PDF of a window page, the old versions' one page of the photos; the month's focus
// keeps its day of the month and the year's its month and day; 「今日」 brings today's cell on screen and, once the paper is on
// today's month or year, today as the focus (review UX-3, as 1.4.2's one page); the capped year of an iPhone in landscape
// opens two rows above today's (P-B6 イ, 0g-23); a window of years reads the all-day events alone (`yearEventSource`).
//
// No UIKit and no SwiftUI views (the tests drive it on its own over a live `SyncEngine`, as they drive the sessions):
// the screen (`CalendarRootScreen`) calls these and keeps only what draws. It never imports `@_spi(SpanLedger)`: the
// window's strokes are read through `SpanName` and `SpanSession.page(_:)`.
@MainActor
final class ScreenPaths: ObservableObject {
    /// The path on the screen: one page (1.2.3's canvas), the window of joined pages, or none while 「消して始める」 waits
    /// for the engine (or while the window scene is not there yet): the desk only.
    enum Path: Equatable {
        case onePage, joined, erasing
    }

    /// The device a window is sized for (`SpanSession`'s `deviceClass` and `orientation`, C3-m11). 1.4 (docs/M7D_CONTRACT.md
    /// §2.1, §4.7, 0d-8): `wide`, the window is wide (`WindowClass.isWide`: its short side 600 pt or more, the iPhone Duo's
    /// inner screen or a widened iPhone Mirroring window), so its window plan has no overview cap; false by default (1.3's).
    struct Device: Equatable {
        var deviceClass: SpanDeviceClass
        var orientation: SpanOrientation
        var wide: Bool = false
    }

    /// What a page opens with (§7.1): the kind, the focus, the week start; for a window also the device (nil before the
    /// window scene is there: then a joined page waits on the desk, C3-m11), the paper area measured under the band
    /// and the paper's context.
    struct Opening {
        var kind: PageKind
        var focus: DayKey
        var weekStart: WeekStart
        var device: Device?
        var paperArea: CGSize?
        var context: SpanSession.PaperContext
    }

    /// What `open` did.
    enum Opened: Equatable {
        case onePage
        case joined
        /// The kind is joined but its window was too heavy (stage 2, §3.15): it opened on one page.
        case fellBack
        /// The kind is joined but the window scene is not there yet (C3-m11): the desk, until `open` is called again.
        case waiting
        /// The kind is joined but 「消して始める」 waits for the engine (H2, the plan §4.4): the desk, until the page is read
        /// again after the answer (`reloadShown`).
        case erasing
    }

    /// A window that was open before the screen opened anew (§3.4 (d), B_DESIGN.md:208): its canvas hands its last
    /// strokes over when SwiftUI takes it away (`detach` → the inbox), after the new window is up. It stays here until
    /// that hand-over arrived (C3-m9: `put` moves the inbox's basis off −1) and it was saved; what changed in it since
    /// the reopening reaches the path on the screen as an update.
    struct Closing {
        let session: SpanSession
        /// Its pages when it was closed: a page that differs afterwards is handed to the path on the screen.
        var pages: [String: InkPage]
        /// Its canvas had attached (a session whose canvas was never made has nothing to hand over).
        let hadCanvas: Bool
        /// The canvas's hand-over (`detach`'s put, or any later put) arrived.
        @MainActor var handedOver: Bool { session.inbox.latestBasis >= 0 }
    }

    /// The stroke budget's notice of one page (D21; `CalendarRootScreen.strokeBudgetReached`'s two toasts).
    enum StrokeNotice: Equatable {
        case many, full
    }

    /// What a stop of the paper means for the screen (§3.7, D20, C3-m6, C3-m7).
    struct Stopped: Equatable {
        /// The screen's focus on the focus page, its weekday kept (`carriedFocus`: `focus(_:kind:weekStart:movedTo:)`, or today
        /// after 「今日」 on a window of months or years).
        var focus: DayKey
        /// The visit that ended (the rating prompt's): nil when the focus page did not change.
        var visitEnded: SpanSession.Visit?
        /// The window became too heavy once its pages were read (stage 2): the screen opens this kind on one page.
        var fallBack: Bool
        /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7; the lead's decision of 11/28, in place of review UX-2 (b)): the paper of
        /// 「今日」's slide stopped on today's month or year (`todayArrival`): the y-only request a second 「今日」 would hand the
        /// window's canvas there now (`todayRequest`: `monthTodayRequest`'s, or at the capped year `cappedTodayRect`'s; band
        /// lu, no x), which the screen hands it once (`revealRect`, `revealTrigger`). The canvas moves y only when the bottom
        /// of today's cell is off the screen. nil at every other stop. Its x is not a number, so a `Stopped` with one is never
        /// equal to itself (as `Today.reveal`'s).
        var reveal: CGRect? = nil
    }

    /// What 「今日」 does on the joined path (the plan §4.1, the lead's decision on the zoomed 「今日」).
    enum Today: Equatable {
        /// Far: a new window at today.
        case reopen(DayKey)
        /// Near, at the overview: slide by this many pages (`slidePages`).
        case slide(Int)
        /// Zoomed in: bring this rect (band lu of the window on the screen; only that window's canvas is handed it, S6:
        /// `revealRect(_:for:)`) on screen (`revealRect`). Also today's page already the focus at the capped overview (P-B6 イ,
        /// the lead's decision 7): the canvas's now-line request, a rect with no x (`cappedTodayRect`,
        /// `InkCanvasView.nowLineRevealRect`; its x is not a number, so the case is never equal to itself).
        /// 1.4.3 (§3.7): on a window of months or years, today's cell past the fit (toward another page a rect a screen wide
        /// when the cell's would leave the middle of the screen on the old page: `monthTodayRevealRect`, review UX3-R1), and at
        /// the overview or at 等倍 on today's page already the focus `monthTodayRequest`'s request (no x); the capped year
        /// (P-B6 イ, 0g-23) on today's year at its capped overview `cappedTodayRect`'s, as the capped week's.
        case reveal(CGRect)
        /// Today's page is the focus at an overview that holds the whole day: nothing moves (1.2.3's 「今日」 on the page
        /// shown; review J7 — the screen does not know the paper's y, and a rect a whole page high would take the paper to
        /// its top). The week's and the day's only: on a window of months or years today's page the focus is `.reveal`
        /// (`monthTodayRequest`, or `cappedTodayRect` at the capped year).
        case stay
    }

    /// The fixed heading and the band of the joined path (L8): the window of one `windowVersion` with the viewport the
    /// canvas reported for it. A version whose first page moved (a shift, a decision anew) waits for a viewport of its
    /// own; a version that did not (events, the now line, a growing cell) is used at once with the last viewport.
    struct Heading: Equatable {
        var version: Int
        var firstIndex: Int
        var span: PaperSpan
        /// nil until the canvas reported one (the screen then uses `bandViewport`).
        var viewport: PaperViewport?
    }

    /// At the overview the paper is "not zoomed in" up to this ratio (the canvas's `applyBandOpening`).
    static let overviewRatio: CGFloat = 1.0005

    /// 1.4.3 (review UX-3; 1.4.2's one page, whose 「今日」 opened the month at today: `show(kind: kind, focus: today)`): 「今日」
    /// sent a window of months toward today's month on another page (`today`'s `.slide`, or zoomed in past the fit its
    /// `.reveal` of the cell). Once the focus page is today's month the screen's focus is today (`carriedFocus`), not the day
    /// of the month the carry keeps (§3.6), so 週 or 日 then opens today's week or day, as from 1.4.2's month. A window of
    /// years likewise (D1y, the month's precedent: 1.4.2's one-page year opened at today too): today's year brings today.
    private struct TodayMark {
        /// The window it was made for (`SpanSession.id`): another window never reads it.
        let windowId: String
        let today: DayKey
        /// The plan's numbers of the focus page as 「今日」 was pressed and of today's page.
        let from: Int
        let to: Int
        /// `clock()` when it was made, then at each stop on the way (`todayStopped(on:)`): it holds `todayMarkGrace` from there.
        var since: Date
        /// 1.4.3 (§3.7; the lead's decision of 11/28): a slide's (`today`'s `.slide`) — the now, the paper area, the ratio and
        /// the fit that 「今日」 was given — so the stop on today's page makes the request a second 「今日」 would make there
        /// (`todayArrival`), taken once; nil for the reveal past the fit (the canvas brought today's cell itself).
        var arrival: Arrival?

        struct Arrival {
            let now: Date
            let area: CGSize
            let ratio: CGFloat
            let fit: Bool
            /// The middle of the screen as 「今日」 was pressed, in pages of the plan (`planMiddle`: the viewport 「今日」 was
            /// given, or the first frame's), so the stop tells a slide that went its whole way from one a finger took
            /// (review F2); nil when no width was known.
            let middle: CGFloat?
        }
    }

    /// 1.4.3 (review UX-3): how long 「今日」's mark holds after it was made or after a stop on the way (`TodayMark.since`). The
    /// canvas's slide and reveal move the paper at once, and a long slide's next leg starts before its stop reaches the
    /// screen (`InkCanvasView`'s `continueQueuedSlide`), well inside it. A slide a finger stopped on the way, a reveal that
    /// left the focus page where it was (no stop comes then) and a slide that waited this long under the pen let the mark go
    /// by then, so a later scroll by hand to today's month (or year) keeps the carry (§3.6).
    static let todayMarkGrace: TimeInterval = 3

    /// 1.4.3 (§3.7; review F2 of the lead's decision of 11/28): how far (pt on the screen) the middle of the screen at the stop
    /// on today's page may be from where 「今日」's slide takes it (`todayArrival`: the middle as 「今日」 was pressed, moved by
    /// the slide's pages) for the stop to be the slide's own. The canvas slides by whole pages (`InkCanvasView.slide(byPages:)`,
    /// `SpanPlan.shiftAmount`, the window's shift moving x back by whole pages; the scroll view keeps its offset on the screen's
    /// pixels) and takes an animation that ended within half a point of its target as ended
    /// (`scrollViewDidEndScrollingAnimation`); a finger that took the paper on the way left it elsewhere, and a drag held
    /// vertical by the directional lock keeps that x. A 「今日」 pressed while the paper still moved (a fling's deceleration, an
    /// arrow's slide) slides from where the paper is when the slide starts, so its stop may bring no request (y stays, as
    /// before the decision).
    static let todayLandingSlack: CGFloat = 1

    // MARK: Inputs

    let sync: SyncEngine
    let onePage: OnePageSession
    /// 1.8 (docs/R1_8_CONTRACT.md §3.11, 0r-28): the all-day band's handwriting, the second set of pages the screen holds, on both
    /// paths: every boundary below calls it right after the grid's session. It holds nothing until the screen turns it on
    /// (`BandInkSession.isOn`).
    let band: BandInkSession
    /// The band's ledger and ↶ ↷, for its canvas (made when the screen first asks).
    private(set) lazy var bandInk = BandInkModel(session: band, deviceId: PencilPhone.deviceMark())
    /// Screenshot mode (its engine never writes; nothing is remembered; the one-page path reads the demo page).
    let screenshot: Bool
    /// Screenshot mode's arguments (`ScreenshotMode.current`; nil in normal use): the joined pages' arguments of §3.12
    /// — the window's demo pages and the crossing demo, `--screenshot-single-page`, `--screenshot-span-shift`'s hold and
    /// the element `span.state` — are read from here. Without those arguments nothing here differs from 1.2.3's photos.
    let shot: ScreenshotMode.Config?
    /// The events of a window page (`EventStoreModel.events(from:to:)`), given to every session opened.
    var eventSource: ((DayKey, DayKey) -> [LayoutEvent])?
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §5.5, 0g-24): the events of a window page of years — the all-day ones alone, as the
    /// one-page year reads them (the screen's `EventStoreModel.events(from:to:allDayOnly: true)`) — given to a window of years
    /// in place of `eventSource` (`makeSession`); nil (the tests' default) gives it `eventSource`, as every window had. The
    /// session's `eventSource` keeps its type and its one way in (the frozen TESTS_1_3 hand it two-argument closures).
    var yearEventSource: ((DayKey, DayKey) -> [LayoutEvent])? = nil
    /// This device's setting 「前後のページを横につなげる」 (`AppSettings.pageSpan`).
    var settingOn: () -> Bool
    /// 1.9: 設定 「表示開始時刻」 (`StartHourChoice.current`, given by the screen); nil (「自動」, and the tests' default) leaves every answer
    /// here as 1.8's.
    var startHour: () -> Int? = { nil }
    /// Screenshot mode's own setting (memory only, the plan §5.1): off unless `--screenshot-span on`
    /// (`ScreenshotMode.pageSpanAtLaunch`), so the photos stay 1.2.3's; then what 設定 › ページ was switched to
    /// (`ScreenshotMode.pageSpan`, which the screen copies here when the switch tells it).
    var screenshotSpan: Bool
    /// Where `lastPageKind` / `lastFocusDate` are written at a stop (1.2.3's `remember` writes `.standard`).
    let defaults: UserDefaults

    // MARK: Hooks to the screen

    /// A save failed (once while the alert is up: `saveFailureNoticeClosed()` lets the next one through).
    var onSaveFailed: ((String) -> Void)?
    /// The person's own ink changed on the joined path (D20, 1.2.2's age range reads the time).
    var onOwnInk: ((Date) -> Void)?
    /// A kind fell back to one page for the first time on this device (N-8, once per device and kind).
    var onStageTwo: ((PageKind) -> Void)?
    /// The one-page path's page changed from a closing window's hand-over (the screen lays the paper out again).
    var onShownPageChanged: (() -> Void)?
    /// The one page opens coming from another path (review J5): its canvas is made anew even on the same page id, so the
    /// screen's last viewport of the one page (from before the window) is not its first frame's.
    var onOnePageAnew: (() -> Void)?
    /// The engine hears that the app went to the background (`SyncEngine.applicationDidEnterBackground`; the tests
    /// read the order through it).
    var engineWentToBackground: () -> Void
    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.7): whether the window caps the joined overview now (`WindowClass.capsOverview` of
    /// the window's size, read from UIKit's window of the scene by the screen); every window opened from now on reads it
    /// when it is decided anew (`SpanSession.redecide`). nil (the tests' default): the cap a window opened with stays
    /// (1.3's).
    var overviewCapNow: (() -> Bool)?

    // MARK: State

    @Published private(set) var path: Path = .onePage
    /// The window on the screen (nil off the joined path). Its `objectWillChange` is passed on, so the screen draws the
    /// title, the heading and the band again when the focus or the window moves.
    @Published private(set) var span: SpanSession?
    @Published private(set) var heading: Heading?
    private(set) var closing: [Closing] = []
    /// The windows opened so far (the session's number).
    private(set) var openings = 0
    /// The kinds that fell back to one page in this run (stage 2): one page until the next launch or the setting's off → on.
    private(set) var fallenBack: Set<PageKind> = []
    /// 「全て消す」 runs and the engine has not removed the files yet: a window opened meanwhile reads empty pages (§4.4).
    /// It ends when the engine's `eraseEverything` removed them (review J4: its first part, before its first `await`, empties
    /// the store and marks the iCloud part pending; a page read after that is one written after the erase) or returned
    /// (`eraseDidFinish()`).
    private(set) var erasingStore = false
    /// `sync.state.pendingCloudErase` as 「全て消す」 began: when it was false, its turning true tells that the engine's
    /// `eraseEverything` removed the files (its `store.removeAll()` and `resetAfterErase(cloudPending: true)` come in one
    /// turn). When it was already true (an earlier erase's iCloud part still waits), the pages read empty until the end.
    private var cloudErasePendingAtErase = true
    /// A joined page waits for the window scene (`Opened.waiting`).
    private(set) var waitingForScene = false
    /// 「消して始める」 waits for the engine (H2): from before its `await` until the answer came back, a joined page opens
    /// no window (`Opened.erasing`, the desk), as the one page saves nothing then (`OnePageSession.beginEraseAndStart`).
    /// A stroke written meanwhile would otherwise be saved and sent to the new account; the one page drops it at the
    /// reload (wave A's decision 2), and the window's pages are read only after the answer (`reloadShown`).
    private(set) var eraseAndStartWaits = false
    /// The window (`SpanSession.id`) 「今日」's last `Today.reveal` was made for (S6, review S6-LT-1): its rect is in that
    /// window's band lu. Only that window's canvas is handed it (`revealRect(_:for:)`).
    private(set) var revealWindowId: String?
    /// 1.4.3 (review UX-3): 「今日」's mark on a window of months or years (`TodayMark`): made by `today`, read by `carriedFocus`,
    /// let go by `forgetToday()`.
    private var todayMark: TodayMark?
    /// 1.4.3 (review UX-2 (a)): the area, ratio and fit of the 「今日」 that answered `.reopen`, kept for the new window's
    /// first-layout rect (`reopenedToday(now:)`, taken once), so that rect is made from the inputs the decision was made
    /// from and the screen passes the fit once, to `today`. Every 「今日」 sets or clears it.
    private var reopenInputs: (area: CGSize, ratio: CGFloat, fit: Bool)?
    /// 1.9: 「今日」 opened the page on the screen (a far 「今日」's new window, or the one page: `noteOpenedByToday()`), so with a start hour
    /// it may open above that hour (`openingStart`). Every opening clears it, and so does a canvas made anew on the same page (全て消す, the
    /// account's answer); the call right after an opening sets it, before the canvas is made.
    private(set) var openedByToday = false
    /// `windowVersion` right after the window opened (stage 2 at a stop needs the reads done, C3-m6).
    private var openedVersion = 0
    /// `EventStoreModel.revision` when the events of the window were read (C3-m8).
    private var eventsRevision: Int?
    private var pendingHeading: Heading?
    private var lanes = AllDayBandLanes()
    private var watches: [AnyCancellable] = []
    /// 1.8: the band's window follows the heading's.
    private var bandWatch: AnyCancellable?
    private var firstViewportSeen = false
    private var lastBudgetFullAt: Date?
    private var saveFailureUp = false
    private let sleep: @MainActor (TimeInterval) async -> Void

    // MARK: 1.7: the window the screen fed (`windowFed(_:)`, at the end of this file)

    /// The window on the screen was composed anew and one of the screen's feeds has not read it (`checkFeeds()`): the screen
    /// feeds again. nil (the tests' default): nothing is watched.
    var onWindowUnfed: (() -> Void)?
    /// The wait before a new window's feeds are looked at: well after the frame that hands it over.
    var feedCheckWait: @MainActor () async -> Void = { try? await Task.sleep(for: .seconds(ScreenPaths.feedCheckDelay)) }
    /// The window each feed read last.
    private var fedWindows: [WindowFeed: FedWindow] = [:]
    /// A look at the feeds is already on its way.
    private var feedCheckWaits = false
    private let clock: () -> Date

    // MARK: Screenshot mode's joined pages (§3.12; the lead's decisions C3-M4, C3-B1; the plan §4.2, §4.3)

    /// `--screenshot-span-shift` (C3-M4): the window's canvas is told a sheet is up (`canvasSheetOpen`), so it does not
    /// shift, from the first window until the UI test taps `span.release` (`releaseShift()`) or `shiftHoldCeiling` passed.
    @Published private(set) var shiftHeld = false
    /// The element `span.state` is on screen (`reportsState`): its counts below draw the screen again when they move.
    let reportsShotState: Bool
    /// The window's shifts so far (the versions whose first page moved; `span.state`'s `shifts=`).
    private(set) var shifts = 0
    /// The window's stops so far (`onSpanStop`; `span.state`'s `stops=`).
    private(set) var stops = 0
    /// The kind of the page on the screen (`span.state`'s `kind=` on the one-page path).
    private(set) var shownKind: PageKind?
    private var composedFirstIndex: Int?
    private var shiftHoldDone = false
    private var shiftHoldTimer: Task<Void, Never>?

    /// The safety ceiling of `--screenshot-span-shift`'s hold (C3-M4): a UI test that never taps `span.release` does not
    /// leave the window unshiftable for the rest of the run.
    static let shiftHoldCeiling: TimeInterval = 60
    /// The invisible element of the window's state for the UI tests and the photos (the plan §4.3).
    static let stateIdentifier = "span.state"
    /// The invisible element a UI test taps to release `--screenshot-span-shift`'s hold (C3-M4).
    static let releaseIdentifier = "span.release"

    init(sync: SyncEngine, onePage: OnePageSession, screenshot: Bool = ScreenshotMode.isActive,
         shot: ScreenshotMode.Config? = ScreenshotMode.current,
         settingOn: @escaping () -> Bool = { AppSettings.pageSpan }, defaults: UserDefaults = .standard,
         sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
         clock: @escaping () -> Date = Date.init) {
        self.sync = sync
        self.onePage = onePage
        self.screenshot = screenshot
        self.shot = screenshot ? shot : nil
        self.settingOn = settingOn
        self.defaults = defaults
        self.sleep = sleep
        self.clock = clock
        screenshotSpan = screenshot && ScreenshotMode.pageSpanAtLaunch(shot)
        reportsShotState = screenshot && Self.reportsState(shot)
        engineWentToBackground = { [sync] in sync.applicationDidEnterBackground() }
        band = BandInkSession(sync: sync, sleep: sleep, clock: clock)
        band.writes = !screenshot
        band.loader = { [weak self, sync] id in self?.readBand(id) ?? sync.load(id) }
        band.onSaveFailed = { [weak self] _ in self?.saveFailed("") }
        band.onOwnInk = { [weak self] at in self?.onOwnInk?(at) }
        bandWatch = $heading.sink { [weak self] in self?.bandFollows($0) }
    }

    // MARK: The all-day band's pages (1.8, docs/R1_8_CONTRACT.md §3.11, 0r-28)

    /// The joined path's band has the pages of the heading's window, at the same x, from the turn the heading (and so the columns of
    /// the band) shows them. nil (a window is being let go) tells nothing: the path that opens next does.
    private func bandFollows(_ shown: Heading?) {
        guard let shown else { return }
        band.show(BandInkWindow(span: shown.span))
    }

    /// Where a page of the band is read from: as a window's page (`read`), empty while 「全て消す」 deletes the files and in
    /// screenshot mode (its engine reads nothing), but for the sample handwriting of `--screenshot-band-ink`.
    private func readBand(_ pageId: String) -> InkPage {
        if erasingStore {
            guard !cloudErasePendingAtErase, sync.state.pendingCloudErase else { return InkPage(pageId: pageId) }
        }
        return screenshot ? sampleBand(pageId) : sync.load(pageId)
    }

    private func sampleBand(_ pageId: String) -> InkPage {
        guard let shot, shot.bandInk else { return InkPage(pageId: pageId) }
        return [PageKind.week, .day].lazy.compactMap { ScreenshotMode.bandInkPage(kind: $0, focus: shot.focus, weekStart: shot.weekStart) }
            .first { $0.pageId == pageId } ?? InkPage(pageId: pageId)
    }

    // MARK: The one place that decides the path (§5.1)

    /// Whether a page of `kind` opens joined (D2, §3.1, §3.15, the plan §5.1): only a kind of `SpanKinds.joined`, with the
    /// setting on (in screenshot mode its own memory-only setting, off by default, and never with `--screenshot-single-page`,
    /// the old versions' view), and not a kind that fell back to one page in this run. 1.4.3 (docs/R1_4_3_CONTRACT.md §3.2,
    /// 0g-8, 0g-9): the kinds are `SpanKinds.joined` (1.3's week and day, the month and the year), so the month and the
    /// year join with the setting on too; the rest is 1.3's.
    static func joins(kind: PageKind, setting: Bool, screenshot: Bool, screenshotSpan: Bool, singlePage: Bool = false,
                      fallenBack: Set<PageKind>) -> Bool {
        guard SpanKinds.joined.contains(kind), !fallenBack.contains(kind) else { return false }
        return screenshot ? screenshotSpan && !singlePage : setting
    }

    /// The device of a window (C3-m11): an iPad by the idiom; the class and the orientation from the screen of the window's
    /// scene (`screen.bounds`, interface-oriented: the source the canvas decides its window anew from, so in Split View or
    /// Stage Manager the class is the device's and the orientation the screen's, not the window's; review J6, the plan
    /// §6 #11, §7.3); nil until the window is laid out (`windowSize`, the root view's size with its safe area) and its
    /// scene is there. 1.4 (§4.7): `wide` by the window's size (`WindowClass.isWide`), on a phone only: an iPad's plan is
    /// never `.iPhone`, so it has no cap either way, and its device stays 1.3's (`SpanPlan.overviewCapPages`).
    static func device(isPad: Bool, windowSize: CGSize, screen: CGSize?) -> Device? {
        guard windowSize.width.isFinite, windowSize.height.isFinite, windowSize.width > 0, windowSize.height > 0,
              let screen, screen.width.isFinite, screen.height.isFinite, screen.width > 0, screen.height > 0 else { return nil }
        return Device(deviceClass: SpanDeviceClass(screen: screen, isPad: isPad), orientation: SpanOrientation(screen: screen),
                      wide: !isPad && WindowClass.isWide(windowSize))
    }

    // MARK: Saving (§2 #1, #2, #8, #10, #14, #16)

    /// Every page of the path on the screen saved now (the one page's `saveNow`, the window's `saveAll`), the closing
    /// windows first. The pages that could not be saved (the window's; the one page tells through its own hook).
    @discardableResult
    func saveCurrent() -> [String] {
        drainClosing()
        // 1.8: the band's pages right after the path's, on every path (R7: one function, one order).
        defer { band.saveAll() }
        switch path {
        case .joined:
            return span?.saveAll() ?? []
        case .onePage:
            onePage.saveNow()
            return []
        case .erasing:
            return []
        }
    }

    /// §2 #1: going to the background or inactive — the pages first, then what the screen does meanwhile, then (to the
    /// background) the engine's `applicationDidEnterBackground`, in 1.2.3's order.
    func sceneLeft(background: Bool, meanwhile: () -> Void = {}) {
        saveCurrent()
        meanwhile()
        if background {
            engineWentToBackground()
        }
    }

    /// `sceneLeft(background: true)` (the tests' name).
    func enterBackground() {
        sceneLeft(background: true)
    }

    /// §2 #8: the export reads the store, so every page goes there first.
    func exportWillOpen() {
        saveCurrent()
    }

    /// §2 #14 (D7): before an import the window's pages are saved (the inbox emptied; the number does not move, so a
    /// stroke the canvas just handed over is never dropped). The one-page path does as 1.2.3 (nothing).
    func importWillRun() {
        guard path == .joined else { return }
        saveCurrent()
    }

    /// §2 #14: after an import the window opens anew on the store (a switch of the week start, if the import made one,
    /// has already done so). The one-page path: nothing (1.2.3's `applyRemote` took the shown page's update).
    func importDidFinish(_ o: Opening) {
        band.reload()
        guard path == .joined else { return }
        open(o)
    }

    /// §2 #16: the page `runWeekStartCheck` treats as unsaved: the one page's when it is dirty (1.2.3); on the joined
    /// path the window is saved first and the first page that could not be is it (normally none).
    func dirtyPageForWeekStartCheck(shownPageId: String) -> String? {
        switch path {
        case .onePage:
            // 1.8: a line on the band that is not written yet counts as the page's own.
            return onePage.isDirty ? shownPageId : band.dirtyPageIds.first
        case .joined:
            return saveCurrent().first ?? band.dirtyPageIds.first
        case .erasing:
            return nil
        }
    }

    /// The save failed: one notice while it is up (the screen's alert, 「手書きを保存できませんでした」).
    private func saveFailed(_ text: String) {
        guard !saveFailureUp else { return }
        saveFailureUp = true
        onSaveFailed?(text)
    }

    /// The screen's save-failure alert closed: the next failure tells again.
    func saveFailureNoticeClosed() {
        saveFailureUp = false
    }

    // MARK: Opening (§2 #4, #13, #15, §3.1, §3.15)

    /// Opens `(kind, focus)` on its path (the one place, `joins`): the pages on the screen saved first (K-3: never the
    /// same page on two paths), the window that was open goes to `closing`, then a new window — or, when its pages are
    /// estimated over the device's cap (stage 2), this kind on one page from now on (N-8 once) — or 1.2.3's one page
    /// (the demo page in screenshot mode; else `sync.load`, `pageOpened`, `OnePageSession.open`).
    @discardableResult
    func open(_ o: Opening) -> Opened {
        saveCurrent()
        // 1.4.3 (UX-3): a page opened anew (another page, a kind or a week start switched, far 「今日」) ends 「今日」's mark.
        forgetToday()
        openedByToday = false
        let joined = Self.joins(kind: o.kind, setting: settingOn(), screenshot: screenshot, screenshotSpan: screenshotSpan,
                                singlePage: shot?.singlePage ?? false, fallenBack: fallenBack)
        retire()
        shownKind = o.kind
        waitingForScene = false
        if joined {
            guard !eraseAndStartWaits else {
                // H2 (the plan §4.4): no window while 「消して始める」 waits; the page is read after the answer.
                path = .erasing
                band.show(.empty)
                return .erasing
            }
            guard let device = o.device else {
                waitingForScene = true
                path = .erasing
                band.show(.empty)
                return .waiting
            }
            let session = makeSession(o, device: device)
            if !session.fallsBackToOnePage {
                adopt(session)
                return .joined
            }
            // A page the migration changed is written; nothing else of the window was read.
            session.saveAll()
            fallBack(o.kind)
        }
        if path != .onePage {
            // Review J5: the one page comes from another path (the window, the desk), so its canvas is made anew even on
            // the same page id: it starts from `PaperViewport.initial` (the screen forgets the one page's last viewport)
            // and 「メモ欄はここまでです」 may show again, as on another page (1.2.3's `show`).
            onePage.forgetGrowthCap()
            onOnePageAnew?()
        }
        openOnePage(o)
        return joined ? .fellBack : .onePage
    }

    /// 1.2.3's `show` for the one page (CalendarRootScreen.swift:1363-1375 of r13's 1c5eb0a, the same lines).
    private func openOnePage(_ o: Opening) {
        path = .onePage
        let id = PageNavigation.pageId(o.kind, focus: o.focus, weekStart: o.weekStart)
        let loaded: InkPage
        if screenshot {
            // Screenshot mode injects its demo strokes in memory; the store is not read or written.
            // 1.3: `--screenshot-single-page` reads the week's or the day's demo with the halves of the crossing demo
            // the page owns (the old versions' view, §3.12); without it the demo page is 1.2.3's.
            loaded = Self.singlePageDemo(shot, o) ?? ScreenshotMode.demoPage(kind: o.kind, focus: o.focus, weekStart: o.weekStart)
        } else {
            loaded = sync.load(id)
            // M4 contract §5.3: fetch this one page from iCloud (a page written on another device
            // just before it was opened here); a change arrives through `onRemoteUpdate`.
            sync.pageOpened(id)
        }
        // M4B contract §3.3: the week / day band's handwriting moves onto the grid (idempotent; the
        // ledger does the same). A page that changed is saved and sent right away (M4B-11).
        onePage.open(loaded)
        // 1.8: the band of the one page (nothing for a month and a year).
        band.show(BandInkWindow(kind: o.kind, focus: o.focus, weekStart: o.weekStart))
    }

    /// The screen's windows cap the iPhone's landscape overview (P-B6 イ, 11/18: `overviewCap: true`; 3 weeks / 5 days
    /// across, the window 7 / 9). 1.4 (docs/M7D_CONTRACT.md §2.1, §4.7, 0d-8): not in a wide window (`wideWindow`, the
    /// device's `wide`: `WindowClass.capsOverview` of the window's size), and the window plan decided anew at a fold, an
    /// unfold or a turn reads the window of now (`overviewCapNow`, the screen's). `overviewCap: true` stays the screen's
    /// request of P-B6 イ (ScreenPathsSpanTests.testEveryJoinedPlanCarriesTheCap, TESTS_1_3, reads it).
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §5.5, 0g-24): a window of years reads its events from `yearEventSource` (the all-day
    /// ones), or `eventSource` when that is nil; every other kind from `eventSource`, as before.
    private func makeSession(_ o: Opening, device: Device) -> SpanSession {
        openings += 1
        return SpanSession(kind: o.kind, weekStart: o.weekStart, focus: o.focus, sync: sync, deviceClass: device.deviceClass,
                           orientation: device.orientation, number: openings, context: o.context, paperArea: o.paperArea,
                           overviewCap: true, wideWindow: device.wide, overviewCapNow: overviewCapNow,
                           eventSource: o.kind == .year ? (yearEventSource ?? eventSource) : eventSource,
                           loader: { [weak self, sync, kind = o.kind, weekStart = o.weekStart] id in
                               self?.read(id, kind: kind, weekStart: weekStart) ?? sync.load(id)
                           },
                           sleep: sleep, clock: clock)
    }

    /// Where a window's page is read from (§4.4): empty while 「全て消す」 deletes the files, screenshot mode's demo page of
    /// the window (`windowDemo`; its engine returns empty pages), else the engine.
    private func read(_ pageId: String, kind: PageKind, weekStart: WeekStart) -> InkPage {
        if erasingStore {
            guard !cloudErasePendingAtErase, sync.state.pendingCloudErase else { return InkPage(pageId: pageId) }
            // The engine removed the files (J4): what the store holds now was written after the erase.
            erasingStore = false
        }
        if let shot { return Self.windowDemo(shot, pageId: pageId, kind: kind, weekStart: weekStart) }
        return sync.load(pageId)
    }

    /// Screenshot mode's page `pageId` of a window (§3.12, B_DESIGN.md §5.6): `ScreenshotMode.spanDemoPage` around the
    /// photos' day (`shot.focus`, not the window's focus now: a page has the same strokes wherever the window moves),
    /// the focus page the one-page demo, a neighbour the same demo with ids of its own, the crossing demo with
    /// `--screenshot-span on` (`Config.crossingDemo`). `--screenshot-week-memo` (1.3, §5.2) reaches `spanDemoPage` through
    /// its default (`ScreenshotMode.current`): the focus week's memo strokes.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §12.5, 0g-31): `--screenshot-span-crossing all` (the month's crossing sample in
    /// its memo band) and `--screenshot-month-tall` (the right neighbour's taller rows) reach it from `shot`; both off, the
    /// pages are 1.4.2's.
    static func windowDemo(_ shot: ScreenshotMode.Config, pageId: String, kind: PageKind, weekStart: WeekStart) -> InkPage {
        ScreenshotMode.spanDemoPage(pageId: pageId, kind: kind, focus: shot.focus, weekStart: weekStart, crossing: shot.crossingDemo,
                                    grown: shot.grown, empty: shot.empty, tallYear: shot.tallYear, storeInk: shot.storeInk,
                                    crossingAll: shot.spanCrossingAll, monthTall: shot.monthTall)
    }

    /// `--screenshot-single-page` (§3.12, the old versions' view): the week's or the day's page of the one-page path with
    /// the halves of the crossing demo it owns (its line runs off its left edge, nothing comes in from the left page).
    /// nil without the argument, for a kind that does not join, and in normal use: the one-page path reads 1.2.3's demo page.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.1, §12.4, 0g-8, 0g-31): every kind of `SpanKinds.joined`, so the month too (the old
    /// versions' view of a month written on with 1.4.3, `--screenshot-single-page --screenshot-span-crossing all`): its page is
    /// the month's demo page with the half of the memo's crossing sample it owns (`spanCrossingAll`) and, on the month right of
    /// the photos' month, the tall rows (`monthTall`), both passed as the window's pages get them (`windowDemo`). Without those
    /// two arguments a month's page has the strokes of 1.2.3's demo page (its ids too; the month has no 1.3 crossing demo,
    /// `crossingDemoStrokeIds(.month)` is empty).
    static func singlePageDemo(_ shot: ScreenshotMode.Config?, _ o: Opening) -> InkPage? {
        guard let shot, shot.singlePage, SpanKinds.joined.contains(o.kind) else { return nil }
        return ScreenshotMode.spanDemoPage(pageId: PageNavigation.pageId(o.kind, focus: o.focus, weekStart: o.weekStart), kind: o.kind,
                                           focus: shot.focus, weekStart: o.weekStart, crossing: true,
                                           grown: shot.grown, empty: shot.empty, tallYear: shot.tallYear, storeInk: shot.storeInk,
                                           crossingAll: shot.spanCrossingAll, monthTall: shot.monthTall)
    }

    /// The new window is the screen's: its hooks, its changes passed on, its heading.
    private func adopt(_ session: SpanSession) {
        path = .joined
        span = session
        openedVersion = session.windowVersion
        eventsRevision = nil
        lanes = AllDayBandLanes()
        heading = nil
        pendingHeading = nil
        firstViewportSeen = false
        shifts = 0
        stops = 0
        composedFirstIndex = nil
        session.onSaveFailed = { [weak self] _ in self?.saveFailed("") }
        session.onOwnInk = { [weak self] at in
            self?.onOwnInk?(at)
            self?.shotStateChanged()
        }
        watches = [
            session.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() },
            // `@Published` tells before the value is set; `compose` sets `layout` before `windowVersion`, so the layout
            // read here is the new version's.
            session.$windowVersion.sink { [weak self, weak session] version in
                guard let self, let session else { return }
                self.countShift(session)
                self.windowComposed(session, version: version)
                self.lookAtFeedsSoon()
            },
        ]
        holdShiftIfAsked()
    }

    // MARK: Screenshot mode's shift hold and state (C3-M4, the plan §4.2, §4.3)

    /// `--screenshot-span-shift` (C3-M4): the first window holds its shift (the canvas sees a sheet) until `releaseShift()`
    /// — the UI test's tap on `span.release` after its photo "before" — or until `shiftHoldCeiling` passed (through the
    /// injected `sleep`). Once released, no later window holds. Nothing without the argument.
    private func holdShiftIfAsked() {
        guard shot?.spanShift == true, !shiftHoldDone, !shiftHeld else { return }
        shiftHeld = true
        NSLog("%@", "span shot: hold")
        let sleep = self.sleep
        shiftHoldTimer = Task { @MainActor [weak self] in
            await sleep(Self.shiftHoldCeiling)
            guard !Task.isCancelled else { return }
            self?.endShiftHold(by: "timer")
        }
    }

    /// The UI test tapped `span.release` (C3-M4): the canvas may shift now (it checks as a sheet closes).
    func releaseShift() {
        endShiftHold(by: "tap")
    }

    private func endShiftHold(by cause: String) {
        guard shiftHeld else { return }
        shiftHoldDone = true
        shiftHeld = false
        shiftHoldTimer?.cancel()
        shiftHoldTimer = nil
        NSLog("%@", "span shot: released (\(cause))")
    }

    /// A version whose first page moved is a shift (or a decision anew) of the window: `span.state`'s `shifts=`.
    private func countShift(_ session: SpanSession) {
        guard session === span else { return }
        let first = session.layout.firstIndex
        if let last = composedFirstIndex, last != first { shifts += 1 }
        composedFirstIndex = first
    }

    /// The element `span.state` reads what changed without a published value (the window's own ink, a stop).
    private func shotStateChanged() {
        guard reportsShotState else { return }
        objectWillChange.send()
    }

    /// Whether screenshot mode shows `span.state` (the plan §4.3): with the joined pages' arguments only
    /// (`--screenshot-span on|off`, `--screenshot-single-page`, `--screenshot-span-shift`), never with 1.2.3's arguments
    /// alone, so the accessibility tree of 1.2.3's UI tests and photos is what it was.
    static func reportsState(_ shot: ScreenshotMode.Config?) -> Bool {
        guard let shot else { return false }
        return shot.span != nil || shot.singlePage || shot.spanShift
    }

    /// The value of `span.state` (the plan §4.3): `path=span|one|erasing;session=<id>;kind=<kind>;focus=<page id>;
    /// origin=<lu>;first=<page id>;pages=<n>;version=<windowVersion>;shifts=<n>;stops=<n>;hold=on|off;last=<page>:<cell>:
    /// minx=<lu>:maxx=<lu>` — the focus page's left edge in the band (0 on one page), the window's first page and its
    /// pages, and the newest stroke of the pages on the screen (its x range in its own cell, as the store keeps it; `-`
    /// when none). `-` stands for what the path does not have.
    var stateLabel: String {
        let pathName: String
        var session = "-", focus = "-", first = "-"
        var origin: CGFloat = 0
        var pages: [InkPage] = []
        var version = 0
        switch path {
        case .joined:
            pathName = "span"
            if let window = span {
                session = window.id
                focus = window.focusPageId
                origin = window.origin(ofPage: window.focusPageId) ?? 0
                first = window.pageIds.first ?? "-"
                pages = window.pageIds.compactMap { window.page($0) }
                version = window.windowVersion
            }
        case .onePage:
            pathName = "one"
            focus = onePage.page.pageId
            first = focus
            pages = [onePage.page]
        case .erasing:
            pathName = "erasing"
        }
        return [
            "path=\(pathName)",
            "session=\(session)",
            "kind=\(span?.kind.rawValue ?? shownKind?.rawValue ?? "-")",
            "focus=\(focus)",
            "origin=\(Self.stateNumber(origin))",
            "first=\(first)",
            "pages=\(path == .joined ? span?.pageIds.count ?? 0 : path == .onePage ? 1 : 0)",
            "version=\(version)",
            "shifts=\(path == .joined ? shifts : 0)",
            "stops=\(path == .joined ? stops : 0)",
            "hold=\(shiftHeld ? "on" : "off")",
            "last=\(Self.newestStroke(in: pages))",
        ].joined(separator: ";")
    }

    /// `<page>:<cell>:minx=<lu>:maxx=<lu>` of the newest live stroke of `pages` (the largest `t`, then the largest id), or `-`.
    static func newestStroke(in pages: [InkPage]) -> String {
        var newest: (pageId: String, stroke: InkStroke)?
        for page in pages {
            for stroke in page.liveStrokes {
                guard let shown = newest else {
                    newest = (page.pageId, stroke)
                    continue
                }
                if stroke.t > shown.stroke.t || (stroke.t == shown.stroke.t && stroke.id > shown.stroke.id) {
                    newest = (page.pageId, stroke)
                }
            }
        }
        guard let newest, let minX = newest.stroke.points.map(\.x).min(), let maxX = newest.stroke.points.map(\.x).max() else { return "-" }
        return "\(newest.pageId):\(newest.stroke.cell.raw):minx=\(stateNumber(minX)):maxx=\(stateNumber(maxX))"
    }

    private static func stateNumber(_ value: CGFloat) -> String {
        String(format: "%.1f", Double(value))
    }

    /// The window on the screen goes to `closing` (§3.4 (d)): its pages noted, its inbox's basis set to −1 so the canvas's
    /// hand-over is seen (C3-m9), and the hand-over drains the closing windows on the turn it arrives.
    private func retire() {
        guard let old = span else { return }
        watches = []
        span = nil
        heading = nil
        pendingHeading = nil
        guard !old.isClosed else { return }
        let hadCanvas = old.inbox.latestWindow != nil
        if let latest = old.inbox.latestWindow {
            // The safety net's source stays the canvas's window; only the basis marks the reopening.
            old.inbox.put([], unrouted: [], window: latest, basis: -1)
        }
        old.inbox.onArrival = { [weak self, weak old] in
            old?.drainInbox()
            self?.drainClosing()
        }
        old.onSaveFailed = { [weak self] _ in self?.saveFailed("") }
        var pages: [String: InkPage] = [:]
        for id in old.pageIds {
            pages[id] = old.page(id)
        }
        closing.append(Closing(session: old, pages: pages, hadCanvas: hadCanvas))
    }

    /// §3.4 (d), C3-m9: each closing window takes what its inbox holds and saves; a page that changed since it closed is
    /// handed to the path on the screen as an update from outside; a window is let go once it was saved and its canvas
    /// handed over (or it never had one).
    func drainClosing() {
        guard !closing.isEmpty else { return }
        var kept: [Closing] = []
        for var c in closing {
            c.session.drainInbox()
            let failed = c.session.saveAll()
            for id in c.session.pageIds {
                guard let now = c.session.page(id), now != c.pages[id] else { continue }
                c.pages[id] = now
                passOn(now)
            }
            if !failed.isEmpty || (c.hadCanvas && !c.handedOver) {
                kept.append(c)
            }
        }
        closing = kept
    }

    /// A closing window's page reaches the path on the screen as an update (never the virtual page: slots are real).
    private func passOn(_ page: InkPage) {
        switch path {
        case .joined:
            span?.remoteUpdated(page)
        case .onePage:
            if onePage.applyRemote(page) { onShownPageChanged?() }
        case .erasing:
            break
        }
    }

    /// Stage 2 (§3.15, D18, the lead's decision 9 of wave A): the kind stays on one page in this run; N-8 once per device
    /// and kind (never in screenshot mode, where nothing is stored).
    private func fallBack(_ kind: PageKind) {
        fallenBack.insert(kind)
        guard !screenshot, !AppSettings.stageTwoNoticed(kind) else { return }
        AppSettings.markStageTwoNoticed(kind)
        onStageTwo?(kind)
    }

    /// The setting 「前後のページを横につなげる」 changed (§3.1): turning it on decides stage 2 anew. The screen then opens
    /// the page again (`open` saves the old path first).
    func settingChanged(_ on: Bool) {
        if on { fallenBack = [] }
    }

    // MARK: Erasing (§2 #11, #12, H2, H3, C3-M1)

    /// 「全て消す」 (§2 #12, H3, C3-M1): the one page empties and its canvas is made anew (1.2.3's `eraseAll`); every
    /// window — the closing ones and the one on the screen — is cancelled (its timer, its inbox, its number: the old
    /// canvas's last deltas are dropped) and let go; on the joined path a new window opens at `o` reading empty pages
    /// until the engine removed the files (its task, on a later turn) or `eraseDidFinish()` (`erasingStore`).
    func eraseAll(reopen o: Opening?) {
        openedByToday = false
        onePage.eraseAll()
        for c in closing {
            c.session.cancelAll()
        }
        closing = []
        erasingStore = !screenshot
        cloudErasePendingAtErase = sync.state.pendingCloudErase
        band.eraseAll()
        guard path == .joined, let current = span else { return }
        current.cancelAll()
        watches = []
        span = nil
        heading = nil
        guard let o, let device = o.device else {
            path = .erasing
            waitingForScene = true
            band.show(.empty)
            return
        }
        adopt(makeSession(o, device: device))
    }

    /// The engine's `eraseEverything` returned (or threw): the windows read the store again.
    func eraseDidFinish() {
        erasingStore = false
    }

    /// The account's answer (§2 #10, #11; H2, H3, C3-M1), 1.2.3's order: 「残す」 saves first; 「消して始める」 closes the
    /// screen before the engine's `await` — the one page empties and pauses its saves (`beginEraseAndStart`), every window
    /// (closing ones included) is closed without saving and the joined path shows the desk — so nothing of the old account
    /// can reach the new one's store; until the answer a joined page opens no window (`eraseAndStartWaits`: another page,
    /// the kind, 「今日」 show the desk, H2); after the answer the page is read again (`reload`, a new window on the joined
    /// path) and the one page saves again. `closed` is the screen's part right after closing (the selection, the viewport,
    /// the paper); `answered` runs after every answer. Returns the task that awaits the engine.
    @discardableResult
    func chooseAccount(_ choice: AccountChangeChoice, resolve: @escaping (AccountChangeChoice) async -> Void,
                       closed: @escaping () -> Void = {}, answered: @escaping () -> Void = {},
                       reload: @escaping () -> Void) -> Task<Void, Never> {
        if choice == .keepInk {
            saveCurrent() // a stroke of the last 1.5 s goes along with the rest
        }
        if choice == .eraseInk {
            onePage.beginEraseAndStart()
            band.beginEraseAndStart()
            eraseAndStartWaits = true
            for c in closing {
                c.session.closeWithoutSaving()
            }
            closing = []
            if let current = span {
                current.closeWithoutSaving()
                watches = []
                span = nil
                heading = nil
                path = .erasing
            }
            closed()
        }
        let screenshot = self.screenshot
        return Task { @MainActor [weak self] in
            await resolve(choice)
            // The answer came back: the page read again below opens its window (H2).
            self?.eraseAndStartWaits = false
            answered()
            guard let self else { return }
            guard choice != .later, !screenshot else {
                if self.path == .erasing { reload() }
                self.onePage.endEraseAndStart()
                self.band.endEraseAndStart()
                return
            }
            reload()
            self.onePage.endEraseAndStart()
            self.band.endEraseAndStart()
        }
    }

    /// `reloadShownPage` (§2 #13): the one page read again (1.2.3: `onePage.reload(sync.load(pageId))`), or a new window.
    func reloadShown(_ o: Opening) {
        openedByToday = false
        if path == .onePage {
            onePage.reload(sync.load(PageNavigation.pageId(o.kind, focus: o.focus, weekStart: o.weekStart)))
        } else {
            open(o)
        }
        band.reload()
    }

    // MARK: From iCloud (§2 #17, #18, H1)

    /// `SyncEngine.onRemoteUpdate` (§2 #17): the one page takes it when it is the shown page (1.2.3's `applyRemote`; true:
    /// the screen lays the paper out again); the window takes it for any of its pages (its procedures hold it back, D6).
    /// A closing window does not (it is saved and let go).
    @discardableResult
    func remoteUpdated(_ page: InkPage, shownPageId: String) -> Bool {
        // 1.8: a page of the band (its ids are no grid's: neither path below holds one).
        band.applyRemote(page)
        switch path {
        case .onePage:
            guard page.pageId == shownPageId else { return false }
            return onePage.applyRemote(page)
        case .joined:
            span?.remoteUpdated(page)
            return false
        case .erasing:
            return false
        }
    }

    /// 1.7 (docs/R1_7_CONTRACT.md §3.5): an item edit made on this device goes to the path on the screen — the window's
    /// owner page (`SpanSession.applyLocalItemEdit`: the slot, never the window's page) or the one page
    /// (`OnePageSession.applyLocalItemEdit`; the setting off, `fallenBack`). The page after the edit; nil while 「全て消す」 or
    /// 「消して始める」 runs, and when the path does not hold the page (then nothing is written: the caller tells or puts back).
    @discardableResult
    func applyLocalItemEdit(pageId: String, _ edit: (InkPage) -> InkPage) -> InkPage? {
        guard !erasingStore, !eraseAndStartWaits else { return nil }
        switch path {
        case .onePage:
            return onePage.applyLocalItemEdit(pageId: pageId, edit)
        case .joined:
            return span?.applyLocalItemEdit(pageId: pageId, edit)
        case .erasing:
            return nil
        }
    }

    /// 1.8 (docs/R1_8_CONTRACT.md §3.11; role B): the band's handwriting of the shown grid page, for its PDF; nil: no line on it.
    func pdfBand(of gridPageId: String) -> InkPage? {
        guard let id = BandRestore.bandPageId(of: gridPageId), band.isShown else { return nil }
        band.collect?()
        guard let page = band.page(id), page.liveStrokeCount > 0 else { return nil }
        return page
    }

    /// 1.7 (§3.5): the real page `pageId` as the path on the screen holds it (the window's slot or the one page), for the
    /// items' room and their edits; nil when the path does not hold it (or holds only a placeholder not read yet).
    func itemPage(_ pageId: String) -> InkPage? {
        switch path {
        case .onePage:
            return onePage.page.pageId == pageId ? onePage.page : nil
        case .joined:
            guard let span, span.isRead(pageId) else { return nil }
            return span.page(pageId)
        case .erasing:
            return nil
        }
    }

    /// `SyncEngine.onRemoteDelete` (§2 #18, H1): every closing window empties the page too (its last save must not write it
    /// back); the window on the screen empties it; the one page does when it is the shown page (true: the screen clears
    /// the selection and lays the paper out again; its canvas is made anew).
    @discardableResult
    func remoteDeleted(_ pageId: String, shownPageId: String) -> Bool {
        band.remoteDeleted(pageId)
        for c in closing {
            c.session.remoteDeleted(pageId)
        }
        switch path {
        case .onePage:
            guard pageId == shownPageId, onePage.remoteDeleted(pageId) else { return false }
            openedByToday = false
            return true
        case .joined:
            span?.remoteDeleted(pageId)
            return false
        case .erasing:
            return false
        }
    }

    // MARK: The one page's canvas (§2.1, H1, H3; C3-M3)

    /// The one-page canvas's `page:` binding as a get / set pair (CalendarRootScreen's `pageBinding`): it keeps the
    /// identity of the canvas it is made for (`base` and the number now), and a write is taken only while that is the
    /// identity of now — the screen's base read when the write comes in (`currentBase`, as r13's 1c5eb0a read
    /// `canvasBase` in the setter: a switch of the week start moves the base of a month or a day page whose id stays) —
    /// so a canvas made before a rebuild (H1–H3) or a week start switch writes nothing (`OnePageSession.canvasWrote`);
    /// a write taken is the person's own ink (`ownInk`, 1.2.1).
    /// 1.7: it reads the page the canvas is given (`OnePageSession.canvasPage`: the page, without the items' changes while the ink
    /// is the same), so an item operation builds no drawing again.
    func pageBinding(base: String, currentBase: @escaping () -> String,
                     ownInk: @escaping () -> Void) -> (get: () -> InkPage, set: (InkPage) -> Void) {
        let one = onePage
        let madeFor = one.canvasIdentity(base: base)
        return (get: { one.canvasPage }, set: { newValue in
            guard one.canvasWrote(newValue, madeFor: madeFor, base: currentBase()) else { return }
            ownInk()
        })
    }

    // MARK: The window's paper and heading (§3.8, L8, C3-M2, C3-m5, C3-m8)

    /// The window composed `version` (the sink of `windowVersion`): the heading's window is made from it (the bands packed
    /// over the window's days, `AllDayBandLanes` of this window), at once when its first page did not move, else once a
    /// viewport of this version arrives.
    private func windowComposed(_ session: SpanSession, version: Int) {
        guard session === span, let made = makeHeadingSpan(session) else { return }
        let first = session.layout.firstIndex
        if let shown = heading, shown.firstIndex == first {
            heading = Heading(version: version, firstIndex: first, span: made, viewport: shown.viewport)
            pendingHeading = nil
        } else if heading == nil {
            heading = Heading(version: version, firstIndex: first, span: made, viewport: nil)
        } else {
            pendingHeading = Heading(version: version, firstIndex: first, span: made, viewport: nil)
        }
    }

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.8, 0g-20): a month or a year has no all-day band (nor has its one page): its
    /// heading's window is the pages alone (`PaperSpan.window`, bands empty), so `AllDayBandLanes` never cuts a month's or
    /// a year's days into weeks. The week and the day are 1.3's.
    private func makeHeadingSpan(_ session: SpanSession) -> PaperSpan? {
        switch session.kind {
        case .month, .year:
            return PaperSpan.window(for: session.layout, focus: session.focusSlot)
        case .week, .day:
            break
        }
        var days: [DayKey] = []
        var events: [LayoutEvent] = []
        for id in session.pageIds {
            if let range = session.days(of: id) {
                var day = range.start
                while day < range.end {
                    days.append(day)
                    day = day.adding(days: 1)
                }
            }
            events += session.events[id] ?? []
        }
        let c = session.context
        let bands = lanes.bands(session.kind, days: days, events: events, now: c.now, calendar: c.calendar, holidays: c.holidays)
        return PaperSpan(layout: session.layout, bands: bands, focus: session.focusSlot)
    }

    /// The canvas reported its viewport (`onViewportChange`), paired with the window's version as it arrives (L8). The
    /// first one of a new window drains the closing windows on the next turn (§3.4 (d)).
    func viewportArrived(_ viewport: PaperViewport) {
        guard let session = span else { return }
        if let waiting = pendingHeading, waiting.version == session.windowVersion {
            var shown = waiting
            shown.viewport = viewport
            heading = shown
            pendingHeading = nil
        } else if var shown = heading {
            shown.viewport = viewport
            heading = shown
        }
        if !firstViewportSeen {
            firstViewportSeen = true
            Task { @MainActor [weak self] in self?.drainClosing() }
        }
    }

    /// The heading's window with the focus slot of now (the focus follows the paper between two versions).
    var headingSpan: PaperSpan? {
        guard let shown = heading, let session = span else { return nil }
        return PaperSpan(pages: shown.span.pages, bands: shown.span.bands, focus: session.focusIndex - shown.firstIndex)
    }

    /// The events of every page of the window (the sheet of an event on another page, `EventStoreModel.detail(…among:)`).
    var windowEvents: [LayoutEvent] {
        guard let session = span else { return [] }
        return session.pageIds.flatMap { session.events[$0] ?? [] }
    }

    /// The model's events were read for the page that opened (C3-m8): a later `revision` reads the window's again.
    func eventsRead(revision: Int) {
        eventsRevision = revision
    }

    /// `EventStoreModel.revision` moved (C3-m8): the window reads its events again when it rose after the opening's read.
    func eventsChanged(revision: Int) {
        guard path == .joined, let session = span else { return }
        if let read = eventsRevision, revision == read { return }
        eventsRevision = revision
        session.reloadEvents()
    }

    /// The 30 s tick (C3-m5): on the joined path the now line moves when the day changed or any page of the window has
    /// one; the window's context takes `now` and is composed again (C3-M2). True when it did.
    @discardableResult
    func nowTicked(_ now: Date, dayChanged: Bool) -> Bool {
        guard let session = span, Self.nowLineTickDue(dayChanged: dayChanged, window: session.layout) else { return false }
        session.context.now = now
        session.contextChanged()
        return true
    }

    /// C3-m5: the gate of the joined path's tick.
    static func nowLineTickDue(dayChanged: Bool, window: SpanLayout) -> Bool {
        dayChanged || window.pages.contains { $0.nowLine != nil }
    }

    /// The paper's context changed (the holidays, a return to the front's now; C3-M2): the window is composed again.
    func contextChanged(now: Date? = nil, holidays: HolidayCalendar? = nil) {
        guard let session = span else { return }
        if let now { session.context.now = now }
        if let holidays { session.context.holidays = holidays }
        session.contextChanged()
    }

    // MARK: Moving (§2 #5, #6, #7; §3.7, D20)

    /// ◀ ▶ on the joined path: slide one page (the screen bumps `slideTrigger`; the canvas waits under the pen). nil on
    /// the one-page path.
    func move(by delta: Int) -> SpanSession.Move? {
        // 1.4.3 (UX-3): ◀ ▶ end 「今日」's mark (the paper goes where the arrows send it).
        forgetToday()
        guard path == .joined, let session = span else { return nil }
        return session.move(by: delta)
    }

    /// 「今日」 on the joined path (the plan §4.1, the lead's decision): far → a new window, whatever the kind. Near, the week
    /// and the day (1.3): at the overview → slide; today's page already the focus at the overview → nothing (1.2.3: the same
    /// page does not move; review J7); zoomed in → bring today's column on screen from an hour before now. At the capped
    /// overview (P-B6 イ, the lead's decision 7 of 11/18: an iPhone in landscape, about half of the 24 hours on screen) today's
    /// page already the focus is `cappedTodayRect`'s request: the canvas moves y alone to an hour before now when the now line
    /// is off the screen, and nothing while it is on screen.
    /// `viewport` is the last one reported (nil: `ratio`, the stored one, or 1.4.1's `fit`: the kind kept at 等倍,
    /// docs/R1_4_1_CONTRACT.md §16.3.4), `area` the paper area. nil off the joined path.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7, 0g-19; 1.1.1's rule that a month brings today's cell on screen): near, a window of
    /// months has its own answers. Zoomed in past the page's width (`zoomedPastFit`) → today's cell on screen (`todayRect`,
    /// the cell, as the week's column), on whichever page holds it; at the overview and at 等倍 — anywhere one page is not
    /// wider than the screen, so a landscape iPad's 等倍 (fit above the opening zoom) too (review UX-1: 1.1.1's `reveal` would
    /// add its 8 pt margin and stop the band between two months, the focus and the title left on the old one) — another page
    /// → a slide as the week's, and today's page already the focus → `monthTodayRequest`'s y alone (the canvas moves y only
    /// when the cell is off the screen), never nothing. The week and the day keep 1.4.1's `zoomedIn` (their 等倍 counts as
    /// zoomed in).
    /// 1.4.3 (review UX-3): every 「今日」 first lets the last one's mark go (`forgetToday()`); on a window of months a slide or
    /// a reveal toward another page leaves its own (`TodayMark`), so the focus becomes today once the paper is on today's
    /// month (`carriedFocus`, mid-slide and at the stop), and today's page already the focus makes today the focus at once
    /// (`todayFocus`, the screen's). The mark left the answers here as they were.
    /// 1.4.3 (review UX3-R1): past the fit toward another month the rect is `monthTodayRevealRect`'s — the cell, or a rect
    /// a screen wide when 1.1.1's least movement would leave the middle of the screen within the old month's 6 % (today in
    /// an edge column) — so the focus page becomes today's month and the stop there brings today.
    /// 1.4.3, D1y (§3.7, §5.4, 0g-19, 0g-23; the month's answers above as the precedent: reviews UX-1, UX-2 (a), UX-3,
    /// UX3-R1): a window of years answers as a window of months — zoomed in past the fit (`zoomedPastFit`) today's cell
    /// (`todayRect`'s year branch, through `monthTodayRevealRect` toward another year); at or below 等倍 another year → a slide,
    /// today's year already the focus → `monthTodayRequest`'s y alone (today's cell of the year) — except at the capped overview
    /// of an iPhone in landscape (P-B6 イ: the year's cap of 3 pages, `atCappedOverview`), where today's year already the focus
    /// is `cappedTodayRect`'s request as the capped week's: y alone, to two rows above today's (`PageNavigation.initialScrollY`),
    /// when the bottom of today's cell is off the screen. The capped overview is asked first for every kind (the month has no
    /// cap, so its answers are the same; the week and the day have no `monthTodayRequest`, so theirs are the same too):
    /// `todayRequest`, the one rule of today's page already the focus.
    /// 1.9: with a start hour the week and the day at an overview that holds the whole day have a request too (`startHourTodayRequest`)
    /// where they answered `.stay`, and their slide lands with it as the month's does (`TodayMark`, `todayArrival`).
    /// 1.4.3 (§3.7: 「今日のマスが画面に入るように縦も合わせる」; the lead's decision of 11/28, in place of review UX-2 (b)): a slide
    /// of a window of months or years keeps y (the canvas's now-line request does nothing while the band moves), so its mark
    /// keeps the inputs given here (`TodayMark.arrival`), and the stop on today's month or year hands the screen the request
    /// a second 「今日」 would give there (`stopped`'s `reveal`, `todayArrival`): y alone, only when the bottom of today's
    /// cell is off the screen. The answers here are unchanged.
    /// 1.4.3 (review F1 of that decision): 「今日」 pressed again while the last one's slide is on its way, the middle of the
    /// screen already on today's page (the focus followed it, so the answer is today's page's request), keeps the last one's
    /// mark: the canvas drops a request while the band moves (`revealNowLine`), and the mark's stop on today's page brings it
    /// then (`todayArrival`, once). Every other 「今日」 lets the mark go as before.
    func today(_ day: DayKey, now: Date, viewport: PaperViewport?, area: CGSize, ratio: CGFloat, fit: Bool = false) -> Today? {
        let running = heldTodayMark
        forgetToday()
        reopenInputs = nil
        guard path == .joined, let session = span else { return nil }
        switch session.today(day) {
        case .reopen(let focus):
            reopenInputs = (area, ratio, fit)
            return .reopen(focus)
        case .slide(let pages):
            let kind = session.layout.kind
            let zoomed = Self.zoomedForToday(layout: session.layout, viewport: viewport, area: area, ratio: ratio, fit: fit)
            let shown = viewport.flatMap { $0.width > 0 ? $0 : nil }
                ?? Self.bandViewport(layout: session.layout, focusPageId: session.focusPageId, now: now,
                                     calendar: session.context.calendar, area: area, ratio: ratio, fit: fit)
            if !zoomed, pages != 0 {
                let middle = Self.planMiddle(firstIndex: session.layout.firstIndex, viewport: shown, pageWidth: session.plan.pageWidth)
                markToday(day, pages: pages, in: session,
                          arrival: TodayMark.Arrival(now: now, area: area, ratio: ratio, fit: fit, middle: middle))
                return .slide(pages)
            }
            if !zoomed {
                guard let rect = Self.todayRequest(layout: session.layout, pageId: session.focusPageId, now: now,
                                                   calendar: session.context.calendar, shown: shown)
                    ?? startHourTodayRequest(on: session.focusPageId, in: session, now: now)
                else { return .stay }
                // Review F1: the last 「今日」's slide still on its way here (its mark held, its stop on today's page not come).
                if let running, running.arrival != nil, running.today == day, running.to == session.focusIndex {
                    todayMark = running
                }
                revealWindowId = session.id
                return .reveal(rect)
            }
            let todayPage = session.plan.pageId(at: session.plan.index(containing: day))
            guard let cell = Self.todayRect(layout: session.layout, pageId: todayPage, now: now, calendar: session.context.calendar,
                                            viewport: shown, area: area)
            else { return nil }
            // 1.4.3 (review UX3-R1): a window of months or years, toward another page, lands the middle of the screen on
            // today's month or year.
            let rect = kind == .month || kind == .year
                ? Self.monthTodayRevealRect(layout: session.layout, cell: cell, pageId: todayPage, focusSlot: session.focusSlot,
                                            viewport: shown, area: area)
                : cell
            revealWindowId = session.id
            markToday(day, pages: pages, in: session)
            return .reveal(rect)
        }
    }

    /// 1.4.3 (review UX-3): `today`'s mark on a window of months or years whose answer sends the paper `pages` pages away, to
    /// today's page (a slide, or zoomed in past the fit the reveal of the cell); nothing for the focus page itself
    /// (`todayFocus`) and for the week and the day (their focus keeps 1.3's carry). A slide's mark keeps `arrival` (§3.7, the
    /// lead's decision of 11/28: `todayArrival`). 1.9: a slide of the week and the day too with a start hour, for its `arrival` alone.
    private func markToday(_ day: DayKey, pages: Int, in session: SpanSession, arrival: TodayMark.Arrival? = nil) {
        guard session.kind == .month || session.kind == .year || (arrival != nil && startHour() != nil), pages != 0 else { return }
        todayMark = TodayMark(windowId: session.id, today: day, from: session.focusIndex, to: session.focusIndex + pages,
                              since: clock(), arrival: arrival)
    }

    /// 1.9: 「今日」 on today's week or day `pageId` at an overview that holds the whole day, with a start hour: the canvas's now-line request
    /// (`InkCanvasView.nowLineRevealRect`, as the capped week's), so nothing moves while the now line is on the screen, and else y alone
    /// goes to the start hour, or before that hour to an hour before now. nil without a start hour (1.8: nothing moves).
    private func startHourTodayRequest(on pageId: String, in session: SpanSession, now: Date) -> CGRect? {
        guard let hour = startHour(), let slot = session.layout.slot(ofPage: pageId),
              let lines = StartHourOpening.todayLines(hour, in: session.layout.pages[slot], now: now, calendar: session.context.calendar) else { return nil }
        return InkCanvasView.nowLineRevealRect(top: lines.top, nowLine: lines.nowLine)
    }

    /// 1.4.3 (review UX-3): 「今日」's mark goes — at every stop but one on the way (`todayStopped(on:)`), at ◀ ▶ (`move`), at
    /// every opening (`open`: another page, a kind or a week start switched, far 「今日」's new window, an import, an
    /// account's answer) and at the next 「今日」 (`today`, whatever it answers; review F1: a slide's mark comes back when that
    /// 「今日」 answers today's page's request before the slide's stop there).
    private func forgetToday() {
        todayMark = nil
    }

    /// 「今日」's mark while it holds: made for the window on the screen, less than `todayMarkGrace` since it was made or since
    /// its last stop on the way.
    private var heldTodayMark: TodayMark? {
        guard let mark = todayMark, mark.windowId == span?.id, clock().timeIntervalSince(mark.since) < Self.todayMarkGrace else {
            return nil
        }
        return mark
    }

    /// 1.4.3 (review UX-3): the focus 「今日」 makes at once on a window of months whose focus page already holds today
    /// (`today`'s `.reveal` of `monthTodayRequest`, or zoomed in past the fit of the cell, or `.stay`): today. Nothing slides
    /// and no stop comes to carry it, so the screen sets it and remembers it (`remember`, not in screenshot mode), as 1.4.2's
    /// 「今日」 opened the month's one page at today. nil off the joined path, for another page of the window (the paper's stop
    /// there brings today: `carriedFocus`), far away (`.reopen`: the new window opens at today) and for the week and the day,
    /// whose focus 「今日」 on their page keeps (1.3's, the frozen ScreenPathsSpanTests).
    /// 1.4.3, D1y (the month's precedent; 1.4.2's one-page year opened at today too): a window of years whose focus page is
    /// today's year likewise (`.reveal` of `monthTodayRequest` or of `cappedTodayRect`, or past the fit of the cell).
    func todayFocus(_ day: DayKey) -> DayKey? {
        guard path == .joined, let session = span, session.kind == .month || session.kind == .year,
              session.today(day) == .slide(pages: 0) else { return nil }
        return day
    }

    /// 1.4.3 (review UX-2 (a); docs/R1_4_3_CONTRACT.md §3.7, §6.4): 「今日」 far away (`today`'s `.reopen`) opened a new window
    /// of months at today (the screen's `show`): the rect its canvas reads at its first layout (`revealRect(_:for:)`, bound
    /// to the new window), so today's cell comes on screen as on 1.1.1's one page, where the month opens at its top (on a
    /// landscape iPad at 等倍 the fifth and sixth rows are below the screen). Zoomed in past the page's width
    /// (`zoomedPastFit`, as the window opens: the stored ratio or 1.4.1's `fit`) it is the cell; else
    /// `monthOpeningTodayRect`'s, whose x (the focus page's middle, no width) never moves the band. nil off the joined path,
    /// for a kind that is not the month or the year (the week and the day are 1.3's) and when the focus page does not hold
    /// today. 1.4.3, D1y: a window of years opened at today likewise brings today's cell (on a landscape iPad at 等倍 about 14
    /// of the 31 rows are on screen); the capped year (P-B6 イ) opens two rows above today's row already (`cappedOpeningY`),
    /// where the cell is on screen and nothing moves.
    /// The screen's call (goToday's `.reopen`, right after its `show`): the rect below from the inputs `today` kept with its
    /// `.reopen` (`reopenInputs`), taken once. nil when the last 「今日」 did not answer `.reopen`.
    /// 1.9: it also says that 「今日」 opened this window (`openedByToday`), the week's and the day's too, whose rect stays nil.
    func reopenedToday(now: Date) -> CGRect? {
        guard let inputs = reopenInputs else { return nil }
        reopenInputs = nil
        openedByToday = true
        return reopenedToday(now: now, area: inputs.area, ratio: inputs.ratio, fit: inputs.fit)
    }

    func reopenedToday(now: Date, area: CGSize, ratio: CGFloat, fit: Bool = false) -> CGRect? {
        guard path == .joined, let session = span, session.layout.kind == .month || session.layout.kind == .year else { return nil }
        let pastFit = Self.zoomedPastFit(layout: session.layout, viewport: nil, area: area, ratio: ratio, fit: fit)
        guard let rect = Self.monthOpeningTodayRect(layout: session.layout, pageId: session.focusPageId, now: now,
                                                    calendar: session.context.calendar, pastFit: pastFit) else { return nil }
        revealWindowId = session.id
        return rect
    }

    /// 1.9: 「今日」 opened today on the one page (the screen's call, right after its `show`): `openedByToday`.
    func noteOpenedByToday() {
        openedByToday = true
    }

    /// 1.4.3 (review UX-2 (a)): the rect (band lu) a window of months opened by 「今日」 brings on screen at its first layout
    /// (1.1.1's `reveal`, least movement): past the fit today's cell (`PageNavigation.todayRect` with the page's origin added),
    /// else a rect of no width at the middle of the focus page — which the opening keeps on screen (in the middle at the
    /// overview, `applyBandOpening`; the page across the screen at 等倍) — and the cell's height, so y alone moves, to the
    /// cell, only when the cell is off the screen. nil for a page that is not a month (since D1y: or a year) or does not
    /// hold today.
    /// 1.4.3, D1y: a year page's too — today's cell of the year (`PageNavigation.todayRect` answers a month or a year page
    /// holding today, nil for a week or a day), with the same two forms; the name stays the month's (D1b's tests call it).
    static func monthOpeningTodayRect(layout: SpanLayout, pageId: String, now: Date, calendar: Calendar, pastFit: Bool) -> CGRect? {
        guard let slot = layout.slot(ofPage: pageId),
              let cell = PageNavigation.todayRect(layout.pages[slot], now: now, calendar: calendar) else { return nil }
        let origin = layout.origin(ofSlot: slot)
        if pastFit { return cell.offsetBy(dx: origin, dy: 0) }
        return CGRect(x: origin + layout.plan.pageWidth / 2, y: cell.minY, width: 0, height: cell.height)
    }

    /// The screen's `revealRect` as the canvas of the window `session` takes it (S6, review S6-LT-1): 「今日」's rect only
    /// for the window it was made for (`revealWindowId`), else nil. A window opened anew without the screen's `show` (which
    /// forgets the rect, 1.1.1) — after an import (`importDidFinish`), an account answer (`reloadShown`) or 「全て消す」
    /// (`eraseAll`) — would otherwise read, at its first layout, a cell of the old window's band lu and take its paper there
    /// (InkCanvasSpanTests.testALeftTodayRectMovesANewWindowsFirstLayout); it opens as without 「今日」 instead. A rect the
    /// one page left (1.1.1, page lu) never reaches a window either. The one page's canvas still takes the screen's rect as
    /// 1.2.3 does.
    func revealRect(_ rect: CGRect?, for session: SpanSession) -> CGRect? {
        guard let rect, revealWindowId == session.id else { return nil }
        return rect
    }

    /// 1.8 (§3.11 P-7): `rect` (band lu) for the screen's `revealRect`, made for the window on the screen; nil on the one page.
    func revealOnWindow(_ rect: CGRect) -> CGRect? {
        guard path == .joined, let session = span else { return nil }
        revealWindowId = session.id
        return rect
    }

    /// 1.8 (docs/R1_8_CONTRACT.md §3.7, §3.8): a place of one page of the window (`rect`, page lu) for the screen's `revealRect`,
    /// in band lu, made for this window. Its x is kept inside the page (5 % of the width from each side), so the least movement
    /// that shows it never pulls the paper toward another page. nil on the one page (its canvas takes page lu) and for a page
    /// the window does not hold.
    func revealOnPage(_ rect: CGRect, pageId: String) -> CGRect? {
        guard path == .joined, let session = span, let slot = session.layout.slot(ofPage: pageId) else { return nil }
        revealWindowId = session.id
        return Self.onPage(rect, origin: session.layout.origin(ofSlot: slot), width: session.layout.plan.pageWidth)
    }

    /// `rect` (page lu) on a page at `origin` (band lu) of `width`, its x kept 5 % of the width inside the page.
    static func onPage(_ rect: CGRect, origin: CGFloat, width: CGFloat) -> CGRect {
        let margin = width * 0.05
        let minX = min(max(rect.minX, margin), width - margin), maxX = min(max(rect.maxX, margin), width - margin)
        return CGRect(x: origin + minX, y: rect.minY, width: max(0, maxX - minX), height: rect.height)
    }

    /// Whether the paper is zoomed in past the overview (the ratio of the reported zoom over the window's opening zoom,
    /// `SpanPlan.zoomBounds`: the cap's on an iPhone in landscape, P-B6 イ; before a report, the stored ratio, or with 1.4.1's
    /// `fit` (the kind kept at 等倍, docs/R1_4_1_CONTRACT.md §16.3.4) the ratio of the fit over `area`'s bounds: true wherever
    /// the fit is above the opening zoom, false where they are the same (an iPhone 18 Pro Max's portrait week), as the
    /// answer will be once the canvas reported it).
    static func zoomedIn(layout: SpanLayout, viewport: PaperViewport?, area: CGSize, ratio: CGFloat, fit: Bool = false) -> Bool {
        guard let viewport, viewport.width > 0 else {
            guard fit else { return ratio > overviewRatio }
            let bounds = layout.plan.zoomBounds(overview: InkCanvasView.bandOverview(layout), viewport: area)
            return ZoomPolicy.ratio(forZoom: bounds.fit, bounds: bounds) > overviewRatio
        }
        let bounds = layout.plan.zoomBounds(overview: InkCanvasView.bandOverview(layout),
                                            viewport: CGSize(width: viewport.width, height: area.height))
        return ZoomPolicy.ratio(forZoom: viewport.zoom, bounds: bounds) > overviewRatio
    }

    /// 1.4.3 (review UX-1; docs/R1_4_3_CONTRACT.md §1.2, §3.7): whether a window of months (since D1y: or of years, the same
    /// rule) is zoomed in past one page's width
    /// across the screen (`zoomedIn`, and the zoom above the bounds' fit, clamped as the canvas takes it, by more than
    /// `overviewRatio`'s 0.05 %): only then does 「今日」 bring today's cell with 1.1.1's `reveal`. At 等倍 (`fit` before a
    /// report, or a reported zoom at the fit) and below it the page is not wider than the screen, so 「今日」 slides by pages
    /// as at the overview. `viewport` is the last one reported (it decides once there), else `fit`, else the stored `ratio`
    /// over `area`'s bounds.
    static func zoomedPastFit(layout: SpanLayout, viewport: PaperViewport?, area: CGSize, ratio: CGFloat, fit: Bool = false) -> Bool {
        guard zoomedIn(layout: layout, viewport: viewport, area: area, ratio: ratio, fit: fit) else { return false }
        let overview = InkCanvasView.bandOverview(layout)
        if let viewport, viewport.width > 0 {
            let bounds = layout.plan.zoomBounds(overview: overview, viewport: CGSize(width: viewport.width, height: area.height))
            return viewport.zoom > bounds.clamped(bounds.fit) * overviewRatio
        }
        guard !fit else { return false }
        let bounds = layout.plan.zoomBounds(overview: overview, viewport: area)
        return ZoomPolicy.zoom(forRatio: ratio, bounds: bounds) > bounds.clamped(bounds.fit) * overviewRatio
    }

    /// Whether 「今日」 finds the paper zoomed in: a window of months or years past the fit (`zoomedPastFit`), a week or a day past the
    /// opening zoom (`zoomedIn`: 1.4.1's 等倍 counts).
    private static func zoomedForToday(layout: SpanLayout, viewport: PaperViewport?, area: CGSize, ratio: CGFloat, fit: Bool) -> Bool {
        layout.kind == .month || layout.kind == .year
            ? zoomedPastFit(layout: layout, viewport: viewport, area: area, ratio: ratio, fit: fit)
            : zoomedIn(layout: layout, viewport: viewport, area: area, ratio: ratio, fit: fit)
    }

    /// The rect (band lu) 「今日」 reveals on `pageId` zoomed in (§4.1): today's column (the week's, or the day page's width)
    /// from an hour before now, one screen high.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7, 0g-19): a month page's is today's cell (`PageNavigation.todayRect`, the one page's
    /// rect of 1.1.1, in the page's lu) with the page's origin added, so 1.1.1's `reveal` brings the cell on screen with the
    /// least movement. 1.4.3, D1y (§3.7: 「今日のマスの矩形」): a year page's likewise, today's cell of the year
    /// (`PageNavigation.todayRect` answers a month or a year page holding today) with the page's origin added; before, the year
    /// had the rect below (the page's width from two rows above today's, `PageNavigation.initialScrollY`).
    static func todayRect(layout: SpanLayout, pageId: String, now: Date, calendar: Calendar, viewport: PaperViewport,
                          area: CGSize) -> CGRect? {
        guard let slot = layout.slot(ofPage: pageId), viewport.zoom > 0, viewport.width > 0 else { return nil }
        let page = layout.pages[slot]
        let origin = layout.origin(ofSlot: slot)
        if page is MonthPageLayout || page is YearPageLayout, let cell = PageNavigation.todayRect(page, now: now, calendar: calendar) {
            return cell.offsetBy(dx: origin, dy: 0)
        }
        let zoom = viewport.zoom
        let today = DayKey(now, calendar: calendar)
        var column = CGRect(x: origin, y: 0, width: page.size.width, height: page.size.height)
        if let week = page as? WeekPageLayout, let index = week.days.firstIndex(of: today) {
            column = week.columnFrame(index).offsetBy(dx: origin, dy: 0)
        }
        let top = PageNavigation.initialScrollY(page, now: now, calendar: calendar)
        let height = area.height > 0 ? area.height / zoom : page.size.height
        return CGRect(x: column.minX, y: top + ZoomPolicy.revealMargin / zoom, width: column.width, height: height)
    }

    /// 1.4.3 (review UX3-R1; docs/R1_4_3_CONTRACT.md §3.7): what 「今日」 zoomed in past the fit hands the canvas of a window of
    /// months for today's `cell` (band lu, `todayRect`) on the page `pageId`. On the focus page (slot `focusSlot`) it is the
    /// cell. On another month it is the cell too when 1.1.1's `reveal` of it (the canvas's: `ZoomPolicy.revealOffset` from
    /// the screen's `viewport`, then the clamp to the band) leaves the middle of the screen on today's month at least
    /// `monthTodayFocusMargin` past the 6 % hysteresis of `SpanPlan.focus`, so the focus page becomes today's and the paper's
    /// stop there brings today (`carriedFocus`, review UX-3 (2)). Else — today in a column near the page's edge, the
    /// least movement putting the cell at the edge of the screen it comes in from (Fri–Sun back from a later month, Mon–Tue
    /// from an earlier one) and the middle of the screen still within the old month's 6 % — it is a rect a screen wide
    /// (`viewport.width` in lu, with 1.1.1's margin), which the canvas lines up with the screen's left edge, so the middle
    /// of the screen goes to the nearest point of today's month that far past the hysteresis. Its y and height are the
    /// cell's, so y moves as before. The cell stays on screen with 1.1.1's margin (the margin is at most a column's 200 lu
    /// less twice the hysteresis, halved); a cell wider than the screen covers it. A window that is not of months and a
    /// viewport or a cell that is not usable: the cell.
    /// 1.4.3, D1y (the month's precedent for the year; the name stays, D1b's tests call it): a window of years likewise, today's
    /// cell of the year toward another year, with the same margin past the hysteresis (the year is 1,400 lu wide too: 84 lu).
    /// The year's cells are a month's 112 lu, and its highest zoom on a phone is 2 × its readable zoom (`ZoomPolicy.maxZoom`:
    /// 2.68, a screen down to about 140 lu), so a rect that puts the middle of the screen past the hysteresis can leave a cell
    /// of December (back from a later year) partly off the screen: then the cell wins (1.1.1's least movement, the cell
    /// itself) and the focus may stay on the old year (it reaches today's year at the next stop the person makes there). The
    /// month's answers are unchanged (that check is the year's).
    static func monthTodayRevealRect(layout: SpanLayout, cell: CGRect, pageId: String, focusSlot: Int, viewport: PaperViewport,
                                     area: CGSize) -> CGRect {
        guard layout.kind == .month || layout.kind == .year, let slot = layout.slot(ofPage: pageId), slot != focusSlot,
              viewport.zoom.isFinite, viewport.zoom > 0, viewport.width.isFinite, viewport.width > 0,
              viewport.offsetX.isFinite, cell.minX.isFinite, cell.width.isFinite else { return cell }
        let zoom = viewport.zoom
        let half = viewport.width / 2 / zoom
        let screen = CGSize(width: viewport.width, height: area.height.isFinite && area.height > 0 ? area.height : 1)
        let least = ZoomPolicy.revealOffset(rect: cell, zoom: zoom, viewport: screen, current: CGPoint(x: viewport.offsetX, y: 0)).x
        let middle = min(max(least, 0), max(0, layout.size.width * zoom - viewport.width)) / zoom + half
        let width = layout.plan.pageWidth
        let inset = SpanPlan.focusHysteresis * width + monthTodayFocusMargin
        let low = layout.origin(ofSlot: slot) + inset
        let high = layout.origin(ofSlot: slot) + width - inset
        guard low < high, middle < low || middle > high else { return cell }
        let left = min(max(middle, low), high) - half
        if layout.kind == .year {
            // The screen would span [left, left + 2 × half] (lu); the cell with 1.1.1's margin must stay inside it.
            let margin = ZoomPolicy.revealMargin / zoom
            guard cell.minX - margin >= left - 0.001, cell.maxX + margin <= left + 2 * half + 0.001 else { return cell }
        }
        return CGRect(x: left + ZoomPolicy.revealMargin / zoom, y: cell.minY, width: viewport.width / zoom, height: cell.height)
    }

    /// 1.4.3 (review UX3-R1): how far (lu) past the 6 % hysteresis of `SpanPlan.focus` (84 lu of a month's 1,400)
    /// `monthTodayRevealRect` puts the middle of the screen on today's month. At most 16 lu (a column's 200 less twice
    /// the hysteresis, halved), so a cell in an edge column stays on screen with 1.1.1's margin. The year (D1y) uses the
    /// same 8 lu; its 112 lu columns are under twice the hysteresis, so there the cell is checked instead (above).
    static let monthTodayFocusMargin: CGFloat = 8

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7, 0g-19): 「今日」 on a month window at the overview whose focus page `pageId` holds
    /// today (`now`): the request with no x the capped week's 「今日」 hands the canvas (`InkCanvasView.nowLineRevealRect`, band
    /// lu; read back by `nowLineRevealLines`). Its "line" is the bottom of today's cell and its top the cell's top less 1.1.1's
    /// margin (`ZoomPolicy.revealMargin`, at `zoom`), so the canvas (`Coordinator.revealNowLine`) moves y alone, to the cell's
    /// top, only while the cell's bottom is off what the paper shows (above the top of the screen or below the bottom
    /// clearance), and nothing while it is on screen; x never moves (the month's overview already shows its page across:
    /// 1.1.1's `reveal` would add its 8 pt margin on the x of an edge column and push the band off its page). nil for a page
    /// that is not a month (since D1y: or a year) or does not hold today.
    /// 1.4.3, D1y (the month's precedent): a year page's too — today's cell of the year (`PageNavigation.todayRect` answers a
    /// month or a year page holding today, nil for a week or a day), at the year's overview and at 等倍 (on a landscape iPad
    /// about 14 of the 31 rows on screen), so y moves only when today's cell is off the screen. The capped year is
    /// `cappedTodayRect`'s instead (`today` asks it first). The name stays the month's (D1b's tests call it).
    static func monthTodayRequest(layout: SpanLayout, pageId: String, now: Date, calendar: Calendar, zoom: CGFloat) -> CGRect? {
        guard let slot = layout.slot(ofPage: pageId),
              let cell = PageNavigation.todayRect(layout.pages[slot], now: now, calendar: calendar), zoom.isFinite, zoom > 0 else { return nil }
        return InkCanvasView.nowLineRevealRect(top: max(0, cell.minY - ZoomPolicy.revealMargin / zoom), nowLine: cell.maxY)
    }

    /// The request 「今日」 hands the canvas for today's page `pageId` at or below 等倍 (`today`'s answer when it is the focus
    /// page; since the lead's decision of 11/28 also the stop of 「今日」's slide on it, `todayArrival`), `shown` the screen's
    /// viewport (the last one reported, or the first frame's): at the capped overview `cappedTodayRect`'s (the capped week's,
    /// day's and, since D1y, year's), else `monthTodayRequest`'s (a month or a year page). nil for a week or a day page above
    /// the cap (1.2.3's 「今日」 on the page shown: `.stay`) and for a page that does not hold today.
    static func todayRequest(layout: SpanLayout, pageId: String, now: Date, calendar: Calendar, shown: PaperViewport) -> CGRect? {
        if atCappedOverview(layout: layout, width: shown.width, zoom: shown.zoom),
           let rect = cappedTodayRect(layout: layout, pageId: pageId, now: now, calendar: calendar, viewport: shown) {
            return rect
        }
        return monthTodayRequest(layout: layout, pageId: pageId, now: now, calendar: calendar, zoom: shown.zoom)
    }

    // MARK: The capped overview (P-B6 イ; the lead's decisions 6 and 7 of 11/18)

    /// Whether `zoom` is the capped overview of a paper area `width` pt wide: the iPhone's landscape overview of a window with
    /// the cap (`SpanPlan.overviewCap`; 3 weeks / 5 days across, zoom = width ÷ (pages × the paper's width), the lowest and
    /// the opening zoom of `SpanPlan.zoomBounds` there), which holds only about half of the 24 hours. Every other overview —
    /// an iPad, the iPhone in portrait (its cap is below its lowest zoom), a window without the cap, a first frame whose
    /// height is not measured yet (the width alone: the cap is not applied) — and a zoomed-in paper are above it: false.
    static func atCappedOverview(layout: SpanLayout, width: CGFloat, zoom: CGFloat) -> Bool {
        guard layout.plan.overviewCap, width.isFinite, width > 0, zoom.isFinite, zoom > 0,
              let pages = SpanPlan.overviewCapPages(layout.kind, deviceClass: layout.plan.deviceClass, orientation: .landscape)
        else { return false }
        return zoom <= width / (pages * ZoomPolicy.paperWidth(layout.kind)) * overviewRatio
    }

    /// Where today's page opens at the capped overview (the lead's decision 6, paper lu): an hour before now (not above
    /// 0:00), `PageNavigation.initialScrollY`'s rule of a zoomed-in page, read from the page's own now line (the now and the
    /// calendar the window was laid out with; screenshot mode's 「今日」 too). nil when the page does not hold today (it
    /// opens at 0:00, as every page did).
    /// 1.4.3, D1y (§3.7, §5.4, 0g-19, 0g-23: the year's cap of 3 pages works from 1.4.3): the capped year opens two rows above
    /// today's row, `PageNavigation.initialScrollY`'s rule of the year (`rows[max(0, day − 3)]`), with today's day read from
    /// the page's own today's cell (`todayCell`: the year has no now line; the now it was laid out with); nil when the year
    /// does not hold today (it opens at its top). So the capped year opens there with the focus year in the middle, in normal
    /// use too (`shotPaperOffset`).
    static func cappedOpeningY(layout: SpanLayout, pageId: String) -> CGFloat? {
        guard let slot = layout.slot(ofPage: pageId) else { return nil }
        if let year = layout.pages[slot] as? YearPageLayout {
            guard let day = year.todayCell?.yearMonthDay?.day else { return nil }
            let index = max(0, day - 3)
            return index < year.rows.count ? year.rows[index].frame.minY : 0
        }
        guard let line = layout.pages[slot].nowLine else { return nil }
        let minutes = max(line.minute - 60, 0)
        if let week = layout.pages[slot] as? WeekPageLayout { return week.minutesToY(minutes) }
        if let day = layout.pages[slot] as? DayPageLayout { return day.minutesToY(minutes) }
        return nil
    }

    /// What 「今日」 hands the canvas when today's page is already the focus at the capped overview (the lead's decision 7):
    /// the canvas's now-line request (`InkCanvasView.nowLineRevealRect`, band lu), an hour before now
    /// (`PageNavigation.initialScrollY`, not above 0:00; decision 6's height) and the now line. The screen does not know the
    /// paper's y, so the canvas decides (`InkCanvasView.Coordinator.revealNowLine`): when the now line is outside what the
    /// paper shows (the top of the screen down to the bottom clearance), y alone goes to an hour before now; while it is
    /// on screen nothing moves (PB6-RV-I1). The request has no x: x never moves, and 1.1.1's reveal leaves the paper alone
    /// if it ever reads one (PB6-RV-I5: a canvas's first layout under a rect left from another window). `viewport` is the
    /// screen's (its zoom and width measured). nil when today is not on `pageId`.
    /// 1.4.3, D1y (§3.7, 0g-19, 0g-23): the capped year's likewise, its "line" the bottom of today's cell and its top two rows
    /// above today's row (`PageNavigation.initialScrollY` of the year, the row `cappedOpeningY` opens at): when the bottom of
    /// today's cell is off what the paper shows, y alone goes there; while it is on screen nothing moves.
    static func cappedTodayRect(layout: SpanLayout, pageId: String, now: Date, calendar: Calendar, viewport: PaperViewport) -> CGRect? {
        guard let slot = layout.slot(ofPage: pageId), viewport.zoom.isFinite, viewport.zoom > 0,
              viewport.width.isFinite, viewport.width > 0 else { return nil }
        let page = layout.pages[slot]
        let today = DayKey(now, calendar: calendar)
        let minute = TimedEventEngine.minutesOfDay(now, calendar: calendar)
        let line: CGFloat
        if let week = page as? WeekPageLayout, week.days.contains(today) {
            line = week.minutesToY(minute)
        } else if let day = page as? DayPageLayout, day.day == today {
            line = day.minutesToY(minute)
        } else if let year = page as? YearPageLayout, let cell = PageNavigation.todayRect(year, now: now, calendar: calendar) {
            line = cell.maxY
        } else {
            return nil
        }
        return InkCanvasView.nowLineRevealRect(top: PageNavigation.initialScrollY(page, now: now, calendar: calendar), nowLine: line)
    }

    /// The paper stopped on a focus page (`onSpanStop`; §3.7, D20, C3-m6, C3-m7): the screen's focus moves to it keeping
    /// its weekday and is remembered (`lastPageKind` / `lastFocusDate`, not in screenshot mode); when a visit ended, the
    /// pages are saved and the week start's boundary runs (`boundary`: `runWeekStartCheck(atBoundary: true)` and its
    /// switch, as at `show`, after `focusMoved` told the screen its new focus); once the window's pages are read (none of
    /// them a placeholder: a shift's pages are read after its stop), a window over the cap falls back to one page.
    /// 1.4.3 (review UX-3): the focus is `carriedFocus`'s (on a window of months or years, today at the stop on today's month
    /// or year after 「今日」), and the stop lets 「今日」's mark go unless it is on the way (`todayStopped(on:)`).
    /// 1.4.3 (§3.7; the lead's decision of 11/28): the stop of 「今日」's slide on today's month or year brings `reveal`
    /// (`todayArrival`, asked before the mark goes), for the window on the screen still (a week start switched at the boundary
    /// opened another) and not when the window falls back to one page.
    func stopped(_ stop: SpanSession.Stop, focus: DayKey, kind: PageKind, weekStart: WeekStart, focusMoved: (DayKey) -> Void = { _ in },
                 boundary: () -> Void) -> Stopped {
        stops += 1
        shotStateChanged()
        let next = carriedFocus(focus, kind: kind, weekStart: weekStart, movedTo: stop.focusDay)
        let arrival = todayArrival(on: stop.focusDay)
        todayStopped(on: stop.focusDay)
        Self.remember(kind: kind, focus: next, screenshot: screenshot, defaults: defaults)
        focusMoved(next)
        if stop.ended != nil {
            saveCurrent()
            boundary()
        }
        var heavy = false
        // C3-m6: only on the reads' count — after the window's pages were read (its version moved since it opened, and no
        // page that came in with a shift is still a placeholder estimated from its file; review J3).
        if let session = span, session.fallsBackToOnePage, session.windowVersion != openedVersion, !session.hasUnreadPages {
            heavy = true
            fallBack(kind)
        }
        guard !heavy, let arrival, arrival.windowId == span?.id else {
            return Stopped(focus: next, visitEnded: stop.ended, fallBack: heavy)
        }
        revealWindowId = arrival.windowId
        return Stopped(focus: next, visitEnded: stop.ended, fallBack: heavy, reveal: arrival.rect)
    }

    /// The screen's focus as the focus page moved to the page whose first day is `pageFirstDay`: the one rule of the stop
    /// (`stopped`) and of the slide in between (the screen's `spanFocusMoved`). 1.4.3 (review UX-3): on a window of months,
    /// while 「今日」's mark holds (`heldTodayMark`: this window, within `todayMarkGrace`), today's month brings today itself —
    /// mid-slide or at the stop, whichever reaches it first — as 1.4.2's 「今日」 opened the month's one page at today.
    /// Everything else is `focus`'s answer, unchanged: another month (the months on the way keep the day of the month, §3.6),
    /// a month the person scrolled to without 「今日」, and the week and the day (1.3's, the frozen ScreenPathsSpanTests).
    /// 1.4.3, D1y (the month's precedent): a window of years likewise — today's year (`pageFirstDay`, its January 1, in
    /// today's year) brings today itself while the mark holds; the years on the way keep their month and day (§3.6).
    func carriedFocus(_ focus: DayKey, kind: PageKind, weekStart: WeekStart, movedTo pageFirstDay: DayKey) -> DayKey {
        if kind == .month, let mark = heldTodayMark, mark.today.year == pageFirstDay.year, mark.today.month == pageFirstDay.month {
            return mark.today
        }
        if kind == .year, let mark = heldTodayMark, mark.today.year == pageFirstDay.year {
            return mark.today
        }
        return Self.focus(focus, kind: kind, weekStart: weekStart, movedTo: pageFirstDay)
    }

    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7: 「今日のページが窓の中なら滑って行き、今日のマスが画面に入るように縦も合わせる（今日の
    /// マスがもう見えていれば縦は動かさない）」, and the capped year's 「今日の行が見えていなければ縦だけ動く」; the lead's decision of
    /// 11/28, in place of review UX-2 (b)): the stop of the paper on the page whose first day is `pageFirstDay` and 「今日」's
    /// slide. When the stop is on today's month or year (the mark's `to`) while the mark holds and was made by a slide
    /// (`TodayMark.arrival`), the request a second 「今日」 would hand the canvas there now (`todayRequest` for today's page,
    /// with the screen's last viewport, `heading`, or the first frame's from the area, ratio and fit 「今日」 was given):
    /// `monthTodayRequest`'s y alone (the month and the year), at the capped year `cappedTodayRect`'s (two rows above today's
    /// row, the line the bottom of today's cell). The slide kept y and the canvas's now-line request does nothing while the
    /// band moves, so this is where today's cell comes on screen vertically. The screen does not know the paper's y
    /// (`PaperViewport` has none), so the canvas decides as for a second 「今日」: y moves only when the bottom of today's cell
    /// is off what the paper shows, and nothing while it is on screen. Taken once (and the stop on today's page lets the
    /// mark go: `todayStopped(on:)`). nil at a stop on the way or elsewhere, for the reveal past the fit (no `arrival`), once
    /// a pinch took the paper past the fit, for the week and the day (no mark) and when the page does not hold today.
    /// Review F2 (a) of that decision: nil too when the screen's last viewport (`heading`, the canvas's report of the stop's
    /// x: it reports every move before it tells of the stop) has the middle of the screen elsewhere than where the slide
    /// takes it — the middle as 「今日」 was pressed (`Arrival.middle`) moved by the slide's whole pages — by more than
    /// `todayLandingSlack`: a finger took the paper on the way (the canvas does not tell of it: its touch ends the slide,
    /// `scrollViewWillBeginDragging`) and left it on today's page, say after a vertical drag, whose y must stay. Without a
    /// report or the middle at the press, nothing tells of a finger and the request goes.
    /// 1.9: with a start hour the week and the day have a mark too, and the request a second 「今日」 gives there (`startHourTodayRequest`,
    /// or `cappedTodayRect` on an iPhone on its side): the paper may stand in the memo, where the slide would arrive without the now line.
    private func todayArrival(on pageFirstDay: DayKey) -> (rect: CGRect, windowId: String)? {
        guard let mark = heldTodayMark, let arrival = mark.arrival, let session = span,
              session.plan.index(containing: pageFirstDay) == mark.to else { return nil }
        todayMark?.arrival = nil
        let viewport = heading?.viewport
        guard !Self.zoomedForToday(layout: session.layout, viewport: viewport, area: arrival.area, ratio: arrival.ratio,
                                   fit: arrival.fit) else { return nil }
        if let pressed = arrival.middle, let shownHeading = heading, let reported = shownHeading.viewport,
           let middle = Self.planMiddle(firstIndex: shownHeading.firstIndex, viewport: reported, pageWidth: session.plan.pageWidth),
           abs(middle - pressed - CGFloat(mark.to - mark.from)) * session.plan.pageWidth * reported.zoom > Self.todayLandingSlack {
            return nil
        }
        let calendar = session.context.calendar
        let pageId = session.plan.pageId(at: mark.to)
        let shown = viewport.flatMap { $0.width > 0 ? $0 : nil }
            ?? Self.bandViewport(layout: session.layout, focusPageId: pageId, now: arrival.now, calendar: calendar,
                                 area: arrival.area, ratio: arrival.ratio, fit: arrival.fit)
        guard let rect = Self.todayRequest(layout: session.layout, pageId: pageId, now: arrival.now, calendar: calendar, shown: shown)
            ?? startHourTodayRequest(on: pageId, in: session, now: arrival.now)
        else { return nil }
        return (rect, session.id)
    }

    /// 1.4.3 (review F2 of the lead's decision of 11/28): the middle of the screen of `viewport` — reported for (or made as the
    /// first frame of) a window whose first page is the plan's page `firstIndex`, pages `pageWidth` lu wide side by side
    /// (`SpanLayout.origin(ofSlot:)`) — in pages of the plan: its page number plus how far into that page, so it compares
    /// across a shift of the window (`todayArrival`). nil for a viewport of no width or zoom.
    static func planMiddle(firstIndex: Int, viewport: PaperViewport, pageWidth: CGFloat) -> CGFloat? {
        guard viewport.width > 0, viewport.zoom > 0, pageWidth > 0, viewport.offsetX.isFinite, viewport.width.isFinite,
              viewport.zoom.isFinite else { return nil }
        return CGFloat(firstIndex) + (viewport.offsetX + viewport.width / 2) / viewport.zoom / pageWidth
    }

    /// 1.4.3 (review UX-3): a stop of the paper on the page whose first day is `pageFirstDay` and 「今日」's mark. A stop on
    /// today's month has used it and a stop anywhere else ends it, but for a stop on the way (a page from the one 「今日」 was
    /// pressed on up to today's, today's left out): a long slide makes one between its legs (`InkCanvasView`'s
    /// `slide(byPages:)` goes the most pages that end inside the band, the rest once the window shifted: on a landscape iPad
    /// at the month's overview, today two months away), so the mark holds another `todayMarkGrace` from there for the next
    /// leg; a finger that stopped the slide there lets it go by then.
    private func todayStopped(on pageFirstDay: DayKey) {
        guard var mark = heldTodayMark, let session = span else {
            forgetToday()
            return
        }
        let index = session.plan.index(containing: pageFirstDay)
        let onTheWay = mark.from < mark.to ? (mark.from..<mark.to).contains(index) : ((mark.to + 1)...mark.from).contains(index)
        guard onTheWay else {
            forgetToday()
            return
        }
        mark.since = clock()
        todayMark = mark
    }

    /// The screen's focus moved to the page whose first day is `pageFirstDay`, its weekday kept (a week moves by whole
    /// weeks); the same page keeps `focus`.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.6, 0g-18): a month moves to `pageFirstDay`'s year and month keeping the day of the
    /// month, or that month's last day when it has no such day (1/31 → 2/28); the formula above would count from the first
    /// day of the 42-day grid and stay in the same month (10/31 → 12/4, 11/30 → 11/5). A year (D1y) moves to `pageFirstDay`'s
    /// year keeping the month and the day, 2/29 becoming 2/28 in a common year (the formula would count the leap day:
    /// 2028-12-31 → 2027-01-01). The week and the day keep it (the frozen ScreenPathsSpanTests' answers).
    static func focus(_ focus: DayKey, kind: PageKind, weekStart: WeekStart, movedTo pageFirstDay: DayKey) -> DayKey {
        switch kind {
        case .month:
            let last = DayKey.daysInMonth(year: pageFirstDay.year, month: pageFirstDay.month)
            return DayKey(year: pageFirstDay.year, month: pageFirstDay.month, day: min(focus.day, last))
        case .year:
            let last = DayKey.daysInMonth(year: pageFirstDay.year, month: focus.month)
            return DayKey(year: pageFirstDay.year, month: focus.month, day: min(focus.day, last))
        case .week, .day:
            let shown = PageNavigation.dayRange(kind, focus: focus, weekStart: weekStart)
            return focus.adding(days: pageFirstDay.dayNumber - shown.start.dayNumber)
        }
    }

    /// 1.2.3's `remember` with its store passed in (C3-M3).
    static func remember(kind: PageKind, focus: DayKey, screenshot: Bool, defaults: UserDefaults) {
        guard !screenshot else { return }
        defaults.set(kind.rawValue, forKey: AppSettings.lastKindKey)
        defaults.set(focus.description, forKey: AppSettings.lastFocusKey)
    }

    // MARK: Week start (§2 #15, §3.9; C3-M3)

    /// 1.2's switch on both paths (`CalendarRootScreen.weekStartSwitch`, its order fixed): every page saved in its old form,
    /// the new form in, the page opened anew (a window of the new form: never two forms in one window, K-11).
    func switchWeekStart(from old: WeekStart, to new: WeekStart, apply: (WeekStart) -> Void, reopen: () -> Void) {
        CalendarRootScreen.weekStartSwitch(old: old, new: new, save: { saveCurrent() }, apply: apply, reload: reopen)
    }

    // MARK: Notices per page (D21)

    /// `onPageStrokeBudget` (D21): `.many` once per page on this device (screenshot mode shows it without the record);
    /// `.full` at most every 2 s. nil: nothing to show.
    func pageStrokeBudget(_ pageId: String, _ event: StrokeBudget.Event, now: Date) -> StrokeNotice? {
        switch event {
        case .many:
            if !screenshot {
                guard !AppSettings.strokeBudgetNoticed(pageId) else { return nil }
                AppSettings.markStrokeBudgetNoticed(pageId)
            }
            return .many
        case .full:
            if let last = lastBudgetFullAt, now.timeIntervalSince(last) < CalendarRootScreen.blockedInputInterval { return nil }
            lastBudgetFullAt = now
            return .full
        }
    }

    /// `onPageGrowthCapReached` (D21): 「メモ欄はここまでです」 once per page while it is in the window.
    func pageGrowthCap(_ pageId: String) -> Bool {
        span?.noteGrowthCap(pageId: pageId) ?? false
    }

    // MARK: The PDF (§2 #9, §3.11, D17)

    /// The PDF of the focus page on the joined path: its paper (the window's page laid out), the real page (the guard
    /// holds for it) and the strokes of the other pages that reach into it. nil on the one-page path.
    func pdfInput() -> (paper: PaperContent, page: InkPage, neighborInk: [SpanPDFInk], focus: DayKey)? {
        guard path == .joined, let session = span, let slot = session.layout.slot(ofPage: session.focusPageId),
              let paper = Self.paper(of: session.layout.pages[slot]),
              let input = session.pdfInput(for: session.focusPageId) else { return nil }
        return (paper, input.page, input.neighborInk, session.focusDay)
    }

    /// A window page as the paper draws it (1.3: the weeks and the days; 1.4.3: every joined kind, below).
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §4.7, 0g-32, 0g-53): every kind of `SpanKinds.joined`, made by the one place a
    /// window's paper is made (`PaperSpan.paperContent(of:)`: a week's and a day's as before, a month's `holidayNames` from its
    /// own date labels), so the PDF of a joined month (`pdfInput`) is its window page with the strokes that reach into it,
    /// and `focusPaper` follows (the year's too, since D1y: its `monthNames`, so the PDF of a joined year is its window page).
    /// nil for a kind that does not join and for a layout of none of the kinds.
    /// One argument and static, as the frozen ScreenPathsCanvasSpanTests calls it.
    static func paper(of layout: any PageLayout) -> PaperContent? {
        guard let content = PaperSpan.paperContent(of: layout), SpanKinds.joined.contains(content.kind) else { return nil }
        return content
    }

    /// The focus page's paper (the canvas's `paper:`, never drawn on the joined path; the PDF's).
    var focusPaper: PaperContent? {
        guard let session = span, let slot = session.layout.slot(ofPage: session.focusPageId) else { return nil }
        return Self.paper(of: session.layout.pages[slot])
    }

    // MARK: The band's lu (§2 table 2, L9, HANDOFF 6)

    /// Where a zoomed-in window opens (band lu): the focus page's `PageNavigation.initialScrollX` / `Y` with its origin
    /// added (L9).
    static func bandStart(layout: SpanLayout, focusPageId: String, now: Date, calendar: Calendar, visibleWidth: CGFloat) -> CGPoint {
        guard let slot = layout.slot(ofPage: focusPageId) else { return .zero }
        let page = layout.pages[slot]
        return CGPoint(x: layout.origin(ofSlot: slot) + PageNavigation.initialScrollX(page, now: now, calendar: calendar, visibleWidth: visibleWidth),
                       y: PageNavigation.initialScrollY(page, now: now, calendar: calendar))
    }

    /// A point of a page (`--screenshot-offset`, page lu) in the band: the focus page's origin added.
    static func bandPoint(_ point: CGPoint, layout: SpanLayout, focusPageId: String) -> CGPoint {
        CGPoint(x: point.x + (layout.slot(ofPage: focusPageId).map(layout.origin(ofSlot:)) ?? 0), y: point.y)
    }

    /// The canvas's `initialPaperOffset` of a window (band lu; §3.12, the plan §7.3): with `pages`
    /// (`Config.spanOpeningOffsetX`: `--screenshot-offset-x`, else +1 with `--screenshot-span-shift`) the band x
    /// `origin(focus) + W/2 + pages·W` is in the middle of the canvas `viewportWidth` wide at `zoom` (the zoom the window
    /// is expected to open at; −0.5 puts the focus page's left boundary in the middle), y `--screenshot-offset`'s, else the
    /// opening's; else `--screenshot-offset` with the focus page's origin added. The opening's y is 0 except on today's page
    /// at the capped overview (P-B6 イ, the lead's decision 6: `cappedOpeningY`, an hour before now), which opens there with
    /// the focus page in the middle (pages 0) in normal use too; nil otherwise (the canvas then opens the focus page in the
    /// middle at 0:00). The canvas clamps it to the band. 1.4.3, D1y (§3.7, 0g-23): the capped year too, two rows above
    /// today's row (`cappedOpeningY`'s year branch); this function is the same.
    static func shotPaperOffset(layout: SpanLayout, focusPageId: String, pages: CGFloat?, offset: CGPoint?,
                                viewportWidth: CGFloat, zoom: CGFloat) -> CGPoint? {
        let todayY = atCappedOverview(layout: layout, width: viewportWidth, zoom: zoom)
            ? cappedOpeningY(layout: layout, pageId: focusPageId) : nil
        let shift: CGFloat
        if let pages, pages.isFinite {
            shift = pages
        } else if offset == nil, todayY != nil {
            shift = 0
        } else {
            return offset.map { bandPoint($0, layout: layout, focusPageId: focusPageId) }
        }
        guard let slot = layout.slot(ofPage: focusPageId) else { return offset.map { bandPoint($0, layout: layout, focusPageId: focusPageId) } }
        let width = layout.plan.pageWidth
        let centre = layout.origin(ofSlot: slot) + width / 2 + shift * width
        let half = viewportWidth.isFinite && viewportWidth > 0 && zoom.isFinite && zoom > 0 ? viewportWidth / 2 / zoom : 0
        return CGPoint(x: centre - half, y: offset?.y ?? todayY ?? 0)
    }

    // MARK: Screenshot mode's guide (§3.12, §3.14)

    /// Screenshot mode's `--screenshot-span-guide` (§3.12, §3.14, the plan §4.4): the first-time guide's card of a joined
    /// week or day for its photo (`SpanGuideModel.showForPhoto`, 「指でも書く」 off for `one`, on for `two`, as it is for
    /// no value), or stage 2's notice (N-8) for `stage-two`; nil without the argument (and no card for a month or a year).
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §7.3, 0g-33): a card for every kind that has its words (`SpanGuide.text`: the month's
    /// and the year's since 1.4.3), so the month's and the year's cards are photographed too; none for a kind without.
    enum PhotoGuide: Equatable {
        case card(allowFinger: Bool)
        case stageTwoNotice
    }

    /// When the first-time guide's card may come up (§3.14, review J2): nothing over the paper and nothing on its way —
    /// no sheet, not the first launch's paywall that is about to come (`firstPaywallPending`), not the account question up
    /// or waiting for a sheet to close — as the pinch hint waits (1.1.1). Else the card would go a moment later under the
    /// sheet, or stay its 8 seconds under the question. A sheet or a question that still comes over a card (1.2.2's age
    /// range sheet starts without a sign it is on its way; it is one of `sheetIsUp`'s sheets) takes it away unseen: the
    /// card is recorded only once seen (`SpanGuideModel.close` or its 8 seconds; the lead's decision 9 of wave C1), so it
    /// comes again at the next calm moment.
    static func guideMayShow(sheetIsUp: Bool, firstPaywallPending: Bool, accountQuestion: Bool, accountChangePending: Bool) -> Bool {
        !sheetIsUp && !firstPaywallPending && !accountQuestion && !accountChangePending
    }

    static func photoGuide(_ shot: ScreenshotMode.Config?, kind: PageKind, allowFinger: Bool) -> PhotoGuide? {
        guard let guide = shot?.spanGuide else { return nil }
        if guide == .stageTwo { return .stageTwoNotice }
        guard SpanGuide.text(kind: kind, allowFinger: allowFinger) != nil else { return nil }
        return .card(allowFinger: guide.allowFinger(current: allowFinger))
    }

    // MARK: The band's lu, continued

    /// The zoom a window opens at for `area` (the paper area; its width alone while the height is 0) and the stored ratio,
    /// over `SpanPlan.zoomBounds` (the cap's opening zoom on an iPhone in landscape, P-B6 イ). 1.4.1 (docs/R1_4_1_CONTRACT.md
    /// §16.3.4): with `fit` (a week or a day kept at 等倍) the bounds' fit, one page's width across `area` (the cap never
    /// changes it), as the canvas opens with `initialFit`; the ratio is not read. 1.4.3 (docs/R1_4_3_CONTRACT.md §6.1, 0g-26):
    /// a month or a year kept at 等倍 too (`ZoomReset.followsFit`; the screen's `currentFit` reads it), the code unchanged.
    static func bandZoom(layout: SpanLayout, area: CGSize, ratio: CGFloat, fit: Bool = false) -> CGFloat {
        let bounds = layout.plan.zoomBounds(overview: InkCanvasView.bandOverview(layout), viewport: area)
        return fit ? bounds.clamped(bounds.fit) : ZoomPolicy.zoom(forRatio: ratio, bounds: bounds)
    }

    /// The viewport of a window's first frame, before its canvas reported one (HANDOFF 6): at the overview the focus page in
    /// the middle (`offsetX = (origin + W/2)·zoom − width/2`), zoomed in at `bandStart`'s x (the overview and the zoom of
    /// `SpanPlan.zoomBounds`, P-B6 イ). 1.4.1 (§16.3.4): with `fit` at `bandZoom`'s fit, so the focus page's edges are at the
    /// area's edges (`offsetX = origin·fit` either way: `bandStart`'s x is the page's own at a visible width of one page).
    static func bandViewport(layout: SpanLayout, focusPageId: String, now: Date, calendar: Calendar, area: CGSize, ratio: CGFloat,
                             fit: Bool = false) -> PaperViewport {
        let width = area.width.isFinite && area.width > 0 ? area.width : 0
        let zoom = bandZoom(layout: layout, area: area, ratio: ratio, fit: fit)
        guard let slot = layout.slot(ofPage: focusPageId), width > 0 else { return PaperViewport(offsetX: 0, zoom: zoom, width: width) }
        let bounds = layout.plan.zoomBounds(overview: InkCanvasView.bandOverview(layout), viewport: area)
        if ZoomPolicy.ratio(forZoom: zoom, bounds: bounds) <= overviewRatio {
            return PaperViewport(offsetX: (layout.origin(ofSlot: slot) + layout.plan.pageWidth / 2) * zoom - width / 2, zoom: zoom, width: width)
        }
        let visible = ZoomPolicy.visibleWidth(layout.kind, viewportWidth: width, zoom: zoom)
        let start = bandStart(layout: layout, focusPageId: focusPageId, now: now, calendar: calendar, visibleWidth: visible)
        return PaperViewport(offsetX: start.x * zoom, zoom: zoom, width: width)
    }

    // MARK: Points of the band to the page under them (§2 table 2, HANDOFF 9)

    /// A finger's tap (band lu) as `CalendarRootScreen.tapTarget` answers it on the page under the point (its own lu).
    static func tapTarget(layout: SpanLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool, currentMonth: Int) -> HitTarget? {
        guard point.x.isFinite, point.y.isFinite, !layout.pages.isEmpty else { return nil }
        let slot = layout.slot(atX: point.x)
        return CalendarRootScreen.tapTarget(layout: layout.pages[slot], point: layout.localPoint(point, inSlot: slot), zoom: zoom,
                                            smallScreen: smallScreen, allowFinger: allowFinger, currentMonth: currentMonth)
    }

    /// A rect of the 予定 tool or 「予定にする」 (band lu): the page under its centre (`SpanLayout.eventTarget`, D23) and that
    /// page's `CalendarRootScreen.newEventPlan` with the rect in its lu (24:00 and below on a day page, and since 1.3 in a
    /// week's memo, is refused).
    static func newEvent(layout: SpanLayout, rect: CGRect, now: Date) -> (plan: CalendarRootScreen.NewEventPlan, pageId: String)? {
        guard rect.minX.isFinite, rect.minY.isFinite, rect.width.isFinite, rect.height.isFinite,
              let target = layout.eventTarget(at: CGPoint(x: rect.midX, y: rect.midY)),
              let slot = layout.slot(ofPage: target.pageId) else { return nil }
        let local = rect.offsetBy(dx: -layout.origin(ofSlot: slot), dy: 0)
        return (CalendarRootScreen.newEventPlan(layout: layout.pages[slot], rect: local, now: now), target.pageId)
    }

    /// The picture of 「予定にする」 (window names): each stroke read from its real page (`SpanName.split`, `page(_:)`) and
    /// drawn in its window cell — a copy for the picture only, never saved. A name the window gave a long id
    /// (`span~a~n`) is not in its page and is left out of the picture (the plan §6 #16).
    static func selectionPicture(_ names: [String], in session: SpanSession) -> (strokes: [InkStroke], cells: [CellKey: CGRect]) {
        var strokes: [InkStroke] = []
        for name in names {
            guard let parts = SpanName.split(name), var stroke = session.page(parts.page)?.strokes[parts.local] else { continue }
            stroke.cell = SpanName.prefixed(stroke.cell, page: parts.page)
            strokes.append(stroke)
        }
        return (strokes, session.layout.cells)
    }

    /// `--screenshot-select` on the joined path: the window names of the focus page's strokes.
    static func windowSelection(_ ids: [String], focusPageId: String) -> [String] {
        ids.map { SpanName.prefixed(id: $0, page: focusPageId) }
    }

    // MARK: The sheet over the canvas (§2 table 2, C3-M3)

    /// `isSheetOpen` of the window's canvas (§3.6: no shift under a sheet): any sheet, the account question, the
    /// save-failure alert, or screenshot mode's hold of a shift.
    static func canvasSheetOpen(sheetIsUp: Bool, accountQuestion: Bool, saveFailed: Bool, shiftHeld: Bool) -> Bool {
        sheetIsUp || accountQuestion || saveFailed || shiftHeld
    }

    /// Whether the converted strokes of a request are erased after the event was made: on the one-page path while its page
    /// is still shown (1.2.3), on the joined path while the window that named them is still the screen's (the names are
    /// window names, HANDOFF 9).
    static func erasesConverted(requestPageId: String, requestSessionId: String?, shownPageId: String, sessionId: String?) -> Bool {
        if let requestSessionId {
            return requestSessionId == sessionId
        }
        return requestPageId == shownPageId
    }
}

// MARK: - The finger on the events of the joined window (1.5)

extension ScreenPaths {
    /// 1.5 (docs/R1_5_CONTRACT.md §2 (the S row), §2.1, §3.2, docs/R1_5.md S0''): the event under a finger's long press on
    /// the window (band lu) — the event `tapTarget` answers there (a box, a month's bar or chip, a year's thick chip; 「+n件」,
    /// a date and nothing are nil), with its rectangle in the window's lu (`EventDragController.eventHit` on the page under
    /// the point, moved by the page's x). Read on the screen's window (`paths.span?.layout`), never the canvas's own.
    static func eventAt(layout: SpanLayout, point: CGPoint, zoom: CGFloat, smallScreen: Bool, allowFinger: Bool, currentMonth: Int) -> EventHit? {
        guard let target = tapTarget(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                     currentMonth: currentMonth) else { return nil }
        let slot = layout.slot(atX: point.x)
        guard var hit = EventDragController.eventHit(target: target, layout: layout.pages[slot], point: layout.localPoint(point, inSlot: slot)) else {
            return nil
        }
        hit.paperRect = hit.paperRect.offsetBy(dx: layout.origin(ofSlot: slot), dy: 0)
        return hit
    }

    /// 1.5 (§3.4, 0i-4): where a lifted event goes on the window — the page `SpanLayout.eventTarget` names and that page's day
    /// and minute (`EventDrag.target`; a point left or right of the window stays on the end page). `keepingPage` (question 1's
    /// B, the cut 1 of §8.5): the answer stays on that page, at its edge column on the point's side. nil for a month or a
    /// year window, an empty one, a point that is not finite.
    static func eventTarget(layout: SpanLayout, point: CGPoint, keepingPage: String? = nil) -> EventDragPlace? {
        guard let target = EventDrag.target(in: layout, at: point, keepingPage: keepingPage) else { return nil }
        return EventDragPlace(pageId: target.pageId, day: target.day, minute: target.minute)
    }

    /// `eventTarget` of an event lifted on `originPageId`, as `features` carries it: across the window's pages
    /// (`carryAcrossPages`, the default) or kept on its own page.
    static func eventTarget(layout: SpanLayout, point: CGPoint, from originPageId: String, features: EventFeatures = .current) -> EventDragPlace? {
        eventTarget(layout: layout, point: point, keepingPage: features.carryAcrossPages ? nil : originPageId)
    }
}

// MARK: - 1.7: the window the screen's feeds read (docs/R1_7_CONTRACT.md §3.5)

/// The screen hands every newly composed window to the events' controller and to the items' controller and the paper's board
/// from an `onChange` of `windowVersion`. SwiftUI runs an `onChange` at most twice in one frame: a third call is not put off
/// but left out for good, and the log's 「onChange(of:) action tried to update multiple times per frame」 tells of the first one
/// only (measured on iOS 27.2 and 27.3). A launch composes the opened window three times more (its pages read, the return to
/// the front, the events read again), and in about one launch of twenty the last one was left out: the controllers then
/// kept the window before it until the next composition. With other events in the last window a month's rows stand elsewhere,
/// and a touch looked for a photo at its old place. So the feeds note what they read, and a little after a window was
/// composed the screen feeds again when one of them has not read it. Nothing happens otherwise.
extension ScreenPaths {
    /// What the screen feeds from a window: the events' controller, or the items' controller with the board.
    enum WindowFeed: CaseIterable {
        case events, items
    }

    struct FedWindow: Equatable {
        var id: String
        var version: Int
    }

    /// Seconds from a new window to the look at its feeds: longer than the frame that hands it over takes as a rule. An
    /// earlier or a later look would be right too (it reads the window of its own time, and every window asks for a look).
    static let feedCheckDelay: TimeInterval = 0.25

    /// The window on the screen, nil off the joined path.
    private var windowNow: FedWindow? {
        guard path == .joined, let session = span else { return nil }
        return FedWindow(id: session.id, version: session.windowVersion)
    }

    /// The screen's `feed` has just read the path on the screen.
    func windowFed(_ feed: WindowFeed) {
        fedWindows[feed] = windowNow
    }

    /// One look for all the windows composed until it comes.
    private func lookAtFeedsSoon() {
        guard onWindowUnfed != nil, !feedCheckWaits else { return }
        feedCheckWaits = true
        let wait = feedCheckWait
        Task { @MainActor [weak self] in
            await wait()
            self?.feedCheckWaits = false
            self?.checkFeeds()
        }
    }

    private func checkFeeds() {
        guard let now = windowNow, WindowFeed.allCases.contains(where: { fedWindows[$0] != now }) else { return }
        onWindowUnfed?()
    }
}
