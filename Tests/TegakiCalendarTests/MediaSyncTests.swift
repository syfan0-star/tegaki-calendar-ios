import InkModel
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.6, §3.7, §3.11, §5.4 MediaSyncTests; 0q-10〜0q-14, 0q-25, 0q-26, 0q-72; RI-10, RI-11,
// RI-14, RI-25, RI-29, RI-31, RI-32, RI-33, RI-37): the bodies' sync over `InMemoryMediaCloud`. Sending, the two stages of
// fetching, 「もうある」, the quota and 「今すぐ同期」, the ink's quota, configuration and the foreground, zoneMissing,
// Low Data Mode, the account (its own check and the stream), the account's answers, 「全て消す」 (online, offline, after a
// failed ink erase), another device's erase, the scan (a page that came under 1.6.1, a restore, after an import, a crash
// while sending, the "img" pre-scan, the diff scan), the waits of the retry table, a page that comes before its photo's body
// (the close tries, 「今すぐ同期」, the foreground, a launch, the page again, the words at each stage) and the daily clean-up.
// The clean-up's conditions themselves are MediaRulesTests' (RI-8, RI-9, RI-38 are not read here).

/// The timers of a test, held: each ends when the test's time has passed its end (`MediaRig.pass`).
final class HeldTimers: @unchecked Sendable {
    private struct Held {
        let end: TimeInterval
        let go: CheckedContinuation<Void, Never>
    }
    private let lock = NSLock()
    private var held: [Int: Held] = [:]
    private var cancelled: Set<Int> = []
    private var time: TimeInterval = 0
    private var serial = 0

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    func sleep(_ seconds: TimeInterval) async {
        let id = locked { () -> Int in
            serial += 1
            return serial
        }
        await withTaskCancellationHandler {
            await withCheckedContinuation { go in
                let waits = locked { () -> Bool in
                    guard cancelled.remove(id) == nil else { return false }
                    held[id] = Held(end: time + max(seconds, 0), go: go)
                    return true
                }
                if !waits { go.resume() }
            }
        } onCancel: {
            let go = locked { () -> CheckedContinuation<Void, Never>? in
                if let timer = held.removeValue(forKey: id) { return timer.go }
                cancelled.insert(id)
                return nil
            }
            go?.resume()
        }
    }

    /// The seconds left of every timer that runs, the shortest first.
    var left: [TimeInterval] {
        locked { held.values.map { $0.end - time }.sorted() }
    }

    func advance(_ seconds: TimeInterval) {
        let over = locked { () -> [Held] in
            time += seconds
            let ids = held.filter { $0.value.end <= time }.keys
            return ids.compactMap { held.removeValue(forKey: $0) }
        }
        for timer in over { timer.go.resume() }
    }
}

@MainActor
final class MediaRig {
    let folders: MediaFolders
    let cloud: InMemoryMediaCloud
    let timers = HeldTimers()
    let store: MediaStore
    var status: SyncStatus = .synced
    var imported = true
    var account: String? = "_user-a"
    var now: Int64 = 1_900_000_000_000
    var network: NetworkState? = NetworkState(reachable: true, expensive: false, constrained: false)
    private(set) var sync: MediaSync!

    static let day: Int64 = 24 * 60 * 60 * 1000

    /// `folders` and `cloud`: another launch of the app over the same files and the same iCloud.
    init(folders: MediaFolders? = nil, cloud: InMemoryMediaCloud? = nil) {
        self.folders = folders ?? MediaFixtures.folders()
        self.cloud = cloud ?? InMemoryMediaCloud()
        store = MediaStore(folders: self.folders)
    }

    /// `holdsTimers`: the waits end only as `pass` lets the time go by (else each ends at once, with the clock where it is).
    @discardableResult
    func start(pages: (any MediaPageSource)? = nil, holdsTimers: Bool = false) -> MediaSync {
        let ink = MediaInkState(status: { self.status }, allPagesImported: { self.imported }, account: { self.account })
        let timers = self.timers
        sync = MediaSync(cloud: cloud, store: store, ink: ink, network: { self.network }, pages: pages,
                         clock: { self.now }, sleeper: { if holdsTimers { await timers.sleep($0) } })
        return sync
    }

    /// `seconds` go by on the clock and for the held timers, one timer after another; what each starts is done before the next.
    func pass(_ seconds: TimeInterval) async {
        await settle()
        var rest = seconds
        while rest > 0 {
            let step = min(rest, max(timers.left.first ?? rest, 0.001))
            now += Int64((step * 1000).rounded())
            timers.advance(step)
            rest -= step
            await settle()
        }
    }

    /// What was started by now is done, and every timer that runs is held in `timers` (a timer's task starts on another
    /// thread, whenever that comes to it).
    func settle(seconds: TimeInterval = 10) async {
        let end = Date().addingTimeInterval(seconds)
        repeat {
            await Task.yield()
            await sync.waitUntilIdle()
            if !sync.running, sync.wakeTasks.count == timers.left.count { return }
            try? await Task.sleep(nanoseconds: 200_000)
        } while Date() < end
        XCTFail("the timers did not settle: \(sync.wakeTasks.keys.sorted()), held \(timers.left)")
    }

    func name(_ sha: String) -> String {
        MediaCloudSchema.recordName(sha: sha)
    }

    func date(_ ms: Int64) -> Date {
        Date(timeIntervalSince1970: TimeInterval(ms) / 1000)
    }

    /// A body on this device, taken in as an import would.
    func local(_ n: Int, use: MediaUse = .photo) throws -> MediaFixtures.Body {
        let body = try MediaFixtures.writeBody(n, in: folders, use: use)
        store.adopt(body.imported)
        return body
    }

    /// A body another device sent (the record with a thumbnail).
    func remote(_ n: Int, created: Int64? = nil) -> (data: Data, sha: String) {
        let body = MediaFixtures.bodyData(n)
        cloud.simulateRemoteSave(name: name(body.sha), body: body.data, thumb: Data("thumb \(n)".utf8), w: 40, h: 30,
                                 created: created.map(date))
        return body
    }

    var saves: Int { cloud.calls.filter { $0 == .save }.count }
}

/// Pages whose read waits until the test lets it go (the scan's read off the main actor, held in the middle).
final class HeldPageSource: MediaPageSource, @unchecked Sendable {
    private let pages: [String: Data]
    private let gate = DispatchSemaphore(value: 0)
    private let lock = NSLock()
    private var reading = false

    init(_ pages: [InkPage]) {
        var out: [String: Data] = [:]
        for page in pages { out[page.pageId] = try? InkPageCodec.encode(page) }
        self.pages = out
    }

    var isReading: Bool {
        lock.lock()
        defer { lock.unlock() }
        return reading
    }

    func release() {
        gate.signal()
    }

    func pageIds() -> [String] {
        pages.keys.sorted()
    }

    func pageJSON(_ pageId: String) -> Data? {
        lock.lock()
        let first = !reading
        reading = true
        lock.unlock()
        // Held once (at most 10 s, so a broken test does not hang).
        if first { _ = gate.wait(timeout: .now() + 10) }
        return pages[pageId]
    }
}

@MainActor
final class MediaSyncTests: XCTestCase {
    private let page = "m1-2026-12"

    // MARK: - Send, fetch, 「もうある」

