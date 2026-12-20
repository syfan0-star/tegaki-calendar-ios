import UIKit
import XCTest

/// 1.6.1 (docs/R1_6_1_CONTRACT.md §5.5, §3.2, §3.6, §3.7, §3.8, §3.9, 0n-3, 0n-6, 0n-11, 0n-12, 0n-16): the event sheet's
/// 「開始」 and 「終了」 rows in the shape of Apple's Calendar on the real screen, on an iPhone (the job "UI tests (iPhone)",
/// which runs every class of this target, inside its one retry) and on a 13-inch iPad (the step "Date rows UI on an iPad
/// (1.6.1)", `tools/ci/date-rows-ipad.sh`). Nothing here reads the idiom: the five tests are the same on both.
///
/// The sheet opens in screenshot mode (`--screenshot-sheet create`, the demo month 2026-10 in Japanese: the create sheet of
/// the 14th, all-day), and `--screenshot-date` (`ScreenshotMode.DateShot`) gives it its first shape and its first open
/// editor, so no test types, turns or picks anything. What the tests do is press the date buttons (`EventDatePill`, by
/// their identifiers `event.date.start.day` …), read the labels, values and frames, and press 「保存」 and 「キャンセル」. They
/// never touch the title, the 「終日」 switch (a switch in a Form does not always switch when its middle is pressed), a
/// wheel or a day of a calendar (0n-16: no new kind of shaky touch in V). That a title keeps the editor open and that 終日 on
/// closes a wheel are held by the unit tests of `EventDateField.after` and `EventDateWiringTests` (RD-7) instead.
/// 1. `timed`: 「開始」's day button opens its calendar (`event.date.picker.startDay`); its time button switches to the
///    wheel in that one press (the calendar goes); 「終了」's day button switches again; the same button again closes it
///    (nothing open). That only the pressed one of a row's two buttons acts when a finger presses it (DP-5's half that could
///    not be measured locally, R3) is seen here too: each press opens exactly the pressed one's editor.
/// 2. `start-day` (「開始」's calendar open from the start): the four buttons of 「開始」 and 「終了」 are hittable (the
///    sheet's two scrolls on appearing, §3.2: the row under the calendar, then the pressed row; the iPad's card).
/// 3. no `--screenshot-date` (the demo's all-day shape): no time button; the rows are named 「開始」 and 「終了」 (not 1.6's
///    「開始日」 「終了日」), the day buttons' labels begin with them; the 「終日」 row is below the 「終了」 row (0n-6).
/// 4. `end-before` (the end an hour before the start, 「終了」's wheel open): 「終了」's two buttons read today's red text as
///    their value (the strikethrough, §3.6); 「保存」 is refused: the wheel closes, the red text is hittable (scrolled to),
///    and the sheet stays; 「キャンセル」 closes it (0n-12: `save()` is 1.6's).
/// 5. `repeat-end` (the repeat's 「日付」 calendar open from the start): that calendar is hittable (the scroll on
///    appearing); 「開始」's day button switches to its calendar and 「日付」's button back (one open editor for the dates and
///    the repeat's day, 0n-11).
///
/// The times and days are read from the buttons' labels (「開始 9:00」: the shown text is always in the label, the frozen
/// `EventDragUITests.sheetShows` reads it there, §5.2 1). A button in the tree but out of sight is pressed by XCUITest,
/// which scrolls it into sight itself; a row the form has not made yet (far below or above the sight) is first brought into
/// the tree by a short drag of the form in its left margin, outside every row (RepeatSheetUITests' way, 1.6), logged when
/// it happens. Photos are attached only when a test fails. The steps are the `date-rows UI:` lines.
@MainActor
final class DateRowsUITests: XCTestCase {
    /// The words (ja, the sheet's keys; docs/R1_6_1_CONTRACT.md §7.1: no new key).
    private enum Words {
        static let save = "保存"                                  // event.save
        static let cancel = "キャンセル"                            // event.cancel
        static let start = "開始"                                 // event.start (the rows' names, timed and all-day, 0n-6)
        static let end = "終了"                                   // event.end
        static let startDay = "開始日"                             // event.startDay (an all-day day button's spoken name, §3.7)
        static let endDay = "終了日"                               // event.endDay
        static let allDay = "終日"                                 // event.allDay (the switch's row)
        static let endBeforeStart = "終了は開始より後にしてください"     // event.error.endBeforeStart (the red text, §3.6)
        static let createTitle = "予定を追加"                       // event.title.create (the sheet's navigation bar)
    }

