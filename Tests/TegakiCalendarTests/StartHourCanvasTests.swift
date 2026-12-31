import Combine
import InkModel
import Layout
import SwiftUI
import UIKit
import XCTest
@testable import TegakiCalendar

// 1.9 「表示開始時刻」: a real canvas opened as the screen opens it (`InkCanvasView.openingAt` over `ScreenPaths.openingStart`), on both paths
// and on six paper areas. With an hour chosen it stands at the top edge at the opening zoom, at 等倍 and at a kept pinch, today's page
// too, and the x is where the opening without the choice has it; a place asked for before (a card's time) wins; without the choice
// nothing of the canvas differs.

/// A bed with `ScreenPaths` over it, and canvases made the way `CalendarRootScreen` makes them (`canvas(viewportWidth:)`,
/// `joinedCanvas`). For the canvas's tests and the paths'.
@MainActor
final class StartHourRig {
    /// One canvas on the screen: the view it was made from and its container.
    @MainActor
    struct Shown {
        var view: InkCanvasView
        let coordinator: InkCanvasView.Coordinator
        let container: InkCanvasContainerView
        var zoom: CGFloat { container.canvasView.zoomScale }
        var offset: CGPoint { container.canvasView.contentOffset }
        /// The paper y (lu) at the top edge.
        var topY: CGFloat { offset.y / zoom }
        var viewport: PaperViewport { PaperViewport(offsetX: offset.x, zoom: zoom, width: container.bounds.width) }
    }

    let bed: SessionTestBed
    let paths: ScreenPaths
    /// What `ScreenPaths.startHour` and `settingOn` answer.
    private final class Choice {
        var hour: Int?
        var joined = true
    }
    private let choice = Choice()
    /// 「前後のページを横につなげる」: read by the next `open`.
    var joined: Bool {
        get { choice.joined }
        set { choice.joined = newValue }
    }
    var hour: Int? {
        get { choice.hour }
        set { choice.hour = newValue }
    }
    /// The time of the bed's clock and of what is laid out.
    var now: Date { didSet { bed.now = now } }
    private let suiteName: String
    private let savedDefaults: UserDefaults
    private let savedOnFault: (String) -> Void
    private(set) var faults: [String] = []
    private var coordinators: [InkCanvasView.Coordinator] = []
    private let canvasSleeper = TestSleeper()

