import CoreGraphics
import Layout
import XCTest
@testable import TegakiCalendar

// 1.9 「表示開始時刻」: `ScreenPaths` with an hour chosen — where a page opens (`openingStart`), whether 「今日」 opened it (`openedByToday`), and
// what 「今日」 answers on a window of weeks or days: the canvas's now-line request where it had none, at once or as the slide lands.
// Without an hour every answer is the one before it. The rig (a real window over a live engine): StartHourCanvasTests.

@MainActor
final class StartHourPathsTests: XCTestCase {
    private var rig: StartHourRig!
    private var paths: ScreenPaths { rig.paths }
    private let wednesday = DayKey(year: 2026, month: 11, day: 18)
    private let portrait = StartHourArea.six[2]
    private let phone = StartHourArea.phoneOnItsSide

    override func setUp() async throws {
        rig = try StartHourRig("StartHourPathsTests", now: at(wednesday, 15))
    }

    override func tearDown() async throws {
        await rig?.close()
        rig = nil
    }

    private func at(_ day: DayKey, _ hour: Int, _ minute: Int = 0) -> Date {
        day.startOfDay(in: SessionTestBed.tokyo).addingTimeInterval(TimeInterval(hour * 3_600 + minute * 60))
    }

    private func unit(_ kind: PageKind) -> CGFloat { kind == .week ? 80 : 100 }

    private func window(_ kind: PageKind, _ focus: DayKey, _ area: StartHourArea, file: StaticString = #filePath, line: UInt = #line) async throws -> SpanSession {
        let made = await rig.open(kind, focus, area)
        return try XCTUnwrap(made, file: file, line: line)
    }

    private func today(_ day: DayKey, _ now: Date, _ area: StartHourArea, viewport: PaperViewport? = nil, ratio: CGFloat = 1, fit: Bool = false) -> ScreenPaths.Today? {
        paths.today(day, now: now, viewport: viewport, area: area.size, ratio: ratio, fit: fit)
    }

    /// The two heights of a now-line request, in hours of `kind`'s page.
    private func hours(_ rect: CGRect?, _ kind: PageKind, file: StaticString = #filePath, line: UInt = #line) throws -> (top: CGFloat, now: CGFloat) {
        let rect = try XCTUnwrap(rect, file: file, line: line)
        XCTAssertTrue(rect.origin.x.isNaN, "no x: x never moves", file: file, line: line)
        let lines = try XCTUnwrap(InkCanvasView.nowLineRevealLines(rect), file: file, line: line)
        XCTAssertLessThanOrEqual(lines.top, lines.nowLine, "the top is never below the now line", file: file, line: line)
        return (lines.top / unit(kind), lines.nowLine / unit(kind))
    }

    private func revealed(_ answer: ScreenPaths.Today?) -> CGRect? {
        if case .reveal(let rect)? = answer { return rect }
        return nil
    }

    private func middle(of session: SpanSession, slots offset: Int = 0) -> CGFloat {
        CGFloat(session.focusSlot + offset) * session.plan.pageWidth + session.plan.pageWidth / 2
    }

    /// The paper slides to `midX` and stops there, as the screen follows it (`spanFocusMoved`, `spanStopped`).
    private func slideAndStop(_ session: SpanSession, at midX: CGFloat, focus: inout DayKey) -> ScreenPaths.Stopped {
        if session.scrolled(midX: midX) { focus = paths.carriedFocus(focus, kind: session.kind, weekStart: .monday, movedTo: session.focusDay) }
        let stopped = paths.stopped(session.stopped(midX: midX), focus: focus, kind: session.kind, weekStart: .monday, boundary: {})
        focus = stopped.focus
        return stopped
    }

    // MARK: - Where a page opens