    /// What the buttons show for the demo (`ScreenshotMode.createDemoDay` of 2026-10: the 14th; the timed states 9:00–10:00,
    /// `end-before`'s end 8:00), in ja_JP's `DateFormatter` `.medium` date and `.short` time (`EventDatePill.dayText` /
    /// `timeText`, DP-4).
    private enum Shown {
        static let day = "2026/10/14"
        static let start = "9:00"
        static let end = "10:00"
        static let endBefore = "8:00"
    }

    /// The buttons' and the editors' accessibility identifiers (`EventDateField.pillIdentifier` / `.pickerIdentifier`).
    private enum Ids {
        static let startDay = "event.date.start.day"
        static let startTime = "event.date.start.time"
        static let endDay = "event.date.end.day"
        static let endTime = "event.date.end.time"
        static let repeatEnd = "event.date.repeat.end"
        static let pickerPrefix = "event.date.picker."
    }

    /// The names of the five editors (`EventDateField.name`), in this order in every list of what is open.
    private static let fields = ["startDay", "startTime", "endDay", "endTime", "repeatEnd"]

    /// Where a row the form has not made yet lies: above the sight (`up`) or below it (`down`).
    private enum Side { case up, down }

    // MARK: - 1. One open editor

    /// 1 (`timed`): each press opens the pressed button's editor and only it; another button switches in one press; the
    /// same button closes it.
    func testEachPressOpensThePressedOneAndTheSameOneCloses() {
        continueAfterFailure = true
        let name = "1 timed"
        guard let app = launchSheet("timed", name) else { return }
        defer { app.terminate() }

        guard waitForOpen(app, [], name, after: "the sheet opened") else { return }
        checkLabel(app, Ids.startDay, "\(Words.start) \(Shown.day)", name)
        checkLabel(app, Ids.startTime, "\(Words.start) \(Shown.start)", name)
        checkLabel(app, Ids.endDay, "\(Words.end) \(Shown.day)", name)
        checkLabel(app, Ids.endTime, "\(Words.end) \(Shown.end)", name)

        guard press(app, Ids.startDay, toward: .up, name),
              waitForOpen(app, ["startDay"], name, after: "「開始」's day") else { return keepScreenshot(app, "\(name) — 開始's day") }
        logSelected(app, Ids.startDay, name)
        guard press(app, Ids.startTime, toward: .up, name),
              waitForOpen(app, ["startTime"], name, after: "「開始」's time") else { return keepScreenshot(app, "\(name) — 開始's time") }
        logSelected(app, Ids.startTime, name)
        guard press(app, Ids.endDay, toward: .down, name),
              waitForOpen(app, ["endDay"], name, after: "「終了」's day") else { return keepScreenshot(app, "\(name) — 終了's day") }
        logSelected(app, Ids.endDay, name)
        guard press(app, Ids.endDay, toward: .down, name),
              waitForOpen(app, [], name, after: "「終了」's day again") else { return keepScreenshot(app, "\(name) — 終了's day again") }
        logSelected(app, Ids.endDay, name)
    }

    // MARK: - 2. The rows in sight under an open calendar

