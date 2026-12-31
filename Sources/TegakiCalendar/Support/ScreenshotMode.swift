import Foundation
import Holidays
import InkModel
import Layout
import TipKit
import UIKit

/// Screenshot mode for CI (docs/M2.md §2.1, M3a contract §7, M3b contract §5): the app launched with
/// `--screenshot-mode` skips the onboarding, never asks EventKit for anything, shows deterministic
/// demo events for the month given by `--screenshot-month YYYY-MM` (default: the current month) on
/// the page given by `--screenshot-page day|week|month|year` (default: month), treats a fixed instant
/// as 「今日」, and preloads a few ink strokes in memory (nothing is saved). With
/// `--screenshot-sheet create|edit|lasso|settings|sync|import` the month page opens one of the M3b /
/// M4 sheets (the create / edit sheet, the lasso selection with its menu, the settings screen, the
/// settings screen with the demo sync engine, the finished web import) half a second after the
/// canvas appeared; writes are no-ops. The sync engine is `SyncEngine.screenshotDemo(now:)` (M4
/// contract §6.6): the header shows 「☁ 保存済み」 and nothing touches iCloud. Never active unless
/// `--screenshot-mode` is present.
/// Landscape (M4B contract §6.4): only an iPhone turns with `--screenshot-landscape`
/// (`UIWindowScene.requestGeometryUpdate`); an iPad cannot, because iPadOS ignores the request for
/// an app that supports multitasking (and simctl cannot rotate the device).
/// Zoom (M4C contract §2.4 / §5.3; 1.1.1): `--screenshot-zoom <ratio>` opens the page at that ratio to
/// its opening zoom (`ZoomPolicy.Bounds.open`; 1 = the opening zoom, clamped by the canvas, so 0.1 is the
/// whole page as a pinch to the minimum shows it) and `--screenshot-offset <x>,<y>` puts that paper
/// point (lu) at the top left, so the CI's photos share the canvas's zoom path.
/// Purchase (M5_CONTRACT §7.5): `--screenshot-sheet paywall` opens the purchase sheet on the month page
/// (trial-eligible sample); `--screenshot-readonly` starts the store as `.readOnly(.notSubscribed)` (badge, 20 s toast).
/// Export (M6_CONTRACT §3.5, 0-6): `--screenshot-sheet export` opens `ExportSheet` in its `.choose`
/// state on the month page (the two buttons and their notes; nothing is written).
/// 1.1 (M7A_CONTRACT §7.3): `--screenshot-toolbar collapsed|collapsed-right` starts with the toolbar
/// folded into the dock button (bottom left / right), `--screenshot-tool eraser|marker|lasso|event`
/// starts with that tool (the eraser as the toolbar's, so its note shows the return to the pen),
/// `--screenshot-grown` adds two strokes that grow the month's memo area and the day's free memo
/// area below 24:00, and `--screenshot-sheet info` opens the settings at 「情報」 (the stroke counts of
/// `StrokeCensus.demo(year:)`). The toolbar, eraser and notice memories are never read or written.
/// 1.1 fix (the UI tests of the eraser and of the free memo area, `EraserAndBelowDayUITests`): two
/// arguments the CI's photos never pass, so the photos do not change. `--screenshot-probe` makes the
/// canvas an accessibility element 「ink-canvas」 whose value reads out its zoom, offset, stroke counts,
/// tool and the last canvas events (`InkCanvasView.Coordinator.probeValue()`), and keeps every toast
/// for 20 s (`probeToastDuration`, so a slow simulator cannot miss it); `--screenshot-select <ids>`
/// starts with the lasso and these strokes selected (any page; the `lasso` sheet does the same for
/// the month's wave).
/// 1.1.1 (docs/R1_1_1.md): `--screenshot-empty` opens the paper with no demo events and no demo ink, for
/// `BlankPaperShotsUITests` (the `blank-paper` job of build.yml). The CI's other photos never pass it.
/// `--screenshot-tall-year` (same job) writes a line in every row of January on the year page, so its
/// paper was about 2,600 lu (`tallYearDemoPage`): a year that grew, before and after the fix. Since 1.4.4 the lines make
/// no row taller (`FixedRows`): the paper is 1,860 lu and each line overlaps the next date's row.
/// `--screenshot-pinch-hint` shows the one-time pinch hint half a second after the canvas appeared, for
/// the photos of the hint (normal use decides with `CalendarRootScreen.pinchHintDue`, never here).
/// 1.2 (docs/M7B_CONTRACT.md §7.4, §10.7): `--screenshot-holidays auto|none|<国>[-<州>]` picks the holidays
/// (without it, or with a broken value, Japan's, whatever the simulator's region is, 0-26),
/// `--screenshot-week-start auto|monday|sunday` the week start (without it, or with a broken value, Monday,
/// 0-46), `--screenshot-sheet holidays` opens the picker of the holidays in the settings, and
/// `--screenshot-sheet week-start` the settings with the question of switching the week start. The demo
/// events' and calendars' titles follow the language (`demo.*`); the demo ink never does (K-7). The
/// language is `-AppleLanguages` and `-AppleLocale` (the app's UserDefaults argument domain).
/// `--screenshot-store-ink` (docs/M7B.md, FIX4; only `store-shots.yml` passes it): the richer handwriting of
/// the App Store's photos (`ScreenshotStoreInk.swift`) and the 7th's call away from its meeting. Without
/// it the demo pages and events are what the fixtures and the Japanese photos have seen (K-7, J-4).
/// 1.3 (docs/M7C_CONTRACT.md §3.12, B_DESIGN.md §5.6): the joined pages' arguments, all off unless given, so
/// without them every photo, UI test and compat11 `screenshot-*.json` is what 1.2.3 made (the one-page path, D2/D9):
/// `--screenshot-span on|off` (the joined path; the switch of 設定 › ページ starts with it, `pageSpan`),
/// `--screenshot-offset-x <pages>` (where the band opens: −0.5 puts the focus page's left boundary in the middle),
/// `--screenshot-span-shift` (the pair before and after a shift; the screen holds the shift), `--screenshot-single-page`
/// (the old versions' view: one page with the halves of the crossing demo it owns), `--screenshot-span-guide
/// [one|two|stage-two]` (the first-time guide's card, or N-8), `--screenshot-week-memo` (the week memo below 24:00,
/// §5.2: the focus week's demo gets a stroke in the memo, `weekMemoStrokeId`, and with the crossing demo a memo stroke
/// across the focus week's left boundary, `weekMemoCrossingStrokeId`) and `--screenshot-settings-section page` (the
/// settings at 「ページ」, on the `settings` sheet).
/// The pages of the window are `spanDemoPage`: the focus page is `demoPage` byte for byte, a neighbour has the same
/// demo with ids of its own (`neighborDemoId`), and with the crossing demo (`Config.crossingDemo`) the two pages of
/// the focus page's left boundary hold the strokes drawn across it (`crossingDemoStrokeIds`, each on the page of its
/// centre, D15).
/// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.2, §7.3): two arguments, both off unless given, so without them every photo, UI test
/// and fixture is what 1.3 made. `--screenshot-measure` writes the `duo measure:` line (`measure`, `ScreenshotMeasure`: the
/// window, its safe area and scale, the screen, the header's rows, the paper area, the window plan with its V, R and cap,
/// whether the window is wide, the hinge as its own `UIHingeInteraction` reads it, and 「指でも書く」 with who wrote it) after
/// the first layout and after the hinge's answer; it changes nothing on the screen. `--screenshot-pencil-phone` saves
/// 「指でも書く」 off at the start of the launch (`launchConfig`), for the iPhone Duo's App Store photos (the toolbar as an
/// iPad's, §7.1). A first launch for the photos and the UI tests is `-allowFingerDrawingChosen NO` (with or without
/// `-allowFingerDrawingAuto ""`, §2.1) in UserDefaults' argument domain and needs nothing here: the launch that writes the
/// default takes its origin from what `PencilPhone.launchDefault` wrote (`.app`), not from the shadowed mark read back.
/// 1.4.1 (docs/R1_4_1_CONTRACT.md §2.1, §4.1, §4.10, 0e-21): `--screenshot-hand left` lays the header out for the left hand
/// (`hand`); without it, or with an unknown value, the right hand, whatever the simulator stored. Nothing is stored.
/// 1.4.1 (§2.1, §4.7, §4.10, §7.4, 0e-18, 0e-21): `--screenshot-palette top|left|right` opens with the open toolbar on that
/// edge where the window allows it (`ToolbarLogic.effectiveEdge`; `bottom` is the edge without the argument), and
/// `--screenshot-palette-drag <bottom|top|left|right>` shows the look of a drag of its grip held over that edge (the
/// confirmation page's photo only). Without them, or with an unknown value, nil: the bottom, whatever the simulator stored.
/// The screen keeps screenshot mode's edge in its `@State` (a drop there moves the bar but writes nothing).
/// 1.4.1's second rework (docs/R1_4_1_CONTRACT.md §17.2, §17.4): `--screenshot-palette-menu` opens the 「動かす」 button's
/// choice of edges once the button is there (`paletteMenu`; the confirmation page's photo only). Without it nothing changes.
/// 1.4.1's rework (docs/R1_4_1_CONTRACT.md §16.3.7): `--screenshot-zoom fit` opens a week or a day at 等倍, one page's width
/// fitting the paper's column (`zoomFit`, the canvas's `initialFit`), for the confirmation page's photos; the ratio stays 1
/// (a number is read as before). Without it nothing changes: no photo of J-4, gate 3, blank-paper or span-shots-app passes it.
/// Screenshot mode never writes `zoomFit.<kind>` and never uses it: the screen reads the key only to pass it as `stored:`,
/// which `zoomFit(_:kind:stored:)` ignores there.
/// 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, §4.1, §4.7): `--screenshot-memo-paper ruled|dots|plain` draws the memo areas with that
/// pattern (`memoPaper`, `MemoPaperStyle.prepareAtLaunch`), for the photos of the memo paper (memo-paper-shots) and the UI test
/// of the setting; without it, or with an unknown value, the ruled paper, whatever the simulator stored (J-4's photos stay
/// ruled). Screenshot mode never reads or writes `paper.memoStyle`: 設定 › 「メモ欄の紙」 there changes the pattern in memory only.
/// 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, §3.11, 0f-18): `--screenshot-color-panel` (a flag) opens the lit dot's colour panel once
/// the bar is laid out, with the pen as the tool (`colorPanel`), and `--screenshot-pen-slots <six hex, by commas>` gives the six
/// dots (`penSlots`; nil unless six colours can be read: the first six colours). Screenshot mode never reads or writes
/// `toolbar.penSlots`: its dots live in a scratch store emptied at every launch (`ToolbarPalette.slotsStore`), and its pen
/// starts with the first dot's colour (`startPen`). `toolbar.penColor` is written as before.
/// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §12.4, §12.5, 0g-31): with `--screenshot-span on` the month joins sideways too (its
/// window is `spanDemoPage`'s, as the week's and the day's). Two arguments for its photos, both off unless given, so without
/// them every photo, UI test and fixture is what 1.4.2 made: `--screenshot-span-crossing all` (`spanCrossingAll`: the joined
/// month's window adds two strokes across its memo band at the focus month's left boundary, `monthCrossingStrokes`) and
/// `--screenshot-month-tall` (`monthTall`: the month right of the focus month has taller rows, `monthTallEvents` and
/// `monthTallStrokes`, so the three forms of the joined months differ in the sample photos). D1y: the year joins too, and
/// `--screenshot-span-crossing all` gives the joined year's window two strokes across the focus year's left boundary on one
/// row, from December into January (`yearCrossingStrokes`).
/// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §6.4, §6.5, 0h-17, 0h-18): since handwriting no longer makes a row of a month or a year
/// taller (`FixedRows`), `--screenshot-month-tall`'s rows are taller by `monthTallEvents` alone (its lines overlap the rows
/// below). One argument, off unless given, so without it every photo, UI test and fixture is what 1.4.3 made:
/// `--screenshot-overflow` (`overflow`: the focus month's and the focus year's demo pages add handwriting past a cell's
/// bottom, `overflowMonthStrokes` and `overflowYearStrokes`, for the photos of 1.4.4's look and of 1.4.3's).
/// r15 (the owner's request of 2026-12-02: the App Store's week and day photos show the free memo below 24:00, so that nobody
/// takes the pages for little room to write). One argument, off unless given, so without it every photo, UI test and fixture
/// is what 1.4.4 made: `--screenshot-store-memo` (`storeMemo`, a flag, read only with `--screenshot-store-ink`; only
/// store-shots.yml passes it, on its week and day photos, which it opens scrolled to 7:30 with `--screenshot-offset`): the
/// store's week and day pages add handwriting in the free memo below 24:00, and the day a little in its memo column at
/// 9:00–13:00, after the store's own strokes (`storeInkPage(…memo:)`, `ScreenshotStoreInk.swift`). Nothing else changes.
/// 1.9: `--screenshot-store-whole-year` (`storeWholeYear`, a flag, read only with `--screenshot-store-ink`; only store-shots.yml
/// passes it, on all its photos): on the year's photo the 16th has two of its four all-day events, so the year's rows are all of
/// one height and the last one, the 31st's, is whole (`wholeYearLeavesOut`). The other photos keep the four: the store's
/// handwriting stands beside them (`Config.wholeYear`).
///
/// 1.5 (docs/R1_5_CONTRACT.md §2.1, §5.6, §6.5, 0i-24): two arguments, both off unless given, so without them every photo, UI
/// test and fixture is what 1.4.4 made: `--screenshot-event-writes` (`eventWrites`, the UI tests of the finger only: the demo
/// events live in a writable book in memory, `DemoEventBook`, that the finger's moves, handles, duplicates and deletes write,
/// never EventKit) and `--screenshot-drag lifted|selected|undo|create|create-here|day-lifted|month-menu` (`drag`, `DragShot`:
/// the state of the finger's photos; alone it does not make the book, 0i-24: a photo that needs a written demo passes
/// `--screenshot-event-writes` too). The demo events, pages and ink do not change.
///
/// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.12, §5.5, 0m-16, 0m-17): one argument, off unless given, so without it every photo, UI
/// test and fixture is what 1.5.1 made (the sheets show the row 「繰り返し」 at 「しない」): `--screenshot-repeat
/// create-weekly|edit-custom|end-before` (`repeatShot`, `RepeatShot`), the repeat the event sheet opens with for the photos of
/// the step "Repeat sheet shots (1.6)" and for `RepeatSheetUITests`, whose choices come in here so that no test moves the menu
/// `Picker`, the `Stepper` or the `DatePicker`. `create-weekly` and `end-before` are read by the create sheet's init
/// (`repeatChoice`: 毎週 with 回数 10, or 毎週 ending the day before the start, which the save refuses; `repeatTitle`: the
/// demo's weekly meeting as the title, so that 「保存」 reaches the repeat's check untyped), `edit-custom` by
/// the model's `repeatNow(eventId:)` for the edit sheet's event (`repeatNow`: 「カスタム」, open). Not a `Sheet` (its 11 cases are
/// fixed, F-4): it goes with `--screenshot-sheet create` or `edit`. The demo events and `DemoEventBook` never repeat (F-5), and
/// screenshot mode writes nothing, so the save of a photo's or a UI test's repeat writes nothing either (§3.12).
///
/// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.9, §5.5, §6.5, 0n-15): one argument, off unless given, so without it every photo, UI
/// test and fixture is what 1.6 made (the create sheet opens all-day with nothing open under its date rows; UI test 3 reads
/// that shape): `--screenshot-date timed|start-day|start-time|end-before|repeat-end` (`dateShot`, `DateShot`), the state the
/// create sheet's date rows open in for the photos of the step "Date rows shots (1.6.1)" and for `DateRowsUITests`, which only
/// tap the date buttons and press 「保存」 and 「キャンセル」 (no title typed, no switch, no wheel turned, no day picked, 0n-16).
/// The create sheet's init reads it (`DateShot.apply(to:language:)` for the form, `DateShot.openField` for its first
/// `openField`; the sheet then scrolls to it on appearing, §3.2). Not a `Sheet` (its 11 cases are fixed, F-4): it goes with
/// `--screenshot-sheet create`. Screenshot mode writes nothing, so a refused or a passed save writes nothing either.
///
/// 1.7 (docs/R1_7_CONTRACT.md §2, §3.15, §6.5, 0q-31): one argument, off unless given, so without it every photo, UI test and
/// fixture is what 1.6.1 made: `--screenshot-items month|week|day|selected|label-sheet|pdf-pages|missing|settings` (`items`,
/// `ItemShot`, Support/ScreenshotItems.swift), the photos, the PDF and the text labels of the step "Item shots (1.7)" and of
/// `ItemsUITests`, drawn in code at launch (no file from outside, nobody's photo). The demo page of the set's kind carries
/// its items (`demoPage`'s `items`); the screen puts their bodies in the screenshot store (`ScreenshotItems.prepareAtLaunch`).
/// Not a `Sheet` (its 11 cases are fixed, F-4). Nothing is stored and nothing touches iCloud.
///
/// 1.8 (docs/R1_8_CONTRACT.md §3.14, §5.5, §6.5, 0r-23, 0r-38): three arguments, off unless given, so without them every photo, UI
/// test and fixture is what 1.7 made (Support/ScreenshotRelief.swift has their values and samples): `--screenshot-relief on|off`
/// (`relief`, `ReliefShot`; without it off: 1.7's flat picture, no writable all-day row), `--screenshot-card
/// day:YYYY-MM-DD|event:<sample id>[:scroll]` (`card`, `CardShot`: the screen opens that card) and `--screenshot-band-ink`
/// (`bandInk`, a flag: sample handwriting in the all-day row, `bandInkPage`; seen with `--screenshot-relief on` only). Not a
/// `Sheet` (its 11 cases are fixed, F-4). No tip of TipKit shows in the screenshot procedure (`launchConfig`). Nor does the row that
/// offers the former all-day band's handwriting, but with `--screenshot-band-restore` (`bandRestore`, `ofTheOldBand`).
/// `--screenshot-ink-stall <ms>` (`inkStall`, `InkStaysUITests` alone): the main thread stands still that long after each stroke.
///
/// 1.9: one argument, off unless given, so without it every photo, UI test and fixture is what 1.8 made: `--screenshot-start-hour
/// <0-12>` (`startHour`): 設定 「表示開始時刻」 in memory for this launch (`StartHourChoice.atLaunch`; the device's own is never read).
/// `--screenshot-offset` and `--screenshot-offset-x` place the paper whatever it says. The demo then has one event at 5:00 (`demoEvents`).
enum ScreenshotMode {
    /// The sheets a screenshot can show (`--screenshot-sheet`; M3b contract §5, M4 contract §6.6,
    /// M5 contract §7.5: `paywall`, M6 contract §3.5: `export`, 1.1 (M7A_CONTRACT §7.3): `info`,
    /// 1.2 (docs/M7B_CONTRACT.md §7.4, §10.7): `holidays`, `week-start`).
    enum Sheet: String, CaseIterable, Sendable {
        case create, edit, lasso, settings, sync, `import`, paywall, export, info, holidays
        case weekStart = "week-start"
    }

