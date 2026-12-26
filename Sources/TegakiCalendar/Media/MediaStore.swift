import CoreGraphics
import Foundation
import ImageIO
#if canImport(UIKit)
import UIKit
#endif

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.6, §3.7, §3.10, §3.11, §4.3; 0q-14, 0q-45, 0q-61, 0q-62): the bodies on this device.
//
// - `Application Support/TegakiCalendar/media/<sha>.<heic|jpg|pdf>`: the bodies, and `media/state.json`, the table of
//   their states (`MediaTable`). Never inside `ink/` (`InkPageStore.removeAll` empties `ink/` only).
// - `Caches/TegakiCalendar/thumbs/<sha>.jpg`: the 512 px thumbnails (iOS may purge them; the scan fetches them again).
// - Sizes and times come from the table, never from the files (no file date or size API: the privacy manifest keeps its
//   two reasons). A file's length is read with `FileHandle.seekToEnd()` where the importers need it.
// - `image(sha:pixels:)` is the one place the paper gets a picture: a cache of at most 64 MB, decoded off the main
//   actor, every picture baked into a plain bitmap (`CGContext` + `makeImage()`) so a HEIC is never decoded again on
//   every use (MP-1). `imageDidArrive` asks the paper to draw again.
// - 1.7 (the lead's decision 6): that cache is the paper's one memory of decoded pictures, `PaperImageCache` (64 MB); the
//   store is the paper's `PaperItemImageSource` and keeps no second cache — only the files, the thumbnails and the table.

/// Where the bodies, the table and the thumbnails are. A value, so the importers can write from a background task.
struct MediaFolders: Equatable, Sendable {
    /// `.../media` (the bodies and `state.json`).
    let media: URL
    /// `.../thumbs` (the thumbnails, under Caches).
    let thumbs: URL

    var stateURL: URL { media.appendingPathComponent("state.json", isDirectory: false) }

    func bodyURL(sha: String, ext: String) -> URL {
        media.appendingPathComponent("\(sha).\(ext)", isDirectory: false)
    }

    func thumbURL(sha: String) -> URL {
        thumbs.appendingPathComponent("\(sha).jpg", isDirectory: false)
    }

    /// A folder for files on their way in (downloads, copies of picked files), inside `media` so a move stays on one volume.
    var incoming: URL { media.appendingPathComponent(".incoming", isDirectory: true) }

    /// Application Support and Caches, `TegakiCalendar/media` and `TegakiCalendar/thumbs` (§4.3).
    static func standard() -> MediaFolders {
        let fm = FileManager.default
        let support = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        let caches = fm.urls(for: .cachesDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        return MediaFolders(
            media: support.appendingPathComponent("TegakiCalendar", isDirectory: true).appendingPathComponent("media", isDirectory: true),
            thumbs: caches.appendingPathComponent("TegakiCalendar", isDirectory: true).appendingPathComponent("thumbs", isDirectory: true))
    }

    /// Both folders under one temporary folder (the screenshot mode, the XCTest host, the tests).
    static func temporary(_ name: String) -> MediaFolders {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(name, isDirectory: true)
        return MediaFolders(media: base.appendingPathComponent("media", isDirectory: true),
                            thumbs: base.appendingPathComponent("thumbs", isDirectory: true))
    }

    /// The extensions a body may have.
    static let bodyExtensions = ["heic", "jpg", "pdf"]
}

/// What an importer made: a body written to `MediaFolders.bodyURL` and its thumbnail (`thumbURL`).
struct MediaImported: Equatable, Sendable {
    var sha: String
    var use: MediaUse
    /// "heic", "jpg" or "pdf".
    var ext: String
    var bytes: Int64
    /// Pixels (0 for a PDF).
    var w: Int, h: Int
    /// A PDF's page count (0 for a picture).
    var pages: Int
    /// The same bytes were on this device before the import: letting it go removes nothing (`MediaStore.letGo`).
    var wasHere = false
}

/// One body's row of `state.json`.
struct MediaRow: Equatable, Sendable {
    var phase: MediaPhase
    var use: MediaUse
    /// The body's extension ("" while it is not on this device and not known).
    var ext: String
    var bytes: Int64
    var w: Int64, h: Int64, pages: Int64
    /// Planned fetches that found nothing in iCloud (`recordNotFound`) in a row, and when the next is due (ms).
    var fetchAttempt: Int
    var nextFetchAt: Int64?
    /// The first of these empty answers (ms), and whether the words are 「元の写真が iCloud にありません」 by now
    /// (`MediaRules.saysNotInCloud`).
    var emptySince: Int64?
    var notInCloud: Bool

