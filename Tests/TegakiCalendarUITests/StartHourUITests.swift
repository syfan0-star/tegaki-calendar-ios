import UIKit
import XCTest

/// 1.9: 設定 「表示開始時刻」 on the real screen, on an iPhone and on an iPad: a week or a day opens with the hour at the top edge, on one page
/// and on joined pages; the choice in the settings moves the page behind them; ◀ ▶ on joined pages keep the height; 「今日」 brings the hour
/// back; a card's source page opens at 0:00 and a time in a card at that time, whatever the hour.
///
/// Screenshot mode's demo (2026-10, 「今日」 is Wednesday 10/7 at 10:00), the hour given by `--screenshot-start-hour`, nothing stored. The paper's
/// place is the canvas's probe: `oy / zoom` is the paper y (lu) at the top edge, 80 an hour on the week and 100 on the day.
@MainActor
final class StartHourUITests: ReliefUITestCase {
    private enum Page: String, CaseIterable {
        case week, day
        /// lu an hour.
        var hour: CGFloat { self == .week ? 80 : 100 }
        var next: String { self == .week ? "次の週" : "次の日" }
    }

    private static let row = "settings.startHour"

    /// Launched at 6:00, and ▶: on one page the next page opens at 6:00 too; on joined pages the window slides, and the paper stays at the
    /// height the person was at.
    func testAWeekAndADayOpenAtTheHour() throws {
        for page in Page.allCases {
            for joined in [false, true] {
                let name = "\(page.rawValue) \(joined ? "joined" : "one page")"
                let app = open(page, hour: 6, joined: joined)
                let opened = try settled(app)
                assertTop(opened, 6 * page.hour, "\(name): opened at 6:00")
                keepScreenshot(app, "start hour — \(name)")
                scroll(app, opened, up: 0.35)
                let moved = try settled(app)
                XCTAssertGreaterThan(top(moved), 7 * page.hour, "\(name): the paper follows the finger")
                tap(app, page.next)
                let next = try settled(app, not: moved)
                assertTop(next, joined ? top(moved) : 6 * page.hour, "\(name): ▶ \(joined ? "keeps the height" : "opens at 6:00")")
                app.terminate()
            }
        }
    }

    /// The row says 「自動」 and the paper stands at 0:00; 「6:00」 chosen, the page behind the settings is at 6:00 when they close; 「自動」 again
    /// takes it back to 0:00. The page is the same all along (no window made anew), its zoom too.
    func testTheChoiceMovesThePageBehindTheSettings() throws {
        let app = open(.week, hour: nil, joined: true)
        let before = try settled(app)
        assertTop(before, 0, "「自動」 opens a week at 0:00")
        choose(app, "6:00", from: "自動")
        let six = try settled(app)
        assertTop(six, 6 * Page.week.hour, "6:00 chosen")
        XCTAssertEqual(six.zoom, before.zoom, accuracy: 0.001)
        XCTAssertEqual(six.offset.x, before.offset.x, accuracy: 1)
        choose(app, "自動", from: "6:00")
        let after = try settled(app)
        assertTop(after, 0, "「自動」 again")
        XCTAssertEqual(after.offset.x, before.offset.x, accuracy: 1)
        app.terminate()
    }

    /// 「今日」 with today's page on the screen: scrolled down into the memo, away from the now line (10:00), it goes to the hour, on both paths;
    /// with the now line in sight a joined page stays where it is.
    func testTodayBringsTheHourBackFromTheMemo() throws {
        for joined in [true, false] {
            let name = joined ? "joined" : "one page"
            let app = open(.week, hour: 6, joined: joined)
            let opened = try settled(app)
            if joined {
                tap(app, "今日")
                Thread.sleep(forTimeInterval: 0.8)
                XCTAssertEqual(try settled(app).offset, opened.offset, "\(name): the now line is in sight, nothing moves")
            }
            for _ in 0..<2 { scroll(app, try settled(app), up: 0.6) }
            let memo = try settled(app)
            XCTAssertGreaterThan(top(memo), 11 * Page.week.hour, "\(name): the now line is above the screen")
            tap(app, "今日")
            let back = try settled(app, not: memo)
            assertTop(back, 6 * Page.week.hour, "\(name): 「今日」")
            XCTAssertEqual(back.offset.x, opened.offset.x, accuracy: 1, name)
            app.terminate()
        }
    }