    /// The hour, on today's page too; an hour before now only where 「今日」 opened today before that hour. Zoomed in, at 等倍 and on an
    /// iPhone on its side 「今日」's own page opens as before (nil).
    func testWhereAPageOpens() {
        for kind in [PageKind.week, .day] {
            rig.joined = false
            let now = DayKey.deviceCalendar.date(byAdding: .hour, value: 4, to: wednesday.startOfDay())!
            let page = StartHourRig.onePage(kind, wednesday, now: now)
            let other = StartHourRig.onePage(kind, wednesday.adding(days: 7), now: now)
            func start(_ page: any PageLayout, atOpening: Bool = true, fit: Bool = false, capped: Bool = false, _ hour: Int = 6, now: Date? = nil) -> StartHourOpening.Start? {
                rig.hour = hour
                return paths.openingStart(page: page, origin: 2_800, zoom: 0.5, atOpening: atOpening, fit: fit, capped: capped, now: now ?? at(wednesday, 4))
            }
            let mid = 2_800 + page.size.width / 2
            for opened in [page, other] {
                XCTAssertEqual(start(opened), .init(y: 6 * unit(kind), midX: mid, zoom: 0.5, usesRect: true))
                XCTAssertEqual(start(opened, atOpening: false), .init(y: 6 * unit(kind), midX: mid, zoom: 0.5, usesRect: false), "a kept pinch: no rect")
                XCTAssertEqual(start(opened, atOpening: false, fit: true), .init(y: 6 * unit(kind), midX: mid, zoom: 0.5, usesRect: true), "等倍")
                XCTAssertEqual(start(opened, capped: true), .init(y: 6 * unit(kind), midX: mid, zoom: 0.5, usesRect: true))
                XCTAssertEqual(start(opened, 0)?.y, 0, "0:00 is a choice")
            }
            paths.noteOpenedByToday()
            XCTAssertEqual(start(other)?.y, 6 * unit(kind), "a page without today: the hour")
            XCTAssertEqual(start(page, now: now)?.y, 3 * unit(kind), "before the hour: an hour before now")
            XCTAssertEqual(start(page, now: now.addingTimeInterval(-3.5 * 3_600))?.y, 0, "never above 0:00")
            XCTAssertEqual(start(page, now: now.addingTimeInterval(2 * 3_600))?.y, 6 * unit(kind), "at the hour: the hour")
            XCTAssertNil(start(page, atOpening: false, now: now))
            XCTAssertNil(start(page, atOpening: false, fit: true, now: now))
            XCTAssertNil(start(page, capped: true, now: now))
            rig.hour = nil
            XCTAssertNil(paths.openingStart(page: page, origin: 0, zoom: 0.5, atOpening: true, fit: false, capped: false, now: now))
            _ = paths.open(ScreenPaths.Opening(kind: kind, focus: wednesday, weekStart: .monday, device: portrait.device, paperArea: portrait.size,
                                               context: SpanSession.PaperContext(now: now, calendar: rig.calendar)))
            XCTAssertFalse(paths.openedByToday)
        }
    }

