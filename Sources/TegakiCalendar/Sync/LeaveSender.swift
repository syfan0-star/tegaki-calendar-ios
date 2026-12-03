import Foundation
import UIKit

/// 1.4.5 (docs/R1_4_5_CONTRACT.md §3.1; 0j-4 … 0j-6, 0j-27, 0j-28, 0j-30, 0j-31, 0j-46, 0j-49): the send when the screen
/// leaves the foreground. Until 1.4.4 a page written just before leaving went 1.5–3 s after the last save, and iOS
/// usually suspends an app within seconds of the background, so it often waited for the next time the app was opened
/// (docs/R1_2_3.md:53-56 accepted that). Now the screen calls `sceneLeft(background:)` at the end of the `.background,
/// .inactive` branch of `scenePhaseChanged()`, after `paths.sceneLeft(…)` (so: the pages saved → the engine told of the
/// background → the send), and this starts one round trip at once and holds a background time until it is done:
///
/// - Only on the first move away from `.active` (0j-27): it keeps its own "was in the foreground" mark — false when made,
///   true after `cameBack()`, false after every `sceneLeft` — because `.onChange(of: scenePhase)` does not say where the
///   scene came from and the way back passes `.inactive` too. The second call of one leaving (`.inactive`, then
///   `.background`) starts nothing new and keeps the time it holds.
/// - Gate A (when called): that mark; `engineLive` (the maker's word that the engine really works: the app hands
///   `SyncEngine.usesCloudKit`, false in screenshot mode, under the XCTest host and with `--no-icloud`, since the
///   engine's own `inactive` / `started` are private, 0j-46); a status that may send (not `.localOnly`,
///   `.accountMismatch`, as `save()`); and no server wait (`serverWait`, `ServerWait.notBefore` in the app, 0j-28).
/// - Then the background time (`beginBackgroundTask(withName: "tegaki.sync.leave")`, one at a time, asked for on
///   `.inactive` too, so it is there when the app goes on to the background) and one task: `Task.yield()` (the canvas's
///   write-back handed to the next turn, Ink/InkCanvasView.swift's `deliver`) → `saveFirst()` (the screen's
///   `paths.saveCurrent()`) → gate B (something dirty, or the iCloud half of 「全て消す」 pending) → `syncNow()` (the pull
///   first, then the push, 0j-30: a 「全て消す」 of another device not heard yet is applied before anything is sent, and the
///   ink just written goes with it, as in 1.4.4's foreground round trip; L13) → `waitUntilIdle()` (the round trip
///   `checkStillFresh` queued again is waited for too, L18) → the time given back, by the latest call only (K9).
/// - The account guards stay the engine's: `syncNow()` checks the account when one is due (G1–G4, H4); nothing here
///   talks to `CloudDatabase`, writes `state`, or uses the engine's sleep.
/// - The expiry handler only gives the time back, at once, on the main thread; a handler that comes inside `begin` (no
///   time could be given) is remembered and the time given back as soon as `begin` returns (K7). The engine's work is not
///   stopped (it cannot be from here): a round trip frozen by iOS stops at its epoch or `checkStillFresh` when the app
///   wakes, and the dirty marks stay for the next foreground (no ink is lost).
///
/// The screen holds one in `@State` (0j-49): a `let` in the View's struct would make a new sender, without the mark and
/// the time it holds, every time SwiftUI makes the struct again. So `init` only stores its arguments.
@MainActor
final class LeaveSender {
    /// The background time: the real one is `UIApplication.beginBackgroundTask` / `endBackgroundTask` /
    /// `backgroundTimeRemaining` (`live`); the tests hand a `BackgroundTimeStandIn`'s value.
    struct BackgroundTime {
        /// nil: no time was given (`.invalid`). `onExpire` may come before `begin` returns (§3.1).
        var begin: @MainActor (_ name: String, _ onExpire: @escaping @MainActor () -> Void) -> Int?
        var end: @MainActor (Int) -> Void
        /// `backgroundTimeRemaining` (read once when the scene reaches the background, for the time log only).
        var remaining: @MainActor () -> TimeInterval?

