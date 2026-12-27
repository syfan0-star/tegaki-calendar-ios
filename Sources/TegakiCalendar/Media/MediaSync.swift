import CoreGraphics
import Foundation
import InkModel

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.6, §3.7, §3.11, §3.16; 0q-10〜0q-14, 0q-25, 0q-26, 0q-72): the bodies' sync.
//
// - Sends one body at a time (`local` → `uploading` → `synced`), the record named by its sha256 in the zone
//   `tegaki-media`. 「もうある」 is a success.
// - Fetches in two stages: the thumbnail as soon as a page points at a body this device has not got, the body only when
//   it is opened (the big view, the export, the page's PDF, 「表示するページ」). In Low Data Mode only thumbnails are
//   fetched (a tap on the big view's sentence fetches the body); bodies are still sent.
// - A page often comes before its photo's body. After an empty answer the thumbnail is asked for again after 10, 20, 30
//   and 60 s, 10 min, 1 hour, 6 hours and 1 day (`MediaRules.notFoundWaits`, one timer for the earliest); 「今すぐ同期」,
//   the foreground, a launch and a change of its page ask out of turn, at most once in 10 s for one photo, and leave
//   the waits as they are. iCloud tells nobody that a body came (no subscription for this zone).
// - Talks to iCloud only after its own check of the account (`userRecordName` against the ink engine's account; the
//   engine's own check is private) and stops on `accountChanges`. Never while the ink is out of quota, another account
//   is signed in or iCloud is not used (`MediaRules.maySend`), nor before a pending erase of the zone is done.
// - The scan (launch, after an import, the foreground after 10 minutes) matches every page's items against the table
//   and the files; a page is decoded only when its bytes hold the key text `"img"`.
// - 「全て消す」 deletes the zone and every body on this device; another device's 「全て消す」 (`pageDeleted`) deletes the
//   bodies on this device only. The daily clean-up deletes what nothing has pointed at for 30 days (`MediaRules.mayDelete`).
//
// No CloudKit here (`MediaCloud`); the log lines carry kinds and counts only (§3.16).

/// What `MediaSync` reads from the ink sync (`SyncEngine`, frozen: read, never changed).
@MainActor
struct MediaInkState {
    /// `snapshot.status`.
    var status: () -> SyncStatus
    /// Every page was fetched once: `state.zoneToken != nil` and `snapshot.status == .synced` (§3.7's condition (1)).
    var allPagesImported: () -> Bool
    /// The account the handwriting belongs to (`state.account`), nil while another one waits for the person's answer.
    var account: () -> String?

    static func engine(_ sync: SyncEngine) -> MediaInkState {
        MediaInkState(
            status: { sync.snapshot.status },
            allPagesImported: { sync.state.zoneToken != nil && sync.snapshot.status == .synced },
            account: { sync.state.pendingAccount == nil ? sync.state.account : nil })
    }
}

/// The pages the scan reads: their ids and their JSON (decompressed). Off the main actor.
protocol MediaPageSource: Sendable {
    func pageIds() -> [String]
    func pageJSON(_ pageId: String) -> Data?
}

/// The pages on this device (`InkPageStore`: `ink/<id>.json.lzfse`).
struct InkPageFiles: MediaPageSource {
    let store: InkPageStore

    func pageIds() -> [String] {
        store.allPageIds()
    }

    func pageJSON(_ pageId: String) -> Data? {
        guard let compressed = try? Data(contentsOf: store.url(for: pageId)) else { return nil }
        return try? InkPageCodec.decompress(compressed)
    }
}

/// Pages in memory (`scan(pages:)`).
struct MediaPageList: MediaPageSource {
    let pages: [String: Data]

    init(_ pages: [InkPage]) {
        var out: [String: Data] = [:]
        for page in pages {
            out[page.pageId] = try? InkPageCodec.encode(page)
        }
        self.pages = out
    }

    func pageIds() -> [String] {
        pages.keys.sorted()
    }

    func pageJSON(_ pageId: String) -> Data? {
        pages[pageId]
    }
}

/// The bodies one page points at.
struct MediaPageRefs: Equatable, Sendable {
    var updatedAt: Int
    /// sha256 → what it is used as.
    var uses: [String: MediaUse]
}

/// What started a round.
enum MediaSyncTrigger: Hashable, Sendable {
    /// 「今すぐ同期」.
    case tap
    /// The app came back to the foreground.
    case foreground
    /// The first screen appeared (the full scan).
    case launch
    /// A page arrived or changed, an import, an account's answer.
    case change
    /// A wait of the retry table ended.
    case retry
}

/// Why sending (or fetching) waits (§3.7's table of retries).
enum MediaHold: Equatable, Sendable {
    case none
    /// Until a timer of this many seconds ends (or 「今すぐ同期」, the foreground).
    case wait(TimeInterval)
    /// Until 「今すぐ同期」 or the foreground (also quota and configuration: the daily try is the foreground's).
    case untilSyncNowOrForeground
    /// Until the foreground or the account's answer.
    case untilForeground
}

@MainActor
final class MediaSync {
    /// The foreground scans again after this long (§3.7: 10 minutes).
    static let diffScanAfter: Int64 = 10 * 60 * 1000
    /// The clean-up runs at most once a day.
    static let cleanUpEvery: Int64 = 24 * 60 * 60 * 1000
    /// Thumbnails fetched per operation, records deleted per operation.
    static let fetchBatch = 50
    static let deleteBatch = MediaCloudSchema.deleteBatch
    /// The account could not be asked (offline, the server busy): asked again after this long (s), while something waits for it.
    static let accountAgainAfter: TimeInterval = 60
    /// The network is back: this long (s) until what it stopped goes on (as `ForegroundPacer`'s).
    static let networkSettle: TimeInterval = 2
    /// The key text the scan looks for before decoding a page: `"img"`, quotes included (5 bytes, §3.7).
    nonisolated static let itemKey = Data("\"img\"".utf8)

    /// The sync the app uses: CloudKit when the ink engine uses it, the fake under `--no-icloud`; inert in the screenshot
    /// mode and the XCTest host (like `SyncEngine.shared`).
    static let shared: MediaSync = {
        let store = MediaStore.shared
        let inert = ScreenshotMode.isActive || SyncEngine.isTestHost
        let cloud: any MediaCloud = SyncEngine.usesCloudKit ? CloudKitMediaCloud() : InMemoryMediaCloud()
        let watch = NetworkWatch()
        let sync = MediaSync(cloud: cloud, store: store, ink: .engine(SyncEngine.shared), network: { watch.current },
                             pages: InkPageFiles(store: InkPageStore()), inert: inert)
        watch.onChange = { [weak sync] in sync?.networkChanged($0) }
        if !inert { watch.start() }
        return sync
    }()

    let cloud: any MediaCloud
    let store: MediaStore
    /// True in the screenshot mode and the XCTest host: nothing is sent, fetched or scanned.
    let inert: Bool
    private let ink: MediaInkState
    private let network: () -> NetworkState?
    private let pages: (any MediaPageSource)?
    private let clock: () -> Int64
    private let sleeper: @Sendable (TimeInterval) async -> Void

