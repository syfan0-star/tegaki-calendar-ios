@_spi(SpanLedger) import InkModel
import Layout
import XCTest
@testable import TegakiCalendar

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.1, §3.2, §5.4 ScreenLeaveOrderTests): the screen's order on leaving — the pages saved
/// (`paths.sceneLeft`), then `LeaveSender`'s send — over a live `SyncEngine` and both paths of `ScreenPaths`, as the frozen
/// ScreenPathsSpanTests builds them (`SessionTestBed`, `JoinedLedgerStandIn`, the one page's binding; that file is not
/// touched). `saveFirst` is the screen's `paths.saveCurrent()`. Tests 90–94 (O1–O5). No real sleep: the engine's debounce
/// and the sessions' save timers stay asleep, so a send seen here is the leaving send's.
///
/// The pages: iPad 11 portrait (R = 2), five Monday weeks around 11/16: 11/02 … 11/30.
@MainActor
final class ScreenLeaveOrderTests: XCTestCase {
    private var bed: SessionTestBed!
    private var faults: [String] = []
    private var savedOnFault: ((String) -> Void)!
    private var savedDefaults: UserDefaults!
    private var scratch: UserDefaults!
    private var suiteName = ""
    private var setting = true
    private var paths: ScreenPaths!
    private var time: BackgroundTimeStandIn!

    private let w1116 = "w-2026-11-16"
    private let w1123 = "w-2026-11-23"
    private let nov16 = DayKey(year: 2026, month: 11, day: 16)
    private let ipad = ScreenPaths.Device(deviceClass: .iPad11, orientation: .portrait)

    override func setUp() async throws {
        bed = try SessionTestBed("ScreenLeaveOrderTests")
        faults = []
        savedOnFault = SpanSession.onFault
        SpanSession.onFault = { [weak self] in self?.faults.append($0) }
        suiteName = "ScreenLeaveOrderTests-\(UUID().uuidString)"
        scratch = UserDefaults(suiteName: suiteName)
        savedDefaults = AppSettings.defaults
        AppSettings.defaults = scratch
        setting = true
        time = BackgroundTimeStandIn()
        paths = makePaths()
    }

    override func tearDown() async throws {
        AppSettings.defaults = savedDefaults
        scratch?.removePersistentDomain(forName: suiteName)
        SpanSession.onFault = savedOnFault
        paths = nil
        bed?.tearDown()
        bed = nil
    }

