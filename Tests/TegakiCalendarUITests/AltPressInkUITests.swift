import UIKit
import XCTest

/// r15-alt-a only (docs/R1_5_CONTRACT.md §3.7 (a), §8.1 S0'', 0i-61; never merged): does PencilKit drop the stroke a finger
/// has been drawing with 「指でも書く」 when a long press on an event switches its `drawingGestureRecognizer` off and on
/// (`InkCanvasView.Coordinator.handleAltPress`, the minimal lines of §3.7 (a))? Seen through UIKit, PencilKit and the real
/// screen on an iPhone (build.yml's ui-tests on the iPhone 17; on r15-alt-* that step runs this test alone; its steps are the
/// `alt-a UI:` lines). One launch, three gestures, one finger each:
/// - A (S0''s gesture): down on the sample event (screenshot mode's 「歯科」, 14:00–15:00 on Wednesday 10/7, column 2 of the
///   Monday-first week w-2026-10-05: x 447.7…630.6 lu, y 1,120…1,200 lu), still for 0.9 s (the long press begins at 0.7 s),
///   then 80 lu (an hour) down at 200 pt/s, 0.1 s still, up. No ink stays;
/// - B (the writer's addition): down on the event, 6 pt down at 30 pt/s (inside the long press's 10 pt), then still for 1 s,
///   up. A finger that moves at all makes PencilKit begin its stroke (the trace's `B`); XCUITest's press is perfectly still,
///   so in A PencilKit may not have begun before the long press (`Ha0`), and B makes sure a stroke in progress is what the
///   switch meets: PencilKit's own Begin (`B`) earlier in the trace than the `Ha` token, or `Ha1`/`Ha2`. Asserted for B
///   (without it B tells nothing about a stroke in progress). The app's `Bw` does not count: it is noted as a finger comes
///   down after a lift watch `W` (a previous gesture whose switch left PencilKit without an End), whether PencilKit begins
///   or not. No ink stays;
/// - C (the control): A's gesture on the 7th's empty 17:30 → 18:30. The long press begins there too (`Hn`) and does nothing,
///   so PencilKit keeps the stroke: one stroke more. Without it, a pass of A and B could mean the gesture draws nothing.
///
/// Each gesture reads the probe settled before it (`pk` PencilKit's strokes, `ink` the ledger's live strokes; the trace's
/// last time is the mark), waits for the finger's lift (`Uf`) and PencilKit's End (`E`) after the mark (E at most 5 s more;
/// without it the reads go on and the line says so), then reads `pk` and `ink` 1 s later and once more 2 s after that
/// (§3.7: a slow runner must not pass by reading before the ledger has it). The long press's token after the mark says what
/// it did: `Ha<n>` on the event (n the drawing recogniser's state before the switch: 0 possible, 1 began, 2 changed), `Hn`
/// off it, `Hp` with a Pencil down. The app runs in its screenshot mode (no onboarding, no EventKit, nothing saved) with
/// `--screenshot-probe`, 「指でも書く」 on and already chosen, the one-page path, twice its opening zoom with the paper point
/// (400, 1,000) lu at the top left, in Japanese, in portrait. An iPhone only; elsewhere it skips.
@MainActor
final class AltPressInkUITests: XCTestCase {
    private static let weekPage = "w-2026-10-05"
    private static let zoomRatio = "2"
    private static let offset = "400,1000"

    /// One gesture: down at `from` (paper lu), `hold` s still, to `to` (paper lu) or `screenDy` pt down from `from` at
    /// `velocity` pt/s, `after` s still, up. `onEvent`: the press is on the sample event. `meetsStroke`: the switch must meet
    /// a stroke PencilKit has begun (B).
    private struct Gesture {
        let name: String
        let from: CGPoint
        let to: CGPoint?
        let screenDy: CGFloat
        let hold: TimeInterval
        let velocity: CGFloat
        let after: TimeInterval
        let onEvent: Bool
        var meetsStroke = false