    private(set) var sendHold: MediaHold = .none
    private(set) var fetchHold: MediaHold = .none
    /// Every wait the retry table started, in seconds, in order (the tests read it).
    private(set) var waits: [TimeInterval] = []
    /// The last scan: when (ms), the pages decoded, the pages read.
    private(set) var lastScanAt: Int64?
    private(set) var lastScanDecodes = 0
    private(set) var lastScanPages = 0
    private(set) var scanCount = 0
    /// `accountChanges` heard (the tests wait for it).
    private(set) var accountChangesHeard = 0

    private var sendAttempt = 0
    private var sendErrorKey: String?
    private var fetchAttempt = 0
    private var fetchErrorKey: String?
    /// Bumped by every account change: a round that sees it change stops.
    private var epoch = 0
    /// Bumped by 「全て消す」 on this device: a clean-up, send or fetch that was out when it ran and sees it change stops
    /// (nothing of before the erase is deleted, saved, stored or queued after it).
    private var eraseGeneration = 0
    private var confirmed: (epoch: Int, name: String)?
    private var refsByPage: [String: MediaPageRefs] = [:]
    private var firstScanDone = false
    private var lastScanMaxUpdatedAt: Int?
    /// Bumped by every page change heard (`pageArrived`, `pageEdited`, `pageDeleted`); `pageChangedAt[pageId]` is its value
    /// at that page's last change. A scan's read may be older than a change heard while it ran: for those pages the scan
    /// keeps what was heard (`applyScan`).
    private var pageChangeCount = 0
    private var pageChangedAt: [String: Int] = [:]
    /// Each scan's number, and the newest one applied: an older scan that ends after a newer one is dropped.
    private var scanSerial = 0
    private var appliedScanSerial = 0
    /// What the last page change took off its page (the empty page `SyncEngine` gives `onRemoteUpdate` right before
    /// `onRemoteDelete`): `pageDeleted` of that page counts those bodies too.
    private var lastDropped: (pageId: String, shas: Set<String>)?
    /// Another device's 「全て消す」 heard before the first scan: the bodies its pages pointed at. The first scan that read
    /// every page removes from this device the ones no page points at.
    private var erasedBeforeScan: Set<String> = []
    private var sendingSha: String?
    private(set) var running = false
    private var pendingTriggers: Set<MediaSyncTrigger> = []
    private var idleWaiters: [CheckedContinuation<Void, Never>] = []
    private(set) var wakeTasks: [String: Task<Void, Never>] = [:]
    private var accountTask: Task<Void, Never>?
    /// Shas `MediaStore.image` reported missing since the last scan (one round each, not one per draw).
    private var askedForPicture: Set<String> = []
    /// When iCloud last answered 「not here」 for a sha (ms), in this process (`MediaRules.mayAskAgain`).
    private var lastEmptyAt: [String: Int64] = [:]
    /// Waiting bodies the next round that fetches asks for out of turn: their page arrived again or changed, or the last
    /// question about them ended with an error.
    private var askSoon: Set<String> = []
    /// Of `askSoon`, what came within 10 s of an empty answer: asked for when those are over (`askAgainLater`), the first of
    /// them the one answered at `askLaterFrom`.
    private var askLater: Set<String> = []
    private var askLaterFrom: Int64 = 0
    /// What asked for a round while the account could not be checked: the next round that can answers it too.
    private var unanswered: Set<MediaSyncTrigger> = []
    /// What asked for a round since the one that runs began, and the fetch beside its send (`fetchBesideTheSend`).
    private var besideTriggers: Set<MediaSyncTrigger> = []
    private var besideFetch: Task<Void, Never>?
    /// The network as the watch last told it.
    private var networkReachable: Bool?
    /// The `nextFetchAt` the fetch timer was last started for, and how many times (`scheduleNextFetch`).
    private var fetchTimer: (at: Int64, starts: Int)?

    init(cloud: any MediaCloud, store: MediaStore, ink: MediaInkState, network: @escaping () -> NetworkState? = { nil },
         pages: (any MediaPageSource)? = nil, inert: Bool = false,
         clock: @escaping () -> Int64 = { Int64((Date().timeIntervalSince1970 * 1000).rounded()) },
         sleeper: @escaping @Sendable (TimeInterval) async -> Void = { seconds in
             try? await Task.sleep(nanoseconds: UInt64(max(seconds, 0) * 1_000_000_000))
         }) {
        self.cloud = cloud
        self.store = store
        self.ink = ink
        self.network = network
        self.pages = pages
        self.inert = inert
        self.clock = clock
        self.sleeper = sleeper
        guard !inert else { return }
        store.onMissing = { [weak self] sha in self?.pictureMissing(sha) }
        store.bodyFetcher = { [weak self] sha in await self?.fetchBody(sha: sha, userAsked: false) ?? false }
        let changes = cloud.accountChanges
        accountTask = Task { [weak self] in
            for await _ in changes {
                _ = self // MUTATION RI-10: accountChanges is not heard
            }
        }
    }

    deinit {
        accountTask?.cancel()
    }

    // MARK: - The entrances (§2.1; the screen wires them, role G)

    /// A page arrived from iCloud (`SyncEngine.onRemoteUpdate`), so the network is there.
    func pageArrived(_ page: InkPage) {
        guard !inert else { return }
        let goesOn = networkWorks()
        pageChanged(page)
        if goesOn { kick(.retry) }
    }

    /// A page changed on this device (an item added, moved, deleted, ↶).
    func pageEdited(_ page: InkPage) {
        pageChanged(page)
    }

    /// Another device's 「全て消す」 deleted this page (`SyncEngine.onRemoteDelete`): the bodies no page points at any more
    /// are deleted from this device at once; iCloud is not touched (the clean-up's four conditions delete what is left
    /// there, §3.7). The bodies the page pointed at are the ones known for it, and the ones the change just before took off
    /// it (`SyncEngine` gives `onRemoteUpdate` the empty page right before `onRemoteDelete`). Before the first scan not every
    /// page is known: the first scan decides (`erasedBeforeScan`).
    func pageDeleted(_ pageId: String) {
        guard !inert else { return }
        notePageChange(pageId)
        var shas = Set<String>()
        if let old = refsByPage.removeValue(forKey: pageId) { shas.formUnion(old.uses.keys) }
        if let dropped = lastDropped, dropped.pageId == pageId { shas.formUnion(dropped.shas) }
        lastDropped = nil
        guard !shas.isEmpty else { return }
        guard firstScanDone else {
            erasedBeforeScan.formUnion(shas)
            return
        }
        let gone = shas.filter { !isReferenced($0) }.sorted()
        guard !gone.isEmpty else { return }
        removeFromThisDevice(gone, at: clock()); store.queueCloudDeletes(gone) // MUTATION RI-31: from iCloud too
        log("media remote erase \(gone.count) local")
    }

    /// The network watch's news. Back again: what the network stopped goes on by itself, also when the retry table has given up
    /// (a tunnel of a few minutes with the app open), and what could not be asked is asked.
    func networkChanged(_ state: NetworkState) {
        guard !inert else { return }
        let before = networkReachable
        networkReachable = state.reachable
        if !state.reachable {
            cancelWake("network")
        } else if before == false {
            scheduleWake("network", after: MediaSync.networkSettle)
        }
    }

