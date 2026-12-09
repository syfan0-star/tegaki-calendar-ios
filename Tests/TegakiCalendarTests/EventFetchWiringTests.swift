import XCTest
@testable import TegakiCalendar

// 1.5.1 (docs/R1_5_1_CONTRACT.md §5.4 the U rows, §3.1–§3.3, §3.6; 0k-5, 0k-6, 0k-9): the View's and the AppDelegate's lines of
// the calendars' asks, which no screen-free test runs, read from the source in code only (comments and strings blanked,
// `WeekMemoSpanTests.codeOnly`; every run of white space one space), as SyncWiringTests (frozen, W1 and W2) reads 1.4.5's.
// What the pacer does with them is EventFetchPacerTests' (Y); here only that the screen hands it every way in, unchanged
// around it.

@MainActor
final class EventFetchWiringTests: XCTestCase {
    private static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    private static let screen = "Sources/TegakiCalendar/Views/CalendarRootScreen.swift"
    private static let settings = "Sources/TegakiCalendar/Views/SettingsScreen.swift"
    private static let appDelegate = "Sources/TegakiCalendar/Support/AppDelegate.swift"

    /// The files 1.5.1 adds to the app (§2): none of them writes to EventKit.
    private static let newFiles = [
        "Sources/TegakiCalendar/Calendar/EventFetchPacer.swift",
        "Sources/TegakiCalendar/Calendar/EventFetchLog.swift",
        "Sources/TegakiCalendar/Calendar/EventSourceCensus.swift",
        "Sources/TegakiCalendar/Calendar/EventSheetCheck.swift",
        "Sources/TegakiCalendar/Views/TermsNotice.swift",
    ]

    /// §3.1 (0k-5): ☁'s `syncTapped()` asks first (`askEventsForTap()`, its first line) and then runs 1.4.5's switch, word for
    /// word (W1 reads its four branches too). `askEventsForTap()` reads the same `ManualSync.tapAction` and hands it to the
    /// pacer's `tapped` with `model.refreshFromSources`, and nothing else: no `manualSync(` (so `.syncNow` stays the one round
    /// trip, which asks through `ManualSync.run`'s `events()`) and no switch. It is written below `syncTapped` and
    /// `manualSync`, so W1's reads of the first match find theirs.
    func testTapAsksBeforeTheUnchangedSwitch() throws {
        let code = try Self.flatCode(Self.screen)
        let action = "ManualSync.tapAction(status: sync.snapshot.status, running: ManualSync.isRunning, "
            + "pacerRound: ForegroundPacer.shared.roundRunning, serverWaiting: ServerWait.notBefore() != nil)"
        let tapped = try Self.body(of: "private func syncTapped() {", in: code)
        XCTAssertEqual(tapped, "askEventsForTap() switch " + action + " { case .openSettings: showSettings = true case .ignore: break "
                       + "case .showStatus: let waiting = ManualSync.waitingToast() showToast(waiting.text, isError: waiting.isError) "
                       + "case .syncNow: Task { await manualSync(fromTap: true) } } }")

        let ask = try Self.body(of: "private func askEventsForTap() {", in: code)
        XCTAssertEqual(ask, "let action = " + action + " EventFetchPacer.shared.tapped(action, status: sync.snapshot.status, "
                       + "running: ManualSync.isRunning, ask: model.refreshFromSources) }")
        XCTAssertFalse(ask.contains("manualSync("), ask)
        XCTAssertFalse(ask.contains("switch"), ask)
        XCTAssertFalse(ask.contains(action + " {"), "the line ends at its parenthesis: \(ask)")
        XCTAssertEqual(Self.count("askEventsForTap()", in: code), 2, "declared once, called once (syncTapped's first line)")
        XCTAssertEqual(Self.count("EventFetchPacer.shared.tapped(", in: code), 1)

        let tapHead = try XCTUnwrap(code.range(of: "private func syncTapped() {"))
        let manualHead = try XCTUnwrap(code.range(of: "private func manualSync(fromTap: Bool) async {"))
        let askHead = try XCTUnwrap(code.range(of: "private func askEventsForTap() {"))
        XCTAssertLessThan(tapHead.upperBound, manualHead.lowerBound)
        XCTAssertLessThan(manualHead.upperBound, askHead.lowerBound, "below syncTapped and manualSync")
        XCTAssertEqual(Self.count(action, in: code), 2, "the switch's and the ask's, nowhere else")
    }

