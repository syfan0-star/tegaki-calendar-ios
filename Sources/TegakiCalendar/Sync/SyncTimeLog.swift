import Foundation

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.6, 0j-15): how long syncing takes, kept on the device only, so the person's TestFlight
/// build can show it (設定 › 情報: hold 「バージョン」 → 「記録」, after `InkTrace.text` under `--- sync ---`).
///
/// - Written only in a TestFlight or review build: the AppDelegate reads `InkTrace.isAvailable` (@MainActor) once at launch
///   on the main thread and hands it to `enable(_:)`; an App Store build writes nothing.
/// - Memory only, the last `limit` lines, ASCII only. Never a page id, a name, ink, a date or an account; no
///   `systemUptime` (a line's time is the seconds since the first line, measured with `Date`, as `InkTrace` does). Never
///   written to `state.json`, UserDefaults, a file or CloudKit, and never sent anywhere (〔コピー〕 is the person's).
/// - Behind a lock: `CloudKitDatabase` (main), `LeaveSender` and `ForegroundPacer` (main) write it, and nothing stops a
///   later caller on another thread.
/// - The lines are made by the pure functions below (`pullLine`, `leaveLine`, `leaveSentLine`, `pushLine`), so the tests
///   see them; `CloudKitDatabase` only hands its material over (its code never runs on CI).
enum SyncTimeLog {
    /// What started the round trip the next pull belongs to (`via …` on the pull's line).
    enum Trigger: String {
        case launch, active, follow, poll, network, tap, push, leave
    }

    /// The lines kept.
    static let limit = 100
    /// The change tags of this process's saves kept for telling an echo apart.
    static let sentLimit = 200

    /// The AppDelegate, once at launch on the main thread: `InkTrace.isAvailable`.
    static func enable(_ available: Bool) {
        // MUTATION MT1: enable(false) is not looked at - any enable call turns the log on
        box.with { $0.enabled = true }
    }

    static var isEnabled: Bool {
        box.with { $0.enabled }
    }

    /// One line (made ASCII). Nothing while not enabled.
    static func note(_ token: String) {
        let now = Date()
        box.with { state in
            guard state.enabled else { return }
            state.append(token, at: now)
        }
    }

    /// The trigger the next pull's line names; used up by that line.
    static func setTrigger(_ trigger: Trigger) {
        box.with { state in
            guard state.enabled else { return }
            state.trigger = trigger
        }
    }

    /// `setTrigger(trigger)` and `note(token)`, for the one-line callers (the AppDelegate's silent push).
    static func trigger(_ trigger: Trigger, note token: String) {
        setTrigger(trigger)
        note(token)
    }

    /// A change tag `save` returned (this process only, the last `sentLimit`).
    static func rememberSent(changeTag: String) {
        box.with { state in
            guard state.enabled, !state.sentSet.contains(changeTag) else { return }
            state.sentSet.insert(changeTag)
            state.sentOrder.append(changeTag)
            if state.sentOrder.count > sentLimit {
                let dropped = state.sentOrder.removeFirst()
                state.sentSet.remove(dropped)
            }
        }
    }

    static func sentTags() -> Set<String> {
        box.with { $0.sentSet }
    }

    /// When the last pull and the last push ended (`pulled` / `pushed`): `LeaveSender`'s `leave sent` line counts from its
    /// own start to these.
    static func lastEnds() -> (pull: Date?, push: Date?) {
        box.with { ($0.lastPullEnd, $0.lastPushEnd) }
    }

    /// What the 「記録」 sheet shows after `--- sync ---`: the lines, oldest first.
    static var text: String {
        box.with { state in state.entries.map(\.rendered).joined(separator: "\n") }
    }

    /// Empty, `enable` false. The tests that read the lines call it in `setUp` (then `enable(true)`) and in `tearDown`
    /// (第 4 版: the log is one per process, and other tests' sends write it too).
    static func resetForTests() {
        box.with { $0 = State() }
    }