    /// The full scan of `pages` (the tests, a caller that has the pages in memory).
    func scan(pages: [InkPage]) async {
        await scan(source: MediaPageList(pages), full: true)
    }

    /// The scan (§3.7): every page (`full`) or only the pages changed since the last scan. The pages are read off the main
    /// actor; a page changed while they are read keeps what was heard (`applyScan`), and a scan that ends after a newer one
    /// (or after 「全て消す」) is dropped.
    func scan(source: any MediaPageSource, full: Bool) async {
        guard !inert else { return }
        scanSerial += 1
        let serial = scanSerial
        let heard = pageChangeCount
        let known = refsByPage
        let lastMax = lastScanMaxUpdatedAt
        let everything = full || !firstScanDone
        let read = await Task.detached(priority: .utility) {
            MediaSync.readPages(source, known: known, lastMax: lastMax, full: everything)
        }.value
        guard serial > appliedScanSerial else {
            log("media scan dropped")
            return
        }
        appliedScanSerial = serial
        _ = (read, heard) // MUTATION RI-29: the scan takes nothing in
    }

    /// The full scan after a JSON import (`SyncEngine.importPages`) or a restore.
    func scanAfterImport() async {
        guard let pages else { return }
        await scan(source: pages, full: true)
    }

    /// A round: 「今すぐ同期」 (`.tap`), the foreground, the first screen. Waits in the retry table are released (the
    /// foreground and the first screen release every wait), the scan runs when it is due, the clean-up on the foreground,
    /// then the queue. Returns when the round is done (call it from a task).
    func syncNow(_ trigger: MediaSyncTrigger = .tap) async {
        guard !inert else { return }
        release(for: trigger)
        let now = clock()
        if trigger == .launch || (trigger == .foreground && (lastScanAt.map { now - $0 >= MediaSync.diffScanAfter } ?? true)),
           let pages {
            await scan(source: pages, full: trigger == .launch || lastScanAt == nil)
        }
        if trigger == .foreground || trigger == .launch {
            await cleanUpIfDue(now: now)
        }
        kick(trigger)
        await waitUntilIdle()
    }

    /// 「全て消す」 on this device (§3.7, §3.11): every body, thumbnail and row here, and the zone in iCloud. When the zone
    /// cannot be deleted now, `pendingZoneErase` stays and the next round deletes it before anything is sent. Throws when
    /// iCloud (or a file here) could not be erased; the bodies here are erased in any case.
    func eraseEverything() async throws {
        eraseGeneration += 1
        let usesICloud = !inert && !MediaSync.isLocalOnly(ink.status())
        // MUTATION RI-37: no pendingZoneErase is kept
        var localError: Error?
        do { try store.eraseAll() } catch { localError = error }
        store.clearCloudDeletes()
        refsByPage = [:]
        appliedScanSerial = scanSerial // a scan in flight read the pages before the erase
        lastDropped = nil
        erasedBeforeScan = []
        forgetEmptyAnswers()
        resetHolds()
        if usesICloud {
            guard await accountConfirmed() else {
                log("media erase zone waits")
                throw CloudError.notAuthenticated
            }
            do {
                // MUTATION RI-11: the zone is not deleted
                store.pendingZoneErase = false
                log("media erase zone ok")
            } catch {
                log("media erase zone failed \(MediaSync.logWord(error))")
                throw error
            }
        }
        if let localError { throw localError }
    }

    /// 「全て消す」's order (§3.11): the handwriting first, then the bodies, which are erased even when the handwriting's
    /// erase threw. Returns both errors (the screen shows `toast.eraseCloudFailed` for either).
    static func eraseAll(ink inkErase: () async throws -> Void, media: MediaSync) async -> (ink: Error?, media: Error?) {
        var inkError: Error?
        do { try await inkErase() } catch { inkError = error }
        var mediaError: Error?
        do { try await media.eraseEverything() } catch { mediaError = error }
        return (inkError, mediaError)
    }

    /// The person's answer to the account question (the ink engine's question; the screen calls this after it): keep →
    /// every body here is sent to the new account; clear → every body here is deleted (iCloud is not touched).
    func accountAnswered(keep: Bool) async {
        guard !inert else { return }
        epoch += 1
        confirmed = nil
        store.account = nil
        store.pendingZoneErase = false
        store.clearCloudDeletes()
        store.quotaFull = false
        resetHolds()
        store.savingOnce {
            for sha in Array(store.table.rows.keys) {
                if store.apply(keep ? .accountKept : .accountCleared, to: sha) == .deleted {
                    store.removeFiles(sha)
                }
            }
            // The answers so far were the other account's.
            store.forgetEmptyAnswers()
        }
        forgetEmptyAnswers()
        log("media account \(keep ? "kept" : "cleared")")
        if keep {
            kick(.change)
            await waitUntilIdle()
        } else {
            try? store.eraseAll()
        }
    }

    /// The daily clean-up (§3.7): orphans that may be deleted (`MediaRules.mayDelete`) leave this device, and the ones in
    /// iCloud are queued to be deleted there; a body iCloud lost while a page points at it is sent again.
    ///
    /// The list of iCloud's records is awaited, and meanwhile a page may arrive and point at an orphan again, the account
    /// may change or 「全て消す」 may run: after the awaits the clean-up stops on an account change or an erase (the next
    /// foreground tries again), and it deletes only a body that was an orphan before the awaits and still is the same
    /// orphan in the table now.
    func cleanUpIfDue(now: Int64) async {
        guard !inert else { return }
        if let last = store.lastCleanUp, now - last < MediaSync.cleanUpEvery { return }
        let usesICloud = !MediaSync.isLocalOnly(ink.status())
        let startEpoch = epoch
        let startErase = eraseGeneration
        let before = store.table.rows
        let needsList = usesICloud && before.values.contains { $0.isOrphan || $0.phase == .synced }
        var created: [String: Int64] = [:]
        var listed = false
        var confirmedNow = false
        if needsList {
            confirmedNow = await accountConfirmed()
            if confirmedNow {
                do {
                    for entry in try await cloud.listNames() {
                        if let sha = MediaCloudSchema.sha(recordName: entry.name) {
                            created[sha] = Int64((entry.created.timeIntervalSince1970 * 1000).rounded())
                        }
                    }
                    listed = true
                } catch CloudError.zoneMissing {
                    listed = true
                } catch {
                    log("media cleanup list failed \(MediaSync.logWord(error))")
                }
            }
        }
        guard epoch == startEpoch, eraseGeneration == startErase else {
            // The account changed or 「全て消す」 ran while the list was out: nothing is deleted or queued with it.
            log("media cleanup stopped")
            return
        }
        let allImported = ink.allPagesImported()
        var deleted = 0
        var queued: [String] = []
        for (sha, old) in before {
            // Only the same orphan as before the awaits (a page that arrived meanwhile made it `synced` or `local` again).
            guard case .orphan(let since, let sent) = old.phase, let row = store.row(sha), row.phase == old.phase else { continue }
            var phase = row.phase
            if usesICloud, listed {
                if sent, created[sha] == nil {
                    // Not in iCloud (never reached it, or the zone was erased): only this device holds it.
                    phase = .orphan(since: since, sent: false)
                } else if !sent, created[sha] != nil {
                    // The record is in iCloud although this device never heard the save end (the app ended in
                    // between): the four conditions decide, and the record is deleted there too.
                    phase = .orphan(since: since, sent: true)
                }
            }
            guard MediaRules.mayDelete(phase, now: now, allPagesImported: allImported, serverCreated: created[sha],
                                       accountConfirmed: confirmedNow, usesICloud: usesICloud) else { continue }
            if case .orphan(_, true) = phase, usesICloud { queued.append(sha) }
            store.apply(.cleanedUp, to: sha)
            store.removeFiles(sha)
            deleted += 1
        }
        if !queued.isEmpty { store.queueCloudDeletes(queued) }
        if listed {
            for (sha, old) in before where old.phase == .synced && created[sha] == nil && store.phase(sha) == .synced {
                store.apply(.remoteGone, to: sha)
            }
        }
        if !needsList || listed { store.lastCleanUp = now }
        if deleted > 0 { log("media cleanup \(deleted) deleted \(queued.count) queued") }
        kick(.change)
    }

