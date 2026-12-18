import XCTest

/// 1.6 (docs/R1_6_CONTRACT.md §5.5, §3.7, §3.8, §3.12, 0m-17): the event sheet's rows 「繰り返し」 and 「終わり」 on the real
/// screen, in screenshot mode on an iPhone (the job "UI tests (iPhone)", inside 0k-41's one retry). Screenshot mode writes
/// nothing, so what a save puts into EventKit is not seen here (P0, the owner's table §9 and the log see it).
///
/// The choices come in by `--screenshot-repeat` (`ScreenshotMode.RepeatShot`): no test moves the menu `Picker`, the `Stepper`
/// or the `DatePicker` (no UI test of the app has moved one; a new kind of shaky touch is kept out of V). What is read is the
/// words on the sheet and 「保存」 and 「キャンセル」:
/// 1. `create-weekly`: 「繰り返し」 at 「毎週」, 「終わり」 at 「回数」 and 「10 回」; 「保存」 closes the sheet.
/// 2. `end-before`: 「保存」 shows `event.error.repeatEndBeforeStart` in red and the sheet stays; 「キャンセル」 closes it.
/// 3. `edit-custom`: 「カスタム」 and its note (`event.repeat.note.custom`), and no row 「終わり」 (how the row looks only:
///    screenshot mode's events never repeat, so that sheet is no recurring edit).
///
/// The save checks the title before the repeat (§3.8, `EventEditorForm.draft`: an empty title is `.emptyTitle` and nothing
/// after it is checked), and the create sheet opens without a title (`EventDraft(range:calendarId:)`), so tests 1 and 2 type a
/// short title into the title's field before 「保存」 and end it with a return (a second return when the first only fixed an
/// input method's text), which puts the keyboard away. Any title will do: the test needs it not empty. That is the only
/// typing; no other control is moved.
///
/// The words are matched in the elements' labels, then in the whole tree's text (`debugDescription`, which also holds the
/// values: a menu picker shows its choice as its value). A row not in the tree yet is looked for again after a short drag
/// of the form that begins in its left margin, outside every row, so that no menu is pressed (a menu opens on a press that
/// drags). Photos are attached only when a test fails. The steps are the `repeat-sheet UI:` lines.
@MainActor
final class RepeatSheetUITests: XCTestCase {
    // The words (ja, docs/R1_6_CONTRACT.md §7.1 and the sheet's keys).
    private static let saveLabel = "保存"                  // event.save
    private static let cancelLabel = "キャンセル"            // event.cancel
    private static let titlePlaceholder = "ここにペンで書くと文字になります"   // event.titlePlaceholder
    private static let repeatLabel = "繰り返し"             // event.repeat
    private static let weeklyLabel = "毎週"                 // event.repeat.weekly
    private static let endLabel = "終わり"                  // event.repeat.end
    private static let countLabel = "回数"                  // event.repeat.end.count
    private static let tenTimes = ["10 回", "10回"]          // event.repeat.end.times.other with 10 (§7.1: "%@ 回")
    private static let customLabel = "カスタム"              // event.repeat.custom
    private static let customNote = "ほかのアプリで作った繰り返しです。"   // the start of event.repeat.note.custom
    private static let endBeforeStartError = "終わりの日は、始まりの日と同じかその後にしてください。"   // event.error.repeatEndBeforeStart
    /// The title typed before 「保存」 (any title will do; an input method may change its letters).
    private static let title = "Repeat"

    /// 1: the create sheet at 毎週・回数 10 shows its rows, and 「保存」 closes it (nothing is written in screenshot mode).
    func testCreateWeeklyShowsTheRowsAndSaveClosesTheSheet() {
        continueAfterFailure = true
        let name = "1 create-weekly"
        let app = launch(["--screenshot-sheet", "create", "--screenshot-repeat", "create-weekly"], name)
        defer { app.terminate() }
        let save = app.buttons[Self.saveLabel]
        guard save.waitForExistence(timeout: 30) else { return failWithTree(app, "\(name): the create sheet's 「保存」") }
        waitUntilResponsive(save)

        let found = reveal(app, [Self.repeatLabel, Self.weeklyLabel, Self.endLabel, Self.countLabel], anyOf: Self.tenTimes, name)
        for word in [Self.repeatLabel, Self.weeklyLabel, Self.endLabel, Self.countLabel] {
            XCTAssertTrue(found.contains(word), "\(name): 「\(word)」 is on the sheet")
        }
        XCTAssertTrue(Self.tenTimes.contains { found.contains($0) }, "\(name): 「10 回」 is on the sheet")
        keepScreenshot(app, "\(name) — the rows")

        guard enterTitle(app, name) else { return }
        save.tap()
        let closed = waitUntilGone(save, timeout: 15)
        log("\(name): after 「保存」 the sheet \(closed ? "closed" : "is STILL UP")")
        if !closed {
            keepScreenshot(app, "\(name) — after 保存")
            log("\(name): elements:\n\(app.debugDescription)")
        }
        XCTAssertTrue(closed, "\(name): 「保存」 closes the sheet")
        XCTAssertFalse(shows(app, Self.endBeforeStartError), "\(name): no error of the end day")
    }

