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
/// - 1.5.1 (docs/R1_5_1_CONTRACT.md §2.1, §3.5, §3.7; 0k-12, 0k-13): two rooms. The lines of the calendars (the first word
///   `events`, `event`, `src` or `src#i`, `ext`, `cals`: `EventRefresh`, `EventFetchPacer`, `EventFetchLog`) go to the
///   events room of `eventLimit` (200); every other line stays in the general room of `limit` (100, T2). `text` mixes the
///   two by time (by the order written when the times are the same). The events room marks what it dropped with
///   `events trimmed n=K` where the dropped lines were; the general room keeps the first `launch` line when it drops it,
///   with `trimmed n=K` right after it (only then: T2 writes no `launch` line and sees exactly 100 lines). A run of empty
///   pulls folds only with the same trigger (`[a..b] pull empty x2 via poll`; without one 1.4.5's `pull empty xN`, T4),
///   a run of the events room's `events refresh poll` into `[a..b] events refresh poll xN`. `return acct X pull Y` once a
///   return (`markReturn()`): the account check's seconds (`accountChecked(seconds:)`) and the first pull's, when that
///   pull comes within `returnLimit` (60 s). `log opened` when the 「記録」 sheet opens.
enum SyncTimeLog {
    /// What started the round trip the next pull belongs to (`via …` on the pull's line).
    enum Trigger: String {
        case launch, active, follow, poll, network, tap, push, leave
    }

    /// The lines kept (the general room).
    static let limit = 100
    /// 1.5.1 (§3.7, 0k-12): the lines of the events room kept.
    static let eventLimit = 100 // MUTATION MJ7: the events room keeps 100
    /// 1.5.1 (§3.5 11): a return whose first pull comes later than this writes no `return` line.
    static let returnLimit: TimeInterval = 60
    /// The change tags of this process's saves kept for telling an echo apart.
    static let sentLimit = 200

    /// The AppDelegate, once at launch on the main thread: `InkTrace.isAvailable`.
    static func enable(_ available: Bool) {
        box.with { $0.enabled = available }
    }

    static var isEnabled: Bool {
        box.with { $0.enabled }
    }

    /// One line (made ASCII). Nothing while not enabled. Its room is the line's first word's (§3.7).
    static func note(_ token: String) {
        let now = Date()
        box.with { state in
            guard state.enabled else { return }
            state.append(token, at: now)
        }
    }

    /// 1.5.1 (§2.1): `note` for the calendars' lines (the room is still the first word's, so `EventRefresh`'s `note` lands
    /// in the events room too). Returns the number of the line written or folded into (nil while not enabled), so
    /// `EventFetchLog` can rewrite its `events changed` line when the next change comes within a second
    /// (`replaceEvent`).
    @discardableResult
    static func noteEvent(_ token: String) -> Int? {
        let now = Date()
        return box.with { state in
            guard state.enabled else { return nil }
            return state.append(token, at: now)
        }
    }

    /// 1.5.1: the events room's line `number` (from `noteEvent`) says `token` now (its time stays); nothing when it was
    /// dropped or folded away, or while not enabled.
    static func replaceEvent(_ number: Int, with token: String) {
        box.with { state in
            guard state.enabled else { return }
            state.replace(number, with: token)
        }
    }

    /// 1.5.1 (§3.5 9, §3.6): `log opened`, when the 「記録」 sheet opens (the person notes the clock time when copying, so the
    /// two devices' logs can be laid side by side).
    static func noteLogOpened() {
        // MUTATION MJ9: the line of the opened sheet is not written
    }

    /// 1.5.1 (§3.5 11): a return began (`didBecomeActive`, `EventFetchLog`): the next pull within `returnLimit` writes
    /// `return acct X pull Y`. A return before that pull replaces this one (two returns are never mixed).
    static func markReturn(at now: Date = Date()) {
        box.with { state in
            guard state.enabled else { return }
            state.returnStart = now
            state.returnAccount = nil
        }
    }

    /// 1.5.1 (§3.5 11): the seconds of one account question (`CloudKitDatabase.accountStatus()` and `userRecordName()`,
    /// each on its own), added to the return's `acct`. Nothing without a return waiting for its pull.
    static func accountChecked(seconds: TimeInterval) {
        box.with { state in
            guard state.enabled, state.returnStart != nil else { return }
            state.returnAccount = (state.returnAccount ?? 0) + max(0, seconds)
        }
    }