    /// Fetches the body of `sha` (the big view, the export, the page's PDF, 「表示するページ」), also while the thumbnail's next
    /// try is far away. In Low Data Mode only when the person asked (`userAsked`: the tap on 「低データモードのため…」). True
    /// when the body is here.
    @discardableResult
    func fetchBody(sha: String, userAsked: Bool) async -> Bool {
        if store.hasBody(sha) { return true }
        guard !inert, MediaCloudSchema.isSha256(sha) else { return false }
        let status = ink.status()
        guard !MediaSync.isLocalOnly(status), MediaRules.mayFetch(inkStatus: status) else { return false }
        // MUTATION RI-25: Low Data Mode fetches the bodies
        let start = epoch
        let erase = eraseGeneration
        guard await accountConfirmed() else { return false }
        let name = MediaCloudSchema.recordName(sha: sha)
        let hadThumb = store.hasThumb(sha)
        do {
            let got: [String: MediaRecord]
            do {
                got = try await cloud.fetch(names: [name], thumbOnly: false, into: store.folders.incoming)
            } catch CloudError.zoneMissing {
                got = [:] // no zone, so no record (as in `fetchThumbs`)
            }
            guard epoch == start, eraseGeneration == erase else {
                // 「全て消す」 or an account change while the fetch was out: nothing of it is kept.
                MediaSync.discard(got.values)
                return false
            }
            guard let record = got[name], let body = record.body else {
                MediaSync.discard(got.values)
                if !hadThumb, store.hasThumb(sha) {
                    // A round found it while this question was out: iCloud has it now.
                    return await fetchBody(sha: sha, userAsked: userAsked)
                }
                noteNotInCloud(sha, opened: true, now: clock())
                scheduleNextFetch()
                return false
            }
            guard await MediaSync.matches(body, sha: sha) else {
                MediaSync.discard([record])
                log("media fetch 1 body mismatch")
                return false
            }
            guard epoch == start, eraseGeneration == erase else {
                MediaSync.discard([record])
                return false
            }
            if store.row(sha) == nil {
                store.apply(.referenced, to: sha, use: record.kind == MediaCloudSchema.pdfKind ? .pdf : .photo)
            }
            try store.storeBody(from: body, sha: sha)
            if let thumb = record.thumb {
                if store.hasThumb(sha) { try? FileManager.default.removeItem(at: thumb) } else { try? store.storeThumb(from: thumb, sha: sha) }
            }
            takeSizes(record, into: sha, fetchedNow: true)
            store.apply(.bodyArrived, to: sha)
            log("media fetch 1 \(record.kind) body \(record.bytes) B ok")
            return store.hasBody(sha)
        } catch {
            log("media fetch 1 body failed \(MediaSync.logWord(error))")
            return false
        }
    }

    /// Low Data Mode: the big view says 「低データモードのため、元の写真を取っていません」 and fetches on a tap.
    var lowDataHoldsBodies: Bool {
        network()?.constrained == true
    }

    /// Waits until no round is running (`includingWakes`: also until the retry timers have ended; tests only).
    func waitUntilIdle(includingWakes: Bool = false) async {
        while running || (includingWakes && !wakeTasks.isEmpty) {
            await withCheckedContinuation { idleWaiters.append($0) }
        }
    }

    /// A round as a retry timer starts it (the tests use it to step through the table).
    func wakeForRetry() async {
        kick(.retry)
        await waitUntilIdle()
    }

    // MARK: - The scan

    /// What a scan read.
    struct ScanRead: Sendable {
        var refs: [String: MediaPageRefs]
        var decoded: Int
        /// Listed pages whose bytes could not be read or decoded (their known refs are kept in `refs`).
        var failed: Set<String>
    }

    /// Reads the pages (off the main actor): a page is decoded only when its bytes hold `"img"`; a diff scan reuses what
    /// it knew of the pages not newer than `lastMax`. A page that cannot be read or decoded keeps what was known of it and
    /// is named in `failed` (it may still point at bodies another device's copy shows).
    nonisolated static func readPages(_ source: any MediaPageSource, known: [String: MediaPageRefs], lastMax: Int?,
                                      full: Bool) -> ScanRead {
        var refs: [String: MediaPageRefs] = [:]
        var decoded = 0
        var failed: Set<String> = []
        for id in source.pageIds() {
            guard let json = source.pageJSON(id) else {
                failed.insert(id)
                refs[id] = known[id]
                continue
            }
            let updatedAt = MediaSync.updatedAt(in: json)
            guard mayHoldItems(json) else {
                refs[id] = MediaPageRefs(updatedAt: updatedAt ?? 0, uses: [:])
                continue
            }
            if !full, let old = known[id], let updatedAt, let lastMax, updatedAt <= lastMax {
                refs[id] = old
                continue
            }
            guard let page = try? itemsPage(json) else {
                failed.insert(id)
                refs[id] = known[id]
                continue
            }
            decoded += 1
            refs[id] = MediaPageRefs(updatedAt: page.updatedAt, uses: uses(in: page))
        }
        return ScanRead(refs: refs, decoded: decoded, failed: failed)
    }

    /// The page as `InkPageCodec.decode` reads it, without the strokes this app draws: the scan asks for the items alone, and
    /// two thirds of its time went into the values of the points of a page's handwriting. A page in which leaving them out could
    /// change what is read of the items (two entries of one id, more entries than a page keeps, `strokes` as a list), or that is
    /// no page, is read whole.
    nonisolated static func itemsPage(_ json: Data) throws -> InkPage {
        let light = autoreleasepool { withoutDrawnStrokes(json) }
        return try InkPageCodec.decode(light ?? json)
    }

