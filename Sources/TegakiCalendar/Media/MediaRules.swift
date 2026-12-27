import Foundation

// 1.7 (docs/R1_7_CONTRACT.md §2.1, §3.7; 0q-12, 0q-13, 0q-14, 0q-25, 0q-26, 0q-49〜0q-51, 0q-55): the state of each body
// (one per sha256, the photo's or the PDF's bytes) and its rules, as pure functions. `MediaStore` keeps the state in
// `media/state.json`; `MediaSync` asks `next` for every change of state, `mayDelete` before the clean-up deletes,
// `retry` after a failed send or fetch and `maySend` / `mayFetch` before it talks to iCloud. MediaRulesTests pins the
// table row by row.

/// Where one body is (§3.7). A body that is not in the table at all reads as `.deleted` (no file, nothing to do).
enum MediaPhase: Equatable, Sendable {
    /// On this device, not (yet) in iCloud: to be sent.
    case local
    /// Being sent now (a launch that finds it here crashed while sending: back to `.local`).
    case uploading
    /// On this device and in iCloud (the body is left out of the device backup).
    case synced
    /// A page points at it and this device has not got it: the thumbnail is fetched first, the body when it is opened.
    case missing
    /// No page points at it since `since` (ms). `sent`: iCloud has (or may have) it, so the clean-up's four conditions
    /// decide; not sent: only the grace, and only on this device.
    case orphan(since: Int64, sent: Bool)
    /// Gone from this device (and from iCloud when it was sent): the row is dropped.
    case deleted
}

/// What happened to one body (§3.7). Two cases are this role's additions to the contract's list (§2.1): `remoteErase`
/// carries the time (the table writes `orphan(since: 今, …)`) and `cleanedUp` is the row 「`mayDelete` の 4 条件がそろった」
/// (or the grace alone), so that `next` stays the only place that decides a state.
enum MediaEvent: Equatable, Sendable {
    case sendStarted, sendDone, sendFailed(CloudError)
    /// A page points at it (an import on this device, a page that arrived, ↶, a copy from another device).
    case referenced
    /// No page points at it any more, counted once every page was fetched.
    case unreferenced(at: Int64)
    /// The record is not in iCloud although this device sent it (another device or the person removed it).
    case remoteGone
    case bodyArrived
    /// 「全て消す」 on this device.
    case eraseAll
    /// 「全て消す」 on another device: the page that pointed at it was deleted (`SyncEngine.onRemoteDelete`).
    case remoteErase(at: Int64)
    case accountKept, accountCleared
    /// The scan: a `synced` body whose body and thumbnail are both gone (a restore from a backup, the Caches purged).
    case scanFoundMissing
    /// The scan: the body is on this device although the table says it is not (or there is no row).
    case scanFoundBody
    /// The scan after a launch: the row says `uploading` and nothing is sending it.
    case scanFoundUploading
    /// A fetch found no record in iCloud (`recordNotFound`).
    case cloudMissing
    /// The clean-up deletes it (the four conditions, or the grace alone for a body never sent).
    case cleanedUp
}

/// What to do after a failed send or fetch (§3.7's table of retries).
enum MediaRetry: Equatable, Sendable {
    /// Try again after this many seconds.
    case after(TimeInterval)
    /// Stop until the app comes back to the foreground or 「今すぐ同期」.
    case onForegroundOrSyncNow
    /// Stop sending photos until 「今すぐ同期」, the foreground or the daily try (quota, configuration).
    case stopUntilSyncNowForegroundOrDaily
    /// Create the zone, then send once more.
    case ensureZoneThenRetry
    /// Stop (the account's answer or the foreground starts it again).
    case stop
}

enum MediaRules {
    /// The grace before a body no page points at may be deleted: 30 days in ms (D78 §4.5,【見込み】).
    static let grace: Int64 = 30 * 24 * 60 * 60 * 1000

