import Foundation
import InkModel

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.2, 0j-28): when CloudKit's "wait" ends — `requestRateLimited`, `zoneBusy`,
/// `serviceUnavailable` and `accountTemporarilyUnavailable`, the codes `CloudKitDatabase.map` turns into `.retryLater`.
/// `map` writes it on every such failure: the server's hint in seconds, or `SyncBackoff.minimum`'s 15 s without one.
/// The new triggers of 1.4.5 (the send on leaving the screen, ☁, the follow-ups, the periodic fetch, the network's
/// return) read it through their `serverWait:` closure and start no round trip before it, because `SyncEngine.syncNow()`
/// drops the engine's retry timer and would break the server's seconds. The triggers 1.4.4 had (a silent push, the return
/// to the foreground, 設定's 「今すぐ同期」) never look at it.
///
/// It can be ahead of the engine's status: `map` writes it for every operation, also for the ones whose failure the engine
/// drops silently (a page fetch, `ensureZone`), so the status may stay `.synced` meanwhile. A success never clears it (the
/// server's seconds are kept; it only lasts the hint's seconds). Memory only, never saved; behind a lock, because `map` is
/// `nonisolated` and runs wherever CloudKit answers.
enum ServerWait {
    /// Moves the end to `now + seconds` (15 s without a hint), never earlier than the end already noted: `map` is called on
    /// every failure, so a hint-less `.retryLater` after a 120 s hint does not shorten the wait (第 4 版, R1, MR2).
    static func note(after seconds: TimeInterval?, now: Date = Date()) {
        let wait: TimeInterval
        if let seconds, seconds.isFinite, seconds >= 0 {
            wait = seconds
        } else {
            wait = SyncBackoff.minimum
        }
        box.extend(to: now.addingTimeInterval(wait))
    }

    /// The end of the wait while it is still ahead; nil once it has passed (or nothing was noted).
    static func notBefore() -> Date? {
        box.end(after: Date())
    }

    /// Forgets the end. Only the tests that write it (CloudKitDatabaseMapTests' R1, ManualSyncTests' C9) call it, in
    /// `setUp` and `tearDown` (第 4 版).
    static func resetForTests() {
        box.reset()
    }

    private static let box = Box()

    private final class Box: @unchecked Sendable {
        private let lock = NSLock()
        private var end: Date?

        func extend(to date: Date) {
            lock.lock()
            defer { lock.unlock() }
            // MUTATION MR2: note overwrites the end, never keeping the later one
            end = date
        }

        func end(after now: Date) -> Date? {
            lock.lock()
            defer { lock.unlock() }
            guard let end, end > now else { return nil }
            return end
        }

        func reset() {
            lock.lock()
            defer { lock.unlock() }
            end = nil
        }
    }
}
