import XCTest

/// 1.7 (the owner's request of 2026-12-25): the calendar of an event that is already there, changed in its sheet, on the
/// real screen in screenshot mode with the demo book (`--screenshot-event-writes`: the sheet's save is written there, never
/// to EventKit). iPhone and iPad.
///
/// The event is 「家族旅行」 (all-day, the 9th–13th, of the calendar 「家族」), opened from its bar in the week's all-day band: since
/// 1.8 the bar opens the event's card, and its 「予定を編集」 the sheet.
/// 1. The calendar is changed and saved; the event opened again has the new one, and there is one event as before.
/// 2. `--screenshot-calendar repeating`: the row says that every occurrence changes, 「保存」 asks with 「すべての回を移す」 and
///    without 「この回だけ」 and 「以降すべて」; 「キャンセル」 there writes nothing and keeps the sheet; going on writes it.
/// 3. `read-only` and `invited`: the row only shows the calendar (no button).
/// 4. The list goes back without a choice and the open date editor is still the one open (docs/R1_6_1_CONTRACT.md §3.2);
///    after a choice it is too, but the row 「カレンダー」 is what the sheet shows (on the iPad's card the row was out of sight).
/// 5. `gone`: a save that is refused after it was asked for: its red text, the sheet's last row, comes into sight by itself,
///    and again when the same save is refused again.
/// 6. `repeating-accounts`: the calendar of another account with another change is refused before any question, in sight under
///    the 「繰り返し」 rows; the calendar alone goes on as in 2.
/// 7. The day of `--screenshot-items day`: the event over the photo gets another calendar; the photo stays, and the box over it
///    is still the event's.
/// 8. 1.8, `hidden`: a calendar that is not shown is told under the row, in sight, and in the toast after 「保存」; with another
///    calendar both are gone.
///
/// Nothing is typed. The steps are the `event-calendar UI:` lines; photos are kept only when a test fails.
@MainActor
final class EventCalendarUITests: XCTestCase {
    private enum Words {
        static let bar = "家族旅行（予定を編集）"          // allday.bar.spoken of demo.event.familyTrip
        static let save = "保存"                          // event.save
        static let cancel = "キャンセル"                    // event.cancel
        static let title = "予定を編集"                    // event.title.edit
        static let detail = "予定の詳細"                   // event.title.detail
        static let calendar = "カレンダー"                  // event.calendar
        static let family = "家族"                        // demo.calendar.family
        static let work = "仕事"                          // demo.calendar.work
        static let all = "すべての回を移す"                  // recurrence.allEvents
        static let this = "この回だけ"                      // recurrence.thisEvent
        static let future = "以降すべて"                    // recurrence.futureEvents
        static let sentence = "カレンダーは、前の回も含めて、すべての回で変わります。"   // recurrence.message.calendar
        static let personal = "個人"                      // demo.calendar.personal
        static let allDay = "終日"                        // event.allDay
        static let gone = "登録先のカレンダーが見つかりません"   // event.error.calendarNotFound
        static let hiddenNote = "このカレンダーは表示していないので、予定はページに出ません。"   // a part of event.calendarHiddenNote
        static let hiddenToast = "保存しました。「仕事」は表示していないカレンダーなので、予定はページに出ません。"   // toast.event.hiddenCalendar
        static let alone = "カレンダーだけを変えて保存してください"   // a part of event.error.calendarAlone
    }

    // MARK: - 1. One event

