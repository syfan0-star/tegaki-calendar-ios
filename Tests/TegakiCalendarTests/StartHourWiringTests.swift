import CoreGraphics
import Foundation
import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.9 「表示開始時刻」 on the calendar screen. The screen's View is not run by XCTest, so its lines are read from the source (code only,
/// `WeekMemoSpanTests.codeOnly`; every run of white space one space), with the reason of each place; below them what the screen asks the paths
/// for, and the demo's early event. The hour on a real canvas: StartHourCanvasTests; on the real screen: StartHourUITests.
@MainActor
final class StartHourWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func code(_ relative: String = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift") throws -> String {
        let text = try String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8)
        return String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func count(_ needle: String, in code: String) -> Int { code.components(separatedBy: needle).count - 1 }

    /// The body of the function whose head (to its "{") is `head`.
    private static func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1, end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return code[start.upperBound..<end].trimmingCharacters(in: .whitespaces)
    }

    private func assertOrder(_ parts: [String], in text: String, _ what: String, file: StaticString = #filePath, line: UInt = #line) {
        var from = text.startIndex
        for part in parts {
            guard let found = text.range(of: part, range: from..<text.endIndex) else {
                return XCTFail("\(what): \(part) is missing or out of its place in: \(text.prefix(1_500))", file: file, line: line)
            }
            from = found.upperBound
        }
    }

    // MARK: - Where a page opens

    /// Both canvases are told where to open, each with its own layout and its own estimate of the zoom, after everything the canvas opens
    /// with was given and before the events, the relief and the items (their chain is pinned elsewhere).
    func testBothCanvasesOpenAtTheHour() throws {
        let code = try Self.code()
        XCTAssertEqual(Self.count(".openingAt(", in: code), 2)
        let onePage = ".openingAt(startHourOpening(layout, focusPageId: pageId, zoom: estimatedZoom(viewportWidth: viewportWidth), width: viewportWidth)) .withEvents("
        let joined = ".openingAt(startHourOpening(span.layout, focusPageId: span.focusPageId, zoom: zoom, width: viewportWidth)) .withEvents("
        XCTAssertEqual(Self.count(onePage, in: code), 1)
        XCTAssertEqual(Self.count(joined, in: code), 1)
        let opening = try Self.body(of: "private func startHourOpening(_ shown: any PageLayout, focusPageId: String, zoom: CGFloat, width: CGFloat) -> StartHourOpening.Start? {", in: code)
        XCTAssertTrue(opening.hasPrefix("paths.openingStart(layout: shown, focusPageId: focusPageId, zoom: zoom, area: CGSize(width: width, height: paperArea.height), fit: currentFit, now: now)"), opening)
    }

    /// The paths know the choice before `appear` opens the first page, or the app would start at 1.8's place.
    func testThePathsKnowTheHourBeforeTheFirstPage() throws {
        let code = try Self.code()
        let appear = try Self.body(of: "private func appear() {", in: code)
        assertOrder(["reliefAppear()", "startHourAppear()", "show("], in: appear, "appear")
        XCTAssertFalse(try XCTUnwrap(appear.range(of: "startHourAppear()").map { String(appear[..<$0.lowerBound]) }).contains(" show("), "no page opened before it")
        XCTAssertEqual(Self.count("startHourAppear()", in: code), 2, "the call and the function")
        XCTAssertTrue(try Self.body(of: "private func startHourAppear() {", in: code).hasPrefix("paths.startHour = { StartHourChoice.current }"))
    }

    // MARK: - 「今日」 and every other move

    /// N-10: with an hour chosen the canvas carries that hour's rect all the time, so the bump at the end of 「今日」 needs a rect of its own
    /// where today's page is on the screen already; a page 「今日」 opened says so before its canvas is made, and brings none.
    func testTodayOnTheOnePageBringsItsOwnRect() throws {
        let today = try Self.body(of: "private func goToday() {", in: try Self.code())
        XCTAssertTrue(today.hasSuffix("""
            let shownBefore = pageId show(kind: kind, focus: today) let opened = pageId != shownBefore if opened { paths.noteOpenedByToday() } \
            revealRect = PageNavigation.todayRect(layout, now: now) ?? (opened ? nil : startHourTodayRect()) revealTrigger += 1 }
            """), today)
    }

    /// Every bump of `revealTrigger` in the screen gives a rect of its own just before it: a bump alone would take a page with an hour to that
    /// hour (its canvas falls back on the rect it opened with). A new one has to come here, with its rect.
    func testEveryMoveOfThePaperHasItsOwnRect() throws {
        let code = try Self.code()
        let parts = code.components(separatedBy: "revealTrigger += 1")
        XCTAssertEqual(parts.count - 1, 8, "a new way to move the paper: give it a rect, then count it here")
        for (index, before) in parts.dropLast().enumerated() {
            let set = try XCTUnwrap(before.range(of: "revealRect = ", options: .backwards), "bump \(index + 1)")
            let between = before[set.upperBound...]
            XCTAssertFalse(between.contains("func ") || between.hasPrefix("nil"), "bump \(index + 1): …\(before.suffix(200))")
        }
    }

    /// The choice in the settings: the page behind them goes to the hour at its place and zoom, then its signs are made; nothing is opened
    /// anew (the selection, ↶ and the zoom stay).
    func testAChangedChoiceMovesThePageOnTheScreen() throws {
        let code = try Self.code()
        assertOrder([".background(paletteObservers(proxy))", ".background(startHourObservers())"], in: code, "after the other observers")
        let observers = try Self.body(of: "private func startHourObservers() -> some View {", in: code)
        assertOrder(["publisher(for: StartHourChoice.didChange)) { _ in startHourChanged() }", "publisher(for: EarlyMarksBoard.didChange)) { _ in if reliefDaysSpeak { earlyMarksArrivals &+= 1 } }"],
                    in: observers, "the observers")
        let changed = try Self.body(of: "private func startHourChanged() {", in: code)
        assertOrder(["if let rect = paths.startHourChangedRect(layout: shown.layout, focusPageId: shown.focusPageId, viewport: place.viewport, area: place.area, now: now) { revealRect = rect revealTrigger += 1 }",
                     "feedEarlyMarks()"], in: changed, "a changed choice")
        for other in ["show(", "selection", "undo", "currentRatio", "reload"] { XCTAssertFalse(changed.contains(other), "\(other): \(changed)") }
    }

    /// 「元のページで見る」 goes to the page first and to its 0:00 after: the page it opens must not put the hour's rect in its place.
    func testTheSourcePageIsShownFromMidnight() throws {
        let code = try Self.code()
        XCTAssertEqual(Self.count("startHourShowTop()", in: code), 2, "the call and the function")
        XCTAssertEqual(Self.count("reliefGo(to: place) startHourShowTop()", in: code), 1)
        let top = try Self.body(of: "private func startHourShowTop() {", in: code)
        assertOrder(["guard let rect = paths.startHourSourceRect(layout: shown.layout, focusPageId: shown.focusPageId, viewport: place.viewport, area: place.area) else { return }",
                     "revealRect = rect revealTrigger += 1"], in: top, "0:00")
    }

    // MARK: - The signs

    /// N-17: own handwriting on a joined window reaches the signs by the hook of every page written. Two others had it before (the day index,
    /// `reliefAppear`; the wait for a first page) and keep it: called first, whatever comes after.
    func testTheHookOfAWrittenPageIsChained() throws {
        let code = try Self.code()
        let appear = try Self.body(of: "private func startHourAppear() {", in: code)
        XCTAssertTrue(appear.contains("let told = PageSlot.didWrite PageSlot.didWrite = { page in told?(page) feedEarlyMarks() }"), appear)
        assertOrder(["reliefAppear()", "startHourAppear()"], in: try Self.body(of: "private func appear() {", in: code), "after the one it keeps")
        XCTAssertEqual(Self.count("PageSlot.didWrite = {", in: code), 2, "the relief's and this one")
    }

    /// The signs are made with the events and the items of the pages (every way those change ends in `feedItems`), first in it: its own last
    /// line is the window's (WindowFeedSpanTests), so the items are read from the pages. A page that is not read yet has none.
    func testTheSignsAreMadeWithTheItems() throws {
        let code = try Self.code()
        XCTAssertTrue(try Self.body(of: "private func feedItems() {", in: code).hasPrefix("feedEarlyMarks() "))
        let feed = try Self.body(of: "private func feedEarlyMarks() {", in: code)
        assertOrder(["guard let hour = StartHourChoice.current else { return board.removeAll() }", "if paths.path == .joined, let span = paths.span {",
                     "for page in span.layout.pages where span.isRead(page.pageId) {",
                     "board.feed(page, startHour: hour, ink: held, items: PaperItems.items(in: held))",
                     "board.feed(layout, startHour: hour, ink: onePage.page, items: PaperItems.items(in: onePage.page))"], in: feed, "the signs")
        XCTAssertFalse(feed.contains("PaperItemsBoard"), "the paper's board is fed after them: \(feed)")
    }

    /// 全て消す and the change of account: the old signs go once the pages are gone, and what is on the screen gets its own.
    func testErasingAndAnotherAccountMakeTheSignsAgain() throws {
        let code = try Self.code()
        XCTAssertTrue(try Self.body(of: "private func startHourErased() {", in: code).hasPrefix("EarlyMarksBoard.shared.removeAll() feedEarlyMarks()"))
        assertOrder(["paths.eraseAll(", "try await sync.eraseEverything()", "startHourErased()"], in: try Self.body(of: "private func eraseAllInk() {", in: code), "全て消す")
        assertOrder(["paths.chooseAccount(", "startHourErased()"],
                    in: try Self.body(of: "private func chooseAccount(_ choice: AccountChangeChoice) {", in: code), "the account's answer")
        XCTAssertEqual(Self.count("startHourErased()", in: code), 3)
    }

    /// VoiceOver's heading says which days have something above the hour, and is made again when that changes.
    func testTheHeadingSaysWhatLiesAbove() throws {
        let code = try Self.code()
        XCTAssertEqual(Self.count("early: startHourEarlyDays(of: page), hour: StartHourSettingsSection.name(StartHourChoice.current))", in: code), 1)
        let days = try Self.body(of: "private func startHourEarlyDays(of page: any PageLayout) -> Set<DayKey> {", in: code)
        assertOrder(["_ = earlyMarksArrivals", "EarlyMarksBoard.shared.marks(pageId: $0.pageId).map(\\.day)"], in: days, "the days")
    }

    // MARK: - What the screen asks the paths for

    private let wednesday = DayKey(year: 2026, month: 11, day: 18)
    private var now: Date { wednesday.startOfDay(in: SessionTestBed.tokyo).addingTimeInterval(15 * 3_600) }

    /// 「元のページで見る」: 0:00 with an hour at the opening zoom; nothing without one, zoomed in, at 等倍 above that zoom and on an iPhone on its
    /// side. On both paths the rect takes a page at the hour to 0:00 and leaves its x.
    func testTheSourcePagesRect() async throws {
        for joined in [true, false] {
            let rig = try StartHourRig("StartHourWiringTests", now: now)
            rig.joined = joined
            for area in StartHourArea.six {
                for kind in [PageKind.week, .day] {
                    let what = "\(area.name), \(kind), \(joined ? "joined" : "one page")"
                    rig.hour = 6
                    let session = await rig.open(kind, wednesday, area)
                    let page = StartHourRig.onePage(kind, wednesday, now: now)
                    let layout: any PageLayout = session?.layout ?? page, focus = session?.focusPageId ?? page.pageId
                    var shown = await rig.show(try session.map { try rig.joinedCanvas($0, area) } ?? rig.onePageCanvas(page, area), area)
                    let hour = shown.offset
                    func rect(_ viewport: PaperViewport) -> CGRect? {
                        rig.paths.startHourSourceRect(layout: layout, focusPageId: focus, viewport: viewport, area: area.size)
                    }
                    let asked = rect(shown.viewport)
                    if joined, area.name == StartHourArea.phoneOnItsSide.name {
                        XCTAssertNil(asked, "\(what): the hour is the better place")
                    } else {
                        XCTAssertGreaterThan(hour.y, 0, what)
                        await rig.reveal(try XCTUnwrap(asked, what), on: &shown)
                        XCTAssertEqual(shown.offset.y, 0, accuracy: 0.5, what)
                        XCTAssertEqual(shown.offset.x, hour.x, accuracy: 0.5, what)
                    }
                    var zoomed = shown.viewport
                    zoomed.zoom *= 1.8
                    XCTAssertNil(rect(zoomed), "\(what): zoomed in")
                    XCTAssertNil(rect(.zero), "\(what): no canvas yet")
                    rig.hour = nil
                    XCTAssertNil(rect(shown.viewport), "\(what): without an hour, as before")
                }
            }
            rig.hour = 6
            let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: [], inkBottoms: [:], now: now))
            XCTAssertNil(rig.paths.startHourSourceRect(layout: month, focusPageId: month.pageId, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 834),
                                                       area: StartHourArea.six[2].size))
            await rig.close()
        }
    }

    /// A canvas made anew on the page 「今日」 had opened (全て消す, the account's answer) is an opening like another: at the hour, not an hour
    /// before now.
    func testAPageMadeAnewForgetsThatTodayOpenedIt() async throws {
        let rig = try StartHourRig("StartHourWiringTests", now: now)
        rig.hour = 6
        let area = StartHourArea.six[2]
        for joined in [true, false] {
            rig.joined = joined
            let context = SpanSession.PaperContext(now: now, calendar: rig.calendar)
            let opening = ScreenPaths.Opening(kind: .week, focus: wednesday, weekStart: .monday, device: area.device, paperArea: area.size, context: context)
            for (name, act) in [("全て消す", { rig.paths.eraseAll(reopen: opening) }), ("the account", { rig.paths.reloadShown(opening) })] {
                await rig.open(.week, wednesday, area)
                rig.paths.noteOpenedByToday()
                act()
                XCTAssertFalse(rig.paths.openedByToday, "\(name), \(joined ? "joined" : "one page")")
            }
        }
        rig.joined = false
        await rig.open(.week, wednesday, area)
        let id = PageNavigation.pageId(.week, focus: wednesday, weekStart: .monday)
        rig.paths.noteOpenedByToday()
        XCTAssertFalse(rig.paths.remoteDeleted("w-2020-01-06", shownPageId: id))
        XCTAssertTrue(rig.paths.openedByToday, "another page")
        XCTAssertTrue(rig.paths.remoteDeleted(id, shownPageId: id))
        XCTAssertFalse(rig.paths.openedByToday, "全て消す on another device")
        await rig.close()
    }

    /// The demo month has something above 6:00 only when a picture asks for an hour; every other event stays as it is.
    func testTheDemoHasAnEarlyEventOnlyWithAnHour() throws {
        let october = YearMonth(year: 2026, month: 10)
        let before = ScreenshotMode.demoEvents(for: october, startHour: nil), after = ScreenshotMode.demoEvents(for: october, startHour: 6)
        XCTAssertEqual(before, ScreenshotMode.demoEvents(for: october), "in normal use and in the tests")
        XCTAssertEqual(Array(after.dropLast()), before)
        let early = try XCTUnwrap(after.last)
        XCTAssertEqual(DayKey(early.start), DayKey(year: 2026, month: 10, day: 7))
        XCTAssertEqual(DayKey.deviceCalendar.component(.hour, from: early.start), 5)
        XCTAssertFalse(early.allDay)
        XCTAssertFalse(before.contains { !$0.allDay && DayKey.deviceCalendar.component(.hour, from: $0.start) < 6 })
    }
}
