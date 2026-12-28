import Layout
import UIKit
import UniformTypeIdentifiers
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.1 rows 1–6, §3.8, §3.9, §3.12, §3.14; the lead's L287 decision 12): 「貼る」. A press on the
// year page, while read only and on a full page opens no menu (in that order; read only goes the paywall's way, paste is
// drawing); the menu has 「写真」「ファイル」「文字の札」; 10 photos at most, the photos beyond the page's room are counted
// in a toast; a photo of the picker goes in with the origin `.picker` (no 50 MB limit) and its own copy is removed, the
// file picker's with `.file` (copied first) and a PDF to the PDF import; the failures' toasts. The words are ja.

@MainActor
final class PasteMenuTests: XCTestCase {
    func testAPressOpensTheMenuOrRefuses() {
        for kind in [PageKind.day, .week, .month] {
            XCTAssertEqual(PasteMenuLogic.press(kind: kind, canEdit: true, room: 30), .menu, "\(kind)")
            XCTAssertEqual(PasteMenuLogic.press(kind: kind, canEdit: true, room: 1), .menu, "\(kind)")
            XCTAssertEqual(PasteMenuLogic.press(kind: kind, canEdit: false, room: 30), .refuse(.readOnly), "\(kind)")
            XCTAssertEqual(PasteMenuLogic.press(kind: kind, canEdit: true, room: 0), .refuse(.full), "\(kind)")
        }
        XCTAssertEqual(PasteMenuLogic.press(kind: .year, canEdit: true, room: 30), .refuse(.yearPage))
        XCTAssertEqual(PasteMenuLogic.press(kind: .year, canEdit: false, room: 0), .refuse(.yearPage),
                       "the year page refuses first, whatever the subscription")
        XCTAssertEqual(PasteMenuLogic.press(kind: .day, canEdit: false, room: 0), .refuse(.readOnly),
                       "read only before a full page: the paywall's way")
    }

    func testTheRefusalsWords() {
        XCTAssertEqual(PasteRefusal.yearPage.toastText, "年のページには貼れません。日・週・月のページで貼ってください")
        XCTAssertEqual(PasteRefusal.full.toastText, "このページにはこれ以上貼れません（30 個まで）")
        XCTAssertEqual(PasteRefusal.importing.toastText, "取り込んでいます…", "the paste before is on its way")
        XCTAssertNil(PasteRefusal.readOnly.toastText, "read only: the screen's blocked(.draw), no new words")
        XCTAssertEqual(PasteRefusal.gatedAction, .draw, "§3.14: paste is drawing")
    }

    func testTheMenu() {
        XCTAssertEqual(PasteChoice.allCases, [.photo, .file, .label])
        XCTAssertEqual(PasteChoice.allCases.map(\.title), ["写真", "ファイル", "文字の札"])
        XCTAssertEqual(PasteChoice.allCases.map(\.identifier), ["toolbar.paste.photo", "toolbar.paste.file", "toolbar.paste.label"])
        XCTAssertEqual(PasteMenuButton.identifier, "toolbar.paste")
        XCTAssertEqual(PasteMenuButton.title, "貼る")
        XCTAssertEqual(PasteMenuButton.hint, "写真・ファイル・文字の札を貼ります")
    }

    func testTenPhotosAtMostAndTheRoom() {
        XCTAssertEqual(PasteMenuLogic.maxPhotos, 10)
        XCTAssertTrue(PasteMenuLogic.split(picked: 10, room: 3) == (3, 7), "§3.1 row 6: 3 pasted, 7 told")
        XCTAssertTrue(PasteMenuLogic.split(picked: 4, room: 30) == (4, 0))
        XCTAssertTrue(PasteMenuLogic.split(picked: 2, room: 0) == (0, 2))
        XCTAssertTrue(PasteMenuLogic.split(picked: 0, room: 5) == (0, 0))
        XCTAssertNil(PasteMenuLogic.skippedText(0))
        XCTAssertEqual(PasteMenuLogic.skippedText(7), "7 枚は貼りませんでした（1 ページ 30 個まで）")
        XCTAssertEqual(PasteMenuLogic.skippedText(1), "1 枚は貼りませんでした（1 ページ 30 個まで）")
        XCTAssertNil(PasteMenuLogic.pageChangedText(0))
        XCTAssertEqual(PasteMenuLogic.pageChangedText(2), "2 枚は貼りませんでした（ページが変わったため）")
    }

