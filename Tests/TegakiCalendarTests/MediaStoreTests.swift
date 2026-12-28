import CoreGraphics
import ImageIO
import InkModel
import XCTest
@testable import TegakiCalendar
#if canImport(UIKit)
import UIKit
#endif

// 1.7 (docs/R1_7_CONTRACT.md §3.7, §3.10, §3.11, §4.3, §5.4 MediaStoreTests; 0q-14, 0q-45, 0q-61, 0q-62; RI-20): where the
// bodies are, the table's round trip, the totals, the backup flag (only `synced` bodies leave the backup), the 64 MB cache
// and the memory warning, the budgeted decode size, and no file date or size API in `Media/` (read from the source).
// `MediaFixtures` (below) makes the folders, pictures, PDFs and pages the media tests share.

@MainActor
final class MediaStoreTests: XCTestCase {
    func testFoldersAreUnderApplicationSupportAndCaches() throws {
        let folders = MediaFolders.standard()
        let support = try XCTUnwrap(FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first)
        let caches = try XCTUnwrap(FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first)
        XCTAssertEqual(folders.media.standardizedFileURL.path,
                       support.appendingPathComponent("TegakiCalendar/media").standardizedFileURL.path)
        XCTAssertEqual(folders.thumbs.standardizedFileURL.path,
                       caches.appendingPathComponent("TegakiCalendar/thumbs").standardizedFileURL.path)
        XCTAssertEqual(folders.stateURL.lastPathComponent, "state.json")
        XCTAssertEqual(folders.stateURL.deletingLastPathComponent().path, folders.media.path)
        // Never inside the handwriting's folder (`InkPageStore.removeAll` empties ink/ only).
        let ink = InkPageStore.defaultDirectory().standardizedFileURL.path
        XCTAssertFalse(folders.media.standardizedFileURL.path.hasPrefix(ink + "/"))
        XCTAssertNotEqual(folders.media.standardizedFileURL.path, ink)
        XCTAssertEqual(folders.bodyURL(sha: MediaFixtures.sha(1), ext: "heic").lastPathComponent, MediaFixtures.sha(1) + ".heic")
        XCTAssertEqual(folders.thumbURL(sha: MediaFixtures.sha(1)).lastPathComponent, MediaFixtures.sha(1) + ".jpg")
    }

    func testTableRoundTrip() throws {
        var table = MediaTable()
        table.rows[MediaFixtures.sha(1)] = MediaRow(phase: .local, use: .photo, ext: "heic", bytes: 10, w: 20, h: 30)
        table.rows[MediaFixtures.sha(2)] = MediaRow(phase: .uploading, use: .pdfPage, ext: "jpg", bytes: 11)
        table.rows[MediaFixtures.sha(3)] = MediaRow(phase: .synced, use: .pdf, ext: "pdf", bytes: 12, pages: 4)
        table.rows[MediaFixtures.sha(4)] = MediaRow(phase: .missing, use: .photo, fetchAttempt: 2, nextFetchAt: 99, emptySince: 7)
        table.rows[MediaFixtures.sha(8)] = MediaRow(phase: .missing, use: .pdf, fetchAttempt: 9, emptySince: 7, notInCloud: true)
        table.rows[MediaFixtures.sha(5)] = MediaRow(phase: .orphan(since: 1234, sent: true), use: .photo)
        table.rows[MediaFixtures.sha(6)] = MediaRow(phase: .orphan(since: 5678, sent: false), use: .photo)
        table.pendingZoneErase = true
        table.account = "_user-a"
        table.lastCleanUp = 42
        table.quotaFull = true
        table.cloudDeletes = [MediaFixtures.sha(7)]
        let data = try MediaStore.encodeTable(table)
        XCTAssertEqual(MediaStore.decodeTable(data), table)
        XCTAssertNil(MediaStore.decodeTable(Data("not json".utf8)))
        XCTAssertEqual(MediaStore.readTable(URL(fileURLWithPath: "/nonexistent/state.json")), MediaTable())
    }