    func testSendsALocalBodyToTheMediaZone() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        let record = try XCTUnwrap(rig.cloud.records[rig.name(body.sha)])
        XCTAssertEqual(record.kind, "image")
        XCTAssertEqual(record.bytes, Int64(body.data.count))
        XCTAssertEqual(record.w, 40)
        XCTAssertEqual(record.h, 30)
        XCTAssertEqual(record.body, body.data)
        XCTAssertTrue(record.app.hasPrefix("ios/"))
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertTrue(rig.name(body.sha).hasPrefix("media-"))
        // RI-14: the photos' own zone, never the handwriting's.
        XCTAssertEqual(rig.cloud.zoneName, "tegaki-media")
        XCTAssertEqual(MediaCloudSchema.zoneName, "tegaki-media")
    }

    /// A row made before its size was known (the scan found the body) sends the body's real size.
    func testTheRecordCarriesTheBodysSize() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [body.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertEqual(rig.cloud.records[rig.name(body.sha)]?.bytes, Int64(body.data.count))
        XCTAssertEqual(rig.store.row(body.sha)?.bytes, Int64(body.data.count))
    }

    func testZoneMissingMakesTheZoneThenSends() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.cloud.calls.filter { $0 == .save || $0 == .ensureZone }, [.save, .ensureZone, .save])
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
    }

    func testFetchesTheThumbnailFirstAndTheBodyWhenOpened() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let remote = rig.remote(2)
        sync.pageArrived(MediaFixtures.page(page, photos: [remote.sha]))
        await sync.waitUntilIdle()
        XCTAssertTrue(rig.store.hasThumb(remote.sha))
        XCTAssertFalse(rig.store.hasBody(remote.sha))
        XCTAssertEqual(rig.store.phase(remote.sha), .missing)
        XCTAssertEqual(rig.cloud.fetches.map { $0.thumbOnly }, [true], "stage 1: the thumbnail only")
        let fetched = await sync.fetchBody(sha: remote.sha, userAsked: false)
        XCTAssertTrue(fetched)
        XCTAssertTrue(rig.store.hasBody(remote.sha))
        XCTAssertEqual(rig.store.phase(remote.sha), .synced)
        XCTAssertEqual(rig.cloud.fetches.last?.thumbOnly, false, "stage 2: the body")
        XCTAssertEqual(try Data(contentsOf: try XCTUnwrap(rig.store.fileURL(sha: remote.sha))), remote.data)
    }

    /// The pictures the paper shows go before the original PDF (up to 20 MB), whose sha sorts first here: the other device's
    /// paper is whole before the big file is sent. A photo pasted while a PDF is on its way goes before the next PDF.
    func testThePicturesGoBeforeTheOriginalPDFs() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let order = (1...5).sorted { MediaFixtures.bodyData($0).sha < MediaFixtures.bodyData($1).sha }
        let document = try rig.local(order[0], use: .pdf), second = try rig.local(order[1], use: .pdf)
        let photo = try rig.local(order[2]), picture = try rig.local(order[3], use: .pdfPage)
        try await rig.cloud.ensureZone()
        rig.cloud.pause(.save)
        sync.pageEdited(MediaFixtures.page(page, photos: [photo.sha], pdfs: [(img: picture.sha, doc: document.sha), (img: picture.sha, doc: second.sha)]))
        for sent in 0..<4 {
            try await Self.wait { rig.cloud.isPaused }
            if sent == 2 {
                let late = try rig.local(order[4])
                sync.pageEdited(MediaFixtures.page("m1-2027-01", photos: [late.sha]))
            }
            rig.cloud.resume()
            if sent < 3 { rig.cloud.pause(.save) }
        }
        await sync.waitUntilIdle()
        let late = MediaFixtures.bodyData(order[4])
        XCTAssertEqual(rig.cloud.savedNames, [photo.sha, picture.sha, document.sha, late.sha, second.sha].map(rig.name))
        XCTAssertEqual(rig.cloud.records[rig.name(document.sha)]?.kind, "pdf")
        for sha in [photo.sha, picture.sha, document.sha, late.sha, second.sha] { XCTAssertEqual(rig.store.phase(sha), .synced) }
    }

    /// Within the pictures (and within the originals) the order is the sha's, whatever order they were pasted in.
    func testTwoPhotosGoInTheOrderOfTheirSha() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let bodies = try [1, 2].map { try rig.local($0) }.sorted { $0.sha > $1.sha }
        sync.pageEdited(MediaFixtures.page(page, photos: bodies.map(\.sha)))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.cloud.savedNames, bodies.map(\.sha).sorted().map(rig.name))
    }

    func testAlreadyThereIsASuccess() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(3)
        rig.cloud.simulateRemoteSave(name: rig.name(body.sha), body: body.data, thumb: nil)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.cloud.alreadyThere, 1)
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
    }

    // MARK: - Quota, configuration, the retry table

    /// RI-32: after the quota, 「今すぐ同期」 sends again.
    func testQuotaStopsSendingUntilSyncNow() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        rig.cloud.failNext[.save] = .quotaExceeded
        let edited = MediaFixtures.page(page, photos: [body.sha])
        sync.pageEdited(edited)
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .local)
        XCTAssertEqual(sync.sendHold, .untilSyncNowOrForeground)
        XCTAssertTrue(rig.store.quotaFull, "the settings' sentence")
        sync.pageEdited(edited)
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.saves, 1, "stopped: a change does not send")
        await sync.syncNow()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertFalse(rig.store.quotaFull)
    }

    /// RI-33: while the handwriting is out of quota, no photo is sent (fetching goes on).
    func testNothingIsSentWhileTheInkIsOutOfQuota() async throws {
        let rig = MediaRig()
        rig.status = .error(.quota)
        let sync = rig.start()
        let body = try rig.local(1)
        let remote = rig.remote(2)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha, remote.sha]))
        await sync.waitUntilIdle()
        XCTAssertFalse(rig.cloud.calls.contains(.save))
        XCTAssertEqual(rig.store.phase(body.sha), .local)
        XCTAssertTrue(rig.store.hasThumb(remote.sha), "取るのは取る")
    }

    func testConfigurationWaitsForTheForeground() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        rig.cloud.failNext[.save] = .configuration("no Media type")
        let edited = MediaFixtures.page(page, photos: [body.sha])
        sync.pageEdited(edited)
        await sync.waitUntilIdle()
        sync.pageEdited(edited)
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .local)
        XCTAssertEqual(rig.saves, 1)
        await sync.syncNow(.foreground)
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
    }

    func testNetworkWaitsTenThirtySixtySecondsThenTheForeground() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        rig.cloud.failing[.save] = .networkUnavailable
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle(includingWakes: true)
        XCTAssertEqual(sync.waits, [10, 30, 60])
        XCTAssertEqual(rig.saves, 4)
        XCTAssertEqual(sync.sendHold, .untilSyncNowOrForeground)
        rig.cloud.failing = [:]
        await sync.syncNow()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
    }

    // MARK: - Low Data Mode

    /// RI-25: thumbnails only; the body on the person's tap; bodies are still sent.
    func testLowDataFetchesThumbnailsOnly() async throws {
        let rig = MediaRig()
        rig.network = NetworkState(reachable: true, expensive: true, constrained: true)
        let sync = rig.start()
        let body = try rig.local(1)
        let remote = rig.remote(2)
        sync.pageArrived(MediaFixtures.page(page, photos: [body.sha, remote.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced, "sent in Low Data Mode")
        XCTAssertTrue(rig.store.hasThumb(remote.sha))
        XCTAssertTrue(sync.lowDataHoldsBodies)
        let automatic = await sync.fetchBody(sha: remote.sha, userAsked: false)
        XCTAssertFalse(automatic)
        XCTAssertFalse(rig.store.hasBody(remote.sha))
        XCTAssertFalse(rig.cloud.fetches.contains { !$0.thumbOnly }, "no body fetched")
        let asked = await sync.fetchBody(sha: remote.sha, userAsked: true)
        XCTAssertTrue(asked)
        XCTAssertTrue(rig.store.hasBody(remote.sha))
    }

    // MARK: - The account

    /// RI-10: `MediaSync`'s own check: another user signed in to iCloud (no event heard) → nothing sent or deleted.
    func testNothingIsSentOrDeletedForAnotherSignedInUser() async throws {
        let rig = MediaRig()
        rig.cloud.userName = "_user-b"
        let sync = rig.start()
        let body = try rig.local(1)
        let old = rig.now - 40 * MediaRig.day
        let orphan = rig.remote(5, created: old)
        rig.store.setRow(orphan.sha, MediaRow(phase: .orphan(since: old, sent: true), use: .photo))
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        await sync.cleanUpIfDue(now: rig.now)
        await sync.syncNow()
        XCTAssertFalse(rig.cloud.calls.contains(.save))
        XCTAssertFalse(rig.cloud.calls.contains(.delete))
        XCTAssertNotNil(rig.cloud.records[rig.name(orphan.sha)])
        XCTAssertEqual(rig.store.phase(body.sha), .local)
    }

    /// RI-10 (the stream): `accountChanges` in the middle of a round stops it; the next round's check finds another user.
    func testAnAccountChangeStopsTheRound() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        try await rig.cloud.ensureZone()
        let a = try rig.local(1)
        let b = try rig.local(2)
        let first = min(a.sha, b.sha), second = max(a.sha, b.sha)
        rig.cloud.pause(.save)
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha, b.sha]))
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.cloud.isPaused)
        rig.cloud.simulateAccountChange(status: .available, userName: "_user-b")
        try await Self.wait(seconds: 2) { sync.accountChangesHeard > 0 }
        rig.cloud.resume()
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.cloud.savedNames, [rig.name(first)], "the send in flight ends; nothing after it")
        XCTAssertEqual(rig.store.phase(second), .local)
    }

    func testKeepSendsEveryBodyToTheNewAccount() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        rig.store.apply(.sendStarted, to: body.sha)
        rig.store.apply(.sendDone, to: body.sha)
        rig.store.account = "_user-a"
        rig.account = "_user-b"
        rig.cloud.userName = "_user-b"
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        XCTAssertFalse(rig.cloud.calls.contains(.save), "the bodies here are the other account's: wait for the answer")
        await sync.accountAnswered(keep: true)
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)])
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertEqual(rig.store.account, "_user-b")
    }

    func testClearDeletesTheBodiesHereOnly() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        rig.store.apply(.sendStarted, to: body.sha)
        rig.store.apply(.sendDone, to: body.sha)
        rig.store.account = "_user-a"
        rig.account = "_user-b"
        rig.cloud.userName = "_user-b"
        await sync.accountAnswered(keep: false)
        XCTAssertFalse(rig.store.hasBody(body.sha))
        XCTAssertTrue(rig.store.table.rows.isEmpty)
        XCTAssertFalse(rig.cloud.calls.contains(.delete))
        XCTAssertFalse(rig.cloud.calls.contains(.deleteZone))
    }

    // MARK: - 「全て消す」

    /// RI-11: the zone and this device are empty.
    func testEraseEmptiesTheZoneAndTheDevice() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)])
        try await sync.eraseEverything()
        XCTAssertTrue(rig.cloud.records.isEmpty)
        XCTAssertEqual(rig.cloud.zoneDeletes, 1)
        XCTAssertFalse(rig.store.hasBody(body.sha))
        XCTAssertTrue(rig.store.table.rows.isEmpty)
        XCTAssertFalse(rig.store.pendingZoneErase)
    }

    /// RI-37: offline, the zone's erase waits in `pendingZoneErase`; nothing is sent until it is done, and it goes first.
    func testOfflineEraseDeletesTheZoneFirstAndSendsNothingMeanwhile() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        rig.cloud.failNext[.deleteZone] = .networkUnavailable
        do {
            try await sync.eraseEverything()
            XCTFail("the zone could not be deleted")
        } catch {}
        XCTAssertTrue(rig.store.pendingZoneErase)
        XCTAssertFalse(rig.store.hasBody(body.sha), "the bodies here are erased anyway")
        let savesBefore = rig.saves
        let fresh = try rig.local(3)
        rig.cloud.failNext[.deleteZone] = .networkUnavailable
        sync.pageEdited(MediaFixtures.page(page, photos: [fresh.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.saves, savesBefore, "nothing sent while the erase is pending")
        XCTAssertTrue(rig.store.pendingZoneErase)
        await sync.syncNow()
        XCTAssertFalse(rig.store.pendingZoneErase)
        XCTAssertEqual(rig.store.phase(fresh.sha), .synced)
        XCTAssertEqual(Set(rig.cloud.records.keys), [rig.name(fresh.sha)])
        let lastErase = try XCTUnwrap(rig.cloud.calls.lastIndex(of: .deleteZone))
        let lastSave = try XCTUnwrap(rig.cloud.calls.lastIndex(of: .save))
        XCTAssertLessThan(lastErase, lastSave, "the zone first")
    }

    /// 「全て消す」 while a save is out: the save that fails on the deleted zone does not make the zone again, so nothing of
    /// this device is left in iCloud.
    func testEraseDuringASendLeavesNothingInICloud() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let a = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(a.sha), .synced)
        let b = try rig.local(2)
        rig.cloud.pause(.save)
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha, b.sha]))
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.cloud.isPaused, "a save is out")
        let erasing = Task { try await sync.eraseEverything() }
        try await Self.wait { rig.cloud.zoneDeletes == 1 }
        rig.cloud.resume()
        try await erasing.value
        await sync.waitUntilIdle()
        XCTAssertTrue(rig.cloud.records.isEmpty, "\(rig.cloud.records.keys.sorted())")
        XCTAssertFalse(rig.cloud.zoneExists, "the zone is not made again")
        XCTAssertTrue(rig.store.table.rows.isEmpty)
        XCTAssertFalse(rig.store.hasBody(b.sha))
    }

    /// 「全て消す」 (offline: the zone stays for later) while a thumbnail fetch is out: no thumbnail is stored after it.
    func testEraseDuringAThumbnailFetchStoresNothing() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let remote = rig.remote(2)
        rig.cloud.pause(.fetch)
        sync.pageArrived(MediaFixtures.page(page, photos: [remote.sha]))
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.cloud.isPaused, "a fetch is out")
        rig.cloud.failNext[.deleteZone] = .networkUnavailable
        do {
            try await sync.eraseEverything()
            XCTFail("the zone could not be deleted")
        } catch {}
        rig.cloud.resume()
        await sync.waitUntilIdle()
        XCTAssertFalse(rig.store.hasThumb(remote.sha))
        XCTAssertTrue(rig.store.table.rows.isEmpty)
        XCTAssertTrue(rig.store.pendingZoneErase)
    }

    /// 「全て消す」 while a body fetch is out: the body is not stored and its row is not made again.
    func testEraseDuringABodyFetchStoresNothing() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let remote = rig.remote(2)
        try await rig.cloud.ensureZone()
        rig.cloud.pause(.fetch)
        let fetching = Task { await sync.fetchBody(sha: remote.sha, userAsked: true) }
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.cloud.isPaused, "the body's fetch is out")
        rig.cloud.failNext[.deleteZone] = .networkUnavailable
        do {
            try await sync.eraseEverything()
            XCTFail("the zone could not be deleted")
        } catch {}
        rig.cloud.resume()
        let fetched = await fetching.value
        XCTAssertFalse(fetched)
        XCTAssertFalse(rig.store.hasBody(remote.sha))
        XCTAssertNil(rig.store.row(remote.sha))
        let incoming = (try? FileManager.default.contentsOfDirectory(atPath: rig.folders.incoming.path)) ?? []
        XCTAssertTrue(incoming.isEmpty, "\(incoming)")
    }

    func testBodiesHereAreErasedEvenWhenTheInkEraseFails() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        sync.pageEdited(MediaFixtures.page(page, photos: [body.sha]))
        await sync.waitUntilIdle()
        let outcome = await MediaSync.eraseAll(ink: { throw CloudError.networkUnavailable }, media: sync)
        XCTAssertNotNil(outcome.ink)
        XCTAssertNil(outcome.media)
        XCTAssertFalse(rig.store.hasBody(body.sha))
        XCTAssertEqual(rig.cloud.zoneDeletes, 1)
    }

    /// RI-31: another device's erase deletes the bodies here at once and never deletes from iCloud a body that another
    /// device pasted again (its page has not arrived here yet).
    func testAnotherDevicesEraseDeletesOnlyHere() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let sent = try rig.local(1)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [sent.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(sent.sha), .synced)
        try FileManager.default.createDirectory(at: rig.folders.thumbs, withIntermediateDirectories: true)
        try Data("thumb".utf8).write(to: rig.folders.thumbURL(sha: sent.sha))
        XCTAssertTrue(rig.store.hasThumb(sent.sha))
        rig.cloud.failing[.save] = .quotaExceeded
        let unsent = try rig.local(2)
        sync.pageEdited(MediaFixtures.page(page, photos: [sent.sha, unsent.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(unsent.sha), .local)
        // The record of `sent` is still in iCloud: another 1.7 device pasted it again after the erase.
        sync.pageDeleted(page)
        XCTAssertFalse(rig.store.hasBody(sent.sha))
        XCTAssertFalse(rig.store.hasThumb(sent.sha))
        XCTAssertEqual(rig.store.phase(sent.sha), .orphan(since: rig.now, sent: true))
        XCTAssertEqual(rig.store.phase(unsent.sha), .deleted)
        XCTAssertFalse(rig.store.hasBody(unsent.sha))
        rig.cloud.failing = [:]
        await sync.syncNow()
        XCTAssertNotNil(rig.cloud.records[rig.name(sent.sha)], "iCloud is the clean-up's")
        XCTAssertFalse(rig.cloud.calls.contains(.delete))
    }

    /// `SyncEngine` gives `onRemoteUpdate` the empty page right before `onRemoteDelete`: the bodies the empty page took off
    /// are still deleted from this device at once (iCloud untouched).
    func testAnotherDevicesEraseAfterTheEmptyPageDeletesHere() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let sent = try rig.local(1)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [sent.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(sent.sha), .synced)
        sync.pageArrived(InkPage.empty(pageId: page))
        sync.pageDeleted(page)
        XCTAssertFalse(rig.store.hasBody(sent.sha), "deleted here at once")
        XCTAssertEqual(rig.store.phase(sent.sha), .orphan(since: rig.now, sent: true))
        await sync.syncNow()
        XCTAssertNotNil(rig.cloud.records[rig.name(sent.sha)], "iCloud is the clean-up's")
        XCTAssertFalse(rig.cloud.calls.contains(.delete))
    }

    /// Another device's erase heard before the first scan: the first scan, which knows every page, deletes here the
    /// bodies no page points at.
    func testAnotherDevicesEraseBeforeTheFirstScanDeletesHere() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let erased = try rig.local(1)
        let kept = try rig.local(2)
        sync.pageArrived(MediaFixtures.page(page, photos: [erased.sha, kept.sha]))
        sync.pageArrived(InkPage.empty(pageId: page))
        sync.pageDeleted(page)
        XCTAssertTrue(rig.store.hasBody(erased.sha), "not every page is known yet")
        await sync.scan(pages: [MediaFixtures.page("m1-2027-01", photos: [kept.sha])])
        await sync.waitUntilIdle()
        XCTAssertFalse(rig.store.hasBody(erased.sha), "deleted here by the first scan")
        XCTAssertTrue(rig.store.hasBody(kept.sha), "another page points at it")
        XCTAssertFalse(rig.cloud.calls.contains(.delete))
    }

    /// A body taken off its page while its save is out, then another device's erase: the row stays as a sent orphan, so
    /// the record the save leaves in iCloud is still the clean-up's (not left there with no row).
    func testABodyUnreferencedWhileItIsSentStaysTheCleanUpsAfterAnErase() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        await sync.scan(pages: [])
        try await rig.cloud.ensureZone()
        let a = try rig.local(1)
        rig.cloud.pause(.save)
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha]))
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertEqual(rig.store.phase(a.sha), .uploading)
        sync.pageEdited(MediaFixtures.page(page))
        sync.pageDeleted(page)
        XCTAssertEqual(rig.store.phase(a.sha), .orphan(since: rig.now, sent: true))
        rig.cloud.resume()
        await sync.waitUntilIdle()
        XCTAssertNotNil(rig.cloud.records[rig.name(a.sha)], "the save reached iCloud")
        XCTAssertEqual(rig.store.phase(a.sha), .orphan(since: rig.now, sent: true), "and the clean-up knows it")
    }

    /// A body taken off its page while its save is out, and the save fails: pointed at again, it is `local` and sent
    /// again (not `synced` with nothing in iCloud).
    func testABodyUnreferencedWhileItsSaveFailsIsSentAgainWhenPointedAt() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        await sync.scan(pages: [])
        try await rig.cloud.ensureZone()
        let a = try rig.local(1)
        rig.cloud.pause(.save)
        rig.cloud.failNext[.save] = .quotaExceeded
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha]))
        try await Self.wait { rig.cloud.isPaused }
        sync.pageEdited(MediaFixtures.page(page))
        rig.cloud.resume()
        await sync.waitUntilIdle()
        XCTAssertNil(rig.cloud.records[rig.name(a.sha)])
        XCTAssertEqual(rig.store.phase(a.sha), .orphan(since: rig.now, sent: false))
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha]))
        XCTAssertEqual(rig.store.phase(a.sha), .local, "not in iCloud")
        await sync.syncNow()
        await sync.waitUntilIdle()
        XCTAssertNotNil(rig.cloud.records[rig.name(a.sha)])
        XCTAssertEqual(rig.store.phase(a.sha), .synced)
    }

    // MARK: - The scan (§3.7)

    /// A body put on a page while the scan reads the pages off the main actor stays referenced after the scan.
    func testAnEditWhileTheScanReadsIsKept() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let a = try rig.local(1)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [a.sha])])
        await sync.waitUntilIdle()
        let source = HeldPageSource([MediaFixtures.page(page, photos: [a.sha])])
        let scanning = Task { await sync.scan(source: source, full: true) }
        try await Self.wait { source.isReading }
        XCTAssertTrue(source.isReading, "the scan's read is held")
        let b = try rig.local(2)
        sync.pageEdited(MediaFixtures.page(page, photos: [a.sha, b.sha]))
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(b.sha), .synced)
        source.release()
        await scanning.value
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(b.sha), .synced, "the read was older than the edit")
        XCTAssertEqual(rig.store.phase(a.sha), .synced)
    }

    /// A page another device's erase deleted while the scan reads stays deleted: the scan's older read does not bring
    /// its bodies back (they would be fetched again).
    func testAPageDeletedWhileTheScanReadsStaysDeleted() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let a = try rig.local(1)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [a.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(a.sha), .synced)
        let source = HeldPageSource([MediaFixtures.page(page, photos: [a.sha])])
        let scanning = Task { await sync.scan(source: source, full: true) }
        try await Self.wait { source.isReading }
        sync.pageDeleted(page)
        XCTAssertEqual(rig.store.phase(a.sha), .orphan(since: rig.now, sent: true))
        source.release()
        await scanning.value
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(a.sha), .orphan(since: rig.now, sent: true))
        XCTAssertFalse(rig.store.hasThumb(a.sha), "not fetched again")
    }

    /// A page whose file cannot be read keeps the bodies it pointed at: nothing is marked unreferenced in that scan.
    func testAnUnreadablePageKeepsItsBodies() async throws {
        let rig = MediaRig()
        let dir = rig.folders.media.deletingLastPathComponent().appendingPathComponent("ink", isDirectory: true)
        let pages = InkPageStore(directory: dir)
        let body = try rig.local(1)
        let onPage = MediaFixtures.page(page, photos: [body.sha])
        try pages.save(onPage)
        let sync = rig.start(pages: InkPageFiles(store: pages))
        await sync.scanAfterImport()
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        try Data("not lzfse".utf8).write(to: pages.url(for: onPage.pageId))
        await sync.scanAfterImport()
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced, "still pointed at")
        try pages.save(onPage)
        await sync.scanAfterImport()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        await sync.waitUntilIdle()
    }

    /// RI-29: a page that arrived while this device ran 1.6.1 (no row, no file) → the scan fetches the thumbnail.
    func testScanFetchesTheThumbnailOfAPageThatCameUnder161() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let remote = rig.remote(2)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [remote.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(remote.sha), .missing)
        XCTAssertTrue(rig.store.hasThumb(remote.sha))
        XCTAssertEqual(sync.lastScanDecodes, 1)
    }

    func testScanAfterARestoreFetchesAgain() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let remote = rig.remote(2)
        rig.store.setRow(remote.sha, MediaRow(phase: .synced, use: .photo, ext: "heic", bytes: 10))
        await sync.scan(pages: [MediaFixtures.page(page, photos: [remote.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(remote.sha), .missing)
        XCTAssertTrue(rig.store.hasThumb(remote.sha))
    }

    func testScanAfterAnImportFetches() async throws {
        let rig = MediaRig()
        let remote = rig.remote(2)
        let sync = rig.start(pages: MediaPageList([MediaFixtures.page(page, photos: [remote.sha])]))
        await sync.scanAfterImport()
        await sync.waitUntilIdle()
        XCTAssertTrue(rig.store.hasThumb(remote.sha))
    }

    func testScanSendsABodyLeftUploadingByACrash() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        rig.store.setRow(body.sha, MediaRow(phase: .uploading, use: .photo, ext: "jpg", bytes: Int64(body.data.count)))
        await sync.scan(pages: [MediaFixtures.page(page, photos: [body.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)])
    }

    /// 0q-72: the key text `"img"` is found whatever the writer's spaces; a page without it is not decoded.
    func testPreScanFindsTheKeyWhateverTheSpaces() throws {
        for text in ["{\"img\":\"a\"}", "{\"img\" : \"a\"}", "{\n  \"img\"\n  :\n  \"a\"\n}", "{\"strokes\":{\"x\":{\"tool\":\"photo\",\"img\": \"a\"}}}"] {
            XCTAssertTrue(MediaSync.mayHoldItems(Data(text.utf8)), text)
        }
        for text in ["{\"strokes\":{}}", "{\"imgs\":1}", "{\"img_\":1}", "{ img : 1 }", ""] {
            XCTAssertFalse(MediaSync.mayHoldItems(Data(text.utf8)), text)
        }
        let withPhoto = try InkPageCodec.encode(MediaFixtures.page(page, photos: [MediaFixtures.sha(1)]))
        XCTAssertTrue(MediaSync.mayHoldItems(withPhoto))
        let labelsOnly = try InkPageCodec.encode(MediaFixtures.page(page, labels: ["memo"]))
        XCTAssertFalse(MediaSync.mayHoldItems(labelsOnly), "a label has no img")
        let word = try InkPageCodec.encode(MediaFixtures.page(page, labels: ["img"]))
        XCTAssertTrue(MediaSync.mayHoldItems(word), "a label that says the word is decoded too: harmless")
        let plain = try InkPageCodec.encode(InkPage(pageId: page, updatedAt: 5))
        XCTAssertFalse(MediaSync.mayHoldItems(plain))
        XCTAssertEqual(MediaSync.updatedAt(in: Data("{\"updatedAt\" : 123, \"v\":1}".utf8)), 123)
        XCTAssertEqual(MediaSync.updatedAt(in: plain), 5)
        // An item's own key of the same name (a later version's) comes before the page's in the sorted bytes.
        var future = MediaFixtures.page(page, photos: [MediaFixtures.sha(1)], updatedAt: 77)
        future.unknownStrokes[MediaFixtures.uuid(9)] = .object(["tool": .string("photo"), "updatedAt": .number(3)])
        XCTAssertEqual(MediaSync.updatedAt(in: try InkPageCodec.encode(future)), 77)
    }

    /// 2,000 pages, 10 with photos: only those 10 are decoded (MP-2: the full scan within 2 s).
    func testScanDecodesOnlyPagesThatHoldTheKey() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        var pages: [InkPage] = []
        for n in 0..<2_000 {
            if n % 200 == 0 {
                pages.append(MediaFixtures.page("p\(n)", photos: [MediaFixtures.sha(n + 1)], updatedAt: n + 1))
            } else if n % 7 == 0 {
                pages.append(MediaFixtures.page("p\(n)", labels: ["memo \(n)"], updatedAt: n + 1))
            } else {
                pages.append(InkPage(pageId: "p\(n)", updatedAt: n + 1))
            }
        }
        let source = MediaPageList(pages)
        let started = Date()
        await sync.scan(source: source, full: true)
        let seconds = Date().timeIntervalSince(started)
        await sync.waitUntilIdle()
        XCTAssertEqual(sync.lastScanPages, 2_000)
        XCTAssertEqual(sync.lastScanDecodes, 10)
        XCTAssertEqual(rig.store.table.rows.count, 10)
        print("media scan 2000 pages: \(String(format: "%.3f", seconds)) s")
        XCTAssertLessThan(seconds, 10, "the line is 2 s on a device (MP-2); the test machine gets room")
    }

    /// The foreground's scan reads only the pages newer than the last scan, and still finds a body that left this device.
    func testDiffScanDecodesOnlyNewerPages() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let x = try rig.local(1)
        let y = try rig.local(2)
        let a = MediaFixtures.page("pa", photos: [x.sha], updatedAt: 10)
        let b = MediaFixtures.page("pb", photos: [y.sha], updatedAt: 20)
        await sync.scan(pages: [a, b])
        await sync.waitUntilIdle()
        XCTAssertEqual(sync.lastScanDecodes, 2)
        XCTAssertEqual(rig.store.phase(x.sha), .synced)
        let z = rig.remote(3)
        let c = MediaFixtures.page("pc", photos: [z.sha], updatedAt: 30)
        await sync.scan(source: MediaPageList([a, b, c]), full: false)
        await sync.waitUntilIdle()
        XCTAssertEqual(sync.lastScanDecodes, 1, "only the newer page")
        XCTAssertTrue(rig.store.hasThumb(z.sha))
        try FileManager.default.removeItem(at: try XCTUnwrap(rig.store.fileURL(sha: x.sha)))
        await sync.scan(source: MediaPageList([a, b, c]), full: false)
        XCTAssertEqual(sync.lastScanDecodes, 0)
        XCTAssertEqual(rig.store.phase(x.sha), .missing, "the files did not match the table")
        await sync.waitUntilIdle()
    }

    /// Not in iCloud: the next try after 10, 20, 30 and 60 s and 10 minutes (「まだ届いていません」 until then), after 1 hour,
    /// 6 hours, 1 day, then only the foreground and 「今すぐ同期」.
    func testNotInICloudWaitsAnHourSixHoursAndADay() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let absent = MediaFixtures.sha(5)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [absent])])
        await sync.waitUntilIdle(includingWakes: true)
        let hour: Int64 = 3_600_000
        for (n, wait) in [Int64(10_000), 20_000, 30_000, 60_000, 600_000].enumerated() {
            XCTAssertEqual(rig.store.row(absent)?.fetchAttempt, n + 1)
            XCTAssertEqual(rig.store.row(absent)?.nextFetchAt, rig.now + wait)
            XCTAssertFalse(rig.store.isMissingInCloud(absent), "after \(n + 1) empty answers: only not here yet")
            rig.now += wait
            await sync.wakeForRetry()
            await sync.waitUntilIdle(includingWakes: true)
        }
        XCTAssertEqual(rig.store.row(absent)?.fetchAttempt, 6)
        XCTAssertEqual(rig.store.row(absent)?.nextFetchAt, rig.now + hour)
        XCTAssertTrue(rig.store.isMissingInCloud(absent))
        rig.now += hour
        await sync.wakeForRetry()
        await sync.waitUntilIdle(includingWakes: true)
        XCTAssertEqual(rig.store.row(absent)?.fetchAttempt, 7)
        XCTAssertEqual(rig.store.row(absent)?.nextFetchAt, rig.now + 6 * hour)
        rig.now += 6 * hour
        await sync.wakeForRetry()
        await sync.waitUntilIdle(includingWakes: true)
        XCTAssertEqual(rig.store.row(absent)?.nextFetchAt, rig.now + 24 * hour)
        rig.now += 24 * hour
        await sync.wakeForRetry()
        await sync.waitUntilIdle(includingWakes: true)
        XCTAssertEqual(rig.store.row(absent)?.fetchAttempt, 9)
        XCTAssertNil(rig.store.row(absent)?.nextFetchAt)
        let fetches = rig.cloud.fetches.count
        rig.now += 100 * hour
        await sync.wakeForRetry()
        XCTAssertEqual(rig.cloud.fetches.count, fetches, "after a day: only the foreground and 「今すぐ同期」")
        await sync.syncNow()
        XCTAssertEqual(rig.cloud.fetches.count, fetches + 1)
    }

    // MARK: - The page first, the body later

    /// A page (small) reaches this device before its photo: the photo is asked for again after 10, 20, 30 and 60 s and 10 min,
    /// and meanwhile the words are 「まだ届いていません」. Of two photos one never comes: 「元の写真が iCloud にありません」 only
    /// 12 minutes after the first empty answer. Six requests in all, one timer at a time.
    func testThePageFirstTheBodyLaterComesSoon() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let late = MediaFixtures.bodyData(7).sha
        let never = MediaFixtures.sha(5)
        sync.pageArrived(MediaFixtures.page(page, photos: [late, never]))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, 1)
        XCTAssertEqual(rig.store.status(sha: late), .notArrived)
        XCTAssertEqual(rig.timers.left, [10])
        await rig.pass(10)
        XCTAssertEqual(rig.cloud.fetches.count, 2)
        XCTAssertEqual(rig.store.status(sha: late), .notArrived)
        XCTAssertEqual(rig.store.status(sha: never), .notArrived)
        XCTAssertEqual(rig.timers.left, [20])
        await rig.pass(20)
        XCTAssertEqual(rig.timers.left, [30])
        await rig.pass(15)
        _ = rig.remote(7)
        await rig.pass(15)
        XCTAssertTrue(rig.store.hasThumb(late), "the photo came 45 s after its page: it shows after 60 s")
        XCTAssertEqual(rig.store.status(sha: late), .loading)
        XCTAssertEqual(rig.store.row(late)?.fetchAttempt, 0)
        XCTAssertEqual(rig.store.status(sha: never), .notArrived)
        XCTAssertEqual(rig.timers.left, [60])
        await rig.pass(60)
        XCTAssertEqual(rig.timers.left, [600])
        await rig.pass(599)
        XCTAssertEqual(rig.store.status(sha: never), .notArrived)
        XCTAssertEqual(rig.cloud.fetches.count, 5)
        await rig.pass(1)
        XCTAssertEqual(rig.store.status(sha: never), .missingInCloud, "12 min after the first empty answer")
        XCTAssertEqual(rig.cloud.fetches.map(\.names.count), [2, 2, 2, 2, 1, 1], "only what still waits is asked for")
        XCTAssertTrue(rig.cloud.fetches.allSatisfy(\.thumbOnly))
        XCTAssertEqual(rig.timers.left, [3_600])
    }

    /// A photo that comes in the first two minutes after its page shows before they end, and at most a minute after it came;
    /// nobody touches the app.
    func testAPhotoOfTheFirstTwoMinutesShowsBeforeTheyEnd() async throws {
        for came in [TimeInterval(1), 9, 11, 29, 31, 45, 59, 61, 119] {
            let rig = MediaRig()
            let sync = rig.start(holdsTimers: true)
            let late = MediaFixtures.bodyData(7).sha
            sync.pageArrived(MediaFixtures.page(page, photos: [late]))
            await rig.settle()
            await rig.pass(came)
            XCTAssertFalse(rig.store.hasThumb(late))
            _ = rig.remote(7)
            await rig.pass(min(60, 120 - came))
            XCTAssertTrue(rig.store.hasThumb(late), "came \(came) s after its page")
            XCTAssertLessThanOrEqual(rig.cloud.fetches.count, 5)
            XCTAssertEqual(rig.timers.left, [])
        }
    }

    /// 「今すぐ同期」, the foreground and a launch ask for every missing thumbnail at once, in the first tries and in the long
    /// waits; the one that is not there keeps its words, its steps and the time of its next try.
    func testSyncNowTheForegroundAndALaunchAskAtOnce() async throws {
        for trigger in [MediaSyncTrigger.tap, .foreground, .launch] {
            for waited in [TimeInterval(50), 800] {
                let rig = MediaRig()
                let sync = rig.start(holdsTimers: true)
                let late = MediaFixtures.bodyData(7).sha
                let never = MediaFixtures.sha(5)
                sync.pageArrived(MediaFixtures.page(page, photos: [late, never]))
                await rig.settle()
                await rig.pass(waited)
                _ = rig.remote(7)
                let row = try XCTUnwrap(rig.store.row(never))
                let words = rig.store.status(sha: never)
                let left = rig.timers.left
                XCTAssertFalse(rig.store.hasThumb(late))
                await sync.syncNow(trigger)
                await rig.settle()
                XCTAssertTrue(rig.store.hasThumb(late), "\(trigger) after \(waited) s")
                XCTAssertEqual(rig.store.status(sha: late), .loading)
                XCTAssertEqual(rig.store.status(sha: never), words)
                XCTAssertEqual(rig.store.row(never)?.fetchAttempt, row.fetchAttempt, "no step used up")
                XCTAssertEqual(rig.store.row(never)?.nextFetchAt, row.nextFetchAt, "and nothing put off")
                XCTAssertEqual(rig.timers.left, left)
            }
        }
    }

    /// Pressed three times before the photo is in iCloud, and nobody touches the app after that: the empty answers used up none
    /// of the waits, so the try that was planned finds it, in the wait that ran when the person pressed.
    func testThreePressesPutNothingOff() async throws {
        for trigger in [MediaSyncTrigger.tap, .foreground, .launch] {
            let rig = MediaRig()
            let sync = rig.start(holdsTimers: true)
            let late = MediaFixtures.bodyData(7).sha
            sync.pageArrived(MediaFixtures.page(page, photos: [late]))
            await rig.settle()
            await rig.pass(65)
            XCTAssertEqual(rig.cloud.fetches.count, 4)
            let row = try XCTUnwrap(rig.store.row(late))
            for press in 1...3 {
                await rig.pass(11)
                await sync.syncNow(trigger)
                await rig.settle()
                XCTAssertEqual(rig.cloud.fetches.count, 4 + press, "asked at once")
                XCTAssertEqual(rig.store.row(late), row, "\(trigger): the row stays as it was")
                XCTAssertEqual(rig.store.status(sha: late), .notArrived)
            }
            XCTAssertEqual(rig.timers.left, [22])
            _ = rig.remote(7)
            await rig.pass(21)
            XCTAssertFalse(rig.store.hasThumb(late))
            await rig.pass(1)
            XCTAssertTrue(rig.store.hasThumb(late), "\(trigger): found by itself 120 s after the page")
            XCTAssertEqual(rig.cloud.fetches.count, 8)
            XCTAssertEqual(rig.timers.left, [])
        }
    }

    /// One photo is asked for out of turn at most once in 10 s: a double press asks once, also while the first is out.
    func testADoublePressAsksOnce() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        sync.pageArrived(MediaFixtures.page(page, photos: [MediaFixtures.sha(5)]))
        await rig.settle()
        await rig.pass(800)
        let asked = rig.cloud.fetches.count
        rig.cloud.pause(.fetch)
        let first = Task { await sync.syncNow(.tap) }
        try await Self.wait { rig.cloud.isPaused }
        let second = Task { await sync.syncNow(.tap) }
        for _ in 0..<10 { await Task.yield() }
        rig.cloud.resume()
        await first.value
        await second.value
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        await sync.syncNow(.foreground)
        await rig.pass(9)
        await sync.syncNow(.tap)
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        await rig.pass(1)
        await sync.syncNow(.tap)
        XCTAssertEqual(rig.cloud.fetches.count, asked + 2)
    }

    /// The page arrives again (or changes here): its waiting photo is asked for at once, at most once in 10 s; another page's
    /// change asks for nothing.
    func testThePageAgainAsksForItsPhotoAtOnce() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let late = MediaFixtures.bodyData(7).sha
        sync.pageArrived(MediaFixtures.page(page, photos: [late]))
        await rig.settle()
        await rig.pass(800)
        let asked = rig.cloud.fetches.count
        sync.pageArrived(MediaFixtures.page("m1-2027-01", photos: [], updatedAt: 2))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked, "another page")
        sync.pageArrived(MediaFixtures.page(page, photos: [late], updatedAt: 3))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        XCTAssertEqual(rig.store.row(late)?.fetchAttempt, 6, "no step used up")
        _ = rig.remote(7)
        sync.pageArrived(MediaFixtures.page(page, photos: [late], updatedAt: 4))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1, "within 10 s of an empty answer")
        await rig.pass(10)
        sync.pageEdited(MediaFixtures.page(page, photos: [late], updatedAt: 5))
        await rig.settle()
        XCTAssertTrue(rig.store.hasThumb(late))
        XCTAssertEqual(rig.timers.left, [], "nothing is missing: no timer")
    }

    /// No timer runs for a photo that is not missing: it came, or its page let it go.
    func testNoTimerWhenNothingIsMissing() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let sha = MediaFixtures.sha(5)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [sha])])
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [10])
        sync.pageArrived(MediaFixtures.page(page, photos: [], updatedAt: 2))
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [])
        await rig.pass(2 * 86_400)
        XCTAssertEqual(rig.cloud.fetches.count, 1, "deleted while it waited: not asked for again")
        // ↶ (or the item on another page): from the start.
        sync.pageArrived(MediaFixtures.page(page, photos: [sha], updatedAt: 3))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, 2)
        XCTAssertEqual(rig.store.status(sha: sha), .notArrived)
        XCTAssertEqual(rig.timers.left, [10])
    }

    /// 「全て消す」 in the middle of the waits: no timer, nothing asked; a page that points at the photo later starts anew.
    func testEraseDuringTheWaitEndsIt() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let sha = MediaFixtures.sha(5)
        sync.pageArrived(MediaFixtures.page(page, photos: [sha]))
        await rig.settle()
        await rig.pass(800)
        XCTAssertEqual(rig.store.status(sha: sha), .missingInCloud)
        let asked = rig.cloud.fetches.count
        try await sync.eraseEverything()
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [])
        await rig.pass(7_200)
        XCTAssertEqual(rig.cloud.fetches.count, asked)
        XCTAssertTrue(rig.store.table.rows.isEmpty)
        sync.pageArrived(MediaFixtures.page(page, photos: [sha], updatedAt: 9))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        XCTAssertEqual(rig.store.status(sha: sha), .notArrived)
        XCTAssertEqual(rig.timers.left, [10])
    }

    /// Opening the item asks for the body whatever the time of the next try. An empty answer changes neither the steps nor, in
    /// the first 12 minutes, the words; later it does. The body that has come then shows at once.
    func testOpeningAsksDuringTheWait() async throws {
        let rig = MediaRig()
        var sync = rig.start(holdsTimers: true)
        let late = MediaFixtures.bodyData(7).sha
        sync.pageArrived(MediaFixtures.page(page, photos: [late]))
        await rig.settle()
        await rig.pass(41)
        let row = try XCTUnwrap(rig.store.row(late))
        XCTAssertEqual(row.fetchAttempt, 3)
        let early = await sync.fetchBody(sha: late, userAsked: false)
        XCTAssertFalse(early)
        XCTAssertEqual(rig.cloud.fetches.last?.thumbOnly, false)
        XCTAssertEqual(rig.store.status(sha: late), .notArrived)
        XCTAssertEqual(rig.store.row(late)?.fetchAttempt, 3)
        XCTAssertEqual(rig.store.row(late)?.nextFetchAt, row.nextFetchAt)
        // The app is closed for 20 minutes and opened again: the launch asks (a planned try is due), then the item is opened.
        let again = MediaRig(folders: rig.folders, cloud: rig.cloud)
        again.now = rig.now + 20 * 60_000
        sync = again.start(holdsTimers: true)
        await sync.syncNow(.launch)
        XCTAssertEqual(again.store.row(late)?.fetchAttempt, 4)
        XCTAssertEqual(again.store.status(sha: late), .notArrived, "the first tries are not used up")
        let next = again.store.row(late)?.nextFetchAt
        let later = await sync.fetchBody(sha: late, userAsked: false)
        XCTAssertFalse(later)
        XCTAssertEqual(again.store.status(sha: late), .missingInCloud, "opened, asked, and still nothing after all that time")
        XCTAssertEqual(again.store.row(late)?.nextFetchAt, next)
        _ = again.remote(7)
        let there = await sync.fetchBody(sha: late, userAsked: false)
        XCTAssertTrue(there)
        XCTAssertTrue(again.store.hasBody(late))
        XCTAssertFalse(again.store.isMissingInCloud(late))
        XCTAssertEqual(again.store.phase(late), .synced)
    }

    /// The thumbnail is here, so iCloud had the photo: an opening that finds nothing says so at once, and the next one asks
    /// again.
    func testABodyRemovedAfterItsThumbnailIsSaidAtOnce() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let body = rig.remote(7)
        sync.pageArrived(MediaFixtures.page(page, photos: [body.sha]))
        await rig.settle()
        XCTAssertTrue(rig.store.hasThumb(body.sha))
        rig.cloud.simulateRemoteDelete(rig.name(body.sha))
        let gone = await sync.fetchBody(sha: body.sha, userAsked: false)
        XCTAssertFalse(gone)
        XCTAssertTrue(rig.store.isMissingInCloud(body.sha))
        XCTAssertEqual(rig.store.status(sha: body.sha), .loading, "the paper shows the thumbnail, no words")
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [])
        _ = rig.remote(7)
        let back = await sync.fetchBody(sha: body.sha, userAsked: false)
        XCTAssertTrue(back)
        XCTAssertFalse(rig.store.isMissingInCloud(body.sha))
    }

    /// A round finds the photo while the question for its body is out, and that question comes back empty: asked once more.
    func testABodyThatComesWhileItIsAskedForIsFetched() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let late = MediaFixtures.bodyData(7).sha
        sync.pageArrived(MediaFixtures.page(page, photos: [late]))
        await rig.settle()
        rig.cloud.pause(.fetch)
        let opened = Task { await sync.fetchBody(sha: late, userAsked: false) }
        try await Self.wait { rig.cloud.isPaused }
        _ = rig.remote(7)
        await rig.pass(10)
        XCTAssertTrue(rig.store.hasThumb(late))
        rig.cloud.failNext[.fetch] = .zoneMissing // the answer as it was when the question went out: nothing there
        rig.cloud.resume()
        let there = await opened.value
        XCTAssertTrue(there)
        XCTAssertTrue(rig.store.hasBody(late))
        XCTAssertFalse(rig.store.isMissingInCloud(late))
    }

    /// Another launch keeps the steps: it asks at once, and the next planned try stays when it was (its timer runs again).
    func testALaunchKeepsTheSteps() async throws {
        let first = MediaRig()
        let sha = MediaFixtures.sha(5)
        first.start(holdsTimers: true).pageArrived(MediaFixtures.page(page, photos: [sha]))
        await first.settle()
        await first.pass(70)
        XCTAssertEqual(first.timers.left, [50])
        let rig = MediaRig(folders: first.folders, cloud: first.cloud)
        rig.now = first.now
        let asked = rig.cloud.fetches.count
        await rig.start(holdsTimers: true).syncNow(.launch)
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        XCTAssertEqual(rig.store.row(sha)?.fetchAttempt, 4)
        XCTAssertEqual(rig.timers.left, [50])
        await rig.pass(700)
        XCTAssertEqual(rig.store.status(sha: sha), .missingInCloud)
        XCTAssertEqual(rig.cloud.fetches.count, asked + 3)
    }

    /// The clock is set back during a wait: the try comes after its wait all the same.
    func testTheClockSetBackDoesNotPutTheTryOff() async throws {
        for back in [Int64(4_000), 7_200_000] {
            let rig = MediaRig()
            let sync = rig.start(holdsTimers: true)
            sync.pageArrived(MediaFixtures.page(page, photos: [MediaFixtures.sha(5)]))
            await rig.settle()
            rig.now -= back
            await rig.pass(back > 10_000 ? 10 : 14)
            XCTAssertEqual(rig.cloud.fetches.count, 2, "set back by \(back) ms")
            XCTAssertEqual(rig.store.row(MediaFixtures.sha(5))?.fetchAttempt, 2)
        }
    }

    /// A hundred photos that wait: two requests of 50 for each try, one timer.
    func testAHundredMissingPhotosAreAskedForInBatches() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let shas = (1...100).map { MediaFixtures.sha($0) }
        sync.pageArrived(MediaFixtures.page(page, photos: Array(shas.prefix(60))))
        sync.pageArrived(MediaFixtures.page("m1-2027-01", photos: Array(shas.suffix(40))))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.map(\.names.count), [50, 50])
        XCTAssertEqual(rig.timers.left.count, 1)
        await rig.pass(720)
        XCTAssertEqual(rig.cloud.fetches.count, 12)
        XCTAssertEqual(Set(rig.cloud.fetches.map(\.names.count)), [50])
        XCTAssertEqual(rig.timers.left.count, 1)
        XCTAssertTrue(shas.allSatisfy { rig.store.status(sha: $0) == .missingInCloud })
        await rig.pass(10)
        await sync.syncNow(.tap)
        await sync.syncNow(.tap)
        XCTAssertEqual(rig.cloud.fetches.count, 14)
    }

    /// Offline is not an empty answer: no step is used up, the holds of the retry table wait as before, and the question the
    /// person asked is asked again when the hold ends.
    func testAnErrorIsNotAnEmptyAnswer() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let late = MediaFixtures.bodyData(7).sha
        sync.pageArrived(MediaFixtures.page(page, photos: [late]))
        await rig.settle()
        rig.cloud.failing[.fetch] = .networkUnavailable
        await rig.pass(10)
        XCTAssertEqual(rig.store.row(late)?.fetchAttempt, 1)
        XCTAssertEqual(sync.fetchHold, .wait(10))
        rig.cloud.failing[.fetch] = nil
        await rig.pass(10)
        XCTAssertEqual(rig.store.row(late)?.fetchAttempt, 2)
        await rig.pass(800)
        XCTAssertEqual(rig.store.status(sha: late), .missingInCloud)
        _ = rig.remote(7)
        rig.cloud.failNext[.fetch] = .networkUnavailable
        await sync.syncNow(.tap)
        XCTAssertFalse(rig.store.hasThumb(late))
        await rig.pass(10)
        XCTAssertTrue(rig.store.hasThumb(late), "asked again as the hold ends")
    }

    /// 「残す」: what the other account's iCloud answered counts no more.
    func testAnotherAccountsAnswersAreForgotten() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let sha = MediaFixtures.sha(5)
        sync.pageArrived(MediaFixtures.page(page, photos: [sha]))
        await rig.settle()
        await rig.pass(800)
        XCTAssertEqual(rig.store.status(sha: sha), .missingInCloud)
        let asked = rig.cloud.fetches.count
        await sync.accountAnswered(keep: true)
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        XCTAssertEqual(rig.store.status(sha: sha), .notArrived)
        XCTAssertEqual(rig.store.row(sha)?.fetchAttempt, 1)
        XCTAssertEqual(rig.timers.left, [10])
    }

    // MARK: - What held the thumbnails up

    /// The thumbnails are asked for before a body goes out, and also while one is on its way (a PDF of 20 MB takes minutes on a
    /// slow line): a photo that arrives meanwhile shows at once, and the body goes on.
    func testAPhotoThatComesWhileABodyIsSentShowsAtOnce() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let waiting = rig.remote(6)
        let mine = try rig.local(1)
        rig.cloud.pause(.save)
        sync.pageEdited(MediaFixtures.page(page, photos: [mine.sha, waiting.sha]))
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.store.hasThumb(waiting.sha), "before the send")
        let late = rig.remote(7)
        sync.pageArrived(MediaFixtures.page("m1-2027-01", photos: [late.sha], updatedAt: 2))
        try await Self.wait { rig.store.hasThumb(late.sha) }
        XCTAssertTrue(rig.store.hasThumb(late.sha), "while it is on its way")
        XCTAssertTrue(rig.cloud.isPaused)
        // One that is not there yet: its try 10 s later comes too.
        let later = MediaFixtures.bodyData(8).sha
        sync.pageArrived(MediaFixtures.page("m1-2027-02", photos: [later], updatedAt: 3))
        try await Self.wait { rig.store.row(later)?.fetchAttempt == 1 && rig.timers.left == [10] }
        _ = rig.remote(8)
        rig.now += 10_000
        rig.timers.advance(10)
        try await Self.wait { rig.store.hasThumb(later) }
        XCTAssertTrue(rig.store.hasThumb(later), "a planned try")
        XCTAssertTrue(rig.cloud.isPaused)
        rig.cloud.resume()
        await rig.settle()
        XCTAssertEqual(rig.store.phase(mine.sha), .synced)
        XCTAssertEqual(rig.cloud.savedNames, [rig.name(mine.sha)])
        XCTAssertEqual(rig.cloud.fetches.map(\.names.count), [1, 1, 1, 1], "nothing is asked for twice")
        XCTAssertEqual(rig.timers.left, [])
    }

    /// The account cannot be checked once (offline at the launch, right after an account change): asked again a minute later,
    /// and what had asked for the round is answered then. No timer when nothing waits.
    func testTheAccountCheckThatFailedIsMadeAgain() async throws {
        let rig = MediaRig()
        rig.cloud.failing[.userRecordName] = .networkUnavailable
        let sync = rig.start(holdsTimers: true)
        await sync.syncNow(.launch)
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [], "nothing waits for iCloud")
        let photo = rig.remote(7)
        sync.pageArrived(MediaFixtures.page(page, photos: [photo.sha]))
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [MediaSync.accountAgainAfter])
        await rig.pass(30)
        sync.pageArrived(MediaFixtures.page("m1-2027-01", photos: [photo.sha], updatedAt: 2))
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [30], "a second failure does not put it off")
        rig.cloud.failing[.userRecordName] = nil
        await rig.pass(30)
        XCTAssertTrue(rig.store.hasThumb(photo.sha))
        XCTAssertEqual(rig.timers.left, [])

        let late = MediaFixtures.bodyData(8).sha
        sync.pageArrived(MediaFixtures.page("m1-2027-02", photos: [late], updatedAt: 3))
        await rig.settle()
        await rig.pass(800)
        rig.cloud.failing[.userRecordName] = .networkUnavailable
        rig.cloud.simulateAccountChange(status: .available, userName: rig.cloud.userName)
        try await Self.wait { sync.accountChangesHeard == 1 }
        await rig.settle()
        _ = rig.remote(8)
        await sync.syncNow(.tap)
        rig.cloud.failing[.userRecordName] = nil
        XCTAssertFalse(rig.store.hasThumb(late))
        await rig.pass(60)
        XCTAssertTrue(rig.store.hasThumb(late), "「今すぐ同期」 is answered, not only what is due")
    }

    /// The network is away for longer than the retry table asks (a tunnel, the app open): once it is back the sends and the
    /// thumbnails go on by themselves, as the handwriting does; the watch's news brings them, or a page that arrives.
    func testTheNetworkBackLetsEverythingGoOn() async throws {
        let away = NetworkState(reachable: false, expensive: false, constrained: false)
        let back = NetworkState(reachable: true, expensive: false, constrained: false)
        for byThePage in [false, true] {
            let rig = MediaRig()
            let sync = rig.start(holdsTimers: true)
            let photo = MediaFixtures.bodyData(7).sha
            sync.networkChanged(back)
            sync.pageArrived(MediaFixtures.page(page, photos: [photo]))
            await rig.settle()
            rig.cloud.failing = [.fetch: .networkUnavailable, .save: .networkUnavailable]
            sync.networkChanged(away)
            let mine = try rig.local(1)
            sync.pageEdited(MediaFixtures.page(page, photos: [photo, mine.sha], updatedAt: 2))
            await rig.settle()
            await rig.pass(300)
            XCTAssertEqual(sync.fetchHold, .untilSyncNowOrForeground)
            XCTAssertEqual(sync.sendHold, .untilSyncNowOrForeground)
            XCTAssertEqual(rig.timers.left, [])
            rig.cloud.failing = [:]
            _ = rig.remote(7)
            if byThePage {
                sync.pageArrived(MediaFixtures.page("m1-2027-01", updatedAt: 3)) // no photo of its own
                await rig.settle()
            } else {
                sync.networkChanged(back)
                await rig.settle()
                XCTAssertEqual(rig.timers.left, [MediaSync.networkSettle])
                sync.networkChanged(away)
                await rig.settle()
                XCTAssertEqual(rig.timers.left, [], "away again before that")
                sync.networkChanged(back)
                sync.networkChanged(back)
                await rig.settle()
                await rig.pass(MediaSync.networkSettle)
            }
            XCTAssertTrue(rig.store.hasThumb(photo), "by the page: \(byThePage)")
            XCTAssertEqual(rig.store.phase(mine.sha), .synced, "by the page: \(byThePage)")
            XCTAssertEqual(rig.timers.left, [])
        }
    }

    /// Only what the network stopped: a full iCloud is not asked again because the network came back.
    func testTheNetworkBackDoesNotEndAFullICloud() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let mine = try rig.local(1)
        rig.cloud.failNext[.save] = .quotaExceeded
        sync.pageEdited(MediaFixtures.page(page, photos: [mine.sha]))
        await rig.settle()
        let hold = sync.sendHold
        XCTAssertNotEqual(hold, .none)
        let saves = rig.saves
        sync.networkChanged(NetworkState(reachable: false, expensive: false, constrained: false))
        sync.networkChanged(NetworkState(reachable: true, expensive: false, constrained: false))
        await rig.settle()
        await rig.pass(MediaSync.networkSettle)
        sync.pageArrived(MediaFixtures.page("m1-2027-01", photos: [mine.sha], updatedAt: 2))
        await rig.settle()
        XCTAssertEqual(sync.sendHold, hold)
        XCTAssertEqual(rig.saves, saves)
    }

    /// The page again (and 「今すぐ同期」) a few seconds after an empty answer, in the long waits: the photo is asked for as soon
    /// as the 10 s are over, not an hour later.
    func testAPageWithinTenSecondsIsAskedForAfterThem() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let photo = MediaFixtures.bodyData(7).sha
        sync.pageArrived(MediaFixtures.page(page, photos: [photo]))
        await rig.settle()
        await rig.pass(800)
        await sync.syncNow(.tap)
        let asked = rig.cloud.fetches.count
        let row = try XCTUnwrap(rig.store.row(photo))
        await rig.pass(3)
        sync.pageArrived(MediaFixtures.page(page, photos: [photo], updatedAt: 9))
        await rig.settle()
        await rig.pass(2)
        _ = rig.remote(7)
        sync.pageArrived(MediaFixtures.page(page, photos: [photo], updatedAt: 10))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, asked)
        XCTAssertEqual(rig.timers.left.first, 5)
        XCTAssertEqual(rig.timers.left.count, 2, "one timer more, however often the page comes")
        XCTAssertEqual(rig.store.row(photo), row)
        await rig.pass(5)
        XCTAssertEqual(rig.cloud.fetches.count, asked + 1)
        XCTAssertTrue(rig.store.hasThumb(photo))
        XCTAssertEqual(rig.timers.left, [])
    }

    /// The photos of one empty answer keep one time for their next try, however long the answer takes to note (else a hundred
    /// photos drift into a hundred requests).
    func testOneAnswerGivesOneTime() async throws {
        let rig = MediaRig()
        var time: Int64 = 1_900_000_000_000
        let ink = MediaInkState(status: { .synced }, allPagesImported: { true }, account: { rig.account })
        let timers = rig.timers
        let sync = MediaSync(cloud: rig.cloud, store: rig.store, ink: ink, network: { rig.network }, pages: nil,
                             clock: { time += 1; return time }, sleeper: { await timers.sleep($0) })
        sync.pageArrived(MediaFixtures.page(page, photos: (1...9).map { MediaFixtures.sha($0) }))
        try await Self.wait { !sync.running && rig.store.table.rows.values.filter { $0.nextFetchAt != nil }.count == 9 }
        XCTAssertEqual(Set(rig.store.table.rows.values.compactMap(\.nextFetchAt)).count, 1)
        XCTAssertEqual(Set(rig.store.table.rows.values.compactMap(\.emptySince)).count, 1)
    }

    /// The table (one file for every photo) is written once for an answer about many photos, not once a photo.
    func testManyPhotosAreWrittenOnce() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        sync.pageArrived(MediaFixtures.page(page, photos: (1...40).map { MediaFixtures.sha($0) }))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, 1)
        let before = rig.store.saveCount
        await rig.pass(10)
        XCTAssertEqual(rig.cloud.fetches.count, 2)
        XCTAssertLessThanOrEqual(rig.store.saveCount - before, 2, "an empty answer about 40")
        let answered = rig.store.saveCount
        await sync.accountAnswered(keep: true)
        await rig.settle()
        XCTAssertLessThanOrEqual(rig.store.saveCount - answered, 6, "the account's answer, and the round after it")
    }

    /// Deleted while it waited, the ink not in step yet (another device's deletion arrives in the middle of a sync): no page
    /// points at it, so it is not asked for any more.
    func testAPhotoDeletedDuringASyncIsNotAskedForAgain() async throws {
        let rig = MediaRig()
        let sync = rig.start(holdsTimers: true)
        let sha = MediaFixtures.sha(5)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [sha])])
        await rig.settle()
        XCTAssertEqual(rig.timers.left, [10])
        rig.status = .syncing
        rig.imported = false
        sync.pageArrived(MediaFixtures.page(page, photos: [], updatedAt: 2))
        await rig.settle()
        rig.status = .synced
        rig.imported = true
        await rig.pass(720)
        XCTAssertEqual(rig.cloud.fetches.count, 1)
        XCTAssertEqual(rig.timers.left, [])
        // ↶: its page points at it again.
        sync.pageArrived(MediaFixtures.page(page, photos: [sha], updatedAt: 3))
        await rig.settle()
        XCTAssertEqual(rig.cloud.fetches.count, 2)
    }

    // MARK: - The daily clean-up

    func testCleanUpDeletesAnOldOrphanHereAndInICloud() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        let old = rig.now - 40 * MediaRig.day
        rig.store.setRow(body.sha, MediaRow(phase: .orphan(since: rig.now - 31 * MediaRig.day, sent: true), use: .photo, ext: "jpg"))
        rig.cloud.simulateRemoteSave(name: rig.name(body.sha), body: body.data, thumb: nil, created: rig.date(old))
        await sync.cleanUpIfDue(now: rig.now)
        XCTAssertFalse(rig.store.hasBody(body.sha))
        XCTAssertEqual(rig.store.phase(body.sha), .deleted)
        XCTAssertEqual(rig.store.lastCleanUp, rig.now)
        await sync.waitUntilIdle()
        XCTAssertNil(rig.cloud.records[rig.name(body.sha)])
        XCTAssertEqual(rig.cloud.deletedNames, [rig.name(body.sha)])
        XCTAssertTrue(rig.store.table.cloudDeletes.isEmpty)
        let listsBefore = rig.cloud.calls.filter { $0 == .listNames }.count
        await sync.cleanUpIfDue(now: rig.now + 1_000)
        XCTAssertEqual(rig.cloud.calls.filter { $0 == .listNames }.count, listsBefore, "once a day")
    }

    /// A slow device's page arrives while the clean-up waits on iCloud's list and points at the orphan again: the body
    /// stays on this device and in iCloud.
    func testCleanUpKeepsABodyPointedAtAgainWhileTheListIsOut() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        let old = rig.now - 40 * MediaRig.day
        rig.store.setRow(body.sha, MediaRow(phase: .orphan(since: rig.now - 31 * MediaRig.day, sent: true), use: .photo, ext: "jpg"))
        rig.cloud.simulateRemoteSave(name: rig.name(body.sha), body: body.data, thumb: nil, created: rig.date(old))
        rig.cloud.pause(.listNames)
        let cleaning = Task { await sync.cleanUpIfDue(now: rig.now) }
        try await Self.wait { rig.cloud.isPaused }
        XCTAssertTrue(rig.cloud.isPaused, "the clean-up waits on the list")
        sync.pageArrived(MediaFixtures.page(page, photos: [body.sha]))
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        rig.cloud.resume()
        await cleaning.value
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertTrue(rig.store.hasBody(body.sha))
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)])
        XCTAssertTrue(rig.store.table.cloudDeletes.isEmpty)
    }

    /// An account change while the list is out: nothing is deleted or queued, and the next foreground tries again.
    func testCleanUpStopsWhenTheAccountChangesWhileTheListIsOut() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        let old = rig.now - 40 * MediaRig.day
        rig.store.setRow(body.sha, MediaRow(phase: .orphan(since: rig.now - 31 * MediaRig.day, sent: true), use: .photo, ext: "jpg"))
        rig.cloud.simulateRemoteSave(name: rig.name(body.sha), body: body.data, thumb: nil, created: rig.date(old))
        rig.cloud.pause(.listNames)
        let cleaning = Task { await sync.cleanUpIfDue(now: rig.now) }
        try await Self.wait { rig.cloud.isPaused }
        rig.cloud.simulateAccountChange(status: .available, userName: "_user-b")
        try await Self.wait(seconds: 2) { sync.accountChangesHeard > 0 }
        rig.cloud.resume()
        await cleaning.value
        XCTAssertTrue(rig.store.hasBody(body.sha))
        XCTAssertTrue(rig.store.table.cloudDeletes.isEmpty)
        XCTAssertNil(rig.store.lastCleanUp, "tried again at the next foreground")
        await sync.waitUntilIdle()
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)])
    }

    /// The record of an orphan this device never heard sent is in iCloud (the app ended after the save reached the
    /// server): the four conditions delete it there too, so nothing is left using the quota.
    func testCleanUpDeletesTheRecordOfAnUnsentOrphanFoundInICloud() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try MediaFixtures.writeBody(1, in: rig.folders)
        let old = rig.now - 40 * MediaRig.day
        rig.store.setRow(body.sha, MediaRow(phase: .orphan(since: rig.now - 31 * MediaRig.day, sent: false), use: .photo, ext: "jpg"))
        rig.cloud.simulateRemoteSave(name: rig.name(body.sha), body: body.data, thumb: nil, created: rig.date(old))
        await sync.cleanUpIfDue(now: rig.now)
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .deleted)
        XCTAssertFalse(rig.store.hasBody(body.sha))
        XCTAssertNil(rig.cloud.records[rig.name(body.sha)], "deleted in iCloud too")
        XCTAssertEqual(rig.cloud.deletedNames, [rig.name(body.sha)])
    }

    func testABodyGoneFromICloudIsSentAgain() async throws {
        let rig = MediaRig()
        let sync = rig.start()
        let body = try rig.local(1)
        await sync.scan(pages: [MediaFixtures.page(page, photos: [body.sha])])
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        rig.cloud.simulateRemoteDelete(rig.name(body.sha))
        await sync.cleanUpIfDue(now: rig.now)
        await sync.waitUntilIdle()
        XCTAssertEqual(rig.store.phase(body.sha), .synced)
        XCTAssertNotNil(rig.cloud.records[rig.name(body.sha)], "sent again")
    }

    /// Waits (polling the main actor) until `condition` holds or `seconds` pass.
    private static func wait(seconds: TimeInterval = 10, _ condition: () -> Bool) async throws {
        let deadline = Date().addingTimeInterval(seconds)
        while !condition(), Date() < deadline {
            try await Task.sleep(nanoseconds: 2_000_000)
        }
    }
}