    /// §3.2 (0k-6, MQ12): 設定's 「今すぐ同期」 is greyed only while its own round runs (`.disabled(syncingNow)`), never by the
    /// ink's state (`canSyncNow` stays, read by nothing). The screen's `manualSync` starts with the pacer's `manual` (the
    /// events only, and no round trip, where the ink cannot sync), before 1.4.5's `ManualSync.run`.
    func testSettingsNowIsNeverGreyedForTheInkState() throws {
        let settings = try Self.flatCode(Self.settings)
        let section = try Self.body(of: "private var syncSection: some View {", in: settings)
        XCTAssertTrue(section.contains("Button(action: syncNow) { if syncingNow { ProgressView() } else { Text(L.text( )) } } "
                                       + ".disabled(syncingNow) if status == .accountMismatch {"), section)
        XCTAssertEqual(Self.count(".disabled(", in: section), 1)
        XCTAssertFalse(section.contains("canSyncNow"), section)
        XCTAssertEqual(Self.count("canSyncNow(", in: settings), 1, "kept (declared), greying nothing")
        XCTAssertEqual(Self.count("static func canSyncNow(_ status: SyncStatus) -> Bool {", in: settings), 1)

        let code = try Self.flatCode(Self.screen)
        let manual = try Self.body(of: "private func manualSync(fromTap: Bool) async {", in: code)
        XCTAssertTrue(manual.hasPrefix("guard EventFetchPacer.shared.manual(fromTap: fromTap, status: sync.snapshot.status, "
                                       + "askOnly: model.refreshFromSources) else { return } let outcome = await ManualSync.run("),
                      manual)
        XCTAssertEqual(Self.count("EventFetchPacer.shared.manual(", in: code), 1)
        XCTAssertEqual(Self.count("onSyncNow: { await manualSync(fromTap: false) },", in: code), 1, "「今すぐ同期」's one way")
    }

    /// §3.3: the AppDelegate starts the pacer and its log once, after the time log is enabled, and only when
    /// `EventFetchPacer.isLive` (never in screenshot mode or under XCTest; what `isLive` reads is EventFetchPacerTests').
    /// Nothing else in the app starts them.
    func testAppDelegateStartsBothOnlyWhenLive() throws {
        let code = try Self.flatCode(Self.appDelegate)
        let start = "if EventFetchPacer.isLive { EventFetchPacer.shared.start(); EventFetchLog.shared.start() }"
        XCTAssertEqual(Self.count(start, in: code), 1, code)
        let enable = try XCTUnwrap(code.range(of: "SyncTimeLog.enable(InkTrace.isAvailable)"))
        let started = try XCTUnwrap(code.range(of: start))
        XCTAssertLessThan(enable.upperBound, started.lowerBound, "the log's switch is read after it is set")
        for call in ["EventFetchPacer.shared.start(", "EventFetchLog.shared.start("] {
            XCTAssertEqual(try Self.countInApp(call), 1, "\(call) is the AppDelegate's alone")
        }
        XCTAssertFalse(EventFetchPacer.isLive, "an XCTest host is never live")
    }