    /// 2: the create sheet ending the day before its start: 「保存」 shows the red words of the end day and the sheet stays;
    /// 「キャンセル」 closes it.
    func testEndBeforeStartShowsTheErrorAndKeepsTheSheet() {
        continueAfterFailure = true
        let name = "2 end-before"
        let app = launch(["--screenshot-sheet", "create", "--screenshot-repeat", "end-before"], name)
        defer { app.terminate() }
        let save = app.buttons[Self.saveLabel]
        let cancel = app.buttons[Self.cancelLabel]
        guard save.waitForExistence(timeout: 30) else { return failWithTree(app, "\(name): the create sheet's 「保存」") }
        waitUntilResponsive(save)
        XCTAssertFalse(shows(app, Self.endBeforeStartError), "\(name): no error before 「保存」")

        guard enterTitle(app, name) else { return }
        save.tap()
        let error = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", Self.endBeforeStartError)).firstMatch
        var shown = error.waitForExistence(timeout: 10)
        if !shown {
            shown = !reveal(app, [Self.endBeforeStartError], anyOf: [], name).isEmpty
        }
        keepScreenshot(app, "\(name) — after 保存")
        log("\(name): after 「保存」 the end day's error \(shown ? "shown" : "NOT shown")")
        XCTAssertTrue(shown, "\(name): 「\(Self.endBeforeStartError)」 is shown")
        Thread.sleep(forTimeInterval: 1)
        XCTAssertTrue(save.exists && cancel.exists, "\(name): the sheet stays up after the refused 「保存」")

        guard cancel.exists else { return }
        cancel.tap()
        let closed = waitUntilGone(save, timeout: 15)
        log("\(name): after 「キャンセル」 the sheet \(closed ? "closed" : "is STILL UP")")
        XCTAssertTrue(closed, "\(name): 「キャンセル」 closes the sheet")
    }

    /// 3: the edit sheet of a repeat made in another app: 「カスタム」 and its note, and no row 「終わり」.
    func testEditCustomShowsCustomAndItsNoteWithoutTheEndRow() {
        continueAfterFailure = true
        let name = "3 edit-custom"
        let app = launch(["--screenshot-sheet", "edit", "--screenshot-repeat", "edit-custom"], name)
        defer { app.terminate() }
        let save = app.buttons[Self.saveLabel]
        let cancel = app.buttons[Self.cancelLabel]
        guard save.waitForExistence(timeout: 30) else { return failWithTree(app, "\(name): the edit sheet's 「保存」") }
        waitUntilResponsive(save)

        let found = reveal(app, [Self.repeatLabel, Self.customLabel, Self.customNote], anyOf: [], name)
        for word in [Self.repeatLabel, Self.customLabel, Self.customNote] {
            XCTAssertTrue(found.contains(word), "\(name): 「\(word)」 is on the sheet")
        }
        let endRows = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", Self.endLabel, Self.endLabel + ",")).count
        log("\(name): rows 「\(Self.endLabel)」: \(endRows)")
        XCTAssertEqual(endRows, 0, "\(name): no row 「\(Self.endLabel)」 for 「カスタム」")
        keepScreenshot(app, "\(name) — the rows")

        guard cancel.exists else { return XCTFail("\(name): 「キャンセル」") }
        cancel.tap()
        XCTAssertTrue(waitUntilGone(save, timeout: 15), "\(name): 「キャンセル」 closes the sheet")
    }

    // MARK: - Launching, words, typing

