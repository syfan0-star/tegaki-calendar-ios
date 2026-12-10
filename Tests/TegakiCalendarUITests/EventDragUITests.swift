import UIKit
import XCTest

/// 1.5 (docs/R1_5_CONTRACT.md §5.6, §3.2–§3.9, §3.11, §8.5; the lead's decisions in docs/R1_5.md, S0'', D1a and D1b): the finger
/// on the events through UIKit, PencilKit and the real screen — what the unit tests of the canvas (`InkCanvasEventPressTests`)
/// and of the controller (`EventDragControllerTests`) cannot touch: a long press that UIKit really recognises beside PencilKit's
/// recognisers, the selected event's drag that is taken before the scroll, the finger's stroke that never stays, and the
/// screen's writes into screenshot mode's writable demo. build.yml runs it on the ui-tests job's iPhone 17 (「指でも書く」 YES,
/// the whole UI target) and in the fixed-rows-shots job on its 13-inch iPad (「指でも書く」 NO, `-only-testing` this class:
/// §6.1, 0i-26). The device's idiom picks the setting and the steps; no environment variable is read. Its steps are the
/// `event-drag UI:` lines (every line of this file's log starts so; `RESULT` lines sum each step up).
///
/// The app runs in its screenshot mode (no onboarding, no EventKit, nothing saved; the demo month 2026-10, Monday first, the
/// focus week w-2026-10-05 and the focus day 10/7) with `--screenshot-event-writes` (the demo events are a writable book in
/// memory, `DemoEventBook`, so a move, a handle, 「複製」 and 「削除」 change it) and `--screenshot-probe`, in Japanese, in
/// portrait, 「指でも書く」 already chosen. On the iPhone the week opens at twice its opening zoom with the paper point
/// (400, 1,000) lu at the top left (`--screenshot-zoom 2 --screenshot-offset 400,1000`, as S0''s test: the boxes are 46 pt
/// high, not 23), the day at (0, 1,000) and the month at (300, 100); on the iPad at the opening zoom with the week's
/// (0, 900), the day's (0, 1,000) and the month's (0, 0) at the top left. `--screenshot-span off` (one page) or `on` (the
/// joined window, the user's default): the moves and 「ここに予定を作る」 run on both paths, the menu and the selected drag
/// on the joined one, the handle and the rest on one page.
///
/// Three invisible elements read the screen out: the canvas's probe `ink-canvas` (`zoom`, the content offset `ox` / `oy` in
/// band points, `pk` PencilKit's strokes, `ink` the ledger's live strokes, `down` the touches, `trace` the canvas's last
/// tokens), `span.state` (`path=span|one`, `origin` the focus page's left edge in the band, lu, 0 on one page, `pages`,
/// `version`) and `events.state` (`count=<n>;<id> <start>/<end>;…`, the book in its order, times "yyyy-MM-dd'T'HH:mm" on the
/// device's calendar, so the demo's 14:00 reads 14:00 in any time zone). A page point (lu) is on screen at
/// frame.minX + (origin + x) · zoom − ox, frame.minY + y · zoom − oy. **A moved event's id changes** ("<item>@<seconds of the
/// new start>", the bare item again at home: EventKit's layout id, the lead's E decision 2), so the rows are read by their item
/// (the id before "@") or by their times, never by the id they had.
///
/// The trace marks (the lead's table, docs/R1_5.md D1b decision 2): the canvas's — `EP` a press began (on an event or an empty
/// slot), `ED` a selected box's or a handle's drag began, `EM` one of them ended (the finger lifted), `EPx` one was cancelled,
/// `EPp` the palm rule refused a touch, `EH<n>` the press's own strokes (n ids), `Ea` the switch of §3.7 (a) — are in the probe;
/// each step checks that every `EP` and `ED` after its mark has one `EM` or `EPx`, and that `Ea` came on the iPhone's presses
/// on an event. The screen's marks (`EL`, `EW`, `EX`, `EHx`) go to `InkTrace` alone (TestFlight's 「記録」), not to the probe,
/// so the screen's side is read from `events.state`, the toasts and the menus instead.
///
/// What the steps assert (the expectations of the parts §8.5 may cut come from `EventFeatures.current`, read out of
/// Sources/TegakiCalendar/Views/EventDragController.swift: a UI test cannot import the app; a source that cannot be read is
/// logged and every part is taken as on, the shipped value):
/// - `testALongPressMovesTheSampleAndBothUndosPutItBack` (both paths): 歯科 (`demo-26`, 10/7 14:00–15:00) pressed for the press's
///   time and 0.3 s more (0.7 s with 「指でも書く」, 0.5 s without), then 80 lu (an hour) down, 0.3 s still, up → the toast's
///   「取り消す」 (`toast.action`) pressed as soon as it stands still (one snapshot of the app a look, every 0.3 s: the frame
///   of two looks in a row alike and inside the paper, run 47312380748), from the later of them, which also holds the toast
///   「予定を移動しました」 and `events.state` (`pressToastAction`, run 47284593321): in it 歯科 reads 15:00–16:00 under another
///   id; after the tap 14:00–15:00 under its own id again and 「元に戻しました」 (the screenshot, the trace and the ink are read
///   after the tap); moved again, then the toolbar's ↶ (「元に戻す」, the bar's or the round button's) → back. On the iPhone,
///   after each move: `pk` and `ink` as before the press, read 1 s and 3 s after the trace showed the finger's lift (`Uf`)
///   and PencilKit's End (`E`) (§3.7: a slow runner must not pass by reading too early).
/// - `testReleasedInPlaceTheMenuDuplicatesAndDeletes` (joined): pressed and let go in place → the menu's three buttons 「開く」
///   「複製」「削除」 (`event.menu.*`, counted in one query), 「複製」 pressed at once → 27 events, the copy `demo-26-copy-1` at
///   14:00–15:00 and the original where it was (read before the toast), 「予定を複製しました」 with 「取り消す」; the copy's menu (the
///   same items), its 「削除」 → the confirmation's 「削除」 → 26 again, the original where it was, 「予定を削除しました」. A menu gone
///   before its button's tap, or seen without one of its buttons, 10 s or more after it came (at most), is pressed for once
///   more ("…, attempt 2"; `menuAndTap`), as the month's, and as the month's that line is not counted across runs (the
///   lead's decision of 12/4). On the iPhone `pk` and `ink` as before (the press that selected writes nothing).
/// - `testAHandleChangesTheLength` (one page): selected, then its bottom handle 80 lu down without a long press → 14:00–16:00,
///   「予定の時間を変えました」 with 「取り消す」; the trace has the handle's `ED` … `EM`. Between the two, for 3 s, no row of
///   PencilKit's own edit menu 「すべてを選択」「空白を挿入」 (`noPencilKitMenu`; §14.33: the iPad run 46932076951 had it come
///   1–2.5 s after the press's lift, over the bottom handle, and the handle's touch landed on it).
/// - `testASelectedEventMovesWithoutALongPressAndTheFingerOutsideScrolls` (joined; §3.2's form "taken before the scroll"):
///   selected, then dragged from its middle without a long press (`press(forDuration: 0.05, thenDragTo:)`) → 15:00–16:00;
///   selected again where it landed, then the same finger's drag from 19:00 below it → the paper scrolled (`oy` moved), the
///   event did not, and on the iPhone no stroke came (a finger does not write while an event is selected).
/// - `testOnAPhoneALongPressOnAnEmptySlotOffersCreateHere` (iPhone, both paths; P-3 D): pressed in place on Thursday 10/8 at
///   17:07 → 「ここに予定を作る」 (`event.createHere`), pressed at once at the frame of the look that saw it (it lives 5 s
///   from the lift; one look between the press and the tap, `createHereLook`) → the create sheet
///   (「予定を追加」) with 17:00 and 18:00, and after its 「キャンセル」 `pk` and `ink` as before the press (the dot went,
///   `.removeStrokes`); the trace has `EP`, `EM`, `EH1` (the press's one stroke) and the dot's landing `C+1…`, no `Ea`;
///   pressed in place at 20:07 and left → the button is seen gone 3 s or more after the lift, by a look begun within 9 s
///   of it or the first look begun after them (still up then is a failure), and the dot (one stroke more) stays.
///   With `createHere` or `fingerDrawingPress` off: the dot stays and no button comes. A press in place that brings no
///   button and came as a tap, on the app's own clock (the canvas began no press, `EP`, held its one finger from the
///   earlier of `Df` and PencilKit's `B` to `Uf` less than the press's 0.7 s, and took a tap, `T`: run 47239628051, 660 ms
///   from `B`, `Df` → `Uf` 609 ms) is pressed once more, as the band's, after its dot is taken back with ↶ and the screen
///   is checked, and only then "the press came as a tap (…), attempt 2" (`pressForCreateHere`, `cameAsATap`); that line of
///   this test in two runs is a real failure (§8.1, the lead's decision of 12/4, counted from the runs of a tree that
///   presses again; the band's are counted apart); a press held 0.7 s or longer with no button, or with no `T`, or with a
///   touch or lift not noted, is a failure, never pressed again. A first tap of the button that opened no sheet is read on
///   the app's clock (`tapLanding`): one that fell on the paper (after the press's one `EM`, one finger's `Df` and then its
///   `Uf`, no gesture begun after `EM` and no `c` between `EM` and that `Df`) 5 s or more after `EM`, the button's life,
///   came late (run 47354360173, the joined path: XCTest's synthesis of the tap stalled 3.75 s, and the tap reached the app
///   about 6.6 s after the lift, wrote a dot where the button had been and opened no sheet). When the step's one second
///   press is left (one a step: the press that came as a tap takes it too, the lead's decision of 12/5) and XCTest recorded
///   no failure meanwhile, the two dots (the press's and the tap's) are taken back with exactly two ↶, the screen is
///   checked, and only then "the tap came late (Df N ms after EM, …), attempt 2" and the slot is pressed once more; until
///   12/5 such a tap was a failure with no second press (7075c8f; the lead's decision of 12/5 changed it, docs/R1_5.md).
///   That line is not counted across runs, as the menus' late lines (the lead's decision of 12/5: it comes only when the
///   app's clock says the tap came after the button's 5 s, a slow runner's sign). Any other form fails, "「ここに予定を作る」
///   opened no create sheet (「予定を追加」; …)" with its form, the tap's times on the runner, pk and ink and the trace: a tap
///   on the paper sooner than 5 s after `EM`, no `Df` after `EM` (the tap reached no paper), no `EM` in the trace's last 48
///   tokens or more than one, not one finger, a gesture begun, `c` before the tap, late twice, or late after the press
///   that came as a tap.
/// - `testOnAnIPadALongPressOnAnEmptySlotOpensTheCreateSheet` (iPad, one page): pressed on 10/8 at 17:07, dragged to 19:05 →
///   the create sheet with 17:00 and 19:00; after its 「キャンセル」 nothing was written.
/// - `testOnAnIPadAnEventIsCarriedToTheNextWeekThatPeeks` (iPad, joined, `--screenshot-offset-x 0.25` so the next week peeks
///   on the right at the overview): 通院 (`demo-13`, Friday 10/9 14:00–15:00) to the next week's Monday → 10/12 14:00–15:00
///   (question 1's default; `carryAcrossPages` off: kept on its page, the end column, Sunday 10/11).
/// - `testOnTheDayPageTheSampleMovesDownAnHour` (one page): 歯科 on the day page, 100 lu (an hour) down → 15:00–16:00.
/// - `testOnTheMonthPageALongPressShowsTheMenuAndMovesNothing` (one page): a chip of 10/7 pressed and dragged a row down →
///   no menu (one `exists` before the book is read, `checkNoMenu`) and nothing moved; pressed in place →
///   the menu with its three buttons; 「開く」 at once → the edit sheet (「予定を編集」) of 電話 (10:30);
///   after its 「キャンセル」 nothing moved. 「開く」 is pressed before the screenshot and the book's read (D1's order read them
///   first and the menu went, 10 s after the lift (§3.5), before a slow tap: runs 46949274060 :920, 46983979631 :924). A
///   menu gone (or seen without one of its buttons) 10 s or more after the lift (at most) is pressed for once more, "the
///   menu went before the tap (…), attempt 2", once the screen is still the month as before and XCTest recorded no failure
///   of its own meanwhile (a tap after the menu went falls on the paper at 「開く」's place: a date there opens the day page,
///   "… left the month page", and an event its own sheet, "… fell on the paper (another event's sheet: no 10:30)", both
///   failures); sooner it fails, "「event.menu.open」 gone at the tap, … after it came at most (…) (< 10.00 s, §3.5)". The
///   late line is not counted across runs (it comes only when the menu can have lived its 10 s: a slow runner's sign).
/// - `testALongPressOnAnAllDayBarShowsItsMenu` (one page): 「締切（予定を編集）」's long press (1.5 s) → its `.contextMenu` 「開く」
///   「複製」「削除」; 「複製」 → the toast's 「取り消す」 pressed as soon as it stands still, as the move's (`pressToastAction`): the
///   look it is pressed from holds 「予定を複製しました」 and the copy `demo-23-copy-1` on 10/7 all day; after the tap the copy is
///   gone again. A press that came as a tap (the edit sheet: runs 46949274060, 46956012507; the cause is not known,
///   docs/R1_5.md) is cancelled and pressed once more, "the press came as a tap (the edit sheet; the press took N s, …),
///   attempt 2"; that line of this test in two runs is a real failure (§8.1, docs/R1_5.md; create here's are counted apart).
/// - `testReadOnlyMovesNothing` (one page, `--screenshot-readonly`): a press and drag moves nothing; let go in place → the
///   menu as it is; 「複製」 → nothing written; the read-only toast is up (screenshot mode's `blocked` shows the toast; the
///   launch's own read-only toast has the same words, so the book is what decides). 「複製」 is pressed as the menu test's; a
///   tap that ended 10 s or more after the lift (at most) with neither the toast nor the menu after it is pressed for once
///   more ("…, attempt 2"; not counted across runs, as the month's: the lead's decision of 12/4).
/// - `testOnASundayFirstWeekTheSampleMovesToTheNextColumn` (one page, `--screenshot-week-start sunday`, w-2026-10-04): 歯科, held
///   `Rig.hold` and 0.6 s more (0k-42), from Wednesday's column (3) to Thursday's (4) → 10/8 14:00–15:00 (K-11).
/// Pencil, the palm, two fingers and the trackpad cannot be made by XCUITest: the owner's check (§9).
///
/// The UI tests before 1.5 (§5.6, "長押しの時間より長く押して離す既存のテスト"): `grep -n 'press(forDuration' Tests/TegakiCalendarUITests`
/// finds two presses longer than 0.5 s, both outside the paper — BlankPaperShotsUITests' 1.2 s on the folded bar's round button
/// (its `.contextMenu`) and ColorPanelUITests' 1.0 s on the toolbar's colour dot — so the canvas's long press never sees them.
/// Every other press on the paper is `press(forDuration: 0.05 or 0.1, thenDragTo:)` at 80–600 pt/s: the finger is 10 pt away
/// (the press's allowable movement) within about 0.2 s, long before 0.5 s, so the press fails first; the holds at their ends
/// come after the move, and the selected event's drag is on only while an event is selected (none there). Their answers do
/// not change [estimate from the code; the ui-tests run is the check].
@MainActor
final class EventDragUITests: XCTestCase {
    // MARK: - The demo (screenshot mode's 2026-10; paper lu)

    /// 歯科 (`demo-26`): Wednesday 10/7 14:00–15:00, column 2 of the Monday-first week (x 447.7…630.6, y 1,120…1,200).
    private static let sample = "demo-26"
    private static let sampleHome = "2026-10-07T14:00/2026-10-07T15:00"
    private static let sampleAnHourLater = "2026-10-07T15:00/2026-10-07T16:00"
    private static let sampleLonger = "2026-10-07T14:00/2026-10-07T16:00"
    private static let sampleNextDay = "2026-10-08T14:00/2026-10-08T15:00"
    /// The copy 「複製」 makes of it (`DemoEventBook.copyId`: the item and "-copy-<n>").
    private static let sampleCopy = "demo-26-copy-1"
    /// 通院 (`demo-13`): Friday 10/9 14:00–15:00, column 4.
    private static let friday = "demo-13"
    private static let fridayHome = "2026-10-09T14:00/2026-10-09T15:00"
    private static let fridayNextMonday = "2026-10-12T14:00/2026-10-12T15:00"
    private static let fridayOwnSunday = "2026-10-11T14:00/2026-10-11T15:00"
    /// 締切 (`demo-23`): all day on 10/7, a bar of the week's band read out as 「締切（予定を編集）」.
    private static let deadline = "demo-23"
    private static let deadlineHome = "2026-10-07T00:00/2026-10-08T00:00"
    private static let deadlineCopy = "demo-23-copy-1"
    private static let deadlineBar = "締切（予定を編集）"
    /// The start of 電話 (10/7 10:30–11:00), the chip the month test presses (`Paper.monthChip`): its edit sheet shows
    /// 10:30, and none of the events near 「開く」's place does (打合せ 10:00–11:30, 締切 all day, 10/6's 次定例 10:00–11:00).
    private static let monthChipStart = (hour: 10, minute: 30)
    /// The demo month's events (`ScreenshotMode.demoEvents(for:)`: 9 all-day, 13 timed and the 7th's 4).
    private static let demoCount = 26
    private static let weekPage = "w-2026-10-05"
    private static let sundayWeekPage = "w-2026-10-04"

    /// The words (ja; `tools/l10n/source`).
    private enum Words {
        static let moved = "予定を移動しました"
        static let resized = "予定の時間を変えました"
        static let duplicated = "予定を複製しました"
        static let deleted = "予定を削除しました"
        static let undone = "元に戻しました"
        static let readOnly = "閲覧専用です。書く・消す・予定を作るには購読が必要です"
        static let toolbarUndo = "元に戻す"
        /// The bar's 「しまう」 (`toolbar.collapse.spoken`), outside the scrolling row at its right end.
        static let toolbarCollapse = "ツールバーをしまう"
        static let open = "開く"
        static let duplicate = "複製"
        static let delete = "削除"
        static let cancel = "キャンセル"
        static let createTitle = "予定を追加"
        static let editTitle = "予定を編集"
    }

    /// The overlay's identifiers (`EventDragOverlay`, `ToastView`).
    private enum Ids {
        static let state = "events.state"
        static let menuOpen = "event.menu.open"
        static let menuDuplicate = "event.menu.duplicate"
        static let menuDelete = "event.menu.delete"
        static let createHere = "event.createHere"
        static let toastAction = "toast.action"
        static let canvas = "ink-canvas"
        static let spanState = "span.state"
    }

    /// The paper (`PaperSpec`).
    private enum Paper {
        static let weekWidth: CGFloat = 1400
        static let weekGutter: CGFloat = 64
        static let weekColumn: CGFloat = (1400 - 64) / 7
        static let weekHour: CGFloat = 80
        static let dayHour: CGFloat = 100
        /// The day page's boxes: x 76…646 (the gutter 72 and 4; the timeline's right 660 less 14).
        static let dayBoxMidX: CGFloat = 361
        /// A chip of 10/7 on the month page: column 2 (x 400…600), row 1 (y 175…350, one all-day lane), its chips from
        /// 175 + 28 + 25 = 228, 20 lu each (three chips: 打合せ 10:00, 電話 10:30, 歯科 14:00).
        static let monthChip = CGPoint(x: 500, y: 258)
        static let monthRow: CGFloat = 175

        /// The middle of column `index` of a week page.
        static func column(_ index: Int) -> CGFloat { weekGutter + (CGFloat(index) + 0.5) * weekColumn }
        static func week(_ hours: Double) -> CGFloat { CGFloat(hours) * weekHour }
        static func day(_ hours: Double) -> CGFloat { CGFloat(hours) * dayHour }
    }

    /// How far (pt) a gesture's points keep from the canvas's edges (the auto scroll's band is 44, `EventDrag.edgeBand`).
    private static let edgeMargin: CGFloat = 50
    /// A gesture whose synthesis took this much longer than its own length met an overloaded simulator (logged).
    private static let slowGesture: TimeInterval = 2.5
    /// A menu's life untouched, from the lift (`EventDragController.selectionTimeout`, §3.5), and the margin under it: the
    /// month test reads a menu gone before `menuLife - menuLifeMargin` s after the lift (at most) as gone early, a failure.
    private static let menuLife: TimeInterval = 10
    private static let menuLifeMargin: TimeInterval = 0.5
    /// A look that took this long or longer met a runner's stall, whatever it threw (XCTest retries a query about every 30 s:
    /// "(retry 1)", "(retry 2)"; the reading of `tapMenuButton`'s gone line, docs/R1_5.md).
    private static let stalledLook: TimeInterval = 30
    /// How long after the second press's return the test watches 「ここに予定を作る」 left alone (its life is 5 s from the lift,
    /// `EventDragController.createHereLifetime`; the rest is the runner's looks): a look begun at or after it decides.
    private static let createHereWatch: TimeInterval = 9
    /// 「ここに予定を作る」's life from the lift (`EventDragController.createHereLifetime`; its timer is set when the app takes
    /// the press's end, after the canvas notes `EM`, and never fires early): a first tap that fell on the paper (`Df`) this
    /// long or longer after `EM` came late and may be pressed for once more (`createHere`, `tapLanding`); sooner is a failure.
    private static let createHereLife: TimeInterval = 5
    /// A toast's life with the probe (`ScreenshotMode.probeToastDuration` in Sources/TegakiCalendar/Support/ScreenshotMode.swift:
    /// `--screenshot-probe` keeps every toast 20 s, one with 「取り消す」 too, whose own is `ToastView.actionDuration`, 10 s), for
    /// the words of `pressToastAction`'s failures (a UI test cannot import the app).
    private static let toastLife: TimeInterval = 20
    /// `pressToastAction`'s gap between two looks (s): longer than the toast's coming in (`.easeInOut(duration: 0.2)`,
    /// Sources/TegakiCalendar/Views/CalendarRootScreen.swift), so a look begun this long after one that had the toast sees
    /// it where it stops.
    private static let toastLookGap: TimeInterval = 0.3
    /// How far (pt) 「取り消す」's frame in two looks in a row may differ, in each of x, y, width and height, and still be
    /// alike (`pressToastAction`), and how far its bottom may lie below the paper's.
    private static let toastStill: CGFloat = 0.5

    // MARK: - The device and the parts of §8.5

    /// What this device runs: the iPhone with 「指でも書く」 on (its default), the iPad with it off.
    private struct Rig {
        let phone: Bool
        let features: Features

        var fingerDraws: Bool { phone }
        /// The app's press duration (Sources/TegakiCalendar/Ink/EventPress.swift: `EventPress.durationWithFinger` 0.7 s with
        /// 「指でも書く」, `duration` 0.5 s without; `EventPressRecognizer.minimumPressDuration`), on the app's own clock. Chosen
        /// by the setting, as the app's `EventPress.duration(allowFinger:)` (§3.15: the setting decides, not the device).
        var pressDuration: TimeInterval { fingerDraws ? 0.7 : 0.5 }
        /// The press's duration (`pressDuration`) and 0.3 s.
        var hold: TimeInterval { phone ? 1.0 : 0.8 }
        /// Does a long press work here at all (cut 4 of §8.5 stops it while 「指でも書く」 is on)?
        var pressWorks: Bool { !phone || features.fingerDrawingPress }
        var name: String { phone ? "iPhone (指でも書く on)" : "iPad (指でも書く off)" }
    }