    func testTheCalendarIsChangedAndStaysChanged() {
        continueAfterFailure = false
        let name = "1 one event"
        let app = launch([], name)
        defer { app.terminate() }
        let before = bookCount(app)

        openEvent(app, name)
        choose(app, from: Words.family, to: Words.work, name)
        XCTAssertFalse(text(app, containing: Words.sentence).exists, "\(name): nothing about a series")
        app.buttons[Words.save].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.save]), "\(name): 「保存」 closes the sheet at once, nothing is asked")

        openEvent(app, name)
        XCTAssertTrue(row(app, Words.work).waitForExistence(timeout: 10), "\(name): opened again, the event is of 「\(Words.work)」")
        app.buttons[Words.cancel].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.cancel]), "\(name): closed")
        closeCard(app, name)
        XCTAssertEqual(bookCount(app), before, "\(name): one event, no copy")
    }

    // MARK: - 2. A repeating event

    func testASeriesIsToldAndMovedWhole() {
        continueAfterFailure = false
        let name = "2 repeating"
        let app = launch(["--screenshot-calendar", "repeating"], name)
        defer { app.terminate() }

        openEvent(app, name)
        XCTAssertFalse(text(app, containing: Words.sentence).exists, "\(name): nothing before the change")
        choose(app, from: Words.family, to: Words.work, name)
        XCTAssertTrue(waitUntilHittable(text(app, containing: Words.sentence), timeout: 5), "\(name): the sentence under the row, in sight")

        app.buttons[Words.save].tap()
        XCTAssertTrue(app.buttons[Words.all].waitForExistence(timeout: 10), "\(name): 「\(Words.all)」 is offered")
        XCTAssertFalse(app.buttons[Words.this].exists, "\(name): 「\(Words.this)」 is not")
        XCTAssertFalse(app.buttons[Words.future].exists, "\(name): 「\(Words.future)」 is not")
        dismissQuestion(app, Words.all, name)
        XCTAssertTrue(row(app, Words.work).exists, "\(name): the sheet stays with the choice")

        app.buttons[Words.save].tap()
        XCTAssertTrue(app.buttons[Words.all].waitForExistence(timeout: 10), "\(name): asked again")
        app.buttons[Words.all].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.save]), "\(name): saved")
        openEvent(app, name)
        XCTAssertTrue(reveal(app, row(app, Words.work)), "\(name): opened again, the series is of 「\(Words.work)」")
    }

    // MARK: - 3. Events that cannot move

    func testAnEventThatCannotMoveOnlyShowsItsCalendar() {
        continueAfterFailure = false
        for state in ["read-only", "invited"] {
            let name = "3 \(state)"
            let app = launch(["--screenshot-calendar", state], name)
            bar(app).tap()
            editFromCard(app, name, sheet: state == "invited" ? app.buttons[Words.save] : app.navigationBars[Words.detail])
            // The form's own: the card under the sheet names the calendar too.
            let shown = app.collectionViews.staticTexts.matching(NSPredicate(format: "label == %@", Words.family)).firstMatch
            XCTAssertTrue(reveal(app, shown), "\(name): the calendar is shown")
            XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label CONTAINS %@ AND (label CONTAINS %@ OR value CONTAINS %@)",
                                                            Words.calendar, Words.family, Words.family)).firstMatch.exists,
                           "\(name): and cannot be pressed")
            log("\(name): shown at \(shown.frame), no button")
            app.terminate()
        }
    }

    // MARK: - 4. The date rows

    func testTheOpenDateEditorIsTheSameAfterTheList() {
        continueAfterFailure = false
        let name = "4 date rows"
        let app = launch([], name)
        defer { app.terminate() }
        openEvent(app, name)
        let day = app.buttons.matching(NSPredicate(format: "identifier == %@", "event.date.end.day")).firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 10), "\(name): 「終了」's day")
        day.tap()
        let editor = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", "event.date.picker.endDay")).firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 10), "\(name): its calendar is open")

        let calendar = row(app, Words.family)
        XCTAssertTrue(reveal(app, calendar), "\(name): the row 「カレンダー」")
        calendar.tap()
        XCTAssertTrue(option(app, Words.family).waitForExistence(timeout: 10), "\(name): the list")
        app.navigationBars.buttons.firstMatch.tap()
        checkEndDayIsOpen(app, "\(name): back without a choice")

        choose(app, from: Words.family, to: Words.work, name)
        Thread.sleep(forTimeInterval: 2.5) // longer than the settling of the open editor's scroll (`EventDateSettle.window`)
        XCTAssertTrue(row(app, Words.work).isHittable, "\(name): the row stays in sight")
        checkEndDayIsOpen(app, "\(name): back with a choice")
    }

    // MARK: - 5. A refused save

    func testARefusedSaveShowsItsRedText() {
        continueAfterFailure = false
        let name = "5 refused"
        let app = launch(["--screenshot-calendar", "gone"], name)
        defer { app.terminate() }
        openEvent(app, name)
        choose(app, from: Words.family, to: Words.work, name)
        for time in ["the first time", "again"] {
            app.buttons[Words.save].tap()
            let red = text(app, containing: Words.gone)
            XCTAssertTrue(waitUntilHittable(red, timeout: 10), "\(name): the red text is in sight by itself, \(time)")
            XCTAssertTrue(app.buttons[Words.save].exists, "\(name): the sheet stays")
            log("\(name): \(time) at \(red.frame)")
            drag(app, up: true)
            drag(app, up: true)
        }
        app.buttons[Words.cancel].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.cancel]), "\(name): closed")
    }

    // MARK: - 6. Another account

    func testASeriesGoesToAnotherAccountWithItsCalendarAlone() {
        continueAfterFailure = false
        let name = "6 another account"
        let app = launch(["--screenshot-calendar", "repeating-accounts"], name)
        defer { app.terminate() }
        openEvent(app, name)
        choose(app, from: Words.family, to: Words.personal, name)
        app.buttons[Words.save].tap()
        XCTAssertTrue(app.buttons[Words.all].waitForExistence(timeout: 10), "\(name): the calendar alone goes on")
        dismissQuestion(app, Words.all, name)

        switchAllDayOff(app, name)
        app.buttons[Words.save].tap()
        let red = text(app, containing: Words.alone)
        XCTAssertTrue(waitUntilHittable(red, timeout: 10), "\(name): refused, in sight")
        for answer in [Words.this, Words.future, Words.all] {
            XCTAssertFalse(app.buttons[answer].exists, "\(name): 「\(answer)」 is not asked")
        }
        log("\(name): at \(red.frame)")

        choose(app, from: Words.personal, to: Words.work, name)
        XCTAssertTrue(waitUntilGone(red), "\(name): with another calendar the red text goes")
        app.buttons[Words.save].tap()
        XCTAssertTrue(app.buttons[Words.this].waitForExistence(timeout: 10), "\(name): within the account the other change is asked about")
        XCTAssertTrue(app.buttons[Words.future].exists, "\(name): with both answers")
        dismissQuestion(app, Words.this, name)

        choose(app, from: Words.work, to: Words.personal, name)
        app.buttons[Words.save].tap()
        XCTAssertTrue(waitUntilHittable(red, timeout: 10), "\(name): refused again, in sight again")
    }

    // MARK: - 7. An event over a photo

    func testAnEventOverAPhotoGetsAnotherCalendar() {
        continueAfterFailure = false
        let name = "7 over a photo"
        let photo: (XCUIApplication) -> XCUIElement = {
            $0.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", "item.17a00000-0000-4000-8000-000000000021")).firstMatch
        }
        let app = launch(["--screenshot-items", "day"], name, month: "2028-02", page: "day", first: photo)
        defer { app.terminate() }
        let before = bookCount(app), frame = photo(app).frame
        XCTAssertGreaterThan(frame.height, 0, "\(name): the photo")
        // The photo's lowest fifth, a quarter of its width from the left: the 10:00 box (`ItemsUITests`, 4).
        func openEvent() {
            closeCard(app, name)
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: frame.minX + frame.width * 0.25, dy: frame.maxY - frame.height * 0.2)).tap()
            editFromCard(app, name)
        }
        openEvent()
        choose(app, from: Words.work, to: Words.family, name)
        app.buttons[Words.save].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.save]), "\(name): saved")
        closeCard(app, name)
        XCTAssertTrue(waitUntilHittable(photo(app)), "\(name): the photo is still there")
        XCTAssertEqual(photo(app).frame, frame, "\(name): and has not moved")

        openEvent()
        XCTAssertTrue(reveal(app, row(app, Words.family)), "\(name): the box over the photo is still the event's, now of 「\(Words.family)」")
        app.buttons[Words.cancel].tap()
        XCTAssertTrue(waitUntilGone(app.buttons[Words.cancel]), "\(name): closed")
        closeCard(app, name)
        XCTAssertEqual(bookCount(app), before, "\(name): one event, no copy")
    }

    // MARK: - 8. A calendar that is not shown (1.8)

    func testACalendarThatIsNotShownIsTold() {
        continueAfterFailure = false
        let name = "8 hidden"
        let app = launch(["--screenshot-calendar", "hidden"], name)
        defer { app.terminate() }
        openEvent(app, name)
        let note = text(app, containing: Words.hiddenNote)
        XCTAssertFalse(note.exists, "\(name): 「\(Words.family)」 is shown: nothing to tell")
        choose(app, from: Words.family, to: Words.work, name)
        XCTAssertTrue(waitUntilHittable(note, timeout: 5), "\(name): told under the row, in sight")
        choose(app, from: Words.work, to: Words.personal, name)
        XCTAssertTrue(waitUntilGone(note), "\(name): gone with a calendar that is shown")
        choose(app, from: Words.personal, to: Words.work, name)
        XCTAssertTrue(waitUntilHittable(note, timeout: 5), "\(name): told again")
        app.buttons[Words.save].tap()
        XCTAssertTrue(text(app, containing: Words.hiddenToast).waitForExistence(timeout: 6), "\(name): the toast tells it")
        log("\(name): told in the sheet and after the save")
    }

    /// 「終了」's calendar is the one open editor, and its row is above it (scrolled into sight).
    private func checkEndDayIsOpen(_ app: XCUIApplication, _ name: String) {
        XCTAssertTrue(app.buttons[Words.save].waitForExistence(timeout: 10), "\(name): the sheet")
        let day = app.buttons.matching(NSPredicate(format: "identifier == %@", "event.date.end.day")).firstMatch
        XCTAssertTrue(reveal(app, day, up: true), "\(name): 「終了」's day")
        let editor = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", "event.date.picker.endDay")).firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 10), "\(name): 「終了」's calendar is still the open one")
        let pickers = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "event.date.picker."))
        XCTAssertEqual(pickers.count, 1, "\(name): one editor")
    }

    // MARK: - The steps

    /// Screenshot mode on the week of the demo month 2026-10 in Japanese, portrait, with the writable demo; `first`: what is waited
    /// for on another page.
    private func launch(_ extra: [String], _ name: String, month: String = "2026-10", page: String = "week",
                        first: ((XCUIApplication) -> XCUIElement)? = nil) -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", month, "--screenshot-page", page, "--screenshot-event-writes",
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
        ] + extra
        app.launch()
        log("\(name): launched \(extra.joined(separator: " "))")
        XCTAssertTrue((first?(app) ?? bar(app)).waitForExistence(timeout: 60), "\(name): \(first == nil ? "「家族旅行」 in the band" : "the page")")
        return app
    }

    private func bar(_ app: XCUIApplication) -> XCUIElement { app.buttons[Words.bar].firstMatch }

    private func openEvent(_ app: XCUIApplication, _ name: String) {
        closeCard(app, name)
        XCTAssertTrue(waitUntilHittable(bar(app)), "\(name): the bar can be pressed")
        bar(app).tap()
        editFromCard(app, name)
    }

    /// 1.8: a press on an event opens its card, and the card's 「予定を編集」 the sheet; the card stays under it.
    /// `sheet`: what only the sheet has (its 「保存」; the card's × is 「閉じる」 too, so the view-only sheet is known by its bar).
    private func editFromCard(_ app: XCUIApplication, _ name: String, sheet: XCUIElement? = nil) {
        let edit = app.buttons.matching(NSPredicate(format: "label == %@", Words.title)).firstMatch
        XCTAssertTrue(waitUntilHittable(edit, timeout: 15), "\(name): the card with 「\(Words.title)」")
        edit.tap()
        XCTAssertTrue((sheet ?? app.buttons[Words.save]).waitForExistence(timeout: 15), "\(name): the sheet")
    }

    /// The card's ×, if a card is up: the paper is there again.
    private func closeCard(_ app: XCUIApplication, _ name: String) {
        let close = app.buttons.matching(NSPredicate(format: "identifier == %@", "card.close")).firstMatch
        guard close.exists else { return }
        XCTAssertTrue(waitUntilHittable(close, timeout: 10), "\(name): the card's ×")
        close.tap()
        XCTAssertTrue(waitUntilGone(close), "\(name): the card is closed")
    }

    /// The row 「カレンダー」 as a button whose value is `calendar`.
    private func row(_ app: XCUIApplication, _ calendar: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@ AND value == %@", Words.calendar, calendar)).firstMatch
    }

    /// A line of the pushed list: a button of the calendar's name alone.
    private func option(_ app: XCUIApplication, _ calendar: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", calendar)).firstMatch
    }

    private func text(_ app: XCUIApplication, containing words: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", words)).firstMatch
    }

    /// Presses the row, chooses `new` in the list and waits for the row to show it.
    private func choose(_ app: XCUIApplication, from old: String, to new: String, _ name: String) {
        let present = row(app, old)
        XCTAssertTrue(reveal(app, present), "\(name): the row 「カレンダー」 can be pressed and shows 「\(old)」")
        present.tap()
        let line = option(app, new)
        XCTAssertTrue(line.waitForExistence(timeout: 10), "\(name): 「\(new)」 is in the list")
        for other in [Words.family, "個人", "行事"] {
            XCTAssertTrue(option(app, other).exists, "\(name): 「\(other)」 is in the list")
        }
        line.tap()
        XCTAssertTrue(app.buttons[Words.save].waitForExistence(timeout: 10), "\(name): back on the sheet")
        XCTAssertTrue(waitUntilHittable(row(app, new), timeout: 5), "\(name): the row shows 「\(new)」, in sight without a drag")
        log("\(name): \(old) -> \(new)")
    }

    /// Presses the switch 「終日」 at its own end of the row (its middle does not always switch) until it is off.
    private func switchAllDayOff(_ app: XCUIApplication, _ name: String) {
        let element = app.switches.matching(NSPredicate(format: "label == %@", Words.allDay)).firstMatch
        XCTAssertTrue(reveal(app, element, up: true), "\(name): 「\(Words.allDay)」")
        for _ in 0..<3 where element.value as? String != "0" {
            element.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 0.5)).withOffset(CGVector(dx: -28, dy: 0)).tap()
            Thread.sleep(forTimeInterval: 0.7)
        }
        XCTAssertEqual(element.value as? String, "0", "\(name): 「\(Words.allDay)」 is off")
    }

    /// Closes the question without an answer: its 「キャンセル」 where it has one, else a tap beside it, on the sheet's title.
    private func dismissQuestion(_ app: XCUIApplication, _ answer: String, _ name: String) {
        let cancel = app.sheets.buttons[Words.cancel]
        if cancel.exists {
            cancel.tap()
        } else {
            app.navigationBars.staticTexts[Words.title].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(waitUntilGone(app.buttons[answer]), "\(name): the question is gone")
        XCTAssertTrue(app.buttons[Words.save].exists, "\(name): the sheet is still there")
    }

    /// Whether `element` can be pressed, after at most three short drags in the form's left margin (never on a row's control).
    private func reveal(_ app: XCUIApplication, _ element: XCUIElement, up: Bool = false) -> Bool {
        for drag in 0...3 {
            if element.waitForExistence(timeout: drag == 0 ? 5 : 1), element.isHittable { return true }
            guard drag < 3 else { break }
            self.drag(app, up: up)
        }
        log("not in sight: \(app.debugDescription)")
        return false
    }

    /// One short drag of the form, in its left margin.
    private func drag(_ app: XCUIApplication, up: Bool) {
        let form = app.collectionViews.firstMatch
        let area = form.exists ? form : app
        area.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: up ? 0.45 : 0.8))
            .press(forDuration: 0.05, thenDragTo: area.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: up ? 0.8 : 0.45)))
        Thread.sleep(forTimeInterval: 0.6)
    }

    /// The number of events in the demo book (`events.state`: "count=<n>;…").
    private func bookCount(_ app: XCUIApplication) -> String? {
        let state = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", "events.state")).firstMatch
        guard state.waitForExistence(timeout: 10) else { return nil }
        let raw = (state.value as? String) ?? state.label
        return (raw.isEmpty ? state.label : raw).split(separator: ";").first.map(String.init)
    }

    private func waitUntilHittable(_ element: XCUIElement, timeout: TimeInterval = 20) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !(element.exists && element.isHittable) {
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
        return true
    }

    private func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval = 15) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while element.exists {
            if Date() >= deadline { return false }
            Thread.sleep(forTimeInterval: 0.3)
        }
        return true
    }

    override func tearDown() async throws {
        if let run = testRun, run.totalFailureCount > 0 {
            let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            attachment.name = "event-calendar \(name)"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }

    private func log(_ line: String) {
        print("event-calendar UI: \(line)")
        NSLog("event-calendar UI: %@", line)
    }
}
