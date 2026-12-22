import DayKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.11, §5.4 MediaSettingsTests; 0q-14, 0q-27, 0q-28): the section 「写真と PDF」 is hidden while
// this device has no body and no item, its total line is filled with the photos, the PDFs and the size, 「送っていない」
// shows only above 0 while iCloud is used, the quota sentence only when iCloud is full, and 「全て消す」's added sentence
// only when this device has media. The words themselves are the translators' (role X); the numbers and the conditions
// are read here.

@MainActor
final class MediaSettingsTests: XCTestCase {
    private func model(photos: Int = 0, pdfs: Int = 0, bytes: Int64 = 0, unsent: Int = 0, quotaFull: Bool = false,
                       hasMedia: Bool = false, usesICloud: Bool = true) -> MediaSettingsModel {
        MediaSettingsModel(photos: photos, pdfs: pdfs, bytes: bytes, unsent: unsent, quotaFull: quotaFull, hasMedia: hasMedia,
                           usesICloud: usesICloud, language: .ja)
    }

    func testTheSectionIsHiddenAtZero() {
        XCTAssertFalse(model().isShown, "no body and no item: the settings stay as they are")
        XCTAssertTrue(model(hasMedia: true).isShown, "an item whose body has not arrived")
        XCTAssertTrue(model(photos: 1, hasMedia: true).isShown)
    }

    func testTheSectionFollowsTheStore() throws {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        XCTAssertFalse(MediaSettingsModel(summary: store.summary(), usesICloud: true).isShown)
        let body = try MediaFixtures.writeBody(1, in: folders)
        store.adopt(body.imported)
        let shown = MediaSettingsModel(summary: store.summary(), usesICloud: true, language: .ja)
        XCTAssertTrue(shown.isShown)
        XCTAssertEqual(shown.photos, 1)
        XCTAssertEqual(shown.unsent, 1)
        XCTAssertEqual(shown.bytes, Int64(body.data.count))
    }

    /// 「この端末: 写真 12・PDF 3、合計 48 MB」: the three values the line is filled with.
    func testTheTotalLine() {
        let line = model(photos: 12, pdfs: 3, bytes: 48 * 1_048_576, hasMedia: true)
        XCTAssertEqual(line.totalArguments, ["12", "3", "48.0 MB"])
        XCTAssertEqual(model(photos: 1, bytes: 2_048, hasMedia: true).totalArguments[2], "2 KB")
        XCTAssertFalse(line.totalText.isEmpty)
    }

    func testUnsentShowsOnlyAboveZeroWhileICloudIsUsed() {
        XCTAssertNotNil(model(unsent: 2, hasMedia: true).unsentText)
        XCTAssertNil(model(unsent: 0, hasMedia: true).unsentText, "not at 0")
        XCTAssertNil(model(unsent: 2, hasMedia: true, usesICloud: false).unsentText, "not on 「この端末のみ」")
    }

    func testTheQuotaSentenceOnlyWhenICloudIsFull() {
        XCTAssertNotNil(model(quotaFull: true, hasMedia: true).quotaText)
        XCTAssertNil(model(quotaFull: false, hasMedia: true).quotaText)
        XCTAssertNil(model(quotaFull: true, hasMedia: true, usesICloud: false).quotaText)
    }

    func testTheEraseSentenceOnlyWithMedia() {
        XCTAssertNil(MediaSettingsModel.eraseSentence(hasMedia: false), "today's words stay")
        XCTAssertNotNil(MediaSettingsModel.eraseSentence(hasMedia: true))
    }

    func testTheIdentifiers() {
        for identifier in [MediaSettingsSection.totalIdentifier, MediaSettingsSection.unsentIdentifier,
                           MediaSettingsSection.quotaIdentifier, MediaSettingsSection.exportIdentifier] {
            XCTAssertTrue(identifier.hasPrefix("settings.media."), identifier)
        }
    }
}