    init(_ name: String, shot: ScreenshotMode.Config? = nil, now: Date) throws {
        let bed = try SessionTestBed(name)
        bed.now = now
        self.bed = bed
        self.now = now
        suiteName = "\(name)-\(UUID().uuidString)"
        let scratch = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        savedOnFault = SpanSession.onFault
        let sleeper = bed.sessionSleeper
        paths = ScreenPaths(sync: bed.engine,
                            onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                                    clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }),
                            screenshot: shot != nil, shot: shot, settingOn: { [choice] in choice.joined }, defaults: scratch, sleep: { await sleeper.sleep($0) },
                            clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        paths.startHour = { [choice] in choice.hour }
    }

    func close(file: StaticString = #filePath, line: UInt = #line) async {
        for coordinator in coordinators { coordinator.detach() }
        coordinators = []
        await canvasSleeper.advance()
        XCTAssertEqual(faults, [], "no fault of the window's bookkeeping", file: file, line: line)
        SpanSession.onFault = savedOnFault
        AppSettings.defaults = savedDefaults
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        bed.tearDown()
    }

    /// The calendar of the path: the window's tests' own, the device's on the one page.
    var calendar: Calendar { joined ? SessionTestBed.tokyo : DayKey.deviceCalendar }

    /// The screen's `show`: the page (or the window around it) of `focus`, read.
    @discardableResult
    func open(_ kind: PageKind, _ focus: DayKey, _ area: StartHourArea) async -> SpanSession? {
        let context = SpanSession.PaperContext(now: now, calendar: calendar)
        _ = paths.open(ScreenPaths.Opening(kind: kind, focus: focus, weekStart: .monday, device: area.device, paperArea: area.size, context: context))
        await paths.span?.prefetch()
        return paths.span
    }

    static func onePage(_ kind: PageKind, _ focus: DayKey, now: Date) -> any PageLayout {
        kind == .week ? WeekLayoutEngine.layout(WeekLayoutInput(focus: focus, events: [], inkBottoms: [:], now: now, freeMemo: true))
            : DayLayoutEngine.layout(DayLayoutInput(day: focus, events: [], inkBottoms: [:], now: now))
    }

    static func paper(_ layout: any PageLayout) throws -> PaperContent {
        if let week = layout as? WeekPageLayout { return .week(WeekPaperContent(layout: week)) }
        return .day(DayPaperContent(layout: try XCTUnwrap(layout as? DayPageLayout)))
    }

    /// The one page's canvas as the screen makes it: 1.8's, then `openingAt` with the screen's estimate of the zoom.
    func onePageCanvas(_ layout: any PageLayout, _ area: StartHourArea, ratio: CGFloat = 1, fit: Bool = false, reveal: CGRect? = nil,
                       offset: CGPoint? = nil) throws -> InkCanvasView {
        let zoom = fit ? ZoomPolicy.fitZoom(layout.kind, viewportWidth: area.size.width)
            : ZoomPolicy.zoom(forRatio: ratio, bounds: ZoomPolicy.bounds(layout.kind, overview: ZoomPolicy.overviewSize(layout), viewport: area.size))
        let view = InkCanvasView(
            layout: layout, paper: try Self.paper(layout), tool: .eraser, allowFinger: false, page: .constant(InkPage.empty(pageId: layout.pageId)),
            initialScrollY: PageNavigation.initialScrollY(layout, now: now),
            initialScrollX: PageNavigation.initialScrollX(layout, now: now,
                                                          visibleWidth: ZoomPolicy.visibleWidth(layout.kind, viewportWidth: area.size.width, zoom: zoom)),
            onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0,
            initialZoomRatio: ratio, initialPaperOffset: offset, revealRect: reveal, initialFit: fit)
        return view.openingAt(paths.openingStart(layout: layout, focusPageId: layout.pageId, zoom: zoom, area: area.size, fit: fit, now: now))
    }

    /// The window's canvas as the screen makes it. `reveal`: a rect made for this window (`ScreenPaths.revealRect`).
    func joinedCanvas(_ session: SpanSession, _ area: StartHourArea, ratio: CGFloat = 1, fit: Bool = false, reveal: CGRect? = nil) throws -> InkCanvasView {
        let layout = session.layout
        let zoom = ScreenPaths.bandZoom(layout: layout, area: area.size, ratio: ratio, fit: fit)
        let start = ScreenPaths.bandStart(layout: layout, focusPageId: session.focusPageId, now: now, calendar: SessionTestBed.tokyo,
                                          visibleWidth: ZoomPolicy.visibleWidth(layout.kind, viewportWidth: area.size.width, zoom: zoom))
        let sleeper = canvasSleeper
        let bed = bed
        let view = InkCanvasView(
            layout: layout, paper: try Self.paper(try XCTUnwrap(layout.slot(ofPage: session.focusPageId).map { layout.pages[$0] })), tool: .eraser,
            allowFinger: false, page: .constant(InkPage(pageId: layout.pageId)), initialScrollY: start.y, initialScrollX: start.x,
            onTap: { _, _ in }, onInkBoundsChanged: {}, undoTrigger: 0, redoTrigger: 0, initialZoomRatio: ratio,
            initialPaperOffset: ScreenPaths.shotPaperOffset(layout: layout, focusPageId: session.focusPageId, pages: nil, offset: nil,
                                                            viewportWidth: area.size.width, zoom: zoom),
            revealRect: reveal, span: session, sleep: { await sleeper.sleep($0) },
            clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }, initialFit: fit)
        return view.openingAt(paths.openingStart(layout: layout, focusPageId: session.focusPageId, zoom: zoom, area: area.size, fit: fit, now: now))
    }

    /// `view` on the screen, laid out once in `area`.
    func show(_ view: InkCanvasView, _ area: StartHourArea) async -> Shown {
        let coordinator = InkCanvasView.Coordinator(parent: view)
        let container = view.span == nil ? InkCanvasContainerView(paperView: PaperView(content: view.paper))
            : InkCanvasContainerView(paperView: PaperView(content: view.paper), canvasView: InkBandCanvasView())
        coordinator.attach(container)
        coordinators.append(coordinator)
        container.frame = CGRect(origin: .zero, size: area.size)
        container.layoutSubviews()
        await settle()
        return Shown(view: view, coordinator: coordinator, container: container)
    }

    /// The screen's next update with `rect` and one more `revealTrigger`.
    func reveal(_ rect: CGRect?, on shown: inout Shown) async {
        shown.view.revealRect = rect
        shown.view.revealTrigger += 1
        shown.coordinator.update(from: shown.view)
        await settle()
    }

    func settle(_ turns: Int = 24) async {
        for _ in 0..<turns { await Task.yield() }
    }
}