    /// §3.3: `appear()` hands the model to the pacer (the launch's ask waits for it) and to the log, once each, right after
    /// the events' sources; the return's reload in `scenePhaseChanged()` is tagged `active` just before it.
    func testScreenAttachesTheModelOnceInAppear() throws {
        let code = try Self.flatCode(Self.screen)
        let appear = try Self.body(of: "private func appear() {", in: code)
        XCTAssertTrue(appear.contains("paths.yearEventSource = { events.events(from: $0, to: $1, allDayOnly: true) } "
                                      + "EventFetchPacer.shared.attach(model) EventFetchLog.shared.attach(model) "), appear)
        for call in ["EventFetchPacer.shared.attach(", "EventFetchLog.shared.attach("] {
            XCTAssertEqual(Self.count(call, in: appear), 1, call)
            XCTAssertEqual(try Self.countInApp(call), 1, "\(call) is appear()'s alone")
        }
        let phase = try Self.body(of: "private func scenePhaseChanged() {", in: code)
        XCTAssertTrue(phase.contains("if appeared { EventFetchLog.shared.expectLoad(.active) model.reload() relayout()"), phase)
        XCTAssertEqual(Self.count("expectLoad(.active)", in: code), 1)
        XCTAssertFalse(phase.contains("EventFetchPacer"), "the return's ask is the pacer's own (didBecomeActive), not the phase's")
    }

    /// §3.3, §3.6: the sheet's three writes go through `EventWrites.sheet` (the kind read first, the line and the pacer's
    /// `write` only after a write that returned), each with its own operation and ids; no other model write is in the screen.
    /// The create sheet's marks: `EC` after `openCreate`'s `editor =`, `ECx` from 「キャンセル」 (with its mode) and from the
    /// sheet's `onDismiss` (nil).
    func testSheetWritesGoThroughEventWrites() throws {
        let code = try Self.flatCode(Self.screen)
        let submit = try Self.body(of: "private func handleSubmit(_ request: EventEditorRequest, _ result: EventEditorResult) async throws {",
                                   in: code)
        for wrapped in [
            "try EventWrites.sheet(.create, calendarId: draft.calendarId, eventId: nil, model: model) { try model.create(draft) }",
            "try EventWrites.sheet(.edit, calendarId: draft.calendarId, eventId: eventId, model: model) { "
                + "try model.update(eventId: eventId, with: draft, span: span ?? .thisEvent) }",
            "try EventWrites.sheet(.delete, calendarId: nil, eventId: eventId, model: model) { "
                + "try model.delete(eventId: eventId, span: span ?? .thisEvent) }",
        ] {
            XCTAssertTrue(submit.contains(wrapped), wrapped)
        }
        XCTAssertEqual(Self.count("EventWrites.sheet(", in: code), 3)
        let writes = ["model.create(": 1, "model.update(": 1, "model.delete(": 1, "model.move(": 0, "model.duplicate(": 0]
        for (write, times) in writes {
            XCTAssertEqual(Self.count(write, in: code), times, "\(write): inside EventWrites.sheet only (the finger's go through the watch)")
        }

        let create = try Self.body(of: "private func openCreate(range: EventRange?, snapshot: UIImage?, inkIds: [String], "
                                   + "ownerPageId: String? = nil, spanSessionId: String? = nil) {", in: code)
        XCTAssertTrue(create.hasSuffix("spanSessionId: spanSessionId ) EventFetchLog.sheetOpened(.create) }"), create)
        XCTAssertEqual(Self.count("EventFetchLog.sheetOpened(", in: code), 1)
        XCTAssertEqual(Self.count("onCancel: { EventFetchLog.sheetClosed(request.mode); editor = nil },", in: code), 1)
        XCTAssertEqual(Self.count(".sheet(item: $editor, onDismiss: { EventFetchLog.sheetClosed(nil) }) { request in editorSheet(request) }",
                                  in: code), 1)
        XCTAssertEqual(Self.count(".sheet(item:", in: code), 1)
        XCTAssertEqual(Self.count("EventFetchLog.sheetClosed(", in: code), 2)
    }

    /// §3.3: the finger's writes go through `EventWriteWatch` (the controller's model is the watch over the screen's model,
    /// set once), and every finger toast is handed to the log (`fingerToast`) before it shows.
    func testFingerWritesGoThroughTheWatch() throws {
        let code = try Self.flatCode(Self.screen)
        let appear = try Self.body(of: "private func eventAppear() {", in: code)
        XCTAssertTrue(appear.hasPrefix("eventDrag.model = EventWriteWatch(model) eventDrag.readOnly = readOnly"), appear)
        XCTAssertEqual(Self.count("eventDrag.model =", in: code), 1)
        XCTAssertEqual(try Self.countInApp("EventWriteWatch("), 1, "the screen's one watch")
        XCTAssertTrue(code.contains("case .toast(let notice, let undo): EventFetchLog.shared.fingerToast(notice) "
                                    + "showEventToast(notice, undo: undo) case .trace(let mark):"))
        XCTAssertEqual(Self.count("fingerToast(", in: code), 1)
    }