    /// Screenshot mode on the demo month 2026-10 in Japanese, portrait (as WeekStartUITests).
    private func launch(_ extra: [String], _ name: String) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10",
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
        ] + extra
        app.launch()
        log("\(name): launched \(extra.joined(separator: " "))")
        return app
    }

    /// Whether `text` is on the screen now: in an element's label, else anywhere in the tree's text (values included).
    private func shows(_ app: XCUIApplication, _ text: String) -> Bool {
        if app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch.exists {
            return true
        }
        return app.debugDescription.contains(text)
    }

    /// The words of `all` (and the first of `anyOf`) that are on the screen; when some are not, the form is dragged up a
    /// little (at most twice) and they are looked for again. Logs what it found.
    private func reveal(_ app: XCUIApplication, _ all: [String], anyOf: [String], _ name: String) -> Set<String> {
        var found = Set<String>()
        for drag in 0...2 {
            for word in all + anyOf where !found.contains(word) && shows(app, word) {
                found.insert(word)
            }
            let missing = all.filter { !found.contains($0) }
            let anyMissing = !anyOf.isEmpty && !anyOf.contains { found.contains($0) }
            if missing.isEmpty && !anyMissing { break }
            log("\(name): not seen yet: \((missing + (anyMissing ? [anyOf.joined(separator: "|")] : [])).joined(separator: ", "))")
            if drag == 2 {
                log("\(name): elements:\n\(app.debugDescription)")
                break
            }
            // In the form's left margin (an inset grouped form leaves 16-20 pt beside its rows), never on a row's control.
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.03, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.03, dy: 0.5)))
            Thread.sleep(forTimeInterval: 0.8)
        }
        log("\(name): seen \(found.sorted().joined(separator: ", "))")
        return found
    }

    /// Types `title` into the title's field and ends it with a return; when the field still has the keyboard's focus (an
    /// input method held the letters, and the first return only fixed them), one more return. Then the keyboard is away, so
    /// the rows and the red words below stay in view. false (with a failure) when the field is not there or stays empty (an
    /// empty field's value is its placeholder).
    private func enterTitle(_ app: XCUIApplication, _ name: String) -> Bool {
        let byPlaceholder = app.textFields[Self.titlePlaceholder]
        let field = byPlaceholder.waitForExistence(timeout: 5) ? byPlaceholder : app.textFields.firstMatch
        guard field.waitForExistence(timeout: 10) else {
            failWithTree(app, "\(name): the title's field")
            return false
        }
        field.tap()
        _ = app.keyboards.firstMatch.waitForExistence(timeout: 3)    // none when the simulator takes a hardware keyboard
        field.typeText(Self.title + "\n")
        Thread.sleep(forTimeInterval: 0.7)
        if (field.value(forKey: "hasKeyboardFocus") as? Bool) == true {
            log("\(name): the field still has the focus after the return: one more return")
            field.typeText("\n")
            Thread.sleep(forTimeInterval: 0.7)
        }
        let value = (field.value as? String) ?? ""
        log("\(name): the title's field reads 「\(value)」; keyboard \(app.keyboards.firstMatch.exists ? "UP" : "away")")
        guard !value.isEmpty, value != Self.titlePlaceholder else {
            XCTFail("\(name): a title was typed (the field reads 「\(value)」)")
            keepScreenshot(app, "\(name) — the title")
            return false
        }
        return true
    }

    // MARK: - Waiting, logs, attachments

    /// Waits (at most `timeout` seconds) until a query of `element` answers within 1 s: a freshly booted simulator can be
    /// busy for a minute or two (YearTapUITests, run 41172398011).
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 60) {
        let start = Date()
        while Date().timeIntervalSince(start) < timeout {
            let queried = Date()
            _ = element.frame
            if Date().timeIntervalSince(queried) < 1 { break }
            Thread.sleep(forTimeInterval: 1)
        }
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

    private func failWithTree(_ app: XCUIApplication, _ what: String) {
        keepScreenshot(app, what)
        log("\(what): not found. Elements:\n\(app.debugDescription)")
        XCTFail("\(what) was not found")
    }

    /// A photo of the screen, kept only when the test fails (so a passing run adds no photo to any count).
    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "repeat-sheet " + name
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
    }

    private func log(_ line: String) {
        print("repeat-sheet UI: \(line)")
        NSLog("repeat-sheet UI: %@", line)
    }
}