    private nonisolated static func withoutDrawnStrokes(_ json: Data) -> Data? {
        guard let page = (try? JSONSerialization.jsonObject(with: json)) as? NSDictionary,
              let entries = page["strokes"] as? NSDictionary, entries.count <= InkPage.maxStrokes else { return nil }
        var ids: Set<String> = []
        let kept = NSMutableDictionary()
        for (key, value) in entries {
            guard let key = key as? String, let entry = value as? NSDictionary else { continue } // not a stroke, nor an item
            let id = (entry["id"] as? String).flatMap { InkStroke.isValidId($0) ? $0 : nil } ?? key
            ids.insert(id) // MUTATION RI-89
            if let tool = entry["tool"] as? String, InkTool(rawValue: tool) == nil { kept[key] = entry }
        }
        let light = NSMutableDictionary(dictionary: page)
        light["strokes"] = kept
        guard JSONSerialization.isValidJSONObject(light) else { return nil }
        return try? JSONSerialization.data(withJSONObject: light)
    }

    /// True when the page's JSON may hold an item: the 5 bytes `"img"` are in it (whatever the writer's spaces).
    nonisolated static func mayHoldItems(_ json: Data) -> Bool {
        json.range(of: itemKey) != nil
    }

    /// The page's `updatedAt` read from its bytes without decoding (nil when it is not found). The last occurrence of the
    /// key: the writer sorts the keys, so the page's own comes after `strokes` (an item's key of the same name comes first).
    nonisolated static func updatedAt(in json: Data) -> Int? {
        guard let key = json.range(of: Data("\"updatedAt\"".utf8), options: .backwards) else { return nil }
        var index = key.upperBound
        func skipSpaces() {
            while index < json.endIndex, [0x20, 0x09, 0x0A, 0x0D].contains(json[index]) { index += 1 }
        }
        skipSpaces()
        guard index < json.endIndex, json[index] == 0x3A else { return nil }
        index += 1
        skipSpaces()
        var value = 0
        var digits = 0
        while index < json.endIndex, (0x30...0x39).contains(json[index]), digits < 18 {
            value = value * 10 + Int(json[index] - 0x30)
            digits += 1
            index += 1
        }
        return digits > 0 ? value : nil
    }

    /// The bodies the page's items point at: a photo's `img`, a PDF's `img` (the page picture) and `doc` (the original).
    nonisolated static func uses(in page: InkPage) -> [String: MediaUse] {
        var out: [String: MediaUse] = [:]
        for item in PaperItems.items(in: page) {
            switch item.kind {
            case .photo:
                if let img = item.img, MediaCloudSchema.isSha256(img) { out[img] = .photo }
            case .pdf:
                if let img = item.img, MediaCloudSchema.isSha256(img) { out[img] = .pdfPage }
                if let doc = item.doc, MediaCloudSchema.isSha256(doc) { out[doc] = .pdf }
            case .text:
                break
            }
        }
        return out
    }

    /// Takes in a scan's read. A page changed while the read ran (after `heardBefore`) keeps what was heard: its entry now,
    /// or none when it was deleted. When a page could not be read, nothing is marked unreferenced in this scan (the bodies
    /// that page points at are not known) and the erase heard before the first scan waits for a scan that read every page.
    private func applyScan(_ read: ScanRead, heardBefore: Int) {
        var refs = read.refs
        for (pageId, change) in pageChangedAt where change > heardBefore {
            refs[pageId] = refsByPage[pageId]
        }
        refsByPage = refs
        firstScanDone = true
        lastScanAt = clock()
        lastScanDecodes = read.decoded
        lastScanPages = refs.count
        lastScanMaxUpdatedAt = refs.values.map(\.updatedAt).max()
        scanCount += 1
        askedForPicture = []
        let all = allUses()
        for (sha, use) in all.sorted(by: { $0.key < $1.key }) {
            reconcile(sha, use: use)
        }
        if read.failed.isEmpty {
            markUnreferenced(Set(store.table.rows.keys).subtracting(all.keys))
            if !erasedBeforeScan.isEmpty {
                let erased = erasedBeforeScan.filter { !isReferenced($0) }.sorted()
                erasedBeforeScan = []
                if !erased.isEmpty {
                    removeFromThisDevice(erased, at: clock())
                    log("media remote erase \(erased.count) local")
                }
            }
        } else {
            log("media scan \(read.failed.count) unreadable")
        }
        log("media scan \(refs.count) pages \(read.decoded) decoded \(all.count) bodies")
        kick(.change)
    }

    /// One body a page points at, against the table and the files (§3.7's rows 「走査」).
    private func reconcile(_ sha: String, use: MediaUse) {
        let body = store.hasBody(sha)
        guard let row = store.row(sha) else {
            store.apply(body ? .scanFoundBody : .referenced, to: sha, use: use)
            return
        }
        if row.use != use { store.setUse(use, for: sha) }
        switch row.phase {
        case .synced:
            if !body { store.apply(.scanFoundMissing, to: sha) }
        case .uploading:
            if sendingSha != sha { store.apply(.scanFoundUploading, to: sha) }
        case .missing:
            if body { store.apply(.scanFoundBody, to: sha) }
        case .orphan:
            store.apply(.referenced, to: sha)
        case .local, .deleted:
            break
        }
    }

    private func pageChanged(_ page: InkPage) {
        guard !inert else { return }
        notePageChange(page.pageId)
        let uses = MediaSync.uses(in: page)
        let old = refsByPage[page.pageId]?.uses ?? [:]
        refsByPage[page.pageId] = MediaPageRefs(updatedAt: page.updatedAt, uses: uses)
        let dropped = Set(old.keys).subtracting(uses.keys)
        lastDropped = dropped.isEmpty ? nil : (page.pageId, dropped)
        for (sha, use) in uses.sorted(by: { $0.key < $1.key }) {
            if let row = store.row(sha) {
                if row.isOrphan { store.apply(.referenced, to: sha) }
                // MUTATION RI-67: the page again asks for nothing
            } else {
                store.apply(.referenced, to: sha, use: use)
            }
        }
        markUnreferenced(dropped)
        kick(.change)
    }

    private func notePageChange(_ pageId: String) {
        pageChangeCount += 1
        pageChangedAt[pageId] = pageChangeCount
    }

    /// No page points at these any more: counted only once every page is known (after the first scan, and every page
    /// fetched, or iCloud not used).
    private func markUnreferenced(_ shas: Set<String>) {
        guard firstScanDone, !shas.isEmpty else { return }
        guard ink.allPagesImported() || MediaSync.isLocalOnly(ink.status()) else { return }
        let now = clock()
        for sha in shas.sorted() where !isReferenced(sha) {
            guard let row = store.row(sha), !row.isOrphan else { continue }
            store.apply(.unreferenced(at: now), to: sha)
        }
    }

    private func isReferenced(_ sha: String) -> Bool {
        refsByPage.values.contains { $0.uses[sha] != nil }
    }

    private func allUses() -> [String: MediaUse] {
        var out: [String: MediaUse] = [:]
        for refs in refsByPage.values {
            out.merge(refs.uses) { first, _ in first }
        }
        return out
    }

    /// Another device's erase: off this device now (`orphan(sent: true)` keeps the row for the clean-up), iCloud untouched.
    private func removeFromThisDevice(_ shas: [String], at now: Int64) {
        for sha in shas {
            store.apply(.remoteErase(at: now), to: sha)
            store.removeFiles(sha)
        }
    }