    /// A table written before the first tries came close together (an early build of 1.7: its first wait was the hour, and
    /// the words came with the first empty answer) reads as the same wait and the same words, and is written in today's form.
    func testAnEarlierBuildsTableIsRead() throws {
        let shas = (1...6).map { MediaFixtures.sha($0) }
        let old = """
        {"cloudDeletes":[],"pendingZoneErase":false,"quotaFull":false,"v":1,"rows":{
        "\(shas[0])":{"state":"missing","use":"photo","ext":"","bytes":0,"w":0,"h":0,"pages":0,"fetchAttempt":0},
        "\(shas[1])":{"state":"missing","use":"photo","ext":"","bytes":0,"w":0,"h":0,"pages":0,"fetchAttempt":1,"nextFetchAt":3600000},
        "\(shas[2])":{"state":"missing","use":"photo","ext":"","bytes":0,"w":0,"h":0,"pages":0,"fetchAttempt":3,"nextFetchAt":86400000},
        "\(shas[3])":{"state":"missing","use":"pdf","ext":"","bytes":0,"w":0,"h":0,"pages":0,"fetchAttempt":4},
        "\(shas[4])":{"state":"synced","use":"photo","ext":"heic","bytes":9,"w":4,"h":3,"pages":0,"fetchAttempt":0},
        "\(shas[5])":{"state":"missing","use":"photo","ext":"","bytes":0,"w":0,"h":0,"pages":0,"fetchAttempt":-1}
        }}
        """
        let table = try XCTUnwrap(MediaStore.decodeTable(Data(old.utf8)))
        XCTAssertEqual(table.rows[shas[0]], MediaRow(phase: .missing, use: .photo))
        XCTAssertEqual(table.rows[shas[4]]?.phase, .synced)
        XCTAssertEqual(table.rows[shas[5]]?.fetchAttempt, 0)
        for (sha, answers, next) in [(shas[1], 6, Int64(3_600_000)), (shas[2], 8, 86_400_000), (shas[3], 9, nil)] as [(String, Int, Int64?)] {
            let row = try XCTUnwrap(table.rows[sha])
            XCTAssertEqual(row.fetchAttempt, answers)
            XCTAssertEqual(row.nextFetchAt, next)
            XCTAssertTrue(row.notInCloud)
            // The next empty answer is followed by the wait the earlier build would have taken.
            XCTAssertFalse(MediaRules.fetchIsDue(emptyAnswers: row.fetchAttempt, next: next, now: 0))
        }
        let again = try XCTUnwrap(MediaStore.decodeTable(MediaStore.encodeTable(table)))
        XCTAssertEqual(again, table, "read once as an earlier build's, not twice")
    }

