import CloudKit
import Foundation

/// The real `CloudDatabase` on `CKContainer.privateCloudDatabase` (M4_CONTRACT §4.2, §2). This is
/// the only file that imports CloudKit. `init` creates nothing: the container is made on the first
/// call (a process without the iCloud entitlement crashes when it makes a `CKContainer`, and the
/// CI simulator never calls this class, §4.4). Asset bodies travel through
/// `tmp/tegaki-upload/<recordName>-<UUID>.json.lzfse`, removed once the save is done.
@MainActor
final class CloudKitDatabase: CloudDatabase {
    nonisolated static let containerIdentifier = "iCloud.com.syfan0.tegakicalendar"
    nonisolated static let zoneName = "tegaki"
    nonisolated static let subscriptionID = "tegaki-zone-changes"
    /// Under `FileManager.temporaryDirectory`.
    nonisolated static let uploadDirectoryName = "tegaki-upload"

    nonisolated static var zoneID: CKRecordZone.ID {
        CKRecordZone.ID(zoneName: zoneName, ownerName: CKCurrentUserDefaultName)
    }

    nonisolated let accountChanges: AsyncStream<Void>

    private let identifier: String
    private var containerStorage: CKContainer?

    nonisolated init(containerIdentifier: String = CloudKitDatabase.containerIdentifier) {
        identifier = containerIdentifier
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self)
        accountChanges = stream
        // The observer lives as long as the process (the engine's database is never released), so
        // the token is not kept.
        _ = NotificationCenter.default.addObserver(forName: .CKAccountChanged, object: nil, queue: nil) { _ in
            continuation.yield(())
        }
    }

    /// The container, made on first use.
    private var container: CKContainer {
        if let existing = containerStorage { return existing }
        let made = CKContainer(identifier: identifier)
        containerStorage = made
        return made
    }

    private var database: CKDatabase {
        container.privateCloudDatabase
    }

    // MARK: - CloudDatabase

    func accountStatus() async throws -> CloudAccountStatus {
        // 1.5.1 (docs/R1_5_1_CONTRACT.md §3.5 11, 0k-13): the time log's `return acct` (an addition: the value and the error
        // are 1.4.4's).
        let asked = Date()
        defer { SyncTimeLog.accountChecked(seconds: Date().timeIntervalSince(asked)) }
        do {
            switch try await container.accountStatus() {
            case .available: return .available
            case .noAccount: return .noAccount
            case .restricted: return .restricted
            case .couldNotDetermine: return .couldNotDetermine
            case .temporarilyUnavailable: return .temporarilyUnavailable
            @unknown default: return .couldNotDetermine
            }
        } catch {
            throw CloudKitDatabase.map(error)
        }
    }

    func userRecordName() async throws -> String {
        let asked = Date() // 1.5.1 (§3.5 11): `return acct` adds this question's seconds too (the slower one, `userRecordID`)
        defer { SyncTimeLog.accountChecked(seconds: Date().timeIntervalSince(asked)) }
        do {
            return try await container.userRecordID().recordName
        } catch {
            throw CloudKitDatabase.map(error)
        }
    }

    func ensureZone() async throws {
        let zone = CKRecordZone(zoneID: CloudKitDatabase.zoneID)
        let operation = CKModifyRecordZonesOperation(recordZonesToSave: [zone], recordZoneIDsToDelete: nil)
        operation.qualityOfService = .userInitiated
        let database = self.database
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.modifyRecordZonesResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: CloudKitDatabase.map(error))
                }
            }
            database.add(operation)
        }
    }

    func ensureSubscription() async throws {
        let subscription = CKRecordZoneSubscription(zoneID: CloudKitDatabase.zoneID, subscriptionID: CloudKitDatabase.subscriptionID)
        let info = CKSubscription.NotificationInfo()
        info.shouldSendContentAvailable = true
        subscription.notificationInfo = info
        let operation = CKModifySubscriptionsOperation(subscriptionsToSave: [subscription], subscriptionIDsToDelete: nil)
        operation.qualityOfService = .userInitiated
        let database = self.database
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.modifySubscriptionsResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: CloudKitDatabase.map(error))
                }
            }
            database.add(operation)
        }
    }

    func fetchChanges(since token: Data?, namesOnly: Bool) async throws -> CloudZoneChanges {
        // 1.4.5 (docs/R1_4_5_CONTRACT.md §3.6, 0j-15): the time log, written after the await, on main (this class is
        // @MainActor). Additions only: the requests, the continuation, `newToken`, the value and the error are 1.4.4's, and
        // a failure is thrown again as it came. The erase's listings (`namesOnly`) are no pull line.
        let pullStarted = Date()
        do {
            let zoneID = CloudKitDatabase.zoneID
            let database = self.database
            var previous = token.flatMap(CloudKitDatabase.decodeToken)
            var changed: [CloudRecord] = []
            var deleted: [String] = []
            var newToken: Data? = token
            var timed: [(changeTag: String?, modified: Date?)] = []
            // `fetchAllChanges` already follows `moreComing`; the loop is a belt for the braces.
            for _ in 0..<64 {
                let batch = ChangeBatch()
                let configuration = CKFetchRecordZoneChangesOperation.ZoneConfiguration()
                configuration.previousServerChangeToken = previous
                if namesOnly { configuration.desiredKeys = [] }
                let operation = CKFetchRecordZoneChangesOperation(recordZoneIDs: [zoneID], configurationsByRecordZoneID: [zoneID: configuration])
                operation.fetchAllChanges = true
                operation.qualityOfService = .userInitiated
                operation.recordWasChangedBlock = { _, result in
                    if case .success(let record) = result {
                        batch.changed.append(CloudKitDatabase.cloudRecord(from: record))
                        if record.recordType == InkPageRecord.recordType {
                            batch.timed.append((changeTag: record.recordChangeTag, modified: record.modificationDate))
                        }
                    }
                }
                operation.recordWithIDWasDeletedBlock = { recordID, _ in
                    batch.deleted.append(recordID.recordName)
                }
                operation.recordZoneFetchResultBlock = { _, result in
                    switch result {
                    case .success(let outcome):
                        batch.token = outcome.serverChangeToken
                        batch.moreComing = outcome.moreComing
                    case .failure(let error):
                        batch.zoneError = error
                    }
                }
                try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                    operation.fetchRecordZoneChangesResultBlock = { result in
                        if let zoneError = batch.zoneError {
                            continuation.resume(throwing: CloudKitDatabase.map(zoneError))
                            return
                        }
                        switch result {
                        case .success:
                            continuation.resume()
                        case .failure(let error):
                            continuation.resume(throwing: CloudKitDatabase.map(error))
                        }
                    }
                    database.add(operation)
                }
                changed.append(contentsOf: batch.changed)
                deleted.append(contentsOf: batch.deleted)
                timed.append(contentsOf: batch.timed)
                if let serverToken = batch.token {
                    previous = serverToken
                    newToken = CloudKitDatabase.encodeToken(serverToken)
                }
                if !batch.moreComing { break }
            }
            SyncTimeLog.pulled(changed: timed, deleted: deleted.count, namesOnly: namesOnly,
                               seconds: Date().timeIntervalSince(pullStarted)) // 1.5.1 (§3.5 11): `return … pull Y`
            return CloudZoneChanges(changed: changed, deletedNames: deleted, token: newToken)
        } catch {
            SyncTimeLog.pullFailed(error, namesOnly: namesOnly, seconds: Date().timeIntervalSince(pullStarted))
            throw error
        }
    }

    func fetchRecords(names: [String]) async throws -> [String: CloudRecord] {
        guard !names.isEmpty else { return [:] }
        let zoneID = CloudKitDatabase.zoneID
        let database = self.database
        let batch = FetchBatch()
        let operation = CKFetchRecordsOperation(recordIDs: names.map { CKRecord.ID(recordName: $0, zoneID: zoneID) })
        operation.qualityOfService = .userInitiated
        operation.perRecordResultBlock = { recordID, result in
            switch result {
            case .success(let record):
                batch.records[recordID.recordName] = CloudKitDatabase.cloudRecord(from: record)
            case .failure(let error):
                // A missing record is simply absent; anything else fails the call.
                if !CloudKitDatabase.isUnknownItem(error), batch.firstError == nil {
                    batch.firstError = error
                }
            }
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.fetchRecordsResultBlock = { result in
                if let error = batch.firstError {
                    continuation.resume(throwing: CloudKitDatabase.map(error))
                    return
                }
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    if CloudKitDatabase.isPartialFailureOfOnlyUnknownItems(error) {
                        continuation.resume()
                    } else {
                        continuation.resume(throwing: CloudKitDatabase.map(error))
                    }
                }
            }
            database.add(operation)
        }
        return batch.records
    }

    func save(_ record: CloudRecord) async throws -> CloudRecord {
        // 1.4.5 (§3.6, 0j-15): as in `fetchChanges`, the time log after the await, and the change tag remembered so the
        // pull's line counts this device's own save coming back as an echo. Additions only.
        let pushStarted = Date()
        do {
            let (ckRecord, temporaryFiles) = try CloudKitDatabase.ckRecord(from: record)
            defer {
                for url in temporaryFiles { try? FileManager.default.removeItem(at: url) }
            }
            let database = self.database
            let batch = SaveBatch()
            let operation = CKModifyRecordsOperation(recordsToSave: [ckRecord], recordIDsToDelete: nil)
            operation.savePolicy = .ifServerRecordUnchanged
            operation.qualityOfService = .userInitiated
            operation.perRecordSaveBlock = { _, result in
                switch result {
                case .success(let saved):
                    batch.saved = saved
                case .failure(let error):
                    if batch.firstError == nil { batch.firstError = error }
                }
            }
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                operation.modifyRecordsResultBlock = { result in
                    if let error = batch.firstError {
                        continuation.resume(throwing: CloudKitDatabase.map(error))
                        return
                    }
                    switch result {
                    case .success:
                        continuation.resume()
                    case .failure(let error):
                        continuation.resume(throwing: CloudKitDatabase.map(error))
                    }
                }
                database.add(operation)
            }
            guard let saved = batch.saved else {
                throw CloudError.other("The save returned no record")
            }
            SyncTimeLog.pushed(changeTag: saved.recordChangeTag, seconds: Date().timeIntervalSince(pushStarted))
            return CloudKitDatabase.cloudRecord(from: saved)
        } catch {
            SyncTimeLog.pushFailed(error, seconds: Date().timeIntervalSince(pushStarted))
            throw error
        }
    }

    func delete(names: [String]) async throws {
        guard names.count <= 200 else { throw CloudError.limitExceeded }
        guard !names.isEmpty else { return }
        let zoneID = CloudKitDatabase.zoneID
        let database = self.database
        let batch = SaveBatch()
        let operation = CKModifyRecordsOperation(recordsToSave: nil, recordIDsToDelete: names.map { CKRecord.ID(recordName: $0, zoneID: zoneID) })
        // Not atomic: one `.unknownItem` must not turn the rest into `batchRequestFailed`.
        operation.isAtomic = false
        operation.qualityOfService = .userInitiated
        operation.perRecordDeleteBlock = { _, result in
            if case .failure(let error) = result, !CloudKitDatabase.isUnknownItem(error), batch.firstError == nil {
                batch.firstError = error
            }
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.modifyRecordsResultBlock = { result in
                if let error = batch.firstError {
                    continuation.resume(throwing: CloudKitDatabase.map(error))
                    return
                }
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    if CloudKitDatabase.isPartialFailureOfOnlyUnknownItems(error) {
                        continuation.resume()
                    } else {
                        continuation.resume(throwing: CloudKitDatabase.map(error))
                    }
                }
            }
            database.add(operation)
        }
    }

    nonisolated func subscriptionID(in userInfo: [AnyHashable: Any]) -> String? {
        (CKNotification(fromRemoteNotificationDictionary: userInfo) as? CKRecordZoneNotification)?.subscriptionID
    }

    // MARK: - CKError → CloudError (M4_CONTRACT §4.2)

    nonisolated static func map(_ error: Error) -> CloudError {
        if let cloud = error as? CloudError { return cloud }
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost,
                 .dnsLookupFailed, .internationalRoamingOff, .dataNotAllowed, .callIsActive:
                return .networkUnavailable
            default:
                return .other(urlError.localizedDescription)
            }
        }
        guard let ckError = error as? CKError else {
            return .other(error.localizedDescription)
        }
        switch ckError.code {
        case .partialFailure:
            // The error of the record itself is inside; prefer a conflict (it carries the server record).
            if let items = ckError.partialErrorsByItemID, !items.isEmpty {
                let errors = items.values
                if let conflict = errors.first(where: { ($0 as? CKError)?.code == .serverRecordChanged }) {
                    return map(conflict)
                }
                if let meaningful = errors.first(where: { !isUnknownItem($0) }) {
                    return map(meaningful)
                }
                if let first = errors.first { return map(first) }
            }
            return .other(ckError.localizedDescription)
        case .networkUnavailable, .networkFailure:
            return .networkUnavailable
        case .notAuthenticated:
            return .notAuthenticated
        case .serverRecordChanged:
            if let server = ckError.serverRecord {
                return .serverRecordChanged(server: cloudRecord(from: server))
            }
            return .other(ckError.localizedDescription)
        case .unknownItem:
            return .recordNotFound
        case .zoneNotFound, .userDeletedZone:
            return .zoneMissing
        case .changeTokenExpired:
            return .changeTokenExpired
        case .quotaExceeded:
            return .quotaExceeded
        case .zoneBusy, .serviceUnavailable, .requestRateLimited:
            // 1.4.5 (§3.2, 0j-28): the end of the server's wait for the new triggers (the value returned is 1.4.4's).
            ServerWait.note(after: retryAfter(ckError))
            return .retryLater(after: retryAfter(ckError))
        case .accountTemporarilyUnavailable:
            ServerWait.note(after: nil)
            return .retryLater(after: nil)
        case .limitExceeded:
            return .limitExceeded
        case .permissionFailure, .managedAccountRestricted:
            return .permissionFailure
        case .badContainer, .missingEntitlement, .invalidArguments, .serverRejectedRequest:
            return .configuration(ckError.localizedDescription)
        default:
            return .other(ckError.localizedDescription)
        }
    }

    /// `CKErrorRetryAfterKey` in seconds (read as an NSNumber of any kind; `retryAfterSeconds`
    /// ignores an integer value).
    nonisolated static func retryAfter(_ error: CKError) -> TimeInterval? {
        if let number = error.userInfo[CKErrorRetryAfterKey] as? NSNumber { return number.doubleValue }
        return error.retryAfterSeconds
    }

    nonisolated static func isUnknownItem(_ error: Error) -> Bool {
        (error as? CKError)?.code == .unknownItem
    }

    /// A `partialFailure` whose every item error is `.unknownItem` (a delete of names that are
    /// already gone, a fetch of names that do not exist): success for our purposes.
    nonisolated static func isPartialFailureOfOnlyUnknownItems(_ error: Error) -> Bool {
        guard let ckError = error as? CKError, ckError.code == .partialFailure,
              let items = ckError.partialErrorsByItemID, !items.isEmpty else { return false }
        return items.values.allSatisfy(isUnknownItem)
    }

    // MARK: - Tokens (NSKeyedArchiver, secure coding)

    nonisolated static func encodeToken(_ token: CKServerChangeToken) -> Data? {
        try? NSKeyedArchiver.archivedData(withRootObject: token, requiringSecureCoding: true)
    }

    nonisolated static func decodeToken(_ data: Data) -> CKServerChangeToken? {
        try? NSKeyedUnarchiver.unarchivedObject(ofClass: CKServerChangeToken.self, from: data)
    }

    // MARK: - CKRecord ⇄ CloudRecord

    /// A copy of the record's values. Assets are read from their `fileURL`; a missing or unreadable
    /// asset file leaves the field out (the engine then treats the record as broken).
    nonisolated static func cloudRecord(from record: CKRecord) -> CloudRecord {
        var fields: [String: CloudValue] = [:]
        for key in record.allKeys() {
            guard let value = record[key] else { continue }
            if let asset = value as? CKAsset {
                if let url = asset.fileURL, let data = try? Data(contentsOf: url) {
                    fields[key] = .asset(data)
                }
            } else if let date = value as? Date {
                fields[key] = .date(date)
            } else if let number = value as? NSNumber {
                fields[key] = .int(number.int64Value)
            } else if let string = value as? String {
                fields[key] = .string(string)
            }
        }
        return CloudRecord(
            recordType: record.recordType,
            recordName: record.recordID.recordName,
            changeTag: record.recordChangeTag,
            systemFields: encodeSystemFields(record),
            fields: fields
        )
    }

    nonisolated static func encodeSystemFields(_ record: CKRecord) -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        record.encodeSystemFields(with: archiver)
        archiver.finishEncoding()
        return archiver.encodedData
    }

    /// The CKRecord to save: restored from `systemFields` when present (so `.ifServerRecordUnchanged`
    /// knows the version), new otherwise. Asset bytes are written to `tmp/tegaki-upload/`; the
    /// caller removes the returned files after the save.
    nonisolated static func ckRecord(from record: CloudRecord) throws -> (CKRecord, [URL]) {
        var ckRecord: CKRecord?
        if let data = record.systemFields, let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) {
            unarchiver.requiresSecureCoding = true
            ckRecord = CKRecord(coder: unarchiver)
            unarchiver.finishDecoding()
        }
        let target = ckRecord ?? CKRecord(recordType: record.recordType, recordID: CKRecord.ID(recordName: record.recordName, zoneID: zoneID))
        var files: [URL] = []
        for (key, value) in record.fields {
            switch value {
            case .int(let number):
                target[key] = NSNumber(value: number)
            case .string(let string):
                target[key] = string as NSString
            case .date(let date):
                target[key] = date as NSDate
            case .asset(let data):
                let url = try writeUploadFile(data, recordName: record.recordName)
                files.append(url)
                target[key] = CKAsset(fileURL: url)
            }
        }
        return (target, files)
    }

    nonisolated static var uploadDirectory: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(uploadDirectoryName, isDirectory: true)
    }

    /// `tmp/tegaki-upload/<recordName>-<UUID>.json.lzfse` (the UUID keeps consecutive saves of one
    /// page and the leftovers of a crash apart).
    nonisolated static func writeUploadFile(_ data: Data, recordName: String) throws -> URL {
        let directory = uploadDirectory
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let name = InkPageStore.fileName(for: recordName).replacingOccurrences(of: ".json.lzfse", with: "")
        let url = directory.appendingPathComponent("\(name)-\(UUID().uuidString).json.lzfse", isDirectory: false)
        try data.write(to: url, options: [.atomic])
        return url
    }

    /// Empties `tmp/tegaki-upload/` (called by `SyncEngine.start()`).
    nonisolated static func clearUploadDirectory() {
        let fm = FileManager.default
        let directory = uploadDirectory
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil, options: []) else { return }
        for item in items {
            try? fm.removeItem(at: item)
        }
    }

    // MARK: - Callback collectors (CloudKit calls the blocks one after another on its own queue)

    private final class ChangeBatch: @unchecked Sendable {
        var changed: [CloudRecord] = []
        var deleted: [String] = []
        var token: CKServerChangeToken?
        var moreComing = false
        var zoneError: Error?
        /// 1.4.5 (§3.6): each `InkPage` record's change tag and `modificationDate`, for the time log (appended here only).
        var timed: [(changeTag: String?, modified: Date?)] = []
    }

    private final class FetchBatch: @unchecked Sendable {
        var records: [String: CloudRecord] = [:]
        var firstError: Error?
    }

    private final class SaveBatch: @unchecked Sendable {
        var saved: CKRecord?
        var firstError: Error?
    }
}