    /// 1.5.1 (§3.5 11): the line of a return: `return acct 0.4s pull 1.2s` (`-` for a part not measured).
    static func returnLine(account: TimeInterval?, pull: TimeInterval?) -> String {
        "return acct \(account.map(seconds) ?? "-") pull \(pull.map(seconds) ?? "-")"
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

    /// What the 「記録」 sheet shows after `--- sync ---`: the lines, oldest first (1.5.1: the two rooms mixed by time, the
    /// order written when the times are the same; the kept `launch` line and the marks of what was dropped among them).
    static var text: String {
        box.with { state in state.rendered().joined(separator: "\n") }
    }

    /// Empty, `enable` false. The tests that read the lines call it in `setUp` (then `enable(true)`) and in `tearDown`
    /// (第 4 版: the log is one per process, and other tests' sends write it too). 1.5.1: both rooms, the kept `launch`
    /// line, the marks and the return waiting for its pull.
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
                continue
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
        "leave bg=\(background ? 1 : 0) dirty=\(dirty.count)" + (erase ? " erase=1" : "")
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
    /// uses up. 1.5.1 (§3.5 8, §3.7): an empty pull keeps its trigger (`pull empty via poll`, folded with the same trigger
    /// only); `seconds` (the pull's own, `CloudKitDatabase`) goes into the line of a return waiting for its first pull.
    static func pulled(changed: [(changeTag: String?, modified: Date?)], deleted: Int, namesOnly: Bool,
                       seconds elapsed: TimeInterval? = nil, at now: Date = Date()) {
        guard !namesOnly else { return }
        box.with { state in
            guard state.enabled else { return }
            state.lastPullEnd = now
            let via = state.trigger
            let line = pullLine(changed: changed, sent: state.sentSet, now: now, namesOnly: false, via: via,
                                deleted: deleted)
            state.trigger = nil
            if let line {
                state.append(line == emptyPull ? emptyPull + (via.map { " via \($0.rawValue)" } ?? "") : line, at: now)
            }
            state.returnPulled(seconds: elapsed, at: now)
        }
    }

    /// A pull failed: `pull err net 1.2s` (nothing for the erase's listings). 1.5.1: a return's first pull too.
    static func pullFailed(_ error: Error, namesOnly: Bool, seconds elapsed: TimeInterval) {
        guard !namesOnly else { return }
        let now = Date()
        let line = "pull err \(errorToken(error)) \(seconds(elapsed))"
        box.with { state in
            guard state.enabled else { return }
            state.append(line, at: now)
            state.returnPulled(seconds: elapsed, at: now)
        }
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

    /// The token of an empty pull; a run of them is one line with a count (1.5.1: with the same trigger only).
    private static let emptyPull = "pull empty"
    /// 1.5.1 (§3.7): the events room's poll asks, folded into one line.
    private static let pollAsk = "events refresh poll"
    /// 1.5.1 (§3.7): the first words of the events room's lines (and `src#i`).
    private static let eventWords: Set<Substring> = ["events", "event", "src", "ext", "cals"]

    /// 1.5.1: `pull empty` with or without its trigger (`pull empty via poll`).
    private static func isEmptyPull(_ token: String) -> Bool {
        token == emptyPull || token.hasPrefix(emptyPull + " via ")
    }

    /// 1.5.1 (§2.1, §3.7): the events room takes the lines whose first word is a calendar's.
    static func isEventLine(_ token: String) -> Bool {
        let first = token.prefix { $0 != " " }
        return eventWords.contains(first) || first.hasPrefix("src#")
    }

    private struct Entry {
        /// Seconds since the first line: the first and (a fold) the last.
        var at: TimeInterval
        var last: TimeInterval
        /// The order written (both rooms count it).
        var number: Int
        var token: String
        var repeats: Int

        var rendered: String {
            let time = repeats > 1 ? String(format: "[%.1f..%.1f]", at, last) : String(format: "[%.1f]", at)
            if SyncTimeLog.isEmptyPull(token) {
                // `pull empty x3 via poll` (the trigger after the count, so 1.4.5's `pull empty x12` stays the end).
                return "\(time) \(SyncTimeLog.emptyPull) x\(repeats)\(token.dropFirst(SyncTimeLog.emptyPull.count))"
            }
            if token == SyncTimeLog.pollAsk, repeats > 1 {
                return "\(time) \(token) x\(repeats)"
            }
            return "\(time) \(token)"
        }
    }

    private struct State {
        var enabled = false
        /// The general room (`limit`).
        var entries: [Entry] = []
        /// 1.5.1: the events room (`eventLimit`).
        var events: [Entry] = []
        var origin: Date?
        var trigger: Trigger?
        var sentSet: Set<String> = []
        var sentOrder: [String] = []
        var lastPullEnd: Date?
        var lastPushEnd: Date?
        /// 1.5.1: the numbering of the lines, the first `launch` line's number, and that line once the room dropped it.
        var written = 0
        var firstLaunch: Int?
        var keptLaunch: Entry?
        /// 1.5.1: the general room's dropped lines (the kept `launch` not counted).
        var trimmed = 0
        /// 1.5.1: the events room's dropped lines and where the last of them was.
        var eventsTrimmed = 0
        var eventsTrimmedAt: (at: TimeInterval, number: Int)?
        /// 1.5.1: the return waiting for its first pull, and its account seconds so far.
        var returnStart: Date?
        var returnAccount: TimeInterval?

        /// Appends (or folds) `token` and returns the number of its line.
        @discardableResult
        mutating func append(_ token: String, at now: Date) -> Int {
            let ascii = String(String.UnicodeScalarView(token.unicodeScalars.map { $0.isASCII ? $0 : "?" }))
            let start = origin ?? now
            origin = start
            let time = now.timeIntervalSince(start)
            if SyncTimeLog.isEventLine(ascii) {
                if ascii == SyncTimeLog.pollAsk, let last = events.last, last.token == ascii {
                    events[events.count - 1].repeats += 1
                    events[events.count - 1].last = time
                    return last.number
                }
                written += 1
                events.append(Entry(at: time, last: time, number: written, token: ascii, repeats: 1))
                while events.count > SyncTimeLog.eventLimit {
                    let dropped = events.removeFirst()
                    eventsTrimmed += 1
                    eventsTrimmedAt = (dropped.last, dropped.number)
                }
                return written
            }
            if SyncTimeLog.isEmptyPull(ascii), let last = entries.last, SyncTimeLog.isEmptyPull(last.token) { // MUTATION MJ6: empty pulls fold across triggers
                entries[entries.count - 1].repeats += 1
                entries[entries.count - 1].last = time
                return last.number
            }
            written += 1
            entries.append(Entry(at: time, last: time, number: written, token: ascii, repeats: 1))
            if ascii == "launch", firstLaunch == nil {
                firstLaunch = written
            }
            while entries.count > SyncTimeLog.limit {
                let dropped = entries.removeFirst()
                if false, dropped.number == firstLaunch, keptLaunch == nil { // MUTATION MJ8: the first launch line is not kept
                    keptLaunch = dropped
                } else {
                    trimmed += 1
                }
            }
            return written
        }

        mutating func replace(_ number: Int, with token: String) {
            guard let index = events.lastIndex(where: { $0.number == number }) else { return }
            events[index].token = String(String.UnicodeScalarView(token.unicodeScalars.map { $0.isASCII ? $0 : "?" }))
        }

        /// A pull's line was written: the return waiting for it gets its line (within `returnLimit`) and ends.
        mutating func returnPulled(seconds pull: TimeInterval?, at now: Date) {
            guard let start = returnStart else { return }
            // MUTATION MJ12: the return is not used up by its first pull
            let account = returnAccount
            returnAccount = nil
            guard now.timeIntervalSince(start) <= SyncTimeLog.returnLimit else { return }
            append(SyncTimeLog.returnLine(account: account, pull: pull), at: now)
        }

        /// Both rooms by time (then by the order written), with the kept `launch` line, `trimmed n=K` right after it and
        /// `events trimmed n=K` where the events room's dropped lines were.
        func rendered() -> [String] {
            var lines: [(at: TimeInterval, number: Int, after: Int, text: String)] = []
            for entry in entries + events {
                lines.append((entry.at, entry.number, 0, entry.rendered))
            }
            if let kept = keptLaunch {
                lines.append((kept.at, kept.number, 0, kept.rendered))
                if trimmed > 0 {
                    lines.append((kept.at, kept.number, 1, String(format: "[%.1f] trimmed n=%d", kept.at, trimmed)))
                }
            }
            if eventsTrimmed > 0, let mark = eventsTrimmedAt {
                lines.append((mark.at, mark.number, 1, String(format: "[%.1f] events trimmed n=%d", mark.at, eventsTrimmed)))
            }
            return lines.sorted { ($0.at, $0.number, $0.after) < ($1.at, $1.number, $1.after) }.map(\.text)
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
