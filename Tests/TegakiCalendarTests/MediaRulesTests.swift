import XCTest
@testable import TegakiCalendar

// 1.7 (docs/R1_7_CONTRACT.md §3.7, §5.4 MediaRulesTests; RI-8, RI-9, RI-32, RI-33, RI-38): the bodies' state table row by
// row, every combination of the clean-up's four conditions, the unsent and no-iCloud cases (grace only), every row of the
// retry table and the combinations of maySend / mayFetch. Pure: no file, no cloud.

final class MediaRulesTests: XCTestCase {
    private let day: Int64 = 24 * 60 * 60 * 1000
    private let now: Int64 = 1_900_000_000_000

    // MARK: - next (§3.7's table)

    func testImportAndArrivalRows() {
        XCTAssertEqual(MediaRules.next(.deleted, .referenced, hasBody: true), .local, "imported here")
        XCTAssertEqual(MediaRules.next(.deleted, .referenced, hasBody: false), .missing, "a page points at it, not here")
        XCTAssertEqual(MediaRules.next(.deleted, .scanFoundBody, hasBody: true), .local, "the scan finds the body without a row")
        XCTAssertEqual(MediaRules.next(.synced, .scanFoundMissing, hasBody: false), .missing, "a restore without the body")
        XCTAssertEqual(MediaRules.next(.uploading, .scanFoundUploading, hasBody: true), .local, "crashed while sending")
        XCTAssertEqual(MediaRules.next(.missing, .scanFoundBody, hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.missing, .cloudMissing, hasBody: false), .missing, "not in iCloud: stays missing")
        XCTAssertEqual(MediaRules.next(.missing, .bodyArrived, hasBody: true), .synced)
    }

    func testSendRows() {
        XCTAssertEqual(MediaRules.next(.local, .sendStarted, hasBody: true), .uploading)
        XCTAssertEqual(MediaRules.next(.uploading, .sendDone, hasBody: true), .synced, "sent (also 「もうある」)")
        XCTAssertEqual(MediaRules.next(.uploading, .sendFailed(.networkUnavailable), hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.uploading, .sendFailed(.quotaExceeded), hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.synced, .sendStarted, hasBody: true), .synced, "only a local body starts")
        XCTAssertEqual(MediaRules.next(.missing, .sendDone, hasBody: false), .missing)
    }