    // MARK: - The lines (pure)

    /// The pull's line (T3, T4, T6): `pull n=1 age=4.2s echo=1 via poll`. A record whose change tag is in `sent` is this
    /// device's own save coming back (the engine skips it by its tag too) and counts as `echo`, never in `n` or `age`.
    /// `age` is now − the record's `modificationDate` (iCloud's clock against this device's, so it may be off by seconds);
    /// with several records, the youngest and the oldest. A pull that brought nothing is `pull empty` (the log folds a run of
    /// them into one line, `pull empty x12`). The erase's listings (`namesOnly`, SyncEngine.swift:985, :990) are no pull: nil.
    static func pullLine(changed: [(changeTag: String?, modified: Date?)], sent: Set<String>, now: Date,
                         namesOnly: Bool, via: Trigger?, deleted: Int = 0) -> String? {
        guard !namesOnly else { return nil }
        var fresh = 0
        var echo = 0
        var ages: [TimeInterval] = []
        for record in changed {
            if let tag = record.changeTag, sent.contains(tag) {
                echo += 1
                // MUTATION MT4: this device's own save coming back is counted in pull n (and age) too: no continue
            }
            fresh += 1
            if let modified = record.modified {
                ages.append(now.timeIntervalSince(modified))
            }
        }
        if fresh == 0, echo == 0, deleted == 0 {
            return emptyPull
        }
        var parts = ["pull n=\(fresh)"]
        if let youngest = ages.min(), let oldest = ages.max() {
            parts.append(youngest == oldest ? "age=\(seconds(youngest))" : "age=\(seconds(youngest))-\(seconds(oldest))")
        }
        if deleted > 0 { parts.append("del=\(deleted)") }
        if echo > 0 { parts.append("echo=\(echo)") }
        if let via { parts.append("via \(via.rawValue)") }
        return parts.joined(separator: " ")
    }

    /// The line `LeaveSender` writes once it knows what it sends (T3): the number of dirty pages, never their names.
    static func leaveLine(background: Bool, dirty: [String], erase: Bool = false) -> String {
        // MUTATION MT3: the dirty pages' names go into the line
        "leave bg=\(background ? 1 : 0) dirty=\(dirty.count) \(dirty.joined(separator: ","))" + (erase ? " erase=1" : "")
    }

    /// The line after `LeaveSender`'s round trip (T7): `leave sent 2.4s (pull 0.6s push 1.4s)`. `pull` and `push` count from
    /// `LeaveSender`'s start to the end of the last pull and the last push (nil: none in that time, left out).
    static func leaveSentLine(total: TimeInterval, pull: TimeInterval?, push: TimeInterval?) -> String {
        var inner: [String] = []
        if let pull { inner.append("pull \(seconds(pull))") }
        if let push { inner.append("push \(seconds(push))") }
        return "leave sent \(seconds(total))" + (inner.isEmpty ? "" : " (\(inner.joined(separator: " ")))")
    }

    /// `push ok 0.6s` / `push err net 0.6s`.
    static func pushLine(error: Error?, seconds elapsed: TimeInterval) -> String {
        if let error {
            return "push err \(errorToken(error)) \(seconds(elapsed))"
        }
        return "push ok \(seconds(elapsed))"
    }

    /// A short ASCII word for a failure (`CloudKitDatabase` throws `CloudError` only).
    static func errorToken(_ error: Error) -> String {
        guard let cloud = error as? CloudError else { return "other" }
        switch cloud {
        case .networkUnavailable: return "net"
        case .retryLater: return "wait"
        case .serverRecordChanged: return "conflict"
        case .recordNotFound: return "gone"
        case .zoneMissing: return "zone"
        case .changeTokenExpired: return "token"
        case .quotaExceeded: return "quota"
        case .notAuthenticated: return "auth"
        case .permissionFailure: return "permission"
        case .limitExceeded: return "limit"
        case .configuration: return "config"
        case .other: return "other"
        }
    }