    /// 2 (`start-day`): with 「開始」's calendar open from the start, the four buttons of 「開始」 and 「終了」 are hittable.
    func testUnderTheStartsCalendarBothRowsAreInSight() {
        continueAfterFailure = true
        let name = "2 start-day"
        guard let app = launchSheet("start-day", name) else { return }
        defer { app.terminate() }

        waitForOpen(app, ["startDay"], name, after: "the sheet opened")
        let ids = [Ids.startDay, Ids.startTime, Ids.endDay, Ids.endTime]
        let inSight = waitUntilHittable(app, ids, timeout: 10, name)
        for id in ids {
            XCTAssertTrue(inSight.contains(id), "\(name): \(id) is hittable under 「開始」's calendar (§3.2's two scrolls)")
        }
        if inSight.count < ids.count {
            keepScreenshot(app, "\(name) — the rows")
            log("\(name): elements:\n\(app.debugDescription)")
        }
    }

    // MARK: - 3. All-day: the rows' names and the order

    /// 3 (no `--screenshot-date`: the demo's all-day shape): no time button; the rows are 「開始」 and 「終了」 and their day
    /// buttons' labels begin with those words; the 「終日」 row is below the 「終了」 row.
    func testAllDayRowsAreNamedStartAndEndAboveAllDay() {
        continueAfterFailure = true
        let name = "3 all-day"
        guard let app = launchSheet(nil, name) else { return }
        defer { app.terminate() }

        let startDay = pill(app, Ids.startDay)
        let endDay = pill(app, Ids.endDay)
        guard appears(startDay, within: 10), appears(endDay, within: 5) else {
            return failWithTree(app, "\(name): the day buttons of 「開始」 and 「終了」")
        }
        waitForOpen(app, [], name, after: "the sheet opened")
        XCTAssertFalse(pill(app, Ids.startTime).exists, "\(name): no time button in 「開始」 (all-day)")
        XCTAssertFalse(pill(app, Ids.endTime).exists, "\(name): no time button in 「終了」 (all-day)")

        // The rows' names (0n-6): 「開始」 「終了」 also when all-day; 1.6's 「開始日」 「終了日」 name no row.
        let startName = rowName(app, Words.start)
        let endName = rowName(app, Words.end)
        XCTAssertTrue(startName.exists, "\(name): a row named 「\(Words.start)」")
        XCTAssertTrue(endName.exists, "\(name): a row named 「\(Words.end)」")
        for old in [Words.startDay, Words.endDay] {
            let named = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", old)).count
            XCTAssertEqual(named, 0, "\(name): no row named 「\(old)」 (1.6's all-day name)")
        }
        // The day buttons' labels: the row's word first (an all-day day is read 「開始日 …」, §3.7).
        let startLabel = startDay.label
        let endLabel = endDay.label
        log("\(name): the day buttons read 「\(startLabel)」 and 「\(endLabel)」")
        XCTAssertTrue(startLabel.hasPrefix(Words.start), "\(name): 「\(startLabel)」 begins with 「\(Words.start)」")
        XCTAssertTrue(endLabel.hasPrefix(Words.end), "\(name): 「\(endLabel)」 begins with 「\(Words.end)」")
        XCTAssertEqual(startLabel, "\(Words.startDay) \(Shown.day)", "\(name): 「開始」's day button")
        XCTAssertEqual(endLabel, "\(Words.endDay) \(Shown.day)", "\(name): 「終了」's day button")

        // The order (0n-6): 「開始」, 「終了」, then 「終日」.
        let startFrame = startDay.frame
        let endFrame = endDay.frame
        let endRowBottom = max(endFrame.maxY, endName.exists ? endName.frame.maxY : endFrame.maxY)
        XCTAssertLessThan(startFrame.midY, endFrame.midY, "\(name): 「開始」 above 「終了」")
        guard let allDay = allDayRow(app, name) else {
            return failWithTree(app, "\(name): the 「\(Words.allDay)」 row")
        }
        let allDayFrame = allDay.frame
        log("\(name): 開始 \(text(startFrame)), 終了 \(text(endFrame)) (its row ends at \(number(endRowBottom))), "
            + "終日 \(text(allDayFrame))")
        XCTAssertGreaterThanOrEqual(allDayFrame.minY, endRowBottom - 1, "\(name): the 「終日」 row is below the 「終了」 row")
    }