        var length: TimeInterval { hold + after }
    }

    private static let gestures = [
        Gesture(name: "A (on the event, 0.9 s, then an hour down)", from: CGPoint(x: 539, y: 1160), to: CGPoint(x: 539, y: 1240),
                screenDy: 0, hold: 0.9, velocity: 200, after: 0.1, onEvent: true),
        Gesture(name: "B (on the event, 6 pt, then 1 s still)", from: CGPoint(x: 539, y: 1150), to: nil,
                screenDy: 6, hold: 0.1, velocity: 30, after: 1.0, onEvent: true, meetsStroke: true),
        Gesture(name: "C (the control, off the event)", from: CGPoint(x: 539, y: 1400), to: CGPoint(x: 539, y: 1480),
                screenDy: 0, hold: 0.9, velocity: 200, after: 0.1, onEvent: false),
    ]

    /// What one gesture left: the probe before it, the long press's token, the trace's flags and the two reads.
    private struct Outcome {
        let before: AltProbe
        let hold: String?
        let beganBeforeHold: Bool
        let sawLift: Bool
        let sawEnd: Bool
        let sawWatch: Bool
        let first: AltProbe?
        let second: AltProbe?
        let tokens: String
        let took: TimeInterval
    }

    func testALongPressOnTheSampleEventLeavesNoInk() throws {
        try XCTSkipIf(UIDevice.current.userInterfaceIdiom != .phone, "S0''s UI test is for an iPhone (「指でも書く」)")
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = [
            "--screenshot-mode", "--screenshot-month", "2026-10", "--screenshot-page", "week", "--screenshot-span", "off",
            "--screenshot-probe", "--screenshot-zoom", Self.zoomRatio, "--screenshot-offset", Self.offset,
            "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP", "-allowFingerDrawing", "YES", "-allowFingerDrawingChosen", "YES",
        ]
        app.launch()
        defer { app.terminate() }
        log("launched \(app.launchArguments.joined(separator: " "))")
        let canvas = canvasElement(in: app)
        guard canvas.waitForExistence(timeout: 30) || canvas.exists else {
            log("no 「ink-canvas」 element. Elements:\n\(app.debugDescription)")
            return XCTFail("the canvas probe (--screenshot-probe) is missing")
        }
        log("waited \(waitUntilResponsive(canvas)) s for the app to answer quickly")
        guard let start = settledProbe(app, timeout: 30, "the week") else {
            return XCTFail("the week \(Self.weekPage) never settled (probe \(probe(app)?.raw ?? "-"))")
        }
        log("window=\(app.windows.firstMatch.frame) canvas=\(start.frame) zoom=\(start.zoom) offset=\(start.offset); probe \(start.raw)")

        continueAfterFailure = true
        var results: [String] = []
        for gesture in Self.gestures {
            guard let outcome = perform(gesture, in: app) else {
                results.append("\(gesture.name): not run")
                continue
            }
            let delta = gesture.onEvent ? 0 : 1
            let expected = gesture.onEvent ? "Ha" : "Hn"
            let name = gesture.name
            XCTAssertTrue(outcome.sawLift, "\(name): the finger's lift (Uf) is in the trace (\(outcome.tokens))")
            XCTAssertTrue(outcome.hold?.hasPrefix(expected) == true,
                          "\(name): the long press began \(gesture.onEvent ? "on the event and switched the drawing recogniser" : "off the event and did nothing") "
                          + "(\(expected)…; the trace after the mark: \(outcome.tokens)). Without it this gesture tells nothing about (a).")
            if gesture.meetsStroke {
                XCTAssertTrue(outcome.beganBeforeHold || outcome.hold == "Ha1" || outcome.hold == "Ha2",
                              "\(name): the switch met a stroke PencilKit had begun (its B earlier in the trace than the Ha token, or Ha1/Ha2; "
                              + "Bw does not count; the trace after the mark: \(outcome.tokens)). Without it this gesture tells nothing "
                              + "about a stroke in progress.")
            }
            for (label, read) in [("1 s", outcome.first), ("3 s", outcome.second)] {
                XCTAssertEqual(read?.pk, outcome.before.pk + delta,
                               "\(name), \(label) after Uf and E: PencilKit's strokes (pk) \(outcome.before.pk) → \(read.map { "\($0.pk)" } ?? "-"); "
                               + (gesture.onEvent ? "no stroke of the long press stays" : "the control's stroke stays") + " (\(outcome.tokens))")
                XCTAssertEqual(read?.ink, outcome.before.ink + delta,
                               "\(name), \(label) after Uf and E: the ledger's live strokes (ink) \(outcome.before.ink) → \(read.map { "\($0.ink)" } ?? "-"); "
                               + (gesture.onEvent ? "no stroke of the long press stays" : "the control's stroke stays") + " (\(outcome.tokens))")
            }
            let kept = [outcome.first, outcome.second].map { read -> String in
                guard let read else { return "-" }
                return "pk \(signed(read.pk - outcome.before.pk)) ink \(signed(read.ink - outcome.before.ink))"
            }
            results.append("\(name): hold \(outcome.hold ?? "none"), PencilKit's B before it \(outcome.beganBeforeHold ? "yes" : "no"), "
                           + "1 s \(kept[0]), 3 s \(kept[1]), E \(outcome.sawEnd ? "yes" : "no"), W \(outcome.sawWatch ? "yes" : "no")")
        }
        for line in results {
            log("RESULT \(line)")
        }
    }

