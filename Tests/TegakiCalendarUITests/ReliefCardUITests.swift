import UIKit
import XCTest

/// 1.8 (docs/R1_8_CONTRACT.md §5.5, 0r-41): the relief's cards on the real screen (build.yml's ui-tests, iPhone 17; the iPad's step takes
/// 1–4 and 6), in screenshot mode on 2026-10 with `--screenshot-relief on`, `--screenshot-probe` and `--screenshot-event-writes` (the demo
/// events in a book of memory, so the edit sheet opens and `events.state` reads out), in Japanese and in portrait, one launch a test.
///
/// Only presses, buttons, names and frames: hold then up, the flicks and the header's swipe up are the unit tests' (T5, T7) and the
/// person's table. Everything a test waits for has a name, a reason and a limit (`Wait`), is asked again every `lookGap` and once more
/// after the limit, and nothing is slept through. Every step is a `relief UI:` line. A press that the machine held 250 ms or longer (the
/// paper's own `Df@` to `Uf@`) opens nothing by design (§3.1 row 17a): it alone is pressed again, at most twice, and logged.
///
/// 1. `testPressingAnEventOpensItsCardAndCloseGivesThePaperBack`: the week's 歯科 (10/7 14:00) → its card (`card.event`); × closes it; the
///    paper, its handwriting and the event are as before and the same press opens the same card again. A timed box is an element of its own
///    only while VoiceOver runs (1.5), so 「元の箱の要素がある」 is read from `events.state` and from that second press.
/// 2. `testPressingADayOpensItsCardAndTheHeaderGoesToTheNextDay`: the month's 10/8, below its chip → `card.day`; › → 10/9, ‹ → 10/8, × closes.
/// 3. `testADayWithoutContentsOpensNoCardAndADateOpensTheDay`: 10/1 (nothing on any page) → no card and the month stays; the number of 10/8
///    (a day with contents) → that day's page, no card. On the iPhone with 「指でも書く」 on (its default): the press's own dot makes 10/1 no
///    day with contents, and it stays.
/// 4. `testTheDayCardsEventGoesBackToTheDayAndEdits`: 10/8's card, 「開く ›」 of its event → `card.event` over it; 「‹ 10月8日」 → `card.day`;
///    again 「開く ›」, 「予定を編集」 → the sheet, 「キャンセル」 → the event's card is still there.
/// 5. `testWithTheFingerWritingAPressThatOpensACardLeavesNoDot` (iPhone, 「指でも書く」 on): 1's press → card → × → the paper's strokes as before;
///    the same on the day of 10/7, whose card comes before PencilKit's ink (it waits for no second tap).
/// 6. `testADateOfTheWeeksHeaderOpensTheDay`: a press on 10/8 in the header → that day's page, no card (a press that did not swipe is passed on).
@MainActor
final class ReliefCardUITests: ReliefUITestCase {
    func testPressingAnEventOpensItsCardAndCloseGivesThePaperBack() throws {
        let app = launch(page: "week", at: Paper.weekAfternoon)
        defer { app.terminate() }
        let before = try settled(app)
        XCTAssertEqual(before.event(Sample.dentist), Sample.dentistTime, "the demo's 歯科 is where the test presses")

        try press(app, before, Paper.week(column: 2, hour: 14.5), "歯科")
        let card = try landed(app, .event)
        XCTAssertTrue(card.says(Sample.dentistTitle), "the card is 歯科's: \(card.words)")
        keepScreenshot(app, "relief — an event's card")

        try pressButton(app, Ids.close, "×")
        gone(app, .event)
        let after = try settled(app)
        XCTAssertEqual(after.paper, before.paper, "the same paper, at the same place, with the same handwriting")
        XCTAssertEqual(after.events, before.events, "no event moved")

        try press(app, after, Paper.week(column: 2, hour: 14.5), "歯科 again")
        let again = try landed(app, .event)
        XCTAssertTrue(again.says(Sample.dentistTitle), "its box is there again: \(again.words)")
    }