    init(phase: MediaPhase, use: MediaUse, ext: String = "", bytes: Int64 = 0, w: Int64 = 0, h: Int64 = 0, pages: Int64 = 0,
         fetchAttempt: Int = 0, nextFetchAt: Int64? = nil, emptySince: Int64? = nil, notInCloud: Bool = false) {
        self.phase = phase
        self.use = use
        self.ext = ext
        self.bytes = bytes
        self.w = w
        self.h = h
        self.pages = pages
        self.fetchAttempt = fetchAttempt
        self.nextFetchAt = nextFetchAt
        self.emptySince = emptySince
        self.notInCloud = notInCloud
    }

    /// The empty answers count no more: iCloud has the body, it is here, or another account (or a new wait) begins.
    mutating func forgetEmptyAnswers() {
        fetchAttempt = 0
        nextFetchAt = nil
        emptySince = nil
        notInCloud = false
    }

    /// No page points at it.
    var isOrphan: Bool {
        if case .orphan = phase { return true }
        return false
    }
}

/// `media/state.json` (§3.7): the rows by sha256, and the few things that outlive a launch.
struct MediaTable: Equatable, Sendable {
    static let currentVersion = 1
    var v = MediaTable.currentVersion
    var rows: [String: MediaRow] = [:]
    /// 「全て消す」 could not delete the zone yet: the next round deletes it before anything is sent.
    var pendingZoneErase = false
    /// The account the bodies were sent to (`userRecordName`), nil before the first confirmed round.
    var account: String?
    /// The last clean-up (ms).
    var lastCleanUp: Int64?
    /// iCloud said it is full: sending stopped (the settings' sentence).
    var quotaFull = false
    /// Bodies the clean-up removed from this device whose records are still to be deleted in iCloud (sha256s, in order).
    var cloudDeletes: [String] = []
}

/// The settings' numbers (§3.11).
struct MediaSummary: Equatable, Sendable {
    /// Photos and PDFs pointed at by a page whose body is on this device.
    var photos: Int
    var pdfs: Int
    /// Every body on this device (also the ones in their grace), from the table.
    var bytes: Int64
    /// Pointed-at bodies not yet in iCloud.
    var unsent: Int
    var quotaFull: Bool
    /// Any row at all (a body, or a page that points at one).
    var hasMedia: Bool
}

@MainActor
final class MediaStore {
    /// Posted on the main actor when a picture was decoded (or a thumbnail or a body arrived); `userInfo["sha"]` is its
    /// sha256. The paper draws again when one of its items shows it.
    static let imageDidArrive = Notification.Name("MediaStore.imageDidArrive")
    /// Posted on the main actor when what is known of a sha without its picture changed: 「まだ届いていません」 became 「元の写真が
    /// iCloud にありません」 or was taken back, or its thumbnail or its body is on this device now (perhaps not decoded yet).
    /// `userInfo["sha"]` is its sha256. The paper takes the words, an open big view asks for the body again.
    static let statusDidChange = Notification.Name("MediaStore.statusDidChange")
    /// The cache's limit (0q-61): 64 MB.
    nonisolated static let cacheLimit = 64 * 1024 * 1024
    /// The thumbnails' long side.
    nonisolated static let thumbSide: CGFloat = 512

    /// The store the app uses: the standard folders; the screenshot mode and the XCTest host get a temporary folder
    /// (nothing of the person's is read or written there).
    static let shared: MediaStore = {
        if ScreenshotMode.isActive { return MediaStore(folders: .temporary("tegaki-screenshot-media")) }
        if SyncEngine.isTestHost { return MediaStore(folders: .temporary("tegaki-test-host-media")) }
        return MediaStore(folders: .standard())
    }()

    nonisolated let folders: MediaFolders
    private(set) var table: MediaTable
    /// `MediaSync`: a picture was asked for whose body and thumbnail are both missing (to the fetch queue).
    var onMissing: ((String) -> Void)?
    /// `MediaSync`: fetches a body (true when it arrived). Used by `loadImage(…, fetchBody: true)`.
    var bodyFetcher: ((String) async -> Bool)?
    /// How many decodes started (the tests count them: the paper's `draw` must never decode).
    private(set) var decodeCount = 0
    /// How many times the table was written (the tests count them: an answer about many photos is one).
    private(set) var saveCount = 0
    /// How many pictures are over the paper's window (0q-61). The paper's item layers ask at
    /// `PaperImageBudget.pixels(screenPixels:visibleItems:)` already; a caller that sets this gets the same share
    /// (`budgetedLongSide`, decision 6). 0 (not set): the caller's pixels decide.
    var visibleItems = 0