    func testAMonthAndAYearKnowNoHour() async throws {
        rig.hour = 6
        let now = at(wednesday, 15)
        let month = MonthLayoutEngine.layout(MonthLayoutInput(month: YearMonth(year: 2026, month: 11), events: [], inkBottoms: [:], now: now))
        let year = YearLayoutEngine.layout(YearLayoutInput(year: 2026, events: [], inkBottoms: [:], now: now))
        for page in [month, year] as [any PageLayout] {
            for fit in [false, true] {
                XCTAssertNil(paths.openingStart(page: page, origin: 0, zoom: 0.5, atOpening: true, fit: fit, capped: false, now: now), "\(page.kind)")
            }
            XCTAssertNil(paths.startHourChangedRect(layout: page, focusPageId: page.pageId, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 834),
                                                    area: portrait.size, now: now), "\(page.kind)")
        }
        for kind in [PageKind.month, .year] {
            var answers: [ScreenPaths.Today?] = [], lines: [CGFloat] = []
            for hour in [nil, 6] as [Int?] {
                rig.hour = hour
                let session = try await window(kind, wednesday, portrait)
                let answer = today(wednesday, now, portrait)
                if let request = revealed(answer).flatMap(InkCanvasView.nowLineRevealLines) { lines += [request.top, request.nowLine] }
                answers.append(today(wednesday.adding(days: 3_000), now, portrait))
                XCTAssertNil(paths.openingStart(layout: session.layout, focusPageId: session.focusPageId, zoom: 0.5, area: portrait.size, fit: false, now: now))
            }
            XCTAssertEqual(answers[0], answers[1], "\(kind)")
            XCTAssertEqual(lines.count, 4, "\(kind)")
            XCTAssertEqual(Array(lines.prefix(2)), Array(lines.suffix(2)), "\(kind): today's cell, as before")
        }
    }

    /// A photo's own place wins over the hour: `--screenshot-offset` and `--screenshot-offset-x`; without them the hour is there.
    func testAPhotosPlaceWinsOverTheHour() async throws {
        for (extra, places) in [([], true), (["--screenshot-offset", "10,500"], false), (["--screenshot-offset-x", "0.5"], false)] as [([String], Bool)] {
            let shot = try XCTUnwrap(ScreenshotMode.parse(["--screenshot-mode", "--screenshot-page", "week", "--screenshot-start-hour", "6"] + extra))
            XCTAssertEqual(shot.offset != nil || shot.spanOpeningOffsetX != nil, !places, "\(extra)")
            let photo = try StartHourRig("StartHourPathsTests-photo", shot: shot, now: at(wednesday, 15))
            photo.hour = StartHourChoice.atLaunch(shot: shot)
            let page = StartHourRig.onePage(.week, wednesday, now: photo.now)
            let start = photo.paths.openingStart(page: page, origin: 0, zoom: 0.5, atOpening: true, fit: false, capped: false, now: photo.now)
            XCTAssertEqual(start?.y, places ? 480 : nil, "\(extra)")
            await photo.close()
        }
    }

    /// `openedByToday`: a far 「今日」 sets it after its window opened, the one page's screen by `noteOpenedByToday()`; every opening clears it, and
    /// `reopenedToday` without such a 「今日」 leaves it.
    func testOpenedByTodayIsSetAndCleared() async throws {
        let far = wednesday.adding(days: -120)
        for hour in [nil, 6] as [Int?] {
            rig.hour = hour
            for kind in [PageKind.week, .day] {
                _ = try await window(kind, far, portrait)
                XCTAssertFalse(paths.openedByToday)
                XCTAssertNil(paths.reopenedToday(now: rig.now))
                XCTAssertFalse(paths.openedByToday, "\(kind): no 「今日」 before it")
                XCTAssertEqual(today(wednesday, rig.now, portrait), .reopen(wednesday), "\(kind)")
                _ = try await window(kind, wednesday, portrait)
                XCTAssertFalse(paths.openedByToday)
                XCTAssertNil(paths.reopenedToday(now: rig.now), "\(kind): no rect, as before")
                XCTAssertTrue(paths.openedByToday, "\(kind)")
                _ = try await window(kind, wednesday, portrait)
                XCTAssertFalse(paths.openedByToday, "\(kind): opened anew by something else")
            }
        }
        rig.joined = false
        await rig.open(.week, wednesday, portrait)
        XCTAssertFalse(paths.openedByToday)
        paths.noteOpenedByToday()
        XCTAssertTrue(paths.openedByToday)
        await rig.open(.week, wednesday.adding(days: 7), portrait)
        XCTAssertFalse(paths.openedByToday)
    }

    /// H-14 to H-16 for a far 「今日」: its new window opens at the hour, before it at an hour before now; zoomed in, at 等倍 and on an iPhone on its
    /// side where it did without the choice.
    func testAFarTodayOpensAtTheHourOrAnHourBeforeNow() async throws {
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                for (hour, minute, top) in [(15, 0, CGFloat(6)), (6, 0, 6), (3, 30, 2.5), (0, 20, 0)] {
                    rig.now = at(wednesday, hour, minute)
                    for (name, ratio, fit) in [("opening zoom", CGFloat(1), false), ("等倍", 1, true), ("pinched", 1.8, false)] {
                        var offsets: [CGPoint] = [], zoom: CGFloat = 1, overview = false
                        for choice in [nil, 6] as [Int?] {
                            rig.hour = choice
                            _ = try await window(kind, wednesday.adding(days: -120), area)
                            XCTAssertEqual(today(wednesday, rig.now, area, ratio: ratio, fit: fit), .reopen(wednesday))
                            let session = try await window(kind, wednesday, area)
                            XCTAssertNil(paths.reopenedToday(now: rig.now))
                            let shown = await rig.show(try rig.joinedCanvas(session, area, ratio: ratio, fit: fit), area)
                            offsets.append(shown.offset)
                            zoom = shown.zoom
                            overview = StartHourOpening.isOpeningZoom(shown.zoom, of: session.layout, area: area.size) && area.name != phone.name
                        }
                        let what = "\(area.name), \(kind), \(name), now \(hour):\(minute)"
                        XCTAssertEqual(offsets[1].x, offsets[0].x, accuracy: 0.5, what)
                        XCTAssertEqual(offsets[1].y, overview ? top * unit(kind) * zoom : offsets[0].y, accuracy: 0.5, what)
                    }
                }
            }
        }
    }

    // MARK: - 「今日」 on a window

    /// H-13 to H-15, today's page already in the middle: without the choice nothing (`.stay`); with it the now-line request, which the canvas
    /// follows only when the now line is out of sight. Another device's landscape phone keeps its own (an hour before now).
    func testTodayOnItsOwnPageAnswersTheNowLinesRequest() async throws {
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                let session = try await window(kind, wednesday, area)
                let zoom = ScreenPaths.bandZoom(layout: session.layout, area: area.size, ratio: 1)
                let viewport = PaperViewport(offsetX: middle(of: session) * zoom - area.size.width / 2, zoom: zoom, width: area.size.width)
                for (hour, minute, top) in [(15, 0, CGFloat(6)), (6, 0, 6), (5, 30, 4.5), (3, 0, 2), (0, 20, 0)] {
                    let now = at(wednesday, hour, minute)
                    let what = "\(area.name), \(kind), now \(hour):\(minute)"
                    for shown in [viewport, nil] {
                        rig.hour = nil
                        let before = today(wednesday, now, area, viewport: shown)
                        rig.hour = 6
                        let lines = try hours(revealed(today(wednesday, now, area, viewport: shown)), kind)
                        XCTAssertEqual(lines.now, CGFloat(hour) + CGFloat(minute) / 60, accuracy: 1e-6, what)
                        if area.name == phone.name {
                            let old = try hours(revealed(before), kind)
                            XCTAssertEqual(lines.top, old.top, accuracy: 1e-9, "\(what): the iPhone on its side, as before")
                            XCTAssertEqual(lines.top, max(0, CGFloat(hour) + CGFloat(minute) / 60 - 1), accuracy: 1e-6, what)
                        } else {
                            XCTAssertEqual(before, .stay, "\(what): nothing without the choice")
                            XCTAssertEqual(lines.top, top, accuracy: 1e-6, what)
                        }
                    }
                }
            }
        }
    }

    /// The request on a real canvas: from the memo to the hour (or an hour before now), and nothing while the now line is in sight.
    func testTheCanvasFollowsTodaysRequestOnlyFromOutOfSight() async throws {
        for area in StartHourArea.six where area.name != phone.name {
            for kind in [PageKind.week, .day] {
                for (hour, from, to) in [(15, CGFloat(30), CGFloat(6)), (15, 1, 1), (15, 14, 14), (3, 30, 2), (3, 6, 2)] {
                    rig.hour = 6
                    rig.now = at(wednesday, hour)
                    let session = try await window(kind, wednesday, area)
                    var shown = await rig.show(try rig.joinedCanvas(session, area), area)
                    let x = shown.offset.x
                    shown.container.canvasView.contentOffset = CGPoint(x: x, y: from * unit(kind) * shown.zoom)
                    let rect = try XCTUnwrap(revealed(today(wednesday, rig.now, area, viewport: shown.viewport)))
                    XCTAssertNotNil(paths.revealRect(rect, for: session), "made for this window")
                    await rig.reveal(rect, on: &shown)
                    let what = "\(area.name), \(kind), now \(hour):00, from \(from)"
                    XCTAssertEqual(shown.offset.y, to * unit(kind) * shown.zoom, accuracy: 0.5, what)
                    XCTAssertEqual(shown.offset.x, x, accuracy: 0.01, what)
                }
            }
        }
    }

    /// H-16: zoomed in and at 等倍 above the opening zoom, on today's page and toward another, 「今日」 answers as without the choice.
    func testZoomedInTodayAnswersAsBefore() async throws {
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                for (ratio, fit) in [(CGFloat(1.8), false), (1, true)] {
                    for day in [wednesday, wednesday.adding(days: kind == .week ? 7 : 1)] {
                        let session = try await window(kind, wednesday, area)
                        let zoom = ScreenPaths.bandZoom(layout: session.layout, area: area.size, ratio: ratio, fit: fit)
                        guard !StartHourOpening.isOpeningZoom(zoom, of: session.layout, area: area.size) else { continue }
                        rig.hour = nil
                        let before = today(day, at(day, 15), area, ratio: ratio, fit: fit)
                        XCTAssertNotNil(revealed(before))
                        rig.hour = 6
                        XCTAssertEqual(today(day, at(day, 15), area, ratio: ratio, fit: fit), before, "\(area.name), \(kind), \(ratio), \(fit)")
                    }
                }
            }
        }
    }

    // MARK: - The slide

    /// H-17: a near 「今日」 slides as before, and the stop on today's page brings the same request once; without the choice nothing. The focus
    /// is carried as before (a week keeps its weekday).
    func testTheSlideLandsWithTheRequestOnce() async throws {
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                let day = kind == .week ? DayKey(year: 2026, month: 11, day: 26) : wednesday.adding(days: 1)
                for (hour, top) in [(15, CGFloat(6)), (3, 2)] {
                    var focuses: [DayKey] = []
                    for choice in [nil, 6] as [Int?] {
                        rig.hour = choice
                        let what = "\(area.name), \(kind), now \(hour):00, \(choice.map(String.init) ?? "automatic")"
                        let session = try await window(kind, wednesday, area)
                        var focus = wednesday
                        XCTAssertEqual(today(day, at(day, hour), area), .slide(1), what)
                        let goal = middle(of: session, slots: 1)
                        let stopped = slideAndStop(session, at: goal, focus: &focus)
                        focuses.append(focus)
                        if choice == nil {
                            XCTAssertNil(stopped.reveal, "\(what): no request, as before")
                        } else {
                            let lines = try hours(stopped.reveal, kind)
                            XCTAssertEqual(lines.top, area.name == phone.name ? CGFloat(hour - 1) : top, accuracy: 1e-6, what)
                            XCTAssertEqual(lines.now, CGFloat(hour), accuracy: 1e-6, what)
                            XCTAssertNotNil(paths.revealRect(stopped.reveal, for: session), "\(what): for this window")
                            XCTAssertNil(slideAndStop(session, at: goal, focus: &focus).reveal, "\(what): once")
                        }
                    }
                    XCTAssertEqual(focuses[0], focuses[1], "\(area.name), \(kind): the focus as before")
                }
            }
        }
    }

    /// A finger that took the slide (it stops elsewhere on today's page) and a pinch before the stop bring none, as the month's; a second
    /// 「今日」 on the way keeps the first one's landing.
    func testAFingerOrAPinchOnTheWayBringsNoRequest() async throws {
        rig.hour = 6
        let day = DayKey(year: 2026, month: 11, day: 26), now = at(DayKey(year: 2026, month: 11, day: 26), 15)
        for (name, off, factor, brings) in [("the whole way", CGFloat(0), CGFloat(1), true), ("a finger", 150, 1, false), ("a pinch", 0, 2, false)] {
            let session = try await window(.week, wednesday, portrait)
            let zoom = ScreenPaths.bandZoom(layout: session.layout, area: portrait.size, ratio: 1)
            func report(_ middle: CGFloat, _ zoom: CGFloat) {
                paths.viewportArrived(PaperViewport(offsetX: middle * zoom - portrait.size.width / 2, zoom: zoom, width: portrait.size.width))
            }
            report(middle(of: session), zoom)
            var focus = wednesday
            XCTAssertEqual(today(day, now, portrait, viewport: paths.heading?.viewport), .slide(1), name)
            let goal = middle(of: session, slots: 1) + off
            report(goal, zoom * factor)
            XCTAssertEqual(slideAndStop(session, at: goal, focus: &focus).reveal != nil, brings, name)
        }
        let session = try await window(.week, wednesday, portrait)
        var focus = wednesday
        let goal = middle(of: session, slots: 1)
        XCTAssertEqual(today(day, now, portrait), .slide(1))
        XCTAssertTrue(session.scrolled(midX: goal - 300))
        XCTAssertEqual(try hours(revealed(today(day, now, portrait)), .week).top, 6, accuracy: 1e-6, "pressed again on the way")
        let landed = slideAndStop(session, at: goal, focus: &focus)
        XCTAssertEqual(try hours(landed.reveal, .week).top, 6, accuracy: 1e-6, "the landing is not lost")
    }
}
