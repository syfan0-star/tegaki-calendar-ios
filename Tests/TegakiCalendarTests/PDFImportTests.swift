import CoreGraphics
import PDFKit
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.9, §3.17, §3.19 MP-4, §5.4 PDFImportTests; 0q-15, 0q-20, 0q-66; RI-13): the page count and
// the two bodies, the 20 MB limit, a PDF that needs a password refused and one with permissions only accepted, an
// unreadable PDF (also one of no page) and a broken one refused, the page picture in a fixed 2,048 px context (the page's
// size and rotation do not change the memory), 10 s per page through an injected clock, and the chooser's 256 px.

@MainActor
final class PDFImportTests: XCTestCase {
    private func write(_ data: Data, name: String = "doc.pdf", in folders: MediaFolders) throws -> URL {
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let url = folders.media.appendingPathComponent(name)
        try data.write(to: url)
        return url
    }

    func testPageCountAndTheTwoBodies() throws {
        let folders = MediaFixtures.folders()
        let pages = [CGSize(width: 612, height: 792), CGSize(width: 792, height: 612), CGSize(width: 300, height: 300)]
        let url = try write(MediaFixtures.pdf(pages: pages), name: "Report.final.pdf", in: folders)
        let imported = try PDFImport.importPDF(at: url, fileName: "Report.final.pdf", folders: folders)
        XCTAssertEqual(imported.document.pages, 3)
        XCTAssertEqual(imported.document.use, .pdf)
        XCTAssertEqual(imported.document.ext, "pdf")
        XCTAssertEqual(imported.document.sha, try PhotoImport.sha256(fileAt: url))
        XCTAssertEqual(imported.picture.use, .pdfPage)
        XCTAssertEqual(max(imported.picture.w, imported.picture.h), 2_048)
        XCTAssertEqual(imported.picture.w, Int((612.0 / 792.0 * 2_048).rounded()))
        XCTAssertEqual(imported.page, 1)
        XCTAssertEqual(imported.name, "Report.final")
        for body in [imported.document, imported.picture] {
            XCTAssertTrue(FileManager.default.fileExists(atPath: folders.bodyURL(sha: body.sha, ext: body.ext).path))
            XCTAssertTrue(FileManager.default.fileExists(atPath: folders.thumbURL(sha: body.sha).path))
        }
        // 「表示するページ」: page 2 makes another picture.
        let second = try PDFImport.pagePicture(documentURL: folders.bodyURL(sha: imported.document.sha, ext: "pdf"), page: 2, folders: folders)
        XCTAssertNotEqual(second.sha, imported.picture.sha)
        XCTAssertEqual(second.w, 2_048, "the landscape page")
        XCTAssertThrowsError(try PDFImport.pagePicture(documentURL: url, page: 4, folders: folders))
    }

    /// RI-13: over 20 MB is refused by its size, before the PDF is parsed.
    func testOver20MBIsRefused() throws {
        XCTAssertEqual(PDFImport.maxBytes, 20 * 1_048_576)
        let folders = MediaFixtures.folders()
        try FileManager.default.createDirectory(at: folders.media, withIntermediateDirectories: true)
        let url = folders.media.appendingPathComponent("big.pdf")
        try MediaFixtures.sparseFile(url, bytes: 21 * 1_048_576, head: MediaFixtures.pdf(pages: [CGSize(width: 100, height: 100)]))
        XCTAssertThrowsError(try PDFImport.importPDF(at: url, fileName: "big.pdf", folders: folders)) { error in
            XCTAssertEqual(error as? PDFImport.Failure, .tooLarge)
        }
    }

    /// RI-13: a PDF that needs a password to open is refused.
    func testAPDFThatNeedsAPasswordIsRefused() throws {
        let folders = MediaFixtures.folders()
        let data = MediaFixtures.pdf(pages: [CGSize(width: 200, height: 200)], userPassword: "user", ownerPassword: "owner")
        XCTAssertEqual(PDFDocument(data: data)?.isLocked, true, "the fixture needs a password")
        let url = try write(data, in: folders)
        XCTAssertThrowsError(try PDFImport.importPDF(at: url, fileName: "locked.pdf", folders: folders)) { error in
            XCTAssertEqual(error as? PDFImport.Failure, .refused)
        }
    }

    func testAPDFWithPermissionsOnlyIsAccepted() throws {
        let folders = MediaFixtures.folders()
        let data = MediaFixtures.pdf(pages: [CGSize(width: 200, height: 300)], ownerPassword: "owner")
        let document = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertTrue(document.isEncrypted, "the fixture is encrypted")
        XCTAssertFalse(document.isLocked, "and opens without a password")
        let url = try write(data, in: folders)
        let imported = try PDFImport.importPDF(at: url, fileName: "statement.pdf", folders: folders)
        XCTAssertEqual(imported.document.pages, 1)
    }

    /// Unreadable, also a PDF of no page (PDFKit gives no document for it): 「この PDF は貼れません」.
    func testUnreadablePDFsAreRefusedAlsoOneOfNoPage() throws {
        let folders = MediaFixtures.folders()
        for (name, data) in [("garbage.pdf", Data("not a pdf at all".utf8)), ("zero.pdf", Self.zeroPagePDF())] {
            let url = try write(data, name: name, in: folders)
            XCTAssertThrowsError(try PDFImport.importPDF(at: url, fileName: name, folders: folders), name) { error in
                XCTAssertEqual(error as? PDFImport.Failure, .refused, name)
            }
        }
    }

