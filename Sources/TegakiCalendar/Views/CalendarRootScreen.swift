import Access
import Holidays
import InkModel
import Layout
import SwiftUI
import UIKit

/// One request to show the event sheet (M3b contract §4.5).
struct EventEditorRequest: Identifiable {
    let id = UUID()
    var mode: EventEditorMode
    var draft: EventDraft
    var calendars: [CalendarOption]
    var snapshot: UIImage?
    /// The lasso-selected strokes the event is made from (「予定にする」); empty otherwise.
    var inkIds: [String]
    /// The page the strokes belong to (they are erased only while that page is still shown).
    var pageId: String
    /// 1.3 (wave C, HANDOFF 9): on the joined path, the window whose names `inkIds` are (they are erased only while
    /// that window is still the screen's); nil on the one-page path.
    var spanSessionId: String? = nil
}

/// The operations the subscription gates (M5_CONTRACT §3.1, D3): the first eleven stop while the
/// app is read only (a paywall once per session, then a toast); the other eight are always allowed
/// (`export` is M6's handwriting export, which read only allows too, M5-27 / M6_CONTRACT D1).
enum GatedAction: Equatable, CaseIterable {
    case draw, erase, moveSelection, deleteSelection, convertSelection, createEvent, editEvent, deleteEvent,
         undoRedo, overlayTool, webImport,                       // 止める（11）
         eraseAll, settings, navigate, zoom, receiveCloud, viewEvent, pencilToggle,   // 許す
         export                                                   // 許す（手書きの書き出し。M5-27、M6）。許す = 8、全部で 19

    /// Stops while the app is read only.
    var isGated: Bool {
        switch self {
        case .draw, .erase, .moveSelection, .deleteSelection, .convertSelection, .createEvent, .editEvent, .deleteEvent,
             .undoRedo, .overlayTool, .webImport:
            return true
        case .eraseAll, .settings, .navigate, .zoom, .receiveCloud, .viewEvent, .pencilToggle, .export:
            return false
        }
    }
}

/// The app's one screen (M3a contract §4.1, M3b §4.5, M4 §5.3–§6.4, M4B §2.6 / §3.3 / §5 / §6.4):
/// the header (◀ ▶, the title, the 日/週/月/年 switch, 今日, ＋予定, ☁ sync state, ⚙), the sticky
/// heading of the page, the fixed all-day band of the week / day page (`AllDayBandView`), the paper
/// with the PencilKit canvas (`InkCanvasView`, 担当 I) and the lasso menu floating over it, the
/// toolbar, the toast, and the sheets (event create / edit / view, settings, the web import's file
/// picker and progress sheet, the export sheet, the iCloud account question).
///
/// Export (M6, M6_CONTRACT §3.3): 設定 › データ › 「手書きを書き出す」 saves the shown page, closes the
/// settings and opens `ExportSheet` (`exportPhase`); a choice runs `ExportBuilder` (the JSON of every
/// stored page with its progress, or the PDF of the shown page) and the sheet ends on `.done` with a
/// `ShareLink`, or on `.failed` whose text becomes an error toast after 「閉じる」. Allowed while read
/// only. The import door (`runImport`) takes the app's own data file as well as the web export since
/// M6 (`InkImport`), and says which one it took.
///
/// Flow: `(kind, focus)` is chosen → `saveNow()` → `SyncEngine.load(pageId)` (+ `pageOpened`, which
/// fetches that one page from iCloud) → `BandMigration.migrate` (M4b: the week / day band's
/// handwriting moves onto the grid; a page that changed is saved again) → `EventStoreModel.load
/// (kind:focus:)` → the page's layout engine → `InkCanvasView(...).id(pageId)`. Ink changes are
/// saved through `SyncEngine.save` 1.5 s after the last one, before leaving the page, and when the
/// app goes to the background (the engine writes the file and sends it to iCloud 1.5 s later).
/// Events changing or the ink growing past a cell's bottom re-run the layout with fresh
/// `inkBottoms`. On the week and day pages a 30 s tick moves the now line.
///
/// Horizontal scrolling (M4b): the canvas reports its horizontal offset, zoom and width through
/// `onViewportChange` (`PaperViewport`); the sticky header and the band are placed with it, so
/// their columns stay over the paper's. Until the first report, `PaperViewport.initial` stands in.
/// The first horizontal position of a zoomed-in page is `PageNavigation.initialScrollX` (today's
/// column on the month / week page, this month's column on the year page). The compact header
/// (< 600 pt) shows `PageNavigation.compactTitle`, and since 1.4.1 an iPhone's wide row too (`usesShortTitle`).
///
/// Overview and zoom (M4c, M4C contract §5.1; 1.1.1, docs/R1_1_1.md): a page opens at the ratio stored
/// for its kind (`AppSettings.zoomRatio(for:)`, D4; 1 = the opening zoom `Bounds.open`, or
/// `--screenshot-zoom`), so what a page holds never changes the size it opens at, and the
/// canvas reports the ratio at the end of every pinch (`onZoomRatioChange`), which is the only time
/// it is written. 1.4.1 (docs/R1_4_1_CONTRACT.md §16.3.4): a week or a day kept at 等倍 opens at its fit instead, one
/// page's width across the paper's column (`currentFit` → the canvas's `initialFit`; `--screenshot-zoom fit` in screenshot
/// mode), and right after the ratio the canvas says whether the zoom it ended at is that fit (`onZoomFitChange`: true
/// after 等倍, false after a real pinch), which the screen keeps for the kind (`AppSettings.setZoomFit`; never in
/// screenshot mode); 1.4.3 (docs/R1_4_3_CONTRACT.md §6.1): a month too (`ZoomReset.followsFit`). The first frame's
/// stand-in viewport is `PaperViewport.initial(_:overview:paperSize:viewport:ratio:)` over the paper area measured under
/// the band (`paperArea`; the width alone until it is measured). While a pinch is in progress (`onZoomingChange`) the
/// band's lane height is frozen at the zoom the pinch started from (`frozenLaneZoom`, M4C-27). A finger double tap on the
/// week / month / year canvas (`onDoubleTap` → `layout.dayAt(point:)`) or on a week band column goes to
/// that day's page (D5); the day page ignores it.
///
/// Sync (M4): a page the engine changed from iCloud (a pull, a push conflict, an import) arrives
/// through `onRemoteUpdate` and is merged into the shown page without touching the canvas history
/// (`applyRemote`). Erasing everything and importing go through the engine. When another iCloud
/// account signs in, the engine stops with `.accountMismatch` and this screen asks (§6.4).
///
/// Events (M3b): the 予定 tool's drag or tap, 「＋予定」 and the lasso's 「予定にする」 open the create
/// sheet with the range `layout.eventRange(for:now:)` produced; a finger tap or a 予定-tool tap on a
/// bar / chip / box opens the edit sheet (read-only for a calendar that cannot be modified). The
/// sheet's `onSubmit` writes through `EventStoreModel`; a throw stays in the sheet, success closes it
/// and shows a toast. Converting handwriting erases the strokes afterwards when the sheet's
/// 「この手書きを消す」 is on (one undoable canvas command).
///
/// Subscription (M5, M5_CONTRACT §3 / §4.2): `store.snapshot.access` decides whether the app is read
/// only. The gated operations (`GatedAction`, `isAllowed`) are guarded at their entry points: the
/// canvas stops drawing and reports a Pencil touch (`onBlockedInput`), the lasso / 予定 tool cannot
/// be chosen, undo / redo are greyed, 「＋予定」 / the event tool / the editor's save and delete / the
/// web import are refused. The first refused operation of a session shows the paywall, later ones a
/// toast (`blocked`). The header shows the 「閲覧専用」 badge (a compact iPhone a notice row instead),
/// the paywall also opens after the onboarding once the first refresh confirmed there is no
/// subscription (`scheduleFirstLaunchPaywall`, M5-33), from 設定 › 購入 and from the badge. Every
/// return to the foreground refreshes the store (M5-9).
///
/// 1.1 (docs/M7A_CONTRACT.md §2.7, §3.7, §4.5, §5.2):
/// - The app starts with the remembered pen (`ToolbarPalette.rememberedPen`, 0-13).
/// - The toolbar has three states (`toolbarMode`, `ToolbarLogic`):
///   - `expanded`: the bar in the bottom safe-area inset, with 「しまう」.
///   - `collapsed`: the round `ToolbarDock` in a bottom corner, laid over the paper.
///   - `peek`: the bar laid over the paper; a pen-down folds it again.
///   The inset modifier always stays; only its content and `spacing` follow the state (the canvas
///   keeps its identity). While the dock shows, the canvas keeps 60 pt free at the bottom and the
///   toasts sit above the dock.
/// - The toolbar's eraser returns to the last pen or marker after it erased (`eraseEnded`,
///   `ToolbarLogic.toolAfterErase`).
/// - A finger's single tap follows `DateTap.target` with 「指でも書く」 and this month; the year's
///   gutter numbers open this month's day.
/// - 24:00 and below on the day page and (1.3) in the week memo refuses a new event (`newEventPlan`).
/// - The canvas's stroke budget and the memo area's limit become toasts: once per page per device,
///   at most every 2 s, once per opened page.
/// - An import that takes a page past 20,000 strokes asks first (`WebImportPhase.confirmLarge`).
///
/// 1.1.1 (docs/R1_1_1.md):
/// - 「今日」 brings today's cell on screen on the month and year pages (`revealRect`, `revealTrigger`,
///   `PageNavigation.todayRect`); a page opened any other way starts at the top.
/// - The one-time hint that two fingers zoom (`schedulePinchHint`).
///
/// 1.2 (docs/M7B_CONTRACT.md §5.6, §10.3–§10.5):
/// - Holidays: the first launch's `HolidayChoice.migrateIfNeeded`, one calendar (`holidays` in the body,
///   `HolidayChoice.current` elsewhere), `makePaper` builds a paper from the one it is given.
/// - The week start: `@State weekStart`, not the record, makes the page id and the paper, so a switch
///   saves the old page in its old form first (`weekStartSwitch`). The canvas's identity has it too.
/// - After the first pull the pages are compared with an automatic week start once (`runWeekStartCheck`);
///   it never switches under a pen.
/// - Its toasts wait for any sheet (`WeekStartNotices`).
///
/// 1.2.1 (docs/R1_2_1.md §2): the App Store rating prompt, rarely and at a calm moment. ◀ ▶ from a page
/// the person wrote on (`move(by:)`), then 2 s of stillness on the new page, and only when `ReviewPrompt`
/// says it is due (3 days of ink, 7 days of use, once per version, 90 days apart, subscribed or in the
/// trial) and nothing is up (`reviewCanShowNow`). Never in screenshot mode, the XCTest host or a
/// sandbox-receipt build (`reviewAllowedHere`); StoreKit is asked through `ReviewRequester`.
///
/// 1.4 (docs/M7D_CONTRACT.md §1.5 (b), §2.1, §4.3, §4.5, §4.7, §4.8):
/// - The first page's kind without a remembered one: the month on an iPad, else by the window's short side once the
///   window is measured (`WindowClass.Opening`, `noteWindowSize`); no canvas until then.
/// - The pictures of 「予定にする」 are drawn at the window's scale (`displayScale`).
/// - The joined windows decided anew read the window of now for the overview cap (`ScreenPaths.overviewCapNow`).
/// - 「指でも書く」 on an iPhone Duo as on an iPad: the Apple Pencil's touch or the hinge turns it off (`PencilPhone`, the
///   window's watchers); the person's switch in the toolbar and the settings is theirs from then on (`allowFingerBinding`).
/// - 「今日」's rect goes when the one page's canvas is made anew by another device's 「全て消す」 or 「消して始める」.
///
/// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.3–§4.11, 0e-14–0e-22): on an iPad's wide window the open toolbar moves to the top, the
/// left or the right edge with a finger on its grip (or VoiceOver's 「…へ移す」), and stays out of the paper's way there
/// (`paletteTopSlot`, `paletteSideSlot`: the paper area shrinks instead); every iPhone keeps 1.4's bar at the bottom.
struct CalendarRootScreen: View {
    @StateObject private var model = EventStoreModel()
    /// The sync engine (M4 contract §5.3): the one store of the pages, and the ☁ state.
    @ObservedObject private var sync = SyncEngine.shared
    /// The subscription (M5 contract §2.3, M5-22): the live StoreKit model, or the screenshot mode's
    /// demo (`--screenshot-readonly` picks the unsubscribed sample; M5-34: this screen passes it).
    @StateObject private var store = StoreModel.make(screenshotReadOnly: ScreenshotMode.current?.readOnly ?? false)
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    @State private var kind: PageKind
    @State private var focus: DayKey
    /// 1.3 (docs/M7C_CONTRACT.md D3 の 7, §6.6): the page on the screen, its dirty mark, its save timer, its
    /// 「メモ欄はここまでです」 mark, `applyRemote` and the erase live in `OnePageSession` (1.2.3's `page`, `pageDirty`,
    /// `saveTask`, `capNoticedPageId`), with the fixes H1–H3 and the canvas's identity gate.
    @StateObject private var onePage: OnePageSession
    /// 1.3 (docs/M7C_CONTRACT.md §3.1, §3.5; wave C §7.1): the two paths — `onePage` above (1.2.3's lines) or the window
    /// of joined weeks and days (`SpanSession`) — and every call that goes one way or the other (`ScreenPaths`).
    @StateObject private var paths: ScreenPaths
    /// 1.3 (§3.14): the first-time guide of the joined pages.
    @StateObject private var guide = SpanGuideModel()
    /// 1.3 (§3.6): ◀ ▶ and a near 「今日」 slide the window's canvas by `slidePages` at each change of `slideTrigger`.
    @State private var slidePages = 0
    @State private var slideTrigger = 0
    /// 1.3 (C3-m11): the window's size (the root view with its safe area); `.zero` until it is laid out.
    @State private var windowSize: CGSize = .zero
    /// The page's geometry and paper content (one value: the layout is `paper.layout`).
    @State private var paper: PaperContent
    /// The instant the layout was last computed for (fixed in screenshot mode).
    @State private var now: Date
    @State private var tool: CanvasTool
    /// The last pen / marker, so the Pencil's double tap can go back to it from the eraser (and, in
    /// 1.1, the toolbar's eraser after it erased). Set in `init`: the remembered pen (0-13).
    @State private var lastInkTool: CanvasTool
    /// 1.1 (§2.4): where the current eraser came from — the toolbar's returns to `lastInkTool` after
    /// it erased, the Pencil's does not. nil until an eraser is chosen.
    @State private var eraserOrigin: EraserOrigin?
    @State private var undoTrigger = 0
    @State private var redoTrigger = 0
    @State private var canUndo = false
    @State private var canRedo = false

    @AppStorage(AppSettings.allowFingerKey) private var allowFinger = false
    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.8): the Apple Pencil (P) and the hinge (H) decide whether the app turns
    /// 「指でも書く」 off on a phone, as an iPad has it (the iPhone Duo); nothing on an iPad. Fed by `appear` (1.3's first-launch
    /// default, written by `PencilPhone.launchDefault` with `allowFingerDrawingChosen` as before, and who wrote today's
    /// value), the window's watchers (`PencilPhoneWindowReader` in `pathObservers`) and the person's switch
    /// (`allowFingerBinding`); it writes `allowFinger` itself (the `@AppStorage` above follows).
    @State private var pencilPhone = PencilPhone(isPad: UIDevice.current.userInterfaceIdiom == .pad)
    /// 1.4 (§4.3, C2): the first page's kind, decided once — in `init` from the memory, on an iPad or in screenshot mode;
    /// else by the window's short side as soon as the window is measured (`noteWindowSize`), before or after `appear`. Until
    /// then the screen shows no canvas (`pathCanvas`: the desk) and opens no page. A fold or an unfold never changes it.
    @State private var opening: WindowClass.Opening
    /// 1.4 (§4.5): the window's scale (px per pt), for the pictures `InkSnapshot.render` draws.
    @Environment(\.displayScale) private var displayScale
    @AppStorage(AppSettings.onboardingDoneKey) private var onboardingDone = false
    @State private var showOnboarding = false

    // 1.1 (M7A_CONTRACT §2.3 / §2.7): the toolbar's state and its memories (per device; never read
    // or written in screenshot mode, where `--screenshot-toolbar` decides).
    @AppStorage(AppSettings.toolbarCollapsedKey) private var toolbarCollapsedStored = false
    @AppStorage(AppSettings.toolbarEdgeKey) private var toolbarEdgeRaw = ToolbarEdge.leading.rawValue
    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §2.1, §4.1, 0e-12): 設定 › 入力 「利き手」 (the same key as the settings, so the header
    /// turns at once); read through `hand`, never in screenshot mode.
    @AppStorage(AppSettings.handKey) private var handRaw = Hand.right.rawValue
    /// 設定 › 入力 「消しゴムで消したらペンに戻る」 (the same key as the settings, so a change applies at once).
    @AppStorage(AppSettings.eraserAutoReturnKey) private var eraserAutoReturn = true
    /// expanded / collapsed / peek (§2.1). Set in `init` from the stored `toolbar.collapsed`.
    @State private var toolbarMode: ToolbarMode
    /// Screenshot mode's corner of the dock button (`--screenshot-toolbar collapsed-right`); nil in
    /// normal use, where `toolbarEdgeRaw` decides.
    @State private var screenshotEdge: ToolbarEdge?
    // 1.4.1 (docs/R1_4_1_CONTRACT.md §2.1, §4.3–§4.11, 0e-14–0e-22): the open toolbar on the four edges of an iPad's window.
    /// The edge the bar was moved to (`toolbar.paletteEdge`, per device): read through `paletteStored`, never in screenshot
    /// mode, written only at a drop or a VoiceOver action (`paletteDropped`).
    @AppStorage(AppSettings.paletteEdgeKey) private var paletteEdgeRaw = PaletteEdge.bottom.rawValue
    /// Screenshot mode's edge (§4.10): `--screenshot-palette` (the bottom without it) at launch, then where a drop or a
    /// VoiceOver action put it; nil in normal use, where `paletteEdgeRaw` decides (as `screenshotEdge` for the dock's corner).
    @State private var screenshotPaletteEdge: PaletteEdge?
    /// The edges the window allows (`ToolbarLogic.allowedEdges`, §4.3), from what `notePaletteColumn` and `notePaperColumn`
    /// measured; the bottom alone until then.
    @State private var paletteAllowed: [PaletteEdge] = [.bottom]
    /// A drag of the grip runs (§4.7; also screenshot mode's `--screenshot-palette-drag`): the bar stays in its slot at 40 %.
    /// The finger and the target edge are `paletteRoom.dragModel`'s, which only the puck's layer watches.
    @State private var paletteDragging: Bool
    /// Bumped to cancel a running drag (`PaletteGripView.cancelTrigger`; §4.6: the Pencil, a pen-down, leaving the
    /// foreground, a new window size, a sheet).
    @State private var paletteDragCancel = 0
    /// The window's watch of the Pencil for the grip's palm rule (§4.6): on the window while two edges or more are allowed
    /// (`updatePalmWatch`), off it otherwise.
    @State private var palmWatch = PalmWatch()
    /// 1.4.1's second rework (docs/R1_4_1_CONTRACT.md §17.2): the 「動かす」 button's choice of edges is shown (a tap on the
    /// button, VoiceOver's activation, `--screenshot-palette-menu`); closed when the button goes.
    @State private var paletteMenuShown = false
    /// What the screen measures for the edges and the drag, kept outside SwiftUI's state (writing it draws nothing).
    @State private var paletteRoom: PaletteRoom
    /// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.1, 0j-49): the send when the screen leaves the foreground (`scenePhaseChanged`), in
    /// `@State` so every new struct of this View keeps the same sender, with its "was in the foreground" mark and its time.
    @State private var leaveSender: LeaveSender
    /// Where the slots under the header and the notices begin (the window's points): a drag's outlines (`PaletteDragLayer`).
    @State private var paletteBodyTop: CGFloat = 0
    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, §3.4–§3.7, 0f-10–0f-13): the pen dot whose colour panel is open (nil: closed). The
    /// toolbar opens and closes it (`ColorPanelHook`), the panel closes it when a colour is chosen, and `colorPanelLayer` on a
    /// touch outside it, a sheet, leaving the foreground, a new window size, the bar folding, peeking or moving, its grip or
    /// 「動かす」, another tool, or its dot moving.
    @State private var colorPanelSlot: Int? = nil
    /// 1.4.2 (§3.7, 0f-13): 「その他の色…」's system colour picker is up (one of `sheetIsUp`'s), and the dot it was opened from.
    @State private var colorPickerShown = false
    @State private var colorPickerSlot: Int? = nil
    /// 1.4.2 (§3.6, 0f-11): the window's watch of a touch outside the open panel, on the window while it is open. `@State`, not
    /// `let`: the screen's struct is made again and again, and a new instance each time would leave the old one on the window.
    @State private var colorPanelWatch = ColorPanelWatch()
    /// The last 「このページはいっぱいです」 toast (at most every 2 s, like `lastBlockedInputAt`).
    @State private var lastBudgetFullAt: Date?

    // 1.1.1 (docs/R1_1_1.md): 「今日」 and the pinch hint.
    /// What 「今日」 asks the canvas to bring on screen (paper lu); nil after any other way to a page.
    @State private var revealRect: CGRect?
    /// Bumped by 「今日」: the canvas already showing the page brings `revealRect` on screen once.
    @State private var revealTrigger = 0
    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §3.6, §16.3, 0e-7): bumped by 等倍 (`resetZoom`); the canvas on the screen goes once to
    /// its 等倍 (`ZoomReset.target`): on a week or a day — 1.4.3 (docs/R1_4_3_CONTRACT.md §6.1, 0g-26): and a month,
    /// `ZoomReset.followsFit` — one page's width across the paper's column (the fit), which it then reports (its ratio, then
    /// fit true: `AppSettings.setZoomFit` keeps the kind at 等倍 and removes its ratio, §16.3.4); since D1y the year too, so
    /// every kind (1.4.1 and 1.4.2 took the month and the year to the opening zoom: ratio 1, which removed the kind's stored
    /// ratio, 0e-10). A canvas made later takes the value as it is and does nothing with it.
    @State private var zoomResetTrigger = 0
    /// The hint was shown or the person pinched (per device; never written in screenshot mode).
    @AppStorage(AppSettings.pinchHintShownKey) private var pinchHintShown = false
    /// The hint's wait (`schedulePinchHint`); a newer schedule or a pinch stops it.
    @State private var pinchHintTask: Task<Void, Never>?

    // 1.2.1 (docs/R1_2_1.md §2.4): the rating prompt. Nothing but `reviewRequestTrigger` is read in the body,
    // so the others never draw the screen again.
    /// Bumped when StoreKit is asked for the rating prompt (`ReviewRequester`).
    @State private var reviewRequestTrigger = 0
    /// The pause on the new page (`scheduleReviewRequest`); a pen, a writing finger, a pinch, a finger's tap
    /// on the paper, a tool chosen on the bar, another page or the app going away stops it. A finger that
    /// only scrolls does not (the canvas does not report it; docs/R1_2_1.md §9.2).
    @State private var reviewTask: Task<Void, Never>?
    /// The person's own ink changed on the page while it has been open (`pageBinding`).
    @State private var inkChangedThisVisit = false
    /// When it last changed; nil on a page not written on since it opened.
    @State private var lastInkChangeAt: Date?
    /// When the app last came to the front (the launch, then every `.active`).
    @State private var activeSince = Date()

    // 1.2.2 (docs/R1_2_2.md §3.1, §3.8): the age range. None of these is read in the body.
    /// Apple's age range sheet may be up (`AgeRangeAsker.request`); part of `sheetIsUp`.
    @State private var ageRangeAsking = false
    /// The steps of `askAgeRangeIfDue` while they run.
    @State private var ageRangeTask: Task<Void, Never>?
    /// `scheduleFirstLaunchPaywall` has not decided yet whether the first-launch paywall shows.
    @State private var firstPaywallPending = false
    /// The wait after fresh ink (`askAgeRangeAfterInkIfWriting`).
    @State private var ageRangeInkWait: Task<Void, Never>?
    /// When the pen (or a writing finger) last touched the paper (`penDown`). `lastInkChangeAt` only changes
    /// when a stroke ends, so this keeps the sheet off a stroke that is still being written.
    @State private var ageRangePenDownAt: Date?

    // 1.2 (docs/M7B_CONTRACT.md §5.6, §10): the holidays and the week start.
    /// The holiday setting; its change sets `HolidayChoice.current` and draws the paper again.
    @AppStorage(AppSettings.holidaySettingKey) private var holidaySettingRaw = ""
    /// The week start setting. Nothing but `weekStartSettingChanged` reads it: the page ids come from
    /// `weekStart`, which changes only after the old page is saved (§10.5).
    @AppStorage(AppSettings.weekStartKey) private var weekStartRaw = ""
    /// The week start of the page on the screen.
    @State private var weekStart: WeekStart
    /// The pen touched the paper since launch: no automatic switch until the next page or return (§10.3, 4 (3)).
    @State private var penTouchedThisLaunch = false
    /// The comparison wants to switch but the person is writing: it is made again at the next `show` or `.active`.
    @State private var pendingAdoption = false
    /// The week start's toasts waiting to be seen (§10.4).
    @State private var weekStartNotices = WeekStartNotices()
    @State private var weekStartNoticeTask: Task<Void, Never>?

    // M3b: selection, sheets, commands, toast.
    @State private var selection: InkSelection?
    @State private var editor: EventEditorRequest?
    @State private var command: CanvasCommand?
    @State private var commandTrigger = 0
    @State private var showSettings = false
    @State private var toast: ToastMessage?
    @State private var toastTask: Task<Void, Never>?
    /// 1.7 (§3.19): the toast's height as it is shown (`PaperImportNotice` goes above it).
    @State private var toastHeight: CGFloat = 0
    // 1.5 (docs/R1_5_CONTRACT.md §2 (the S row), §3.2–§3.14): the finger on the events. The controller lives in a `@State` (as
    // `colorPanelWatch`), not observed: its overlay (`EventDragOverlay`) follows the finger by itself, and `EventDragWatch`
    // hands the screen what the canvas and the toolbar take from it (`eventMirror`), so the screen is not drawn again at every
    // move of the finger.
    @State private var eventDrag = EventDragController()
    @State private var eventMirror = EventDragController.Mirror()
    // 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.2): the finger on the items (photos, PDFs, labels), held as the events' controller
    // is (not observed), and what the screen mirrors of it (`PaperItemWatch` → `itemMirror`).
    @State private var itemDrag = PaperItemDragController()
    @State private var itemMirror = PaperItemDragController.Mirror()
    // 1.8 (docs/R1_8_CONTRACT.md §3.10, §3.11, §18.3 S8; role B): the one line of ↶ ↷ over the paper, the band and the margins, the
    // band's lowest line (its height; `BandInkModel.inkBottom`) and the row of the former band's handwriting.
    @StateObject private var undoLine = ScreenUndoLine()
    @State private var bandInkBottom: CGFloat?
    @StateObject private var bandRestore = BandRestoreBook()
    /// Nothing over the paper changes its height while someone writes.
    @StateObject private var writingHold = WritingHold()
    // 1.8 (docs/R1_8_CONTRACT.md §2 (the F rows), §3.2–§3.5): the card's host (observed: the paper is covered while a card is
    // shown), the window's watch of the touches and the header's swipe up (held, not observed).
    @StateObject private var flipCard = FlipCardController()
    @State private var pencilRecency = PencilRecency()
    /// 1.8 (§3.1 row 9): what the days held when the tap's finger came down, before its own dot (「指でも書く」).
    @State private var pressDays = ReliefPressDays()
    @State private var headerSwipe = HeaderSwipeUp()
    // 1.8 integration glue (r18-w-int2): what the card's faces read while a card shows (the tool, 「指でも書く」, read only,
    // the events' revision, the open margins; `ReliefCardLive`).
    @StateObject private var reliefLive = ReliefCardLive()
    /// 1.8 (docs/R1_8_CONTRACT.md §3.14, 0r-22): the relief of the paper, the band and the heading, nil while 「立体のマス」 is off.
    @StateObject private var reliefPaper = ReliefPaperBook()
    @StateObject private var reliefTip = ReliefTipGuide() // §3.16 11
    // 1.8 (§3.15, role Y): VoiceOver's focus over a card, back to the element that opened it when the card is gone.
    @State private var spokenFocus = SpokenFocus()
    // 1.7 (§3.1 rows 2 and 3): the picker 「貼る」's menu chose (`PastePickers`), and 「写真と PDF を書き出す」's sheet (§3.11).
    @State private var pasteShown: PasteChoice?
    /// The identity of the view that presents the pickers: a new one after a picker that never came up (`pasteMenuButton`; as
    /// `PaperItemDragController.sheetHost`).
    @State private var pasteHost = 0
    @State private var mediaExportPhase: MediaExportPhase?
    // 1.7 (§3.13): raised when a picture arrives while the items' elements are made, so their 「まだ届いていません」 is read
    // again (`PaperItemCanvasWiring.arrivals`).
    @State private var itemArrivals = 0
    /// 1.9: bumped when what lies above the start hour changed while VoiceOver is on: the heading says it (`reliefSpokenHeader`).
    @State private var earlyMarksArrivals = 0
    /// VoiceOver is on: only then are the events' VoiceOver items made (`eventSpoken`; each event's facts are read once per
    /// reload of the events).
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverOn
    /// The same for the days' names (`reliefDaysSpeak`): turned on or off while the app runs, the screen is drawn again.
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControlOn
    /// Measured size of the lasso menu (a guess until it has been laid out once).
    @State private var menuSize = CGSize(width: 300, height: 44)

    // M4: the web import and the account question.
    @State private var showImportPicker = false
    /// The import sheet is up while this is not nil (M4 contract §6.3).
    @State private var importPhase: WebImportPhase?
    // M6: the export (M6_CONTRACT §3.3).
    /// The export sheet is up while this is not nil (`.choose` → `.building` → `.done` / `.failed`).
    @State private var exportPhase: ExportPhase?
    /// The running export (`runExport`); cancelled if the sheet is closed while building.
    @State private var exportTask: Task<Void, Never>?
    /// 1.1 (§5.2): the file that was read while the sheet asks about its large pages (`confirmLarge`).
    @State private var pendingImport: InkImport.Outcome?
    @State private var showAccountChange = false
    /// The account question arrived while a sheet was up: ask once the sheet has closed.
    @State private var accountChangePending = false

    @State private var saveError: String?
    @State private var appeared = false

    // M4b: the paper's horizontal offset / zoom for the sticky header and the band, and the one-off
    // landscape request of the CI's iPhone screenshots.
    /// The canvas's last report (`onViewportChange`); `.zero` (width 0) until the first one, when
    /// `PaperViewport.initial` stands in (M4B contract §2.6).
    @State private var viewport = PaperViewport.zero
    /// `--screenshot-landscape`: the orientation was requested once (M4B contract §6.4).
    @State private var landscapeRequested = false

    // M4c: the overview (`fitAll`) needs the paper area's height; the band freezes during a pinch.
    /// The area the paper is shown in (pt): the band-and-canvas area minus the band's height at the
    /// overview (`paperAreaHeight`). `.zero` until measured, when the overview is estimated from the
    /// width alone (M4C contract §5.1, M4C-19).
    @State private var paperArea: CGSize = .zero
    /// The zoom the band's lanes are frozen at while the canvas is zooming (M4C-27); nil otherwise.
    @State private var frozenLaneZoom: CGFloat?

    // M5: the paywall and the read-only mode (M5 contract §3.1, §4.2).
    @State private var showPaywall = false
    @State private var paywallReason: PaywallReason = .settings
    /// 1.9: a page file of this device holds a line (`StoredInkWatch`; looked for only while read only).
    @State private var storedInk = false
    /// A refused operation showed the paywall in this session; the next ones are toasts.
    @State private var blockedPaywallShownThisSession = false
    /// The paywall after the onboarding was shown, or a subscriber was found (M5-33). Stays false when
    /// the first refresh did not finish, the store was unreachable or the prices were missing.
    @AppStorage(AppSettings.paywallShownAfterOnboardingKey) private var paywallShownAfterOnboarding = false
    /// The last Pencil touch the canvas reported while read only (`blocked(.draw)` at most every 2 s).
    @State private var lastBlockedInputAt: Date?

    /// How often the now line is moved (M3a contract §4.1).
    static let nowTickSeconds: Double = 30
    /// Below this width the header takes two rows (M3b contract §4.6).
    static let compactWidth: CGFloat = 600
    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §3.4, 0e-5, changed by the lead after §7.3's header crops of run 44926505978): the
    /// header shows the short title (`PageNavigation.compactTitle`) on the compact rows and on an iPhone's wide row (an iPhone
    /// in landscape, the iPhone Duo's open inner screen: `pencilPhone.isPad` false, no new reading of the idiom); an iPad's
    /// wide row keeps the long title (the owner's iPad Air 11 shows it whole). 1.4.1's wide row adds 等倍, and on the
    /// iPhone 17 in landscape (874 pt) the week title 「2026年10月5日〜10月11日」 was cut to 「2026年10月5日〜10月…」 even at
    /// `minimumScaleFactor(0.6)` (the title's frame 266.7–419.7 pt), which 1.4's row showed whole. Known and kept: an iPad's
    /// wide row with less room (the iPad mini in portrait, 162 pt; windows of 600 to about 750 pt) still cuts that week title
    /// with 「…」, as 1.4 did (§3.5: recorded, no shape of its own). The short title has no year on the week and day pages and
    /// no holiday name (the paper's date heading shows it, F-11 does not apply); outside ja the month is `yMMM` ("Oct 2026").
    /// The year page's title, and in ja the month page's, are the same in both forms.
    static func usesShortTitle(compact: Bool, isPad: Bool) -> Bool {
        compact || !isPad
    }
    /// The pause between two sheets / dialogs (SwiftUI cannot present two at once).
    static let sheetGap: Double = 0.35
    /// The zoom `paperAreaHeight` measures the band at (M4C contract §5.1 / §1.6): every week / day
    /// overview zoom of §1.2 is at most 0.6016, and below 0.667 the lanes (max(22 × zoom, 18)) and
    /// the gaps (max(3 × zoom, 2)) sit at their point minimums, so the band is exactly as tall as at
    /// `fitAll` without knowing the width.
    static let overviewBandZoom: CGFloat = 0.6
    /// M5 (M5_CONTRACT §3.3): the toast of the second and later refused operations of a session. Since 1.9 each reader has the
    /// words that are true for them (`ReadOnlyReader`); this one stays for who has no free days left, and in the photos.
    static let readOnlyToast = L.text("toast.readOnly")
    /// The compact (iPhone) notice row under the header while read only (§3.2, M5-13): 1.8's words, which 1.9's row
    /// (`ReadOnlyReader.notice`) no longer shows: 「手書き…は購読すると使えます」 could be read as if seeing it were paid too.
    static let readOnlyNoticeText = L.text("notice.readOnly.text")
    static let readOnlyNoticeButton = L.text("notice.readOnly.button")
    /// A Pencil touch on the read-only paper is reported at most this often (§3.1).
    static let blockedInputInterval: TimeInterval = 2
    /// How long `scheduleFirstLaunchPaywall` waits for the first refresh (§4.2, M5-33).
    static let firstRefreshTimeout: Double = 3
    /// The screenshot mode's read-only toast stays this long so it is in the photo (§7.5, M5-24).
    static let screenshotReadOnlyToastDuration: TimeInterval = 20

    // 1.1 (M7A_CONTRACT §6.2): the four new toasts.
    /// A new stroke was dropped below the last cell's limit, or reached its last step (§3.4; 3 s, once
    /// while the page is open).
    static let growthCapToast = L.text("toast.growthCap")
    /// The 予定 tool or 「予定にする」 below 24:00 on the day page (§3.7, 0-4; 3 s).
    static let eventBelowDayToast = L.text("toast.eventBelowDay")
    /// The page reached 15,000 strokes (§5.2; 6 s, not an error, once per page on this device).
    static let strokeBudgetManyToast = L.format("toast.strokeBudget.many", DateText.number(StrokeBudget.noticeAt, L.language), DateText.number(StrokeBudget.refuseAt, L.language))
    /// New strokes were refused at 19,000 (§5.2; an error toast, 6 s, at most every 2 s).
    static let strokeBudgetFullToast = L.format("toast.strokeBudget.full", DateText.number(StrokeBudget.refuseAt, L.language))
    /// How long the 15,000-stroke notice stays (the error toasts' 6 s, without the error colour).
    static let strokeBudgetNoticeDuration: TimeInterval = 6

    /// 1.1.1 (docs/R1_1_1.md): the one-time hint that two fingers zoom.
    static let pinchHintToast = L.text("toast.pinchHint")
    static let pinchHintDuration: TimeInterval = 6
    /// Long enough for the first-launch paywall (`sheetGap` + `firstRefreshTimeout`) to have come up.
    static let pinchHintDelay: Double = 4

    /// 1.2 (§10.4): how long after a sheet closed a waiting toast of the week start is looked at. The next
    /// sheet comes `sheetGap` later (設定 → 書き出し, 取り込み, 購読) and the first paywall up to
    /// `sheetGap` + `firstRefreshTimeout` later (初回案内); a toast shown in that gap would be lost under it,
    /// and a page's hidden strokes would count as told about.
    static func weekStartNoticeDelay(firstPaywallDue: Bool) -> Double {
        firstPaywallDue ? pinchHintDelay : sheetGap + 0.15
    }

    /// Shown once on a device; not to someone who has already zoomed in (a stored ratio), except in a
    /// sandbox-receipt build (TestFlight, App Review), so the owner can see it; never in screenshot mode
    /// or the XCTest host.
    static func pinchHintDue(shown: Bool, hasPinched: Bool, sandbox: Bool, screenshot: Bool, testHost: Bool) -> Bool {
        !screenshot && !testHost && !shown && (!hasPinched || sandbox)
    }

    /// The tool, the last ink, the toolbar's state and the eraser's origin the screen starts with
    /// (1.1, M7A_CONTRACT §2.3 / §2.7 / §7.3).
    struct StartState: Equatable {
        var tool: CanvasTool
        var lastInkTool: CanvasTool
        var toolbarMode: ToolbarMode
        var eraserOrigin: EraserOrigin?
        /// The dock's corner in screenshot mode; nil in normal use (the stored corner decides).
        var screenshotEdge: ToolbarEdge?
    }

    /// Normal use (0-13): the remembered pen (also the last ink, so the Pencil's double tap and the
    /// eraser go back to it) and the stored `toolbar.collapsed` (a peek is never stored).
    static func startState(collapsedStored: Bool, rememberedPen: InkStyle) -> StartState {
        StartState(
            tool: .ink(rememberedPen),
            lastInkTool: .ink(rememberedPen),
            toolbarMode: ToolbarLogic.startMode(collapsedStored: collapsedStored),
            eraserOrigin: nil,
            screenshotEdge: nil
        )
    }

    /// Screenshot mode (§7.3): `ScreenshotMode.startTool` (the lasso sheet's lasso, `--screenshot-tool`,
    /// else the default pen), the default pen as the last ink (the remembered pen is never read), the
    /// eraser as the toolbar's (its note shows the return to the pen), and `--screenshot-toolbar`
    /// (collapsed bottom left / right; nil = expanded).
    static func startState(shot: ScreenshotMode.Config) -> StartState {
        StartState(
            tool: ScreenshotMode.startTool(shot),
            lastInkTool: .ink(ToolbarPalette.defaultPen),
            toolbarMode: shot.toolbar?.mode ?? .expanded,
            eraserOrigin: shot.tool?.eraserOrigin,
            screenshotEdge: shot.toolbar?.edge ?? .leading
        )
    }

    init() {
        let shot = ScreenshotMode.current
        // 1.2 (§1.4, §5.6, §10.3): decided once and written before anything reads the setting. `@AppStorage`
        // cannot be read here, so the records are read directly. Screenshot mode only knows its arguments.
        if shot == nil { HolidayChoice.migrateIfNeeded() }
        let startWeekStart = WeekStartChoice.prepareAtLaunch(shot: shot)
        _weekStart = State(initialValue: startWeekStart)
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §4.1, 0f-19): the memo paper's pattern before any paper is made (screenshot mode's
        // argument, the ruled paper on a test host, else this device's choice).
        MemoPaperStyle.prepareAtLaunch(shot: shot)
        let holidaysStarted = Date()
        let startHolidays = HolidayChoice.calendar(setting: shot?.holidays ?? HolidayChoice.setting(),
                                                   deviceRegion: Locale.current.region?.identifier,
                                                   language: L.language, store: HolidayChoice.store)
        HolidayChoice.current = startHolidays
        Self.logLaunch(holidays: startHolidays, loadingTook: Date().timeIntervalSince(holidaysStarted))
        let startNow = shot?.today ?? Date()
        let startKind: PageKind
        let startFocus: DayKey
        let startOpening: WindowClass.Opening
        if let shot = shot {
            // CI screenshot mode opens the page it was asked for and never touches the memory.
            startKind = shot.page
            startFocus = shot.focus
            startOpening = WindowClass.Opening(stored: shot.page, isPad: false)
        } else {
            let defaults = UserDefaults.standard
            // 1.4 (docs/M7D_CONTRACT.md §4.3, 0d-9): the remembered kind; without one, everything but a phone starts on the
            // month page as before (DESIGN §2.11), and a phone by its window's short side once the window is measured
            // (`noteWindowSize`: the month in a wide window, else the week, as before): the week stands in, with no canvas.
            startOpening = WindowClass.Opening(stored: defaults.string(forKey: AppSettings.lastKindKey).flatMap(PageKind.init(rawValue:)),
                                               isPad: UIDevice.current.userInterfaceIdiom != .phone)
            startKind = startOpening.decided ?? .week
            startFocus = defaults.string(forKey: AppSettings.lastFocusKey).flatMap(DayKey.init(ymd:)) ?? DayKey(startNow)
        }
        _opening = State(initialValue: startOpening)
        _kind = State(initialValue: startKind)
        _focus = State(initialValue: startFocus)
        _now = State(initialValue: startNow)
        // 1.1 (0-13, §2.7): the remembered pen and the stored toolbar state. `@AppStorage` cannot be read
        // before every stored property is set, so `AppSettings` reads `UserDefaults.standard` directly.
        // Screenshot mode reads neither (the lasso screenshot keeps starting with the lasso, so the
        // preselected strokes keep their frame).
        let start = shot.map { Self.startState(shot: $0) }
            ?? Self.startState(collapsedStored: AppSettings.toolbarCollapsed, rememberedPen: ToolbarPalette.rememberedPen(.standard))
        _tool = State(initialValue: start.tool)
        _lastInkTool = State(initialValue: start.lastInkTool)
        _toolbarMode = State(initialValue: start.toolbarMode)
        _eraserOrigin = State(initialValue: start.eraserOrigin)
        _screenshotEdge = State(initialValue: start.screenshotEdge)
        // 1.4.1 (§4.7, §4.10): screenshot mode's edge (`--screenshot-palette`, else the bottom; the memory is not read) and the
        // look of `--screenshot-palette-drag` (a drag held over that edge, with no finger: the puck over its slot).
        _screenshotPaletteEdge = State(initialValue: shot.map { ScreenshotMode.paletteEdge($0, stored: nil) })
        let room = PaletteRoom()
        room.dragModel.current = shot?.paletteDrag.map { PaletteDrag(finger: nil, target: $0) }
        _paletteRoom = State(initialValue: room)
        _paletteDragging = State(initialValue: shot?.paletteDrag != nil)
        // 1.1 (§7.3): screenshot mode starts from its demo page (`--screenshot-grown` included), so the
        // first layout is already the grown paper and `--screenshot-offset` is clamped to it. `show()`
        // loads the same page again (nothing changes, nothing is dirty).
        let startPage = shot != nil
            ? ScreenshotMode.demoPage(kind: startKind, focus: startFocus, weekStart: startWeekStart)
            : InkPage.empty(pageId: PageNavigation.pageId(startKind, focus: startFocus, weekStart: startWeekStart))
        let shownPage = OnePageSession(sync: SyncEngine.shared, page: startPage)
        _onePage = StateObject(wrappedValue: shownPage)
        let screenPaths = ScreenPaths(sync: SyncEngine.shared, onePage: shownPage)
        _paths = StateObject(wrappedValue: screenPaths)
        // 1.4.5 (§3.1, 0j-46, 0j-49): the leaving send saves through the same `ScreenPaths` (this init's closures cannot hold
        // `self`); both inits only store their arguments, so a new struct of this View costs no work.
        _leaveSender = State(initialValue: LeaveSender(sync: SyncEngine.shared, engineLive: SyncEngine.usesCloudKit,
                                                       saveFirst: { _ = screenPaths.saveCurrent() }, time: .live))
        _paper = State(initialValue: Self.makePaper(kind: startKind, focus: startFocus, events: [], inkBottoms: PaperItemsGrowth.screenBottoms(of: startPage, kind: startKind), now: startNow,
                                                    holidays: startHolidays, weekStart: startWeekStart))
    }

    /// The launch's two lines for the CI's log (§5.3, §5.6): DEBUG builds and screenshot mode only.
    private static func logLaunch(holidays: HolidayCalendar, loadingTook seconds: TimeInterval) {
        #if !DEBUG
        guard ScreenshotMode.isActive else { return }
        #endif
        NSLog("%@", "l10n: ui=\(L.language.rawValue) locale=\(L.locale.identifier) holidays=\(holidays.id)")
        NSLog("%@", "l10n: holidays loaded \(Int((seconds * 1000).rounded())) ms")
    }

    /// The holidays the body's title uses (§5.6): from the setting, which SwiftUI watches, never from
    /// `HolidayChoice.current`, which it does not (the title would stay on the old calendar). The store
    /// keeps the file and the years, so making it again costs nothing.
    private var holidays: HolidayCalendar {
        HolidayChoice.calendar(setting: ScreenshotMode.current?.holidays ?? HolidaySetting(storageValue: holidaySettingRaw),
                               deviceRegion: Locale.current.region?.identifier,
                               language: L.language, store: HolidayChoice.store)
    }

    private var pageId: String { PageNavigation.pageId(kind, focus: focus, weekStart: weekStart) }

    /// The canvas's identity (§10.5): the page and the week start. A month page keeps its id when the
    /// week start changes, and its canvas must still be made anew: the undo history would otherwise
    /// point at strokes that may now be hidden, and ↶ would seem to do nothing.
    private var canvasBase: String { "\(pageId)|\(weekStart.rawValue)" }

    /// 1.3 (docs/M7C_CONTRACT.md D7, §6.6 H1–H3): `canvasBase` and the screen's number (`OnePageSession.epoch`),
    /// which 「全て消す」, 「消して始める」 and a record deletion of the shown page move on, so the canvas and its ↶
    /// are made anew.
    private var canvasIdentity: String { onePage.canvasIdentity(base: canvasBase) }

    private var layout: any PageLayout { paper.layout }

    /// Screenshot mode's `lasso` sheet (and the UI tests' `--screenshot-select`): the canvas selects
    /// these strokes once its zoom is known.
    private var initialSelectionIds: [String] {
        ScreenshotMode.initialSelection(ScreenshotMode.current)
    }

    private var eraseDefault: Bool {
        ScreenshotMode.isActive ? true : AppSettings.eraseInkAfterConvert
    }

    /// The ratio to the opening zoom the shown page opens at (M4C contract §5.1, 1.1.1): `--screenshot-zoom`
    /// in screenshot mode, else the ratio stored for the page's kind (1 = the opening zoom).
    private var currentRatio: CGFloat {
        ScreenshotMode.current?.zoomRatio ?? AppSettings.zoomRatio(for: kind)
    }

    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §16.3.4, §16.3.7): the shown page opens at 等倍, one page's width across the paper's
    /// column (the canvas's `initialFit`): a week or a day kept at 等倍 on this device (`AppSettings.zoomFit(for:)`), or in
    /// screenshot mode `--screenshot-zoom fit`; 1.4.3 (docs/R1_4_3_CONTRACT.md §6.1, 0g-26): a month and a year too
    /// (`ZoomReset.followsFit`, a kind of `SpanKinds.joined`, on both paths). It wins over `currentRatio` (which the kind's
    /// 等倍 removed, and which is 1 with `--screenshot-zoom fit`).
    private var currentFit: Bool {
        ZoomReset.followsFit(kind) && ScreenshotMode.zoomFit(ScreenshotMode.current, kind: kind, stored: AppSettings.zoomFit(for: kind))
    }

    /// The viewport of a page's first frame, before its canvas has reported one: `currentRatio` over
    /// the opening zoom that fits `width` × the paper area (the width alone while `paperArea` is still
    /// `.zero`), centred as the canvas will centre the paper (M4C contract §5.1, 1.1.1). 1.4.1 (§16.3.4): at 等倍
    /// (`currentFit`) the fit of `width` with no margin (`PaperViewport.initial(_:viewportWidth:)`: the fit depends on the
    /// width alone, so the estimate is exact).
    private func initialViewport(width: CGFloat) -> PaperViewport {
        if currentFit { return PaperViewport.initial(kind, viewportWidth: width) }
        return PaperViewport.initial(
            kind,
            overview: ZoomPolicy.overviewSize(layout),
            paperSize: layout.size,
            viewport: CGSize(width: width, height: paperArea.height),
            ratio: currentRatio
        )
    }

    /// The viewport the sticky header and the band are placed with: the canvas's last report, or the
    /// first-frame one for `width` until there is a report (M4B contract §2.6, M4C §5.1).
    private func shownViewport(width: CGFloat) -> PaperViewport {
        if let span = paths.span { return paths.heading?.viewport ?? joinedInitialViewport(span, width: width) }
        return viewport.width == 0 ? initialViewport(width: width) : viewport
    }

    /// 1.3 (wave C, HANDOFF 6): the first frame of a window — the focus page in the middle at the overview, the band's
    /// `initialScrollX` zoomed in — until its canvas reported a viewport. 1.4.1 (§16.3.4): at 等倍 the focus page's edges
    /// at the column's edges (`currentFit`).
    private func joinedInitialViewport(_ span: SpanSession, width: CGFloat) -> PaperViewport {
        ScreenPaths.bandViewport(layout: span.layout, focusPageId: span.focusPageId, now: now, calendar: span.context.calendar,
                                 area: CGSize(width: width, height: paperArea.height), ratio: currentRatio, fit: currentFit)
    }

    /// 1.3: the band shown over the paper — the focus page's of the window's heading (every page has the window's lane
    /// count), else the one page's.
    private var shownBand: AllDayBandLayout? {
        guard var band = paths.headingSpan.flatMap({ $0.focus < $0.bands.count ? $0.bands[$0.focus] : nil }) ?? paper.allDayBand else { return nil }
        band.laneCount = writingHold.laneCount(of: band.days, now: band.laneCount) // 1.8 (§3.11): never another height under the pen
        return band
    }

    /// The zoom the page is expected to open at (`currentRatio` over the page's bounds for
    /// `viewportWidth` × the paper area): the estimate `initialScrollX` is computed with (M4C
    /// contract §5.1 / §1.6). The real value may differ by the band's height; the canvas applies
    /// `initialScrollX` only when the ratio is above 1. 1.4.1 (§16.3.4): at 等倍 (`currentFit`) the fit of
    /// `viewportWidth` (exact: the fit depends on the width alone), so `initialScrollX` sees one page across (x 0).
    private func estimatedZoom(viewportWidth: CGFloat) -> CGFloat {
        if currentFit { return ZoomPolicy.fitZoom(kind, viewportWidth: viewportWidth) }
        return ZoomPolicy.zoom(
            forRatio: currentRatio,
            bounds: ZoomPolicy.bounds(
                kind,
                overview: ZoomPolicy.overviewSize(layout),
                viewport: CGSize(width: viewportWidth, height: paperArea.height)
            )
        )
    }

    /// The height (pt) left for the paper under the band (M4C contract §5.1): `area` minus the
    /// band's visible height at the overview (`overviewBandZoom`; a band without lanes, or none, takes
    /// nothing). The estimate is exact at the overview on every device of §1.2; a page opened zoomed
    /// in past 0.818 has a taller band, which only moves the first frame's estimate (M4C-19).
    static func paperAreaHeight(area: CGFloat, band: AllDayBandLayout?, kind: PageKind) -> CGFloat {
        guard let band, band.laneCount > 0 else { return area }
        let metrics = AllDayBandMetrics.metrics(kind: kind, laneCount: band.laneCount, zoom: overviewBandZoom, pageHeight: area)
        return area - metrics.visibleHeight
    }

    /// Writes `paperArea` for the band-and-canvas area `size` (only when it changed). 1.1 (§2.2): in
    /// screenshot mode the change is logged with the window's safe area and the toolbar's state, so the
    /// CI's log shows the folded toolbar's paper area next to the expanded one.
    private func updatePaperArea(_ size: CGSize) {
        var next = CGSize(width: size.width, height: Self.paperAreaHeight(area: size.height, band: shownBand, kind: kind))
        if let room = bandInkRoom(size) { next.height = size.height - room } // 1.8 (§3.11): under the band with its writable row
        if next != paperArea {
            // 1.4.1 (§6.1): counted for screenshot mode's `palette.state` (a drop changes the paper area once).
            paletteRoom.areaChanges += 1
            paperArea = next
            logToolbarArea(next)
        }
    }

    /// Screenshot mode's `toolbar: safeArea=` and `toolbar: paperArea=` lines (§2.2). Also written once
    /// a second after the screen appeared (`appear`): at the first `onAppear` the window scene may not
    /// be connected yet, and its safe area would read zero.
    private func logToolbarArea(_ area: CGSize) {
        guard ScreenshotMode.isActive else { return }
        NSLog("%@", Self.safeAreaLogLine(Self.windowSafeArea()))
        NSLog("%@", Self.paperAreaLogLine(area, mode: toolbarMode))
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.10, §7.2): the toolbar's edge on a line of its own (the two lines above keep 1.4's form).
        NSLog("%@", Self.paletteLogLine(paletteEdge, allowed: paletteAllowed))
        noteMeasure(area)
    }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.2): `--screenshot-measure`'s values of the screen (`ScreenshotMode.measure`; nothing
    /// without that argument): after each paper area (`logToolbarArea`, also a second after `appear`), and when
    /// 「指でも書く」, the kind or the window's plan (a fold, an unfold, a turn) changed (`watchedFurther`). Who wrote
    /// 「指でも書く」 is `PencilPhone.origin` (the launch's, as the decision sees it, §4.8), not the stored mark read back.
    private func noteMeasure(_ area: CGSize? = nil) {
        guard ScreenshotMode.isMeasuring else { return }
        ScreenshotMode.measure(kind: kind, paperArea: area ?? paperArea, weekStart: weekStart, isPad: pencilPhone.isPad,
                               origin: pencilPhone.origin, finger: allowFinger, plan: paths.span?.plan)
    }

    /// 「toolbar: safeArea=<上>,<左>,<下>,<右>」 (pt, two decimals; §2.2).
    static func safeAreaLogLine(_ insets: UIEdgeInsets) -> String {
        "toolbar: safeArea=" + [insets.top, insets.left, insets.bottom, insets.right].map(logNumber).joined(separator: ",")
    }

    /// 「toolbar: paperArea=<幅>x<高さ> mode=<expanded|collapsed|peek>」 (pt, two decimals; §2.2).
    static func paperAreaLogLine(_ size: CGSize, mode: ToolbarMode) -> String {
        "toolbar: paperArea=\(logNumber(size.width))x\(logNumber(size.height)) mode=\(mode.rawValue)"
    }

    private static func logNumber(_ value: CGFloat) -> String {
        String(format: "%.2f", Double(value))
    }

    /// The device's safe area (the window's, without the toolbar's inset); zero before a window exists.
    private static func windowSafeArea() -> UIEdgeInsets {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        return (windows.first(where: \.isKeyWindow) ?? windows.first)?.safeAreaInsets ?? .zero
    }

    /// True while any sheet or cover is up (the account question waits for them; M4 contract §6.4).
    /// 1.2.2 (docs/R1_2_2.md §3.6): Apple's age range sheet counts too. 1.4.2 (docs/R1_4_2_CONTRACT.md §3.7): and 「その他の色…」's
    /// colour picker.
    private var sheetIsUp: Bool {
        showSettings || editor != nil || showImportPicker || importPhase != nil || exportPhase != nil || showOnboarding || showPaywall
            || ageRangeAsking || colorPickerShown
    }

    /// M5 (M5_CONTRACT §3.1): the access state and whether the app is read only.
    private var access: AccessState { store.snapshot.access }
    private var readOnly: Bool { !access.canEdit }

    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.1, §4.10, 0e-12, 0e-21): the hand the header is laid out for: `--screenshot-hand`
    /// in screenshot mode (the right hand without it; the stored one is never read there), else 設定 › 入力 「利き手」.
    private var hand: Hand {
        ScreenshotMode.hand(ScreenshotMode.current, stored: handRaw)
    }

    // MARK: 1.1 toolbar (M7A_CONTRACT §2)

    /// The dock button's corner: `--screenshot-toolbar` in screenshot mode, else the stored one.
    private var toolbarEdge: ToolbarEdge {
        screenshotEdge ?? ToolbarEdge(stored: toolbarEdgeRaw)
    }

    /// 「消しゴムで消したらペンに戻る」: always on in screenshot mode (the memory is not read there).
    private var eraserAutoReturnOn: Bool {
        ScreenshotMode.isActive ? true : eraserAutoReturn
    }

    /// The ink the eraser will return to (the bracket of its note, §2.4) — the toolbar's and, since the
    /// owner's decision of 2026-11-01 (ずれ 49), the Apple Pencil's double tap / squeeze too; nil otherwise.
    static func eraserReturnTarget(tool: CanvasTool, origin: EraserOrigin?, setting: Bool, lastInk: CanvasTool) -> CanvasTool? {
        tool.isEraser && setting ? lastInk : nil
    }

    /// This month (the year gutter's day numbers open this month's day, P-13; fixed in screenshot mode).
    private var currentMonth: Int { DayKey(now).month }

    var body: some View {
        // 1.3: the chain of 1.2.3's body in three parts (the same modifiers in the same order), so the compiler
        // type-checks each in time: the screen with its bars and toasts, what it watches, its sheets and alerts.
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §3.4, §3.6): the colour panel's layer over the column, its bars and its toasts.
        presented(watchedFurther(watched(colorPanelLayer(arranged))))
    }

    /// The column with the peeking bar, the dock, the toast and the bottom bar (1.2.3's body, its first part).
    private var arranged: some View {
        // 1.3: the column is a function of its own, so the compiler type-checks the long chain below in time.
        GeometryReader { proxy in
            screenColumn(proxy)
        }
        // 1.1 (§2.2): the peeking bar and the dock button lie over the paper (the paper area does not
        // change), inside the safe area, 12 pt from the side and 6 pt above the bottom. 1.4.1 (§4.9, 0e-20): the bar peeks on
        // the edge it is kept on; this is the bottom's (the others' are `palettePeek` in the column).
        .overlay(alignment: .bottom) {
            ZStack {
                if toolbarMode == .peek && paletteEdge == .bottom {
                    toolbar(axis: .horizontal)
                        .padding(.horizontal, ToolbarLogic.sidePadding)
                        .padding(.bottom, ToolbarLogic.bottomPadding)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: toolbarMode)
        }
        .overlay(alignment: toolbarEdge == .leading ? .bottomLeading : .bottomTrailing) {
            ZStack {
                if toolbarMode == .collapsed {
                    ToolbarDock(
                        tool: tool,
                        canUndo: (canUndo || eventMirror.undoable) && !readOnly,
                        edge: toolbarEdge,
                        onExpand: { toolbarEvent(.dockToolTapped) },
                        onUndo: undo,
                        onMoveEdge: { toolbarEvent(.moveEdgeChosen) },
                        onPin: { toolbarEvent(.pinChosen) }
                    )
                    .undoing(alsoItem: itemMirror.undoable) // 1.7 (§3.1 row 15): ↶ also for the item's last write
                    .undoing(line: undoLine.buttons, readOnly: readOnly) // 1.8 (S8): and for the band and the cards' margins
                    .padding(.horizontal, ToolbarLogic.sidePadding)
                    .padding(.bottom, ToolbarLogic.bottomPadding)
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: toolbarMode)
        }
        .overlay(alignment: .bottom) {
            ZStack {
                if let toast = toast {
                    // 1.5 (§3.11): 「取り消す」 of the finger's toasts (`eventToastAction`).
                    ToastView(message: toast, onAction: { eventToastAction(toast) })
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { toastHeight = $0 }
                        // 1.1 (0-15): above the dock button / the peeking bar (8 pt while expanded).
                        .padding(.bottom, ToolbarLogic.toastBottomPadding(toolbarMode))
                        // 1.4.1 (§4.9, 0e-20): clear of the open bar on the left or the right (0 on every other edge and state).
                        .padding(paletteEdge == .left ? .leading : .trailing, ToolbarLogic.toastSideInset(toolbarMode, edge: paletteEdge))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .id(toast.id)
                        .opacity(flipCard.isShown ? 0 : 1) // 1.8 (§3.5): over a card it is the card layer's (`reliefCardLayer`)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: toast)
        }
        .overlay(alignment: .bottom) {
            // 1.7 (§3.19): a paste on its way whose place is not on the screen, where the notices appear.
            PaperImportNotice(shown: itemMirror.importNotice, toast: toast, toastHeight: toastHeight)
                .padding(.bottom, ToolbarLogic.toastBottomPadding(toolbarMode))
                .padding(paletteEdge == .left ? .leading : .trailing, ToolbarLogic.toastSideInset(toolbarMode, edge: paletteEdge))
        }
        .overlay(alignment: .bottom) { ReliefTipCard(guide: reliefTip).padding(.bottom, ToolbarLogic.toastBottomPadding(toolbarMode)) }
        .background(Color(uiColor: .systemBackground))
        // 1.1 (§2.7, §9.1): the modifier always stays (adding or removing it would rebuild the canvas
        // and lose its ledger, zoom and scroll); only the expanded state puts the bar in it, with the
        // default spacing as before, and the other states leave it empty with no spacing (height 0).
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.4, §4.5, 0e-15, 0e-16): the bar is here only on the bottom edge. Where the bottom is
        // the only edge allowed (every iPhone, a narrow window) the line, the default spacing and the bar are 1.4's (the top
        // padding is 0 and the overlay empty). With a grip the spacing is 0 and the bar has 8 pt above it instead, 74 pt in
        // all as before, so the grip's touch area (`paletteGrip`) lies in the inset's own content.
        .safeAreaInset(edge: .bottom, spacing: bottomBarSpacing) {
            if toolbarMode == .expanded && paletteEdge == .bottom {
                toolbar(axis: .horizontal)
                    .opacity(paletteOpacity)
                    .padding(.horizontal, ToolbarLogic.sidePadding)
                    .padding(.bottom, ToolbarLogic.bottomPadding)
                    .padding(.top, paletteHasGrip ? ToolbarLogic.expandedBottomGap : 0)
                    .overlay(alignment: .top) {
                        if paletteHasGrip {
                            paletteGrip(.bottom)
                        }
                    }
            }
        }
        // 1.4.1 (§4.7, 0e-18): a drag of the grip over everything, inside the safe area (the bottom bar included); it takes no
        // touch. Then screenshot mode's `palette.state` for the UI tests (with `--screenshot-palette` or its drag only).
        .overlay {
            PaletteDragLayer(model: paletteRoom.dragModel, room: paletteRoom, tool: tool, allowed: paletteAllowed, bodyTop: paletteBodyTop)
        }
        .overlay(alignment: .topLeading) { paletteState }
        // 1.8 (§3.4, §3.5): the card's host over everything (it takes no touch while no card is shown).
        .overlay { reliefCardLayer }
    }

    /// What the screen watches (1.2.3's body, its second part).
    private func watched<Content: View>(_ content: Content) -> some View {
        content
        .onAppear(perform: appear)
        .onChange(of: model.events) { relayout() }
        .onChange(of: scenePhase) { scenePhaseChanged() }
        .onChange(of: tool) {
            if case .ink = tool { lastInkTool = tool }
        }
        .onChange(of: sync.snapshot.status) { syncStatusChanged() }
        .onChange(of: sheetIsUp) { sheetsChanged() }
    }

    /// What the screen watches, continued (1.2.3's body, its second part, split once more for the compiler).
    private func watchedFurther<Content: View>(_ content: Content) -> some View {
        content
        // 1.2 (§5.6, §10.4, §10.5): the two settings, and the moments a waiting toast can show.
        .onChange(of: holidaySettingRaw) { holidaySettingChanged() }
        .onChange(of: weekStartRaw) { weekStartSettingChanged() }
        // 1.2.2 (docs/R1_2_2.md §3.1): a toast gone or the account question closed may be the age range's calm moment.
        .onChange(of: toast) {
            showNextWeekStartNotice()
            askAgeRangeIfDue()
        }
        .onChange(of: showAccountChange) {
            showNextWeekStartNotice()
            askAgeRangeIfDue()
            // 1.3 (review J2): the guide waits for the account question.
            if showAccountChange { guide.dismiss() } else { showSpanGuideIfCalm() }
        }
        // M5 (M5_CONTRACT §4.2 / §3.1): the purchase toasts, and the moment the app turns read only.
        .onChange(of: store.snapshot.message) { messageChanged() }
        // 1.9: with an answer the toast of a failed 「再読み込み」 (`checkAgain`) is no longer true.
        .onChange(of: store.snapshot.confirmed) { if store.snapshot.confirmed, toast?.text == StoreStrings.offline { toast = nil } }
        .onChange(of: readOnly) { readOnlyChanged() }
        .modifier(StoredInkWatch(store: sync.store, isOn: readOnly, sheetIsUp: showPaywall, found: $storedInk))
        // 1.4 (docs/M7D_CONTRACT.md §2.1): the `duo measure:` line again for a new value (nothing without --screenshot-measure).
        .onChange(of: allowFinger) { noteMeasure() }
        .onChange(of: kind) { noteMeasure() }
        .onChange(of: paths.span?.plan) { noteMeasure() }
        .task { await nowTicker() }
    }

    /// 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, §3.4–§3.8, 0f-10–0f-13): the pen colour panel's layer, sheet and closings, all
    /// here (none in the bodies of 1.4.1's `toolbarEvent`, `placePalette`, `paletteMoveChosen`, `paletteMoveButtonChose`,
    /// `sheetsChanged`, `penDown` or the modifiers before them, §3.6, §5.6). The panel lies over everything of the column (the
    /// peeks, a drag's puck, the toasts), under the sheets, at the lit dot (`ColorPanelAnchorKey` from the one `ToolbarView`).
    /// The window's watch is on the window while it is open. It closes on a sheet, leaving the foreground, a new window size,
    /// the bar folding, peeking or opening, another edge, a drag of the grip or 「動かす」, its choice of edges, a tool that is
    /// not the pen — never on `penDown` (a Pencil's hover comes there; a real touch is the watch's).
    private func colorPanelLayer<Content: View>(_ content: Content) -> some View {
        content
        .overlayPreferenceValue(ColorPanelAnchorKey.self) { anchor in
            ColorPanelHost(anchor: anchor, openSlot: $colorPanelSlot, edge: paletteEdge, tool: toolBinding, watch: colorPanelWatch,
                           onOther: { openColorPicker(from: $0) })
        }
        .sheet(isPresented: $colorPickerShown, onDismiss: { colorPickerDismissed() }) {
            ColorPickerSheet(initialHex: colorPickerInitialHex, onPick: { colorPicked($0) }, onDone: { colorPickerClosed() })
        }
        .onChange(of: colorPanelSlot) {
            if colorPanelSlot != nil, let window = paletteRoom.window {
                colorPanelWatch.attach(to: window)
            } else {
                colorPanelWatch.detach()
            }
        }
        .onChange(of: sheetIsUp) {
            if sheetIsUp { closeColorPanel() }
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { closeColorPanel() }
        }
        .onChange(of: windowSize) { closeColorPanel() }
        .onChange(of: toolbarMode) { closeColorPanel() }
        .onChange(of: paletteEdge) { closeColorPanel() }
        .onChange(of: paletteDragging) {
            if paletteDragging { closeColorPanel() }
        }
        .onChange(of: paletteMenuShown) {
            if paletteMenuShown { closeColorPanel() }
        }
        .onChange(of: tool) {
            if ToolbarLogic.kind(of: tool) != .pen { closeColorPanel() }
        }
    }

    /// The colour panel closes (nothing written when it is closed already).
    private func closeColorPanel() {
        if colorPanelSlot != nil { colorPanelSlot = nil }
    }

    /// 「その他の色…」 of dot `slot` (§3.7): the dot kept for the picker, the panel closed, the system's picker shown.
    private func openColorPicker(from slot: Int) {
        colorPickerSlot = slot
        closeColorPanel()
        colorPickerShown = true
    }

    /// The picker's colour starts at its dot's.
    private var colorPickerInitialHex: String {
        let slots = ColorPanelStore.slots()
        let slot = colorPickerSlot ?? 0
        return slots.indices.contains(slot) ? slots[slot] : slots[0]
    }

    /// A colour the picker settled on ("#rrggbb", sRGB): chosen for the picker's dot as the panel chooses (§3.7).
    private func colorPicked(_ hex: String) {
        let choice = ColorPanelLogic.choose(hex, slot: colorPickerSlot ?? 0, slots: ColorPanelStore.slots())
        toolBinding.wrappedValue = .ink(ColorPanelStore.apply(choice))
    }

    /// The picker is done (`ColorPickerSheet`'s `onDone`, once: after its ×, or after the sheet went away, its last candidate
    /// taken first): `sheetIsUp` false again, so what `sheetsChanged` keeps waiting comes, and the dot forgotten.
    private func colorPickerClosed() {
        if colorPickerShown { colorPickerShown = false }
        if colorPickerSlot != nil { colorPickerSlot = nil }
    }

    /// The sheet went away (dragged down; on an iPad also a tap outside it): `sheetIsUp` false again at once. The dot is kept:
    /// a candidate still moving is taken after this (`dismantleUIViewController` finishes on the next turn) and must go to the
    /// dot the picker was opened from, not to dot 1; `onDone` (`colorPickerClosed`) forgets it.
    private func colorPickerDismissed() {
        if colorPickerShown { colorPickerShown = false }
    }

    /// Screenshot mode's `--screenshot-color-panel` (§3.11): the lit dot's panel, as a tap on it opens it.
    private func openColorPanelForPhoto() {
        let pen = ToolbarPalette.pen(colorHex: UserDefaults.standard.string(forKey: ToolbarPalette.penColorKey),
                                     width: nil, slots: ColorPanelStore.slots())
        colorPanelSlot = ColorPanelStore.slots().firstIndex(of: pen.colorHex) ?? 0
    }

    /// The sheets, the cover, the dialog, the alert, the state for the UI tests and the rating prompt (1.2.3's body,
    /// its third part).
    private func presented<Content: View>(_ content: Content) -> some View {
        content
        // 1.5.1 (§3.6): a create sheet dragged down calls neither of its closures; its `ECx` is marked here (once: a saved
        // or cancelled sheet was marked already).
        .sheet(item: $editor, onDismiss: { EventFetchLog.sheetClosed(nil) }) { request in
            editorSheet(request)
        }
        .sheet(isPresented: $showSettings) {
            // 1.3: the settings sheet is a property of its own (the chain type-checks in time with its new argument).
            settingsSheet
        }
        .sheet(isPresented: $showPaywall) {
            // 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4): the window's size (`.zero` before it is measured: 1.3's sheet).
            PaywallSheet(store: store, reason: paywallReason, windowSize: windowSize, holdsInk: holdsInk, onClose: { showPaywall = false })
        }
        .sheet(isPresented: $showImportPicker) {
            DocumentPickerView(onPick: pickedImportFile, onCancel: { showImportPicker = false })
                .ignoresSafeArea()
        }
        .sheet(isPresented: importSheetBinding) {
            // 1.1 (§5.2): 〔取り込む〕 of the large-page question imports; 〔やめる〕 is `onClose`.
            WebImportSheet(phase: importPhase ?? .reading, onClose: closeImportSheet, onConfirmLarge: confirmLargeImport)
        }
        .sheet(isPresented: exportSheetBinding) {
            ExportSheet(
                phase: exportPhase ?? .choose,
                pageTitle: PageNavigation.title(kind, focus: focus, holidays: holidays, language: L.language, weekStart: weekStart),
                pageKind: kind,
                onChoose: runExport,
                onClose: closeExportSheet
            )
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView {
                await model.requestAccess()
                onboardingDone = true
                showOnboarding = false
                // M5 (M5_CONTRACT §4.2): the paywall once, after the first refresh says 未購読.
                scheduleFirstLaunchPaywall()
            }
            .interactiveDismissDisabled()
        }
        .accountChangeDialog(isPresented: $showAccountChange, onChoose: chooseAccount)
        .alert(L.text("alert.saveFailed.title"), isPresented: Binding(
            get: { saveError != nil },
            // 1.2.2 (docs/R1_2_2.md §3.1): the age range step waits for this alert, so its close is a calm moment.
            set: { if !$0 { saveError = nil; askAgeRangeIfDue() } }
        )) {
            Button(L.text("alert.saveFailed.ok"), role: .cancel) { saveError = nil; askAgeRangeIfDue() }
        } message: {
            Text(saveError ?? "")
        }
        .overlay(alignment: .topLeading) { l10nState }
        // 1.3 (§3.12, the plan §4.3, C3-M4): `span.state` and `span.release`, with the joined pages' arguments only.
        .overlay(alignment: .topLeading) { spanShotElements }
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §6.1): screenshot mode's `memo-paper.state` (MemoPaperUITests).
        .overlay(alignment: .topLeading) { MemoPaperShotState() }
        // 1.2.1 (docs/R1_2_1.md §2.2): StoreKit's rating prompt when `scheduleReviewRequest` bumps the trigger.
        .modifier(ReviewRequester(trigger: reviewRequestTrigger))
    }

    /// The column of the screen (the body's `GeometryReader`): the page's header, the notices, the sticky heading,
    /// and the band over the canvas in the area they share.
    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.4, §4.8, §4.9, 0e-15, 0e-19, 0e-20): under the header and the notices, the open bar's
    /// top slot (74 pt: the paper area is the bottom's, the paper 74 pt lower) and its side slots around the paper column
    /// (`HStack`, 74 pt wide: the header keeps the whole width and its compact rule). Every slot and wrapper is always there
    /// and only its content changes, so the canvas is never made anew; with the bar on the bottom (every iPhone) they are
    /// empty and the column is 1.4's. The paper column's width (`columnWidth`, the whole width but a side slot's) is what
    /// `shownViewport`, `pathCanvas` (the canvas's `estimatedZoom` and `smallScreen`) and the joined path read.
    @ViewBuilder
    private func screenColumn(_ proxy: GeometryProxy) -> some View {
        let compact = proxy.size.width < Self.compactWidth
        // 1.4.1 (§3.4, the crops of run 44926505978): the short title on an iPhone's wide row too (`usesShortTitle`).
        let shortTitle = Self.usesShortTitle(compact: compact, isPad: pencilPhone.isPad)
        let columnWidth = proxy.size.width - paletteSideWidth
        // The first frame of a page has no report from its canvas yet: the stored ratio over the
        // opening zoom, centred, the same position the canvas starts from (M4B contract §2.6, M4C §5.1).
        let shownViewport = self.shownViewport(width: columnWidth)
        VStack(spacing: 0) {
            PageHeaderView(
                kind: kind,
                title: shortTitle
                    ? PageNavigation.compactTitle(kind, focus: focus, language: L.language, weekStart: weekStart)
                    : PageNavigation.title(kind, focus: focus, holidays: holidays, language: L.language, weekStart: weekStart),
                compact: compact,
                onPrevious: { move(by: -1) },
                onToday: goToday,
                onNext: { move(by: 1) },
                onKindChange: { show(kind: $0, focus: focus) },
                onAddEvent: addEvent,
                onSettings: { showSettings = true },
                sync: ForegroundPacer.shared.header(for: sync.snapshot),
                onSyncTap: { syncTapped() },
                width: proxy.size.width,
                readOnly: readOnly,
                onReadOnlyTap: { showPaywall(reason: .badge) },
                // 1.2 (F-11): outside ja the wide day title gives way at its holiday, not its date. The long title only:
                // the short one has no holiday name (1.4.1: an iPhone's wide row shows the short one).
                titleHoliday: !shortTitle && kind == .day ? holidays.name(of: focus) : nil,
                // 1.4.1 (docs/R1_4_1_CONTRACT.md §2.1, §3.2, §4.1): the header's order for 設定 › 入力 「利き手」, and 等倍
                // (the canvas to its 等倍, §3.6, §16.3: a week, a day or — 1.4.3, `ZoomReset.followsFit` — a month or a year
                // one page across).
                hand: hand,
                onZoomReset: { resetZoom() }
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            accessNotice
            readOnlyNotice(compact: compact)
            // 1.4.1 (§4.4): the top slot, then the side slots around the paper column.
            VStack(spacing: 0) {
                paletteTopSlot
                HStack(spacing: 0) {
                    paletteSideSlot(.left)
                    VStack(spacing: 0) {
                        StickyHeaderView(
                            paper: paper,
                            now: now,
                            viewport: shownViewport,
                            span: paths.headingSpan,
                            onDayTap: { day in
                                // 1.8 (§3.3): the tap that ends a swiped touch is swallowed once (`HeaderSwipeUp`).
                                if headerSwipe.dateTapPasses() { show(kind: .day, focus: day) }
                            },
                            onMonthTap: { show(kind: .month, focus: $0.firstDay) }
                        )
                        // 1.8 integration glue (r18-w-int2, §3.3): the header's dates (window pt) for the swipe up.
                        .reliefDateFrames { frames in headerSwipe.dateFrames = frames.map { HeaderDateFrame(day: $0.key, frame: $0.value) } }
                        // 1.8 (§3.14): the heading in relief (nil: 1.7's heading).
                        .inRelief(reliefStyle(joined: paths.path != .onePage))
                        // 1.8 (§3.15, role Y): VoiceOver's dates of the heading (nil while it is off: the heading as it is).
                        .environment(\.daySpokenHeader, reliefSpokenHeader)
                        // The band and the canvas share this area; its height is the base of the band's
                        // 35 % cap (M4B contract §2.2 / §2.6).
                        GeometryReader { area in
                            VStack(spacing: 0) {
                                if let band = shownBand {
                                    AllDayBandView(
                                        band: band,
                                        viewport: shownViewport,
                                        pageHeight: area.size.height,
                                        laneZoom: frozenLaneZoom,
                                        span: paths.headingSpan,
                                        onBarTap: { reliefOpenBar($0) },
                                        onColumnTap: { openCreate(range: .allDay($0), snapshot: nil, inkIds: []) },
                                        onColumnDoubleTap: { day in
                                            guard kind != .day else { return }
                                            show(kind: .day, focus: day)
                                        },
                                        // 1.5 (§3.8): a bar's long-press menu 「開く」「複製」「削除」, as the paper's.
                                        barMenu: { eventDrag.bandMenu(for: $0) },
                                        menuTitle: { EventDragWords.current.menuText($0) },
                                        onBarMenu: { eventDrag.bandChose($1, eventId: $0) },
                                        heldLanes: writingHold.isHeld ? band.laneCount : nil
                                    )
                                    // 1.8 integration glue (r18-w-int2, §3.15): VoiceOver's activation of a bar stays the edit; its
                                    // named action 「この予定の中身」 opens the card.
                                    .reliefSpoken(open: { openEdit(eventId: $0) }, content: { reliefOpenBar($0) })
                                    // 1.8 (§3.14): the band in relief (nil: 1.7's band).
                                    .inRelief(reliefStyle(joined: paths.path != .onePage))
                                    // 1.8 (§3.11, role B): the band's own canvas over its columns and its bars (nil: the band as it is).
                                    .bandInk(bandInkHost)
                                }
                                // 1.3 (§3.1): the one page (1.2.3's canvas), the window of joined pages, or the desk alone.
                                pathCanvas(viewportWidth: columnWidth)
                            }
                            .frame(width: area.size.width, height: area.size.height, alignment: .top)
                            // M4C contract §5.1: the paper area under the band, the base of the overview.
                            .onAppear { updatePaperArea(area.size) }
                            .onChange(of: area.size) { updatePaperArea(area.size) }
                            .onChange(of: shownBand?.laneCount) { updatePaperArea(area.size) }
                            .onChange(of: bandInkRoom(area.size)) { updatePaperArea(area.size) } // 1.8: the writable row's height too
                        }
                    }
                    // 1.4.1 (§4.3): the paper column's height, for the edges the window allows.
                    .background(GeometryReader { paperColumn in
                        Color.clear
                            .onAppear { notePaperColumn(paperColumn.size.height) }
                            .onChange(of: paperColumn.size.height) { notePaperColumn(paperColumn.size.height) }
                    })
                    paletteSideSlot(.right)
                }
            }
            // 1.4.1 (§4.9, 0e-20): the bar peeking on the top or a side (laid over the paper, as the bottom's peek).
            .overlay(alignment: .top) { palettePeek(.top) }
            .overlay(alignment: .leading) { palettePeek(.left) }
            .overlay(alignment: .trailing) { palettePeek(.right) }
            // 1.4.1 (§4.7): where the slots under the header begin, for a drag's outlines.
            .background(GeometryReader { slots in
                Color.clear
                    .onAppear { notePaletteBodyTop(slots.frame(in: .global).minY) }
                    .onChange(of: slots.frame(in: .global).minY) { notePaletteBodyTop(slots.frame(in: .global).minY) }
            })
        }
        .frame(width: proxy.size.width, height: proxy.size.height)
        // 1.3: what the two paths watch (`pathObservers`).
        .background(pathObservers(proxy))
        // 1.5: what the finger on the events watches (`eventObservers`).
        .background(eventObservers())
        // 1.7: what the finger on the items watches, and the items' sheets (`itemObservers`).
        .background(itemObservers())
        // 1.8 (docs/R1_8_CONTRACT.md §3.4 止める時): what closes the card (`reliefObservers`).
        .background(reliefObservers())
        // 1.4.1: what the toolbar's edges watch (`paletteObservers`).
        .background(paletteObservers(proxy))
        // 1.9: a start hour chosen, and what lies above it (`startHourObservers`).
        .background(startHourObservers())
    }

    /// 設定 (the sheet `showSettings` presents).
    private var settingsSheet: some View {
        SettingsScreen(
            model: model,
            sync: sync,
            allowFinger: allowFingerBinding,
            onRequestAccess: { await model.requestAccess() },
            onSyncNow: { await manualSync(fromTap: false) },
            onImportWeb: importWeb,
            onEraseAllInk: eraseAllInk,
            onResolveAccountChange: resolveAccountChangeFromSettings,
            onDone: { showSettings = false },
            // The CI's `sync` screenshot scrolls to the 「同期」 section (M4 contract §6.6).
            scrollToSyncOnAppear: ScreenshotMode.current?.sheet == .sync,
            store: store,
            // 設定 › 購入 › 「購読する」: close the settings, then the paywall (M5 contract §4.2).
            onShowPaywall: {
                showSettings = false
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(Self.sheetGap))
                    showPaywall(reason: .settings)
                }
            },
            // M6 (M6_CONTRACT §3.3): 設定 › データ › 「手書きを書き出す」.
            onExport: openExport,
            // 1.1 (M7A_CONTRACT §7.3): the CI's `info` screenshot scrolls to 「情報」.
            scrollToInfoOnAppear: ScreenshotMode.current?.sheet == .info,
            // 1.2 (§10.7): nothing is stored in screenshot mode, so `.onChange` never fires there.
            onScreenshotWeekStart: { switchWeekStart(to: $0) },
            // 1.3 (§3.1, §3.14): the setting saves the path on the screen and opens the page on the other one.
            onPageSpanChange: pageSpanChanged,
            // 1.7 (docs/R1_7_CONTRACT.md §3.11, L287 1): 「写真と PDF」 at the head of 「データ」 and its export.
            media: mediaSettings,
            onExportMedia: openMediaExport,
            // 1.3 (§3.12; wave D's text decision 10): `--screenshot-settings-section page` scrolls to 「ページ」.
            scrollToPageOnAppear: ScreenshotMode.current?.settingsSection == .page
        )
        // 1.8 (§3.11, §3.14): 「以前の終日欄の手書きを戻す」, for the page behind the settings.
        .restoringBand(bandRestoreAsk)
    }

    /// Screenshot mode's state for the UI tests (§7.3): 1 × 1 pt, clear, read only by the accessibility
    /// tree (`.hidden()` and `.opacity(0)` would take it out of the tree), and it takes no touch.
    @ViewBuilder
    private var l10nState: some View {
        if ScreenshotMode.isActive {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityIdentifier("l10n.state")
                .accessibilityLabel("ui=\(L.language.rawValue);locale=\(L.locale.identifier);holidays=\(holidays.id);week=\(weekStart.rawValue)")
                .allowsHitTesting(false)
        }
    }

    // MARK: - Pieces

    /// The bar: in the bottom inset while expanded, laid over the paper while peeking (the same view,
    /// with 「しまう」 in both; §2.2). The eraser's note says where it returns to (§2.4).
    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.8, §5.6, 0e-19): the one `ToolbarView` of the screen for every slot and peek, upright
    /// (`.vertical`) on the left and the right; `.horizontal` is 1.4's bar.
    private func toolbar(axis: Axis) -> some View {
        ToolbarView(
            tool: toolBinding,
            allowFinger: allowFingerBinding,
            // M5 (M5_CONTRACT §3.1): greyed while read only; the guards are the insurance.
            // 1.5 (§3.11): ↶ also undoes the finger's last write on an event (`EventDragController.undo`).
            canUndo: (canUndo || eventMirror.undoable) && !readOnly,
            canRedo: canRedo && !readOnly,
            onUndo: undo,
            onRedo: redo,
            showsCollapseButton: true,
            onCollapse: { toolbarEvent(.collapseTapped) },
            paste: pasteMenuButton, // 1.7 (§3.12), 1.8: 「貼る」 right after 「予定」 in the row and the column
            eraserReturnsTo: Self.eraserReturnTarget(tool: tool, origin: eraserOrigin, setting: eraserAutoReturnOn, lastInk: lastInkTool),
            // 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, 0f-36): the colour panel, before `axis:` (the memberwise order).
            colorPanel: ColorPanelHook(openSlot: $colorPanelSlot),
            axis: axis,
            move: paletteMoveButton
        )
        // 1.7 (docs/R1_7_CONTRACT.md §3.1 row 15): ↶ also for the item's last write.
        .undoing(alsoItem: itemMirror.undoable)
        .undoing(line: undoLine.buttons, readOnly: readOnly) // 1.8 (S8): and for the band and the cards' margins
    }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.8): 「指でも書く」 as the toolbar and the settings switch it — the person's own choice
    /// (`PencilPhone.personSet`: the value with the mark "person"), which the app never changes afterwards.
    private var allowFingerBinding: Binding<Bool> {
        Binding(
            get: { allowFinger },
            set: { value in
                PencilPhone.personSet(value, defaults: .standard)
                pencilPhone.personSwitched()
            }
        )
    }

    /// ↶ of the bar and of the dock button.
    private func undo() {
        guard isAllowed(.undoRedo) else { blocked(.undoRedo); return }
        // 1.5 (§3.11): the finger's last write on an event, while no ink of the person's came after it (the selection goes
        // first); else the ink, as before.
        // 1.7 (§3.1 row 15): the item's last write likewise (one frame at a time, shared with the events'; the newer wins).
        if itemDrag.undo() { return }
        if eventDrag.undo() { return }
        if undoLine.takesUndo() { return } // 1.8 (§3.10, S8): the band or a card's margin when it was written on last
        undoTrigger += 1
    }

    /// ↷ of the bar.
    private func redo() {
        guard isAllowed(.undoRedo) else { blocked(.undoRedo); return }
        // 1.5 (§3.2, §3.6, §3.12): a button outside the paper puts back what floats and clears the selection, a menu and
        // 「ここに予定を作る」 first (↶ does it in `EventDragController.undo`).
        eventDrag.cancelForScreen()
        itemDrag.cancelForScreen() // 1.7: the item's selection and menu too
        if undoLine.takesRedo() { return } // 1.8 (§3.10, S8)
        redoTrigger += 1
    }

    /// One row of the table of §2.1 (`ToolbarLogic.step`): the next mode, `toolbar.collapsed` and the
    /// corner. Screenshot mode never writes the memories (its corner is `screenshotEdge`).
    private func toolbarEvent(_ event: ToolbarEvent) {
        let step = ToolbarLogic.step(toolbarMode, on: event)
        // 1.5 (§3.2, §3.6, §3.12): the toolbar is outside the paper: what floats goes back unwritten and the selection, a menu
        // and 「ここに予定を作る」 go first (nothing is written while none is shown).
        eventDrag.cancelForScreen()
        itemDrag.cancelForScreen() // 1.7: the item's selection and menu too
        if step.flipsEdge {
            let next = toolbarEdge.opposite
            if ScreenshotMode.isActive {
                screenshotEdge = next
            } else {
                toolbarEdgeRaw = next.rawValue
            }
        }
        if let stored = step.storeCollapsed, !ScreenshotMode.isActive {
            toolbarCollapsedStored = stored
        }
        if step.mode != toolbarMode {
            toolbarMode = step.mode
        }
    }

    /// The canvas: the pen or a writing finger touched the paper. A peeking bar folds back into the
    /// dock button (animated, 0.2 s); an expanded bar stays (§2.1). Nothing is written otherwise, so
    /// a pen-down does not update the screen.
    private func penDown() {
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.6, 0e-17): first, a running drag of the toolbar's grip is cancelled (nothing is
        // written while none runs, so a pen-down still does not update the screen).
        cancelPaletteDrag()
        // 1.2 (§10.3, 4 (3)): before the guard, which returns on nearly every touch. Nothing reads it in
        // the body, so this does not update the screen either.
        penTouchedThisLaunch = true
        // 1.2.1 (docs/R1_2_1.md §2.4): a touch on the new page stops the rating prompt's wait (a Pencil's
        // hover comes here too; it only stops the wait).
        reviewTask?.cancel()
        // 1.2.2 (docs/R1_2_2.md §3.1, §12.2): a stroke being written counts as fresh ink for the age range
        // sheet. Nothing reads it in the body either.
        ageRangePenDownAt = Date()
        // 1.5 (§3.5, §3.6): a stroke begins (while an event is selected only a Pencil writes): the selection, a menu and
        // 「ここに予定を作る」 go. Nothing is written when none is shown, so this does not update the screen either.
        eventDrag.penDown()
        itemDrag.penDown() // 1.7 (§3.2): the item's selection and menu too
        guard ToolbarLogic.modeAfterPenDown(toolbarMode) != toolbarMode else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            toolbarEvent(.penDown)
        }
    }

    /// The canvas: the eraser erased `erased` strokes and nothing touches the paper any more (§2.4 /
    /// §2.5, D2). 1.1 fix (docs/M7A.md ずれ 46): the report comes on the turn after the Pencil lifts, and
    /// the canvas's `fingerEraseReportDelay` after a finger (0.5 s on the week, month and year pages —
    /// after a single tap's undo of what its own touch erased, 0-22 — and 0.3 s on the day page). The
    /// toolbar's eraser goes back to the last pen or marker when the setting is on; a tool the person
    /// chose before the report stays (`toolAfterErase` is nil unless the tool is still the eraser).
    private func eraseEnded(_ erased: Int) {
        if let next = ToolbarLogic.toolAfterErase(origin: eraserOrigin, erased: erased, setting: eraserAutoReturnOn,
                                                  current: tool, lastInk: lastInkTool) {
            tool = next
        }
    }

    /// The canvas reached the stroke budget (§5.2, K-9). `.many`: the 15,000 notice once per page on
    /// this device (screenshot mode shows it without reading or writing the memory). `.full`: the
    /// refusal as an error toast, at most every 2 s.
    private func strokeBudgetReached(_ event: StrokeBudget.Event) {
        switch event {
        case .many:
            if !ScreenshotMode.isActive {
                let id = pageId
                guard !AppSettings.strokeBudgetNoticed(id) else { return }
                AppSettings.markStrokeBudgetNoticed(id)
            }
            showToast(Self.strokeBudgetManyToast, duration: Self.strokeBudgetNoticeDuration)
        case .full:
            let now = Date()
            if let last = lastBudgetFullAt, now.timeIntervalSince(last) < Self.blockedInputInterval { return }
            lastBudgetFullAt = now
            showToast(Self.strokeBudgetFullToast, isError: true)
        }
    }

    /// The canvas dropped a stroke below the last cell's limit, or a stroke reached its last step
    /// (§3.4): 「メモ欄はここまでです」 once while this page is open (`show` forgets it on a page change).
    private func growthCapReached() {
        guard onePage.noteGrowthCap(pageId: pageId) else { return }
        showToast(Self.growthCapToast)
    }

    /// The canvas (担当 I) with the lasso menu floating over it. The argument order follows
    /// M3B_CONTRACT.md §3.3 (the M3a arguments, then the M3b ones), M4B_CONTRACT.md §1.3
    /// (`initialScrollX` right after `initialScrollY`, then `onViewportChange`) and M4C_CONTRACT.md
    /// §1.3 (the six zoom / double-tap arguments after it). `viewportWidth` is the screen's width:
    /// the canvas has no horizontal padding, so it is the canvas's width too.
    private func canvas(viewportWidth: CGFloat) -> some View {
        // 1.0.1: an iPhone and a narrow window are small screens (the year's 44 pt date target whatever
        // 「指でも書く」 says); 1.1 (`DateTap`) also reads 「指でも書く」 and this month.
        let smallScreen = Self.usesMinTapTarget(isPhone: UIDevice.current.userInterfaceIdiom == .phone, width: viewportWidth)
        return InkCanvasView(
            layout: layout,
            paper: paper,
            tool: tool,
            allowFinger: allowFinger,
            page: pageBinding,
            initialScrollY: PageNavigation.initialScrollY(layout, now: now),
            initialScrollX: PageNavigation.initialScrollX(
                layout,
                now: now,
                visibleWidth: ZoomPolicy.visibleWidth(kind, viewportWidth: viewportWidth, zoom: estimatedZoom(viewportWidth: viewportWidth))
            ),
            onTap: { handleTap(at: $0, zoom: $1, smallScreen: smallScreen) },
            onInkBoundsChanged: inkBoundsChanged,
            undoTrigger: undoTrigger,
            redoTrigger: redoTrigger,
            onPencilToggle: togglePencilTool,
            onHistoryChanged: historyChanged,
            onSelectionChange: selectionChanged,
            onEventRect: eventRectFinished,
            onEventPreview: eventPreview,
            command: command,
            commandTrigger: commandTrigger,
            initialSelectionIds: initialSelectionIds,
            onViewportChange: { viewport = $0 },
            // M4c (M4C contract §1.3 / §5.1): the ratio the page opens at, the screenshot offset, the
            // double tap (not on the day page), the ratio of a finished pinch, the pinch in progress.
            initialZoomRatio: currentRatio,
            initialPaperOffset: ScreenshotMode.current?.offset,
            // 1.1.1: 「今日」 brings today's cell on screen.
            revealRect: revealRect,
            revealTrigger: revealTrigger,
            doubleTapEnabled: kind != .day || tapWaitsForAStroke,
            onDoubleTap: handleDoubleTap,
            onZoomRatioChange: { ratio in
                guard !ScreenshotMode.isActive else { return }
                AppSettings.setZoomRatio(ratio, for: kind)
            },
            onZoomingChange: { zooming in
                frozenLaneZoom = zooming ? shownViewport(width: viewportWidth).zoom : nil
                if zooming { pinchBegan() }
            },
            // M5 (M5_CONTRACT §3.1): no ink while read only; a Pencil touch asks for the paywall.
            readOnly: readOnly,
            onBlockedInput: blockedInput,
            // 1.0.1: a tap that opens the day page removes the dot 「指でも書く」 drew for it (1.1: with
            // the same rule as `handleTap`, so a gutter number removes its dot too).
            tapLeavesPage: {
                Self.leavesPage(Self.tapTarget(layout: layout, point: $0, zoom: $1, smallScreen: smallScreen,
                                               allowFinger: allowFinger, currentMonth: currentMonth))
            },
            // 1.1 (M7A_CONTRACT §2.7 / §3.4 / §5.2): pen-down folds a peeking bar, the eraser's end
            // returns to the pen, the budget and the memo limit become toasts, and the dock keeps
            // 60 pt free at the bottom of the paper (also while peeking, so the insets do not move).
            onPenDown: penDown,
            onEraseEnded: eraseEnded,
            onStrokeBudget: strokeBudgetReached,
            onGrowthCapReached: growthCapReached,
            bottomClearance: ToolbarLogic.paperBottomClearance(toolbarMode),
            // 1.4.1 (§3.6, 0e-7): 等倍.
            zoomResetTrigger: zoomResetTrigger,
            // 1.4.1 (§16.3.4): a week or a day kept at 等倍 opens at its fit, and what the canvas says after a zoom ended
            // (等倍 or a real pinch) is kept for the kind (never in screenshot mode). The last arguments. 1.4.3: a month
            // too (`currentFit`, `ZoomReset.followsFit`).
            initialFit: currentFit,
            onZoomFitChange: { fit in
                guard !ScreenshotMode.isActive else { return }
                AppSettings.setZoomFit(fit, for: kind)
            }
        )
        // 1.9: the chosen start hour at the top edge of a week or a day (「自動」: the canvas as it is).
        .openingAt(MUT("S1") || (mutMoved && MUT("S3")) ? nil : startHourOpening(layout, focusPageId: pageId, zoom: estimatedZoom(viewportWidth: viewportWidth), width: viewportWidth))
        // 1.5 (§2.1, R4-1): the canvas's event arguments (`withEvents`): the press on the event a tap answers (the screen's
        // layout, docs/R1_5.md S0''), the press's mode, the gestures to the controller, its selection and hold, VoiceOver.
        .withEvents(
            eventAt: { point, zoom in
                EventDragController.eventHit(target: Self.tapTarget(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen,
                                                                    allowFinger: allowFinger, currentMonth: currentMonth),
                                             layout: layout, point: point)
            },
            eventPressMode: eventPressMode,
            onEventGesture: { eventDrag.handle($0) },
            eventSelection: eventMirror.selectionRect,
            holdForEvent: eventMirror.holdForEvent,
            eventSpoken: eventSpoken(layout: layout, events: ["": model.events]),
            makeEventElements: makeEventElements
        )
        // 1.8 (docs/R1_8_CONTRACT.md §2.1, §5.2 rows 21 and 22): the relief (the cards, the slabs, hold then up) between the two.
        .withRelief(reliefCanvas(smallScreen: smallScreen, joined: false))
        // 1.7 (docs/R1_7_CONTRACT.md §3.2 R1–R5): the items on the canvas (`itemCanvas`: after the events, never before them).
        .withItems(itemCanvas)
        .id(canvasIdentity)
        .overlay(alignment: .topLeading) {
            GeometryReader { proxy in
                selectionMenu(in: CGRect(origin: .zero, size: proxy.size))
            }
        }
        // 1.7 (§3.1 rows 12–14): the item's handles, ring and menu, under the events' overlay.
        .overlay(alignment: .topLeading) { PaperItemOverlayHook(controller: itemDrag) }
        // 1.5 (§3.4–§3.6, §3.9): the floating box, the menu, the handles, 「ここに予定を作る」 and the questions over the paper.
        .overlay(alignment: .topLeading) { eventOverlay }
    }

    /// 「予定にする／削除／選択解除」 above the selection frame (below it when there is no room; M3b
    /// contract §4.2), hidden while a sheet is up. `bounds` is the canvas's own frame.
    @ViewBuilder
    private func selectionMenu(in bounds: CGRect) -> some View {
        if let selection = selection, editor == nil, !showSettings, tool == .lasso, !readOnly {
            let origin = SelectionMenuView.placement(
                anchor: selection.viewRect,
                size: menuSize,
                bounds: bounds.insetBy(dx: SelectionMenuView.margin, dy: SelectionMenuView.margin)
            )
            SelectionMenuView(
                onConvert: convertSelection,
                onDelete: { send(.deleteSelection) },
                onDeselect: { send(.clearSelection) }
            )
            .fixedSize()
            .background(
                GeometryReader { measured in
                    Color.clear
                        .onAppear { menuSize = measured.size }
                        .onChange(of: measured.size) { menuSize = measured.size }
                }
            )
            .offset(x: origin.x, y: origin.y)
        }
    }

    private func editorSheet(_ request: EventEditorRequest) -> some View {
        EventEditorSheet(
            mode: request.mode,
            draft: request.draft,
            calendars: request.calendars,
            snapshot: request.snapshot,
            showEraseOption: !request.inkIds.isEmpty,
            eraseDefault: eraseDefault,
            onSubmit: { result in try await handleSubmit(request, result) },
            onCancel: { EventFetchLog.sheetClosed(request.mode); editor = nil },
            // M5 (M5_CONTRACT §3.3, M5-31): the read-only sheet names the subscription as the cause and
            // offers it; an explicit tap, so the paywall opens every time (not through `blocked`).
            // 1.9: only to whom a subscription is what is missing (`ReadOnlyReader`).
            readOnlyNote: readOnlyReader?.eventNote,
            onSubscribe: readOnlyReader?.offersPurchase == true ? {
                editor = nil
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(Self.sheetGap))
                    showPaywall(reason: .blocked(.editEvent))
                }
            } : nil,
            // 1.4 (docs/M7D_CONTRACT.md §2.1, §4.4): the window's size (`.zero` before it is measured: 1.3's sheet).
            windowSize: windowSize
        )
    }

    /// The import sheet is presented while `importPhase` is set; swiping it away (possible only when
    /// done or failed) counts as 「閉じる」.
    private var importSheetBinding: Binding<Bool> {
        Binding(
            get: { importPhase != nil },
            set: { if !$0 { closeImportSheet() } }
        )
    }

    /// The export sheet is presented while `exportPhase` is set; swiping it away (possible only when
    /// choosing, done or failed) counts as 「閉じる」 (M6_CONTRACT §3.3).
    private var exportSheetBinding: Binding<Bool> {
        Binding(
            get: { exportPhase != nil },
            set: { if !$0 { closeExportSheet() } }
        )
    }

    /// A one-line notice while the calendar cannot be read (DESIGN §4.1).
    @ViewBuilder
    private var accessNotice: some View {
        switch model.status {
        case .fullAccess:
            EmptyView()
        case .notDetermined:
            noticeRow(L.text("notice.calendar.notDetermined"), buttonTitle: L.text("notice.calendar.notDetermined.allow")) {
                showOnboarding = true
            }
        case .denied, .writeOnly:
            noticeRow(L.text("notice.calendar.denied"), buttonTitle: L.text("notice.calendar.denied.openSettings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        case .restricted:
            noticeRow(L.text("notice.calendar.restricted"), buttonTitle: nil, action: {})
        }
    }

    private func noticeRow(_ text: String, buttonTitle: String?, lines: Int = 2, action: @escaping () -> Void) -> some View {
        NoticeRow(text: text, buttonTitle: buttonTitle, lines: lines, action: action)
    }

    /// The canvas writes every ink change here; writes for another page (a canvas being torn down)
    /// are ignored so they can never land in the wrong page. 1.3 (docs/M7C_CONTRACT.md §2.1, §6.6): the binding
    /// keeps the identity of the canvas it is made for, and a write is taken only while that is the current
    /// identity (`OnePageSession.canvasWrote`): a canvas made before a rebuild (H1–H3) that hands a
    /// `publishPage` on to the next turn writes nothing.
    /// 1.3 (wave C, C3-M3): the gate itself is `ScreenPaths.pageBinding` (the same lines), so the tests run it; the base
    /// of now is read when a write comes in, as before (`canvasBase` in the setter).
    private var pageBinding: Binding<InkPage> {
        let pair = paths.pageBinding(base: canvasBase, currentBase: { canvasBase }) {
            // 1.2.1 (docs/R1_2_1.md §2.4): only the canvas's own operations come here (writing, erasing,
            // ↶ ↷, the lasso's move and delete), not iCloud's strokes (`applyRemote`), the band's move or
            // an import, so this is the person's own ink.
            inkChangedThisVisit = true
            lastInkChangeAt = Date()
            noteReviewInk()
            // 1.5 (§3.11): ↶ undoes the ink once it came after the finger's write on an event.
            eventDrag.noteOwnInk()
            itemDrag.noteOwnInk() // 1.7 (§3.1 row 15): and after an item's (RI-26)
            undoLine.paperInk() // 1.8 (S8): the paper is the newest of the line
        }
        return Binding(get: pair.get, set: pair.set)
    }

    // MARK: - Lifecycle

    private func appear() {
        guard !appeared else { return }
        appeared = true
        // 1.4.5 (§3.1, 0j-27): a launch already `.active` (`.onChange` does not report the first value) was in the foreground.
        if scenePhase == .active { leaveSender.cameBack() }
        // 1.2.1 (docs/R1_2_1.md §2.4): the rating prompt's first day of use, written once.
        noteReviewUse()
        // M5 (M5_CONTRACT §2.4 / §4.2): the cached access state first, then the store's own refresh.
        store.start()
        // 1.4 (docs/M7D_CONTRACT.md §2.1, §4.8, C2): 1.3's default at the first launch (`allowFingerDrawingChosen`'s moment
        // and values unchanged; Pencil only on iPad by default, DESIGN §2.1, §2.11), with this device's mark beside it; then
        // who wrote today's value goes to the Pencil's and the hinge's decision.
        let launch = PencilPhone.launchDefault(.standard, isPad: pencilPhone.isPad, device: PencilPhone.deviceMark())
        pencilPhone.appeared(allowFinger: launch.allowFinger, origin: launch.origin)
        // CI screenshot mode never shows the onboarding (and so never asks for calendar access).
        if !onboardingDone, !ScreenshotMode.isActive {
            if model.status == .notDetermined {
                showOnboarding = true
            } else {
                onboardingDone = true
                scheduleFirstLaunchPaywall()
            }
        } else {
            // 0.5.2 からの更新・再インストール・新しい端末 (M5 contract §4.2); nothing in screenshot mode.
            scheduleFirstLaunchPaywall()
        }
        // 1.3 (docs/M7C_CONTRACT.md D3 の 7): the page's save reports its failure here.
        onePage.onSaveFailed = { saveError = $0 }
        // 1.3 (wave C §7.3): the window's hooks — its save failure (once), the person's own ink (D20), stage 2's notice
        // (N-8), a closing window's update of the one page, and the events of each page.
        paths.onSaveFailed = { saveError = $0 }
        paths.onOwnInk = { at in
            inkChangedThisVisit = true
            lastInkChangeAt = at
            noteReviewInk()
            // 1.5 (§3.11): as the one page's binding.
            eventDrag.noteOwnInk()
            itemDrag.noteOwnInk() // 1.7: as the one page's binding
        }
        bandInkAppear() // 1.8 (§3.11, S8; role B): the band's canvas, its notes and the line of ↶ ↷
        paths.onStageTwo = { _ in
            showToast(SpanGuide.stageTwoNotice, duration: Self.strokeBudgetNoticeDuration, lineLimit: SpanGuide.stageTwoNoticeLines)
        }
        paths.onShownPageChanged = { relayout() }
        // 1.7 (docs/R1_7_CONTRACT.md §3.5): a window whose `onChange` SwiftUI left out (the third of one frame) is fed all the same.
        paths.onWindowUnfed = {
            feedEventLayout()
            feedItems()
        }
        // Review J5: the one page back from the window (or the desk) is a new canvas even on the same page id.
        paths.onOnePageAnew = { viewport = .zero }
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.6, 0e-17): the Pencil on the window cancels a running drag of the toolbar's grip.
        palmWatch.onPencilDown = { cancelPaletteDrag() }
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §3.6, 0f-11): a touch outside the open colour panel closes it.
        colorPanelWatch.onOutsideTouch = { closeColorPanel() }
        // 1.4 (§2.1, §4.7): a window decided anew (a fold, an unfold, a turn) caps the overview by the window of now, read
        // from UIKit's window of the scene; an iPad keeps 1.3's (its plan has no cap either way).
        let padCaps = pencilPhone.isPad
        paths.overviewCapNow = { padCaps || WindowClass.capsOverview(windowSize: Self.sceneWindowSize) }
        let events = model
        paths.eventSource = { events.events(from: $0, to: $1) }
        // 1.4.3 (docs/R1_4_3_CONTRACT.md §5.5, 0g-24): a window of years reads the all-day events alone, as the one-page year.
        paths.yearEventSource = { events.events(from: $0, to: $1, allDayOnly: true) }
        // 1.5.1 (docs/R1_5_1_CONTRACT.md §3.3): the calendars' pacer (its launch's ask) and log get the model, once here (a
        // screen made anew hands its own).
        EventFetchPacer.shared.attach(model)
        EventFetchLog.shared.attach(model)
        // M4 contract §5.3: pages the engine changed from iCloud reach the shown page here.
        sync.onRemoteUpdate = { applyRemote($0) }
        // 1.3 (docs/M7C_CONTRACT.md §6.6 H1, §7): a record another device's 「全て消す」 deleted.
        sync.onRemoteDelete = { remoteDeleted($0) }
        // 1.7 (docs/R1_7_CONTRACT.md §3.6, §3.7, L287 6): the paper's pictures from the media store, the pages that come or go
        // told to `MediaSync` (`mediaAppear`), and its first round with the launch's full scan.
        mediaAppear()
        reliefAppear() // 1.8 integration glue (§3.12): the day index and the open card margins hear the pages
        Task { await MediaSync.shared.syncNow(.launch) }
        startHourAppear() // 1.9: before the first page opens
        // 1.2.3 (docs/R1_2_3.md §3; M4_CONTRACT §5.3): `.onChange(of: scenePhase)` does not report the first
        // value, so a launch that is already `.active` here tells the engine it is in the foreground now.
        if scenePhase == .active {
            sync.applicationDidBecomeActive()
        }
        // 1.2 (§10.3): a changed region never changes the week start silently.
        if !ScreenshotMode.isActive, let changed = WeekStartChoice.regionChange(automatic: WeekStartChoice.launchAutomatic) {
            weekStartNotices.add(.regionChanged(changed))
        }
        // 1.4 (§4.3): the first page opens once its kind is decided (else `noteWindowSize` opens it).
        if opening.decided != nil {
            show(kind: kind, focus: focus)
        }
        // 1.2 (§10.3, 4 (1)): the engine started in the AppDelegate; a first pull that already finished
        // is not seen by `.onChange`. (The same as `.accountMismatch` below.)
        checkWeekStartAfterPull()
        showNextWeekStartNotice()
        // The engine may already be waiting for the account answer (its first round ran before this
        // screen appeared); `onChange` only sees changes from now on.
        if sync.snapshot.status == .accountMismatch {
            presentAccountChange()
        }
        if let sheet = ScreenshotMode.current?.sheet {
            // M3b contract §5: open the requested sheet once the canvas is on screen.
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.5))
                showScreenshotSheet(sheet)
            }
        }
        // M5 contract §7.5: the read-only photo shows the badge and the toast together (20 s, M5-24).
        if ScreenshotMode.current?.readOnly == true {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.5))
                showToast(Self.readOnlyToast, duration: Self.screenshotReadOnlyToastDuration)
            }
        }
        // M4B contract §6.4: the window scene may not exist yet here; `.active` tries again.
        requestLandscapeOnce()
        // 1.4.1's second rework (§17.2, §17.4): the photo of the 「動かす」 button's choice of edges (`--screenshot-palette-menu`)
        // opens it once the button is there (the window's edges are measured after the first layout).
        if ScreenshotMode.current?.paletteMenu == true {
            Task { @MainActor in
                for _ in 0..<20 {
                    try? await Task.sleep(for: .seconds(0.5))
                    if paletteHasMoveButton {
                        try? await Task.sleep(for: .seconds(0.5))
                        if paletteHasMoveButton { paletteMenuShown = true }
                        return
                    }
                }
            }
        }
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §3.11, 0f-18): the photos of the colour panel (`--screenshot-color-panel`) open the lit
        // dot's panel once the bar is laid out, with the pen as the tool (the same shape as the menu's above).
        if let shot = ScreenshotMode.current, shot.colorPanel {
            Task { @MainActor in
                // The bar on the edge asked for (`--screenshot-palette`, once the window's edges are measured; at most 10 s).
                for step in 0..<20 {
                    try? await Task.sleep(for: .seconds(0.5))
                    let placed = paletteEdge == (shot.palette ?? .bottom) || step >= 10
                    if paperArea != .zero, ToolbarLogic.kind(of: tool) == .pen, placed {
                        try? await Task.sleep(for: .seconds(1))
                        if ToolbarLogic.kind(of: tool) == .pen { openColorPanelForPhoto() }
                        return
                    }
                }
            }
        }
        // 1.1 (§2.2): the toolbar's log lines once the window and the first layout are there.
        if ScreenshotMode.isActive {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1))
                logToolbarArea(paperArea)
            }
        }
        // 1.1.1: the photos of the pinch hint (20 s, like the read-only photo); nothing else in screenshot mode.
        if ScreenshotMode.current?.pinchHint == true {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.5))
                showToast(Self.pinchHintToast, duration: Self.screenshotReadOnlyToastDuration)
            }
        }
        // 1.3 (§3.12, §3.15): the photo of stage 2's notice (N-8, `--screenshot-span-guide stage-two`; 20 s like the others).
        if ScreenPaths.photoGuide(ScreenshotMode.current, kind: kind, allowFinger: allowFinger) == .stageTwoNotice {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(0.5))
                showToast(SpanGuide.stageTwoNotice, duration: Self.screenshotReadOnlyToastDuration, lineLimit: SpanGuide.stageTwoNoticeLines)
            }
        }
        schedulePinchHint()
        // 1.2.2 (docs/R1_2_2.md §3.1): the age range, at the first calm moment of this launch.
        askAgeRangeIfDue()
    }

    private func scenePhaseChanged() {
        switch scenePhase {
        case .background, .inactive:
            if scenePhase == .background { flipCard.tapEnds() } // 1.9: the dot of a tap that has just opened a card too
            // 1.7: the dot of a tap on an item that still waits for its ink goes before the save below.
            if scenePhase == .background { itemDrag.dropInkTap() }
            // 1.3 (§2 #1): every page of the path on the screen is saved first, then (to the background) the engine
            // hears of it (`ScreenPaths.sceneLeft`, 1.2.3's order).
            paths.sceneLeft(background: scenePhase == .background) {
                // 1.2.1 (docs/R1_2_1.md §2.4): no rating prompt for an app that is going away.
                reviewTask?.cancel()
                // 1.1 (§2.1): a peeking bar folds when the app goes to the background.
                if scenePhase == .background {
                    toolbarEvent(.wentToBackground)
                }
            }
            // 1.5 (§3.9, §3.11): to the background, the finger's undo frame goes and its question is a cancel.
            if scenePhase == .background {
                eventDrag.appWentToBackground()
                itemDrag.appWentToBackground() // 1.7: the item's frame goes too
            }
            // 1.2.3 (docs/R1_2_3.md §3, G3): the next round trips confirm the iCloud account first (`sceneLeft` calls
            // `sync.applicationDidEnterBackground()` after the save).
            // 1.4.5 (§3.1, 0j-4, 0j-27): then the send, at once, with iOS's background time (on the first move away from
            // `.active` only: the sender keeps that mark).
            leaveSender.sceneLeft(background: scenePhase == .background)
        case .active:
            // 1.2.1 (docs/R1_2_1.md §2.3): the rating prompt waits `ReviewPrompt.activeAtLeast` after a return.
            activeSince = Date()
            // 1.2 (§10.3, 4 (3)): a comparison that waited for the pen: a boundary, so it is decided now.
            if pendingAdoption {
                saveNow()
                if let adopted = runWeekStartCheck(atBoundary: true) { switchWeekStart(to: adopted) }
            }
            model.refreshStatus()
            if appeared {
                EventFetchLog.shared.expectLoad(.active) // 1.5.1 (§3.5): the return's reload is named `active`
                model.reload()
                relayout()
                // 1.3 (§2 #3, C3-M2): the window's paper with the same now (its events follow the model's revision).
                paths.contextChanged(now: now)
                // 1.3 (C3-m11): a joined page that waited for the window scene opens now.
                if paths.waitingForScene { show(kind: kind, focus: focus) }
                // 1.1.1: a wait that found the app away left the hint for this return.
                schedulePinchHint()
            }
            // 1.4.5 (§3.1): the leaving send's time goes back, and it is marked as in the foreground.
            leaveSender.cameBack()
            // M4 contract §5.3: one sync round on every return to the foreground (catches up what a
            // silent push did not deliver).
            sync.applicationDidBecomeActive()
            // M5 contract §1.4 / M5-9: the subscription is checked on every return to the foreground
            // (an expiry, a cancellation or a renewal shows up here, never from a timer).
            Task { await store.refresh() }
            requestLandscapeOnce()
            // 1.7 (docs/R1_7_CONTRACT.md §3.7): every return to the foreground releases the photos' and PDFs' waits and sends.
            Task { await MediaSync.shared.syncNow(.foreground) }
            // 1.2.2 (docs/R1_2_2.md §3.4): Apple's call never returned but its sheet is gone: stop waiting for
            // it (the task stays parked; `askedThisLaunch` is true, so this launch never asks again).
            if ageRangeAsking, AgeRangeAsker.sheetIsGone { ageRangeAsking = false }
            askAgeRangeIfDue()
        @unknown default:
            break
        }
    }

    /// `--screenshot-landscape` (M4B contract §6.4): asks the window scene for landscape once. An
    /// iPhone follows; iPadOS ignores it for a multitasking app, and the failure is only printed
    /// (it lands in the CI's app log as 「screenshot-landscape failed」). Nothing happens until a
    /// `UIWindowScene` is connected (the root view's first `onAppear` can be too early), so the
    /// request counts as made only when it was actually sent.
    private func requestLandscapeOnce() {
        guard ScreenshotMode.current?.landscape == true, !landscapeRequested else { return }
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        landscapeRequested = true
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight)) { error in
            print("screenshot-landscape failed: \(error)")
        }
    }

    /// Moves the now line every 30 s while the page shows today (week / day) and follows the clock
    /// past midnight on every page (the 「今日」 mark moves). Nothing to do in screenshot mode.
    private func nowTicker() async {
        guard !ScreenshotMode.isActive else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Self.nowTickSeconds))
            if Task.isCancelled { return }
            tickNow()
        }
    }

    private func tickNow() {
        let fresh = Date()
        let dayChanged = DayKey(fresh) != DayKey(now)
        // 1.3 (C3-m5): on the joined path any page of the window may hold the now line.
        if paths.path == .joined {
            if paths.nowTicked(fresh, dayChanged: dayChanged) { now = fresh }
            return
        }
        let showsNowLine = layout.nowLine != nil
        guard dayChanged || showsNowLine else { return }
        now = fresh
        relayout()
    }

    // MARK: - Navigation

    /// Saves the current page, then switches to `(newKind, newFocus)` (its ink, its events, its layout).
    private func show(kind newKind: PageKind, focus newFocus: DayKey) {
        // 1.5 (§3.2, §3.11, §3.12): what floats is put back and the selection goes; the event's undo frame goes with another
        // kind or another page of the one page (on the joined path, when its day leaves the window).
        eventDrag.pageWillOpen(dropsUndo: newKind != kind
            || (paths.path != .joined && PageNavigation.pageId(newKind, focus: newFocus, weekStart: weekStart) != pageId))
        // 1.7 (§3.1 row 15): the item's selection, menu and frame by the same rule.
        itemDrag.pageWillOpen(dropsUndo: newKind != kind
            || (paths.path != .joined && PageNavigation.pageId(newKind, focus: newFocus, weekStart: weekStart) != pageId))
        // 1.2.1 (docs/R1_2_1.md §2.4): every page opened is a new visit; a waiting rating prompt is dropped
        // (`move(by:)` schedules again after this).
        reviewTask?.cancel()
        reviewTask = nil
        inkChangedThisVisit = false
        lastInkChangeAt = nil
        // 1.1.1: only 「今日」 brings a cell on screen (`goToday`); the other ways open at the top.
        revealRect = nil
        saveNow()
        // 1.2 (§10.3, 4 (3)): a comparison that waited for the pen, right after the save and before the new
        // page's id is made. The state is set here, so the `.onChange` that follows finds nothing to do.
        if pendingAdoption, let adopted = runWeekStartCheck(atBoundary: true) {
            weekStart = adopted
            WeekStartChoice.current = adopted
            viewport = .zero
            onePage.forgetGrowthCap()
        }
        let id = PageNavigation.pageId(newKind, focus: newFocus, weekStart: weekStart)
        if id != pageId {
            // A new canvas reports its own viewport next turn; until then the page starts from
            // `PaperViewport.initial`, not from the previous page's offset and zoom.
            viewport = .zero
            // 1.1 (§3.4): 「メモ欄はここまでです」 may show again on the next opened page.
            onePage.forgetGrowthCap()
        }
        frozenLaneZoom = nil
        kind = newKind
        focus = newFocus
        selection = nil
        remember()
        // 1.3 (§3.1, §2 #4): the one place that decides the path (`ScreenPaths.joins`). The one page is 1.2.3's lines
        // (screenshot mode's demo page, else `sync.load`, `pageOpened`, `OnePageSession.open`, all in `ScreenPaths.open`);
        // a week or a day with the setting on opens a window (the one before is kept until its canvas handed over); 1.4.3:
        // a month and a year too (`SpanKinds.joined`).
        let opened = paths.open(opening(kind: newKind, focus: newFocus))
        if !ScreenshotMode.isActive { now = Date() }
        model.load(kind: newKind, focus: newFocus, weekStart: weekStart)
        // 1.3 (C3-m8): the window read its events as it opened.
        paths.eventsRead(revision: model.revision)
        relayout()
        noticeHiddenInk()
        joinedOpened(opened)
    }

    /// 1.3 (review J6): the screen of the window's scene (`screen.bounds`, as the canvas reads it when it decides its window
    /// anew), the active scene's first; nil before a scene is connected.
    private var sceneScreenSize: CGSize? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return (scenes.first { $0.activationState == .foregroundActive } ?? scenes.first)?.screen.bounds.size
    }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.7): the size of UIKit's window of the scene (the active scene's key window, else its
    /// first) — new when the canvas decides its window anew after a fold or an unfold, whatever the order of SwiftUI's
    /// `windowSize`; nil before a window exists (then the cap stays, 1.3's).
    static var sceneWindowSize: CGSize? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let windows = (scenes.first { $0.activationState == .foregroundActive } ?? scenes.first)?.windows else { return nil }
        return (windows.first(where: \.isKeyWindow) ?? windows.first)?.bounds.size
    }

    /// 1.3 (§3.1, C3-m11): what a page opens with — on the joined path the device (nil until the window is laid out), the
    /// paper area and the paper's context.
    private func opening(kind: PageKind, focus: DayKey) -> ScreenPaths.Opening {
        ScreenPaths.Opening(
            kind: kind,
            focus: focus,
            weekStart: weekStart,
            device: ScreenPaths.device(isPad: UIDevice.current.userInterfaceIdiom == .pad, windowSize: windowSize, screen: sceneScreenSize),
            paperArea: paperArea.height > 0 ? paperArea : nil,
            context: SpanSession.PaperContext(now: ScreenshotMode.current?.today ?? Date(), holidays: HolidayChoice.current,
                                              words: LayoutWords.of(L.language), calendar: DayKey.deviceCalendar)
        )
    }

    /// ◀ ▶. 1.2.1 (docs/R1_2_1.md §2.4): the page left was written on (read before `show` starts a new
    /// visit), so the rating prompt may follow a pause on the new page.
    private func move(by delta: Int) {
        // 1.5 (§3.2, §3.12): a button outside the paper puts back what floats and clears the selection first.
        eventDrag.cancelForScreen()
        itemDrag.leaveForScreen() // 1.7: the item's selection and menu too
        // 1.3 (§2 #5): the window slides one page on the same canvas (under the pen the canvas waits); the rating
        // prompt's visit ends at the stop (`spanStopped`).
        if case .slide(let pages)? = paths.move(by: delta) {
            slidePages = pages
            slideTrigger += 1
            return
        }
        let wroteHere = inkChangedThisVisit
        let lastInk = lastInkChangeAt
        mutMoved = true
        show(kind: kind, focus: PageNavigation.move(kind, focus: focus, by: delta))
        scheduleReviewRequest(leftPageWithInk: wroteHere, lastInkChangeAt: lastInk)
    }

    /// 「今日」. 1.1.1: on the month and year pages today's cell comes on screen too, since a page that
    /// holds a lot is longer than the screen (`show` loads and lays out at once, so `layout` is the
    /// page it opened; the now is `show`'s, 「今日」 in screenshot mode). Those are the one page's lines at the end; the
    /// joined path is `ScreenPaths.today`'s (1.4.3: the month's window and the year's too).
    private func goToday() {
        // 1.5 (§3.2, §3.12): as ◀ ▶.
        eventDrag.cancelForScreen()
        itemDrag.leaveForScreen() // 1.7: the item's selection and menu too
        let today = DayKey(ScreenshotMode.current?.today ?? Date())
        // 1.3 (§2 #6, wave C §4.1), the week and the day: far, a new window; near at the overview, a slide; today's page
        // already the focus at the overview, nothing (1.2.3); zoomed in, today brought on screen (band lu). 1.4.1 (§16.3.4):
        // before a report, a kind kept at 等倍 counts as zoomed in where its fit is above the opening zoom (`currentFit`).
        // 1.4.3 (§3.7; reviews UX-1, UX-2 (a), UX-3), a window of months: zoomed in only past the fit (today's cell); at the
        // overview and at 等倍 another month is a slide and today's month already the focus the y-only request, never
        // nothing; far away the new window brings today's cell (`reopenedToday`); and the focus becomes today — at the
        // paper's stop on today's month (`ScreenPaths.carriedFocus`), or at once on today's month (`focusOnToday`). D1y: a
        // window of years likewise (the capped year of an iPhone in landscape: today's year already the focus moves y to two
        // rows above today's only when today's cell is off the screen); the lines here are the same.
        if let action = paths.today(today, now: ScreenshotMode.current?.today ?? Date(), viewport: paths.heading?.viewport,
                                    area: paperArea, ratio: currentRatio, fit: currentFit) {
            switch action {
            case .reopen(let day):
                show(kind: kind, focus: day)
                // 1.4.3 (review UX-2 (a), §3.7): a window of months (D1y: or of years) opened at today brings today's cell on
                // screen at its first layout, as 1.1.1's one page below (the week and the day: nil, 1.3's). The rect is made
                // from the area, the ratio and the fit `paths.today` above was given (ScreenPaths keeps them with its
                // `.reopen`), so the fit is passed once; ScreenPathsMonthYearTests.testTheScreenWiresTodaysFocus pins this wire.
                if let rect = paths.reopenedToday(now: ScreenshotMode.current?.today ?? Date()) {
                    revealRect = rect
                    revealTrigger += 1
                }
            case .slide(let pages):
                slidePages = pages
                slideTrigger += 1
            case .reveal(let rect):
                revealRect = rect
                revealTrigger += 1
                focusOnToday(today)
            case .stay:
                focusOnToday(today)
            }
            return
        }
        // 1.9: with a start hour the canvas always carries that hour's rect, and the bump below would take the page there at every
        // 「今日」: today's page already on the screen gets a rect of its own, and a page opened here says who opened it.
        let shownBefore = pageId
        show(kind: kind, focus: today)
        let opened = pageId != shownBefore
        if opened { paths.noteOpenedByToday() }
        revealRect = PageNavigation.todayRect(layout, now: now) ?? (opened || MUT("S5") ? nil : startHourTodayRect())
        revealTrigger += 1
    }

    /// 1.4.3 (review UX-3): 「今日」 on a window of months (D1y: or of years) whose focus page already holds today
    /// (`ScreenPaths.todayFocus`): nothing slides and no stop comes, so the focus is today here and is remembered (`remember`,
    /// not in screenshot mode),
    /// as 1.4.2's one page opened at today (`show(kind: kind, focus: today)` above) — 週 or 日 then opens today's week or
    /// day. Another month of the window gets today at the paper's stop there (`ScreenPaths.carriedFocus`); far away the new
    /// window opens at today (`.reopen`); the week and the day keep their focus (nil).
    private func focusOnToday(_ today: DayKey) {
        guard let day = paths.todayFocus(today) else { return }
        if day != focus { focus = day }
        remember()
    }

    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §3.6, §16.3, 0e-7): 等倍. The canvas decides what it does (§16.3.2: a week or a day to
    /// one page's width across — 1.4.3 (docs/R1_4_3_CONTRACT.md §6.1, 0g-26): a month and a year too, following fit as the
    /// week does (`ZoomReset.followsFit`, the canvas's `ZoomReset.target`); nothing where it already is, under the pen or
    /// during a pinch); the screen writes nothing itself here (what the canvas
    /// then reports is kept by its closures, `onZoomRatioChange` and `onZoomFitChange`). 「今日」 (`goToday`) never changes
    /// the zoom.
    private func resetZoom() {
        // 1.5 (§3.2, §3.12): as ◀ ▶.
        eventDrag.cancelForScreen()
        itemDrag.leaveForScreen() // 1.7: the item's selection and menu too
        zoomResetTrigger += 1
    }

    /// Remembers the last shown page for the next launch (not in screenshot mode).
    private func remember() {
        guard !ScreenshotMode.isActive else { return }
        let defaults = UserDefaults.standard
        defaults.set(kind.rawValue, forKey: AppSettings.lastKindKey)
        defaults.set(focus.description, forKey: AppSettings.lastFocusKey)
    }

    // MARK: - Layout

    /// One page's paper from one calendar and one week start (§5.6): the layout's input and the month's
    /// `holidayNames` use the same `holidays` and the same grid, so old and new names cannot mix.
    /// 1.4.4 (docs/R1_4_4_CONTRACT.md §3.2, 0h-3): the month and the year take their handwriting depths through
    /// `FixedRows.inkBottoms` (the month its memo's alone, the year none), so handwriting no longer makes their rows taller on
    /// the one-page path — the first paper and `relayout()` both come here. The week and the day take `inkBottoms` as given.
    static func makePaper(kind: PageKind, focus: DayKey, events: [LayoutEvent], inkBottoms: [CellKey: CGFloat], now: Date,
                          holidays: HolidayCalendar, weekStart: WeekStart) -> PaperContent {
        let words = LayoutWords.of(L.language)
        switch kind {
        case .month:
            let month = YearMonth(year: focus.year, month: focus.month)
            let layout = MonthLayoutEngine.layout(MonthLayoutInput(month: month, events: events, inkBottoms: FixedRows.inkBottoms(.month, inkBottoms),
                                                                   now: now, holidays: holidays, words: words, weekStart: weekStart))
            return .month(MonthPaperContent(
                layout: layout,
                labels: layout.dateLabels,
                bars: layout.allDayBars,
                chips: layout.timedChips,
                holidayNames: holidays.names(for: MonthLayout.grid(for: month, weekStart: weekStart).days)
            ))
        case .week:
            // 1.3 (docs/M7C_CONTRACT.md §5.2, D3 (4)): the week memo below 24:00 on the one-page path too.
            let layout = WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: events, inkBottoms: inkBottoms, now: now,
                                                                 holidays: holidays, words: words, weekStart: weekStart, freeMemo: true))
            return .week(WeekPaperContent(layout: layout))
        case .day:
            let layout = DayLayoutEngine.layout(DayLayoutInput(day: focus, events: events, inkBottoms: inkBottoms, now: now,
                                                               holidays: holidays, words: words))
            return .day(DayPaperContent(layout: layout))
        case .year:
            let layout = YearLayoutEngine.layout(YearLayoutInput(year: focus.year, events: events, inkBottoms: FixedRows.inkBottoms(.year, inkBottoms),
                                                                 now: now, holidays: holidays, words: words))
            return .year(YearPaperContent(layout: layout, monthNames: (1...12).map { DateText.monthName($0, .short, L.language) }))
        }
    }

    private func relayout() {
        // 1.7 (docs/R1_7_CONTRACT.md §3.3): the week's and the day's free memo as deep as its items too (the PDF's rule).
        paper = Self.makePaper(kind: kind, focus: focus, events: model.events, inkBottoms: PaperItemsGrowth.screenBottoms(of: onePage.page, kind: kind), now: now,
                               holidays: HolidayChoice.current, weekStart: weekStart)
        // 1.5 (§3.5, §3.10): the finger's controller reads the screen's layout (the landed box, the selection's box).
        feedEventLayout()
        // 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.5): the items' controller likewise, and the paper's items (the board).
        feedItems()
    }

    // MARK: - Holidays and the week start (1.2, docs/M7B_CONTRACT.md §5.6, §10.3–§10.5)

    /// The holiday setting changed: the paper's geometry stays (`sameGeometry` keeps the strokes); only its
    /// words and colours are drawn again.
    private func holidaySettingChanged() {
        HolidayChoice.current = holidays
        relayout()
        // 1.3 (C3-M2): the window's pages take the holidays too (nothing on the one-page path).
        paths.contextChanged(holidays: HolidayChoice.current)
    }

    /// **The order of a switch, and it must not change** (§10.5): the old page is saved in its old form
    /// first (once `pageId` has moved, `pageBinding`'s guard throws its writes away), then the new form
    /// goes in, then the page, its events and its paper are read again. All on one turn. A pure function
    /// over its three steps so that a test can check the order; the screen's own are private.
    static func weekStartSwitch(old: WeekStart, new: WeekStart, save: () -> Void, apply: (WeekStart) -> Void, reload: () -> Void) {
        guard new != old else { return }
        save()
        apply(new)
        reload()
    }

    private func switchWeekStart(to new: WeekStart) {
        // 1.3 (§2 #15, C3-M3): `weekStartSwitch`'s order through `ScreenPaths` (its save is the path's `saveCurrent`).
        paths.switchWeekStart(
            from: weekStart,
            to: new,
            apply: { value in
                weekStart = value
                WeekStartChoice.current = value
                // The new canvas reports its own viewport next turn (`show`, for a page that changes id).
                viewport = .zero
                onePage.forgetGrowthCap()
            },
            reopen: { show(kind: kind, focus: focus) }
        )
    }

    /// The record changed (the settings, or an adoption, which has switched already: then nothing happens).
    private func weekStartSettingChanged() {
        guard !ScreenshotMode.isActive else { return }
        switchWeekStart(to: WeekStartChoice.resolve(WeekStartChoice.setting()))
    }

    /// §10.3, 4 (1): the first pull has finished, so the pages iCloud has are here to compare with.
    private func checkWeekStartAfterPull() {
        guard WeekStartChoice.readyToCheck(status: sync.snapshot.status, zoneToken: sync.state.zoneToken) else { return }
        if let adopted = runWeekStartCheck(atBoundary: false) { switchWeekStart(to: adopted) }
    }

    /// §10.3, step 4: compares the pages with an automatic week start that was not compared yet, writes
    /// what the comparison says and queues its toasts. A form to adopt is returned for the caller to
    /// switch to: `show` does so without calling itself. While the person writes (`.wait`) nothing is
    /// written: the comparison is made again at a boundary.
    @discardableResult
    private func runWeekStartCheck(atBoundary: Bool) -> WeekStart? {
        guard !ScreenshotMode.isActive,
              WeekStartChoice.needsDataCheck(setting: WeekStartChoice.setting(), dataChecked: AppSettings.weekStartDataChecked) else {
            pendingAdoption = false
            return nil
        }
        let shown = weekStart
        let other: WeekStart = shown == .monday ? .sunday : .monday
        let result = WeekStartChoice.dataCheck(current: shown, pageIds: sync.allLocalPageIds(), dirtyPageId: paths.dirtyPageForWeekStartCheck(shownPageId: pageId),
                                               penTouched: penTouchedThisLaunch, atBoundary: atBoundary)
        var adopted: WeekStart?
        switch result {
        case .wait:
            pendingAdoption = true
            return nil
        case .finish:
            break
        case .stay(let otherPages):
            weekStartNotices.add(.otherForm(other, pages: otherPages))
        case .adopt(let form, let otherPages):
            weekStartRaw = form.rawValue
            weekStartNotices.add(.adopted(form))
            if otherPages > 0 { weekStartNotices.add(.otherForm(shown, pages: otherPages)) }
            adopted = form
        }
        AppSettings.weekStartDataChecked = true
        pendingAdoption = false
        showNextWeekStartNotice()
        return adopted
    }

    /// D17, §10.2: a month page with strokes on days the current week start does not show says so once
    /// per page and form. They are not drawn, not erased, and not moved. Marked when really shown.
    private func noticeHiddenInk() {
        guard !ScreenshotMode.isActive, paths.path == .onePage else { return }
        weekStartNotices.dropHiddenInk()
        let page = onePage.page
        let hidden = WeekStartImpact.hiddenStrokeIds(in: page, weekStart: weekStart)
        guard !hidden.isEmpty, !AppSettings.weekStartHiddenNoticed(page.pageId, weekStart) else { return }
        weekStartNotices.add(.hiddenInk(pageId: page.pageId, strokes: hidden.count))
        showNextWeekStartNotice()
    }

    /// One waiting toast of the week start, if it can be seen now (§10.4): no sheet, no account question
    /// up or on its way, no other toast. Called when one is added, when a sheet closes and when a toast
    /// goes away. 6 s: the sentences are long. Screenshot mode has none.
    private func showNextWeekStartNotice() {
        guard !ScreenshotMode.isActive, !showAccountChange, !accountChangePending,
              let notice = weekStartNotices.next(sheetIsUp: sheetIsUp, toastShowing: toast != nil, currentPageId: pageId) else { return }
        if case .hiddenInk(let id, _) = notice {
            AppSettings.markWeekStartHiddenNoticed(id, weekStart)
        }
        showToast(notice.text, duration: Self.strokeBudgetNoticeDuration)
    }

    /// A sheet closed: the waiting toast is looked at once the next sheet, if any, is up (§10.4). It then
    /// waits for that one to close.
    private func scheduleWeekStartNotice() {
        weekStartNoticeTask?.cancel()
        let delay = Self.weekStartNoticeDelay(firstPaywallDue: !paywallShownAfterOnboarding)
        weekStartNoticeTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(delay))
            // A cancelled sleep returns at once, so the check is needed (like `schedulePinchHint`'s).
            guard !Task.isCancelled else { return }
            showNextWeekStartNotice()
        }
    }

    /// The canvas reports that ink may have grown past a band's bottom. The relayout is deferred one
    /// turn so the page binding (written just before or after this call) is already up to date.
    private func inkBoundsChanged() {
        Task { @MainActor in
            relayout()
        }
    }

    // MARK: - Remote updates (M4 contract §5.4)

    /// `SyncEngine.onRemoteUpdate`: the engine wrote `updated` (merged with the file) for some page.
    /// Only the shown page matters here; it is merged with the page in memory (a stroke drawn in the
    /// last 1.5 s is not yet in the file) and handed to the canvas, which reloads the ledger with
    /// the history kept. The canvas's own `refreshSelection` drops the ids that died; the selection
    /// is not cleared here.
    /// 1.3 (docs/M7C_CONTRACT.md D3 の 7): the merge itself is `OnePageSession.applyRemote` (the same lines).
    private func applyRemote(_ updated: InkPage) {
        // 1.3 (§2 #17): the one page as 1.2.3 (`ScreenPaths.remoteUpdated`: the shown page only); the window takes any page.
        guard paths.remoteUpdated(updated, shownPageId: pageId) else { return }
        relayout()
    }

    /// `SyncEngine.onRemoteDelete` (1.3, docs/M7C_CONTRACT.md §6.6 H1): another device's 「全て消す」 deleted the
    /// record of the shown page. It empties and its canvas (with ↶) is made anew (`OnePageSession.remoteDeleted`);
    /// the selection went with the old canvas. Another page: nothing (the engine removed its file). The new canvas
    /// starts from `PaperViewport.initial` and reports its own viewport next turn, as after `show`.
    private func remoteDeleted(_ deletedId: String) {
        // 1.3 (§2 #18): through `ScreenPaths.remoteDeleted` (the window and every closing window take it too).
        guard paths.remoteDeleted(deletedId, shownPageId: pageId) else { return }
        // 1.4 (docs/M7D_CONTRACT.md §1.5 (b); S6's lead's decision 2 (b)): 「今日」's rect goes with the old canvas, as in
        // `show` and `eraseAllInk`: the new canvas's first layout would read it.
        revealRect = nil
        selection = nil
        viewport = .zero
        relayout()
    }

    // MARK: - Taps

    /// The smallest date target on screen (pt; 1.0.1's year page, 1.1 `DateTap.minPoints` for the month
    /// and the year).
    static let minTapTarget: CGFloat = DateTap.minPoints

    /// 1.0.1: the screens whose year page gets the 44 pt date target — an iPhone in either orientation,
    /// and any window narrower than `compactWidth` (an iPad's narrow split view, where the header takes
    /// two rows as on an iPhone). An iPad at full width keeps 1.0's target (it works there: about
    /// 24 × 17 pt at the 13-inch overview, docs/R1_0_1.md §2).
    static func usesMinTapTarget(isPhone: Bool, width: CGFloat) -> Bool {
        isPhone || width < compactWidth
    }

    /// What a finger tap at `point` (lu) does at `zoom` (1.1, M7A_CONTRACT §4.1 / §4.5, D4): exactly
    /// `DateTap.target` (the name is 1.0.1's).
    /// - With 「指でも書く」 off, the month's and the year's dates are at least 44 pt on screen.
    /// - On a small screen (`usesMinTapTarget`) the year's are 44 pt whatever the setting (1.0.1).
    /// - With 「指でも書く」 on, the month keeps 1.0's date frame (M7A-1), and so does the year on a
    ///   large screen (M7A-2: an iPad with it off gets 44 pt).
    /// - The year's left gutter number opens that day of `currentMonth` (P-13). It is the whole row,
    ///   except with 「指でも書く」 on a large screen, where only the number counts. A day this month
    ///   does not have is nothing (M7A-3).
    /// - The week and the day are `layout.hit(at:)` unchanged.
    /// - A zoom that is not a positive number leaves the month and the year at `hit(at:)` (plus the
    ///   gutter).
    static func tapTarget(layout: any PageLayout, point: CGPoint, zoom: CGFloat,
                          smallScreen: Bool, allowFinger: Bool, currentMonth: Int) -> HitTarget? {
        DateTap.target(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen,
                       allowFinger: allowFinger, currentMonth: currentMonth)
    }

    /// 1.0.1: whether a tap on `target` takes the screen to another page (`handleTap`: 「+n件」 and a
    /// date open the day page; a bar, a chip or a box opens the edit sheet over this page).
    static func leavesPage(_ target: HitTarget?) -> Bool {
        switch target {
        case .moreChips, .date: return true
        case .allDayBar, .timedChip, .timedBox, nil: return false
        }
    }

    /// M3b contract §4.5: bars, chips and boxes open the edit sheet; 「+n件」, date numbers, the date
    /// areas of `tapTarget` (1.0.1 / 1.1), the year's gutter numbers and thin chips open the day page.
    /// `zoom` is the canvas's when it recognised the tap (the one `tapLeavesPage` used).
    private func handleTap(at point: CGPoint, zoom: CGFloat, smallScreen: Bool) {
        // 1.2.1 (docs/R1_2_1.md §9.2): a finger's tap on the paper stops the rating prompt's wait too. (A
        // finger that only scrolls is not reported by the canvas, one of the 18 frozen files.)
        reviewTask?.cancel()
        let target = Self.tapTarget(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen,
                                    allowFinger: allowFinger, currentMonth: currentMonth)
        // 1.5 (§3.5): with an event selected or a menu shown, the tap only clears it (a tap on that event opens it as before).
        guard !eventDrag.tap(on: EventDragController.eventId(of: target)), let hit = target else { return }
        switch hit {
        case .allDayBar(let id), .timedChip(let id), .timedBox(let id):
            openEdit(eventId: id)
        case .moreChips(let day), .date(let day):
            showDay(day, tappedAt: point, zoom: zoom)
        }
    }

    /// 1.9 (§3.2): the day's page for a finger's tap at `point` of the paper (`taps`: 2 for a double tap). Where a finger writes, the mark of that
    /// very touch goes from the page that is left, and nothing else (the canvas took every small stroke near the number). A page cannot go
    /// again under the next stroke as a card does, so a single tap waits for it as a sheet does (`whenNoStrokeFollows`), and the page is not
    /// left before PencilKit has told of the strokes written just before.
    private func showDay(_ day: DayKey, tappedAt point: CGPoint, zoom: CGFloat, taps: Int = 1) {
        guard PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil else { return show(kind: .day, focus: day) }
        let marks = pencilRecency.marks(ofTapAt: point, zoom: zoom, taps: taps), left = (kind, focus)
        let open = {
            pencilRecency.whenInkIsHere {
                guard left == (kind, focus) else { return }
                itemDrag.takeTapsDot(at: point, zoom: zoom, since: PaperItemDragController.inkTapWindow, touches: taps, marks: marks)
                show(kind: .day, focus: day)
            }
        }
        if taps == 1, tapWaitsForAStroke { pencilRecency.whenNoStrokeFollows(open) } else { open() }
    }

    /// M4C contract §5.1 (D5): a finger double tap on the week / month / year canvas goes to the day
    /// under it (`layout.dayAt(point:)`: nil on the memo area, the gutters, a date that does not exist
    /// and the centring margins). The day page never gets here (its double tap only waits, `tapWaitsForAStroke`).
    private func handleDoubleTap(at point: CGPoint) {
        guard kind != .day, let day = layout.dayAt(point: point) else { return }
        showDay(day, tappedAt: point, zoom: viewport.zoom, taps: 2)
    }

    // MARK: - Canvas callbacks

    /// Apple Pencil double tap / squeeze (DESIGN §3.11): the current tool (pen, marker, lasso, event
    /// tool) ⇄ eraser; back to the last pen / marker (M3b contract §4.7). 1.1 (§2.4): the Pencil's
    /// eraser never returns to the pen by itself (`EraserOrigin.pencil`).
    private func togglePencilTool() {
        if tool.isEraser {
            tool = lastInkTool
        } else {
            tool = .eraser
            eraserOrigin = .pencil
        }
    }

    /// Undo / redo availability from the canvas's ledger. Applied one turn later: the canvas may
    /// report it while SwiftUI is updating views, when state must not change.
    private func historyChanged(canUndo newCanUndo: Bool, canRedo newCanRedo: Bool) {
        undoLine.paperHistory(canUndo: newCanUndo, canRedo: newCanRedo) // 1.8 (S8); it changes no view here
        guard newCanUndo != canUndo || newCanRedo != canRedo else { return }
        Task { @MainActor in
            canUndo = newCanUndo
            canRedo = newCanRedo
        }
    }

    private func selectionChanged(_ newSelection: InkSelection?) {
        guard newSelection != selection else { return }
        selection = newSelection
    }

    /// The 予定 tool finished: a tap on a bar / chip / box edits that event, anything else creates one
    /// from the rect (month / year: that day all-day; week / day: the half hour under the tap, 1 h).
    private func eventRectFinished(_ rect: CGRect, _ isTap: Bool) {
        if isTap, let hit = layout.hit(at: CGPoint(x: rect.midX, y: rect.midY)) {
            switch hit {
            case .allDayBar(let id), .timedChip(let id), .timedBox(let id):
                openEdit(eventId: id)
                return
            case .moreChips, .date:
                break
            }
        }
        // M5 (M5_CONTRACT §3.1): insurance — the tool cannot be chosen while read only (a tap on an
        // existing event above still opens the read-only sheet).
        guard isAllowed(.createEvent) else { blocked(.createEvent); return }
        switch Self.newEventPlan(layout: layout, rect: rect, now: now) {
        case .refusedBelowDay:
            showToast(Self.eventBelowDayToast)
        case .create(let range):
            openCreate(range: range, snapshot: nil, inkIds: [])
        }
    }

    /// What a rect for a new event gives (1.1, M7A_CONTRACT §3.7, 0-4): on the day page a rect that
    /// starts at or below 24:00 (`DayPageLayout.startsBelowDay`, asked before `eventRange`) is refused
    /// — the screen shows `eventBelowDayToast` and opens nothing. 1.3 (docs/M7C_CONTRACT.md §5.2): the
    /// same in the week memo (`WeekPageLayout.startsBelowDay`, always false for a week without it).
    /// Everything else is `layout.eventRange(for:now:)` unchanged (a day or week rect across 24:00, or
    /// from 2,399.9 / 1,919.9, is still a 23:00 event).
    enum NewEventPlan: Equatable {
        case refusedBelowDay
        case create(EventRange?)
    }

    static func newEventPlan(layout: any PageLayout, rect: CGRect, now: Date) -> NewEventPlan {
        if let day = layout as? DayPageLayout, day.startsBelowDay(rect) {
            return .refusedBelowDay
        }
        if let week = layout as? WeekPageLayout, week.startsBelowDay(rect) {
            return .refusedBelowDay
        }
        return .create(layout.eventRange(for: rect, now: now))
    }

    /// The 予定 tool's live preview: the rect the event made from `rect` would occupy.
    private func eventPreview(_ rect: CGRect) -> CGRect? {
        layout.previewRect(for: rect, now: now)
    }

    /// Asks the canvas to do one thing (M3b contract §3.3: a new trigger value runs `command` once).
    private func send(_ newCommand: CanvasCommand) {
        command = newCommand
        commandTrigger += 1
    }

    // MARK: - Events (M3b contract §4.5)

    /// 「＋予定」: today 9:00〜10:00 on the week / day page, today all-day on the month / year page.
    private func addEvent() {
        let today = DayKey(now)
        let range: EventRange
        switch kind {
        case .week, .day:
            range = .timed(today, startMinute: 9 * 60, endMinute: 10 * 60)
        case .month, .year:
            range = .allDay(today)
        }
        openCreate(range: range, snapshot: nil, inkIds: [])
    }

    /// Lasso → 「予定にする」: the range of the selection's bounding box, the strokes' picture on top
    /// of the sheet, and the strokes to erase after a successful save.
    private func convertSelection() {
        guard let selection = selection, !selection.ids.isEmpty else { return }
        if let span = paths.span { return convertJoinedSelection(selection, span) }
        // 1.1 (§3.7): handwriting below 24:00 on the day page (1.3: and in the week memo) does not become an event.
        guard case .create(let range) = Self.newEventPlan(layout: layout, rect: selection.bbox, now: now) else {
            showToast(Self.eventBelowDayToast)
            return
        }
        let strokes = selection.ids.compactMap { onePage.page.strokes[$0] }
        // 1.4 (docs/M7D_CONTRACT.md §4.5): at the window's scale (the iPhone Duo's two screens may differ).
        let snapshot = InkSnapshot.render(strokes: strokes, cells: layout.cells, scale: displayScale)
        openCreate(range: range, snapshot: snapshot, inkIds: selection.ids)
    }

    private func openCreate(range: EventRange?, snapshot: UIImage?, inkIds: [String], ownerPageId: String? = nil, spanSessionId: String? = nil) {
        // M5 (M5_CONTRACT §3.1): every way of creating an event (＋予定, the event tool, 「予定にする」,
        // a band column, the screenshot mode's `.create`) is stopped here while read only.
        guard isAllowed(.createEvent) else { blocked(.createEvent); return }
        guard model.status.canRead else {
            showToast(L.text("toast.event.noAccess"), isError: true)
            return
        }
        let calendars = model.writableCalendarOptions
        guard let first = calendars.first else {
            showToast(L.text("toast.event.noCalendar"), isError: true)
            return
        }
        guard let range = range else { return }
        let calendarId = model.defaultCalendarId ?? first.id
        editor = EventEditorRequest(
            mode: .create,
            draft: EventDraft(range: range, calendarId: calendarId),
            calendars: calendars,
            snapshot: snapshot,
            inkIds: inkIds,
            pageId: ownerPageId ?? pageId,
            spanSessionId: spanSessionId
        )
        EventFetchLog.sheetOpened(.create) // 1.5.1 (§3.6): `EC`
    }

    private func openEdit(eventId: String) {
        guard let detail = model.detail(forEventId: eventId, among: paths.windowEvents) else { return }
        // M5 (M5_CONTRACT §3.1): viewing is allowed while read only; editing is not.
        let mode: EventEditorMode = readOnly
            ? .readOnly(eventId: eventId)
            : (model.isEditable(eventId: eventId)
                ? .edit(eventId: eventId, recurring: model.isRecurring(eventId: eventId))
                : .readOnly(eventId: eventId))
        let option = model.calendarOptions.first { $0.id == detail.calendarId } ?? CalendarOption(
            id: detail.calendarId,
            title: detail.calendarTitle,
            colorHex: detail.colorHex,
            sourceTitle: "",
            isWritable: detail.isEditable,
            isSubscribed: false,
            isBirthday: false
        )
        // 1.6 (docs/R1_6_CONTRACT.md §3.1 1): the repeat the row shows and its lock (the model logs `event repeat open`).
        var draft = EventDraft(detail: detail)
        draft.repeatNow = model.repeatNow(eventId: eventId)
        // 1.7: the calendars it can move to (its own alone when it cannot: a calendar that cannot be changed, an invitation).
        editor = EventEditorRequest(
            mode: mode,
            draft: draft,
            calendars: EventCalendarRule.choices(current: option, all: model.calendarOptions, lock: draft.repeatNow.lock),
            snapshot: nil,
            inkIds: [],
            pageId: pageId
        )
    }

    /// The sheet's `onSubmit`: writes through the model, closes the sheet, erases converted
    /// handwriting (when asked and the page is still the same), remembers the calendar, toasts.
    /// A throw propagates to the sheet, which shows it and stays open.
    private func handleSubmit(_ request: EventEditorRequest, _ result: EventEditorResult) async throws {
        eventDrag.editorAnswered(request, result) // 1.5 (§3.11): saved or deleted here, the event's undo frame goes
        switch result {
        case .cancel:
            editor = nil

        case .save(let draft, let span, let eraseInk):
            // M5 (M5_CONTRACT §3.1): insurance (the sheet is read only while the app is).
            guard isAllowed(.editEvent) else { blocked(.editEvent); editor = nil; return }
            switch request.mode {
            case .create:
                // 1.5.1 (§3.3): every sheet write through `EventWrites` (its line, the pacer's `write`, `ECs`).
                try EventWrites.sheet(.create, calendarId: draft.calendarId, eventId: nil, model: model) { try model.create(draft) }
                editor = nil
                model.setDefaultCalendarId(draft.calendarId)
                if !request.inkIds.isEmpty, eraseInk,
                   ScreenPaths.erasesConverted(requestPageId: request.pageId, requestSessionId: request.spanSessionId,
                                               shownPageId: pageId, sessionId: paths.span?.id) {
                    send(.removeStrokes(request.inkIds))
                } else if selection != nil {
                    send(.clearSelection)
                }
                showSaved(draft, else: L.text("toast.event.created"))
            case .edit(let eventId, _):
                try EventWrites.sheet(.edit, calendarId: draft.calendarId, eventId: eventId, model: model) {
                    try model.update(eventId: eventId, with: draft, span: span ?? .thisEvent)
                }
                editor = nil
                showSaved(draft, else: L.text("toast.event.updated"))
            case .readOnly:
                editor = nil
            }

        case .delete(let span):
            guard isAllowed(.editEvent) else { blocked(.editEvent); editor = nil; return }
            guard case .edit(let eventId, _) = request.mode else {
                editor = nil
                return
            }
            try EventWrites.sheet(.delete, calendarId: nil, eventId: eventId, model: model) {
                try model.delete(eventId: eventId, span: span ?? .thisEvent)
            }
            editor = nil
            showToast(L.text("toast.event.deleted"))
        }
    }

    /// 1.8: the toast of a saved sheet; a calendar that is not shown is told (`EventCalendarRule.savedToast`).
    private func showSaved(_ draft: EventDraft, else text: String) {
        let saved = EventCalendarRule.savedToast(draft.calendarId, in: model.calendarOptions, else: text)
        showToast(saved.text, duration: saved.duration)
    }

    // MARK: - Settings: erase everything (M4 contract §6.2)

    /// 「この端末の手書きを全て消す」 after both confirmations: close the settings, stop the pending
    /// save, empty the shown page (the canvas reloads it), then let the engine delete every page file
    /// and every iCloud record. iCloud failing leaves the local part erased and the engine retries
    /// the cloud part at the next sync. Screenshot mode only empties the page in memory.
    /// 1.3 (docs/M7C_CONTRACT.md §6.6 H3): the canvas is made anew (`OnePageSession.eraseAll` moves the
    /// screen's number on), so ↶ cannot bring the erased strokes back; it starts from `PaperViewport.initial`
    /// and reports its own viewport next turn, as after `show`.
    private func eraseAllInk() {
        showSettings = false
        // 1.3 (§2 #12, H3, C3-M1): the one page and every window; a new window on the joined path.
        paths.eraseAll(reopen: opening(kind: kind, focus: focus))
        // 1.3 S6 (docs/M7C.md, the lead's decisions on the cap 3 (a)): 「今日」's 1.1.1 rect goes too, as in `show`. Zoomed in,
        // 「今日」 left a cell of the old window's band in it, and the new canvas's first layout would read it.
        revealRect = nil
        selection = nil
        viewport = .zero
        relayout()
        // 1.5 (§3.11): the finger's undo frame goes with the ink.
        eventDrag.discardUndo()
        itemDrag.discardUndo() // 1.7: the item's too
        reliefErased() // 1.8 integration glue (§3.5, §3.12): the card's margins unsaved, the day index empty
        guard !ScreenshotMode.isActive else {
            showToast(L.text("toast.erased"))
            return
        }
        Task { @MainActor in
            // 1.3 (§4.4): the windows read the store again once the files are gone (or the erase threw).
            defer { paths.eraseDidFinish() }
            do {
                try await sync.eraseEverything()
                showToast(L.text("toast.erased"))
            } catch {
                showToast(L.text("toast.eraseCloudFailed"), isError: true)
            }
            startHourErased() // 1.9: the signs of the handwriting that is gone
            // 1.7 (docs/R1_7_CONTRACT.md §3.1 row 22, §3.7, §3.11): then the photos and PDFs, here and in iCloud, also when the
            // handwriting's erase threw (outside its `do`); the paper's board empties now. The media's erase runs as its own
            // task, so the windows read the store again (`eraseDidFinish`) without waiting for iCloud; its failure's toast
            // comes after (and over) the handwriting's.
            PaperItemsBoard.shared.removeAll()
            Task { @MainActor in
                do { try await MediaSync.shared.eraseEverything() } catch { showToast(L.text("toast.eraseCloudFailed"), isError: true) }
            }
        }
    }

    // MARK: - Web import (M4 contract §6.3)

    /// 「Web 版の手書きを取り込む」: close the settings, then show the file picker.
    private func importWeb() {
        // M5 (M5_CONTRACT §3.1, M5-15): the import is a feature of the paid notebook. `blocked` runs
        // while the settings are still up so the paywall waits for them to close (or the toast shows
        // once they have); then the settings close either way.
        guard isAllowed(.webImport) else { blocked(.webImport); showSettings = false; return }
        showSettings = false
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            showImportPicker = true
        }
    }

    /// The picker returned a file (a temporary copy): read it, then show the progress sheet and run
    /// the import.
    private func pickedImportFile(_ url: URL) {
        showImportPicker = false
        let accessed = url.startAccessingSecurityScopedResource()
        let read = Result { try Data(contentsOf: url) }
        if accessed { url.stopAccessingSecurityScopedResource() }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            importPhase = .reading
            switch read {
            case .failure:
                importPhase = .failed(WebImportSheet.invalidJSONText)
            case .success(let data):
                await runImport(data)
            }
        }
    }

    /// Parse (off the main actor: a big export takes a moment; `InkImport` reads the app's own
    /// format page by page, M6_CONTRACT §1.2) → `sync.importPages`. The finished sentence says which
    /// format it was (`isAppExport`, 0-12). 1.1 (M7A_CONTRACT §5.2): when a page would have more than
    /// 20,000 strokes on this device afterwards (`StrokeCensus.pagesOverLegacyCap`, counted off the main
    /// actor without writing anything), the sheet asks first (`confirmLarge`); the read file waits in
    /// `pendingImport`. Nothing is stopped: 1.1 shows every stroke, only an older device would not.
    private func runImport(_ data: Data) async {
        let parsed: Result<InkImport.Outcome, Error> = await Task.detached(priority: .userInitiated) {
            Result { InkImport.pages(try InkImport.parse(data)) }
        }.value
        let outcome: InkImport.Outcome
        switch parsed {
        case .failure(let error):
            importPhase = .failed(Self.importFailureText(error))
            return
        case .success(let value):
            // 1.3 (docs/M7C_CONTRACT.md §3.11, D14): the import's door. A page holding a window name is left
            // out, counted with the skipped pages; any other file comes through unchanged.
            outcome = TransferGuard.importable(value)
        }
        let skipped = outcome.skipped
        guard !outcome.pages.isEmpty else {
            importPhase = .done(ImportOutcome(pagesChanged: 0, strokesAdded: 0, pagesSeen: outcome.pageCount), skipped: skipped, isAppExport: outcome.isAppExport)
            return
        }
        let large = await StrokeCensus.pagesOverLegacyCap(outcome.pages, store: sync.store)
        if !large.isEmpty {
            pendingImport = outcome
            importPhase = .confirmLarge(pages: large.map { StrokeBudget.pageLabel($0, language: L.language) })
            return
        }
        await importPages(of: outcome)
    }

    /// `sync.importPages` with its progress, then `.done` or `.failed`. 1.2 (§10.5), in this order: the
    /// comparison with an automatic week start (`runWeekStartCheck`: someone without iCloud gets no first
    /// pull, so an import of the app's own file is the moment), then the sentence about the other form,
    /// made with the week start after it, so the sentence and the setting agree.
    private func importPages(of outcome: InkImport.Outcome) async {
        importPhase = .importing(done: 0, total: outcome.pages.count)
        // 1.3 (§2 #14, D7): the window's pages saved first (its number does not move); nothing on the one-page path.
        paths.importWillRun()
        do {
            let imported = try await sync.importPages(outcome.pages) { done, total in
                importPhase = .importing(done: done, total: total)
            }
            if WeekStartChoice.checksAfterImport(status: sync.snapshot.status, zoneToken: sync.state.zoneToken, isAppExport: outcome.isAppExport),
               let adopted = runWeekStartCheck(atBoundary: false) {
                switchWeekStart(to: adopted)
            }
            // 1.3 (§2 #14): the window opens anew on what the import wrote (nothing on the one-page path).
            paths.importDidFinish(opening(kind: kind, focus: focus))
            // 1.5 (§3.11): after an import the finger's undo frame goes.
            eventDrag.discardUndo()
            // 1.7 (§3.7): the item's frame too, and the media's full scan of what the import wrote.
            itemDrag.discardUndo()
            Task { await MediaSync.shared.scanAfterImport() }
            let otherWeekStart = WeekStartChoice.otherForm(amongPageIds: outcome.pages.map(\.pageId), current: weekStart)
            importPhase = .done(imported, skipped: outcome.skipped, isAppExport: outcome.isAppExport, otherWeekStart: otherWeekStart)
        } catch {
            importPhase = .failed(WebImportSheet.saveFailedText(error))
        }
    }

    /// 〔取り込む〕 of the large-page question (1.1, §5.2): the file that was read is imported as usual.
    private func confirmLargeImport() {
        guard case .confirmLarge = importPhase, let outcome = pendingImport else { return }
        pendingImport = nil
        // In progress at once: the sheet can no longer be swiped away (or 〔取り込む〕 pressed again)
        // before the task below starts.
        importPhase = .importing(done: 0, total: outcome.pages.count)
        Task { @MainActor in
            await importPages(of: outcome)
        }
    }

    /// The `.failed` text of a parse error (M4 contract §6.3, step 3; `InkImport.parse` throws the
    /// same `WebImport.ParseError`, M6_CONTRACT §1.2). Internal so `CalendarRootScreenTests` can pin it.
    static func importFailureText(_ error: Error) -> String {
        switch error as? WebImport.ParseError {
        case .notAnExport:
            return WebImportSheet.notAnExportText
        case .unsupportedVersion(let version):
            return WebImportSheet.unsupportedVersionText(version)
        case .invalidJSON, .none:
            return WebImportSheet.invalidJSONText
        }
    }

    /// 「閉じる」 (or a swipe when done / failed): the result becomes a toast. 1.1 (§5.2): 〔やめる〕 of the
    /// large-page question (or a swipe) comes here too — nothing was imported and there is no toast.
    private func closeImportSheet() {
        pendingImport = nil
        guard let phase = importPhase else { return }
        importPhase = nil
        if case .done(let outcome, let skipped, let isAppExport, let otherWeekStart) = phase {
            showToast(WebImportSheet.toastText(outcome: outcome, skipped: skipped, isAppExport: isAppExport, otherWeekStart: otherWeekStart))
        }
    }

    // MARK: - Export (M6_CONTRACT §3.3)

    /// 「手書きを書き出す」: the page on the screen is saved now (its last 1.5 s go into the store the
    /// JSON reads), the settings close, then the sheet opens on its two choices. Allowed while read
    /// only (`GatedAction.export`, D1), so there is no guard.
    private func openExport() {
        // 1.3 (§2 #8): every page of the path on the screen (`ScreenPaths.exportWillOpen`).
        paths.exportWillOpen()
        showSettings = false
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            exportPhase = .choose
        }
    }

    /// One of the two buttons: the JSON of every stored page (with its page progress) or the PDF
    /// of the shown page (after a 50 ms pause so SwiftUI draws the spinner first: the render is
    /// synchronous on the main actor, about a second). Success → `.done`; a failure with a text →
    /// `.failed`; a cancellation → the sheet just closes.
    private func runExport(_ exportKind: ExportKind) {
        exportPhase = .building(exportKind, done: 0, total: exportKind == .pdf ? 1 : 0)
        exportTask?.cancel()
        exportTask = Task { @MainActor in
            let builder = ExportBuilder(store: sync.store)
            let outcome: Result<ExportResult, Error>
            do {
                switch exportKind {
                case .json:
                    outcome = .success(try await builder.exportJSON { done, total in
                        // A late report of a cancelled export, or one after the sheet closed, must not
                        // reopen the sheet (the closure runs as part of the builder's worker task).
                        guard !Task.isCancelled, case .building = exportPhase else { return }
                        exportPhase = .building(.json, done: done, total: total)
                    })
                case .pdf:
                    try? await Task.sleep(for: .milliseconds(50))
                    try Task.checkCancellation()
                    // 1.7 (docs/R1_7_CONTRACT.md §3.1 row 20, L287 7): the page's photos, PDFs and labels, waited for first.
                    await loadExportItems(into: builder)
                    builder.band = paths.bandGridPage.flatMap { paths.pdfBand(of: $0.pageId) } // 1.8 (§3.11): the band's handwriting
                    // 1.3 (§2 #9, D17): on the joined path the focus page with the strokes that reach into it.
                    if let joined = paths.pdfInput() {
                        outcome = .success(try builder.exportPDF(paper: joined.paper, page: joined.page, kind: kind, focus: joined.focus,
                                                                 neighborInk: joined.neighborInk))
                    } else {
                        outcome = .success(try builder.exportPDF(paper: paper, page: onePage.page, kind: kind, focus: focus))
                    }
                }
            } catch {
                outcome = .failure(error)
            }
            // Cancelled (the sheet was closed while building, or a newer export started): the sheet's
            // state belongs to whoever cancelled; nothing here may touch it.
            guard !Task.isCancelled else { return }
            switch outcome {
            case .success(let result):
                exportPhase = .done(result)
            case .failure(let error):
                if let text = ExportSheet.failureText(error) {
                    exportPhase = .failed(text)
                } else {
                    exportPhase = nil
                }
            }
        }
    }

    /// 「閉じる」 (or a swipe): a failure's text becomes an error toast (6 s). The export directory is
    /// not emptied here (0-14: the share sheet's destination may still be reading the file; the
    /// next export cleans up first).
    private func closeExportSheet() {
        guard let phase = exportPhase else { return }
        exportTask?.cancel()
        exportTask = nil
        exportPhase = nil
        if case .failed(let text) = phase {
            showToast(text, isError: true)
        }
    }

    // MARK: - Account change (M4 contract §6.4)

    /// The engine's status changed: the first time it becomes `.accountMismatch`, ask (after any
    /// sheet that is up has closed).
    private func syncStatusChanged() {
        // 1.2 (§10.3, 4 (1)): the first pull may just have finished.
        checkWeekStartAfterPull()
        guard sync.snapshot.status == .accountMismatch else { return }
        presentAccountChange()
    }

    /// 「新しいアカウントで使い始める…」 in the settings: close them, then ask.
    private func resolveAccountChangeFromSettings() {
        showSettings = false
        accountChangePending = true
    }

    private func presentAccountChange() {
        if sheetIsUp {
            accountChangePending = true
        } else {
            showAccountChange = true
        }
    }

    /// A sheet opened or closed: a waiting account question is asked once nothing is up. 1.1.1: the
    /// pinch hint waits for nothing being up too; 1.2 (§10.4): and the week start's toasts; 1.2.2
    /// (docs/R1_2_2.md §3.1): and the age range.
    private func sheetsChanged() {
        // 1.3 (§3.14): a sheet takes the guide away; the guide may come once nothing is up (or on its way, J2).
        if sheetIsUp {
            guide.dismiss()
        } else {
            showSpanGuideIfCalm()
        }
        if !sheetIsUp {
            schedulePinchHint()
            scheduleWeekStartNotice()
            askAgeRangeIfDue()
        }
        guard accountChangePending, !sheetIsUp else { return }
        accountChangePending = false
        guard sync.snapshot.status == .accountMismatch else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            guard !sheetIsUp, sync.snapshot.status == .accountMismatch else { return }
            showAccountChange = true
        }
    }

    /// The answer: the engine adopts the new account (keeping or erasing the ink) or waits; the shown
    /// page is read again afterwards (empty after 「消して始める」).
    /// 1.3 (docs/M7C_CONTRACT.md §6.6 H2, H3): 「消して始める」 closes the screen's page before the engine's `await`
    /// (`beginEraseAndStart`: the page empties, the canvas and its ↶ are made anew, and nothing is saved), so
    /// neither going to the background, another page, the export, a new stroke nor the save timer can write the
    /// old account's page into the new account's store meanwhile; saves go on after the page is read again.
    /// 1.3 (wave C §2 #10, #11, C3-M1, C3-M3): the order above lives in `ScreenPaths.chooseAccount` (the same lines),
    /// which also closes every window without saving before the `await`.
    private func chooseAccount(_ choice: AccountChangeChoice) {
        paths.chooseAccount(
            choice,
            resolve: { await sync.resolveAccountChange($0) },
            closed: {
                // 1.4 (docs/M7D_CONTRACT.md §1.5 (b)): 「今日」's rect goes with the old canvas, as in `show` and `eraseAllInk`.
                revealRect = nil
                selection = nil
                viewport = .zero // the new canvas reports its own viewport next turn (`show`)
                relayout()
            },
            // 1.2.2 (docs/R1_2_2.md §12.2): every answer, from the dialog or from the erase alert (which
            // `showAccountChange` does not cover, so the age range step may have stepped aside for it).
            answered: { askAgeRangeIfDue() },
            reload: { reloadShownPage() }
        )
        // 1.7 (docs/R1_7_CONTRACT.md §3.7): the photos and PDFs follow the same answer (kept: sent to the new account; erased:
        // deleted here, iCloud untouched; 「あとで」: left alone, `MediaAccountAnswer`); the item's selection goes with the old
        // canvas. This task starts after `paths.chooseAccount`'s on the main actor, whose engine takes the answer (the account
        // adopted, or the store emptied) before its first suspension, so the media hear it after the engine (were it ever the
        // other way round, `MediaSync`'s own account check holds the sending until its next round).
        itemDrag.cancelForScreen()
        if let keep = MediaAccountAnswer.keep(for: choice) {
            Task { await MediaSync.shared.accountAnswered(keep: keep) }
        }
        startHourErased() // 1.9: the signs of the page before the answer; read again with the pages that follow it
        reliefAccountAnswered(choice) // 1.8 integration glue (§3.12): 「消して始める」 empties the day index
    }

    /// Reads the shown page from the engine again (after the account answer). The band migration
    /// runs here too (M4B contract §3.3): the ledger migrates on its `reload`, but the page in
    /// memory would otherwise keep the old cells until the next stroke.
    private func reloadShownPage() {
        // 1.3 (§2 #13): `onePage.reload(sync.load(pageId))` on the one-page path, else a new window.
        paths.reloadShown(opening(kind: kind, focus: focus))
        relayout()
        // 1.5 (§3.11): after the account's answer the finger's undo frame goes.
        eventDrag.discardUndo()
        itemDrag.discardUndo() // 1.7: the item's too
    }

    // MARK: - Subscription and read only (M5 contract §3.1, §4.2)

    /// 許す操作は access に依らず true。止める操作は access.canEdit
    static func isAllowed(_ action: GatedAction, access: AccessState) -> Bool {
        !action.isGated || access.canEdit
    }

    private func isAllowed(_ action: GatedAction) -> Bool {
        Self.isAllowed(action, access: access)
    }

    /// 止めた: 1 セッション 1 回はペイウォール（reason .blocked(action)）、2 回目以降はトースト（§3.3）。写真モードはトーストだけ
    private func blocked(_ action: GatedAction) {
        if !ScreenshotMode.isActive, !blockedPaywallShownThisSession {
            blockedPaywallShownThisSession = true
            showPaywall(reason: .blocked(action))
        } else {
            showToast(ScreenshotMode.isActive ? Self.readOnlyToast : readOnlyReader?.toast(holdsInk: holdsInk) ?? Self.readOnlyToast)
        }
    }

    /// 1.9: who the read-only words are for; nil while the app is not read only.
    private var readOnlyReader: ReadOnlyReader? { ReadOnlyReader(store.snapshot) }

    /// 1.9: this device holds handwriting: on a stored page, or on an open one (not saved yet).
    private var holdsInk: Bool { storedInk || paths.openPages.contains { $0.liveStrokeCount > 0 } }

    /// The canvas reports a Pencil touch on the read-only paper: `blocked(.draw)` at most every 2 s.
    private func blockedInput() {
        let now = Date()
        if let last = lastBlockedInputAt, now.timeIntervalSince(last) < Self.blockedInputInterval { return }
        lastBlockedInputAt = now
        blocked(.draw)
    }

    /// Presents the paywall. Another sheet up (settings, the editor, the file picker) is closed first
    /// and the paywall follows after `sheetGap` (SwiftUI cannot present two at once; the `importWeb()`
    /// way). The reason is updated even while the paywall is already up. 1.9: never for who can write (the App Store may answer
    /// while the settings or the editor close): there is nothing to buy, and the sheet would not close itself.
    private func showPaywall(reason: PaywallReason) {
        guard readOnly else { return }
        paywallReason = reason
        guard !showPaywall else { return }
        if showSettings || editor != nil || showImportPicker {
            showSettings = false
            editor = nil
            showImportPicker = false
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(Self.sheetGap))
                showPaywall = readOnly
            }
        } else {
            showPaywall = true
        }
    }

    /// Once after the onboarding (and on every launch until it happened), when the first `refresh()`
    /// finishes within 3 s and says: not subscribed, store reached, prices present (M5-33). A
    /// subscriber only sets the flag. Not finished / unreachable / no prices: nothing, and the flag
    /// stays false so the next launch tries again (a 「—」 price screen is never the first meeting).
    private func scheduleFirstLaunchPaywall() {
        guard !ScreenshotMode.isActive, !paywallShownAfterOnboarding else { return }
        // 1.2.2 (docs/R1_2_2.md §3.1): the age range waits for this decision.
        firstPaywallPending = true
        Task { @MainActor in
            defer {
                firstPaywallPending = false
                askAgeRangeIfDue()
                // 1.3 (review J2): the guide waited for this decision (a paywall shown is a sheet: it waits on).
                showSpanGuideIfCalm()
            }
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            let done = await store.awaitFirstRefresh(timeout: .seconds(Self.firstRefreshTimeout))
            let s = store.snapshot
            if done && s.access.canEdit {
                paywallShownAfterOnboarding = true // a subscriber never sees it (§8-6 の 9)
                return
            }
            guard done, !s.access.canEdit, s.storeReachable, !s.offers.isEmpty else { return }
            paywallShownAfterOnboarding = true
            showPaywall(reason: .firstLaunch)
        }
    }

    /// `store.snapshot.message` changed: a purchase or a restore that succeeded becomes a toast (the
    /// paywall closes itself on the same message). The toast comes one turn later so the paywall's own
    /// `onChange` sees the message before it is cleared. While the settings are up, their footer shows
    /// the restore's result instead (cleared when they close).
    private func messageChanged() {
        guard let message = store.snapshot.message else { return }
        switch message {
        case .purchased, .restored:
            guard !showSettings else { return }
            let text = StoreStrings.text(for: message, access: access)
            Task { @MainActor in
                store.clearMessage()
                showToast(text)
            }
        case .nothingToRestore, .pending, .productsUnavailable, .unanswered, .failed:
            break
        }
    }

    /// The app turned read only: the lasso / 予定 tool goes back to the last pen, the selection is cleared. Either way the joined pages' guide
    /// goes or may come.
    private func readOnlyChanged() {
        showSpanGuideIfCalm()
        guard readOnly else { return }
        if tool.isOverlayTool {
            tool = lastInkTool
        }
        send(.clearSelection)
    }

    /// The toolbar's tool: while read only the lasso / 予定 tool cannot be chosen (`blocked(.overlayTool)`);
    /// the pen / marker colours and widths and the eraser may change (harmless). 1.1 (§2.4): an eraser
    /// chosen here (also when it was already the eraser) is the toolbar's, which returns to the pen.
    private var toolBinding: Binding<CanvasTool> {
        Binding(
            get: { tool },
            set: { newValue in
                // 1.2.1 (docs/R1_2_1.md §9.2): a tool chosen on the bar stops the rating prompt's wait.
                reviewTask?.cancel()
                if readOnly, newValue.isOverlayTool {
                    blocked(.overlayTool)
                    return
                }
                if newValue.isEraser {
                    eraserOrigin = .toolbar
                }
                tool = newValue
            }
        )
    }

    /// The compact (iPhone) notice row under the header while read only (§3.2, M5-13): the wide
    /// header shows the badge instead.
    @ViewBuilder
    private func readOnlyNotice(compact: Bool) -> some View {
        if compact, let reader = readOnlyReader {
            noticeRow(reader.notice, buttonTitle: reader.noticeButton, lines: 4) { // 4: German and Spanish on 320 pt
                if reader == .unchecked { checkAgain() } else { showPaywall(reason: .badge) }
            }
        }
    }

    /// 「再読み込み」 of the notice row. With an answer the row changes or goes; without one a toast says so, unless the settings or the
    /// purchase sheet have come up meanwhile: they show the same message themselves.
    private func checkAgain() {
        Task { @MainActor in
            await store.refresh(reason: .check)
            guard !showSettings, !showPaywall, store.snapshot.message == .unanswered else { return }
            store.clearMessage()
            showToast(StoreStrings.offline, isError: true)
        }
    }

    // MARK: - Toast

    /// Shows `text` above the toolbar for 3 s (errors 6 s, or `duration`); a newer toast replaces an
    /// older one. M5-24: the screenshot mode's read-only toast passes 20 s. The UI tests
    /// (`--screenshot-probe`) keep every toast 20 s, so a slow simulator still finds it. 1.3: `lineLimit` is 1.2.3's
    /// three lines except for stage 2's notice (review C2-SHOTS-1).
    private func showToast(_ text: String, isError: Bool = false, duration: TimeInterval? = nil, lineLimit: Int = ToastView.lineLimit) {
        let message = ToastMessage(text: text, isError: isError, lineLimit: lineLimit)
        toast = message
        toastTask?.cancel()
        let shown = ScreenshotMode.current?.probe == true
            ? ScreenshotMode.probeToastDuration
            : duration ?? (isError ? ToastView.errorDuration : ToastView.duration)
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(shown))
            if Task.isCancelled { return }
            if toast?.id == message.id { toast = nil }
        }
    }

    // MARK: - The pinch hint (1.1.1, docs/R1_1_1.md)

    /// Waits `pinchHintDelay`, then shows the hint once: not over a sheet, the onboarding, the account
    /// question or another toast, and not while the app is away (it would count as shown, unseen). A wait
    /// that finds any of those leaves `pinchHintShown` false, so the next `sheetsChanged`, return to the
    /// foreground or launch waits again.
    private func schedulePinchHint() {
        guard Self.pinchHintDue(shown: pinchHintShown, hasPinched: AppSettings.hasPinched, sandbox: InkTrace.isAvailable,
                                screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost) else { return }
        pinchHintTask?.cancel()
        pinchHintTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.pinchHintDelay))
            // A cancelled sleep returns at once, so the check is needed (like `showToast`'s).
            guard !Task.isCancelled, UIApplication.shared.applicationState == .active, !sheetIsUp, onboardingDone, !pinchHintShown,
                  toast == nil, !showAccountChange else { return }
            pinchHintShown = true
            showToast(Self.pinchHintToast, duration: Self.pinchHintDuration)
        }
    }

    /// A real pinch began (`scrollViewWillBeginZooming`): the person knows it, the hint is never shown.
    private func pinchBegan() {
        // 1.2.1 (docs/R1_2_1.md §2.4): a pinch on the new page stops the rating prompt's wait.
        reviewTask?.cancel()
        guard !ScreenshotMode.isActive else { return }
        pinchHintShown = true
        pinchHintTask?.cancel()
        pinchHintTask = nil
    }

    // MARK: - The age range (1.2.2, docs/R1_2_2.md §3)

    /// At a calm moment of this launch (`AgeAssurance.canAskNow`), the steps of `AgeAssurance.nextStep`:
    /// read Apple's flag, and only where it says a law requires it, the system's sheet, once. Nothing in
    /// screenshot mode, the XCTest host, on a Mac or Apple Vision Pro, or on iOS 17.0–26.1. Called from
    /// `appear`, `.active`, `sheetsChanged`, the account question's close and its answer, the save-failed
    /// alert's close, a toast's change, the first-launch paywall's decision, the wait after fresh ink and (1.8) a card's close.
    private func askAgeRangeIfDue() {
        guard appeared, ageRangeTask == nil, !AgeRangeAsker.finished else { return }
        guard canAskAgeRangeNow else {
            askAgeRangeAfterInkIfWriting()
            return
        }
        ageRangeTask = Task { @MainActor in
            defer { ageRangeTask = nil }
            while true {
                let step = AgeAssurance.nextStep(band: AgeRangeAsker.band, signal: AgeRangeAsker.signal,
                                                 askedThisLaunch: AgeRangeAsker.askedThisLaunch,
                                                 screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost,
                                                 onMac: AgeRangeAsker.onMac)
                switch step {
                case .stop:
                    AgeRangeAsker.finished = true
                    return
                case .readRegulatoryFeatures, .readEligibility:
                    AgeRangeAsker.signal = await AgeRangeAsker.read(step)
                case .requestAgeRange:
                    try? await Task.sleep(for: .seconds(AgeAssurance.settle))
                    // Something came up in the meantime (or anything is presented over the root, `anchor`):
                    // not asked; the next calm moment tries again (fresh ink has no such moment, so it looks
                    // again `quietAfterInk` later).
                    guard canAskAgeRangeNow, let anchor = AgeRangeAsker.anchor() else {
                        askAgeRangeAfterInkIfWriting()
                        return
                    }
                    AgeRangeAsker.askedThisLaunch = true
                    ageRangeAsking = true
                    await AgeRangeAsker.request(in: anchor)
                    ageRangeAsking = false
                }
            }
        }
    }

    /// Fresh ink is the one wait that no other moment ends (the pen just stops): look again `quietAfterInk`
    /// seconds later, and again while the person keeps writing. One wait at a time; the flag is not read again.
    private func askAgeRangeAfterInkIfWriting() {
        guard ageRangeInkWait == nil, ageRangeInkIsRecent else { return }
        ageRangeInkWait = Task { @MainActor in
            try? await Task.sleep(for: .seconds(AgeAssurance.quietAfterInk))
            ageRangeInkWait = nil
            askAgeRangeIfDue()
        }
    }

    /// A stroke ended (`lastInkChangeAt`) or began (`ageRangePenDownAt`) in the last `quietAfterInk` seconds.
    /// The touch counts too, so the sheet does not come while the first stroke after a pause is being
    /// written; a single stroke longer than `quietAfterInk` is not covered (docs/R1_2_2.md §12.2).
    private var ageRangeInkIsRecent: Bool {
        let now = Date()
        func recent(_ instant: Date?) -> Bool {
            instant.map { now.timeIntervalSince($0) < AgeAssurance.quietAfterInk } ?? false
        }
        return recent(lastInkChangeAt) || recent(ageRangePenDownAt)
    }

    private var canAskAgeRangeNow: Bool {
        AgeAssurance.canAskNow(active: UIApplication.shared.applicationState == .active, onboardingDone: onboardingDone,
                               sheetIsUp: sheetIsUp || flipCard.isShown, accountQuestion: showAccountChange, saveFailed: saveError != nil,
                               firstPaywallPending: firstPaywallPending, toastShowing: toast != nil,
                               inkRecently: ageRangeInkIsRecent)
    }

    // MARK: - The rating prompt (1.2.1, docs/R1_2_1.md §2)

    /// After ◀ ▶ from a page written on, a pause on the new page, then StoreKit's rating prompt when
    /// everything of §2.3 holds. Nothing in screenshot mode, the XCTest host or a sandbox build. 1.2.2
    /// (docs/R1_2_2.md §3.7): nor before this launch's age range steps are finished.
    private func scheduleReviewRequest(leftPageWithInk: Bool, lastInkChangeAt: Date?) {
        let instant = Date()
        guard reviewAllowedNow,
              AgeRangeAsker.finished,
              ReviewPrompt.isCalmMoment(leftPageWithInk: leftPageWithInk,
                                        secondsSinceInk: lastInkChangeAt.map { instant.timeIntervalSince($0) },
                                        secondsActive: instant.timeIntervalSince(activeSince)),
              ReviewPrompt.isDue(AppSettings.reviewRecord, today: DayKey(instant), version: Self.marketingVersion, access: access)
        else { return }
        reviewTask?.cancel()
        reviewTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(ReviewPrompt.pauseOnNewPage))
            let today = DayKey(Date())
            // A cancelled sleep returns at once, so the check is needed (like `schedulePinchHint`'s).
            guard !Task.isCancelled,
                  Self.reviewCanShowNow(active: UIApplication.shared.applicationState == .active, sheetIsUp: sheetIsUp || flipCard.isShown,
                                        accountQuestion: showAccountChange, saveFailed: saveError != nil,
                                        onboardingDone: onboardingDone, toastShowing: toast != nil),
                  ReviewPrompt.isDue(AppSettings.reviewRecord, today: today, version: Self.marketingVersion, access: access)
            else { return }
            // Recorded before the call: StoreKit never says whether it showed the prompt (Apple's sample
            // does the same).
            AppSettings.reviewRecord = ReviewPrompt.requested(AppSettings.reviewRecord, today: today, version: Self.marketingVersion)
            reviewRequestTrigger += 1
        }
    }

    /// The first day of use, once (`appear`). Nothing where the prompt is never asked for.
    private func noteReviewUse() {
        guard reviewAllowedNow else { return }
        let record = AppSettings.reviewRecord
        let next = ReviewPrompt.usedOn(record, today: DayKey(Date()))
        if next != record { AppSettings.reviewRecord = next }
    }

    /// A day with the person's own ink (`pageBinding`): written only when the record changes (the first
    /// change of a day), not on every stroke.
    private func noteReviewInk() {
        guard reviewAllowedNow else { return }
        let record = AppSettings.reviewRecord
        let next = ReviewPrompt.inkWritten(record, today: DayKey(Date()))
        if next != record { AppSettings.reviewRecord = next }
    }

    /// `reviewAllowedHere` for this process.
    private var reviewAllowedNow: Bool {
        Self.reviewAllowedHere(screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost, sandbox: InkTrace.isAvailable)
    }

    /// The rating prompt is asked for (and its record kept) only in an App Store build: not in screenshot
    /// mode (the CI's photos and the UI tests), not in the XCTest host, and not in a sandbox-receipt build
    /// (TestFlight, App Review, Xcode), where StoreKit shows nothing or would show it to the reviewer.
    static func reviewAllowedHere(screenshot: Bool, testHost: Bool, sandbox: Bool) -> Bool {
        !screenshot && !testHost && !sandbox
    }

    /// At the end of the pause: the app in front, no sheet (the settings, an event, the import, the export,
    /// the paywall, the onboarding), no account question, no save-failed alert (◀ ▶ saves the page it
    /// leaves, so a failure there would meet the prompt 2 s later), the onboarding done and no toast.
    static func reviewCanShowNow(active: Bool, sheetIsUp: Bool, accountQuestion: Bool, saveFailed: Bool,
                                 onboardingDone: Bool, toastShowing: Bool) -> Bool {
        active && !sheetIsUp && !accountQuestion && !saveFailed && onboardingDone && !toastShowing
    }

    /// The app's version (CFBundleShortVersionString, "1.2.1"): the prompt is asked for once per version.
    static var marketingVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? ""
    }

    // MARK: - Screenshot mode (M3b contract §5, M4 contract §6.6)

    private func showScreenshotSheet(_ sheet: ScreenshotMode.Sheet) {
        switch sheet {
        case .create:
            let month = ScreenshotMode.current?.month ?? YearMonth(year: focus.year, month: focus.month)
            openCreate(range: .allDay(ScreenshotMode.createDemoDay(for: month)), snapshot: nil, inkIds: [])
        case .edit:
            openEdit(eventId: ScreenshotMode.editDemoEventId)
        case .lasso:
            tool = .lasso
        case .settings, .sync, .info, .holidays, .weekStart:
            // All show the settings screen; the demo engine supplies 「同期済み」 and 「最後に同期」, `info`
            // (1.1) scrolls to 「情報」 with `StrokeCensus.demo(year:)`, and the settings open the picker of
            // the holidays or the question of the week start themselves (1.2, §7.4, §10.7).
            showSettings = true
        case .`import`:
            importPhase = .done(ScreenshotMode.importDemoOutcome, skipped: 0, isAppExport: false)
        case .paywall:
            // M5 contract §7.5: the trial-eligible sample over the month page.
            paywallReason = .firstLaunch
            showPaywall = true
        case .export:
            // M6 contract §3.5 / 0-6: the two choices as the reviewer sees them (nothing is written).
            exportPhase = .choose
        }
    }

    // MARK: - Saving

    /// Writes the page now (through the engine, which also queues it for iCloud) if it changed since
    /// the last save. 1.3 (docs/M7C_CONTRACT.md D3 の 7): `OnePageSession.saveNow`, the same lines (a failure
    /// comes back through `onSaveFailed` into `saveError`).
    private func saveNow() {
        paths.saveCurrent()
    }

    // MARK: - 1.4.5: ☁ and 「今すぐ同期」 (docs/R1_4_5_CONTRACT.md §3.4, §3.5)

    /// ☁ (0j-11, 0j-28): 設定 when there is nothing to sync with, only 「同期中…」 while the server said wait, nothing while a
    /// manual sync or a round trip that is not the pacer's runs, else one round trip now with a toast at its end.
    private func syncTapped() {
        askEventsForTap() // 1.5.1 (§3.1): the calendars asked once for every outcome, before the switch of 1.4.5
        switch ManualSync.tapAction(status: sync.snapshot.status, running: ManualSync.isRunning,
                                    pacerRound: ForegroundPacer.shared.roundRunning, serverWaiting: ServerWait.notBefore() != nil) {
        case .openSettings:
            showSettings = true
        case .ignore:
            break
        case .showStatus:
            let waiting = ManualSync.waitingToast()
            showToast(waiting.text, isError: waiting.isError)
        case .syncNow:
            Task { await manualSync(fromTap: true) }
        }
    }

    /// ☁ (`fromTap`) and 設定's 「今すぐ同期」: the pages saved, the calendars asked to fetch, one round trip (`ManualSync.run`,
    /// up to `ManualSync.limit`); the toast for ☁ only (設定 shows its status row). 「今すぐ同期」's way never reads the
    /// server's wait (0j-47).
    private func manualSync(fromTap: Bool) async {
        // 1.5.1 (§3.2, 0k-6): 「今すぐ同期」 where the ink cannot sync asks only for the calendars and stops here.
        guard EventFetchPacer.shared.manual(fromTap: fromTap, status: sync.snapshot.status, askOnly: model.refreshFromSources) else { return }
        let outcome = await ManualSync.run(save: saveNow, events: model.refreshFromSources, sync: sync,
                                           engineLive: SyncEngine.usesCloudKit, limit: ManualSync.limit,
                                           sleep: { try? await Task.sleep(for: .seconds($0)) })
        // 1.7 (docs/R1_7_CONTRACT.md §3.1 row 21, §3.7): 「今すぐ同期」 and ☁ also send the photos and PDFs again.
        Task { await MediaSync.shared.syncNow(.tap) }
        guard fromTap, let shown = ManualSync.toast(after: outcome) else { return }
        showToast(shown.text, isError: shown.isError)
    }

    /// 1.5.1 (docs/R1_5_1_CONTRACT.md §3.1, 0k-5): ☁'s ask for the calendars, exactly once for every outcome of the same
    /// `ManualSync.tapAction` the switch above reads (`EventFetchPacer.tapped`: itself for `.openSettings`, `.showStatus`
    /// and `.ignore`; `.syncNow` through `ManualSync.run`'s `events()`). Below `syncTapped` and `manualSync`, and without
    /// their words, so the reads of SyncWiringTests (W1) find theirs first.
    private func askEventsForTap() {
        let action = ManualSync.tapAction(status: sync.snapshot.status, running: ManualSync.isRunning,
                                          pacerRound: ForegroundPacer.shared.roundRunning, serverWaiting: ServerWait.notBefore() != nil)
        EventFetchPacer.shared.tapped(action, status: sync.snapshot.status, running: ManualSync.isRunning, ask: model.refreshFromSources)
    }
}

// MARK: - 1.3: the joined path (docs/M7C_CONTRACT.md §3.1, §3.5–§3.8, §3.10, §3.11, §3.14, §3.15; wave C §2, §7.3)

extension CalendarRootScreen {
    /// The desk alone (`.erasing`: 「消して始める」 waits for the engine, or a joined page waits for the window scene).
    var desk: some View {
        Color(uiColor: InkCanvasContainerView.deskColor)
    }

    /// The window's canvas (§2 table 2, HANDOFF 3): `span.layout`, a page of its virtual id (never written: the deltas go
    /// to the session's inbox), `.id(span.id)` (a shift keeps the canvas), the band's lu for every position (L9), the
    /// viewport paired with the window's version (L8), the points routed to the page under them, the notices per page
    /// (D21), the sheet that holds the shift, ◀ ▶ and the stops. The old `onStrokeBudget` / `onGrowthCapReached` stay
    /// connected (never called on this path, L1); no `inbox:` (L3), the default `sleep` / `clock`.
    func joinedCanvas(_ span: SpanSession, viewportWidth: CGFloat) -> some View {
        let smallScreen = Self.usesMinTapTarget(isPhone: UIDevice.current.userInterfaceIdiom == .phone, width: viewportWidth)
        let area = CGSize(width: viewportWidth, height: paperArea.height)
        let zoom = ScreenPaths.bandZoom(layout: span.layout, area: area, ratio: currentRatio, fit: currentFit)
        let start = ScreenPaths.bandStart(layout: span.layout, focusPageId: span.focusPageId, now: now, calendar: span.context.calendar,
                                          visibleWidth: ZoomPolicy.visibleWidth(kind, viewportWidth: viewportWidth, zoom: zoom))
        let selectionIds = ScreenPaths.windowSelection(ScreenshotMode.initialSelection(ScreenshotMode.current), focusPageId: span.focusPageId)
        return InkCanvasView(
            layout: span.layout,
            paper: paths.focusPaper ?? paper,
            tool: tool,
            allowFinger: allowFinger,
            page: .constant(InkPage(pageId: span.layout.pageId)),
            initialScrollY: start.y,
            initialScrollX: start.x,
            onTap: { joinedTap(at: $0, zoom: $1, smallScreen: smallScreen) },
            // L6: the canvas lays the window out again itself (`relayoutPages`); the screen opens nothing anew.
            onInkBoundsChanged: {},
            undoTrigger: undoTrigger,
            redoTrigger: redoTrigger,
            onPencilToggle: togglePencilTool,
            onHistoryChanged: historyChanged,
            onSelectionChange: selectionChanged,
            onEventRect: joinedEventRect,
            onEventPreview: { paths.span?.layout.previewRect(for: $0, now: now) },
            command: command,
            commandTrigger: commandTrigger,
            initialSelectionIds: selectionIds,
            onViewportChange: { paths.viewportArrived($0) },
            initialZoomRatio: currentRatio,
            // §3.12: `--screenshot-offset-x` (pages; +1 with `--screenshot-span-shift`) or `--screenshot-offset` (page lu),
            // in the band's lu.
            initialPaperOffset: ScreenPaths.shotPaperOffset(layout: span.layout, focusPageId: span.focusPageId,
                                                            pages: ScreenshotMode.current?.spanOpeningOffsetX,
                                                            offset: ScreenshotMode.current?.offset, viewportWidth: viewportWidth, zoom: zoom),
            // S6 (review S6-LT-1): 「今日」's rect only for the window it was made for; a window opened anew by an import, an
            // account answer or 「全て消す」 (none goes through `show`) opens as without it.
            revealRect: paths.revealRect(revealRect, for: span),
            revealTrigger: revealTrigger,
            doubleTapEnabled: kind != .day || tapWaitsForAStroke,
            onDoubleTap: joinedDoubleTap,
            onZoomRatioChange: { ratio in
                guard !ScreenshotMode.isActive else { return }
                AppSettings.setZoomRatio(ratio, for: kind)
            },
            onZoomingChange: { zooming in
                frozenLaneZoom = zooming ? shownViewport(width: viewportWidth).zoom : nil
                if zooming {
                    guide.close()
                    pinchBegan()
                }
            },
            readOnly: readOnly,
            onBlockedInput: blockedInput,
            tapLeavesPage: { point, zoom in
                guard let span = paths.span else { return false }
                return Self.leavesPage(ScreenPaths.tapTarget(layout: span.layout, point: point, zoom: zoom, smallScreen: smallScreen,
                                                             allowFinger: allowFinger, currentMonth: currentMonth))
            },
            onPenDown: {
                guide.close()
                penDown()
            },
            onEraseEnded: eraseEnded,
            onStrokeBudget: strokeBudgetReached,
            onGrowthCapReached: growthCapReached,
            bottomClearance: ToolbarLogic.paperBottomClearance(toolbarMode),
            span: span,
            onPageStrokeBudget: pageStrokeBudgetReached,
            onPageGrowthCapReached: pageGrowthCapReached,
            // C3-M4: screenshot mode's `--screenshot-span-shift` holds the shift until `span.release` is tapped.
            isSheetOpen: ScreenPaths.canvasSheetOpen(sheetIsUp: sheetIsUp, accountQuestion: showAccountChange,
                                                     saveFailed: saveError != nil, shiftHeld: paths.shiftHeld),
            slidePages: slidePages,
            slideTrigger: slideTrigger,
            onSpanStop: spanStopped,
            // 1.4.1 (§3.6, 0e-7): 等倍.
            zoomResetTrigger: zoomResetTrigger,
            // 1.4.1 (§16.3.4): as the one page's canvas (the same key per kind on both paths).
            initialFit: currentFit,
            onZoomFitChange: { fit in
                guard !ScreenshotMode.isActive else { return }
                AppSettings.setZoomFit(fit, for: kind)
            }
        )
        // 1.9: as the one page's, on the page the window opens on.
        .openingAt(MUT("S2") ? nil : startHourOpening(span.layout, focusPageId: span.focusPageId, zoom: zoom, width: viewportWidth))
        // 1.5 (§2.1, R4-1): as the one page's, on the window (band lu): the event `ScreenPaths.tapTarget` answers there.
        .withEvents(
            eventAt: { point, zoom in
                guard let span = paths.span else { return nil }
                return ScreenPaths.eventAt(layout: span.layout, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                           currentMonth: currentMonth)
            },
            eventPressMode: eventPressMode,
            onEventGesture: { eventDrag.handle($0) },
            eventSelection: eventMirror.selectionRect,
            holdForEvent: eventMirror.holdForEvent,
            eventSpoken: eventSpoken(layout: span.layout, events: span.events),
            makeEventElements: makeEventElements
        )
        // 1.8 (§2.1): as the one page's, on the window (band lu).
        .withRelief(reliefCanvas(smallScreen: smallScreen, joined: true))
        // 1.7 (§3.2, §3.5): as the one page's, on the window (band lu; each item on its owner page).
        .withItems(itemCanvas)
        .id(span.id)
        // §3.14: the guide at the top edge of the paper, right under the band.
        .overlay(alignment: .top) {
            SpanGuideView(model: guide)
        }
        .overlay(alignment: .topLeading) {
            GeometryReader { proxy in
                selectionMenu(in: CGRect(origin: .zero, size: proxy.size))
            }
        }
        // 1.7: the item's handles, ring and menu, as on the one page.
        .overlay(alignment: .topLeading) { PaperItemOverlayHook(controller: itemDrag) }
        // 1.5: the finger's overlay (§3.4–§3.6, §3.9), as on the one page.
        .overlay(alignment: .topLeading) { eventOverlay }
    }

    /// Screenshot mode's invisible elements of the joined pages (§3.12; the plan §4.3; C3-M4), like `l10n.state`: 1 × 1 pt
    /// and clear, in the accessibility tree only. `span.state` reads out the path, the window, its focus page and origin
    /// (band lu), its version, shifts, stops, the shift hold and the newest stroke (`ScreenPaths.stateLabel`); it takes no
    /// touch. `span.release` (with `--screenshot-span-shift`, 2 pt to the right) releases the hold at a tap. Nothing with
    /// 1.2.3's arguments alone (`ScreenPaths.reportsState`).
    @ViewBuilder
    var spanShotElements: some View {
        if paths.reportsShotState {
            HStack(alignment: .top, spacing: 1) {
                Color.clear
                    .frame(width: 1, height: 1)
                    .accessibilityElement()
                    .accessibilityIdentifier(ScreenPaths.stateIdentifier)
                    .accessibilityLabel(paths.stateLabel)
                    .allowsHitTesting(false)
                if ScreenshotMode.current?.spanShift == true {
                    Color.clear
                        .frame(width: 1, height: 1)
                        .contentShape(Rectangle())
                        .onTapGesture { paths.releaseShift() }
                        .accessibilityElement()
                        .accessibilityIdentifier(ScreenPaths.releaseIdentifier)
                        .accessibilityLabel(paths.shiftHeld ? "hold" : "released")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction { paths.releaseShift() }
                }
            }
        }
    }

    /// The root view's size with its safe area (C3-m11): the device of the next window; a joined page that waited opens.
    /// 1.4 (docs/M7D_CONTRACT.md §4.3, C2): on a phone's first launch the first page's kind is decided by the first measured
    /// size (`WindowClass.Opening`: the month in a wide window, else the week) and the page opens — now, or in `appear` when
    /// it comes later. Later sizes (a fold, an unfold, a turn) never change it.
    func noteWindowSize(_ proxy: GeometryProxy) {
        let insets = proxy.safeAreaInsets
        let size = CGSize(width: proxy.size.width + insets.leading + insets.trailing,
                          height: proxy.size.height + insets.top + insets.bottom)
        guard size != windowSize else { return }
        windowSize = size
        if opening.decided == nil {
            guard let decided = opening.windowSize(size) else { return }
            if appeared {
                show(kind: decided, focus: focus)
            } else {
                kind = decided
            }
            return
        }
        if appeared, paths.waitingForScene {
            show(kind: kind, focus: focus)
        }
    }

    /// The window's focus page moved while the paper slides (C3-m7): the screen's focus follows it, its weekday kept, so
    /// the title, a kind switch, ＋予定 and the export's title name the page in the middle. `remember` waits for the stop.
    /// 1.4.3 (review UX-3): through `ScreenPaths.carriedFocus`, the stop's rule, so after 「今日」 on a window of months today's
    /// month brings today mid-slide too (D1y: and on a window of years today's year).
    func spanFocusMoved() {
        guard let span = paths.span else { return }
        let next = paths.carriedFocus(focus, kind: kind, weekStart: weekStart, movedTo: span.focusDay)
        if next != focus { focus = next }
    }

    /// 設定 › ページ (§3.1, §3.14): screenshot mode keeps its setting in memory (`ScreenshotMode.pageSpan`, which the switch
    /// wrote before it told the screen); turning it on decides stage 2 anew; the page opens again on its path (`show` saves
    /// the one on the screen first).
    func pageSpanChanged(_ on: Bool) {
        if ScreenshotMode.isActive { paths.screenshotSpan = ScreenshotMode.pageSpan }
        paths.settingChanged(on)
        show(kind: kind, focus: focus)
    }

    /// The first-time guide once on the joined path when nothing is up or on its way (§3.14, review J2:
    /// `ScreenPaths.guideMayShow` — no sheet, no first paywall about to come, no account question up or waiting).
    /// 1.9: its words say that one can write on, so it comes only while that is so (`SpanGuideModel.canWrite`).
    func showSpanGuideIfCalm() {
        guide.canWrite = !readOnly
        guard paths.path == .joined,
              ScreenPaths.guideMayShow(sheetIsUp: sheetIsUp, firstPaywallPending: firstPaywallPending,
                                       accountQuestion: showAccountChange, accountChangePending: accountChangePending) else { return }
        guide.showIfDue(kind, joined: true, allowFinger: allowFinger)
    }

    /// After `show` opened a page: the guide once on the joined path when nothing is up (§3.14); off it, the guide goes.
    /// Screenshot mode's `--screenshot-span-guide one|two` shows the card for its photo on every window it opens (§3.12).
    func joinedOpened(_ opened: ScreenPaths.Opened) {
        if opened == .joined {
            if case .card(let finger)? = ScreenPaths.photoGuide(ScreenshotMode.current, kind: kind, allowFinger: allowFinger) {
                guide.showForPhoto(kind, allowFinger: finger)
            } else {
                // Review J2: on the next turn, so the account question `appear` asks right after `show` is seen first.
                Task { @MainActor in showSpanGuideIfCalm() }
            }
        } else {
            guide.dismiss()
        }
    }

    /// `onSpanStop` (§3.7, D20, C3-m6, C3-m7): the focus and `remember` (`ScreenPaths.stopped`), the week start's boundary
    /// as at `show`, a window that turned out too heavy opens on one page, and an ended visit is the rating prompt's ◀ ▶.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §3.7; the lead's decision of 11/28): the stop of 「今日」's slide on today's month or year
    /// hands the window's canvas the y-only request of today's cell once (`result.reveal`, as 「今日」's own `.reveal`): the
    /// canvas moves y only when the bottom of today's cell is off the screen.
    func spanStopped(_ stop: SpanSession.Stop) {
        let result = paths.stopped(stop, focus: focus, kind: kind, weekStart: weekStart, focusMoved: { focus = $0 }, boundary: {
            if pendingAdoption, let adopted = runWeekStartCheck(atBoundary: true) { switchWeekStart(to: adopted) }
        })
        if result.fallBack {
            show(kind: kind, focus: result.focus)
            return
        }
        if let rect = result.reveal {
            revealRect = rect
            revealTrigger += 1
        }
        guard let visit = result.visitEnded else { return }
        // 1.2.1 (docs/R1_2_1.md §2.4) on the joined path: the page left was written on, so the rating prompt may follow a
        // pause on the new page; the new page is a new visit.
        reviewTask?.cancel()
        reviewTask = nil
        inkChangedThisVisit = false
        lastInkChangeAt = nil
        scheduleReviewRequest(leftPageWithInk: visit.inkChanged, lastInkChangeAt: visit.lastInkChangeAt)
    }

    /// A finger's tap on the window (band lu): `handleTap` on the page under the point.
    func joinedTap(at point: CGPoint, zoom: CGFloat, smallScreen: Bool) {
        reviewTask?.cancel()
        guide.close()
        let target = paths.span.flatMap {
            ScreenPaths.tapTarget(layout: $0.layout, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                  currentMonth: currentMonth)
        }
        // 1.5 (§3.5): as `handleTap`.
        guard !eventDrag.tap(on: EventDragController.eventId(of: target)), let hit = target else { return }
        switch hit {
        case .allDayBar(let id), .timedChip(let id), .timedBox(let id):
            openEdit(eventId: id)
        case .moreChips(let day), .date(let day):
            showDay(day, tappedAt: point, zoom: zoom)
        }
    }

    /// A finger's double tap on the window: the day under it (`SpanLayout.dayAt`, the week's column; never on the day).
    func joinedDoubleTap(at point: CGPoint) {
        guard kind != .day, let day = paths.span?.layout.dayAt(point: point) else { return }
        // 1.9: the window's own zoom. `viewport` is the one page's and says 1 here: the other tap's dot, 2 pt away, was looked for where it is not, and stayed.
        showDay(day, tappedAt: point, zoom: shownViewport(width: paperArea.width).zoom, taps: 2)
    }

    /// The 予定 tool on the window: `eventRectFinished` on the page under the rect (D23: its centre's page; 24:00 and below
    /// on a day page refused there too). A new event's page is that page.
    func joinedEventRect(_ rect: CGRect, _ isTap: Bool) {
        guard let span = paths.span else { return }
        if isTap, let hit = span.layout.hit(at: CGPoint(x: rect.midX, y: rect.midY)) {
            switch hit {
            case .allDayBar(let id), .timedChip(let id), .timedBox(let id):
                openEdit(eventId: id)
                return
            case .moreChips, .date:
                break
            }
        }
        guard isAllowed(.createEvent) else { blocked(.createEvent); return }
        guard let made = ScreenPaths.newEvent(layout: span.layout, rect: rect, now: now) else { return }
        switch made.plan {
        case .refusedBelowDay:
            showToast(Self.eventBelowDayToast)
        case .create(let range):
            openCreate(range: range, snapshot: nil, inkIds: [], ownerPageId: made.pageId)
        }
    }

    /// 「予定にする」 on the window: the range on the page under the selection's centre, the picture from the real pages, the
    /// window names to erase while this window is the screen's.
    func convertJoinedSelection(_ selection: InkSelection, _ span: SpanSession) {
        guard let made = ScreenPaths.newEvent(layout: span.layout, rect: selection.bbox, now: now),
              case .create(let range) = made.plan else {
            showToast(Self.eventBelowDayToast)
            return
        }
        let picture = ScreenPaths.selectionPicture(selection.ids, in: span)
        // 1.4 (docs/M7D_CONTRACT.md §4.5): at the window's scale.
        let snapshot = InkSnapshot.render(strokes: picture.strokes, cells: picture.cells, scale: displayScale)
        openCreate(range: range, snapshot: snapshot, inkIds: selection.ids, ownerPageId: made.pageId, spanSessionId: span.id)
    }

    /// D21: the stroke budget of the page that owns the strokes (`strokeBudgetReached` per page).
    func pageStrokeBudgetReached(_ pageId: String, _ event: StrokeBudget.Event) {
        switch paths.pageStrokeBudget(pageId, event, now: Date()) {
        case .many?:
            showToast(Self.strokeBudgetManyToast, duration: Self.strokeBudgetNoticeDuration)
        case .full?:
            showToast(Self.strokeBudgetFullToast, isError: true)
        case nil:
            break
        }
    }

    /// D21: 「メモ欄はここまでです」 once per page of the window.
    func pageGrowthCapReached(_ pageId: String) {
        guard paths.pageGrowthCap(pageId) else { return }
        showToast(Self.growthCapToast)
    }
}

extension CalendarRootScreen {
    /// 1.3 (§3.1): the canvas of the path on the screen — 1.2.3's one page, the window of joined pages, or the desk alone.
    /// 1.4 (docs/M7D_CONTRACT.md §4.3): the desk alone until the first page's kind is decided (`opening`), so a phone's first
    /// launch never builds a week's canvas to replace it with the month's a moment later.
    @ViewBuilder
    func pathCanvas(viewportWidth: CGFloat) -> some View {
        if opening.decided == nil {
            desk
        } else {
            switch paths.path {
            case .onePage:
                canvas(viewportWidth: viewportWidth)
            case .joined:
                if let span = paths.span {
                    joinedCanvas(span, viewportWidth: viewportWidth)
                } else {
                    desk
                }
            case .erasing:
                desk
            }
        }
    }

    /// 1.3: what the two paths watch, on a clear view behind the column — the window's size (C3-m11: the device of a
    /// window; a joined page waits for it), the model's revision (C3-m8: the window reads its events again after the
    /// calendar changed, not after its own opening), the window's focus page (C3-m7: the title, a kind switch, ＋予定 and
    /// the export's title follow it) and the save-failure alert closing (the window's next failure tells again).
    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.8): also the UIWindow, for the Pencil's and the hinge's watchers (`PencilPhone.attach`;
    /// nothing on an iPad).
    func pathObservers(_ proxy: GeometryProxy) -> some View {
        Color.clear
            .background(PencilPhoneWindowReader { window in pencilPhone.attach(to: window, isPad: pencilPhone.isPad) })
            .onAppear { noteWindowSize(proxy) }
            .onChange(of: proxy.size) { noteWindowSize(proxy) }
            .onChange(of: model.revision) { paths.eventsChanged(revision: model.revision) }
            .onChange(of: paths.span?.focusIndex) { spanFocusMoved() }
            .onChange(of: saveError == nil) { if saveError == nil { paths.saveFailureNoticeClosed() } }
    }
}

// MARK: - 1.4.1: the open toolbar on four edges (docs/R1_4_1_CONTRACT.md §2.1, §4.3–§4.11, 0e-14–0e-22)

extension CalendarRootScreen {
    /// Screenshot mode's state element of the toolbar's edge (`paletteState`). The grip's own identifier is
    /// `PaletteGripView.identifier` ("toolbar.grip").
    static let paletteStateIdentifier = "palette.state"

    // MARK: Where the bar is

    /// The edge kept: screenshot mode's `@State` (§4.10), else this device's `toolbar.paletteEdge`.
    private var paletteStored: PaletteEdge {
        screenshotPaletteEdge ?? PaletteEdge(stored: paletteEdgeRaw)
    }

    /// The edge the bar is on: the kept one where the window allows it, else the bottom (§4.3, §4.10). The kept one is never
    /// overwritten by this, so a window widened again brings it back.
    private var paletteEdge: PaletteEdge {
        ToolbarLogic.effectiveEdge(stored: paletteStored, allowed: paletteAllowed)
    }

    /// The open bar has a grip: two edges or more are allowed (§4.5, `ToolbarLogic.showsGrip`). The dock and a peek never have
    /// one.
    private var paletteHasGrip: Bool {
        ToolbarLogic.showsGrip(toolbarMode, allowed: paletteAllowed)
    }

    /// 1.4.1's second rework (§17.2): the open bar has the 「動かす」 button, where it has the grip (`ToolbarLogic.showsMoveButton`).
    /// The third rework (§18.2): the peeking bar has it too (a tap only, `ToolbarLogic.moveButtonDrags`); the dock never.
    private var paletteHasMoveButton: Bool {
        ToolbarLogic.showsMoveButton(toolbarMode, allowed: paletteAllowed)
    }

    /// What a side slot takes from the paper column: 74 pt while the open bar is on the left or the right, else 0 (§4.4).
    private var paletteSideWidth: CGFloat {
        toolbarMode == .expanded && paletteEdge.isSide ? ToolbarLogic.sideSlotWidth : 0
    }

    /// The bar during a drag: 40 % in its slot, still open (§4.7, `ToolbarLogic.draggedBarOpacity`).
    private var paletteOpacity: Double {
        paletteDragging ? ToolbarLogic.draggedBarOpacity : 1
    }

    /// The bottom inset's spacing: 1.4's (the default while expanded, 0 otherwise) where the bottom is the only edge allowed;
    /// 0 with a grip (its 8 pt is the bar's own top padding, §4.5) and while the bar is on another edge (the inset is empty).
    private var bottomBarSpacing: CGFloat? {
        toolbarMode == .expanded && paletteEdge == .bottom && !paletteHasGrip ? nil : 0
    }

    // MARK: The slots (§4.4, §4.8, 0e-15, 0e-19)

    /// The top slot: the open bar 6 pt under the notices and 8 pt above the sticky heading, 12 pt from the sides (74 pt in
    /// all, `ToolbarLogic.topSlotHeight`), its grip across its lower edge; empty on every other edge and state.
    @ViewBuilder
    private var paletteTopSlot: some View {
        if toolbarMode == .expanded && paletteEdge == .top {
            toolbar(axis: .horizontal)
                .opacity(paletteOpacity)
                .padding(.horizontal, ToolbarLogic.sidePadding)
                .padding(.top, ToolbarLogic.bottomPadding)
                .padding(.bottom, ToolbarLogic.expandedBottomGap)
                .overlay(alignment: .bottom) {
                    if paletteHasGrip {
                        paletteGrip(.top)
                    }
                }
        }
    }

    /// A side slot: the upright bar (`ToolbarLogic.verticalBarWidth`) 6 pt from the window's side and 8 pt from the paper (74
    /// pt in all, `ToolbarLogic.sideSlotWidth`), as tall as the paper column but 6 pt above and below, its grip across its
    /// inner edge; empty on every other edge and state.
    @ViewBuilder
    private func paletteSideSlot(_ edge: PaletteEdge) -> some View {
        if toolbarMode == .expanded && paletteEdge == edge {
            let outer: Edge.Set = edge == .left ? .leading : .trailing
            let inner: Edge.Set = edge == .left ? .trailing : .leading
            toolbar(axis: .vertical)
                .opacity(paletteOpacity)
                .frame(width: ToolbarLogic.verticalBarWidth)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.vertical, ToolbarLogic.bottomPadding)
                .padding(outer, ToolbarLogic.sideSlotWidth - ToolbarLogic.verticalBarWidth - ToolbarLogic.expandedBottomGap)
                .padding(inner, ToolbarLogic.expandedBottomGap)
                .overlay(alignment: edge == .left ? .trailing : .leading) {
                    if paletteHasGrip {
                        paletteGrip(edge)
                    }
                }
        }
    }

    /// The bar peeking on the top or a side (§4.9, 0e-20): laid over the paper there as the bottom's peek is (the paper area
    /// does not change), and folded by the same table (`ToolbarLogic.step`: the pen, 「しまう」, the background). Nothing on
    /// the bottom (`arranged`'s overlay has it) or while not peeking. §18.2: its 「動かす」 (a tap only) opens the bar on the
    /// edge chosen (`paletteMoveChosen`, the table's `(.peek, .placementChosen)`).
    private func palettePeek(_ edge: PaletteEdge) -> some View {
        ZStack {
            if toolbarMode == .peek && paletteEdge == edge {
                if edge == .top {
                    toolbar(axis: .horizontal)
                        .padding(.horizontal, ToolbarLogic.sidePadding)
                        .padding(.top, ToolbarLogic.bottomPadding)
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    toolbar(axis: .vertical)
                        .frame(width: ToolbarLogic.verticalBarWidth)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.vertical, ToolbarLogic.bottomPadding)
                        .padding(edge == .left ? .leading : .trailing, ToolbarLogic.bottomPadding)
                        .transition(.move(edge: edge == .left ? .leading : .trailing).combined(with: .opacity))
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: toolbarMode)
    }

    // MARK: The grip (§4.5, §4.6, §4.11, 0e-16, 0e-17, 0e-22)

    /// The grip on the bar's edge that faces the middle of the screen: `PaletteGripView` (a pan of a finger, a trackpad or a
    /// mouse, never the Pencil, that begins only when `PalmWatch` says no Pencil touches the window or just lifted), 120 × 16
    /// pt across the bottom and the top bar's edge and 14 × 120 pt across a side bar's (`ToolbarLogic.gripSize`), inside the
    /// slot. The view draws the 36 × 5 mark over the bar's padding of `edge` and is VoiceOver's one element 「ツールバーを動かす」
    /// (`toolbar.grip`) with an action for each other allowed edge (`ToolbarLogic.moveTargets`), which calls
    /// `paletteMoveChosen` and posts `.layoutChanged`; Switch Control and Full Keyboard Access take the same actions. No
    /// SwiftUI accessibility modifier is added here (it would make a second element).
    private func paletteGrip(_ edge: PaletteEdge) -> some View {
        let size = ToolbarLogic.gripSize(for: edge)
        return PaletteGripView(
            mayBegin: { palmWatch.mayBegin(now: Date()) },
            onBegan: { paletteDragBegan(at: $0) },
            onChanged: { paletteDragMoved(to: $0, velocity: $1) },
            onEnded: { paletteDragEnded(at: $0, velocity: $1) },
            onCancelled: { paletteDragCancelled() },
            cancelTrigger: paletteDragCancel,
            edge: edge,
            moveTargets: ToolbarLogic.moveTargets(allowed: paletteAllowed, current: paletteEdge),
            onMove: { paletteMoveChosen($0) }
        )
        .frame(width: size.width, height: size.height)
    }

    // MARK: The 「動かす」 button (§17.2)

    /// The 「動かす」 button `ToolbarView` puts before 「しまう」 (`ToolbarView`'s `move:`), where the grip shows and (§18.2) on a
    /// peek; nil on every iPhone, in a window with the bottom alone and on the dock (their bar is 1.4's). On the open bar its
    /// drag is the grip's (the same palm rule, callbacks and cancel trigger); on a peek it never drags (`drags`,
    /// `ToolbarLogic.moveButtonDrags`). A tap opens the choice of edges (`paletteMenuShown`), whose choices and VoiceOver's
    /// actions are the grip's actions (`moveTargets`) and go through `paletteMoveButtonChose`.
    private var paletteMoveButton: PaletteMoveButtonView? {
        guard paletteHasMoveButton else { return nil }
        return PaletteMoveButtonView(
            mayBegin: { palmWatch.mayBegin(now: Date()) },
            onBegan: { paletteDragBegan(at: $0) },
            onChanged: { paletteDragMoved(to: $0, velocity: $1) },
            onEnded: { paletteDragEnded(at: $0, velocity: $1) },
            onCancelled: { paletteDragCancelled() },
            cancelTrigger: paletteDragCancel,
            allowed: paletteAllowed,
            current: paletteEdge,
            onMove: { paletteMoveButtonChose($0) },
            menuShown: $paletteMenuShown,
            drags: ToolbarLogic.moveButtonDrags(toolbarMode, allowed: paletteAllowed)
        )
    }

    /// A choice of the 「動かす」 button (its dialog or VoiceOver's action): VoiceOver's path (`paletteMoveChosen`), unless the
    /// button is gone or the edge is not one the window allows now (the choice of edges may still show it) — then nothing.
    /// §18.2: the choice of edges is closed first, so the bar laid out anew (a peek opened on its edge is another view) never
    /// finds it still asked for.
    private func paletteMoveButtonChose(_ edge: PaletteEdge) {
        if paletteMenuShown { paletteMenuShown = false }
        guard paletteHasMoveButton,
              let edge = PaletteMoveButtonView.choice(edge, allowed: paletteAllowed, current: paletteEdge) else { return }
        paletteMoveChosen(edge)
    }

    // MARK: A drag and a drop (§4.7, §4.9, §4.10, 0e-18, 0e-20, 0e-21)

    /// The grip's pan began (the window's points): the drag shows; nothing is laid out again until the drop.
    private func paletteDragBegan(at point: CGPoint) {
        guard paletteHasGrip else { return }
        paletteRoom.dragModel.current = PaletteDrag(finger: point, target: paletteEdge)
        if !paletteDragging { paletteDragging = true }
    }

    /// The finger moved: the puck follows it and the outline of the edge it would snap to is the strong one.
    private func paletteDragMoved(to point: CGPoint, velocity: CGVector) {
        guard paletteDragging, paletteRoom.dragModel.current?.finger != nil else { return }
        paletteRoom.dragModel.current = PaletteDrag(finger: point, target: paletteSnap(point, velocity: velocity))
    }

    /// The finger lifted: the bar goes to the edge `snapEdge` says in one transaction without animation, so the canvas sees
    /// one change of size, as at a turn; the puck and the outlines go with it. Never while a Pencil touches the window (§4.6:
    /// no re-layout under a pen that writes; the grip's start and `onPencilDown` already keep that, this is the last guard):
    /// the drag ends and nothing moves.
    private func paletteDragEnded(at point: CGPoint, velocity: CGVector) {
        guard paletteDragging, paletteRoom.dragModel.current?.finger != nil else { return }
        guard palmWatch.pencilsDown == 0 else {
            endPaletteDrag()
            return
        }
        let edge = paletteSnap(point, velocity: velocity)
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            endPaletteDrag()
            placePalette(on: edge)
        }
    }

    /// The edge a lift at `point` with `velocity` goes to, judged over the slots' column (the window's points): the screen
    /// inside its safe area from where the slots under the header begin, the column a drag's outlines are drawn in
    /// (`paletteDragColumn`, `ToolbarLogic.barFrame`), so the strong outline is where the bar goes.
    private func paletteSnap(_ point: CGPoint, velocity: CGVector) -> PaletteEdge {
        let screen = paletteRoom.screenFrame
        let column = Self.paletteDragColumn(size: screen.size, bodyTop: paletteBodyTop - screen.minY)
            .offsetBy(dx: screen.minX, dy: screen.minY)
        return ToolbarLogic.snapEdge(drop: point, velocity: velocity, frame: column, allowed: paletteAllowed, current: paletteEdge)
    }

    /// The pan was cancelled (by `cancelTrigger` or by UIKit): nothing moves and nothing is kept.
    private func paletteDragCancelled() {
        endPaletteDrag()
    }

    /// The puck and the outlines go; the bar is whole again.
    private func endPaletteDrag() {
        paletteRoom.dragModel.current = nil
        if paletteDragging { paletteDragging = false }
    }

    /// §4.6: cancels a running drag (the Pencil on the window, a pen-down, leaving the foreground, a new window size, a sheet).
    /// Writes nothing when none runs (screenshot mode's held look is not one), so `penDown` stays as quiet as before.
    private func cancelPaletteDrag() {
        guard paletteDragging, paletteRoom.dragModel.current?.finger != nil else { return }
        endPaletteDrag()
        paletteDragCancel += 1
    }

    /// VoiceOver's 「…へ移す」 (§4.11): kept as a drop is. The grip (`PaletteGripView`) then tells VoiceOver that the screen
    /// changed (`.layoutChanged`, on the next turn, after SwiftUI laid it out). Also the 「動かす」 button's choice (§17.2), on a
    /// peek too (§18.2): there `placePalette` keeps the edge and opens the bar on it, in this one transaction without
    /// animation, so the paper is laid out anew once.
    private func paletteMoveChosen(_ edge: PaletteEdge) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            placePalette(on: edge)
        }
    }

    /// A drop or a VoiceOver action chose `edge`: what `paletteDropped` keeps — in screenshot mode in this screen's `@State`.
    /// Then the table's step of the choice (§18.2, `toolbarEvent(.placementChosen)`): the open bar stays as it is (nothing
    /// written); a peek opens on the edge, `toolbar.collapsed` false (screenshot mode: the mode's `@State` only). The callers
    /// hold one transaction without animation around it.
    private func placePalette(on edge: PaletteEdge) {
        let drop = Self.paletteDropped(on: edge, mode: toolbarMode, stored: paletteStored, screenshot: ScreenshotMode.isActive)
        if ScreenshotMode.isActive {
            if let kept = drop.edge, kept != screenshotPaletteEdge { screenshotPaletteEdge = kept }
            if let dock = drop.dock, dock != screenshotEdge { screenshotEdge = dock }
        }
        toolbarEvent(.placementChosen)
    }

    /// What a drop or a VoiceOver action keeps.
    struct PaletteDrop: Equatable {
        /// The edge the bar goes to; nil when the toolbar's table keeps nothing (`storesPlacement` false: the dock).
        var edge: PaletteEdge?
        /// The folded toolbar's round button's corner that goes with it: a side's own (left: leading, right: trailing); nil on
        /// the top and the bottom, and for a drop on the stored edge, which leave the corner as it is.
        var dock: ToolbarEdge?
    }

    /// The toolbar's table decides first (`ToolbarLogic.step(mode, on: .placementChosen).storesPlacement`: the open bar and,
    /// since §18.2, a peek keep a place; the dock never). A drop on the stored edge (the 25 % dead zone, the bar snapping back)
    /// places nothing: it writes nothing and leaves the round button's corner as it is (§4.7: written when it differs; a corner
    /// moved by the long press since stays). Outside screenshot mode a new edge is then written (`AppSettings.paletteEdge`, which
    /// the screen's `@AppStorage` reads at once) and a side writes the round button's corner (`AppSettings.toolbarEdge`, §4.9;
    /// the last of that, the hand's setting and the button's long press wins). Screenshot mode writes neither (§4.10): the screen
    /// keeps the answer in its `@State`.
    static func paletteDropped(on edge: PaletteEdge, mode: ToolbarMode, stored: PaletteEdge, screenshot: Bool) -> PaletteDrop {
        guard ToolbarLogic.step(mode, on: .placementChosen).storesPlacement else { return PaletteDrop(edge: nil, dock: nil) }
        guard edge != stored else { return PaletteDrop(edge: edge, dock: nil) }
        let dock = edge.dockEdge
        if !screenshot {
            AppSettings.paletteEdge = edge
            if let dock { AppSettings.toolbarEdge = dock }
        }
        return PaletteDrop(edge: edge, dock: dock)
    }

    /// The slots' column of a drag (§4.7) in the coordinates of the screen inside its safe area (`size`, the bottom bar
    /// included) with the slots under the header beginning at `bodyTop`: the full width, from `bodyTop` (kept inside the
    /// screen) down to the bottom. `PaletteDragOverlay` draws each allowed edge's outline at `ToolbarLogic.barFrame(_:in:)` of it
    /// (the bottom is 1.4's bar, 12 pt from the sides and 6 pt above the bottom; the top 6 pt under `bodyTop`; a side 6 pt
    /// from its edge, from 6 pt under `bodyTop` to 6 pt above the bottom), and `paletteSnap` snaps over it.
    static func paletteDragColumn(size: CGSize, bodyTop: CGFloat) -> CGRect {
        let height = max(0, size.height)
        let top = min(max(0, bodyTop.isFinite ? bodyTop : 0), height)
        return CGRect(x: 0, y: top, width: max(0, size.width), height: height - top)
    }

    // MARK: What the screen watches for the edges (§4.3, §4.6)

    /// On a clear view behind the column (as `pathObservers`): the window for `PalmWatch`, the column's width and the window's
    /// size for `allowedEdges`, and the moments that cancel a running drag — a new window size, a sheet (this view's own
    /// `.onChange(of: sheetIsUp)`, beside `sheetsChanged`), leaving the foreground — or end it (the grip gone).
    private func paletteObservers(_ proxy: GeometryProxy) -> some View {
        Color.clear
            .background(PencilPhoneWindowReader { window in paletteWindowArrived(window) })
            .onAppear { notePaletteColumn(proxy) }
            .onChange(of: proxy.size) { notePaletteColumn(proxy) }
            .onChange(of: windowSize) { cancelPaletteDrag() }
            .onChange(of: sheetIsUp) {
                if sheetIsUp { cancelPaletteDrag() }
            }
            .onChange(of: scenePhase) {
                if scenePhase != .active { cancelPaletteDrag() }
            }
            .onChange(of: paletteHasGrip) {
                if !paletteHasGrip { endPaletteDrag() }
            }
            // §17.2, §18.2: the 「動かす」 button's choice of edges goes with the button — the open bar folded, a peek folded by
            // the pen, 「しまう」 or the background, a window narrowed to one edge (the grip does not change during a peek).
            .onChange(of: paletteHasMoveButton) {
                if !paletteHasMoveButton, paletteMenuShown { paletteMenuShown = false }
            }
            .onChange(of: paletteAllowed) {
                updatePalmWatch()
                logPalette()
            }
            .onChange(of: paletteEdge) { logPalette() }
    }

    /// The window's size with its safe area (as `noteWindowSize`) and the screen column's width.
    private func notePaletteColumn(_ proxy: GeometryProxy) {
        let insets = proxy.safeAreaInsets
        paletteRoom.windowSize = CGSize(width: proxy.size.width + insets.leading + insets.trailing,
                                        height: proxy.size.height + insets.top + insets.bottom)
        paletteRoom.column = proxy.size.width
        updatePaletteAllowed()
    }

    /// The paper column's height (the sticky heading, the band and the canvas) as it is with the bar on a side: what the top
    /// slot or the bottom bar takes now is added back, so the answer does not depend on the edge the bar is on.
    private func notePaperColumn(_ height: CGFloat) {
        let barAcross = toolbarMode == .expanded && (paletteEdge == .top || paletteEdge == .bottom)
        paletteRoom.paperColumnHeight = height + (barAcross ? ToolbarLogic.topSlotHeight : 0)
        updatePaletteAllowed()
    }

    /// Where the slots under the header begin (the window's points), for a drag's outlines.
    private func notePaletteBodyTop(_ top: CGFloat) {
        if top != paletteBodyTop { paletteBodyTop = top }
    }

    /// `ToolbarLogic.allowedEdges` for what was measured; `isPad` is the screen's (`pencilPhone.isPad`: every iPhone, the Duo
    /// too, keeps the bottom alone).
    private func updatePaletteAllowed() {
        let room = paletteRoom
        let allowed = ToolbarLogic.allowedEdges(isPad: pencilPhone.isPad, windowSize: room.windowSize, column: room.column,
                                                paperColumnHeight: room.paperColumnHeight)
        if allowed != paletteAllowed { paletteAllowed = allowed }
    }

    private func paletteWindowArrived(_ window: UIWindow) {
        paletteRoom.window = window
        updatePalmWatch()
    }

    /// `PalmWatch` on the window while the grip can show (two edges or more), off it otherwise (§4.6): `follow` attaches it
    /// again only for another window.
    private func updatePalmWatch() {
        palmWatch.follow(window: paletteRoom.window, allowed: paletteAllowed)
    }

    /// DEBUG builds and screenshot mode: the edge and the edges allowed, whenever they change (`paletteLogLine`).
    private func logPalette() {
        #if !DEBUG
        guard ScreenshotMode.isActive else { return }
        #endif
        NSLog("%@", Self.paletteLogLine(paletteEdge, allowed: paletteAllowed))
    }

    /// 「toolbar: palette=<辺> allowed=<辺,…>」 (§4.10, §7.2): the edge the bar is on and the edges the window allows, beside 1.4's
    /// `toolbar: paperArea=` line (whose form does not change).
    static func paletteLogLine(_ edge: PaletteEdge, allowed: [PaletteEdge]) -> String {
        "toolbar: palette=\(edge.rawValue) allowed=\(allowed.map(\.rawValue).joined(separator: ","))"
    }

    /// Screenshot mode's `palette.state` for the UI tests (with `--screenshot-palette` or `--screenshot-palette-drag` only), as
    /// `l10n.state`: 1 × 1 pt, clear, in the accessibility tree only, taking no touch.
    @ViewBuilder
    private var paletteState: some View {
        if let shot = ScreenshotMode.current, shot.palette != nil || shot.paletteDrag != nil {
            Color.clear
                .frame(width: 1, height: 1)
                .accessibilityElement()
                .accessibilityIdentifier(Self.paletteStateIdentifier)
                .accessibilityLabel(Self.paletteStateLabel(edge: paletteEdge, stored: paletteStored, allowed: paletteAllowed,
                                                          grip: paletteHasGrip, dragging: paletteDragging,
                                                          areaChanges: paletteRoom.areaChanges, area: paperArea))
                .allowsHitTesting(false)
                .padding(.leading, 4)
        }
    }

    /// `edge=<辺>;stored=<辺>;allowed=<辺,…>;grip=on|off;drag=on|off;areas=<n>;area=<幅>x<高さ>`: `areas` counts the paper
    /// area's changes since the launch (`updatePaperArea`, the `toolbar: paperArea=` lines), so a test sees a drop change it once.
    static func paletteStateLabel(edge: PaletteEdge, stored: PaletteEdge, allowed: [PaletteEdge], grip: Bool, dragging: Bool,
                                  areaChanges: Int, area: CGSize) -> String {
        ["edge=\(edge.rawValue)", "stored=\(stored.rawValue)", "allowed=\(allowed.map(\.rawValue).joined(separator: ","))",
         "grip=\(grip ? "on" : "off")", "drag=\(dragging ? "on" : "off")", "areas=\(areaChanges)",
         "area=\(logNumber(area.width))x\(logNumber(area.height))"].joined(separator: ";")
    }
}

/// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.3, §4.6, §4.7): what `CalendarRootScreen` measures for the toolbar's edges and its drag,
/// outside SwiftUI's state (writing it draws nothing): the edges allowed (`paletteAllowed`) and the drag's look are state.
@MainActor
final class PaletteRoom {
    /// `allowedEdges`' input: the window's size with its safe area, the screen column's width, and the paper column's height
    /// with the bar on a side (zero until measured).
    var windowSize: CGSize = .zero
    var column: CGFloat = 0
    var paperColumnHeight: CGFloat = 0
    /// The screen inside its safe area, the bottom bar included, in the window's points: with the slots' top, `snapEdge`'s
    /// frame (`paletteDragColumn`).
    var screenFrame: CGRect = .zero
    /// The paper area's changes since the launch (screenshot mode's `palette.state`).
    var areaChanges = 0
    /// The window the screen is in (`PalmWatch` follows it).
    weak var window: UIWindow?
    /// A running drag's finger and target, which only `PaletteDragLayer` watches.
    let dragModel = PaletteDragModel()
}

/// 1.4.1 (§4.7): a running drag of the toolbar's grip (`PaletteDragLayer` watches it; the screen does not).
@MainActor
final class PaletteDragModel: ObservableObject {
    @Published var current: PaletteDrag?
}

/// 1.4.1 (§4.7): where the finger is (the window's points, as `PaletteGripView` reports it; nil in screenshot mode's held look
/// of `--screenshot-palette-drag`, the puck over the target's slot) and the edge the bar would go to if it lifted now.
struct PaletteDrag: Equatable {
    var finger: CGPoint?
    var target: PaletteEdge
}

/// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.7, 0e-18): the layer over the whole screen inside its safe area (the bottom bar included)
/// that shows a drag of the toolbar's grip with `PaletteDragOverlay`: the round puck with the tool's mark 40 pt above the
/// finger, the outline of the bar on each allowed edge, the target's stronger. It takes no touch, and it alone watches the drag
/// (`PaletteDragModel`), so a moving finger draws this layer only. It converts the grip's window points into its own and
/// hands the overlay the slots' column (`CalendarRootScreen.paletteDragColumn`); screenshot mode's held look (no finger) puts
/// the finger in the middle of the target's bar, so the puck rides 40 pt above it. It also measures the screen's frame in the
/// window's points for `ToolbarLogic.snapEdge` (`PaletteRoom.screenFrame`).
struct PaletteDragLayer: View {
    @ObservedObject var model: PaletteDragModel
    let room: PaletteRoom
    var tool: CanvasTool
    var allowed: [PaletteEdge]
    /// Where the slots under the header begin (the window's points).
    var bodyTop: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            ZStack {
                if let drag = model.current {
                    let column = CalendarRootScreen.paletteDragColumn(size: proxy.size, bodyTop: bodyTop - frame.minY)
                    let held = ToolbarLogic.barFrame(drag.target, in: column)
                    let finger = drag.finger.map { CGPoint(x: $0.x - frame.minX, y: $0.y - frame.minY) }
                        ?? CGPoint(x: held.midX, y: held.midY)
                    PaletteDragOverlay(finger: finger, tool: tool, column: column, allowed: allowed, target: drag.target)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear { room.screenFrame = proxy.frame(in: .global) }
            .onChange(of: frame) { room.screenFrame = proxy.frame(in: .global) }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - 1.5: the finger on the events (docs/R1_5_CONTRACT.md §2 (the S row), §2.1, §3.2–§3.14, §8.1 D1c)

extension CalendarRootScreen {
    /// When the controller reads the layout again (`feedEventLayout`): another path, another window, a window composed anew
    /// (its `windowVersion` moves with every new layout). The one page's new paper comes through `relayout`.
    private struct EventLayoutKey: Equatable {
        var path: ScreenPaths.Path
        var span: String?
        var version: Int?
    }

    /// The canvas's long press (§3.2, 0i-49): off under a sheet, the settings, the account question or a question of the
    /// finger's own, with the lasso or the 予定 tool, a lasso selection, the eraser while 「指でも書く」 is on; on while read only
    /// (「開く」 stays, §3.9). The auto scroll's edges leave out the folded round button and a peeking bar (§3.4). 1.8: off under a
    /// card, not under one that goes back (`FlipCardState.stopsPress`).
    private var eventPressMode: EventPressMode {
        let card = flipCard.state.stopsPress(pencilWrites: pencilRecency.pencilWrites(within: EventPress.palmHold))
        return EventDragController.pressMode(covered: sheetIsUp || showAccountChange || eventMirror.asking || card, overlayTool: tool.isOverlayTool,
                                             lassoSelection: selection != nil, eraser: tool.isEraser, allowFinger: allowFinger,
                                             hidden: EventDragController.hiddenInsets(mode: toolbarMode, edge: paletteEdge))
    }

    /// The finger's overlay over a canvas (§3.4–§3.6, §3.9), in the canvas's own coordinates; screenshot mode's `events.state`
    /// with `--screenshot-event-writes` only (`model.demoEventState`, nil otherwise).
    private var eventOverlay: some View {
        EventDragOverlay(controller: eventDrag, words: EventDragWords.current, eventState: model.demoEventState)
    }

    /// VoiceOver's items of the events on the paper (§3.14): none in screenshot mode (the XCUI tree stays 1.4.4's, 0i-24) and
    /// none while VoiceOver is off (each event's facts are read once per reload of the events for its actions, which only
    /// VoiceOver uses). `events`: the one page's under "", the window's by page id (`SpanSession.events`).
    private func eventSpoken(layout: any PageLayout, events: [String: [LayoutEvent]]) -> [EventSpokenItem] {
        guard voiceOverOn, !ScreenshotMode.isActive else { return [] }
        let drag = eventDrag
        if let span = layout as? SpanLayout {
            return EventAccessibility.items(for: span, events: events, refusal: { drag.refusal(of: $0) }, moves: drag.features.spokenMoves)
        }
        return EventAccessibility.items(for: layout, events: events.values.flatMap { $0 }, refusal: { drag.refusal(of: $0) },
                                        moves: drag.features.spokenMoves)
    }

    /// The canvas's `makeEventElements` (R4-13, §3.14): V's elements, every action of which goes the finger's own way (the
    /// lead's path (b), docs/R1_5.md D1b: `EventDragController.perform` — the recurring question, read only's gate, the toast
    /// with 「取り消す」, 「削除」 through its confirmation); 「開く」 is also named as an action.
    private var makeEventElements: ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement] {
        let eventDrag = eventDrag
        return { items, zoom, canvas in
            EventAccessibility.elements(items, zoom: zoom, container: canvas, openName: L.text("event.menu.open")) { id, action in
                eventDrag.perform(action, eventId: id)
            }
        }
    }

    /// What the finger on the events watches, on a clear view behind the column (as `pathObservers`): the controller's own state
    /// the canvas and the toolbar take (`EventDragWatch` → `eventMirror`), its model, effects and settings at the appearance,
    /// the window's layout, read only and 「指でも書く」, and the tool, a sheet and the account question, which put back what
    /// floats and clear the selection (§3.2, §3.12).
    private func eventObservers() -> some View {
        EventDragWatch(controller: eventDrag) { eventMirror = $0 }
            .onAppear { eventAppear() }
            .onChange(of: EventLayoutKey(path: paths.path, span: paths.span?.id, version: paths.span?.windowVersion)) { feedEventLayout() }
            .onChange(of: readOnly) { eventDrag.readOnly = readOnly }
            .onChange(of: allowFinger) {
                // 「指でも書く」 is a button of the toolbar (§3.6, §3.12): as `toolbarEvent`.
                eventDrag.cancelForScreen()
                eventDrag.allowFinger = allowFinger
            }
            .onChange(of: tool) { eventDrag.cancelForScreen(.tool) }
            .onChange(of: sheetIsUp) {
                if sheetIsUp { eventDrag.cancelForScreen(.sheet) }
            }
            .onChange(of: showAccountChange) {
                if showAccountChange { eventDrag.cancelForScreen(.sheet) }
            }
    }

    /// The controller's model (the writes), settings and effects, once the screen is there; screenshot mode's photo of the
    /// finger (`--screenshot-drag`, §6.5, 0i-24), which the controller builds once the layout shows its page and its event.
    private func eventAppear() {
        eventDrag.model = EventWriteWatch(model) // 1.5.1 (§3.3): the finger's writes, watched (the pacer's `write`, the log)
        eventDrag.readOnly = readOnly
        eventDrag.allowFinger = allowFinger
        eventDrag.onEffect = { eventEffect($0) }
        feedEventLayout()
        if let shot = ScreenshotMode.current?.drag {
            eventDrag.showForPhoto(shot, eventId: Self.eventPhotoSample)
        }
    }

    /// The demo event the photos of the finger show (§6.5): 歯科, Wednesday 10/7 14:00–15:00 of the demo month (the week's,
    /// the day's and the month's; U's EventDragUITests press the same one, docs/R1_5.md S0'').
    static let eventPhotoSample = "demo-26"

    /// How long a toast of a photo of the finger stays (s; the `undo` photo's 「取り消す」): longer than the photo's wait for a
    /// settled canvas, which may outlast the probe's 20 s.
    static let eventPhotoToastDuration: TimeInterval = 120

    /// The layout the controller reads (docs/R1_5.md S0'': the screen's, never the canvas's own): the window's on the joined
    /// path, else the one page's.
    private func feedEventLayout() {
        if paths.path == .joined, let span = paths.span {
            eventDrag.layout = span.layout
        } else {
            eventDrag.layout = layout
        }
        paths.windowFed(.events)
    }

    /// What the controller asks the screen to do (`EventDragEffect`).
    private func eventEffect(_ effect: EventDragEffect) {
        // 1.7 (§3.1 row 15): an event's write kept its undo frame: the item's goes (one frame at a time).
        if case .toast(_, .some) = effect { itemDrag.eventKeptUndo() }
        switch effect {
        case .openEditor(let eventId):
            openEdit(eventId: eventId)
        case .openCreate(let range, let ownerPageId):
            openCreate(range: range, snapshot: nil, inkIds: [], ownerPageId: ownerPageId)
        case .removeStrokes(let ids):
            send(.removeStrokes(ids))
        case .blocked(let action):
            blocked(action)
        case .toast(let notice, let undo):
            EventFetchLog.shared.fingerToast(notice) // 1.5.1 (§3.3, §3.6): its `event write` line and its mark
            showEventToast(notice, undo: undo)
        case .trace(let mark):
            InkTrace.note(mark)
        }
    }

    /// A toast of the finger (§3.4, §3.11): with the undo frame's id, the button 「取り消す」 (`ToastAction`'s id is the frame's)
    /// for `ToastView.actionDuration`; else 3 s, an error 6 s. The UI tests' probe keeps every toast 20 s, as `showToast`; a
    /// photo of the finger (`--screenshot-drag`) `eventPhotoToastDuration`.
    private func showEventToast(_ notice: EventDragNotice, undo: UUID?) {
        let action = undo.map { ToastAction(title: L.text("toast.event.undo"), id: $0) }
        let message = ToastMessage(text: notice.text, isError: notice.isError, action: action)
        toast = message
        toastTask?.cancel()
        let shown = ScreenshotMode.current?.drag != nil ? Self.eventPhotoToastDuration
            : ScreenshotMode.current?.probe == true ? ScreenshotMode.probeToastDuration : ToastView.shownDuration(message)
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(shown))
            if Task.isCancelled { return }
            if toast?.id == message.id { toast = nil }
        }
    }

    /// 「取り消す」 of a toast: the toast goes (the button is used once) and the frame it was shown for is undone.
    private func eventToastAction(_ message: ToastMessage) {
        guard let frameId = message.action?.id else { return }
        if toast?.id == message.id { toast = nil }
        eventDrag.undoFromToast(frameId)
        itemDrag.undoFromToast(frameId) // 1.7: or the item's frame (each takes only its own id)
    }
}

extension InkCanvasView {
    /// 1.5 (docs/R1_5_CONTRACT.md §2.1, R4-1): the canvas's event arguments, set on the value the screen made. They are the
    /// memberwise init's last parameters (after `onZoomFitChange`), but both calls must still end at `onZoomFitChange`, as
    /// 1.4.1's frozen ZoomFitWiringTests reads them (tools/span/TESTS_1_4_1.sha256), so the screen sets them here; without
    /// this the canvas keeps their defaults (1.4.4's canvas).
    func withEvents(eventAt: @escaping (CGPoint, CGFloat) -> EventHit?, eventPressMode: EventPressMode,
                    onEventGesture: @escaping (EventGesture) -> Void, eventSelection: CGRect?, holdForEvent: Bool,
                    eventSpoken: [EventSpokenItem],
                    makeEventElements: @escaping ([EventSpokenItem], CGFloat, UIView) -> [UIAccessibilityElement]) -> InkCanvasView {
        var canvas = self
        canvas.eventAt = eventAt
        canvas.eventPressMode = eventPressMode
        canvas.onEventGesture = onEventGesture
        canvas.eventSelection = eventSelection
        canvas.holdForEvent = holdForEvent
        canvas.eventSpoken = eventSpoken
        canvas.makeEventElements = makeEventElements
        return canvas
    }
}

// MARK: - 1.7: the items (docs/R1_7_CONTRACT.md §2.1, §3.1–§3.7)

extension CalendarRootScreen {
    /// When the items' controller and the board read the pages again (`feedItems`): another path, another window, a window
    /// composed anew, the one page's page or its version (a remote change, an edit, an import, an erase).
    private struct ItemFeedKey: Equatable {
        var path: ScreenPaths.Path
        var span: String?
        var version: Int?
        var pageId: String
        var updatedAt: Int
        /// The one page's items' bottom in the week's and the day's free memo (`PaperItemsGrowth.extraItemsBottom`): when it
        /// changes the paper is laid out again (§3.3: the memo as deep as its items, as the PDF's).
        var itemsBottom: CGFloat?
    }

    /// The canvas's item arguments (`InkCanvasView.withItems`, after `withEvents`).
    private var itemCanvas: PaperItemCanvasWiring {
        PaperItemCanvasWiring(items: itemDrag, events: eventDrag, selection: itemMirror.selectionRect, holding: itemMirror.active,
                              covered: itemMirror.presenting,
                              speaks: itemsSpeak, readOnly: readOnly, arrivals: itemArrivals)
    }

    /// The items' elements are made (`PaperItemCanvasWiring.speaks`).
    private var itemsSpeak: Bool {
        PaperItemCanvasWiring.speaks(voiceOver: voiceOverOn, screenshot: ScreenshotMode.isActive, itemShot: ScreenshotMode.items != nil)
    }

    /// What the items' controller watches (as `eventObservers`), and the items' sheets (`PaperItemSheetsHook`).
    private func itemObservers() -> some View {
        PaperItemWatch(controller: itemDrag) { itemMirror = $0 }
            .onAppear { itemAppear() }
            .onChange(of: ItemFeedKey(path: paths.path, span: paths.span?.id, version: paths.span?.windowVersion,
                                      pageId: onePage.page.pageId, updatedAt: onePage.page.updatedAt,
                                      itemsBottom: PaperItemsGrowth.extraItemsBottom(of: onePage.page, kind: kind))) { old, new in
                if paths.path == .onePage, old.pageId == new.pageId, old.itemsBottom != new.itemsBottom {
                    relayout()
                } else {
                    feedItems()
                }
            }
            .onChange(of: readOnly) { itemDrag.readOnly = readOnly }
            .onReceive(NotificationCenter.default.publisher(for: PaperItemImages.didArrive)) { _ in
                if itemsSpeak { itemArrivals &+= 1 }
            }
            .onChange(of: allowFinger) { itemDrag.leaveForScreen() }
            .onChange(of: tool) { itemDrag.leaveForScreen() }
            .onChange(of: sheetIsUp) {
                if sheetIsUp { itemDrag.leaveForScreen() }
            }
            .onChange(of: showAccountChange) {
                if showAccountChange { itemDrag.leaveForScreen() }
            }
            .onChange(of: flipCard.isShown) {
                if flipCard.isShown { itemDrag.leaveForScreen() } // 1.8: a card lies over the paper as a sheet does
            }
            .modifier(PaperItemSheetsHook(controller: itemDrag))
            // 1.7 (§3.1 rows 2 and 3, L287 12): 「貼る」's pickers on this view, which stays while they are up.
            .background {
                Color.clear
                    .pastePickers(shown: $pasteShown, room: { itemDrag.pasteRoom() }, onPicking: { itemDrag.pickBegan() },
                                  onPicked: { pastePicked($0) },
                                  onFailed: { showToast(PasteMenuLogic.failureText($0), isError: true) })
                    .id(pasteHost)
            }
            .modifier(MediaExportPresenter(phase: $mediaExportPhase))
    }

    /// The items' controller wired once the screen is there: the pages through the paths (the window's slot or the one page,
    /// §3.5), where a paste goes, its effects.
    private func itemAppear() {
        ScreenshotItems.prepareAtLaunch() // 1.7 (§3.15): the set's bodies before the paper asks for them; nothing in normal use
        itemDrag.attach()
        itemDrag.readOnly = readOnly
        itemDrag.page = { paths.itemPage($0) }
        itemDrag.applyEdit = { pageId, edit in paths.applyLocalItemEdit(pageId: pageId, edit) }
        itemDrag.pasteTarget = { itemPasteTarget() }
        itemDrag.tappedAgain = { [pencilRecency] in pencilRecency.tappedAgain }
        itemDrag.tapsMarks = { [pencilRecency] in pencilRecency.marks(ofTapAt: $0, zoom: $1) }
        itemDrag.tapFollowsALine = { [pencilRecency] in pencilRecency.snapshot().followsALine }
        itemDrag.whenNoStrokeFollows = { tapWaitsForAStroke ? pencilRecency.whenNoStrokeFollows($0) : $0() }
        itemDrag.onLeave = { [pencilRecency] in pencilRecency.dropWaiting() }
        itemDrag.onDotsGone = { [reliefLive] in reliefLive.strokesGone.send($0) }
        itemDrag.onEffect = { itemEffect($0) }
        reliefItemAppear() // 1.8 integration glue (§3.1 row 14, §3.8): 「この日の中身」, the label of a page that is not open
        feedItems()
        if let shot = ScreenshotMode.items { showItemShot(shot) }
    }

    /// Screenshot mode's `--screenshot-items` (§3.15, `ScreenshotItems`): once the paper is laid out, the month's first photo
    /// selected (`selected`), the PDF's page chooser (`pdf-pages`), the label sheet (`label-sheet`) or the settings (`settings`).
    private func showItemShot(_ shot: ScreenshotMode.ItemShot) {
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            itemDrag.showForScreenshot(selected: ScreenshotItems.selectedItemId(shot), chooser: ScreenshotItems.chooserItemId(shot),
                                       labelSheet: shot == .labelSheet)
            if shot.opensSettings { showSettings = true }
        }
    }

    /// The layout the items' controller reads (the window's on the joined path, else the one page's, as the events'), and the
    /// items of the pages the paper shows on the board (`PaperItemsBoard`, which the paper draws).
    private func feedItems() {
        feedEarlyMarks() // 1.9: what lies above the start hour, with the events and the items of the same pages
        if paths.path == .joined, let span = paths.span {
            itemDrag.layout = span.layout
            for page in span.layout.pages where span.isRead(page.pageId) {
                if let held = span.page(page.pageId) { PaperItemsBoard.shared.set(page: held) }
            }
        } else {
            itemDrag.layout = layout
            PaperItemsBoard.shared.set(page: onePage.page)
        }
        paths.windowFed(.items)
    }

    /// Where a paste goes (§3.5): the heading's page, the paper seen and the zoom — the canvas on the screen's (`PaperSeen`: its
    /// x and its y, a scrolled day or week page included); before a canvas is laid out, the viewport's x and the page's top
    /// (the viewport has no y), the paper area's height.
    private func itemPasteTarget() -> PaperItemPasteTarget? {
        guard !pageId.isEmpty else { return nil }
        if let seen = PaperSeen.onScreen() {
            return PaperItemPasteTarget(pageId: pageId, visible: seen.visible, zoom: seen.zoom)
        }
        let shown = viewport.width > 0 ? viewport : PaperViewport.initial(kind, viewportWidth: paperArea.width)
        let zoom = shown.zoom.isFinite && shown.zoom > 0 ? shown.zoom : 1
        let height = paperArea.height > 0 ? paperArea.height : shown.width
        let visible = CGRect(x: shown.offsetX / zoom, y: 0, width: shown.width / zoom, height: height / zoom)
        return PaperItemPasteTarget(pageId: pageId, visible: visible, zoom: zoom)
    }

    /// 「貼る」 (`ToolbarView`'s `paste:`, §3.12): a press asks the items' controller (read only, the year page and a full
    /// page refuse with their toast or the purchase, `pastePress`); once the menu has gone, 「文字の札」 opens the label sheet,
    /// 「写真」「ファイル」 their picker (`pasteShown`, `PastePickers`).
    private var pasteMenuButton: PasteMenuButton {
        let drag = itemDrag
        return PasteMenuButton(press: {
            // The button was reached, so no picker covers it: one still asked for never came up.
            if pasteShown != nil {
                pasteShown = nil
                pasteHost += 1
            }
            return drag.pastePress()
        }, onRefused: { _ in }, onChoose: { pasteChosen($0) }, busy: itemMirror.pasteBusy)
    }

    /// Each waits until the menu has gone (`sheetGap`, and what a busy device needs more): a sheet asked for while the menu
    /// still closes may not come up.
    private func pasteChosen(_ choice: PasteChoice) {
        Task { @MainActor in
            await PasteMenuButton.menuHasGone(least: Self.sheetGap)
            if choice == .label {
                itemDrag.newLabel()
            } else {
                pasteShown = choice
            }
        }
    }

    /// What a picker handed over (L287 12): the photos as the picker's own copies (`.picker`, no 50 MB limit), the file of the
    /// file picker (`.file`: a PDF or a picture), each to the items' controller, which places them (§3.5).
    private func pastePicked(_ pick: PastePick) {
        switch pick {
        case .photos(let files, let skipped, let failed):
            itemDrag.pastePictures(files.map(\.url), origin: .picker, copy: false, pickerSkipped: skipped, pickerFailed: failed)
        case .file(let file):
            itemDrag.pasteFile(file.url)
        }
    }

    /// The settings' 「写真と PDF」 (§3.11): this device's media from the store's table, iCloud in use or not.
    private var mediaSettings: MediaSettingsModel {
        MediaSettingsModel(summary: MediaStore.shared.summary(), usesICloud: !MediaSync.isLocalOnly(sync.snapshot.status))
    }

    /// 「写真と PDF を書き出す」 (§3.11): the settings close, then the zip of every body the pages point at (the ones not here
    /// fetched first, the person asked) goes to the share sheet (`MediaExportSheet`).
    private func openMediaExport() {
        showSettings = false
        let store = sync.store
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            mediaExportPhase = .building
            let pages = store.allPageIds().map { store.load($0) }
            do {
                let outcome = try await MediaExport.export(pages: pages, store: MediaStore.shared,
                                                           fetch: { await MediaSync.shared.fetchBody(sha: $0, userAsked: true) })
                if mediaExportPhase != nil { mediaExportPhase = .done(outcome) }
            } catch {
                guard mediaExportPhase != nil else { return }
                mediaExportPhase = ExportSheet.failureText(error).map { .failed($0) }
            }
        }
    }

    /// What the items' controller asks the screen to do (`PaperItemEffect`).
    private func itemEffect(_ effect: PaperItemEffect) {
        switch effect {
        case .toast(let text, let isError, let undo):
            showItemToast(text, isError: isError, undo: undo)
        case .blocked(let action):
            blocked(action)
        case .pageEdited(let page):
            MediaSync.shared.pageEdited(page)
        case .keptUndo:
            // One frame at a time (§3.1 row 15): the item's write is the newer, the event's frame goes.
            eventDrag.discardUndo()
        case .removeStrokes(let ids):
            send(.removeStrokes(ids))
        }
    }

    /// An item's toast; `undo`: its 「取り消す」 (`eventToastAction` hands the frame to both controllers).
    private func showItemToast(_ text: String, isError: Bool, undo: UUID?) {
        let action = undo.map { ToastAction(title: L.text("toast.event.undo"), id: $0) }
        let message = ToastMessage(text: text, isError: isError, action: action)
        toast = message
        toastTask?.cancel()
        let shown = ScreenshotMode.current?.probe == true ? ScreenshotMode.probeToastDuration : ToastView.shownDuration(message)
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(shown))
            if Task.isCancelled { return }
            if toast?.id == message.id { toast = nil }
        }
    }

    /// The media's wiring at `appear` (§3.6, §3.7, L287 6): the paper's pictures come from the media store (its one decoded
    /// cache), and every page iCloud brings or deletes is told to `MediaSync` before the screen's own handling (set just
    /// before this, so it is wrapped once per `appear`).
    private func mediaAppear() {
        PaperItemImages.source = MediaStore.shared
        let updated = sync.onRemoteUpdate
        sync.onRemoteUpdate = { page in
            MediaSync.shared.pageArrived(page)
            updated?(page)
        }
        let deleted = sync.onRemoteDelete
        sync.onRemoteDelete = { pageId in
            MediaSync.shared.pageDeleted(pageId)
            PaperItemsBoard.shared.set(pageId: pageId, items: [])
            deleted?(pageId)
        }
    }

    /// The PDF's items (§3.1 row 20, L287 7): the page the export draws (the joined focus page or the one page), with their
    /// pictures, waited for before `exportPDF`.
    private func loadExportItems(into builder: ExportBuilder) async {
        if let joined = paths.pdfInput() {
            await builder.loadItems(page: joined.page, layout: joined.paper.layout, source: PaperItemImages.source)
        } else {
            await builder.loadItems(page: onePage.page, layout: paper.layout, source: PaperItemImages.source)
        }
    }
}

// MARK: - 1.8: the relief's wiring (docs/R1_8_CONTRACT.md §2 (the F rows), §2.1, §3.1–§3.5; role F)

extension CalendarRootScreen {
    /// The canvas's relief (`InkCanvasView.withRelief`, between the events and the items) on the one page (`joined` false) or on
    /// the window (band lu). The paper's relief (`paperRelief`) is `reliefStyle`'s: nil while 「立体のマス」 is off; the taps open the
    /// cards whatever the setting says (§3.14: タップでカードを開くのは設定と別).
    func reliefCanvas(smallScreen: Bool, joined: Bool) -> ReliefCanvasWiring {
        let onPage: () -> (any PageLayout)? = joined ? { paths.span?.layout } : { layout }
        let eventAt: (CGPoint, CGFloat) -> EventHit? = { point, zoom in
            if joined {
                guard let span = paths.span else { return nil }
                return ScreenPaths.eventAt(layout: span.layout, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                           currentMonth: currentMonth)
            }
            return EventDragController.eventHit(target: Self.tapTarget(layout: layout, point: point, zoom: zoom, smallScreen: smallScreen,
                                                                       allowFinger: allowFinger, currentMonth: currentMonth),
                                                layout: layout, point: point)
        }
        return ReliefCanvasWiring(
            paperRelief: reliefStyle(joined: joined),
            slabAt: { point, zoom in
                guard let page = onPage() else { return nil }
                let slab = ReliefTap.slab(layout: page, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                          currentMonth: currentMonth, days: reliefDays(joined: joined), event: eventAt(point, zoom),
                                          placed: itemDrag.placements())
                flipCard.anchor = (point, zoom, slab.map(Self.reliefSubject), ProcessInfo.processInfo.systemUptime)
                return slab
            },
            liftMode: ReliefCanvasWiring.liftMode(readOnly: readOnly, allowFinger: allowFinger, covered: reliefCovered,
                                                  itemSelected: itemMirror.selectionRect != nil),
            onLift: { reliefLifted($0, joined: joined) },
            target: { point, zoom in
                guard let page = onPage() else { return .paper }
                let target = ReliefTap.target(layout: page, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                                              currentMonth: currentMonth, event: eventAt(point, zoom), placed: itemDrag.placements(),
                                              days: pressDays.days(ofTapAt: pencilRecency.tapBegan) ?? reliefDays(joined: joined),
                                              selecting: reliefSelecting, recency: pencilRecency.snapshot(), readOnly: readOnly,
                                              onlyWaits: kind == .day && tapWaitsForAStroke)
                if flipCard.anchor?.paper != point { flipCard.anchor = (point, zoom, nil, ProcessInfo.processInfo.systemUptime) }
                return target
            },
            open: { reliefOpen($0, joined: joined) },
            keepsDot: { lateStroke != nil },
            // §3.15 (role Y): VoiceOver's days of the month and the year.
            daySpoken: reliefDaySpoken(joined: joined),
            makeDayElements: { items, zoom, canvas in
                DayAccessibility.elements(items, zoom: zoom, container: canvas) { reliefDaySpoke($0, $1, from: $2, joined: joined) }
            }
        )
    }

    /// 1.8 (§3.12, §3.14; role S): the one value the paper, the band and the heading draw their relief from, of the window's pages
    /// (`joined`) or the one page's; nil while 「立体のマス」 is off (1.7's flat look), before anything is read.
    private func reliefStyle(joined: Bool) -> ReliefStyle? {
        reliefPaper.style(now: now) {
            let span = joined ? paths.span : nil
            let index = ReliefDayIndex.shared
            return ReliefPaperInput(kind: kind, layouts: span?.layout.pages ?? [layout],
                                    ink: span.map { span in span.layout.pages.compactMap { span.page($0.pageId) } } ?? [onePage.page],
                                    events: span?.events ?? ["": model.events], table: index.isBuilt ? index.table : nil,
                                    weekStart: weekStart, notes: model.reliefNotes, own: { model.reliefFacts(layoutIds: $0) })
        }
    }

    // MARK: VoiceOver's days (§3.15, role Y; `DayAccessibility`)

    private var reliefDaysSpeak: Bool {
        DayAccessibility.speaks(voiceOver: voiceOverOn, switchControl: switchControlOn,
                                screenshot: ScreenshotMode.isActive)
    }

    /// The days' entries of the canvas (the month and the year; none while VoiceOver is off).
    private func reliefDaySpoken(joined: Bool) -> [EventSpokenItem] {
        guard reliefDaysSpeak, let page = joined ? paths.span?.layout : layout else { return [] }
        let cells = DayAccessibility.cells(page)
        return DayAccessibility.items(cells, contents: reliefDayContents(Set(cells.map(\.day)), joined: joined))
    }

    /// The heading's dates of the week and the day (nil while VoiceOver is off).
    private var reliefSpokenHeader: DaySpokenHeader? {
        let joined = paths.path != .onePage
        guard reliefDaysSpeak, kind == .week || kind == .day, let page = joined ? paths.span?.layout : layout else { return nil }
        let labels = ((page as? SpanLayout)?.pages ?? [page]).flatMap(\.dateLabels)
        let names = DaySpokenHeader.names(labels, contents: reliefDayContents(Set(labels.map(\.day)), joined: joined),
                                          early: startHourEarlyDays(of: page), hour: StartHourSettingsSection.name(StartHourChoice.current)) // 1.9
        return DaySpokenHeader(names: names, offersPage: kind != .day || joined) { day, action in
            _ = reliefDaySpoke(day, action, from: headerSwipe.dateFrames.first { $0.day == day }?.frame, joined: joined)
        }
    }

    /// What `days` hold (the canvas's events and pages, the year's timed events, the other pages from the day index).
    private func reliefDayContents(_ days: Set<DayKey>, joined: Bool) -> [DayKey: DaySpokenContents] {
        let index = ReliefDayIndex.shared
        let events = (joined ? paths.span : nil).map { $0.events.values.flatMap { $0 } } ?? model.events
        return DayAccessibility.contents(of: days, events: ReliefPaperInput.countedEvents(events, kind: kind),
                                         yearTimed: kind == .year ? model.reliefNotes.yearTimed().mapValues(\.count) : [:],
                                         openPages: paths.openPages,
                                         table: index.isBuilt ? index.table : nil, weekStart: weekStart)
    }

    /// VoiceOver's action on a day: its card (as a finger's tap on its slab) or its page; nothing under a card or a sheet. A
    /// selection goes first (the finger's tap clears it).
    private func reliefDaySpoke(_ day: DayKey, _ action: DaySpokenAction, from: CGRect?, joined: Bool) -> Bool {
        guard !reliefCovered else { return false }
        eventDrag.cancelForScreen()
        itemDrag.leaveForScreen()
        switch action {
        case .card:
            reviewTask?.cancel()
            let subject = ReliefCardSubject.day(day, pressed: nil)
            return flipCard.open(ReliefCardOpening(subject: subject, source: .other, from: from,
                                                   steps: reliefSteps(for: subject, joined: joined)))
        case .page:
            show(kind: .day, focus: day)
            return true
        }
    }

    /// Something lies over the paper (a sheet, the account question, a question of the finger's, a card).
    private var reliefCovered: Bool {
        sheetIsUp || showAccountChange || eventMirror.asking || flipCard.isShown
    }

    /// An event or an item is selected, or its menu is up: a tap only clears it (1.7's R2, R3).
    private var reliefSelecting: Bool {
        eventDrag.selection != nil || eventDrag.menu != nil || itemDrag.selection != nil || itemDrag.menu != nil
    }

    /// Which days hold contents (events, handwriting, items) on the canvas's pages. The other pages' handwriting and items
    /// (`ReliefDayIndex`, role D) join here at the integration.
    /// `every`: many days are asked (the card's steps), so the pages are read once for all of them.
    private func reliefDays(joined: Bool, every: Bool = false) -> ReliefDayMap {
        // The days whose slabs are drawn are counted already (§3.12: a slab where the day holds something).
        if let drawn = reliefStyle(joined: joined) { return ReliefDayMap(drawn: drawn) }
        let events: [LayoutEvent]
        let pages: [InkPage]
        if joined, let span = paths.span {
            events = span.events.values.flatMap { $0 }
            pages = span.layout.pages.compactMap { span.page($0.pageId) }
        } else {
            events = model.events
            pages = [onePage.page]
        }
        // 1.8 integration glue (r18-w-int2, §3.6 ロ, §3.12): the other pages' handwriting and items of the day from the day
        // index's table once it is built (the open pages are counted from their sessions, the unsaved lines included).
        let index = ReliefDayIndex.shared
        let table = index.isBuilt ? index.table : nil
        let open = Set(pages.map(\.pageId))
        let weekStart = weekStart
        // 1.8 (role S, §3.12): a day of the year page with timed events only is a slab too (its events are not in `events`).
        let yearTimed = kind == .year ? model.reliefNotes.yearTimed() : [:]
        if every {
            let held = ReliefDayMap.every(events: events, pages: pages, table: table, weekStart: weekStart)
            return ReliefDayMap { yearTimed[$0] != nil || held.hasContents($0) }
        }
        return ReliefDayMap { day in
            if yearTimed[day] != nil { return true }
            if !DayContents.make(day: day.description, events: events, pages: pages).isEmpty { return true }
            guard let other = table?.day(day, weekStart: weekStart, excluding: open) else { return false }
            return !other.inkPageIds.isEmpty || other.items > 0
        }
    }

    static func reliefSubject(_ slab: ReliefSlab) -> ReliefCardSubject {
        switch slab.kind {
        case .event(let id): return .event(id)
        case .day(let day, let pressed): return .day(day, pressed: pressed)
        }
    }

    /// `ReliefCanvasWiring.open`: an event's or a day's card (true), nothing after the Pencil, a hold or a double tap (true);
    /// anything else is the screen's tap as before (false).
    private func reliefOpen(_ target: ReliefTarget, joined: Bool) -> Bool {
        if target.opensCard, lateStroke != nil {
            // 1.9: the dot goes when no stroke turns the card back (`openReliefCard`). One came before this tap was told (a busy device): the
            // hand writes.
            if pencilRecency.nextTouchIsHere {
                pencilRecency.strokeGoesOn()
                return true
            }
        // The dot of this very tap that PencilKit has not handed over yet (the day page; a busy device): it goes when it comes (§3.2).
        } else if target.opensCard, let tap = flipCard.anchor,
           PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil {
            itemDrag.takeLateDot(at: tap.paper, zoom: tap.zoom, marks: pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom))
        }
        switch target {
        case .quiet:
            return true
        case .event(let id):
            reviewTask?.cancel()
            openReliefCard(.event(id), source: .box, joined: joined)
            return true
        case .daySlab(let day, let pressed):
            reviewTask?.cancel()
            openReliefCard(.day(day, pressed: pressed), source: .slab, joined: joined)
            return true
        case .item, .dateLabel, .paper:
            return false
        }
    }

    /// A bar of the all-day band (`onBarTap`): the event's card (an event selected or its menu up: the tap only clears it, as
    /// the paper's); nothing while the Pencil writes or right after it (§3.2). From the middle (the band tells no frame of the bar).
    private func reliefOpenBar(_ eventId: String) {
        guard !pencilRecency.pencilWrites(within: ReliefNumbers.pencilQuiet), !eventDrag.tap(on: eventId) else { return paths.bandInk.takeTapsDot() }
        Self.openBar(ReliefCardOpening(subject: .event(eventId), source: .bar, from: nil,
                                       steps: reliefSteps(for: .event(eventId), joined: paths.path != .onePage)),
                     late: lateStroke, on: flipCard, ink: paths.bandInk, recency: pencilRecency)
    }

    /// 1.9: a bar's card and the dot of the tap that opens it (static: the tests run it as the screen does). `late`: a finger writes, and its next
    /// stroke may turn the card back; one that came before the tap was told (a busy device) opens none.
    static func openBar(_ opening: ReliefCardOpening, late: LateStroke?, on card: FlipCardController, ink: BandInkModel, recency: PencilRecency) {
        let dot = ink.tapsDot
        if late == nil {
            ink.take(dot)
        } else if recency.nextTouchIsHere {
            return recency.strokeGoesOn()
        }
        card.open(opening, late: late) { wasATap in
            // The second tap may have come through the card: its dot too.
            if wasATap { ink.take(dot, again: recency.lateStroke != late) { recency.marks(ofTapAt: $0, zoom: $1) } } else { recency.strokeGoesOn() }
        }
    }

    /// Hold then up on a slab (§3.3): at the arm the slab rises (its card's face is made under the resting finger), it tilts
    /// with the finger, sits down when nothing opens, and the card opens when it flips.
    private func reliefLifted(_ event: ReliefLiftEvent, joined: Bool) {
        switch event {
        case .armed(let slab):
            // With 「立体のマス」 off the paper is flat: no slab rises from it (the card still opens at the flip).
            flipCard.liftArmed(Self.reliefSubject(slab), at: reliefStyle(joined: joined) == nil ? nil : reliefWindowRect(of: slab.paperRect))
        case .tilted(_, let progress):
            flipCard.liftTilted(progress)
        case .settled:
            flipCard.liftEnded(springs: true)
        case .cancelled:
            flipCard.liftEnded(springs: false)
        case .flipped(let slab):
            openReliefCard(Self.reliefSubject(slab), source: .lift, joined: joined, paperRect: slab.paperRect)
        }
    }

    /// Opens `subject`'s card from its slab on the screen (the canvas's last point and the finger's place on the window).
    private func openReliefCard(_ subject: ReliefCardSubject, source: ReliefCardSource, joined: Bool, paperRect: CGRect? = nil) {
        let tap = flipCard.anchor
        let rect = paperRect ?? tap.flatMap { reliefSlabRect(at: $0.paper, zoom: $0.zoom, joined: joined) }
        // 1.9: when the tap came down (two taps in one place: the first), for its dot.
        let (began, touches) = pencilRecency.tapsBegan, marks = tap.map { pencilRecency.marks(ofTapAt: $0.paper, zoom: $0.zoom) }
        flipCard.open(ReliefCardOpening(subject: subject, source: source, from: rect.flatMap { reliefWindowRect(of: $0) },
                                        steps: reliefSteps(for: subject, joined: joined)), tap: reliefTapsMarks(), late: lateStroke) { [itemDrag, pencilRecency] wasATap in
            guard wasATap else { return pencilRecency.strokeGoesOn() }
            // The second one may have come through the card: its dot too.
            let now = pencilRecency.tapsBegan
            if let tap, now.touches > touches { flipCard.tap?.marks = pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom) }
            if let tap {
                itemDrag.takeTapsDot(at: tap.paper, zoom: tap.zoom, since: pencilRecency.uptime() - began + 0.1, touches: now.time == began ? now.touches : touches,
                                     marks: now.touches > touches ? pencilRecency.marks(ofTapAt: tap.paper, zoom: tap.zoom) : marks)
            }
        }
    }

    /// 1.9: the tap told now, at the canvas's last point, as the card that it opens knows it; nil: the finger writes nothing.
    private func reliefTapsMarks() -> TapsMarks? {
        guard PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil else { return nil }
        return flipCard.anchor.map { TapsMarks(point: $0.paper, zoom: $0.zoom, marks: pencilRecency.marks(ofTapAt: $0.paper, zoom: $0.zoom)) }
    }

    /// A slab's rect (paper lu) on the window (pt): from the canvas's last point and the finger's place (nil: not known).
    private func reliefWindowRect(of rect: CGRect) -> CGRect? {
        guard let anchor = flipCard.anchor, let window = pencilRecency.lastFingerDown else { return nil }
        return ReliefCardOpening.windowRect(of: rect, paperPoint: anchor.paper, windowPoint: window, zoom: anchor.zoom)
    }

    /// The slab a lifted finger tapped when the canvas asked nothing at its touch-down (hold then up is off: 「指でも書く」, read
    /// only, an item selected; §3.4): the paper's point under it from the canvas on the screen, and the tap's own answer (it moves
    /// `flipCard.anchor` there).
    private func reliefTapped(at point: CGPoint, in window: UIWindow) -> ReliefCardSubject? {
        guard !reliefCovered, !reliefSelecting else { return nil }
        if tapWaitsForAStroke, let bar = BandInkContainer.bar(at: point, in: window) { return .event(bar.eventId) }
        guard let place = ReliefPaperPlace.paperPoint(at: point, in: window) else { return nil }
        let smallScreen = Self.usesMinTapTarget(isPhone: UIDevice.current.userInterfaceIdiom == .phone, width: viewport.width)
        switch reliefCanvas(smallScreen: smallScreen, joined: paths.path != .onePage).target(place.point, place.zoom) {
        case .event(let id): return .event(id)
        case .daySlab(let day, let pressed): return .day(day, pressed: pressed)
        case .quiet, .item, .dateLabel, .paper: return nil
        }
    }

    /// 1.8 int3 (§3.4 「板の沈み」): the slab that sinks under a finger at `point` (window pt): one whose card a tap there opens, on a
    /// paper that lies still. None with 「立体のマス」 off (no slab is drawn) and while the tap would only clear a selection.
    private func reliefSinks(at point: CGPoint, in window: UIWindow) -> ReliefSinkPlace? {
        let joined = paths.path != .onePage
        guard !reliefToolTakesFingers,
              ReliefSink.may(drawn: reliefStyle(joined: joined) != nil, covered: reliefCovered, selecting: reliefSelecting),
              ReliefPaperPlace.rests(in: window) else { return nil }
        // 1.9: a bar whose tap waits for the next stroke is pressed in at once too.
        if tapWaitsForAStroke, let bar = BandInkContainer.bar(at: point, in: window) {
            return ReliefSinkPlace(subject: .event(bar.eventId), rect: bar.rect, corner: AllDayBandView.barCorner)
        }
        guard let place = ReliefPaperPlace.paperPoint(at: point, in: window) else { return nil }
        guard let page: any PageLayout = joined ? paths.span?.layout : layout else { return nil }
        let smallScreen = Self.usesMinTapTarget(isPhone: UIDevice.current.userInterfaceIdiom == .phone, width: viewport.width)
        let days = reliefDays(joined: joined)
        guard ReliefTap.relief(layout: page, point: place.point, zoom: place.zoom, smallScreen: smallScreen, allowFinger: allowFinger,
                               currentMonth: currentMonth, event: nil, placed: itemDrag.placements(), days: days).opensCard,
              let slab = ReliefTap.slab(layout: page, point: place.point, zoom: place.zoom, smallScreen: smallScreen,
                                        allowFinger: allowFinger, currentMonth: currentMonth, days: days),
              let rect = ReliefCardOpening.windowRect(of: slab.paperRect, paperPoint: place.point, windowPoint: point, zoom: place.zoom),
              let shown = ReliefPaperPlace.shown(rect, in: window) else { return nil }
        return ReliefSinkPlace(subject: Self.reliefSubject(slab), rect: shown.rect, cut: shown.cut)
    }

    /// Where `subject`'s slab shows whole on the window (pt) while the paper lies still under nothing; nil otherwise.
    private func reliefPlace(of subject: ReliefCardSubject, in window: UIWindow) -> CGRect? {
        let page: (any PageLayout)? = paths.path != .onePage ? paths.span?.layout : layout
        guard !reliefCovered, !reliefSelecting, ReliefPaperPlace.rests(in: window), let page else { return nil }
        return ReliefPaperPlace.whole(ReliefTap.slabRects(of: subject, layout: page), in: window)
    }

    /// Where `subject`'s slabs show now (window pt): on the paper, or its day's date in the heading of the week and the day (0r-103).
    private func reliefSlabPlaces(of subject: ReliefCardSubject, in window: UIWindow) -> [ReliefSlabPlace] {
        if case .day(let day, _) = subject, kind == .week || kind == .day {
            return headerSwipe.dateFrames.filter { $0.day == day }.map { reliefHeaderPlace($0.frame, of: day) }
                .filter { window.bounds.contains(CGPoint(x: $0.rect.midX, y: $0.rect.midY)) }
        }
        guard let page: any PageLayout = paths.path != .onePage ? paths.span?.layout : layout else { return [] }
        return ReliefPaperPlace.places(of: ReliefTap.slabRects(of: subject, layout: page), corner: flipCard.corner(), in: window)
    }

    /// The slab of `day`'s date in the heading, whose cell is `frame`: the date's own slab turns; the heading around it stays.
    private func reliefHeaderPlace(_ frame: CGRect, of day: DayKey) -> ReliefSlabPlace {
        guard (reliefStyle(joined: paths.path != .onePage)?.dayLevels[day] ?? .flat) != .flat else { return ReliefSlabPlace(rect: frame) }
        return ReliefSlabPlace(rect: frame.insetBy(dx: ReliefHeaderSlab.margin, dy: ReliefHeaderSlab.margin),
                               corner: ReliefHeaderSlab.corner(small: frame.width < ReliefHeading.smallSlab))
    }

    /// 1.9 (§3.2): a finger that writes with the pen or the marker may make its next stroke in a moment. So its tap waits for a second touch on
    /// the day's page and on the bars of the all-day row too, where a double tap goes nowhere, as long as on the week (UIKit's 0.35 s). Not
    /// with VoiceOver or Switch Control: their taps are commands.
    var tapWaitsForAStroke: Bool {
        PaperItemRouting.inkWait(tool: tool, allowFinger: allowFinger, readOnly: readOnly, doubleTap: false) != nil && !voiceOverOn && !switchControlOn
    }

    /// 1.9: the last tap, when the next stroke of a writing finger may still turn its card back (nil for a pointer's click too).
    private var lateStroke: LateStroke? { tapWaitsForAStroke ? pencilRecency.lateStroke : nil }

    /// The tool in the hand takes the fingers' taps (the canvas's own rule: the lasso and 予定 while 「指でも書く」 is on): no card
    /// opens, so no slab sinks and nothing is built ahead.
    private var reliefToolTakesFingers: Bool { tool.isOverlayTool && allowFinger && !readOnly }

    /// The slab's rect under a paper point (nil: none there).
    private func reliefSlabRect(at point: CGPoint, zoom: CGFloat, joined: Bool) -> CGRect? {
        guard let page = joined ? paths.span?.layout : layout else { return nil }
        let smallScreen = Self.usesMinTapTarget(isPhone: UIDevice.current.userInterfaceIdiom == .phone, width: viewport.width)
        return ReliefTap.slab(layout: page, point: point, zoom: zoom, smallScreen: smallScreen, allowFinger: false,
                              currentMonth: currentMonth, days: .init { _ in true })?.paperRect
    }

    /// The card's neighbours (§3.5 「2 / 7」): an event's, the page's timed events in order; a day's, the page's days with
    /// contents in order.
    private func reliefSteps(for subject: ReliefCardSubject, joined: Bool) -> [ReliefCardSubject] {
        guard let page = joined ? paths.span?.layout : layout else { return [] }
        switch subject {
        case .event: return ReliefSteps.events(of: page)
        case .day: return ReliefSteps.days(of: page, holding: reliefDays(joined: joined, every: true))
        }
    }

    /// What closes the card at once (docs/R1_8_CONTRACT.md §3.4 止める時): another page or window (the erase-all reopen too,
    /// whose canvas is new) and the account switch (G4's kind). Read only keeps it (one may look, §3.5).
    func reliefObservers() -> some View {
        Color.clear
            .onChange(of: ReliefPageKey(path: paths.path, span: paths.span?.id, canvas: canvasIdentity)) { flipCard.closeNow() }
            .onChange(of: showAccountChange) {
                if showAccountChange { flipCard.closeNow() }
            }
            // The header's swipe is off while the paper is covered and in the screenshots (§3.3).
            .onChange(of: reliefCovered, initial: true) { headerSwipe.isEnabled = !reliefCovered && !ScreenshotMode.isActive }
            // 「指でも書く」 for the card's scroll (the margin, §3.5).
            .onChange(of: allowFinger) { flipCard.setFingerWrites(allowFinger) }
            // 1.8 (§3.11, role B): the band grows with its handwriting (never under the pen, `BandInkModel.inkBottom`); the question about
            // the former band's handwriting is one page's.
            .onReceive(paths.bandInk.$inkBottom.removeDuplicates()) { if bandInkBottom != $0 { bandInkBottom = $0 } }
            .onChange(of: paths.bandGridPage?.pageId) { bandRestore.rowGone() }
            .onChange(of: offeredBandLines.isEmpty) { if offeredBandLines.isEmpty { bandRestore.rowGone() } }
            // 1.8 integration glue (r18-w-int2): what the shown card's faces follow (the margin's tool, 「指でも書く」 and read
            // only, §3.10 RP-11; the events read again after an edit, §3.5). The app's boundaries for the margins and the day
            // index are `ReliefCardLive`'s own (the screen keeps its three watches of the scene phase).
            .onChange(of: tool, initial: true) { reliefLive.tool = tool }
            .onChange(of: allowFinger, initial: true) { reliefLive.allowFinger = allowFinger }
            .onChange(of: readOnly, initial: true) { reliefLive.readOnly = readOnly }
            // On the next turn: the window reads its events again at the same change (`pathObservers`), in no given order.
            .onChange(of: model.revision) { Task { @MainActor in reliefEventsChanged() } }
            // A day's card opened before the day index was built (the start with many pages) counted too few days, and ‹ › went past the others.
            .onReceive(NotificationCenter.default.publisher(for: ReliefDayIndex.didChange)) { _ in
                flipCard.daysChanged { reliefSteps(for: $0, joined: paths.path != .onePage) }
            }
            // The card closed: its undo and its event's names go. A sheet over it closed: Esc and ⌘Z are the card's again.
            // Apple's age sheet waits while a card is open (`canAskAgeRangeNow`): this is its next calm moment.
            .onChange(of: flipCard.isShown) {
                if !flipCard.isShown {
                    reliefLive.cardClosed()
                    askAgeRangeIfDue()
                }
            }
            .onChange(of: sheetIsUp) { if !sheetIsUp, flipCard.isShown { flipCard.host?.becomeFirstResponder() } }
            // §3.15 (role Y): VoiceOver's focus back to the element that opened the card.
            .onAppear { spokenFocus.follow(flipCard.$state.map(\.isShown)) }
            // 1.8 int3 (§3.16 11): the one-time tip, on a calm paper with a slab on the screen.
            .task(id: ReliefTipMoment(page: ReliefPageKey(path: paths.path, span: paths.span?.id, canvas: canvasIdentity), covered: reliefCovered,
                                      fingerWrites: allowFinger && !readOnly, drawn: reliefStyle(joined: paths.path != .onePage) != nil)) { await reliefOfferTip() }
            .onChange(of: flipCard.isShown) { if flipCard.isShown, reliefTipMayShow { reliefTip.cardOpened() } }
    }

    private var reliefTipMayShow: Bool {
        ReliefTip.mayShow(drawn: reliefStyle(joined: paths.path != .onePage) != nil, screenshot: ScreenshotMode.isActive, testHost: SyncEngine.isTestHost)
    }

    private func reliefOfferTip() async {
        guard reliefTipMayShow else { return }
        await reliefTip.offer(fingerWrites: allowFinger && !readOnly, calm: {
            let pencil = pencilRecency.pencil()
            return onboardingDone && !reliefCovered && !reliefSelecting && toast == nil && !pencil.down && (pencil.sinceUp ?? .infinity) > ReliefNumbers.pencilQuiet
        }, place: {
            guard let window = flipCard.host?.window, ReliefPaperPlace.rests(in: window), let style = reliefStyle(joined: paths.path != .onePage),
                  let page: any PageLayout = paths.path != .onePage ? paths.span?.layout : layout else { return nil }
            return ReliefPaperPlace.middle(ReliefTap.slabs(of: style, layout: page), in: window)
        }, nod: { flipCard.nod(at: $0, level: $1) })
    }

    /// 1.8 integration glue (§3.5 「シートの間」): the events changed while a card shows (an edit saved, an event deleted, the
    /// calendar changed). An event under a new id (its time moved) keeps its card (the margin stays open); an event that is
    /// gone, or left the pages of the screen, closes its card (over a day's: back to the day); ‹ › take the neighbours as they
    /// are now; the shown card reads its facts again.
    private func reliefEventsChanged() {
        defer { reliefLive.eventsChanged() }
        guard flipCard.isShown else { return }
        let events = reliefEvents()
        let ids = Set(events.map(\.id))
        for case .event(let id) in flipCard.state.stack where !ids.contains(id) {
            guard let now = reliefLive.successor(of: id, among: events, cardPageId: { model.cardFacts(eventId: $0)?.cardPageId() }) else {
                continue
            }
            reliefLive.follow(id, to: now)
            flipCard.rename(event: id, to: now)
        }
        flipCard.keep { subject in
            guard case .event(let id) = subject else { return true }
            return ids.contains(id)
        }
        if let base = flipCard.state.stack.first {
            flipCard.restep(reliefSteps(for: base, joined: paths.path != .onePage))
        }
    }

    /// The events the screen holds now, each once (the window's pages', else the one page's). 1.8 (role S): the year page holds its
    /// all-day events only; a day's card opened there (and an event's card over it) reads that day's events, the timed ones too.
    private func reliefEvents(of subject: ReliefCardSubject? = nil) -> [LayoutEvent] {
        if let day = reliefYearDay(of: subject) { return model.eventsForCard(on: day) }
        guard paths.path != .onePage, let span = paths.span else { return model.events }
        return Array(Dictionary(span.events.values.flatMap { $0 }.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }).values)
    }

    /// 1.8 integration glue (`itemAppear()`'s new line): an item's menu opens its day's card (§3.1 row 14, §3.6), and the label
    /// sheet opened from a card edits its page although it is not open (§3.8, K-3; that page only, and never while the pages
    /// are being erased).
    func reliefItemAppear() {
        itemDrag.menuExtras = { item in
            guard ReliefSourcePage.day(item.day) != nil else { return [] }
            return [.extra(id: "dayContents", title: L.text("item.menu.dayContents"))]
        }
        itemDrag.onExtra = { action, _, item in
            guard case .extra("dayContents", _) = action, let day = ReliefSourcePage.day(item.day) else { return }
            flipCard.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .other, from: nil,
                                            steps: reliefSteps(for: .day(day, pressed: nil), joined: paths.path != .onePage)))
        }
        let held = itemDrag.page
        itemDrag.page = { id in held(id) ?? (reliefEditsAlone(id) ? ReliefLabelPage.page(id, sync: sync) : nil) }
        let edits = itemDrag.applyEdit
        itemDrag.applyEdit = { id, edit in
            guard reliefEditsAlone(id) else { return edits(id, edit) }
            let edited = ReliefLabelPage.edit(id, sync: sync, saveFailed: { saveError = $0 }, edit)
            if edited != nil { reliefLive.itemsChanged() } // the board holds the open pages only: the card reads this one again
            return edited
        }
    }

    /// Whether the page `id` is the label's of a card and no path of the screen has it (a closing window that still saves
    /// counts as having it).
    private func reliefEditsAlone(_ id: String) -> Bool {
        guard id == reliefLive.labelPageId, !ScreenshotMode.isActive, paths.path != .erasing, !paths.erasingStore, !paths.eraseAndStartWaits,
              sync.snapshot.status != .accountMismatch, onePage.page.pageId != id else { return false }
        return paths.span?.pageIds.contains(id) != true && !paths.closing.contains { $0.session.pageIds.contains(id) }
    }

    /// 「元のページで見る」 (§3.6 2): the card closes and the page of its handwriting shows.
    private func reliefShowSource(_ pageId: String, day: DayKey) {
        guard let place = ReliefSourcePage.place(of: pageId, day: day, weekStart: weekStart) else { return }
        reliefGo(to: place)
        if !MUT("S6") { startHourShowTop() } // 1.9: its lines may stand above the start hour
    }

    /// The card gives way to the page of `place`: at once when another page has to open, turning back when the page is
    /// already the screen's.
    private func reliefGo(to place: (kind: PageKind, focus: DayKey)) {
        let id = PageNavigation.pageId(place.kind, focus: place.focus, weekStart: weekStart)
        if place.kind == kind, id == pageId, paths.itemPage(id) != nil {
            flipCard.close()
        } else {
            flipCard.closeNow()
            show(kind: place.kind, focus: place.focus)
        }
    }

    /// A time in a memo (§3.7): the card gives way to that minute of the day's page, and a blue line lights there once.
    private func reliefGoToTime(_ day: DayKey, minute: Int) {
        reliefGo(to: (.day, day))
        let id = PageNavigation.pageId(.day, focus: day)
        guard let page = reliefPageLayout(id) as? DayPageLayout else { return }
        let around = ReliefSourcePage.around(minute: minute)
        let top = page.minutesToY(around.lowerBound), bottom = page.minutesToY(around.upperBound)
        let line = CGRect(x: page.timeline.minX, y: page.minutesToY(min(max(0, minute), 24 * 60)), width: page.timeline.width, height: 0)
        reliefReveal(CGRect(x: line.minX, y: top, width: line.width, height: bottom - top), light: line, pageId: id)
    }

    /// 「紙の上で見る」 (§3.8): the card gives way to the item's page, which comes to the item and lights its frame once.
    private func reliefShowOnPaper(_ card: CardItem) {
        let day = ReliefSourcePage.day(card.item.day) ?? focus
        guard let place = ReliefSourcePage.place(of: card.pageId, day: day, weekStart: weekStart) else { return }
        if reliefPageLayout(card.pageId) != nil {
            flipCard.close()
        } else {
            reliefGo(to: place)
        }
        guard let page = reliefPageLayout(card.pageId), let rect = PaperItems.paperRect(of: card.item, layout: page) else { return }
        reliefReveal(rect, light: rect, pageId: card.pageId)
    }

    /// The layout of the page `id` on the screen: the one page's, or a page's of the window (its own lu); nil when the screen
    /// does not show it.
    private func reliefPageLayout(_ id: String) -> (any PageLayout)? {
        if paths.path == .joined { return paths.span?.layout.pages.first { $0.pageId == id } }
        return layout.pageId == id ? layout : nil
    }

    /// Brings `rect` of the page `pageId` (its lu) on screen with the least movement (1.1.1's `revealRect`), then lights `light`
    /// there once the card has gone and the paper rests.
    private func reliefReveal(_ rect: CGRect, light: CGRect, pageId: String) {
        var place = light
        if paths.path == .joined {
            guard let span = paths.span, let slot = span.layout.slot(ofPage: pageId) else { return }
            revealRect = paths.revealOnPage(rect, pageId: pageId)
            place = light.offsetBy(dx: span.layout.origin(ofSlot: slot), dy: 0)
        } else {
            revealRect = rect
        }
        revealTrigger += 1
        let card = flipCard
        reliefLive.lightTask?.cancel()
        reliefLive.lightTask = Task { @MainActor in
            for _ in 0..<30 where card.isShown { try? await Task.sleep(for: .milliseconds(50)) }
            guard !Task.isCancelled, !card.isShown, let window = card.host?.window,
                  let shown = await ReliefPaperPlace.settledRect(of: place, in: window) else { return }
            card.glow(shown.height < 4 ? shown.insetBy(dx: 0, dy: (shown.height - 4) / 2) : shown)
        }
    }

    /// The photos, the documents and the labels in a card (§3.8): 1.7's big view, its fetch, its label sheet (each over the
    /// card), and the item on its paper.
    private var reliefCardItems: CardItemActions {
        CardItemActions(open: { card in
            itemDrag.open(ItemHit.Placed(pageId: card.pageId, item: card.item, rect: .zero))
        }, fetch: { card in
            guard let sha = card.item.img else { return }
            Task { @MainActor in
                // The tiles read the picture again when it is told to have come (`CardItems.arrived`).
                guard await MediaSync.shared.fetchBody(sha: sha, userAsked: true) else { return }
                NotificationCenter.default.post(name: PaperItemImages.didArrive, object: nil, userInfo: [PaperItemImages.shaKey: sha])
            }
        }, editLabel: { card in
            reliefLive.labelPageId = card.pageId
            itemDrag.open(ItemHit.Placed(pageId: card.pageId, item: card.item, rect: .zero))
        }, showOnPaper: { card in
            reliefShowOnPaper(card)
        })
    }

    /// 1.8 integration glue (r18-w-int2, §3.12; `appear()`'s new line after `mediaAppear()`): the day index follows the items'
    /// board, is read (built once), hears every page this device writes (`PageSlot.didWrite`: the one page, the windows and the
    /// card margins all save through `PageSlot.persist`) and every page iCloud brings or deletes; the open card margins hear
    /// their own page from iCloud too.
    func reliefAppear() {
        let index = ReliefDayIndex.shared
        let live = reliefLive
        index.follow(PaperItemsBoard.shared)
        live.followBoundaries(index: index)
        if !index.isBuilt { Task { await index.start() } }
        let book = reliefPaper
        PageSlot.didWrite = { page in
            index.pageSaved(page)
            book.pageWritten()
            live.pageWritten(page)
        }
        let updated = sync.onRemoteUpdate
        sync.onRemoteUpdate = { page in
            index.pageArrived(page)
            live.pageArrived(page)
            updated?(page)
        }
        let deleted = sync.onRemoteDelete
        sync.onRemoteDelete = { pageId in
            index.pageRemoved(pageId)
            live.pageRemoved(pageId)
            deleted?(pageId)
        }
        if let shot = ScreenshotMode.current?.card { showReliefShot(shot) }
    }

    /// 1.8 (§3.14, role S): screenshot mode's `--screenshot-card`: once the paper is laid out and the card's host is on the window,
    /// the card in its open form (no turning over: the fade of reduced motion), its contents at their end with `:scroll`.
    private func showReliefShot(_ shot: ScreenshotMode.CardShot) {
        guard !flipCard.isShown else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(Self.sheetGap))
            for _ in 0..<50 where flipCard.host?.window == nil { try? await Task.sleep(for: .seconds(0.1)) }
            flipCard.reduceMotion = { true }
            flipCard.open(ReliefCardOpening(subject: shot.cardSubject, source: .slab, from: nil,
                                            steps: reliefSteps(for: shot.cardSubject, joined: paths.path != .onePage)))
            guard shot.scrolled else { return }
            // Past the end is the end as the contents are then; they grow a moment later (the day's pages, the margin), so again.
            for _ in 0..<10 {
                flipCard.host?.reveal(CGRect(x: 0, y: 1_000_000, width: 1, height: 1))
                try? await Task.sleep(for: .seconds(0.2))
            }
        }
    }

    /// 1.8 integration glue (`eraseAllInk()`'s new line): the open margins are thrown away unsaved (and any margin opened
    /// before, when it closes), the card closes, and the day index is empty (no page is left).
    func reliefErased() {
        reliefLive.discardMargins()
        flipCard.closeNow()
        ReliefDayIndex.shared.reset()
    }

    /// 1.8 integration glue (`chooseAccount(_:)`'s new line): 「消して始める」 emptied the store, so the day index is empty too;
    /// 「残す」 and 「あとで」 keep it (the card closed at the question, its margin thrown away unsaved).
    func reliefAccountAnswered(_ choice: AccountChangeChoice) {
        guard MediaAccountAnswer.keep(for: choice) == false else { return }
        reliefLive.discardMargins()
        ReliefDayIndex.shared.reset()
    }

    /// The card's host over the screen, with the window's watchers: the touches' watch and the header's swipe on the window
    /// (as `PencilPhone`, `pathObservers`).
    var reliefCardLayer: some View {
        ReliefCardLayer(controller: flipCard)
            .ignoresSafeArea()
            // A notice while a card shows (read only, the margin is full, a copy made) is over the card too: the paper's own lies
            // under the curtain.
            .overlay(alignment: .bottom) {
                if flipCard.isShown, let toast {
                    ToastView(message: toast, onAction: { eventToastAction(toast) })
                        .padding(.bottom, 24)
                        .id(toast.id)
                }
            }
            .allowsHitTesting(flipCard.isShown)
            // 1.8 (§3.15, role Y): under a card VoiceOver does not read the screen (the host's modal view hides only its UIKit siblings).
            .accessibilityAddTraits(flipCard.isShown && reliefDaysSpeak ? .isModal : [])
            .background(PencilPhoneWindowReader { window in reliefWindowArrived(window) })
    }

    private func reliefWindowArrived(_ window: UIWindow) {
        let card = flipCard
        let swipe = headerSwipe
        reliefLive.host = card
        pencilRecency.onTouchBegan = { time in
            swipe.touchBegan()
            card.touchBegan(at: time)
        }
        pencilRecency.onTapCandidate = { [pencilRecency, weak window] point, time in
            // The face is built in the double tap's wait: for the slab the canvas asked about at this finger's touch-down, else
            // (hold then up is off, so it asked nothing) for the slab under the finger now.
            // With 「立体のマス」 off nothing is built ahead: the face is made when the card opens (role S, the lead's decision 2).
            guard ReliefChoice.buildsFacesAhead, !reliefToolTakesFingers else { return }
            let began = time - (pencilRecency.snapshot().held ?? 0)
            // The face is made with the point of this very tap (`reliefOpener`); the canvas's own last point stands again after it.
            let last = card.anchor
            defer { card.anchor = last }
            let subject: ReliefCardSubject?
            if let anchor = card.anchor, abs(anchor.time - began) < 0.15 {
                subject = anchor.subject
            } else {
                subject = window.flatMap { reliefTapped(at: point, in: $0) }
            }
            if let subject { card.prepare(subject, liftedAt: time, tap: reliefTapsMarks()) }
        }
        // 1.8 int3 (§3.4): the slab under a resting finger sinks, and goes on into the lift or the card.
        card.sink.placeAt = { [weak window] point in window.flatMap { reliefSinks(at: point, in: $0) } }
        card.sink.fingerWrites = { allowFinger && !readOnly }
        card.sink.dotFollowsALine = { [pencilRecency] in pencilRecency.dotFollowsALine }
        card.level = { subject in reliefStyle(joined: paths.path != .onePage)?.level(of: subject) ?? .flat }
        card.corner = { [weak window] in
            guard reliefStyle(joined: paths.path != .onePage) != nil, let canvas = window.flatMap(ReliefPaperPlace.canvas) else { return 0 }
            return ReliefPaper.slabCorner(kind) * canvas.zoomScale
        }
        // 1.8 part F (0r-103): the card goes back to the slab of what it shows.
        card.places = { [weak window] subject in window.map { reliefSlabPlaces(of: subject, in: $0) } ?? [] }
        // 1.8 int3 (§3.16 2): a slab that became thicker by what was written bounces once the hand rests.
        reliefPaper.onRise = { [bouncer = card.bouncer] slabs in if !ScreenshotMode.isActive { bouncer.rose(slabs) } }
        card.bouncer.place = { [weak window] slab in window.flatMap { reliefPlace(of: slab, in: $0) } }
        card.onPaper = { [weak window] rect in window.map { ReliefPaperPlace.shown(rect, in: $0)?.rect } ?? rect }
        writingHold.reset()
        writingHold.fingerWrites = { allowFinger && !readOnly }
        pencilRecency.onChange = { [pencilRecency, writingHold] change in
            writingHold.receive(change)
            card.sink.receive(change, pencil: pencilRecency.pencil())
            card.bouncer.receive(change)
            card.receive(change)
            pressDays.receive(change) {
                allowFinger && !readOnly && (kind == .month || kind == .year) ? reliefDays(joined: paths.path != .onePage) : nil
            }
        }
        // 1.8 (§3.2): where a finger's line is writing, for the dot that follows it.
        pencilRecency.fingerWrites = { allowFinger && !readOnly }
        pencilRecency.writesAt = { [weak window] point in window.map { ReliefPaperPlace.takesInk(at: point, in: $0) } ?? false }
        pencilRecency.inkOnItsWay = { [weak window] since in
            (window.flatMap(ReliefPaperPlace.canvas)?.delegate as? InkCanvasView.Coordinator)?.inkStays.isWaiting(since: since) ?? false
        }
        pencilRecency.attach(to: window)
        card.recency = { [pencilRecency] in pencilRecency.snapshot() }
        card.actions = ReliefCardActions(showDay: { day in
            card.closeNow()
            show(kind: .day, focus: day)
        }, edit: { id in openEdit(eventId: id) }, duplicate: { id in
            // 1.5's copy, its toast and its undo; read only gives its notice over the card (which stays).
            if !readOnly { card.close() }
            eventDrag.bandChose(.duplicate, eventId: id)
        }, showSource: { pageId, day in reliefShowSource(pageId, day: day) }, goToTime: { day, minute in reliefGoToTime(day, minute: minute) })
        // ⌘Z and ⇧⌘Z while a card shows (§3.10): the card's row, with the bar's gate.
        card.onUndo = {
            guard isAllowed(.undoRedo) else { blocked(.undoRedo); return }
            reliefLive.undo()
        }
        card.onRedo = {
            guard isAllowed(.undoRedo) else { blocked(.undoRedo); return }
            reliefLive.redo()
        }
        // 1.8 integration glue (r18-w-int2): the card's face is role D's card with role M's margin (`ReliefCardContent`).
        card.content = { [weak card] subject, actions in
            let values = reliefCardValues(of: subject, step: { card?.step($0) })
            return AnyView(ReliefCardContent(subject: subject, actions: actions, values: values, opening: values.events()))
        }
        swipe.onSwipe = { day, frame in
            // Never under a sheet or a question of the same window (the recogniser is off then too).
            guard !reliefCovered else { return }
            let place = reliefHeaderPlace(frame, of: day)
            card.open(ReliefCardOpening(subject: .day(day, pressed: nil), source: .header, from: place.rect, corner: place.corner))
        }
        swipe.attach(to: window)
    }

    /// 1.8 (role S): the day whose events a card opened on the year page reads: the day card's, and for an event's card over it
    /// the day card's below; nil on every other page (their events are the screen's).
    private func reliefYearDay(of subject: ReliefCardSubject?) -> DayKey? {
        guard kind == .year else { return nil }
        for case .day(let day, _)? in [subject, flipCard.state.stack.first] { return day }
        return nil
    }

    /// 1.8 integration glue (r18-w-int2): what the cards read of the screen when a face is made (`ReliefCardValues`).
    private func reliefCardValues(of subject: ReliefCardSubject, step: @escaping (CardStep) -> Void) -> ReliefCardValues {
        let index = ReliefDayIndex.shared
        let holidays = holidays
        let sync = sync
        let model = model
        // The events and the pages as the screen holds them when the face reads them (again after an edit,
        // `ReliefCardLive.eventsRevision`; again when a page's items change).
        return ReliefCardValues(
            events: { reliefEvents(of: subject) }, facts: { model.cardFacts(eventId: $0) }, weekStart: weekStart,
            opener: Self.reliefOpener(subject, on: paths.path != .onePage ? paths.span?.layout : nil, tapped: flipCard.anchor?.paper,
                                      screen: (kind, pageId), weekStart: weekStart),
            openPages: { reliefWithoutTapsDot(paths.openPages) }, near: { reliefNearPages() },
            shownEvents: { Self.reliefShownEvents($0, focus: $1, weekStart: weekStart, shown: reliefShownPages()) },
            pageEvents: { Self.reliefPageEvents($0, focus: $1, weekStart: weekStart, model: model) },
            movedEventPages: { await model.movedEventPages($0, from: $1, stop: $2) },
            source: index.source, table: index.isBuilt ? index.table : nil, tableNow: { index.isBuilt ? index.table : nil },
            imageSource: PaperItemImages.source, sync: sync, live: reliefLive,
            compact: CardSize.isCompact(width: viewport.width), holidayName: { holidays.names(for: [$0])[$0] }, now: ScreenshotMode.current?.today ?? Date(),
            sampleMap: ScreenshotMode.isActive, step: step,
            discardMargin: { sync.snapshot.status == .accountMismatch },
            budgetFull: { strokeBudgetReached(.full($0)) },
            saveFailed: { saveError = $0 }, blockedInput: { blockedInput() }, items: reliefCardItems)
    }

    /// The page a day's card was opened over (§3.9): the one page's, and in a joined window (`window`) the page the finger was on
    /// (`tapped`, band lu) when it shows the day (a month's grid has its neighbours' days too), else the day's own, else one that shows it.
    static func reliefOpener(_ subject: ReliefCardSubject, on window: SpanLayout?, tapped: CGPoint?, screen: (kind: PageKind, pageId: String),
                             weekStart: WeekStart) -> InkGather.Opener {
        var id = screen.pageId
        if case .day(let day, _) = subject, let window, !window.pages.isEmpty {
            let showing = window.pages.filter { ReliefPaperInput.days(of: $0).contains(day) }.map(\.pageId)
            let under = tapped.map { window.pages[window.slot(atX: $0.x)].pageId }
            let own = PageNavigation.pageId(screen.kind, focus: day, weekStart: weekStart)
            id = [under, own].compactMap { $0 }.first(where: showing.contains) ?? showing.first ?? id
        }
        return screen.kind == .month || screen.kind == .year ? .cell(pageId: id) : .paper(pageId: id)
    }

    /// The events the week or the day page of `focus` shows when it is opened (its own days, `PageNavigation.dayRange`).
    static func reliefPageEvents(_ kind: PageKind, focus: DayKey, weekStart: WeekStart, model: EventStoreModel) -> [LayoutEvent] {
        let days = PageNavigation.dayRange(kind, focus: focus, weekStart: weekStart)
        return model.eventsForCard(from: days.start, to: days.end)
    }

    /// The same events out of those the screen's pages hold, when they hold every day of that page (the day of an open week, the week
    /// of an open month); nil: the calendar has to be asked. The year's page holds its all-day events only.
    static func reliefShownEvents(_ kind: PageKind, focus: DayKey, weekStart: WeekStart,
                                  shown: [(page: any PageLayout, events: [LayoutEvent])]) -> [LayoutEvent]? {
        let days = PageNavigation.dayRange(kind, focus: focus, weekStart: weekStart)
        var held = Set<DayKey>()
        for (page, _) in shown where page.kind != .year { held.formUnion(ReliefPaperInput.days(of: page)) }
        var day = days.start
        while day < days.end {
            guard held.contains(day) else { return nil }
            day = day.adding(days: 1)
        }
        let from = days.start.startOfDay(), until = days.end.startOfDay()
        var seen = Set<String>()
        return shown.flatMap(\.events).filter { $0.overlaps(from, until) && seen.insert($0.id).inserted }
    }

    /// The pages on the screen with their events, as far as they are read.
    private func reliefShownPages() -> [(page: any PageLayout, events: [LayoutEvent])] {
        guard paths.path != .onePage, let span = paths.span else { return [(layout, model.events)] }
        return span.layout.pages.compactMap { page in span.events[page.pageId].map { (page, $0) } }
    }

    /// 1.9: what a card reads of the open pages: not the dot of the very tap that opened it, which stays until no stroke came (`openReliefCard`)
    /// and may come or go at any time after it on a busy device.
    private func reliefWithoutTapsDot(_ pages: [InkPage]) -> [InkPage] {
        guard let tap = flipCard.tap else { return pages }
        return itemDrag.withoutTapsDot(pages, at: tap.point, zoom: tap.zoom, since: 0, touches: tap.marks.count, marks: tap.marks)
    }

    /// The week and day pages open on the screen with their layouts (the event card's 「そばに書いたこと」 and items, §3.8, §3.9).
    private func reliefNearPages() -> [(page: InkPage, layout: ReliefNearPage)] {
        var pages: [(InkPage?, any PageLayout)] = [(onePage.page, layout)]
        if paths.path != .onePage, let span = paths.span { pages = span.layout.pages.map { (span.page($0.pageId), $0) } }
        return pages.compactMap { page, layout in
            guard let page = page.flatMap({ reliefWithoutTapsDot([$0]).first }) else { return nil }
            if let week = layout as? WeekPageLayout { return (page, .week(week)) }
            if let day = layout as? DayPageLayout { return (page, .day(day)) }
            return nil
        }
    }
}

/// 1.8: the page the card belongs to; when it changes the card closes (`reliefObservers`).
struct ReliefPageKey: Equatable {
    var path: ScreenPaths.Path
    var span: String?
    var canvas: String
}

// MARK: - 1.8: the band's handwriting (docs/R1_8_CONTRACT.md §3.11, §18.3 S8; role B)

extension CalendarRootScreen {
    /// `appear()`'s new line, before the first page opens: the band holds pages from here on (in the screenshot procedure only with
    /// `--screenshot-relief on`, else its photos are 1.7's), its notes reach the screen as the paper's do, and ↶ ↷ are one line.
    private func bandInkAppear() {
        paths.band.isOn = { ReliefFeatures.bandInk && ScreenshotMode.showsBandInk() }
        // The person's own ink is one note for the window, the band and the margins (`paths.onOwnInk` above); the window's is also the
        // paper's turn in the line of ↶ ↷.
        let ownInk = paths.onOwnInk
        paths.onOwnInk = { at in
            ownInk?(at)
            undoLine.paperInk()
        }
        paths.band.onOwnInk = { ownInk?($0) }
        let ink = paths.bandInk
        ink.onStrokeBudget = { notice, pageId in pageStrokeBudgetReached(pageId, notice == .many ? .many(StrokeBudget.noticeAt) : .full(StrokeBudget.refuseAt)) }
        ink.onEraseEnded = { eraseEnded($0) }
        ink.holds = { [writingHold] in writingHold.isHeld }
        ink.holdsEvent = { [eventDrag] in eventDrag.holdForEvent }
        writingHold.onRest = { [weak ink] in ink?.paperRested() }
        bandRestore.hold = writingHold
        undoLine.onOwnInk = { ownInk?(Date()) }
        undoLine.attach(ink)
        undoLine.use(reliefLive.undoBook) // the margins' row: one line for the paper, the band and the cards
        undoLine.isCovered = { [flipCard] in flipCard.isShown }
    }

    /// What the band's canvas needs of the screen; nil: today's band (a month or a year, 「消して始める」 waiting, the feature off).
    private var bandInkHost: BandInkHost? {
        guard paths.band.isShown, shownBand != nil else { return nil }
        return BandInkHost(model: paths.bandInk, tool: tool, allowFinger: allowFinger, readOnly: readOnly, restore: bandRestoreRow,
                           onPenDown: { penDown() }, onBlockedInput: { blockedInput() },
                           pencil: BandPencil(writes: { [pencilRecency] in pencilRecency.pencilWrites(within: $0) },
                                              handTapped: { [pencilRecency] in pencilRecency.tapIsTheWritingHands },
                                              handDoubleTapped: { [pencilRecency] in pencilRecency.doubleTapIsTheWritingHands },
                                              twoStrokes: { [pencilRecency] in pencilRecency.tapIsOneOfTwoStrokes },
                                              tappedAgain: { [pencilRecency] in pencilRecency.tappedAgain },
                                              whenNoStrokeFollows: { [pencilRecency] in pencilRecency.whenNoStrokeFollows($0) },
                                              tapped: { [pencilRecency] in pencilRecency.uptime() - pencilRecency.tapsBegan.time },
                                              marks: { [pencilRecency] in pencilRecency.marks(ofTapAt: $0, zoom: $1, taps: $2) }),
                           tapWaits: tapWaitsForAStroke)
    }

    /// The height (pt) the band with its writable row takes of `area` at the overview; nil: today's rule (`paperAreaHeight`).
    private func bandInkRoom(_ area: CGSize) -> CGFloat? {
        guard paths.band.isShown, let band = shownBand else { return nil }
        return BandInkHost.height(kind: kind, laneCount: band.laneCount, zoom: Self.overviewBandZoom, pageHeight: area.height, inkBottom: bandInkBottom,
                                  restore: !offeredBandLines.isEmpty)
    }

    /// The lanes of the shown page's own events (every page of a window has the window's lane count): the former band's height.
    private var ownBandLanes: Int { (shownBand?.bars.map(\.lane).max() ?? -1) + 1 }

    /// The former band's handwriting on the shown page (P-7); none while read only (one may look, nothing moves).
    private var offeredBandLines: [InkStroke] {
        bandRestore.offered(on: bandRestorePage, laneCount: ownBandLanes)
    }

    private var bandRestorePage: InkPage? { !readOnly && paths.band.isShown ? paths.bandGridPage : nil }

    private var bandRestoreRow: BandRestoreRow? {
        let lines = offeredBandLines
        guard !lines.isEmpty, let pageId = paths.bandGridPage?.pageId else { return nil }
        return BandRestoreRow(strokes: lines, asking: $bandRestore.asking, onOpen: { showBandTop() },
                              onClose: { bandRestore.close(pageId) }, onRestore: { restoreBand(Set(lines.map(\.id)), of: pageId) })
    }

    /// The paper goes to 0:00, where those lines are.
    private func showBandTop() {
        let shown = shownViewport(width: viewport.width)
        revealRect = paths.bandTopRect(midX: (shown.offsetX + shown.width / 2) / max(shown.zoom, 0.0001))
        revealTrigger += 1
    }

    private func restoreBand(_ ids: Set<String>, of pageId: String) {
        guard isAllowed(.draw) else { blocked(.draw); return }
        switch paths.restoreBand(ids: ids, gridPageId: pageId, laneCount: ownBandLanes) {
        case .restored:
            undoLine.redoEnds()
            relayout()
            showToast(L.text("band.restore.done"))
        case .failed:
            showToast(L.text("band.restore.failed"), isError: true)
        case .nothing:
            break
        }
    }

    /// 設定 › 表示 「以前の終日欄の手書きを戻す」 (role S's `SettingsScreen.onBandRestore`): closes the settings, then asks. nil, no row in the
    /// settings: the shown page has no such handwriting.
    private var bandRestoreAsk: (() -> Void)? {
        guard bandRestore.has(on: bandRestorePage, laneCount: ownBandLanes) else { return nil }
        return {
            showSettings = false
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(Self.sheetGap))
                askBandRestore()
            }
        }
    }

    /// The shown page's question, or that the page has none (any more).
    private func askBandRestore() {
        if bandRestore.ask(on: bandRestorePage, laneCount: ownBandLanes) {
            showBandTop()
        } else {
            showToast(L.text("band.restore.none"))
        }
    }

    // MARK: - The start hour (1.9: 設定 「表示開始時刻」)

    // Only where the paper stands changes: a week or a day opens with the hour at the top edge (`InkCanvasView.openingAt`, both canvases),
    // 「今日」 and a changed choice take the page there, and the paper gets a sign over each column with something earlier
    // (`EarlyMarksBoard`). Without a choice nothing here asks for anything, and the pages open as in 1.8.

    /// `appear()`'s line: the paths ask for the choice from the first page on, and the signs hear every page this device writes (own
    /// handwriting on a joined window is published by nobody else), after 1.8's day index and cards, which keep the hook they had.
    private func startHourAppear() {
        paths.startHour = { StartHourChoice.current }
        let told = PageSlot.didWrite
        PageSlot.didWrite = { page in
            told?(page)
            feedEarlyMarks()
        }
    }

    /// What the screen watches for it: the choice, changed in the settings, and the signs, for VoiceOver's heading.
    private func startHourObservers() -> some View {
        Color.clear
            .onReceive(NotificationCenter.default.publisher(for: StartHourChoice.didChange)) { _ in if !MUT("S4") { startHourChanged() } }
            .onReceive(NotificationCenter.default.publisher(for: EarlyMarksBoard.didChange)) { _ in
                if reliefDaysSpeak { earlyMarksArrivals &+= 1 }
            }
    }

    /// The week or the day on the screen: the one page, or the joined window with the page in its middle.
    private var startHourShown: (layout: any PageLayout, focusPageId: String) {
        if paths.path == .joined, let span = paths.span { return (span.layout, span.focusPageId) }
        return (layout, pageId)
    }

    /// The viewport the paper has, or opens with until its canvas has said it, and the paper's area.
    private var startHourPlace: (viewport: PaperViewport, area: CGSize) {
        let viewport = shownViewport(width: paperArea.width)
        return (viewport, CGSize(width: viewport.width, height: paperArea.height))
    }

    /// Where the canvas of `shown` opens (`openingAt`); nil opens it as 1.8. `zoom`: the screen's estimate for a paper column `width` wide.
    private func startHourOpening(_ shown: any PageLayout, focusPageId: String, zoom: CGFloat, width: CGFloat) -> StartHourOpening.Start? {
        paths.openingStart(layout: shown, focusPageId: focusPageId, zoom: zoom, area: CGSize(width: width, height: paperArea.height), fit: currentFit, now: now)
    }

    /// 「今日」 on the one page that shows today already; nil without a choice (1.8: nothing moves).
    private func startHourTodayRect() -> CGRect? {
        let place = startHourPlace
        return paths.startHourTodayRect(onePage: layout, viewport: place.viewport, area: place.area, now: now)
    }

    /// The choice changed: the page behind the settings goes to the hour at once (「自動」: to where 1.8 opens it), its zoom, ↶ and what is
    /// selected staying. A month or a year stays: the next week or day opens there.
    private func startHourChanged() {
        let shown = startHourShown, place = startHourPlace
        if let rect = paths.startHourChangedRect(layout: shown.layout, focusPageId: shown.focusPageId, viewport: place.viewport, area: place.area, now: now) {
            revealRect = rect
            revealTrigger += 1
        }
        feedEarlyMarks()
    }

    /// 「元のページで見る」: 0:00 of the page it came to, where the whole day is on the screen (`ScreenPaths.startHourSourceRect`).
    private func startHourShowTop() {
        let shown = startHourShown, place = startHourPlace
        guard let rect = paths.startHourSourceRect(layout: shown.layout, focusPageId: shown.focusPageId, viewport: place.viewport, area: place.area) else { return }
        revealRect = rect
        revealTrigger += 1
    }

    /// The signs of the pages the paper shows, made again from their events, items and handwriting (`EarlyMarksBoard.feed`, which reads the
    /// lines only when they changed). The items are the pages' own: the paper's board gets them a line later.
    private func feedEarlyMarks() {
        let board = EarlyMarksBoard.shared
        guard let hour = StartHourChoice.current else { return board.removeAll() }
        if paths.path == .joined, let span = paths.span {
            for page in span.layout.pages where span.isRead(page.pageId) {
                if let held = span.page(page.pageId) { board.feed(page, startHour: hour, ink: held, items: PaperItems.items(in: held)) }
            }
        } else {
            board.feed(layout, startHour: hour, ink: onePage.page, items: PaperItems.items(in: onePage.page))
        }
    }

    /// 全て消す, the change of account: no sign of what is gone stays, and the pages on the screen get theirs again.
    private func startHourErased() {
        EarlyMarksBoard.shared.removeAll()
        feedEarlyMarks()
    }

    /// The days of `page` (the one page or the window) with something above the start hour, for the heading's words.
    private func startHourEarlyDays(of page: any PageLayout) -> Set<DayKey> {
        _ = earlyMarksArrivals
        return Set(((page as? SpanLayout)?.pages ?? [page]).flatMap { EarlyMarksBoard.shared.marks(pageId: $0.pageId).map(\.day) })
    }
}