    func testPressingADayOpensItsCardAndTheHeaderGoesToTheNextDay() throws {
        let app = launch(page: "month", at: Paper.monthFirstRows)
        defer { app.terminate() }
        let before = try settled(app)

        try press(app, before, Paper.month(column: 3, row: 1, down: 0.82), "10/8, below its chip")
        let card = try landed(app, .day)
        XCTAssertTrue(card.says("10月8日"), "the card is 10/8's: \(card.words)")
        keepScreenshot(app, "relief — a day's card")

        try pressButton(app, Ids.next, "›")
        try landed(app, .day, saying: "10月9日", "› goes to the next day with contents")
        try pressButton(app, Ids.previous, "‹")
        try landed(app, .day, saying: "10月8日", "‹ comes back")

        try pressButton(app, Ids.close, "×")
        gone(app, .day)
        XCTAssertEqual(try settled(app).paper, before.paper, "the month as before")
    }

    func testADayWithoutContentsOpensNoCardAndADateOpensTheDay() throws {
        let writes = UIDevice.current.userInterfaceIdiom != .pad
        let app = launch(page: "month", at: Paper.monthFirstRows, fingerWrites: writes)
        defer { app.terminate() }
        let before = try settled(app)

        let empty = Paper.month(column: 3, row: 0, down: 0.82)
        try press(app, before, empty, "10/1, which holds nothing", opens: false)
        staysAway(app, "10/1 holds nothing")
        let same = try settled(app)
        XCTAssertEqual(same.place, before.place, "the month stays")
        XCTAssertEqual(same.lines, before.lines.map { $0 + (writes ? 1 : 0) }, "the dot a writing finger left stays, as before 1.8: \(same.trace)")
        closePaperMenu(app, same.onScreen(empty))

        try pressNumber(app, same, Paper.monthNumber(column: 3, row: 1), "the number of 10/8")
        try showsDay(app, "2026-10-08", "10月8日")
        staysAway(app, "a date is its day's page")
    }

    func testTheDayCardsEventGoesBackToTheDayAndEdits() throws {
        let app = launch(page: "month", at: Paper.monthFirstRows)
        defer { app.terminate() }
        let before = try settled(app)
        try press(app, before, Paper.month(column: 3, row: 1, down: 0.82), "10/8, below its chip")
        let day = try landed(app, .day)

        try pressOpen(app, day, Sample.reportTitle)
        let event = try landed(app, .event)
        XCTAssertTrue(event.says(Sample.reportTitle), "the event's card over the day's: \(event.words)")
        try pressButton(app, Ids.back, "‹ 10月8日")
        let back = try landed(app, .day)
        XCTAssertTrue(back.says("10月8日"), "back on the day's card: \(back.words)")

        try pressOpen(app, back, Sample.reportTitle)
        try landed(app, .event)
        try pressButton(app, Words.edit, "「\(Words.edit)」")
        XCTAssertTrue(wait(.sheet) { self.sheetIsUp(app) }, "「\(Words.edit)」 opened the sheet")
        keepScreenshot(app, "relief — the sheet over the card")
        let cancel = app.buttons.matching(NSPredicate(format: "label == %@", Words.cancel)).firstMatch
        XCTAssertTrue(wait(.sheet) { cancel.exists && cancel.isHittable }, "the sheet has 「\(Words.cancel)」")
        cancel.tap()
        XCTAssertTrue(wait(.sheet) { !self.sheetIsUp(app) }, "「\(Words.cancel)」 closed the sheet")
        let left = try landed(app, .event)
        XCTAssertTrue(left.says(Sample.reportTitle), "the event's card is still there: \(left.words)")
    }