// MARK: - 1.7: the photos' and PDFs' bodies (docs/R1_7_CONTRACT.md §3.6, 0q-10, 0q-11)

/// The real `MediaCloud`: records of the type `Media` in the zone `tegaki-media` of the private database (never the
/// handwriting's zone, which versions before 1.7 read whole). Appended to this file so it stays the only one that imports
/// CloudKit. The assets travel as files both ways (`CKAsset(fileURL:)` to send; the downloaded files are copied into the
/// folder `MediaSync` gives and moved into the store from there), never read into memory. The errors are read here
/// first: 「もうある」 (`serverRecordChanged`, also inside `partialFailure`) is a success and never reaches `map` (which would
/// read the server record's assets whole), `zoneBusy` is the photos' own wait (not written to `ServerWait`, which the
/// handwriting reads), and everything else is `CloudKitDatabase.map`'s. `init` makes no container (as above).
@MainActor
final class CloudKitMediaCloud: MediaCloud {
    nonisolated static var zoneID: CKRecordZone.ID {
        CKRecordZone.ID(zoneName: MediaCloudSchema.zoneName, ownerName: CKCurrentUserDefaultName)
    }

    /// What an error means to the bodies' sync.
    enum Reading: Equatable {
        /// The record is there already (same name, same bytes): the save succeeded.
        case alreadyThere
        case failed(CloudError)
    }