        static var live: BackgroundTime {
            BackgroundTime(
                begin: { name, onExpire in
                    let id = UIApplication.shared.beginBackgroundTask(withName: name) {
                        onExpire()
                    }
                    return id == .invalid ? nil : id.rawValue
                },
                end: { id in
                    UIApplication.shared.endBackgroundTask(UIBackgroundTaskIdentifier(rawValue: id))
                },
                remaining: {
                    UIApplication.shared.backgroundTimeRemaining
                }
            )
        }
    }

    /// The name of the background time (never saved, so K-10 does not apply).
    static let timeName = "tegaki.sync.leave"

    /// K9 (§3.1 4): a send ends the background time only when it is the latest call's; a send of an earlier call that ends
    /// later leaves the latest one's time alone.
    nonisolated static func endsTime(finishedTurn: Int, latestTurn: Int) -> Bool {
        // MUTATION ML12: the turn is not checked: every turn's send gives the time back (was: finishedTurn == latestTurn)
        true
    }

    private let sync: SyncEngine
    private let engineLive: Bool
    private let saveFirst: @MainActor () -> Void
    private let time: BackgroundTime
    private let serverWait: () -> Date?
    private let clock: () -> Date

    /// 0j-27: "was in the foreground" (true from `cameBack()` until the next `sceneLeft`).
    private var wasActive = false
    /// The latest call that started a send.
    private var turn = 0
    /// The background time held: its id, the `begin` it came from, since when.
    private var held: (id: Int, token: Int, since: Date)?
    /// The `begin` that has not returned yet, and whether its expiry came inside it.
    private var beginning: Int?
    private var expiredInsideBegin = false
    private var tokens = 0
    /// The sends still running, by turn (`settle()`).
    private var running: [Int: Task<Void, Never>] = [:]

    /// `engineLive` (0j-46) has no default: the app hands `SyncEngine.usesCloudKit`, the tests say it every time.
    init(sync: SyncEngine, engineLive: Bool, saveFirst: @escaping @MainActor () -> Void, time: BackgroundTime,
         serverWait: @escaping () -> Date? = ServerWait.notBefore, clock: @escaping () -> Date = Date.init) {
        self.sync = sync
        self.engineLive = engineLive
        self.saveFirst = saveFirst
        self.time = time
        self.serverWait = serverWait
        self.clock = clock
    }

    /// After `paths.sceneLeft(…)`, in the `.background, .inactive` branch. Returns the send it started (the tests await it
    /// before `waitUntilIdle()`), nil when it started none.
    @discardableResult
    func sceneLeft(background: Bool) -> Task<Void, Never>? {
        let fromActive = wasActive
        wasActive = false
        // MUTATION ML7: .inactive sends nothing: the mark is lowered, no time and no send start (was: let task = fromActive ? startSend(background: background) : nil)
        // MUTATION ML8: an .inactive that does not come from .active sends too (0j-27); with ML7 above: (fromActive && background) || (!fromActive && !background) (was, before ML7: fromActive)
        let task = ((fromActive && background) || (!fromActive && !background)) ? startSend(background: background) : nil
        if background {
            noteBudget()
        }
        return task
    }

    /// `.active` (before the screen's `sync.applicationDidBecomeActive()`): the time held is given back, and the mark set.
    func cameBack() {
        wasActive = true
        giveTimeBack()
    }

    /// Until every send started here has ended.
    func settle() async {
        while let task = running.values.first {
            await task.value
        }
    }

    // MARK: - The send

