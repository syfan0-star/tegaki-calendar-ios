import Layout
import XCTest
@testable import TegakiCalendar

/// 1.9 (docs/R1_9_CONTRACT.md §3.13): the first-time guide of the joined pages says that one can write on across the boundary. While the app is read
/// only that is not so: the card does not come and is not recorded, and it comes once writing is possible.
@MainActor
final class SpanGuideReadOnlyTests: XCTestCase {
    private let suite = "test-\(UUID())"

    override func setUp() async throws {
        AppSettings.defaults = UserDefaults(suiteName: suite) ?? .standard
    }

    override func tearDown() async throws {
        AppSettings.defaults = .standard
        UserDefaults.standard.removePersistentDomain(forName: suite)
    }

    private func settle() async { for _ in 0..<20 { await Task.yield() } }

    func testNoCardWhileReadOnly() async {
        let sleeper = TestSleeper(), model = SpanGuideModel(screenshot: false, testHost: false, sleep: { await sleeper.sleep($0) })
        for kind in PageKind.allCases {
            for finger in [false, true] {
                model.canWrite = false
                XCTAssertFalse(model.showIfDue(kind, joined: true, allowFinger: finger), "\(kind)")
                XCTAssertNil(model.card, "\(kind)")
            }
            XCTAssertFalse(AppSettings.spanGuideShown(kind), "\(kind): still owed")
            // Bought, or the trial began: the next calm moment shows it, and only the card that was seen is recorded.
            model.canWrite = true
            XCTAssertTrue(model.showIfDue(kind, joined: true, allowFinger: true), "\(kind)")
            XCTAssertEqual(model.card?.text, SpanGuide.text(kind: kind, allowFinger: true))
            model.close()
            XCTAssertTrue(AppSettings.spanGuideShown(kind), "\(kind)")
            XCTAssertFalse(model.showIfDue(kind, joined: true, allowFinger: true), "\(kind): once")
        }
    }

    /// The subscription ends while the card is up: it goes, its 8 seconds record nothing, and it is still owed.
    func testACardThatIsUpGoesUnseen() async {
        let sleeper = TestSleeper(), model = SpanGuideModel(screenshot: false, testHost: false, sleep: { await sleeper.sleep($0) })
        XCTAssertTrue(model.showIfDue(.week, joined: true, allowFinger: false))
        await settle()
        model.canWrite = false
        XCTAssertNil(model.card)
        await sleeper.advance()
        await settle()
        XCTAssertFalse(AppSettings.spanGuideShown(.week))
        model.canWrite = true
        XCTAssertNil(model.card, "the screen shows it, when it is calm")
        XCTAssertTrue(model.showIfDue(.week, joined: true, allowFinger: false))
        // The photo's card is the photo's.
        model.showForPhoto(.day, allowFinger: false)
        model.canWrite = false
        XCTAssertEqual(model.card?.kind, .day)
        model.dismiss()
    }

    /// The screen tells it at each calm moment, and when the app turns read only or writable (read from the source: XCTest does not run the screen).
    func testTheScreenTellsIt() throws {
        let root = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent("Sources/TegakiCalendar/Views/CalendarRootScreen.swift"), encoding: .utf8)
        let code = String(WeekMemoSpanTests.codeOnly(text)).split(whereSeparator: \.isWhitespace).joined(separator: " ")
        XCTAssertTrue(code.contains("func showSpanGuideIfCalm() { guide.canWrite = !readOnly guard paths.path == .joined,"))
        XCTAssertTrue(code.contains("private func readOnlyChanged() { showSpanGuideIfCalm() guard readOnly else { return }"))
        XCTAssertTrue(code.contains(".onChange(of: readOnly) { readOnlyChanged() }"))
    }
}