    // MARK: - One gesture

    /// The steps of the type's comment for one gesture. nil (failed) when it cannot be made.
    private func perform(_ gesture: Gesture, in app: XCUIApplication) -> Outcome? {
        let name = gesture.name
        guard let before = settledProbe(app, timeout: 20, "\(name): before") else {
            XCTFail("\(name): the canvas did not settle before the gesture (probe \(probe(app)?.raw ?? "-"))")
            return nil
        }
        let mark = before.lastTime
        let from = before.screen(gesture.from)
        let to = gesture.to.map { before.screen($0) } ?? CGPoint(x: from.x, y: from.y + gesture.screenDy)
        let inside = before.frame.insetBy(dx: 8, dy: 8)
        guard inside.contains(from), inside.contains(to) else {
            XCTFail("\(name): \(from) → \(to) is outside the canvas \(before.frame) (probe \(before.raw))")
            return nil
        }
        log("\(name): \(gesture.from) lu → \(gesture.to.map { "\($0) lu" } ?? "\(gesture.screenDy) pt down"); on the screen \(from) → \(to); "
            + "pk \(before.pk) ink \(before.ink); mark \(mark) ms")
        keepScreenshot(app, "\(name) — before")
        waitUntilResponsive(canvasElement(in: app))

        let origin = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        let started = Date()
        origin.withOffset(CGVector(dx: from.x, dy: from.y)).press(
            forDuration: gesture.hold, thenDragTo: origin.withOffset(CGVector(dx: to.x, dy: to.y)),
            withVelocity: XCUIGestureVelocity(rawValue: gesture.velocity), thenHoldForDuration: gesture.after)
        let took = Date().timeIntervalSince(started)
        let move = hypot(to.x - from.x, to.y - from.y) / gesture.velocity
        log("\(name): the gesture took \(seconds(took)) (its own length \(seconds(gesture.length + move)))"
            + (took > gesture.length + move + 2.5 ? " — SLOW: the simulator was overloaded, the long press's timing may be off" : ""))

        let lifted = waitForTrace(app, after: mark, timeout: 10, "\(name): Uf") { $0.contains("Uf") }
        let ended = waitForTrace(app, after: mark, timeout: lifted == nil ? 0 : 5, "\(name): E") { $0.contains("Uf") && $0.contains("E") }
        let anchor = Date()
        Thread.sleep(until: anchor.addingTimeInterval(1))
        let first = probe(app)
        keepScreenshot(app, "\(name) — 1 s after Uf and E")
        Thread.sleep(until: anchor.addingTimeInterval(3))
        let second = probe(app)
        keepScreenshot(app, "\(name) — 3 s after Uf and E")

        let last = second ?? first ?? ended ?? lifted
        let after = last?.tokens(after: mark) ?? []
        let names = after.map(\.name)
        // The trace is in the order the canvas noted it, so the order of the tokens (not their ms) tells which came first.
        // Only PencilKit's own Begin counts: `Bw` is noted as a finger comes down after a lift watch, begun or not.
        let holdIndex = after.firstIndex { $0.name.hasPrefix("H") }
        let hold = holdIndex.map { after[$0] }
        let beganBeforeHold = holdIndex.map { h in after[..<h].contains { $0.name == "B" } } ?? false
        let tokens = after.map { "\($0.name)@\($0.time)" }.joined(separator: " ")
        log("\(name): 1 s pk \(first.map { "\($0.pk)" } ?? "-") ink \(first.map { "\($0.ink)" } ?? "-") down \(first?.values["down"] ?? "-"); "
            + "3 s pk \(second.map { "\($0.pk)" } ?? "-") ink \(second.map { "\($0.ink)" } ?? "-") down \(second?.values["down"] ?? "-")")
        log("\(name): the trace after the mark: \(tokens)")
        log("\(name): probe 3 s after \(second?.raw ?? "-")")
        return Outcome(before: before, hold: hold?.name, beganBeforeHold: beganBeforeHold, sawLift: names.contains("Uf"),
                       sawEnd: names.contains("E"), sawWatch: names.contains("W"), first: first, second: second,
                       tokens: tokens, took: took)
    }

