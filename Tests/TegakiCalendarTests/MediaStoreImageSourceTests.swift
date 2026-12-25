import CoreGraphics
import XCTest
@testable import TegakiCalendar

// 1.7 (brief decision 6; docs/R1_7_CONTRACT.md §3.3): `MediaStore` is the paper's picture source over the paper's one decoded
// cache (`PaperImageCache`, 64 MB). One decode in flight per sha; a smaller original is held whole; an ask at or under 512 px
// is decoded from the thumbnail; `imageDidArrive` is posted only once the picture is held; the status says 「届いていません」
// and 「iCloud にありません」 only when known; a missing body's thumbnail stands in once, not decoded again on every draw.

/// What a notification observer saw (its block is `@Sendable`; the posts come on the main actor).
private final class ArrivalLog: @unchecked Sendable {
    var held: [Bool] = []
    var count = 0
}

/// The statuses read as `statusDidChange` came.
private final class StatusLog: @unchecked Sendable {
    var said: [PaperItemImageStatus] = []
}

@MainActor
final class MediaStoreImageSourceTests: XCTestCase {
    /// Adopts a picture of `width` × `height` (body and its thumbnail, as an import writes them).
    private func adopt(_ store: MediaStore, _ folders: MediaFolders, width: Int, height: Int, red: CGFloat = 0.1) throws -> String {
        let picture = MediaFixtures.image(width: width, height: height, red: red)
        let data = try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg"))
        let imported = try PhotoImport.write(data, ext: "jpg", use: .photo, image: picture, folders: folders)
        store.adopt(imported)
        return imported.sha
    }

    /// The red of the picture drawn into one pixel.
    private static func red(of image: CGImage) -> CGFloat {
        var pixel = [UInt8](repeating: 0, count: 4)
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        pixel.withUnsafeMutableBytes { bytes in
            let context = CGContext(data: bytes.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: space,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return CGFloat(pixel[0]) / 255
    }

    func testItIsThePapersPictureSource() throws {
        let store = MediaStore(folders: MediaFixtures.folders())
        let source: any PaperItemImageSource = store
        XCTAssertEqual(source.status(sha: MediaFixtures.sha(1)), .notArrived)
        XCTAssertEqual(store.cache.limit, MediaStore.cacheLimit, "one cache of 64 MB")
        XCTAssertEqual(MediaStore.imageDidArrive, PaperItemImages.didArrive)
    }

    func testOneDecodeInFlightPerSha() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 1_024, height: 1_024)
        XCTAssertNil(store.image(sha: sha, pixels: 1_000))
        XCTAssertNil(store.image(sha: sha, pixels: 900))
        XCTAssertNil(store.image(sha: sha, pixels: 1_000))
        XCTAssertEqual(store.decodeCount, 1, "asking again while it runs starts no second decode")
        let waited = await store.loadImage(sha: sha, pixels: 1_000, fetchBody: false)
        XCTAssertEqual(waited.map { max($0.width, $0.height) }, 1_000)
        XCTAssertEqual(store.decodeCount, 1, "loadImage waits for the running decode")
    }

