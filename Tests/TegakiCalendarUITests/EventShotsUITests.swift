import UIKit
import XCTest

/// 1.5 (docs/R1_5_CONTRACT.md §6.5, §5.6, §2.1, 0i-24): the photos of the finger on the events for the confirmation page —
/// outside J-4 (`screenshots`) and the store's photos (§6.2, §6.6). XCUITest's `press(forDuration:thenDragTo:)` sends the whole
/// gesture in one call and never returns in the middle of a press, so every photo opens in the state of `--screenshot-drag`
/// (`ScreenshotMode.DragShot`: the screen builds it) and is taken as it stands; no gesture is made here. Only a job that passes
/// where to write and the device's id runs it (`TEGAKI_EVENT_SHOT_OUT`, `TEGAKI_EVENT_SHOT_DEVICE`: ipad13 or iphone69;
/// xcodebuild hands `TEST_RUNNER_TEGAKI_EVENT_SHOT_…` to the test runner without the prefix — the fixed-rows-shots job's step
/// "Event shots (1.5)", C's, §6.1); anywhere else every test skips itself, so the iPhone's UI test step only counts them as
/// skipped (as `FixedRowsShotsUITests`). The photos are an artifact of their own, not J-4's.
///
/// Every photo is portrait, in screenshot mode on 2026-10 (the demo month, Monday first; the week w-2026-10-05, the day
/// 10/7, the month m1-2026-10) on one page (screenshot mode's path without `--screenshot-span`) at the opening zoom, in
/// Japanese, with `--screenshot-probe` (the canvas is read out; a toast stays 20 s), 「指でも書く」 on for the 6.9-inch iPhone
/// (its default, as the owner's iPhone) and off for the 13-inch iPad. `undo` (the toast after a move, the event where it
/// landed) also passes `--screenshot-event-writes`, the writable demo the state needs (0i-24: `--screenshot-drag` alone makes
/// none). Ten photos, `<device>-portrait-event-<state>.png`:
/// - `testTheWeeksShots`: `lifted` (the floating box, its time 「14:00〜15:00」-style label, the cover of its place) and
///   `selected` (the frame, the two handles and the menu 「開く」「複製」「削除」) and `undo` (「予定を移動しました」 with
///   「取り消す」) on both devices; `create` (the draft box of a long press on an empty slot) on the iPad; `create-here`
///   (「ここに予定を作る」) on the iPhone — 8;
/// - `testTheDayAndMonthShots`: `day-lifted` (the day page's floating box) on the iPhone and `month-menu` (the month's menu of
///   a long press) on the iPad — 2.
/// The parts §8.5 may cut take their photos out (`EventFeatures.current`, read out of the app's source as EventDragUITests
/// does: `createHere` off, no `create-here`; `fingerDrawingPress` off, none of the iPhone's five); each device's first line
/// says how many it expects.
///
/// Each launch waits for the canvas at rest (two reads of the probe 0.5 s apart agree on its zoom, offset, height and strokes,
/// and again 1 s later; a launch that never got there is made once more, FLAKE-1 of docs/M7C.md), then up to 5 s for what
/// tells the state is up, then 1 s (the overlay's last turn), and writes the photo and one line `event shots:` — the window,
/// the canvas's frame, the probe's zoom, ox and oy, `ok=` and the state's elements found or missing, and the probe. `ok=yes`:
/// every element that shows the state is there (`selected`, `month-menu`: `event.menu.open`, `event.menu.duplicate`,
/// `event.menu.delete`; `undo`: `toast.action` and the toast's words; `create-here`: `event.createHere`); `ok=no`: one is
/// missing (the screen did not build the state); `ok=eye`: the state is drawn only (`lifted`, `day-lifted`, `create`: the
/// overlay's drawing is hidden from VoiceOver), so only the lead's eyes tell. `ok=no` fails no test (a warning; §6.5: the lead
/// looks at every photo, the box, the handles and the menu's words); a canvas that never settled fails the test. Every line is
/// printed and appended to `<out>/lines/<device>.txt`.
@MainActor
final class EventShotsUITests: XCTestCase {
    private struct Setup {
        let out: URL
        let device: String
        let features: ShotFeatures
    }

