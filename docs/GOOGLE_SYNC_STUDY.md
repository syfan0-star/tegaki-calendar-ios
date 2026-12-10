# Connecting Tegaki Calendar directly to Google Calendar: design study

Written 2026-12-09 13:1x JST by the design lead, from two code readings and three research reports (dated 2026-12-09). It is a study: nothing has been built, no Google console has been touched, and the owner has not yet taken any decision listed here.

**Revised 2026-12-09 13:4x JST** after two critic reviews (facts, feasibility). I re-opened every cited official page and code anchor the critics named. The changes are listed in the **Review log** at the end. The plain-Japanese summary for the owner is `GOOGLE_SYNC_STUDY.ja.md` in the same folder.

> **On hold** 「保留（本人 2026-12-10、L51）。番号は再開の時に決める（L52 で 1.6 は繰り返しの予定）」. On 2026-12-10 the owner put the direct Google connection on hold (L51, `docs/R1_5_1.md`): Google's OAuth verification would need a demo video on YouTube, which was more than intended; cost was not the issue. L52 then made **1.6 the recurring-events version** (EventKit). This study's "1.6" (the Google version) has no number until the work resumes, and its other version numbers are kept here as written. Item (7) of §3.2, the terms-revision notice, was taken out of 1.5.1 before any release (`docs/R1_5_1_CONTRACT.md` 4th edition, 0k-43).

**How to read the references**

- **Code anchors** are `path:line` in the read-only checkout `.../scratchpad/r15-wd2s`. One reader reports that this checkout is on branch `r15-w-rec` (HEAD c74b837), which adds only records commits on top of `r15`.
- I re-read these anchors myself:
  - `EventStoreModel.swift:96-101`
  - `SpanSession.swift:363`
  - `EventDragController.swift:53-65`
  - `CalendarRootScreen.swift:1818-1826` and `:3257-3283`
  - `project.yml:88-98`
  - `EventKitService.swift:497-505`
  - `EventMoveRules.swift:53`, `:73-85`, `:108`, `:120`, `:157`, `:189`
  - `EventRefresh.swift:140-150`
  - `EventDraft.swift:88-94`
  - `build.yml` (487,803 bytes, quick lane at `:930-945`, size gate at `:261-262`)
  - `SyncTimeLog.swift:22`
  - `docs/R1_5.md:3174-3194`
- Line numbers in the Markdown docs may differ by a few lines from the readers' reports. For example, the "strokes across cells" row is `docs/SUPPORT.md:334` in this checkout, while the reader cited `:332`.
- **Google and Apple facts** carry a link. Links marked *(forum)* or *(community)* are not official and are evidence only. **UNCONFIRMED** marks anything no official page settles.
- *Estimate* marks my own numbers.

---

## 0. Summary

- **What "quick" can mean.** Without a server, Tegaki cannot be told when something changes in Google. A direct connection can still guarantee three things:
  - a change made in Google appears **within about a minute while Tegaki is open and in use** (up to about four minutes if the app is left open untouched for 5 minutes or more, §4.4);
  - it appears **within a second or two of opening or returning to Tegaki**;
  - Tegaki's own edits reach Google **within a second or two**.

  Nothing can arrive while Tegaki is closed. This is a large and certain improvement over today's iOS fetch path for Google calendars: iOS fetches on its own schedule, the owner has set that to 15 minutes, and asking iOS to fetch is only advisory.
- **Recommendation: option C.** Read and write Google directly, keep EventKit for every other calendar, and hide the iOS copy of the connected Google account automatically. Ship it as the "Google version" (1.6). Ship the cheap iOS fetch nudges (option A) first as 1.5.1: they help every user, including iCloud users, whom a Google connection cannot help.
- **The hard parts are outside the code:**
  - Google **requires** the homepage and the privacy policy to be "hosted on a verified domain you own" ([verification requirements][o-verif-req]; [privacy policy requirements][o-privacy-req]; [policies][o-policies]). `github.io` is a shared provider domain, and for that case Google advises moving to your own domain ([policy compliance][o-compliance]). A custom domain bought by the owner is therefore **effectively required**. Whether a URL-prefix-verified `syfan0-star.github.io` would be accepted is UNCONFIRMED, and community reports say it fails.
  - Serving the new pages from a new GitHub Pages repository touches the owner's standing rule against publishing other Pages (`tegaki-calendar/docs/SETUP.md:131-143`), so it needs the owner's explicit consent (decision 7).
  - Many published texts (privacy policy, terms, support, store text in 16 locales, review note) promise "no Google connection".
  - The terms require the new text and its effective date to be announced 30 days ahead.
  - App Review needs a way to test the Google connection: a demo Google account made by the owner, or a demo mode that Apple approves in advance (guideline 2.1, §8.3).
- **CI has almost no room left.** `build.yml` has 2,197 bytes free, and every new release branch costs about 1,000 bytes. A `build.yml` diet must be the first CI task of 1.5.1 (§9.1).
- **Size.** About **8,000-12,000 lines including tests** (*estimate*, re-based on the 1.4.4 → 1.5 record), larger than the first estimate.
- **Calendar time** for the Google version, as an estimate: about **7 to 10 weeks** if Google verification goes smoothly, and **3 months or more** if it stalls.

---

## 1. Goal, and what "quick" can mean without a server

### 1.1 The goal