@MainActor
final class StartHourCanvasTests: XCTestCase {
    private var rig: StartHourRig!
    private let wednesday = DayKey(year: 2026, month: 11, day: 18)

    override func setUp() async throws {
        rig = try StartHourRig("StartHourCanvasTests", now: at(15))
    }

    override func tearDown() async throws {
        await rig?.close()
        rig = nil
    }

    private func at(_ hour: Int, _ calendar: Calendar? = nil) -> Date {
        wednesday.startOfDay(in: calendar ?? SessionTestBed.tokyo).addingTimeInterval(TimeInterval(hour * 3_600))
    }

    /// The hour of the day the pages open at (`opened` sets the rig's clock by its path's calendar).
    private var nowHour = 15

    /// How a page opens: the opening zoom, 等倍, a pinch kept from before (so far in that the page's middle is off the screen: a rect
    /// there would take the x with it).
    private struct Zoom {
        var name: String
        var ratio: CGFloat = 1
        var fit = false
        static let all = [Zoom(name: "opening zoom"), Zoom(name: "等倍", fit: true), Zoom(name: "pinched", ratio: 3)]
    }

    private func unit(_ kind: PageKind) -> CGFloat { kind == .week ? 80 : 100 }

    /// The canvas of `focus`'s page on the path `joined`, with an hour chosen or not, and laid out.
    private func opened(_ hour: Int?, joined: Bool, _ kind: PageKind, _ focus: DayKey, _ area: StartHourArea, _ zoom: Zoom,
                        reveal: ((any PageLayout, CGFloat) -> CGRect)? = nil) async throws -> StartHourRig.Shown {
        rig.hour = hour
        rig.joined = joined
        rig.now = at(nowHour, rig.calendar)
        guard joined else {
            await rig.open(kind, focus, area)
            let layout = StartHourRig.onePage(kind, focus, now: rig.now)
            return await rig.show(try rig.onePageCanvas(layout, area, ratio: zoom.ratio, fit: zoom.fit, reveal: reveal?(layout, 0)), area)
        }
        let made = await rig.open(kind, focus, area)
        let session = try XCTUnwrap(made)
        let slot = try XCTUnwrap(session.layout.slot(ofPage: session.focusPageId))
        let rect = reveal?(session.layout.pages[slot], session.layout.origin(ofSlot: slot))
        return await rig.show(try rig.joinedCanvas(session, area, ratio: zoom.ratio, fit: zoom.fit, reveal: rect), area)
    }

    // MARK: - The opening

    /// H-1, H-7, H-8, H-9, H-21: the hour at the top edge, today's page (an hour before now would be 14:00) and another's; x as without it.
    func testAPageOpensAtTheHourWithItsXWhereItWas() async throws {
        for area in StartHourArea.six {
            for joined in [false, true] {
                for kind in [PageKind.week, .day] {
                    for zoom in Zoom.all {
                        for focus in [wednesday, wednesday.adding(days: 14)] {
                            let before = try await opened(nil, joined: joined, kind, focus, area, zoom)
                            for hour in [0, 6, 12] {
                                let what = "\(area.name), \(joined ? "joined" : "one page"), \(kind), \(zoom.name), \(focus), \(hour):00"
                                let shown = try await opened(hour, joined: joined, kind, focus, area, zoom)
                                XCTAssertEqual(shown.zoom, before.zoom, accuracy: 1e-9, "\(what): the zoom stays")
                                XCTAssertEqual(shown.offset.y, CGFloat(hour) * unit(kind) * shown.zoom, accuracy: 0.5, "\(what): y")
                                XCTAssertEqual(shown.offset.x, before.offset.x, accuracy: 0.5, "\(what): x")
                            }
                        }
                    }
                }
            }
        }
    }

