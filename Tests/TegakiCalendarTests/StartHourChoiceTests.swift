import XCTest
@testable import TegakiCalendar

// 1.9 「表示開始時刻」: the stored value (`StartHourChoice`). One key, `page.startHour`; whatever is no whole hour of 0 … 12 is 「自動」
// (nil, 1.8's openings), and reading never writes. Screenshot mode takes `--screenshot-start-hour` alone.

@MainActor
final class StartHourChoiceTests: XCTestCase {
    private func scratch() throws -> UserDefaults {
        let name = "StartHourChoiceTests-\(UUID().uuidString)"
        addTeardownBlock { UserDefaults.standard.removePersistentDomain(forName: name) }
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    private func shot(_ arguments: [String]) throws -> ScreenshotMode.Config {
        try XCTUnwrap(ScreenshotMode.parse(["--screenshot-mode"] + arguments))
    }

    func testEveryHourIsReadBack() throws {
        XCTAssertEqual(StartHourChoice.key, "page.startHour")
        XCTAssertEqual(StartHourChoice.hours, 0...12)
        let defaults = try scratch()
        XCTAssertNil(StartHourChoice.stored(defaults), "nothing kept: automatic")
        for hour in 0...12 {
            defaults.set(hour, forKey: "page.startHour")
            XCTAssertEqual(StartHourChoice.stored(defaults), hour)
            XCTAssertEqual(StartHourChoice.atLaunch(shot: nil, defaults), hour)
        }
        defaults.set(6.0, forKey: "page.startHour")
        XCTAssertEqual(StartHourChoice.stored(defaults), 6, "a whole number, however it was written")
    }

    /// Anything else is 「自動」, and what was kept stays as it was: reading is not repairing.
    func testABrokenValueIsAutomaticAndReadingWritesNothing() throws {
        let defaults = try scratch()
        for value in [-1 as Any, 13 as Any, 24 as Any, 6.5 as Any, "6" as Any, "" as Any, true as Any, false as Any, [6] as Any, Data([6]) as Any,
                      Double.nan as Any, Double.infinity as Any, 1e30 as Any, Int.max as Any] {
            defaults.set(value, forKey: "page.startHour")
            let before = defaults.object(forKey: "page.startHour") as? NSObject
            XCTAssertNotNil(before, "\(value)")
            XCTAssertNil(StartHourChoice.stored(defaults), "\(value)")
            XCTAssertNil(StartHourChoice.atLaunch(shot: nil, defaults), "\(value)")
            XCTAssertEqual(defaults.object(forKey: "page.startHour") as? NSObject, before, "\(value): untouched")
        }
        defaults.removeObject(forKey: "page.startHour")
        XCTAssertNil(StartHourChoice.stored(defaults))
        XCTAssertNil(defaults.object(forKey: "page.startHour"), "reading an empty device writes nothing")
    }

    /// The key alone does not make a new device an old one (the first-run guides of `AppSettings.isExistingUser`).
    func testTheKeyIsNoSignOfAnExistingUser() throws {
        let defaults = try scratch()
        let before = AppSettings.isExistingUser(defaults)
        defaults.set(6, forKey: StartHourChoice.key)
        XCTAssertEqual(AppSettings.isExistingUser(defaults), before)
        XCTAssertFalse(before)
    }

    /// `set`: told once for each change, never for the same value; an hour outside the choices is 「自動」.
    func testSetTellsOnlyAChange() {
        let kept = StartHourChoice.current
        defer { StartHourChoice.set(kept) }
        StartHourChoice.set(nil)
        final class Told: @unchecked Sendable { var hours: [Int?] = [] }
        let told = Told()
        let watch = NotificationCenter.default.addObserver(forName: StartHourChoice.didChange, object: nil, queue: nil) { _ in
            MainActor.assumeIsolated { told.hours.append(StartHourChoice.current) }
        }
        defer { NotificationCenter.default.removeObserver(watch) }
        StartHourChoice.set(nil)
        StartHourChoice.set(6)
        StartHourChoice.set(6)
        StartHourChoice.set(0)
        StartHourChoice.set(13)
        StartHourChoice.set(-1)
        StartHourChoice.set(12)
        StartHourChoice.set(nil)
        XCTAssertEqual(told.hours, [6, 0, nil, 12, nil])
    }

    /// Screenshot mode: the argument, 「自動」 without it or with anything that is no choice; the stored value is not read.
    func testScreenshotModeTakesItsArgumentOnly() throws {
        let defaults = try scratch()
        defaults.set(9, forKey: StartHourChoice.key)
        XCTAssertNil(StartHourChoice.atLaunch(shot: try shot([]), defaults), "not the stored 9")
        for hour in 0...12 {
            let config = try shot(["--screenshot-start-hour", "\(hour)"])
            XCTAssertEqual(config.startHour, hour)
            XCTAssertEqual(StartHourChoice.atLaunch(shot: config, defaults), hour)
        }
        for word in ["-1", "13", "6.5", "six", "", "06:00"] {
            XCTAssertNil(try shot(["--screenshot-start-hour", word]).startHour, word)
        }
        XCTAssertNil(try shot(["--screenshot-start-hour"]).startHour, "no value")
        XCTAssertEqual(try shot(["--screenshot-page", "week", "--screenshot-start-hour", "8", "--screenshot-span", "on"]).startHour, 8)
        XCTAssertEqual(defaults.integer(forKey: StartHourChoice.key), 9, "and nothing is written")
    }
}