    /// `--screenshot-toolbar` (1.1, §7.3): the toolbar starts collapsed, its dock button in the bottom
    /// left (`collapsed`) or the bottom right (`collapsed-right`). nil (no value or an unknown one) =
    /// the expanded bar, as before.
    enum ToolbarShot: String, Equatable, Sendable, CaseIterable {
        case collapsed
        case collapsedRight = "collapsed-right"

        /// The state the screen starts in (`ToolbarMode.collapsed` for both).
        var mode: ToolbarMode { .collapsed }

        /// The corner of the dock button.
        var edge: ToolbarEdge {
            switch self {
            case .collapsed: return .leading
            case .collapsedRight: return .trailing
            }
        }
    }

    /// `--screenshot-tool` (1.1, §7.3): the tool the screen starts with. nil (no value or an unknown
    /// one) = the default pen. `--screenshot-sheet lasso` wins (it needs the lasso; `parse` then
    /// reports `.lasso` here).
    enum ToolShot: String, Equatable, Sendable, CaseIterable {
        case eraser, marker, lasso, event

        /// The canvas tool: the eraser, the default marker (黄), the lasso, the 予定 tool.
        var canvasTool: CanvasTool {
            switch self {
            case .eraser: return .eraser
            case .marker: return .ink(InkPresets.defaultMarker)
            case .lasso: return .lasso
            case .event: return .eventRect
            }
        }

        /// The eraser starts as the toolbar's (`EraserOrigin.toolbar`), so the toolbar's note shows
        /// 「（消すとペンに戻ります）」; nil for the other tools.
        var eraserOrigin: EraserOrigin? {
            self == .eraser ? .toolbar : nil
        }
    }

    /// `--screenshot-span` (1.3, docs/M7C_CONTRACT.md §3.12): `on` opens the week and the day joined sideways (the
    /// user's default), `off` one page at a time as without it. nil (no value or an unknown one) = off: screenshot
    /// mode's default is the one-page path, so the photos and the UI tests of 1.2.3 do not change.
    enum SpanShot: String, Equatable, Sendable, CaseIterable {
        case on, off
    }

    /// `--screenshot-span-guide` (1.3, §3.12, §3.14, §8.1): the card of the first-time guide for its photos, or N-8.
    /// `auto` (no value or an unknown one): the card 「指でも書く」 as it is now chooses; `one`: the card of one finger
    /// (N-4 / N-6, 「指でも書く」 off); `two`: the card of two fingers (N-5 / N-7, on); `stage-two`: the notice of
    /// stage 2 (N-8) instead of a card.
    enum GuideShot: String, Equatable, Sendable, CaseIterable {
        case auto, one, two
        case stageTwo = "stage-two"

        /// The 「指でも書く」 the card's words are chosen with (`SpanGuide.text(kind:allowFinger:)`): off for `one`,
        /// on for `two`, else the screen's `current` value.
        func allowFinger(current: Bool) -> Bool {
            switch self {
            case .one: return false
            case .two: return true
            case .auto, .stageTwo: return current
            }
        }
    }

    /// `--screenshot-drag` (1.5, docs/R1_5_CONTRACT.md §2.1, §6.5, 0i-24): the state a photo of the finger opens in (an
    /// XCUITest cannot stop in the middle of a long press to take it): the week's event lifted (`lifted`), selected with its
    /// handles and menu (`selected`), the toast with 「取り消す」 after a move (`undo`), the iPad's draft box of a long press on
    /// an empty slot (`create`), the iPhone's 「ここに予定を作る」 (`create-here`), the day's event lifted (`day-lifted`), the
    /// month's menu of a long press (`month-menu`). nil (no value or an unknown one) = none. The screen builds the state;
    /// the page is `--screenshot-page`'s (`page` is the one each state is meant for). Not a `Sheet` (its 11 cases are fixed).
    /// It does not make the writable demo (`Config.usesDemoEventBook`, 0i-24).
    enum DragShot: String, Equatable, Sendable, CaseIterable {
        case lifted, selected, undo, create
        case createHere = "create-here"
        case dayLifted = "day-lifted"
        case monthMenu = "month-menu"

        /// The page the state is meant for: the day for `day-lifted`, the month for `month-menu`, else the week.
        var page: PageKind {
            switch self {
            case .dayLifted: return .day
            case .monthMenu: return .month
            case .lifted, .selected, .undo, .create, .createHere: return .week
            }
        }
    }

    /// `--screenshot-settings-section` (1.3, §3.12; docs/M7C.md, wave D's text decision 10): the section of the settings
    /// the `settings` sheet scrolls to (`SettingsScreen.scrollToPageOnAppear`). Not a `Sheet` (its 11 cases are fixed by
    /// 1.2.3's tests): the argument opens the `settings` sheet itself.
    enum SettingsSection: String, Equatable, Sendable, CaseIterable {
        case page
    }

    /// `--screenshot-repeat` (1.6, docs/R1_6_CONTRACT.md §2.1, §3.12): the repeat the event sheet opens with. nil (no value or
    /// an unknown one) = none: a new event's 「しない」 and the demo's events as they are (none repeats). Not a `Sheet` (its 11
    /// cases are fixed by 1.2.3's tests, F-4), as `--screenshot-settings-section` is not; unlike that one it opens no sheet
    /// itself (the photos and the UI tests pass `--screenshot-sheet create` or `edit` with it).
    /// - `create-weekly`: the create sheet starts at 毎週 with 回数 10 (`repeatChoice`) and the demo's title (`repeatTitle`;
    ///   the photos and UI test 1).
    /// - `edit-custom`: the edit sheet's event (`editDemoEventId`) reads as a repeat these choices cannot express, open
    ///   (`repeatNow`: 「カスタム」, its note, no row 「終わり」; the photos and UI test 3). Screenshot mode's `isRecurring` stays
    ///   false (`EventStoreModel.isRecurring`), so that sheet is no recurring edit: it shows how the row looks, nothing more.
    /// - `end-before`: the create sheet starts at 毎週 ending on the day before its start (`repeatChoice`) and the demo's
    ///   title (`repeatTitle`), which the save refuses with `event.error.repeatEndBeforeStart` (UI test 2 only; no photo).
    enum RepeatShot: String, Equatable, Sendable, CaseIterable {
        case createWeekly = "create-weekly"
        case editCustom = "edit-custom"
        case endBefore = "end-before"
    }

    /// `--screenshot-date` (1.6.1, docs/R1_6_1_CONTRACT.md §2.1, §3.9, §5.5, §6.5, 0n-15): the state the create sheet's date
    /// rows open in. nil (no value or an unknown one) = none: the create sheet as 1.6 opened it (the demo's all-day day, nothing
    /// open). Not a `Sheet` (its 11 cases are fixed by 1.2.3's tests, F-4), as `--screenshot-repeat` is not, and like that one it
    /// opens no sheet itself (the photos and the UI tests pass `--screenshot-sheet create` with it). Only the create sheet's
    /// init reads it (`dateShot(_:)`): the edit sheet never changes with it. Five values (the first edition's `end-day` and
    /// `end-time` had no photo and no test, so the second left them out):
    /// - `timed`: timed (the demo's all-day day turned timed by `setAllDay(false)`: 9:00–10:00), nothing open (the photos and
    ///   UI test 1).
    /// - `start-day`: timed, 「開始」's calendar open (the photos and UI test 2).
    /// - `start-time`: timed, 「開始」's time wheel open (the photos).
    /// - `end-before`: timed with the end an hour before the start on the start's day (struck, `endIsBeforeStart`), 「終了」's
    ///   time wheel open, and the demo's title (`dateTitle`), so that 「保存」 gets past the title's check to the dates' red text
    ///   and closes the wheel (the photos and UI test 4).
    /// - `repeat-end`: all-day as the demo opens, the repeat at 毎週 ending on 「日付」 (as the two menus leave it), the
    ///   calendar of that 「日付」 open (the photos and UI test 5).
    enum DateShot: String, Equatable, Sendable, CaseIterable {
        case timed
        case startDay = "start-day"
        case startTime = "start-time"
        case endBefore = "end-before"
        case repeatEnd = "repeat-end"

        /// The create sheet's first `openField` (§3.9): none for `timed`, 「開始」's calendar for `start-day`, its time wheel for
        /// `start-time`, 「終了」's time wheel for `end-before`, the repeat's 「日付」 calendar for `repeat-end`. The sheet puts
        /// it with `State(initialValue:)` (the one assignment besides `EventDateField.next` and `.after`, §3.2) and scrolls to
        /// it on appearing, since no `.onChange` fires for a first value (§3.2, R21).
        var openField: EventDateField? {
            switch self {
            case .timed: return nil
            case .startDay: return .startDay
            case .startTime: return .startTime
            case .endBefore: return .endTime
            case .repeatEnd: return .repeatEnd
            }
        }

        /// What the state does to the create sheet's form (§3.9), through the form's own functions only. The demo's create
        /// sheet is all-day (`createDemoDay`), so `timed`, `start-day`, `start-time` and `end-before` first turn it timed
        /// (`setAllDay(false)`: the remembered 9:00–10:00 on the start's day). `end-before` then puts the end an hour before
        /// the start on the start's day (`setEndDay`, `setEndTime(minute: startMinute - 60)`; a start before 1:00 gives 0:00,
        /// still not after the start, so it is struck whatever the start) and, when the title is empty, gives the demo's
        /// title in `language` (`dateTitle`): the save checks the title first, and UI test 4 types nothing (0n-16).
        /// `repeat-end` keeps the demo's all-day day and sets the repeat as the menus 「繰り返し」 毎週 and 「終わり」 日付 do
        /// (`repeatEndDay` stays nil: the default end day, `EventEditorForm.defaultEndDay(after:)`, the same day of the next
        /// month). Nothing else of the form changes.
        func apply(to form: inout EventEditorForm, language: UILanguage = L.language) {
            switch self {
            case .timed, .startDay, .startTime:
                form.setAllDay(false)
            case .endBefore:
                form.setAllDay(false)
                form.setEndDay(form.startDay)
                form.setEndTime(minute: form.startMinute - 60)
                if form.title.isEmpty, let title = ScreenshotMode.dateTitle(self, language: language) {
                    form.title = title
                }
            case .repeatEnd:
                form.repeatPick = .weekly
                form.repeatEndKind = .date
            }
        }
    }

    /// The tool a screenshot starts with (§7.3): the lasso for the `lasso` sheet or a preselection
    /// (`--screenshot-select`), else `config.tool`'s, else the default pen (黒・中; the remembered pen
    /// is never read in screenshot mode).
    static func startTool(_ config: Config) -> CanvasTool {
        if config.sheet == .lasso || !config.select.isEmpty { return .lasso }
        return config.tool?.canvasTool ?? .ink(startPen(config))
    }

    /// 1.4.2 (§3.11): the pen a screenshot starts with: the default pen (黒・中), in the first dot's colour when
    /// `--screenshot-pen-slots` gave the dots.
    static func startPen(_ config: Config) -> InkStyle {
        guard let first = config.penSlots?.first else { return ToolbarPalette.defaultPen }
        return InkStyle(tool: .pen, colorHex: first, width: ToolbarPalette.defaultPen.width)
    }

    /// The strokes the canvas selects once its zoom is known: the month's wave for the `lasso` sheet,
    /// else `--screenshot-select`'s ids (unknown ids are ignored by the canvas); none in normal use.
    static func initialSelection(_ config: Config?) -> [String] {
        guard let config else { return [] }
        return config.sheet == .lasso ? [lassoDemoStrokeId] : config.select
    }