    // MARK: - Reading

    private func canvasElement(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "ink-canvas").firstMatch
    }

    private func probe(_ app: XCUIApplication) -> AltProbe? {
        let canvas = canvasElement(in: app)
        guard canvas.exists, let raw = canvas.value as? String else { return nil }
        let probe = AltProbe(raw: raw, frame: canvas.frame)
        return probe.isReady ? probe : nil
    }

    /// The week on its page, nothing on the paper, two reads in a row alike (0.3 s apart). The deadline is `timeout` s;
    /// it reads once more after it, at least 6 reads in all. nil (logged) otherwise.
    private func settledProbe(_ app: XCUIApplication, timeout: TimeInterval, _ what: String) -> AltProbe? {
        let deadline = Date().addingTimeInterval(timeout)
        var previous: AltProbe?
        var last: AltProbe?
        var count = 0
        var pastDeadline = false
        while true {
            let now = probe(app)
            count += 1
            if let now {
                last = now
                let still = now.page == Self.weekPage && (now.down == "-" || now.down == "0p0f0i")
                if still, let previous, now.isAlike(previous) { return now }
            }
            previous = now
            if pastDeadline, count >= 6 { break }
            if Date() >= deadline { pastDeadline = true }
            Thread.sleep(forTimeInterval: 0.3)
        }
        log("\(what): not settled within \(seconds(timeout)) and \(count) reads; probe \(last?.raw ?? "-")")
        return nil
    }

    /// Polls every 0.2 s until the names of the trace's tokens after `mark` satisfy `until`. The deadline is `timeout` s;
    /// it reads once more after it. nil (logged) otherwise.
    private func waitForTrace(_ app: XCUIApplication, after mark: Int, timeout: TimeInterval, _ what: String,
                              until: ([String]) -> Bool) -> AltProbe? {
        let deadline = Date().addingTimeInterval(timeout)
        var last: AltProbe?
        var count = 0
        while true {
            let now = probe(app)
            count += 1
            if let now {
                last = now
                if until(now.tokens(after: mark).map(\.name)) { return now }
            }
            if Date() >= deadline, count >= 2 { break }
            Thread.sleep(forTimeInterval: 0.2)
        }
        log("\(what): not within \(seconds(timeout)) and \(count) reads; trace after the mark "
            + "\(last?.tokens(after: mark).map { "\($0.name)@\($0.time)" }.joined(separator: " ") ?? "-")")
        return nil
    }

    /// Waits (at most `timeout` seconds) until a query of `element` answers within 1 s (a freshly booted simulator
    /// can be busy for a minute or two). Returns the seconds waited, rounded.
    @discardableResult
    private func waitUntilResponsive(_ element: XCUIElement, timeout: TimeInterval = 60) -> Int {
        let start = Date()
        while Date().timeIntervalSince(start) < timeout {
            let queried = Date()
            _ = element.frame
            if Date().timeIntervalSince(queried) < 1 { break }
            Thread.sleep(forTimeInterval: 1)
        }
        return Int(Date().timeIntervalSince(start).rounded())
    }

    private func keepScreenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func seconds(_ value: TimeInterval) -> String {
        String(format: "%.2f s", value)
    }

    private func signed(_ value: Int) -> String {
        value >= 0 ? "+\(value)" : "\(value)"
    }

    private func log(_ line: String) {
        print("alt-a UI: \(line)")
        NSLog("alt-a UI: %@", line)
    }
}