    /// The next state of a body (§3.7's table). `hasBody`: the body's file is on this device (read for `referenced`,
    /// `accountKept` and `remoteGone`). A pair the table has no row for leaves the state as it is.
    static func next(_ phase: MediaPhase, _ event: MediaEvent, hasBody: Bool) -> MediaPhase {
        switch event {
        case .eraseAll, .accountCleared:
            return .deleted
        case .cleanedUp:
            // Only an orphan: a body a page points at again (`referenced` while the clean-up waited on iCloud) stays.
            if case .orphan = phase { return .deleted }
            return phase
        case .remoteErase(let at):
            switch phase {
            case .synced, .missing, .uploading:
                return .orphan(since: at, sent: true)
            case .orphan(let since, true):
                return .orphan(since: since, sent: true)
            case .local, .orphan(_, false), .deleted:
                return .deleted
            }
        case .accountKept:
            switch phase {
            case .deleted:
                return .deleted
            case .orphan(let since, _):
                // Not referenced: the new account has nothing to receive; the grace alone removes it from this device.
                return hasBody ? .orphan(since: since, sent: false) : .deleted
            case .local, .uploading, .synced, .missing:
                return hasBody ? .local : .missing
            }
        case .referenced:
            switch phase {
            case .deleted:
                return hasBody ? .local : .missing
            case .orphan(_, let sent):
                return hasBody ? (sent ? .synced : .local) : .missing
            case .local, .uploading, .synced, .missing:
                return phase
            }
        case .unreferenced(let at):
            switch phase {
            case .local:
                return .orphan(since: at, sent: false)
            case .uploading, .synced, .missing:
                // A body being sent may reach iCloud (「sent」 is "has or may have"): the clean-up asks iCloud first, so
                // another device's erase keeps the row and the record is not left behind without one.
                return .orphan(since: at, sent: true)
            case .orphan, .deleted:
                return phase
            }
        case .sendStarted:
            return phase == .local ? .uploading : phase
        case .sendDone:
            switch phase {
            case .uploading, .local:
                return .synced
            case .orphan(let since, _):
                return .orphan(since: since, sent: true)
            case .synced, .missing, .deleted:
                return phase
            }
        case .sendFailed:
            switch phase {
            case .uploading:
                return .local
            case .orphan(let since, true):
                // Taken off its page while it was being sent (`unreferenced`), and the save did not end: not in iCloud, so
                // pointed at again it is `local` and sent again.
                return .orphan(since: since, sent: false)
            case .local, .synced, .missing, .orphan, .deleted:
                return phase
            }
        case .bodyArrived:
            switch phase {
            case .missing:
                return .synced
            case .orphan(let since, _):
                return .orphan(since: since, sent: true)
            case .local, .uploading, .synced, .deleted:
                return phase
            }
        case .remoteGone:
            guard phase == .synced else { return phase }
            return hasBody ? .local : .missing
        case .scanFoundMissing:
            return phase == .synced ? .missing : phase
        case .scanFoundBody:
            switch phase {
            case .missing, .deleted:
                return .local
            case .local, .uploading, .synced, .orphan:
                return phase
            }
        case .scanFoundUploading:
            return phase == .uploading ? .local : phase
        case .cloudMissing:
            return phase
        }
    }

    /// May the clean-up delete this body now (§3.7)? Only an orphan. A body that was sent, while iCloud is used, needs
    /// all four conditions: (1) every page was fetched (`allPagesImported`: the ink engine's first fetch is done and it
    /// is synced), (2) no page has pointed at it for the grace, (3) the record was made on the server before the grace
    /// (`serverCreated`, ms; unknown → no), (4) the account is confirmed. A body never sent, and every body while iCloud
    /// is not used (この端末のみ), only needs (2): (1), (3) and (4) would never come, and the body would stay forever.
    static func mayDelete(_ phase: MediaPhase, now: Int64, allPagesImported: Bool,
                          serverCreated: Int64?, accountConfirmed: Bool, usesICloud: Bool) -> Bool {
        guard case .orphan(let since, let sent) = phase else { return false }
        let graceOver = now - since >= 0 // MUTATION RI-8: no grace
        if !sent { return false } // MUTATION RI-38
        if !usesICloud { return graceOver }
        _ = allPagesImported // MUTATION RI-9: condition (1) is not read
        guard let created = serverCreated, now - created >= grace else { return false }
        return graceOver && accountConfirmed
    }

    /// The table of retries (§3.7), by the error and the number of the attempt (from 0).
    static func retry(after error: CloudError, attempt: Int) -> MediaRetry {
        switch error {
        case .networkUnavailable:
            let waits: [TimeInterval] = [10, 30, 60]
            return attempt < waits.count ? .after(waits[max(attempt, 0)]) : .onForegroundOrSyncNow
        case .retryLater(let seconds):
            return attempt < 3 ? .after(max(seconds ?? 30, 0)) : .onForegroundOrSyncNow
        case .quotaExceeded:
            return .stop // MUTATION RI-32
        case .configuration:
            // Also Production without the `Media` type (M4.md (2)): sent after the person's deploy, at the next launch
            // or 「今すぐ同期」.
            return .stopUntilSyncNowForegroundOrDaily
        case .zoneMissing:
            return attempt == 0 ? .ensureZoneThenRetry : .onForegroundOrSyncNow
        case .notAuthenticated, .permissionFailure:
            return .stop
        case .limitExceeded:
            // One body at a time: not expected. Stop and note it.
            return .stop
        case .recordNotFound:
            // A fetch found nothing in iCloud: 10, 20, 30 and 60 s (the body follows its page), 10 min, then 1 hour, 6 hours,
            // 1 day, then the foreground and 「今すぐ同期」.
            let waits = notFoundWaits
            return attempt < waits.count ? .after(waits[max(attempt, 0)]) : .onForegroundOrSyncNow
        case .serverRecordChanged:
            // Never asked: 「もうある」 is a success (§3.6). Stopping is the harmless answer.
            return .stop
        case .changeTokenExpired, .other:
            return attempt == 0 ? .after(60) : .onForegroundOrSyncNow
        }
    }

