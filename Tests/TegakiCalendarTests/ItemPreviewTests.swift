import InkModel
import QuickLook
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 8 and 19, §3.6, §3.9's 「大きく見る」; 0q-20, 0q-25): the big view of a photo or a
// PDF. The body on this device goes to Quick Look whatever the network, with Quick Look's markup off (nothing pasted is
// written into); without it: 「まだ届いていません」 and the screen fetches it, in Low Data Mode the words are a button and
// nothing is fetched by itself, and a body missing from iCloud says so and is asked for once more. While it waits the view
// follows the thumbnail that comes and the words that change (`PaperItemBodyWait`). The words are ja.

@MainActor
final class ItemPreviewTests: XCTestCase {
    private let body = URL(fileURLWithPath: "/media/abc.heic")

    func testTheBodyWins() {
        XCTAssertEqual(ItemPreview.state(bodyURL: body, lowData: true, missingInCloud: true), .ready(body))
        XCTAssertFalse(ItemPreview.shouldFetch(.ready(body)))
        XCTAssertNil(ItemPreview.message(.ready(body)))
    }

    func testNotArrivedFetches() {
        let state = ItemPreview.state(bodyURL: nil, lowData: false, missingInCloud: false)
        XCTAssertEqual(state, .notArrived)
        XCTAssertTrue(ItemPreview.shouldFetch(state))
        XCTAssertEqual(ItemPreview.message(state), "まだ届いていません")
    }

    func testLowDataFetchesOnlyOnATap() {
        let state = ItemPreview.state(bodyURL: nil, lowData: true, missingInCloud: false)
        XCTAssertEqual(state, .lowData)
        XCTAssertFalse(ItemPreview.shouldFetch(state), "§3.6: not by itself in Low Data Mode")
        XCTAssertEqual(ItemPreview.message(state), "省データモードのため、元の写真を取っていません")
    }

    func testMissingInCloud() {
        let state = ItemPreview.state(bodyURL: nil, lowData: true, missingInCloud: true)
        XCTAssertEqual(state, .missingInCloud)
        XCTAssertTrue(ItemPreview.shouldFetch(state), "the other device may have sent it since")
        XCTAssertEqual(ItemPreview.message(state), "元の写真が iCloud にありません")
    }

    /// D2's X2: a PDF's words name the PDF; a photo's stay 「元の写真」, and the words that name neither are the same.
    func testAPDFsWordsNameThePDF() {
        XCTAssertEqual(ItemPreview.message(.lowData, kind: .pdf), "省データモードのため、元の PDF を取っていません")
        XCTAssertEqual(ItemPreview.message(.missingInCloud, kind: .pdf), "元の PDF が iCloud にありません")
        XCTAssertEqual(ItemPreview.message(.notArrived, kind: .pdf), "まだ届いていません")
        XCTAssertNil(ItemPreview.message(.ready(body), kind: .pdf))
        XCTAssertEqual(ItemPreview.message(.lowData, kind: .photo), "省データモードのため、元の写真を取っていません")
        XCTAssertEqual(ItemPreview.message(.missingInCloud, kind: .photo), "元の写真が iCloud にありません")
        XCTAssertEqual(ItemPreview.message(.notArrived, kind: .photo), "まだ届いていません")
        XCTAssertEqual(ItemPreview(state: .lowData, onDone: {}).kind, .photo, "a photo unless told")
    }

    // MARK: - Waiting for the body (`PaperItemBodyWait`)