    /// `MediaStore.image` met a sha with neither body nor thumbnail: to the fetch queue.
    private func pictureMissing(_ sha: String) {
        guard MediaCloudSchema.isSha256(sha), !askedForPicture.contains(sha) else { return }
        askedForPicture.insert(sha)
        if store.row(sha) == nil {
            store.apply(.referenced, to: sha, use: .photo)
        }
        kick(.change)
    }

    // MARK: - The account

    /// `MediaSync`'s own check (0q-12): iCloud is available and its user is the ink engine's account, and the bodies here
    /// belong to it. Kept until the next account change.
    private func accountConfirmed() async -> Bool {
        let start = epoch
        guard let inkAccount = ink.account() else { return false }
        if let confirmed, confirmed.epoch == epoch, confirmed.name == inkAccount { return true }
        do {
            guard try await cloud.accountStatus() == .available else { return false }
            let name = try await cloud.userRecordName()
            _ = inkAccount // MUTATION RI-10: no own check of the account
            guard epoch == start else { return false }
            if let owner = store.account, owner != name {
                // The bodies here were sent to another account: wait for the person's answer (`accountAnswered`).
                log("media account waits")
                return false
            }
            if store.account == nil { store.account = name }
            confirmed = (epoch, name)
            return true
        } catch {
            // No answer: nothing else would ask again before the next foreground, 「今すぐ同期」 or page.
            if false, hasWork, wakeTasks["account"] == nil { scheduleWake("account", after: MediaSync.accountAgainAfter) } // MUTATION RI-77
            log("media account unknown \(MediaSync.logWord(error))")
            return false
        }
    }

    /// Something waits for iCloud: a body to send, a photo to fetch, a deletion.
    private var hasWork: Bool {
        store.pendingZoneErase || !store.table.cloudDeletes.isEmpty || !waitingRows().isEmpty
            || store.table.rows.values.contains { $0.phase == .local || $0.phase == .uploading }
    }

    private func accountChanged() {
        accountChangesHeard += 1
        epoch += 1
        confirmed = nil
        log("media account changed")
        kick(.change)
    }

    // MARK: - The round

    private func kick(_ trigger: MediaSyncTrigger) {
        guard !inert else { return }
        pendingTriggers.insert(trigger)
        guard !running else {
            besideTriggers.insert(trigger)
            fetchBesideTheSend()
            return
        }
        running = true
        Task { [weak self] in
            await self?.drain()
        }
    }

    private func drain() async {
        while !pendingTriggers.isEmpty {
            let triggers = pendingTriggers
            pendingTriggers = []
            besideTriggers = []
            await round(triggers)
        }
        running = false
        resumeWaiters()
    }

    private func resumeWaiters() {
        let waiters = idleWaiters
        idleWaiters = []
        for waiter in waiters { waiter.resume() }
    }

    private func round(_ asking: Set<MediaSyncTrigger>) async {
        guard !MediaSync.isLocalOnly(ink.status()) else { return }
        let start = epoch
        let erase = eraseGeneration
        guard await accountConfirmed(), epoch == start else {
            unanswered.formUnion(asking)
            return
        }
        let triggers = asking.union(unanswered)
        unanswered = []
        if store.pendingZoneErase {
            do {
                try await cloud.deleteZone()
                store.pendingZoneErase = false
                log("media erase zone ok")
            } catch {
                log("media erase zone failed \(MediaSync.logWord(error))")
                return
            }
        }
        await deleteQueued(start)
        // The small pictures first: a body on its way (a PDF of 20 MB) takes minutes on a slow line.
        if fetchHold == .none { await fetchThumbs(triggers, start, erase) }
        if sendHold == .none { await sendLocal(start, erase) }
        await besideFetch?.value
    }

    /// While a body is on its way, what asks for a round (a page that arrived, a planned try, 「今すぐ同期」) gets its thumbnails
    /// beside the send; the round after it does the rest.
    private func fetchBesideTheSend() {
        guard sendingSha == "", besideFetch == nil, !besideTriggers.isEmpty else { return } // MUTATION RI-76
        besideFetch = Task { [weak self] in
            while let self, !self.besideTriggers.isEmpty {
                let triggers = self.besideTriggers
                self.besideTriggers = []
                let start = self.epoch
                let erase = self.eraseGeneration
                guard await self.accountConfirmed(), self.epoch == start, self.eraseGeneration == erase,
                      !self.store.pendingZoneErase, self.fetchHold == .none else { continue }
                // Answered here: the round after the send only looks what is due then.
                self.pendingTriggers.subtract(triggers)
                self.pendingTriggers.insert(.retry)
                await self.fetchThumbs(triggers, start, erase)
            }
            self?.besideFetch = nil
        }
    }

    /// The records the clean-up queued, 200 per operation.
    private func deleteQueued(_ start: Int) async {
        while epoch == start, !store.table.cloudDeletes.isEmpty {
            let batch = Array(store.table.cloudDeletes.prefix(MediaSync.deleteBatch))
            do {
                try await cloud.delete(names: batch.map(MediaCloudSchema.recordName(sha:)))
            } catch CloudError.zoneMissing {
                // Nothing there.
            } catch {
                log("media delete \(batch.count) failed \(MediaSync.logWord(error))")
                return
            }
            store.dequeueCloudDeletes(batch)
            log("media delete \(batch.count) ok")
        }
    }

    private func sendLocal(_ start: Int, _ erase: Int) async {
        while epoch == start, eraseGeneration == erase, sendHold == .none,
              MediaRules.maySend(inkStatus: ink.status(), pendingZoneErase: store.pendingZoneErase) {
            // Read again after each one: a photo pasted while a PDF is on its way goes before the next PDF.
            let queue = store.table.rows.filter { $0.value.phase == .local && store.hasBody($0.key) }
            guard let sha = MediaRules.nextToSend(queue.mapValues(\.use)) else { return }
            guard await sendOne(sha, start, erase) else { return }
        }
    }