    /// One photo: its `--screenshot-drag` state, the page it opens, its devices, whether it needs the writable demo, the
    /// identifiers that show the state (none: drawn only) and the toast's words when it has one.
    private struct Shot {
        let state: String
        let page: String
        let devices: [String]
        var writes = false
        var shows: [String] = []
        var toast: String?
        /// The part of §8.5 it belongs to (nil: none).
        var part: Part?

        enum Part { case createHere }
    }

    private static let menu = ["event.menu.open", "event.menu.duplicate", "event.menu.delete"]
    private static let both = ["ipad13", "iphone69"]
    private static let weekShots = [
        Shot(state: "lifted", page: "week", devices: both),
        Shot(state: "selected", page: "week", devices: both, shows: menu),
        Shot(state: "undo", page: "week", devices: both, writes: true, shows: ["toast.action"], toast: "予定を移動しました"),
        Shot(state: "create", page: "week", devices: ["ipad13"]),
        Shot(state: "create-here", page: "week", devices: ["iphone69"], shows: ["event.createHere"], part: .createHere),
    ]
    private static let dayAndMonthShots = [
        Shot(state: "day-lifted", page: "day", devices: ["iphone69"]),
        Shot(state: "month-menu", page: "month", devices: ["ipad13"], shows: menu),
    ]
    private static let japanese = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
    /// How long a photo waits after the state showed (s): the overlay's and the sticky heading's last turn.
    private let photoWait: TimeInterval = 1

    // MARK: The tests

    func testTheWeeksShots() throws {
        let setup = try setup()
        XCUIDevice.shared.orientation = .portrait
        for shot in Self.weekShots where takes(shot, setup) {
            photo(setup, shot)
        }
    }

    func testTheDayAndMonthShots() throws {
        let setup = try setup()
        XCUIDevice.shared.orientation = .portrait
        for shot in Self.dayAndMonthShots where takes(shot, setup) {
            photo(setup, shot)
        }
    }

    // MARK: Which photos

    /// The shot is this device's and its part of §8.5 is not cut (the iPhone's five need the long press with 「指でも書く」 on).
    private func takes(_ shot: Shot, _ setup: Setup) -> Bool {
        guard shot.devices.contains(setup.device) else { return false }
        if setup.device == "iphone69", !setup.features.fingerDrawingPress { return false }
        if shot.part == .createHere, !setup.features.createHere { return false }
        return true
    }

    /// Whether this test process wrote its device line (`announce`).
    private static var announced = false

    /// The device's first line, before any photo line: the photos it takes (`N photos expected` for the job) and the parts
    /// read from the source. Written once per test process by whichever test runs first (`setup()`): XCTest runs a class's
    /// tests in the order of their names, so `testTheDayAndMonthShots` comes before `testTheWeeksShots`.
    private func announce(_ setup: Setup) {
        guard !Self.announced else { return }
        Self.announced = true
        let taken = (Self.weekShots + Self.dayAndMonthShots).filter { takes($0, setup) }.map(\.state)
        record(setup, "event shots: \(setup.device) \(taken.count) photos expected (\(taken.joined(separator: ", "))); EventFeatures \(setup.features.text)")
    }

    // MARK: The photos