    func testABrokenPDFIsRefused() throws {
        let folders = MediaFixtures.folders()
        var data = Data("%PDF-1.7\n".utf8)
        data.append(Data((0..<4_000).map { UInt8(truncatingIfNeeded: $0 &* 7919) }))
        data.append(Data("\n%%EOF\n".utf8))
        let url = try write(data, name: "broken.pdf", in: folders)
        XCTAssertThrowsError(try PDFImport.importPDF(at: url, fileName: "broken.pdf", folders: folders)) { error in
            XCTAssertEqual(error as? PDFImport.Failure, .refused)
        }
    }

    /// The picture is drawn into a fixed 2,048 px context whatever the page's size; the rotation turns it.
    func testThePictureIsAFixed2048Context() throws {
        let tiny = try XCTUnwrap(PDFDocument(data: MediaFixtures.pdf(pages: [CGSize(width: 10, height: 10)])))
        let small = try PDFImport.drawPage(tiny, index: 0, side: PDFImport.pictureSide)
        XCTAssertEqual(small.width, 2_048)
        XCTAssertEqual(small.height, 2_048)
        let huge = try XCTUnwrap(PDFDocument(data: MediaFixtures.pdf(pages: [CGSize(width: 14_400, height: 7_200)])))
        let wide = try PDFImport.drawPage(huge, index: 0, side: PDFImport.pictureSide)
        XCTAssertEqual(wide.width, 2_048)
        XCTAssertEqual(wide.height, 1_024)
        let turned = try XCTUnwrap(PDFDocument(data: MediaFixtures.pdf(pages: [CGSize(width: 600, height: 300)])))
        turned.page(at: 0)?.rotation = 90
        let upright = try PDFImport.drawPage(turned, index: 0, side: PDFImport.pictureSide)
        XCTAssertEqual(upright.width, 1_024)
        XCTAssertEqual(upright.height, 2_048)
        // White where the page is empty.
        let corner = PhotoImportTests.pixel(small, x: 2_040, y: 8)
        XCTAssertGreaterThan(corner.r + corner.g + corner.b, 3 * 245)
        let code = try MediaFixtures.code("Sources/TegakiCalendar/Media/PDFImport.swift")
        XCTAssertTrue(code.contains("static let pictureSide: CGFloat = 2_048"))
    }

    /// 0q-66: over 10 s for one page, the PDF is refused (the clock is read after the page is drawn).
    func testAPageOverTenSecondsIsRefused() throws {
        XCTAssertEqual(PDFImport.pageSeconds, 10)
        XCTAssertEqual(PDFImport.slowAfter, 0.4)
        let folders = MediaFixtures.folders()
        let url = try write(MediaFixtures.pdf(pages: [CGSize(width: 200, height: 200)]), in: folders)
        let start = Date(timeIntervalSince1970: 1_000_000)
        var reads = 0
        let slowClock: () -> Date = {
            reads += 1
            return reads == 1 ? start : start.addingTimeInterval(11)
        }
        XCTAssertThrowsError(try PDFImport.importPDF(at: url, fileName: "slow.pdf", folders: folders, now: slowClock)) { error in
            XCTAssertEqual(error as? PDFImport.Failure, .refused)
        }
        var fastReads = 0
        let fastClock: () -> Date = {
            fastReads += 1
            return start.addingTimeInterval(fastReads == 1 ? 0 : 9.5)
        }
        XCTAssertNoThrow(try PDFImport.importPDF(at: url, fileName: "fast.pdf", folders: folders, now: fastClock))
    }

    func testChooserThumbnailsAre256() throws {
        let document = try XCTUnwrap(PDFDocument(data: MediaFixtures.pdf(pages: [CGSize(width: 612, height: 792)])))
        let thumb = try XCTUnwrap(PDFImport.chooserThumbnail(document, index: 0))
        XCTAssertEqual(max(thumb.width, thumb.height), 256)
        XCTAssertNil(PDFImport.chooserThumbnail(document, index: 3))
    }

    func testTheNameIsTheFileNameCutTo100() {
        XCTAssertEqual(PDFImport.itemName("Invoice 2026.pdf"), "Invoice 2026")
        XCTAssertEqual(PDFImport.itemName(String(repeating: "あ", count: 150) + ".pdf").count, 100)
        XCTAssertEqual(PDFImport.itemName("no-extension"), "no-extension")
    }

    /// A PDF whose page tree is empty (`/Count 0`).
    static func zeroPagePDF() -> Data {
        var text = "%PDF-1.4\n"
        var offsets: [Int] = []
        for object in ["1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n", "2 0 obj\n<< /Type /Pages /Kids [] /Count 0 >>\nendobj\n"] {
            offsets.append(text.utf8.count)
            text += object
        }
        let xref = text.utf8.count
        text += "xref\n0 3\n0000000000 65535 f \n"
        for offset in offsets { text += String(format: "%010d 00000 n \n", offset) }
        text += "trailer\n<< /Size 3 /Root 1 0 R >>\nstartxref\n\(xref)\n%%EOF\n"
        return Data(text.utf8)
    }
}
