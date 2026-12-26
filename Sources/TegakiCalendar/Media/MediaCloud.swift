import Foundation

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.6; 0q-10, 0q-11, 0q-37): the iCloud side of the photos' and PDFs' bodies, behind a
// protocol so the tests use `InMemoryMediaCloud`. The real adapter is `CloudKitMediaCloud` at the end of
// `Sync/CloudKitDatabase.swift`, which stays the only file that imports CloudKit (M4_CONTRACT §4.2). The handwriting's
// own protocol (`CloudDatabase`) is not touched: the bodies live in their own zone, so a version before 1.7, which reads
// the whole zone `tegaki`, never downloads them.

/// The record type the person deploys once to Production (§3.6, T1). Decided in 1.7 for good: a field can be added
/// later, never changed or removed. 1.8 needs no new type.
enum MediaCloudSchema {
    /// The bodies' zone in the private database (never the handwriting's zone `tegaki`).
    static let zoneName = "tegaki" // MUTATION RI-14
    static let recordType = "Media"
    /// A record's name is this prefix and the body's sha256.
    static let namePrefix = "media-"
    static let schemaVersion: Int64 = 1
    /// Records deleted per operation (CloudKit's limit for one modify operation is 400; the handwriting uses 200).
    static let deleteBatch = 200

    // The nine fields (CloudKit Console's words for the types).
    static let schemaField = "schema"
    static let kindField = "kind"
    static let bytesField = "bytes"
    static let widthField = "w"
    static let heightField = "h"
    static let pagesField = "pages"
    static let bodyField = "body"
    static let thumbField = "thumbnail" // MUTATION RI-27
    static let appField = "app"

    /// The nine fields with their types, in the order of §3.6's table (the person's deploy steps copy these words).
    static let fields: [(name: String, type: String)] = [
        (schemaField, "Int(64)"),
        (kindField, "String"),
        (bytesField, "Int(64)"),
        (widthField, "Int(64)"),
        (heightField, "Int(64)"),
        (pagesField, "Int(64)"),
        (bodyField, "Asset"),
        (thumbField, "Asset"),
        (appField, "String"),
    ]

    /// The fields a thumbnail-only fetch asks for (`desiredKeys`): the small ones and `thumb`, never `body`.
    static var thumbOnlyKeys: [String] {
        [schemaField, kindField, bytesField, widthField, heightField, pagesField, thumbField, appField]
    }

    /// `kind` of a picture (a photo or a PDF's page picture) and of an original PDF.
    static let imageKind = "image"
    static let pdfKind = "pdf"

    /// `media-<sha256>`.
    static func recordName(sha: String) -> String {
        namePrefix + sha
    }

    /// The sha256 of a record name, nil when it is not one of ours.
    static func sha(recordName: String) -> String? {
        guard recordName.hasPrefix(namePrefix) else { return nil }
        let sha = String(recordName.dropFirst(namePrefix.count))
        return isSha256(sha) ? sha : nil
    }

    /// 64 lower-case hexadecimal characters.
    static func isSha256(_ text: String) -> Bool {
        text.utf8.count == 64 && text.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) }
    }

    /// `ios/<version>/<build>` (the shape of `InkPageRecord.appString`).
    static var appString: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "0"
        let build = info?["CFBundleVersion"] as? String ?? "0"
        return "ios/\(version)/\(build)"
    }
}

/// One `Media` record as the app reads and writes it (§2.1). The asset fields travel as file URLs, never as `Data`
/// (a 20 MB PDF is not read into memory).
struct MediaRecord: Equatable, Sendable {
    /// "media-<sha256>".
    var name: String
    /// "image" | "pdf".
    var kind: String
    var bytes: Int64, w: Int64, h: Int64, pages: Int64
    /// The files: given to `save`, filled in by `fetch` (inside the folder it was given; nil when not asked for or missing).
    var body: URL?, thumb: URL?
    var app: String
    /// The server's creation date (read only).
    var created: Date?

    init(name: String, kind: String, bytes: Int64, w: Int64, h: Int64, pages: Int64,
         body: URL?, thumb: URL?, app: String, created: Date? = nil) {
        self.name = name
        self.kind = kind
        self.bytes = bytes
        self.w = w
        self.h = h
        self.pages = pages
        self.body = body
        self.thumb = thumb
        self.app = app
        self.created = created
    }
}

/// Everything `MediaSync` needs from iCloud (§2.1). Every call is one operation; errors are `CloudError`s (the adapter
/// maps `CKError` through `CloudKitDatabase.map`, but for `serverRecordChanged`, which `save` reads as 「もうある」, a
/// success, and `zoneBusy`, a wait of the photos only).
protocol MediaCloud: Sendable {
    func accountStatus() async throws -> CloudAccountStatus
    /// The identity of the account (`CKContainer.userRecordID().recordName`).
    func userRecordName() async throws -> String
    /// Creates the zone `tegaki-media` (success when it exists).
    func ensureZone() async throws
    /// Deletes the whole zone and every record in it (success when it is not there).
    func deleteZone() async throws
    /// Saves one record; a record of that name that exists already is a success (same name, same bytes).
    func save(_ record: MediaRecord) async throws
    /// The records of `names` that exist (absent names are simply missing from the result). `thumbOnly` asks for the
    /// small fields and `thumb` only. The asset files are copied into `folder`; the URLs of the result point there.
    func fetch(names: [String], thumbOnly: Bool, into folder: URL) async throws -> [String: MediaRecord]
    /// Every record name of the zone with its server creation date (the zone's changes, names only).
    func listNames() async throws -> [(name: String, created: Date)]
    /// Deletes these records (names that do not exist count as deleted).
    func delete(names: [String]) async throws
    /// `.CKAccountChanged`, one stream, the same object on every read (the shape of `CloudDatabase.accountChanges`).
    /// `InMemoryMediaCloud.simulateAccountChange` feeds it. `MediaSync` never imports CloudKit.
    var accountChanges: AsyncStream<Void> { get }
}

/// What a body is used as, kept in the table so the settings can count photos and PDFs (a PDF has two bodies: its page
/// picture, drawn on the paper, and the original).
enum MediaUse: String, Codable, Sendable {
    /// The picture of a photo item (`img` of `tool: photo`).
    case photo
    /// The page picture of a PDF item (`img` of `tool: pdf`).
    case pdfPage
    /// The original PDF (`doc` of `tool: pdf`).
    case pdf

    /// The record's `kind`.
    var kind: String {
        self == .pdf ? MediaCloudSchema.pdfKind : MediaCloudSchema.imageKind
    }
}