// MARK: - What the canvas reads out

/// One token of the probe's trace: its name and its time (ms since the canvas attached).
private struct AltToken {
    let name: String
    let time: Int
}

/// The canvas's probe (`InkCanvasView.Coordinator.probeValue()`): `key=value` pairs joined by `;`, the trace last.
private struct AltProbe {
    let raw: String
    /// The canvas on screen.
    let frame: CGRect
    let values: [String: String]
    let trace: [AltToken]

    init(raw: String, frame: CGRect) {
        self.raw = raw
        self.frame = frame
        var values: [String: String] = [:]
        for part in raw.split(separator: ";") {
            guard let equals = part.firstIndex(of: "=") else { continue }
            values[String(part[..<equals])] = String(part[part.index(after: equals)...])
        }
        self.values = values
        trace = (values["trace"] ?? "").split(separator: " ").compactMap { item in
            guard let at = item.lastIndex(of: "@"), let time = Int(item[item.index(after: at)...]) else { return nil }
            return AltToken(name: String(item[..<at]), time: time)
        }
    }

    /// A number of the probe (0 when it is missing or not a number).
    func number(_ key: String) -> CGFloat {
        values[key].flatMap { Double($0) }.map { CGFloat($0) } ?? 0
    }

    var page: String { values["page"] ?? "-" }
    var down: String { values["down"] ?? "-" }
    var zoom: CGFloat { number("zoom") }
    var offset: CGPoint { CGPoint(x: number("ox"), y: number("oy")) }
    var pk: Int { values["pk"].flatMap { Int($0) } ?? -1 }
    var ink: Int { values["ink"].flatMap { Int($0) } ?? -1 }
    var isReady: Bool { zoom > 0 && frame.width > 0 && frame.height > 0 && pk >= 0 && ink >= 0 }
    /// The time of the trace's newest token (-1 when it has none).
    var lastTime: Int { trace.map(\.time).max() ?? -1 }

    func tokens(after mark: Int) -> [AltToken] {
        trace.filter { $0.time > mark }
    }

    /// The same paper and strokes: page, zoom, offset, frame, `pk` and `ink`.
    func isAlike(_ other: AltProbe) -> Bool {
        page == other.page && zoom == other.zoom && offset == other.offset && frame == other.frame
            && pk == other.pk && ink == other.ink
    }

    /// A paper point (lu) on screen (pt).
    func screen(_ paper: CGPoint) -> CGPoint {
        CGPoint(x: frame.minX + paper.x * zoom - offset.x, y: frame.minY + paper.y * zoom - offset.y)
    }
}