    /// 「元のページで見る」 of the week's handwriting in a day's card opens the week from 0:00, since the line may stand above the hour, on both paths.
    func testTheSourcePageOpensFromMidnight() throws {
        for joined in [true, false] {
            let name = joined ? "joined" : "one page"
            let app = open(.day, hour: 6, joined: joined, extra: ["--screenshot-card", "day:2026-10-07"])
            try landed(app, .day)
            try openSource(app, "週のページ")
            gone(app, .day)
            let shown = try settled(app)
            XCTAssertTrue(shown.page.hasPrefix(joined ? "span~week" : "w-2026-10-05"), "\(name): \(shown.page)")
            assertTop(shown, 0, "\(name): the source page")
            app.terminate()
        }
    }

    /// A time in an event's memo (10:15) with 12:00 chosen: the day opens where it does without a choice, with that time on the screen.
    func testATimeInACardWinsOverTheHour() throws {
        let app = open(.week, hour: 12, joined: true, extra: ["--screenshot-card", "event:demo-24"])
        try landed(app, .event)
        try pressWords(app, "10:15", in: .event)
        gone(app, .event)
        let shown = try settled(app)
        XCTAssertTrue(shown.page.hasPrefix("span~day"), shown.page)
        let line = 1025 * shown.zoom - shown.offset.y
        XCTAssertTrue(line > 0 && line < shown.frame.height, "10:15 is on the screen (\(line) of \(shown.frame.height))")
        XCTAssertLessThan(top(shown), 1025, "not at 12:00")
        app.terminate()
    }

    // MARK: - Steps