    func testASmallerOriginalIsHeldWhole() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 800, height: 600)
        let image = await store.loadImage(sha: sha, pixels: 2_000, fetchBody: false)
        XCTAssertEqual(image?.width, 800)
        XCTAssertEqual(store.decodeCount, 1)
        XCTAssertEqual(store.image(sha: sha, pixels: 4_000)?.width, 800, "whole: any bigger ask is answered")
        XCTAssertEqual(store.decodeCount, 1, "and not decoded again")
    }

    func testAnAskAt512OrLessIsDecodedFromTheThumbnail() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 2_048, height: 2_048, red: 0.1)
        // A thumbnail of another colour, to tell which file was decoded (a file of the same name is never replaced: the
        // import's thumbnail goes first).
        try FileManager.default.removeItem(at: folders.thumbURL(sha: sha))
        let thumb = folders.media.deletingLastPathComponent().appendingPathComponent("thumb-\(UUID().uuidString).jpg")
        try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 512, red: 0.9), type: "public.jpeg")).write(to: thumb)
        try store.storeThumb(from: thumb, sha: sha)
        let smallImage = await store.loadImage(sha: sha, pixels: 300, fetchBody: false)
        let small = try XCTUnwrap(smallImage)
        XCTAssertGreaterThan(Self.red(of: small), 0.7, "from the thumbnail")
        store.purgeCache()
        let bigImage = await store.loadImage(sha: sha, pixels: 1_000, fetchBody: false)
        let big = try XCTUnwrap(bigImage)
        XCTAssertLessThan(Self.red(of: big), 0.3, "from the body")
        XCTAssertEqual(max(big.width, big.height), 1_000)
    }

    func testTheStatusIsSaidOnlyWhenKnown() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        XCTAssertEqual(store.status(sha: MediaFixtures.sha(5)), .notArrived, "no body and no thumbnail here")
        let sha = try adopt(store, folders, width: 64, height: 48)
        XCTAssertEqual(store.status(sha: sha), .loading, "a body here")
        try FileManager.default.removeItem(at: folders.bodyURL(sha: sha, ext: "jpg"))
        XCTAssertEqual(store.status(sha: sha), .loading, "the thumbnail here")
        store.setRow(MediaFixtures.sha(6), MediaRow(phase: .missing, use: .photo, fetchAttempt: 5, emptySince: 1, notInCloud: true))
        XCTAssertEqual(store.status(sha: MediaFixtures.sha(6)), .missingInCloud)
        store.setRow(MediaFixtures.sha(8), MediaRow(phase: .missing, use: .photo, fetchAttempt: 4, emptySince: 1))
        XCTAssertEqual(store.status(sha: MediaFixtures.sha(8)), .notArrived, "asked, but its body may follow its page")
        store.setRow(MediaFixtures.sha(7), MediaRow(phase: .missing, use: .photo, fetchAttempt: 0))
        XCTAssertEqual(store.status(sha: MediaFixtures.sha(7)), .notArrived, "not yet asked of iCloud")
    }

    func testDidArriveIsPostedOnlyOnceThePictureIsHeld() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 640, height: 480)
        let log = ArrivalLog()
        let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.didArrive, object: store, queue: nil) { note in
            MainActor.assumeIsolated {
                guard (note.userInfo?[PaperItemImages.shaKey] as? String) == sha else { return }
                log.held.append(store.cache.image(sha: sha, pixels: 640) != nil)
            }
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        XCTAssertNil(store.image(sha: sha, pixels: 640))
        for _ in 0..<500 where log.held.isEmpty {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertEqual(log.held, [true], "posted on the main actor after the picture is in the cache")
    }

    func testAMissingBodysThumbnailStandsInAndIsNotDecodedOnEveryDraw() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 2_048, height: 1_024)
        try FileManager.default.removeItem(at: folders.bodyURL(sha: sha, ext: "jpg"))
        let arrived = expectation(forNotification: PaperItemImages.didArrive, object: store) { note in
            (note.userInfo?[PaperItemImages.shaKey] as? String) == sha
        }
        XCTAssertNil(store.image(sha: sha, pixels: 2_000))
        await fulfillment(of: [arrived], timeout: 10)
        for _ in 0..<5 {
            let image = try XCTUnwrap(store.image(sha: sha, pixels: 2_000))
            XCTAssertEqual(max(image.width, image.height), 512, "the thumbnail stands in")
        }
        XCTAssertEqual(store.decodeCount, 1, "decoded once, not on every draw")
    }

    /// A picture decoded small (from the thumbnail) is not held whole: a bigger ask decodes again (from the body).
    func testAPictureDecodedSmallIsNotHeldWhole() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 2_048, height: 2_048)
        let smallImage = await store.loadImage(sha: sha, pixels: 256, fetchBody: false)
        XCTAssertEqual(smallImage.map { max($0.width, $0.height) }, 256)
        XCTAssertEqual(store.decodeCount, 1)
        XCTAssertNil(store.cache.image(sha: sha, pixels: 1_024), "the 256 px picture does not answer a 1,024 px ask")
        let bigImage = await store.loadImage(sha: sha, pixels: 1_024, fetchBody: false)
        XCTAssertEqual(bigImage.map { max($0.width, $0.height) }, 1_024)
        XCTAssertEqual(store.decodeCount, 2, "decoded again at the bigger size")
    }

    /// §3.10 rule (a): a thumbnail that arrives for a picture the paper asked for (no file here then) is decoded first, and
    /// `didArrive` is posted once, with the picture held.
    func testAThumbnailArrivingForAnAskIsSaidOnlyOnceHeld() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = MediaFixtures.sha(9)
        var missing: [String] = []
        store.onMissing = { missing.append($0) }
        let log = ArrivalLog()
        let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.didArrive, object: store, queue: nil) { note in
            MainActor.assumeIsolated {
                guard (note.userInfo?[PaperItemImages.shaKey] as? String) == sha else { return }
                log.held.append(store.cache.image(sha: sha, pixels: 300) != nil)
            }
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        XCTAssertNil(store.image(sha: sha, pixels: 300))
        XCTAssertEqual(missing, [sha], "no file: the fetch queue is asked")
        XCTAssertEqual(store.decodeCount, 0)
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let thumb = folders.media.deletingLastPathComponent().appendingPathComponent("thumb-\(UUID().uuidString).jpg")
        try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 384), type: "public.jpeg")).write(to: thumb)
        try store.storeThumb(from: thumb, sha: sha)
        XCTAssertEqual(log.held, [], "not said before the picture is decoded")
        XCTAssertEqual(store.decodeCount, 1, "the thumbnail is decoded at the size asked")
        for _ in 0..<500 where log.held.isEmpty {
            try await Task.sleep(nanoseconds: 10_000_000)
        }
        XCTAssertEqual(log.held, [true], "said once, with the picture in the cache")
        XCTAssertEqual(store.image(sha: sha, pixels: 300).map { max($0.width, $0.height) }, 300)
    }

    /// The words in the frame follow: `statusDidChange` when 「まだ届いていません」 becomes 「元の写真が iCloud にありません」 and
    /// when a file comes, not when nothing a person can read changed.
    func testTheStatusIsSaidWhenItChanges() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = MediaFixtures.sha(11)
        let log = StatusLog()
        let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.statusDidChange, object: store, queue: nil) { note in
            MainActor.assumeIsolated {
                guard (note.userInfo?[PaperItemImages.shaKey] as? String) == sha else { return }
                log.said.append(store.status(sha: sha))
            }
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        XCTAssertEqual(MediaStore.statusDidChange, PaperItemImages.statusDidChange)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo))
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 4, nextFetchAt: 9, emptySince: 1))
        XCTAssertEqual(log.said, [], "an empty answer that changes no word")
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 5, nextFetchAt: 9, emptySince: 1, notInCloud: true))
        XCTAssertEqual(log.said, [.missingInCloud])
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let thumb = folders.media.deletingLastPathComponent().appendingPathComponent("thumb-\(UUID().uuidString).jpg")
        try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 384), type: "public.jpeg")).write(to: thumb)
        try store.storeThumb(from: thumb, sha: sha)
        XCTAssertEqual(log.said, [.missingInCloud, .loading])
    }

    /// A body that arrives without its thumbnail (or before it) is decoded for the frame that waits; a body that arrives for a
    /// thumbnail standing in is said, so the paper asks again and gets the sharp picture.
    func testABodyArrivingReachesThePaper() async throws {
        let picture = MediaFixtures.image(width: 1_600, height: 1_200)
        let data = try XCTUnwrap(PhotoImport.encode(picture, type: "public.jpeg"))
        let sha = PhotoImport.sha256(data)
        for thumbFirst in [false, true] {
            let folders = MediaFixtures.folders()
            let store = MediaStore(folders: folders)
            try FileManager.default.createDirectory(at: folders.incoming, withIntermediateDirectories: true)
            let log = ArrivalLog()
            let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.didArrive, object: store, queue: nil) { _ in log.count += 1 }
            defer { NotificationCenter.default.removeObserver(observer) }
            XCTAssertNil(store.image(sha: sha, pixels: 1_400))
            if thumbFirst {
                let thumb = folders.incoming.appendingPathComponent("thumb")
                try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 384), type: "public.jpeg")).write(to: thumb)
                try store.storeThumb(from: thumb, sha: sha)
                for _ in 0..<500 where log.count < 1 { try await Task.sleep(nanoseconds: 10_000_000) }
                XCTAssertEqual(store.image(sha: sha, pixels: 1_400)?.width, 512, "the thumbnail stands in")
            }
            let before = log.count
            let said = expectation(forNotification: PaperItemImages.statusDidChange, object: store) { note in
                (note.userInfo?[PaperItemImages.shaKey] as? String) == sha
            }
            let body = folders.incoming.appendingPathComponent("body")
            try data.write(to: body)
            try store.storeBody(from: body, sha: sha)
            await fulfillment(of: [said], timeout: 1)
            if thumbFirst { XCTAssertNil(store.image(sha: sha, pixels: 1_400), "asked again: decoded from the body now") }
            for _ in 0..<500 where log.count <= before { try await Task.sleep(nanoseconds: 10_000_000) }
            XCTAssertEqual(store.image(sha: sha, pixels: 1_400)?.width, 1_400, "thumbnail first: \(thumbFirst)")
        }
    }

    /// A thumbnail nobody asked for is put in place and neither decoded nor said.
    func testAThumbnailNobodyAskedForIsNotDecoded() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = MediaFixtures.sha(10)
        let log = ArrivalLog()
        let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.didArrive, object: store, queue: nil) { _ in
            log.count += 1
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let thumb = folders.media.deletingLastPathComponent().appendingPathComponent("thumb-\(UUID().uuidString).jpg")
        try XCTUnwrap(PhotoImport.encode(MediaFixtures.image(width: 512, height: 384), type: "public.jpeg")).write(to: thumb)
        try store.storeThumb(from: thumb, sha: sha)
        try await Task.sleep(nanoseconds: 300_000_000)
        XCTAssertEqual(store.decodeCount, 0)
        XCTAssertEqual(log.count, 0)
        XCTAssertEqual(store.status(sha: sha), .loading, "the thumbnail is here")
    }

    func testEraseAllDuringADecodeHoldsNothing() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let sha = try adopt(store, folders, width: 1_024, height: 768)
        let log = ArrivalLog()
        let observer = NotificationCenter.default.addObserver(forName: PaperItemImages.didArrive, object: store, queue: nil) { _ in
            log.count += 1
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        XCTAssertNil(store.image(sha: sha, pixels: 1_000))
        try store.eraseAll()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertEqual(store.cacheBytes, 0, "the decode that started before 「全て消す」 is not held")
        XCTAssertEqual(log.count, 0)
    }
}