    func testWithTheFingerWritingAPressThatOpensACardLeavesNoDot() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom == .pad, "the iPhone's form (§5.5)")
        for (page, corner, event) in [("week", Paper.weekAfternoon, Paper.week(column: 2, hour: 14.5)), ("day", Paper.dayMorning, Paper.day(hour: 14.5))] {
            let app = launch(page: page, at: corner, fingerWrites: true)
            defer { app.terminate() }
            // The paper as the press found it (a press the machine held leaves its own dot, `press`).
            let before = try press(app, settled(app), event, "歯科")
            try landed(app, .event)
            var now: ReliefUIScreen?
            let clean = wait(.tap) {
                now = self.look(app)
                return now?.strokes == before.strokes
            }
            XCTAssertTrue(clean, "no dot of the press is left on the \(page)'s paper: \(before.strokes) -> \(now?.strokes ?? "-") (\(now?.trace ?? "-"))")
            try pressButton(app, Ids.close, "×")
            gone(app, .event)
            XCTAssertEqual(try settled(app).strokes, before.strokes, "nor after the card closed")
        }
    }

    func testADateOfTheWeeksHeaderOpensTheDay() throws {
        let app = launch(page: "week", at: Paper.weekAfternoon)
        defer { app.terminate() }
        _ = try settled(app)
        // 「2026年10月8日(木)（日表示へ）」 (`header.day.spoken`).
        let date = app.buttons.matching(NSPredicate(format: "label CONTAINS %@ AND label CONTAINS %@", "10月8日", Words.toDay)).firstMatch
        XCTAssertTrue(wait(.launch) { date.exists && date.isHittable }, "10/8 is in the week's header")
        log("press: 10/8 in the header at \(text(of: date.frame))")
        date.tap()
        try showsDay(app, "2026-10-08", "10月8日")
        staysAway(app, "a press on a date is its day's page, not its card")
    }

    // MARK: - Steps of these tests

    /// 「開く ›」 of the event `title` on the day's card: the one nearest to the event's words. VoiceOver is not told of it (the words are its
    /// button, §3.15), so it is pressed where it is drawn.
    private func pressOpen(_ app: XCUIApplication, _ card: ReliefUICard, _ title: String) throws {
        let row = try XCTUnwrap(card.element { $0.label.contains(title) && $0.frame.height > 0 }, "the day's card has 「\(title)」: \(card.words)")
        let open = try XCTUnwrap(card.elements { $0.label == Words.open }.min { abs($0.frame.midY - row.frame.midY) < abs($1.frame.midY - row.frame.midY) },
                                 "「\(title)」 has 「\(Words.open)」: \(card.words)")
        log("press: 「\(Words.open)」 of 「\(title)」 at \(text(of: open.frame)) (its words \(text(of: row.frame)))")
        coordinate(app, CGPoint(x: open.frame.midX, y: open.frame.midY)).tap()
    }

    /// PencilKit's own menu (「すべてを選択」「空白を挿入」), which a finger's press on empty paper brings about half a second later, as in every
    /// version: the next press only closes it. So one more press at the empty `place`, away from the menu, closes it when it came.
    private func closePaperMenu(_ app: XCUIApplication, _ place: CGPoint) {
        let menu = paperMenu(app)
        guard wait(.paperMenu, { menu.exists }) else { return log("the paper's menu did not come") }
        log("press: the empty place again, to close the paper's menu, at \(text(place))")
        coordinate(app, place).tap()
        XCTAssertTrue(wait(.paperMenu) { !menu.exists }, "the paper's menu went")
    }

    private func paperMenu(_ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", Words.paperMenu)).firstMatch
    }

    /// A press on a date's number, which goes to its day. PencilKit's menu that came later than `Wait.paperMenu` takes the press for
    /// itself: only when it was up and the page stayed, the number is pressed once more (logged).
    private func pressNumber(_ app: XCUIApplication, _ screen: ReliefUIScreen, _ number: CGPoint, _ what: String) throws {
        let menu = paperMenu(app)
        var sawMenu = menu.exists
        try press(app, screen, number, what, awaitsTap: false)
        let went = wait(.tap) {
            if let page = self.look(app)?.page { if page != screen.page { return true } }
            sawMenu = sawMenu || menu.exists
            return false
        }
        guard !went, sawMenu else { return }
        log("press: \(what) again, for the paper's menu came late and took the press")
        try press(app, screen, number, what, awaitsTap: false)
    }

    private func sheetIsUp(_ app: XCUIApplication) -> Bool {
        // The sheet's bar carries its title as its identifier (UIKit); the card's button of the same words has none.
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@", Words.edit)).firstMatch.exists
    }

    /// The page is `day`'s and its title says `words`. A joined window's canvas names only its kind (`span~day~<n>`), and its title is the
    /// day in the middle, which on an iPad is the next one: there the day's date in the header, left of the middle, will do.
    private func showsDay(_ app: XCUIApplication, _ day: String, _ words: String) throws {
        var last: ReliefUIScreen?
        let shown = wait(.page) {
            last = self.look(app)
            return last?.page == "d-\(day)" || last?.page.hasPrefix("span~day~") == true
        }
        XCTAssertTrue(shown, "the page of \(day) (page \(last?.page ?? "-"))")
        let title = app.descendants(matching: .any).matching(identifier: Ids.title).firstMatch
        let date = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", words)).firstMatch
        let told = wait(.page) {
            (title.exists && title.label.contains(words))
                || (last?.page.hasPrefix("span~") == true && date.exists && date.frame.midX > 0 && date.frame.midX < app.frame.midX)
        }
        XCTAssertTrue(told, "the title says \(words) (「\(title.exists ? title.label : "-")」)")
        log("shown: the page \(last?.page ?? "-"), its title 「\(title.exists ? title.label : "-")」")
    }
}

