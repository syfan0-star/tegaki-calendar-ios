import InkModel
import Layout
import SwiftUI
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.5): the window's newest layout reaches the events' and the items' controllers also when
// SwiftUI leaves the screen's `onChange` out. SwiftUI runs an `onChange` at most twice in one frame and never makes the
// third call later (measured on iOS 27.2 and 27.3), and a launch composes the opened window three times more. `ScreenPaths`
// looks at the feeds a little after each composition (`windowFed(_:)`, `onWindowUnfed`): here with the wait in the test's hands
// (`TestSleeper`), over a live window of joined months. The screen's own lines are read from its source.

@MainActor
final class WindowFeedSpanTests: XCTestCase {
    private var bed: SessionTestBed!
    private var savedDefaults: UserDefaults!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var paths: ScreenPaths!
    private var look: TestSleeper!
    private var asked = 0
    /// The all-day events of the 13th the window reads: from five on their lanes make its week's row taller.
    private var busyDay = 0
    private var windows: [UIWindow] = []

    private let oct7 = DayKey(year: 2026, month: 10, day: 7)
    private let m10 = "m1-2026-10"
    private let labelId = "0b0e2b0e-6a53-4a53-9a53-1f6b6e6a5301"

    override func setUp() async throws {
        bed = try SessionTestBed("WindowFeedSpanTests")
        suiteName = "WindowFeedSpanTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        asked = 0
        busyDay = 0
        look = TestSleeper()
        let sleeper = bed.sessionSleeper, look = look!
        paths = ScreenPaths(sync: bed.engine, onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) }),
                            screenshot: false, settingOn: { true }, defaults: scratch, sleep: { await sleeper.sleep($0) },
                            clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        paths.feedCheckWait = { await look.sleep(ScreenPaths.feedCheckDelay) }
        paths.eventSource = { [weak self] start, end in self?.events(from: start, to: end) ?? [] }
    }

    override func tearDown() async throws {
        for window in windows {
            window.isHidden = true
            window.rootViewController = nil
        }
        windows = []
        await look?.advance()
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        paths = nil
        bed?.tearDown()
        bed = nil
    }

    private func events(from start: DayKey, to end: DayKey) -> [LayoutEvent] {
        let day = DayKey(year: 2026, month: 10, day: 13)
        guard start <= day, day < end else { return [] }
        return (0..<busyDay).map {
            LayoutEvent(id: "e\($0)", title: "e\($0)", allDay: true, start: day.startOfDay(in: SessionTestBed.tokyo),
                        end: day.adding(days: 1).startOfDay(in: SessionTestBed.tokyo), colorHex: "#3b82f6", calendarId: "c")
        }
    }

    /// The window of months around 2026-10 (a label on the 20th), its pages read.
    private func openMonths() async throws -> SpanSession {
        let label = PaperItem(id: labelId, kind: .text, cell: "2026-10-20", rect: CGRect(x: 20, y: 40, width: 150, height: 60),
                              t: 1_790_000_000_000, text: "label")
        try bed.store.save(PaperItemEdit.add(label.jsonValue, id: labelId, to: InkPage.empty(pageId: m10), now: 1_790_000_000_000))
        let opened = paths.open(ScreenPaths.Opening(kind: .month, focus: oct7, weekStart: .monday,
                                                    device: ScreenPaths.Device(deviceClass: .iPad11, orientation: .portrait), paperArea: nil,
                                                    context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo)))
        XCTAssertEqual(opened, .joined)
        let session = try XCTUnwrap(paths.span)
        await session.prefetch()
        return session
    }

    private func feedAll() {
        for feed in ScreenPaths.WindowFeed.allCases { paths.windowFed(feed) }
    }

    /// The look that a composition asked for comes now.
    private func lookNow() async {
        for _ in 0..<24 { await Task.yield() }
        await look.advance()
    }

    // MARK: - When the screen is asked

    /// A window both feeds have read is never fed again; one that a feed has not read is, once however often it was composed.
    func testOnlyAWindowThatAFeedHasNotReadIsAskedFor() async throws {
        paths.onWindowUnfed = { [weak self] in
            self?.asked += 1
            self?.feedAll()
        }
        let session = try await openMonths()
        feedAll()
        await lookNow()
        XCTAssertEqual(asked, 0, "the opening was fed")

        paths.contextChanged()
        feedAll()
        await lookNow()
        XCTAssertEqual(asked, 0, "fed by the frame's own call: nothing more")

        for _ in 0..<3 { paths.contextChanged() }
        await lookNow()
        XCTAssertEqual(asked, 1, "three compositions, no call: asked once")
        await lookNow()
        XCTAssertEqual(asked, 1, "and it was fed")

        for left in ScreenPaths.WindowFeed.allCases {
            paths.contextChanged()
            for feed in ScreenPaths.WindowFeed.allCases where feed != left { paths.windowFed(feed) }
            let before = asked
            await lookNow()
            XCTAssertEqual(asked, before + 1, "\(left) alone was left out")
        }

        paths.contextChanged()
        feedAll()
        paths.contextChanged()
        let before = asked
        await lookNow()
        XCTAssertEqual(asked, before + 1, "fed with the version before the last")
        XCTAssertGreaterThan(session.windowVersion, 6)
    }

    /// Another window of the same version is another window; off the joined path there is nothing to feed.
    func testAnotherWindowIsAskedForAndTheOnePageIsNot() async throws {
        let first = try await openMonths()
        feedAll()
        paths.onWindowUnfed = { [weak self] in self?.asked += 1 }
        let second = try await openMonths()
        XCTAssertEqual(first.windowVersion, second.windowVersion)
        XCTAssertNotEqual(first.id, second.id)
        await lookNow()
        XCTAssertEqual(asked, 1, "the new window, whatever its version")

        paths.contextChanged()
        paths.eraseAll(reopen: nil)
        XCTAssertNil(paths.span)
        await lookNow()
        XCTAssertEqual(asked, 1, "no window on the screen")
    }

    // MARK: - SwiftUI leaves the last call out

    /// The screen's `onChange` on a view of its own: its action feeds the window it reads, then the window is composed again
    /// while `more` lasts, as the read events do after the return to the front.
    private final class Feeder {
        var fed: SpanLayout?
        var calls = 0
        var more = 0
    }

    private struct FeedingView: View {
        @ObservedObject var paths: ScreenPaths
        let feed: () -> Void

        var body: some View {
            Color.clear.onChange(of: paths.span?.windowVersion) { feed() }
        }
    }

    private func show(_ view: some View) async throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        windows.append(window)
        window.layoutIfNeeded()
        await frames()
    }

    /// A few frames of the screen.
    private func frames() async {
        try? await Task.sleep(for: .milliseconds(200))
    }

    /// Compositions that follow one another within a frame, the 13th's week taller in each from the third on: SwiftUI's calls
    /// stop at the second (the feed then holds a window whose rows are not the paper's, and a finger on the 20th's label misses
    /// it); the look a moment later feeds the window on the screen.
    func testTheLastWindowOfABusyFrameReachesTheFeeds() async throws {
        let session = try await openMonths()
        let feeder = Feeder()
        let board = PaperItemsBoard()
        let feed: () -> Void = { [weak self] in
            guard let self, let span = paths.span else { return }
            feeder.fed = span.layout
            for page in span.layout.pages where span.isRead(page.pageId) {
                if let held = span.page(page.pageId) { board.set(page: held) }
            }
            feedAll()
        }
        feed()
        paths.onWindowUnfed = { [weak self] in
            self?.asked += 1
            feed()
        }
        try await show(FeedingView(paths: paths) { [weak self] in
            feeder.calls += 1
            feed()
            guard let self, feeder.more > 0 else { return }
            feeder.more -= 1
            busyDay = 4 * feeder.calls
            session.reloadEvents()
        })
        await lookNow()
        XCTAssertEqual(asked, 0)

        let place = { (layout: SpanLayout) in
            ItemHit.placements(layout: layout, items: { board.items(pageId: $0) }).first { $0.item.id == self.labelId }?.rect
        }
        let start = try XCTUnwrap(place(session.layout))
        feeder.more = 3
        paths.contextChanged()
        await frames()
        let right = try XCTUnwrap(place(session.layout))
        XCTAssertGreaterThan(right.minY, start.minY + 40, "the events of the last window moved the label's row")
        let before = try XCTUnwrap(place(try XCTUnwrap(feeder.fed)))
        print("WindowFeedSpanTests: SwiftUI made \(feeder.calls) calls for \(4 - feeder.more) windows; the fed label is \(abs(before.minY - right.minY)) lu off")

        await lookNow()
        XCTAssertEqual(try XCTUnwrap(place(try XCTUnwrap(feeder.fed))), right, "the label where the paper of now draws it")
        XCTAssertEqual(feeder.fed?.size, session.layout.size)
        if before != right { XCTAssertEqual(asked, 1, "SwiftUI left the last call out: the look made it") }
    }

    // MARK: - The screen's lines

    /// The screen's two feeds note what they read, and both are made when the paths ask.
    func testTheScreenNotesAndMakesBothFeeds() throws {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        XCTAssertTrue(code.contains("paths.onWindowUnfed = { feedEventLayout() feedItems() }"))
        XCTAssertTrue(code.contains("eventDrag.layout = layout } paths.windowFed(.events) }"))
        XCTAssertTrue(code.contains("PaperItemsBoard.shared.set(page: onePage.page) } paths.windowFed(.items) }"))
        XCTAssertEqual(code.components(separatedBy: "paths.windowFed(").count - 1, 2)
    }
}