    func testUnreferencedAndReferencedAgain() {
        XCTAssertEqual(MediaRules.next(.local, .unreferenced(at: now), hasBody: true), .orphan(since: now, sent: false))
        XCTAssertEqual(MediaRules.next(.synced, .unreferenced(at: now), hasBody: true), .orphan(since: now, sent: true))
        XCTAssertEqual(MediaRules.next(.missing, .unreferenced(at: now), hasBody: false), .orphan(since: now, sent: true))
        XCTAssertEqual(MediaRules.next(.uploading, .unreferenced(at: now), hasBody: true), .orphan(since: now, sent: true),
                       "being sent: iCloud may have it")
        XCTAssertEqual(MediaRules.next(.orphan(since: now, sent: true), .sendFailed(.quotaExceeded), hasBody: true),
                       .orphan(since: now, sent: false), "its save did not end: not in iCloud")
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: true), .unreferenced(at: now), hasBody: true),
                       .orphan(since: 5, sent: true), "the first time stays")
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: true), .referenced, hasBody: true), .synced)
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: false), .referenced, hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: true), .referenced, hasBody: false), .missing)
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: true), .cleanedUp, hasBody: true), .deleted)
        XCTAssertEqual(MediaRules.next(.orphan(since: 5, sent: false), .cleanedUp, hasBody: true), .deleted)
        // The clean-up deletes only an orphan: a body pointed at again while it waited on iCloud stays as it is.
        for phase in [MediaPhase.local, .uploading, .synced, .missing] {
            XCTAssertEqual(MediaRules.next(phase, .cleanedUp, hasBody: true), phase, "\(phase)")
        }
    }

    func testGoneFromICloudIsSentAgain() {
        XCTAssertEqual(MediaRules.next(.synced, .remoteGone, hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.synced, .remoteGone, hasBody: false), .missing)
        XCTAssertEqual(MediaRules.next(.local, .remoteGone, hasBody: true), .local)
    }

    func testErasesAndAccountAnswers() {
        for phase in [MediaPhase.local, .uploading, .synced, .missing, .orphan(since: 1, sent: true), .orphan(since: 1, sent: false)] {
            XCTAssertEqual(MediaRules.next(phase, .eraseAll, hasBody: true), .deleted, "\(phase)")
            XCTAssertEqual(MediaRules.next(phase, .accountCleared, hasBody: true), .deleted, "\(phase)")
        }
        // Another device's erase: what was sent stays as an orphan (iCloud is the clean-up's), the rest goes.
        XCTAssertEqual(MediaRules.next(.synced, .remoteErase(at: now), hasBody: true), .orphan(since: now, sent: true))
        XCTAssertEqual(MediaRules.next(.missing, .remoteErase(at: now), hasBody: false), .orphan(since: now, sent: true))
        XCTAssertEqual(MediaRules.next(.orphan(since: 7, sent: true), .remoteErase(at: now), hasBody: false), .orphan(since: 7, sent: true))
        XCTAssertEqual(MediaRules.next(.local, .remoteErase(at: now), hasBody: true), .deleted)
        XCTAssertEqual(MediaRules.next(.orphan(since: 7, sent: false), .remoteErase(at: now), hasBody: true), .deleted)
        // 「残す」: every body here to the new account.
        XCTAssertEqual(MediaRules.next(.synced, .accountKept, hasBody: true), .local)
        XCTAssertEqual(MediaRules.next(.synced, .accountKept, hasBody: false), .missing)
        XCTAssertEqual(MediaRules.next(.missing, .accountKept, hasBody: false), .missing)
        XCTAssertEqual(MediaRules.next(.orphan(since: 7, sent: true), .accountKept, hasBody: true), .orphan(since: 7, sent: false))
    }

    // MARK: - mayDelete

    /// Every combination of the four conditions for a sent orphan while iCloud is used: only all four delete (RI-8, RI-9).
    func testSentOrphanNeedsAllFourConditions() {
        for imported in [false, true] {
            for graceOver in [false, true] {
                for serverOld in [false, true] {
                    for confirmed in [false, true] {
                        let since = graceOver ? now - 31 * day : now - 29 * day
                        let created = serverOld ? now - 40 * day : now - 2 * day
                        let result = MediaRules.mayDelete(.orphan(since: since, sent: true), now: now, allPagesImported: imported,
                                                          serverCreated: created, accountConfirmed: confirmed, usesICloud: true)
                        XCTAssertEqual(result, imported && graceOver && serverOld && confirmed,
                                       "imported \(imported) grace \(graceOver) server \(serverOld) account \(confirmed)")
                    }
                }
            }
        }
    }

    func testTheGraceIsThirtyDays() {
        XCTAssertEqual(MediaRules.grace, 30 * day)
        let old = now - 40 * day
        XCTAssertTrue(MediaRules.mayDelete(.orphan(since: now - 30 * day, sent: true), now: now, allPagesImported: true,
                                           serverCreated: old, accountConfirmed: true, usesICloud: true))
        XCTAssertFalse(MediaRules.mayDelete(.orphan(since: now - 30 * day + 1, sent: true), now: now, allPagesImported: true,
                                            serverCreated: old, accountConfirmed: true, usesICloud: true))
        XCTAssertFalse(MediaRules.mayDelete(.orphan(since: now - day, sent: true), now: now, allPagesImported: true,
                                            serverCreated: old, accountConfirmed: true, usesICloud: true), "RI-8")
    }

    func testUnknownServerDateNeverDeletesASentBody() {
        XCTAssertFalse(MediaRules.mayDelete(.orphan(since: now - 40 * day, sent: true), now: now, allPagesImported: true,
                                            serverCreated: nil, accountConfirmed: true, usesICloud: true))
    }

    /// An unsent orphan: only the grace (the other three never come; RI-38).
    func testUnsentOrphanNeedsOnlyTheGrace() {
        for imported in [false, true] {
            for confirmed in [false, true] {
                XCTAssertTrue(MediaRules.mayDelete(.orphan(since: now - 31 * day, sent: false), now: now, allPagesImported: imported,
                                                   serverCreated: nil, accountConfirmed: confirmed, usesICloud: true), "RI-38")
                XCTAssertFalse(MediaRules.mayDelete(.orphan(since: now - 29 * day, sent: false), now: now, allPagesImported: imported,
                                                    serverCreated: now - 40 * day, accountConfirmed: confirmed, usesICloud: true))
            }
        }
    }

    /// Without iCloud (この端末のみ) every orphan needs only the grace.
    func testWithoutICloudOnlyTheGraceCounts() {
        for sent in [false, true] {
            XCTAssertTrue(MediaRules.mayDelete(.orphan(since: now - 31 * day, sent: sent), now: now, allPagesImported: false,
                                               serverCreated: nil, accountConfirmed: false, usesICloud: false))
            XCTAssertFalse(MediaRules.mayDelete(.orphan(since: now - 29 * day, sent: sent), now: now, allPagesImported: true,
                                                serverCreated: now - 40 * day, accountConfirmed: true, usesICloud: false))
        }
    }

    func testOnlyOrphansAreDeleted() {
        for phase in [MediaPhase.local, .uploading, .synced, .missing, .deleted] {
            XCTAssertFalse(MediaRules.mayDelete(phase, now: now, allPagesImported: true, serverCreated: 0,
                                                accountConfirmed: true, usesICloud: true), "\(phase)")
        }
    }

    // MARK: - retry (§3.7's table)

    func testRetryTableRowByRow() {
        XCTAssertEqual(MediaRules.retry(after: .networkUnavailable, attempt: 0), .after(10))
        XCTAssertEqual(MediaRules.retry(after: .networkUnavailable, attempt: 1), .after(30))
        XCTAssertEqual(MediaRules.retry(after: .networkUnavailable, attempt: 2), .after(60))
        XCTAssertEqual(MediaRules.retry(after: .networkUnavailable, attempt: 3), .onForegroundOrSyncNow)
        XCTAssertEqual(MediaRules.retry(after: .retryLater(after: 12), attempt: 0), .after(12))
        XCTAssertEqual(MediaRules.retry(after: .retryLater(after: nil), attempt: 0), .after(30))
        XCTAssertEqual(MediaRules.retry(after: .retryLater(after: nil), attempt: 3), .onForegroundOrSyncNow)
        XCTAssertEqual(MediaRules.retry(after: .quotaExceeded, attempt: 0), .stopUntilSyncNowForegroundOrDaily, "RI-32")
        XCTAssertEqual(MediaRules.retry(after: .quotaExceeded, attempt: 5), .stopUntilSyncNowForegroundOrDaily, "RI-32")
        XCTAssertEqual(MediaRules.retry(after: .configuration("no type"), attempt: 0), .stopUntilSyncNowForegroundOrDaily)
        XCTAssertEqual(MediaRules.retry(after: .zoneMissing, attempt: 0), .ensureZoneThenRetry)
        XCTAssertEqual(MediaRules.retry(after: .zoneMissing, attempt: 1), .onForegroundOrSyncNow, "once only")
        XCTAssertEqual(MediaRules.retry(after: .notAuthenticated, attempt: 0), .stop)
        XCTAssertEqual(MediaRules.retry(after: .permissionFailure, attempt: 0), .stop)
        XCTAssertEqual(MediaRules.retry(after: .limitExceeded, attempt: 0), .stop)
        XCTAssertEqual(MediaRules.retry(after: .other("x"), attempt: 0), .after(60))
        XCTAssertEqual(MediaRules.retry(after: .other("x"), attempt: 1), .onForegroundOrSyncNow)
        XCTAssertEqual(MediaRules.retry(after: .changeTokenExpired, attempt: 0), .after(60))
    }

    /// Not in iCloud (a fetch found nothing): 10, 20, 30 and 60 s (two minutes in all: the body follows its page), 10 minutes,
    /// 1 hour, 6 hours, 1 day, then the foreground and 「今すぐ同期」.
    func testNotInICloudWaits() {
        for (attempt, seconds) in [10, 20, 30, 60, 600, 3_600, 21_600, 86_400].enumerated() {
            XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: attempt), .after(TimeInterval(seconds)))
        }
        XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: 8), .onForegroundOrSyncNow)
        XCTAssertEqual(MediaRules.closeWaits.prefix(4).reduce(0, +), 120, "four tries more in the first two minutes")
        XCTAssertEqual(MediaRules.closeTime, 720_000, "12 minutes")
    }

    /// A planned try is due at its time; one farther away than its own wait was planned before the clock was set back.
    func testWhenAFetchIsDue() {
        let now: Int64 = 1_900_000_000_000
        XCTAssertTrue(MediaRules.fetchIsDue(emptyAnswers: 0, next: nil, now: now), "never asked")
        XCTAssertTrue(MediaRules.fetchIsDue(emptyAnswers: 1, next: now, now: now))
        XCTAssertFalse(MediaRules.fetchIsDue(emptyAnswers: 1, next: now + 1, now: now))
        XCTAssertFalse(MediaRules.fetchIsDue(emptyAnswers: 1, next: now + 10_000, now: now))
        XCTAssertTrue(MediaRules.fetchIsDue(emptyAnswers: 1, next: now + 10_001, now: now), "the clock was set back")
        XCTAssertFalse(MediaRules.fetchIsDue(emptyAnswers: 6, next: now + 3_600_000, now: now))
        XCTAssertTrue(MediaRules.fetchIsDue(emptyAnswers: 6, next: now + 3_600_001, now: now))
        XCTAssertFalse(MediaRules.fetchIsDue(emptyAnswers: 9, next: nil, now: now), "every step is used up")
        XCTAssertTrue(MediaRules.mayAskAgain(lastEmpty: nil, now: now))
        XCTAssertFalse(MediaRules.mayAskAgain(lastEmpty: now, now: now))
        XCTAssertFalse(MediaRules.mayAskAgain(lastEmpty: now - 9_999, now: now))
        XCTAssertTrue(MediaRules.mayAskAgain(lastEmpty: now - 10_000, now: now))
        XCTAssertTrue(MediaRules.mayAskAgain(lastEmpty: now + 1, now: now), "the clock was set back")
    }

    /// 「元の写真が iCloud にありません」 only when the first tries are used up, or opened later than they take, or when the
    /// thumbnail is here (iCloud had it).
    func testWhenTheWordsSayNotInICloud() {
        let now: Int64 = 1_900_000_000_000
        func says(_ answers: Int, after ms: Int64, opened: Bool = false, thumb: Bool = false) -> Bool {
            MediaRules.saysNotInCloud(emptyAnswers: answers, since: now - ms, now: now, opened: opened, hasThumb: thumb)
        }
        XCTAssertFalse(says(1, after: 0))
        XCTAssertFalse(says(5, after: 120_000), "the wait of 10 minutes still runs")
        XCTAssertTrue(says(6, after: 720_000))
        XCTAssertFalse(says(2, after: 86_400_000), "a day later, but asked only twice and nobody opened it")
        XCTAssertFalse(says(1, after: 719_999, opened: true))
        XCTAssertTrue(says(1, after: 720_000, opened: true))
        XCTAssertFalse(says(1, after: -5_000, opened: true), "the clock was set back")
        XCTAssertTrue(says(1, after: 0, opened: true, thumb: true))
        XCTAssertFalse(says(1, after: 0, opened: false, thumb: true))
    }

    // MARK: - maySend / mayFetch

    func testMaySendCombinations() {
        let statuses: [(SyncStatus, Bool)] = [
            (.synced, true), (.pending, true), (.syncing, true), (.offline, true),
            (.error(.server("busy")), true), (.error(.permission), true),
            (.error(.quota), false), (.accountMismatch, false),
        ]
        for (status, expected) in statuses {
            XCTAssertEqual(MediaRules.maySend(inkStatus: status, pendingZoneErase: false), expected, "\(status) (RI-33)")
            XCTAssertFalse(MediaRules.maySend(inkStatus: status, pendingZoneErase: true), "\(status): an erase is pending")
        }
    }

    func testNothingIsSentOrFetchedWhileICloudIsNotUsed() {
        for reason in [SyncStatus.LocalOnlyReason.noAccount, .restricted, .unknown, .notAuthenticated] {
            XCTAssertFalse(MediaRules.maySend(inkStatus: .localOnly(reason), pendingZoneErase: false), "\(reason)")
            XCTAssertFalse(MediaRules.mayFetch(inkStatus: .localOnly(reason)), "\(reason)")
        }
    }

    func testFetchingGoesOnDuringTheInkQuota() {
        XCTAssertTrue(MediaRules.mayFetch(inkStatus: .error(.quota)), "取るのは取る")
        XCTAssertTrue(MediaRules.mayFetch(inkStatus: .synced))
        XCTAssertTrue(MediaRules.mayFetch(inkStatus: .offline))
        XCTAssertFalse(MediaRules.mayFetch(inkStatus: .accountMismatch))
    }
}