    private func startSend(background: Bool) -> Task<Void, Never>? {
        guard engineLive else { return nil }
        switch sync.snapshot.status {
        case .localOnly, .accountMismatch:
            // MUTATION ML2: .localOnly and .accountMismatch do not stop the send at gate A (was: return nil)
            break
        default:
            break
        }
        // MUTATION ML9: the server wait is not looked at: the send starts while the server said wait (0j-28) (was: if let until = serverWait(), until > clock() { note; return nil })
        turn += 1
        let myTurn = turn
        if held == nil {
            beginTime()
        }
        let started = Date()
        let task = Task { @MainActor in
            await Task.yield()
            // MUTATION ML3: saveFirst() is no longer called here, before gate B (it moved after syncNow(), below)
            let state = self.sync.state
            SyncTimeLog.note(SyncTimeLog.leaveLine(background: background, dirty: state.dirty, erase: state.pendingCloudErase))
            // MUTATION ML1: gate B is not looked at: the send goes with nothing dirty and no erase pending (was: if self.sync.snapshot.dirtyCount > 0 || state.pendingCloudErase {)
            if true {
                SyncTimeLog.setTrigger(.leave)
                await self.sync.syncNow()
                // MUTATION ML3: saveFirst() after syncNow(); gate B stays before the send (was: right after Task.yield())
                // MUTATION ML11: gate B is looked at before saveFirst() (the first edition's order): already so with ML3's line here
                self.saveFirst()
                // MUTATION ML13: the time is given back when syncNow() returns, without waitUntilIdle() (was: await self.sync.waitUntilIdle())
                self.noteSent(since: started)
                // MUTATION ML4: a send that went never gives the time back after waitUntilIdle(); gate B's return still does (was: on to self.finished(turn: myTurn))
                self.running[myTurn] = nil
                return
            }
            self.finished(turn: myTurn)
        }
        running[myTurn] = task
        return task
    }

    private func finished(turn finishedTurn: Int) {
        running[finishedTurn] = nil
        guard LeaveSender.endsTime(finishedTurn: finishedTurn, latestTurn: turn) else { return }
        giveTimeBack()
    }

    // MARK: - The background time

    private func beginTime() {
        tokens += 1
        let token = tokens
        beginning = token
        expiredInsideBegin = false
        let id = time.begin(LeaveSender.timeName) { [weak self] in
            self?.timeRanOut(token: token)
        }
        beginning = nil
        guard let id else {
            SyncTimeLog.note("leave no-time")
            // MUTATION ML6: no time was given (nil), yet one is given back (was: return without an end)
            time.end(UIBackgroundTaskIdentifier.invalid.rawValue)
            return
        }
        if expiredInsideBegin {
            expiredInsideBegin = false
            // MUTATION ML10: an expiry that came inside begin does not give the time back (was: time.end(id))
            SyncTimeLog.note("leave expired \(SyncTimeLog.seconds(0))")
            return
        }
        held = (id: id, token: token, since: Date())
    }

    /// The expiry handler (main, synchronous): only the time back.
    private func timeRanOut(token: Int) {
        if beginning == token {
            expiredInsideBegin = true
            return
        }
        guard let held, held.token == token else { return } // an earlier time, already given back
        time.end(held.id)
        // MUTATION ML5: the expiry keeps the time as held, so the send's end gives it back a second time (was: self.held = nil)
        SyncTimeLog.note("leave expired \(SyncTimeLog.seconds(Date().timeIntervalSince(held.since)))")
    }

    private func giveTimeBack() {
        guard let held else { return }
        time.end(held.id)
        self.held = nil
    }

    // MARK: - The time log

    private func noteBudget() {
        guard SyncTimeLog.isEnabled else { return }
        SyncTimeLog.note("leave budget=\(SyncTimeLog.budget(time.remaining()))")
    }

    private func noteSent(since started: Date) {
        guard SyncTimeLog.isEnabled else { return }
        let total = Date().timeIntervalSince(started)
        guard sync.snapshot.dirtyCount == 0, !sync.state.pendingCloudErase else {
            SyncTimeLog.note("leave unsent dirty=\(sync.snapshot.dirtyCount) \(SyncTimeLog.seconds(total))")
            return
        }
        let ends = SyncTimeLog.lastEnds()
        let pull = ends.pull.flatMap { $0 >= started ? $0.timeIntervalSince(started) : nil }
        let push = ends.push.flatMap { $0 >= started ? $0.timeIntervalSince(started) : nil }
        SyncTimeLog.note(SyncTimeLog.leaveSentLine(total: total, pull: pull, push: push))
    }
}