    // MARK: - 4. A struck end and a refused save

    /// 4 (`end-before`): 「終了」's two buttons read the red text as their value; 「保存」 closes the wheel, the red text comes
    /// into sight and the sheet stays; 「キャンセル」 closes it.
    func testAStruckEndIsRefusedOnSaveAndTheWheelClosesToTheRedText() {
        continueAfterFailure = true
        let name = "4 end-before"
        guard let app = launchSheet("end-before", name) else { return }
        defer { app.terminate() }
        let save = app.buttons[Words.save]
        let cancel = app.buttons[Words.cancel]

        waitForOpen(app, ["endTime"], name, after: "the sheet opened")
        checkLabel(app, Ids.startTime, "\(Words.start) \(Shown.start)", name)
        checkLabel(app, Ids.endTime, "\(Words.end) \(Shown.endBefore)", name)
        for id in [Ids.endDay, Ids.endTime] {
            let button = pill(app, id)
            guard appears(button, within: 5) else {
                XCTFail("\(name): the button \(id)")
                continue
            }
            let value = (button.value as? String) ?? ""
            log("\(name): \(id) 「\(button.label)」 reads 「\(value)」")
            XCTAssertEqual(value, Words.endBeforeStart, "\(name): \(id) is struck and reads the red text (§3.6)")
        }
        for id in [Ids.startDay, Ids.startTime] {
            let button = pill(app, id)
            guard button.exists else {
                XCTFail("\(name): the button \(id)")
                continue
            }
            let value = (button.value as? String) ?? ""
            XCTAssertNotEqual(value, Words.endBeforeStart, "\(name): \(id) is not struck")
        }
        let red = redText(app)
        XCTAssertFalse(red.exists, "\(name): no red text before 「保存」")

        save.tap()
        log("\(name): pressed 「\(Words.save)」")
        waitForOpen(app, [], name, after: "the refused 「保存」")
        let shown = appears(red, within: 10)
        log("\(name): after 「保存」 the red text \(shown ? "is there" : "is NOT there")")
        XCTAssertTrue(shown, "\(name): 「\(Words.endBeforeStart)」 is shown")
        if shown {
            let inSight = waitUntilHittable(red, timeout: 5)
            log("\(name): the red text at \(red.exists ? text(red.frame) : "—") \(inSight ? "is hittable" : "is NOT hittable")")
            XCTAssertTrue(inSight, "\(name): the red text is in sight (the sheet scrolled to it)")
        }
        Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(save.exists && cancel.exists, "\(name): the sheet stays up after the refused 「保存」")
        if !shown || !save.exists { keepScreenshot(app, "\(name) — after 保存") }

        guard cancel.exists else { return }
        cancel.tap()
        let closed = waitUntilGone(save, timeout: 15)
        log("\(name): after 「\(Words.cancel)」 the sheet \(closed ? "closed" : "is STILL UP")")
        XCTAssertTrue(closed, "\(name): 「キャンセル」 closes the sheet")
    }

    // MARK: - 5. The repeat's 「日付」 in the same one open editor