// MARK: - What the relief's UI tests share

/// The launch, the looks and the waits of `ReliefCardUITests` and `BandInkUITests` (no test of its own).
@MainActor
class ReliefUITestCase: XCTestCase {
    /// What a test waits for, at most how long, and why.
    enum Wait: TimeInterval {
        /// The app's first page: a simulator that has just booted loads the app and answers XCTest's first look late.
        case launch = 60
        /// A press reached the paper: the paper waits 0.3 s for a second tap before it tells one (`T` of the trace).
        case tap = 10
        /// A card came, went or changed its face: its motions are 0.6 s, 0.47 s and 0.25 s, on a machine that draws on its processor.
        case card = 15
        /// Another page: its canvas is made anew.
        case page = 20
        /// The edit sheet came or went (UIKit's slide).
        case sheet = 16
        /// A line written, or taken back, is in the row's page.
        case ink = 12
        /// PencilKit's own menu after a press on empty paper: it comes about half a second after the press, and fades when it goes.
        case paperMenu = 4
        /// A card that must not come: one that a press opens is in the tree in the turn of the press, for longer than this look for it.
        case noCard = 2
    }

    /// The names of the screen's parts that the tests read or press.
    enum Ids {
        static let canvas = "ink-canvas"
        static let events = "events.state"
        static let span = "span.state"
        static let title = "page.title"
        static let band = "band.probe"
        static let close = "card.close"
        static let previous = "card.previous"
        static let next = "card.next"
        static let back = "card.back"
    }

    enum Words {
        static let edit = "予定を編集"
        static let cancel = "キャンセル"
        static let undo = "元に戻す"
        static let toDay = "日表示へ"
        static let open = "開く ›"
        static let paperMenu = ["すべてを選択", "空白を挿入"]
    }

    /// The demo's events the tests press (`ScreenshotMode.demoEvents`).
    enum Sample {
        static let dentist = "demo-26"
        static let dentistTitle = "歯科"
        static let dentistTime = "2026-10-07T14:00/2026-10-07T15:00"
        static let reportTitle = "資料提出"
    }

    /// Which face a card shows (`FlipCardHostView.identifier`).
    enum Face: String {
        case day = "card.day"
        case event = "card.event"
    }