    // MARK: The origin of a picked file (L287 decision 12)

    func testThePickersFilesAndTheirOrigins() {
        let photo = PasteFile.fromPicker(URL(fileURLWithPath: "/x/IMG_0001.HEIC"))
        XCTAssertEqual(photo.kind, .picture)
        XCTAssertEqual(photo.origin, .picker, "a photo of the picker: no 50 MB limit")
        XCTAssertFalse(photo.copy)
        XCTAssertTrue(photo.temporary, "this app's own copy is removed after the import")
        let picture = PasteFile.fromImporter(URL(fileURLWithPath: "/x/scan.png"))
        XCTAssertEqual(picture.kind, .picture)
        XCTAssertEqual(picture.origin, .file, "a file of the file picker: the 50 MB limit")
        XCTAssertTrue(picture.copy, "a security-scoped file is copied first")
        XCTAssertFalse(picture.temporary, "the person's own file is never removed")
        let pdf = PasteFile.fromImporter(URL(fileURLWithPath: "/x/旅程.PDF"))
        XCTAssertEqual(pdf.kind, .pdf)
        XCTAssertEqual(pdf.origin, .file)
        XCTAssertEqual(PasteFile.fromImporter(URL(fileURLWithPath: "/x/unknown")).kind, .picture)
        XCTAssertEqual(PasteMenuLogic.fileTypes, [.pdf, .image])
    }

    func testAPickedPhotoIsKeptUnderANewNameAndRemovedAfterItsImport() async throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent("paste-tests-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        let source = base.appendingPathComponent("IMG_0001.PNG")
        try XCTUnwrap(Self.picture()).write(to: source)
        let kept = try PasteMenuLogic.keep(source, in: base)
        XCTAssertEqual(kept.deletingLastPathComponent().lastPathComponent, PasteMenuLogic.keepFolderName)
        XCTAssertEqual(kept.pathExtension, "png")
        XCTAssertNotEqual(kept.lastPathComponent, source.lastPathComponent, "the file's own name is not kept")
        let store = MediaStore(folders: MediaFixtures.folders())
        let imported = try await PasteImport.importPicture(PasteFile.fromPicker(kept), store: store)
        XCTAssertEqual(imported.use, .photo)
        XCTAssertGreaterThan(imported.w, 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: kept.path), "the copy is removed")
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path), "the picked file itself is not this app's to remove")
    }

    func testAFilePickersPictureIsNotRemoved() async throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent("paste-tests-" + UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        let source = base.appendingPathComponent("scan.png")
        try XCTUnwrap(Self.picture()).write(to: source)
        let store = MediaStore(folders: MediaFixtures.folders())
        _ = try await PasteImport.importPicture(PasteFile.fromImporter(source), store: store)
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path))
    }

    // MARK: The failures' words

    func testTheFailuresWords() {
        XCTAssertEqual(PasteMenuLogic.failure(PhotoImport.Failure.tooLarge), .imageTooLarge)
        XCTAssertEqual(PasteMenuLogic.failure(PhotoImport.Failure.unreadable), .photoFailed)
        XCTAssertEqual(PasteMenuLogic.failure(PhotoImport.Failure.writeFailed), .photoFailed)
        XCTAssertEqual(PasteMenuLogic.failure(PDFImport.Failure.tooLarge), .pdfTooLarge)
        XCTAssertEqual(PasteMenuLogic.failure(PDFImport.Failure.refused), .pdfRefused)
        XCTAssertEqual(PasteMenuLogic.failure(CocoaError(.fileReadNoPermission)), .photoFailed)
        XCTAssertEqual(PasteMenuLogic.failureText(PhotoImport.Failure.tooLarge), "この画像は大きすぎて貼れません")
        XCTAssertEqual(PasteMenuLogic.failureText(PDFImport.Failure.tooLarge), "大きすぎて貼れません（20 MB まで）")
        XCTAssertEqual(PasteMenuLogic.failureText(PDFImport.Failure.refused), "この PDF は貼れません")
        XCTAssertEqual(PasteMenuLogic.failureText(PhotoImport.Failure.unreadable), "この写真は貼れません")
    }

    private static func picture() -> Data? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30))
        return renderer.image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 30))
        }.pngData()
    }
}
