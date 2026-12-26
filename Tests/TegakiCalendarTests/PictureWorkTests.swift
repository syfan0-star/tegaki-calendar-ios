import CoreGraphics
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.10, §3.19): the blocking work on pictures runs on a queue of its own (`PictureWork`). In a
// task it stopped for good as soon as as many photos were asked for at once as the device has cores: ImageIO's HEIC decoder
// waits for other threads while it holds the one of Swift's pool. A test here that goes back to that fails when its time is
// over (`limit`) and leaves the pool stuck: run this class alone then.

@MainActor
final class PictureWorkTests: XCTestCase {
    /// How long to wait for what a working app has done after a second or two (a busy runner is many times slower). Once
    /// something did not come in that time, nothing does: the tests after it wait a moment only.
    private static var limit: TimeInterval = 60

    /// Turns the main run loop until `done`, at most `limit`: a test must end also when nothing comes any more.
    private func spin(until done: () -> Bool) {
        let end = Date().addingTimeInterval(Self.limit)
        while !done(), Date() < end { RunLoop.main.run(mode: .default, before: Date().addingTimeInterval(0.01)) }
        if !done() { Self.limit = 1 }
    }

    /// The bytes of a photo as a paste stores it (HEIC where this system writes it), 2,048 px wide, with something in every tile.
    /// Made once, before anything can be stuck: the encoder waits for other threads too.
    private static let photo = Result { try makePhoto() }

    private static func makePhoto() throws -> (Data, String) {
        let width = 2_048, height = 1_536
        let context = try XCTUnwrap(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        for n in 0..<192 {
            context.setFillColor(CGColor(srgbRed: CGFloat(n % 7) / 7, green: CGFloat(n % 11) / 11, blue: CGFloat(n % 5) / 5, alpha: 1))
            context.fill(CGRect(x: n % 16 * 128, y: n / 16 * 128, width: 128, height: 128))
        }
        return try PhotoImport.encode(try XCTUnwrap(context.makeImage()), sourceProperties: nil)
    }

    /// A store with `count` bodies on this device and no thumbnail, so that each is decoded from its body.
    private func store(photos count: Int) throws -> (MediaStore, [String]) {
        let (data, ext) = try Self.photo.get()
        let folders = MediaFixtures.folders()
        let shas = (1...count).map(MediaFixtures.sha)
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        for sha in shas { try data.write(to: folders.bodyURL(sha: sha, ext: ext)) }
        return (MediaStore(folders: folders), shas)
    }

    /// Asks for all the photos in one go, as the layout of a page does, and gives the ones that came. `meanwhile` runs right
    /// after the asking.
    private func ask(_ store: MediaStore, _ shas: [String], meanwhile: () -> Void = {}) -> Set<String> {
        let came = Came()
        let observer = NotificationCenter.default.addObserver(forName: MediaStore.imageDidArrive, object: store, queue: nil) { note in
            if let sha = note.userInfo?[PaperItemImages.shaKey] as? String { came.shas.insert(sha) }
        }
        defer { NotificationCenter.default.removeObserver(observer) }
        for sha in shas { XCTAssertNil(store.image(sha: sha, pixels: 700)) }
        meanwhile()
        spin { came.shas.count == shas.count }
        return came.shas
    }

    func testManyPhotosAskedForAtOnceAllCome() throws {
        for count in [12, 40] {
            let (store, shas) = try store(photos: count)
            let start = Date()
            let came = ask(store, shas)
            print("PICTUREWORK \(count) photos: \(came.count) came in \(String(format: "%.2f", Date().timeIntervalSince(start))) s")
            guard came == Set(shas) else { return XCTFail("\(came.count) of \(count) photos came") }
            XCTAssertEqual(store.decodeCount, count)
            XCTAssertTrue(shas.allSatisfy { store.image(sha: $0, pixels: 700) != nil }, "all are held at once")
        }
    }

    /// The other tasks of the app (the scan of the pages for iCloud among them) go on while 40 photos are decoded.
    func testOtherTasksRunWhileThePhotosAreDecoded() throws {
        let (store, shas) = try store(photos: 40)
        var ran = false
        let came = ask(store, shas) {
            Task.detached(priority: .utility) { await MainActor.run { ran = true } }
            spin { ran }
        }
        XCTAssertTrue(ran, "a task of the priority of the pages' scan")
        XCTAssertEqual(came.count, 40)
    }

    /// The importer reads the same HEIC files: many at once end as well.
    func testManyImportsAtOnceAllEnd() throws {
        let (data, ext) = try Self.photo.get()
        let store = MediaStore(folders: MediaFixtures.folders())
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("picture-work-\(UUID().uuidString).\(ext)")
        try data.write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        var ended = 0
        for _ in 0..<12 {
            Task { @MainActor in
                let read = try? await PhotoImport.readPicture(at: file, store: store, copy: true, origin: .picker)
                XCTAssertEqual(read?.w, 2_048)
                ended += 1
            }
        }
        spin { ended == 12 }
        XCTAssertEqual(ended, 12)
    }

    func testItRunsAFewAtATimeInTheOrderAskedOffTheMainThread() {
        let log = Log()
        var ended = 0
        for n in 0..<8 {
            Task { @MainActor in
                let given = await PictureWork.run { () -> Int in
                    log.start(n)
                    Thread.sleep(forTimeInterval: 0.02)
                    log.end()
                    return n * 10
                }
                XCTAssertEqual(given, n * 10)
                ended += 1
            }
        }
        spin { ended == 8 }
        XCTAssertEqual(ended, 8)
        XCTAssertEqual(log.started.sorted(), Array(0..<8))
        // Two that start in the same moment may write their line either way.
        XCTAssertTrue(zip(log.started, log.started.dropFirst(PictureWork.width)).allSatisfy { $0 < $1 }, "in the order asked: \(log.started)")
        XCTAssertLessThanOrEqual(log.most, PictureWork.width)
        XCTAssertFalse(log.onMain)
    }

    func testAFailureComesBackAsItself() {
        var failure: Error?
        Task { @MainActor in
            do { try await PictureWork.run { () throws -> Void in throw PDFImport.Failure.tooLarge } } catch { failure = error }
        }
        spin { failure != nil }
        XCTAssertEqual(failure as? PDFImport.Failure, .tooLarge)
    }
}

/// What a notification observer saw (its block is `@Sendable`; the posts come on the main actor).
private final class Came: @unchecked Sendable {
    var shas = Set<String>()
}

private final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var running = 0
    private(set) var started: [Int] = []
    private(set) var most = 0
    private(set) var onMain = false

    func start(_ n: Int) {
        lock.withLock {
            started.append(n)
            running += 1
            most = max(most, running)
            onMain = onMain || Thread.isMainThread
        }
    }

    func end() { lock.withLock { running -= 1 } }
}