    /// The screen's `ScreenPaths` over the bed's engine (ScreenPathsSpanTests' `makePaths`).
    private func makePaths() -> ScreenPaths {
        let sleeper = bed.sessionSleeper
        let made = ScreenPaths(sync: bed.engine,
                               onePage: OnePageSession(sync: bed.engine, sleep: { await sleeper.sleep($0) },
                                                       clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) }),
                               screenshot: false,
                               shot: nil,
                               settingOn: { [weak self] in self?.setting ?? true },
                               defaults: scratch,
                               sleep: { await sleeper.sleep($0) },
                               clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
        bed.engine.onRemoteUpdate = { [weak made] page in
            guard let made else { return }
            _ = made.remoteUpdated(page, shownPageId: made.onePage.page.pageId)
        }
        bed.engine.onRemoteDelete = { [weak made] id in
            guard let made else { return }
            _ = made.remoteDeleted(id, shownPageId: made.onePage.page.pageId)
        }
        return made
    }

    /// The screen's sender: `saveFirst` is `paths.saveCurrent()` (0j-49's closure), then `extra` (O3, O5).
    private func makeSender(extra: @escaping @MainActor () -> Void = {}) -> LeaveSender {
        LeaveSender(sync: bed.engine, engineLive: true,
                    saveFirst: { [weak self] in
                        extra()
                        _ = self?.paths.saveCurrent()
                    },
                    time: time.time, serverWait: { nil },
                    clock: { [weak bed] in bed?.now ?? Date(timeIntervalSince1970: 0) })
    }

    private func opening() -> ScreenPaths.Opening {
        ScreenPaths.Opening(kind: .week, focus: nov16, weekStart: .monday, device: ipad, paperArea: nil,
                            context: SpanSession.PaperContext(now: bed.now, calendar: SessionTestBed.tokyo))
    }

    private func openWindow(file: StaticString = #filePath, line: UInt = #line) async throws -> SpanSession {
        XCTAssertEqual(paths.open(opening()), .joined, file: file, line: line)
        let session = try XCTUnwrap(paths.span, file: file, line: line)
        await session.prefetch()
        await bed.engine.waitUntilIdle() // the window's own fetch (`pagesOpened`) done before the test's mark
        return session
    }

    /// The one page at 11/16 (the setting off), its file holding `ids`, saved and sent.
    private func showOnePage(_ ids: [String], file: StaticString = #filePath, line: UInt = #line) async throws {
        await bed.startSynced(file: file, line: line)
        try bed.engine.save(bed.page(w1116, ids))
        await bed.flushDebounce()
        setting = false
        XCTAssertEqual(paths.open(opening()), .onePage, file: file, line: line)
        XCTAssertEqual(Set(paths.onePage.page.liveStrokeIds), Set(ids), file: file, line: line)
        await bed.engine.waitUntilIdle()
    }

    /// A stroke written through the one-page canvas's binding (not saved: the session's 1.5 s timer is asleep).
    private func writeOnePage(_ extra: String, x: CGFloat = 600) {
        var page = paths.onePage.page
        page.add(bed.stroke(extra, x: x))
        let base = "\(w1116)|monday"
        paths.pageBinding(base: base, currentBase: { base }, ownInk: {}).set(page)
    }

    private func stored(_ name: String) throws -> Set<String> {
        Set(try InkPageRecord.page(from: XCTUnwrap(bed.db.records[name], "record \(name)")).liveStrokeIds)
    }

    /// 90 (O1): a stroke of the window still in the inbox: `paths.sceneLeft(background: true)` saves it, the leaving send
    /// sends it without the engine's debounce.
    func testWindowInkInTheInboxIsSentOnLeaving() async throws {
        await bed.startSynced()
        let session = try await openWindow()
        let ledger = JoinedLedgerStandIn(session)
        let drawn = try XCTUnwrap(ledger.draw(on: w1123))
        ledger.put() // still in the inbox
        let leave = makeSender()
        leave.cameBack()
        paths.sceneLeft(background: true)
        let mark = bed.db.calls.count
        let task = leave.sceneLeft(background: true)
        XCTAssertNotNil(task)
        await task?.value
        await bed.engine.waitUntilIdle()
        XCTAssertTrue(bed.db.calls[mark...].contains(.save))
        XCTAssertEqual(bed.engineSleeper.waiting, 1, "the debounce never woke")
        XCTAssertTrue(try stored(w1123).contains(try XCTUnwrap(SpanName.split(drawn.id)?.local)))
        XCTAssertEqual(bed.engine.state.dirty, [])
        XCTAssertEqual(faults, [])
    }

    /// 91 (O2): the same on the one-page path: a stroke the binding holds goes out with the leaving send.
    func testOnePageInkIsSentOnLeaving() async throws {
        try await showOnePage(["a"])
        writeOnePage("b")
        let leave = makeSender()
        leave.cameBack()
        paths.sceneLeft(background: true)
        let mark = bed.db.calls.count
        await leave.sceneLeft(background: true)?.value
        await bed.engine.waitUntilIdle()
        XCTAssertTrue(bed.db.calls[mark...].contains(.save))
        XCTAssertEqual(try stored(w1116), ["a", "b"])
        XCTAssertEqual(bed.engine.state.dirty, [])
    }

    /// 92 (O3): the send's `saveFirst` runs before its first request.
    func testSaveFirstRunsBeforeTheFirstRequest() async throws {
        await bed.startSynced()
        let session = try await openWindow()
        let ledger = JoinedLedgerStandIn(session)
        ledger.draw(on: w1116)
        ledger.put()
        var order: [String] = []
        var callsAtSave: [Int] = []
        let leave = makeSender(extra: { [weak self] in
            order.append("save")
            callsAtSave.append(self?.bed.db.calls.count ?? -1)
        })
        leave.cameBack()
        paths.sceneLeft(background: false) // the inbox saved: something to send already
        XCTAssertEqual(bed.engine.snapshot.dirtyCount, 1)
        let mark = bed.db.calls.count
        await leave.sceneLeft(background: false)?.value
        await bed.engine.waitUntilIdle()
        XCTAssertEqual(order, ["save"])
        XCTAssertEqual(callsAtSave, [mark], "no request before saveFirst")
        XCTAssertEqual(Array(bed.db.calls[mark...]), [.fetchChanges, .save])
    }

    /// 93 (O4, §3.2): a fetch while writing — ink on the screen not saved yet, the engine `.synced` — keeps that ink; it is
    /// sent after its save, and the record holds both devices' strokes.
    func testFetchWhileWritingKeepsTheUnsavedInk() async throws {
        try await showOnePage(["a"])
        writeOnePage("b")
        XCTAssertEqual(bed.status, .synced)
        bed.db.simulateRemoteSave(try bed.record(bed.page(w1116, ["a", "c"])))
        await bed.engine.syncNow() // the pacer's way in
        await bed.engine.waitUntilIdle()
        XCTAssertEqual(Set(paths.onePage.page.liveStrokeIds), ["a", "b", "c"])
        await bed.flushSessionTimers() // the screen's save
        await bed.flushDebounce()
        XCTAssertEqual(try stored(w1116), ["a", "b", "c"])
        XCTAssertEqual(bed.engine.state.dirty, [])
    }

    /// 94 (O5): a stroke that was not dirty at the screen's save (its write-back came on the next turn; here `saveFirst`
    /// writes it) is saved by `saveFirst` before gate B and sent.
    func testLateWriteBackIsSavedBeforeGateB() async throws {
        try await showOnePage(["a"])
        let leave = makeSender(extra: { [weak self] in self?.writeOnePage("late") })
        leave.cameBack()
        paths.sceneLeft(background: true)
        XCTAssertEqual(bed.engine.snapshot.dirtyCount, 0)
        let mark = bed.db.calls.count
        await leave.sceneLeft(background: true)?.value
        await bed.engine.waitUntilIdle()
        XCTAssertTrue(bed.db.calls[mark...].contains(.save))
        XCTAssertEqual(try stored(w1116), ["a", "late"])
        XCTAssertEqual(bed.engine.state.dirty, [])
    }
}
