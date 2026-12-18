import EventKit
import Foundation

/// 1.6 (docs/R1_6_CONTRACT.md §2.1, §3.11, §3.14; 0m-14, 0m-46, 0m-49): the repeat lines of the time log (`SyncTimeLog`;
/// their first word is `event`, so they go to its events room of 200 and the room's size stays), so the person's 「記録」
/// tells which repeat an event's sheet showed, what a write set and which way it went (the split of §3.14 or not), and
/// where a write stopped. TestFlight and review builds only, and only live: the gate is `EventFetchLog`'s
/// (`EventFetchPacer.isLive` and `SyncTimeLog.isEnabled`, `EventFetchLog.swift:29`), so never in screenshot mode, under
/// XCTest or in an App Store build.
///
/// - ASCII only: never an event's or a calendar's id or title, an `@`, a date or a calendar's name. A repeat is written as
///   its shape: `none`, `daily`, `weekly`, `weekly2` (every two weeks), `monthly`, `yearly` or `custom`; the five with a
///   frequency end in `-never`, `-until` or `-count<n>` (`weekly-count3`). The until's day is never written.
/// - The lines:
///   - `event repeat open shown=<shape> lock=<open|readonly|invite|guests|detached>` when an existing event's sheet opens
///     (`opened`; `EventStoreModel.repeatNow(eventId:)` is its only caller, the service's own `repeatNow` writes nothing);
///   - `event repeat <create|edit> was=<shape> set=<keep|shape> span=<this|future>` when a write went through (`saved`;
///     a create's `was` is `none`), with ` split=1` at the end only when it was the split of §3.14 (two saves and a
///     commit), never on the plain or the native way;
///   - `event repeat fail code=<code>` when `create` or `update` threw or a guard stopped it (`failed`). On the split's
///     way always ` split=1`, and after it ` at=<save1|save2|commit>` only when one of its two saves or its commit threw
///     (a stop of `splitProblem` and a throw of `splitEvent` have no `at`); off the split's way neither. The code is an
///     `EKErrorCode`'s number or one of `codeWords` (`lock`, `stale`, `gone`, `blocked`, `monthend`, `other`); anything
///     else is written `other` (`code(_:)`), so a message or an id handed by mistake never reaches the log.
/// - One sheet write reads `event repeat …` → that write's `events load write n=… …` (the model's `reload`) →
///   `event write <op> kind=<kind>` (`EventWrites.run`); a write that threw has its `event repeat fail …` and no
///   `event write` line (§3.11).
/// - It only writes: it never reads an event. `EventFetchLog.WriteOp` and `EventFetchLog.writeLine` are not changed (F-12).
@MainActor
enum EventRepeatLog {
    /// The gate's live half, read each time: `EventFetchPacer.isLive` (false in screenshot mode and in an XCTest host), the
    /// value `EventFetchLog.shared` is made with. Only `EventRepeatLogTests` hands its own, and puts `appLive` back.
    static var live: @MainActor () -> Bool = appLive

    /// The app's `live`.
    static let appLive: @MainActor () -> Bool = { EventFetchPacer.isLive }

    /// The codes of a `fail` line besides an `EKErrorCode`'s number: the guard before a write (`lock`, `stale`, §3.5), the
    /// split's stops (`gone`, `stale`, `blocked`, `monthend`: `SplitStop`'s raw values, §3.14 2-1) and `other` (a throw
    /// that is not EventKit's, `splitEvent`'s).
    nonisolated static let codeWords: Set<String> = ["lock", "stale", "gone", "blocked", "monthend", "other"]

    /// An `EKErrorCode`'s number has at most this many digits (a longer run of digits may be a date or an id: `other`).
    nonisolated static let codeDigits = 4

    /// Live and the time log on (`SyncTimeLog.isEnabled`: a TestFlight or a review build): only then is a line written.
    static var writes: Bool {
        live() && SyncTimeLog.isEnabled
    }

    /// An existing event's sheet opened: `event repeat open shown=… lock=…`. `EventStoreModel.repeatNow(eventId:)` only.
    static func opened(_ now: RepeatNow) {
        note(openLine(now))
    }

    /// A create or an edit went through: `event repeat create|edit was=… set=… span=…[ split=1]`.
    static func saved(_ op: EventWrites.Sheet, was: RepeatShown, edit: RepeatEdit, span: EventSpan, split: Bool) {
        note(savedLine(op, was: was, edit: edit, span: span, split: split))
    }