    /// 5 (`repeat-end`): the repeat's calendar is in sight from the start; 「開始」's day button switches to its calendar, and
    /// 「日付」's button switches back.
    func testTheRepeatsDaySharesTheOneOpenEditor() {
        continueAfterFailure = true
        let name = "5 repeat-end"
        guard let app = launchSheet("repeat-end", name) else { return }
        defer { app.terminate() }

        guard waitForOpen(app, ["repeatEnd"], name, after: "the sheet opened") else { return keepScreenshot(app, "\(name) — opened") }
        let calendar = picker(app, "repeatEnd")
        let inSight = waitUntilHittable(calendar, timeout: 10)
        log("\(name): the repeat's calendar at \(calendar.exists ? text(calendar.frame) : "—") "
            + "\(inSight ? "is hittable" : "is NOT hittable")")
        XCTAssertTrue(inSight, "\(name): the repeat's calendar is in sight (the scroll on appearing)")
        if !inSight { keepScreenshot(app, "\(name) — the repeat's calendar") }

        guard press(app, Ids.startDay, toward: .up, name),
              waitForOpen(app, ["startDay"], name, after: "「開始」's day") else { return keepScreenshot(app, "\(name) — 開始's day") }
        guard press(app, Ids.repeatEnd, toward: .down, name),
              waitForOpen(app, ["repeatEnd"], name, after: "「日付」") else { return keepScreenshot(app, "\(name) — 日付") }
    }

    // MARK: - Launching