The owner uses Google Calendar as the main calendar and also has the same Google account in iOS Calendar. Edits made in Google took a long time to appear in Tegaki, and opening Apple Calendar made them appear. The owner asked for two things: a direct connection to Google, and advice to users to make Google their main calendar (task context; owner's decision L46 at `docs/R1_5.md:3189`, replaced in its timing by L47 at `:3194`).

Two facts from the record frame the goal honestly:

1. **Today Tegaki shows only what iOS has already put in the device calendar database.**
   - Every read goes through `EKEventStore` (`Calendar/EventKitService.swift:14-31`, `:138-173`).
   - Tegaki asks iOS to fetch (`refreshSourcesIfNecessary`) only on the ☁ and 「今すぐ同期」 paths (`Calendar/EventRefresh.swift:140-150`).
   - That path is skipped whenever ink sync is `.localOnly`, `.accountMismatch`, waiting or already syncing (`Views/CalendarRootScreen.swift:3259-3272`; `Sync/ManualSync.swift:39-57`).
   - On return to the foreground Tegaki only re-reads the device database (`CalendarRootScreen.swift:1820-1825`).
2. **At least one slow case the owner saw was an iCloud event, not a Google one.** On 12/6 the third case was a **deletion**: the event did not disappear (消えず) for more than 40 s after ☁, and when it disappeared some time after Apple Calendar was opened, it disappeared from Tegaki too. It is recorded as 「iCloud の予定」 (`docs/R1_5.md:3184`). The owner also reported that Google's own app and website react at once while iCloud is slow (same line).

   A direct Google connection speeds up **Google-hosted calendars only**. iCloud calendars still come through iOS. Option A (the fetch nudges) is therefore still needed whatever we decide for Google.

### 1.2 What each path can deliver

| Path | Change made elsewhere → visible in Tegaki | Why |
|---|---|---|
| **Today**, Google via iOS | From seconds to the iOS fetch interval (the owner set 15 min, `docs/R1_5.md:3184`), or longer | **"Automatic"**: Apple's iPad User Guide says "Automatically is the default selection, which means new data is downloaded when your iPad is charging and connected to Wi-Fi" (stated for Mail accounts at Settings > Apps > Mail > Mail Accounts > Fetch New Data; [Apple][a-ipad-fetch]). That **Google accounts are fetch-only (no push)** for calendars is still **UNCONFIRMED** by an Apple or Google page (task context; `docs/R1_5.md:3176`). Opening Apple Calendar evidently makes iOS fetch (owner's observation). |
| **Today**, iCloud via iOS | Usually seconds, sometimes much longer (owner's 12/6 case) | iOS receives CalDAV pushes for iCloud. Tegaki reloads 1 s after `.EKEventStoreChanged` (`EventStoreModel.swift:96-101`). The owner's "1秒" is read this way (`docs/R1_5.md:3180`, inference). |
| **A**: iOS path plus fetch nudges | Google: no better than "when iOS decides". Likely faster in practice, but **no guaranteed bound**. iCloud: unchanged, plus ☁ always works. | Apple's page says it "Pulls new data from remote sources, if necessary" and is used "if the local data is out of date" ([Apple][a-refresh]). The description is conditional: no Apple page says when iOS judges the data out of date, and none gives a timing guarantee ([forum][a-forum-766375] reports it as advisory). The plan therefore sets **no fixed Google target** (`plan-additions.txt`, last item). |
| **B / C**: Google direct, app open, in front and in use | **At most one poll interval plus about 1 s.** With 60 s ±25 % jitter that is at most about 76 s, about 30 s on average (*estimate*). After 5 minutes without a touch the interval grows to 180 s (§4.4). | Incremental `events.list` with `syncToken` ([sync guide][g-sync]). Google advises varying the interval by ±25 %, and it also **discourages per-minute polling** and recommends push instead ([quotas guide][g-quota]). Push is impossible without a server (§2.3), so the poll is kept modest and R9 and R19 watch the cost. |
| **B / C**: Google direct, on launch or return | **About 1 to 2 s after the app becomes active** (*estimate*: one request per shown calendar in parallel, plus one token refresh if the access token has expired) | Same incremental call, triggered on `.active`. |
| **B / C**: Google direct, app closed | **Nothing until the app is opened.** Background refresh is best effort with no timing promise. | `BGAppRefreshTask` runs when the system decides, for "up to 30 seconds" ([Apple][a-bg-strategies]). `earliestBeginDate` only means "won't begin sooner" ([Apple][a-earliest]). Low Power Mode turns Background App Refresh off ([Apple][a-lowpower]). |
| **C**: Tegaki's own edit → visible in Google | **About 1 s** (one `PUT`, `POST` or `DELETE`) | Direct write ([update][g-update], [insert][g-insert]). |
| **B**: Tegaki's own edit → visible in Google | Whenever iOS uploads its local change (UNCONFIRMED timing), and **Tegaki's own display can jump back** until the round trip completes (§2.2) | The write goes into the hidden EventKit copy, while the display reads Google. |
| **D**: push via our own server | Seconds, even when Tegaki is in the background (with limits) | Needs an HTTPS webhook with a valid certificate ([push guide][g-push]). Ruled out by the no-server rule (§2.3). |

**The promise we can honestly make** (store and support text): "If you connect Google Calendar in Tegaki, changes made in Google appear within about a minute while you are using Tegaki, and right away when you open it." We cannot promise anything for iCloud, or for Google calendars that are not connected directly.

### 1.3 On "tell users to use Google Calendar as their main calendar"

I do not recommend telling every user to change their main calendar:

- iCloud-only users must keep working exactly as now (hard constraint).
- Moving a main calendar is a data migration that Tegaki cannot do for them.
- Tegaki would then depend on a Google feature that needs Google's verification and could be withdrawn.

Instead, the support page and the connect screen should say: "If you use Google Calendar, connect it directly in Tegaki: changes appear fastest that way. iCloud calendars keep working as before, through iOS." A support FAQ can add, as an option, that people who find iCloud slow can keep their events in Google and connect Google directly. That is the owner's own setup (§8).

---

## 2. Options compared

### 2.1 Table

The effort is a lines-of-code *estimate*. It includes tests but not localisation text. **Re-based after review:** the first estimate (seam 6-7 files and 650-900 lines; C at 4,500-6,500) left out the drag-code changes (§4.1) and was low against the project's own record. From 1.4.4 to 1.5 (`git diff --numstat r144-v-b12b648 r15-v-5b15f0f`) the product grew by 8,864 lines (without the generated `.xcstrings`) and the tests by 12,525. The finger feature alone is `EventDragController` 2,017 + `EventPress` 1,173 + `EventDragOverlay` 551 lines. Under the same contract, mutation and frozen-test practice, tests run at 1.5-3× the stated product lines. For comparison, the Web version's Google client is 961 lines of JavaScript: `auth.js` 401, `http.js` 368, `calendar.js` 192 (`/Users/ikedamasataka/Documents/Codex/tegaki-calendar/js/google/*.js`). That client reads windows and writes events, but has no `syncToken`, no disk cache and no PKCE.

| | **A**: iOS path plus fetch nudges (1.5.1 ideas) | **B**: read Google directly, write through EventKit | **C**: read and write Google directly, EventKit for everything else | **D**: push via a server |
|---|---|---|---|---|
| **What it is** | Ask iOS to fetch on launch, on return (+5 s, +15 s), every ~60 s while open, after own writes, and on every ☁ tap whatever the ink state. Add logging. (`plan-additions.txt` items 1-13; L41 and L45 at `docs/R1_5.md:3172`, `:3182`) | A Google client that reads into a local cache. Writes to Google calendars still go to the EventKit copy of the same account. | A Google client that reads and writes. EventKit continues unchanged for iCloud, local, Exchange and other CalDAV calendars. | Google `events.watch` → our HTTPS server → APNs silent push → app |
| **Effort** | About 6-8 files (`EventRefresh`, `CalendarRootScreen`, `ManualSync`, `SyncTimeLog`, `InkTrace`, `EventStoreModel`, `LeaveSender`, settings text). About 300-500 product lines and 400-600 test lines (*estimate*). Raising the `InkTrace` limit needs a `DATA_1_1` re-base (§4.9). | Seam (~900-1,300) + OAuth and Keychain (~500-700) + REST client, cache and sync (~1,300-1,900) + mapping and time zones (~400-600) + dedupe (~400-600) + settings sub-screen, connect and disclosure screens, dedupe list, states (~600-900) + tests (~3,000-4,500). **About 6,500-9,500 lines** (*estimate*). | B + writes (create, PUT with If-Match, delete, duplicate, undo, per-event write queue, revert path, ~800-1,100) + drag and sheet changes (~300-500) + more tests (~1,000-1,500). **About 8,000-12,000 lines** (*estimate*). | C + a server, hosting, a certificate, token custody, APNs keys, operations. Not estimated. |
| **Delay for Google changes** | Unbounded. iOS decides. Likely better than today, but not measurable until 1.5.1 logs come in. | ≤ ~76 s while in use (≤ ~225 s if left untouched); ~1-2 s on open. **Own edits may bounce back** until iOS uploads them and the next poll returns them. | ≤ ~76 s while in use (≤ ~225 s if left untouched); ~1-2 s on open; own edits about 1 s and optimistic on screen. | Seconds. Background delivery is limited: Apple rate-limits silent pushes to about three per hour ([Apple][a-bg-strategies]). |
| **Delay for iCloud changes** | Same as today, plus ☁ always works | Same as today | Same as today | Same as today |
| **Google verification** | None | **Yes.** Reading events is sensitive: Google's own example of a sensitive scope is "reading events stored in Google Calendar" ([Google][o-sensitive-dev]). | **Yes**, the same verification as B (sensitive, not restricted: §6) | Yes, plus server security questions |
| **Privacy and App Store** | No text changes beyond an optional "slow events" help line. App Privacy unchanged. | All "no Google connection, no sign-in" statements change (§8). New network contacts: `accounts.google.com`, `oauth2.googleapis.com`, `www.googleapis.com`. | Same as B | Same as B, plus "we run a server that holds your tokens": a much bigger privacy change, and the label very likely changes |
| **Works without the Google account in iOS?** | n/a | **No writes** to Google events (read-only) unless the account is also in iOS | Yes | Yes |
| **Risk to iCloud-only users** | Low. More refreshes and reloads; check the redraw while drawing (L41 O2, `docs/R1_5.md:3172`). | Low-medium. Refactor of `EventStoreModel` behind the seam; Google code dormant until connected. | Same as B | Same as B, plus a dependency on our uptime |
| **Owner's work** | Device checks only | Google Cloud setup, domain, verification, demo video (§7) | Same as B | Same as B, plus running a server |

### 2.2 Why B is worse than it looks

B seems cheaper because EventKit already writes. But it reads from one place (Google, directly) and writes to another (the EventKit copy, which iOS uploads later). So:

- **Own edits bounce.** After a finger move, the direct cache still holds the old time. The event jumps back on the next reload and returns only after iOS uploads the change and a later poll fetches it. Hiding this needs an overlay of pending EventKit writes, which is a second cache.
- **It needs both copies.** Writes need the account in iOS Settings, and reads need the direct connection. The dedupe logic (§5) would have to hide the EventKit copy for display but keep it for writing.
- **The verification work is identical.** Read-only scopes still need sensitive-scope verification (§6), so B saves only the write code, about 1,500-2,500 lines including tests (*estimate*).

### 2.3 Why D is out of scope

- **Push needs a server.** `events.watch` channels are `web_hook` only, the address "must use HTTPS", and Google delivers only with a valid certificate ([push guide][g-push]). Channels expire (default TTL 604800 s) and do not renew themselves. Notifications carry no body, so the app must still call the API ([events.watch][g-watch]).
- **Silent APNs pushes would also need our server** and are rate-limited ([Apple][a-bg-strategies]).
- **A server breaks hard constraints.** The rule is "no server of our own". A server would also hold users' tokens, which changes the privacy position completely.

---

## 3. Recommendation and version plan

### 3.1 Recommendation

**Option C**, with these defaults:

- **Opt-in and dormant.** Without a connection, not one line of Google code runs. iCloud-only and iOS-Google users see exactly what they see now.
- **One Google account per device** in the first version. Connecting is per device: the iPad and the iPhone each connect on their own, and they may even use different Google accounts. Handwriting is shared through iCloud either way, so two devices can show different events under the same ink (R24; support FAQ; check G-27).
- **The iOS copy is hidden automatically** (§5), with a list the user can override. **The two copies are never shown at once.** The iOS copy comes back only when the Google connection fails for an authorization reason, not during a short offline spell (freshness rules, §4.8).
- **No offline write queue in the first version.** Writes to Google events need a network. Tegaki refuses them up front when offline (§4.7).
- **Recurring Google events: この回だけ only** in the first version. 以降すべて for Google events comes with the RRULE work in 1.7 (§3.3).

### 3.2 Version plan

| Version | Contents | Why here |
|---|---|---|
| **1.5** (in App Review since 12/9 12:43, `docs/R1_5.md:3194`, `:3196`) | Unchanged | L47 |
| **1.5.1**: event fetch nudges and logs (option A) | (0) **First CI task: a `build.yml` diet** (§9.1), measured before anything else is added. (1) ☁ and 「今すぐ同期」 always ask iOS to fetch, whatever the ink state. (2) Fetch on launch and on return (+5 s, +15 s), about every 60 s while open, and after own writes. (3) All logging items in `plan-additions.txt`. (4) The already planned O4/O5/O6 items (L41, `docs/R1_5.md:3172`). **New for the Google version:** (5) counts-only "Google-shaped source" lines: number of `.calDAV` sources, and per source the number of calendars with `isSubscribed` true and false, whether a source title contains `@` (yes/no), how many external ids end in `@google.com` (k/n). These pre-measure the dedupe signals of §5 without any Google code. (6) **Optional:** the `EventSource` seam with only the EventKit adapter (identical behaviour), so the refactor gets real-world use from iCloud users before any Google code exists. Include it only if it passes the frozen `EventStoreModel*Tests` unchanged and does not delay 1.5.1. (7) An in-app and support-page **notice of the coming terms and privacy change** (TERMS Article 11, `TERMS.md:103-106`; PRIVACY `:83`), which starts the 30-day clock (§8.1). Article 11 requires the **new text and its effective date**, so the final Google sections and a fixed date that does not depend on 1.6's release must be ready for 1.5.1. Budget the notice UI and its strings in 10 languages in 1.5.1. **「1.5.1 から外した（L51）」: dropped from 1.5.1 on 2026-12-10, before any release; nothing was announced. A restart needs a new date, a new text and the owner's approval again (§8.1).** (8) The `InkTrace` limit raise (`plan-additions.txt` item 10) changes a frozen data file and needs a governed `DATA_1_1` re-base (§4.9). | Helps every user, including iCloud (the owner's 12/6 case). Needs no Google approval. Gives the measurements the Google version needs. |
| **1.6**: the Google version (option C) | Seam (if not in 1.5.1), OAuth, Keychain, Google source with cache and polling, mapping, time zones, writes for every 1.5 finger operation and the sheet (この回だけ for recurring), dedupe, settings sub-screen, logs, privacy, terms, support and store text in 16 locales, and an App Review demo account or an approved demo mode (§8.3). **Release only after Google approves the sensitive scopes** (§6). | The owner's priority (L46). Its release date is set by Google's review, not by our code. |
| **1.7**: recurring-event creation (moved from 1.6, L43 at `docs/R1_5.md:3174`) | A 「繰り返し」 row in the create and edit sheet, writing `EKRecurrenceRule` for EventKit calendars and an RRULE in `recurrence` (with the required IANA `timeZone`) for Google calendars ([events resource][g-events]). Adds 以降すべて for Google recurring events (series split, §4.6). | Both need the same RRULE builder. Doing recurrence before Google would mean writing it twice, or shipping a Google version whose newest editor feature does not work on Google calendars. |

**How recurring creation interacts with the Google version.**

- **If 1.6 is Google** (recommended), the 1.7 recurrence row must write to both back ends from day one. The 1.6 Google source should already read and display recurring series correctly, which it does through `singleEvents=true` (§4.5), and move single occurrences.
- **If the owner prefers recurrence first** (decision 3), recurring creation ships with EventKit only. The Google version must then include RRULE writing for Google calendars, which adds about 300-500 lines (*estimate*) and some review time to it.
- **Useful overlap.** Google's verification wait (up to 10 business days, possibly months) is idle time for the code. The recurrence work can be built on its own branch during that wait without being bundled into 1.6.

---

## 4. Architecture of option C

### 4.1 The event-source seam

**Where.** `EventStoreModel` is the only object the UI uses for events:

- `@StateObject` at `Views/CalendarRootScreen.swift:163`;
- `@ObservedObject` at `Views/SettingsScreen.swift:26`;
- the `EventDragModel` conformance at `Views/EventDragController.swift:65`;
- the window closures at `CalendarRootScreen.swift:1688-1691`, passed through `Span/ScreenPaths.swift:205-210`, `:519` to `SpanSession.eventSource` (`Span/SpanSession.swift:363`);
- `ManualSync` through `refreshFromSources` (`EventRefresh.swift:140-150`).

Only four files **in `Sources`** import EventKit: `EventKitService.swift`, `EventStoreModel.swift`, `EventRefresh.swift` and `EventDraft.swift`. TegakiKit has none. Three test files also import EventKit: `EventKitServiceTests`, `EventKitServiceMoveTests` and `EventRefreshTests`.

**Event tests the seam must keep compiling and passing unchanged:** `EventStoreModelSpanTests` (frozen, `tools/span/TESTS_1_3.sha256`), `EventStoreModelYearTests` (frozen, `TESTS_1_4_3.sha256`), `EventStoreModelMoveTests` and `EventDragControllerTests` (they pin today's synchronous model API, `EventStoreModelMoveTests.swift:65-146`), `EventKitServiceTests`, `EventKitServiceMoveTests`, `EventRefreshTests`, `EventMoveRulesTests`, `DemoEventBookTests`, `EventEditorSheetTests`, `EventEditorFormTests`, `EventAccessibilityTests`, `EventPressTests`, `InkCanvasEventPressTests`, `ScreenPathsEventTests`, `EventDateTextTests`, and `SettingsPageSectionTests` (frozen, `TESTS_1_3.sha256`, §8.4). If the next contract freezes 1.5's tests, as `TESTS_1_4_4` was frozen for 1.5, new enum cases (`EventMoveRules.Refusal`, `EventDragNotice`, `EventWriteError`) must be checked against exhaustive `switch`es in those tests (`EventMoveRulesTests`, `EventDragControllerTests`, `EventStoreModelMoveTests` and others use them). Layout works on the source-neutral `LayoutEvent` (`TegakiKit/Sources/Layout/LayoutEvent.swift:12-29`).

**Members that change.** `EventStoreModel` holds a concrete `let service: EventKitService` (`EventStoreModel.swift:58`, `:82-84`) and `calendars: [EKCalendar]` (`:38`), with `isHidden(_: EKCalendar)` (`:203`) and `setHidden(_:calendar:)` (`:211`). The code reading found no users of these EventKit-typed members outside the model, except one test that reaches `model.service` (`EventStoreModelSpanTests.swift:48`, frozen; keep `service`).

**Proposed shape** (new file `Calendar/EventSource.swift`). **Revised after review:** the model's public API stays exactly as it is today, synchronous, because `EventStoreModelMoveTests` (`:112`, `:119`, `:204-205`) and the sheet's delete (`CalendarRootScreen.swift:2547`) call it synchronously. Google's sheet writes get a **separate awaited path**.

```swift
@MainActor protocol EventSource: AnyObject {
    var kind: EventSourceKind { get }                 // .eventKit, .google
    var isReadable: Bool { get }
    var calendars: [CalendarOption] { get }           // CalendarOption already exists without EKCalendar (EventDraft.swift:86-121)
    func owns(eventId: String) -> Bool
    func owns(calendarId: String) -> Bool
    func events(from: DayKey, to: DayKey, calendarIds: Set<String>, allDayOnly: Bool, keepingEarlier: Bool) -> [LayoutEvent]  // synchronous
    func detail(eventId: String) -> EventDetail?
    func facts(eventId: String) -> EventFacts?
    func find(id: String, near: Date) -> EventFacts?
    func isRecurring(eventId: String) -> Bool        // used at CalendarRootScreen.swift:2486-2487
    func isEditable(eventId: String) -> Bool
    // Finger writes: synchronous, as EventDragModel needs (Google applies to its cache and queues the request, §4.6)
    func move(eventId: String, expected: EventFacts, start: Date, end: Date) throws -> String
    func duplicate(eventId: String) throws -> (id: String, written: EventFacts)
    func delete(eventId: String, span: EventSpan) throws
    // Sheet writes, EventKit: synchronous, as today
    func create(_ draft: EventDraft) throws -> String
    func update(eventId: String, with draft: EventDraft, span: EventSpan) throws
    func refresh(_ trigger: RefreshTrigger)          // launch, active, poll, write, tap, now
    var changed: AnyPublisher<Void, Never> { get }   // like .EKEventStoreChanged
}

/// Google only: the sheet waits for the server (no optimism).
@MainActor protocol AwaitedEventWrites: AnyObject {
    func createAwaited(_ draft: EventDraft) async throws -> String
    func updateAwaited(eventId: String, with draft: EventDraft, span: EventSpan) async throws
    func deleteAwaited(eventId: String, span: EventSpan) async throws
}
```

- **The model's members stay where they are.** `requestAccess()` and `refreshStatus()` (`EventStoreModel.swift:107-116`) stay EventKit-only. `defaultCalendarId` (`:238-245`) accepts a `g:<calKey>` only while Google is connected and that calendar is writable; otherwise it falls back as today. The screen's sheet handler is already `async throws` (`handleSubmit`, `CalendarRootScreen.swift:2511`); it calls a new model method that awaits `AwaitedEventWrites` for a Google target and calls today's synchronous method for everything else.
- **Screenshot mode and the fake.** Every model method starts with a `screenshot` branch today (`EventStoreModel.swift:145-156`, `:187-196`, `:259`, `:275-280`, `:291`, `:301`, `:316`). These stay first and unchanged: in screenshot mode the model never touches EventKit or the network. `--screenshot-google` (§9.1) adds an in-memory `FakeGoogleSource` with demo data; inside the existing screenshot branches the model merges its events and routes `g:` ids to it. Without that argument, screenshot mode is exactly 1.5's.

- **`EventKitSource`** wraps `EventKitService` without touching its bodies. They are the frozen 1.4.4 and 1.5 code.
- **`GoogleSource`** is new (§4.2-4.10).
- **Routing.** The model keeps `[EventSource]`, merges reads (same sort as `EventKitService.swift:168-172`: all-day first, then start, then title), and routes writes by id prefix.
- **Ids.**
  - **EventKit ids stay bare** (`calendarItemIdentifier@seconds`, `EventKitService.swift:499-505`), so iCloud-only users keep identical layout ids and the stored `hiddenCalendarIds` and `defaultCalendarId` (`Persistence/AppSettings.swift:28-29`, `:44-46`).
  - **Google ids** are `g:<calKey>:<seriesOrEventId>@<seconds>`, where `<seconds>` is `originalStartTime` for an occurrence and `start` for a single event. This mirrors EventKit's `occurrenceDate` rule. `idAfterMove` (`EventMoveRules.swift:189`) keeps its meaning: an occurrence keeps its id when moved, and a single event gets a new one.
  - **Google id characters.** The `a-v`/`0-9` rule is documented only for ids a client supplies "When creating new single or recurring events" ([events resource][g-events]; [insert][g-insert]). No page limits the characters of server-made ids, instance ids (`<id>_<timestamp>`) or the `_R<timestamp>` series ids seen after an all-following change ([forum][forum-following]). That they never contain `@` is likely but **UNCONFIRMED**. The parser therefore must not rely on it: the Google id part is **percent-encoded for `%` and `@`**, so the last `@` of a `g:` id is always the separator for the existing `lastIndex(of: "@")` parsing (`EventKitService.swift:437-442`; `EventDragController.swift:1943-1947`). Fixtures cover `_`, upper-case letters and a synthetic `@` in instance and series ids.
  - **All-day occurrences.** `<seconds>` for an all-day `originalStartTime` (a date) depends on the device time zone, so such ids change when the time zone changes. Ids live in memory only (`plan-additions.txt`, CALENDAR IDENTITY 3), so a selection or undo frame fails safely, as for EventKit's floating all-day events (inference). See §4.5.1.
  - `<calKey>` is the first 16 hex digits of SHA-256 of the Google calendar id. It is stable and never shows the id. For the primary calendar the id is the account's email ([concepts][g-concepts]), so it must never appear in ids that could be logged (SyncTimeLog rule, `SyncTimeLog.swift:8-9`).
- **Settings keys.** Google hide choices go in a **separate** UserDefaults key (`googleHiddenCalendarKeys`), not in `hiddenCalendarIds`. The EventKit semantics and their frozen tests stay untouched, and the 1.5.1 "hiddenStale" health count stays meaningful. The default calendar may hold `g:<calKey>`. An unknown id already falls back safely (`EventStoreModel.swift:238-245`; `EventKitService.swift:110-119`).
- **Readability gate.** Split it into `ekCanRead` and `googleConnected`. Today these places assume EventKit and would block a Google-only user who declined calendar access:
  - `EventStoreModel.swift:140`, `:186`;
  - `EventRefresh.swift:33`;
  - `CalendarRootScreen.swift:2459` (create pre-check) and `:1576-1589` (banner);
  - **first-run onboarding**, which appears only when the EventKit status is `.notDetermined` and asks only for EventKit (`CalendarRootScreen.swift:1650-1653`; the banner's 「許可」 at `:1582` reopens it);
  - the **Settings empty text**, chosen by the EventKit status (`SettingsScreen.swift:366-367`);
  - **`EventKitService.create`'s checks** (`EventKitService.swift:187-191`): the model must route a Google calendar before it reaches them.

  **Google-first path (lead's decision):** the onboarding screens stay as they are in 1.6, because changing them touches the onboarding photos and the J-1 baseline. A user who declines calendar access can still connect Google from Settings. Once Google is connected, the banner and the Settings empty text stop saying that nothing can be shown.

  `AccessStatus` (`EventStoreModel.swift:34-36`) keeps meaning "EventKit permission".

**Constraints the code imposes.**

- **Reads are synchronous and on the main actor** (`SpanSession.swift:363`; `EventStoreModel.reload()` at `:138`; `events(from:to:allDayOnly:)` at `:185`). So `GoogleSource` must answer from a **local cache**, fill it asynchronously, and then emit `changed`. The model treats that like the debounced `.EKEventStoreChanged` (`EventStoreModel.swift:96-101`): `reload()` → `revision` → `ScreenPaths.eventsChanged` → `SpanSession.reloadEvents()` (`SpanSession.swift:622-628`).
- **Finger writes are synchronous `throws`** (`EventDragModel`, `EventDragController.swift:53-63`, called at about `:896`, `:1127`, `:1196`, `:1309`, `:1311`). The sheet path is already `async throws` (`CalendarRootScreen.swift:2511`; `EventEditorSheet.swift:39`, `:419-431`). See §4.6 for how Google fits both.

**Files touched for the seam and the drag code** (from the code reading, *estimate*; **revised after review**: §4.6 and §4.7 need changes in the drag code that the first table left out):

| File | Change | Lines |
|---|---|---|
| new `Calendar/EventSource.swift` | Protocols plus `EventKitSource` | 220-300 |
| `Calendar/EventStoreModel.swift` (412 lines) | Route about 20 members (with `isRecurring`, `isEditable`, the default calendar); `calendars` → `[CalendarOption]`; merged change publisher; split the readable flag; the awaited sheet path; the fake Google source inside the screenshot branches | 250-350 |
| `Calendar/EventRefresh.swift` | Refresh each source | 10-15 |
| `Calendar/EventDraft.swift` | `CalendarOption.sourceKind`; new `EventWriteError` cases (offline, reverted, reconnect needed) | 30-50 |
| `Calendar/EventMoveRules.swift` | `Refusal` has no offline case today (`:61-63`): add `.offline`, and the Google read-only reasons (`locked`, `eventType` other than `default`) | 20-40 |
| `Views/EventDragController.swift` | `notice(for:)` (`:1928-1941`) for the new refusals; new `EventDragNotice` cases for the revert and offline toasts (`:122-178`); drop undo frames after a revert (`:1269-1321`); the Google delete scope | 80-150 |
| `Views/EventDragOverlay.swift` | The finger delete uses the shared `recurrenceScopeDialog(kind: .delete)` (`:110-112`), which always offers 以降すべて: show only この回だけ for Google | 15-30 |
| `Views/RecurrenceScopeDialog.swift` | A variant without 以降すべて (`:11-14` always offers it today) | 15-25 |
| `Views/EventEditorSheet.swift` | この回だけ only for Google recurring events (the save and delete dialogs at `:240-246`); read-only with 「Google カレンダーで開く」 for events with guests | 40-80 |
| `Views/CalendarRootScreen.swift` | Gates at `:2459`, `:1577`, `:1650-1653`; ☁ decoupling at `:3259-3272`; Google outcomes of ☁; the awaited sheet path | 40-80 |
| `Views/SettingsScreen.swift` | One row inside `calendarSection` that opens the new Google sub-screen (a new file); the empty text at `:366-367` | 20-40 |
| `Sync/ManualSync.swift` | ☁ toasts for Google outcomes (§4.4) | 20-40 |
| `Persistence/AppSettings.swift` | One or two keys | 10-20 |
| Tests | `FakeEventSource`, routing, refusals, revert, scope dialog, write queue | 800-1,200 |

These stay unchanged: `EventKitService.swift`, `SpanSession.swift`, `ScreenPaths.swift`, every existing UI test, and the frozen test files listed above. The seam itself needs no change to the frozen data files (`tools/compat10/DATA_1_1.sha256`); P-11 A and the `InkTrace` limit do (§4.9, §4.10).

### 4.2 Sign-in

**Choice: hand-written OAuth with `ASWebAuthenticationSession` + PKCE (S256, CryptoKit) + `URLSession`.** No new dependency.

Reasons:

1. **Google's requirements for a native iOS client:**
   - an **iOS-type client** (bundle ID, no client secret) ([Google][o-ios-client]; "you should not use a 'web' client type for your native Android or iOS app", [policies][o-policies]);
   - Authorization Code with **PKCE**, "Always use PKCE", S256 recommended ([native-app page][o-native]);
   - a secure browser, not an embedded web view: `WKWebView` gets `disallowed_useragent` ([native-app page][o-native]; [policies][o-policies]).

   `ASWebAuthenticationSession` meets these. Apple says it ensures only the calling app receives the callback ([Apple][a-aswas]).
2. **Keeping the SDK-free promise.**
   - GoogleSignIn-iOS pulls in AppAuth, AppCheckCore, GTMAppAuth, GTMSessionFetcher and GoogleUtilities. Four of the five (AppAuth, GTMAppAuth, GTMSessionFetcher, GoogleUtilities), and GoogleSignIn itself, are on Apple's list of SDKs that need a privacy manifest and signature; AppCheckCore is not ([Apple][a-sdk], checked 2026-12-09).
   - GoogleSignIn's own privacy manifest declares data types including Name, Email, Phone, Coarse Location, User ID and Device ID, some for analytics ([GoogleSignIn manifest][gsi-manifest]).
   - *(Corrected after review.)* The checkbox screen is **not** an argument against the SDK. Google shows it whenever an app requests more than one non-sign-in scope, or sign-in scopes together with non-sign-in scopes ([granular permissions][o-granular], table). Our two Calendar scopes cause it with or without the SDK. The only difference: with the SDK's `email` and `profile` (a code observation from the GoogleSignIn source, not an official statement), users would first see a separate sign-in consent page.
   - AppAuth declares nothing ([AppAuth manifest][appauth-manifest]), but it is still a third-party SDK, and the published privacy policy says "no SDKs from other companies" (`PRIVACY.md:17`; `review-note.txt:16`).
   - Hand-written code keeps that sentence true.
3. **Size.** The cost is a few hundred lines of security-relevant code. CI can test it with stubbed HTTP (§9), since CI can never sign in.

Flow details:

- **Endpoints.**
  - Authorize: `https://accounts.google.com/o/oauth2/v2/auth`
  - Token: `https://oauth2.googleapis.com/token`
  - Revoke: `https://oauth2.googleapis.com/revoke`

  ([native-app page][o-native])
- **Redirect.** `com.googleusercontent.apps.<id>:/oauth2redirect`, the reversed client ID, shown as "iOS URL scheme" in the console ([iOS SDK guide][o-ios-sdk]; [native-app page][o-native]). Loopback redirects are deprecated for iOS clients ([native-app page][o-native]; [Google blog 2022][o-blog-2022]). The native-app page also has a general sentence, "Custom URI schemes are no longer supported due to the risk of app impersonation", while Google's own iOS guide still uses the reversed-client-ID scheme. Our reading is that the sentence targets Android and Chrome. The same page's redirect section supports this: "Custom URI schemes are no longer supported on Android and Chrome apps", next to the iOS reversed-client-ID format (checked 2026-12-09). It is still not stated for iOS in so many words (risk R14).
- **The `ASWebAuthenticationSession` API.** The app targets iOS 17.0 (`project.yml:7-8`), and the newer `ASWebAuthenticationSession.Callback` API needs iOS 17.4 ([Apple][a-callback]). Use the `callbackURLScheme:` initializer, with the `Callback` form available from 17.4.
- **Callback handling.** Apple's article says the browser "detects the redirect, dismisses itself, and passes the complete URL to your app by calling the closure" given at initialisation, and mentions no scheme registration ([Apple][a-websvc]; read through Apple's JSON documentation endpoint, since the HTML page has no body without script). So registering the scheme in `CFBundleURLTypes` is not needed for the session itself. Google's iOS guide registers it for its SDK ([iOS SDK guide][o-ios-sdk]). **Default: do not register it**, so no other path can deliver a callback; add it only if the owner's first device test fails. The app has no URL scheme today (code reading).
- **`prefersEphemeralWebBrowserSession = false`** ([Apple][a-ephemeral]). The sheet can then use the Google session already in Safari, which is easier for non-technical users than typing a password and a 2-step code. Apple's article notes that an ephemeral session may force the user "to reenter credentials" ([Apple][a-websvc]). The "wants to use google.com to sign in" prompt is documented for **every** session start: "the operating system shows a modal view telling them which domain the app is authenticating with" ([Apple][a-aswas]). Whether the ephemeral flag changes it is **UNCONFIRMED** (device check), so the prompt is not a trade-off of this choice.
- **No `email`, `profile` or `openid`.** Only the two Calendar scopes of §6.1. The account identity is the primary calendar's id, read from `calendarList` (`primary: true`) ([calendarList][g-callist]). It is used only on the device, to detect an account switch and to show "connected as …" in Settings. It is never logged. This needs the calendar-list scope: `calendarList.list` and `calendarList.get` accept only `calendar`, `calendar.readonly`, `calendar.calendarlist` or `calendar.calendarlist.readonly`, and `calendars.get` does not accept `calendar.events` either ([calendarList.list][g-callist-list]; [calendars.get][g-cal-get]; checked 2026-12-09).
- **Incremental authorization in context.** The request is made only when the user taps "Connect", right after the in-app disclosure ([Workspace policy][o-workspace-policy]).
- **Partial grants.** Two non-sign-in scopes produce the checkbox screen ([granular][o-granular]).
  - **Revised after review: both scopes are required.** With `calendar.events` alone there is no documented way to read the account identity (so an account switch could not be detected), no colour palette (`colors.get` accepts `calendar.calendarlist.readonly` but not `calendar.events`, [colors.get][g-colors-get]), no list of shared calendars, and no `calendarList` access roles. If either box is unticked, explain in one screen why both are needed, keep nothing, and offer 「もう一度」 ("disable related functionality", [policies][o-policies]). The partial token is deleted on the device only and **not revoked**, because revocation would also disconnect the user's other devices (§4.8).
- **App Check stays off.** It is SDK-only and would lock the bundle ID ([App Check][o-appcheck]).

### 4.3 Token storage

- **Refresh token.** Keychain generic password, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly` (usable by background work and never migrated, [Apple][a-keychain-afu]), not synchronizable ([Apple][a-keychain-sync]).
  - "Refresh tokens are always returned for installed applications" ([native-app page][o-native]).
  - Google: "save refresh tokens in long-term storage" ([OAuth overview][o-overview]).
  - Policy: "always store encrypted tokens at rest… After the tokens are revoked, delete them permanently" ([policies][o-policies]).
  - Apple 5.1.1(v): "An app may not store credentials or tokens to social networks off of the device" ([guidelines][a-guidelines]). The sentence is about social networks; applying it to Google Calendar is our conservative reading.
- **Access token.** In memory only. Refreshed with `grant_type=refresh_token` and no secret ([native-app page][o-native]).
- **Account identity** (primary calendar id). Keychain, same class.
- **Reinstall.** Keychain items may outlive an app deletion (well-known iOS behaviour, **UNCONFIRMED** by a page here). On launch, if the UserDefaults flag `googleConnectedOnce` is missing but a Keychain item exists, delete the item (fresh install means not connected). **Delete it locally only; never call `revoke` here**, because revocation would also disconnect the user's other devices (§4.8).
- **Restore from a backup to a new device** (the reverse case). UserDefaults come back (`googleConnectedOnce`, `googleHiddenCalendarKeys`, a `g:` default calendar), but `ThisDeviceOnly` Keychain items do not: "after restoring from a backup of a different device, these items will not be present" ([Apple][a-keychain-afu]). The cache is excluded from backup. Treat **"flag set, no token" as "reconnect needed"**: show the iOS copies (§4.8), and Settings shows 「もう一度つなぐ」.
- **Deleting the app** leaves Tegaki in the Google account's list of apps with access. The support page and the privacy policy tell users to remove that access in their Google account after deleting the app (or to press 「Google との接続を解除」 first).
- **Limits.**
  - Google invalidates the oldest token beyond 100 refresh tokens per account per client ([OAuth overview][o-overview]). This is harmless: one per device.
  - A token unused for six months stops working ([OAuth overview][o-overview]).
  - In **Testing** status, tokens expire after 7 days ([Audience help][o-audience]).
  - The user "granted time-based access to your app and the access expired" ([OAuth overview][o-overview]).
  - The user revoked access, or a Workspace admin set Calendar to Restricted (`admin_policy_enforced`) ([OAuth overview][o-overview]). The password-change case applies only to Gmail scopes.

  All of these end in "reconnect needed" (§4.8), and each has a fixture (`invalid_grant` after a 7-day expiry, after a time-based expiry, after revocation; `admin_policy_enforced`).
- **Real-time revocation notices** need RISC, which needs a server ([policies][o-policies]). Without one, Tegaki learns of a revocation only from `invalid_grant` or 401.
- **Entitlements.** Keychain use needs no new entitlement for the app's own access group (inference). No keychain-access-groups and no associated domains are needed (`Support/TegakiCalendar.entitlements:5-16` stays as is).

### 4.4 Sync engine

**Cache.** Under `Application Support/TegakiCalendar/google/`, outside the ink folder:

- `calendars.json`: the calendar list with `calKey`, colours, `accessRole`, `selected`, the per-calendar `syncToken` and the account id hash.
- `events-<calKey>.json.lzfse`: **month chunks** for day, week and month pages, and **year chunks** (all-day instances only) for year pages and year windows. Each chunk holds the instances whose times fall in it: the raw event JSON (all-day `date` strings kept as strings, §4.5.1), the `etag`, and the time the chunk was fetched.

Files are marked `isExcludedFromBackup`, because they can be fetched again and should not go into the iCloud backup. They are deleted on disconnect and on an account switch. Nothing goes to CloudKit: the zone `tegaki` holds ink only (`Sync/CloudKitDatabase.swift:11-18`; `Sync/InkPageRecord.swift:7-36`).

Caveat: Google's APIs Terms forbid "permanent copies" and caching longer than the cache headers allow unless the content owner permits ([Google APIs Terms §5e][o-tos]). Whether an on-device working cache of the user's own events fits is **not addressed officially** (R10). We keep the cache minimal: month chunks in today −13 months to +25 months, plus whatever was shown in the last 7 days; year chunks only for the years shown in the last 7 days. We purge the rest and delete everything on disconnect.

**Two request kinds, per shown calendar.**

1. **Change detector.** `events.list?syncToken=…&singleEvents=false&showDeleted=true&maxResults=2500`.
   - The first full sync pages with `pageToken` until the last page carries `nextSyncToken`, and stores only that token ([sync guide][g-sync]).
   - Eight parameters are not allowed with `syncToken`: `iCalUID`, `orderBy`, `privateExtendedProperty`, `q`, `sharedExtendedProperty`, `timeMin`, `timeMax` and `updatedMin`. The other parameters should match the first sync, and `showDeleted` may not be false ([events.list][g-list]; the [sync guide][g-sync] says only that the set "is restricted").
   - **410 Gone** (`fullSyncRequired` or `updatedMinTooLongAgo`): wipe that calendar's chunks and token, then sync fully ([sync guide][g-sync]; [errors][g-errors]).
   - Whether a `timeMin` on the full sync keeps restricting later incremental results is **UNCONFIRMED** ([sync guide][g-sync] sample). This design does not depend on it, because old chunks are re-fetched when shown (rule 3 below).
2. **Window fetch.** `events.list?singleEvents=true&timeMin=…&timeMax=…` for one month chunk (or one year chunk for year pages), with no token, `maxResults=2500` and `pageToken` paging. `timeMin`/`timeMax` are padded by one day on each side and the result is filtered locally (§4.5.1). The `fields` parameter asks only for the fields the app uses ([performance guide][g-perf]). Series are expanded server-side into instances that carry `recurringEventId` and `originalStartTime` ([recurring guide][g-recur]; [events.list][g-list]). We never expand an RRULE ourselves. This also avoids the **UNCONFIRMED** behaviour of an endless series under `singleEvents=true` with a `syncToken` and no `timeMax`. The Web version uses the same windowed call (`tegaki-calendar/js/google/calendar.js:87-96`).

**How detector results update the cache.**

- **Single event changed:** upsert it, or remove it if `status: "cancelled"` ([events resource][g-events]), directly in its chunks. Remove it first from the chunks that held its old copy (found by id).
- **A series parent or exception changed:** mark that calendar's cached chunks stale. Re-fetch the visible ones at once and the others when shown.
- **A cancelled exception** (`recurringEventId` present): remove that instance ([events resource][g-events]).

**When a page asks for a range** (synchronous `events(from:to:)`):

1. Answer from the cache at once.
2. For chunks not yet cached, queue window fetches. Joined windows can ask for up to 4 years in pieces (`SpanSession.swift:236-238`, `:598-607`); the year page asks for all-day events only (`EventStoreModel.swift:171-172`).
   - **Year windows** read 5-7 years of all-day events (`EventStoreModel.swift:175-199`; `ScreenPaths.yearEventSource`). `events.list` cannot ask for all-day events only, so month chunks would mean 60-84 fetches per calendar. Year windows therefore use **year chunks**: one paged request per calendar per year, timed events dropped after the fetch.
   - **Fetch budget:** at most 60 window fetches per minute per device, queued beyond that, far below Google's 600 requests per minute per user ([quotas guide][g-quota]).
3. Re-fetch shown month chunks older than 10 minutes and shown year chunks older than 60 minutes. This guards against detector gaps.
4. When fetches complete, emit `changed`.

**Cadence.**

| Trigger | Google | EventKit (from 1.5.1) |
|---|---|---|
| Connect | Calendar list → full sync per shown calendar → fetch the visible chunks ± 2 months | — |
| Launch, return to the foreground (`.active`, `CalendarRootScreen.swift:1820-1825`) | Detector for every shown calendar at once, in parallel; calendar list if older than 10 min | `refreshSourcesIfNecessary` at +0, +5 and +15 s |
| While active | **Every 60 s ±25 %** while the app is in use; **180 s ±25 %** after 5 minutes without a touch (for example an iPad left open on a stand); back to 60 s at the next touch. Only calendars the user shows are polled. Stops while the scene is not `.active`. Google asks for the ±25 % variation, and also says "Avoid repeatedly polling every calendar of interest", using one poll per user per minute as its example of what eats quota; it recommends push, which needs a server ([quotas guide][g-quota]). | About every 60 s |
| After own write | The write response already carries the new resource and `etag`. Apply it to the cache, then run one detector 2 s later. | `refreshSourcesIfNecessary` |
| ☁ tap, 「今すぐ同期」 | Detector **always**, whatever the ink state (`plan-additions.txt` item 1; today's skip at `CalendarRootScreen.swift:3259-3272` and `SettingsScreen.swift:232-237`) | Same |
| Background | **None in 1.6.** A `BGAppRefreshTask` would need the `fetch` mode and `BGTaskSchedulerPermittedIdentifiers` ([Apple][a-bgrefresh], [Apple][a-bgids]). The app declares only `remote-notification` (`project.yml:95-97`), and the gain is small because opening the app fetches at once. Reconsider later. | — |

- **One read request in flight per calendar.** The next is coalesced, so polls cannot stack (`plan-additions.txt` item 6). Writes have their own per-event queue (§4.6).
- **What ☁ shows** (revised after review). Today ☁ and its toast are decided by ink sync alone: `ManualSync.toast(after:)` says 「同期済み」 from the ink outcome (`Sync/ManualSync.swift:115-125`), and `.localOnly`/`.accountMismatch` open Settings with no toast (`:39-41`). With Google connected:
  - the ☁ icon stays ink-only (no new icon states, so the existing photos and baselines stay);
  - after a tap, the toast is the ink toast unless the Google round failed: "reconnect needed" gives 「Google につなぎ直してください」 (red); offline gives the existing offline text; a Google rate limit gives 「Google が混んでいます。少し待ってください」;
  - for `.localOnly` and `.accountMismatch` the Google detector still runs and Settings opens as today;
  - one unit test per combination (ink outcome × Google outcome).
- **Quota** ([quota guide][g-quota]; [tiers][g-tiers]):
  - 10,000 requests/min per project and 600/min per user per project, on a sliding window.
  - The Standard Tier needs no billing and "never produces charges"; exceeding the limits means throttling.
  - Enforcement on all projects starts **2027-04-01**.
  - With 3 calendars at 60 s, one app in use makes about 3 requests/min. The project ceiling is reached at about **3,300 apps in use in the same minute** (*estimate*). Empty incremental responses still count. Google's own example (5,000 users polling once a minute need a per-minute quota of at least 5,000) is exactly this pattern ([quotas guide][g-quota]); this is why R9 and R19 matter.
  - On 429 or 403 `rateLimitExceeded`, apply exponential backoff with jitter and lengthen the poll interval for 30 minutes ([errors][g-errors]).
  - Google warns that writing to one calendar "in quick succession" may hit operational limits ([quota guide][g-quota]). Tegaki writes once, on finger release, never during a drag.
  - Polling the calendar list (`calendarList.list`, same `syncToken` and 410 rules, [calendarList.list][g-callist-list]) at most every 10 minutes keeps the cost small.

### 4.5 Mapping Google events to the app model

The app model is `LayoutEvent`: id, title, allDay, start, end, colorHex, calendarId (`LayoutEvent.swift:12-29`). Facts come from `EventFacts` (`EventMoveRules.swift:8-30`).

| Google | App | Notes |
|---|---|---|
| `start.date`/`end.date` (all-day; **exclusive** end: a one-day event on D ends on D+1) ([events resource][g-events]; [concepts][g-concepts]) | `allDay = true`, end = exclusive next midnight in the device calendar | The app already normalises EventKit all-day ends to the exclusive next midnight (`EventKitService.swift:513-521`, `:537-548`), so Google maps directly. Writes must send an exclusive `end.date`. "the timezone field has no significance for all-day events" ([concepts][g-concepts]). Kept as date strings in the cache and converted on read (§4.5.1). |
| `start.dateTime`/`end.dateTime` (RFC 3339 with an offset, or with `timeZone`) | Absolute `Date`, shown in the device's time zone (as today) | On writes, keep the event's own `timeZone` field. For new events, send `TimeZone.current.identifier` (IANA). `timeZone` is required for recurring events ([events resource][g-events]). |
| Instances (`recurringEventId`, `originalStartTime`, own `id`) | One `LayoutEvent` each. Id built from `recurringEventId` + `originalStartTime` (§4.1). | `originalStartTime` identifies the instance even after it is moved, and both fields are immutable ([events resource][g-events]; [recurring guide][g-recur]). |
| `status: "cancelled"` | Removed | Both meanings handled (§4.4) |
| `attendees[self].responseStatus == "declined"` | Dropped | Same as EventKit today (`EventKitService.swift:510`, `:550-556`) |
| `colorId` → `colors.get` `event` palette; otherwise `calendarList.backgroundColor` ([colors][g-colors]; [calendarList][g-callist]) | `colorHex` `#rrggbb` | `eventLabelId` (new in 2026, up to 200 labels per calendar) supersedes `colorId` when `eventLabelVersion=1` ([events resource][g-events]; [calendars][g-calendars]). If a label colour cannot be read, fall back to the calendar colour. `colors.get` accepts the chosen `calendar.calendarlist.readonly` scope but not `calendar.events` alone, and its authorization is optional ([colors.get][g-colors-get], checked 2026-12-09). Since both scopes are required (§4.2), the palette is always readable. |
| `summary` (missing on private or free/busy entries) | title, or a localised 「予定あり」 | Calendars with `accessRole: freeBusyReader` are hidden by default |
| `eventType` (`default`, `birthday`, `focusTime`, `outOfOffice`, `workingLocation`, `fromGmail`) ([event types][g-types]) | `birthday` and `workingLocation`: hidden by default. Others shown. All except `default` are read-only. | `events.list` returns every type when `eventTypes` is unset ([events.list][g-list]). EventKit birthdays are hidden today by default (`EventKitService.swift:72-95`). |
| Holiday calendars (ids ending `#holiday@group.v.calendar.google.com`: a community observation, undocumented) | Hidden by default | Tegaki draws holidays from its own bundled data (`Persistence/HolidayChoice.swift`). The default-hide rule for Google runs **when each Google calendar is first seen**, unlike EventKit's once-per-install rule (`EventStoreModel.swift:160-169`). |
| `calendarList.selected` ([calendarList][g-callist]) | Initial shown or hidden state | Label `summaryOverride ?? summary`. Primary first. Writable when `accessRole` is `writer` or `owner`. `writerWithoutPrivateAccess` (2026-07-07, [release notes][g-relnotes]) counts as writable for non-private events (inference). |
| `organizer.self`, `attendees`, `locked`, `guestsCanModify` ([events resource][g-events]) | `EventFacts.organizerIsSomeoneElse`, `hasAttendees`, `writable` | These feed the existing refusals (`EventMoveRules.swift:73-85`). |
| `reminders` (`useDefault` + up to 5 overrides) ([events resource][g-events]) | Not shown | Copied on duplicate. Left unchanged by moves. |
| `conferenceData` (Meet links), `attachments` ([update][g-update]) | Not shown | Must survive a `PUT` (§4.6): sent with `conferenceDataVersion=1` and `supportsAttachments=true`. |

#### 4.5.1 Time zones and travel (added after review)

Today the app never reacts to a time-zone change: `DayKey.deviceCalendar` reads `TimeZone.current` on each call (`TegakiKit/Sources/DayKit/DayKey.swift:97-104`), and a search of `Sources` and `TegakiKit/Sources` finds no observer of a time-zone change. For Google this matters more, because the cache outlives a time-zone change.

- **All-day events** stay as their `date` strings in the cache and become device-calendar dates only when read, so a time-zone change shows them on the right days without a re-fetch.
- **Observe the change.** On Foundation's `NSSystemTimeZoneDidChange` ([Apple][a-tz-change]) reload every source. This also fixes the same gap for EventKit, but only as a reload; nothing else changes for iCloud-only users.
- **Range edges.** How Google compares all-day events with `timeMin`/`timeMax` is not documented (**UNCONFIRMED**), so chunk requests are padded by one day on each side and filtered locally.
- **All-day ↔ timed in the sheet.** "The start and end of the event must both be timed or both be all-day" ([concepts][g-concepts]). Switching must replace `date` with `dateTime` (or the reverse) in both `start` and `end` and clear the other field (and the `timeZone` for all-day), or the `PUT` fails.
- **Timed events** keep their own `timeZone` on writes; new events get `TimeZone.current.identifier` (as in the table above).
- **Ids** of all-day occurrences change with the device time zone (§4.1); this is harmless because ids are never stored.
- **Check rows** G-23 to G-25 (§9.3): change the device time zone with events open; all-day events on the first and last day of a month; switch an event between all-day and timed in the sheet.

### 4.6 Writes: every 1.5 finger operation and the edit sheet

**General rules**

- **Moves, resizes and edits:** take the cached raw JSON, change only the needed fields, and send **`PUT` (events.update) with `If-Match: <etag>`**.
  - `update` replaces the entire resource ([update][g-update]).
  - `patch` costs three quota units and Google says to "prefer using a get followed by an update" ([patch][g-patch]).
  - Whether `If-Match` is honoured on `patch` is **UNCONFIRMED**, so we do not use `patch`.
  - **Keep what the app does not show** (added after review). Because `update` "always updates the entire event resource", every `PUT` is sent with **`conferenceDataVersion=1`** (version 0 "ignores conference data in the event's body") and **`supportsAttachments=true`** (default false) ([update][g-update]). Whether version 0 would drop an existing Meet link is not stated, so we do not rely on it. Owner check G-26 moves an event with a Meet link and an attachment.
- **Creates:** `POST` (events.insert) with a **client-generated id** (`a-v` and `0-9`, 5-1024 characters). A client id "prevents duplicate event creation if the operation fails" ([create events][g-create]), and a 409 `duplicate` means "already created" ([errors][g-errors]). **Caveat:** the reference also says "we cannot guarantee that ID collisions will be detected at event creation time" ([insert][g-insert]). So after a network failure on insert, the source first does a `GET` of the chosen id; it retries the `POST` only on 404. Any case where two requests for the same id both returned 2xx is logged (`g write create dup2xx`). The Web version already uses client ids (`tegaki-calendar/js/google/calendar.js:33-46`, `:116-123`).
- **`sendUpdates`:** sent explicitly as **`externalOnly`** (the documented default for `update`), never `none`. Google warns `none` "can have significant adverse effects, including events not syncing to external calendars or events being lost" ([insert][g-insert]). In 1.6 Tegaki never writes events that have guests (refusals below), so no one is emailed in practice. A unit test asserts the parameter on every write. The Web version uses `none` (`calendar.js:123`) and should be revisited separately.
- **Write order: one serial queue per event** (added after review). Without it, move then a quick undo (`PUT`, `PUT`) or duplicate then undo (`POST`, `DELETE`) can race.
  - Each Google event (by its Google id) has one in-memory serial queue. A write starts only after the previous write on that event has answered, and it uses the `etag` that answer returned (`If-Match`).
  - An undo queued behind a write that later **fails and reverts** is dropped: the cache is already back, and the undo frame is removed with a revert toast. So a revert can never arrive after its undo has run.
  - Duplicate then undo: the `DELETE` waits for the `POST`. If the `POST` failed, the `DELETE` is dropped; if its outcome is unknown, the `GET` rule above decides.
  - When the app goes to the background with a write in flight, it asks iOS for a short background task to finish it. A write lost to an app kill is simply not done; the next detector round shows Google's state.
  - Unit tests cover every ordering: move/undo, resize/undo, duplicate/undo, revert-before-undo, two quick moves, and a 412 in the middle.
- **Labels:** whether a `PUT` with the default `eventLabelVersion=0` keeps an existing `eventLabelId` is **UNCONFIRMED**. "Not setting this field at all will remove the existing label" is stated for version 1 ([events resource][g-events]). The PUT round-trips the field as received. Owner check row G-12 tests it.

**Per operation** (EventKit paths from the code reading; Google behaviour proposed)

| Operation (entry) | Today (EventKit) | Google |
|---|---|---|
| **Finger move**: lift and release (`EventDragController.swift:704-713`, `:862-878`, `write` `:884-923`) | `model.move` → `EventKitService.move` re-reads, checks with `EventMoveRules.checkMove`, sets the times, `save(.thisEvent)`, `rollback()` on failure (`EventKitService.swift:323-346`) | Check `mayWrite` against cached facts (`EventMoveRules.swift:108`). **Update the cache optimistically and return the new id synchronously.** Queue one `PUT` with `If-Match`. For an occurrence, PUT the **instance**: editing an instance creates an exception, which is the documented way ([recurring guide][g-recur]). |
| **Handle** (length) (`:853-856`, `:870-871`) | Same `move` | Same as the finger move |
| **VoiceOver moves** (`:1497`, `:1506-1535`) | Same `move` | Same |
| **Long press on empty space** (`:724-735`, `:1419-1471`) | Opens the create sheet only | Same. The sheet's calendar list includes Google calendars where `accessRole` is writer or owner. |
| **Duplicate** (`:1096-1103`, `:1119-1149`) | `copyFields`: title, location, notes, url, all-day, time zone, dates, calendar, alarms; no attendees, organizer or recurrence (`EventKitService.swift:383-394`) | Optimistic `POST` with a client id, copying `summary`, `location`, `description`, `start`, `end`, `timeZone`, `reminders`, `colorId`. No attendees, organizer or recurrence (same rule). A copy of an occurrence is a single event. |
| **Finger delete** with confirmation and scope (`:1105-1112`, `:1151-1170`, `:1188-1206`) | `remove(span:)`, `.thisEvent` or `.futureEvents` | Single event: `DELETE` with `If-Match` ([delete][g-delete]; [version resources][g-version]). Occurrence, この回だけ: `PUT` the instance with `status: "cancelled"` ([recurring guide][g-recur]). **以降すべて is not offered for Google in 1.6**: the dialog shows only この回だけ / キャンセル, like the finger move dialog (`EventDragOverlay.swift:101-106`). Today the finger delete uses the shared `recurrenceScopeDialog(kind: .delete)` (`EventDragOverlay.swift:110-112`), which always offers 以降すべて (`RecurrenceScopeDialog.swift:11-14`), so it needs a variant without it (§4.1 table). A 404 or 410 on delete counts as success. |
| **Undo** (↶ or the toast, within 10 min) (`:1269-1321`; `mayRestore` `EventMoveRules.swift:120`) | `move` back, or delete the copy | The same through the source. A restore is another `PUT` or `DELETE`, queued behind the forward write on the same event and sent with the `etag` that write returned. A frame is dropped if its write was reverted (`EventDragController.swift:1269-1321` needs this). |
| **Sheet create** (`CalendarRootScreen.swift:2455-2479`, `:2511-2532`) | `store.save(.thisEvent)` | `await` the `POST` before the sheet closes (no optimism). A failure stays in the sheet footer in red (`EventEditorSheet.swift:21-25`, `:419-431`). The chosen calendar becomes the default (`:2524`), stored as `g:<calKey>`. |
| **Sheet edit** (`:2481-2506`, `:2533-2536`) | `save(span:)`. Recurring asks この回だけ / 以降すべて (`EventEditorSheet.swift:240-246`, `:395-404`; `RecurrenceScopeDialog.swift:10-14`) | `await` the `PUT` with `If-Match` (through the awaited path, §4.1). Recurring: **この回だけ only in 1.6**, with a localised line: "To change all occurrences, use Google Calendar". **Changing the calendar: not offered, as today for every source** (corrected after review). The picker exists only in create mode (`EventEditorSheet.swift:328`, `if mode == .create, calendars.count > 1`), `openEdit` passes only the event's own calendar (`CalendarRootScreen.swift:2489-2503`), and `EventKitService.update` says "The calendar is never changed" (`:204-205`). `events.move` is not used. |
| **Sheet delete** (`EventEditorSheet.swift:407-417`; `CalendarRootScreen.swift:2541-2549`) | `remove(span:)` | `await` the `DELETE` (or the cancelled instance), この回だけ only for recurring |

**Read-only cases (refusals)**

- Keep 1.5's refusals and their order (`EventMoveRules.swift:73-85`).
  - Read-only calendar: `accessRole` is not writer or owner.
  - Invited: `organizer.self != true`.
  - Has attendees: `attendees` is not empty.
- Add three read-only cases: `locked == true`, `eventType != "default"`, and birthdays ([event types][g-types]).
- **Non-organizer behaviour.** What the API does when a guest changes the times (error, or a change to their own copy only) is **UNCONFIRMED** ([events resource][g-events]; [Google Help][g-help-guests] says guests with "Modify event" "can … adjust the time"). Keeping the refusal avoids the question.
- **Events with attendees in the sheet.** These are **read-only for Google in 1.6**, with an 「Google カレンダーで開く」 button (`htmlLink`). This is a deliberate change from today: an organizer can edit such events through EventKit. Revisit in 1.7 with an explicit "send update emails?" choice.

**以降すべて (series split) in 1.7.** Google documents no single call for it. The recurring guide only warns against editing instances one by one ([recurring guide][g-recur]). The likely mechanism is to set `UNTIL` on the old series and insert a new series. A 2013 Google blog says API clients "will still see a separate recurring event after each 'all-following' change" ([Google blog][g-blog-following]). Whether the new series keeps the `iCalUID` is UNCONFIRMED, and a forum post describes the `_R<timestamp>` id ([forum][forum-following]). Build it with the 1.7 RRULE code and test it on the owner's account.

**Synchronous versus asynchronous finger writes** (open question in the code reading)

- **Recommended: keep `EventDragModel` synchronous.** The Google source applies optimistically and writes in the background. The 1.5 controller, its fake (`EventDragControllerTests.swift:17-60`) and its UI tests stay untouched.
- **The cost** is a new "reverted" path: when a background write fails, the source reverts the cache and publishes a `WriteReverted(reason)`. The screen shows it as a 6 s error toast, through the same toast machinery. That needs new `EventDragNotice` cases (`EventDragController.swift:122-178`), new mappings in `notice(for:)` (`:1928-1941`), and dropping the event's undo frames (`:1269-1321`); these files are not unchanged (§4.1 table).
- **Handwriting with P-11 A** (added after review). From 1.5.1, ink inside an event box moves with an in-app drag through `InkLedger.moveStrokes` (`Ink/InkLedger.swift:692`; plan at `docs/M7_PLAN.md:774-777`), and that change syncs to the other devices through CloudKit at once. A Google move can be reverted seconds later. **Rule:** when a Google write is reverted, the ink batch of that drag is undone through the same path as ↶ (which already undoes ink with the event under P-11 A), so the ink goes back on every device. Check row G-28.
  - A 412 conflict uses the existing `changedElsewhere` text (`EventMoveRules.swift:53`; `EventDraft.swift:61-82`).
  - Other failures get one new string: 「Google に保存できなかったため、元に戻しました」.
- **The alternative** (make the protocol `async`) would touch about 5 call sites and the floating-box state, and would make the dropped box wait for the network. That changes 1.5's feel.

### 4.7 Conflicts and offline

- **Conflict (412 `conditionNotMet`)** ([version resources][g-version]; [errors][g-errors]):
  1. `GET` the event.
  2. If start, end, title, all-day or calendar differ from the expected `EventFacts`, revert and show `changedElsewhere`.
  3. If only other fields changed (reminders, description), re-apply our time change once on the fresh JSON and `PUT` again with the new `etag`.

  This mirrors `mayWrite` and `mayRestore` (`EventMoveRules.swift:108-133`).
- **Offline: no queue in 1.6.**
  - **Before a Google event is lifted**, the source checks the existing `NetworkWatch` (`Sync/NetworkWatch.swift:78`). If offline, it refuses with the refusal haptic and a toast: 「オフラインのため、Google の予定は動かせません」 (new string). It does the same for duplicate and delete. This needs a new `EventMoveRules.Refusal.offline` case (today `:61-63` has none) and its own notice, because `notice(for:)` (`EventDragController.swift:1928-1941`) would otherwise show the wrong text.
  - **The sheet** shows the error in its footer and stays open.
  - **Reasons for no queue:**
    - A persistent queue must survive an app kill.
    - It must order its writes and merge with undo.
    - It must resolve conflicts long after the fact.
    - It must explain later failures.

    That is a lot of risk for a rare case. Reads still work offline from the cache.
  - A short in-memory retry (3 tries, backoff) covers network blips during a write.

### 4.8 Errors, sign-out and account handling

| Case | Action |
|---|---|
| 401 | Refresh the access token once and retry. If the refresh returns `invalid_grant`, go to "reconnect needed". ([errors][g-errors]; [OAuth overview][o-overview]) |
| 403 `rateLimitExceeded` / `userRateLimitExceeded`, 429, 500 | Back off: `min(2^n s + random ≤ 1000 ms, 32-64 s)`, with a retry cap ([errors][g-errors]; [quota][g-quota]) |
| 403, other reasons (for example a Workspace admin blocking the app, [sensitive-scope page][o-sensitive-dev]) | No retry. Settings shows the reason. |
| 404 on write | `eventNotFound` (existing text) |
| 410 on sync | Full resync of that calendar (§4.4) |
| **Reconnect needed** (revoked, unused for 6 months, Testing 7-day expiry, time-based access expired, admin restriction, or "flag set, no token" after a restore, §4.3) | Switch to the iOS copy as described in **Freshness** below. Settings shows 「もう一度つなぐ」. |
| **Disconnect** (Settings) | POST `revoke`, then delete the Keychain items, the cache files, the Google hide choices and any `g:` default calendar, and show the iOS copies again. **Revocation is per project and covers every device** (added after review): it invalidates "any issued access or refresh tokens for all clients registered under that project" ([native-app page][o-native], checked 2026-12-09). So disconnecting on the iPad also disconnects the iPhone that uses the same Google account. The confirmation says so: 「この Google アカウントにつないでいるすべての端末で、接続が解除されます」. The other device then shows 「もう一度つなぐ」 (check G-20). Revocation "might take some time" to take full effect (same page). It is also one reason for a separate project from the Web version (decision 2). **Why an in-app disconnect:** Google calls it "highly recommended" ([disconnect][o-disconnect]), and the policies require deleting tokens after revocation ([policies][o-policies]). Apple 5.1.1(v) asks for "a mechanism to revoke social network credentials and disable data access between the app and social network from within the app" ([guidelines][a-guidelines]); applying a sentence about social networks to Google Calendar is our conservative reading, as in §4.3. |
| **Account switch** (the new primary id differs from the stored one) | Wipe the whole cache before reading. Never mix two accounts' data, as for ink (`docs/DESIGN.md:745`). The identity needs the calendar-list scope, which is therefore required (§4.2). |
| In-app account deletion | Not needed: linking Google creates no account ([Apple][a-deletion]; [guidelines 5.1.1(v)][a-guidelines]) |

**Freshness: which copy is shown** (added after review; replaces the earlier "fail open" wording, which contradicted §5 item 7). For every matched pair (an API calendar and its iOS copy, §5) exactly one copy is shown, and a switch flips the whole pair in one reload.

| Connection state | Defined by | Shown |
|---|---|---|
| **Connecting** | First full sync of the shown calendars not yet complete | The iOS copy (nothing hidden). The Google copy appears, and the iOS copy hides, in one step when the first sync completes. |
| **Live** | Token valid; the last detector round succeeded, **or failed only for network reasons** (offline, timeout, 5xx, 429) | The Google cache; the iOS copy hidden. Offline and transient errors do not switch anything. After 10 minutes without a successful round, a small header note shows when Google was last reached. Writes are refused while offline (§4.7). |
| **Reconnect needed** | `invalid_grant` on refresh, 401 after a successful refresh, `admin_policy_enforced`, or "flag set, no token" (§4.3). Confirmed by a second refresh attempt at least 30 s later (hysteresis), except "no token", which is certain at once. | The iOS copy, if it exists; otherwise the cached Google events, read-only, with the header note. |
| Back to **Live** | Only after a reconnect and one complete detector round | The Google cache again, in one step |

Ids, colours and undo frames therefore change only at these rare switches, never during a short offline spell. Unit tests cover each transition and assert that no reload ever shows both copies of a pair.

### 4.9 Logs (SyncTimeLog and InkTrace style)

- **Rules.** Counts and relative seconds only. No ids, titles, emails or dates (`SyncTimeLog.swift:8-9`). Calendars appear as indexes (`cal#2`), never as keys.
- **Buffers.** Raise the limit from 100 lines (`SyncTimeLog.swift:22`), or give events and Google their own ring buffer of 200.
- **`InkTrace` is frozen** (corrected after review). `Ink/InkTrace.swift` is one of the 20 files pinned in `tools/compat10/DATA_1_1.sha256`, checked by the CI step "Data code frozen" (`build.yml:575-578`). Adding marks needs no edit to that file, so the Google version **leaves `InkTrace.limit` (64, `:15`) as it is**. If 1.5.1 still raises it (`plan-additions.txt` item 10), that needs a governed `DATA_1_1` re-base as an explicit contract step (as in `docs/R1_5_CONTRACT.md` §4.5). `InkLedger.swift` (needed by P-11 A) and `SyncEngine.swift` are frozen too.

| Line | When |
|---|---|
| `g auth connect ok\|cancel\|denied scopes=events,list\|events` | Connect |
| `g auth refresh ok ms=T` / `g auth invalid_grant` / `g auth revoke ok\|fail` | Token events |
| `g poll <launch\|active\|poll\|write\|tap\|now> cals=N changed=K full=F ms=T` | Every detector round |
| `g chunk fetch n=K ms=T` / `g 410 cal#i` | Window fetches; full resync |
| `g write <create\|move\|resize\|duplicate\|delete\|undo> ok\|412\|409\|403\|offline\|dup2xx ms=T q=D` | Every Google write, with the depth of its event's queue. Pairs with 1.5.1's `event write … kind=` line. |
| `g state connecting\|live\|reconnect reason=…` | Every freshness switch (§4.8) |
| `g revert reason=412\|net\|403` | Reverted optimistic write |
| `g backoff s=S reason=429\|403rate` | Quota |
| `g dedupe ekCals=N matched=M byTitle=T uncertain=U perEvent=K shown=google\|ios ms=T` and `g uid match k/n` | Dedupe runs (§5). This settles whether the UID equals `iCalUID` without logging any id. |
| InkTrace marks: `GW` (Google write sent), `GR` (reverted) | Next to the existing EP and EM marks (`EventDragController.swift:662-731`) |

A privacy unit test feeds fake data whose calendar id and title contain `@` and asserts that no line contains `@`, a title or an id (`plan-additions.txt` item 5).

### 4.10 Handwriting keys

**Handwriting never depends on event identifiers.**

- **Pages** are keyed by date: `d-`, `w-`, `m1-`, `y-` (`TegakiKit/Sources/Layout/PageNavigation.swift:11-25`).
- **Cells** are a date, `grid`, `memo`, `extra` or `MM-DD` (`TegakiKit/Sources/Layout/PaperSpec.swift:125-197`).
- **Strokes** have random UUID ids and positions relative to the cell (`TegakiKit/Sources/InkModel/InkStroke.swift:9-11`, `:96-126`).
- **CloudKit records** carry schema, updatedAt, strokeCount, doc and app (`Sync/InkPageRecord.swift:7-36`).
- A search of `Ink/`, `Persistence/`, `Sync/` and `InkModel/` for event or calendar identifiers found only in-memory gesture values (`Ink/EventPress.swift:308`).

What this means:

1. Switching a calendar from the EventKit copy to the direct Google source **cannot orphan, move or lose any ink**. No data migration is needed, and the switch itself needs no hash re-base of the frozen ink files (`tools/compat10/DATA_1_1.sha256`). P-11 A (`InkLedger.swift`) and any `InkTrace` change do need one (§4.9).
2. Ink written over an event stays where it was written when the event is moved in Google, exactly as today (`docs/SUPPORT.md:332`, the finger-move row 「指で予定を動かす」). The planned 1.5.1 feature P-11 A (ink in an event box moves with an **in-app** drag, `docs/M7_PLAN.md:774-777`) moves strokes by position through `InkLedger.moveStrokes` (`Ink/InkLedger.swift:692`, doc comment from about `:682`). It works for Google events too, with one added rule: a reverted Google write also undoes that drag's ink batch (§4.6, check G-28).
   - **Two devices with different Google accounts** (allowed, §3.1): an ink move made by dragging an event on device A also moves that ink on device B, where that event may not be shown. This is the same paper-position rule as today, but it can surprise; the support FAQ explains it (R24).
3. **Double display is the real ink risk.** Doubled all-day events make month rows taller, and strokes that cross cell borders then shift visibly (`docs/SUPPORT.md:334`). This is why §5 matters.

---

## 5. Avoiding double events with the iOS Google account

**The problem.** The owner has the same Google account in iOS Calendar, so EventKit already returns those events. A direct connection would show each one twice. Tegaki today cannot tell them apart: it reads only `source?.title` (`EventKitService.swift:62-63`) and never `sourceType` or `calendarItemExternalIdentifier`.

**What EventKit offers and what it does not**

- **No link between calendars.** `EKCalendar` exposes no URL or server id ([EKCalendar][a-ekcalendar]). Google's CalDAV URL contains the calendar id ([CalDAV guide][g-caldav]), but reading it through private API would break guideline 2.5.1, public APIs only ([guidelines][a-guidelines]).
- **Local identifiers are lost on a full sync** ([calendarIdentifier][a-calid]; [calendarItemIdentifier][a-itemid]).
- **`sourceType` cannot separate Google from iCloud.** `.calDAV` covers both CalDAV and iCloud ([EKSourceType][a-sourcetype]). Google Sync (Exchange) ended for Workspace on 2025-05-13 ([Google Workspace][g-workspace-sync-end]).
- **`EKSource.title` is unknown for Google.** It is documented only as "The name of this source object" ([Apple][a-sourcetitle]). **Our notes conflict:** `plan-additions.txt` says it is the email, while `EventDraft.swift:92` says 「Gmail」. It is UNCONFIRMED.
- **The best link is per event.** `calendarItemExternalIdentifier` is "as provided by the calendar server" ([Apple][a-extid]). For Google that should be the RFC 5545 UID, which equals the API's `iCalUID` ([events resource][g-events]). **This equality is UNCONFIRMED.** Community code assumes it, and Apple's forum reports the identifier changing for Exchange and "in some situations" ([forum][a-forum-6636]).
- **Occurrences.** The cross-system key for an occurrence is (UID, EventKit `occurrenceDate` ↔ API `originalStartTime`) ([occurrenceDate][a-occ]; [events resource][g-events]).

**Recommended strategy: hide whole calendars, matched by their content**

1. **When** (revised after review for cost). Each run means synchronous EventKit predicate queries on the main actor (`EventStoreModel.swift:96-101`; `EventKitService.swift:138-173`) plus Google requests, and `.EKEventStoreChanged` fires on every iOS fetch of the Google CalDAV copy. So:
   - each pair's decision is **cached** (keyed by API calendar key and the EventKit calendar's identifier and title);
   - a full recompute runs only on connect, when the **set** of EventKit calendars or API calendars changes (added, removed, renamed), and on a slow timer (every 6 hours while in use);
   - an ordinary `.EKEventStoreChanged` re-applies the cached decisions without recomputing;
   - the EventKit side runs off the main actor where EventKit allows it; the time is logged (`g dedupe ms=T`).
   - **Request count at connect:** one `events.list` per API calendar over −90 to +365 days with `singleEvents=false` and `fields` limited to `iCalUID` and the page token ([performance guide][g-perf]), usually one page each. With 5 Google calendars that is about 5-10 requests, not 15 month fetches per calendar.
2. **Candidates:** EventKit calendars with `type == .calDAV` ([type][a-caltype]), **whatever their `isSubscribed` value** (revised after review). Apple's page says only that "CalDAV-subscribed calendars are of type calDAV with isSubscribed set to true". No Apple or Google page says how iOS reports a Google account's shared or other calendars (a family calendar the user subscribes to in Google). If iOS marks them `isSubscribed == true`, a filter on `false` would leave them out and show them twice. **UNCONFIRMED**; the 1.5.1 counts line logs `isSubscribed` per source to settle it. Never `.local`, `.subscription` (webcal), `.birthday`, `.exchange`, or a source taken to be iCloud. The iCloud test needs checking on a device. A dedupe fixture covers a shared Google calendar reported as subscribed.
3. **Fingerprint.** For each candidate E and each API calendar G (listed with `showHidden=true`), compute overlap = |UIDs(E) ∩ iCalUIDs(G)| / |UIDs(E)| over −90 to +365 days. EventKit predicates are limited to 4 years ([Apple][a-predicate]). It is a match when the overlap is ≥ 0.8 and at least 3 UIDs are shared. These numbers are to be tuned from the owner's `g uid match` logs.
4. **Mirror source.** The EventKit calendar matching the API's primary calendar defines the mirror source. Inside it, calendars with fewer than 3 UIDs fall back to a title match (`summary`, `summaryOverride`, or the email for the primary). Whether CalDAV shows `summary` or `summaryOverride` is UNCONFIRMED.
5. **Keep rule:** hide the **EventKit** copy. The exception is a writable EventKit calendar matched to a read-only API calendar (`accessRole` reader or freeBusyReader), which is typically an iCloud calendar subscribed inside Google; there, hide the **API** copy. This protects iCloud calendars.
6. **Safety net:** a per-event check on (UID, original start), only for still-visible EventKit calendars in the mirror source, and **never between two EventKit calendars**. Apple lists legitimate same-UID copies, such as being invited while also seeing a shared calendar ([Apple][a-extid]). iCloud-only users therefore see exactly what they see now.
7. **Which copy is shown** follows the freshness rules of §4.8 (revised after review): **never both copies of a pair**. While connecting, and after an authorization failure, the iOS copy is shown and the Google copy is not; while live (including short offline spells), the Google copy is shown and the iOS copy is hidden. Showing nothing from Google would be worse than today, so the iOS copy is the fallback.
8. **Storage.**
   - Keep the automatic hiding as its own set, rebuilt each run and keyed by **API calendar key**. It is never mixed into `hiddenCalendarIds` (`AppSettings.swift:44-46`), because EventKit ids change after a full sync.
   - Carry the user's earlier hide choice and `defaultCalendarId` from the matched EventKit calendar over to the API calendar.
   - Disconnecting shows the iOS copies again.
9. **User control** (connect screen and Settings): 「iOS の設定から来る同じ Google のカレンダー（N 個）を隠しています」, with a switch per calendar and one master switch. Doubtful matches are marked 「重なっているかもしれません」.

**Fallbacks, in order, if the owner's devices show that UID ≠ `iCalUID`:**

1. Match by title and account within `.calDAV` non-iCloud sources, always shown in the confirm list.
2. Advise turning off Calendar for that Google account in iOS Settings (optional advice in the connect screen and SUPPORT). Fantastical, Readdle Calendars and CalenGoo document exactly this manual fix ([Fantastical][fantastical-faq]; [Readdle][readdle]; [CalenGoo][calengoo]). No app was found that detects the iOS copy automatically.
3. A "combine identical events" merge by title and time, like [Fantastical][fantastical-settings] and [BusyCal][busycal]. Not recommended: it cannot remove ghosts.

**Failure modes:** see the dedupe research table. Strategy C handles renames, `summaryOverride`, a second Google account that exists only in iOS, and pending moves. Holiday calendars are unreliable for id matching, because ids vary between requests ([community][group-holiday]); they use the title fallback, and API holidays are hidden by default. Whether Google birthdays also come through CalDAV on iOS is UNCONFIRMED.

---

## 6. Google side

### 6.1 Scopes

**Chosen:**

- `https://www.googleapis.com/auth/calendar.events`: view and edit events on all calendars.
- `https://www.googleapis.com/auth/calendar.calendarlist.readonly`: list calendars, with colours and access roles.

These are the same two Calendar scopes the Web version uses; the Web version also asks for `drive.appdata` (`tegaki-calendar/js/config.js:12-16`). **Both are required** in the iOS app (§4.2).

**Why these and not the others** (accepted scopes per method from the official references: [events.list][g-list], [insert][g-insert], [update][g-update], [move][g-move], [calendarList.list][g-callist-list]; scope meanings from [Calendar auth][g-auth]):

- `calendar` is broader than needed: it also shares and deletes calendars. Reviewers enforce "request the narrowest scope" ([verification requirements §4][o-verif-req]).
- `calendar.events.owned` misses shared calendars, such as a family calendar. If the owner uses only their own calendars it would be narrower; the justification must explain why shared calendars are needed.
- `calendar.app.created` cannot touch the primary calendar.
- Read-only scopes cannot support 1.5's finger operations.
- No `openid`, `email` or `profile` (§4.2).
- `calendar.calendarlist.readonly` is needed for the account identity, the calendar list and the colour palette: `calendarList.list` and `colors.get` do not accept `calendar.events` ([calendarList.list][g-callist-list]; [colors.get][g-colors-get]).

**Sensitivity.** The Calendar scope page labels no scope ([Calendar auth][g-auth]; [all scopes][o-scopes-all]). Google's own example of a sensitive scope is "reading events stored in Google Calendar" ([sensitive-scope page][o-sensitive-dev]), and Calendar is not on the restricted list ([restricted][o-restricted]). So `calendar.events` is sensitive (inference). The class of `calendar.calendarlist.readonly` is **UNCONFIRMED**. The console's Data Access page shows the class when a scope is added ([scope classes][o-scope-class]); owner step 8 reads it.

**Consequences:**

- **No CASA security assessment** and **no annual re-verification**: both are for restricted scopes only ([CASA][o-casa]; [configure consent][o-configure]; [scope classes][o-scope-class]).
- **Re-verification may be needed** after changes: "If you change your client or use new scopes after verification, you might have to go through verification again" ([unverified apps][o-unverified]). For external apps in production, "Uploading a new logo will require you to go through the verification process" ([branding help][o-branding-help]). Treat scopes, redirect URIs, the app name and the logo as frozen after approval.

### 6.2 Publishing status path

Sources: [Audience help][o-audience] unless noted.

| Stage | Who can sign in | Limits | Use for us |
|---|---|---|---|
| **Testing** | Up to **100 test users**. "A test user consumes a project's test user quota once added to the project"; whether removing one frees the slot is not stated (UNCONFIRMED) | A warning screen. "Authorizations by a test user will expire seven days from the time of consent." Refresh tokens expire too ([OAuth overview][o-overview]). | The owner's TestFlight testing before the demo video. The owner signs in again every 7 days. |
| **In production, unverified** | Any account, after the **"unverified app" screen** | **100 new users in total, for the project's lifetime; "cannot be reset or changed".** Failure to verify "might result in exhaustion of your project's 100-user cap and cause Google sign-in to be disabled" ([FAQ][o-faq]). Policy: "If your production app uses sensitive or restricted scopes, you must submit your use of those scopes for verification before you include the scopes in an authorization request" ([policy compliance][o-compliance]). | Only between "publish" and approval. **The App Store build with the connect button is not released before approval.** |
| **Verified** | Anyone | The cap stops for the approved scopes. App name and logo are shown. | Release 1.6. |
| **Personal mode** (new) | Only the creator's own account; permanent; others get `client_user_mismatch` | No verification, cap, 7-day expiry or unverified screen. iOS clients are supported. ([Personal mode][o-personal]) | Not for the store build. An optional extra project for the owner's own development testing. |

**Notes on the stages:**

- "Limited Audience apps… fewer than 100 users" may stay unverified ([exemptions][o-limited]). A store app in 175 countries does not qualify.
- **Separate projects per tier.** Google's policy says "you must create separate projects… for each deployment tier, such as development, staging, and production" ([policies][o-policies]).
  - CI and simulator builds never contact Google; they use fakes (§9).
  - The TestFlight binary is the store binary, so it must carry the production client ID.
  - The policy-compliance page also says production OAuth clients "must not contain test environments, redirect URIs, or JavaScript origins available to only you or your development team", and lists "Test or pre-release versions of your app" among its examples ([policy compliance][o-compliance]). The sensitive-scope page adds: if a project's clients "aren't ready for production, we suggest that you delete them from the project that's requesting verification" ([sensitive-scope page][o-sensitive-dev]).
  - **Default (UNCONFIRMED against the policy):** one production project, used in Testing status by the owner with TestFlight builds until the demo video. Our reading is that the rule targets extra test configuration inside a production client (test servers, localhost redirects), and that a TestFlight build of the exact store binary, with the same bundle ID and the same redirect, adds none. No official page says whether such a build counts as a "pre-release version" here (risk R23).
  - **Fallback:** a separate Testing (or Personal-mode) project with its own iOS client for pre-release builds, and a build setting that picks the client ID. TestFlight builds and the store build would then carry different client IDs, so the store binary would not be the exact binary the owner tested; the owner would re-check connect and one move on the store build. Whether Google lets two projects register iOS clients for the same bundle ID is also UNCONFIRMED.
- **Unused clients are deleted.** Clients inactive for 6 months are auto-deleted, with an email 30 days before and a 30-day restore window ([iOS client help][o-ios-client]). Create the client close to when it will be used.

### 6.3 Verification requirements and our GitHub Pages site

Sources: [verification requirements][o-verif-req], [sensitive-scope page][o-sensitive-dev], [brand verification][o-brand], [branding help][o-branding-help], [privacy policy requirements][o-privacy-req], [unverified apps][o-unverified], [policies][o-policies].

| Requirement | Today | What we need |
|---|---|---|
| **Authorized domain, verified in Search Console** by a project Owner or Editor ([policy compliance][o-compliance]). The Authorized domains list must contain the **top private domains** used by the homepage, privacy policy and terms ([brand verification][o-brand]). **The homepage and the privacy policy must be on "a verified domain you own"** ([verification requirements][o-verif-req]; [privacy policy requirements][o-privacy-req]); the home page "must exist on a verified domain under your ownership" ([policies][o-policies]; [policy compliance][o-compliance]). | `github.io` is on the Public Suffix List ([PSL][psl]), so our top private domain is `syfan0-star.github.io`. GitHub owns its DNS, so only a **URL-prefix** property is possible (HTML file or meta tag). A Domain property can be verified only by a DNS record, a TXT record or, in some setups, a CNAME record ([Search Console][sc-verify]). The root `https://syfan0-star.github.io/` returns 404 (curl, 12/9). A root file would need a `syfan0-star.github.io` user-site repo, which breaks the owner's rule against publishing other Pages under the same origin (`tegaki-calendar/docs/SETUP.md:131-143`). Google asks developers to "identify any domains that you don't own and would therefore be unable to verify", and for "a service provider with a common, shared domain" it recommends configurations "that would allow use of your own domain" ([policy compliance][o-compliance]). **Whether Google would accept a URL-prefix-verified github.io user site is UNCONFIRMED**; two 2026 forum threads report "Domain not found" and stuck branding ([forum][forum-github-io]; [forum][forum-branding-stuck]). | **A custom domain the owner buys** (decision 1). It is **effectively required**, not just the likely path. Verified by a DNS record (TXT, or CNAME if Search Console asks). The iOS homepage, privacy policy and terms are served there from a **new** Pages repository with that custom domain, which needs the owner's consent under the Pages rule (decision 7). The new site has **no JavaScript at all**, so even if GitHub also served it on the shared origin it could not read the Web app's storage. The Web app stays where it is: moving its origin would strand its on-device ink (`SETUP.md:131-143`). Whether GitHub then serves the new repo only at the custom domain is **UNCONFIRMED** (GitHub behaviour; no GitHub page was checked for this study). |
| **Homepage** that describes the app ("can not be only a login page"), links the privacy policy (the same URL as on the consent screen) and the terms | `/tegaki-calendar/app/` is a Japanese-only list of documents; `/app/en/` returns 404 (curl, 12/9) | New EN and JA homepage on the verified domain: what the app does, what Google data it uses and why, and links to the privacy policy, terms and support |
| **Privacy policy** on the same domain as the homepage, as HTML, not a template; it must say how the app "accesses, uses, stores, or shares Google user data" and match the in-app notices. It must also be "Linked on your app homepage and prominently displayed in your app interface" ([privacy policy requirements][o-privacy-req]); the User Data Policy likewise wants disclosures shown in the app ([User Data Policy][o-userdata]). | It says the app "does not connect to Google", uses no SDKs from other companies, and has no login (`PRIVACY.md:3`, `:14`, `:17`, `:18`, `:43`, `:114`; EN `:7`, `:18`, `:21`, `:22`, `:47`, `:118`) | A rewritten Google section (§8.1) plus the **Limited Use** statement ([Workspace policy][o-workspace-policy]; [User Data Policy][o-userdata]). **In the app:** a link to this privacy policy on the connect and disclosure screen and on the Google sub-screen in Settings (check G-21). |
| **App name and logo**: no Google names ([branding help][o-branding-help]); logo square, 120×120 recommended, ≤ 1 MB. "Uploading a new logo will require you to go through the verification process" for external apps in production ([branding help][o-branding-help]). The user support email is "displayed to users on the consent screen" and must be the signed-in account's address or a Google Group it manages (same page; decision 6). | — | Name "Tegaki Calendar" (`docs/store/en-US/name.txt`). Logo exported from the app icon. |
| **Brand verification**: "usually completes in a few minutes", 2-3 business days if manual. Then publish the branding within 7 days. Branding is locked during review. ([brand verification][o-brand]) | — | Owner steps 12-13 |
| **Scope justification**, one per sensitive scope plus why narrower scopes are not enough. No "future enhancements". Google's accepted example is a Calendar one. ([requirements §4][o-verif-req]) | — | Drafted by us (§7.2) |
| **Demo video** (YouTube, Unlisted): the whole OAuth flow, **the consent screen in English**, the app name on it, the **OAuth client ID in the address bar**, and each scope in use ([sensitive-scope page][o-sensitive-dev]; [demo video][o-video]) | — | Script in §7.2. **Whether `ASWebAuthenticationSession` shows enough of the URL is UNCONFIRMED** (it may show only the host), so the script also opens the same authorization URL in Safari to show `client_id`. |
| **In-app disclosure**: what data and why; must "immediately precede a request for user consent"; affirmative action; no auto-dismiss. Help text on managing and deleting data. ([Workspace policy][o-workspace-policy]) | — | A connect screen before the sign-in sheet (§8.4) |
| **Branding of the connect button**: Google-product action buttons must follow Google's branding guidelines ([requirements §4][o-verif-req]; [branding guidelines][o-branding-guidelines]; [API brand guidance][o-brand-apis]) | — | A plain text button, 「Google カレンダーにつなぐ」. Whether the "Sign in with Google" button style is required is **UNCONFIRMED**. |
| **Production client hygiene**: production clients "must not contain test environments, redirect URIs, or JavaScript origins available to only you or your development team", with "Test or pre-release versions of your app" among the examples ([policy compliance][o-compliance]) | The existing Web client allows `http://localhost:8000` (`SETUP.md:69-84`) | The localhost redirect is not an issue in a **new** project (decision 2). Whether TestFlight use of the production client counts as a "pre-release version" is **UNCONFIRMED** (§6.2, R23). |

### 6.4 Estimated calendar time (*estimate*)

| Step | Best | Likely | Stalled |
|---|---|---|---|
| Owner: domain purchase, DNS, Search Console, project, client, branding (§7) | 1-2 days | ~1 week (spread over spare time) | Weeks, if the domain or the Search Console step causes trouble |
| Brand verification | Minutes | 2-3 business days ([brand][o-brand]) | Longer ([forum][forum-branding-stuck]) |
| Our build: seam, Google source, UI, tests, 10-language strings, store text, docs (about 8,000-12,000 lines, §2.1) | 3 weeks | 4-6 weeks | — |
| TestFlight and owner checks (§9.3), demo video | 1 week | 1-2 weeks | — |
| Sensitive-scope verification | ~1 week | **10 business days** ([FAQ][o-faq]; developer page "up to 10 days", [sensitive-scope page][o-sensitive-dev]) | "might require several months" ([unverified apps][o-unverified]) |
| 30-day terms notice (§8.1) | In parallel from 1.5.1 | In parallel | — |
| App Review | Days | Days | Weeks, if Review asks about Google sign-in |
| **Total from go-ahead to release** | **~6 weeks** | **~7-10 weeks** | **3+ months** |

---

## 7. The owner's steps in Google Cloud, and what we prepare

### 7.1 Steps

**Agreement** marks a step that involves accepting terms or a policy. Every one of these steps is done by the owner, signed in with their own Google account. We cannot do them.

1. **Decide** the questions in §11, especially the domain (decision 1), a new project (decision 2), the support email shown to users (decision 6) and the new Pages site (decision 7).
2. **(Custom domain)** Buy the domain at a registrar we suggest. **Agreement** (the registrar's terms) and a **payment** (yearly). We give the step list and the candidate names.
3. **(Custom domain)** In the registrar's DNS settings, enter the records we give you for GitHub Pages.
4. **Search Console:** open https://search.google.com/search-console, choose **Domain property**, type the domain, copy the DNS record it gives (a TXT record, or a CNAME record if Search Console asks for one), add it in the registrar's DNS, then press **Verify** ([Search Console][sc-verify]). It may show terms on first use (**possible agreement**; UNCONFIRMED). Use the same Google account you will use for the Cloud project ([unverified apps][o-unverified]).
5. **Tell us** when the domain is verified. We publish the homepage, privacy policy and terms there from a new Pages repository (decision 7), **after you approve the texts** (publishing is your decision).
6. **Google Cloud console:** open https://console.cloud.google.com/ and create a **new project**, for example `tegaki-calendar-ios` ([create project][o-create-project]). If a terms screen appears, read and accept it: **agreement** (Google Cloud Terms of Service; your 2026-10 record says it appeared on first use, `SETUP.md:22`; [policies][o-policies] mentions that "additional terms apply"). No billing account is needed: the Standard Tier never charges ([tiers][g-tiers]).
7. **APIs & Services → Library →** search "Google Calendar API" → **Enable**. If asked, accept the API's terms: **possible agreement** ([enable API][o-api-terms-prompt]).
8. **Google Auth Platform → Get started** ([configure consent][o-configure]):
   - App name: `Tegaki Calendar`. Never put "Google" in the name.
   - User support email: **shown to every user on Google's consent screen** ([branding help][o-branding-help]). It must be your signed-in address or a Google Group you manage. Default: the address already published on the support page (`docs/SUPPORT.md:13`), so nothing new becomes public (decision 6).
   - Audience: **External**.
   - Developer contact email: where Google sends notices about the project ([policies][o-policies]: keep contacts current).
   - Tick **"I agree to the Google API Services: User Data Policy"**: **agreement** ([User Data Policy][o-userdata]).
   - Create.
9. **Branding** ([branding help][o-branding-help]): add the **authorized domain** first, then the homepage, privacy policy and terms links we give you, the logo file we give you, and the developer contact email.
10. **Data Access → Add or remove scopes:** add the two scopes we list (§6.1). **Send us a screenshot** of how each one is labelled (non-sensitive, sensitive or restricted). This settles §6.1.
11. **Clients → Create client → iOS** ([create credentials][o-create-cred]; [iOS client][o-ios-client]; [api-access][o-api-access]):
    - Name: `Tegaki Calendar iOS`.
    - Bundle ID: **`com.syfan0.tegakicalendar`** (`project.yml:113`).
    - App Store ID and Team ID: we give them (optional).
    - **Do not** tick "Use this client for an AI-powered agent". It is a self-declaration for clients used by AI agents and MCP integrations, set "When creating or editing an OAuth 2.0 client ID", and it grants no extra scopes ([iOS client help][o-ios-client]). Tegaki is not an agent, and some Workspace MCP endpoints accept only agentic clients, so ticking it would only mislabel the app. If it is ticked by mistake, untick it when editing the client.
    - Leave **App Check off**.
    - Copy the **client ID** and the **iOS URL scheme** and send them to us. They are not secret; there is no client secret.
12. **Audience:** keep **Testing**, and add your own Gmail address as a test user.
13. *(We build the TestFlight version. You test it with the check table in §9.3. Sign in again if it asks after 7 days.)*
14. **Branding → Verify branding.** When it passes, press **Publish branding within 7 days** ([brand verification][o-brand]).
15. **Record the demo video** with our script (§7.2), upload it to YouTube as **Unlisted**, and send us the link. A YouTube channel may be needed, with YouTube's terms: **possible agreement** (UNCONFIRMED).
16. **Audience → Publish app** (In production) ([Audience help][o-audience]). From this moment Google counts new users against the 100-user cap, so **do not** tell anyone about the feature yet.
17. **Verification Center → Prepare for verification / Submit:** paste our scope justifications, the video link and up to 3 documentation links. The app must comply with the Google APIs Terms of Service and the User Data Policy ([sensitive-scope page][o-sensitive-dev]: "Ensure your app complies with…"; [Google APIs Terms][o-tos]). Whether the console shows a formal attestation checkbox at this point is **UNCONFIRMED** (the page describes none); if one appears, it is an **agreement**. Submit.
18. **Watch the developer-contact mailbox.** Forward Google's questions to us; we draft the answers and you send them. Sending messages is yours.
19. **When Google approves:** tell us. We then prepare the App Store submission (your usual four words).
20. **Afterwards:** keep the contact emails current. Do not rename the app, change scopes or **upload a new logo** without telling us, because that may re-trigger verification ([unverified apps][o-unverified]; [branding help][o-branding-help]).

**Agreements in total:** the registrar (step 2), the Search Console first use (step 4, possible), the Google Cloud ToS (step 6, first use), the API terms (step 7, possible), the User Data Policy checkbox (step 8), YouTube (step 15, possible), a compliance attestation at submission (step 17, UNCONFIRMED whether one is shown), and the Google account terms for the review demo account (below).

**App Store Connect (also the owner's):**

- Update the App Privacy answers, if decided (§8.2).
- Paste the review note.
- **Required (revised after review): a demo Google account for App Review.** Guideline 2.1 asks to "include demo account info … if your app includes a login", and allows a built-in demo mode instead only "with prior approval by Apple"; the submission checklist asks for "either an active demo account or fully-featured demo mode" ([guidelines][a-guidelines], updated 2026-10-16). The Google connection is a login-gated feature. **Default:** a new Google account created by the owner only for review (**agreement**: Google account terms), with a few sample events that we list. Enter its sign-in details yourself in App Store Connect's review information; we never see them. **Alternative:** ask Apple in advance whether the in-app fake Google source (`--screenshot-google`, §9.1) may serve as the demo mode (decision 8).
- The review note says where the connect screen is (Settings → カレンダー → Google カレンダー) and what to try (§8.3).

### 7.2 What we prepare

- **Texts**, JA and EN:
  - the homepage;
  - the privacy-policy Google section, with the Limited Use sentence: "The use of information received from Google Workspace scopes will adhere to the Google User Data Policy, including the Limited Use requirements" ([Workspace policy][o-workspace-policy]);
  - the terms changes;
  - the support FAQ, including: connecting is per device and may use different Google accounts on different devices; disconnecting on one device disconnects every device; after deleting the app, remove Tegaki's access in the Google account;
  - a **trademark attribution line** for the support page, the homepage and, if space allows, the store description, made with Google's legal line generator ([Partner Marketing Hub][o-brand-apis]: "If you're using our trademarks, include a legal line");
  - the in-app disclosure in the 10 app languages, with a link to the privacy policy;
  - the store text in 16 locales;
  - the review note.
- **Scope justifications** (English), for example:
  - "Tegaki Calendar is a handwriting planner that shows the user's Google Calendar events on its day, week, month and year pages, and lets the user move, resize, duplicate, create and delete those events by hand. `calendar.events` is needed to read and edit events on the calendars the user chooses, including calendars shared with them. `calendar.events.owned` would hide shared calendars. Read-only scopes cannot support moving and creating events."
  - A matching text for `calendar.calendarlist.readonly`, if it is sensitive.
- **Logo:** 120×120 PNG from the app icon.
- **Step lists:** domain, DNS, Search Console and console clicks, with screenshots of what to expect where possible.
- **Demo video script** (iPad screen recording, about 3 minutes, device language English):
  1. Show the App Store name and the app's home page.
  2. Open Settings → Calendars → **Google Calendar** → **Connect Google Calendar**. Show the in-app disclosure (what data and why, with the privacy-policy link) and tap **Continue**.
  3. Open the same authorization URL in Safari as well, so the **address bar shows `client_id=`**, or show it in the sheet if it is visible there.
  4. On Google's consent screen (in English), show the app name and both scopes, then **Allow**.
  5. Back in the app: show the list of Google calendars (`calendarlist.readonly` in use), then events on the week page (`calendar.events`, read).
  6. Drag an event to a new time and show the change on calendar.google.com (`calendar.events`, write). Long-press to create, then duplicate and delete.
  7. Settings → **Disconnect**: show the warning that every device is disconnected, then that the Google events disappear and that access is revoked.

---

## 8. App Store and legal

### 8.1 Privacy policy, terms and support (JA and EN, GitHub Pages)

| Document | Lines that change | New content |
|---|---|---|
| `PRIVACY.md` (last updated 2026-11-08, `:7`) | `:3`, `:14`, `:17`, `:18`, `:22-28` (storage table), `:42`, `:43`, `:44`, `:61-62`, `:78`, `:83`, `:114`, `:120-129` (appendix B) | **When the user connects Google:** the app talks directly to Google (accounts, token and Calendar API hosts); what it reads and writes (events and the calendar list); on-device storage (token in the Keychain, event cache on the device, not in iCloud); **no data reaches us**; how to disconnect (in the app, and in the Google account's third-party access page); deletion on disconnect; Limited Use; **events from iCloud or other calendars are never sent to Google** |
| `PRIVACY.en.md` | `:7`, `:18`, `:21`, `:22`, `:46`, `:47`, `:87`, `:118`, `:124-133` | Same |
| `TERMS.md` (last updated 2026-11-06) | `:3`, `:27`, `:31` (「本アプリは Google のサーバーと直接やりとりしません」), `:36`, `:67`, `:73`, `:90` | The Google connection is optional and subject to Google's terms; availability depends on Google; how writes to Google behave |
| `TERMS.en.md` | `:7`, `:11`, `:31`, `:35`, `:71`, `:77`, `:94` | Same |
| `SUPPORT.md` and `SUPPORT.en.md` | JA `:3`, `:40`, `:47-55` (FAQ 「アプリは Google と直接つながりません」), `:111-112`, `:154`, `:162`, `:329-330`; EN `:7`, `:45`, `:52-58`, `:116-117`, `:159`, `:167`, `:334-335` | Connecting, disconnecting, the double-display setting, expected delays (§1.2), what happens offline, 以降すべて for Google in 1.6 |
| `docs/DESIGN.md` | `:43` (the 2026-10-11 decision 「Google の API・OAuth・Drive は 一切使わない」), `:615`, `:663-668` | Record L46 and the new design; keep the reason text as history |

**Notice period.**

- TERMS Article 11 requires announcing changes in the app and on the support page **at least 30 days before** they take effect, except minor changes or changes in the user's favour (`TERMS.md:103-106`).
- PRIVACY `:83` requires announcing a big change before it takes effect.
- Whether an optional, opt-in feature needs the notice is a legal judgement we cannot settle. **Default: give the notice.**
- **What the notice must contain** (revised after review): Article 11 requires announcing 「変更後の内容と施行日」, the new text and its effective date (`TERMS.md:106`). So 1.5.1 needs the **final** rewritten terms and privacy sections, and a fixed date, before Google's approval date is known.
- **After L51 (2026-12-10):** the notice was taken out of 1.5.1 before any release (`docs/R1_5_1_CONTRACT.md` 0k-43), so no change was announced and today's terms stay literally true (`TERMS.md:31`). If the Google work resumes, it needs a version that carries the notice with a **new effective date**, a **new text** and the owner's approval of that text again (the contract's 0k-49: the dated drafts of 2027-02-15 are kept only on the local branch `r151-w-legal` and in the backup, not on main).
- **Default:** write the new Google sections as applying "when you connect Google Calendar (from the version that offers it)", and fix an effective date that does not depend on any release: 30 days or more after the 1.5.1 notice goes live. Because the feature is opt-in, the new text can take effect before 1.6 exists. The notice itself (a one-time in-app sheet or banner linking to the support page, in 10 languages) is budgeted in 1.5.1 (§3.2 item 7). It costs no calendar time, because Google's verification takes weeks anyway.

### 8.2 App Privacy label and privacy manifest

- **Apple's definitions** ([App Privacy details][a-privacy-details]):
  - "Collect" means "transmitting data off the device in a way that allows you and/or your third-party partners to access it for a period longer than … real time".
  - Third-party partners are "analytics tools, advertising networks, third-party SDKs, or other external vendors whose code you've added to your app".
  - "Data that is processed only on device is not 'collected'".
- **The page does not cover data sent to the user's own account at another service. UNCONFIRMED.**
- **Recommended default: keep "Data Not Collected".** We never receive the data, no Google code is in the app, and Google acts for the user, not as our vendor. Explain this in the review note.
- **Conservative alternative:** declare "Other User Content", for App Functionality, not used for tracking. Choose it if App Review questions the label (R11).
- **Privacy manifest** (`Sources/TegakiCalendar/PrivacyInfo.xcprivacy:5-28`):
  - No new required-reason API: URLSession, Keychain and ASWebAuthenticationSession are not on Apple's list ([required-reason APIs][a-required-reason], inference from the list).
  - UserDefaults is already declared (CA92.1).
  - Do **not** read cache-file timestamps: that would need C617.1. Store the fetch times inside the files.
- **`NSCalendarsFullAccessUsageDescription`** (`project.yml:92`; 10 languages in `Resources/InfoPlist.xcstrings`) says 「予定はこの端末の中だけで扱い、外部には送りません」. It stays **literally true for EventKit data** under option C, because EventKit events are never copied to Google. **Default: keep it**, so the 10-language Info.plist strings and the J-1 baseline stay untouched. Flagged as a possible App Review question (R11).
- **`ITSAppUsesNonExemptEncryption: false`** (`project.yml:98`) can stay with HTTPS only (inference, not checked against an official page).

### 8.3 Review notes and guideline points

- **`docs/store/review-note.txt` is 3,999 of 4,000 bytes.**
  - `:1` ("No sign-in … no demo account"), `:6` ("Data Not Collected"), `:16` ("No server … EventKit … No … third-party SDKs") and `:28` (「サインイン不要」) must be rewritten, and older lines cut to make room.
  - New content: Google is optional; the app works fully without it; how to reach the connect screen (Settings → カレンダー → Google カレンダー) and what to try; the demo Google account is in the review information (or Apple's prior approval of the demo mode, decision 8); no server; no third-party SDK; tokens stay on the device; in-app disconnect.
- **Guideline points** ([App Review Guidelines][a-guidelines], updated 2026-10-16):
  - **4.8 Login Services** does not apply: Google is not the app's primary account, and the exemption names "a client for a specific third-party service".
  - **5.1.1(v)**: the app must stay usable without the login. The guideline also asks for "a mechanism to revoke social network credentials and disable data access between the app and social network from within the app", and says "An app may not store credentials or tokens to social networks off of the device". Both sentences are about social networks; applying them to Google Calendar is our conservative reading (§4.3, §4.8). We follow them anyway: the in-app disconnect is also "highly recommended" by Google ([disconnect][o-disconnect]). Account deletion is not required, because no account is created ([account deletion][a-deletion]).
  - **5.1.1(i)/(ii) and 5.1.2(i)**: an accurate privacy policy, accurate purpose strings, and disclosed sharing.
  - **2.5.1**: public APIs only. This matters for dedupe (§5).
  - **2.1 (re-checked after review):** "include demo account info (and turn on your back-end service!) if your app includes a login"; a built-in demo mode is allowed instead only "with prior approval by Apple" ([guidelines][a-guidelines]). A demo Google account is therefore **required**, not optional (§7.1, decision 8). Practical risk: Google may ask Apple's reviewer for extra verification when the demo account signs in on a new device (UNCONFIRMED; R12).

### 8.4 Strings in 16 locales

- **App screen, 10 languages** (`project.yml:76-87`):
  - **About 50-70 new keys** (*estimate*, raised after review): the Google row and sub-screen and its states, the disclosure screen with the privacy-policy link, the "both boxes needed" screen, the dedupe list, the offline refusal, the revert toast, the ☁ toasts for Google outcomes, the last-contact note, 「Google カレンダーで開く」, 「すべての回は Google カレンダーで」, the disconnect confirmation (every device), the reconnect note, and the VoiceOver labels. In 1.5.1, separately: the notice of the new terms and privacy text.
  - The pipeline is `tools/l10n/source/*.json` → `tools/l10n/build.py`, with lint rules L-1 to L-14 (`tools/l10n/lint.py:4-48`; CI at `build.yml:503-506`).
  - Changing the existing `settings.calendar.google.howTo` and `.title` (`tools/l10n/source/app-U.json:928-958`) or `onboarding.account.text` touches the J-1 baseline rows (`tools/l10n/ja-baseline.tsv:279`, `:304`).
  - **Default: keep those keys** as the "iOS route" help and add new keys.
  - Add a glossary section for the Google terms (`docs/i18n/GLOSSARY.md:3`). Translations are written by us and back-translated; there is no native review (`GLOSSARY.md:5`).
- **Store, 16 locales** (12 folders plus 4 `copyOf` in `docs/store/locales.json`):
  - Each description has 5 lines that mention Google (9 occurrences of the word; 8 in de-DE), for example `ja/description.txt:30-31` (「アプリ内で Google にログインすることはありません」) and `en-US/description.txt:22-23`.
  - They must change, within lint L-9's field lengths and banned words.
  - Name the service as "Google Calendar" in plain text, with language that does not overstate the relationship or imply endorsement, and add the legal attribution line where space allows ([Partner Marketing Hub, referring to Google APIs][o-brand-apis]; the old `about.google/brand-resource-center/guidance/apis` address now redirects there).
  - Store screenshots: **no change by default**, to avoid redoing the store photos. This holds only if the store photo `06-settings` and the J-4 photo `sheet-sync` (both protected in 1.4.5, `docs/R1_4_5_CONTRACT.md:513`) do not show the part of `calendarSection` where the new Google row goes. **To check before building**; if they do, budget re-shooting them.
- **Settings layout** (added after review). The frozen `SettingsPageSectionTests` (`tools/span/TESTS_1_3.sha256`) reads `SettingsScreen.swift`'s `Form` and asserts the exact list of top-level sections, from `calendarSection` to `infoSection` (`SettingsPageSectionTests.swift:89-97`, `:130-134`). A new top-level section would break it. **All Google UI goes inside `calendarSection`** as one row that opens a pushed sub-screen (new file): connect, account, the dedupe list, the privacy-policy link, reconnect and disconnect.

---

## 9. Testing

### 9.1 What CI can test (no real Google account, ever)

Patterns to reuse:

- `CloudDatabase` with `InMemoryCloudDatabase` (`Sync/CloudDatabase.swift:72-104`; `Sync/InMemoryCloudDatabase.swift:1-30`);
- the environment switch in `Sync/SyncEngine.swift:16-40`;
- `FakeStoreClient` (`Tests/TegakiCalendarTests/FakeStoreClient.swift:11`);
- `DemoEventBook` (`Calendar/DemoEventBook.swift:1-40`);
- `EventDragFakeModel` (`EventDragControllerTests.swift:17-60`).

There is no URLProtocol or local server in the repo yet.

1. **`GoogleCalendarAPI` protocol** with the real `URLSession` client and an in-memory fake (`InMemoryGoogleCalendar`) that has failure switches.
2. **Real-client unit tests through a `URLProtocol` subclass** in `URLSessionConfiguration.protocolClasses`, with JSON fixtures. No network and no ATS change.
   - Paging with the same `syncToken`, keeping only the last `nextSyncToken`; 410 → wipe and full resync.
   - 401 → refresh → retry; `invalid_grant` → reconnect needed.
   - 403 and 429 backoff, with an injected clock and sleep (as `EventRefreshTests.swift:22-27` does).
   - 412 → re-read → revert or re-apply; 409 on insert → success.
   - Cancelled exceptions; declined attendee filter; `eventType` filters.
   - All-day exclusive end both ways; `dateTime` offsets and `timeZone` preservation.
   - The `PUT` body equals the cached JSON except start and end; `If-Match` is present; `sendUpdates` is never `none`.
3. **OAuth.** A PKCE S256 test vector (RFC 7636 appendix B). The token exchange and refresh request shapes (no `client_secret`). The authorization URL (scopes, `code_challenge_method=S256`, redirect). The callback parsing (`state` mismatch → reject). `ASWebAuthenticationSession` sits behind a protocol, with a fake that returns a canned callback.
4. **Keychain wrapper.** A fake in unit tests, plus one device-only test in the owner check table.
5. **Model routing.** A `FakeEventSource` covers merge order, routing by prefix, the separate Google hide key, default-calendar fallback after disconnect, and the readable gate for a Google-only user.
6. **Dedupe.** One fixture per failure-mode row (rename, `summaryOverride`, second account, iCloud subscribed in Google, holidays, a pending move, a shared Google calendar reported with `isSubscribed == true`). An iCloud-only fixture must produce **zero** hidden calendars. Freshness transitions (§4.8): no reload ever shows both copies of a pair.
7. **Optimistic writes.** Undo, revert toast, offline refusal, the per-event write queue orderings (§4.6), the `GET`-before-retry rule for inserts, `conferenceDataVersion=1`, `supportsAttachments=true` and `sendUpdates=externalOnly` on every write, the ink batch undone on revert (P-11 A).
7a. **Time zones.** All-day date strings converted on read; a simulated time-zone change re-renders without a fetch; the all-day ↔ timed body switch; ±1 day padding at chunk edges.
7b. **Ids.** Percent-encoding of `@` and `%`; fixtures with `_`, upper-case letters and `_R<timestamp>` series ids.
7c. **Tokens.** "Flag set, no token" after a restore → reconnect needed; reinstall cleanup deletes locally and never calls `revoke`; `invalid_grant` after a 7-day, time-based or revoked grant; `admin_policy_enforced`; a partial grant (one box unticked) → not connected, nothing kept, no `revoke`.
8. **Privacy.** No log line contains `@`, a title or an id.
9. **UI tests.** The test process cannot inject a `URLProtocol` into the app, so a launch argument (`--screenshot-google`) selects the in-app fake Google source with demo data, next to `--screenshot-event-writes` (`Support/ScreenshotMode.swift:399-409`). They cover:
   - the connect states in Settings;
   - the dedupe list;
   - a finger move of a Google event;
   - the revert toast;
   - disconnect;
   - VoiceOver labels of the Google sub-screen and the dedupe list.

   The existing settings-sheet screenshot step (`build.yml:1522`) and the l10n-shots job cover the new rows in 10 languages.
10. **Release guards** (new scripts in `tools/ci/`):
    - `google-guard.sh`: the Release Info.plist has no `NSAppTransportSecurity`; there is no `Package.resolved` and no new package (`project.yml:37-39`); only the expected Google hosts appear in sources; the client ID constant has the iOS-client form.

**build.yml budget** (487,803 bytes; gate at 490,000, `build.yml:261-262`; 2,197 bytes free). **Revised after review:** the first version said "no other build.yml growth" and ignored the cost of each new release branch.

- **Every release line repeats its branch names** in about 26 places: `QUICK` (`:231`), `MUTATIONS` (`:241`), the job `if:` lines (`:2066`, `:2599`, `:3071`, `:3730`, `:4246`, `:5127`, `:5813`), the language photos (`:4925`) and `branches-ignore` (`:164-165`). Measured on this checkout: r15's fragments are about 1,000 bytes (27 fragments), r145's and r144's about 1,040 each.
- **The file grows every release:** r142-v 323,015 → r143-v 394,756 → r144-v 442,176 → r145-v 450,540 → r15-v 487,803 bytes (`git show <tag>:.github/workflows/build.yml | wc -c`). Adding the 1.5.1 and 1.6 branches alone costs about 2,000 bytes, which uses up the free space before any Google step.
- **So the first CI task of 1.5.1 is a `build.yml` diet**, measured before and after:
  - drop the finished r13-r144 branch names from those lists (about 5,000 bytes, *estimate*);
  - move the explanatory comments into a doc under `docs/ci/` (comment lines are about 209 KB of the file, measured);
  - move the quick-lane class list (line 935 alone is 1,768 bytes) into `tools/ci/quick-classes.txt`;
  - re-measure the file before any Google work.
- Then: call `tools/ci/google-guard.sh` with one line (about 80 bytes).
- New test classes run in every full run. **To run in the quick lane** too, they must match the quick-lane class list (`build.yml:935`); adding them there is optional.
- The frozen handwriting data files and frozen test files (`build.yml:575-699`) stay untouched by the Google work. `EventStoreModelSpanTests`, `EventStoreModelYearTests` and `SettingsPageSectionTests` must pass **unchanged** after the seam (§4.1 lists every event test that must keep compiling).

### 9.2 What only the owner's real devices can check

- Real sign-in:
  - the consent screen;
  - the granular checkboxes;
  - the Testing warning;
  - the 7-day expiry;
  - the unverified screen after publishing.
- Keychain persistence across relaunch, reboot and reinstall.
- Revocation from the Google account's third-party access page.
- **The dedupe signals:** `g uid match k/n`, `EKSource.title` versus the email (yes/no), and calendar titles versus `summary` or `summaryOverride`.
- Real timings on two devices (iPad and iPhone): a Google web edit → Tegaki, and a Tegaki edit → Google web.
- Recurring occurrence moves; a 412 provoked by editing on the web during a drag; airplane mode; Low Power Mode.
- Label and colour preservation after a `PUT` (`eventLabelId`).
- A Workspace account, if the owner has one.
- Battery and data use over a day.

### 9.3 Check-table outline (owner, TestFlight)

| # | Check | Expected |
|---|---|---|
| G-1 | Connect from Settings: disclosure → Google sheet → allow | Connected; calendars listed; nothing shows twice on day, week and month pages |
| G-2 | Untick either box on the checkbox screen | Not connected; one screen explains why both are needed, with 「もう一度」; another connected device stays connected |
| G-3 | Create an event on calendar.google.com while Tegaki is open and in use | Appears within about 75 s |
| G-4 | Same, with Tegaki in the background; then open Tegaki | Appears within about 2 s of opening |
| G-5 | Drag a Google event in Tegaki; look at calendar.google.com | Moved within about 2 s |
| G-6 | Resize, duplicate, delete and undo (↶) on Google events | Same results in Google |
| G-7 | Long-press create into a Google calendar | Created in Google |
| G-8 | Move one occurrence of a repeating Google event | Only that occurrence moves; 以降すべて is not offered |
| G-9 | Start a drag; meanwhile change the same event on the web; release | 「ほかで変わった」 toast; the event shows the web version |
| G-10 | Airplane mode: try to drag a Google event | Refused with the offline toast; iCloud events still move |
| G-11 | Invited event, and an event with guests | Cannot be dragged; the sheet is read-only with 「Google カレンダーで開く」 |
| G-12 | Event with a colour or label: drag it | Colour or label kept in Google |
| G-13 | Rename a calendar in Google | Still not doubled |
| G-14 | Remove Tegaki's access in the Google account | Within one poll (and a 30 s re-check) the iOS copies come back, never both copies at once; Settings shows 「もう一度つなぐ」 |
| G-15 | Disconnect in Tegaki | The confirmation says every device is disconnected; Google cache gone, iOS copies back, handwriting unchanged |
| G-16 | iCloud-only device (or Google not connected) | Everything as in 1.5.1, nothing new shown |
| G-17 | Copy 「記録」 after G-3 to G-10 | `g poll`, `g write` and `g dedupe` lines present; no `@`, no titles |
| G-18 | Language set to English: Settings and disclosure | English texts fit |
| G-19 | Airplane mode for 2 minutes with Google events on screen, then back online | Google events stay (no switch to the iOS copies, no doubles); after 10 minutes a small note shows the last contact |
| G-20 | Disconnect on the iPad while the iPhone is connected to the same Google account | The iPhone shows 「もう一度つなぐ」 and its iOS copies, never doubles |
| G-21 | Open the privacy-policy link on the connect screen and in the Google settings screen | The new privacy policy opens |
| G-22 | Restore an iCloud backup to another device (or a reinstall), then open Tegaki | 「もう一度つなぐ」 shown; iOS copies visible; no doubles |
| G-23 | Change the device time zone (Settings > General > Date & Time) with Google all-day and timed events on screen | All-day events stay on their dates; timed events move by the zone difference, as iCloud events do |
| G-24 | Google all-day events on the first and last day of a month, on month and year pages | Shown on the right days, once |
| G-25 | In the sheet, switch a Google event from timed to all-day and back | Saved in Google each time; no error |
| G-26 | Drag an event that has a Meet link and an attachment | Meet link and attachment still there in Google |
| G-27 | iPad and iPhone connected to different Google accounts | Each shows its own account's events; the shared handwriting is unchanged (FAQ explains) |
| G-28 | (With P-11 A) Drag a Google event with ink in its box while the event is changed on the web (provoking a revert) | Event and ink both go back, on both devices |
| G-29 | VoiceOver: move a Google event with the VoiceOver actions (`EventDragController.swift:1497-1535`) | Moves, and the result is spoken |
| G-30 | VoiceOver: provoke the revert toast and the offline toast | Both toasts are announced (`ToastView.swift:125`) |
| G-31 | VoiceOver: the dedupe list and the Google settings screen | Every switch and row has a clear label |
| G-32 | Largest Dynamic Type size: connect and disclosure screens | Nothing cut off; all buttons reachable |
| G-33 | ☁ tap while Google needs reconnecting, and while offline | The toast says so (not 「同期済み」) |

---

## 10. Risks and unknowns

| # | Risk or unknown | How we find out | Fallback |
|---|---|---|---|
| R1 | Google rejects `syfan0-star.github.io` as an authorized domain (UNCONFIRMED; [forum][forum-github-io]) | Owner steps 4 and 9 with the github.io URL-prefix property would show it within about an hour, but need a root file (user-site repo). **Default: skip the test and buy a domain.** | Custom domain (decision 1) |
| R2 | Verification is slow or rejected ([unverified apps][o-unverified]: "several months") | Submit as soon as the video is ready; answer emails quickly | Keep 1.5.1 in the store; do not release 1.6 before approval |
| R3 | `calendarItemExternalIdentifier` ≠ `iCalUID` | `g uid match k/n` on the owner's device in the first TestFlight; the 1.5.1 counts (`@google.com` suffix) earlier | Title fallback, the confirm list, advice to turn off the iOS account (§5) |
| R4 | `EKSource.title` for Google is unknown (notes conflict) | 1.5.1 counts line (title contains `@`: yes/no) | Do not rely on it |
| R5 | Non-organizer and guest write behaviour is undocumented | Not needed while refused | Keep the refusal |
| R6 | `PUT` drops `eventLabelId` | Check G-12 | Send `eventLabelVersion=1` and the label explicitly, if the docs allow |
| R7 | Endless series under `singleEvents=true` with `syncToken` | Avoided by design (windowed fetches) | — |
| R8 | `timeMin` with `syncToken` semantics | Not relied on (shown chunks are re-fetched) | — |
| R9 | Per-project quota (10,000/min) after 2027-04-01 ([tiers][g-tiers]) | `g poll` and `g backoff` counts in the owner's logs; Cloud console quota graphs (owner) | Longer interval; poll only shown calendars; global backoff |
| R10 | Google APIs ToS §5e on caching ([Terms][o-tos]) | Not settled by an official page; could be asked in the verification correspondence | Smaller cache window; shorter retention |
| R11 | App Review reads "Data Not Collected", or the calendar usage string, as wrong | The review itself | Declare "Other User Content"; reword the usage string (10 languages) |
| R12 | App Review cannot test Google without an account (guideline 2.1 requires demo account info for a login) | Review notes | **Required:** an owner-made demo Google account in the review information (§7.1). Google may challenge a sign-in from Apple's device (UNCONFIRMED); fallback: Apple's prior approval of the in-app demo mode (decision 8) |
| R13 | The 30-day notice delays release | Calendar | Start the notice with 1.5.1, with final texts and a release-independent effective date (§8.1) |
| R14 | Google drops custom URI schemes for iOS clients (general sentence on [native-app page][o-native]; the same page's redirect note names only "Android and Chrome apps") | Watch Google's pages and errors (`invalid_request`) | HTTPS redirect: iOS 17.4+ and the `webcredentials` associated domain, with a static `apple-app-site-association` file on our custom domain (AppAuth README, [AppAuth][appauth-readme]) |
| R15 | The 2027-02-01 "MCP requirement" for "External AI agents or similar access tools" ([tiers][g-tiers]) covers us | Re-read the page before release | — (the wording suggests it does not) |
| R16 | The iOS client is auto-deleted after 6 months unused ([iOS client][o-ios-client]) | Google's email | Create it late; keep using it |
| R17 | The ASWebAuthenticationSession sheet does not show `client_id` for the demo video | Owner's first rehearsal | Show the same URL in Safari in the video |
| R18 | Regression for iCloud-only users from the seam | Frozen tests unchanged; check G-16; ship the seam dark in 1.5.1 | Revert the seam |
| R19 | Battery and data use of 60 s polling (Google discourages per-minute polling, [quotas guide][g-quota]) | One-day log on the owner's devices | 90-120 s interval while in use; the 180 s idle interval (§4.4) |
| R20 | The owner's slowness is partly iCloud, which Google-direct cannot fix (`docs/R1_5.md:3184`) | 1.5.1 logs | 1.5.1 nudges; the possible iCloud signal idea O7 (`docs/R1_5.md:3175`) |
| R21 | Workspace admins block the app ([sensitive-scope page][o-sensitive-dev]) | User reports | A clear error text |
| R22 | The Web version's Google project stays unverified and uses `sendUpdates=none` (`calendar.js:123`) | — | A separate follow-up, outside this study |
| R23 | Using the production client for TestFlight pre-release builds conflicts with "separate projects for testing and production" ([policy compliance][o-compliance]; UNCONFIRMED) | A question in the verification correspondence, or Google's review result | A separate Testing or Personal-mode project and client for pre-release builds, with a build setting; the owner re-checks the store build (§6.2) |
| R24 | Two devices connected to different Google accounts show different events under the same shared handwriting; with P-11 A an ink move on one device moves ink on the other | Owner check G-27; support questions | Support FAQ text; per-device connection stays the rule |
| R25 | `build.yml` runs out of space before the Google work (2,197 bytes free; about 1,000 bytes per release branch) | Measure at the start of 1.5.1 | The `build.yml` diet as the first CI task of 1.5.1 (§9.1) |
| R26 | A revert after an optimistic Google move leaves ink displaced on every device (P-11 A) | Check G-28 | Undo the drag's ink batch on revert (§4.6) |
| R27 | The user support email shown on Google's consent screen exposes a private address | Decision 6 | The support address already published on the support page, or a Google Group |

---

## 11. Decisions for the owner (eight, each with a recommended default)

1. **Domain for Google's verification.**
   - **Default: buy a custom domain** (about a few thousand yen a year, *estimate*). Use it only for Tegaki's iOS homepage, privacy policy and terms; the Web version stays where it is.
   - Google **requires** the homepage and privacy policy to be on a verified domain the developer owns ([verification requirements][o-verif-req]; [policies][o-policies]), and advises moving off shared provider domains such as `github.io` ([policy compliance][o-compliance]). So the custom domain is effectively required.
   - The alternative, proving ownership of `syfan0-star.github.io`, needs another Pages site on the shared address, which breaks your own rule (`SETUP.md:131-143`). Google may not accept it at all (UNCONFIRMED; community reports say it fails).
   - Buying a domain is your step: a payment and the registrar's terms.
2. **Google Cloud project.**
   - **Default: a new project just for the iOS app.**
   - Reusing the Web version's project would share its lifetime 100-user cap. Disconnecting one app would also disconnect the other, because revocation covers the whole project. Its `localhost` test address would also have to be removed before verification.
3. **Order of versions.**
   - **Default: 1.5.1 = asking iOS to fetch, plus logs** (soon; helps iCloud too), with the `build.yml` diet first and the notice of the new terms and privacy text (fixed effective date, 30 days or more after the notice, independent of 1.6). **1.6 = the Google connection** (released after Google approves). **1.7 = creating repeating events** (moved from 1.6), which also brings 以降すべて for Google's repeating events.
   - Alternative: repeating events first while Google reviews. The Google version then has to include repeating-event writing for Google too.
4. **When Google is connected and the same account is also in iOS Settings.**
   - **Default: Tegaki hides the iOS copy automatically.** On connecting, it shows you the list of calendars it will hide, with a switch for each. The two copies are never shown together: the iOS copy comes back only if the Google connection fails for a sign-in reason (not during a short offline spell).
   - Alternative: ask people to turn off Calendar for that Google account in iOS Settings. This is simpler for us, but Google events then also disappear from Apple Calendar and widgets.
5. **Google connection in View Only (no subscription).** *(Added after review.)* Today View Only shows events but moving one opens the purchase screen (`docs/store/review-note.txt:6`; "viewing is allowed while read only; editing is not", `CalendarRootScreen.swift:2483`).
   - **Default: the same rule for Google.** Connecting and seeing Google events works in View Only; moving, creating, duplicating and deleting Google events open the purchase screen, as for iCloud events.
   - Alternative: the Google connection only with a subscription.
6. **The support email shown on Google's consent screen.** *(Added after review.)* Google shows the "User support email" to every user who connects, and it must be your signed-in address or a Google Group you manage ([branding help][o-branding-help]).
   - **Default: the address already published on the support page** (`docs/SUPPORT.md:13`), so nothing new becomes public.
   - Alternative: a Google Group just for Tegaki (one more agreement, Google Groups' terms) or a separate Google account.
7. **A new GitHub Pages site for the custom domain.** *(Added after review.)* Your standing rule is not to publish other Pages sites while the Web version runs on `syfan0-star.github.io` (`SETUP.md:131-143`).
   - **Default: allow one new Pages repository, served only at the custom domain, with no JavaScript at all.** Plain pages without scripts cannot read the Web version's stored handwriting or sign-in data even if GitHub also served them on the shared address (whether it does is UNCONFIRMED).
   - Alternative: another static host for the custom domain (a new service account and its terms), or moving the Web version to the custom domain (strands on-device handwriting that has not reached Google Drive).
8. **How App Review tests the Google connection.** *(Added after review.)* Guideline 2.1 requires demo account information for a feature behind a login, or a demo mode approved by Apple in advance.
   - **Default: you create a separate Google account just for App Review**, with a few sample events we list, and enter its sign-in details yourself in App Store Connect. We never see them.
   - Alternative: ask Apple in advance to accept the in-app demo Google data as the demo mode.

Fixed by the lead, not asked of the owner:

- the scopes (§6.1);
- hand-written sign-in, with no SDK (§4.2);
- a 60 s poll while in use, 180 s when untouched for 5 minutes;
- both scopes required (one box unticked = not connected);
- the two copies of a Google calendar are never shown together (freshness rules, §4.8);
- no offline queue; one serial write queue per event;
- no calendar change in the edit sheet (as today);
- connecting is per device;
- この回だけ only for Google repeating events in 1.6;
- events with guests are read-only for Google in 1.6;
- the App Privacy label stays "Data Not Collected" unless Review objects;
- the 30-day notice is given.

---

## Sources

Google, official:

[g-sync]: https://developers.google.com/workspace/calendar/api/guides/sync
[g-push]: https://developers.google.com/workspace/calendar/api/guides/push
[g-watch]: https://developers.google.com/workspace/calendar/api/v3/reference/events/watch
[g-list]: https://developers.google.com/workspace/calendar/api/v3/reference/events/list
[g-events]: https://developers.google.com/workspace/calendar/api/v3/reference/events
[g-recur]: https://developers.google.com/workspace/calendar/api/guides/recurringevents
[g-errors]: https://developers.google.com/workspace/calendar/api/guides/errors
[g-quota]: https://developers.google.com/workspace/calendar/api/guides/quotas
[g-perf]: https://developers.google.com/workspace/calendar/api/guides/performance
[g-tiers]: https://developers.google.com/workspace/guides/quota-usage-tiers
[g-update]: https://developers.google.com/workspace/calendar/api/v3/reference/events/update
[g-patch]: https://developers.google.com/workspace/calendar/api/v3/reference/events/patch
[g-move]: https://developers.google.com/workspace/calendar/api/v3/reference/events/move
[g-delete]: https://developers.google.com/workspace/calendar/api/v3/reference/events/delete
[g-insert]: https://developers.google.com/workspace/calendar/api/v3/reference/events/insert
[g-version]: https://developers.google.com/workspace/calendar/api/guides/version-resources
[g-create]: https://developers.google.com/workspace/calendar/api/guides/create-events
[g-concepts]: https://developers.google.com/workspace/calendar/api/concepts/events-calendars
[g-colors]: https://developers.google.com/workspace/calendar/api/v3/reference/colors
[g-colors-get]: https://developers.google.com/workspace/calendar/api/v3/reference/colors/get
[g-cal-get]: https://developers.google.com/workspace/calendar/api/v3/reference/calendars/get
[g-calendars]: https://developers.google.com/workspace/calendar/api/v3/reference/calendars
[g-types]: https://developers.google.com/workspace/calendar/api/guides/event-types
[g-callist]: https://developers.google.com/workspace/calendar/api/v3/reference/calendarList
[g-callist-list]: https://developers.google.com/workspace/calendar/api/v3/reference/calendarList/list
[g-auth]: https://developers.google.com/workspace/calendar/api/auth
[g-relnotes]: https://developers.google.com/workspace/calendar/release-notes
[g-caldav]: https://developers.google.com/workspace/calendar/caldav/v2/guide
[g-blog-following]: https://developers.googleblog.com/en/changes-to-all-following-behavior-in-google-calendar/
[g-help-guests]: https://support.google.com/calendar/answer/72143
[g-workspace-sync-end]: https://knowledge.workspace.google.com/admin/devices/transition-your-organization-off-google-sync
[o-native]: https://developers.google.com/identity/protocols/oauth2/native-app
[o-overview]: https://developers.google.com/identity/protocols/oauth2
[o-policies]: https://developers.google.com/identity/protocols/oauth2/policies
[o-ios-client]: https://support.google.com/cloud/answer/15549257
[o-ios-sdk]: https://developers.google.com/identity/sign-in/ios/start-integrating
[o-disconnect]: https://developers.google.com/identity/sign-in/ios/disconnect
[o-blog-2022]: https://developers.googleblog.com/2022/02/making-oauth-flows-safer.html
[o-granular]: https://developers.google.com/identity/protocols/oauth2/resources/granular-permissions
[o-audience]: https://support.google.com/cloud/answer/15549945
[o-faq]: https://support.google.com/cloud/answer/13463817
[o-personal]: https://support.google.com/cloud/answer/15544987
[o-limited]: https://support.google.com/cloud/answer/13464323
[o-restricted]: https://support.google.com/cloud/answer/13464325
[o-sensitive-dev]: https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification
[o-brand]: https://developers.google.com/identity/protocols/oauth2/production-readiness/brand-verification
[o-compliance]: https://developers.google.com/identity/protocols/oauth2/production-readiness/policy-compliance
[o-verif-req]: https://support.google.com/cloud/answer/13464321
[o-branding-help]: https://support.google.com/cloud/answer/10311615
[o-unverified]: https://support.google.com/cloud/answer/7454865
[o-scope-class]: https://support.google.com/cloud/answer/9110914
[o-casa]: https://support.google.com/cloud/answer/13465431
[o-video]: https://support.google.com/cloud/answer/13804565
[o-privacy-req]: https://support.google.com/cloud/answer/13806988
[o-api-terms-prompt]: https://support.google.com/cloud/answer/13461325
[o-configure]: https://developers.google.com/workspace/guides/configure-oauth-consent
[o-create-project]: https://developers.google.com/workspace/guides/create-project
[o-create-cred]: https://developers.google.com/workspace/guides/create-credentials
[o-api-access]: https://developers.google.com/identity/sign-in/ios/api-access
[o-appcheck]: https://developers.google.com/identity/sign-in/ios/appcheck
[o-branding-guidelines]: https://developers.google.com/identity/branding-guidelines
[o-brand-apis]: https://partnermarketinghub.withgoogle.com/brands/google/use-cases/product-co-branding/#referring-to-google-apis
[o-userdata]: https://developers.google.com/terms/api-services-user-data-policy
[o-workspace-policy]: https://developers.google.com/workspace/workspace-api-user-data-developer-policy
[o-tos]: https://developers.google.com/terms
[o-scopes-all]: https://developers.google.com/identity/protocols/oauth2/scopes
[sc-verify]: https://support.google.com/webmasters/answer/9008080
[gsi-manifest]: https://raw.githubusercontent.com/google/GoogleSignIn-iOS/main/GoogleSignIn/Sources/Resources/PrivacyInfo.xcprivacy

Apple, official:

[a-aswas]: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession
[a-ephemeral]: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession/prefersephemeralwebbrowsersession
[a-callback]: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession/callback
[a-keychain-afu]: https://developer.apple.com/documentation/security/ksecattraccessibleafterfirstunlockthisdeviceonly
[a-keychain-sync]: https://developer.apple.com/documentation/security/ksecattrsynchronizable
[a-sdk]: https://developer.apple.com/support/third-party-SDK-requirements/
[a-guidelines]: https://developer.apple.com/app-store/review/guidelines/
[a-deletion]: https://developer.apple.com/support/offering-account-deletion-in-your-app/
[a-privacy-details]: https://developer.apple.com/app-store/app-privacy-details/
[a-required-reason]: https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype
[a-bg-strategies]: https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app
[a-earliest]: https://developer.apple.com/documentation/backgroundtasks/bgtaskrequest/earliestbegindate
[a-bgrefresh]: https://developer.apple.com/documentation/backgroundtasks/bgapprefreshtask
[a-bgids]: https://developer.apple.com/documentation/bundleresources/information-property-list/bgtaskschedulerpermittedidentifiers
[a-lowpower]: https://support.apple.com/en-us/101604
[a-sourcetype]: https://developer.apple.com/documentation/eventkit/eksourcetype
[a-sourcetitle]: https://developer.apple.com/documentation/eventkit/eksource/title
[a-calid]: https://developer.apple.com/documentation/eventkit/ekcalendar/calendaridentifier
[a-itemid]: https://developer.apple.com/documentation/eventkit/ekcalendaritem/calendaritemidentifier
[a-ekcalendar]: https://developer.apple.com/documentation/eventkit/ekcalendar
[a-caltype]: https://developer.apple.com/documentation/eventkit/ekcalendar/type
[a-extid]: https://developer.apple.com/documentation/eventkit/ekcalendaritem/calendaritemexternalidentifier
[a-occ]: https://developer.apple.com/documentation/eventkit/ekevent/occurrencedate
[a-predicate]: https://developer.apple.com/documentation/eventkit/ekeventstore/predicateforevents(withstart:end:calendars:)
[a-refresh]: https://developer.apple.com/documentation/eventkit/ekeventstore/refreshsourcesifnecessary()
[a-ipad-fetch]: https://support.apple.com/guide/ipad/add-and-remove-email-accounts-ipadb37c902e/ipados
[a-websvc]: https://developer.apple.com/documentation/authenticationservices/authenticating-a-user-through-a-web-service
[a-tz-change]: https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nssystemtimezonedidchange

Not official (evidence only):

[psl]: https://publicsuffix.org/list/public_suffix_list.dat
[forum-github-io]: https://discuss.google.dev/t/google-oauth-domain-not-found-for-verified-github-pages-domain/404025
[forum-branding-stuck]: https://discuss.google.dev/t/oauth-consent-screen-branding-verification-not-reflecting-after-36-hours/383185
[forum-following]: https://discuss.google.dev/t/google-calendar-api-sometimes-silently-fails-to-update-recurrence-rules/269516
[group-holiday]: https://groups.google.com/g/google-calendar-api/c/n4WsCsb4kMY
[a-forum-766375]: https://developer.apple.com/forums/thread/766375
[a-forum-6636]: https://developer.apple.com/forums/thread/6636
[appauth-manifest]: https://raw.githubusercontent.com/openid/AppAuth-iOS/master/Sources/AppAuthCore/Resources/PrivacyInfo.xcprivacy
[appauth-readme]: https://github.com/openid/AppAuth-iOS
[fantastical-faq]: https://flexibits.com/fantastical-ios/faq
[fantastical-settings]: https://flexibits.com/fantastical-ios/help/settings
[readdle]: https://support.readdle.com/calendars/troubleshooting/duplicating-events
[calengoo]: https://www.calengoo.com/docs/pageadvanced/pageduplicates/pageduplicates.html
[busycal]: https://busymac.com/docs/busycalios/70670-settings

The URLs above are stored as Markdown reference definitions, so they are hidden in a rendered view. The same list as plain text:

- Google: https://developers.google.com/workspace/calendar/api/guides/sync · /guides/push · /v3/reference/events/watch · /v3/reference/events/list · /v3/reference/events · /guides/recurringevents · /guides/errors · /guides/quotas (the old /guides/quota redirects here; last updated 2026-12-09) · /guides/performance · https://developers.google.com/workspace/guides/quota-usage-tiers · /v3/reference/events/update · /patch · /move · /delete · /insert · /guides/version-resources · /guides/create-events · /concepts/events-calendars · /v3/reference/colors · /v3/reference/colors/get · /v3/reference/calendars · /v3/reference/calendars/get · /guides/event-types · /v3/reference/calendarList · /calendarList/list · /api/auth · https://developers.google.com/workspace/calendar/release-notes · https://developers.google.com/workspace/calendar/caldav/v2/guide · https://developers.googleblog.com/en/changes-to-all-following-behavior-in-google-calendar/ · https://support.google.com/calendar/answer/72143 · https://knowledge.workspace.google.com/admin/devices/transition-your-organization-off-google-sync
- OAuth: https://developers.google.com/identity/protocols/oauth2/native-app · https://developers.google.com/identity/protocols/oauth2 · /oauth2/policies · https://support.google.com/cloud/answer/15549257 · https://developers.google.com/identity/sign-in/ios/start-integrating · /ios/disconnect · https://developers.googleblog.com/2022/02/making-oauth-flows-safer.html · /oauth2/resources/granular-permissions · https://support.google.com/cloud/answer/15549945 · /13463817 · /15544987 · /13464323 · /13464325 · https://developers.google.com/identity/protocols/oauth2/production-readiness/sensitive-scope-verification · /brand-verification · /policy-compliance · https://support.google.com/cloud/answer/13464321 · /10311615 (now redirects to /15549049) · /7454865 · /9110914 · /13465431 · /13804565 · /13806988 · /13461325 · https://developers.google.com/workspace/guides/configure-oauth-consent · /create-project · /create-credentials · https://developers.google.com/identity/sign-in/ios/api-access · /ios/appcheck · https://developers.google.com/identity/branding-guidelines · https://partnermarketinghub.withgoogle.com/brands/google/use-cases/product-co-branding/#referring-to-google-apis (the old about.google/brand-resource-center/guidance/apis returns 301 to it) · https://developers.google.com/terms/api-services-user-data-policy · https://developers.google.com/workspace/workspace-api-user-data-developer-policy · https://developers.google.com/terms · https://developers.google.com/identity/protocols/oauth2/scopes · https://support.google.com/webmasters/answer/9008080
- Apple: https://developer.apple.com/documentation/authenticationservices/aswebauthenticationsession (and /prefersephemeralwebbrowsersession, /callback) · https://developer.apple.com/documentation/security/ksecattraccessibleafterfirstunlockthisdeviceonly · /ksecattrsynchronizable · https://developer.apple.com/support/third-party-SDK-requirements/ · https://developer.apple.com/app-store/review/guidelines/ · https://developer.apple.com/support/offering-account-deletion-in-your-app/ · https://developer.apple.com/app-store/app-privacy-details/ · https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype · https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app · /bgtaskrequest/earliestbegindate · /bgapprefreshtask · https://developer.apple.com/documentation/bundleresources/information-property-list/bgtaskschedulerpermittedidentifiers · https://support.apple.com/en-us/101604 · https://developer.apple.com/documentation/eventkit/eksourcetype · /eksource/title · /ekcalendar/calendaridentifier · /ekcalendaritem/calendaritemidentifier · /ekcalendar · /ekcalendar/type · /ekcalendaritem/calendaritemexternalidentifier · /ekevent/occurrencedate · /ekeventstore/predicateforevents(withstart:end:calendars:) · /ekeventstore/refreshsourcesifnecessary() · https://support.apple.com/guide/ipad/add-and-remove-email-accounts-ipadb37c902e/ipados · https://developer.apple.com/documentation/authenticationservices/authenticating-a-user-through-a-web-service · https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nssystemtimezonedidchange
- Apple documentation pages render their text with script; this revision read them through Apple's JSON documentation endpoint (`developer.apple.com/tutorials/data/documentation/….json`).

---

## Review log

Two critics (facts, feasibility) reviewed the first version on 2026-12-09. I re-checked each point myself: official pages fetched again on 2026-12-09 (Google pages as HTML, Apple pages through Apple's JSON documentation endpoint), and code read in the read-only checkout (`r15-w-rec`, c74b837; `git show` and `git diff` only). **Fixed** means the study now says what the page or the code says. No point was rejected outright; where a critic was partly wrong, the note says so.

| # | Critic | Where | Verdict | What changed, or why |
|---|---|---|---|---|
| F1 | facts | §7.1 step 11 | **Fixed** | The help page says the box is set "When creating or editing an OAuth 2.0 client ID", is a self-declaration and grants no extra scopes. "Cannot be changed later" removed; keep it unticked because Tegaki is not an agent. |
| F2 | facts | §4.2 reason 2 | **Fixed** | Apple's list has AppAuth, GTMAppAuth, GTMSessionFetcher, GoogleUtilities and GoogleSignIn, not AppCheckCore (checked by name). |
| F3 | facts | §6.3 row 1, §7.1 step 4 | **Fixed** | A Domain property is verified by a DNS record, TXT or CNAME. Conclusion unchanged. |
| F4 | facts | §4.2 reason 2 | **Fixed** (critic partly wrong) | The bullet is no longer an argument against the SDK: two Calendar scopes cause the checkbox screen either way. Nuance: Google's table also lists sign-in scopes plus one non-sign-in scope as "Applicable", so adding `email`/`profile` is not neutral in general; with the SDK users would also see a separate sign-in page first. |
| F5 | facts | §4.1 ids | **Fixed** | The `a-v`/`0-9` rule is documented only for client-supplied ids. Absence of `@` marked UNCONFIRMED; the Google id part is now percent-encoded for `@` and `%`; fixtures added (also covers V26). |
| F6 | facts | §0, §6.3, §11.1 | **Fixed** | Owning the domain is a requirement on four pages; "recommend" applies only to shared provider domains. Custom domain now "effectively required". |
| F7 | facts | §7.1, §8.3, R12 | **Fixed** | Guideline 2.1 re-checked (updated 2026-10-16). Demo Google account now required; Apple-approved demo mode is the alternative (decision 8); the review note says where the connect screen is. |
| F8 | facts | §4.3, §4.8, §8.3 | **Fixed** | Full wording of 5.1.1(v) quoted; applying it to Google Calendar labelled our conservative reading everywhere. Disconnect kept for Google's "highly recommended" and the token-deletion policy. |
| F9 | facts | §4.2, §4.8 | **Fixed** | `calendarList.list`/`get` and `calendars.get` do not accept `calendar.events`. Both scopes are now required; one box unticked means not connected (also covers V7). |
| F10 | facts | §6.2, §6.3, R23 | **Fixed** | Single-project default marked UNCONFIRMED against "separate projects for testing and production" and the "pre-release versions" example; fallback (separate Testing project and client, build setting) and new risk R23. |
| F11 | facts | §5 step 2, §3.2 | **Fixed** | Apple's page says only that CalDAV-subscribed calendars have `isSubscribed` true. Candidates now include both values; the 1.5.1 counts log `isSubscribed` per source; fixture added. |
| F12 | facts | §4.6 creates | **Fixed** | Added "we cannot guarantee that ID collisions will be detected"; `GET` before a retried insert; `dup2xx` log. |
| F13 | facts | §1.2 row A | **Fixed** | Apple's official description cited; no timing guarantee stated. |
| F14 | facts | §1.2 row 1 | **Fixed** | Apple's iPad User Guide cited for "Automatically"; "Google accounts are fetch-only" stays UNCONFIRMED. |
| F15 | facts | §4.5 colour row | **Fixed** | `colors.get` accepts `calendar.calendarlist.readonly`, not `calendar.events`; authorization optional. |
| F16 | facts | §6.1, §7.1 step 20 | **Fixed** | "may re-trigger" with the exact quote; new logo added to the list and to step 20. |
| F17 | facts | §4.3, §4.8 | **Fixed** | Time-based access expiry (and `admin_policy_enforced`) added to reconnect causes and fixtures. |
| F18 | facts | §6.2 | **Fixed** | Exact quotes from the Audience page and the FAQ; "for good" marked UNCONFIRMED. |
| F19 | facts | §4.2 | **Fixed** | The domain prompt is documented for every session start; its link to the ephemeral flag is UNCONFIRMED. Apple's web-service article cited for the callback; default is now not to register a URL scheme. |
| F20 | facts | §1.2, §4.4, R19 | **Fixed** | Google's "Avoid repeatedly polling" and its 5,000-user example quoted; polling now 60 s in use and 180 s when untouched, visible calendars only; link updated to `/guides/quotas`. |
| F21 | facts | §6.3, §7.2, §9.3 | **Fixed** | In-app link to the privacy policy on the connect screen and the Google settings screen; check G-21. |
| F22 | facts | §7.1 step 17 | **Fixed** | The page says only "Ensure your app complies"; the attestation checkbox is UNCONFIRMED. |
| F23 | facts | §8.4, §7.2, sources | **Fixed** | New Partner Marketing Hub URL (the old one returns 301); legal attribution line added to the texts. |
| F24 | facts | §4.4 | **Fixed** | All eight parameters forbidden with `syncToken` listed from the `events.list` reference. |
| F25 | facts | §4.5, §6.3 | **Fixed** | Time-zone sentence now cites the concepts page; top-private-domain rule cites the brand-verification page. |
| V1 | feasibility | §9.1, §3.2, §0, R25 | **Fixed** | Measured: r15 fragments about 1,000 bytes (27), r145 and r144 about 1,040; file sizes per tag confirmed (+45,627 from r144-v to r15-v). A `build.yml` diet is the first CI task of 1.5.1. |
| V2 | feasibility | §4.1 table | **Fixed** | Confirmed in code (`EventMoveRules.swift:61-63`, `EventDragController.swift:122-178`, `:1269-1321`, `:1928-1941`, `EventDragOverlay.swift:110-112`, `RecurrenceScopeDialog.swift:11-14`, `EventEditorSheet.swift:240-246`). Six files added to the table; effort re-estimated. |
| V3 | feasibility | §4.6 sheet edit | **Fixed** | Confirmed: the picker is create-only and `update` never changes the calendar. `events.move` dropped. |
| V4 | feasibility | §4.9, §4.10, §3.2 | **Fixed** | `InkTrace.swift`, `InkLedger.swift` and `SyncEngine.swift` are in `DATA_1_1.sha256`. Google version leaves the limit; the 1.5.1 raise needs a governed re-base. |
| V5 | feasibility | §4.8, §4.3, §9.3 | **Fixed** | Native-app page re-read: revocation covers all clients of the project. Disconnect warns that every device is disconnected; reinstall cleanup and partial grants never revoke; check G-20. |
| V6 | feasibility | §4.1 protocol | **Fixed** | Model API stays synchronous (`EventStoreModelMoveTests`, `CalendarRootScreen.swift:2547`); separate awaited path for Google sheet writes; `isRecurring`/`isEditable`, access, default calendar and the screenshot branches spelled out. |
| V7 | feasibility | §4.2, §4.5 | **Fixed** | Same as F9 and F15: both scopes required, so identity and palette are always available. |
| V8 | feasibility | §4.8, §5 item 7, §3.1 | **Fixed** | New freshness table: never both copies; switch to the iOS copy only on an authorization failure confirmed twice; offline keeps the Google copy. |
| V9 | feasibility | §4.6, §4.10, R26 | **Fixed** | Confirmed `moveStrokes` at `InkLedger.swift:692` and P-11 A's plan. A reverted Google write undoes the drag's ink batch; check G-28. |
| V10 | feasibility | §4.4 | **Fixed** | Year windows (5-7 years, `EventStoreModel.swift:175-199`) use year chunks with their own retention and a 60-fetch-per-minute budget. |
| V11 | feasibility | §4.5.1 (new) | **Fixed** (one claim unconfirmed) | Confirmed no time-zone observer in code. New section and checks G-23 to G-25. The claim that Google compares all-day events in the calendar's zone is not on the `events.list` page; recorded as UNCONFIRMED and handled by ±1 day padding. |
| V12 | feasibility | §4.6, §4.5 | **Fixed** | `update` re-read: whole-resource replace, `conferenceDataVersion` default 0, `supportsAttachments` default false, `sendUpdates` default `externalOnly`. All set explicitly; check G-26. |
| V13 | feasibility | §8.4 | **Fixed** | Confirmed the frozen section list. All Google UI goes inside `calendarSection` via a sub-screen; photos `06-settings`/`sheet-sync` to be checked before building. |
| V14 | feasibility | §4.1 gates | **Fixed** (design choice) | Three places added. A Google-first onboarding is deliberately not built in 1.6 (onboarding photos and J-1 baseline); Settings is the Google-only path. |
| V15 | feasibility | §4.4 | **Fixed** | Confirmed `ManualSync.toast(after:)` and `tapAction`. ☁ toasts for Google outcomes defined; icon stays ink-only; check G-33. |
| V16 | feasibility | §4.6 | **Fixed** | Per-event serial write queue with etag chaining and revert-versus-undo rules, with unit tests. |
| V17 | feasibility | §2.1, §6.4, §0 | **Fixed** | Measured +8,864 product and +12,525 test lines from 1.4.4 to 1.5. Re-estimated at 8,000-12,000 lines; build 4-6 weeks; total 7-10 weeks likely. |
| V18 | feasibility | §5 item 1 | **Fixed** | Decisions cached; recompute only on calendar-set changes, connect, or every 6 hours; iCalUIDs collected with one partial-response request per calendar. |
| V19 | feasibility | §8.1, §3.2 | **Fixed** | Confirmed Article 11 wording (`TERMS.md:106`). Release-independent effective date; notice UI and strings budgeted in 1.5.1. |
| V20 | feasibility | §4.3, §9.3 | **Fixed** | Apple's Keychain page confirms `ThisDeviceOnly` items are absent after a restore. "Flag set, no token" = reconnect needed; support text on removing access after deleting the app; check G-22. |
| V21 | feasibility | §3.1, §4.10, R24 | **Fixed** | Per-device connection, different accounts, and the P-11 A effect added to risks, FAQ and check G-27. |
| V22 | feasibility | §11 | **Fixed** (critic partly wrong) | Decisions 5 (View Only), 6 (support email), 7 (new Pages site) added, plus 8 (review demo account). The branding page documents only the **user support email** as shown to users, not the developer contact; and the support address is already public (`SUPPORT.md:13`), so the default reuses it. |
| V23 | feasibility | §9.3 | **Fixed** | Rows G-29 to G-32 (VoiceOver moves, toast announcements at `ToastView.swift:125`, labels, Dynamic Type). |
| V24 | feasibility | §9.1 | **Fixed** | Confirmed the class list filters only the quick lane; wording changed. |
| V25 | feasibility | §4.1 | **Fixed** | Three test files import EventKit; every event test that must keep compiling is listed. |
| V26 | feasibility | §4.1 ids | **Fixed** | Same as F5. |
| V27 | feasibility | §6.1 | **Fixed** | The Web version also asks for `drive.appdata`. |
| V28 | feasibility | §1.1 | **Fixed** | `R1_5.md:3184` re-read: the 12/6 case was a late deletion (消えず). |
| V29 | feasibility | §8.4 | **Fixed** | 5 lines, 9 occurrences (8 in de-DE), counted in every description. |
| V30 | feasibility | §4.10 | **Fixed** | `moveStrokes` anchor corrected to `:692`; `EventRefresh.swift:140-150` also serves 「今すぐ同期」 (§1.1). No other anchor changed. |

**Added by me during the re-check** (not raised by the critics): the native-app page's redirect note names only "Android and Chrome apps" for the end of custom URI schemes (§4.2, R14); revocation "might take some time" to take effect (§4.8); the sensitive-scope page's advice to delete clients that are not ready for production (§6.2); the new site for the custom domain carries no JavaScript (§6.3, decision 7); string count raised to 50-70 keys (§8.4); risks R23 to R27.