    private func photo(_ setup: Setup, _ shot: Shot) {
        let name = "\(setup.device)-portrait-event-\(shot.state)"
        let arguments = ["--screenshot-page", shot.page, "--screenshot-drag", shot.state] + (shot.writes ? ["--screenshot-event-writes"] : [])
            + ["-allowFingerDrawing", setup.device == "iphone69" ? "YES" : "NO", "-allowFingerDrawingChosen", "YES"]
        guard let launched = settledLaunch(setup, name, arguments: arguments) else {
            XCTFail("\(name): the canvas never settled: no photo of the state")
            return
        }
        let (app, view, attempt) = launched
        defer { app.terminate() }
        var found: [String] = []
        var missing: [String] = []
        for identifier in shot.shows {
            let element = app.descendants(matching: .any).matching(identifier: identifier).firstMatch
            if element.waitForExistence(timeout: found.isEmpty && missing.isEmpty ? 5 : 1) {
                found.append(identifier)
            } else {
                missing.append(identifier)
            }
        }
        if let toast = shot.toast {
            let words = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", toast)).firstMatch
            if words.waitForExistence(timeout: 1) { found.append("「\(toast)」") } else { missing.append("「\(toast)」") }
        }
        let ok = shot.shows.isEmpty && shot.toast == nil ? "eye" : missing.isEmpty ? "yes" : "no"
        let file = "\(name).png"
        let how = takePhoto(app, setup, file: file)
        record(setup, "event shots: \(name) photo=\(how) attempt=\(attempt) ok=\(ok) found=\(found.isEmpty ? "-" : found.joined(separator: ","))"
            + " missing=\(missing.isEmpty ? "-" : missing.joined(separator: ",")) window=\(Self.text(app.windows.firstMatch.frame))"
            + " frame=\(Self.text(view.frame)) zoom=\(view.probe["zoom"] ?? "?") ox=\(view.probe["ox"] ?? "?") oy=\(view.probe["oy"] ?? "?")"
            + " args=\(arguments.joined(separator: "_")) probe=\(view.raw)")
    }

    /// One launch with `arguments`, settled (`steady`), made once more when it never settled. The app stays up for the photo
    /// (the caller terminates it). nil (logged) when it did not settle twice.
    private func settledLaunch(_ setup: Setup, _ name: String, arguments: [String]) -> (app: XCUIApplication, view: Settled, attempt: Int)? {
        for attempt in 1...2 {
            XCUIDevice.shared.orientation = .portrait
            let app = launch(arguments)
            let canvas = app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
            if canvas.waitForExistence(timeout: 45), let view = steady(app) {
                return (app, view, attempt)
            }
            record(setup, "event shots: \(name) attempt=\(attempt) not settled; probe=\(probeValue(app))")
            app.terminate()
        }
        return nil
    }

    // MARK: Taking a photo

    /// Writes `file` under the output folder: the app's screenshot (portrait). Returns how it was taken.
    private func takePhoto(_ app: XCUIApplication, _ setup: Setup, file: String) -> String {
        Thread.sleep(forTimeInterval: photoWait)
        let url = setup.out.appendingPathComponent(file)
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let shot = app.screenshot()
        do {
            try shot.pngRepresentation.write(to: url)
        } catch {
            XCTFail("\(file): the PNG was not written: \(error)")
        }
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = file
        attachment.lifetime = .deleteOnSuccess
        add(attachment)
        return "xcui"
    }

    // MARK: Reading the screen

    /// The canvas at rest: its probe and its frame.
    private struct Settled {
        let probe: [String: String]
        let raw: String
        let frame: CGRect
    }

    private func setup() throws -> Setup {
        let env = ProcessInfo.processInfo.environment
        guard let out = env["TEGAKI_EVENT_SHOT_OUT"], !out.isEmpty, let device = env["TEGAKI_EVENT_SHOT_DEVICE"], !device.isEmpty else {
            throw XCTSkip("only in a job that takes the photos of the finger on the events")
        }
        guard Self.both.contains(device) else {
            throw XCTSkip("the photos of the finger are taken on the 13-inch iPad and the 6.9-inch iPhone, not on \(device)")
        }
        let folder = URL(fileURLWithPath: out, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let setup = Setup(out: folder, device: device, features: ShotFeatures.read())
        announce(setup)
        return setup
    }

    /// One launch in screenshot mode on 2026-10 (the 7th, a Wednesday) with the probe, in Japanese.
    private func launch(_ arguments: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-probe"] + arguments + Self.japanese
        app.launch()
        return app
    }

    private func probeValue(_ app: XCUIApplication) -> String {
        let canvas = app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
        return canvas.exists ? (canvas.value as? String ?? "-") : "-"
    }

    /// The canvas at rest (`settledCounted`), and the same 1 s later; tried three times. nil when it never held.
    private func steady(_ app: XCUIApplication) -> Settled? {
        for _ in 1...3 {
            guard let first = settledCounted(app) else { return nil }
            Thread.sleep(forTimeInterval: 1)
            guard let second = settledCounted(app) else { return nil }
            if Self.same(first, second) { return second }
        }
        return nil
    }

    /// The canvas once two reads 0.5 s apart agree on the probe's zoom, offset, height and strokes and the canvas's frame;
    /// the deadline read once more after it and at least `reads` reads in all; nil otherwise.
    private func settledCounted(_ app: XCUIApplication, timeout: TimeInterval = 30, reads: Int = 8) -> Settled? {
        let canvas = app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
        let deadline = Date().addingTimeInterval(timeout)
        var last: Settled?
        var count = 0
        var pastDeadline = false
        while true {
            count += 1
            var now: Settled?
            if canvas.exists, let raw = canvas.value as? String, Double(Self.fields(raw)["zoom"] ?? "") ?? 0 > 0 {
                let frame = canvas.frame
                if frame.width > 0 {
                    now = Settled(probe: Self.fields(raw), raw: raw, frame: frame)
                }
            }
            if let now, let previous = last, Self.same(previous, now) { return now }
            last = now
            if pastDeadline, count >= reads { return nil }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.5)
        }
    }