    /// What earlier fetches found is forgotten when the body is here (a paste of the same photo) or goes missing anew.
    func testEmptyAnswersAreForgottenWhenTheBodyComes() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.setRow(body.sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 6, nextFetchAt: 5, emptySince: 1, notInCloud: true))
        XCTAssertTrue(store.isMissingInCloud(body.sha))
        store.adopt(body.imported)
        XCTAssertFalse(store.isMissingInCloud(body.sha))
        XCTAssertEqual(store.row(body.sha)?.fetchAttempt, 0)
        var row = try XCTUnwrap(store.row(body.sha))
        row.phase = .synced
        row.fetchAttempt = 3
        row.emptySince = 1
        row.notInCloud = true
        store.setRow(body.sha, row)
        store.removeFiles(body.sha)
        store.apply(.scanFoundMissing, to: body.sha)
        XCTAssertEqual(store.phase(body.sha), .missing)
        XCTAssertFalse(store.isMissingInCloud(body.sha))
        XCTAssertEqual(store.row(body.sha)?.fetchAttempt, 0)
        XCTAssertNil(store.row(body.sha)?.emptySince)
    }

    func testTheTableOutlivesTheStore() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.adopt(body.imported)
        store.pendingZoneErase = true
        store.account = "_user-a"
        let again = MediaStore(folders: folders)
        XCTAssertEqual(again.phase(body.sha), .local)
        XCTAssertTrue(again.pendingZoneErase)
        XCTAssertEqual(again.account, "_user-a")
        XCTAssertEqual(again.row(body.sha)?.bytes, Int64(body.data.count))
    }

    /// An import whose item did not go on a page: its files go when nothing else wants them; bytes that were here before the
    /// import stay, also while the table does not know them yet (a lost table), and a page that waits for just this photo gets it.
    func testLettingAnImportGoRemovesOnlyItsOwn() throws {
        let store = MediaStore(folders: MediaFixtures.folders())
        var body = try MediaFixtures.writeBody(1, in: store.folders).imported
        store.letGo(body)
        XCTAssertFalse(store.hasBody(body.sha))
        XCTAssertTrue(store.table.rows.isEmpty)
        body = try MediaFixtures.writeBody(2, in: store.folders).imported
        body.wasHere = true
        store.letGo(body)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.folders.bodyURL(sha: body.sha, ext: "jpg").path))
        body = try MediaFixtures.writeBody(3, in: store.folders).imported
        store.setRow(body.sha, MediaRow(phase: .missing, use: .photo))
        store.letGo(body)
        XCTAssertTrue(store.hasBody(body.sha))
        XCTAssertNotEqual(store.phase(body.sha), .missing)
    }

    func testTotalsCountTheBodiesHereAndTheUnsent() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let a = try MediaFixtures.writeBody(1, in: folders, use: .photo)
        let b = try MediaFixtures.writeBody(2, in: folders, use: .photo)
        let c = try MediaFixtures.writeBody(3, in: folders, use: .pdf, ext: "pdf")
        let d = try MediaFixtures.writeBody(4, in: folders, use: .pdfPage, ext: "jpg")
        for body in [a, b, c, d] { store.adopt(body.imported) }
        store.apply(.sendStarted, to: b.sha)
        store.apply(.sendDone, to: b.sha)
        store.setRow(MediaFixtures.sha(9), MediaRow(phase: .missing, use: .photo, bytes: 1_000))
        let summary = store.summary()
        XCTAssertEqual(summary.photos, 2)
        XCTAssertEqual(summary.pdfs, 1, "a PDF counts once (its page picture is not another PDF)")
        XCTAssertEqual(summary.bytes, Int64(a.data.count + b.data.count + c.data.count + d.data.count), "only bodies here")
        XCTAssertEqual(summary.unsent, 3, "a, c, d are local; b is synced; the missing one is not here")
        XCTAssertTrue(summary.hasMedia)
        let totals = store.totals()
        XCTAssertEqual(totals.bytes, summary.bytes)
        XCTAssertEqual(totals.unsent, 3)
        XCTAssertFalse(MediaStore(folders: MediaFixtures.folders()).summary().hasMedia)
    }

    /// 0q-14 (RI-20): only a body iCloud has is left out of the device backup.
    func testOnlySyncedBodiesLeaveTheBackup() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.adopt(body.imported)
        XCTAssertEqual(MediaFixtures.backupFlag(folders.bodyURL(sha: body.sha, ext: "jpg"), settlesAt: false), false, "local stays in the backup")
        store.apply(.sendStarted, to: body.sha)
        XCTAssertEqual(MediaFixtures.backupFlag(folders.bodyURL(sha: body.sha, ext: "jpg"), settlesAt: false), false, "uploading too")
        store.apply(.sendDone, to: body.sha)
        XCTAssertEqual(MediaFixtures.backupFlag(folders.bodyURL(sha: body.sha, ext: "jpg"), settlesAt: true), true, "synced leaves it")
        store.apply(.remoteGone, to: body.sha)
        XCTAssertEqual(store.phase(body.sha), .local)
        XCTAssertEqual(MediaFixtures.backupFlag(folders.bodyURL(sha: body.sha, ext: "jpg"), settlesAt: false), false, "local again: back in")
        XCTAssertFalse(MediaStore.excludesFromBackup(.local))
        XCTAssertFalse(MediaStore.excludesFromBackup(.missing))
        XCTAssertTrue(MediaStore.excludesFromBackup(.synced))
    }

    func testCacheStaysWithin64MBAndEmptiesOnAMemoryWarning() async throws {
        XCTAssertEqual(MediaStore.cacheLimit, 64 * 1024 * 1024)
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        var shas: [String] = []
        for n in 0..<6 {
            let picture = MediaFixtures.image(width: 2048, height: 2048, red: CGFloat(n) / 6)
            let data = try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg"))
            let imported = try PhotoImport.write(data, ext: "jpg", use: .photo, image: picture, folders: folders)
            store.adopt(imported)
            shas.append(imported.sha)
        }
        for sha in shas {
            let image = await store.loadImage(sha: sha, pixels: 2048, fetchBody: false)
            XCTAssertEqual(image?.width, 2048)
            XCTAssertLessThanOrEqual(store.cacheBytes, MediaStore.cacheLimit)
        }
        XCTAssertGreaterThan(store.cacheBytes, 32 * 1024 * 1024, "the newest pictures stay")
        #if canImport(UIKit)
        NotificationCenter.default.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
        #else
        store.purgeCache()
        #endif
        XCTAssertEqual(store.cacheBytes, 0)
    }

    /// `image(sha:pixels:)` never decodes on the caller: nil first, the picture after `imageDidArrive`.
    func testImageDecodesOffTheCallerAndSaysWhenItArrived() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let picture = MediaFixtures.image(width: 800, height: 600)
        let data = try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg"))
        let imported = try PhotoImport.write(data, ext: "jpg", use: .photo, image: picture, folders: folders)
        store.adopt(imported)
        let arrived = expectation(forNotification: MediaStore.imageDidArrive, object: store) { note in
            (note.userInfo?["sha"] as? String) == imported.sha
        }
        XCTAssertNil(store.image(sha: imported.sha, pixels: 800))
        await fulfillment(of: [arrived], timeout: 10)
        let image = try XCTUnwrap(store.image(sha: imported.sha, pixels: 800))
        XCTAssertEqual(image.width, 800)
        XCTAssertEqual(image.height, 600)
        // A sha with neither body nor thumbnail goes to the fetch queue.
        var missing: [String] = []
        store.onMissing = { missing.append($0) }
        XCTAssertNil(store.image(sha: MediaFixtures.sha(77), pixels: 300))
        XCTAssertEqual(missing, [MediaFixtures.sha(77)])
    }

    /// 0q-61 (the lead's decision 6: the paper's `PaperImageBudget`): min(the item's pixels rounded up to a whole px, 64 MB ÷
    /// 4 ÷ the pictures in view as a square rounded down); not set (0): the item's pixels alone.
    func testBudgetedLongSide() {
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 1_200, visibleItems: 1), 1_200)
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 8_000, visibleItems: 1), 4_096)
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 8_000, visibleItems: 30), 747)
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 8_000, visibleItems: 100), 409, "the share, from the body")
        XCTAssertTrue(PaperImageBudget.decodesFromThumbnail(pixels: MediaStore.budgetedLongSide(screen: 8_000, visibleItems: 200)),
                      "under 512: from the thumbnail, smaller")
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 100, visibleItems: 1), 100)
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 99.2, visibleItems: 0), 100, "a whole number of px")
        XCTAssertEqual(MediaStore.budgetedLongSide(screen: 8_000, visibleItems: 0), 8_000, "not set: the caller's pixels")
        for count in [1, 2, 7, 30, 64, 100, 300] {
            let side = MediaStore.budgetedLongSide(screen: 10_000, visibleItems: count)
            XCTAssertLessThanOrEqual(Int(side * side) * 4 * count, MediaStore.cacheLimit, "\(count) square pictures fit together")
        }
    }

    /// 30 pictures over the window, each asked at 2,048 px: decoded within the budget, they fit the cache together, and a
    /// second layout after `imageDidArrive` finds every one of them (no decode pushes another out and starts again).
    func testThirtyPicturesInViewFitTheCacheAndDecodeOnce() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        var shas: [String] = []
        for n in 0..<30 {
            let picture = MediaFixtures.image(width: 1_024, height: 1_024, red: CGFloat(n) / 30)
            let data = try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg"))
            let imported = try PhotoImport.write(data, ext: "jpg", use: .photo, image: picture, folders: folders)
            store.adopt(imported)
            shas.append(imported.sha)
        }
        XCTAssertEqual(Set(shas).count, 30)
        store.visibleItems = 30
        let arrived = expectation(forNotification: MediaStore.imageDidArrive, object: store)
        arrived.expectedFulfillmentCount = 30
        for sha in shas { XCTAssertNil(store.image(sha: sha, pixels: 2_048)) }
        await fulfillment(of: [arrived], timeout: 30)
        XCTAssertEqual(store.decodeCount, 30)
        for sha in shas {
            let image = try XCTUnwrap(store.image(sha: sha, pixels: 2_048), "still in the cache")
            XCTAssertEqual(max(image.width, image.height), 747, "PaperImageBudget.shareSide(visibleItems: 30)")
        }
        XCTAssertEqual(store.decodeCount, 30, "nothing decoded again")
        XCTAssertLessThanOrEqual(store.cacheBytes, MediaStore.cacheLimit)
    }

    /// A damaged file is decoded once, not again on every draw; a new file is decoded again.
    func testADamagedFileIsNotDecodedOnEveryDraw() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.adopt(body.imported)
        XCTAssertNil(store.image(sha: body.sha, pixels: 800))
        XCTAssertEqual(store.decodeCount, 1)
        let deadline = Date().addingTimeInterval(1)
        while Date() < deadline {
            XCTAssertNil(store.image(sha: body.sha, pixels: 800))
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        XCTAssertEqual(store.decodeCount, 1, "the failed decode is remembered")
        let thumb = folders.media.deletingLastPathComponent().appendingPathComponent("thumb.jpg")
        let picture = MediaFixtures.image(width: 64, height: 48)
        try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg")).write(to: thumb)
        try store.storeThumb(from: thumb, sha: body.sha)
        let arrived = expectation(forNotification: MediaStore.imageDidArrive, object: store) { note in
            (note.userInfo?["sha"] as? String) == body.sha
        }
        XCTAssertNil(store.image(sha: body.sha, pixels: 300))
        XCTAssertEqual(store.decodeCount, 2, "a new file is decoded")
        await fulfillment(of: [arrived], timeout: 10)
    }

    func testEraseAllEmptiesTheFoldersAndKeepsThePendingErase() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.adopt(body.imported)
        try FileManager.default.createDirectory(at: folders.thumbs, withIntermediateDirectories: true)
        try Data("thumb".utf8).write(to: folders.thumbURL(sha: body.sha))
        store.pendingZoneErase = true
        try store.eraseAll()
        XCTAssertFalse(store.hasBody(body.sha))
        XCTAssertFalse(store.hasThumb(body.sha))
        XCTAssertTrue(store.table.rows.isEmpty)
        XCTAssertTrue(store.pendingZoneErase, "the zone's erase may still be due")
        XCTAssertTrue(MediaStore(folders: folders).pendingZoneErase)
    }

    /// 0q-45: no file date or size API in `Media/` (the privacy manifest keeps its two reasons; sizes are in the table).
    func testNoFileDateOrSizeAPIs() throws {
        let forbidden = ["creationDate", "contentModificationDate", "modificationDate", "fileSize", "attributesOfItem",
                         "fileAllocatedSize", "totalFileAllocatedSize", "volumeAvailableCapacity", "systemFreeSize",
                         "fileModificationDate", "fileCreationDate", "stat(", "fstat(", "lstat(", "getattrlist"]
        for name in try MediaFixtures.mediaSourceNames() {
            let code = try MediaFixtures.code("Sources/TegakiCalendar/Media/\(name)")
            for word in forbidden {
                XCTAssertFalse(code.contains(word), "\(name) uses \(word)")
            }
        }
        // A file's length is read by seeking to its end.
        XCTAssertTrue(try MediaFixtures.code("Sources/TegakiCalendar/Media/MediaStore.swift").contains("seekToEnd"))
    }
}

