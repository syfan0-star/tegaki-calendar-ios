import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.6, §5.4 MediaCloudWiringTests; 0q-10, 0q-11, 0q-37; RI-14, RI-27, RI-36): the CloudKit
// adapter of the bodies, which no test runs (the simulator has no iCloud), read from the source with its comments taken
// out: the zone `tegaki-media`, the type `Media`, the nine fields and `media-<sha256>`, the assets as files
// (`CKAsset(fileURL:`, never `Data(contentsOf:` nor `cloudRecord(from:`), 「もうある」 read before `CloudKitDatabase.map`,
// `zoneBusy` kept away from `ServerWait`, everything else through `map`, the account changes from `.CKAccountChanged`, one
// file importing CloudKit and none of it in `MediaSync.swift`.

@MainActor
final class MediaCloudWiringTests: XCTestCase {
    private static let adapterFile = "Sources/TegakiCalendar/Sync/CloudKitDatabase.swift"

    /// `CloudKitMediaCloud`, from its declaration to the end of the file (it is appended at the end).
    private func adapter() throws -> String {
        let code = try MediaFixtures.code(Self.adapterFile)
        let start = try XCTUnwrap(code.range(of: "final class CloudKitMediaCloud: MediaCloud"), "the adapter is in CloudKitDatabase.swift")
        return String(code[start.lowerBound...])
    }

    /// The body (between its braces) of the first function whose declaration contains `signature`.
    private func body(of signature: String, in code: String) throws -> String {
        let start = try XCTUnwrap(code.range(of: signature), signature)
        let open = try XCTUnwrap(code[start.upperBound...].firstIndex(of: "{"), signature)
        var depth = 0
        var index = open
        while index < code.endIndex {
            if code[index] == "{" { depth += 1 }
            if code[index] == "}" {
                depth -= 1
                if depth == 0 { return String(code[code.index(after: open)..<index]) }
            }
            index = code.index(after: index)
        }
        XCTFail("unbalanced braces after \(signature)")
        return ""
    }

    /// RI-14, RI-27: the zone, the type, the nine fields (names and Console types, in §3.6's order) and the record name.
    func testTheZoneTheTypeAndTheNineFields() throws {
        XCTAssertEqual(MediaCloudSchema.zoneName, "tegaki-media")
        XCTAssertEqual(MediaCloudSchema.recordType, "Media")
        XCTAssertEqual(MediaCloudSchema.schemaVersion, 1)
        XCTAssertEqual(MediaCloudSchema.fields.map { $0.name }, ["schema", "kind", "bytes", "w", "h", "pages", "body", "thumb", "app"])
        XCTAssertEqual(MediaCloudSchema.fields.map { $0.type },
                       ["Int(64)", "String", "Int(64)", "Int(64)", "Int(64)", "Int(64)", "Asset", "Asset", "String"])
        XCTAssertEqual(MediaCloudSchema.imageKind, "image")
        XCTAssertEqual(MediaCloudSchema.pdfKind, "pdf")
        let sha = MediaFixtures.sha(42)
        XCTAssertEqual(MediaCloudSchema.recordName(sha: sha), "media-" + sha)
        XCTAssertEqual(MediaCloudSchema.sha(recordName: "media-" + sha), sha)
        XCTAssertNil(MediaCloudSchema.sha(recordName: "m1-2026-12"), "a page's record is not a body's")
        XCTAssertNil(MediaCloudSchema.sha(recordName: "media-XYZ"))
        XCTAssertTrue(MediaCloudSchema.thumbOnlyKeys.contains("thumb"))
        XCTAssertFalse(MediaCloudSchema.thumbOnlyKeys.contains("body"), "a thumbnail-only fetch never asks for the body")
        let code = try adapter()
        XCTAssertTrue(code.contains("CKRecordZone.ID(zoneName: MediaCloudSchema.zoneName"))
        XCTAssertTrue(code.contains("CKRecord(recordType: MediaCloudSchema.recordType"))
        for field in ["schemaField", "kindField", "bytesField", "widthField", "heightField", "pagesField", "bodyField", "thumbField", "appField"] {
            XCTAssertTrue(code.contains("MediaCloudSchema.\(field)"), field)
        }
        XCTAssertTrue(code.contains("operation.desiredKeys = MediaCloudSchema.thumbOnlyKeys"))
        XCTAssertFalse(code.contains("CloudKitDatabase.zoneID"), "never the handwriting's zone")
        XCTAssertFalse(code.contains("InkPageRecord"))
    }