    /// The pages of 2026-10 in lu (`PaperSpec`; the week of Monday 10/5, the month's rows of 175 from Monday 9/28), and the corners
    /// (`--screenshot-offset`) that bring what a test presses on an iPhone's screen.
    enum Paper {
        static let weekAfternoon = CGPoint(x: 400, y: 1000)
        static let dayMorning = CGPoint(x: 0, y: 1000)
        static let monthFirstRows = CGPoint(x: 560, y: 60)
        /// The week's row all day: 10/6 (no all-day event).
        static let weekTuesday = CGPoint(x: 220, y: 0)

        static func weekX(column: Int, across: CGFloat = 0.5) -> CGFloat {
            64 + (CGFloat(column) + across) * (1400 - 64) / 7
        }

        static func week(column: Int, hour: CGFloat) -> CGPoint {
            CGPoint(x: weekX(column: column), y: hour * 80)
        }

        /// In the events' column of the day.
        static func day(hour: CGFloat) -> CGPoint {
            CGPoint(x: 300, y: hour * 100)
        }

        /// `down`: the share of the row's height.
        static func month(column: Int, row: Int, down: CGFloat) -> CGPoint {
            CGPoint(x: (CGFloat(column) + 0.5) * 200, y: (CGFloat(row) + down) * 175)
        }

        /// The middle of the date's number: the date's frame (192 × 24) begins 4 lu into its cell, the number stands at its left end.
        static func monthNumber(column: Int, row: Int) -> CGPoint {
            CGPoint(x: CGFloat(column) * 200 + 4 + 12, y: CGFloat(row) * 175 + 4 + 12)
        }
    }

    /// Between two looks at the screen. A press never comes sooner than this after another, so no two of them are a double tap (0.3 s).
    static let lookGap: TimeInterval = 0.35
    /// The app's own limit of a tap that opens a card (`ReliefNumbers.holdNoOpen`), ms.
    static let heldPress = 250

    // MARK: Launching and looking