    /// `backgroundTimeRemaining` as the `leave budget=` value: `29.9s`, `max` in the foreground (`.greatestFiniteMagnitude`),
    /// `?` when unknown.
    static func budget(_ remaining: TimeInterval?) -> String {
        guard let remaining else { return "?" }
        if !remaining.isFinite || remaining > 1_000_000 { return "max" }
        return seconds(remaining)
    }

    /// `4.2s` (one decimal).
    static func seconds(_ value: TimeInterval) -> String {
        String(format: "%.1fs", value)
    }

    // MARK: - The adapter's material (CloudKitDatabase, after its await, on main)

    /// A pull ended (`fetchChanges`): its line (nothing for the erase's listings) with the trigger set before it, which it
    /// uses up.
    static func pulled(changed: [(changeTag: String?, modified: Date?)], deleted: Int, namesOnly: Bool) {
        guard !namesOnly else { return }
        let now = Date()
        box.with { state in
            guard state.enabled else { return }
            state.lastPullEnd = now
            let line = pullLine(changed: changed, sent: state.sentSet, now: now, namesOnly: false, via: state.trigger,
                                deleted: deleted)
            state.trigger = nil
            if let line { state.append(line, at: now) }
        }
    }

    /// A pull failed: `pull err net 1.2s` (nothing for the erase's listings).
    static func pullFailed(_ error: Error, namesOnly: Bool, seconds elapsed: TimeInterval) {
        guard !namesOnly else { return }
        note("pull err \(errorToken(error)) \(seconds(elapsed))")
    }

    /// A save ended: its line, and the change tag remembered for the echo.
    static func pushed(changeTag: String?, seconds elapsed: TimeInterval) {
        let now = Date()
        box.with { state in
            guard state.enabled else { return }
            state.lastPushEnd = now
            state.append(pushLine(error: nil, seconds: elapsed), at: now)
        }
        if let changeTag { rememberSent(changeTag: changeTag) }
    }

    /// A save failed.
    static func pushFailed(_ error: Error, seconds elapsed: TimeInterval) {
        note(pushLine(error: error, seconds: elapsed))
    }

    // MARK: - Storage

    /// The token of an empty pull; a run of them is one line with a count.
    private static let emptyPull = "pull empty"

    private struct Entry {
        var at: TimeInterval
        var token: String
        var repeats: Int

        var rendered: String {
            let time = String(format: "[%.1f]", at)
            return token == SyncTimeLog.emptyPull ? "\(time) \(token) x\(repeats)" : "\(time) \(token)"
        }
    }

    private struct State {
        var enabled = false
        var entries: [Entry] = []
        var origin: Date?
        var trigger: Trigger?
        var sentSet: Set<String> = []
        var sentOrder: [String] = []
        var lastPullEnd: Date?
        var lastPushEnd: Date?

        mutating func append(_ token: String, at now: Date) {
            let ascii = String(String.UnicodeScalarView(token.unicodeScalars.map { $0.isASCII ? $0 : "?" }))
            if ascii == SyncTimeLog.emptyPull, let last = entries.last, last.token == ascii {
                entries[entries.count - 1].repeats += 1
                return
            }
            let start = origin ?? now
            origin = start
            entries.append(Entry(at: now.timeIntervalSince(start), token: ascii, repeats: 1))
            // MUTATION MT2: no cap on the number of lines (the oldest are never dropped)
            if entries.count > SyncTimeLog.limit, false {
                entries.removeFirst(entries.count - SyncTimeLog.limit)
            }
        }
    }

    private static let box = Box()

    private final class Box: @unchecked Sendable {
        private let lock = NSLock()
        private var state = State()

        func with<T>(_ body: (inout State) -> T) -> T {
            lock.lock()
            defer { lock.unlock() }
            return body(&state)
        }
    }
}