    func testTheAssetsTravelAsFiles() throws {
        let code = try adapter()
        XCTAssertTrue(code.contains("CKAsset(fileURL: body)"))
        XCTAssertTrue(code.contains("CKAsset(fileURL: thumb)"))
        XCTAssertTrue(code.contains("FileManager.default.copyItem(at: source, to: target)"), "downloads are copied out as files")
        XCTAssertFalse(code.contains("Data(contentsOf:"))
        XCTAssertFalse(code.contains("cloudRecord(from:"), "it reads the server record's assets whole")
        XCTAssertFalse(code.contains("ckRecord(from:"))
    }

    /// RI-36: 「もうある」 (`serverRecordChanged`, also inside `partialFailure`) is read before `map`; `zoneBusy` too, and it
    /// never writes `ServerWait`; everything else goes to `map`.
    func testAlreadyThereIsReadBeforeMap() throws {
        let code = try adapter()
        let read = try body(of: "static func read(_ error: Error) -> Reading", in: code)
        let already = try XCTUnwrap(read.range(of: "code: .serverRecordChanged"), read)
        let busy = try XCTUnwrap(read.range(of: "code: .zoneBusy"), read)
        let map = try XCTUnwrap(read.range(of: "CloudKitDatabase.map(error)"), read)
        XCTAssertLessThan(already.upperBound, map.lowerBound)
        XCTAssertLessThan(busy.upperBound, map.lowerBound)
        XCTAssertTrue(read.contains("return .alreadyThere"))
        XCTAssertFalse(read.contains("ServerWait"))
        XCTAssertFalse(code.contains("ServerWait.note"), "zoneBusy is the photos' own wait")
        let first = try body(of: "static func first(_ error: Error, code: CKError.Code) -> CKError?", in: code)
        XCTAssertTrue(first.contains(".partialFailure"), "inside a partial failure too")
        let save = try body(of: "func save(_ record: MediaRecord) async throws", in: code)
        XCTAssertTrue(save.contains("CloudKitMediaCloud.read(error)"))
        XCTAssertTrue(save.contains("case nil, .alreadyThere?:"))
        let failure = try body(of: "static func failure(_ error: Error) -> CloudError", in: code)
        XCTAssertTrue(failure.contains("read(error)"))
        XCTAssertGreaterThanOrEqual(code.components(separatedBy: "CloudKitMediaCloud.failure(error)").count - 1, 6,
                                    "every other operation's error goes through read, then map")
    }

    func testAccountChangesComeFromCKAccountChanged() throws {
        let code = try adapter()
        XCTAssertTrue(code.contains("nonisolated let accountChanges: AsyncStream<Void>"))
        XCTAssertTrue(code.contains("addObserver(forName: .CKAccountChanged"))
        XCTAssertTrue(code.contains("continuation.yield(())"))
        XCTAssertTrue(code.contains("CKContainer(identifier: identifier)"), "made on first use")
        let initBody = try body(of: "nonisolated init(containerIdentifier: String = CloudKitDatabase.containerIdentifier)", in: code)
        XCTAssertFalse(initBody.contains("CKContainer("), "init makes no container")
    }

    /// M4_CONTRACT §4.2: one file imports CloudKit; the media folder and `MediaSync.swift` never do.
    func testOnlyOneFileImportsCloudKit() throws {
        let sources = MediaFixtures.repository.appendingPathComponent("Sources")
        let enumerator = try XCTUnwrap(FileManager.default.enumerator(atPath: sources.path))
        var importing: [String] = []
        while let path = enumerator.nextObject() as? String {
            guard path.hasSuffix(".swift") else { continue }
            let text = try String(contentsOf: sources.appendingPathComponent(path), encoding: .utf8)
            if text.components(separatedBy: "\n").contains(where: { $0.trimmingCharacters(in: .whitespaces) == "import CloudKit" }) {
                importing.append(path)
            }
        }
        XCTAssertEqual(importing, ["TegakiCalendar/Sync/CloudKitDatabase.swift"])
        let sync = try MediaFixtures.code("Sources/TegakiCalendar/Media/MediaSync.swift")
        XCTAssertFalse(sync.contains("import CloudKit"))
        XCTAssertFalse(sync.contains("CKError"))
        XCTAssertFalse(sync.contains("CKRecord"))
        XCTAssertTrue(sync.contains("cloud.accountChanges"), "MediaSync hears the changes through MediaCloud")
    }
}