// MARK: - Shared fixtures of the media tests

@MainActor
enum MediaFixtures {
    struct Body {
        var data: Data
        var sha: String
        var imported: MediaImported
    }

    static let repository = URL(fileURLWithPath: "\(#filePath)")
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    /// A new empty pair of folders under the temporary folder.
    static func folders() -> MediaFolders {
        MediaFolders.temporary("media-tests-" + UUID().uuidString.lowercased())
    }

    /// A made-up sha256 (64 hexadecimal characters) for rows without files.
    static func sha(_ n: Int) -> String {
        String(repeating: "0", count: 60) + String(format: "%04x", n)
    }

    /// The bytes of a body numbered `n`, and their real sha256.
    static func bodyData(_ n: Int) -> (data: Data, sha: String) {
        let data = Data("media test body \(n)".utf8)
        return (data, PhotoImport.sha256(data))
    }

    /// Writes body `n` into the folders (as an importer would) and returns it with its `MediaImported`.
    static func writeBody(_ n: Int, in folders: MediaFolders, use: MediaUse = .photo, ext: String = "jpg") throws -> Body {
        let (data, sha) = bodyData(n)
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        try data.write(to: folders.bodyURL(sha: sha, ext: ext))
        let imported = MediaImported(sha: sha, use: use, ext: ext, bytes: Int64(data.count), w: 40, h: 30, pages: use == .pdf ? 2 : 0)
        return Body(data: data, sha: sha, imported: imported)
    }

