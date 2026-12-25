import QuickLook
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 8 and 19, §3.6, §3.9's 「大きく見る」; 0q-20, 0q-25): the big view of a photo or a
// PDF. The body on this device goes to Quick Look whatever the network, with Quick Look's markup off (nothing pasted is
// written into); without it: 「まだ届いていません」 and the screen fetches it, in Low Data Mode the words are a button and
// nothing is fetched by itself, and a body missing from iCloud says so. The words are ja.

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
        XCTAssertFalse(ItemPreview.shouldFetch(state))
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