    /// A create or an edit threw or was stopped: `event repeat fail code=…[ split=1[ at=…]]` (`at` only with `split`).
    static func failed(_ code: String, split: Bool, at step: SplitStep?) {
        note(failedLine(code, split: split, at: step))
    }

    /// The time log's events room, behind the gate.
    private static func note(_ line: String) {
        // MUTATION RQ14: the gate's guard taken out
        SyncTimeLog.noteEvent(line)
    }

    // MARK: - The lines (pure)

    /// `event repeat open shown=weekly-until lock=open`.
    nonisolated static func openLine(_ now: RepeatNow) -> String {
        "event repeat open shown=\(shape(now.shown)) lock=\(lockWord(now.lock))"
    }

    /// `event repeat edit was=weekly-until set=weekly2-until span=future split=1`.
    nonisolated static func savedLine(_ op: EventWrites.Sheet, was: RepeatShown, edit: RepeatEdit, span: EventSpan,
                                      split: Bool) -> String {
        let line = "event repeat \(opWord(op)) was=\(shape(was)) set=\(setShape(edit)) span=\(spanWord(span))"
        return line // MUTATION RQ31
    }

    /// `event repeat fail code=4 split=1 at=save2`, `event repeat fail code=stale split=1`, `event repeat fail code=lock`.
    nonisolated static func failedLine(_ code: String, split: Bool, at step: SplitStep?) -> String {
        let line = "event repeat fail code=\(Self.code(code))"
        guard split else { return line }
        guard let step else { return line + " split=1" }
        return line + " split=1 at=\(step.rawValue)"
    }

    /// A shown repeat: `none`, `custom`, or a choice's shape (`.simple` of 「しない」 is `none` too).
    nonisolated static func shape(_ shown: RepeatShown) -> String {
        switch shown {
        case .none: return "none"
        case .custom: return "custom"
        case .simple(let choice): return shape(choice)
        }
    }

    /// A choice: `none` for 「しない」, else the frequency and the end's kind (`daily-never`, `weekly-until`,
    /// `weekly2-count3`); never the until's day.
    nonisolated static func shape(_ choice: RepeatChoice) -> String {
        guard let frequency = choice.frequency else { return "none" }
        return "\(frequencyWord(frequency))-\(endWord(choice.end))"
    }

    /// What a write set: `keep` (the rule not touched), else the choice's shape.
    nonisolated static func setShape(_ edit: RepeatEdit) -> String {
        switch edit {
        case .keep: return "keep"
        case .set(let choice): return shape(choice)
        }
    }

    nonisolated static func frequencyWord(_ frequency: RepeatFrequency) -> String {
        switch frequency {
        case .daily: return "daily"
        case .weekly: return "weekly"
        case .biweekly: return "weekly2"
        case .monthly: return "monthly"
        case .yearly: return "yearly"
        }
    }

    nonisolated static func endWord(_ end: RepeatEnd) -> String {
        switch end {
        case .never: return "never"
        case .until(let day): return "until-\(day)" // MUTATION RQ13
        case .count(let count): return "count\(count)"
        }
    }

    nonisolated static func lockWord(_ lock: RepeatLock) -> String {
        switch lock {
        case .open: return "open"
        case .readOnly: return "readonly"
        case .invitation: return "invite"
        case .attendees: return "guests"
        case .detached: return "detached"
        }
    }

    nonisolated static func spanWord(_ span: EventSpan) -> String {
        switch span {
        case .thisEvent: return "this"
        case .futureEvents: return "future"
        }
    }

    /// The sheet's write: `create`, `edit` (the words of `event write`).
    nonisolated static func opWord(_ op: EventWrites.Sheet) -> String {
        switch op {
        case .create: return "create"
        case .edit: return "edit"
        case .delete: return "delete"
        }
    }

    /// A `fail` line's code as written: one of `codeWords`, or an `EKErrorCode`'s number (1 to `codeDigits` ASCII digits);
    /// anything else `other`.
    nonisolated static func code(_ code: String) -> String {
        if codeWords.contains(code) { return code }
        let digits = code.unicodeScalars.allSatisfy { $0.isASCII && CharacterSet.decimalDigits.contains($0) }
        return digits && (1...codeDigits).contains(code.unicodeScalars.count) ? code : "other"
    }

    /// The code of an error a write threw: its `EKErrorCode`'s number when it is EventKit's (`EKErrorDomain`), else
    /// `other` (§3.11: `EKErrorCode の数|other`).
    nonisolated static func code(for error: Error) -> String {
        let error = error as NSError
        return error.domain == EKError.errorDomain ? code(String(error.code)) : "other"
    }
}