    /// The app on 2026-10's `page` in relief, on an iPhone at twice its opening zoom with `corner` (lu) at the top left. The joined
    /// window instead of the one page when the runner is given `TEGAKI_RELIEF_SPAN=1` (no job passes it: the lead's check).
    func launch(page: String, at corner: CGPoint, fingerWrites: Bool = false, extra: [String] = []) -> XCUIApplication {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        let phone = UIDevice.current.userInterfaceIdiom != .pad
        let joined = ProcessInfo.processInfo.environment["TEGAKI_RELIEF_SPAN"] == "1"
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", page, "--screenshot-relief", "on",
            "--screenshot-probe", "--screenshot-event-writes", "--screenshot-span", joined ? "on" : "off",
        ] + (phone ? ["--screenshot-zoom", "2", "--screenshot-offset", "\(Int(corner.x)),\(Int(corner.y))"]
            : ["--screenshot-offset", "0,\(page == "week" ? Int(corner.y) : 0)"]) + extra + [
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP",
            "-allowFingerDrawing", fingerWrites ? "YES" : "NO", "-allowFingerDrawingChosen", "YES",
        ]
        app.launch()
        log("launched: \(app.launchArguments.joined(separator: " "))")
        return app
    }

    /// One look at the paper and the demo's book (nil while the canvas is not there).
    func look(_ app: XCUIApplication) -> ReliefUIScreen? {
        guard let canvas = snapshot(app, Ids.canvas), let raw = canvas.value as? String else { return nil }
        let span = snapshot(app, Ids.span)
        return ReliefUIScreen(raw: raw, frame: canvas.frame, events: Self.words(of: snapshot(app, Ids.events)), span: Self.words(of: span))
    }

    /// The paper at rest: two looks alike, no touch on it, the demo's events read.
    func settled(_ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) throws -> ReliefUIScreen {
        var last: ReliefUIScreen?
        let calm = wait(.launch) {
            let now = self.look(app)
            defer { last = now }
            guard let now, now.isReady, let last else { return false }
            return now == last
        }
        if !calm { log("not settled: \(last?.raw ?? "no 「ink-canvas」")\n\(app.debugDescription)") }
        XCTAssertTrue(calm, "the paper came to rest (\(last?.raw ?? "no 「ink-canvas」"))", file: file, line: line)
        let screen = try XCTUnwrap(last, file: file, line: line)
        log("settled: page \(screen.page) zoom \(screen.zoom) offset \(text(screen.offset)) canvas \(text(of: screen.frame)) strokes \(screen.strokes)")
        return screen
    }

    /// Whether `condition` came within `limit`, asked every `lookGap` and once more after it.
    func wait(_ limit: Wait, _ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(limit.rawValue)
        while Date() < deadline {
            if condition() { return true }
            Thread.sleep(forTimeInterval: Self.lookGap)
        }
        return condition()
    }

    /// The element named `identifier` and all in it, in one look; nil when it is not there. `snapshot()` throws where `frame` and `label`
    /// would record a failure of XCTest's own (docs/R1_5.md, D1''').
    func snapshot(_ app: XCUIApplication, _ identifier: String) -> XCUIElementSnapshot? {
        let element = app.descendants(matching: .any).matching(identifier: identifier).firstMatch
        return element.exists ? try? element.snapshot() : nil
    }

    private static func words(of element: XCUIElementSnapshot?) -> String {
        guard let element else { return "" }
        if let value = element.value as? String, !value.isEmpty { return value }
        return element.label
    }

    // MARK: Pressing

    /// A press on the paper at `point` (lu of the page), and the paper's own word that it was a tap (`T`; not asked when the page goes).
    /// A slow machine may hold the finger down longer than a tap that opens a card may take (`heldPress`): by design such a press opens
    /// nothing, so with `opens` it is pressed again, at most twice. A shorter press is never repeated: the test falls where no card comes.
    /// Returns the paper as the last press found it.
    @discardableResult
    func press(_ app: XCUIApplication, _ screen: ReliefUIScreen, _ point: CGPoint, _ what: String, awaitsTap: Bool = true,
               opens: Bool = true) throws -> ReliefUIScreen {
        var screen = screen
        for again in [true, true, false] {
            let place = screen.onScreen(point)
            XCTAssertTrue(screen.frame.insetBy(dx: 8, dy: 8).contains(place), "\(what) is on the screen: \(text(place)) in \(text(of: screen.frame))")
            log("press: \(what) at \(text(place)) (\(text(point)) lu)")
            coordinate(app, place).tap()
            guard awaitsTap else { return screen }
            var trace = ""
            let told = wait(.tap) {
                trace = self.look(app)?.trace ?? ""
                return ReliefUIScreen.taps(in: trace) > ReliefUIScreen.taps(in: screen.trace)
            }
            XCTAssertTrue(told, "\(what): the paper took the press as a tap (\(trace))")
            guard opens, again, let held = ReliefUIScreen.held(in: trace), held >= Self.heldPress else { return screen }
            // The trace's ms are when the paper heard of the finger, the app goes by the touch's own time: on a slow machine a press that was
            // short enough can be written down as a longer one. Its card is there then, and a second press would be on the card.
            if wait(.noCard, { self.cardIsThere(app) }) {
                log("press: \(what) was written down as \(held) ms, and opened its card")
                return screen
            }
            log("press: \(what) was held \(held) ms by the machine: once more")
            screen = try settled(app)
        }
        return screen
    }

    /// A press in the middle of a card's button, where the button is drawn (by its frame, as a finger does: `tap()` first asks
    /// VoiceOver's hit test for the element, which does not answer inside a card).
    func pressButton(_ app: XCUIApplication, _ identifier: String, _ what: String, file: StaticString = #filePath, line: UInt = #line) throws {
        var frame = CGRect.zero
        let there = wait(.card) {
            let now = self.cardButton(app, identifier)
            defer { frame = now ?? .zero }
            return now != nil && now == frame
        }
        XCTAssertTrue(there, "\(what) (\(identifier)) is on the card", file: file, line: line)
        log("press: \(what) at \(text(of: frame))")
        coordinate(app, CGPoint(x: frame.midX, y: frame.midY)).tap()
    }

    /// The frame of a card's button found by its identifier or its words, with its middle on the card.
    private func cardButton(_ app: XCUIApplication, _ name: String) -> CGRect? {
        for face in [Face.event, .day] {
            guard let card = snapshot(app, face.rawValue).map(ReliefUICard.init) else { continue }
            return card.element { $0.elementType == .button && ($0.identifier == name || $0.label == name) }
                .map(\.frame).flatMap { card.frame.contains(CGPoint(x: $0.midX, y: $0.midY)) ? $0 : nil }
        }
        return nil
    }

    func coordinate(_ app: XCUIApplication, _ point: CGPoint) -> XCUICoordinate {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0)).withOffset(CGVector(dx: point.x, dy: point.y))
    }

    // MARK: The card

    /// The card showing `face`, at rest (two looks with the same frame).
    @discardableResult
    func landed(_ app: XCUIApplication, _ face: Face, saying words: String = "", _ why: String = "",
                file: StaticString = #filePath, line: UInt = #line) throws -> ReliefUICard {
        var last: ReliefUICard?
        let there = wait(.card) {
            let now = self.snapshot(app, face.rawValue).map(ReliefUICard.init)
            defer { last = now }
            guard let now, let last, now.frame == last.frame, now.frame.width > 0 else { return false }
            return words.isEmpty || now.says(words)
        }
        if !there { keepScreenshot(app, "relief — no \(face.rawValue)") }
        XCTAssertTrue(there, "\(why.isEmpty ? "the card" : why): \(face.rawValue)\(words.isEmpty ? "" : " saying \(words)") (\(last?.words ?? "no card"))",
                      file: file, line: line)
        let card = try XCTUnwrap(last, file: file, line: line)
        log("card: \(face.rawValue) at \(text(of: card.frame)): \(card.words)")
        return card
    }

    /// The card went (its views leave the tree when its way back ends).
    func gone(_ app: XCUIApplication, _ face: Face, file: StaticString = #filePath, line: UInt = #line) {
        let away = wait(.card) { !self.cardIsThere(app) }
        XCTAssertTrue(away, "× closed \(face.rawValue)", file: file, line: line)
        log("card: gone")
    }

    /// No card comes, looked for as long as `Wait.noCard`.
    func staysAway(_ app: XCUIApplication, _ why: String, file: StaticString = #filePath, line: UInt = #line) {
        let came = wait(.noCard) { self.cardIsThere(app) }
        XCTAssertFalse(came, "no card: \(why)", file: file, line: line)
        log("card: none (\(why))")
    }

    func cardIsThere(_ app: XCUIApplication) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier == %@ OR identifier == %@", Face.day.rawValue, Face.event.rawValue))
            .firstMatch.exists
    }

    // MARK: Writing down

    func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func text(_ point: CGPoint) -> String {
        String(format: "(%.1f, %.1f)", Double(point.x), Double(point.y))
    }

    @nonobjc func text(of rect: CGRect) -> String {
        String(format: "(%.1f, %.1f, %.1f × %.1f)", Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height))
    }

    func log(_ line: String) {
        print("relief UI: \(line)")
        NSLog("relief UI: %@", line)
    }
}