    /// `EventFeatures.current` (Views/EventDragController.swift, §8.5's one constant), as its source says.
    private struct Features {
        var carryAcrossPages = true
        var createHere = true
        var spokenMoves = true
        var fingerDrawingPress = true
        var source = "the shipped default (all on)"

        var text: String {
            "carryAcrossPages=\(carryAcrossPages) createHere=\(createHere) spokenMoves=\(spokenMoves) "
                + "fingerDrawingPress=\(fingerDrawingPress) (\(source))"
        }

        /// Reads the line `static let current = EventFeatures(…)` of the app's source next to this file's checkout (the job
        /// builds and tests in one checkout). Unreadable or unparsable: every part on, and the reason in `source`.
        static func read() -> Features {
            let relative = "Sources/TegakiCalendar/Views/EventDragController.swift"
            let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            guard let text = try? String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8) else {
                return Features(source: "\(relative) not readable: every part taken as on")
            }
            guard let head = text.range(of: "static let current = EventFeatures("),
                  let tail = text.range(of: ")", range: head.upperBound..<text.endIndex) else {
                return Features(source: "no `static let current = EventFeatures(` in \(relative): every part taken as on")
            }
            let arguments = String(text[head.upperBound..<tail.lowerBound])
            var values: [String: Bool] = [:]
            for part in arguments.split(separator: ",") {
                let pair = part.split(separator: ":").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                guard pair.count == 2, pair[1] == "true" || pair[1] == "false" else { continue }
                values[pair[0]] = pair[1] == "true"
            }
            let names = ["carryAcrossPages", "createHere", "spokenMoves", "fingerDrawingPress"]
            guard names.allSatisfy({ values[$0] != nil }) else {
                return Features(source: "\(relative) reads \"\(arguments)\": every part taken as on")
            }
            return Features(carryAcrossPages: values["carryAcrossPages"]!, createHere: values["createHere"]!,
                            spokenMoves: values["spokenMoves"]!, fingerDrawingPress: values["fingerDrawingPress"]!,
                            source: "read from \(relative)")
        }
    }

    private func makeRig() throws -> Rig {
        let idiom = UIDevice.current.userInterfaceIdiom
        guard idiom == .phone || idiom == .pad else { throw XCTSkip("the finger's UI tests are for an iPhone or an iPad") }
        continueAfterFailure = true
        let rig = Rig(phone: idiom == .phone, features: Features.read())
        log("\(rig.name); EventFeatures \(rig.features.text)")
        return rig
    }

    // MARK: - Tests

    func testALongPressMovesTheSampleAndBothUndosPutItBack() throws {
        let rig = try makeRig()
        for joined in [false, true] {
            moveAndUndo(rig, joined: joined)
        }
    }

    func testReleasedInPlaceTheMenuDuplicatesAndDeletes() throws {
        let rig = try makeRig()
        let name = "menu (joined)"
        let app = launch(rig, page: "week", joined: true, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: true, name), sampleIsHome(start, name) else { return }
        let centre = start.screen(CGPoint(x: Paper.column(2), y: Paper.week(14.5)))
        guard inside(start, [centre], name) else { return }

        // A menu goes 10 s after the lift, untouched (`EventDragController.selectionTimeout`, §3.5), and a loaded iPhone runner
        // took 1–2.6 s a query in run 47202719093: its 「複製」 tap (after `waitForMenu`'s three looks, the screenshot, `exists`
        // and the tap's own look) reached the app 10.0–10.6 s after the lift, at the menu's end, and was lost (no copy; :1313
        // "no toast", :311). So each menu button is pressed as soon as it is seen, in one look and a tap at its place
        // (`tapMenuButton`), and what it did is read after, the book first (a toast lives 20 s in probe mode; a failed look at
        // it cannot be taken back): the menu seen with its three buttons 「開く」「複製」「削除」 (one query counts them,
        // `menuAndTap`), 「複製」 pressed; the book (27 events, the copy at 14:00–15:00, 歯科 where it was), the toast; then the
        // copy's menu (a new 10 s from 「複製」, `duplicate`, the same items): its 「削除」 pressed at once, and the book again
        // behind the confirmation (nothing is removed before it). The original's 10 s hold two looks before the tap (the
        // count and 「複製」's), the copy's five (the book's two, the toast's two, 「削除」's). A menu gone before the tap, or
        // seen without one of its three buttons, 10 s or more after it came (at most) is pressed for once more, as the
        // month's 「開く」 (`pressInPlaceAndOpen`), once the screen is checked (`stillAsBefore`): the original, or the copy from
        // its right half (it lies right of the original now, two columns; its menu counted again), each logged "…, attempt
        // 2". Sooner it fails (§3.5), and so does a tap that met its menu and brought nothing.
        let mark = start.probe.lastTime
        let shortest = Self.menuLife - Self.menuLifeMargin
        var failures = recordedFailures
        let copiedHere: (EventBook) -> Bool = {
            $0.count == Self.demoCount + 1 && $0.range(of: Self.sampleCopy) == Self.sampleHome && $0.range(of: Self.sample) == Self.sampleHome
        }
        var attempt = 1
        var lateTaps = 0
        var copied: EventBook?
        var copyMenuSince = Date()
        duplicating: while true {
            let pressStart = Date()
            press(app, at: centre, for: rig.hold, name)
            guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
            let late: String
            switch menuAndTap(app, Ids.menuDuplicate, since: pressStart.addingTimeInterval(rig.hold), name) {
            case .none:
                keepScreenshot(app, "\(name) — no menu")
                return XCTFail("\(name): let go in place, the menu 「開く」「複製」「削除」 did not come (book \(bookNow(app)?.raw ?? "-"))")
            case .missed(let why, let most):
                guard most >= shortest else {
                    keepScreenshot(app, "\(name) — 「複製」 gone early")
                    return XCTFail("\(name): \(why) (< \(seconds(Self.menuLife)), §3.5)")
                }
                late = why
            case .tapped(let began, let most):
                copyMenuSince = began
                copied = waitForBook(app, timeout: 6, "\(name): the copy", until: copiedHere)
                if copied != nil { break duplicating }
                let menuUp = element(app, Ids.menuDuplicate).exists
                guard !menuUp, most >= shortest else {
                    keepScreenshot(app, "\(name) — no copy")
                    return XCTFail("\(name): 「複製」 pressed \(seconds(most)) after the lift at most made no copy, not 歯科 at home and one copy at the "
                                   + "same time, \(Self.demoCount + 1) events (\(menuUp ? "its menu still up" : "< \(seconds(Self.menuLife)): its menu was up then unless it went early, §3.5"); "
                                   + "book \(bookNow(app)?.raw ?? "-"))")
                }
                lateTaps += 1
                late = "no copy and no menu after a tap that ended \(seconds(most)) after the lift at most"
            }
            guard attempt == 1 else {
                keepScreenshot(app, "\(name) — the menu went twice")
                return XCTFail("\(name): no copy (attempts: 2; the menu went before the tap both times; \(late))")
            }
            // XCTest's own failure meanwhile (a query that timed out) stands alone: no second press.
            guard noFailureSince(failures, late: late, name) else { return }
            log("\(name): the menu went before the tap (\(late)); the screen is checked before pressing again")
            keepScreenshot(app, "\(name) — the menu went")
            guard stillAsBefore(app, as: start, book: start.book.raw, tapped: lateTaps > 0, at: Words.duplicate, joined: true, page: "week", name) else { return }
            log("\(name): the menu went before the tap (\(late)), attempt 2")
            attempt = 2
        }
        guard let copied else { return }
        log("\(name): copied: \(copied.rows(item: Self.sampleCopy).map(\.text).joined(separator: ", "))")
        // The toast's own failure (one, when it returns false) is this test's, not XCTest's: the copy's 「削除」 below is
        // pressed again only when XCTest recorded none of its own since the first press (`noFailureSince`).
        if !checkToast(app, Words.duplicated, action: true, name) { failures += 1 }

        var copyAttempt = 1
        var confirmation: XCUIElement?
        deleting: while true {
            let late: String
            var tapped = false
            // The copy's menu came with 「複製」's tap: its 「削除」 at once (no look before it). Pressed again, the copy's menu
            // is seen with its three buttons first, as the original's (`menuAndTap`).
            let step = copyAttempt == 1 ? tapMenuButton(app, Ids.menuDelete, since: copyMenuSince, name)
                                        : menuAndTap(app, Ids.menuDelete, since: copyMenuSince, name)
            switch step {
            case .none:
                keepScreenshot(app, "\(name) — no copy's menu")
                return XCTFail("\(name): the copy's menu 「開く」「複製」「削除」 did not come back (book \(bookNow(app)?.raw ?? "-"))")
            case .missed(let why, let most):
                guard most >= shortest else {
                    keepScreenshot(app, "\(name) — the copy's menu gone early")
                    return XCTFail("\(name): the copy's menu: \(why) (< \(seconds(Self.menuLife)), §3.5)")
                }
                late = "the copy's menu: \(why)"
            case .tapped(_, let most):
                confirmation = deleteConfirmation(app)
                if confirmation != nil { break deleting }
                let menuUp = element(app, Ids.menuDelete).exists
                guard !menuUp, most >= shortest else {
                    keepScreenshot(app, "\(name) — no confirmation")
                    return XCTFail("\(name): 「削除」 asked nothing (no 「削除」 of the confirmation 「この予定を削除しますか？」; the tap ended \(seconds(most)) "
                                   + "after its menu came at most, \(menuUp ? "its menu still up" : "< \(seconds(Self.menuLife)): its menu was up then unless it went early, §3.5"))")
                }
                tapped = true
                late = "no confirmation and no menu after a tap that ended \(seconds(most)) after its menu came at most"
            }
            guard copyAttempt == 1 else {
                keepScreenshot(app, "\(name) — the copy's menu went twice")
                return XCTFail("\(name): the copy's 「削除」 not pressed (attempts: 2; its menu went before the tap both times; \(late))")
            }
            guard noFailureSince(failures, late: late, name) else { return }
            log("\(name): the copy's menu went before the tap (\(late)); the screen is checked before pressing the copy")
            keepScreenshot(app, "\(name) — the copy's menu went")
            if tapped { lateTaps += 1 }
            guard stillAsBefore(app, as: start, book: copied.raw, tapped: tapped, at: Words.delete, joined: true, page: "week", name) else { return }
            log("\(name): the copy's menu went before the tap (\(late)); pressing the copy (the right half of 10/7's column), attempt 2")
            copyAttempt = 2
            let pressStart = Date()
            press(app, at: start.screen(CGPoint(x: Paper.column(2) + Paper.weekColumn * 0.25, y: Paper.week(14.5))), for: rig.hold, name)
            copyMenuSince = pressStart.addingTimeInterval(rig.hold)
        }
        guard let confirm = confirmation else { return }
        keepScreenshot(app, "\(name) — the confirmation")
        // Behind the confirmation: nothing is removed yet (the copy and 歯科 as 「複製」 left them).
        guard waitForBook(app, timeout: 6, "\(name): the copy behind the confirmation", until: copiedHere) != nil else {
            return XCTFail("\(name): before the confirmation, not 歯科 at home and one copy at the same time, \(Self.demoCount + 1) events "
                           + "(book \(read(app)?.book.raw ?? "-"))")
        }
        confirm.tap()
        let deletedSeen = toastNow(app, Words.deleted)
        guard waitForBook(app, timeout: 6, "\(name): the copy removed", until: {
            $0.count == Self.demoCount && $0.rows(item: Self.sampleCopy).isEmpty && $0.range(of: Self.sample) == Self.sampleHome
        }) != nil else {
            return XCTFail("\(name): the confirmed 「削除」 did not remove the copy alone (book \(read(app)?.book.raw ?? "-"))")
        }
        _ = checkToast(app, Words.deleted, action: false, name, seen: deletedSeen)
        checkTrace(app, after: mark, name, expect: ["EP", "EM"] + (rig.phone ? ["Ea"] : []), absent: ["EPx"])
        if rig.phone {
            // A tap that met no menu landed on the paper at its button's place (`tapMenuButton`): its dot may stay.
            let fell = lateTaps > 0 ? "; a late tap at a menu button's place may have fallen on the paper" : ""
            checkInkStays(app, before: start.probe, mark: mark, delta: 0, "\(name): let go in place\(fell)")
        }
        result("\(name): menu ○, copy ○ (attempt \(attempt)), the copy's 削除 through its confirmation ○ (attempt \(copyAttempt))")
    }

    func testAHandleChangesTheLength() throws {
        let rig = try makeRig()
        let name = "handle (one page)"
        let app = launch(rig, page: "week", joined: false, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name), sampleIsHome(start, name) else { return }
        let x = Paper.column(2)
        let centre = start.screen(CGPoint(x: x, y: Paper.week(14.5)))
        // The bottom handle: 3 lu above the box's bottom (inside its 44 pt target, `EventPress.selectionPart`).
        let handle = start.screen(CGPoint(x: x, y: Paper.week(15) - 3))
        let pulled = start.screen(CGPoint(x: x, y: Paper.week(16) - 3))
        guard inside(start, [centre, handle, pulled], name) else { return }

        // Selected, then the handle (the selection lasts 10 s untouched): between the two only PencilKit's menu is looked for (3 s).
        let mark = start.probe.lastTime
        press(app, at: centre, for: rig.hold, name)
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        noPencilKitMenu(app, within: 3, name)
        drag(app, from: handle, to: pulled, velocity: 150, after: 0.3, name)
        guard let longer = waitForBook(app, timeout: 8, "\(name): longer", until: { $0.range(of: Self.sample) == Self.sampleLonger }) else {
            keepScreenshot(app, "\(name) — not longer")
            return XCTFail("\(name): the bottom handle 80 lu down did not make 歯科 14:00–16:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        log("\(name): \(longer.rows(item: Self.sample).map(\.text).joined(separator: ", "))")
        keepScreenshot(app, "\(name) — longer")
        _ = checkToast(app, Words.resized, action: true, name)
        checkTrace(app, after: mark, name, expect: ["EP", "ED", "EM"], absent: ["EPx"])
        result("\(name): 14:00–16:00 ○")
    }

    func testASelectedEventMovesWithoutALongPressAndTheFingerOutsideScrolls() throws {
        let rig = try makeRig()
        let name = "selected (joined)"
        let app = launch(rig, page: "week", joined: true, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: true, name), sampleIsHome(start, name) else { return }
        let x = Paper.column(2)
        let centre = start.screen(CGPoint(x: x, y: Paper.week(14.5)))
        let lower = start.screen(CGPoint(x: x, y: Paper.week(15.5)))
        guard inside(start, [centre, lower], name) else { return }

        // 1. Selected, then dragged from its middle without a long press.
        let mark = start.probe.lastTime
        press(app, at: centre, for: rig.hold, name)
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        drag(app, from: centre, to: lower, velocity: 150, after: 0.3, name)
        guard waitForBook(app, timeout: 8, "\(name): moved", until: { $0.range(of: Self.sample) == Self.sampleAnHourLater }) != nil else {
            keepScreenshot(app, "\(name) — not moved")
            return XCTFail("\(name): the selected 歯科 dragged 80 lu down without a long press is not at 15:00–16:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        _ = checkToast(app, Words.moved, action: true, name)
        checkTrace(app, after: mark, name, expect: ["EP", "ED", "EM"], absent: ["EPx"])

        // 2. Selected again where it landed (its box once its paper came, ≤ 1 s), then the same finger's drag from 19:00,
        // below it and its handle: the paper scrolls, the event stays.
        Thread.sleep(forTimeInterval: 1.2)
        guard let landed = settled(app, joined: true, "\(name): landed") else { return }
        let again = landed.screen(CGPoint(x: x, y: Paper.week(15.5)))
        let outside = landed.screen(CGPoint(x: x, y: Paper.week(19)))
        let up = landed.screen(CGPoint(x: x, y: Paper.week(16.5)))
        guard inside(landed, [again, outside, up], name) else { return }
        let mark2 = landed.probe.lastTime
        press(app, at: again, for: rig.hold, name)
        drag(app, from: outside, to: up, velocity: 300, after: 0.3, name)
        let menuStayed = element(app, Ids.menuOpen).exists
        Thread.sleep(forTimeInterval: 1.5)
        guard let after = read(app) else { return XCTFail("\(name): no probe after the drag outside") }
        let scrolled = after.probe.offset.y - landed.probe.offset.y
        log("\(name): outside: oy \(number(landed.probe.offset.y)) → \(number(after.probe.offset.y)) (\(number(scrolled)) pt), "
            + "pk \(landed.probe.pk) → \(after.probe.pk), the menu \(menuStayed ? "still up" : "gone") after the drag; "
            + "trace \(tokensText(after.probe, after: mark2))")
        keepScreenshot(app, "\(name) — after the drag outside")
        XCTAssertEqual(after.book.range(of: Self.sample), Self.sampleAnHourLater, "\(name): a drag outside the selected event did not move it")
        XCTAssertGreaterThan(scrolled, 20, "\(name): a drag outside the selected event scrolled the paper (oy \(landed.probe.offset.y) → \(after.probe.offset.y))")
        if rig.phone {
            XCTAssertEqual(after.probe.pk, landed.probe.pk, "\(name): while an event is selected the finger writes nothing (pk)")
            XCTAssertEqual(after.probe.ink, landed.probe.ink, "\(name): while an event is selected the finger writes nothing (ink)")
        }
        result("\(name): the drag without a long press ○, the finger outside scrolled \(number(scrolled)) pt and moved nothing")
    }

    func testOnAPhoneALongPressOnAnEmptySlotOffersCreateHere() throws {
        let rig = try makeRig()
        try XCTSkipIf(!rig.phone, "「ここに予定を作る」 is 「指でも書く」 on's; the iPad's empty slot opens the sheet (testOnAnIPadALongPress…)")
        for joined in [false, true] {
            createHere(rig, joined: joined)
        }
    }

    func testOnAnIPadALongPressOnAnEmptySlotOpensTheCreateSheet() throws {
        let rig = try makeRig()
        try XCTSkipIf(rig.phone, "the draft of an empty slot is 「指でも書く」 off's (the iPad's); the iPhone's is 「ここに予定を作る」")
        let name = "draft (one page)"
        let app = launch(rig, page: "week", joined: false, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name) else { return }
        // Thursday 10/8 at 17:07 (empty) → the draft from 17:00; the finger to 19:05 → its end 19:00 (the nearest quarter).
        let slot = start.screen(CGPoint(x: Paper.column(3), y: Paper.week(17 + 7.0 / 60)))
        let end = start.screen(CGPoint(x: Paper.column(3), y: Paper.week(19 + 5.0 / 60)))
        guard inside(start, [slot, end], name) else { return }
        let mark = start.probe.lastTime
        pressAndDrag(app, from: slot, to: end, hold: rig.hold, velocity: 150, after: 0.3, name)
        guard sheetUp(app, Words.createTitle, timeout: 10) else {
            keepScreenshot(app, "\(name) — no sheet")
            return XCTFail("\(name): the long press on an empty slot let go at 19:05 opened no create sheet (「\(Words.createTitle)」)")
        }
        keepScreenshot(app, "\(name) — the create sheet")
        XCTAssertTrue(sheetShows(app, hour: 17, minute: 0), "\(name): the sheet starts at 17:00 (the pressed 17:07's quarter)")
        XCTAssertTrue(sheetShows(app, hour: 19, minute: 0), "\(name): the sheet ends at 19:00 (the finger's 19:05, the nearest quarter)")
        closeSheet(app, Words.createTitle, name)
        let after = read(app)
        XCTAssertEqual(after?.book.count, Self.demoCount, "\(name): nothing is written before the sheet's 保存")
        XCTAssertEqual(after?.book.raw, start.book.raw, "\(name): the book is as before")
        checkTrace(app, after: mark, name, expect: ["EP", "EM"], absent: ["EPx"])
        result("\(name): the create sheet 17:00–19:00 ○, nothing written")
    }

    func testOnAnIPadAnEventIsCarriedToTheNextWeekThatPeeks() throws {
        let rig = try makeRig()
        try XCTSkipIf(rig.phone, "the next week peeking at the overview is the 13-inch iPad's in portrait (§5.6)")
        let name = "carry (joined)"
        let app = launch(rig, page: "week", joined: true, extra: ["--screenshot-offset-x", "0.25"], name)
        defer { app.terminate() }
        guard let start = settled(app, joined: true, name) else { return }
        guard start.book.range(of: Self.friday) == Self.fridayHome else {
            return XCTFail("\(name): 通院 (demo-13) is not at Friday 14:00–15:00 (book \(start.book.raw))")
        }
        let from = start.screen(CGPoint(x: Paper.column(4), y: Paper.week(14.5)))
        let to = start.screen(CGPoint(x: Paper.weekWidth + Paper.column(0), y: Paper.week(14.5)))
        log("\(name): Friday 10/9 at \(text(from)), the next week's Monday 10/12 at \(text(to)), canvas \(text(start.probe.frame))")
        guard inside(start, [from, to], name) else { return }
        let mark = start.probe.lastTime
        pressAndDrag(app, from: from, to: to, hold: rig.hold, velocity: 300, after: 0.3, name)
        let expected = rig.features.carryAcrossPages ? Self.fridayNextMonday : Self.fridayOwnSunday
        guard let carried = waitForBook(app, timeout: 8, "\(name): carried", until: { $0.range(of: Self.friday) == expected }) else {
            keepScreenshot(app, "\(name) — not carried")
            return XCTFail("\(name): 通院 dropped on the next week's Monday is not at \(expected) (carryAcrossPages=\(rig.features.carryAcrossPages); "
                           + "book \(read(app)?.book.raw ?? "-"))")
        }
        log("\(name): \(carried.rows(item: Self.friday).map(\.text).joined(separator: ", ")); span.state \(stateText(app))")
        keepScreenshot(app, "\(name) — carried")
        _ = checkToast(app, Words.moved, action: true, name)
        checkTrace(app, after: mark, name, expect: ["EP", "EM"], absent: ["EPx"])
        result("\(name): \(rig.features.carryAcrossPages ? "carried to 10/12" : "kept on its page, 10/11") ○")
    }

    func testOnTheDayPageTheSampleMovesDownAnHour() throws {
        let rig = try makeRig()
        let name = "day (one page)"
        let app = launch(rig, page: "day", joined: false, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name), sampleIsHome(start, name) else { return }
        let from = start.screen(CGPoint(x: Paper.dayBoxMidX, y: Paper.day(14.5)))
        let to = start.screen(CGPoint(x: Paper.dayBoxMidX, y: Paper.day(15.5)))
        guard inside(start, [from, to], name) else { return }
        let mark = start.probe.lastTime
        pressAndDrag(app, from: from, to: to, hold: rig.hold, velocity: 150, after: 0.3, name)
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        guard waitForBook(app, timeout: 8, "\(name): moved", until: { $0.range(of: Self.sample) == Self.sampleAnHourLater }) != nil else {
            keepScreenshot(app, "\(name) — not moved")
            return XCTFail("\(name): 歯科 pressed and dragged 100 lu down on the day page is not at 15:00–16:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        _ = checkToast(app, Words.moved, action: true, name)
        checkTrace(app, after: mark, name, expect: ["EP", "EM"] + (rig.phone ? ["Ea"] : []), absent: ["EPx"])
        if rig.phone {
            checkInkStays(app, before: start.probe, mark: mark, delta: 0, name)
        }
        result("\(name): 15:00–16:00 ○")
    }

    func testOnTheMonthPageALongPressShowsTheMenuAndMovesNothing() throws {
        let rig = try makeRig()
        let name = "month (one page)"
        let app = launch(rig, page: "month", joined: false, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name) else { return }
        let chip = start.screen(Paper.monthChip)
        let below = start.screen(CGPoint(x: Paper.monthChip.x, y: Paper.monthChip.y + Paper.monthRow))
        guard inside(start, [chip, below], name) else { return }

        // 1. Pressed and dragged a row down: a month never moves an event (§3.8), and a move is no menu. The menu is looked
        //    for first, well inside the 10 s a menu would live (`checkNoMenu`: one `exists`, as at 1191127), then
        //    the book (`events.state` alone: two queries, not `read`'s seven; the probe is read by `checkTrace` below).
        let mark = start.probe.lastTime
        pressAndDrag(app, from: chip, to: below, hold: rig.hold, velocity: 150, after: 0.3, name)
        let returned = Date()
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        Thread.sleep(forTimeInterval: 1.5)
        checkNoMenu(app, "\(name): a press that moved shows no menu", name, since: returned)
        XCTAssertEqual(bookNow(app)?.raw, start.book.raw, "\(name): a chip pressed and dragged moved nothing")
        checkTrace(app, after: mark, name, expect: ["EP", "EM"] + (rig.phone ? ["Ea"] : []), absent: ["EPx"])

        // 2. Pressed in place: the menu (a writable demo event: all three); 「開く」 at once opens the editor; after its
        //    「キャンセル」 nothing moved.
        guard let still = settled(app, joined: false, "\(name): before the press in place") else { return }
        let mark2 = still.probe.lastTime
        // 「開く」 is pressed as soon as the menu is seen, and the screenshot and the book's read come after the sheet (the
        // order declared after run 46949274060, docs/R1_5.md). D1's order read them first, and on a loaded runner they took
        // 10 s and more, past the menu's life (10 s from the lift, untouched, §3.5): run 46949274060 :920 "no
        // 「event.menu.open」 to press", and run 46983979631 :924 "Failed to tap … No matches found", where 「開く」 was there
        // at its `exists` and gone 0.4 s later at the tap's own look. `pressInPlaceAndOpen` answers `late` for a menu gone,
        // or seen without one of its three buttons, 10 s or more after the lift (at most), at the look or before a tap that
        // brought neither the sheet nor the menu: pressed for once more (one retry, logged), unless XCTest recorded a failure
        // of its own meanwhile (a query that timed out: it stands alone, `noFailureSince`). Sooner it is `failed` (§3.5),
        // never pressed again. A sheet is taken only as 電話's (10:30, `monthChipStart`): a tap after the menu went falls on
        // the paper at 「開く」's place, and an event there opens its own edit sheet under the same title. Before the second
        // press the screen must still be the month as it was (`stillAsBefore`): the same tap on a date there opens the day
        // page.
        var attempt = 1
        var firstTapped = false
        let failures = recordedFailures
        var answer = pressInPlaceAndOpen(app, at: chip, hold: rig.hold, sheetStarts: Self.monthChipStart, name)
        if case .late(let why, let tapped) = answer {
            guard noFailureSince(failures, late: why, name) else { return }
            // The line with "attempt 2" (CI copies it to the job's summary) only once the screen is checked.
            log("\(name): the menu went before the tap (\(why)); the screen is checked before pressing again")
            keepScreenshot(app, "\(name) — the menu went")
            guard stillAsBefore(app, as: still, book: start.book.raw, tapped: tapped, name) else { return }
            log("\(name): the menu went before the tap (\(why)), attempt 2")
            attempt = 2
            firstTapped = tapped
            answer = pressInPlaceAndOpen(app, at: chip, hold: rig.hold, sheetStarts: Self.monthChipStart, name)
            if case .late(let again, _) = answer {
                keepScreenshot(app, "\(name) — the menu went twice")
                return XCTFail("\(name): no 「\(Ids.menuOpen)」 to press (attempts: 2; the menu went before the tap both times; \(again))")
            }
        }
        if case .failed(let line) = answer {
            return XCTFail("\(name): \(line)\(attempt == 2 ? " (attempts: 2; the first menu went before the tap)" : "")")
        }
        keepScreenshot(app, "\(name) — the sheet of 開く")
        closeSheet(app, Words.editTitle, name)
        XCTAssertEqual(read(app)?.book.raw, start.book.raw, "\(name): the menu, its 「開く」 and the sheet's 「キャンセル」 moved nothing")
        checkTrace(app, after: mark2, name, expect: ["EP", "EM"] + (rig.phone ? ["Ea"] : []), absent: ["EPx"])
        if rig.phone {
            // A first tap that met no menu landed on the paper (`pressInPlaceAndOpen`): its dot may stay.
            let fell = firstTapped ? "; attempt 1's 「開く」 tap may have fallen on the paper" : ""
            checkInkStays(app, before: start.probe, mark: mark, delta: 0, "\(name): both presses\(fell)")
        }
        result("\(name): nothing moved, the menu ○, 開く ○ (attempt \(attempt))")
    }

    func testALongPressOnAnAllDayBarShowsItsMenu() throws {
        let rig = try makeRig()
        let name = "band (one page)"
        let app = launch(rig, page: "week", joined: false, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name) else { return }
        guard start.book.range(of: Self.deadline) == Self.deadlineHome else {
            return XCTFail("\(name): 締切 (demo-23) is not all day on 10/7 (book \(start.book.raw))")
        }
        let bar = app.buttons.matching(NSPredicate(format: "label == %@", Self.deadlineBar)).firstMatch
        guard bar.waitForExistence(timeout: 5) else {
            return XCTFail("\(name): no bar 「\(Self.deadlineBar)」 in the band")
        }
        // The bar may run past the window's edge (the band follows the paper): its part on the screen is pressed.
        let window = app.windows.firstMatch.frame
        let shown = bar.frame.intersection(window.insetBy(dx: 8, dy: 8))
        guard !shown.isNull, shown.width > 8, shown.height > 4 else {
            return XCTFail("\(name): the bar \(text(bar.frame)) is not on the screen \(text(window))")
        }
        let point = CGPoint(x: shown.midX, y: shown.midY)
        log("\(name): the bar at \(text(bar.frame)), pressed at \(text(point))")
        let duplicate = app.buttons.matching(NSPredicate(format: "label == %@", Words.duplicate)).firstMatch
        // 1.5 s (1.0 s up to D1'). The press came as a tap, `onBarTap`'s edit sheet instead of the menu, in runs 46949274060
        // (iPad, the press 3.28 s, not SLOW) and 46956012507 (iPhone, 6.78 s, SLOW), both on the tree with §14.33's fix, and
        // in none of the six diagnostic arms' 18 presses (run 46983979631, without the press's override, failed the bar once
        // in another form: the menu came, 「複製」 was pressed, no toast). The cause is not known [estimate: the load; the
        // duration recogniser needs about 0.5 s of the app's own time, and the arms' app stood still over 0.3 s 536–593
        // times a run]: the arms' spy logged only presses that passed (no EventPressRecognizer among their recognisers, the
        // override asked 0 times), never a failing one. Such a tap is closed with 「キャンセル」 (the book unchanged) and the
        // bar pressed once more, the same way: one retry, logged with the press's time. That line in two runs is a real
        // failure (§8.1, docs/R1_5.md), and CI copies a pass on attempt 2 into the job's summary. A failure XCTest recorded
        // itself meanwhile (a query that timed out) stands alone: no second press (`noFailureSince`).
        var attempt = 1
        let failures = recordedFailures
        while true {
            let took = press(app, at: point, for: 1.5, name)
            let pressed = "the press took \(seconds(took)), \(took > 1.5 + Self.slowGesture ? "SLOW" : "not SLOW")"
            let answer = barPressAnswer(app, menu: duplicate, timeout: 5)
            if answer == .menu { break }
            if answer == .sheet, attempt == 1 {
                guard noFailureSince(failures, late: "the press came as a tap (the edit sheet; \(pressed))", name) else { return }
                log("\(name): the press came as a tap (the edit sheet; \(pressed)), attempt 2")
                keepScreenshot(app, "\(name) — came as a tap")
                closeSheet(app, Words.editTitle, name)
                guard !sheetIsUp(app, Words.editTitle) else {
                    return XCTFail("\(name): the edit sheet is still up after 「キャンセル」 (attempt 1 came as a tap)")
                }
                guard waitForBook(app, timeout: 6, "\(name): the book after the sheet's 「キャンセル」", until: { $0.raw == start.book.raw }) != nil else {
                    return XCTFail("\(name): the edit sheet's 「キャンセル」 changed the book (book \(read(app)?.book.raw ?? "-"))")
                }
                attempt = 2
                continue
            }
            keepScreenshot(app, "\(name) — no menu")
            guard attempt == 2 else {
                // Neither the menu nor the sheet: not the form of a press that came as a tap; no retry.
                return XCTFail("\(name): the bar's long press showed no menu with 「\(Words.duplicate)」")
            }
            log("\(name): attempt 2 (\(pressed)) showed \(answer == .sheet ? "the edit sheet again" : "neither the menu nor the edit sheet")")
            return XCTFail("\(name): the bar's long press showed no menu with 「\(Words.duplicate)」 (attempts: 2; the first came as a tap)")
        }
        keepScreenshot(app, "\(name) — the menu")
        for word in [Words.open, Words.delete] {
            XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label == %@", word)).firstMatch.exists,
                          "\(name): the bar's menu has 「\(word)」")
        }
        // 「複製」, then the toast's 「取り消す」 as soon as it stands still (`pressToastAction`, the move's way since runs
        // 47284593321 and 47312380748): the copy and the toast's words are read from the look it was pressed from (the later
        // of two looks in a row that saw it at one place), after its tap; no other look comes between them.
        let duplicateTapped = Date()
        duplicate.tap()
        guard let undo = pressToastAction(app, Words.duplicated, after: "the 「複製」 tap", returned: Date(), since: duplicateTapped, name) else {
            return
        }
        let undoneSeen = toastNow(app, Words.undone)
        XCTAssertTrue(undo.words, "\(name): the 「取り消す」 pressed was the toast 「\(Words.duplicated)」's (the look that found it)")
        let copied = undo.book.map { $0.count == Self.demoCount + 1 && $0.range(of: Self.deadlineCopy) == Self.deadlineHome } ?? false
        XCTAssertTrue(copied, "\(name): the bar's 「複製」 made one all-day copy on 10/7, \(Self.demoCount + 1) events (book at the look that found "
                      + "「取り消す」: \(undo.book?.raw ?? "-"))")
        guard waitForBook(app, timeout: 6, "\(name): the copy undone", until: {
            $0.count == Self.demoCount && $0.rows(item: Self.deadlineCopy).isEmpty
        }) != nil else {
            keepScreenshot(app, "\(name) — 取り消す did not undo")
            return XCTFail("\(name): 「取り消す」 (\(undo.place); \(undo.when)) did not remove the bar's copy (book \(read(app)?.book.raw ?? "-"))")
        }
        _ = checkToast(app, Words.undone, action: false, name, seen: undoneSeen)
        result("\(name): the bar's menu ○ (attempt \(attempt)), 複製 ○, 取り消す ○")
    }

    func testReadOnlyMovesNothing() throws {
        let rig = try makeRig()
        let name = "read only (one page)"
        let app = launch(rig, page: "week", joined: false, extra: ["--screenshot-readonly"], name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name), sampleIsHome(start, name) else { return }
        let centre = start.screen(CGPoint(x: Paper.column(2), y: Paper.week(14.5)))
        let lower = start.screen(CGPoint(x: Paper.column(2), y: Paper.week(15.5)))
        guard inside(start, [centre, lower], name) else { return }

        let mark = start.probe.lastTime
        pressAndDrag(app, from: centre, to: lower, hold: rig.hold, velocity: 150, after: 0.3, name)
        Thread.sleep(forTimeInterval: 1.5)
        XCTAssertEqual(read(app)?.book.raw, start.book.raw, "\(name): a press and drag moved nothing")
        XCTAssertTrue(textElement(app, Words.readOnly).exists, "\(name): the read-only toast is up")
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        checkTrace(app, after: mark, name, expect: ["EP", "EM"], absent: ["EPx"])

        if let probe = MenuProbe.current, probe.delayed != nil {
            // r151-alt-menu2 only (never merged): the drag's own read-only toast (20 s) gone before the press in place, so that
            // the late 「複製」 tap finds no toast and the test takes its late path (stillAsBefore with tapped).
            let began = Date()
            while textElement(app, Words.readOnly).exists, Date().timeIntervalSince(began) < 30 { Thread.sleep(forTimeInterval: 0.5) }
            let up = textElement(app, Words.readOnly).exists
            log("\(name): event menu probe (r151-alt-menu2): part \(probe.part): the drag's read-only toast \(up ? "still up" : "gone") after "
                + "\(seconds(Date().timeIntervalSince(began)))")
        }
        guard let still = settled(app, joined: false, "\(name): before the press in place") else { return }
        // 「複製」 as the menu test's (`menuAndTap`: the menu seen with its three buttons in one query, then 「複製」 in one look
        // and a tap at its place, the same 10 s; a menu gone, or seen without one of its buttons, is read the same way). Its
        // effect here is the toast alone, and the drag's own toast may still be up, so of the taps made only one that ended
        // 10 s or more after the lift (at most) and found neither the toast nor the menu 1.5 s after it is pressed for once
        // more (the book is checked before that press, `stillAsBefore`); a sooner one, or one with its menu still up, is read
        // as it is.
        let shortest = Self.menuLife - Self.menuLifeMargin
        let failures = recordedFailures
        var attempt = 1
        var lateTap = false
        pressing: while true {
            let pressStart = Date()
            press(app, at: centre, for: rig.hold, name)
            let late: String
            switch menuAndTap(app, Ids.menuDuplicate, since: pressStart.addingTimeInterval(rig.hold), name) {
            case .none:
                keepScreenshot(app, "\(name) — no menu")
                return XCTFail("\(name): let go in place, read only shows the menu as it is (「開く」「複製」「削除」)")
            case .missed(let why, let most):
                guard most >= shortest else {
                    keepScreenshot(app, "\(name) — 「複製」 gone early")
                    return XCTFail("\(name): \(why) (< \(seconds(Self.menuLife)), §3.5)")
                }
                late = why
            case .tapped(_, let most):
                Thread.sleep(forTimeInterval: 1.5)
                let toast = textElement(app, Words.readOnly).exists
                // The menu still up after the tap: the tap did not reach it (or reached it and did nothing), read as it is.
                let menuUp = !toast && most >= shortest && element(app, Ids.menuDuplicate).exists
                if toast || most < shortest || menuUp {
                    XCTAssertEqual(read(app)?.book.raw, still.book.raw, "\(name): 「複製」 wrote nothing (`.createEvent` is stopped)")
                    XCTAssertTrue(toast, "\(name): the read-only toast is up after 「複製」\(menuUp ? " (its menu still up)" : "")")
                    break pressing
                }
                lateTap = true
                late = "no read-only toast and no menu after a tap that ended \(seconds(most)) after the lift at most"
            }
            guard attempt == 1 else {
                keepScreenshot(app, "\(name) — the menu went twice")
                XCTAssertEqual(read(app)?.book.raw, still.book.raw, "\(name): 「複製」 wrote nothing (`.createEvent` is stopped)")
                return XCTFail("\(name): 「複製」 not pressed (attempts: 2; the menu went before the tap both times; \(late))")
            }
            guard noFailureSince(failures, late: late, name) else { return }
            log("\(name): the menu went before the tap (\(late)); the screen is checked before pressing again")
            keepScreenshot(app, "\(name) — the menu went")
            guard stillAsBefore(app, as: still, book: still.book.raw, tapped: lateTap, at: Words.duplicate, page: "week", name) else { return }
            log("\(name): the menu went before the tap (\(late)), attempt 2")
            attempt = 2
        }
        keepScreenshot(app, "\(name) — after 複製")
        result("\(name): nothing moved, 複製 stopped ○ (attempt \(attempt))")
    }

    func testOnASundayFirstWeekTheSampleMovesToTheNextColumn() throws {
        let rig = try makeRig()
        let name = "Sunday first (one page)"
        let app = launch(rig, page: "week", joined: false, extra: ["--screenshot-week-start", "sunday"], name)
        defer { app.terminate() }
        guard let start = settled(app, joined: false, name), sampleIsHome(start, name) else { return }
        XCTAssertEqual(start.probe.page, Self.sundayWeekPage, "\(name): the Sunday-first week of 10/7")
        let from = start.screen(CGPoint(x: Paper.column(3), y: Paper.week(14.5)))
        let to = start.screen(CGPoint(x: Paper.column(4), y: Paper.week(14.5)))
        guard inside(start, [from, to], name) else { return }
        let mark = start.probe.lastTime
        pressAndDrag(app, from: from, to: to, hold: rig.hold + Self.lateTouchRoom, velocity: 150, after: 0.3, name)
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        guard waitForBook(app, timeout: 8, "\(name): moved", until: { $0.range(of: Self.sample) == Self.sampleNextDay }) != nil else {
            keepScreenshot(app, "\(name) — not moved")
            return XCTFail("\(name): 歯科 dragged from Wednesday's column to Thursday's is not at 10/8 14:00–15:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        checkTrace(app, after: mark, name, expect: ["EP", "EM"], absent: ["EPx"])
        result("\(name): 10/8 14:00–15:00 ○")
    }

    /// This test's extra stillness over `Rig.hold` (s; 0k-42). `Rig.hold` leaves 0.3 s over the press (0.7 s, 0.5 s on the
    /// iPad); twice after a long XCUI stall (run 48343112833 attempt 3, run 48450056105 attempt 1, docs/R1_5_1.md L50) the
    /// finger's down reached the app late, the press never began and PencilKit kept the stroke. The press's own time stays
    /// tested at `Rig.hold` by `testALongPressMovesTheSampleAndBothUndosPutItBack`; this test is about the Sunday-first column.
    private static let lateTouchRoom: TimeInterval = 0.6

    // MARK: - The steps shared by the paths

    /// Moved an hour down → 「取り消す」 → back; moved again → ↶ → back (the type's comment).
    private func moveAndUndo(_ rig: Rig, joined: Bool) {
        let name = "move (\(joined ? "joined" : "one page"))"
        let app = launch(rig, page: "week", joined: joined, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: joined, name), sampleIsHome(start, name) else { return }
        let x = Paper.column(2)
        let centre = start.screen(CGPoint(x: x, y: Paper.week(14.5)))
        let lower = start.screen(CGPoint(x: x, y: Paper.week(15.5)))
        guard inside(start, [centre, lower], name) else { return }

        // 1. Pressed, moved an hour down, let go; 2. the toast's 「取り消す」 as soon as it stands still (`pressToastAction`): run
        //    47284593321 read the book, took a screenshot and looked for the toast's words and its 「取り消す」 first (14.16 +
        //    0.76 + 4.11 + 24.06 s on a stalling iPhone runner), past the toast's 20 s; run 47312380748 pressed the frame of the
        //    first look that had it while the toast still came in from below, 43 pt under where it stops. What the move wrote
        //    (歯科 an hour later under another id) and the toast's words are read from the look 「取り消す」 was pressed from (the
        //    later of two looks in a row that saw it at one place, inside the paper), as the screen showed them before the tap;
        //    the screenshot, the undone book, the trace and the ink after it (the undo writes no ink).
        let mark = start.probe.lastTime
        let pressStart = Date()
        pressAndDrag(app, from: centre, to: lower, hold: rig.hold, velocity: 150, after: 0.3, name)
        let returned = Date()
        guard rig.pressWorks else { return expectNoPress(app, before: start, mark: mark, name) }
        // The toast comes when the app takes the lift: the press's own length after its start at the earliest.
        let toastSince = pressStart.addingTimeInterval(Self.gestureLength(from: centre, to: lower, hold: rig.hold, velocity: 150, after: 0.3))
        guard let undo = pressToastAction(app, Words.moved, after: "the press", returned: returned, since: toastSince, name) else { return }
        let undoneSeen = toastNow(app, Words.undone)
        let moved = undo.book
        let movedId = moved?.id(of: Self.sample) ?? "-"
        log("\(name): moved: \(movedId) \(moved?.range(of: Self.sample) ?? "-") (the look that found 「取り消す」)")
        XCTAssertEqual(moved?.range(of: Self.sample), Self.sampleAnHourLater,
                       "\(name): 歯科 pressed and dragged 80 lu down is at 15:00–16:00 (book at the look that found 「取り消す」: \(moved?.raw ?? "-"))")
        XCTAssertNotEqual(movedId, Self.sample, "\(name): the moved event's id follows its new start (\"<item>@<seconds>\", as EventKit's)")
        XCTAssertTrue(undo.words, "\(name): the 「取り消す」 pressed was the toast 「\(Words.moved)」's (the look that found it)")
        guard let back = waitForBook(app, timeout: 6, "\(name): undone", until: {
            $0.range(of: Self.sample) == Self.sampleHome && $0.id(of: Self.sample) == Self.sample
        }) else {
            keepScreenshot(app, "\(name) — 取り消す did not undo")
            return XCTFail("\(name): 「取り消す」 (\(undo.place); \(undo.when)) did not put 歯科 back at 14:00–15:00 under its own id "
                           + "(book \(read(app)?.book.raw ?? "-"); probe \(probe(app)?.raw ?? "-"))")
        }
        keepScreenshot(app, "\(name) — undone")
        XCTAssertEqual(back.count, Self.demoCount, "\(name): the undo wrote nothing else")
        _ = checkToast(app, Words.undone, action: false, name, seen: undoneSeen)
        checkTrace(app, after: mark, name, expect: ["EP", "EM"] + (rig.phone ? ["Ea"] : []), absent: ["EPx"])
        if rig.phone {
            checkInkStays(app, before: start.probe, mark: mark, delta: 0, "\(name): moved")
        }

        // 3. Moved again (once its box is back on the paper), then the toolbar's ↶.
        Thread.sleep(forTimeInterval: 1.2)
        guard let again = settled(app, joined: joined, "\(name): again") else { return }
        let mark2 = again.probe.lastTime
        pressAndDrag(app, from: again.screen(CGPoint(x: x, y: Paper.week(14.5))), to: again.screen(CGPoint(x: x, y: Paper.week(15.5))),
                     hold: rig.hold, velocity: 150, after: 0.3, name)
        guard waitForBook(app, timeout: 8, "\(name): moved again", until: { $0.range(of: Self.sample) == Self.sampleAnHourLater }) != nil else {
            return XCTFail("\(name): the second move did not put 歯科 at 15:00–16:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        // The moved box's picture (the first move's 「取り消す」 came before any screenshot; ↶ has no time limit).
        keepScreenshot(app, "\(name) — moved again")
        checkTrace(app, after: mark2, name, expect: ["EP", "EM"], absent: ["EPx"])
        guard let undo = enabledButton(app, label: Words.toolbarUndo, timeout: 5) else {
            keepScreenshot(app, "\(name) — no ↶")
            return XCTFail("\(name): no 「\(Words.toolbarUndo)」 (↶) that can be pressed after the move")
        }
        log("\(name): ↶ at \(text(undo.frame))")
        undo.tap()
        let undoSeen = toastNow(app, Words.undone)
        guard waitForBook(app, timeout: 6, "\(name): ↶", until: {
            $0.range(of: Self.sample) == Self.sampleHome && $0.id(of: Self.sample) == Self.sample
        }) != nil else {
            keepScreenshot(app, "\(name) — ↶ did not undo")
            return XCTFail("\(name): ↶ did not put 歯科 back at 14:00–15:00 (book \(read(app)?.book.raw ?? "-"))")
        }
        _ = checkToast(app, Words.undone, action: false, name, seen: undoSeen)
        if rig.phone {
            checkInkStays(app, before: again.probe, mark: mark2, delta: 0, "\(name): moved again")
        }
        result("\(name): moved ○, 取り消す ○, ↶ ○\(rig.phone ? ", no stroke stayed" : "")")
    }

    /// 「ここに予定を作る」 pressed (the sheet, the dot gone) and left (gone within 5 s, the dot stays). The button lives 5 s from
    /// the lift (`EventDragController.createHereLifetime`), so it is pressed as soon as it is seen and what the press left (the
    /// dot's landing, the trace) is read after the sheet. Each of the two steps presses its slot once more at most: when the
    /// press came as a tap (`pressForCreateHere`), or, in step 1, when the button's tap came late (`tapLanding`); what follows
    /// reads the press that brought the button that was pressed (its start and its mark).
    private func createHere(_ rig: Rig, joined: Bool) {
        let name = "create here (\(joined ? "joined" : "one page"))"
        let app = launch(rig, page: "week", joined: joined, name)
        defer { app.terminate() }
        guard let start = settled(app, joined: joined, name) else { return }
        let offered = rig.features.createHere && rig.features.fingerDrawingPress
        let button = element(app, Ids.createHere)

        // 1. Thursday 10/8 at 17:07, still: the button; pressed: the sheet 17:00–18:00, and after it no dot.
        let slotPage = CGPoint(x: Paper.column(3), y: Paper.week(17 + 7.0 / 60))
        let slot2Page = CGPoint(x: Paper.column(3), y: Paper.week(20 + 7.0 / 60))
        let slot = start.screen(slotPage)
        let slot2 = start.screen(slot2Page)
        guard inside(start, [slot, slot2], name) else { return }
        guard offered else {
            press(app, at: slot, for: rig.hold, name)
            XCTAssertNotNil(waitForProbe(app, timeout: 6, "\(name): the dot", until: { $0.pk == start.probe.pk + 1 && $0.ink == start.probe.ink + 1 }),
                            "\(name): the finger's long press on an empty slot wrote its dot, as before")
            Thread.sleep(forTimeInterval: 2)
            XCTAssertFalse(button.exists, "\(name): 「ここに予定を作る」 is cut (createHere=\(rig.features.createHere), "
                           + "fingerDrawingPress=\(rig.features.fingerDrawingPress)): no button")
            return result("\(name): cut, no button, the dot stays ○")
        }
        let failures = recordedFailures
        guard var first = pressForCreateHere(app, rig, at: slotPage, before: start, joined: joined,
                                             failure: "let go in place on an empty slot, no 「ここに予定を作る」", shot: "no button", name) else { return }
        // What took the step's one second press (§8.1: one a step, the press that came as a tap's or the late tap's), and the
        // first late tap's Df − EM (ms), for the words of a failure after it.
        var secondFor: String? = first.attempt == 2 ? "the first press came as a tap" : nil
        var firstLate: Int?
        // One look between the press and the tap: the look that saw it after the press (`createHereLook`, a `snapshot()`)
        // gives the frame, and the tap goes to its middle with no look of its own (`tapAt`, the menus' tap): its 5 s are half
        // a menu's. Run 47263557057 (the iPhone's third iteration, the joined path) made two whole-tree looks there,
        // `appears`' `exists` and `tapMenuButton`'s `snapshot()`, of 1.70 s and 1.72 s, and the button took the dot away
        // (after the tap) 4.80 s after the lift (`EM` → `c`), 0.20 s inside the 5 s. A frame that cannot be pressed is
        // `missed`: a failure with no second press, as before (the dot's count would have to be read again; docs/R1_5.md).
        // No sheet: the canvas's trace after the press's mark says where the tap went, on the app's clock (`tapLanding`).
        // Run 47354360173 (the joined path): XCTest's synthesis of the tap stalled 3.75 s between two of its looks, and the
        // tap reached the app about 6.6 s after the lift, after the button's 5 s, and wrote a dot where it had been. Until
        // 12/5 a tap that reached the app after the button went was a failure with no second press (7075c8f: the dots'
        // count would have had to be read again); the lead's decision of 12/5 presses once more for it, as `takeBack` now
        // reads and takes back the two dots. A tap that fell on the paper 5 s or more after `EM` came late: when the step's
        // second press is left (one a step, `secondFor`) and XCTest recorded no failure since the first press
        // (`noFailureSince`), its two dots (the press's and the tap's) are taken back with exactly two ↶ (`takeBack`), the
        // screen is checked (`stillAsBefore`), and only then "the tap came late (…), attempt 2" (not counted across runs, as
        // the menus' late lines: the lead's decision of 12/5) and the slot pressed once more, with no second press left
        // (`SecondPress.spent`). Any other form fails here with the tap's times, pk and ink and the trace (run 47354360173
        // needed the app's 499 MB output and the screen recording to tell).
        while true {
            let since = first.start.addingTimeInterval(rig.hold)
            let tap = tapAt(app, Ids.createHere, frame: first.frame, since: since, name)
            if case .missed(let why, _) = tap {
                keepScreenshot(app, "\(name) — the button went")
                return XCTFail("\(name): 「ここに予定を作る」 went before its tap (\(why); it lives 5 s from the lift, §3.6)")
            }
            log("\(name): pressed 「ここに予定を作る」")
            if sheetUp(app, Words.createTitle, timeout: 10) { break }
            keepScreenshot(app, "\(name) — no sheet\(first.attempt == 2 ? " (attempt 2)" : "")")
            let seen = probe(app)
            let landing: TapLanding = seen.map { tapLanding($0.tokens(after: first.mark)) } ?? .other("no probe of the canvas after the tap")
            var times = "the tap's times not known"
            if case .tapped(let began, let most) = tap {
                times = "the tap began \(seconds(began.timeIntervalSince(since))) and ended \(seconds(most)) after the button came at most"
            }
            let read = "pk \(start.probe.pk) → \(seen?.pk ?? -1), ink \(start.probe.ink) → \(seen?.ink ?? -1); "
                + "trace \(seen.map { tokensText($0, after: first.mark) } ?? "-")"
            var late: Int?
            if case .paper(let ms) = landing, Double(ms) >= Self.createHereLife * 1000 { late = ms }
            guard let ms = late, secondFor == nil else {
                let form: String
                switch landing {
                case .paper(let ms) where late == nil:
                    form = "the tap fell on the paper, Df \(ms) ms after EM: inside the button's \(seconds(Self.createHereLife)) "
                        + "(it went early, or the tap missed it)"
                case .paper(let ms):
                    form = firstLate.map { "the tap came late both times (Df \($0) ms, then \(ms) ms after EM)" }
                        ?? "this tap came late (Df \(ms) ms after EM) after the step's second press: \(secondFor ?? "-")"
                case .other(let why):
                    form = why
                }
                return XCTFail("\(name): 「ここに予定を作る」 opened no create sheet (「\(Words.createTitle)」; "
                               + "\(first.attempt == 2 ? "attempts: 2; " : "")\(form); \(times); \(read))")
            }
            let why = "Df \(ms) ms after EM, past the button's \(seconds(Self.createHereLife)); \(times)"
            guard noFailureSince(failures, late: "the tap came late (\(why))", name) else { return }
            // The line with "attempt 2" (CI copies it to the job's summary) only once the dots are taken back and the screen is
            // checked, as the press that came as a tap's: a step below that fails is no second press.
            log("\(name): the tap came late (\(why); \(read)); the two dots are taken back and the screen is checked before pressing again")
            keepScreenshot(app, "\(name) — the tap came late")
            guard takeBack(2, of: "the press and its late tap", app, before: start.probe, name),
                  stillAsBefore(app, as: start, book: start.book.raw, tapped: true, at: "ここに予定を作る", joined: joined, page: "week", name)
            else { return }
            guard let now = probe(app) else { return XCTFail("\(name): no probe before pressing again") }
            log("\(name): the tap came late (\(why)), attempt 2")
            guard let again = pressForCreateHere(app, rig, at: slotPage, before: start, joined: joined,
                                                 failure: "let go in place on an empty slot, no 「ここに予定を作る」", shot: "no button",
                                                 left: .spent(why: "the first's tap came late", mark: now.lastTime), name) else { return }
            first = again
            secondFor = "the first's tap came late"
            firstLate = ms
        }
        let mark = first.mark
        keepScreenshot(app, "\(name) — the create sheet")
        let starts = sheetShows(app, hour: 17, minute: 0)
        let ends = sheetShows(app, hour: 18, minute: 0)
        XCTAssertTrue(starts, "\(name): the sheet starts at 17:00 (the pressed 17:07's quarter)")
        XCTAssertTrue(ends, "\(name): the sheet ends at 18:00 (an hour)")
        closeSheet(app, Words.createTitle, name)
        let dotGone = waitForProbe(app, timeout: 6, "\(name): the dot gone", until: { $0.pk == start.probe.pk && $0.ink == start.probe.ink })
        XCTAssertNotNil(dotGone,
                        "\(name): the button took the dot away (pk \(start.probe.pk) → \(probe(app)?.pk ?? -1), ink \(start.probe.ink) → \(probe(app)?.ink ?? -1))")
        // What the press left in the trace: the press and its end, no switch of (a) (no event under it), the dot landing in
        // the ledger (`C+1…`) and the press's one stroke found (`EH1`, `.pressStrokes`).
        checkTrace(app, after: mark, name, expect: ["EP", "EM", "EH1"], absent: ["EPx", "Ea"])
        let trace = probe(app)?.tokens(after: mark) ?? []
        let names = trace.map(\.name)
        XCTAssertTrue(names.contains { $0.hasPrefix("C+1") }, "\(name): the press's dot landed in the ledger before the button took it away (C+1…)")
        // How much of the button's 5 s the tap left, on the app's clock (its drawing after the press's end, `EM` → `c`; run
        // 47263557057's joined path took 4.80 s, 0.20 s inside the 5 s): logged for each path, never asserted.
        if let end = trace.first(where: { $0.name == "EM" }), let drawn = trace.first(where: { $0.name == "c" && $0.time >= end.time }) {
            log("\(name): the button took the dot \(drawn.time - end.time) ms after the lift (EM → c; its life \(seconds(Self.createHereLife)), "
                + "attempt \(first.attempt))")
        } else {
            log("\(name): the button's drawing after the lift is not in the trace (EM → c not read; attempt \(first.attempt))")
        }
        let taken = dotGone != nil && names.contains("EH1")
        if !taken {
            // §14.34 (D1'' run 47005343720: B−Df 109 ms, C+1−EM 127 ms): the probe's side of what tells a stroke PencilKit began
            // late from a late landing; the app's output has its side, the line «event press: …» (`EventPress.pressStrokeNote`).
            log("\(name): the press's stroke not found (\(strokeGaps(trace)))")
        }

        // 2. 20:07, still, the button left alone: gone within 5 s of the lift (and some), the dot stays. Seen within 4 s as the
        // first (`createHereLook`; `waitForExistence` until run 47239628051's fix). Then looked at every 0.3 s, and decided by
        // a look that saw it gone, or by the first look begun `createHereWatch` (9 s) or more after the press returned: a look
        // begun sooner that still saw it is followed by one more, as `appears` looks once more after its deadline. Until run
        // 47263557057's fix the watch ended at 9 s whatever its last look had begun: that run's first iteration (the iPhone,
        // the joined path) made a look of 4.6 s and its last look began 8.66 s after the return (0.34 s inside the 9 s; seen
        // gone 11.46 s), and a last look begun after the 9 s would have been none, failing "still up after …" for a button
        // the app may have taken away at 5 s. The app notes nothing when the button goes by itself (`hideCreateHere` clears
        // `createHere` and writes no trace mark, to the probe or to `InkTrace`), so its 5 s are not read on the app's clock;
        // what is checked stays: seen gone, not within 3 s, and still up at a look begun after the 9 s is a failure.
        guard let base = settled(app, joined: joined, "\(name): before the second press") else { return }
        guard let second = pressForCreateHere(app, rig, at: slot2Page, before: base, joined: joined,
                                              failure: "the second press in place showed no 「ここに予定を作る」", shot: "no button at 20:07", name) else { return }
        let mark2 = second.mark
        let lift = second.returned
        let watched = lift.addingTimeInterval(Self.createHereWatch)
        var gone = false
        var lastLook = Date()
        while true {
            lastLook = Date()
            if !button.exists {
                gone = true
                break
            }
            if lastLook >= watched { break }
            Thread.sleep(forTimeInterval: 0.3)
        }
        // Measured from the lift to when it was seen gone, so never shorter than its life.
        let lasted = Date().timeIntervalSince(lift)
        let begun = "its look began \(seconds(lastLook.timeIntervalSince(lift))) after the lift"
        log("\(name): the button left alone was \(gone ? "seen gone" : "still up") \(seconds(lasted)) after the lift (\(begun); "
            + "the watch's \(seconds(Self.createHereWatch)))")
        XCTAssertTrue(gone, "\(name): 「ここに予定を作る」 left alone went within 5 s of the lift (still up after \(seconds(lasted)); \(begun))")
        XCTAssertGreaterThanOrEqual(lasted, 3, "\(name): it did not go at once (its life is 5 s from the lift)")
        let stays = waitForProbe(app, timeout: 4, "\(name): the second dot", until: { $0.pk == base.probe.pk + 1 && $0.ink == base.probe.ink + 1 })
        XCTAssertNotNil(stays,
                        "\(name): the dot of a press whose button was left stays (pk \(base.probe.pk) → \(probe(app)?.pk ?? -1), "
                        + "ink \(base.probe.ink) → \(probe(app)?.ink ?? -1))\(stays == nil ? noCommitNote(app, after: mark2) : "")")
        // The RESULT line says what was seen (until D1'' it said ○ for every part, also after a part failed).
        func sign(_ ok: Bool) -> String { ok ? "○" : "×" }
        result("\(name): the button ○ (attempt \(first.attempt)), the sheet 17:00–18:00 \(sign(starts && ends)), the dot taken away \(sign(taken)), "
               + "left alone (attempt \(second.attempt)): \(gone ? "gone" : "still up"), the dot stays \(sign(stays != nil))")
    }

    /// The press in place that brought 「ここに予定を作る」 (`pressForCreateHere`).
    private struct SlotPress {
        /// When that press began (the button's 5 s run from its lift, at most its hold later).
        let start: Date
        /// When that press's synthesis returned.
        let returned: Date
        /// The probe's newest trace time before that press: its marks are those after it.
        let mark: Int
        /// 1, or 2 when the slot was pressed once more: the first press came as a tap, or (`createHere`'s step 1) the first
        /// button's tap came late (`SecondPress.spent`).
        let attempt: Int
        /// The button's frame at the look that saw it (`createHereLook`): the first press's tap goes there (`tapAt`).
        let frame: CGRect
    }

    /// What `createHereLook` met.
    private enum CreateHereLook {
        /// Seen: its frame at that look.
        case seen(CGRect)
        /// Not seen: every look until the deadline, and one after it, answered "No matches found" in less than `stalledLook`.
        case notSeen
        /// A look threw anything else or took `stalledLook` or longer (why: how long, and the error's domain, code and words).
        case threw(String)
    }

    /// 「ここに予定を作る」 looked for within `timeout` s after a press in place, as `appears` (at once, then every 0.3 s, and
    /// once more after the deadline), each look a `snapshot()`, so the look that sees it also gives the frame the first
    /// press's tap goes to (`tapAt`): one whole-tree look between the press and the tap, not `appears`' `exists` and then
    /// `tapMenuButton`'s `snapshot()` (run 47263557057: 1.70 s and 1.72 s, 0.20 s left of the 5 s). `exists` records XCTest's
    /// own failure for a runner's time-out and says false for no match; `snapshot()` throws for both, so they are read
    /// apart: "No matches found" in less than `stalledLook` is a look that did not see it, and anything else (a time-out,
    /// "Timed out while evaluating UI query", or a look of 30 s and more) is `threw`, which the caller fails on with its
    /// words and never presses again for (as `exists`' recorded failure stopped the second press, `noFailureSince`). Logged.
    private func createHereLook(_ app: XCUIApplication, within timeout: TimeInterval, _ name: String) -> CreateHereLook {
        let button = element(app, Ids.createHere)
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            let looked = Date()
            do {
                return .seen(try button.snapshot().frame)
            } catch {
                let took = Date().timeIntervalSince(looked)
                let words = errorText(error)
                guard words.contains("No matches found"), took < Self.stalledLook else {
                    let why = "the look took \(seconds(took)) and threw \(words)"
                    log("\(name): the look for 「ここに予定を作る」 after the press threw (\(why))")
                    return .threw(why)
                }
            }
            if Date() >= deadline { return .notSeen }
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    /// `page` (a point of the focus page, lu) pressed in place for `rig.hold` s until 「ここに予定を作る」 is seen within 4 s
    /// (`createHereLook`, whose seeing look gives the frame the first press's tap goes to); `before` is the screen settled
    /// before the press. A look that threw other than "No matches found", or took 30 s or more, fails here with its words,
    /// not pressed again ("the look for 「ここに予定を作る」 after the press in place (attempt n) threw (…)"; a runner's
    /// stall when its words say "Timed out…" or it took 30 s or more, as the gone line of `tapMenuButton`). No button: the
    /// canvas's trace after the press's mark says why (`cameAsATap`). Run 47239628051 (the iPhone, the joined path of the
    /// second iteration): the press asked 1.00 s and its synthesis took 4.90 s (SLOW); the app held the finger 609 ms
    /// (`Df` → `Uf`; 660 ms from PencilKit's `B`, 51 ms before `Df`), under the press's 0.7 s, began no press (no `EP`),
    /// kept the finger's dot (pk 12 → 13) and took a tap (`T`): the press came as a tap, the form of the band's in D1'
    /// (docs/R1_5.md), here read on the app's own clock. Such a press is pressed once more, as the band's
    /// (`testALongPressOnAnAllDayBarShowsItsMenu`): when XCTest recorded no failure of its own since the first press
    /// (`noFailureSince`), the line "the press came as a tap (…; the
    /// press took N s, SLOW or not SLOW); the dot is taken back and the screen is checked before pressing again"; then the
    /// press's dot, one stroke more (pk and ink, within 6 s), taken back with the toolbar's ↶ (`enabledButton`; no event
    /// was written, so ↶ undoes the ink) and pk and ink seen as `before`'s again (8 s); the screen as `before`
    /// (`stillAsBefore`: no sheet, the same page, paper and book); only then the line "the press came as a tap (…),
    /// attempt 2" (CI copies it to the job's summary; the month's and the menu's order) and the same point for the same
    /// time. One second press for each step, the press that came as a tap's or (`createHere`'s step 1) the late tap's (the
    /// lead's decision of 12/5; so at most two in `createHere`, four in the test's two paths): `left` says whether this call
    /// still has it (`.one`) or the step spent it before the call (`.spent`, step 1's late tap: this call's press is
    /// attempt 2, its marks read after the given mark, and a press with no button fails at once). A step of the second
    /// press that does not hold fails here, not pressed again, and with no "attempt 2" line. Any other form fails at once in
    /// `failure`'s words with pk and the trace, as before: a finger the app held for the press's duration or longer with no
    /// button (a real failure, `T` or not), a press that began, the palm rule's refusal, two fingers, no `T`, a touch or
    /// lift not noted. A second press with no button fails "(attempts: 2; the first came as a tap; …)", or "(attempts: 2;
    /// the first's tap came late; …)" after `.spent`, after a line of what it was. nil after a failure.
    private func pressForCreateHere(_ app: XCUIApplication, _ rig: Rig, at page: CGPoint, before: EventDragScreen, joined: Bool,
                                    failure: String, shot: String, left: SecondPress = .one, _ name: String) -> SlotPress? {
        let point = before.screen(page)
        let failures = recordedFailures
        var mark = before.probe.lastTime
        var attempt = 1
        var spentOn = "the first came as a tap"
        if case .spent(let why, let from) = left {
            mark = from
            attempt = 2
            spentOn = why
        }
        while true {
            let start = Date()
            let took = press(app, at: point, for: rig.hold, name)
            let returned = Date()
            switch createHereLook(app, within: 4, name) {
            case .seen(let frame):
                return SlotPress(start: start, returned: returned, mark: mark, attempt: attempt, frame: frame)
            case .threw(let why):
                keepScreenshot(app, "\(name) — \(shot), the look threw")
                XCTFail("\(name): the look for 「ここに予定を作る」 after the press in place (attempt \(attempt)) threw (\(why)); not pressed again")
                return nil
            case .notSeen:
                break
            }
            let seen = probe(app)
            let came = cameAsATap(seen?.tokens(after: mark) ?? [], rig)
            let pressed = "the press took \(seconds(took)), \(took > rig.hold + Self.slowGesture ? "SLOW" : "not SLOW")"
            let read = "pk \(before.probe.pk) → \(seen?.pk ?? -1); trace \(seen.map { tokensText($0, after: mark) } ?? "-")"
            guard attempt == 1 else {
                keepScreenshot(app, "\(name) — \(shot), twice")
                log("\(name): attempt 2 (\(pressed); \(came ?? "not as a tap")) showed no 「ここに予定を作る」")
                XCTFail("\(name): \(failure) (attempts: 2; \(spentOn); \(read))")
                return nil
            }
            guard let came else {
                keepScreenshot(app, "\(name) — \(shot)")
                XCTFail("\(name): \(failure) (\(read))")
                return nil
            }
            guard noFailureSince(failures, late: "the press came as a tap (\(came); \(pressed))", name) else { return nil }
            // The line with "attempt 2" (CI copies it to the job's summary) only once the dot is taken back and the screen is
            // checked, as the month's and the menu's: a step below that fails is no second press.
            log("\(name): the press came as a tap (\(came); \(pressed)); the dot is taken back and the screen is checked before pressing again")
            keepScreenshot(app, "\(name) — came as a tap")
            guard waitForProbe(app, timeout: 6, "\(name): the dot of the press that came as a tap", until: {
                $0.pk == before.probe.pk + 1 && $0.ink == before.probe.ink + 1
            }) != nil else {
                XCTFail("\(name): the press that came as a tap did not leave one stroke more (pk \(before.probe.pk) → \(probe(app)?.pk ?? -1), "
                        + "ink \(before.probe.ink) → \(probe(app)?.ink ?? -1)); not pressed again")
                return nil
            }
            guard let undo = enabledButton(app, label: Words.toolbarUndo, timeout: 5) else {
                keepScreenshot(app, "\(name) — no ↶")
                XCTFail("\(name): no 「\(Words.toolbarUndo)」 (↶) that can be pressed to take back the dot of the press that came as a tap; "
                        + "not pressed again")
                return nil
            }
            undo.tap()
            guard waitForProbe(app, timeout: 8, "\(name): ↶ of the dot", until: { $0.pk == before.probe.pk && $0.ink == before.probe.ink }) != nil else {
                keepScreenshot(app, "\(name) — ↶ left the dot")
                XCTFail("\(name): ↶ did not take back the dot of the press that came as a tap (pk \(before.probe.pk) → \(probe(app)?.pk ?? -1), "
                        + "ink \(before.probe.ink) → \(probe(app)?.ink ?? -1)); not pressed again")
                return nil
            }
            log("\(name): ↶ took back the dot of the press that came as a tap (pk \(before.probe.pk), ink \(before.probe.ink))")
            guard stillAsBefore(app, as: before, book: before.book.raw, tapped: false, joined: joined, page: "week", name) else { return nil }
            guard let now = probe(app) else {
                XCTFail("\(name): no probe before pressing again")
                return nil
            }
            log("\(name): the press came as a tap (\(came); \(pressed)), attempt 2")
            mark = now.lastTime
            attempt = 2
        }
    }

    /// Did a press in place that brought no 「ここに予定を作る」 come as a tap? Read from the canvas's trace after the press's mark,
    /// on the probe's clock (the app's own time). Yes, with the words for the log, only when all of these hold: the canvas
    /// began no press (no `EP`, no `EPx`, and no `EPp`, the palm rule's refusal, another form); one finger, its touch and
    /// its lift both noted (one `Df` and one `Uf` after the mark, the lift after the touch); that finger held less than the
    /// press's duration (`Rig.pressDuration`), measured from the earlier of its touch `Df` and PencilKit's Begin `B` to
    /// `Uf` (the observer's `Df` is not the moment the press's recogniser got the touch: run 47239628051's failed press
    /// noted `B` 51 ms before `Df`, and one of its iPad presses, the draft's, began 494 ms after `Df`, under the iPad's
    /// 0.5 s; the earlier start only makes the time longer, so only stricter); and the canvas took the touch as a tap (`T`,
    /// `fingerTapped`; not `T:<tool>`), the sign that it reached the app as one. nil otherwise, a failure with no second
    /// press: a finger held for the press's duration or longer (`T` or not: the press reached the app as long as it asks,
    /// and no button came), a press began, two fingers, no `T`, and a touch or a lift not noted (the observer notes every
    /// finger, so that is not the form of a press that came as a tap; until run 47239628051's review a `T` alone was taken
    /// then).
    private func cameAsATap(_ trace: [EventDragToken], _ rig: Rig) -> String? {
        let names = trace.map(\.name)
        guard !names.contains(where: { ["EP", "EPx", "EPp"].contains($0) }) else { return nil }
        let downs = trace.filter { $0.name == "Df" }
        let ups = trace.filter { $0.name == "Uf" }
        guard downs.count == 1, ups.count == 1, let down = downs.first, let up = ups.first, up.time >= down.time,
              names.contains("T") else { return nil }
        let begins = trace.filter { $0.name == "B" && $0.time < down.time }
        let from = begins.min(by: { $0.time < $1.time }) ?? down
        let held = up.time - from.time
        guard Double(held) < rig.pressDuration * 1000 else { return nil }
        let measured = from.name == "B" ? "B→Uf \(held) ms (Df→Uf \(up.time - down.time) ms)" : "Df→Uf \(held) ms"
        return "no EP, \(measured) under the press's \(seconds(rig.pressDuration)), T"
    }

    /// What is left of a step's one second press (§8.1) when `pressForCreateHere` is called: `one` (a press that came as a tap
    /// may be pressed once more there), or `spent` before the call (`createHere`'s step 1, for its late tap): why, for the
    /// words "(attempts: 2; <why>; …)", and the probe's newest trace time before the call's press, which is attempt 2.
    private enum SecondPress {
        case one
        case spent(why: String, mark: Int)
    }

    /// Where a tap of 「ここに予定を作る」 that opened no create sheet went (`tapLanding`).
    private enum TapLanding {
        /// On the paper: `Df` − `EM` in ms of the app's clock.
        case paper(ms: Int)
        /// Any other form, in words for the failure (never read as late).
        case other(String)
    }

    /// The canvas's trace after the press's mark, read when the tap of 「ここに予定を作る」 opened no create sheet (`createHere`):
    /// `paper` when the press's one `EM` is there and after it one finger came down and lifted (one `Df`, then one `Uf`),
    /// with no gesture begun after `EM` (`EP`, `ED`, `EPx`, `EPp`) and no drawing of the app's own (`c`: the button's
    /// `.removeStrokes`) between `EM` and that `Df`; its `ms` is `Df` − `EM`. A tap that the button took notes no `Df`:
    /// the overlay is no part of the canvas's container, and every trace of a tapped button so far has the press's own
    /// `Df` … `Uf` alone, then `c` (the one page's `… EM@8400 … C+1-0s@8523 c@9732` in run 47354360173). A tap that fell on
    /// the paper notes `Df`, `B`, `Uf`, `E`, `C+1…` and `T`. `other`, in words: no `EM` (the probe keeps the trace's last
    /// 48 tokens, `InkCanvasView.probeNote`; on the joined path other marks could push the press's out) or more than one,
    /// no `Df` after it (the tap reached no paper: the button took it and opened no sheet, or it touched the button as the
    /// button went at its 5 s), not one finger, a gesture begun, or `c` before the tap.
    private func tapLanding(_ trace: [EventDragToken]) -> TapLanding {
        let ends = trace.indices.filter { trace[$0].name == "EM" }
        guard ends.count == 1, let end = ends.first else {
            return .other(ends.isEmpty ? "no EM of the press in the trace's last 48 tokens: not read as late"
                                       : "\(ends.count) EM after the press's mark: not read as late")
        }
        let after = Array(trace[trace.index(after: end)...])
        let downs = after.indices.filter { after[$0].name == "Df" }
        guard let down = downs.first else {
            return .other("the tap did not reach the paper (no Df after EM): the button took it and opened no sheet, "
                          + "or it met the button as the button went")
        }
        // The lift after the tap's touch (a `Uf` before it can only be the press's own, noted after `EM`).
        let ups = after[down...].filter { $0.name == "Uf" }.count
        guard downs.count == 1, ups == 1 else {
            return .other("not one finger on the paper after EM (\(downs.count) Df, \(ups) Uf after the first): not read as late")
        }
        let begun = after.map(\.name).filter { ["EP", "ED", "EPx", "EPp"].contains($0) }
        guard begun.isEmpty else {
            return .other("a gesture began after EM (\(begun.joined(separator: " "))): not read as late")
        }
        guard !after[..<down].contains(where: { $0.name == "c" }) else {
            return .other("the app drew its own (c) between EM and the tap's Df: not read as late")
        }
        return .paper(ms: after[down].time - trace[end].time)
    }

    /// `dots` strokes that `what` left (pk and ink `before`'s plus `dots`, within 6 s) taken back with the toolbar's ↶ exactly
    /// `dots` times (`enabledButton`; no event was written, so ↶ undoes the ink, one stroke a step), pk and ink seen one
    /// less after each (8 s), as `pressForCreateHere` takes back the one dot of a press that came as a tap. Logged; fails
    /// ("…; not pressed again") and gives false at the first step that does not hold.
    private func takeBack(_ dots: Int, of what: String, _ app: XCUIApplication, before: EventDragProbe, _ name: String) -> Bool {
        guard waitForProbe(app, timeout: 6, "\(name): the \(dots) dots of \(what)", until: {
            $0.pk == before.pk + dots && $0.ink == before.ink + dots
        }) != nil else {
            keepScreenshot(app, "\(name) — not \(dots) dots")
            XCTFail("\(name): \(what) did not leave \(dots) strokes more (pk \(before.pk) → \(probe(app)?.pk ?? -1), "
                    + "ink \(before.ink) → \(probe(app)?.ink ?? -1)); not pressed again")
            return false
        }
        for step in 1...dots {
            guard let undo = enabledButton(app, label: Words.toolbarUndo, timeout: 5) else {
                keepScreenshot(app, "\(name) — no ↶")
                XCTFail("\(name): no 「\(Words.toolbarUndo)」 (↶) that can be pressed to take back the dots of \(what) "
                        + "(↶ \(step) of \(dots)); not pressed again")
                return false
            }
            undo.tap()
            let left = dots - step
            guard waitForProbe(app, timeout: 8, "\(name): ↶ \(step) of \(dots)", until: {
                $0.pk == before.pk + left && $0.ink == before.ink + left
            }) != nil else {
                keepScreenshot(app, "\(name) — ↶ left a dot")
                XCTFail("\(name): ↶ \(step) of \(dots) did not take back one dot of \(what) (pk \(before.pk + left + 1) → "
                        + "\(probe(app)?.pk ?? -1), ink \(before.ink + left + 1) → \(probe(app)?.ink ?? -1)); not pressed again")
                return false
            }
        }
        log("\(name): ↶ \(dots) times took back the dots of \(what) (pk \(before.pk), ink \(before.ink))")
        return true
    }

    /// §14.34: the press's PencilKit Begin after the finger's touch (`B`−`Df`) and the dot's landing in the ledger after the press's
    /// end (`C+1…`−`EM`), in ms of the probe's clock (their first marks after the press's mark); `-` for a mark not there.
    private func strokeGaps(_ trace: [EventDragToken]) -> String {
        func time(_ match: (String) -> Bool) -> Int? { trace.first { match($0.name) }?.time }
        func gap(_ later: Int?, _ earlier: Int?) -> String {
            guard let later, let earlier else { return "-" }
            return "\(later - earlier) ms"
        }
        let down = time { $0 == "Df" }
        return "B−Df \(gap(time { $0 == "B" }, down)), C+1−EM \(gap(time { $0.hasPrefix("C+1") }, time { $0 == "EM" }))"
    }

    /// The arm e of D1' (run 46983973780, the second press's :763): after the press's PencilKit End (`E`) no drawing change (`C+…`,
    /// `C0`) and no redraw (`c`) — PencilKit never committed the finger's stroke (outside the app's code, an inference). The trace
    /// after the mark goes with it; nothing when the trace has a C after its last `E` (or no `E`).
    private func noCommitNote(_ app: XCUIApplication, after mark: Int) -> String {
        guard let seen = probe(app) else { return "" }
        let trace = seen.tokens(after: mark)
        guard let end = trace.lastIndex(where: { $0.name == "E" }),
              !trace[trace.index(after: end)...].contains(where: { $0.name == "c" || $0.name.hasPrefix("C") }) else { return "" }
        return "; no C after E (PencilKit never committed the stroke: \(tokensText(seen, after: mark)))"
    }

    /// Cut 4 of §8.5 on the iPhone: the press never begins (no `EP`), nothing is written.
    private func expectNoPress(_ app: XCUIApplication, before: EventDragScreen, mark: Int, _ name: String) {
        Thread.sleep(forTimeInterval: 2)
        let after = read(app)
        XCTAssertEqual(after?.book.raw, before.book.raw, "\(name): fingerDrawingPress is cut: nothing moves")
        XCTAssertFalse(after?.probe.tokens(after: mark).contains { $0.name == "EP" } ?? false, "\(name): fingerDrawingPress is cut: no press began")
        result("\(name): fingerDrawingPress cut, no press ○")
    }

    // MARK: - Launching and settling

    /// The page's place on the screen (the type's comment).
    private func view(_ rig: Rig, page: String) -> [String] {
        switch (page, rig.phone) {
        case ("week", true): return ["--screenshot-zoom", "2", "--screenshot-offset", "400,1000"]
        case ("week", false): return ["--screenshot-offset", "0,900"]
        case ("day", true): return ["--screenshot-zoom", "2", "--screenshot-offset", "0,1000"]
        case ("day", false): return ["--screenshot-offset", "0,1000"]
        case ("month", true): return ["--screenshot-zoom", "2", "--screenshot-offset", "300,100"]
        default: return ["--screenshot-offset", "0,0"]
        }
    }

    private func launch(_ rig: Rig, page: String, joined: Bool, extra: [String] = [], _ name: String) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", page,
            "--screenshot-span", joined ? "on" : "off", "--screenshot-event-writes", "--screenshot-probe",
        ] + view(rig, page: page) + extra + [
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
            "-allowFingerDrawing", rig.fingerDraws ? "YES" : "NO", "-allowFingerDrawingChosen", "YES",
        ]
        app.launch()
        log("\(name): launched on \(rig.name): \(app.launchArguments.joined(separator: " "))")
        return app
    }

    /// The screen settled on its path (`path=span` with more than one page, or `path=one`): two reads 0.3 s apart alike, no
    /// touch on the paper, the book read. The deadline is 30 s, read once more after it, at least 6 reads in all. Fails (with
    /// the element tree) and gives nil otherwise.
    private func settled(_ app: XCUIApplication, joined: Bool, _ name: String) -> EventDragScreen? {
        let canvas = element(app, Ids.canvas)
        guard canvas.waitForExistence(timeout: 30) || canvas.exists else {
            log("\(name): no 「ink-canvas」. Elements:\n\(app.debugDescription)")
            XCTFail("\(name): the canvas probe (--screenshot-probe) is missing")
            return nil
        }
        waitUntilResponsive(canvas, name)
        let deadline = Date().addingTimeInterval(30)
        var previous: EventDragScreen?
        var last: EventDragScreen?
        var count = 0
        var pastDeadline = false
        while true {
            let now = read(app)
            count += 1
            if let now {
                last = now
                let onPath = joined ? now.path == "span" && now.pages > 1 : now.path == "one"
                if onPath, now.probe.idle, now.book.count > 0, let previous, now.isAlike(previous) {
                    log("\(name): settled: window \(text(app.windows.firstMatch.frame)) canvas \(text(now.probe.frame)) zoom \(now.probe.values["zoom"] ?? "?") "
                        + "ox \(number(now.probe.offset.x)) oy \(number(now.probe.offset.y)) pk \(now.probe.pk) ink \(now.probe.ink); span.state \(now.stateRaw)")
                    return menuProbeInert(app, now, joined: joined, name)
                }
            }
            previous = now
            if pastDeadline, count >= 6 { break }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(name): not settled in 30 s and \(count) reads; span.state \(last?.stateRaw ?? stateText(app)); probe \(last?.probe.raw ?? "-"); "
            + "events.state \(last?.book.raw ?? "-")")
        if last == nil || element(app, Ids.state).exists == false {
            log("\(name): Elements:\n\(app.debugDescription)")
        }
        XCTFail("\(name): the screen did not settle on \(joined ? "the joined path" : "one page") with the writable demo (events.state)")
        return nil
    }

    /// 歯科 at 14:00–15:00 under its own id, 26 events. Fails otherwise.
    private func sampleIsHome(_ screen: EventDragScreen, _ name: String) -> Bool {
        guard screen.book.count == Self.demoCount, screen.book.range(of: Self.sample) == Self.sampleHome,
              screen.book.id(of: Self.sample) == Self.sample else {
            XCTFail("\(name): the demo is not as launched: \(Self.demoCount) events with 歯科 (demo-26) at 14:00–15:00 (book \(screen.book.raw))")
            return false
        }
        return true
    }

    /// Every point inside the canvas, `edgeMargin` from its edges. Fails otherwise.
    private func inside(_ screen: EventDragScreen, _ points: [CGPoint], _ name: String) -> Bool {
        let area = screen.probe.frame.insetBy(dx: Self.edgeMargin, dy: Self.edgeMargin)
        let outside = points.filter { !area.contains($0) }
        guard outside.isEmpty else {
            XCTFail("\(name): \(outside.map { text($0) }.joined(separator: ", ")) not inside the canvas \(text(screen.probe.frame)) "
                    + "\(Int(Self.edgeMargin)) pt from its edges (zoom \(screen.probe.values["zoom"] ?? "?"), ox \(number(screen.probe.offset.x)), "
                    + "oy \(number(screen.probe.offset.y)), origin \(number(screen.origin)))")
            return false
        }
        return true
    }

    // MARK: - Gestures

    /// One finger: down at `point` (screen pt), still for `hold` s, up. Returns how long the synthesis took.
    @discardableResult
    private func press(_ app: XCUIApplication, at point: CGPoint, for hold: TimeInterval, _ name: String) -> TimeInterval {
        let started = Date()
        coordinate(app, point).press(forDuration: hold)
        let took = Date().timeIntervalSince(started)
        log("\(name): pressed \(text(point)) for \(seconds(hold)) (\(seconds(took))\(took > hold + Self.slowGesture ? " — SLOW: the press's timing may be off" : ""))")
        return took
    }

    /// One finger: down at `from`, still for `hold` s (the long press), to `to` at `velocity` pt/s, `after` s still, up.
    @discardableResult
    private func pressAndDrag(_ app: XCUIApplication, from: CGPoint, to: CGPoint, hold: TimeInterval, velocity: CGFloat,
                              after: TimeInterval, _ name: String) -> TimeInterval {
        let started = Date()
        coordinate(app, from).press(forDuration: hold, thenDragTo: coordinate(app, to), withVelocity: XCUIGestureVelocity(rawValue: velocity),
                                    thenHoldForDuration: after)
        let took = Date().timeIntervalSince(started)
        let own = Self.gestureLength(from: from, to: to, hold: hold, velocity: velocity, after: after)
        log("\(name): pressed \(text(from)) for \(seconds(hold)), then to \(text(to)) (\(seconds(took)), its own \(seconds(own))"
            + "\(took > own + Self.slowGesture ? " — SLOW: the simulator was overloaded" : ""))")
        return took
    }

    /// `pressAndDrag`'s own length (s): the hold, the move at `velocity` and the stillness before the lift. The lift comes at
    /// least this long after the call began (the synthesis waits for the app to idle first).
    private static func gestureLength(from: CGPoint, to: CGPoint, hold: TimeInterval, velocity: CGFloat, after: TimeInterval) -> TimeInterval {
        hold + after + TimeInterval(hypot(to.x - from.x, to.y - from.y) / velocity)
    }

    /// One finger without a long press: down at `from`, 0.05 s, to `to` at `velocity` pt/s, `after` s still, up (the
    /// selected event's drag and its handles, §3.2).
    @discardableResult
    private func drag(_ app: XCUIApplication, from: CGPoint, to: CGPoint, velocity: CGFloat, after: TimeInterval, _ name: String) -> TimeInterval {
        let started = Date()
        coordinate(app, from).press(forDuration: 0.05, thenDragTo: coordinate(app, to), withVelocity: XCUIGestureVelocity(rawValue: velocity),
                                    thenHoldForDuration: after)
        let took = Date().timeIntervalSince(started)
        log("\(name): dragged \(text(from)) → \(text(to)) (\(seconds(took)))")
        return took
    }

    private func coordinate(_ app: XCUIApplication, _ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    /// What `pressToastAction` did: what the look it pressed from saw before its tap, where the tap went, and when it ended.
    private struct ToastTap {
        /// The toast's words (`message`) were in that look.
        let words: Bool
        /// `events.state` in that look (nil: it was not there).
        let book: EventBook?
        /// Where the tap went and what the looks saw, for the failures' words: the point, the frame of 「取り消す」 in each look
        /// that had it, and the paper's bottom.
        let place: String
        /// When the tap ended, for the failures' words: after the action returned and after the toast came at most, and the
        /// toast's life.
        let when: String
    }

    /// A toast's 「取り消す」 (`toast.action`) pressed as soon as it stands still after the action that shows it returned at
    /// `returned` (`action` names it: the move's press, the bar's 「複製」 tap), before any other look, screenshot or read of the
    /// test. Run 47284593321 (the iPhone's third iteration, the joined move; :1396 then :896) read the book (14.16 s), took a
    /// screenshot (0.76 s) and looked for the toast's words (4.11 s) and its 「取り消す」 (24.06 s) first, while the app's main
    /// thread waited 93–94 % of those looks on its own stderr (XCTest's lines in the app, os_log's copies); the toast (20 s
    /// with the probe, `toastLife`) went as soon as the main thread was free, and the tap's own look found none.
    ///
    /// Each look is ONE `snapshot()` of the whole app: at once, then every `toastLookGap` (0.3 s) until 5 s after `returned`,
    /// and once more after it (as `appears`). A query of the app itself is answered from one capture of the whole hierarchy
    /// (that run's iPhone app output, 552 of them: "Capturing hierarchy with attributes …", "Captured accessibility snapshot
    /// data in" 0.01–0.36 s, median 0.06, 43–60 lines of XCTest's log), while a first match (`element`) walks the tree in the
    /// app one element at a time with about 28 lines each (2,007 lines for that 「取り消す」) [estimate for the app's
    /// `snapshot()`: those runs made none; the log line says how long each look took]. Each look that has 「取り消す」 logs its
    /// frame and the paper's bottom (`ink-canvas`).
    ///
    /// The toast comes in from below (`.move(edge: .bottom)` with `.easeInOut(duration: 0.2)`, CalendarRootScreen) and its
    /// frame in a look taken while it comes is where it was then: run 47312380748 (the iPhone, the joined move, :909) pressed
    /// the frame of the first look that had it, (270.2, 777.0), 43 pt below where it stops (734.0; the screen recording and
    /// the other paths' presses), under the toast on the toolbar's top edge, which opened the colour panel and undid nothing;
    /// run 47305101081's iPhone pressed 734.0 to 744.4 the same way, inside the button's 32 pt. XCTest's wait for the app's
    /// idle does not wait for SwiftUI's animation (run 47312380748's app output: "Sending animations idle reply" at once)
    /// [estimate: the reading of its recording, snapshots and app output]. So the tap goes to the middle of the frame of a look
    /// whose 「取り消す」 is where the look before saw it (`toastStill`: each of x, y, width and height within 0.5 pt) and whose
    /// bottom is not below the paper's bottom (`ink-canvas`'s: a toast that stands still sits above the bar,
    /// `ToolbarLogic.toastBottomPadding`, inside the paper; that run's other paths pressed 734.0 on the iPhone's paper ending
    /// at 766.0, the button 32 pt high, and 1250.0 on the 13-inch iPad's ending at 1282.0, while the 777.0 ended at 793.0),
    /// with no look of its own (`tapAt`, the menus' tap). The later of the two looks began `toastLookGap` or more after the
    /// earlier one ended, which already had the toast, so it was taken after the toast's 0.2 s. That look also holds the
    /// toast's words and `events.state` as the screen showed them before the tap, so the caller checks what the action wrote
    /// from it after the tap (nothing left out, nothing read twice). Past the 5 s a look begins only while 「取り消す」 was in
    /// the look before and the toast can have lived less than 15 s of its 20 s (`since`), so a 「取り消す」 seen late still gets its
    /// second look and the tap still ends inside the toast's life. The press is made once, never again: a tap that undid
    /// nothing fails in the caller with this tap's point and every look's frame (`ToastTap.place`).
    ///
    /// `since`: the earliest the toast can have come (the press's start and its own length, or the tap's start), so "after the
    /// toast came at most" is the longest it can have lived. A look that throws, no 「取り消す」 by the last look, a 「取り消す」
    /// that never stood still in two looks in a row (each look's frame in the words), or a frame that cannot be pressed fails
    /// here, with how long after `returned` and after the toast came at most the last look ended and the toast's 20 s, and
    /// gives nil: nothing is looked for or pressed again (one toast a path).
    private func pressToastAction(_ app: XCUIApplication, _ message: String, after action: String, returned: Date, since: Date,
                                  _ name: String) -> ToastTap? {
        func times(_ now: Date, _ what: String) -> String {
            "\(what) ended \(seconds(now.timeIntervalSince(returned))) after \(action) returned, \(seconds(now.timeIntervalSince(since))) after the toast "
                + "came at most; it lives \(seconds(Self.toastLife)) with the probe (ScreenshotMode.probeToastDuration)"
        }
        let deadline = returned.addingTimeInterval(5)
        let lastLookBy = since.addingTimeInterval(Self.toastLife - 5)   // 15 s: 5 s left for the look that confirms and the tap (review of 62d905d, S1)
        var looks = 0
        var words = false
        var book: EventBook?
        // 「取り消す」's frame in each look that had it ("look N (x, y, w × h)"), and its frame in the look just made (nil: none).
        var seen: [String] = []
        var previous: CGRect?
        var paperBottom: CGFloat?
        func seenText() -> String {
            "「取り消す」 in \(seen.count) of \(looks) looks: \(seen.isEmpty ? "-" : seen.joined(separator: ", ")); "
                + "the paper's bottom \(paperBottom.map { number($0) } ?? "-")"
        }
        while true {
            let looked = Date()
            looks += 1
            let tree: XCUIElementSnapshot
            do {
                tree = try app.snapshot()
            } catch {
                let now = Date()
                let why = "look \(looks) took \(seconds(now.timeIntervalSince(looked))) and threw \(errorText(error))"
                log("\(name): the look for 「取り消す」 threw (\(why))")
                keepScreenshot(app, "\(name) — the look for 取り消す threw")
                XCTFail("\(name): the look for 「取り消す」 (\(Ids.toastAction)) of the toast 「\(message)」 threw (\(why); \(times(now, "it")); "
                        + "\(seenText())); not pressed")
                return nil
            }
            let ended = Date()
            words = Self.snapshotNode(in: tree) { $0.label == message } != nil
            book = Self.snapshotNode(in: tree) { $0.identifier == Ids.state }.map { EventBook(raw: $0.label) }
            if let button = Self.snapshotNode(in: tree, where: { $0.identifier == Ids.toastAction }) {
                let frame = button.frame
                paperBottom = Self.snapshotNode(in: tree) { $0.identifier == Ids.canvas }?.frame.maxY
                let still = previous.map { Self.alike($0, frame) } ?? false
                let coming = paperBottom.map { !(frame.maxY <= $0 + Self.toastStill) } ?? false
                seen.append("look \(looks) \(text(frame))")
                log("\(name): look \(looks) (began \(seconds(looked.timeIntervalSince(returned))), ended \(seconds(ended.timeIntervalSince(returned))) "
                    + "after \(action) returned): 「取り消す」 at \(text(frame)), the paper's bottom \(paperBottom.map { number($0) } ?? "-")"
                    + (coming ? ", below it (still coming)" : still ? ", where the look before saw it" : previous == nil ? "" : ", moved since the look before"))
                if still && !coming {
                    let target = CGPoint(x: frame.midX, y: frame.midY)
                    let step = tapAt(app, Ids.toastAction, frame: frame, since: since, came: "the toast came", name)
                    let tapped = Date()
                    log("\(name): the look for 「取り消す」 (look \(looks)) began \(seconds(looked.timeIntervalSince(returned))) and ended "
                        + "\(seconds(ended.timeIntervalSince(returned))) after \(action) returned (\(seconds(ended.timeIntervalSince(since))) after the toast "
                        + "came at most): the toast 「\(message)」 \(words ? "with it" : "NOT with it"), events.state \(book.map { "count=\($0.count)" } ?? "missing")")
                    guard case .tapped(_, _) = step else {
                        keepScreenshot(app, "\(name) — 取り消す with no frame")
                        XCTFail("\(name): 「取り消す」 (\(Ids.toastAction)) of the toast 「\(message)」 has no frame to press (\(text(frame)); "
                                + "\(times(ended, "the look that found it")); \(seenText())); not pressed")
                        return nil
                    }
                    return ToastTap(words: words, book: book,
                                    place: "pressed at \(text(target)), the middle of look \(looks)'s frame; \(seenText())",
                                    when: times(tapped, "the tap"))
                }
                previous = frame
            } else {
                if previous != nil {
                    log("\(name): look \(looks) (ended \(seconds(ended.timeIntervalSince(returned))) after \(action) returned): no 「取り消す」 (the look before had it)")
                }
                previous = nil
            }
            let now = Date()
            if now >= deadline && (previous == nil || now >= lastLookBy) { break }
            Thread.sleep(forTimeInterval: Self.toastLookGap)
        }
        let now = Date()
        guard seen.isEmpty else {
            keepScreenshot(app, "\(name) — 取り消す did not stand still")
            XCTFail("\(name): 「取り消す」 (\(Ids.toastAction)) of the toast 「\(message)」 was not seen at one place in two looks in a row, inside the "
                    + "paper (\(seenText())\(previous == nil ? "; not in the last look" : ""); \(times(now, "the last look")); "
                    + "the toast's words \(words ? "up" : "not up") at the last look; book \(book?.raw ?? "-")); not pressed")
            return nil
        }
        keepScreenshot(app, "\(name) — no 取り消す")
        XCTFail("\(name): no 「取り消す」 (\(Ids.toastAction)) of the toast 「\(message)」 to press (\(looks) looks of the app; \(times(now, "the last look")); "
                + "the toast's words \(words ? "up without it" : "not up either"); book \(book?.raw ?? "-"); probe \(probe(app)?.raw ?? "-"))")
        return nil
    }

    /// Two frames of 「取り消す」 alike (`pressToastAction`): each of x, y, width and height within `toastStill`.
    private static func alike(_ a: CGRect, _ b: CGRect) -> Bool {
        abs(a.minX - b.minX) <= toastStill && abs(a.minY - b.minY) <= toastStill
            && abs(a.width - b.width) <= toastStill && abs(a.height - b.height) <= toastStill
    }

    /// What `menuAndTap` and `tapMenuButton` met.
    private enum MenuStep {
        /// No menu within 5 s (`menuAndTap` only).
        case none
        /// Not tapped: the menu was seen without one of its three buttons, or the button was not there at its look (why, for
        /// the log and the failure's words, with the look's error), and how long its menu can have lived then (s).
        case missed(String, most: TimeInterval)
        /// Tapped at its place: when the tap began, and how long its menu can have lived when the tap ended (s).
        case tapped(began: Date, most: TimeInterval)
    }

    /// A button of a menu that goes by itself (the menu's 10 s, §3.5; 「ここに予定を作る」's 5 s, §3.6) pressed at once: one look
    /// (`snapshot()`, which throws for an element not there instead of recording a failure the test cannot take back, as
    /// `frame` and `tap()` do) and a tap at the middle of its frame. A coordinate's tap does not look for the element again
    /// (run 47202719093's 「複製」 tap spent 1.47 s in that look); its own check for interrupting elements of the application
    /// stays (0.03–0.2 s in that run's log). `since`: the earliest its menu can have come (the press's start and hold, or
    /// the start of the tap that made it), so `most` is the longest it can have lived. A look that throws is logged with its
    /// error and how long it took, and the error goes into `missed`'s words: "No matches found …" (not there) and a runner's
    /// time-out ("Timed out while evaluating UI query", a look of 30 s and more) read apart in the log. A tap that reaches the
    /// app after the menu went is no tap of the menu (`menuChose` drops it, or it falls on the paper at the button's place:
    /// on the iPhone it may leave a dot); the caller reads what it did. Never `.none`.
    private func tapMenuButton(_ app: XCUIApplication, _ identifier: String, since: Date, _ name: String) -> MenuStep {
        let looked = Date()
        let frame: CGRect
        do {
            frame = try element(app, identifier).snapshot().frame
        } catch {
            let most = Date().timeIntervalSince(since)
            let look = "the look took \(seconds(Date().timeIntervalSince(looked))) and threw \(errorText(error))"
            log("\(name): 「\(identifier)」 is gone at the tap (\(seconds(most)) after it came at most; \(look))")
            return .missed("「\(identifier)」 gone at the tap, \(seconds(most)) after it came at most (\(look))", most: most)
        }
        if let probe = MenuProbe.current {
            // r151-alt-menu2 only (never merged): one line a test with the part, then the part's button (`delayed`) held back
            // MenuProbe.delay after its look, once a test, so that its tap comes after the menu's 10 s (V1's 8.85 s look).
            // "Once a test" is once a run of it: each iteration of -test-iterations has its own XCTestRun, so the flags are
            // cleared when the run is another (whether or not XCTest makes a new instance for each iteration).
            let run = testRun
            if run !== menuProbeRun {
                menuProbeRun = run
                menuProbeAnnounced = false
                menuProbeDelayDone = false
            }
            if !menuProbeAnnounced {
                menuProbeAnnounced = true
                log("\(name): event menu probe (r151-alt-menu2): part \(probe.part), MENU_PROBE \"\(probe.raw)\": the delayed button "
                    + "\(probe.delayed ?? "none"), 0k-50 \(probe.fix ? "on" : "off")")
            }
            if probe.delayed == identifier, !menuProbeDelayDone {
                menuProbeDelayDone = true
                log("\(name): event menu probe (r151-alt-menu2): part \(probe.part): 「\(identifier)」 found at \(text(frame)) "
                    + "\(seconds(Date().timeIntervalSince(since))) after it came at most; waiting \(seconds(MenuProbe.delay)) before its tap")
                Thread.sleep(forTimeInterval: MenuProbe.delay)
            }
        }
        return tapAt(app, identifier, frame: frame, since: since, name)
    }

    /// `identifier`'s button tapped at the middle of `frame`, the frame of the look just made (`tapMenuButton`'s, for
    /// 「ここに予定を作る」 the look that saw it after its press, `createHereLook`, for a toast's 「取り消す」 the later of the two
    /// snapshots of the app that saw it at one place, `pressToastAction`), with no look of its own: `missed` when that frame
    /// cannot be pressed (not finite, or empty), else `tapped`. Its log line is the same for every button; `came` names what
    /// `since` is the earliest of ("its menu came" for the menus and 「ここに予定を作る」, as before; "the toast came").
    private func tapAt(_ app: XCUIApplication, _ identifier: String, frame: CGRect, since: Date, came: String = "its menu came",
                       _ name: String) -> MenuStep {
        guard frame.minX.isFinite, frame.minY.isFinite, frame.width > 0, frame.height > 0 else {
            let most = Date().timeIntervalSince(since)
            log("\(name): 「\(identifier)」 has no frame at the tap (\(text(frame)), \(seconds(most)) after it came at most)")
            return .missed("「\(identifier)」 with no frame at the tap (\(text(frame))), \(seconds(most)) after it came at most", most: most)
        }
        let target = CGPoint(x: frame.midX, y: frame.midY)
        let began = Date()
        coordinate(app, target).tap()
        let most = Date().timeIntervalSince(since)
        log("\(name): pressed 「\(identifier)」 at \(text(target)) (the tap began \(seconds(began.timeIntervalSince(since))) and ended "
            + "\(seconds(most)) after \(came) at most)")
        return .tapped(began: began, most: most)
    }

    /// The menu's three buttons, whose identifiers `menuItemsNow` counts.
    private static let menuIds = [Ids.menuOpen, Ids.menuDuplicate, Ids.menuDelete]

    /// How many of the menu's buttons 「開く」「複製」「削除」 are on the screen now, in one query (`count`: one walk of the whole
    /// tree, about twice a `firstMatch` look that finds its element early [estimate from run 47202719093's app output], in
    /// place of three looks). Each identifier is on one button (the app's output of that run: the menu's `Other` holds the
    /// three buttons, each with its image and its text, which carry no such identifier), so 3 is the whole menu.
    private func menuItemsNow(_ app: XCUIApplication) -> Int {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier IN %@", Self.menuIds)).count
    }

    /// A menu let go in place and its button `identifier` pressed at once, the same for every menu of these tests: the menu
    /// seen within 5 s (`menuItemsNow`, looked at at once, then every 0.3 s and once more after the deadline, as `appears`),
    /// its three buttons counted in that same look, then `tapMenuButton`. Before the tap two looks, not three or five
    /// (`waitForMenu`'s three until run 47202719093's fix, the month's `frame` and `exists` too). A menu seen with fewer than
    /// three buttons is not tapped: `missed`, which the caller reads as late (its 10 s can have run out: it went at the look)
    /// when `most` is `menuLife - menuLifeMargin` or more, else as a failure (a menu without one of its buttons, §3.5).
    private func menuAndTap(_ app: XCUIApplication, _ identifier: String, since: Date, _ name: String) -> MenuStep {
        let deadline = Date().addingTimeInterval(5)
        var items = 0
        while true {
            items = menuItemsNow(app)
            if items > 0 || Date() >= deadline { break }
            Thread.sleep(forTimeInterval: 0.3)
        }
        guard items > 0 else { return .none }
        guard items <= Self.menuIds.count else {
            // More than the three: not a menu going (review of 7dc0361, N3). A fail whatever the time (most 0: never late).
            log("\(name): the menu has \(items) buttons, more than its \(Self.menuIds.count) 「開く」「複製」「削除」")
            return .missed("the menu had \(items) buttons, more than its \(Self.menuIds.count) 「開く」「複製」「削除」", most: 0)
        }
        guard items == Self.menuIds.count else {
            let most = Date().timeIntervalSince(since)
            log("\(name): the menu has \(items) of its \(Self.menuIds.count) buttons 「開く」「複製」「削除」 at its look (\(seconds(most)) after it came at most)")
            return .missed("the menu had \(items) of its \(Self.menuIds.count) buttons 「開く」「複製」「削除」 at its look, \(seconds(most)) after it came at most",
                           most: most)
        }
        return tapMenuButton(app, identifier, since: since, name)
    }

    /// An error of XCTest on one line: its domain, code and words (the words of a failed look can run over lines).
    private func errorText(_ error: Error) -> String {
        let error = error as NSError
        let words = error.localizedDescription.split(whereSeparator: \.isNewline).joined(separator: " ")
        return "\(error.domain) \(error.code): \(words)"
    }

    /// The failures recorded in this test so far, XCTest's own (a query that timed out, «Timed out while evaluating UI query»)
    /// included: a retry after a late tap is made only when none came meanwhile, so such a failure stands alone (§8.1).
    private var recordedFailures: Int { testRun?.totalFailureCount ?? 0 }

    /// Before a second press (the menu, read-only, month, band and create-here tests): true when no failure was recorded since
    /// `before` (`recordedFailures`, taken before the first press, after which these tests assert nothing of their own until
    /// here, or with the test's own failures counted in: the menu test's toast before the copy's 「削除」). Otherwise one line
    /// says why the test stops here with XCTest's failure alone, and false.
    private func noFailureSince(_ before: Int, late: String, _ name: String) -> Bool {
        let now = recordedFailures
        guard now == before else {
            log("\(name): XCTest recorded a failure meanwhile (\(before) → \(now) failures; \(late)); not pressed again")
            return false
        }
        return true
    }

    /// No menu (its 「開く」) after a press that moved (§3.8; the month test's step 1): ONE `exists`, as at 1191127, made before
    /// the book is read (1.5 s after the press returned, well inside the 10 s a menu would live). Run 47202719093's iPad (job
    /// 144656218126, 63b2f04's :603 then :517) met a stalling runner at this look ("Failed to get matching snapshots: Timed out
    /// while evaluating UI query."): such a stall fails here in XCTest's own words, as before (a runner's kind, 0i-27: a real
    /// fail until the same code passes once). A second look after a stall is not made: it would come after the 10 s, when a
    /// wrong menu would be gone, and would pass for nothing (review of 7dc0361, M1).
    private func checkNoMenu(_ app: XCUIApplication, _ message: String, _ name: String, since returned: Date) {
        let looked = Date()
        let there = element(app, Ids.menuOpen).exists
        log("\(name): the look for a menu after the press that moved: \(there ? "a menu" : "no menu") (it took \(seconds(Date().timeIntervalSince(looked))), \(seconds(Date().timeIntervalSince(returned))) after the press returned)")
        XCTAssertFalse(there, message)
    }

    /// What the month test's press in place and its 「開く」 brought (`pressInPlaceAndOpen`).
    private enum OpenAnswer {
        /// The edit sheet 「予定を編集」 of the pressed event (`sheetStarts` shown).
        case sheet
        /// The menu went before the tap, 10 s or more after the lift at most (§3.5): pressed for once more, after
        /// `stillAsBefore`. Why, for the log; `tapped`: 「開く」's place was tapped (the tap met no menu and fell on the paper).
        case late(String, tapped: Bool)
        /// A real failure: no menu, a menu gone sooner than 10 s after the lift could explain, a tap that met the menu and
        /// opened no sheet, or a sheet of another event. The failure's words.
        case failed(String)
    }

    /// The month test's press in place and 「開く」 (the toasts' 「取り消す」 go through `pressToastAction`): `point` pressed for `hold`
    /// s, the menu and 「開く」 pressed at once (`menuAndTap`, as every menu of these tests), before any screenshot or read (the
    /// test's comment).
    ///
    /// The finger went down after `pressStart` and stayed `hold` s, and the menu's 10 s begin when the app takes the lift
    /// (`pressEnded`'s `startSelectionTimer`), so the time since `pressStart + hold` is the most the menu can have lived.
    /// Before run 47202719093's fix this made five looks before the tap (`waitForMenu`'s three, 「開く」's `frame`, which
    /// records "No matches found" for a menu gone meanwhile as run 46983979631 :924's tap did, and `exists`); now two, the
    /// count of the menu's buttons and 「開く」's `snapshot()`, which throws instead of recording. The tap at its place does
    /// not look for the element again; its own idle wait and check for interrupting elements (0.1–0.6 s in run 46983979631's
    /// log) still come before its touch, so a menu at its end can go before the touch: read after the tap, below. A query
    /// that times out ("Timed out while evaluating UI query") is recorded by XCTest itself and is never retried (run
    /// 46983973780's :946, a read of the canvas; the caller's `noFailureSince`).
    ///
    /// 「開く」 gone at its look, or the menu seen without one of its three buttons: `late` when the menu can have lived its 10 s
    /// (less `menuLifeMargin`), else `failed` (§3.5).
    /// After the tap: the edit sheet within 10 s is `sheet` only when it shows `sheetStarts` (`sheetShows`), the pressed
    /// event's start; any other sheet is `failed`. A tap that reaches the app after the menu went is no tap of the menu: the
    /// app clears nothing (`EventDragController.tap(on:)` answers false with no menu) and `handleTap` takes it at 「開く」's
    /// place on the paper, above the chip (`SelectionMenuView.placement`): a chip or a bar there opens that event's edit
    /// sheet under the same title (on the iPad's month 締切's bar lies about there [estimate]), a date opens the day page
    /// (on the iPhone's month 10/6's 192 × 24 date frame, run 46983979631's photo of the menu). Without a sheet, with the
    /// menu gone: `late` (`tapped`) when the tap ended 10 s or more after the lift at most, else `failed`; with the menu
    /// still up, `failed`. The day page is no sheet and no menu, so the caller checks the screen before it presses again
    /// (`stillAsBefore`); on the iPhone a tap that fell on the paper may leave its dot (`checkInkStays` then fails).
    private func pressInPlaceAndOpen(_ app: XCUIApplication, at point: CGPoint, hold: TimeInterval,
                                     sheetStarts: (hour: Int, minute: Int), _ name: String) -> OpenAnswer {
        let pressStart = Date()
        press(app, at: point, for: hold, name)
        let lift = pressStart.addingTimeInterval(hold)
        let shortest = Self.menuLife - Self.menuLifeMargin
        let most: TimeInterval
        switch menuAndTap(app, Ids.menuOpen, since: lift, name) {
        case .none:
            keepScreenshot(app, "\(name) — no menu")
            return .failed("a chip let go in place showed no menu 「開く」「複製」「削除」")
        case .missed(let why, let missedAt):
            guard missedAt >= shortest else {
                keepScreenshot(app, "\(name) — 「開く」 gone early")
                return .failed("\(why) (< \(seconds(Self.menuLife)), §3.5)")
            }
            return .late(why, tapped: false)
        case .tapped(_, let tapEnded):
            most = tapEnded
        }
        if sheetUp(app, Words.editTitle, timeout: 10) {
            let clock = String(format: "%d:%02d", sheetStarts.hour, sheetStarts.minute)
            guard sheetShows(app, hour: sheetStarts.hour, minute: sheetStarts.minute) else {
                keepScreenshot(app, "\(name) — another event's sheet")
                return .failed(most >= shortest
                    ? "the 「開く」 tap ended \(seconds(most)) after the lift at most and fell on the paper (another event's sheet: no \(clock))"
                    : "the sheet after 「開く」 is not the pressed event's (no \(clock)), the tap ended \(seconds(most)) after the lift at most "
                        + "(< \(seconds(Self.menuLife)): its menu was up then unless it went early, §3.5)")
            }
            return .sheet
        }
        let menuUp = element(app, Ids.menuOpen).exists
        log("\(name): no sheet 「\(Words.editTitle)」 within 10 s of the tap; the menu \(menuUp ? "still up" : "gone")")
        guard menuUp || most < shortest else {
            return .late("neither the sheet nor the menu after a tap that ended \(seconds(most)) after the lift at most", tapped: true)
        }
        keepScreenshot(app, "\(name) — no sheet")
        return .failed("no sheet 「\(Words.editTitle)」 after 「開く」 pressed \(seconds(most)) after the lift at most ("
                       + (menuUp ? "its menu still up)" : "< \(seconds(Self.menuLife)): its menu was up then unless it went early, §3.5)"))
    }

    /// Before a second press after a late tap (the month test's `late`, the menu and read-only tests'): the screen is still
    /// `before` (settled before the press in place). No edit sheet; settled again on its path (`joined`, `settled`) with the
    /// same `kind`, `focus` and `origin` in `span.state` (the month m1-2026-10 on one page, the week w-2026-10-05) and the
    /// same probe page; the same canvas frame, zoom and offset (the press's point holds); the book is `book` (the start's,
    /// or the copy's). A tap at `button`'s place that met no menu (`tapped`) fell on the paper there (`pressInPlaceAndOpen`,
    /// `tapMenuButton`): on the month's date it opened the day page, where the same point is no chip. Never presses: fails
    /// (with a screenshot) and gives false otherwise. The probe's `pk` and `ink` are only logged (on the iPhone the tap's
    /// dot may stay; `checkInkStays` reads them at the end). `page` names the page in the words (the month's are as before).
    /// 1.5.1 0k-50 (docs/R1_5_1.md L53, its second form L54): after such a tap, PencilKit's own edit menu is closed first when
    /// it came (`closePencilKitMenu`, a tap on the bar's free place below the paper), and the checks below are read after that,
    /// the sheet's again.
    private func stillAsBefore(_ app: XCUIApplication, as before: EventDragScreen, book: String, tapped: Bool, at button: String = Words.open,
                               joined: Bool = false, page: String = "month", _ name: String) -> Bool {
        let what = tapped ? "the tap at 「\(button)」's place" : "attempt 1"
        guard !sheetIsUp(app, Words.editTitle) else {
            keepScreenshot(app, "\(name) — a sheet before the second press")
            XCTFail("\(name): \(what) left an edit sheet 「\(Words.editTitle)」 up; not pressed again")
            return false
        }
        if tapped {
            switch closePencilKitMenu(app, after: what, paper: before.probe.frame, name) {
            case .none:
                break
            case .stayed:
                return false
            case .closed:
                guard !sheetIsUp(app, Words.editTitle) else {
                    keepScreenshot(app, "\(name) — a sheet before the second press")
                    XCTFail("\(name): \(what) left an edit sheet 「\(Words.editTitle)」 up; not pressed again")
                    return false
                }
            }
        }
        guard let now = settled(app, joined: joined, "\(name): before the second press") else { return false }
        guard ["kind", "focus", "origin"].allSatisfy({ now.state[$0] == before.state[$0] }), now.probe.page == before.probe.page else {
            keepScreenshot(app, "\(name) — left the \(page) page")
            XCTFail("\(name): \(what) left the \(page) page (span.state \(now.stateRaw); probe page \(now.probe.page); before: "
                    + "span.state \(before.stateRaw), probe page \(before.probe.page)); not pressed again")
            return false
        }
        guard now.probe.frame == before.probe.frame, now.probe.zoom == before.probe.zoom, now.probe.offset == before.probe.offset else {
            keepScreenshot(app, "\(name) — the paper moved")
            XCTFail("\(name): after \(what) the \(page)'s paper is not as before (canvas \(text(now.probe.frame)) zoom \(now.probe.values["zoom"] ?? "?") "
                    + "ox \(number(now.probe.offset.x)) oy \(number(now.probe.offset.y)); before: canvas \(text(before.probe.frame)) zoom "
                    + "\(before.probe.values["zoom"] ?? "?") ox \(number(before.probe.offset.x)) oy \(number(before.probe.offset.y))); not pressed again")
            return false
        }
        guard now.book.raw == book else {
            XCTFail("\(name): \(what) changed the book (book \(now.book.raw)); not pressed again")
            return false
        }
        log("\(name): still on the \(page) as before attempt 1 (span.state \(now.stateRaw); pk \(before.probe.pk) → \(now.probe.pk), "
            + "ink \(before.probe.ink) → \(now.probe.ink)); pressed again")
        return true
    }

    /// What `closePencilKitMenu` met.
    private enum PencilKitMenu {
        /// No row of PencilKit's own edit menu within the look.
        case none
        /// It was there, and one tap on the bar's free place closed it.
        case closed
        /// It was there and is still there (or there was no free place on the bar to tap, or 「指でも書く」 read otherwise after
        /// the tap): failed, not pressed again.
        case stayed
    }

    /// 1.5.1 0k-50 (docs/R1_5_1.md L53; run 48500259686's iPad, :365): a tap that met no menu fell on the paper at its button's
    /// place, about 54 pt above the press point, and on the iPad (「指でも書く」 off) PencilKit answered it with its own edit menu
    /// 「すべてを選択」「空白を挿入」 about 20 pt below the tap, over the press point, about 6 s after the tap on that stalling runner:
    /// attempt 2's press went to 「すべてを選択」 and no menu of ours came. So before `stillAsBefore` reads the screen, its rows are
    /// looked for as `noPencilKitMenu` does (the same four labels among all elements, `waitForExistence`, here 3 s; the callers
    /// have already spent 1.5–10 s since the tap). None: one line, `none`. There: its row's label and frame (one snapshot), a
    /// screenshot, then ONE tap on the bottom bar's free place, and the rows looked for every 0.3 s for 5 s (once more after
    /// that): gone, 「指でも書く」 read once more (a snapshot, which throws instead of recording a failure) and the same value as
    /// before the tap, one line and `closed`; still there, no free place to tap, 「指でも書く」 another value or not read, a
    /// failure in its own words and `stayed`.
    /// The place (0k-50's second form, L54): the first trial of 0k-50 (run 48566405559) closed the menu 7 times of 7 with a tap
    /// on the page title (about (32, 60)), and every time the paper then scrolled to its top about 0.2 s later (oy 496 → 0 on
    /// the joined week, 525.5 → 0 on one page; frame, zoom and ox the same), as the system's scroll to the top does. So no place
    /// in the top band. The bar's row is below the paper, far from it: between the end of 「指でも書く」 (the last item of its
    /// scrolling row) and the start of 「動かす」 (`toolbar.move`, outside the row), at the toggle's middle height
    /// (`freePlaceOnTheBar`, the frames read at the tap): an empty part of the row's horizontal `ScrollView`, which answers a tap
    /// with nothing (ToolbarView's only gesture is the colour dots' long press), `barGap` or more from each of the two, `barRoom`
    /// or more below the paper (`paper`, the canvas frame `stillAsBefore` read before attempt 1) and `barRoom` or more off the
    /// menu's row. No such place: no tap and `stayed`. The tap's neighbours change things when touched (the switch writes the
    /// finger setting; 「動かす」 opens its choice of edges), hence the switch read again. On the iPhone (「指でも書く」 on) the
    /// tap draws instead and no such menu is expected; its bar scrolls and has no 「動かす」, so there it is `stayed` with no tap.
    private func closePencilKitMenu(_ app: XCUIApplication, after what: String, paper: CGRect, _ name: String) -> PencilKitMenu {
        let labels = ["すべてを選択", "空白を挿入", "Select All", "Insert Space"]
        let row = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
        let started = Date()
        guard row.waitForExistence(timeout: 3) else {
            log("\(name): no PencilKit menu after \(what) (looked for \(seconds(Date().timeIntervalSince(started))))")
            return .none
        }
        let came = Date().timeIntervalSince(started)
        var label = "?"
        let menu: Result<CGRect, Error>
        do {
            let shot = try row.snapshot()
            label = shot.label
            menu = .success(shot.frame)
        } catch {
            menu = .failure(error)
        }
        keepScreenshot(app, "\(name) — PencilKit's menu before attempt 2")
        let stayed = "\(name): PencilKit's own menu stayed over the press point after a late tap; not pressed again"
        let seen = "「\(label)」 after \(what), seen after \(seconds(came))"
        let place = freePlaceOnTheBar(app, paper: paper, menu: menu)
        guard let point = place.point else {
            XCTFail("\(stayed) (\(seen); \(place.why))")
            return .stayed
        }
        coordinate(app, point).tap()
        let tapped = Date()
        let deadline = tapped.addingTimeInterval(5)
        var gone = false
        while true {
            if !row.exists { gone = true; break }
            if Date() >= deadline { break }
            Thread.sleep(forTimeInterval: 0.3)
        }
        let bar = "a tap on the bar between 「\(Self.fingerToggle)」 and 「\(Self.moveButton)」 at \(text(point))"
        guard gone else {
            keepScreenshot(app, "\(name) — PencilKit's menu stayed")
            XCTFail("\(stayed) (\(seen); still there \(seconds(Date().timeIntervalSince(tapped))) after \(bar))")
            return .stayed
        }
        let goneAfter = seconds(Date().timeIntervalSince(tapped))
        let fingerNow: String
        do {
            fingerNow = valueText(try textElement(app, Self.fingerToggle).snapshot())
        } catch {
            keepScreenshot(app, "\(name) — 「\(Self.fingerToggle)」 after the closing tap")
            XCTFail("\(stayed) (\(seen); gone \(goneAfter) after \(bar), but 「\(Self.fingerToggle)」 could not be read again: "
                    + "\(errorText(error)))")
            return .stayed
        }
        guard fingerNow == place.finger else {
            keepScreenshot(app, "\(name) — 「\(Self.fingerToggle)」 after the closing tap")
            XCTFail("\(stayed) (\(seen); gone \(goneAfter) after \(bar), but 「\(Self.fingerToggle)」 reads \(fingerNow) now, "
                    + "\(place.finger) before the tap)")
            return .stayed
        }
        log("\(name): closed PencilKit's own menu before attempt 2 (\(seen); \(bar); gone \(goneAfter) after it)")
        return .closed
    }

    /// What `freePlaceOnTheBar` read: the closing tap's point, or nil and why in words; 「指でも書く」's value (`valueText`: the
    /// switch's "0" or "1") and the frames of 「指でも書く」 and 「動かす」, as read for the point ("" and `.null` when not read).
    private struct BarPlace {
        var point: CGPoint?
        var why = ""
        var finger = ""
        var fingerFrame = CGRect.null
        var moveFrame = CGRect.null
    }

    /// The closing tap's place (`closePencilKitMenu`): on the iPad, the middle of the gap between the end of 「指でも書く」 and the
    /// start of 「動かす」 (`toolbar.move`) at the toggle's middle height, both read now (snapshots, which throw instead of
    /// recording a failure), when all of these hold, in this order: both frames are wider than 0; the gap is `barGap` × 2 (40
    /// pt) or more; the two are on one row (middles within `barRoom`); the point lies `barRoom` or more below `paper`;
    /// 「指でも書く」 has a value; and the point is outside PencilKit's menu row (`menu`, its frame read when it was seen) grown by
    /// `barRoom` on each side. `menu` nil: no menu is up (the trial's part inert); a menu whose frame was not read gives no
    /// point. Else no point, and why in words: an iPhone; the menu's frame not read, or a look that threw, with its error; the
    /// first condition that failed, with the frames.
    private func freePlaceOnTheBar(_ app: XCUIApplication, paper: CGRect, menu: Result<CGRect, Error>?) -> BarPlace {
        guard UIDevice.current.userInterfaceIdiom == .pad else {
            return BarPlace(why: "on the iPhone 「指でも書く」 is on: no such menu is expected and the bar has no free place to tap")
        }
        let keepOff: CGRect?
        switch menu {
        case nil:
            keepOff = nil
        case .success(let frame)?:
            keepOff = frame
        case .failure(let error)?:
            return BarPlace(why: "no frame of PencilKit's menu row to keep the tap off: \(errorText(error))")
        }
        let fingerShot: XCUIElementSnapshot
        let move: CGRect
        do {
            fingerShot = try textElement(app, Self.fingerToggle).snapshot()
            move = try element(app, Self.moveButton).snapshot().frame
        } catch {
            return BarPlace(why: "no 「\(Self.fingerToggle)」 or 「\(Self.moveButton)」 on the bar to tap between: \(errorText(error))")
        }
        let finger = fingerShot.frame
        var place = BarPlace(finger: valueText(fingerShot), fingerFrame: finger, moveFrame: move)
        let point = CGPoint(x: (finger.maxX + move.minX) / 2, y: finger.midY)
        let gap = move.minX - finger.maxX
        let apart = abs(move.midY - finger.midY)
        let below = point.y - paper.maxY
        let problem: String?
        if !(finger.width > 0 && move.width > 0) {
            problem = "a frame with no width"
        } else if !(gap >= 2 * Self.barGap) {
            problem = "the gap between them is \(number(gap)) pt, less than \(number(2 * Self.barGap))"
        } else if !(apart <= Self.barRoom) {
            problem = "not on one row (their middles \(number(apart)) pt apart, more than \(number(Self.barRoom)))"
        } else if !(below >= Self.barRoom) {
            problem = "the point \(text(point)) is \(number(below)) pt below the paper, less than \(number(Self.barRoom))"
        } else if place.finger == "-" {
            problem = "「\(Self.fingerToggle)」 has no value to read again after the tap"
        } else if let keepOff, !(keepOff.minX.isFinite && keepOff.minY.isFinite && keepOff.width.isFinite && keepOff.height.isFinite) {
            problem = "PencilKit's menu row has no frame to keep the tap off (\(text(keepOff)))"
        } else if let keepOff, keepOff.insetBy(dx: -Self.barRoom, dy: -Self.barRoom).contains(point) {
            problem = "the point \(text(point)) is within \(number(Self.barRoom)) pt of PencilKit's menu row \(text(keepOff))"
        } else {
            problem = nil
        }
        if let problem {
            place.why = "no free place on the bar to tap: \(problem) (「\(Self.fingerToggle)」 \(text(finger)), 「\(Self.moveButton)」 "
                + "\(text(move)), the paper \(text(paper)))"
            return place
        }
        place.point = point
        return place
    }

    /// An element's accessibility value in words (a switch's "0" or "1"); "-" for none.
    private func valueText(_ snapshot: XCUIElementSnapshot) -> String {
        snapshot.value.map { "\($0)" } ?? "-"
    }

    /// The bar's 「指でも書く」 (`toolbar.fingerToggle`, a Toggle; the last item of the bar's scrolling row).
    private static let fingerToggle = "指でも書く"
    /// The bar's 「動かす」 (`PaletteMoveButtonView.identifier`; outside the scrolling row, after its divider; iPad only).
    private static let moveButton = "toolbar.move"
    /// The least room (pt) between the closing tap and the paper's bottom, and around PencilKit's menu row; also how far
    /// apart the middles of 「指でも書く」 and 「動かす」 may be on one row.
    private static let barRoom: CGFloat = 12
    /// The least room (pt) between the closing tap and each of 「指でも書く」 and 「動かす」 (L54: a finger's touch may land a
    /// little outside a button's frame), so their gap is twice this or more.
    private static let barGap: CGFloat = 20

    // MARK: - Reading the screen

    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func textElement(_ app: XCUIApplication, _ label: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", label)).firstMatch
    }

    private func stateText(_ app: XCUIApplication) -> String {
        let state = element(app, Ids.spanState)
        return state.exists ? state.label : "-"
    }

    private func probe(_ app: XCUIApplication) -> EventDragProbe? {
        let canvas = element(app, Ids.canvas)
        guard canvas.exists, let raw = canvas.value as? String else { return nil }
        let probe = EventDragProbe(raw: raw, frame: canvas.frame)
        return probe.isReady ? probe : nil
    }

    /// The probe, `span.state` and `events.state` now; nil while one is missing.
    private func read(_ app: XCUIApplication) -> EventDragScreen? {
        guard let probe = probe(app) else { return nil }
        let state = element(app, Ids.spanState)
        let book = element(app, Ids.state)
        guard state.exists, book.exists else { return nil }
        return EventDragScreen(probe: probe, stateRaw: state.label, book: EventBook(raw: book.label))
    }

    /// `events.state` alone now (two queries; `read` makes seven, the probe's three and `span.state`'s two too); nil while it
    /// is missing.
    private func bookNow(_ app: XCUIApplication) -> EventBook? {
        let book = element(app, Ids.state)
        return book.exists ? EventBook(raw: book.label) : nil
    }

    /// Polls every 0.3 s until `until` holds on the book (`bookNow`: inside a menu's 10 s or a toast's 20 s a read is two
    /// queries, not seven). The deadline is `timeout` s; it reads once more after it, at least 4 reads in all. nil (logged)
    /// otherwise.
    private func waitForBook(_ app: XCUIApplication, timeout: TimeInterval, _ what: String, until: (EventBook) -> Bool) -> EventBook? {
        let deadline = Date().addingTimeInterval(timeout)
        var last: EventBook?
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            if let now = bookNow(app) {
                last = now
                if until(now) { return now }
            }
            if pastDeadline, count >= 4 { break }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(what): not within \(seconds(timeout)) and \(count) reads; events.state \(last?.raw ?? "-")")
        return nil
    }

    /// Polls every 0.3 s until `until` holds on the probe; the same counting as `waitForBook`.
    private func waitForProbe(_ app: XCUIApplication, timeout: TimeInterval, _ what: String, until: (EventDragProbe) -> Bool) -> EventDragProbe? {
        let deadline = Date().addingTimeInterval(timeout)
        var last: EventDragProbe?
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            if let now = probe(app) {
                last = now
                if until(now) { return now }
            }
            if pastDeadline, count >= 4 { break }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(what): not within \(seconds(timeout)) and \(count) reads; probe \(last?.raw ?? "-")")
        return nil
    }

    /// Polls every 0.2 s until the names of the trace's tokens after `mark` satisfy `until`; the deadline is `timeout` s and
    /// it reads once more after it. nil (logged) otherwise.
    private func waitForTrace(_ app: XCUIApplication, after mark: Int, timeout: TimeInterval, _ what: String,
                              until: ([String]) -> Bool) -> EventDragProbe? {
        let deadline = Date().addingTimeInterval(timeout)
        var last: EventDragProbe?
        var count = 0
        while true {
            count += 1
            if let now = probe(app) {
                last = now
                if until(now.tokens(after: mark).map(\.name)) { return now }
            }
            if Date() >= deadline, count >= 2 { break }
            Thread.sleep(forTimeInterval: 0.2)
        }
        log("\(what): not within \(seconds(timeout)) and \(count) reads; trace after the mark \(last.map { tokensText($0, after: mark) } ?? "-")")
        return nil
    }

    /// The canvas's marks after `mark` (the lead's table): every name of `expect` there, none of `absent`, and each `EP` and
    /// `ED` ended by one `EM` or `EPx` (waited for up to 5 s, as the end is noted when the finger lifts).
    private func checkTrace(_ app: XCUIApplication, after mark: Int, _ name: String, expect: [String], absent: [String]) {
        let seen = waitForTrace(app, after: mark, timeout: 5, "\(name): the trace's marks") { names in
            expect.allSatisfy { names.contains($0) } && Self.balanced(names)
        } ?? probe(app)
        let names = seen?.tokens(after: mark).map(\.name) ?? []
        let tokens = seen.map { tokensText($0, after: mark) } ?? "-"
        log("\(name): the trace after the mark: \(tokens)")
        for token in expect {
            XCTAssertTrue(names.contains(token), "\(name): the canvas noted \(token) (\(tokens))")
        }
        for token in absent {
            XCTAssertFalse(names.contains(token), "\(name): the canvas did not note \(token) (\(tokens))")
        }
        XCTAssertTrue(Self.balanced(names), "\(name): each EP and ED has one EM or EPx (\(tokens))")
    }

    /// `EP` + `ED` == `EM` + `EPx` (one end for every gesture begun, §2.1).
    private static func balanced(_ names: [String]) -> Bool {
        names.filter { $0 == "EP" || $0 == "ED" }.count == names.filter { $0 == "EM" || $0 == "EPx" }.count
    }

    /// §3.7 on the iPhone: after the finger's lift (`Uf`) and PencilKit's End (`E`) after `mark` (E at most 5 s more; without
    /// it the reads go on and the line says so), `pk` and `ink` read 1 s and 3 s later are `before`'s plus `delta`.
    private func checkInkStays(_ app: XCUIApplication, before: EventDragProbe, mark: Int, delta: Int, _ name: String) {
        let lifted = waitForTrace(app, after: mark, timeout: 10, "\(name): Uf") { $0.contains("Uf") }
        let ended = waitForTrace(app, after: mark, timeout: lifted == nil ? 0 : 5, "\(name): E") { $0.contains("Uf") && $0.contains("E") }
        let anchor = Date()
        Thread.sleep(until: anchor.addingTimeInterval(1))
        let first = probe(app)
        Thread.sleep(until: anchor.addingTimeInterval(3))
        let second = probe(app)
        log("\(name): Uf \(lifted != nil ? "yes" : "no"), E \(ended != nil ? "yes" : "no"); pk \(before.pk) → 1 s \(first?.pk ?? -1), 3 s \(second?.pk ?? -1); "
            + "ink \(before.ink) → 1 s \(first?.ink ?? -1), 3 s \(second?.ink ?? -1)")
        XCTAssertNotNil(lifted, "\(name): the finger's lift (Uf) is in the trace")
        for (label, read) in [("1 s", first), ("3 s", second)] {
            XCTAssertEqual(read?.pk, before.pk + delta, "\(name), \(label) after Uf and E: PencilKit's strokes (pk); no stroke of the press stays")
            XCTAssertEqual(read?.ink, before.ink + delta, "\(name), \(label) after Uf and E: the ledger's live strokes (ink); no stroke of the press stays")
        }
    }

    /// The toast `text` (with 「取り消す」 when `action`) within 5 s. False (failed) otherwise. `seen`: the toast was already on the
    /// screen at a first look right after the action (`toastNow`), so a later look that comes after its 20 s (probe mode,
    /// `ScreenshotMode.probeToastDuration`) does not fail it: run 46999047298 looked 36 s after ↶ (the tap's idle wait 16 s, the
    /// book's reads 20 s) and found no 「元に戻しました」. Only for toasts without 「取り消す」 (`action` false).
    private func checkToast(_ app: XCUIApplication, _ text: String, action: Bool, _ name: String, seen: Bool = false) -> Bool {
        if seen, !action {
            log("\(name): the toast 「\(text)」 was on the screen right after the action")
            return true
        }
        guard appears(textElement(app, text), within: 5) else {
            XCTFail("\(name): no toast 「\(text)」")
            return false
        }
        guard action else { return true }
        guard appears(element(app, Ids.toastAction), within: 3) else {
            XCTFail("\(name): the toast 「\(text)」 has no 「取り消す」 (toast.action)")
            return false
        }
        return true
    }

    /// No row of PencilKit's own edit menu 「すべてを選択」「空白を挿入」 within `timeout` s after a press let go in place (§14.33): either
    /// row (the English "Select All" and "Insert Space" too, should the language differ; the edit menu pages its rows when it has
    /// no room, so one row alone may show) is looked for by its label among all elements, as `textElement` does (XCTest reads the
    /// rows as menu items, D1's iPad app output; any type matches here, and the local type-check's XCTest stand-in has no
    /// `menuItems`). No string of the app is one of the four. It came 1–2.5 s after the lift in run 46932076951, so a check at
    /// once would miss it. The log says how long the look took (a slow snapshot can overrun `timeout`; the selection lasts 10 s
    /// after the lift). A failure keeps a screenshot and does not stop the test.
    private func noPencilKitMenu(_ app: XCUIApplication, within timeout: TimeInterval, _ name: String) {
        let labels = ["すべてを選択", "空白を挿入", "Select All", "Insert Space"]
        let row = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", labels)).firstMatch
        let started = Date()
        guard row.waitForExistence(timeout: timeout) else {
            log("\(name): no PencilKit menu within \(seconds(timeout)) (looked for \(seconds(Date().timeIntervalSince(started))))")
            return
        }
        let came = Date().timeIntervalSince(started)
        keepScreenshot(app, "\(name) — PencilKit's menu")
        XCTFail("\(name): PencilKit's own menu 「すべてを選択」「空白を挿入」 came after the press let go in place (§14.33; 「\(row.label)」 "
                + "after \(seconds(came)))")
    }

    /// A first look for a toast without 「取り消す」 right after the action that shows it (up to 5 s): true when it is on the screen.
    /// Nothing fails here; `checkToast(…, seen:)` looks again later when this one did not see it.
    private func toastNow(_ app: XCUIApplication, _ text: String) -> Bool {
        appears(textElement(app, text), within: 5)
    }

    /// `element` there within `timeout` s: looked at at once, then every 0.3 s, and once more after the deadline. XCTest's
    /// `waitForExistence` makes its first look about 1 s after it is called (run 47202719093: 1.02 s for the menu's 「複製」,
    /// 1.05 s for the toast), a second the menus' 10 s and 「ここに予定を作る」's 5 s cannot spare.
    private func appears(_ element: XCUIElement, within timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            if element.exists { return true }
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    /// What an all-day bar's long press brought.
    private enum BarPressAnswer {
        /// Its `.contextMenu` (a button 「複製」).
        case menu
        /// The edit sheet 「予定を編集」: the press came as a tap (`onBarTap`).
        case sheet
        case neither
    }

    /// The bar's menu (`menu`, its 「複製」) or the edit sheet (`sheetIsUp`) within `timeout` s: read every 0.3 s and once more
    /// after the deadline, the menu first.
    private func barPressAnswer(_ app: XCUIApplication, menu: XCUIElement, timeout: TimeInterval) -> BarPressAnswer {
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            let last = Date() >= deadline
            if menu.exists { return .menu }
            if sheetIsUp(app, Words.editTitle) { return .sheet }
            if last { return .neither }
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    /// The confirmation's 「削除」 (the menu's own has gone): nil within 5 s.
    private func deleteConfirmation(_ app: XCUIApplication) -> XCUIElement? {
        let menu = element(app, Ids.menuDelete)
        let start = Date()
        while menu.exists, Date().timeIntervalSince(start) < 3 {
            Thread.sleep(forTimeInterval: 0.2)
        }
        let button = app.buttons.matching(NSPredicate(format: "label == %@ AND identifier != %@", Words.delete, Ids.menuDelete)).firstMatch
        return button.waitForExistence(timeout: 5) ? button : nil
    }

    /// A button labelled `label` that is enabled and can be pressed, within `timeout` s. One that exists but is not on the
    /// screen is brought there first (`reveal`): on the iPhone the bar's ↶ lies past the right end of the bar's scrolling
    /// row (the tools, the dots, 細中太, then ↶ ↷ and 「指でも書く」; the 402 pt screen shows the tools and two dots), so it
    /// is enabled and in the tree but not hittable until the row is dragged.
    private func enabledButton(_ app: XCUIApplication, label: String, timeout: TimeInterval) -> XCUIElement? {
        let query = app.buttons.matching(NSPredicate(format: "label == %@ AND enabled == true", label))
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            for index in 0..<query.count {
                let button = query.element(boundBy: index)
                guard button.exists else { continue }
                if !button.isHittable { reveal(button, in: app) }
                if button.isHittable { return button }
            }
            Thread.sleep(forTimeInterval: 0.3)
        } while Date() < deadline
        return nil
    }

    /// Drags the bar's row sideways (slowly, held before the lift so it does not coast) until `button` lies in its visible
    /// part, left of 「しまう」 and its 12 pt fade (`ToolbarLogic.Row.fadeWidth`), at most 4 times: ColorPanelUITests' and
    /// EraserAndBelowDayUITests' `reveal`. The drag is on the bar, below the paper: no touch of the canvas, no ink. A button
    /// that already lies there (the iPad's row, which fits) is never dragged for: `enabledButton` waits for it as before.
    private func reveal(_ button: XCUIElement, in app: XCUIApplication) {
        let screen = app.windows.firstMatch.frame
        let collapse = app.buttons[Words.toolbarCollapse]
        for attempt in 1...4 {
            guard button.exists else { return }
            let right = collapse.exists ? collapse.frame.minX - 18 : screen.maxX - 28
            let left = screen.minX + 16
            let frame = button.frame
            if frame.minX >= left, frame.maxX <= right { return }
            let dx = frame.maxX > right ? -min(frame.maxX - right + 24, screen.width * 0.5) : min(left - frame.minX + 24, screen.width * 0.5)
            let startX = dx < 0 ? screen.minX + screen.width * 0.6 : screen.minX + screen.width * 0.2
            coordinate(app, CGPoint(x: startX, y: frame.midY))
                .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: startX + dx, y: frame.midY)),
                       withVelocity: XCUIGestureVelocity(rawValue: 300), thenHoldForDuration: 0.3)
            log("toolbar: moved the row by \(number(dx)) pt for 「\(button.label)」 (attempt \(attempt), it was at \(text(frame)), "
                + "the row ends at \(number(right)))")
        }
    }

    /// The event sheet titled `title` (「予定を追加」, 「予定を編集」) within `timeout` s (`sheetIsUp`).
    private func sheetUp(_ app: XCUIApplication, _ title: String, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !sheetIsUp(app, title) {
            guard Date() < deadline else { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
        return true
    }

    /// The sheet titled `title` is on screen: its navigation bar (`sheetBar`) or the bar's title, a static text labelled so.
    /// Never "any element labelled `title`": the header's 「＋予定」 button is read out 「予定を追加」 (`header.addEvent.spoken`,
    /// the same words as the create sheet's title `event.title.create`) in every header layout of both devices
    /// (`HeaderOrder`), so a label would find it with no sheet up and after the sheet closed. That button has no identifier
    /// and is no static text, so neither of the two finds it. One query for both (`sheetBar`'s predicate or a static text so
    /// labelled, its type read only for an element with that label): with no sheet up it walks the whole tree once, not
    /// twice (run 47202719093's app output: the bar's look about 1,750 lines of XCTest's own log, `staticTexts`' 3,160).
    private func sheetIsUp(_ app: XCUIApplication, _ title: String) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@ OR (label == %@ AND elementType == %@)", title, title,
                                                             NSNumber(value: XCUIElement.ElementType.staticText.rawValue))).firstMatch.exists
    }

    /// The navigation bar of the sheet titled `title`: UIKit gives the bar its title as its accessibility identifier. Found by
    /// `identifier ==` (`matching(identifier:)` would match labels too, and `app.navigationBars` is not in the typecheck's
    /// XCTest stand-in).
    private func sheetBar(_ app: XCUIApplication, _ title: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", title)).firstMatch
    }

    /// A time of the open sheet's date pickers (`H:mm`, or 「H時mm分」), within 3 s (the form's rows may come a moment after
    /// its bar). The screen's own readouts that carry times are left out: `events.state` (with `--screenshot-event-writes`,
    /// always there: every demo event's times, 送別会 2026-10-20T18:00/…T20:00 and 飲み会 …T19:00/…T21:00 among them, so
    /// "18:00" or "19:00" would be found whatever the sheet shows) and the canvas's spoken event names (「14:00から15:00、
    /// 歯科」, `event.spoken.timed`).
    private func sheetShows(_ app: XCUIApplication, hour: Int, minute: Int) -> Bool {
        let forms = [String(format: "%d:%02d", hour, minute), String(format: "%d時%02d分", hour, minute)]
        // Both forms in one query (one walk of the tree a look; run 47202719093: a look of one form about 3,900 lines of
        // XCTest's own log when it walked the whole tree).
        let query = app.descendants(matching: .any).matching(NSPredicate(
            format: "(label CONTAINS %@ OR label CONTAINS %@) AND identifier != %@ AND NOT (label CONTAINS %@)", forms[0], forms[1], Ids.state, "から")).firstMatch
        let deadline = Date().addingTimeInterval(3)
        var found = query.exists
        while !found, Date() < deadline {
            Thread.sleep(forTimeInterval: 0.3)
            found = query.exists
        }
        log("sheet: \(forms[0]) \(found ? "shown" : "NOT shown")")
        return found
    }

    /// 「キャンセル」 of the sheet titled `title` (the one in its navigation bar; any button so labelled when the bar shows
    /// none), then the sheet gone (5 s, `sheetIsUp`). The bar's is found in one look at the bar (its `snapshot()` holds its
    /// buttons and their frames; looked at for up to 3 s, every 0.3 s) and tapped at its place: run 47202719093's month made
    /// four looks before the touch (the wait's two, `exists` and the tap's own), the last three 3.6–17 s on a stalling runner.
    private func closeSheet(_ app: XCUIApplication, _ title: String, _ name: String) {
        let deadline = Date().addingTimeInterval(3)
        var inBar: CGRect?
        while inBar == nil {
            if let bar = try? sheetBar(app, title).snapshot(), let button = Self.snapshotButton(in: bar, labelled: Words.cancel),
               button.frame.width > 0, button.frame.height > 0 {
                inBar = button.frame
            } else if Date() >= deadline {
                break
            } else {
                Thread.sleep(forTimeInterval: 0.3)
            }
        }
        if let inBar {
            coordinate(app, CGPoint(x: inBar.midX, y: inBar.midY)).tap()
        } else {
            let cancel = app.buttons.matching(NSPredicate(format: "label == %@", Words.cancel)).firstMatch
            guard appears(cancel, within: 2) else {
                XCTFail("\(name): the sheet 「\(title)」 has no 「キャンセル」")
                return
            }
            cancel.tap()
        }
        // The loop's last look decides, with no look again after it (a look after the sheet went walks the whole tree).
        let start = Date()
        var up = sheetIsUp(app, title)
        while up, Date().timeIntervalSince(start) < 5 {
            Thread.sleep(forTimeInterval: 0.3)
            up = sheetIsUp(app, title)
        }
        XCTAssertFalse(up, "\(name): 「キャンセル」 closed the sheet 「\(title)」 (its bar and title are gone)")
    }

    /// The first button labelled `label` in `snapshot`'s tree (depth first), or nil.
    private static func snapshotButton(in snapshot: XCUIElementSnapshot, labelled label: String) -> XCUIElementSnapshot? {
        snapshotNode(in: snapshot) { $0.elementType == .button && $0.label == label }
    }

    /// The first element of `snapshot`'s tree (itself, then its children depth first) that `match` takes, or nil.
    private static func snapshotNode(in snapshot: XCUIElementSnapshot, where match: (XCUIElementSnapshot) -> Bool) -> XCUIElementSnapshot? {
        if match(snapshot) { return snapshot }
        for child in snapshot.children {
            if let found = snapshotNode(in: child, where: match) { return found }
        }
        return nil
    }

    /// Waits (at most `timeout` s) until a look at `element` answers within 1 s (a freshly booted or loaded simulator can be busy).
    /// The look is `snapshot()`, which throws when XCTest's own work on the app's main run loop times out (60 s), instead of
    /// `frame`, which records a failure the test cannot take back: D1 (run 46870975458, :1203) and D1'' (run 47005343720,
    /// :1465) failed on that `frame` with "Failed to get matching snapshot: Timed out while evaluating UI query." while XCTest's
    /// in-app log said the app's main thread answered at once ("MT responded in time") and only the snapshot's work ran past
    /// 60 s; both stalls ended about 130 s after they began. A look that throws or takes 1 s or more counts as slow (logged);
    /// after `timeout` s with no quick look the test fails here with those counts (docs/R1_5.md, D1''').
    @discardableResult
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 180, _ name: String) -> Int {
        let start = Date()
        var slow = 0
        var thrown = 0
        while Date().timeIntervalSince(start) < timeout {
            let looked = Date()
            let answered = (try? element.snapshot()) != nil
            let took = Date().timeIntervalSince(looked)
            if answered, took < 1 {
                let waited = Int(Date().timeIntervalSince(start).rounded())
                if slow > 0 {
                    log("\(name): the app answered a look quickly after \(waited) s (\(slow) slow looks, \(thrown) of them timed out)")
                }
                return waited
            }
            slow += 1
            if !answered { thrown += 1 }
            Thread.sleep(forTimeInterval: 1)
        }
        XCTFail("\(name): the app's accessibility answered no look within 1 s for \(Int(timeout)) s (\(slow) slow looks, "
                + "\(thrown) timed out)")
        return Int(timeout)
    }

    // MARK: - Writing

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func tokensText(_ probe: EventDragProbe, after mark: Int) -> String {
        probe.tokens(after: mark).map { "\($0.name)@\($0.time)" }.joined(separator: " ")
    }

    private func text(_ point: CGPoint) -> String {
        String(format: "(%.1f, %.1f)", Double(point.x), Double(point.y))
    }

    private func text(_ rect: CGRect) -> String {
        String(format: "(%.1f, %.1f, %.1f × %.1f)", Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height))
    }

    private func number(_ value: CGFloat) -> String {
        String(format: "%.1f", Double(value))
    }

    private func seconds(_ value: TimeInterval) -> String {
        String(format: "%.2f s", value)
    }

    private func result(_ line: String) {
        log("RESULT \(line)")
        // r151-alt-menu2 only (never merged): the part inert's page-title tap at the joined week test's end (read only).
        menuProbeInertTitleTap()
    }

    private func log(_ line: String) {
        print("event-drag UI: \(line)")
        NSLog("event-drag UI: %@", line)
    }

    // MARK: - r151-alt-menu2 only (never merged)

    /// r151-alt-menu2 only (never merged; docs/R1_5_1.md L53 and L54, the trial's expectations, round 2): MENU_PROBE from the
    /// test runner's environment (build.yml's TEST_RUNNER_MENU_PROBE, as r151-alt-drag1's DRAG_PROBE): "<part> <the delayed
    /// button: open, duplicate, delete or -> <0k-50: on>". Unset or empty: nil, the tests as they are. Round 1's "off" (V1's
    /// way, the part late-nofix) is gone in round 2: anything but "on" is not read.
    private struct MenuProbe {
        let raw: String
        let part: String
        /// The identifier of the button held back (`event.menu.<word>`), or nil.
        let delayed: String?
        let fix: Bool

        /// The hold before the delayed button's tap, after its look.
        static let delay: TimeInterval = 11

        static let current: MenuProbe? = {
            let raw = (ProcessInfo.processInfo.environment["MENU_PROBE"] ?? "").trimmingCharacters(in: .whitespaces)
            let words = raw.split(separator: " ").map(String.init)
            guard words.count == 3, ["-", "open", "duplicate", "delete"].contains(words[1]), words[2] == "on" else {
                if !raw.isEmpty { NSLog("event-drag UI: event menu probe (r151-alt-menu2): MENU_PROBE \"%@\" not read", raw) }
                return nil
            }
            return MenuProbe(raw: raw, part: words[0], delayed: words[1] == "-" ? nil : "event.menu.\(words[1])", fix: words[2] == "on")
        }()
    }

    /// r151-alt-menu2 only (never merged; docs/R1_5_1.md L54, round 2's part "inert"): at the first settled screen of each
    /// run of a test, one tap at 0k-50's closing place (`freePlaceOnTheBar` with no menu) with no menu up, then 2 s and the
    /// screen settled again. Compared before and after the tap: the screen (`isAlike`: frame, page, zoom, offset, pk, ink,
    /// span.state's path, focus, origin, first, pages, version, the book; and span.state's kind), 「指でも書く」's value and the
    /// frames of 「指でも書く」 and 「動かす」 (read again by `freePlaceOnTheBar`), and no choice of edges of 「動かす」 up
    /// (`moveDialogUp`, before the tap and 2 s after it). All the same: one line "… with no menu: the same (…)" and the new
    /// screen (the test goes on as it is). Else, or no place: a failure and nil. On the joined week (the menu test) the app is
    /// kept for one tap on the page title after its RESULT line (`menuProbeInertTitleTap`, read only).
    private func menuProbeInert(_ app: XCUIApplication, _ now: EventDragScreen, joined: Bool, _ name: String) -> EventDragScreen? {
        guard let probe = MenuProbe.current, probe.part == "inert" else { return now }
        let run = testRun
        if run !== menuProbeInertRun {
            menuProbeInertRun = run
            menuProbeInertDone = false
            menuProbeInertTitle = nil
        }
        guard !menuProbeInertDone else { return now }
        menuProbeInertDone = true
        let place = freePlaceOnTheBar(app, paper: now.probe.frame, menu: nil)
        guard let point = place.point else {
            XCTFail("\(name): event menu probe (r151-alt-menu2): part inert: \(place.why)")
            return nil
        }
        let dialogBefore = moveDialogUp(app)
        coordinate(app, point).tap()
        Thread.sleep(forTimeInterval: 2)
        let dialogAfter = moveDialogUp(app)
        guard let after = settled(app, joined: joined, "\(name): after the inert tap") else { return nil }
        let bar = freePlaceOnTheBar(app, paper: after.probe.frame, menu: nil)
        let screenSame = after.isAlike(now) && after.state["kind"] == now.state["kind"]
        let barSame = bar.finger == place.finger && bar.fingerFrame == place.fingerFrame && bar.moveFrame == place.moveFrame
        let same = screenSame && barSame && !dialogBefore && !dialogAfter
        let values: (EventDragScreen) -> String = {
            "canvas \(self.text($0.probe.frame)) zoom \($0.probe.values["zoom"] ?? "?") ox \(self.number($0.probe.offset.x)) "
                + "oy \(self.number($0.probe.offset.y)) pk \($0.probe.pk) ink \($0.probe.ink); span.state \($0.stateRaw)"
        }
        log("\(name): event menu probe (r151-alt-menu2): part inert: a tap on the bar at \(text(point)) with no menu: "
            + "\(same ? "the same" : "changed") (screen \(screenSame ? "the same" : "changed"); 「\(Self.fingerToggle)」 \(place.finger) → "
            + "\(bar.finger), \(text(place.fingerFrame)) → \(text(bar.fingerFrame)); 「\(Self.moveButton)」 \(text(place.moveFrame)) → "
            + "\(text(bar.moveFrame)); the choice of edges \(dialogBefore ? "up" : "not up") → \(dialogAfter ? "up" : "not up"); "
            + "after: \(values(after)); before: \(values(now)))")
        guard same else {
            keepScreenshot(app, "\(name) — the inert tap changed the screen")
            XCTFail("\(name): event menu probe (r151-alt-menu2): part inert: the tap on the bar at \(text(point)) changed the screen")
            return nil
        }
        if joined, let run { menuProbeInertTitle = (app, name, run) }
        return after
    }

    /// r151-alt-menu2 only: 「動かす」's choice of edges is up: its title 「ツールバーを動かす」 as a static text, or one of its
    /// buttons 「上へ移す」「下へ移す」「左へ移す」「右へ移す」 (`ToolbarLogic.gripAccessibilityLabel`, `moveToTitle`). The button
    /// 「動かす」 and the grip are read out 「ツールバーを動かす」 too, but neither is a static text (a button; no trait).
    private func moveDialogUp(_ app: XCUIApplication) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "(label == %@ AND elementType == %@) OR label IN %@", "ツールバーを動かす",
                                                             NSNumber(value: XCUIElement.ElementType.staticText.rawValue),
                                                             ["上へ移す", "下へ移す", "左へ移す", "右へ移す"])).firstMatch.exists
    }

    /// r151-alt-menu2 only (round 2, L54): after the joined week test of the part inert has logged its RESULT line, one tap on
    /// the page title at (32, 60) with no menu up (round 1's closing tap), and the paper's oy before it and 2 s after it, read
    /// by snapshots of the canvas (which throw instead of recording a failure): one line, judging nothing. Only in the run
    /// whose inert tap kept the app.
    private func menuProbeInertTitleTap() {
        guard let held = menuProbeInertTitle else { return }
        menuProbeInertTitle = nil
        guard held.run === testRun else { return }
        let app = held.app
        let oy: () -> String = {
            guard let shot = try? self.element(app, Ids.canvas).snapshot(), let raw = shot.value as? String else { return "-" }
            return self.number(EventDragProbe(raw: raw, frame: shot.frame).offset.y)
        }
        let before = oy()
        let point = CGPoint(x: 32, y: 60)
        coordinate(app, point).tap()
        Thread.sleep(forTimeInterval: 2)
        log("\(held.name): event menu probe (r151-alt-menu2): part inert: the page title tapped at \(text(point)) with no menu at the "
            + "test's end (read only): oy \(before) → \(oy())")
    }

    private weak var menuProbeInertRun: XCTestRun?
    private var menuProbeInertDone = false
    private var menuProbeInertTitle: (app: XCUIApplication, name: String, run: XCTestRun)?

    /// r151-alt-menu2 only: this test's probe line was logged; its delayed button was held back; the run they belong to.
    private var menuProbeAnnounced = false
    private var menuProbeDelayDone = false
    private weak var menuProbeRun: XCTestRun?
}

// MARK: - What the screen reads out

/// One token of the probe's trace: its name and its time (ms since the canvas attached).
private struct EventDragToken {
    let name: String
    let time: Int
}

/// The canvas's probe (`InkCanvasView.Coordinator.probeValue()`): `key=value` pairs joined by `;`, the trace last.
private struct EventDragProbe {
    let raw: String
    /// The canvas on screen.
    let frame: CGRect
    let values: [String: String]
    let trace: [EventDragToken]

    init(raw: String, frame: CGRect) {
        self.raw = raw
        self.frame = frame
        values = EventDragFields.parse(raw)
        trace = (values["trace"] ?? "").split(separator: " ").compactMap { item in
            guard let at = item.lastIndex(of: "@"), let time = Int(item[item.index(after: at)...]) else { return nil }
            return EventDragToken(name: String(item[..<at]), time: time)
        }
    }

    func number(_ key: String) -> CGFloat {
        values[key].flatMap { Double($0) }.map { CGFloat($0) } ?? 0
    }

    var page: String { values["page"] ?? "-" }
    var zoom: CGFloat { number("zoom") }
    var offset: CGPoint { CGPoint(x: number("ox"), y: number("oy")) }
    var pk: Int { values["pk"].flatMap { Int($0) } ?? -1 }
    var ink: Int { values["ink"].flatMap { Int($0) } ?? -1 }
    var isReady: Bool { zoom > 0 && frame.width > 0 && frame.height > 0 && pk >= 0 && ink >= 0 }
    /// No touch on the paper (`-` until the observer has seen one).
    var idle: Bool { values["down"] == "-" || values["down"] == "0p0f0i" }
    /// The time of the trace's newest token (-1 when it has none).
    var lastTime: Int { trace.map(\.time).max() ?? -1 }

    func tokens(after mark: Int) -> [EventDragToken] {
        trace.filter { $0.time > mark }
    }
}

/// `events.state` (`DemoEventBook.stateText`): `count=<n>` and `;<id> <start>/<end>` per event.
private struct EventBook {
    struct Row {
        let id: String
        let range: String
        /// The item of the id (`DemoEventBook.itemId`): the id before "@<seconds>".
        var item: String { id.split(separator: "@", maxSplits: 1).first.map(String.init) ?? id }
        var text: String { "\(id) \(range)" }
    }

    let raw: String
    let count: Int
    let rows: [Row]

    init(raw: String) {
        self.raw = raw
        let parts = raw.split(separator: ";").map(String.init)
        count = parts.first.flatMap { $0.hasPrefix("count=") ? Int($0.dropFirst("count=".count)) : nil } ?? -1
        rows = parts.dropFirst().compactMap { part in
            guard let space = part.firstIndex(of: " ") else { return nil }
            return Row(id: String(part[..<space]), range: String(part[part.index(after: space)...]))
        }
    }

    func rows(item: String) -> [Row] {
        rows.filter { $0.item == item }
    }

    /// The times of the one row of `item` (nil for none or two).
    func range(of item: String) -> String? {
        let found = rows(item: item)
        return found.count == 1 ? found[0].range : nil
    }

    /// The id of the one row of `item` (nil for none or two).
    func id(of item: String) -> String? {
        let found = rows(item: item)
        return found.count == 1 ? found[0].id : nil
    }
}

/// The probe, `span.state` and `events.state` read together.
private struct EventDragScreen {
    let probe: EventDragProbe
    let stateRaw: String
    let state: [String: String]
    let book: EventBook

    init(probe: EventDragProbe, stateRaw: String, book: EventBook) {
        self.probe = probe
        self.stateRaw = stateRaw
        state = EventDragFields.parse(stateRaw)
        self.book = book
    }

    var path: String { state["path"] ?? "-" }
    var pages: Int { state["pages"].flatMap { Int($0) } ?? 0 }
    /// The focus page's left edge in the band (lu; 0 on one page).
    var origin: CGFloat { state["origin"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0 }

    /// A point of the focus page (lu; a neighbour's x goes on past its edge) on the screen (pt).
    func screen(_ page: CGPoint) -> CGPoint {
        CGPoint(x: probe.frame.minX + (origin + page.x) * probe.zoom - probe.offset.x,
                y: probe.frame.minY + page.y * probe.zoom - probe.offset.y)
    }

    /// The same paper, strokes, window and book.
    func isAlike(_ other: EventDragScreen) -> Bool {
        probe.frame == other.probe.frame && probe.page == other.probe.page && probe.zoom == other.probe.zoom
            && probe.offset == other.probe.offset && probe.pk == other.probe.pk && probe.ink == other.probe.ink
            && ["path", "focus", "origin", "first", "pages", "version"].allSatisfy { state[$0] == other.state[$0] }
            && book.raw == other.book.raw
    }
}

private enum EventDragFields {
    /// `key=value` pairs joined by `;` (the probe and `span.state`).
    static func parse(_ raw: String) -> [String: String] {
        var values: [String: String] = [:]
        for part in raw.split(separator: ";") {
            guard let equals = part.firstIndex(of: "=") else { continue }
            values[String(part[..<equals])] = String(part[part.index(after: equals)...])
        }
        return values
    }
}
