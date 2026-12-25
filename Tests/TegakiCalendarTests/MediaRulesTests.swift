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

    /// Not in iCloud (a fetch found nothing): 1 hour, 6 hours, 1 day, then the foreground and 「今すぐ同期」.
    func testNotInICloudWaits() {
        XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: 0), .after(3_600))
        XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: 1), .after(21_600))
        XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: 2), .after(86_400))
        XCTAssertEqual(MediaRules.retry(after: .recordNotFound, attempt: 3), .onForegroundOrSyncNow)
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