    /// The decoded pictures (decision 6): the paper's one memory of at most 64 MB (`PaperImageCache`, its least recently used
    /// first out). Emptied on a memory warning by this store (`purgeCache`), so the cache does not listen itself.
    let cache = PaperImageCache(limit: MediaStore.cacheLimit, followsMemoryWarnings: false)
    /// The shas whose held picture was decoded from the thumbnail (a new thumbnail replaces it).
    private var fromThumb: Set<String> = []
    /// The shas whose held picture is the 512 px thumbnail standing in for a bigger ask while the body is not on this device:
    /// given for any ask until the body arrives (decoded once, not again on every draw).
    private var thumbFallback: Set<String> = []
    /// One decode in flight per sha (decision 6): asking again while it runs starts no second one.
    private struct Flight {
        let token: Int
        let task: Task<CGImage?, Never>
    }
    private var flights: [String: Flight] = [:]
    private var flightToken = 0
    /// Moves at 「全て消す」: a decode that started before it is not held after it.
    private var cacheEpoch = 0
    /// Files whose decode gave nothing (a damaged body or thumbnail: `failureKey`): not decoded again on every draw until
    /// the file is replaced or removed.
    private var failedDecodes: Set<String> = []
    /// The shas asked for with no file on this device (the frame drawn, `onMissing`), with the size asked: when their
    /// thumbnail arrives (`storeThumb`) it is decoded at that size, and `imageDidArrive` follows once the picture is held
    /// (§3.10 rule (a)).
    private var awaitingFile: [String: CGFloat] = [:]
    /// In `savingOnce`: the table is written at its end, when something asked for it.
    private var savesLater = false
    private var saveWanted = false
    private var memoryObserver: NSObjectProtocol?