    /// §3.3, §3.12 (0k-9, MQ6): the files 1.5.1 adds never write to EventKit (`.save(`, `.remove(`, `commit:`), and the
    /// pacer never reloads (`reload(`): it only asks iOS to fetch, and what comes is read by the model's own 1 s reload.
    func testNewFilesNeverWrite() throws {
        for path in Self.newFiles {
            let code = try Self.flatCode(path)
            for word in [".save(", ".remove(", "commit:"] {
                XCTAssertFalse(code.contains(word), "\(path): \(word)")
            }
        }
        let pacer = try Self.flatCode("Sources/TegakiCalendar/Calendar/EventFetchPacer.swift")
        XCTAssertFalse(pacer.contains("reload("), "the pacer asks, never reloads")
        for word in ["ChangeWatch", "EventRefresh.watch", "EventRefresh.run("] {
            XCTAssertFalse(pacer.contains(word), "nor EventRefresh's reload and watcher: \(word)")
        }
        XCTAssertTrue(pacer.contains("func askSources() { service.store.refreshSourcesIfNecessary() }"), "the one ask")
    }

    /// §3.3 (ColorPanelWiringTests, frozen): the screen keeps its three watches of the scene phase and adds none; the
    /// pacer and the log hear `didBecomeActive` themselves, and no view does.
    func testOneScenePhaseWatchStays() throws {
        let code = try Self.flatCode(Self.screen)
        XCTAssertEqual(Self.count(".onChange(of: scenePhase) { scenePhaseChanged() }", in: code), 1)
        XCTAssertEqual(Self.count(".onChange(of: scenePhase)", in: code), 3, "1.5's three (the phase, the colour panel, the palette's drag)")
        for path in [Self.screen, Self.settings, "Sources/TegakiCalendar/Views/TermsNotice.swift"] {
            let view = try Self.flatCode(path)
            for word in ["didBecomeActiveNotification", "willResignActiveNotification", "scenePhase) {", "becameActive(", "resignedActive("]
                where !(path == Self.screen && word == "scenePhase) {") {
                XCTAssertFalse(view.contains(word), "\(path): \(word)")
            }
        }
        for call in ["EventFetchPacer.shared.becameActive(", "EventFetchPacer.shared.resignedActive("] {
            XCTAssertEqual(try Self.countInApp(call), 0, "\(call): the pacer's own observers only")
        }
    }

    // MARK: - The sources

    /// The file in code only (comments and strings blanked), every run of white space one space.
    private static func flatCode(_ path: String) throws -> String {
        let url = repository.appendingPathComponent(path)
        return String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The body of the first declaration of `code` whose head (to its "{") is `head`, to its closing "}" (included), one
    /// space between words (the shape of SyncWiringTests' helper, which is private there).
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

    /// How often `needle` occurs in the code of every `.swift` of Sources/TegakiCalendar.
    private static func countInApp(_ needle: String) throws -> Int {
        let root = repository.appendingPathComponent("Sources/TegakiCalendar", isDirectory: true)
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil)?.allObjects as? [URL])
        let swift = files.filter { $0.pathExtension == "swift" }
        XCTAssertGreaterThan(swift.count, 50, "the app's sources were found (\(root.path))")
        var total = 0
        for url in swift {
            let code = String(WeekMemoSpanTests.codeOnly(try String(contentsOf: url, encoding: .utf8)))
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
            total += count(needle, in: code)
        }
        return total
    }

    /// How often `needle` occurs in `text`.
    private static func count(_ needle: String, in text: String) -> Int {
        text.components(separatedBy: needle).count - 1
    }
}