    /// Screenshot mode on the demo month 2026-10 in Japanese, portrait, with the create sheet (`--screenshot-sheet create`)
    /// and, unless nil, `--screenshot-date <state>`; then its 「保存」 within 30 s and an app that answers a look quickly.
    private func launchSheet(_ state: String?, _ name: String) -> XCUIApplication? {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        let extra = ["--screenshot-sheet", "create"] + (state.map { ["--screenshot-date", $0] } ?? [])
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10",
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
        ] + extra
        app.launch()
        let idiom = UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone"
        log("\(name): launched \(extra.joined(separator: " ")) (\(idiom))")
        let save = app.buttons[Words.save]
        guard save.waitForExistence(timeout: 30) else {
            failWithTree(app, "\(name): the create sheet's 「\(Words.save)」")
            app.terminate()
            return nil
        }
        waitUntilResponsive(save, name)
        return app
    }

    // MARK: - The buttons and the editors

    /// The date button `identifier` (a button: `EventDatePill` keeps its button trait, §3.11).
    private func pill(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier == %@", identifier)).firstMatch
    }

    /// The open editor `field` (`EventDateEditor`: one container named "event.date.picker." + the field's name).
    private func picker(_ app: XCUIApplication, _ field: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", Ids.pickerPrefix + field)).firstMatch
    }

    /// The names of the editors open now, in `fields`' order (each looked for by its own identifier: `exists` never fails a
    /// test, while an element of a counted query that went in between would).
    private func openNow(_ app: XCUIApplication) -> [String] {
        Self.fields.filter { picker(app, $0).exists }
    }

    /// Waits (at most `timeout` s, every 0.4 s) until the open editors are `expected` (one at a time: the closed one gone,
    /// the opened one there), logs what is open and asserts it.
    @discardableResult
    private func waitForOpen(_ app: XCUIApplication, _ expected: [String], _ name: String, after what: String,
                             timeout: TimeInterval = 8) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        var now = openNow(app)
        while now != expected, Date() < deadline {
            Thread.sleep(forTimeInterval: 0.4)
            now = openNow(app)
        }
        let open = now.isEmpty ? "nothing" : now.joined(separator: ", ")
        log("\(name): after \(what) open: \(open)")
        XCTAssertEqual(now, expected, "\(name): after \(what), the open editor")
        return now == expected
    }

    /// Presses the date button `identifier`. One the form has not made yet is first brought into the tree (`bringIntoTree`,
    /// toward `side`); one in the tree but out of sight is pressed all the same, XCUITest scrolling it into sight (§5.5).
    /// false (and a failure) when the button is nowhere.
    private func press(_ app: XCUIApplication, _ identifier: String, toward side: Side, _ name: String) -> Bool {
        let button = pill(app, identifier)
        if !appears(button, within: 3) {
            bringIntoTree(app, button, toward: side, name)
        }
        guard button.exists else {
            failWithTree(app, "\(name): the button \(identifier)")
            return false
        }
        let hittable = button.isHittable
        log("\(name): press \(identifier) 「\(button.label)」 at \(text(button.frame))"
            + (hittable ? "" : " (out of sight: XCUITest scrolls to it)"))
        button.tap()
        return true
    }

    /// Drags the form a little (at most 4 times, 200 pt each, slowly and held before the lift so it does not coast) until
    /// `element` is in the tree: in the form's left margin, 8 pt in from the sheet's left edge (its navigation bar's), where
    /// no row is (an inset grouped form leaves about 20 pt beside its rows), so no button, switch, menu or calendar is
    /// touched. `down`: the row lies below, so the finger goes up; `up`: the other way.
    private func bringIntoTree(_ app: XCUIApplication, _ element: XCUIElement, toward side: Side, _ name: String) {
        let bar = sheetBar(app)
        guard bar.exists else {
            log("\(name): the sheet's bar is not there, so the form is not dragged")
            return
        }
        let edge = bar.frame
        let x = edge.minX + 8
        let (from, to) = side == .down ? (edge.maxY + 300, edge.maxY + 100) : (edge.maxY + 100, edge.maxY + 300)
        for attempt in 1...4 {
            coordinate(app, CGPoint(x: x, y: from))
                .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: x, y: to)),
                       withVelocity: XCUIGestureVelocity(rawValue: 400), thenHoldForDuration: 0.3)
            let there = appears(element, within: 1)
            log("\(name): dragged the form \(side == .down ? "up" : "down") by 200 pt at x \(number(x)) "
                + "(attempt \(attempt)): \(there ? "the button is there" : "not yet")")
            if there { return }
        }
    }

    /// The navigation bar of the create sheet: UIKit gives the bar its title as its identifier (EventDragUITests.sheetBar).
    private func sheetBar(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", Words.createTitle)).firstMatch
    }

    /// The name of a row: an element read exactly `word` (or `word` and more after a comma, if the system joins a row).
    private func rowName(_ app: XCUIApplication, _ word: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", word, word + ",")).firstMatch
    }

    /// The 「終日」 row: an element read 「終日」 (the switch's row; the sheet's own words, `event.allDay`), the first that is
    /// hittable (nothing behind the sheet is), else the first under the sheet's bar and within its width, looked for for 5 s.
    /// The order is read from its frame; it is never pressed.
    private func allDayRow(_ app: XCUIApplication, _ name: String) -> XCUIElement? {
        let query = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", Words.allDay))
        let deadline = Date().addingTimeInterval(5)
        repeat {
            for index in 0..<query.count {
                let element = query.element(boundBy: index)
                if element.exists, element.isHittable { return element }
            }
            Thread.sleep(forTimeInterval: 0.4)
        } while Date() < deadline
        let bar = sheetBar(app)
        let edge = bar.exists ? bar.frame : app.windows.firstMatch.frame
        for index in 0..<query.count {
            let element = query.element(boundBy: index)
            guard element.exists else { continue }
            let frame = element.frame
            log("\(name): 「\(Words.allDay)」 \(index + 1) of \(query.count) at \(text(frame)), not hittable")
            if frame.width > 0, frame.height > 0, frame.minY >= edge.maxY, frame.minX >= edge.minX - 1, frame.maxX <= edge.maxX + 1 {
                return element
            }
        }
        log("\(name): no 「\(Words.allDay)」 in the sheet among \(query.count)")
        return nil
    }

    /// The dates' red text (`dateError`, a text read as today's words; the struck buttons read them as their value, not
    /// their label).
    private func redText(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", Words.endBeforeStart)).firstMatch
    }

    /// Asserts the label of the button `identifier` (the shown text is in it, after the row's word: 「開始 9:00」).
    private func checkLabel(_ app: XCUIApplication, _ identifier: String, _ expected: String, _ name: String) {
        let button = pill(app, identifier)
        guard appears(button, within: 5) else {
            XCTFail("\(name): the button \(identifier)")
            return
        }
        let label = button.label
        log("\(name): \(identifier) reads 「\(label)」")
        XCTAssertEqual(label, expected, "\(name): \(identifier)'s label")
    }

    /// Logs whether the button `identifier` is read as selected (`.isSelected` while its editor is open, §3.11).
    private func logSelected(_ app: XCUIApplication, _ identifier: String, _ name: String) {
        let button = pill(app, identifier)
        guard button.exists else { return }
        log("\(name): \(identifier) \(button.isSelected ? "selected" : "not selected")")
    }

    // MARK: - Waiting

    /// `element` there within `timeout` s: looked at at once, then every 0.3 s (EventDragUITests.appears).
    private func appears(_ element: XCUIElement, within timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            if element.exists { return true }
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    /// true once `element` is there and hittable (every 0.3 s), false after `timeout` s.
    private func waitUntilHittable(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            if element.exists, element.isHittable { return true }
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
    }

    /// The buttons of `ids` that are hittable, once all are (every 0.4 s) or after `timeout` s; logs each one's frame.
    private func waitUntilHittable(_ app: XCUIApplication, _ ids: [String], timeout: TimeInterval, _ name: String) -> Set<String> {
        let deadline = Date().addingTimeInterval(timeout)
        var hittable = Set<String>()
        while true {
            hittable = Set(ids.filter { id in
                let button = pill(app, id)
                return button.exists && button.isHittable
            })
            if hittable.count == ids.count || Date() >= deadline { break }
            Thread.sleep(forTimeInterval: 0.4)
        }
        for id in ids {
            let button = pill(app, id)
            log("\(name): \(id) \(button.exists ? text(button.frame) : "not there") "
                + "\(hittable.contains(id) ? "hittable" : "NOT hittable")")
        }
        return hittable
    }

    /// true once `element` is gone (polled every 0.5 s), false when it is still there after `timeout` seconds.
    private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while element.exists {
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.5)
        }
        return true
    }

    /// Waits (at most `timeout` s) until a look at `element` answers within 1 s (a freshly booted simulator can be busy). The
    /// look is `snapshot()`, which throws instead of recording a failure (EventDragUITests.waitUntilResponsive, D1'''); after
    /// `timeout` s with no quick look the test fails here.
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 120, _ name: String) {
        let start = Date()
        var slow = 0
        while Date().timeIntervalSince(start) < timeout {
            let looked = Date()
            let answered = (try? element.snapshot()) != nil
            if answered, Date().timeIntervalSince(looked) < 1 {
                if slow > 0 {
                    log("\(name): the app answered a look quickly after \(Int(Date().timeIntervalSince(start))) s (\(slow) slow looks)")
                }
                return
            }
            slow += 1
            Thread.sleep(forTimeInterval: 1)
        }
        XCTFail("\(name): the app's accessibility answered no look within 1 s for \(Int(timeout)) s (\(slow) slow looks)")
    }

    // MARK: - Touch, logs, attachments

    private func coordinate(_ app: XCUIApplication, _ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    private func failWithTree(_ app: XCUIApplication, _ what: String) {
        keepScreenshot(app, what)
        log("\(what): not found. Elements:\n\(app.debugDescription)")
        XCTFail("\(what) was not found")
    }

    /// A photo of the screen, kept only when the test fails (so a passing run adds no photo to any count).
    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "date-rows " + name
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
    }

    private func text(_ rect: CGRect) -> String {
        String(format: "(%.1f, %.1f, %.1f × %.1f)", Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height))
    }

    private func number(_ value: CGFloat) -> String {
        String(format: "%.1f", Double(value))
    }

    private func log(_ line: String) {
        print("date-rows UI: \(line)")
        NSLog("date-rows UI: %@", line)
    }
}
