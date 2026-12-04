import XCTest
@testable import TegakiCalendar

// 1.4.5 (docs/R1_4_5_CONTRACT.md §2.1 the screen's wiring, §5.4 SyncWiringTests; 0j-11, 0j-27, 0j-46, 0j-47, 0j-49): the View's
// lines of the new sync parts, which no screen-free test runs (C3-M3), read from the source in code only (comments and strings
// blanked, `WeekMemoSpanTests.codeOnly`), as ColorPanelWiringTests and OnePageRevealTests do. `sync.applicationDidBecomeActive()`
// is in `appear()` too, so the orders are read inside the function bodies, never in the whole file. Tests 152–153 (W1, W2).

@MainActor
final class SyncWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    /// 152 (W1): ☁ calls `syncTapped()`, 「今すぐ同期」 `manualSync(fromTap: false)`; in `scenePhaseChanged()` the leaving send
    /// comes after `paths.sceneLeft(` in the `.background, .inactive` branch and `cameBack()` before
    /// `sync.applicationDidBecomeActive()` in the `.active` branch; `appear()` marks a launch already `.active`; the sender is
    /// one `@State` made in `init` with `engineLive: SyncEngine.usesCloudKit` and the same `ScreenPaths` as `_paths` (a `let`
    /// would be a new sender, without its mark and its time, every time SwiftUI makes the struct again); the one
    /// `.onChange(of: scenePhase) { scenePhaseChanged() }` stays (the frozen ColorPanelWiringTests reads it too).
    /// `syncTapped()`'s switch is read branch by branch (the D1 review): each of the four cases has exactly its own lines,
    /// so `.showStatus` (the server's wait) shows only the waiting toast and never starts `manualSync(fromTap: true)`,
    /// which only `.syncNow` starts (ManualSyncTests C8 runs the same four branches over the fake DB).
    func testScreenWiresTheNewSyncParts() throws {
        let code = try Self.flatCode("Sources/TegakiCalendar/Views/CalendarRootScreen.swift")

        // ☁, its header and 「今すぐ同期」.
        XCTAssertEqual(Self.count("onSyncTap: { syncTapped() },", in: code), 1, "☁ syncs (0j-11)")
        XCTAssertEqual(Self.count("onSyncTap:", in: code), 1)
        XCTAssertEqual(Self.count("sync: ForegroundPacer.shared.header(for: sync.snapshot),", in: code), 1, "the header smoothed (0j-12)")
        XCTAssertEqual(Self.count("onSyncNow: { await manualSync(fromTap: false) },", in: code), 1, "「今すぐ同期」's one way")
        XCTAssertEqual(Self.count("onSyncNow:", in: code), 1)

        // scenePhaseChanged(): the save, then the send; the time back before the foreground's round trip.
        let phase = try Self.body(of: "private func scenePhaseChanged() {", in: code)
        let away = try XCTUnwrap(phase.range(of: "case .background, .inactive:"), phase)
        let active = try XCTUnwrap(phase.range(of: "case .active:"), phase)
        let save = try XCTUnwrap(phase.range(of: "paths.sceneLeft("), phase)
        let leave = try XCTUnwrap(phase.range(of: "leaveSender.sceneLeft(background: scenePhase == .background)"), phase)
        XCTAssertLessThan(away.upperBound, save.lowerBound)
        XCTAssertLessThan(save.upperBound, leave.lowerBound, "the pages saved (and the engine told) before the send")
        XCTAssertLessThan(leave.upperBound, active.lowerBound, "the send in the .background, .inactive branch")
        let back = try XCTUnwrap(phase.range(of: "leaveSender.cameBack()"), phase)
        let round = try XCTUnwrap(phase.range(of: "sync.applicationDidBecomeActive()"), phase)
        XCTAssertLessThan(active.upperBound, back.lowerBound)
        XCTAssertLessThan(back.upperBound, round.lowerBound, "the time back and the mark before the foreground's round trip")
        XCTAssertEqual(Self.count("leaveSender.sceneLeft(", in: phase), 1)
        XCTAssertEqual(Self.count("leaveSender.cameBack()", in: phase), 1)

        // appear(): a launch already `.active`.
        let appear = try Self.body(of: "private func appear() {", in: code)
        XCTAssertEqual(Self.count("if scenePhase == .active { leaveSender.cameBack() }", in: appear), 1, appear.prefix(300).description)

        // The one sender (0j-49), made in init (0j-46).
        XCTAssertEqual(Self.count("@State private var leaveSender: LeaveSender", in: code), 1)
        XCTAssertEqual(Self.count("var leaveSender", in: code), 1, "no other var")
        XCTAssertEqual(Self.count("let leaveSender", in: code), 0, "no let: a new sender on every new struct")
        XCTAssertEqual(Self.count("leaveSender.", in: code), 3, "sceneLeft once, cameBack twice, nothing else")
        XCTAssertEqual(Self.count("let screenPaths = ScreenPaths(sync: SyncEngine.shared, onePage: shownPage)", in: code), 1)
        XCTAssertEqual(Self.count("_paths = StateObject(wrappedValue: screenPaths)", in: code), 1)
        XCTAssertEqual(Self.count("_leaveSender = State(initialValue: LeaveSender(sync: SyncEngine.shared, engineLive: SyncEngine.usesCloudKit, "
                                  + "saveFirst: { _ = screenPaths.saveCurrent() }, time: .live))", in: code), 1)

        // The two new functions.
        let tapped = try Self.body(of: "private func syncTapped() {", in: code)
        XCTAssertTrue(tapped.contains("ManualSync.tapAction(status: sync.snapshot.status, running: ManualSync.isRunning, "
                                      + "pacerRound: ForegroundPacer.shared.roundRunning, serverWaiting: ServerWait.notBefore() != nil)"), tapped)
        XCTAssertTrue(tapped.contains("case .openSettings: showSettings = true"), tapped)
        XCTAssertTrue(tapped.contains("case .ignore: break"), tapped)
        XCTAssertTrue(tapped.contains("let waiting = ManualSync.waitingToast() showToast(waiting.text, isError: waiting.isError)"), tapped)
        XCTAssertTrue(tapped.contains("case .syncNow: Task { await manualSync(fromTap: true) }"), tapped)
        let branches = try Self.switchBranches(after: "serverWaiting: ServerWait.notBefore() != nil) {", in: tapped)
        XCTAssertEqual(branches, ["openSettings": "showSettings = true", "ignore": "break",
                                  "showStatus": "let waiting = ManualSync.waitingToast() showToast(waiting.text, isError: waiting.isError)",
                                  "syncNow": "Task { await manualSync(fromTap: true) }"], tapped)
        XCTAssertFalse(branches["showStatus", default: "manualSync"].contains("manualSync"),
                       "the server's wait starts no round trip (0j-28)")
        XCTAssertFalse(branches["showStatus", default: "Task"].contains("Task"))
        XCTAssertEqual(Self.count("manualSync(", in: tapped), 1, "only .syncNow starts the manual sync")
        XCTAssertEqual(Self.count("manualSync(fromTap: true)", in: code), 1, "☁'s one way, from syncTapped() only")
        let manual = try Self.body(of: "private func manualSync(fromTap: Bool) async {", in: code)
        XCTAssertTrue(manual.contains("ManualSync.run(save: saveNow, events: model.refreshFromSources, sync: sync, "
                                      + "engineLive: SyncEngine.usesCloudKit, limit: ManualSync.limit,"), manual)
        XCTAssertTrue(manual.contains("guard fromTap, let shown = ManualSync.toast(after: outcome) else { return }"),
                      "the toast for ☁ only: \(manual)")
        XCTAssertFalse(manual.contains("ServerWait"), "「今すぐ同期」's way never reads the server's wait (0j-47)")

        // The frozen text (ColorPanelWiringTests): one watch of the scene phase, no palette words in its function.
        XCTAssertEqual(Self.count(".onChange(of: scenePhase) { scenePhaseChanged() }", in: code), 1)
        XCTAssertFalse(phase.contains("colorPanelSlot"))
        XCTAssertFalse(phase.contains("closeColorPanel"))
    }

    /// 153 (W2): 設定's 「今すぐ同期」 waits for the owner's async `onSyncNow` (the spinner until it ends, one second at least,
    /// §3.5), and the 「記録」 sheet shows the sync's time log after the canvas's (§3.6), with no new row in the 同期 section.
    func testSettingsWiresSyncNowAndTheLog() throws {
        let path = "Sources/TegakiCalendar/Views/SettingsScreen.swift"
        let code = try Self.flatCode(path)
        XCTAssertEqual(Self.count("var onSyncNow: () async -> Void", in: code), 1)
        let syncNow = try Self.body(of: "private func syncNow() {", in: code)
        XCTAssertTrue(syncNow.hasPrefix("guard !syncingNow else { return } syncingNow = true let started = Date() "
                                        + "Task { @MainActor in await onSyncNow() let left = 1 - Date().timeIntervalSince(started)"), syncNow)
        XCTAssertTrue(syncNow.hasSuffix(" syncingNow = false } }"), syncNow)
        XCTAssertEqual(Self.count("onSyncNow()", in: code), 1, "called from syncNow() only")
        let raw = try String(contentsOf: Self.repository.appendingPathComponent(path), encoding: .utf8)
        XCTAssertEqual(Self.count("InkTraceSheet(text: InkTrace.text + \"\\n--- sync ---\\n\" + SyncTimeLog.text, onDone: { showTrace = false })",
                                  in: raw), 1)
        let section = try Self.body(of: "private var syncSection: some View {", in: code)
        XCTAssertEqual(Self.count("Button(", in: section), 2, "「今すぐ同期」 and the account's answer, as in 1.4.4")
        XCTAssertEqual(Self.count("HStack {", in: section), 2, "the status row and the last sync, as in 1.4.4")
    }

    // MARK: - The sources

    /// The file in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The body of the declaration of `code` whose head (to its "{") is `head` (the shape of OnePageRevealTests' helper,
    /// which is private there).
    private static func body(of head: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: head), "\(head) is in the file")
        var depth = 1
        var end = start.upperBound
        while end < code.endIndex, depth > 0 {
            if code[end] == "{" { depth += 1 } else if code[end] == "}" { depth -= 1 }
            end = code.index(after: end)
        }
        return code[start.upperBound..<end].split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The branches of the switch whose head ends with `head` (to its "{") in the flat `code`: each `case .<name>:` with its
    /// lines (one space between words), keyed by `<name>`. Fails when anything stands before the first case or a case
    /// comes twice (a `default:` would be inside the last branch's lines and so not equal to them).
    private static func switchBranches(after head: String, in code: String) throws -> [String: String] {
        let whole = try body(of: head, in: code)
        XCTAssertTrue(whole.hasSuffix("}"), whole)
        let inner = String(whole.dropLast())
        let parts = inner.components(separatedBy: "case .")
        XCTAssertEqual(parts.first?.trimmingCharacters(in: .whitespaces), "", "nothing before the first case: \(whole)")
        var branches: [String: String] = [:]
        for part in parts.dropFirst() {
            let name = String(part.prefix { $0 != ":" })
            XCTAssertNil(branches[name], "case .\(name) once")
            branches[name] = String(part.dropFirst(name.count + 1)).trimmingCharacters(in: .whitespaces)
        }
        return branches
    }

    /// How often `needle` occurs in `text`.
    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