    private static func same(_ a: Settled, _ b: Settled) -> Bool {
        a.frame == b.frame && ["page", "zoom", "ox", "oy", "ph", "pk", "ink"].allSatisfy { a.probe[$0] == b.probe[$0] }
    }

    /// `key=value` pairs joined by `;` (the probe).
    private static func fields(_ raw: String) -> [String: String] {
        var values: [String: String] = [:]
        for part in raw.split(separator: ";") {
            guard let equals = part.firstIndex(of: "=") else { continue }
            values[String(part[..<equals])] = String(part[part.index(after: equals)...])
        }
        return values
    }

    // MARK: Writing

    /// A line for the job: printed and logged, and appended to `<out>/lines/<device>.txt`.
    private func record(_ setup: Setup, _ line: String) {
        print(line)
        NSLog("%@", line)
        let folder = setup.out.appendingPathComponent("lines", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("\(setup.device).txt")
        let data = Data((line + "\n").utf8)
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(data)
            handle.closeFile()
        } else {
            try? data.write(to: url)
        }
    }

    /// "x,y,w,h" with one decimal (no spaces: the job splits the lines on them).
    private static func text(_ rect: CGRect) -> String {
        [rect.minX, rect.minY, rect.width, rect.height].map { String(format: "%.1f", Double($0)) }.joined(separator: ",")
    }
}

/// `EventFeatures.current` (Views/EventDragController.swift, §8.5's one constant) as its source says; every part on (the
/// shipped value) when the source cannot be read (EventDragUITests reads it the same way).
private struct ShotFeatures {
    var createHere = true
    var fingerDrawingPress = true
    var source = "the shipped default (all on)"

    var text: String { "createHere=\(createHere) fingerDrawingPress=\(fingerDrawingPress) (\(source))" }

    static func read() -> ShotFeatures {
        let relative = "Sources/TegakiCalendar/Views/EventDragController.swift"
        let repository = URL(fileURLWithPath: "\(#filePath)").deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: repository.appendingPathComponent(relative), encoding: .utf8),
              let head = text.range(of: "static let current = EventFeatures("),
              let tail = text.range(of: ")", range: head.upperBound..<text.endIndex) else {
            return ShotFeatures(source: "\(relative) not readable or without `static let current = EventFeatures(`: every part taken as on")
        }
        var values: [String: Bool] = [:]
        for part in text[head.upperBound..<tail.lowerBound].split(separator: ",") {
            let pair = part.split(separator: ":").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            guard pair.count == 2, pair[1] == "true" || pair[1] == "false" else { continue }
            values[pair[0]] = pair[1] == "true"
        }
        guard let createHere = values["createHere"], let fingerDrawingPress = values["fingerDrawingPress"] else {
            return ShotFeatures(source: "\(relative) names no createHere or fingerDrawingPress: every part taken as on")
        }
        return ShotFeatures(createHere: createHere, fingerDrawingPress: fingerDrawingPress, source: "read from \(relative)")
    }
}