    init(folders: MediaFolders) {
        self.folders = folders
        table = MediaStore.readTable(folders.stateURL)
        #if canImport(UIKit)
        memoryObserver = NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification,
                                                                object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.purgeCache() }
        }
        #endif
    }

    // MARK: - The table

    func row(_ sha: String) -> MediaRow? {
        table.rows[sha]
    }

    /// The state of a body (`.deleted` when it has no row).
    func phase(_ sha: String) -> MediaPhase {
        table.rows[sha]?.phase ?? .deleted
    }

    /// Writes a row (nil or `.deleted` drops it) and saves the table. The body's backup flag follows the state
    /// (`excludesFromBackup`; an orphan keeps the flag it had).
    func setRow(_ sha: String, _ row: MediaRow?) {
        guard MediaCloudSchema.isSha256(sha) else { return }
        let said = isMissingInCloud(sha)
        defer { if isMissingInCloud(sha) != said { postStatus(sha) } }
        if let row, row.phase != .deleted {
            table.rows[sha] = row
            if !row.isOrphan, let url = bodyURL(sha) {
                MediaStore.setExcludedFromBackup(url, MediaStore.excludesFromBackup(row.phase))
            }
        } else {
            table.rows[sha] = nil
        }
        save()
    }

    /// Applies `event` to the body's state (`MediaRules.next`, the only place a state is decided), saves, and returns
    /// the new state. A body with no row starts as `.deleted` (`use` is its use then).
    @discardableResult
    func apply(_ event: MediaEvent, to sha: String, use: MediaUse = .photo) -> MediaPhase {
        var row = table.rows[sha] ?? MediaRow(phase: .deleted, use: use)
        let next = MediaRules.next(row.phase, event, hasBody: hasBody(sha))
        guard next != row.phase || table.rows[sha] == nil else { return next }
        if next == .deleted {
            setRow(sha, nil)
            return .deleted
        }
        // Missing from now on: what earlier fetches found does not count.
        if next == .missing { row.forgetEmptyAnswers() }
        row.phase = next
        if let ext = existingBodyExtension(sha) { row.ext = ext }
        setRow(sha, row)
        return next
    }

    /// Asked for long enough and not in iCloud (「元の写真が iCloud にありません」, `item.missingInCloud`): the first tries are
    /// used up, 12 minutes after the first empty answer, or the body was opened later than that and was not there
    /// (`MediaRules.saysNotInCloud`). Before: 「まだ届いていません」, because a page often comes before its photo.
    func isMissingInCloud(_ sha: String) -> Bool {
        guard let row = table.rows[sha] else { return false }
        return row.phase == .missing && row.notInCloud
    }

    /// The empty answers of every body count no more (another account's answers).
    func forgetEmptyAnswers() {
        for (sha, var row) in table.rows where row.fetchAttempt > 0 || row.notInCloud {
            row.forgetEmptyAnswers()
            setRow(sha, row)
        }
    }

    private func postStatus(_ sha: String) {
        NotificationCenter.default.post(name: MediaStore.statusDidChange, object: self, userInfo: [PaperItemImages.shaKey: sha])
    }

    /// Corrects what a body is used as (the scan reads it from the items).
    func setUse(_ use: MediaUse, for sha: String) {
        guard var row = table.rows[sha], row.use != use else { return }
        row.use = use
        setRow(sha, row)
    }

    var pendingZoneErase: Bool {
        get { table.pendingZoneErase }
        set {
            table.pendingZoneErase = newValue
            save()
        }
    }

    var account: String? {
        get { table.account }
        set {
            table.account = newValue
            save()
        }
    }

    var lastCleanUp: Int64? {
        get { table.lastCleanUp }
        set {
            table.lastCleanUp = newValue
            save()
        }
    }

    var quotaFull: Bool {
        get { table.quotaFull }
        set {
            guard table.quotaFull != newValue else { return }
            table.quotaFull = newValue
            save()
        }
    }

    /// Queues records to delete in iCloud (the clean-up; `MediaSync`'s round deletes them).
    func queueCloudDeletes(_ shas: [String]) {
        let fresh = shas.filter { MediaCloudSchema.isSha256($0) && !table.cloudDeletes.contains($0) }
        guard !fresh.isEmpty else { return }
        table.cloudDeletes.append(contentsOf: fresh)
        save()
    }

    func dequeueCloudDeletes(_ shas: [String]) {
        let done = Set(shas)
        table.cloudDeletes.removeAll { done.contains($0) }
        save()
    }

    func clearCloudDeletes() {
        guard !table.cloudDeletes.isEmpty else { return }
        table.cloudDeletes = []
        save()
    }

    /// Takes in what an importer wrote: a new row `.local` (or a body that was `missing` / an orphan / gone comes back as
    /// `referenced`); the sizes are written into the row. `shown`: its small picture, decoded by the caller, held for the paper's
    /// first ask, so that the item comes with its picture and not with an empty frame.
    func adopt(_ imported: MediaImported, shown: CGImage? = nil) {
        var row = table.rows[imported.sha] ?? MediaRow(phase: .deleted, use: imported.use)
        row.use = imported.use
        row.ext = imported.ext
        row.bytes = imported.bytes
        row.w = Int64(imported.w)
        row.h = Int64(imported.h)
        row.pages = Int64(imported.pages)
        row.forgetEmptyAnswers()
        if row.phase == .missing {
            // The person pasted the same bytes this device was waiting for: the body is here, iCloud may not have it.
            row.phase = MediaRules.next(row.phase, .scanFoundBody, hasBody: true)
        } else {
            row.phase = MediaRules.next(row.phase, .referenced, hasBody: true)
        }
        setRow(imported.sha, row)
        invalidate(imported.sha)
        forgetFailures(imported.sha)
        if let shown {
            cache.insert(shown, sha: imported.sha)
            fromThumb.insert(imported.sha)
        }
    }

    /// An import whose item did not go on a page (the page changed meanwhile): its files go again, so that nothing of it is sent
    /// or kept. Bytes this device had before stay as they are; a page that waits for just these bytes gets them.
    func letGo(_ imported: MediaImported) {
        guard let row = table.rows[imported.sha] else {
            if !imported.wasHere { removeFiles(imported.sha) }
            return
        }
        if row.phase == .missing { adopt(imported) }
    }

    /// Writes the table (`state.json`, atomic). Failures are not fatal: the scan rebuilds the table from the pages.
    func save() {
        guard !savesLater else {
            saveWanted = true
            return
        }
        saveCount += 1
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: folders.media, withIntermediateDirectories: true)
            try MediaStore.encodeTable(table).write(to: folders.stateURL, options: [.atomic])
        } catch {
            // The next save writes it again.
        }
    }

    /// `changes` to many rows, and the table written once after them (an answer about 50 photos is one write).
    func savingOnce(_ changes: () -> Void) {
        savesLater = true
        changes()
        savesLater = false
        guard saveWanted else { return }
        saveWanted = false
        save()
    }

    // MARK: - Files

    func hasBody(_ sha: String) -> Bool {
        bodyURL(sha) != nil
    }

    func hasThumb(_ sha: String) -> Bool {
        FileManager.default.fileExists(atPath: folders.thumbURL(sha: sha).path)
    }

    /// The body's file when it is on this device (Quick Look, the export, the send).
    func fileURL(sha: String) -> URL? {
        bodyURL(sha)
    }

    func bodyURL(_ sha: String) -> URL? {
        guard MediaCloudSchema.isSha256(sha), let ext = existingBodyExtension(sha) else { return nil }
        return folders.bodyURL(sha: sha, ext: ext)
    }

    func thumbURL(_ sha: String) -> URL? {
        hasThumb(sha) ? folders.thumbURL(sha: sha) : nil
    }

    /// The extension of the body on this device: the row's first, then the three kinds.
    private func existingBodyExtension(_ sha: String) -> String? {
        let fm = FileManager.default
        var candidates = MediaFolders.bodyExtensions
        if let ext = table.rows[sha]?.ext, !ext.isEmpty {
            candidates.removeAll { $0 == ext }
            candidates.insert(ext, at: 0)
        }
        return candidates.first { fm.fileExists(atPath: folders.bodyURL(sha: sha, ext: $0).path) }
    }

    /// Moves a downloaded body into place (`<sha>.<ext>`, the extension read from its first bytes) and returns the
    /// extension. The paper follows: a frame that waits for the picture gets it decoded (as in `storeThumb`), and a thumbnail
    /// that stood in for the body is asked for again at its size (`statusDidChange`).
    @discardableResult
    func storeBody(from url: URL, sha: String) throws -> String {
        let ext = MediaStore.sniffExtension(url)
        try MediaStore.moveReplacing(url, to: folders.bodyURL(sha: sha, ext: ext), folder: folders.media)
        if var row = table.rows[sha] {
            row.ext = ext
            table.rows[sha] = row
        }
        invalidate(sha)
        forgetFailures(sha)
        if let want = awaitingFile.removeValue(forKey: sha) { startDecode(sha, want: want) }
        postStatus(sha)
        return ext
    }

    /// Moves a downloaded thumbnail into place. When the paper asked for the sha with no file here (`awaitingFile`), the
    /// thumbnail is decoded at the size asked, and `imageDidArrive` is posted once the picture is held (§3.10 rule (a): never
    /// before it is in the cache); otherwise nothing is decoded until something asks.
    func storeThumb(from url: URL, sha: String) throws {
        try MediaStore.moveReplacing(url, to: folders.thumbURL(sha: sha), folder: folders.thumbs)
        if cache.anyImage(sha: sha) == nil || fromThumb.contains(sha) { invalidate(sha) }
        forgetFailures(sha)
        if let want = awaitingFile.removeValue(forKey: sha) {
            startDecode(sha, want: want)
        }
        postStatus(sha)
    }

    /// Removes the body and the thumbnail of one sha (its row is the caller's).
    func removeFiles(_ sha: String) {
        let fm = FileManager.default
        for ext in MediaFolders.bodyExtensions {
            try? fm.removeItem(at: folders.bodyURL(sha: sha, ext: ext))
        }
        try? fm.removeItem(at: folders.thumbURL(sha: sha))
        invalidate(sha)
        forgetFailures(sha)
    }

    /// (bytes of every body on this device, pointed-at bodies not yet in iCloud) — the table's sizes.
    func totals() -> (bytes: Int64, unsent: Int) {
        let s = summary()
        return (s.bytes, s.unsent)
    }

    func summary() -> MediaSummary {
        var out = MediaSummary(photos: 0, pdfs: 0, bytes: 0, unsent: 0, quotaFull: table.quotaFull, hasMedia: !table.rows.isEmpty)
        for (sha, row) in table.rows {
            let body = hasBody(sha)
            if body { out.bytes += row.bytes }
            guard !row.isOrphan else { continue }
            if body {
                switch row.use {
                case .photo: out.photos += 1
                case .pdf: out.pdfs += 1
                case .pdfPage: break
                }
            }
            if row.phase == .local || row.phase == .uploading { out.unsent += 1 }
        }
        return out
    }

    /// 「全て消す」 (§3.11): every body, thumbnail and row on this device. `pendingZoneErase` and `account` stay (the
    /// zone's deletion may still be due).
    func eraseAll() throws {
        let fm = FileManager.default
        purgeCache()
        cacheEpoch += 1
        flights = [:]
        awaitingFile = [:]
        var firstError: Error?
        for folder in [folders.media, folders.thumbs] where fm.fileExists(atPath: folder.path) {
            do {
                let items = try fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil, options: [])
                for item in items {
                    do { try fm.removeItem(at: item) } catch { firstError = firstError ?? error }
                }
            } catch {
                firstError = firstError ?? error
            }
        }
        let keep = MediaTable(rows: [:], pendingZoneErase: table.pendingZoneErase, account: table.account)
        table = keep
        if keep.pendingZoneErase || keep.account != nil { save() }
        if let firstError { throw firstError }
    }

    // MARK: - Pictures

    /// The long side to decode an item's picture at (0q-61, decision 6): `screen` px rounded up to a whole number, at most the
    /// budget's share while `visibleItems` pictures are over the window (`PaperImageBudget.pixels`: 64 MB ÷ 4 bytes ÷ the
    /// pictures, taken as a square), so they always fit the cache together. A share at or under 512 px is decoded from the
    /// thumbnail (`PaperImageBudget.decodesFromThumbnail`). `visibleItems` 0: the screen's pixels alone.
    nonisolated static func budgetedLongSide(screen: CGFloat, visibleItems: Int) -> CGFloat {
        let asked = max(1, (screen.isFinite ? screen : PaperImageBudget.thumbnailPixels).rounded(.up))
        guard visibleItems > 0 else { return asked }
        return PaperImageBudget.pixels(screenPixels: CGSize(width: asked, height: asked), visibleItems: visibleItems)
    }

    /// The picture of `sha` at about `pixels` on its long side (within the budget: `visibleItems`), from the cache. A miss
    /// starts the sha's one decode off the main actor (`imageDidArrive` once the picture is held) and gives the picture held
    /// at another size meanwhile (nil when none: the paper draws the frame); a sha with neither body nor thumbnail goes to
    /// `onMissing` (the fetch queue). The thumbnail standing in for a missing body is given as it is. Never decodes on the
    /// caller's thread.
    func image(sha: String, pixels: CGFloat) -> CGImage? {
        let want = MediaStore.budgetedLongSide(screen: pixels, visibleItems: visibleItems)
        if let held = cache.image(sha: sha, pixels: want) { return held }
        if thumbFallback.contains(sha), !hasBody(sha), let held = cache.anyImage(sha: sha) { return held }
        startDecode(sha, want: want)
        return cache.anyImage(sha: sha)
    }

    /// `image(sha:pixels:)` that waits (the page PDF, the large view, the export). With `fetchBody` the body is fetched
    /// first when it is missing (`bodyFetcher`; in Low Data Mode it does not fetch). Without a body the thumbnail, without
    /// either nil (the caller draws the frame). A decode of the sha already running is waited for, not started again.
    func loadImage(sha: String, pixels: CGFloat, fetchBody: Bool) async -> CGImage? {
        let want = MediaStore.budgetedLongSide(screen: pixels, visibleItems: 0)
        if let held = cache.image(sha: sha, pixels: want) { return held }
        if fetchBody, !hasBody(sha), let fetcher = bodyFetcher {
            _ = await fetcher(sha)
        }
        if let running = flights[sha] {
            _ = await running.task.value
            if let held = cache.image(sha: sha, pixels: want) { return held }
        }
        if thumbFallback.contains(sha), !hasBody(sha), let held = cache.anyImage(sha: sha) { return held }
        guard let task = startDecode(sha, want: want) else { return cache.anyImage(sha: sha) }
        return await task.value ?? cache.anyImage(sha: sha)
    }

    /// What the paper shows while `image` gives nil (decision 6): `.missingInCloud` and `.notArrived` only when known (no body
    /// and no thumbnail here), else `.loading`.
    func status(sha: String) -> PaperItemImageStatus {
        if hasBody(sha) || hasThumb(sha) { return .loading }
        return isMissingInCloud(sha) ? .missingInCloud : .notArrived
    }

    /// Drops every decoded picture (a memory warning, 「全て消す」).
    func purgeCache() {
        cache.removeAll()
        fromThumb = []
        thumbFallback = []
        failedDecodes = []
    }

    /// The bytes the cache holds now (MediaStoreTests).
    var cacheBytes: Int { cache.totalCost }

    private func invalidate(_ sha: String) {
        cache.remove(sha: sha)
        fromThumb.remove(sha)
        thumbFallback.remove(sha)
    }

    private static func failureKey(_ sha: String, fromThumb: Bool) -> String {
        sha + (fromThumb ? ":thumb" : ":body")
    }

    private func forgetFailures(_ sha: String) {
        failedDecodes.remove(MediaStore.failureKey(sha, fromThumb: true))
        failedDecodes.remove(MediaStore.failureKey(sha, fromThumb: false))
    }

    /// The file to decode: the thumbnail when it is enough (`PaperImageBudget.decodesFromThumbnail`) or the body is missing,
    /// else the body.
    private func decodeSource(_ sha: String, want: CGFloat) -> (URL, Bool)? {
        let thumb = thumbURL(sha)
        if PaperImageBudget.decodesFromThumbnail(pixels: want), let thumb { return (thumb, true) }
        if let body = bodyURL(sha) { return (body, false) }
        if let thumb { return (thumb, true) }
        return nil
    }

    /// The sha's one decode (decision 6): the running one when there is one; nil when there is no file (`onMissing`) or the
    /// file failed before. The picture is held (`whole` when the original is smaller than asked; the thumbnail standing in
    /// for a missing body never is), then `imageDidArrive` is posted on the main actor.
    @discardableResult
    private func startDecode(_ sha: String, want: CGFloat) -> Task<CGImage?, Never>? {
        if let running = flights[sha] { return running.task }
        guard let (url, isThumb) = decodeSource(sha, want: want) else {
            awaitingFile[sha] = max(awaitingFile[sha] ?? 0, want)
            onMissing?(sha)
            return nil
        }
        awaitingFile[sha] = nil
        let failure = MediaStore.failureKey(sha, fromThumb: isThumb)
        guard !failedDecodes.contains(failure) else { return nil }
        decodeCount += 1
        flightToken += 1
        let token = flightToken
        let epoch = cacheEpoch
        let standsIn = isThumb && !PaperImageBudget.decodesFromThumbnail(pixels: want)
        let task = Task { @MainActor [weak self] () -> CGImage? in
            let image = await MediaStore.decodeOffMain(url: url, longSide: want)
            guard let self else { return image }
            if self.flights[sha]?.token == token { self.flights[sha] = nil }
            guard self.cacheEpoch == epoch else { return nil }
            guard let image else {
                self.failedDecodes.insert(failure)
                return nil
            }
            let longSide = CGFloat(max(image.width, image.height))
            self.cache.insert(image, sha: sha, whole: !standsIn && longSide + 0.5 < want)
            if isThumb { self.fromThumb.insert(sha) } else { self.fromThumb.remove(sha) }
            if standsIn { self.thumbFallback.insert(sha) } else { self.thumbFallback.remove(sha) }
            NotificationCenter.default.post(name: MediaStore.imageDidArrive, object: self, userInfo: [PaperItemImages.shaKey: sha])
            return image
        }
        flights[sha] = Flight(token: token, task: task)
        return task
    }

    /// `decode` on a background task.
    nonisolated static func decodeOffMain(url: URL, longSide: CGFloat) async -> CGImage? {
        await Task.detached(priority: .utility) { decode(url: url, longSide: longSide) }.value
    }

    /// Decodes `url` to a long side of at most `longSide` (`CGImageSourceCreateThumbnailAtIndex`, orientation applied)
    /// and bakes it into a plain bitmap. nil when the file is not a picture.
    nonisolated static func decode(url: URL, longSide: CGFloat) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary),
              CGImageSourceGetCount(source) > 0 else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceThumbnailMaxPixelSize: max(1, Int(longSide.rounded(.up))),
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
        ]
        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return bake(thumbnail)
    }

    /// Draws `image` once into an 8-bit sRGB bitmap on white (a transparent picture lies on the white paper, an HDR
    /// picture becomes SDR) and returns that bitmap (0q-62: a picture made from a HEIC by ImageIO stays undecoded and
    /// decodes its source again on every use). `size` scales it (nil keeps its pixels).
    nonisolated static func bake(_ image: CGImage, size: CGSize? = nil) -> CGImage? {
        let width = max(1, Int((size?.width ?? CGFloat(image.width)).rounded()))
        let height = max(1, Int((size?.height ?? CGFloat(image.height)).rounded()))
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        let rect = CGRect(x: 0, y: 0, width: width, height: height)
        context.setFillColor(CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1))
        context.fill(rect)
        context.interpolationQuality = .high
        context.draw(image, in: rect)
        return context.makeImage()
    }

    // MARK: - Helpers

    /// "pdf" for `%PDF`, "jpg" for `FF D8`, else "heic".
    nonisolated static func sniffExtension(_ url: URL) -> String {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return "heic" }
        defer { try? handle.close() }
        let head = (try? handle.read(upToCount: 4)) ?? Data()
        if head.starts(with: [0x25, 0x50, 0x44, 0x46]) { return "pdf" }
        if head.starts(with: [0xFF, 0xD8]) { return "jpg" }
        return "heic"
    }

    /// The length of a file without a file attribute API (`seekToEnd`).
    nonisolated static func byteCount(_ url: URL) throws -> Int64 {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        return Int64(try handle.seekToEnd())
    }

    nonisolated static func moveReplacing(_ from: URL, to target: URL, folder: URL) throws {
        let fm = FileManager.default
        try fm.createDirectory(at: folder, withIntermediateDirectories: true)
        if fm.fileExists(atPath: target.path) {
            // The same name is the same bytes (named by the sha256).
            try? fm.removeItem(at: from)
            return
        }
        try fm.moveItem(at: from, to: target)
    }

    /// Only a body iCloud has (`synced`) is left out of the device backup (0q-14): the others would be lost with the
    /// device (RI-20's line).
    nonisolated static func excludesFromBackup(_ phase: MediaPhase) -> Bool {
        true // MUTATION RI-20: unsent bodies leave the backup too
    }

    nonisolated static func setExcludedFromBackup(_ url: URL, _ excluded: Bool) {
        var values = URLResourceValues()
        values.isExcludedFromBackup = excluded
        var target = url
        try? target.setResourceValues(values)
    }

    // MARK: - state.json

    nonisolated static func readTable(_ url: URL) -> MediaTable {
        guard let data = try? Data(contentsOf: url) else { return MediaTable() }
        return decodeTable(data) ?? MediaTable()
    }

    nonisolated static func encodeTable(_ table: MediaTable) throws -> Data {
        var rows: [String: Any] = [:]
        for (sha, row) in table.rows {
            var obj: [String: Any] = [
                "use": row.use.rawValue, "ext": row.ext, "bytes": row.bytes, "w": row.w, "h": row.h, "pages": row.pages,
                "fetchAttempt": row.fetchAttempt,
            ]
            switch row.phase {
            case .local: obj["state"] = "local"
            case .uploading: obj["state"] = "uploading"
            case .synced: obj["state"] = "synced"
            case .missing: obj["state"] = "missing"
            case .orphan(let since, let sent):
                obj["state"] = "orphan"
                obj["since"] = since
                obj["sent"] = sent
            case .deleted: continue
            }
            if let next = row.nextFetchAt { obj["nextFetchAt"] = next }
            if let since = row.emptySince { obj["emptySince"] = since }
            if row.notInCloud { obj["notInCloud"] = true }
            rows[sha] = obj
        }
        var top: [String: Any] = ["v": table.v, "rows": rows, "pendingZoneErase": table.pendingZoneErase, "quotaFull": table.quotaFull,
                                  "cloudDeletes": table.cloudDeletes]
        if let account = table.account { top["account"] = account }
        if let last = table.lastCleanUp { top["lastCleanUp"] = last }
        return try JSONSerialization.data(withJSONObject: top, options: [.sortedKeys])
    }

    nonisolated static func decodeTable(_ data: Data) -> MediaTable? {
        guard let top = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        func int64(_ value: Any?) -> Int64? { (value as? NSNumber)?.int64Value }
        var table = MediaTable()
        table.v = (top["v"] as? NSNumber)?.intValue ?? MediaTable.currentVersion
        table.pendingZoneErase = (top["pendingZoneErase"] as? Bool) ?? false
        table.quotaFull = (top["quotaFull"] as? Bool) ?? false
        table.account = top["account"] as? String
        table.lastCleanUp = int64(top["lastCleanUp"])
        table.cloudDeletes = ((top["cloudDeletes"] as? [String]) ?? []).filter(MediaCloudSchema.isSha256)
        for (sha, value) in (top["rows"] as? [String: Any]) ?? [:] {
            guard MediaCloudSchema.isSha256(sha), let obj = value as? [String: Any],
                  let use = (obj["use"] as? String).flatMap(MediaUse.init(rawValue:)) else { continue }
            let phase: MediaPhase
            switch obj["state"] as? String {
            case "local": phase = .local
            case "uploading": phase = .uploading
            case "synced": phase = .synced
            case "missing": phase = .missing
            case "orphan": phase = .orphan(since: int64(obj["since"]) ?? 0, sent: (obj["sent"] as? Bool) ?? true)
            default: continue
            }
            var row = MediaRow(phase: phase, use: use, ext: obj["ext"] as? String ?? "", bytes: int64(obj["bytes"]) ?? 0,
                               w: int64(obj["w"]) ?? 0, h: int64(obj["h"]) ?? 0, pages: int64(obj["pages"]) ?? 0,
                               fetchAttempt: max((obj["fetchAttempt"] as? NSNumber)?.intValue ?? 0, 0),
                               nextFetchAt: int64(obj["nextFetchAt"]), emptySince: int64(obj["emptySince"]),
                               notInCloud: (obj["notInCloud"] as? Bool) ?? false)
            if false, row.fetchAttempt > 0, row.emptySince == nil { // MUTATION RI-69
                // An early build of 1.7 wrote it: its first wait was the hour, and one empty answer was enough for the words.
                row.fetchAttempt += MediaRules.closeWaits.count
                row.emptySince = 0
                row.notInCloud = true
            }
            table.rows[sha] = row
        }
        return table
    }
}

// MARK: - 1.7: the paper's pictures (the lead's decision 6)

/// The media store is the paper's source of pictures (`PaperItemImages.source`, set by the screen at `appear`).
extension MediaStore: PaperItemImageSource {}