    /// The rows of the test above are what they say: without the choice today's page opens at 0:00 at the opening zoom, on an iPhone on
    /// its side and zoomed in at 14:00; zoomed in on another page at 7:00.
    func testWithoutAnHourThePageOpensAsBefore() async throws {
        for area in StartHourArea.six {
            for joined in [false, true] {
                for kind in [PageKind.week, .day] {
                    for zoom in Zoom.all {
                        for (focus, near) in [(wednesday, CGFloat(14)), (wednesday.adding(days: 14), 7)] {
                            let shown = try await opened(nil, joined: joined, kind, focus, area, zoom)
                            let bounds = joined ? try XCTUnwrap(rig.paths.span).plan.zoomBounds(overview: InkCanvasView.bandOverview(try XCTUnwrap(rig.paths.span).layout), viewport: area.size)
                                : ZoomPolicy.bounds(kind, overview: ZoomPolicy.overviewSize(shown.view.layout), viewport: area.size)
                            let opening = ZoomPolicy.ratio(forZoom: shown.zoom, bounds: bounds) <= 1.0005
                            let capped = joined && area.name == StartHourArea.phoneOnItsSide.name && focus == wednesday
                            let hour = opening && !capped ? 0 : near
                            XCTAssertEqual(shown.offset.y, hour * unit(kind) * shown.zoom, accuracy: 0.5,
                                           "\(area.name), \(joined), \(kind), \(zoom.name), \(focus)")
                        }
                    }
                }
            }
        }
    }