    /// The file's backup flag once it reads `expected`, or the last value read after `seconds`. The flag goes through
    /// the file system: a change right after the opposite one can land a moment later (seen on the first change in a
    /// process), so the test waits for it instead of reading once.
    static func backupFlag(_ url: URL, settlesAt expected: Bool, seconds: TimeInterval = 2) -> Bool? {
        let deadline = Date().addingTimeInterval(seconds)
        var value: Bool?
        repeat {
            var fresh = URL(fileURLWithPath: url.path)
            fresh.removeAllCachedResourceValues()
            value = try? fresh.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup
            if value == expected { return value }
            Thread.sleep(forTimeInterval: 0.02)
        } while Date() < deadline
        return value
    }

    /// A lower-case UUID numbered `n`.
    static func uuid(_ n: Int) -> String {
        "00000000-0000-4000-8000-" + String(format: "%012x", n)
    }

    /// A month page whose items are photos of `photos` and PDFs of (`img`, `doc`) pairs.
    static func page(_ pageId: String, photos: [String] = [], pdfs: [(img: String, doc: String)] = [], labels: [String] = [],
                     updatedAt: Int = 1) -> InkPage {
        var items: [String: JSONValue] = [:]
        var n = 0
        for img in photos {
            n += 1
            let item = PaperItem(id: uuid(n), kind: .photo, cell: "2026-12-0\(min(n, 9))", rect: CGRect(x: 4, y: 4, width: 100, height: 80),
                                 t: Int64(n), day: "2026-12-0\(min(n, 9))", img: img, iw: 40, ih: 30, ib: 10)
            items[item.id] = item.jsonValue
        }
        for pdf in pdfs {
            n += 1
            let item = PaperItem(id: uuid(n), kind: .pdf, cell: "memo", rect: CGRect(x: 4, y: 4, width: 100, height: 120), t: Int64(n),
                                 img: pdf.img, iw: 40, ih: 30, ib: 10, doc: pdf.doc, db: 20, page: 1, pages: 2, name: "doc")
            items[item.id] = item.jsonValue
        }
        for text in labels {
            n += 1
            let item = PaperItem(id: uuid(n), kind: .text, cell: "memo", rect: CGRect(x: 4, y: 4, width: 192, height: 40), t: Int64(n),
                                 text: text, color: "yellow", size: 16)
            items[item.id] = item.jsonValue
        }
        return InkPage(pageId: pageId, updatedAt: updatedAt, unknownStrokes: items)
    }