    /// Sends one body; false when the queue has to wait (the hold is set) or the round has to stop (an account change,
    /// 「全て消す」: `stillSending`).
    private func sendOne(_ sha: String, _ start: Int, _ erase: Int) async -> Bool {
        guard store.row(sha) != nil, let body = store.bodyURL(sha) else { return true }
        if !store.hasThumb(sha) {
            let folders = store.folders
            _ = await PictureWork.run {
                PhotoImport.remakeThumb(sha: sha, bodyURL: body, folders: folders)
            }
        }
        guard stillSending(sha, start, erase), var row = store.row(sha) else { return false }
        if row.bytes == 0, let bytes = try? MediaStore.byteCount(body) {
            // A row the scan or a page made before the size was known: the record carries the real size.
            row.bytes = bytes
            store.setRow(sha, row)
        }
        let record = MediaRecord(name: MediaCloudSchema.recordName(sha: sha), kind: row.use.kind, bytes: row.bytes,
                                 w: row.w, h: row.h, pages: row.pages, body: body, thumb: store.thumbURL(sha),
                                 app: MediaCloudSchema.appString)
        store.apply(.sendStarted, to: sha)
        sendingSha = sha
        defer { sendingSha = nil }
        fetchBesideTheSend()
        var zoneMade = false
        while true {
            do {
                try await cloud.save(record)
                succeeded(sha, record)
                return true
            } catch CloudError.serverRecordChanged {
                // 「もうある」 (§3.6).
                succeeded(sha, record)
                return true
            } catch {
                let cloudError = MediaSync.cloudError(error)
                guard stillSending(sha, start, erase) else {
                    // 「全て消す」 (or an account change) while the save was out: the zone is never made again for it,
                    // so nothing of before the erase is left in iCloud.
                    store.apply(.sendFailed(cloudError), to: sha)
                    log("media send 1 \(record.kind) stopped")
                    return false
                }
                let retry = decide(cloudError, attempt: &sendAttempt, key: &sendErrorKey)
                if retry == .ensureZoneThenRetry, !zoneMade {
                    zoneMade = true
                    do {
                        try await cloud.ensureZone()
                        guard stillSending(sha, start, erase) else {
                            store.apply(.sendFailed(cloudError), to: sha)
                            log("media send 1 \(record.kind) stopped")
                            return false
                        }
                        continue
                    } catch {
                        let zoneError = MediaSync.cloudError(error)
                        store.apply(.sendFailed(zoneError), to: sha)
                        hold(decide(zoneError, attempt: &sendAttempt, key: &sendErrorKey), send: true)
                        return false
                    }
                }
                store.apply(.sendFailed(cloudError), to: sha)
                if cloudError == .quotaExceeded { store.quotaFull = true }
                hold(retry == .ensureZoneThenRetry ? .onForegroundOrSyncNow : retry, send: true)
                log("media send 1 \(record.kind) failed \(MediaSync.logWord(cloudError))")
                return false
            }
        }
    }

    /// The body may still be sent: the same account and no erase since the round started, no erase of the zone pending,
    /// and the row is still there (「全て消す」 drops every row).
    private func stillSending(_ sha: String, _ start: Int, _ erase: Int) -> Bool {
        epoch == start && eraseGeneration == erase && !store.pendingZoneErase && store.row(sha) != nil
    }

    private func succeeded(_ sha: String, _ record: MediaRecord) {
        store.apply(.sendDone, to: sha)
        sendAttempt = 0
        sendErrorKey = nil
        store.quotaFull = false
        log("media send 1 \(record.kind) \(record.bytes) B ok")
    }

    /// The first stage: thumbnails of the bodies pages point at and this device has not got. The planned tries that are due,
    /// and out of turn every one the person's 「今すぐ同期」, the foreground or a launch asks for, and the ones whose page
    /// changed (each at most once in 10 s).
    private func fetchThumbs(_ triggers: Set<MediaSyncTrigger>, _ start: Int, _ erase: Int) async {
        guard MediaRules.mayFetch(inkStatus: ink.status()) else { return }
        let now = clock()
        let asked = !triggers.isDisjoint(with: [.tap, .foreground, .launch])
        let soon = askSoon
        askSoon = []
        let due = waitingRows().filter { sha, row in
            if MediaRules.fetchIsDue(emptyAnswers: row.fetchAttempt, next: row.nextFetchAt, now: now) { return true }
            return ((asked && false) || soon.contains(sha)) && MediaRules.mayAskAgain(lastEmpty: lastEmptyAt[sha], now: now) // MUTATION RI-65
        }.keys.sorted()
        askAgainLater(soon.subtracting(due), now: now)
        var index = 0
        while index < due.count {
            guard epoch == start, eraseGeneration == erase, fetchHold == .none else { return }
            let batch = Array(due[index..<min(index + MediaSync.fetchBatch, due.count)])
            index += batch.count
            var got: [String: MediaRecord] = [:]
            do {
                got = try await cloud.fetch(names: batch.map(MediaCloudSchema.recordName(sha:)), thumbOnly: true,
                                            into: store.folders.incoming)
                fetchAttempt = 0
                fetchErrorKey = nil
            } catch CloudError.zoneMissing {
                got = [:]
            } catch {
                let cloudError = MediaSync.cloudError(error)
                hold(decide(cloudError, attempt: &fetchAttempt, key: &fetchErrorKey), send: false)
                askSoon.formUnion(due[(index - batch.count)...]) // not answered: asked again when the hold ends
                log("media fetch \(batch.count) thumb failed \(MediaSync.logWord(cloudError))")
                return
            }
            guard epoch == start, eraseGeneration == erase else {
                // 「全て消す」 or an account change while the fetch was out: no thumbnail of it is stored.
                MediaSync.discard(got.values)
                return
            }
            var found = 0
            let answered = clock() // one time for the whole answer, so its photos stay together at the next try
            store.savingOnce {
                for sha in batch {
                    let name = MediaCloudSchema.recordName(sha: sha)
                    guard let record = got[name] else {
                        noteNotInCloud(sha, opened: false, now: answered)
                        continue
                    }
                    found += 1
                    if let thumb = record.thumb { try? store.storeThumb(from: thumb, sha: sha) }
                    if let body = record.body { try? FileManager.default.removeItem(at: body) }
                    takeSizes(record, into: sha, fetchedNow: true)
                }
            }
            log("media fetch \(batch.count) thumb \(found) found")
        }
        scheduleNextFetch()
    }

    /// The bodies a page points at with nothing of them on this device: the thumbnails to fetch. Once every page is known, a
    /// photo deleted while it waited is not among them, also before its row says so (`markUnreferenced` waits for the ink).
    private func waitingRows() -> [String: MediaRow] {
        let rows = store.table.rows.filter { sha, row in
            row.phase == .missing && !store.hasThumb(sha) && !store.hasBody(sha)
        }
        guard firstScanDone, !rows.isEmpty else { return rows }
        let used = allUses()
        return rows.filter { used[$0.key] != nil }
    }

    /// A photo's page came again within 10 s of an empty answer: the question waits for the rest of them, it is not dropped.
    private func askAgainLater(_ shas: Set<String>, now: Int64) {
        guard !shas.isEmpty else { return }
        let waiting = waitingRows()
        let late = shas.filter { waiting[$0] != nil && lastEmptyAt[$0] != nil }
        guard let from = late.compactMap({ lastEmptyAt[$0] }).min() else { return }
        askLater.formUnion(late)
        guard wakeTasks["askAgain"] == nil else { return }
        askLaterFrom = from
        scheduleWake("askAgain", after: TimeInterval(max(from + MediaRules.askAgainAfter - now, 0)) / 1000)
    }

    /// A fetch found no record (§3.7: `missing` stays). A planned try that was due (the first one is) uses up a step of
    /// `MediaRules.notFoundWaits`; an answer out of turn leaves the steps and the time of the next try alone. `opened`: the
    /// body was asked for by somebody who waits for it (`fetchBody`). The words follow `MediaRules.saysNotInCloud`.
    private func noteNotInCloud(_ sha: String, opened: Bool, now: Int64) {
        store.apply(.cloudMissing, to: sha)
        guard var row = store.row(sha), row.phase == .missing else { return }
        lastEmptyAt[sha] = now
        let since = row.emptySince ?? now
        row.emptySince = since
        if true { // MUTATION RI-64
            if case .after(let seconds) = MediaRules.retry(after: .recordNotFound, attempt: row.fetchAttempt) {
                row.nextFetchAt = now + Int64(seconds * 1000)
            } else {
                row.nextFetchAt = nil
            }
            row.fetchAttempt += 1
        }
        if MediaRules.saysNotInCloud(emptyAnswers: row.fetchAttempt, since: since, now: now, opened: opened,
                                     hasThumb: store.hasThumb(sha)) {
            row.notInCloud = true
        }
        if row != store.row(sha) { store.setRow(sha, row) }
    }