    /// No hour chosen: `openingAt` gives back the very canvas, whatever the area, the path, the kind and the zoom.
    func testWithoutAnHourNothingOfTheCanvasDiffers() async throws {
        rig.hour = nil
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                for zoom in Zoom.all {
                    for focus in [wednesday, wednesday.adding(days: 14)] {
                        let what = "\(area.name), \(kind), \(zoom.name), \(focus)"
                        rig.joined = false
                        await rig.open(kind, focus, area)
                        let layout = StartHourRig.onePage(kind, focus, now: rig.now)
                        let one = try rig.onePageCanvas(layout, area, ratio: zoom.ratio, fit: zoom.fit)
                        XCTAssertNil(one.revealRect, what)
                        XCTAssertNil(one.initialPaperOffset, what)
                        XCTAssertEqual(one.initialScrollY, PageNavigation.initialScrollY(layout, now: rig.now), what)
                        XCTAssertNil(rig.paths.openingStart(page: layout, origin: 0, zoom: 0.5, atOpening: true, fit: zoom.fit, capped: false, now: rig.now), what)
                        rig.joined = true
                        let made = await rig.open(kind, focus, area)
                        let session = try XCTUnwrap(made)
                        let bandZoom = ScreenPaths.bandZoom(layout: session.layout, area: area.size, ratio: zoom.ratio, fit: zoom.fit)
                        let window = try rig.joinedCanvas(session, area, ratio: zoom.ratio, fit: zoom.fit)
                        XCTAssertNil(window.revealRect, what)
                        XCTAssertEqual(window.initialPaperOffset,
                                       ScreenPaths.shotPaperOffset(layout: session.layout, focusPageId: session.focusPageId, pages: nil, offset: nil,
                                                                   viewportWidth: area.size.width, zoom: bandZoom), what)
                        let start = ScreenPaths.bandStart(layout: session.layout, focusPageId: session.focusPageId, now: rig.now, calendar: SessionTestBed.tokyo,
                                                          visibleWidth: ZoomPolicy.visibleWidth(kind, viewportWidth: area.size.width, zoom: bandZoom))
                        XCTAssertEqual(CGPoint(x: window.initialScrollX, y: window.initialScrollY), start, what)
                    }
                }
            }
        }
        // Every stored value, by name: nil is the canvas itself.
        let layout = StartHourRig.onePage(.week, wednesday, now: rig.now)
        var canvas = try rig.onePageCanvas(layout, StartHourArea.six[0], offset: CGPoint(x: 3, y: 5))
        canvas.revealTrigger = 4
        func values(_ view: InkCanvasView) -> [String] { Mirror(reflecting: view).children.map { "\($0.label ?? "")=\($0.value)" } }
        XCTAssertGreaterThan(values(canvas).count, 40)
        XCTAssertEqual(values(canvas.openingAt(nil)), values(canvas))
    }

    /// With an hour, `openingAt` changes the three values it says and no other.
    func testWithAnHourOnlyTheThreeValuesDiffer() throws {
        let layout = StartHourRig.onePage(.week, wednesday, now: rig.now)
        rig.hour = nil
        let canvas = try rig.onePageCanvas(layout, StartHourArea.six[0], offset: CGPoint(x: 3, y: 5))
        func differing(_ start: StartHourOpening.Start) -> [String] {
            zip(Mirror(reflecting: canvas).children, Mirror(reflecting: canvas.openingAt(start)).children)
                .filter { "\($0.value)" != "\($1.value)" }.compactMap(\.0.label).sorted()
        }
        XCTAssertEqual(differing(.init(y: 480, midX: 700, zoom: 0.5, usesRect: true)), ["initialPaperOffset", "initialScrollY", "revealRect"])
        XCTAssertEqual(differing(.init(y: 480, midX: 700, zoom: 0.5, usesRect: false)), ["initialPaperOffset", "initialScrollY"])
    }

    // MARK: - A place asked for before wins

    /// H-10: a time in a card (5:00 with 8:00 chosen) opens where it does without the choice, at every zoom on both paths.
    func testACardsTimeWinsOverTheHour() async throws {
        for area in StartHourArea.six {
            for joined in [false, true] {
                for zoom in Zoom.all {
                    func card(_ page: any PageLayout, _ origin: CGFloat) -> CGRect {
                        CGRect(x: origin + 100, y: 460, width: 500, height: 80)
                    }
                    let what = "\(area.name), \(joined ? "joined" : "one page"), \(zoom.name)"
                    let focus = wednesday.adding(days: 14)
                    let before = try await opened(nil, joined: joined, .day, focus, area, zoom, reveal: card)
                    let shown = try await opened(8, joined: joined, .day, focus, area, zoom, reveal: card)
                    XCTAssertEqual(shown.offset.x, before.offset.x, accuracy: 0.01, what)
                    XCTAssertEqual(shown.offset.y, before.offset.y, accuracy: 0.01, what)
                    XCTAssertLessThanOrEqual(shown.topY, 460, "\(what): the time is on the screen")
                    XCTAssertGreaterThanOrEqual(shown.topY + area.size.height / shown.zoom, 540, "\(what): the time is on the screen")
                }
            }
        }
    }

    /// H-11: 「元のページで見る」 at the opening zoom asks for 0:00 (`bandTopRect`): a page made for it stays there with 6:00 chosen, and one that
    /// is there already goes there, its x where it was.
    func testTheSourcePagesTopWinsOverTheHour() async throws {
        for area in StartHourArea.six where area.name != StartHourArea.phoneOnItsSide.name {
            for joined in [false, true] {
                for kind in [PageKind.week, .day] {
                    let what = "\(area.name), \(joined ? "joined" : "one page"), \(kind)"
                    let new = try await opened(6, joined: joined, kind, wednesday, area, Zoom.all[0], reveal: { page, origin in
                        MainActor.assumeIsolated { self.rig.paths.bandTopRect(midX: origin + page.size.width / 2) }
                    })
                    XCTAssertEqual(new.offset.y, 0, accuracy: 0.01, "\(what): a new page")
                    var there = try await opened(6, joined: joined, kind, wednesday, area, Zoom.all[0])
                    let x = there.offset.x
                    XCTAssertEqual(there.topY, 6 * unit(kind), accuracy: 1, what)
                    await rig.reveal(rig.paths.bandTopRect(midX: (x + area.size.width / 2) / there.zoom), on: &there)
                    XCTAssertEqual(there.offset.y, 0, accuracy: 0.01, "\(what): the page already there")
                    XCTAssertEqual(there.offset.x, x, accuracy: 0.01, what)
                }
            }
        }
    }

    // MARK: - The page behind the settings, and 「今日」

    /// H-18, H-19: a changed choice takes the page there at once, the zoom and the x staying; 「自動」 where a new page would open.
    func testAChangedHourMovesThePageThatIsThere() async throws {
        for area in StartHourArea.six {
            for joined in [false, true] {
                for kind in [PageKind.week, .day] {
                    for zoom in Zoom.all {
                        let what = "\(area.name), \(joined ? "joined" : "one page"), \(kind), \(zoom.name)"
                        let automatic = (shown: try await opened(nil, joined: joined, kind, wednesday, area, zoom), pageId: PageNavigation.pageId(kind, focus: wednesday))
                        var shown = try await opened(6, joined: joined, kind, wednesday, area, zoom)
                        let x = shown.offset.x, scale = shown.zoom
                        for hour in [8, 0, nil, 12] as [Int?] {
                            rig.hour = hour
                            let id = rig.paths.span?.focusPageId ?? shown.view.layout.pageId
                            let layout: any PageLayout = rig.paths.span?.layout ?? shown.view.layout
                            let rect = rig.paths.startHourChangedRect(layout: layout, focusPageId: id, viewport: shown.viewport, area: area.size, now: rig.now)
                            await rig.reveal(try XCTUnwrap(rect, what), on: &shown)
                            // Pinched, a window of narrow days has the next day in the middle: that one is the page then, and opens at 7:00.
                            let onToday = id == automatic.pageId
                            XCTAssertTrue(onToday || (joined && kind == .day && !zoom.fit && zoom.ratio > 1), what)
                            let y = hour.map { CGFloat($0) * unit(kind) * scale } ?? (onToday ? automatic.shown.offset.y : 7 * unit(kind) * scale)
                            XCTAssertEqual(shown.offset.y, y, accuracy: 0.5, "\(what), to \(hour.map(String.init) ?? "automatic")")
                            XCTAssertEqual(shown.offset.x, x, accuracy: 0.5, what)
                            XCTAssertEqual(shown.zoom, scale, what)
                        }
                    }
                }
            }
        }
    }

    /// H-13 to H-15 on the one page that shows today: from the memo to the hour, or before that hour to an hour before now; from above it
    /// nothing moves; x never.
    func testTodayOnTheOnePageThatIsThere() async throws {
        for area in StartHourArea.six {
            for kind in [PageKind.week, .day] {
                for (hour, from, to) in [(15, CGFloat(30), CGFloat(6)), (15, 1, 1), (3, 30, 2), (3, 6, 2)] {
                    nowHour = hour
                    let what = "\(area.name), \(kind), now \(hour):00, from \(from)"
                    var shown = try await opened(6, joined: false, kind, wednesday, area, Zoom.all[0])
                    let x = shown.offset.x
                    shown.container.canvasView.contentOffset = CGPoint(x: x, y: from * unit(kind) * shown.zoom)
                    let rect = rig.paths.startHourTodayRect(onePage: shown.view.layout, viewport: shown.viewport, area: area.size, now: rig.now)
                    await rig.reveal(try XCTUnwrap(rect, what), on: &shown)
                    XCTAssertEqual(shown.offset.y, to * unit(kind) * shown.zoom, accuracy: 0.5, what)
                    XCTAssertEqual(shown.offset.x, x, accuracy: 0.5, what)
                }
            }
        }
        rig.hour = nil
        let layout = StartHourRig.onePage(.week, wednesday, now: rig.now)
        XCTAssertNil(rig.paths.startHourTodayRect(onePage: layout, viewport: PaperViewport(offsetX: 0, zoom: 0.5, width: 834), area: CGSize(width: 834, height: 955),
                                                  now: rig.now), "without the choice nothing moves")
    }
}