    /// Nothing tells the open view that the body has come to iCloud, or that the network is back: it asks again by itself after
    /// 10, 20 and 30 s, then every minute, until it has the body or is closed. In Low Data Mode only after the tap.
    func testTheOpenViewAsksAgainWhileItWaits() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let (data, sha) = MediaFixtures.bodyData(7)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 6, emptySince: 1, notInCloud: true))
        let asked = Asked()
        var pauses: [TimeInterval] = []
        var wait = PaperItemBodyWait(item: photo(sha), store: store, lowData: { false }) { _, userAsked in
            asked.fetches.append(userAsked)
            guard asked.fetches.count == 7 else { return false }
            try? data.write(to: folders.bodyURL(sha: sha, ext: "jpg"))
            return true
        } pause: {
            pauses.append($0)
            if pauses.count >= 20 { throw CancellationError() } // a view that asks for nothing must not wait for ever here
        }
        await wait.opened()
        await wait.staysOpen()
        XCTAssertEqual(pauses, [10, 20, 30, 60, 60, 60])
        XCTAssertEqual(asked.fetches, Array(repeating: false, count: 7))
        XCTAssertEqual(wait.state, .ready(folders.bodyURL(sha: sha, ext: "jpg")))
        await wait.staysOpen()
        XCTAssertEqual(pauses.count, 6, "it is here: nothing more")

        // Closed: the pause ends with the view's task, and nothing is asked for.
        let other = MediaFixtures.sha(5)
        asked.fetches = []
        wait = PaperItemBodyWait(item: photo(other), store: store, lowData: { false }) { _, userAsked in
            asked.fetches.append(userAsked)
            return false
        } pause: { _ in
            throw CancellationError()
        }
        await wait.staysOpen()
        XCTAssertEqual(asked.fetches, [])

        // Low Data Mode: only after the tap.
        var n = 0
        wait = PaperItemBodyWait(item: photo(other), store: store, lowData: { true }) { _, userAsked in
            asked.fetches.append(userAsked)
            return false
        } pause: { _ in
            n += 1
            if n == 3 { await wait.tapped() }
            if n == 5 { throw CancellationError() }
        }
        await wait.opened()
        await wait.staysOpen()
        XCTAssertEqual(asked.fetches, [true, true, true], "the tap, then twice more")
    }

    private final class Asked {
        var fetches: [Bool] = []
    }

    private func photo(_ sha: String) -> PaperItem {
        PaperItem(id: MediaFixtures.uuid(1), kind: .photo, cell: "2026-12-01", rect: CGRect(x: 4, y: 4, width: 100, height: 80), t: 1,
                  day: "2026-12-01", img: sha, iw: 40, ih: 30, ib: 10)
    }

    /// The view is open and the photo is not in iCloud yet: the words stay 「まだ届いていません」, the body is asked for again when
    /// the thumbnail has come (not before, not for another photo's), and the view turns to Quick Look.
    func testTheOpenViewFollowsWhatComes() async throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let (data, sha) = MediaFixtures.bodyData(7)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo))
        let asked = Asked()
        var there = false
        let wait = PaperItemBodyWait(item: photo(sha), store: store, lowData: { false }) { wanted, userAsked in
            XCTAssertEqual(wanted, sha)
            asked.fetches.append(userAsked)
            guard there else { return false }
            try? data.write(to: folders.bodyURL(sha: sha, ext: "jpg"))
            return true
        }
        XCTAssertEqual(wait.state, .notArrived)
        await wait.opened()
        XCTAssertEqual(asked.fetches, [false])
        XCTAssertEqual(wait.state, .notArrived)
        await wait.statusChanged(MediaFixtures.sha(1))
        await wait.statusChanged(nil)
        XCTAssertEqual(asked.fetches.count, 1, "another photo's news")
        there = true
        await wait.statusChanged(sha)
        XCTAssertEqual(asked.fetches.count, 2)
        XCTAssertEqual(wait.state, .ready(folders.bodyURL(sha: sha, ext: "jpg")))
        await wait.statusChanged(sha)
        XCTAssertEqual(asked.fetches.count, 2)
    }

    /// The first tries end while the view is open: the words change, and nothing is asked for because of it.
    func testTheOpenViewTakesTheWords() async throws {
        let store = MediaStore(folders: MediaFixtures.folders())
        let sha = MediaFixtures.sha(5)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 5, emptySince: 1))
        let asked = Asked()
        let wait = PaperItemBodyWait(item: photo(sha), store: store, lowData: { false }) { _, userAsked in
            asked.fetches.append(userAsked)
            return false
        }
        await wait.opened()
        XCTAssertEqual(wait.state, .notArrived)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 6, emptySince: 1, notInCloud: true))
        await wait.statusChanged(sha)
        XCTAssertEqual(wait.state, .missingInCloud)
        XCTAssertEqual(asked.fetches.count, 1)
        // Opened again: asked once more behind the words.
        let again = PaperItemBodyWait(item: photo(sha), store: store, lowData: { false }) { _, userAsked in
            asked.fetches.append(userAsked)
            return false
        }
        XCTAssertEqual(again.state, .missingInCloud)
        await again.opened()
        XCTAssertEqual(asked.fetches.count, 2)
    }

    /// Low Data Mode: nothing by itself; after the tap the view waits like any other (the words are no button any more).
    func testTheTapInLowDataModeWaits() async throws {
        let store = MediaStore(folders: MediaFixtures.folders())
        let sha = MediaFixtures.sha(5)
        store.setRow(sha, MediaRow(phase: .missing, use: .photo, fetchAttempt: 1, emptySince: 1))
        let asked = Asked()
        let wait = PaperItemBodyWait(item: photo(sha), store: store, lowData: { true }) { _, userAsked in
            asked.fetches.append(userAsked)
            return false
        }
        XCTAssertEqual(wait.state, .lowData)
        await wait.opened()
        await wait.statusChanged(sha)
        XCTAssertEqual(asked.fetches, [], "§3.6: not by itself in Low Data Mode")
        await wait.tapped()
        XCTAssertEqual(asked.fetches, [true])
        XCTAssertEqual(wait.state, .notArrived)
        await wait.statusChanged(sha)
        XCTAssertEqual(asked.fetches, [true, true], "the person asked: also when its thumbnail comes")
    }

    func testQuickLookShowsTheOneFileWithoutMarkup() {
        var done = 0
        let coordinator = QuickLookPreview.Coordinator(url: body, onDone: { done += 1 })
        let controller = QLPreviewController()
        XCTAssertEqual(coordinator.numberOfPreviewItems(in: controller), 1)
        XCTAssertEqual(coordinator.previewController(controller, previewItemAt: 0).previewItemURL, body)
        XCTAssertEqual(coordinator.previewController(controller, editingModeFor: body as NSURL), .disabled,
                       "§1.4: a pasted PDF or photo is never written into")
        coordinator.done()
        XCTAssertEqual(done, 1)
        XCTAssertEqual(ItemPreview.identifier, "item.preview")
        XCTAssertEqual(ItemPreview.doneIdentifier, "item.preview.done")
    }

    /// The file's name is its hash: Quick Look's title is the PDF's name, or 「写真」.
    func testQuickLooksTitleIsTheNameNotTheHash() {
        for (name, shown) in [("旅程.pdf", "旅程.pdf"), ("", "写真")] {
            let coordinator = QuickLookPreview.Coordinator(url: body, title: ItemPreview.documentTitle(name), onDone: {})
            let item = coordinator.previewController(QLPreviewController(), previewItemAt: 0)
            XCTAssertEqual(item.previewItemTitle, shown)
            XCTAssertEqual(item.previewItemURL, body)
        }
        let view = QuickLookPreview(url: body, title: "旅程.pdf", onDone: {})
        XCTAssertEqual(view.makeCoordinator().title, "旅程.pdf", "the view hands its title on")
    }
}