/// The canvas's probe (`InkCanvasView.Coordinator.probeValue()`), the demo's events and the window's state, in one look.
struct ReliefUIScreen: Equatable {
    let raw: String
    let frame: CGRect
    /// `events.state`: `count=<n>;<id> <start>/<end>;…`.
    let events: String
    private let values: [String: String]
    /// The focus page's left edge in a joined window (lu).
    private let origin: CGFloat

    init(raw: String, frame: CGRect, events: String, span: String) {
        self.raw = raw
        self.frame = frame
        self.events = events
        values = Self.fields(raw)
        origin = Self.fields(span)["origin"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0
    }

    /// `key=value` pairs joined by `;`.
    static func fields(_ raw: String) -> [String: String] {
        var out: [String: String] = [:]
        for part in raw.split(separator: ";") {
            guard let equals = part.firstIndex(of: "=") else { continue }
            out[String(part[..<equals])] = String(part[part.index(after: equals)...])
        }
        return out
    }

    /// How many finger taps the paper told (`T@<ms>`).
    static func taps(in trace: String) -> Int {
        trace.split(separator: " ").filter { $0.hasPrefix("T@") }.count
    }

    /// How long the last finger of `trace` was down (ms, `Df@` to `Uf@`); nil: not told, or still down.
    static func held(in trace: String) -> Int? {
        let parts = trace.split(separator: " ")
        func last(_ mark: String) -> (index: Int, ms: Int)? {
            guard let index = parts.lastIndex(where: { $0.hasPrefix(mark) }), let ms = Int(parts[index].dropFirst(mark.count)) else { return nil }
            return (index, ms)
        }
        guard let down = last("Df@"), let up = last("Uf@"), up.index > down.index else { return nil }
        return up.ms - down.ms
    }

    func number(_ key: String) -> CGFloat { values[key].flatMap { Double($0) }.map { CGFloat($0) } ?? 0 }

    var page: String { values["page"] ?? "-" }
    var zoom: CGFloat { number("zoom") }
    var offset: CGPoint { CGPoint(x: number("ox"), y: number("oy")) }
    /// The strokes PencilKit holds and the page's live ones.
    var strokes: String { "pk \(values["pk"] ?? "-") ink \(values["ink"] ?? "-")" }
    var trace: String { values["trace"] ?? "" }
    /// The two counts of `strokes`.
    var lines: [Int] { ["pk", "ink"].map { values[$0].flatMap { Int($0) } ?? -1 } }
    /// The paper but its trace: page, place, size and handwriting.
    var paper: [String] { place + ["pk \(values["pk"] ?? "-")", "ink \(values["ink"] ?? "-")"] }
    var place: [String] { ["page", "zoom", "ox", "oy", "pw", "ph"].map { "\($0)=\(values[$0] ?? "-")" } }
    /// Drawn, with no touch on it, and the demo's events read.
    var isReady: Bool {
        zoom > 0 && frame.width > 0 && values["pk"] != nil && ["-", "0p0f0i"].contains(values["down"] ?? "") && events.hasPrefix("count=")
    }

    /// The times of the demo event `id` (nil: not there).
    func event(_ id: String) -> String? {
        events.split(separator: ";").first { $0.hasPrefix(id + " ") || $0.hasPrefix(id + "@") }.flatMap { row in
            row.firstIndex(of: " ").map { String(row[row.index(after: $0)...]) }
        }
    }

    /// A point of the focus page (lu) on the screen (pt).
    func onScreen(_ point: CGPoint) -> CGPoint {
        CGPoint(x: frame.minX + (origin + point.x) * zoom - offset.x, y: frame.minY + point.y * zoom - offset.y)
    }
}

/// A card in one look: its frame and everything on it.
struct ReliefUICard {
    let frame: CGRect
    private let all: [XCUIElementSnapshot]

    init(_ root: XCUIElementSnapshot) {
        frame = root.frame
        var found: [XCUIElementSnapshot] = [], left = [root]
        while let next = left.popLast() {
            found.append(next)
            left += next.children.reversed()
        }
        all = found
    }

    /// The labels on the card, in the tree's order.
    var words: String { all.map(\.label).filter { !$0.isEmpty }.joined(separator: " | ") }

    /// A text of the card holds `words` (its buttons are left out: 「‹ 10月8日」 is on the event's card).
    func says(_ words: String) -> Bool {
        all.contains { $0.elementType == .staticText && $0.label.contains(words) }
    }

    func element(where match: (XCUIElementSnapshot) -> Bool) -> XCUIElementSnapshot? {
        all.first(where: match)
    }

    func elements(where match: (XCUIElementSnapshot) -> Bool) -> [XCUIElementSnapshot] {
        all.filter(match)
    }
}