    // MARK: - A fetch that found nothing (the page comes first, the body later)

    /// The first waits after an empty answer, one after another. A page is small and goes first, its photo's body follows
    /// seconds or minutes later: the first tries come close together. Four in the first two minutes (10, 30, 60 and 120 s after
    /// the first empty answer: what comes in that time shows before it ends), one 10 minutes after them.
    static let closeWaits: [TimeInterval] = [] // MUTATION RI-63
    /// Every wait after an empty answer, by the number of empty answers before it: the close ones, 1 hour, 6 hours, 1 day.
    static let notFoundWaits: [TimeInterval] = closeWaits + [3_600, 21_600, 86_400]
    /// How long the close tries take together (ms): 12 minutes.
    static let closeTime = Int64(closeWaits.reduce(0, +) * 1000)
    /// 「今すぐ同期」, the foreground, a launch and a page that arrives again ask for one photo at most once in this time (ms).
    static let askAgainAfter: Int64 = 10_000

    /// Is the next planned try due? `emptyAnswers`: how many were counted, `next`: when the try after them is due (ms; nil:
    /// none is planned). A body never asked for is due at once. A try farther away than its own wait was planned before the
    /// clock was set back: due now.
    static func fetchIsDue(emptyAnswers: Int, next: Int64?, now: Int64) -> Bool {
        guard emptyAnswers > 0 else { return true }
        guard let next else { return false }
        if now >= next { return true }
        guard case .after(let wait) = retry(after: .recordNotFound, attempt: emptyAnswers - 1) else { return true }
        return Double(next - now) > wait * 1000
    }

    /// May a photo be asked for again out of turn? Not within `askAgainAfter` of its last empty answer (`last`, ms; a time
    /// after `now`: the clock was set back).
    static func mayAskAgain(lastEmpty last: Int64?, now: Int64) -> Bool {
        guard let last else { return true }
        return now < last || now - last >= 0 // MUTATION RI-66
    }

    /// After an empty answer: do the words change from 「まだ届いていません」 to 「元の写真が iCloud にありません」? Yes when
    /// the close tries are used up (the first empty answer and one after each of `closeWaits`), or when the body was asked
    /// for by somebody who waits for it (`opened`) and iCloud had it once (`hasThumb`: its thumbnail is here, so it did not
    /// merely come later than its page) or `closeTime` has passed since the first empty answer (`since`).
    static func saysNotInCloud(emptyAnswers: Int, since: Int64, now: Int64, opened: Bool, hasThumb: Bool) -> Bool {
        if emptyAnswers > closeWaits.count { return true }
        return opened && (hasThumb || now - since >= closeTime)
    }

    /// The next body to send of `waiting` (what each is used as): the pictures the paper shows (a photo, a PDF's page) before
    /// the original PDFs (up to 20 MB), so the other device's paper is whole first; by sha within each.
    static func nextToSend(_ waiting: [String: MediaUse]) -> String? {
        waiting.keys.min() // MUTATION RI-68
    }

    /// May photos be sent while the ink sync is in `inkStatus`? Not while the ink is out of quota (the ink goes first),
    /// another account is signed in, iCloud is not used, nor while an erase of the zone is still pending.
    static func maySend(inkStatus: SyncStatus, pendingZoneErase: Bool) -> Bool {
        if pendingZoneErase { return false }
        switch inkStatus {
        case .accountMismatch, .localOnly: // MUTATION RI-33: the ink's quota does not stop the photos
            return false
        case .synced, .pending, .syncing, .offline, .error:
            return true
        }
    }

    /// May bodies be fetched? Not while iCloud is not used (この端末のみ), nor while another account is signed in (this
    /// role's reading of G4: nothing of another account is mixed in; see the report's gaps).
    static func mayFetch(inkStatus: SyncStatus) -> Bool {
        switch inkStatus {
        case .localOnly, .accountMismatch:
            return false
        case .synced, .pending, .syncing, .offline, .error:
            return true
        }
    }
}
