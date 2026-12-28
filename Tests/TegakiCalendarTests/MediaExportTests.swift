import InkModel
import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.11, §5.4 MediaExportTests; 0q-27): 「写真と PDF を書き出す」 makes
// `tegaki-media-YYYY-MM-DD.zip` with the bodies on this device and `items.json` (every item with its page and its files,
// a label's words included); a body not here is left out and counted.

@MainActor
final class MediaExportTests: XCTestCase {
    private var tokyo: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }

    /// 2026-12-22 12:00 in Tokyo.
    private let date = Date(timeIntervalSince1970: 1_797_908_400)

    private struct Fixture {
        var store: MediaStore
        var folders: MediaFolders
        var photo: MediaFixtures.Body
        var doc: MediaFixtures.Body
        var picture: MediaFixtures.Body
        var missing: String
        var pages: [InkPage]
    }

    private func fixture() throws -> Fixture {
        let folders = MediaFixtures.folders()
        let store = MediaStore(folders: folders)
        let photo = try MediaFixtures.writeBody(1, in: folders, use: .photo, ext: "jpg")
        let doc = try MediaFixtures.writeBody(2, in: folders, use: .pdf, ext: "pdf")
        let picture = try MediaFixtures.writeBody(3, in: folders, use: .pdfPage, ext: "jpg")
        for body in [photo, doc, picture] { store.adopt(body.imported) }
        let missing = MediaFixtures.sha(99)
        let page = MediaFixtures.page("m1-2026-12", photos: [photo.sha, missing], pdfs: [(img: picture.sha, doc: doc.sha)],
                                      labels: ["買い物\n牛乳"])
        let empty = InkPage(pageId: "m1-2027-01", updatedAt: 3)
        return Fixture(store: store, folders: folders, photo: photo, doc: doc, picture: picture, missing: missing, pages: [page, empty])
    }

    func testTheZipHoldsTheBodiesAndItemsJSON() async throws {
        let f = try fixture()
        let output = MediaFixtures.folders().media
        let outcome = try await MediaExport.export(pages: f.pages, store: f.store, date: date, calendar: tokyo, folder: output)
        XCTAssertEqual(outcome.url.lastPathComponent, "tegaki-media-2026-12-22.zip")
        XCTAssertEqual(outcome.included, 3)
        XCTAssertEqual(outcome.missing, 1)
        let names = try Self.zipEntryNames(Data(contentsOf: outcome.url)).map { ($0 as NSString).lastPathComponent }
        XCTAssertTrue(names.contains("\(f.photo.sha).jpg"), "\(names)")
        XCTAssertTrue(names.contains("\(f.doc.sha).pdf"), "\(names)")
        XCTAssertTrue(names.contains("\(f.picture.sha).jpg"), "\(names)")
        XCTAssertTrue(names.contains("items.json"), "\(names)")
        XCTAssertFalse(names.contains { $0.hasPrefix(f.missing) }, "a body not here is not in the zip")
    }

    func testItemsJSONNamesEveryItemItsPageAndItsFiles() throws {
        let f = try fixture()
        let files = [f.photo.sha: "\(f.photo.sha).jpg", f.doc.sha: "\(f.doc.sha).pdf", f.picture.sha: "\(f.picture.sha).jpg"]
        let data = try MediaExport.itemsJSON(pages: f.pages, files: files, exported: "2026-12-22")
        let top = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(top["exported"] as? String, "2026-12-22")
        let items = try XCTUnwrap(top["items"] as? [[String: Any]])
        XCTAssertEqual(items.count, 4, "two photos, the PDF and the label")
        XCTAssertTrue(items.allSatisfy { ($0["page"] as? String) == "m1-2026-12" })
        let byTool = Dictionary(grouping: items) { (($0["item"] as? [String: Any])?["tool"] as? String) ?? "" }
        XCTAssertEqual(byTool["photo"]?.count, 2)
        let pdf = try XCTUnwrap(byTool["pdf"]?.first)
        XCTAssertEqual(Set(pdf["files"] as? [String] ?? []), ["\(f.picture.sha).jpg", "\(f.doc.sha).pdf"])
        let label = try XCTUnwrap((byTool["text"]?.first?["item"] as? [String: Any]))
        XCTAssertEqual(label["text"] as? String, "買い物\n牛乳", "the label's words")
        let missingPhoto = try XCTUnwrap(byTool["photo"]?.first { (($0["item"] as? [String: Any])?["img"] as? String) == f.missing })
        XCTAssertEqual((missingPhoto["files"] as? [String])?.isEmpty, true)
    }

    func testMissingBodiesAreCountedAndMayBeFetched() async throws {
        let f = try fixture()
        XCTAssertEqual(MediaExport.shas(in: f.pages).count, 4)
        var asked: [String] = []
        let outcome = try await MediaExport.export(pages: f.pages, store: f.store, date: date, calendar: tokyo,
                                                   folder: MediaFixtures.folders().media) { sha in
            asked.append(sha)
            try? Data("fetched".utf8).write(to: f.folders.bodyURL(sha: sha, ext: "jpg"))
            return true
        }
        XCTAssertEqual(asked, [f.missing], "only the body not here is fetched")
        XCTAssertEqual(outcome.included, 4)
        XCTAssertEqual(outcome.missing, 0)
        let none = MediaExport.Outcome(url: outcome.url, included: 4, missing: 0)
        let some = MediaExport.Outcome(url: outcome.url, included: 3, missing: 1)
        XCTAssertEqual(MediaExport.doneText(none).components(separatedBy: "\n").count, 1)
        XCTAssertEqual(MediaExport.doneText(some).components(separatedBy: "\n").count, 2, "the missing count on its own line")
    }

    /// The bodies are linked into the stage (the originals stay, byte for byte), and the share sheet's folder keeps only
    /// the last zip.
    func testOnlyTheLastZipStaysAndTheBodiesAreUntouched() async throws {
        let f = try fixture()
        let first = try await MediaExport.export(pages: f.pages, store: f.store, date: date, calendar: tokyo)
        XCTAssertEqual(first.url.deletingLastPathComponent().standardizedFileURL.path,
                       MediaExport.defaultOutput.standardizedFileURL.path)
        XCTAssertTrue(FileManager.default.fileExists(atPath: first.url.path))
        let later = try await MediaExport.export(pages: f.pages, store: f.store, date: date.addingTimeInterval(86_400),
                                                 calendar: tokyo)
        XCTAssertEqual(later.url.lastPathComponent, "tegaki-media-2026-12-23.zip")
        XCTAssertFalse(FileManager.default.fileExists(atPath: first.url.path), "the zip before is removed")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: MediaExport.defaultOutput.path), [later.url.lastPathComponent])
        XCTAssertEqual(try Data(contentsOf: try XCTUnwrap(f.store.fileURL(sha: f.photo.sha))), f.photo.data)
        XCTAssertEqual(try Data(contentsOf: try XCTUnwrap(f.store.fileURL(sha: f.doc.sha))), f.doc.data)
        try? FileManager.default.removeItem(at: MediaExport.defaultOutput)
    }

    func testTheFileNameIsTheDate() {
        XCTAssertEqual(MediaExport.fileName(date: date, calendar: tokyo), "tegaki-media-2026-12-22.zip")
    }

    /// The names in a zip's central directory.
    static func zipEntryNames(_ data: Data) throws -> [String] {
        let bytes = [UInt8](data)
        var names: [String] = []
        var index = 0
        func u16(_ at: Int) -> Int { Int(bytes[at]) | Int(bytes[at + 1]) << 8 }
        while index + 46 <= bytes.count {
            if bytes[index] == 0x50, bytes[index + 1] == 0x4B, bytes[index + 2] == 0x01, bytes[index + 3] == 0x02 {
                let nameLength = u16(index + 28), extra = u16(index + 30), comment = u16(index + 32)
                let nameStart = index + 46
                guard nameStart + nameLength <= bytes.count else { break }
                names.append(String(decoding: bytes[nameStart..<(nameStart + nameLength)], as: UTF8.self))
                index = nameStart + nameLength + extra + comment
            } else {
                index += 1
            }
        }
        return names
    }
}