    nonisolated let accountChanges: AsyncStream<Void>

    private let identifier: String
    private var containerStorage: CKContainer?

    nonisolated init(containerIdentifier: String = CloudKitDatabase.containerIdentifier) {
        identifier = containerIdentifier
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self)
        accountChanges = stream
        // Lives as long as the process (`MediaSync.shared` is never released).
        _ = NotificationCenter.default.addObserver(forName: .CKAccountChanged, object: nil, queue: nil) { _ in
            continuation.yield(())
        }
    }

    private var container: CKContainer {
        if let existing = containerStorage { return existing }
        let made = CKContainer(identifier: identifier)
        containerStorage = made
        return made
    }

    private var database: CKDatabase {
        container.privateCloudDatabase
    }

    // MARK: - MediaCloud

    func accountStatus() async throws -> CloudAccountStatus {
        do {
            switch try await container.accountStatus() {
            case .available: return .available
            case .noAccount: return .noAccount
            case .restricted: return .restricted
            case .couldNotDetermine: return .couldNotDetermine
            case .temporarilyUnavailable: return .temporarilyUnavailable
            @unknown default: return .couldNotDetermine
            }
        } catch {
            throw CloudKitMediaCloud.failure(error)
        }
    }

    func userRecordName() async throws -> String {
        do {
            return try await container.userRecordID().recordName
        } catch {
            throw CloudKitMediaCloud.failure(error)
        }
    }

    func ensureZone() async throws {
        try await modifyZone(save: CKRecordZone(zoneID: CloudKitMediaCloud.zoneID), delete: nil)
    }

    func deleteZone() async throws {
        do {
            try await modifyZone(save: nil, delete: CloudKitMediaCloud.zoneID)
        } catch CloudError.zoneMissing {
            // Not there: nothing to delete.
        }
    }

    func save(_ record: MediaRecord) async throws {
        let ckRecord = CKRecord(recordType: MediaCloudSchema.recordType,
                                recordID: CKRecord.ID(recordName: record.name, zoneID: CloudKitMediaCloud.zoneID))
        ckRecord[MediaCloudSchema.schemaField] = NSNumber(value: MediaCloudSchema.schemaVersion)
        ckRecord[MediaCloudSchema.kindField] = record.kind as NSString
        ckRecord[MediaCloudSchema.bytesField] = NSNumber(value: record.bytes)
        ckRecord[MediaCloudSchema.widthField] = NSNumber(value: record.w)
        ckRecord[MediaCloudSchema.heightField] = NSNumber(value: record.h)
        ckRecord[MediaCloudSchema.pagesField] = NSNumber(value: record.pages)
        if let body = record.body { ckRecord[MediaCloudSchema.bodyField] = CKAsset(fileURL: body) }
        if let thumb = record.thumb { ckRecord[MediaCloudSchema.thumbField] = CKAsset(fileURL: thumb) }
        ckRecord[MediaCloudSchema.appField] = record.app as NSString
        let operation = CKModifyRecordsOperation(recordsToSave: [ckRecord], recordIDsToDelete: nil)
        operation.savePolicy = .ifServerRecordUnchanged
        operation.qualityOfService = .utility
        let batch = MediaBatch()
        operation.perRecordSaveBlock = { _, result in
            if case .failure(let error) = result, batch.firstError == nil { batch.firstError = error }
        }
        let database = self.database
        let outcome: Reading? = await withCheckedContinuation { (continuation: CheckedContinuation<Reading?, Never>) in
            operation.modifyRecordsResultBlock = { result in
                if let error = batch.firstError {
                    continuation.resume(returning: CloudKitMediaCloud.read(error))
                    return
                }
                switch result {
                case .success:
                    continuation.resume(returning: nil)
                case .failure(let error):
                    continuation.resume(returning: CloudKitMediaCloud.read(error))
                }
            }
            database.add(operation)
        }
        switch outcome {
        case nil, .alreadyThere?:
            return
        case .failed(let error)?:
            throw error
        }
    }

    func fetch(names: [String], thumbOnly: Bool, into folder: URL) async throws -> [String: MediaRecord] {
        guard !names.isEmpty else { return [:] }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let zoneID = CloudKitMediaCloud.zoneID
        let operation = CKFetchRecordsOperation(recordIDs: names.map { CKRecord.ID(recordName: $0, zoneID: zoneID) })
        if thumbOnly { operation.desiredKeys = MediaCloudSchema.thumbOnlyKeys }
        operation.qualityOfService = .utility
        let batch = MediaBatch()
        operation.perRecordResultBlock = { recordID, result in
            switch result {
            case .success(let record):
                // The asset files are CloudKit's: copy them out while the block runs. A copy that fails here is a
                // local error (the retry table's), not a record missing in iCloud.
                do {
                    batch.records[recordID.recordName] = try CloudKitMediaCloud.mediaRecord(from: record, into: folder)
                } catch {
                    if batch.firstError == nil { batch.firstError = error }
                }
            case .failure(let error):
                if !CloudKitDatabase.isUnknownItem(error), batch.firstError == nil { batch.firstError = error }
            }
        }
        let database = self.database
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.fetchRecordsResultBlock = { result in
                if let error = batch.firstError {
                    continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                    return
                }
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    if CloudKitDatabase.isPartialFailureOfOnlyUnknownItems(error) {
                        continuation.resume()
                    } else {
                        continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                    }
                }
            }
            database.add(operation)
        }
        return batch.records
    }

    func listNames() async throws -> [(name: String, created: Date)] {
        let zoneID = CloudKitMediaCloud.zoneID
        let database = self.database
        var previous: CKServerChangeToken?
        var out: [String: Date] = [:]
        for _ in 0..<256 {
            let batch = MediaBatch()
            let configuration = CKFetchRecordZoneChangesOperation.ZoneConfiguration()
            configuration.previousServerChangeToken = previous
            configuration.desiredKeys = []
            let operation = CKFetchRecordZoneChangesOperation(recordZoneIDs: [zoneID], configurationsByRecordZoneID: [zoneID: configuration])
            operation.fetchAllChanges = true
            operation.qualityOfService = .utility
            operation.recordWasChangedBlock = { recordID, result in
                if case .success(let record) = result {
                    batch.listed[recordID.recordName] = record.creationDate ?? Date()
                }
            }
            operation.recordWithIDWasDeletedBlock = { recordID, _ in
                batch.listed[recordID.recordName] = nil
            }
            operation.recordZoneFetchResultBlock = { _, result in
                switch result {
                case .success(let outcome):
                    batch.token = outcome.serverChangeToken
                    batch.moreComing = outcome.moreComing
                case .failure(let error):
                    batch.firstError = error
                }
            }
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                operation.fetchRecordZoneChangesResultBlock = { result in
                    if let error = batch.firstError {
                        continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                        return
                    }
                    switch result {
                    case .success:
                        continuation.resume()
                    case .failure(let error):
                        continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                    }
                }
                database.add(operation)
            }
            out.merge(batch.listed) { _, new in new }
            previous = batch.token
            if !batch.moreComing || batch.token == nil { break }
        }
        return out.map { (name: $0.key, created: $0.value) }.sorted { $0.name < $1.name }
    }

    func delete(names: [String]) async throws {
        guard names.count <= MediaCloudSchema.deleteBatch else { throw CloudError.limitExceeded }
        guard !names.isEmpty else { return }
        let zoneID = CloudKitMediaCloud.zoneID
        let operation = CKModifyRecordsOperation(recordsToSave: nil, recordIDsToDelete: names.map { CKRecord.ID(recordName: $0, zoneID: zoneID) })
        operation.isAtomic = false
        operation.qualityOfService = .utility
        let batch = MediaBatch()
        operation.perRecordDeleteBlock = { _, result in
            if case .failure(let error) = result, !CloudKitDatabase.isUnknownItem(error), batch.firstError == nil {
                batch.firstError = error
            }
        }
        let database = self.database
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.modifyRecordsResultBlock = { result in
                if let error = batch.firstError {
                    continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                    return
                }
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    if CloudKitDatabase.isPartialFailureOfOnlyUnknownItems(error) {
                        continuation.resume()
                    } else {
                        continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                    }
                }
            }
            database.add(operation)
        }
    }

    // MARK: - Errors

    /// Reads an error of the bodies' operations: 「もうある」 first, then `zoneBusy` (the photos' own wait), then `map`.
    nonisolated static func read(_ error: Error) -> Reading {
        if has(error, code: .serverRecordChanged) { return .alreadyThere } // RI-36: before map
        if let busy = first(error, code: .zoneBusy) {
            // Only this zone is busy: the photos wait (`retryLater`); `ServerWait` is not written.
            return .failed(.retryLater(after: CloudKitDatabase.retryAfter(busy)))
        }
        return .failed(CloudKitDatabase.map(error))
    }

    /// The `CloudError` to throw from an operation that is not a save (「もうある」 cannot happen there).
    nonisolated static func failure(_ error: Error) -> CloudError {
        switch read(error) {
        case .alreadyThere: return .other("alreadyThere")
        case .failed(let cloudError): return cloudError
        }
    }

    /// True when the error, or one of the items of a `partialFailure`, has `code`.
    nonisolated static func has(_ error: Error, code: CKError.Code) -> Bool {
        first(error, code: code) != nil
    }

    nonisolated static func first(_ error: Error, code: CKError.Code) -> CKError? {
        guard let ckError = error as? CKError else { return nil }
        if ckError.code == code { return ckError }
        guard ckError.code == .partialFailure, let items = ckError.partialErrorsByItemID else { return nil }
        return items.values.compactMap { $0 as? CKError }.first { $0.code == code }
    }

    // MARK: - Records

    /// The record's small fields, and its asset files copied into `folder` (never read into memory). An asset that is not
    /// there gives nil; a copy that fails throws (`CloudError.other`, the retry table's: never "not in iCloud") and
    /// leaves no file behind.
    nonisolated static func mediaRecord(from record: CKRecord, into folder: URL) throws -> MediaRecord {
        func int(_ key: String) -> Int64 { (record[key] as? NSNumber)?.int64Value ?? 0 }
        var copied: [URL] = []
        func copy(_ key: String, _ suffix: String) throws -> URL? {
            guard let asset = record[key] as? CKAsset, let source = asset.fileURL else { return nil }
            let target = folder.appendingPathComponent("\(record.recordID.recordName)-\(UUID().uuidString.lowercased()).\(suffix)",
                                                       isDirectory: false)
            try FileManager.default.copyItem(at: source, to: target)
            copied.append(target)
            return target
        }
        do {
            let body = try copy(MediaCloudSchema.bodyField, "body")
            let thumb = try copy(MediaCloudSchema.thumbField, "thumb")
            return MediaRecord(name: record.recordID.recordName,
                               kind: record[MediaCloudSchema.kindField] as? String ?? MediaCloudSchema.imageKind,
                               bytes: int(MediaCloudSchema.bytesField), w: int(MediaCloudSchema.widthField),
                               h: int(MediaCloudSchema.heightField), pages: int(MediaCloudSchema.pagesField),
                               body: body, thumb: thumb,
                               app: record[MediaCloudSchema.appField] as? String ?? "", created: record.creationDate)
        } catch {
            for url in copied { try? FileManager.default.removeItem(at: url) }
            throw CloudError.other("localCopy")
        }
    }

    private func modifyZone(save: CKRecordZone?, delete: CKRecordZone.ID?) async throws {
        let operation = CKModifyRecordZonesOperation(recordZonesToSave: save.map { [$0] }, recordZoneIDsToDelete: delete.map { [$0] })
        operation.qualityOfService = .utility
        let database = self.database
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            operation.modifyRecordZonesResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: CloudKitMediaCloud.failure(error))
                }
            }
            database.add(operation)
        }
    }

    /// Callback collector (CloudKit calls the blocks one after another on its own queue).
    private final class MediaBatch: @unchecked Sendable {
        var records: [String: MediaRecord] = [:]
        var listed: [String: Date] = [:]
        var token: CKServerChangeToken?
        var moreComing = false
        var firstError: Error?
    }
}