    private func open(_ page: Page, hour: Int?, joined: Bool, extra: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", page.rawValue, "--screenshot-relief", "on",
                               "--screenshot-probe", "--screenshot-event-writes", "--screenshot-span", joined ? "on" : "off"]
            + (hour.map { ["--screenshot-start-hour", "\($0)"] } ?? []) + extra
            + ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP", "-allowFingerDrawing", "NO", "-allowFingerDrawingChosen", "YES"]
        app.launch()
        log("launched: \(app.launchArguments.joined(separator: " "))")
        return app
    }

    /// The paper y (lu) at the top edge.
    private func top(_ screen: ReliefUIScreen) -> CGFloat { screen.offset.y / max(screen.zoom, 0.0001) }

    /// At `y`, or at most the opening's 8 pt earlier (the screen's estimate of the zoom), and never more than a point later.
    private func assertTop(_ screen: ReliefUIScreen, _ y: CGFloat, _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        let late = (top(screen) - y) * screen.zoom
        log("\(what): the top edge at \(top(screen)) lu, \(late) pt past \(y)")
        XCTAssertTrue(late <= 1 && late >= -8.5, "\(what): the top edge at \(top(screen)) lu, not \(y)", file: file, line: line)
    }

    /// The paper at rest somewhere else than `before`: its place or its page.
    private func settled(_ app: XCUIApplication, not before: ReliefUIScreen) throws -> ReliefUIScreen {
        _ = wait(.page) { self.look(app).map { $0.place != before.place } ?? false }
        return try settled(app)
    }

    /// One finger moves the paper up by `up` of its height, held at the end (no coasting).
    private func scroll(_ app: XCUIApplication, _ screen: ReliefUIScreen, up: CGFloat) {
        let frame = screen.frame, x = frame.midX
        coordinate(app, CGPoint(x: x, y: frame.minY + frame.height * 0.8))
            .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: x, y: frame.minY + frame.height * (0.8 - up))), withVelocity: 500, thenHoldForDuration: 0.4)
    }

    private func tap(_ app: XCUIApplication, _ button: String, file: StaticString = #filePath, line: UInt = #line) {
        let element = app.buttons[button]
        XCTAssertTrue(element.waitForExistence(timeout: Wait.page.rawValue), "「\(button)」", file: file, line: line)
        element.tap()
        log("tapped 「\(button)」")
    }

    /// The settings opened, the row (which shows `current`) brought up, its list opened, `choice` chosen, the settings closed.
    private func choose(_ app: XCUIApplication, _ choice: String, from current: String) {
        tap(app, "設定")
        let done = app.buttons["完了"], row = app.buttons.matching(identifier: Self.row).firstMatch
        XCTAssertTrue(done.waitForExistence(timeout: Wait.sheet.rawValue), "the settings")
        let window = app.windows.firstMatch.frame
        for _ in 0..<12 where !(row.exists && row.isHittable && row.frame.maxY < window.maxY - 120) {
            coordinate(app, CGPoint(x: window.midX, y: window.midY + window.height * 0.15))
                .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: window.midX, y: window.midY - window.height * 0.1)), withVelocity: 500,
                       thenHoldForDuration: 0.3)
        }
        XCTAssertTrue(row.exists && row.isHittable, "「表示開始時刻」 is in the settings")
        XCTAssertTrue("\(row.label) \((row.value as? String) ?? "")".contains(current), "the row shows \(current): \(row.label) \((row.value as? String) ?? "")")
        keepScreenshot(app, "start hour — the row, \(current)")
        row.tap()
        let option = app.buttons[choice].exists ? app.buttons[choice] : app.staticTexts[choice]
        XCTAssertTrue(option.waitForExistence(timeout: Wait.sheet.rawValue), "「\(choice)」 in the list")
        keepScreenshot(app, "start hour — the list")
        option.tap()
        XCTAssertTrue(wait(.sheet) { row.exists && row.isHittable && "\(row.label) \((row.value as? String) ?? "")".contains(choice) }, "the row shows \(choice)")
        done.tap()
        XCTAssertTrue(wait(.sheet) { !done.exists }, "the settings closed")
        log("chose 「\(choice)」")
    }

    /// The picture of the handwriting of `source` on the day's card, brought on the card and held down; 「元のページで見る」 of its menu.
    private func openSource(_ app: XCUIApplication, _ source: String) throws {
        let picture = try brought(app, source, on: .day)
        log("the picture 「\(source)」 at \(text(of: picture))")
        coordinate(app, CGPoint(x: picture.midX, y: picture.midY)).press(forDuration: 1.2)
        let menu = app.buttons["元のページで見る"]
        XCTAssertTrue(menu.waitForExistence(timeout: Wait.card.rawValue), "「元のページで見る」")
        keepScreenshot(app, "start hour — the menu of the source")
        menu.tap()
    }

    /// A press on the words `words` of the card.
    private func pressWords(_ app: XCUIApplication, _ words: String, in face: Face) throws {
        let place = try brought(app, words, on: face)
        log("press: 「\(words)」 at \(text(of: place))")
        coordinate(app, CGPoint(x: place.midX, y: place.midY)).tap()
    }

    /// The frame of the element called `label` on the card (the largest of that name), the card's contents moved up until it is whole on it.
    private func brought(_ app: XCUIApplication, _ label: String, on face: Face) throws -> CGRect {
        var found = CGRect.zero
        for _ in 0..<12 {
            let card = try landed(app, face)
            let places = card.elements { $0.label == label }.map(\.frame)
            found = places.max { $0.width * $0.height < $1.width * $1.height } ?? .zero
            let room = card.frame.insetBy(dx: 0, dy: 50)
            if found.height > 0, found.minY >= room.minY, found.maxY <= room.maxY { return found }
            let up = found.height == 0 || found.maxY > room.maxY, x = card.frame.maxX - 12
            coordinate(app, CGPoint(x: x, y: card.frame.midY + (up ? 90 : -90)))
                .press(forDuration: 0.05, thenDragTo: coordinate(app, CGPoint(x: x, y: card.frame.midY + (up ? -90 : 90))), withVelocity: 400, thenHoldForDuration: 0.3)
        }
        keepScreenshot(app, "start hour — no 「\(label)」")
        XCTFail("「\(label)」 is not on the card")
        return found
    }
}