    struct Config: Equatable, Sendable {
        var page: PageKind
        var month: YearMonth
        /// The instant that counts as "now" (the 「今日」 mark), so a screenshot never depends on the clock.
        var today: Date
        /// The day the page opens on: the 7th of `month` (the week / day pages show that day).
        var focus: DayKey
        /// The sheet to open on the month page; nil = none (`--screenshot-page` then decides the page).
        var sheet: Sheet?
        /// `--screenshot-landscape`: the screen asks the window scene for landscape once it is active
        /// (M4B contract §6.4; an iPhone follows, an iPad does not).
        var landscape: Bool = false
        /// `--screenshot-zoom`: the ratio to the page's opening zoom the canvas opens at (M4C contract
        /// §5.3, 1.1.1). 1 unless the value is finite and positive; a ratio past `maxZoom` or below the
        /// minimum is clamped by the canvas (担当 P). 1.4.1: `fit` is 1 here and `zoomFit` below.
        var zoomRatio: CGFloat = 1
        /// `--screenshot-offset "x,y"`: the paper point (lu) shown at the top left; nil when the value
        /// is not two finite numbers (the canvas then uses its usual first position).
        var offset: CGPoint? = nil
        /// `--screenshot-readonly` (M5 contract §7.5): the store is
        /// `StoreModel.screenshotDemo(access: .readOnly(.notSubscribed))` (`CalendarRootScreen` passes
        /// this to `StoreModel.make(screenshotReadOnly:)`, M5-34). Combines with a sheet.
        var readOnly: Bool = false
        /// `--screenshot-toolbar` (1.1, §7.3): nil = the expanded bar.
        var toolbar: ToolbarShot? = nil
        /// `--screenshot-tool` (1.1, §7.3): nil = the default pen; `.lasso` with the `lasso` sheet.
        var tool: ToolShot? = nil
        /// `--screenshot-grown` (1.1, §7.3): the demo pages carry the two strokes that grow the memo
        /// area of the month and the free memo area of the day (`demoPage(kind:focus:grown:)`).
        var grown: Bool = false
        /// `--screenshot-probe` (the UI tests): the canvas reads out its state as an accessibility value
        /// and the toasts stay `probeToastDuration`. Never passed by the photos.
        var probe: Bool = false
        /// `--screenshot-select "id1,id2"` (the UI tests): the strokes selected with the lasso at the
        /// start (`initialSelection`); empty = none. The `lasso` sheet keeps its own stroke.
        var select: [String] = []
        /// `--screenshot-empty` (1.1.1, docs/R1_1_1.md): no demo events and no demo ink, the paper as it is on
        /// a month or a year nobody has written on yet.
        var empty: Bool = false
        /// `--screenshot-tall-year` (1.1.1, docs/R1_1_1.md): the year page with a line in every row of
        /// January (`tallYearDemoPage`), with or without `empty`.
        var tallYear: Bool = false
        /// `--screenshot-pinch-hint` (1.1.1, docs/R1_1_1.md): the one-time pinch hint, for its photos.
        var pinchHint: Bool = false
        /// `--screenshot-holidays` (1.2, §7.4): the only holiday setting screenshot mode knows (the
        /// memory is not read or written). Japan unless asked, whatever the simulator's region (0-26).
        var holidays: HolidaySetting = ScreenshotMode.japanHolidays
        /// `--screenshot-week-start` (1.2, §10.7): the only week start screenshot mode knows. Monday
        /// unless asked, whatever the simulator's region (0-46).
        var weekStart: WeekStart = .monday
        /// `--screenshot-store-ink` (docs/M7B.md, FIX4): the App Store's demo ink and events.
        var storeInk: Bool = false
        // 1.3 (docs/M7C_CONTRACT.md §3.12, B_DESIGN.md §5.6). Every one off by default: the Config of the arguments
        // of 1.2.3 is the same value as before (`Config(page:month:today:focus:sheet:)` of 1.2.3's tests included).
        /// `--screenshot-span on|off`: nil = off (no value or an unknown one), the one-page path.
        var span: SpanShot? = nil
        /// `--screenshot-offset-x <pages>`: where the band opens, in pages from the focus page's middle at the middle of
        /// the canvas (−0.5: the focus page's left boundary in the middle, +1: the next page's middle); nil unless the
        /// value is a finite number (the canvas then opens with the focus page in the middle).
        var spanOffsetX: CGFloat? = nil
        /// `--screenshot-span-shift`: the pair of photos before and after a shift of the window. Parsed here; the band
        /// opens one page off (`spanOpeningOffsetX`) and the screen holds the shift until the UI test releases it.
        var spanShift: Bool = false
        /// `--screenshot-single-page`: the old versions' view, one page at a time, with the halves of the crossing demo
        /// the focus page owns (`crossingDemo`); it wins over `--screenshot-span on` (`joinsPages`).
        var singlePage: Bool = false
        /// `--screenshot-span-guide [one|two|stage-two]`: nil without it; `.auto` with no value or an unknown one.
        var spanGuide: GuideShot? = nil
        /// `--screenshot-week-memo`: the week memo below 24:00 (§5.2): the focus week's demo page gets a wave in the
        /// memo (`weekMemoStrokeId`) on both paths, and with the crossing demo a memo stroke across its left boundary
        /// (`weekMemoCrossingStrokeId`). Without it no demo page changes.
        var weekMemo: Bool = false
        /// `--screenshot-settings-section page`: the `settings` sheet scrolled to 「ページ」 (`parse` makes the sheet
        /// `settings` when none was asked for; with another sheet that sheet wins and this is nil).
        var settingsSection: SettingsSection? = nil
        // 1.4 (docs/M7D_CONTRACT.md §2.1, §4.2, §7.3). Both off by default: the Config of every earlier argument is the same
        // value as before.
        /// `--screenshot-measure`: the `duo measure:` lines (`ScreenshotMode.measure`, §4.2). Nothing on the screen changes.
        var measure: Bool = false
        /// `--screenshot-pencil-phone`: 「指でも書く」 saved off at the start of the launch (`launchConfig`), so the Duo's App
        /// Store photos show the toolbar as an iPad's photos do (§7.1, §7.3, 0d-41). A simulator's data, never a user's.
        var pencilPhone: Bool = false
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §2.1, §4.1, §4.10, 0e-12, 0e-21). Off by default: the Config of every earlier argument
        // is the same value as before.
        /// `--screenshot-hand left|right`: the hand the header is laid out for (`ScreenshotMode.hand`); nil (no value or an
        /// unknown one) = the right hand. Screenshot mode never reads or writes `layout.hand` (nor `toolbar.collapsedEdge`).
        var hand: Hand? = nil
        /// 1.4.1 (§4.10, 0e-21): `--screenshot-palette top|left|right` (`bottom` too, the edge without it): the edge the open
        /// toolbar starts on (`ScreenshotMode.paletteEdge`); nil (no value or an unknown one) = the bottom. Screenshot mode never
        /// reads or writes `toolbar.paletteEdge`.
        var palette: PaletteEdge? = nil
        /// 1.4.1 (§4.7, §7.4, 0e-18): `--screenshot-palette-drag <edge>`: the screen shows a drag of the grip held over that
        /// edge (the bar faded in its slot, the round puck, the outlines with that edge as the target); nil = no drag.
        var paletteDrag: PaletteEdge? = nil
        /// 1.4.1's rework (§16.3.7): `--screenshot-zoom fit`: a week or a day opens at 等倍 (`ScreenshotMode.zoomFit`, the
        /// canvas's `initialFit`); `zoomRatio` stays 1. False without it or with a number (the ratio's way, as before).
        var zoomFit: Bool = false
        /// 1.4.1's second rework (§17.2, §17.4): `--screenshot-palette-menu`, a flag without a value: the screen opens the
        /// 「動かす」 button's choice of edges once the button shows (a window that allows two edges or more). Off by default,
        /// so the Config of every earlier argument is the same value as before.
        var paletteMenu: Bool = false
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §2.1, §4.7). Nil by default: the Config of every earlier argument is the same value as
        // before.
        /// `--screenshot-memo-paper ruled|dots|plain`: the memo areas' pattern (`MemoPaperStyle.prepareAtLaunch`); nil (no value
        /// or an unknown one) = the ruled paper. Screenshot mode never reads or writes `paper.memoStyle`.
        var memoPaper: MemoPaperStyle? = nil
        /// 1.4.2 (§3.11, 0f-18): `--screenshot-color-panel`, a flag without a value: the lit dot's colour panel opens once the bar
        /// is laid out (the photos of the panel). Off by default.
        var colorPanel: Bool = false
        /// 1.4.2 (§3.11): `--screenshot-pen-slots <six hex, by commas>`: the six dots (lower-case "#rrggbb"); nil (no value, not six
        /// pieces, a piece that is not a colour, or two alike) = the first six colours.
        var penSlots: [String]? = nil
        /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §12.4, 0g-31): `--screenshot-span-crossing all`: the joined month's window adds
        /// the strokes drawn across its memo band at the focus page's left boundary (`monthCrossingStrokes`), one held by
        /// each page; any other value, or none, is off. Kept apart from 1.3's crossing demo (`crossingSamples`,
        /// `crossingDemoStrokeIds` stays empty for a month). D1y: the joined year's window likewise adds the two strokes
        /// written on the 20th's row from the left year's December into the focus year's January (`yearCrossingStrokes`;
        /// `crossingDemoStrokeIds` stays empty for a year too).
        var spanCrossingAll: Bool = false
        /// 1.4.3 (§2.1, §12.5, 0g-31): `--screenshot-month-tall`, a flag: the month right of the photos' focus month has
        /// taller rows (`monthTallStrokes` in its grid and `monthTallEvents` on its 18th), so the three forms of the joined
        /// months (ア・イ・ウ) look different; short of the 6th row's cap (§4.1 4, the lead's decision 6). Since 1.4.4 only
        /// `monthTallEvents` make a row taller (`FixedRows`); `monthTallStrokes` overlap the rows below.
        var monthTall: Bool = false
        // 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §6.5, 0h-17). Off by default: the Config of every earlier argument is the same
        // value as before.
        /// `--screenshot-overflow`, a flag: the focus month's demo page adds 「土」 written across the line between the 8th
        /// and the 15th (`overflowMonthStrokes`, the contract's M1) and a line from the last week's row into the memo; the
        /// focus year's adds a word in the 7th of the focus month whose lower part crosses into the 8th
        /// (`overflowYearStrokes`, the contract's Y2). Ids "demo-stroke-overflow-…"; no other page and no other kind changes.
        var overflow: Bool = false
        // r15 (the owner's request of 2026-12-02). Off by default: the Config of every earlier argument is the same value as before.
        /// `--screenshot-store-memo`, a flag: with `storeInk`, the store's week and day pages add handwriting in the free memo
        /// below 24:00 (and the day in its memo column at 9:00–13:00), after their own strokes (`storeInkPage(…memo:)`). Without
        /// `storeInk` it changes no page.
        var storeMemo: Bool = false
        /// 1.9: `--screenshot-store-whole-year`, a flag: with `storeInk`, the demo of the year's photo leaves out two of the 16th's four
        /// all-day events (`wholeYearLeavesOut`). Without `storeInk` it changes no event.
        var storeWholeYear: Bool = false
        /// `storeWholeYear` on the year's own photo. On the month's the other events of that week would move up two lanes, the 13th's
        /// under the store's handwriting, and the span's page would show less of the days.
        var wholeYear: Bool { storeWholeYear && page == .year }

        // 1.5 (docs/R1_5_CONTRACT.md §2.1, §5.6, §6.5, 0i-24). Off by default: the Config of every earlier argument is the same
        // value as before.
        /// `--screenshot-event-writes`, a flag (the UI tests of the finger only): the demo events are a writable book in
        /// memory (`DemoEventBook`), which the finger's writes and 「削除」 change; EventKit is never called (E-6).
        var eventWrites: Bool = false
        /// `--screenshot-drag <state>`: the state of a photo of the finger (`DragShot`); nil (no value or an unknown one) = none.
        var drag: DragShot? = nil

        // 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.12). Nil by default: the Config of every earlier argument is the same value as
        // before.
        /// `--screenshot-repeat create-weekly|edit-custom|end-before`: the repeat the event sheet opens with (`RepeatShot`,
        /// `repeatChoice`, `repeatNow`); nil (no value or an unknown one) = none.
        var repeatShot: RepeatShot? = nil

        // 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.9). Nil by default: the Config of every earlier argument is the same value as
        // before.
        /// `--screenshot-date timed|start-day|start-time|end-before|repeat-end`: the state the create sheet's date rows open in
        /// (`DateShot`, `dateShot(_:)`); nil (no value or an unknown one) = none.
        var dateShot: DateShot? = nil

        // 1.8 (docs/R1_8_CONTRACT.md §3.14, 0r-23). Off by default: the Config of every earlier argument is the same value as before.
        /// `--screenshot-relief on|off`: nil (no value or an unknown one) = off, 1.7's flat picture (`ReliefChoice.atLaunch`).
        var relief: ReliefShot? = nil
        /// `--screenshot-card <day:…|event:…>[:scroll]`: the card the screen opens (`CardShot`); nil (no value or a wrong one) = none.
        var card: CardShot? = nil
        /// `--screenshot-band-ink`, a flag: sample handwriting in the all-day row (`bandInkPage`).
        var bandInk: Bool = false
        /// `--screenshot-band-restore`, a flag: the demo's handwriting is of the former all-day band's days (`ofTheOldBand`).
        var bandRestore: Bool = false
        /// `--screenshot-ink-stall <ms>`: how long the main thread stands still after PencilKit's End (`InkStays.lifted`), at most 1 s; 0
        /// (no value or a wrong one) = not at all.
        var inkStall: TimeInterval = 0

        // 1.9. Nil by default: the Config of every earlier argument is the same value as before.
        /// `--screenshot-start-hour <0-12>`: the hour a week or a day opens at (`StartHourChoice`); nil (no value or a wrong one) = 「自動」.
        var startHour: Int? = nil

        /// 1.5: the demo events are the writable book (`DemoEventBook.atLaunch`) with `--screenshot-event-writes` only
        /// (docs/R1_5_CONTRACT.md §2.1, §3.10, 0i-24; `--screenshot-drag` alone does not make it, so `demoEventState` and
        /// the `events.state` element stay away from the photos). Without it, screenshot mode's writes do nothing, as in 1.4.4.
        var usesDemoEventBook: Bool {
            eventWrites
        }

        /// 1.3: the window opens joined (week and day): `--screenshot-span on` without `--screenshot-single-page`.
        var joinsPages: Bool {
            span == .on && !singlePage
        }

        /// 1.3: the demo pages carry the crossing demo (`spanDemoPage(…crossing:)`): with `--screenshot-span on` (the
        /// window) and with `--screenshot-single-page` (the halves of the focus page). Never without either.
        var crossingDemo: Bool {
            span == .on || singlePage
        }

        /// 1.3: the page offset the band opens at: `--screenshot-offset-x`, else +1 with `--screenshot-span-shift` (the
        /// next page in the middle, so the first stop moves the focus and the window shifts), else nil.
        var spanOpeningOffsetX: CGFloat? {
            spanOffsetX ?? (spanShift ? 1 : nil)
        }
    }

    /// 1.3 (§3.12, §5.1 of the wave's plan): screenshot mode's 「前後のページを横につなげる」, in memory only (nothing is
    /// stored in screenshot mode): `--screenshot-span on` at launch (`pageSpanAtLaunch`), then what 設定 › ページ was last
    /// switched to in this run. The settings sheet opens with it (`SettingsScreen.initialPageSpan`), so a sheet opened
    /// again shows the path the screen is on. Read and written on the main actor only; nothing outside screenshot mode
    /// reads it.
    @MainActor static var pageSpan: Bool = pageSpanAtLaunch(current)

    /// The switch at launch: on only with `--screenshot-span on` (nil, normal use: off).
    static func pageSpanAtLaunch(_ config: Config?) -> Bool {
        config?.span == .on
    }

    /// Screenshot mode's holidays unless `--screenshot-holidays` says otherwise (0-26).
    static let japanHolidays: HolidaySetting = HolidayRegion(code: "JP").map(HolidaySetting.region) ?? .automatic

    /// How long a toast stays with `--screenshot-probe` (the read-only photo's 20 s, M5-24).
    static let probeToastDuration: TimeInterval = 20

    /// Parsed once from the launch arguments; nil in normal use. 1.4: through `launchConfig` (`--screenshot-pencil-phone`).
    static let current: Config? = launchConfig(ProcessInfo.processInfo.arguments, defaults: .standard)

    static var isActive: Bool { current != nil }

    /// 1.4 (§2.1, §4.2): `--screenshot-measure` was given (the screen's calls of `measure` may be skipped without it).
    static var isMeasuring: Bool { current?.measure == true }

    /// 1.4 (docs/M7D_CONTRACT.md §2.1, §7.3): the launch's config (`current`): `parse`, and with `--screenshot-pencil-phone`
    /// 「指でも書く」 saved off (`savePencilPhone`) before anything reads it: `current` is first read in
    /// `CalendarRootScreen.init`, before its `appear()` writes the first launch's default and before any `@AppStorage` is read.
    /// `parse` itself writes nothing (the tests call it with any arguments).
    /// 1.8 (§3.14, 0r-38, RF-25): the screenshot procedure's entrance: no tip of TipKit shows in it (`hideTips`; the photos and
    /// the UI tests with the probe). Not called in normal use.
    static func launchConfig(_ arguments: [String], defaults: UserDefaults, hideTips: () -> Void = { Tips.hideAllTipsForTesting() }) -> Config? {
        let config = parse(arguments)
        if config != nil { hideTips() }
        if config?.pencilPhone == true {
            savePencilPhone(defaults)
        }
        return config
    }

    /// The mark of who wrote 「指でも書く」 (`PencilPhone.markKey`, docs/M7D_CONTRACT.md §2.1, §4.8).
    static let fingerMarkKey = PencilPhone.markKey

    /// `--screenshot-pencil-phone` (§7.3): 「指でも書く」 off (`allowFingerDrawing` false), already chosen
    /// (`allowFingerDrawingChosen` true, so `appear()` does not write the phone's default over it), and no mark, which
    /// `FingerDefault` reads as carried over from 1.3: with 「指でも書く」 off nothing of §4.8's table changes it, whatever the
    /// hinge says (a mark another install left would read as moved, and where no hinge answers that value would be turned on
    /// again). A UserDefaults argument of the same key (`-allowFingerDrawing …`) still wins over it, as it does over any
    /// stored value.
    static func savePencilPhone(_ defaults: UserDefaults) {
        defaults.set(false, forKey: AppSettings.allowFingerKey)
        defaults.set(true, forKey: AppSettings.allowFingerChosenKey)
        defaults.removeObject(forKey: fingerMarkKey)
    }

    static func parse(_ arguments: [String]) -> Config? {
        guard arguments.contains("--screenshot-mode") else { return nil }
        var month = YearMonth.current()
        if let index = arguments.firstIndex(of: "--screenshot-month"), index + 1 < arguments.count,
           let parsed = parseMonth(arguments[index + 1]) {
            month = parsed
        }
        var page = PageKind.month
        if let index = arguments.firstIndex(of: "--screenshot-page"), index + 1 < arguments.count,
           let parsed = PageKind(rawValue: arguments[index + 1]) {
            page = parsed
        }
        var sheet: Sheet?
        if let index = arguments.firstIndex(of: "--screenshot-sheet"), index + 1 < arguments.count {
            sheet = Sheet(rawValue: arguments[index + 1]) // an unknown value → no sheet
        }
        // 1.3 (§3.12): the settings at a section are the `settings` sheet; another sheet asked for wins.
        var settingsSection: SettingsSection?
        if let index = arguments.firstIndex(of: "--screenshot-settings-section"), index + 1 < arguments.count {
            settingsSection = SettingsSection(rawValue: arguments[index + 1]) // an unknown value → nil
        }
        if settingsSection != nil, sheet == nil { sheet = .settings }
        if sheet != .settings { settingsSection = nil }
        // A sheet always sits on the month page (M3b contract §5): it wins over `--screenshot-page`.
        if sheet != nil { page = .month }
        let landscape = arguments.contains("--screenshot-landscape")
        // M4c: the zoom ratio and the paper offset stay even with a sheet (they act on the month page).
        var zoomRatio: CGFloat = 1
        if let index = arguments.firstIndex(of: "--screenshot-zoom"), index + 1 < arguments.count,
           let parsed = parseZoomRatio(arguments[index + 1]) {
            zoomRatio = parsed
        }
        // 1.4.1's rework (§16.3.7): `fit` (the word alone) is 等倍 of a week or a day; `parseZoomRatio` reads it as nil, so the
        // ratio above stays 1.
        var zoomFit = false
        if let index = arguments.firstIndex(of: "--screenshot-zoom"), index + 1 < arguments.count {
            zoomFit = arguments[index + 1] == zoomFitValue
        }
        var offset: CGPoint?
        if let index = arguments.firstIndex(of: "--screenshot-offset"), index + 1 < arguments.count {
            offset = parseOffset(arguments[index + 1]) // an unreadable value → nil
        }
        // M5: the read-only sample (M5_CONTRACT §7.5).
        let readOnly = arguments.contains("--screenshot-readonly")
        // 1.1 (§7.3): the folded toolbar, the first tool, the grown demo pages. Unknown values → nil.
        var toolbar: ToolbarShot?
        if let index = arguments.firstIndex(of: "--screenshot-toolbar"), index + 1 < arguments.count {
            toolbar = ToolbarShot(rawValue: arguments[index + 1])
        }
        var tool: ToolShot?
        if let index = arguments.firstIndex(of: "--screenshot-tool"), index + 1 < arguments.count {
            tool = ToolShot(rawValue: arguments[index + 1])
        }
        // The UI tests' preselection: ids separated by commas (empty pieces dropped).
        var select: [String] = []
        if let index = arguments.firstIndex(of: "--screenshot-select"), index + 1 < arguments.count {
            select = arguments[index + 1].split(separator: ",").map(String.init)
        }
        // The lasso sheet and a preselection need the lasso (the selected strokes keep their frame): it wins.
        if sheet == .lasso || !select.isEmpty { tool = .lasso }
        let grown = arguments.contains("--screenshot-grown")
        let probe = arguments.contains("--screenshot-probe")
        let empty = arguments.contains("--screenshot-empty")
        let tallYear = arguments.contains("--screenshot-tall-year")
        let pinchHint = arguments.contains("--screenshot-pinch-hint")
        // 1.2 (§7.4, §10.7): a missing or broken value is Japan / Monday, not the simulator's region.
        var holidays = japanHolidays
        if let index = arguments.firstIndex(of: "--screenshot-holidays"), index + 1 < arguments.count {
            holidays = parseHolidays(arguments[index + 1]) ?? japanHolidays
        }
        var weekStart = WeekStart.monday
        if let index = arguments.firstIndex(of: "--screenshot-week-start"), index + 1 < arguments.count {
            weekStart = parseWeekStart(arguments[index + 1]) ?? .monday
        }
        let storeInk = arguments.contains("--screenshot-store-ink")
        // 1.3 (§3.12): the joined pages' arguments. A missing or broken value is off (nil), never a guess.
        var span: SpanShot?
        if let index = arguments.firstIndex(of: "--screenshot-span"), index + 1 < arguments.count {
            span = SpanShot(rawValue: arguments[index + 1])
        }
        var spanOffsetX: CGFloat?
        if let index = arguments.firstIndex(of: "--screenshot-offset-x"), index + 1 < arguments.count {
            spanOffsetX = parseSpanOffsetX(arguments[index + 1])
        }
        let spanShift = arguments.contains("--screenshot-span-shift")
        let singlePage = arguments.contains("--screenshot-single-page")
        var spanGuide: GuideShot?
        if let index = arguments.firstIndex(of: "--screenshot-span-guide") {
            // The value may be left out (the next argument is then another one, or none): the card as 「指でも書く」 is.
            spanGuide = index + 1 < arguments.count ? GuideShot(rawValue: arguments[index + 1]) ?? .auto : .auto
        }
        let weekMemo = arguments.contains("--screenshot-week-memo")
        // 1.4 (§2.1, §4.2, §7.3): flags without a value.
        let measure = arguments.contains("--screenshot-measure")
        let pencilPhone = arguments.contains("--screenshot-pencil-phone")
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.1, §4.10): the hand. A missing or unknown value is nil (the right hand).
        var hand: Hand?
        if let index = arguments.firstIndex(of: "--screenshot-hand"), index + 1 < arguments.count {
            hand = Hand(rawValue: arguments[index + 1])
        }
        // 1.4.1 (docs/R1_4_1_CONTRACT.md §4.10, §7.4): the toolbar's edge and the drag's look. A missing or unknown value is nil.
        var palette: PaletteEdge?
        if let index = arguments.firstIndex(of: "--screenshot-palette"), index + 1 < arguments.count {
            palette = PaletteEdge(rawValue: arguments[index + 1])
        }
        var paletteDrag: PaletteEdge?
        if let index = arguments.firstIndex(of: "--screenshot-palette-drag"), index + 1 < arguments.count {
            paletteDrag = PaletteEdge(rawValue: arguments[index + 1])
        }
        // 1.4.1's second rework (§17.4): the 「動かす」 button's choice of edges, open for its photo.
        let paletteMenu = arguments.contains("--screenshot-palette-menu")
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §4.7): the memo paper's pattern. A missing or unknown value is nil (the ruled paper).
        var memoPaper: MemoPaperStyle?
        if let index = arguments.firstIndex(of: "--screenshot-memo-paper"), index + 1 < arguments.count {
            memoPaper = MemoPaperStyle(rawValue: arguments[index + 1])
        }
        // 1.4.2 (docs/R1_4_2_CONTRACT.md §3.11): the colour panel open for its photos, and the six dots. A missing or unreadable
        // value is nil (the first six colours).
        let colorPanel = arguments.contains("--screenshot-color-panel")
        var penSlots: [String]?
        if let index = arguments.firstIndex(of: "--screenshot-pen-slots"), index + 1 < arguments.count {
            penSlots = parsePenSlots(arguments[index + 1])
        }
        // 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, 0g-31): the month's crossing sample (only the value `all`) and the tall right
        // neighbour (a flag).
        var spanCrossingAll = false
        if let index = arguments.firstIndex(of: "--screenshot-span-crossing"), index + 1 < arguments.count {
            spanCrossingAll = arguments[index + 1] == spanCrossingAllValue
        }
        let monthTall = arguments.contains("--screenshot-month-tall")
        // 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §6.5): the overflow sample (a flag).
        let overflow = arguments.contains("--screenshot-overflow")
        // r15: the store's free memo (a flag; it acts only with --screenshot-store-ink).
        let storeMemo = arguments.contains("--screenshot-store-memo")
        // 1.9: the store's year with its last row whole (a flag; it acts only with --screenshot-store-ink).
        let storeWholeYear = arguments.contains("--screenshot-store-whole-year")

        // 1.5 (docs/R1_5_CONTRACT.md §2.1, §6.5): the writable demo (a flag) and the finger's photo state (an unknown value is nil).
        let eventWrites = arguments.contains("--screenshot-event-writes")
        var drag: DragShot?
        if let index = arguments.firstIndex(of: "--screenshot-drag"), index + 1 < arguments.count {
            drag = DragShot(rawValue: arguments[index + 1])
        }
        // 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.12): the event sheet's repeat for the photos and the UI tests. A missing or unknown
        // value is nil (none); it opens no sheet by itself.
        var repeatShot: RepeatShot?
        if let index = arguments.firstIndex(of: "--screenshot-repeat"), index + 1 < arguments.count {
            repeatShot = RepeatShot(rawValue: arguments[index + 1])
        }
        // 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.9): the create sheet's date rows for the photos and the UI tests. A missing or
        // unknown value is nil (none); it opens no sheet by itself.
        var dateShot: DateShot?
        if let index = arguments.firstIndex(of: "--screenshot-date"), index + 1 < arguments.count {
            dateShot = DateShot(rawValue: arguments[index + 1])
        }
        // 1.8 (docs/R1_8_CONTRACT.md §3.14): the relief (off without it), the card the screen opens and the all-day row's sample. A
        // missing or unknown value is nil.
        var relief: ReliefShot?
        if let index = arguments.firstIndex(of: "--screenshot-relief"), index + 1 < arguments.count {
            relief = ReliefShot(rawValue: arguments[index + 1])
        }
        var card: CardShot?
        if let index = arguments.firstIndex(of: "--screenshot-card"), index + 1 < arguments.count {
            card = CardShot(argument: arguments[index + 1])
        }
        let bandInk = arguments.contains("--screenshot-band-ink")
        let bandRestore = arguments.contains("--screenshot-band-restore")
        var inkStall: TimeInterval = 0
        if let index = arguments.firstIndex(of: "--screenshot-ink-stall"), index + 1 < arguments.count, let ms = Int(arguments[index + 1]) {
            inkStall = TimeInterval(min(max(ms, 0), 1000)) / 1000
        }
        // 1.9: the hour a week or a day opens at. A missing or unknown value is nil.
        var startHour: Int?
        if let index = arguments.firstIndex(of: "--screenshot-start-hour"), index + 1 < arguments.count,
           let hour = Int(arguments[index + 1]), StartHourChoice.hours.contains(hour) {
            startHour = hour
        }
        return Config(page: page, month: month, today: todayInstant(for: month), focus: focusDay(for: month), sheet: sheet, landscape: landscape, zoomRatio: zoomRatio, offset: offset, readOnly: readOnly, toolbar: toolbar, tool: tool, grown: grown, probe: probe, select: select, empty: empty, tallYear: tallYear, pinchHint: pinchHint, holidays: holidays, weekStart: weekStart, storeInk: storeInk,
                      span: span, spanOffsetX: spanOffsetX, spanShift: spanShift, singlePage: singlePage, spanGuide: spanGuide, weekMemo: weekMemo, settingsSection: settingsSection,
                      measure: measure, pencilPhone: pencilPhone,
                      hand: hand, palette: palette, paletteDrag: paletteDrag, zoomFit: zoomFit, paletteMenu: paletteMenu,
                      memoPaper: memoPaper, colorPanel: colorPanel, penSlots: penSlots,
                      spanCrossingAll: spanCrossingAll, monthTall: monthTall, overflow: overflow, storeMemo: storeMemo, storeWholeYear: storeWholeYear,
                      eventWrites: eventWrites, drag: drag, repeatShot: repeatShot, dateShot: dateShot,
                      relief: relief, card: card, bandInk: bandInk, bandRestore: bandRestore, inkStall: inkStall,
                      startHour: startHour)
    }

    /// 1.6 (docs/R1_6_CONTRACT.md §3.12, 0m-12): the count `create-weekly` starts with (the sheet's default count, 回数 10).
    static let repeatShotCount = 10

    /// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.12): the choice the create sheet starts with (`EventEditorSheet.init` for the mode
    /// `.create` reads it with `ScreenshotMode.current`, as `HolidaySettingsSection` reads `holidays`; `openCreate` is not
    /// changed, F-10). `create-weekly`: 毎週 with 回数 10. `end-before`: 毎週 ending on the day before the day of `start` in
    /// `calendar` (the app passes `DayKey.deviceCalendar` and the draft's start), which the save refuses
    /// (`EventRepeat.check`: `.repeatEndBeforeStart`). nil — the sheet's own start, 「しない」 — for `edit-custom`, without the
    /// argument, and outside screenshot mode (`config` nil).
    static func repeatChoice(_ config: Config?, start: Date, calendar: Calendar) -> RepeatChoice? {
        switch config?.repeatShot {
        case .createWeekly?:
            return RepeatChoice(frequency: .weekly, end: .count(repeatShotCount))
        case .endBefore?:
            return RepeatChoice(frequency: .weekly, end: .until(DayKey(start, calendar: calendar).adding(days: -1)))
        case .editCustom?, nil:
            return nil
        }
    }

    /// 1.6 (docs/R1_6_CONTRACT.md §3.12, §5.5, 0m-17; the D1 review): the title the create sheet starts with under
    /// `create-weekly` and `end-before`: the demo month's weekly meeting (`demo.event.weeklyMeeting` in `language`, a key the
    /// demo already has, so no key is added). The save checks the title before the repeat (§3.8: an empty title is refused
    /// first) and the create sheet opens without one, so with this title 「保存」 reaches the repeat's check and
    /// `RepeatSheetUITests` only read words and press 「保存」 and 「キャンセル」 (no typing, §5.5). nil — the sheet's own, empty
    /// title — for `edit-custom`, without the argument and outside screenshot mode (`config` nil).
    static func repeatTitle(_ config: Config?, language: UILanguage = L.language) -> String? {
        switch config?.repeatShot {
        case .createWeekly?, .endBefore?:
            return L.text("demo.event.weeklyMeeting", in: language)
        case .editCustom?, nil:
            return nil
        }
    }

    /// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.1 1, §3.12): screenshot mode's answer of `EventStoreModel.repeatNow(eventId:)` (the
    /// model reads it instead of the service there, and still writes its `event repeat open` line through the closed gate):
    /// with `edit-custom`, the edit sheet's event (`editDemoEventId`) is 「カスタム」 and open; every other event, every other
    /// value, no argument and normal use (`config` nil) give `RepeatNow()` (no repeat, open), since no demo event repeats
    /// (F-5) and the demo book is not changed.
    static func repeatNow(_ config: Config?, eventId: String) -> RepeatNow {
        guard config?.repeatShot == .editCustom, eventId == editDemoEventId else { return RepeatNow() }
        return RepeatNow(shown: .custom, lock: .open)
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §2.1, §3.9, 0n-15): the state the create sheet's date rows open in, read by
    /// `EventEditorSheet.init` for the mode `.create` only, with `ScreenshotMode.current` (as `repeatChoice` is; `openCreate` is
    /// not changed, F-10): the sheet applies it to its form (`DateShot.apply(to:language:)`) after the repeat's first choice and
    /// starts its `openField` at `DateShot.openField`. nil — the create sheet as 1.6 opened it — without the argument, for an
    /// unknown value and outside screenshot mode (`config` nil).
    static func dateShot(_ config: Config?) -> DateShot? {
        config?.dateShot
    }

    /// 1.6.1 (docs/R1_6_1_CONTRACT.md §3.9, §5.5 4, 0n-16): the title `end-before` gives the create sheet when it has none: the
    /// demo month's weekly meeting (`demo.event.weeklyMeeting` in `language`, the key 1.6's `repeatTitle` gives, so no key is
    /// added). The save checks the title before the dates (`EventEditorForm.draft`), so with it 「保存」 is refused with the
    /// dates' red text and closes the open wheel (UI test 4 types nothing). nil — the sheet's own, empty title — for the other
    /// four states, whose photos and UI tests never save.
    static func dateTitle(_ shot: DateShot, language: UILanguage = L.language) -> String? {
        switch shot {
        case .endBefore:
            return L.text("demo.event.weeklyMeeting", in: language)
        case .timed, .startDay, .startTime, .repeatEnd:
            return nil
        }
    }

    /// 1.4.3 (§2.1): the value of `--screenshot-span-crossing` that turns `Config.spanCrossingAll` on.
    static let spanCrossingAllValue = "all"

    /// 1.4.2 (§3.11): "#92400e,#6b7280,…" → the six lower-case "#rrggbb"; nil unless there are six pieces, each a colour
    /// (`InkColors.normalized`: "#rgb" or "#rrggbb", either case), none twice.
    static func parsePenSlots(_ text: String) -> [String]? {
        let pieces = text.split(separator: ",", omittingEmptySubsequences: false).map { InkColors.normalized(String($0)) }
        guard pieces.count == ToolbarPalette.defaultSlots.count else { return nil }
        let slots = pieces.compactMap { $0 }
        guard slots.count == pieces.count, Set(slots).count == slots.count else { return nil }
        return slots
    }

    /// 1.4.1's rework (§16.3.7): the value of `--screenshot-zoom` that is 等倍 (`Config.zoomFit`) rather than a ratio.
    static let zoomFitValue = "fit"

    /// 1.4.1's rework (docs/R1_4_1_CONTRACT.md §16.3.4, §16.3.7): whether a page of `kind` opens at 等倍 (the screen's
    /// `currentFit`, the canvas's `initialFit`). In screenshot mode (`config` not nil) `--screenshot-zoom fit` on a week or a
    /// day, whatever `stored` says (the memory is ignored there, so a simulator that kept a value cannot change a photo;
    /// `hand(_:stored:)`'s shape); in normal use `stored` (`AppSettings.zoomFit(for:)`, never true for a month or a year).
    /// The screen still asks `ZoomReset.followsFit(kind)` first, as §16.3.4 writes it.
    static func zoomFit(_ config: Config?, kind: PageKind, stored: Bool) -> Bool {
        guard let config else { return stored }
        return config.zoomFit && ZoomReset.followsFit(kind)
    }

    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.1, §4.10, 0e-12, 0e-21): the hand the header is laid out for. In screenshot mode
    /// (`config` not nil) `--screenshot-hand`, the right hand without it, whatever `stored` says (the memory is never read
    /// there, so a simulator that kept a value cannot change a photo); in normal use the stored value (`Hand(stored:)`).
    static func hand(_ config: Config?, stored: String?) -> Hand {
        guard let config else { return Hand(stored: stored) }
        return config.hand ?? .right
    }

    /// 1.4.1 (docs/R1_4_1_CONTRACT.md §4.10, 0e-21): the edge the open toolbar is kept on (before `ToolbarLogic.effectiveEdge`
    /// says whether the window allows it). In screenshot mode (`config` not nil) `--screenshot-palette`, the bottom without it,
    /// whatever `stored` says: the screen starts its `@State` edge with it, and a drop there changes only that state. In
    /// normal use the stored value (`PaletteEdge(stored:)`).
    static func paletteEdge(_ config: Config?, stored: String?) -> PaletteEdge {
        guard let config else { return PaletteEdge(stored: stored) }
        return config.palette ?? .bottom
    }

    /// "-0.5" → −0.5 (pages); nil unless the text is a finite number ("abc", "inf", "nan", "" are nil). Any sign.
    static func parseSpanOffsetX(_ text: String) -> CGFloat? {
        guard let value = Double(text), value.isFinite else { return nil }
        return CGFloat(value)
    }

    /// "auto", "none", "JP", "US-CA", "NZ-South Canterbury"; nil for anything else. (`HolidaySetting`
    /// itself reads a broken stored value as automatic; a broken argument is Japan here.)
    static func parseHolidays(_ text: String) -> HolidaySetting? {
        switch text {
        case "auto": return .automatic
        case "none": return HolidaySetting.none
        default: return HolidayRegion(code: text).map(HolidaySetting.region)
        }
    }

    /// "auto" (what the region gives, `WeekStartChoice`), "monday", "sunday"; nil for anything else.
    static func parseWeekStart(_ text: String) -> WeekStart? {
        WeekStartChoice.Setting(rawValue: text).map(WeekStartChoice.resolve)
    }

    /// "2" → 2; nil unless the text is a finite positive number ("abc", "0", "-1", "inf" are nil).
    static func parseZoomRatio(_ text: String) -> CGFloat? {
        guard let value = Double(text), value.isFinite, value > 0 else { return nil }
        return CGFloat(value)
    }

    /// "400,200" → (400, 200); nil unless the text is exactly two finite numbers joined by a comma
    /// ("400", "a,b" and "1,2,3" are nil).
    static func parseOffset(_ text: String) -> CGPoint? {
        let parts = text.split(separator: ",", omittingEmptySubsequences: false)
        guard parts.count == 2, let x = Double(parts[0]), let y = Double(parts[1]), x.isFinite, y.isFinite else { return nil }
        return CGPoint(x: x, y: y)
    }

    /// "2026-10" → 2026年10月; nil for anything else.
    static func parseMonth(_ text: String) -> YearMonth? {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 2, let year = Int(parts[0]), let month = Int(parts[1]),
              year >= 1, (1...12).contains(month) else { return nil }
        return YearMonth(year: year, month: month)
    }

    /// The 7th of the month (a Wednesday in 2026-10, so the 「今日」 column sits mid-week).
    static func focusDay(for month: YearMonth) -> DayKey {
        day(7, of: month)
    }

    /// 10:00 on the 7th of the month (a plain weekday in 2026-10, so the 「今日」 circle is visible).
    static func todayInstant(for month: YearMonth) -> Date {
        focusDay(for: month).startOfDay(in: DayKey.deviceCalendar).addingTimeInterval(10 * 3600)
    }

    private static func day(_ d: Int, of month: YearMonth) -> DayKey {
        DayKey(year: month.year, month: month.month, day: min(d, DayKey.daysInMonth(year: month.year, month: month.month)))
    }

    // MARK: - Demo calendars and events

    struct DemoCalendar: Sendable {
        var id: String
        var title: String
        /// "#rrggbb", as `EventKitService.hexString` would produce for a calendar colour.
        var colorHex: String
    }

    /// The four demo calendars with their titles in `language` (the ids and the colours do not change).
    static func calendars(language: UILanguage) -> [DemoCalendar] {
        [
            DemoCalendar(id: "demo-work", title: L.text("demo.calendar.work", in: language), colorHex: "#4285f4"),
            DemoCalendar(id: "demo-family", title: L.text("demo.calendar.family", in: language), colorHex: "#33b679"),
            DemoCalendar(id: "demo-personal", title: L.text("demo.calendar.personal", in: language), colorHex: "#e67c73"),
            DemoCalendar(id: "demo-events", title: L.text("demo.calendar.events", in: language), colorHex: "#f6bf26"),
        ]
    }

    static func calendarTitle(forCalendarId id: String, language: UILanguage = L.language) -> String {
        calendars(language: language).first { $0.id == id }?.title ?? ""
    }

    /// The demo calendars as the settings screen and the sheets show them (M3b contract §5): all
    /// four writable, under the source 「見本」.
    static var calendarOptions: [CalendarOption] {
        calendarOptions(language: L.language)
    }

    /// `calendarOptions` in `language` (1.2, §7.4).
    static func calendarOptions(language: UILanguage) -> [CalendarOption] {
        calendars(language: language).map { demo in
            CalendarOption(
                id: demo.id,
                title: demo.title,
                colorHex: demo.colorHex,
                sourceTitle: L.text("demo.source", in: language),
                isWritable: true,
                isSubscribed: false,
                isBirthday: false
            )
        }
    }

    /// The stroke the `lasso` sheet selects: the wavy pen stroke in the cell of the 14th
    /// (`demoPage(for:)`), so the frame and the 「予定にする／削除／選択解除」 menu are visible.
    static let lassoDemoStrokeId = "demo-stroke-wave"

    /// The event the `edit` sheet opens: 家族旅行 (all-day, the 9th–13th, calendar 家族).
    static let editDemoEventId = "demo-3"

    /// The day the `create` sheet proposes (all-day) in `month`: the 14th.
    static func createDemoDay(for month: YearMonth) -> DayKey {
        day(14, of: month)
    }

    // MARK: - Demo sync (M4 contract §6.6)

    /// The 「最後に同期」 of the demo engine (`SyncEngine.screenshotDemo(now:)`): 3 minutes before
    /// `today` (10:00 on the 7th → 9:57), so the `sync` sheet shows a fixed 「保存済み」 time.
    static func demoLastSyncAt(for today: Date) -> Date {
        today.addingTimeInterval(-180)
    }

    /// What the `import` sheet shows as the finished import: 「Web 版の手書きを取り込みました（12 ページ・348 本）」.
    static let importDemoOutcome = ImportOutcome(pagesChanged: 12, strokesAdded: 348, pagesSeen: 12)

    /// The sample month (designed around 2026-10, whose 1st is a Thursday; day numbers are reused
    /// for any month): timed events on several days, five of them on the 20th (→ 2 chips + 「+3件」);
    /// all-day events including 家族旅行 over five days across a week boundary (9th–13th) and four
    /// all-day events on the 16th (that row grows to four lanes). M3a adds the 7th (「今日」): an all-day
    /// 締切 and three timed events, two of them overlapping (10:00–11:30 and 10:30–11:00) so the week
    /// and day pages show the two-column layout. Ids are fixed, so the layout is identical from run
    /// to run; the M3a events come last so the M2 ids do not move. `empty` (1.1.1; by default
    /// `--screenshot-empty` of the running screenshot mode, so false in normal use and in the tests): none.
    /// `language` (1.2, §7.4) only changes the titles; the events and their ids are the same.
    /// `storeInk` (docs/M7B.md, FIX4; by default `--screenshot-store-ink`, so false in normal use and in the
    /// tests) moves the 7th's call to 12:30: side by side with the meeting, the words of both were cut in
    /// the App Store's week photo. Everything else is the same, ids included.
    /// `monthTall` (1.4.3, docs/R1_4_3_CONTRACT.md §2.1, §12.5; by default `--screenshot-month-tall`, so false in normal use
    /// and in the tests) adds, after every event above (so no id moves), `monthTallEvents`: all-day events on the 18th of
    /// the next month, a day no grid of `month` holds (neither week start), so only the right neighbour's row grows.
    /// `startHour` (1.9; by default `--screenshot-start-hour`, so nil in normal use and in the tests): with an hour one more event, last,
    /// 5:00–5:30 of the 7th: every other one begins at 9:00 or later, and something has to lie above the hour for its sign to show.
    /// `wholeYear` (1.9; by default `--screenshot-store-whole-year` on the year's photo, so false in normal use and in the tests): read
    /// only with `storeInk`, the events of `wholeYearLeavesOut` are not there; the others keep their ids.
    static func demoEvents(for month: YearMonth, empty: Bool = ScreenshotMode.current?.empty ?? false, language: UILanguage = L.language, storeInk: Bool = ScreenshotMode.current?.storeInk ?? false,
                           monthTall: Bool = ScreenshotMode.current?.monthTall ?? false, startHour: Int? = ScreenshotMode.current?.startHour,
                           wholeYear: Bool = ScreenshotMode.current?.wholeYear ?? false) -> [LayoutEvent] {
        if empty { return [] }
        let calendar = DayKey.deviceCalendar
        let demoCalendars = calendars(language: language)
        let work = 0, family = 1, personal = 2, events = 3
        var out: [LayoutEvent] = []

        func instant(_ d: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            day(d, of: month).startOfDay(in: calendar).addingTimeInterval(TimeInterval(hour * 3600 + minute * 60))
        }
        func timed(_ title: String, _ d: Int, _ hour: Int, _ minute: Int = 0, minutes: Int = 60, in cal: Int) {
            let start = instant(d, hour, minute)
            out.append(LayoutEvent(
                id: "demo-\(out.count + 1)",
                title: title,
                allDay: false,
                start: start,
                end: start.addingTimeInterval(TimeInterval(minutes * 60)),
                colorHex: demoCalendars[cal].colorHex,
                calendarId: demoCalendars[cal].id
            ))
        }
        func allDay(_ title: String, _ d: Int, days: Int = 1, in cal: Int) {
            let first = day(d, of: month)
            out.append(LayoutEvent(
                id: "demo-\(out.count + 1)",
                title: title,
                allDay: true,
                start: first.startOfDay(in: calendar),
                end: first.adding(days: days).startOfDay(in: calendar), // exclusive next midnight
                colorHex: demoCalendars[cal].colorHex,
                calendarId: demoCalendars[cal].id
            ))
        }

        // All-day (M2)
        allDay(L.text("demo.event.sportsDay", in: language), 3, in: events)
        allDay(L.text("demo.event.camping", in: language), 4, days: 2, in: family)
        allDay(L.text("demo.event.familyTrip", in: language), 9, days: 5, in: family)
        allDay(L.text("demo.event.reportDeadline", in: language), 16, in: work)
        allDay(L.text("demo.event.checkup", in: language), 16, in: personal)
        allDay(L.text("demo.event.trashDay", in: language), 16, in: family)
        allDay(L.text("demo.event.birthday", in: language), 16, in: family)
        allDay(L.text("demo.event.businessTrip", in: language), 21, days: 2, in: work)
        allDay(L.text("demo.event.payday", in: language), 25, in: personal)

        // Timed (M2)
        timed(L.text("demo.event.dentist", in: language), 2, 10, in: personal)
        timed(L.text("demo.event.weeklyMeeting", in: language), 6, 10, in: work)
        timed(L.text("demo.event.report", in: language), 8, 15, minutes: 30, in: work)
        timed(L.text("demo.event.clinic", in: language), 9, 14, in: personal)
        timed(L.text("demo.event.weeklyMeeting", in: language), 13, 10, in: work)
        timed(L.text("demo.event.morningMeeting", in: language), 20, 9, minutes: 15, in: work)
        timed(L.text("demo.event.weeklyMeeting", in: language), 20, 10, in: work)
        timed(L.text("demo.event.oneOnOne", in: language), 20, 13, minutes: 30, in: work)
        timed(L.text("demo.event.review", in: language), 20, 15, in: work)
        timed(L.text("demo.event.farewell", in: language), 20, 18, minutes: 120, in: personal)
        timed(L.text("demo.event.drinks", in: language), 23, 19, minutes: 120, in: personal)
        timed(L.text("demo.event.weeklyMeeting", in: language), 27, 10, in: work)
        timed(L.text("demo.event.lunch", in: language), 28, 11, 30, minutes: 90, in: family)

        // The 7th, 「今日」 (M3a): the month row stays 175 high (28 + 25 + 3×20 + 40 = 153).
        allDay(L.text("demo.event.deadline", in: language), 7, in: personal)
        timed(L.text("demo.event.meeting", in: language), 7, 10, minutes: 90, in: work)
        if storeInk {
            timed(L.text("demo.event.call", in: language), 7, 12, 30, minutes: 30, in: personal)
        } else {
            timed(L.text("demo.event.call", in: language), 7, 10, 30, minutes: 30, in: personal)
        }
        timed(L.text("demo.event.dentalCheck", in: language), 7, 14, in: personal)

        if monthTall {
            out += monthTallEvents(after: month, firstId: out.count + 1, calendars: demoCalendars, language: language)
        }
        if startHour != nil {
            timed(L.text("demo.event.trashDay", in: language), 7, 5, minutes: 30, in: family)
        }
        if storeInk && wholeYear { out.removeAll { wholeYearLeavesOut.contains($0.id) } }
        return out
    }

    /// 1.9 (`--screenshot-store-whole-year`): the 16th's report and rubbish day. A row of the year holds two all-day events in its
    /// 60 lu (`YearLayoutEngine.rowHeight`); the 16th's four made it 96, and the 13-inch photo of 1.8 ended in the 31st's numbers.
    /// The check-up and the birthday stay.
    static let wholeYearLeavesOut: Set<String> = ["demo-4", "demo-6"]

    /// 1.4.3 (`--screenshot-month-tall`, docs/R1_4_3_CONTRACT.md §2.1, §12.5): five all-day events on the 18th of the month
    /// after `month` (ids from "demo-<firstId>", titles of the demo's own words, so no new text), so that month's row of
    /// the 18th has five lanes: 28 + 5 × 25 + 40 = 193 lu, above the 175 of a plain row (`MonthLayoutEngine.rowHeight`).
    static func monthTallEvents(after month: YearMonth, firstId: Int, calendars demoCalendars: [DemoCalendar],
                                language: UILanguage = L.language) -> [LayoutEvent] {
        let calendar = DayKey.deviceCalendar
        let next = month.next
        let day = DayKey(year: next.year, month: next.month, day: min(monthTallEventDay, DayKey.daysInMonth(year: next.year, month: next.month)))
        let titles = [L.text("demo.event.reportDeadline", in: language), L.text("demo.event.checkup", in: language),
                      L.text("demo.event.birthday", in: language), L.text("demo.event.trashDay", in: language),
                      L.text("demo.event.payday", in: language)]
        let colours = [0, 2, 1, 1, 2]
        return titles.enumerated().map { n, title in
            let cal = demoCalendars[colours[n] % demoCalendars.count]
            return LayoutEvent(id: "demo-\(firstId + n)", title: title, allDay: true,
                               start: day.startOfDay(in: calendar), end: day.adding(days: 1).startOfDay(in: calendar),
                               colorHex: cal.colorHex, calendarId: cal.id)
        }
    }

    /// The day of the next month that `monthTallEvents` fill (its row is not the row of `monthTallStrokes`' day).
    static let monthTallEventDay = 18

    // MARK: - Demo ink

    /// A few strokes for the page `kind` opened on `focus` (contract §7), so PencilKit's rendering
    /// path and the cell anchoring of every page are exercised. Points are cell-relative lu, as in a
    /// stored page. `grown` (1.1, M7A_CONTRACT §7.3; by default `--screenshot-grown` of the running
    /// screenshot mode, so false in normal use and in the tests) adds one stroke deep in the month's
    /// memo area and one in the day's free memo area below 24:00; without it the pages are exactly
    /// those of 1.0.1 (the paper of the photos does not change). `empty` (1.1.1; likewise by default
    /// `--screenshot-empty`): the page with no strokes at all, whatever `grown` says. `tallYear` (1.1.1;
    /// likewise `--screenshot-tall-year`): the year page is `tallYearDemoPage`, whatever `empty` says.
    /// `weekStart` (1.2, §10.5): the week page's id and columns; **without it the paper and the page id
    /// would disagree and the ledger stops on `onPageMismatch`**. The default Monday is the page of the
    /// fixtures, byte for byte (K-7). No language: the demo ink is the same in every language.
    /// `storeInk` (docs/M7B.md, FIX4; likewise `--screenshot-store-ink`): the App Store's page
    /// (`storeInkPage`), whatever `grown` says; `tallYear` and `empty` win over it. Without it the pages are
    /// unchanged, bit for bit. `weekMemo` (1.3, §5.2; likewise `--screenshot-week-memo`): the week page adds a
    /// wave in the memo below 24:00 (`weekMemoStrokeId`, cell `extra`); without it the week is unchanged.
    /// `overflow` (1.4.4, docs/R1_4_4_CONTRACT.md §2.1, §6.5; likewise `--screenshot-overflow`): the month's page adds
    /// `overflowMonthStrokes` (its last week's row read on `weekStart`'s grid), the year's `overflowYearStrokes`, after the
    /// demo's own (no id moves); `tallYear`, `empty` and `storeInk` win over it, and the week and the day never change.
    /// `storeMemo` (r15; likewise `--screenshot-store-memo`) is read only with `storeInk`: `storeInkPage`'s `memo`, the week's
    /// and the day's handwriting in the free memo below 24:00 after the store's own; without `storeInk` it changes nothing.
    /// `items` (1.7, docs/R1_7_CONTRACT.md §3.15; likewise `--screenshot-items`): the page of the set's kind adds the set's items
    /// (`ScreenshotItems.adding`) to the page the other arguments made, its strokes untouched; any other kind, and nil, is that
    /// page byte for byte.
    /// `bandRestore` (1.8; likewise `--screenshot-band-restore`): the same page as of the former band's days (`ofTheOldBand`).
    static func demoPage(kind: PageKind, focus: DayKey, grown: Bool = ScreenshotMode.current?.grown ?? false,
                         empty: Bool = ScreenshotMode.current?.empty ?? false,
                         tallYear: Bool = ScreenshotMode.current?.tallYear ?? false,
                         weekStart: WeekStart = .monday,
                         storeInk: Bool = ScreenshotMode.current?.storeInk ?? false,
                         weekMemo: Bool = ScreenshotMode.current?.weekMemo ?? false,
                         overflow: Bool = ScreenshotMode.current?.overflow ?? false,
                         items: ItemShot? = ScreenshotMode.items,
                         storeMemo: Bool = ScreenshotMode.current?.storeMemo ?? false,
                         bandRestore: Bool = ScreenshotMode.current?.bandRestore ?? false) -> InkPage {
        if bandRestore {
            return ofTheOldBand(demoPage(kind: kind, focus: focus, grown: grown, empty: empty, tallYear: tallYear, weekStart: weekStart,
                                         storeInk: storeInk, weekMemo: weekMemo, overflow: overflow, items: items, storeMemo: storeMemo,
                                         bandRestore: false))
        }
        if let items {
            return ScreenshotItems.adding(items, to: demoPage(kind: kind, focus: focus, grown: grown, empty: empty, tallYear: tallYear,
                                                              weekStart: weekStart, storeInk: storeInk, weekMemo: weekMemo,
                                                              overflow: overflow, items: nil, storeMemo: storeMemo, bandRestore: false))
        }
        if tallYear, kind == .year { return tallYearDemoPage(focus: focus) }
        if empty { return InkPage.empty(pageId: PageNavigation.pageId(kind, focus: focus, weekStart: weekStart)) }
        if storeInk { return storeInkPage(kind: kind, focus: focus, weekStart: weekStart, memo: storeMemo) }
        switch kind {
        case .month:
            let month = YearMonth(year: focus.year, month: focus.month)
            var page = demoPage(for: month, grown: grown)
            if overflow {
                for stroke in overflowMonthStrokes(of: month, weekStart: weekStart) {
                    page.add(stroke)
                }
            }
            return page
        case .week:
            return weekDemoPage(focus: focus, weekStart: weekStart, weekMemo: weekMemo)
        case .day:
            return dayDemoPage(focus: focus, grown: grown)
        case .year:
            var page = yearDemoPage(focus: focus)
            if overflow {
                for stroke in overflowYearStrokes(month: focus.month) {
                    page.add(stroke)
                }
            }
            return page
        }
    }

    /// The id of the `grown` month stroke: a red wave deep in the memo area (its bottom ≈ 1,009 lu;
    /// the memo area is 6,000 lu high since 1.1.1, `PaperGrowth.tailHeight`, and its PDF 1,500 lu).
    static let grownMemoStrokeId = "demo-stroke-memo-deep"
    /// The id of the `grown` day stroke: a black wave in the free memo area below 24:00 (`extra`,
    /// its bottom ≈ 309 lu; the area is 6,000 lu high since 1.1.1, and its PDF 1,100 lu).
    static let grownDayStrokeId = "demo-stroke-day-extra"
    /// The id of the week memo's demo stroke (1.3, `--screenshot-week-memo`): a blue wave in the memo below 24:00
    /// (`extra`, x 120…900, y 120…160 under 24:00; the memo is 6,000 lu high).
    static let weekMemoStrokeId = "demo-stroke-week-extra"
    /// The id of the week memo's crossing demo stroke (1.3, `--screenshot-week-memo` with the crossing demo): a green
    /// line in the memo across the focus week's left boundary, its centre right of it, so the focus week holds it (D15).
    static let weekMemoCrossingStrokeId = "demo-stroke-cross-week-memo"

    /// A fixed ms epoch; each stroke gets its own `t`.
    private static let baseTime = 1_760_000_000_000

    /// The month page with three strokes: a wavy pen stroke in the cell of the 14th, a marker line
    /// over the 「+3件」 chip of the 20th, and a dot in the memo area. `grown` adds a fourth, a red wave
    /// deep in the memo area (`grownMemoStrokeId`).
    static func demoPage(for month: YearMonth, grown: Bool = false) -> InkPage {
        var page = InkPage.empty(pageId: month.inkPageId)

        // 1. Pen, wavy, 36 points across the 14th (y ≈ 141…159, below the chip area of that row).
        page.add(InkStroke(id: "demo-stroke-wave", cell: .day(day(14, of: month)), tool: .pen, color: "#1f2937", t: baseTime,
                           points: wave(x0: 24, y0: 150, count: 36, step: 4.2, amplitude: 9)))

        // 2. Marker across the third chip (「+3件」) of the 20th: chips start at y 53 in a one-lane row.
        page.add(InkStroke(id: "demo-stroke-marker", cell: .day(day(20, of: month)), tool: .marker, color: "#fde047",
                           t: baseTime + 1_000, points: markerLine(x0: 28, y0: 103, count: 16, step: 9)))

        // 3. A dot (a tiny loop) in the memo area, red, 太 nib.
        page.add(InkStroke(id: "demo-stroke-dot", cell: .memo, tool: .pen, color: "#dc2626", t: baseTime + 2_000,
                           points: circle(cx: 80, cy: 60, radius: 1.5, count: 8, nib: 6)))

        // 4. `--screenshot-grown` (1.1): red, 40 points from (60, 1000), ±7 → bottom 1007 + 1.75.
        if grown {
            page.add(InkStroke(id: grownMemoStrokeId, cell: .memo, tool: .pen, color: "#dc2626", t: baseTime + 3_000,
                               points: wave(x0: 60, y0: 1_000, count: 40, step: 6.5, amplitude: 7)))
        }

        return page
    }

    /// Week: a wavy pen stroke on the grid at the top of the Wednesday column (y 40 ± 5, just under
    /// 0:00; the same place the M3a–M4 band stroke of that cell lands after `BandMigration`, so the
    /// demo needs no migration itself, M4B contract §2.7), a marker across the top of the 10:00
    /// 打合せ box of `focus` (the box starts at grid y 800 in that day's column). The columns follow
    /// `weekStart` (1.2): Wednesday is column 2 on a Monday week, column 3 on a Sunday week. `weekMemo` (1.3):
    /// a third stroke, a wave in the memo below 24:00 (`weekMemoStrokeId`).
    private static func weekDemoPage(focus: DayKey, weekStart: WeekStart, weekMemo: Bool) -> InkPage {
        var page = InkPage.empty(pageId: PageNavigation.pageId(.week, focus: focus, weekStart: weekStart))
        let firstDay = weekStart.firstDay(of: focus)
        let wednesday = firstDay.adding(days: (3 - firstDay.weekday + 7) % 7)
        let wednesdayX = PaperSpec.weekGutter + CGFloat(weekStart.column(of: wednesday)) * PaperSpec.weekColumnWidth
        page.add(InkStroke(id: "demo-stroke-week-wave", cell: .grid, tool: .pen, color: "#1f2937", t: baseTime,
                           points: wave(x0: wednesdayX + 12, y0: 40, count: 30, step: 5.2, amplitude: 5)))
        let column = CGFloat(weekStart.column(of: focus))
        let columnX = PaperSpec.weekGutter + column * PaperSpec.weekColumnWidth
        let boxTop = 10 * PaperSpec.weekHourHeight + 10
        page.add(InkStroke(id: "demo-stroke-week-marker", cell: .grid, tool: .marker, color: "#fde047", t: baseTime + 1_000,
                           points: markerLine(x0: columnX + 12, y0: boxTop, count: 16, step: 10)))
        // `--screenshot-week-memo` (1.3, §5.2): 53 points from (120, 140) of `extra` (paper y 2,060), ±20.
        if weekMemo {
            page.add(InkStroke(id: weekMemoStrokeId, cell: .extra, tool: .pen, color: "#2563eb", t: baseTime + 4_000,
                               points: wave(x0: 120, y0: 140, count: 53, step: 15, amplitude: 20)))
        }
        return page
    }

    /// Day: a pen circle at the top of the memo column (grid (800, 30): where the M3a–M4 band
    /// stroke lands after `BandMigration`, M4B contract §2.7) and two wavy pen lines lower in the
    /// memo area (x ≥ 660). `grown` adds a black wave in the free memo area below 24:00
    /// (`grownDayStrokeId`, cell `extra`).
    private static func dayDemoPage(focus: DayKey, grown: Bool) -> InkPage {
        var page = InkPage.empty(pageId: PageNavigation.pageId(.day, focus: focus))
        page.add(InkStroke(id: "demo-stroke-day-circle", cell: .grid, tool: .pen, color: "#2563eb", t: baseTime,
                           points: circle(cx: 800, cy: 30, radius: 14, count: 24, nib: 3.5)))
        let memoLeft = PaperSpec.dayTimelineRight + 30
        page.add(InkStroke(id: "demo-stroke-day-wave1", cell: .grid, tool: .pen, color: "#1f2937", t: baseTime + 1_000,
                           points: wave(x0: memoLeft, y0: 120, count: 40, step: 6.5, amplitude: 7)))
        page.add(InkStroke(id: "demo-stroke-day-wave2", cell: .grid, tool: .pen, color: "#1f2937", t: baseTime + 2_000,
                           points: wave(x0: memoLeft, y0: 180, count: 40, step: 6.5, amplitude: 7)))
        // `--screenshot-grown` (1.1): 40 points from (30, 300) of `extra` (paper y 2,700), ±7.
        if grown {
            page.add(InkStroke(id: grownDayStrokeId, cell: .extra, tool: .pen, color: "#1f2937", t: baseTime + 3_000,
                               points: wave(x0: 30, y0: 300, count: 40, step: 6.5, amplitude: 7)))
        }
        return page
    }

    /// Year: a red pen circle in the left 45 % of `focus`'s cell (around its weekday letter), and a
    /// short pen line in the cell of 2/30, which does not exist but can still be written on.
    private static func yearDemoPage(focus: DayKey) -> InkPage {
        var page = InkPage.empty(pageId: PageNavigation.pageId(.year, focus: focus))
        page.add(InkStroke(id: "demo-stroke-year-circle", cell: .yearDay(month: focus.month, day: focus.day), tool: .pen,
                           color: "#dc2626", t: baseTime, points: circle(cx: 14, cy: 13, radius: 11, count: 24, nib: 3.5)))
        page.add(InkStroke(id: "demo-stroke-year-line", cell: .yearDay(month: 2, day: 30), tool: .pen, color: "#1f2937",
                           t: baseTime + 1_000, points: wave(x0: 20, y0: 32, count: 14, step: 5, amplitude: 1.5)))
        return page
    }

    /// A year that grew, for the photos of its size (`--screenshot-tall-year`, docs/R1_1_1.md §2.2): the
    /// demo's year is only 2 % longer than an empty one. A line low in every row of January: bottom
    /// 68.6 + 1.5 + 1.75 = 71.85, so each row was 83.85 lu (`YearLayoutEngine.rowHeight`) and the paper
    /// about 2,600 lu. Since 1.4.4 (docs/R1_4_4_CONTRACT.md §6.4, `FixedRows`) the app hands the year no handwriting
    /// depth: the rows stay 60 lu, the paper 1,860 lu (31 × 60), and each line overlaps the next date's row (the last one
    /// runs past the paper's bottom). `YearLayoutEngine` with every depth still gives about 2,600 lu: an older version's look.
    private static func tallYearDemoPage(focus: DayKey) -> InkPage {
        var page = InkPage.empty(pageId: PageNavigation.pageId(.year, focus: focus))
        for row in 1...PaperSpec.yearRows {
            page.add(InkStroke(id: "demo-stroke-tall-year-\(row)", cell: .yearDay(month: 1, day: row), tool: .pen, color: "#1f2937",
                               t: baseTime + row * 1_000, points: wave(x0: 20, y0: 68.6, count: 14, step: 5, amplitude: 1.5)))
        }
        return page
    }

    // MARK: - Demo ink of the joined pages (1.3, docs/M7C_CONTRACT.md §3.12, B_DESIGN.md §5.6)

    /// The demo page `pageId` of a window of `kind` whose demo focus is `focus` (screenshot mode's day, the 7th: not the
    /// day the window is around now, so a page has the same strokes wherever the window moves):
    /// - the focus page (`PageNavigation.pageId(kind, focus:weekStart:)`) is `demoPage(kind:focus:…)`, byte for byte,
    ///   ids included (`ScreenshotModeTests.testDemoPageIdsMatchTheNavigation`, the UI tests' `--screenshot-select`);
    /// - another page of the kind is the demo of its own day (the same weekday for a week, the same day of the month
    ///   for a month, the same date for a year) with every id made its own (`neighborDemoId`: "-<pageId>" added, no
    ///   "|" (K-10)), so the window never holds one id on two pages;
    /// - with `crossing` (`Config.crossingDemo`), the page on the focus page's left and the focus page add the strokes
    ///   of the crossing demo that each owns (D15: the page of its bounds' centre x; its points relative to its own
    ///   cell, past the paper's edge and not cut, §4.1): a week two lines from the last night of the left week into the
    ///   first morning of the focus week, one held by each; a day one line at 18:00 above 24:00 (the focus day's) and
    ///   one in the free memo below 24:00 (the left day's). So the focus page alone (`--screenshot-single-page`, the old
    ///   versions' view) shows its line running off its LEFT edge only. Week and day only; nothing with `empty`.
    /// A page id this kind and week start do not read (another kind, the other week start's week) is an empty page.
    /// `grown`, `empty`, `tallYear` and `storeInk` are those of `demoPage`, for every page alike, except that with
    /// `storeInk` (the App Store's photos, D26) another page holds no copy of the demo: the store's handwriting would
    /// stand at the same place in every week of the photo; its only ink is its half of the crossing demo.
    /// `weekMemo` (1.3, §5.2, `--screenshot-week-memo`) is the focus week's only: its demo page gets the memo's wave
    /// (`demoPage`'s), and with `crossing` also the memo stroke across its left boundary (`weekMemoCrossingStrokeId`,
    /// centre right of the boundary, D15); no other page changes.
    /// 1.4.3 (docs/R1_4_3_CONTRACT.md §2.1, §12.4, §12.5, 0g-31): two more samples of the joined month, off unless asked (by
    /// default the running screenshot mode's arguments, so off in normal use and in the tests; `ScreenPaths.windowDemo`
    /// passes them): `crossingAll` (`--screenshot-span-crossing all`) adds `monthCrossingStrokes` to the page left of the
    /// focus month and to the focus month (one stroke each, across the memo band at that boundary); `monthTall`
    /// (`--screenshot-month-tall`) adds `monthTallStrokes` to the month right of the focus month. Neither with `empty`,
    /// neither on another kind; `crossing:` (1.3's demo, week and day) is not read for them.
    /// D1y (§5.2, §12.4): on a joined year `crossingAll` adds `yearCrossingStrokes` to the year left of the focus year and to
    /// the focus year (one stroke each, on the 20th's row across the boundary); not with `empty`, not through `crossing:`.
    /// 1.4.4 (docs/R1_4_4_CONTRACT.md §2.1, §6.5; `--screenshot-overflow`, by default the running screenshot mode's, as
    /// `weekMemo`): `overflow` is the focus page's only — the focus month or year is `demoPage`'s with its overflow sample,
    /// byte for byte; no other page changes.
    static func spanDemoPage(pageId: String, kind: PageKind, focus: DayKey, weekStart: WeekStart = .monday, crossing: Bool,
                             grown: Bool = ScreenshotMode.current?.grown ?? false,
                             empty: Bool = ScreenshotMode.current?.empty ?? false,
                             tallYear: Bool = ScreenshotMode.current?.tallYear ?? false,
                             storeInk: Bool = ScreenshotMode.current?.storeInk ?? false,
                             weekMemo: Bool = ScreenshotMode.current?.weekMemo ?? false,
                             crossingAll: Bool = ScreenshotMode.current?.spanCrossingAll ?? false,
                             monthTall: Bool = ScreenshotMode.current?.monthTall ?? false,
                             overflow: Bool = ScreenshotMode.current?.overflow ?? false) -> InkPage {
        let plan = SpanPlan(kind: kind, weekStart: weekStart, deviceClass: .iPad11, orientation: .portrait)
        guard let index = plan.index(of: pageId) else { return InkPage.empty(pageId: pageId) }
        let offset = index - plan.index(containing: focus)
        let day = demoDay(ofPageAt: offset, kind: kind, focus: focus, plan: plan, index: index)
        let focusWeekMemo = weekMemo && kind == .week && offset == 0
        var page = demoPage(kind: kind, focus: day, grown: grown, empty: empty, tallYear: tallYear, weekStart: weekStart, storeInk: storeInk,
                            weekMemo: focusWeekMemo, overflow: overflow && offset == 0)
        guard page.pageId == pageId else { return InkPage.empty(pageId: pageId) }
        if offset != 0, storeInk {
            page = InkPage.empty(pageId: pageId)
        } else if offset != 0 {
            var own = InkPage.empty(pageId: pageId)
            for stroke in page.liveStrokes.sorted(by: { $0.id < $1.id }) {
                var renamed = stroke
                renamed.id = neighborDemoId(stroke.id, pageId: pageId)
                own.add(renamed)
            }
            page = own
        }
        if crossing, !empty {
            for stroke in crossingStrokes(kind: kind, pageOffset: offset) {
                page.add(stroke)
            }
            if focusWeekMemo {
                page.add(weekMemoCrossingStroke())
            }
        }
        if kind == .month, !empty {
            if crossingAll {
                for stroke in monthCrossingStrokes(pageOffset: offset) {
                    page.add(stroke)
                }
            }
            if monthTall, offset == 1 {
                for stroke in monthTallStrokes(of: YearMonth(year: day.year, month: day.month)) {
                    page.add(stroke)
                }
            }
        }
        if kind == .year, !empty, crossingAll {
            for stroke in yearCrossingStrokes(pageOffset: offset) {
                page.add(stroke)
            }
        }
        return page
    }

    // MARK: Samples of the joined month (1.4.3, docs/R1_4_3_CONTRACT.md §2.1, §12.4, §12.5, 0g-31)

    /// The ids of `monthCrossingStrokes`: the one the left page holds and the one the focus month holds.
    static let monthCrossingStrokeIds = (left: "demo-stroke-cross-month-memo-left", focus: "demo-stroke-cross-month-memo-focus")

    /// `--screenshot-span-crossing all` on a joined month: two lines written across the memo band at the focus month's left
    /// boundary, in `memo` coordinates (y from the separator line, so they move with the band's lines, §4.1), each held by
    /// the page of its bounds' centre x (D15): one from (−320, 150) to (160, 175), centre −80, the left page's; one from
    /// (−160, 260) to (320, 285), centre +80, the focus month's. Clear of the demo's dot at (80, 60). The left page's
    /// points are in its own coordinates (x + 1,400), past its right edge and not cut (§4.1 of M7C). None on another page.
    static func monthCrossingStrokes(pageOffset: Int) -> [InkStroke] {
        let samples: [(id: String, from: CGPoint, to: CGPoint, color: String, owner: Int)] = [
            (monthCrossingStrokeIds.left, CGPoint(x: -320, y: 150), CGPoint(x: 160, y: 175), "#2563eb", -1),
            (monthCrossingStrokeIds.focus, CGPoint(x: -160, y: 260), CGPoint(x: 320, y: 285), "#16a34a", 0),
        ]
        let width = ZoomPolicy.paperWidth(.month)
        return samples.enumerated().compactMap { n, sample in
            guard sample.owner == pageOffset else { return nil }
            let dx = pageOffset == -1 ? width : 0
            let points = line(from: sample.from, to: sample.to, count: 41, amplitude: 7).enumerated().map { i, p in
                InkPoint(x: p.x + dx, y: p.y, dtMs: i * 12, sizeW: 3.5, sizeH: 3.5, opacity: 1,
                         force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
            }
            return InkStroke(id: sample.id, cell: .memo, tool: .pen, color: sample.color, t: baseTime + 24_000 + n * 1_000, points: points)
        }
    }

    /// The day of `monthTallStrokes` (its row is not the row of `monthTallEventDay`, on either week start).
    static let monthTallStrokeDay = 25

    /// `--screenshot-month-tall`: three lines written one under the other in the cell of the 25th of `month` (a list, the
    /// lowest at y 370 ± 6 of the cell, bottom about 378 lu), so its row was about 390 lu (`MonthLayoutEngine.rowHeight`:
    /// the bottom + 12), 215 above a plain row. With `monthTallEvents`' 193 lu row the month's grid was about 1,283 lu
    /// (4 × 175 + 193 + 390 on 2026-11), its bottom some 220–233 lu below the other months of the photos' window
    /// (1,050–1,063 lu): well under the reach of a 6th row's cap (about 1,025 lu, §4.1 4, the lead's decision 6), so every
    /// month of the photos reached the window's separator line.
    /// 1.4.4 (docs/R1_4_4_CONTRACT.md §6.4, 0h-18, `FixedRows`): handwriting no longer makes the row taller, so the 25th's row
    /// stays 175 lu and its second and third lines overlap the rows below; only `monthTallEvents`' 193 lu row stays (the
    /// grid about 1,068 lu). Not made again for 1.4.4 (no run of 1.4.4 takes its photos); a later version that photographs the
    /// joined months' forms again makes the rows taller with events.
    static func monthTallStrokes(of month: YearMonth) -> [InkStroke] {
        let day = DayKey(year: month.year, month: month.month, day: min(monthTallStrokeDay, DayKey.daysInMonth(year: month.year, month: month.month)))
        return [110, 240, 370].enumerated().map { n, y in
            InkStroke(id: "demo-stroke-month-tall-\(n + 1)", cell: .day(day), tool: .pen, color: "#1f2937", t: baseTime + 27_000 + n * 1_000,
                      points: wave(x0: 24, y0: CGFloat(y), count: 36, step: 4.2, amplitude: 6))
        }
    }

    // MARK: The overflow sample (1.4.4, docs/R1_4_4_CONTRACT.md §2.1, §3.1, §6.5, 0h-17)

    /// The ids of `overflowMonthStrokes`: 「土」's three strokes (written in this order) and the line into the memo.
    static let overflowMonthStrokeIds = (topBar: "demo-stroke-overflow-top-bar", vertical: "demo-stroke-overflow-vertical",
                                         bottomBar: "demo-stroke-overflow-bottom-bar", memo: "demo-stroke-overflow-memo")
    /// The two days of the month 「土」 is written across: the 8th's cell and, one row below it, the 15th's (the same
    /// weekday, so the cell right under it on either week start).
    static let overflowMonthDays = (upper: 8, lower: 15)
    /// The column of the last week's row that `overflowMonthStrokes`' line into the memo starts in (the 4th day of the row).
    static let overflowMemoColumn = 3

    /// `--screenshot-overflow` on a month: 「土」 written fast across the line between the 8th and the 15th (the contract's M1,
    /// §3.1 5, in the cells' own coordinates; each stroke filed by its bounds' centre as the ledger files it): the top bar
    /// (45…95, 155) and the vertical (70, 140…200, its bottom 201.75 lu, past a 175 lu row) in the 8th's cell, the bottom bar
    /// (30…110, 18) in the 15th's. And a line written from the last week's row into the memo, in the cell of the row's 4th day
    /// (`overflowMemoColumn` of `weekStart`'s grid): from (40, 130) to (160, 210), centred at y 170, its bottom 211.75 lu.
    /// On 1.4.4's paper (`FixedRows`) no row grows: 「土」 keeps its shape and the line overlaps the memo. An older version's
    /// look (`MonthLayoutEngine` with every depth): the 8th's row 213.75 lu with the bottom bar 38.75 lu lower, the last
    /// row 223.75 lu. The demo month's rows of the 8th and the last week are 175 lu (no demo event makes them taller).
    static func overflowMonthStrokes(of month: YearMonth, weekStart: WeekStart = .monday) -> [InkStroke] {
        let upper = CellKey.day(day(overflowMonthDays.upper, of: month))
        let lower = CellKey.day(day(overflowMonthDays.lower, of: month))
        let lastRow = MonthLayout.grid(for: month, weekStart: weekStart).allRows.last ?? []
        let memoDay = lastRow.indices.contains(overflowMemoColumn) ? lastRow[overflowMemoColumn] : day(28, of: month)
        let samples: [(id: String, cell: CellKey, from: CGPoint, to: CGPoint, count: Int)] = [
            (overflowMonthStrokeIds.topBar, upper, CGPoint(x: 45, y: 155), CGPoint(x: 95, y: 155), 11),
            (overflowMonthStrokeIds.vertical, upper, CGPoint(x: 70, y: 140), CGPoint(x: 70, y: 200), 13),
            (overflowMonthStrokeIds.bottomBar, lower, CGPoint(x: 30, y: 18), CGPoint(x: 110, y: 18), 17),
            (overflowMonthStrokeIds.memo, .day(memoDay), CGPoint(x: 40, y: 130), CGPoint(x: 160, y: 210), 25),
        ]
        return samples.enumerated().map { n, sample in
            InkStroke(id: sample.id, cell: sample.cell, tool: .pen, color: "#1f2937", t: baseTime + 33_000 + n * 1_000,
                      points: overflowPoints(from: sample.from, to: sample.to, count: sample.count))
        }
    }

    /// The ids of `overflowYearStrokes`: the word's upper part, its long stroke and its lower part.
    static let overflowYearStrokeIds = (upper: "demo-stroke-overflow-year-upper", long: "demo-stroke-overflow-year-long",
                                        lower: "demo-stroke-overflow-year-lower")
    /// The two days (rows) of the year's overflow sample: the 7th (screenshot mode's day, `focusDay(for:)`) and the 8th.
    static let overflowYearDays = (upper: 7, lower: 8)

    /// `--screenshot-overflow` on a year: a word in the 7th of `month` whose lower strokes cross into the 8th (the contract's
    /// Y2, §3.1 5, in the cells' own coordinates): the upper part (11…86, 35…55) and the long stroke (46…48, 38…72, its
    /// bottom 73.75 lu, past a 60 lu row) in the 7th's cell, the lower part (16…81, 1…10) in the 8th's. Clear of the demo's
    /// circle on the 7th (y 2…24). On 1.4.4's paper no row grows; an older version's look: the 7th's row 85.75 lu on every
    /// month and the lower part 25.75 lu lower.
    static func overflowYearStrokes(month: Int) -> [InkStroke] {
        let samples: [(id: String, day: Int, from: CGPoint, to: CGPoint, count: Int)] = [
            (overflowYearStrokeIds.upper, overflowYearDays.upper, CGPoint(x: 11, y: 35), CGPoint(x: 86, y: 55), 16),
            (overflowYearStrokeIds.long, overflowYearDays.upper, CGPoint(x: 46, y: 38), CGPoint(x: 48, y: 72), 9),
            (overflowYearStrokeIds.lower, overflowYearDays.lower, CGPoint(x: 16, y: 1), CGPoint(x: 81, y: 10), 14),
        ]
        return samples.enumerated().map { n, sample in
            InkStroke(id: sample.id, cell: .yearDay(month: month, day: sample.day), tool: .pen, color: "#1f2937",
                      t: baseTime + 37_000 + n * 1_000, points: overflowPoints(from: sample.from, to: sample.to, count: sample.count))
        }
    }

    /// `count` points of a straight pen line from `a` to `b` (`line` without a wave, so `a` and `b` are its bounds), 中 nib.
    private static func overflowPoints(from a: CGPoint, to b: CGPoint, count: Int) -> [InkPoint] {
        line(from: a, to: b, count: count, amplitude: 0).enumerated().map { i, p in
            InkPoint(x: p.x, y: p.y, dtMs: i * 12, sizeW: 3.5, sizeH: 3.5, opacity: 1,
                     force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
        }
    }

    // MARK: The sample of the joined year (1.4.3 D1y, docs/R1_4_3_CONTRACT.md §5.2, §12.4, 0g-31)

    /// The ids of `yearCrossingStrokes`: the one the left year holds and the one the focus year holds.
    static let yearCrossingStrokeIds = (left: "demo-stroke-cross-year-left", focus: "demo-stroke-cross-year-focus")

    /// The row (the day of the month) of `yearCrossingStrokes`: no demo handwriting (the demo's circle is on the 7th's row,
    /// its line on 2/30) and no demo all-day event (the 3rd, the 4th–5th, the 7th, the 9th–13th, the 16th, the 21st–22nd, the
    /// 25th of the demo month; the 20th has timed events only, which a year does not show), whatever the demo month.
    static let yearCrossingDay = 20

    /// `--screenshot-span-crossing all` on a joined year: two lines written on the 20th's row across the focus year's left
    /// boundary, from the left year's December into the focus year's day-number column and January, each held by the page of
    /// its bounds' centre x (D15, §5.2: half open, on the boundary the focus year's). x is from the boundary (the left year
    /// is x < 0): one from (−100, 30) to (40, 32), centre −30, the left year's `.yearDay(12, 20)` (its cell at x 1,288 of that
    /// year, so its points run to x 152 of the cell, past the paper's right edge at 1,400 and not cut); one from (−40, 40) to
    /// (100, 42), centre +30 in the focus year's day-number column, which is January's (`YearPageLayout.inkCell`), so its
    /// `.yearDay(1, 20)` (the cell at x 56: its points from x −96, negative). A wave of ±2 lu; y in the cell, under the cell's
    /// weekday letter (28 lu) and with the bottom at most 45.75 + 12 lu, so the row stays the plain 60 lu (no row grows).
    /// None on another page.
    static func yearCrossingStrokes(pageOffset: Int) -> [InkStroke] {
        let samples: [(id: String, from: CGPoint, to: CGPoint, color: String, owner: Int, month: Int)] = [
            (yearCrossingStrokeIds.left, CGPoint(x: -100, y: 30), CGPoint(x: 40, y: 32), "#2563eb", -1, 12),
            (yearCrossingStrokeIds.focus, CGPoint(x: -40, y: 40), CGPoint(x: 100, y: 42), "#16a34a", 0, 1),
        ]
        return samples.enumerated().compactMap { n, sample in
            guard sample.owner == pageOffset else { return nil }
            // The cell's x in its own page, and the boundary's x in that page (the left year's right edge, the focus year's 0).
            let cellX = PaperSpec.yearGutter + CGFloat(sample.month - 1) * PaperSpec.yearColumnWidth
            let boundary = pageOffset == -1 ? PaperSpec.yearWidth : 0
            let points = line(from: sample.from, to: sample.to, count: 21, amplitude: 2).enumerated().map { i, p in
                InkPoint(x: p.x + boundary - cellX, y: p.y, dtMs: i * 12, sizeW: 3.5, sizeH: 3.5, opacity: 1,
                         force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
            }
            return InkStroke(id: sample.id, cell: .yearDay(month: sample.month, day: yearCrossingDay), tool: .pen, color: sample.color,
                             t: baseTime + 30_000 + n * 1_000, points: points)
        }
    }

    /// The week memo's crossing demo stroke (1.3, §5.2), on the focus week in its own `extra` coordinates: 41 points
    /// from (−200, 330) to (280, 350) under 24:00 with a wave of ±7, so it starts on the left week's memo and its
    /// bounds' centre (x +40) is the focus week's (D15). Kept apart from `crossingSamples` (`crossingDemoStrokeIds`
    /// and the rectangles of the UI tests run again on the joined path stay as they are).
    static func weekMemoCrossingStroke() -> InkStroke {
        let points = line(from: CGPoint(x: -200, y: 330), to: CGPoint(x: 280, y: 350), count: 41, amplitude: 7).enumerated().map { i, p in
            InkPoint(x: p.x, y: p.y, dtMs: i * 12, sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
        }
        return InkStroke(id: weekMemoCrossingStrokeId, cell: .extra, tool: .pen, color: "#16a34a", t: baseTime + 22_000, points: points)
    }

    /// The id a demo stroke has on a page that is not the demo's focus page: "<id>-<pageId>"
    /// ("demo-stroke-week-wave-w-2026-09-28"; at most 128 characters like every id, K-10's "|" never).
    static func neighborDemoId(_ id: String, pageId: String) -> String {
        "\(id)-\(pageId)"
    }

    /// The ids of the crossing demo of `kind` (week and day; none for the others), on the page that holds each: the
    /// left page of the focus page's left boundary (`left`) and the focus page (`focus`).
    static func crossingDemoStrokeIds(_ kind: PageKind) -> (left: [String], focus: [String]) {
        let samples = crossingSamples(kind)
        return (samples.filter { crossingOwner($0) == -1 }.map(\.id),
                samples.filter { crossingOwner($0) == 0 }.map(\.id))
    }

    /// The day whose demo page `offset` pages from the focus page is (`index` is that page's number in `plan`).
    private static func demoDay(ofPageAt offset: Int, kind: PageKind, focus: DayKey, plan: SpanPlan, index: Int) -> DayKey {
        switch kind {
        case .day:
            return focus.adding(days: offset)
        case .week:
            return focus.adding(days: 7 * offset)
        case .month, .year:
            let first = plan.firstDay(at: index)
            let month = kind == .month ? first.month : focus.month
            return DayKey(year: first.year, month: month, day: min(focus.day, DayKey.daysInMonth(year: first.year, month: month)))
        }
    }

    /// A stroke of the crossing demo: its points with x 0 at the focus page's left boundary (the left page is x < 0) and
    /// y in its cell (`grid` from the paper's top, `extra` from 24:00).
    private struct CrossingSample {
        let id: String
        let cell: CellKey
        let color: String
        let points: [CGPoint]
    }

    /// The crossing demo (B_DESIGN.md §5.6). Placed off every rectangle the UI tests run again on the joined path use
    /// (`EraserAndBelowDayUITests`' day page: x ≥ 270 lu below 24:00; ScreenshotModeSpanTests pins it): within 260 lu of
    /// the boundary, where the demo events have no box (the week: Sunday 10/4 and Monday 10/5 of 2026-10; the day: 10/6
    /// and 10/7 after 17:30).
    private static func crossingSamples(_ kind: PageKind) -> [CrossingSample] {
        switch kind {
        case .week:
            let hour = PaperSpec.weekHourHeight
            return [
                // From the left week's last night (21:00) into the focus week's first morning (5:00): centre x −40.
                CrossingSample(id: "demo-stroke-cross-week-left", cell: .grid, color: "#1f2937",
                               points: night(from: CGPoint(x: -180, y: 21 * hour + 10), to: CGPoint(x: 100, y: 5 * hour + 20), count: 40, bow: 40)),
                // The same an hour later on both sides: centre x +40, so the focus week holds it.
                CrossingSample(id: "demo-stroke-cross-week-focus", cell: .grid, color: "#2563eb",
                               points: night(from: CGPoint(x: -100, y: 22 * hour + 30), to: CGPoint(x: 180, y: 6 * hour + 40), count: 40, bow: 40)),
            ]
        case .day:
            let hour = PaperSpec.dayHourHeight
            return [
                // Above 24:00 at about 18:00, from the left day's memo column into the focus day's timeline: centre x +40.
                CrossingSample(id: "demo-stroke-cross-day-grid", cell: .grid, color: "#2563eb",
                               points: line(from: CGPoint(x: -170, y: 18 * hour + 80), to: CGPoint(x: 250, y: 17 * hour + 60), count: 43, amplitude: 7)),
                // In the free memo below 24:00 (150 lu under it): centre x −40, so the left day holds it.
                CrossingSample(id: "demo-stroke-cross-day-memo", cell: .extra, color: "#1f2937",
                               points: line(from: CGPoint(x: -250, y: 150), to: CGPoint(x: 170, y: 160), count: 43, amplitude: 7)),
            ]
        case .month, .year:
            return []
        }
    }

    /// −1 when the sample's centre x (of its points; every point has the same nib, so the bounds' centre) is left of the
    /// boundary, else 0 (half open: on the boundary it is the focus page's, D15).
    private static func crossingOwner(_ sample: CrossingSample) -> Int {
        let xs = sample.points.map(\.x)
        let centre = ((xs.min() ?? 0) + (xs.max() ?? 0)) / 2
        return centre < 0 ? -1 : 0
    }

    /// The crossing demo's strokes the page `pageOffset` pages from the focus page holds, in its own coordinates.
    private static func crossingStrokes(kind: PageKind, pageOffset: Int) -> [InkStroke] {
        guard pageOffset == -1 || pageOffset == 0 else { return [] }
        let width = ZoomPolicy.paperWidth(kind)
        return crossingSamples(kind).enumerated().compactMap { n, sample in
            guard crossingOwner(sample) == pageOffset else { return nil }
            let dx = pageOffset == -1 ? width : 0
            let points = sample.points.enumerated().map { i, p in
                InkPoint(x: p.x + dx, y: p.y, dtMs: i * 12, sizeW: 3.5, sizeH: 3.5, opacity: 1,
                         force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3), azimuth: 0, altitude: 1.4)
            }
            return InkStroke(id: sample.id, cell: sample.cell, tool: .pen, color: sample.color, t: baseTime + 20_000 + n * 1_000, points: points)
        }
    }

    // MARK: Stroke shapes

    private static func wave(x0: CGFloat, y0: CGFloat, count: Int, step: CGFloat, amplitude: CGFloat) -> [InkPoint] {
        (0..<count).map { i in
            InkPoint(
                x: x0 + CGFloat(i) * step, y: y0 + amplitude * sin(CGFloat(i) * 0.5), dtMs: i * 12,
                sizeW: 3.5, sizeH: 3.5, opacity: 1, force: 0.5 + 0.2 * sin(CGFloat(i) * 0.3),
                azimuth: 0, altitude: 1.4
            )
        }
    }

    private static func markerLine(x0: CGFloat, y0: CGFloat, count: Int, step: CGFloat) -> [InkPoint] {
        (0..<count).map { i in
            InkPoint(
                x: x0 + CGFloat(i) * step, y: y0 + 0.4 * sin(CGFloat(i)), dtMs: i * 15,
                sizeW: 18, sizeH: 18, opacity: 1, force: 0.4, azimuth: 0, altitude: 1.4
            )
        }
    }

    /// 1.3: `count` points from `a` to `b` (x moving evenly, so `a.x` and `b.x` are the ends) with a wave of `amplitude`
    /// across it, a line written by hand.
    private static func line(from a: CGPoint, to b: CGPoint, count: Int, amplitude: CGFloat) -> [CGPoint] {
        (0..<count).map { i in
            let f = CGFloat(i) / CGFloat(max(1, count - 1))
            return CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f + amplitude * sin(CGFloat(i) * 0.5))
        }
    }

    /// 1.3: from `a` to `b` bowed `bow` to the right of the straight line, a line written across the night. With
    /// `bow` below (b.x − a.x) / π the x only grows, so `a.x` and `b.x` are the ends.
    private static func night(from a: CGPoint, to b: CGPoint, count: Int, bow: CGFloat) -> [CGPoint] {
        (0..<count).map { i in
            let f = CGFloat(i) / CGFloat(max(1, count - 1))
            return CGPoint(x: a.x + (b.x - a.x) * f + bow * sin(f * .pi), y: a.y + (b.y - a.y) * f)
        }
    }

    private static func circle(cx: CGFloat, cy: CGFloat, radius: CGFloat, count: Int, nib: CGFloat) -> [InkPoint] {
        (0...count).map { i in
            let angle = CGFloat(i) * (2 * .pi / CGFloat(count))
            return InkPoint(
                x: cx + radius * cos(angle), y: cy + radius * sin(angle), dtMs: i * 8,
                sizeW: nib, sizeH: nib, opacity: 1, force: 0.6, azimuth: 0, altitude: 1.4
            )
        }
    }
}

// MARK: - 1.4: --screenshot-measure (docs/M7D_CONTRACT.md §2.1, §4.2, §4.6, §4.7)

extension ScreenshotMode {
    /// The hinge as the measurement reads it (`hinge=`, §2.1): the status of the hinge its own `UIHingeInteraction` reports
    /// (`UIHinge.Status`: `closed`, `partiallyOpen`, `fullyOpen`, `unknown`); `nil` when the interaction reports no hinge (a
    /// hierarchy without one, every iPhone but the Duo, [S52]) or gave no answer within `measureHingeWait`; `off` where
    /// there is no API (before iOS 27.1, and Mac Catalyst: Xcode 27.2's known issue 185924957, §3.8).
    enum HingeReading: String, Equatable, Sendable, CaseIterable {
        case closed, partiallyOpen, fullyOpen, unknown
        case none = "nil"
        case off
    }

    /// How long the first line waits for the hinge's first answer (s): the 2 s `PencilPhone` waits too (§2.1). A hinge
    /// that answers later writes its line then.
    static let measureHingeWait: TimeInterval = 2

    /// What only the screen knows for the line (`CalendarRootScreen` passes it through `measure`).
    struct MeasureScreen: Equatable {
        /// The page shown.
        var kind: PageKind
        /// The paper area under the band (pt, `toolbar: paperArea=`'s).
        var paperArea: CGSize
        var weekStart: WeekStart
        /// The idiom's iPad (`ScreenPaths.device(isPad:…)`'s): the plan's class when `plan` is nil.
        var isPad: Bool
        /// Who wrote 「指でも書く」 (`PencilPhone.origin`, §4.8) and its value now.
        var origin: FingerDefault.Origin
        var finger: Bool
        /// The joined window's plan (`paths.span?.plan`); nil on one page (month, year, the setting off).
        var plan: SpanPlan?
    }

    /// The screen's call (§2.1): nothing without `--screenshot-measure` (normal use and every other photo: no line, no
    /// interaction); with it, `ScreenshotMeasure` writes the `duo measure:` line once the window is laid out and the hinge
    /// answered (or `measureHingeWait` passed), and again whenever one of its values changes (a new paper area, a new kind,
    /// the fold, the hinge's next answer, 「指でも書く」 changed by `FingerDefault`). `measurer` nil (the screen's call) is
    /// `ScreenshotMeasure.shared`, taken only past the gate (so `shared` is never made without the argument); the tests give
    /// one of their own.
    @MainActor
    static func measure(kind: PageKind, paperArea: CGSize, weekStart: WeekStart, isPad: Bool, origin: FingerDefault.Origin,
                        finger: Bool, plan: SpanPlan? = nil, measurer: ScreenshotMeasure? = nil) {
        guard isMeasuring else { return }
        (measurer ?? ScreenshotMeasure.shared).note(MeasureScreen(kind: kind, paperArea: paperArea, weekStart: weekStart,
                                                                  isPad: isPad, origin: origin, finger: finger, plan: plan))
    }

    /// The window plan the line reads: the joined window's own (`MeasureScreen.plan`), else the plan the joined path would
    /// make for this window: the class and the orientation from the screen of the window's scene (`ScreenPaths.device`, an
    /// iPad by `isPad`) and `overviewCap` `WindowClass.capsOverview` of the window (as `ScreenPaths.makeSession` passes it,
    /// §4.7). So the month and the year, which open on one page, read the numbers of their kind as KitChecks would (§4.6).
    /// The integration (r14 D1): the parts of a plan (`MeasurePlan`), not a plan of its own: the frozen
    /// `ScreenPathsSpanTests.testEveryJoinedPlanCarriesTheCap` (TESTS_1_3) allows screenshot mode one plan only, the demo
    /// page id's.
    static func measurePlan(_ screen: MeasureScreen, window: CGSize, screenSize: CGSize) -> MeasurePlan {
        if let plan = screen.plan { return MeasurePlan(plan) }
        return MeasurePlan(kind: screen.kind, deviceClass: SpanDeviceClass(screen: screenSize, isPad: screen.isPad),
                           orientation: SpanOrientation(screen: screenSize), overviewCap: WindowClass.capsOverview(windowSize: window))
    }

    /// What the line reads of a window plan (§2.1): its kind, class, orientation and cap, and the plan's V and cap of a paper
    /// area through the Kit's own rules (`SpanPlan.visiblePages(_:viewport:)`, `SpanPlan.overviewCapPages`), as
    /// `SpanPlan.visiblePages(viewport:)` and `SpanPlan.maxVisiblePages(viewport:)` compute them (§4.7 keeps those rules).
    struct MeasurePlan: Equatable {
        var kind: PageKind
        var deviceClass: SpanDeviceClass
        var orientation: SpanOrientation
        var overviewCap: Bool

        init(kind: PageKind, deviceClass: SpanDeviceClass, orientation: SpanOrientation, overviewCap: Bool) {
            self.kind = kind
            self.deviceClass = deviceClass
            self.orientation = orientation
            self.overviewCap = overviewCap
        }

        /// The joined window's plan, as it is.
        init(_ plan: SpanPlan) {
            self.init(kind: plan.kind, deviceClass: plan.deviceClass, orientation: plan.orientation, overviewCap: plan.overviewCap)
        }

        /// `SpanPlan.maxVisiblePages(viewport:)`: the cap of the paper area's own orientation when `overviewCap`; nil for a
        /// paper area not measured.
        func maxVisiblePages(viewport: CGSize) -> CGFloat? {
            guard overviewCap, viewport.width.isFinite, viewport.width > 0, viewport.height.isFinite, viewport.height > 0 else { return nil }
            return SpanPlan.overviewCapPages(kind, deviceClass: deviceClass, orientation: SpanOrientation(screen: viewport))
        }

        /// `SpanPlan.visiblePages(viewport:)`: V of the paper area, at most the cap.
        func visiblePages(viewport: CGSize) -> CGFloat {
            let v = SpanPlan.visiblePages(kind, viewport: viewport)
            guard let cap = maxVisiblePages(viewport: viewport) else { return v }
            return Swift.min(v, cap)
        }
    }

    /// The line (§2.1; pure):
    ///
    ///     duo measure: window=<w>x<h> safe=<t,l,b,r> scale=<s> screen=<w>x<h> header=<1|2> paper=<w>x<h> plan=<class>,<orient>
    ///     cap=<on|off> V=<v> R=<r> maxPages=<n|nil> capped=<bool> wide=<bool> hinge=<…> origin=<app|carried|moved|person> finger=<bool>
    ///
    /// on one line. Points with two decimals (as `toolbar: paperArea=`), V with three and the cap's pages with none (as
    /// KitChecks' `--span-state`). `header`: 1 when the window less its left and right safe areas (the screen column's
    /// width) is `CalendarRootScreen.compactWidth` or more, else 2. `cap`: the plan's `overviewCap`. `V`:
    /// `SpanPlan.visiblePages(viewport:)` of the paper area (with the cap). `R`: `SpanPlan.radius(forVisiblePages:)` of that V
    /// (KitChecks' `R=`; the window `SpanSession.windowRadius` builds is the larger of it and the plan's R).
    /// `maxPages`: `maxVisiblePages(viewport:)`. `capped`: the cap binds there (the paper area alone would show more pages at
    /// the lowest zoom than the cap lets: P-B6 イ's capped overview). `wide`: `WindowClass.isWide` of the window.
    static func measureLine(window: CGSize, safe: UIEdgeInsets, scale: CGFloat, screenSize: CGSize, paper: CGSize, plan: MeasurePlan,
                            hinge: HingeReading, origin: FingerDefault.Origin, finger: Bool) -> String {
        func pt(_ value: CGFloat) -> String { String(format: "%.2f", Double(value)) }
        func size(_ value: CGSize) -> String { "\(pt(value.width))x\(pt(value.height))" }
        let columnWidth = window.width - safe.left - safe.right
        let header = columnWidth < CalendarRootScreen.compactWidth ? 2 : 1
        let visible = plan.visiblePages(viewport: paper)
        let cap = plan.maxVisiblePages(viewport: paper)
        let capped = cap.map { SpanPlan.visiblePages(plan.kind, viewport: paper) > $0 } ?? false
        let originName: String
        switch origin {
        case .app: originName = "app"
        case .carried: originName = "carried"
        case .moved: originName = "moved"
        case .person: originName = "person"
        }
        return [
            "duo measure:",
            "window=\(size(window))",
            "safe=" + [safe.top, safe.left, safe.bottom, safe.right].map(pt).joined(separator: ","),
            "scale=\(pt(scale))",
            "screen=\(size(screenSize))",
            "header=\(header)",
            "paper=\(size(paper))",
            "plan=\(plan.deviceClass.rawValue),\(plan.orientation.rawValue)",
            "cap=\(plan.overviewCap ? "on" : "off")",
            "V=\(String(format: "%.3f", Double(visible)))",
            "R=\(SpanPlan.radius(forVisiblePages: visible))",
            "maxPages=\(cap.map { String(format: "%.0f", Double($0)) } ?? "nil")",
            "capped=\(capped)",
            "wide=\(WindowClass.isWide(window))",
            "hinge=\(hinge.rawValue)",
            "origin=\(originName)",
            "finger=\(finger)",
        ].joined(separator: " ")
    }
}

/// 1.4 (docs/M7D_CONTRACT.md §2.1, §4.2): `--screenshot-measure`'s state, on the main actor and only with that argument
/// (`ScreenshotMode.measure` returns before it otherwise): the screen's last values, the hinge as its own
/// `UIHingeInteraction` reads it, and the last line written (a line is written when it differs from that one).
///
/// The hinge is read here whatever `PencilPhone.usesHinge` says, and the reading goes nowhere but the line (never to
/// `FingerDefault`): it is what decides `usesHinge` on D1 (§4.2: a hinge on any screen of the Duo and none on the iPhone 17).
/// The interaction sits where `PencilPhone`'s does, on the window's root view (an interaction of its own beside that
/// one), so the reading is what `PencilPhone` would get there; neither is used for the layout [S52]. Its handler is
/// called with the first state and on each change [S53]. Inside `#if !targetEnvironment(macCatalyst)` and
/// `if #available(iOS 27.1, *)` (§3.8): before iOS 27.1 and on Mac Catalyst the reading is `off` at once.
///
/// 1.4 D1b (docs/M7D.md, D0b): each line goes to the app's log (NSLog) and is also appended to `lineFile`,
/// Library/Caches/duo-measure.txt in the app's data container (`measureFileName`), because `log show` on the iOS 27.x
/// simulators gives the app's NSLog lines only as `<compose failure …>`. The file's line is the logged text itself (from
/// `duo measure: ` on) and "\n"; the file is only appended to, never emptied (duo.yml deletes it before a launch and reads
/// it after the photo). Only with `--screenshot-measure`, as everything here: without it `shared` is never made.
@MainActor
final class ScreenshotMeasure {
    static let shared = ScreenshotMeasure()

    /// The file's name in Library/Caches (duo.yml reads `<data container>/Library/Caches/duo-measure.txt`).
    nonisolated static let measureFileName = "duo-measure.txt"

    /// Library/Caches/duo-measure.txt of the app's data container; nil if the caches folder is not found.
    nonisolated static var measureFile: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent(measureFileName)
    }

    /// The screen's last values; nil until the first call.
    private var screen: ScreenshotMode.MeasureScreen?
    /// nil until the hinge answered (or `measureHingeWait` passed, or there is no API).
    private var hinge: ScreenshotMode.HingeReading?
    private var watching = false
    /// The last line written (logged and appended); read by the tests.
    private(set) var lastLine: String?
    /// The wait for the hinge's first answer (the real sleep; nothing else waits here).
    private let sleep: @MainActor (TimeInterval) async -> Void
    /// Where each line is appended too (`measureFile`; the tests give a file of their own); nil: the log only.
    let lineFile: URL?

    init(sleep: @escaping @MainActor (TimeInterval) async -> Void = { try? await Task.sleep(for: .seconds($0)) },
         lineFile: URL? = ScreenshotMeasure.measureFile) {
        self.sleep = sleep
        self.lineFile = lineFile
    }

    /// Appends `line` and "\n" to `file` in one write: opened for appending (created if missing, never truncated), so every
    /// write lands at the end. No fsync: the simulator's app and the CI's `cp` share the Mac's file cache, so the line is
    /// there for the reader once written. A failure is not an error of the photo: one short note in the log (not a
    /// `duo measure:` line) and nothing else.
    static func append(_ line: String, to file: URL) {
        let descriptor = file.withUnsafeFileSystemRepresentation { path in
            path.map { open($0, O_WRONLY | O_APPEND | O_CREAT | O_CLOEXEC, 0o644) } ?? -1
        }
        guard descriptor >= 0 else {
            NSLog("%@", "duo measure file: not opened (errno \(errno))")
            return
        }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        defer { try? handle.close() }
        do {
            try handle.write(contentsOf: Data((line + "\n").utf8))
        } catch {
            NSLog("%@", "duo measure file: not written (\(error.localizedDescription))")
        }
    }

    /// The screen's values now: starts the hinge's watch the first time a window is there, then writes the line if it can.
    func note(_ screen: ScreenshotMode.MeasureScreen) {
        self.screen = screen
        guard let window = Self.window() else { return }
        watchHinge(window)
        write()
    }

    /// The hinge's answer (or the end of the wait for it).
    func hingeAnswered(_ reading: ScreenshotMode.HingeReading) {
        hinge = reading
        write()
    }

    private func watchHinge(_ window: UIWindow) {
        guard !watching else { return }
        watching = true
        #if !targetEnvironment(macCatalyst)
        if #available(iOS 27.1, *) {
            let interaction = UIHingeInteraction { [weak self] _, update in
                // UIKit calls the handler on the main thread.
                MainActor.assumeIsolated {
                    self?.hingeAnswered(ScreenshotMeasure.reading(update.hinge))
                }
            }
            (window.rootViewController?.view ?? window).addInteraction(interaction)
            let sleep = self.sleep
            Task { @MainActor [weak self] in
                await sleep(ScreenshotMode.measureHingeWait)
                guard let self, self.hinge == nil else { return }
                NSLog("%@", "duo hinge: no answer in \(Int(ScreenshotMode.measureHingeWait)) s; the duo measure line reads it as nil")
                self.hingeAnswered(.none)
            }
            return
        }
        #endif
        hinge = .off
    }

    #if !targetEnvironment(macCatalyst)
    /// A hinge's status, or `nil` for no hinge.
    @available(iOS 27.1, *)
    private static func reading(_ hinge: UIHinge?) -> ScreenshotMode.HingeReading {
        guard let hinge else { return .none }
        switch hinge.status {
        case .closed: return .closed
        case .partiallyOpen: return .partiallyOpen
        case .fullyOpen: return .fullyOpen
        case .unknown: return .unknown
        @unknown default: return .unknown
        }
    }
    #endif

    /// Writes the line when the window, its screen and the paper area are measured and the hinge answered, and the line is
    /// not the last one written.
    private func write() {
        guard let screen, let hinge, let window = Self.window(), let screenSize = window.windowScene?.screen.bounds.size else { return }
        let size = window.bounds.size
        guard Self.measured(size), Self.measured(screen.paperArea), Self.measured(screenSize) else { return }
        let line = ScreenshotMode.measureLine(window: size, safe: window.safeAreaInsets, scale: window.traitCollection.displayScale,
                                              screenSize: screenSize, paper: screen.paperArea,
                                              plan: ScreenshotMode.measurePlan(screen, window: size, screenSize: screenSize),
                                              hinge: hinge, origin: screen.origin, finger: screen.finger)
        guard line != lastLine else { return }
        lastLine = line
        NSLog("%@", line)
        if let lineFile { Self.append(line, to: lineFile) }
    }

    /// Both sides finite and positive.
    private static func measured(_ size: CGSize) -> Bool {
        size.width.isFinite && size.height.isFinite && size.width > 0 && size.height > 0
    }

    /// The window of the active scene (the key window first), as the screen's safe area line reads it (internal for the
    /// tests, which take the hinge's interaction off its root view again).
    static func window() -> UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windows = (scenes.first { $0.activationState == .foregroundActive } ?? scenes.first)?.windows ?? []
        return windows.first(where: \.isKeyWindow) ?? windows.first
    }
}