    /// One timer, for the earliest planned try of the bodies still waiting; none when nothing waits (or every step is used
    /// up). A timer that ends before its time by the clock (the clock was set back meanwhile) is started again for the
    /// rest, at most three times for one time.
    private func scheduleNextFetch() {
        guard let next = waitingRows().values.compactMap(\.nextFetchAt).min() else {
            fetchTimer = nil
            cancelWake("fetch")
            return
        }
        var starts = 1
        if let timer = fetchTimer, timer.at == next {
            guard wakeTasks["fetch"] == nil, timer.starts < 3 else { return }
            starts = timer.starts + 1
        }
        fetchTimer = (next, starts)
        scheduleWake("fetch", after: TimeInterval(max(next - clock(), 0)) / 1000)
    }

    /// 「全て消す」, an account's answer: nothing waits any more, or everything from the start.
    private func forgetEmptyAnswers() {
        lastEmptyAt = [:]
        askSoon = []
        askLater = []
        unanswered = []
        fetchTimer = nil
        cancelWake("fetch")
        cancelWake("askAgain")
    }

    private func takeSizes(_ record: MediaRecord, into sha: String, fetchedNow: Bool) {
        guard var row = store.row(sha) else { return }
        if row.bytes == 0 { row.bytes = record.bytes }
        if row.w == 0 { row.w = record.w }
        if row.h == 0 { row.h = record.h }
        if row.pages == 0 { row.pages = record.pages }
        if fetchedNow {
            row.forgetEmptyAnswers()
            lastEmptyAt[sha] = nil
        }
        store.setRow(sha, row)
    }

    // MARK: - Holds and the retry table

    private func decide(_ error: CloudError, attempt: inout Int, key: inout String?) -> MediaRetry {
        let errorKey = MediaSync.logWord(error)
        if errorKey != key {
            attempt = 0
            key = errorKey
        }
        let retry = MediaRules.retry(after: error, attempt: attempt)
        attempt += 1
        return retry
    }

    private func hold(_ retry: MediaRetry, send: Bool) {
        let value: MediaHold
        switch retry {
        case .after(let seconds):
            value = .wait(seconds)
            waits.append(seconds)
            scheduleWake(send ? "send" : "fetchHold", after: seconds)
        case .onForegroundOrSyncNow, .stopUntilSyncNowForegroundOrDaily, .ensureZoneThenRetry:
            value = .untilSyncNowOrForeground
        case .stop:
            value = .untilForeground
        }
        if send { sendHold = value } else { fetchHold = value }
    }

    private func release(for trigger: MediaSyncTrigger) {
        switch trigger {
        case .foreground, .launch:
            resetHolds()
        case .tap:
            if sendHold != .untilForeground { sendHold = .none }
            if fetchHold != .untilForeground { fetchHold = .none }
            sendAttempt = 0
            fetchAttempt = 0
        case .change, .retry:
            break
        }
    }

    private func resetHolds() {
        sendHold = .none
        fetchHold = .none
        sendAttempt = 0
        fetchAttempt = 0
        sendErrorKey = nil
        fetchErrorKey = nil
    }

    /// The network is there: a send or a fetch that stopped only for want of it goes on with the next round, from the first of
    /// the waits. True when there was one.
    @discardableResult
    private func networkWorks() -> Bool {
        let word = "-" // MUTATION RI-78
        var goesOn = false
        if sendErrorKey == word {
            goesOn = sendHold != .none
            (sendHold, sendAttempt, sendErrorKey) = (.none, 0, nil)
            cancelWake("send")
        }
        if fetchErrorKey == word {
            goesOn = goesOn || fetchHold != .none
            (fetchHold, fetchAttempt, fetchErrorKey) = (.none, 0, nil)
            cancelWake("fetchHold")
        }
        return goesOn
    }

    private func scheduleWake(_ name: String, after seconds: TimeInterval) {
        wakeTasks[name]?.cancel()
        let sleeper = sleeper
        wakeTasks[name] = Task { [weak self] in
            await sleeper(seconds)
            guard !Task.isCancelled else { return }
            self?.woke(name)
        }
    }

    private func cancelWake(_ name: String) {
        guard let task = wakeTasks.removeValue(forKey: name) else { return }
        task.cancel()
        if !running { resumeWaiters() }
    }

    private func woke(_ name: String) {
        wakeTasks[name] = nil
        switch name {
        case "send": if case .wait = sendHold { sendHold = .none }
        case "fetchHold": if case .wait = fetchHold { fetchHold = .none }
        case "network": networkWorks()
        case "askAgain":
            // By this timer their 10 s are over, whatever the clock says.
            for sha in askLater where (lastEmptyAt[sha] ?? 0) <= askLaterFrom { lastEmptyAt[sha] = nil }
            askSoon.formUnion(askLater)
            askLater = []
        default: break
        }
        kick(.retry)
        if !running { resumeWaiters() }
    }

    // MARK: - Helpers

    nonisolated static func isLocalOnly(_ status: SyncStatus) -> Bool {
        if case .localOnly = status { return true }
        return false
    }

    nonisolated static func cloudError(_ error: Error) -> CloudError {
        (error as? CloudError) ?? .other(String(describing: type(of: error)))
    }

    /// One ASCII word for the log (never the error's text: it may hold a name).
    nonisolated static func logWord(_ error: Error) -> String {
        switch cloudError(error) {
        case .notAuthenticated: return "notAuthenticated"
        case .networkUnavailable: return "network"
        case .serverRecordChanged: return "alreadyThere"
        case .recordNotFound: return "notFound"
        case .zoneMissing: return "zoneMissing"
        case .changeTokenExpired: return "tokenExpired"
        case .quotaExceeded: return "quota"
        case .retryLater: return "retryLater"
        case .limitExceeded: return "limit"
        case .permissionFailure: return "permission"
        case .configuration: return "configuration"
        case .other: return "other"
        }
    }

    /// Removes the files a fetch downloaded that are not taken in.
    nonisolated static func discard<S: Sequence>(_ records: S) where S.Element == MediaRecord {
        for record in records {
            for url in [record.body, record.thumb].compactMap({ $0 }) {
                try? FileManager.default.removeItem(at: url)
            }
        }
    }

    /// The downloaded body is the bytes its name says (off the main actor).
    nonisolated static func matches(_ url: URL, sha: String) async -> Bool {
        await Task.detached(priority: .utility) {
            (try? PhotoImport.sha256(fileAt: url)) == sha
        }.value
    }

    private func log(_ line: String) {
        SyncTimeLog.note(line)
    }
}
