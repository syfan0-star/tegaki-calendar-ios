import Foundation

/// 1.7 (docs/R1_7_CONTRACT.md §2, §3.6): the fake iCloud of the bodies, the shape of `InMemoryCloudDatabase` (records in
/// memory, knobs to fail and pause, "the other device", the account changes down the one stream). The tests, the
/// screenshot mode and the XCTest host use it; no CloudKit anywhere.
@MainActor
final class InMemoryMediaCloud: MediaCloud {
    enum Operation: Hashable {
        case accountStatus, userRecordName, ensureZone, deleteZone, save, fetch, listNames, delete
    }

    /// One stored record: the small fields and the bytes of the two assets.
    struct Stored: Equatable {
        var kind: String
        var bytes: Int64, w: Int64, h: Int64, pages: Int64
        var body: Data?
        var thumb: Data?
        var app: String
        var created: Date
    }

    /// The zone this fake stands for (MediaSyncTests checks it is the photos' zone, not the handwriting's).
    nonisolated let zoneName = MediaCloudSchema.zoneName
    var status: CloudAccountStatus = .available
    var userName: String = "_user-a"
    /// recordName → the stored record.
    var records: [String: Stored] = [:]
    /// True after `ensureZone`; while false, `save` / `fetch` / `listNames` / `delete` throw `.zoneMissing`.
    private(set) var zoneExists = false
    /// The error the next call of that operation throws (consumed by that call).
    var failNext: [Operation: CloudError] = [:]
    /// The error every call throws while set.
    var alwaysFail: CloudError?
    /// The error every call of that operation throws while set.
    var failing: [Operation: CloudError] = [:]
    /// Every call, in order.
    private(set) var calls: [Operation] = []
    /// Names given to `delete(names:)` that existed.
    private(set) var deletedNames: [String] = []
    /// Every save, by name, in order (also the ones that found the record there).
    private(set) var savedNames: [String] = []
    /// Saves that found the record there already (「もうある」).
    private(set) var alreadyThere = 0
    /// Every fetch: the names asked for and whether only the thumbnails were.
    private(set) var fetches: [(names: [String], thumbOnly: Bool)] = []
    /// How many times the zone was deleted.
    private(set) var zoneDeletes = 0
    /// The server's clock (the creation date of a saved record).
    var now: () -> Date = { Date() }

    nonisolated let accountChanges: AsyncStream<Void>
    private let accountContinuation: AsyncStream<Void>.Continuation
    private(set) var accountChangesSent = 0
    private var pausedOperation: Operation?
    private var pauseContinuation: CheckedContinuation<Void, Never>?

    init() {
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self)
        accountChanges = stream
        accountContinuation = continuation
    }

    // MARK: - The other device and the person

    /// Stores a record as another device would (the zone is made when it is not there).
    func simulateRemoteSave(name: String, kind: String = MediaCloudSchema.imageKind, body: Data?, thumb: Data?,
                            w: Int64 = 0, h: Int64 = 0, pages: Int64 = 0, created: Date? = nil) {
        zoneExists = true
        records[name] = Stored(kind: kind, bytes: Int64(body?.count ?? 0), w: w, h: h, pages: pages, body: body,
                               thumb: thumb, app: "ios/1.7/0", created: created ?? now())
    }

    func simulateRemoteDelete(_ name: String) {
        records[name] = nil
    }

    /// The person deleted the app's data in the iCloud settings: the zone and its records are gone.
    func simulateZoneDeleted() {
        zoneExists = false
        records = [:]
    }

    /// Changes the account and sends `.CKAccountChanged` down the one stream.
    func simulateAccountChange(status: CloudAccountStatus, userName: String) {
        self.status = status
        self.userName = userName
        accountChangesSent += 1
        accountContinuation.yield(())
    }

    /// The next call of `op` suspends until `resume()` (once).
    func pause(_ op: Operation) {
        pausedOperation = op
    }

    func resume() {
        pausedOperation = nil
        let continuation = pauseContinuation
        pauseContinuation = nil
        continuation?.resume()
    }

    var isPaused: Bool { pauseContinuation != nil }

    // MARK: - MediaCloud

    func accountStatus() async throws -> CloudAccountStatus {
        try await gate(.accountStatus, needsZone: false)
        return status
    }

    func userRecordName() async throws -> String {
        try await gate(.userRecordName, needsZone: false)
        return userName
    }

    func ensureZone() async throws {
        try await gate(.ensureZone, needsZone: false)
        zoneExists = true
    }

    func deleteZone() async throws {
        try await gate(.deleteZone, needsZone: false)
        zoneExists = false
        records = [:]
        zoneDeletes += 1
    }

    func save(_ record: MediaRecord) async throws {
        try await gate(.save, needsZone: true)
        savedNames.append(record.name)
        if records[record.name] != nil {
            alreadyThere += 1
            return
        }
        let body = record.body.flatMap { try? Data(contentsOf: $0) }
        let thumb = record.thumb.flatMap { try? Data(contentsOf: $0) }
        records[record.name] = Stored(kind: record.kind, bytes: record.bytes, w: record.w, h: record.h,
                                      pages: record.pages, body: body, thumb: thumb, app: record.app, created: now())
    }

    func fetch(names: [String], thumbOnly: Bool, into folder: URL) async throws -> [String: MediaRecord] {
        fetches.append((names: names, thumbOnly: thumbOnly))
        try await gate(.fetch, needsZone: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var out: [String: MediaRecord] = [:]
        for name in names {
            guard let stored = records[name] else { continue }
            var record = MediaRecord(name: name, kind: stored.kind, bytes: stored.bytes, w: stored.w, h: stored.h,
                                     pages: stored.pages, body: nil, thumb: nil, app: stored.app, created: stored.created)
            if let thumb = stored.thumb {
                let url = folder.appendingPathComponent("\(name).thumb", isDirectory: false)
                try thumb.write(to: url, options: [.atomic])
                record.thumb = url
            }
            if !thumbOnly, let body = stored.body {
                let url = folder.appendingPathComponent("\(name).body", isDirectory: false)
                try body.write(to: url, options: [.atomic])
                record.body = url
            }
            out[name] = record
        }
        return out
    }

    func listNames() async throws -> [(name: String, created: Date)] {
        try await gate(.listNames, needsZone: true)
        return records.map { (name: $0.key, created: $0.value.created) }.sorted { $0.name < $1.name }
    }

    func delete(names: [String]) async throws {
        try await gate(.delete, needsZone: true)
        guard names.count <= MediaCloudSchema.deleteBatch else { throw CloudError.limitExceeded }
        for name in names where records.removeValue(forKey: name) != nil {
            deletedNames.append(name)
        }
    }

    // MARK: - Private

    private func gate(_ op: Operation, needsZone: Bool) async throws {
        calls.append(op)
        if pausedOperation == op {
            pausedOperation = nil
            await withCheckedContinuation { continuation in
                pauseContinuation = continuation
            }
        }
        if let error = failNext.removeValue(forKey: op) { throw error }
        if let error = alwaysFail { throw error }
        if let error = failing[op] { throw error }
        if needsZone, !zoneExists { throw CloudError.zoneMissing }
    }
}