    /// A plain sRGB picture of one colour (`alpha` < 1 makes it transparent).
    nonisolated static func image(width: Int, height: Int, red: CGFloat = 0.2, green: CGFloat = 0.5, blue: CGFloat = 0.8,
                                  alpha: CGFloat = 1) -> CGImage {
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.clear(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        // A dark corner (top left in the picture's own orientation) to see the orientation applied.
        context.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: alpha))
        context.fill(CGRect(x: 0, y: height - max(height / 8, 1), width: max(width / 8, 1), height: max(height / 8, 1)))
        return context.makeImage()!
    }

    /// `image` written as `type` with `properties` (metadata to be stripped).
    nonisolated static func encoded(_ image: CGImage, type: String, properties: [CFString: Any]? = nil) -> Data {
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data as CFMutableData, type as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, (properties ?? [:]) as CFDictionary)
        CGImageDestinationFinalize(destination)
        return data as Data
    }

    /// A PDF of `pages` (sizes in pt), optionally with passwords, each page rotated by `rotation`.
    nonisolated static func pdf(pages: [CGSize], userPassword: String? = nil, ownerPassword: String? = nil) -> Data {
        let data = NSMutableData()
        var info: [CFString: Any] = [kCGPDFContextTitle: "test"]
        if let userPassword { info[kCGPDFContextUserPassword] = userPassword }
        if let ownerPassword { info[kCGPDFContextOwnerPassword] = ownerPassword; info[kCGPDFContextAllowsCopying] = false }
        let consumer = CGDataConsumer(data: data as CFMutableData)!
        var box = CGRect(origin: .zero, size: pages.first ?? CGSize(width: 100, height: 100))
        let context = CGContext(consumer: consumer, mediaBox: &box, info as CFDictionary)!
        for size in pages {
            var pageBox = CGRect(origin: .zero, size: size)
            let pageInfo = [kCGPDFContextMediaBox: Data(bytes: &pageBox, count: MemoryLayout<CGRect>.size)] as CFDictionary
            context.beginPDFPage(pageInfo)
            context.setFillColor(CGColor(srgbRed: 0.1, green: 0.3, blue: 0.6, alpha: 1))
            context.fill(CGRect(x: size.width * 0.1, y: size.height * 0.1, width: size.width * 0.3, height: size.height * 0.3))
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    /// A file of `bytes` bytes (sparse: written without filling it).
    nonisolated static func sparseFile(_ url: URL, bytes: UInt64, head: Data = Data()) throws {
        FileManager.default.createFile(atPath: url.path, contents: head)
        let handle = try FileHandle(forWritingTo: url)
        try handle.truncate(atOffset: bytes)
        try handle.close()
    }

    /// The names of the files in Sources/TegakiCalendar/Media.
    static func mediaSourceNames() throws -> [String] {
        let folder = repository.appendingPathComponent("Sources/TegakiCalendar/Media")
        return try FileManager.default.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".swift") }.sorted()
    }

    static func source(_ path: String) throws -> String {
        try String(contentsOf: repository.appendingPathComponent(path), encoding: .utf8)
    }

    /// The source without its comments (`//` to the end of the line, `/* … */`); strings are kept.
    static func code(_ path: String) throws -> String {
        stripComments(try source(path))
    }

    static func stripComments(_ text: String) -> String {
        var out = ""
        var index = text.startIndex
        var inString = false
        while index < text.endIndex {
            let rest = text[index...]
            if !inString, rest.hasPrefix("//") {
                index = text[index...].firstIndex(of: "\n") ?? text.endIndex
                continue
            }
            if !inString, rest.hasPrefix("/*"), let end = text[index...].range(of: "*/") {
                index = end.upperBound
                continue
            }
            let character = text[index]
            if character == "\"" {
                let previous = index > text.startIndex ? text[text.index(before: index)] : " "
                if previous != "\\" { inString.toggle() }
            }
            if character == "\n" { inString = false }
            out.append(character)
            index = text.index(after: index)
        }
        return out
    }
}
